local here=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])') or './'
local Editor=dofile(here..'notes_editor.lua')
local ItemView=dofile(here..'item_view.lua')
local M={};M.__index=M
local HEADER,LINE,PAD=18,14,4
local CLICK_TIME,CLICK_DISTANCE=.4,4
local function inside(box,x,y)
  return box and x>=box.x and x<box.x+box.w and y>=box.y and y<box.y+box.h
end
local function same(a,b)
  return a and b and a.project==b.project and a.track==b.track and a.guid==b.guid and a.master==b.master
end
function M.new(view,options)
  return setmetatable({view=view,options=options,
    left={side='left',collapsed=options.notes_collapsed==true,index=1,scroll=0},
    right={side='right',collapsed=options.notes_out_collapsed==true,index=1,scroll=0}},M)
end
function M:height(side)
  if self.options.show_notes==false then return 0 end
  return self[side].collapsed and HEADER or HEADER+LINE*3+PAD*2
end
function M:finish(commit)
  self.last_press=nil
  local edit=self.edit;if not edit then return end
  self.edit=nil
  local saved,why=true,nil
  if commit then
    saved,why=self.view.model:commit_notes(edit.note,edit.editor.text)
    if not saved then self.view:note(why) end
  end
  edit.state.note=nil;edit.state.display=nil;self.view.redraw=true
  return saved,why
end
function M:refresh(state,token,force)
  local source=self.options.notes_source=='tk' and 'tk' or 'sws'
  local changed=not same(state.target,token) or state.source~=source
  if changed then
    if self.edit and self.edit.state==state then self:finish(true) end
    state.target=token;state.source=source;state.note=nil;state.index=1;state.scroll=0;state.display=nil;state.body=nil
  end
  if not token or (self.edit and self.edit.state==state) then return end
  local now=self.view.r.time_precise()
  if force or not state.note or now>=(state.poll_at or 0) then
    state.poll_at=now+.5
    local raw,hint=self.view.model:notes_raw(token,source)
    if force or not state.note or state.note.raw~=raw or state.raw_hint~=hint then
      state.raw_hint=hint
      state.note=self.view.model:read_notes(token,source,state.index,raw,hint)
      state.index=state.note.index;state.display=Editor.new(state.note.text)
    end
  end
end
-- Called before draw, never from it. A selection/source/visibility change commits
-- only an existing edit, always to its captured original identity.
function M:prepare(s)
  local v=self.view;local o
  if self.edit and not same(self.inspected,s) then self:finish(true) end
  self.inspected=s
  if s and v:output_enabled() and v.width>=v:output_min_width() then
    local target=v:output_target(s);o=target and v.model:output_snapshot(s,target)
  end
  if self.options.show_notes==false then
    self:finish(true);return
  end
  self:refresh(self.left,s);self:refresh(self.right,o)
end
function M:toggle(state)
  if self.edit and self.edit.state==state then self:finish(true) end
  state.collapsed=not state.collapsed
  if self.options.on_notes_collapse then self.options.on_notes_collapse(state.side,state.collapsed) end
  self.view.redraw=true
end
function M:step(state,delta)
  self:finish(true)
  self:refresh(state,state.target,true)
  local count=state.note and state.note.count or 1
  state.index=((state.index-1+delta)%count)+1;state.scroll=0
  self:refresh(state,state.target,true);self.view.redraw=true
end
function M:measure(text)
  local v=self.view;v.g.setfont(7)
  local plain=text:gsub('\t',' ')                             -- gsub also returns a count; REAPER rejects the extra argument
  return v.g.measurestr(plain)/v.scale
