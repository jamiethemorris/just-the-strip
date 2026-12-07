-- Pure, byte-offset editor. Every position is between UTF-8 characters, never
-- inside one; clipboard access and host writes belong to the view.
local M={};M.__index=M
local function keycode(s)
  local n=0;for i=1,#s do n=(n<<8)|s:byte(i) end;return n
end
for name,text in pairs({LEFT='left',RIGHT='rght',UP='up',DOWN='down',HOME='home',END='end',DELETE='del'}) do M[name]=keycode(text) end
local function previous(text,pos)
  if pos<=0 then return 0 end
  pos=pos-1
  while pos>0 and (text:byte(pos+1)&0xC0)==0x80 do pos=pos-1 end
  return pos
end
local function following(text,pos)
  if pos>=#text then return #text end
  pos=pos+1
  while pos<#text and (text:byte(pos+1)&0xC0)==0x80 do pos=pos+1 end
  return pos
end
local function word(text,pos)
  local b=text:byte(pos+1)
  return b and (b>=128 or text:sub(pos+1,pos+1):match('[%w_]')~=nil)
end
local function word_left(text,pos)
  while pos>0 and not word(text,previous(text,pos)) do pos=previous(text,pos) end
  while pos>0 and word(text,previous(text,pos)) do pos=previous(text,pos) end
  return pos
end
local function word_right(text,pos)
  while pos<#text and not word(text,pos) do pos=following(text,pos) end
  while pos<#text and word(text,pos) do pos=following(text,pos) end
  return pos
end
local function normalize(s) return s:gsub('\r\n','\n'):gsub('\r','\n') end
function M.new(text,mac) return setmetatable({text=normalize(text),caret=0,mac=mac==true},M) end
function M:selection()
  if self.anchor and self.anchor~=self.caret then return math.min(self.anchor,self.caret),math.max(self.anchor,self.caret) end
end
function M:move(pos,extend)
  if extend then self.anchor=self.anchor or self.caret else self.anchor=nil end
  self.caret=pos
end
function M:select_word(pos)
  local text=self.text
  if pos==#text and pos>0 then pos=previous(text,pos) end
  local function class(at)
    if word(text,at) then return 'word' end
    return text:sub(at+1,at+1):match('%s') and 'space' or 'punctuation'
  end
  local a,b=pos,pos;local kind=class(pos)
  while a>0 and class(previous(text,a))==kind do a=previous(text,a) end
  while b<#text and class(b)==kind do b=following(text,b) end
  self.anchor=a;self.caret=b;self.goal=nil
end
function M:select_paragraph(pos)
  local text=self.text;local a,b=pos,pos
  while a>0 and text:sub(a,a)~='\n' do a=previous(text,a) end
  while b<#text and text:sub(b+1,b+1)~='\n' do b=following(text,b) end
  self.anchor=a;self.caret=b;self.goal=nil
end
function M:erase(a,b)
  self.text=self.text:sub(1,a)..self.text:sub(b+1)
  self.caret=a;self.anchor=nil;self.goal=nil
end
function M:insert(text)
  if type(text)~='string' or not utf8.len(text) then return end
  text=normalize(text):gsub('%z','')
  local a,b=self:selection();self:erase(a or self.caret,b or self.caret)
  self.text=self.text:sub(1,self.caret)..text..self.text:sub(self.caret+1)
  self.caret=self.caret+#text;self.goal=nil