end
function M:begin(state)
  if not self.edit or self.edit.state~=state then
    self:finish(true);self:refresh(state,state.target,true)
    if state.note.readonly then self.view:note(state.note.hint or 'Notes are read-only');return end
    self.view:clear_drag()
    self.edit={state=state,note=state.note,editor=Editor.new(state.note.text,self.view.mac)}
  end
  local v=self.view;local now=v.r.time_precise();local last=self.last_press
  local shift=(v.g.mouse_cap&8)~=0;local count=1
  if not shift and last and last.state==state and last.count<3 and now>=last.time and now-last.time<=CLICK_TIME
    and (v.mx-last.x)^2+(v.my-last.y)^2<=CLICK_DISTANCE^2 then count=last.count+1 end
  self.last_press=not shift and {state=state,time=now,x=v.mx,y=v.my,count=count} or nil
  local anchor=self:place(shift,count)
  self.edit.drag={x=v.mx,y=v.my,anchor=count>1 and anchor or nil}
  -- Keep the clicked text in view when the selected word/paragraph extends below it.
  self.edit.reveal=count==1;v.keep_focus=true;v.redraw=true
end
function M:place(extend,count)
  local v=self.view;local state=self.edit.state;local box=state.body
  local row=math.max(0,math.min(2,math.floor((v.my-box.y-PAD)/LINE)))
  return self.edit.editor:click(v.mx-box.x-PAD,row+state.scroll,math.max(1,box.w-PAD*2),
    function(text) return self:measure(text) end,extend,count)
end
function M:key(key,cap)
  if not self.edit then return false end
  if key==0 then return true end
  self.last_press=nil
  local r=self.view.r
  local clipboard
  if r.CF_GetClipboard and (not r.APIExists or r.APIExists('CF_GetClipboard')) then
    clipboard=function() local ok,text=pcall(r.CF_GetClipboard);if ok then return text end end
  end
  local copy
  if r.CF_SetClipboard and (not r.APIExists or r.APIExists('CF_SetClipboard')) then
    copy=function(text) local ok,result=pcall(r.CF_SetClipboard,text);return ok and result~=false end
  end
  local result=self.edit.editor:key(key,cap,clipboard,copy)
  if result=='cancel' then self:finish(false)
  elseif result=='commit' then self:finish(true)
  else self.edit.reveal=true end
  return true -- every key belongs exclusively to the editor, including Escape
end
function M:before_input(pressed)
  local v=self.view;local edit=self.edit;local last=self.last_press
  if pressed and last and ((v.g.mouse_cap&1)==0 or not inside(last.state.body,v.mx,v.my)) then self.last_press=nil end
  if not edit then return end
  if pressed and not inside(edit.state.body,v.mx,v.my) then self:finish(true);return end
  local drag=edit.drag
  if not drag then return end
  local held=(v.g.mouse_cap&1)~=0;local state=edit.state;local box=state.body
  if not pressed and (held or drag.x~=v.mx or drag.y~=v.my) then
    if held and v.my<box.y+PAD then state.scroll=math.max(0,state.scroll-1)
    elseif held and v.my>=box.y+PAD+LINE*3 then state.scroll=math.min(state.max_scroll or 0,state.scroll+1) end
    if drag.x~=v.mx or drag.y~=v.my or (held and (v.my<box.y+PAD or v.my>=box.y+PAD+LINE*3)) then
      self.last_press=nil
      if drag.anchor then edit.editor.anchor=drag.anchor;drag.anchor=nil end
      self:place(true);edit.reveal=nil;v.redraw=true
      drag.x,drag.y=v.mx,v.my
    end
  end
  if not held then edit.drag=nil end
end
function M:wheel(x,y,wheel)
  for _,state in ipairs({self.left,self.right}) do
    if self.options.show_notes~=false and not state.collapsed and inside(state.body,x,y) then
      state.scroll=math.max(0,math.min(state.max_scroll or 0,state.scroll+(wheel>0 and -1 or 1)))
      return true
    end
  end
  return false
end
function M:draw(side,x,y,w)
  local state=self[side];local note=state.note
  if not note or self.options.show_notes==false then state.body=nil;return end
  local v=self.view;local height=self:height(side);local pal=ItemView.palette(v.theme,v.bitmaps)
  v.ox=0;v.oy=0
  v:rect(x,y,w,height,pal.bg);v:rect(x,y,w,HEADER,pal.header)
  v:rect(x,y+HEADER-.5,w,.5,pal.divider)
  local prefix=side=='right' and 'out:notes:' or 'notes:'
  local function hit(id,hx,hy,hw,hh,action)
    local h=v:hit(prefix..id,hx,hy,hw,hh,action);h.notes=true;return h
  end
  hit('header',x,y,w,HEADER,function() self:toggle(state) end)
  v:text(state.collapsed and '▸' or '▾',x+3,y,10,HEADER,pal.text,'notes',0)
  local stepper=note.source=='tk' and note.count>1
  local label=note.readonly and 'RO · Notes' or 'Notes'
  local title_width=w-18-(stepper and 48 or 0)
  if title_width>18 then v:text(label,x+15,y,title_width,HEADER,pal.text,'notes',0) end
  if stepper then
    local sw=math.min(48,w-14);local sx=x+w-sw
    local bw=math.min(12,sw/4)
    v:text('‹',sx,y,bw,HEADER,pal.text,'notes',1)
    v:text(note.index..'/'..note.count,sx+bw,y,sw-bw*2,HEADER,pal.label,'notes',1)
    v:text('›',x+w-bw,y,bw,HEADER,pal.text,'notes',1)
    hit('prev',sx,y,bw,HEADER,function() self:step(state,-1) end)
    hit('next',x+w-bw,y,bw,HEADER,function() self:step(state,1) end)
  end
  if state.collapsed then state.body=nil;return end
  local box={x=x,y=y+HEADER,w=w,h=height-HEADER};state.body=box
  hit('body',box.x,box.y,box.w,box.h,function() self:begin(state) end)
  local editing=self.edit and self.edit.state==state
  local editor=editing and self.edit.editor or state.display
  -- A commit invalidates the cache after draw; rebuild only a display object, no store I/O.
  editor=editor or Editor.new(note.text);state.display=editor
  local rows=editor:layout(math.max(1,w-PAD*2),function(text) return self:measure(text) end)
  local caret_row,caret_line=editor:caret_row(rows)
  state.max_scroll=math.max(0,#rows-3)
  if editing and self.edit.reveal then
    if caret_row<=state.scroll then state.scroll=caret_row-1
    elseif caret_row>state.scroll+3 then state.scroll=caret_row-3 end
    self.edit.reveal=nil
  end
  state.scroll=math.max(0,math.min(state.max_scroll,state.scroll))
  local a,b=editor:selection()
  for row=state.scroll+1,math.min(#rows,state.scroll+3) do
    if editing and a then
      local line=rows[row];local first,last=math.max(a,line.start),math.min(b,line.finish)
      if last>first then
        local left=self:measure(editor.text:sub(line.start+1,first))
        local right=self:measure(editor.text:sub(line.start+1,last))
        local color={pal.text[1],pal.text[2],pal.text[3],64}
        v:rect(x+PAD+left,box.y+PAD+(row-state.scroll-1)*LINE,math.min(right,w-PAD*2)-left,LINE,color)
      end
    end
    v:text(rows[row].text,x+PAD,box.y+PAD+(row-state.scroll-1)*LINE,w-PAD*2,LINE,
      note.readonly and pal.dim or pal.text,'notes',0)
  end
  if editing and caret_row>state.scroll and caret_row<=state.scroll+3 then
    local cx=x+PAD+self:measure(editor.text:sub(caret_line.start+1,editor.caret))
    local cy=box.y+PAD+(caret_row-state.scroll-1)*LINE
    v:rect(math.min(x+w-1,cx),cy,.75,LINE,pal.accent)
  end
  if state.max_scroll>0 then
    local thumb=box.h*3/#rows
    v:rect(x+w-2,box.y+(box.h-thumb)*state.scroll/state.max_scroll,1.5,thumb,pal.dim)
  end
end
return M