end
function M:layout(width,measure)
  self.width,self.measure=math.max(1,width),measure
  local rows={};local start,pos,space=0,0,nil;local text=self.text
  local function row(finish)
    rows[#rows+1]={start=start,finish=finish,text=text:sub(start+1,finish)}
  end
  while pos<#text do
    local nextpos=following(text,pos);local c=text:sub(pos+1,nextpos)
    if c=='\n' then
      row(pos);start=nextpos;pos=nextpos;space=nil
    elseif pos>start and measure(text:sub(start+1,nextpos))>self.width then
      local last=space and space>start and space or pos
      row(last);start=last;pos=last;space=nil
    else
      pos=nextpos;if c==' ' or c=='\t' then space=pos end
    end
  end
  row(#text);self.rows=rows;return rows
end
function M:caret_row(rows)
  rows=rows or self.rows
  for i,row in ipairs(rows) do
    if self.caret<=row.finish and (not rows[i+1] or rows[i+1].start>self.caret) then return i,row end
  end
  return #rows,rows[#rows]
end
-- A soft-wrapped row ends where the next one starts, and that shared offset is drawn on the next row.
-- Keep the caret on the requested row by stopping before the row's last character.
-- Multi-clicks hit the glyph under the pointer, not the nearest insertion boundary.
local function at_x(rows,index,x,measure,under)
  local row=rows[index]
  local pos=row.start;local text=row.text;local offset=0;local before=0
  local soft=rows[index+1] and rows[index+1].start==row.finish
  local limit=not under and soft and previous(text,#text) or #text
  while offset<limit do
    local nextpos=following(text,offset);local after=measure(text:sub(1,nextpos))
    if x<(under and after or (before+after)/2) then return pos end
    offset=nextpos;pos=row.start+offset;before=after
  end
  return row.start+(under and previous(text,limit) or limit)
end
function M:visual_row()
  local measure=self.measure or function(s) return utf8.len(s) or #s end
  local rows=self:layout(self.width or math.huge,measure)
  local i,row=self:caret_row(rows)
  return rows,i,row,measure
end
function M:click(x,row_index,width,measure,extend,count)
  local rows=self:layout(width,measure)
  local index=math.max(1,math.min(#rows,row_index+1))
  local pos=at_x(rows,index,math.max(0,x),measure,count and count>1)
  if count==3 then self:select_paragraph(pos)
  elseif count==2 then self:select_word(pos)
  else self:move(pos,extend) end
  self.goal=nil;return pos
end
function M:key(key,cap,clipboard,copy)
  cap=cap or 0
  local shift=(cap&8)~=0
  local modified=(cap&(4|32|16))~=0
  local command=self.mac and (cap&4)~=0
  local by_word=(cap&(self.mac and 16 or 4))~=0
  local unsupported=self.mac and (cap&32)~=0 or (not self.mac and (cap&(16|32))~=0)
  if key==27 then return 'cancel' end
  if key==10 or (key==13 and (cap&(4|32))~=0) then return 'commit' end
  local shortcut=key
  if (cap&(4|32))~=0 and key>=65 and key<=90 then shortcut=key-64
  elseif (cap&(4|32))~=0 and key>=97 and key<=122 then shortcut=key-96 end
  if (cap&16)==0 then
    if shortcut==1 then self.anchor=0;self.caret=#self.text;self.goal=nil;return end
    if shortcut==3 or shortcut==24 then
      local a,b=self:selection()
      if a and copy and copy(self.text:sub(a+1,b)) and shortcut==24 then self:erase(a,b) end
      return
    end
    if shortcut==22 then if clipboard then self:insert(clipboard()) end;return end
  end
  if key==8 then
    if unsupported or (command and by_word) then return end
    local a,b=self:selection()
    if not a then
      b=self.caret
      if command then local _,_,row=self:visual_row();a=row.start
      elseif by_word then a=word_left(self.text,b)
      else a=previous(self.text,b) end
    end
    self:erase(a,b)
  elseif key==M.DELETE or key==127 then
    if modified then return end
    local a,b=self:selection();self:erase(a or self.caret,b or following(self.text,self.caret))
  elseif key==M.LEFT or key==M.RIGHT or key==M.HOME or key==M.END then
    if unsupported or (command and by_word) then return end
    local left=key==M.LEFT or key==M.HOME
    local a,b=self:selection();local pos
    if by_word and (self.mac or key==M.LEFT or key==M.RIGHT) then
      pos=left and word_left(self.text,self.caret) or word_right(self.text,self.caret)
    elseif command or key==M.HOME or key==M.END then
      local rows,i,row,measure=self:visual_row()
      pos=left and row.start or at_x(rows,i,math.huge,measure)
    elseif a and not shift then pos=left and a or b
    else pos=left and previous(self.text,self.caret) or following(self.text,self.caret) end
    self:move(pos,shift)
  elseif key==M.UP or key==M.DOWN then
    if unsupported or by_word then return end
    if command then self:move(key==M.UP and 0 or #self.text,shift)
    else
      local rows,i,row,measure=self:visual_row()
      self.goal=self.goal or measure(self.text:sub(row.start+1,self.caret))
      local target=math.max(1,math.min(#rows,i+(key==M.UP and -1 or 1)))
      self:move(at_x(rows,target,self.goal,measure),shift);return
    end
  elseif key==13 and not modified then self:insert('\n')
  elseif not modified and key>=32 then
    local cp=key
    if (key>>24)==0x75 then cp=key&0xFFFFFF elseif key>255 then return end
    if cp<=0x10FFFF and not (cp>=0xD800 and cp<=0xDFFF) then self:insert(utf8.char(cp)) end
  end
  self.goal=nil
end
return M
