local here=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])') or './'
local Theme,Model,View=dofile(here..'theme.lua'),dofile(here..'model.lua'),dofile(here..'view.lua')
local Startup=dofile(here..'startup.lua')
local M={};M.__index=M;M.SECTION='JustTheStrip';M.LEGACY_SECTION='ReaperInspector'
-- Saved choices carried over once from the section used before the rename. Runtime receipts (owner, stop, status...)
-- and the 'theme' key of 0.3 and earlier are not choices and stay behind.
M.MIGRATED_KEYS={'theme_choice','dock','width','height','output_strip','show_item_props','hide_item_props_empty',
  'item_sec_item','item_sec_take','item_sec_pitch','item_sec_source','item_time_fmt','smart_freeze','tk_fx_browser','escape_closes'}
M.MIGRATED_MARKER='migrated_from_reaper_inspector'
local function clamp(n,a,b) return math.max(a,math.min(b,n)) end
function M.new(r,g,entry)
  return setmetatable({r=r,g=g,entry=entry or here..'../Just the Strip.lua',frames=0,closed=false},M)
end
function M:get(k) return self.r.GetExtState(M.SECTION,k) end
function M:put(k,v,persist) self.r.SetExtState(M.SECTION,k,tostring(v or ''),persist==true) end
-- One time only, so a choice later cleared here (theme_choice='' to follow REAPER's theme) never falls back to the old value.
-- A value already saved under the new section is kept; the old section is left as it was.
function M:migrate()
  if self:get(M.MIGRATED_MARKER)=='1' then return end
  for _,k in ipairs(M.MIGRATED_KEYS) do
    local old=self.r.GetExtState(M.LEGACY_SECTION,k)
    if old~='' and self:get(k)=='' then self:put(k,old,true) end
  end
  self:put(M.MIGRATED_MARKER,'1',true)
end
function M:owned() return self.owner and self:get('owner')==self.owner end
function M:receipt(status)
  if not self:owned() then return end
  local s=self.view and self.view.snapshot
  self:put('current_track_guid',s and s.guid or '')
  self:put('current_track_name',s and s.name or '')
  self:put('current_project',s and tostring(s.project) or '')
  self:put('theme_source',self.theme and self.theme.source or self.theme_path)
  self:put('theme_directory',self.theme and self.theme.dir or '')
  self:put('assets_loaded',self.view and self.view.bitmaps and self.view.bitmaps.count or 0)
  self:put('assets_missing',self.view and self.view.bitmaps and table.concat(self.view.bitmaps.missing,',') or '')
  self:put('frame_count',self.frames);self:put('status',status)
end
function M:stop(status)
  if self.closed then return end
  self.closed=true
  local notes_ok,notes_result,notes_error=true,true,nil
  if self.view and self.view.notes then notes_ok,notes_result,notes_error=pcall(self.view.notes.finish,self.view.notes,true) end
  if not notes_ok or notes_result==false then status='error' end
  -- Undo notification failure must not prevent the other shutdown owners from being released.
  local undo_ok,undo_error=true,nil
  if self.view then undo_ok,undo_error=pcall(self.view.clear_drag,self.view) end
  if not undo_ok then status='error' end
  self:finish_browser_picker()
  if self:owned() then
    self:receipt(status or 'stopped')
    -- Window geometry is inspector-only; closing the window/Stop is explicit user intent.
    local ok,d,_,_,w,h=pcall(self.g.dock,-1,0,0,0,0)
    if ok then
      self:put('dock',d,true)
      if (d&1)==0 then self:put('width',clamp(w,128,800),true);self:put('height',clamp(h,430,1800),true) end
    end
    self.r.DeleteExtState(M.SECTION,'owner',false)
    if self:get('stop')==self.owner then self.r.DeleteExtState(M.SECTION,'stop',false) end
  end
  if self.view and self.view.clear_tooltip then self.view:clear_tooltip() end
  if self.view and self.view.bitmaps then self.view.bitmaps:clear() end
  self.g.quit()
  if not notes_ok or notes_result==false then
    local message='Could not finalize notes: '..tostring(notes_ok and notes_error or notes_result)
    self:put('error',message)
    if self.r.ShowConsoleMsg then self.r.ShowConsoleMsg('Just the Strip: '..message..'\n') end
  end
  if not undo_ok then
    local message='Could not finalize drag undo: '..tostring(undo_error)
    self:put('error',message)
    if self.r.ShowConsoleMsg then self.r.ShowConsoleMsg('Just the Strip: '..message..'\n') end
  end
end
function M:env()
  local r=self.r
  -- stock: REAPER's own Default 7, borrowed for themes that have no layout here; own_art: the experimental checkbox.
  return {cache=r.GetResourcePath()..'/Data/JustTheStrip/cache',mkdir=function(p) r.RecursiveCreateDirectory(p,0) end,
    stock=r.GetResourcePath()..'/ColorThemes/Default_7.0',own_art=self.view and self.view.options.full_theme_artwork==true}
end
function M:apply(theme,path,err)
  if not theme then self.view.options.status=err;self:put('error',err);return false,err end
  if self.view.bitmaps then self.view.bitmaps:clear();self.view.bitmaps=nil end
  self.theme=theme;self.theme_path=path;self.view.theme=theme;self.view:clear_drag()
  self.view.options.status='';self:put('error','');return true
end
-- A theme chosen by hand is remembered and stays until "Follow REAPER's theme" is chosen again.
function M:load_path(path)
  local theme,err=Theme.resolve(path,self:env())
  -- A path picked by hand that cannot be read is a mistake to report, not something to paper over with the borrowed look.
  if theme and theme.unloadable then theme,err=nil,theme.unloadable end
  local ok=self:apply(theme,path,err)
  if ok then self.following=false;self:put('theme_choice',path,true) end
  return ok,err
end
-- The values chosen in REAPER's Theme Adjuster. They describe REAPER's current theme, so they are
-- only attached while the Inspector is following it (never to a borrowed Default 7, which keeps its own script defaults).
function M:live_params()
  local r=self.r
  if not self.following or not self.theme or self.theme.borrowed or not r.ThemeLayout_GetParameter then return end
  local live={}
  for i=0,4000 do
    local name,_,value=r.ThemeLayout_GetParameter(i)
    if type(name)~='string' or name=='' then break end
    live[name]=value
  end
  self.theme.live=live
end
function M:current() return self.r.GetLastColorThemeFile and self.r.GetLastColorThemeFile() or '' end
function M:follow()
  self.following=true;self:put('theme_choice','',true)
  local path=self:current();self.followed=path
  if path=='' then return self:apply(nil,nil,'REAPER did not report its theme; use Load theme...') end
  local theme,err=Theme.resolve(path,self:env())
  return self:apply(theme,path,err)
end
function M:choose_theme()
  local choice=self.g.showmenu("Choose theme file or archive...|Enter asset folder...|Follow REAPER's theme")
  if choice==1 then
    local ok,path=self.r.GetUserFileNameForRead(self.theme_path or '','Just the Strip: choose a .ReaperTheme or .ReaperThemeZip','')
    if ok then self:load_path(path) end
  elseif choice==2 then
    local ok,path=self.r.GetUserInputs('Just the Strip asset folder',1,'Folder path:,extrawidth=360',self.theme and not self.theme.zip and self.theme.dir or '')
    if ok then self:load_path(path) end
  elseif choice==3 then self:follow() end
end
function M:menu()
  local d=self.g.dock(-1)
  local out=self.view.options.output_strip~=false
  local show_ip=self.view.options.show_item_props~=false
  local hide_ip=self.view.options.hide_item_props_empty==true
  local full=self.view.options.full_theme_artwork
  local smart=self.view.options.smart_freeze==true
  local esc=self.escape_closes==true
  local keep=self.view.model.keep_last==true
  local model=self.view.model
  local action=model:resolve_browser_action(model.custom_fx_browser_action)
  local name=action and action.name or (model.custom_fx_browser_action~='' and model.custom_fx_browser_action
    or (model.custom_fx_browser_path or ''):match('([^/\\]+)$')) or ''
  name=name:gsub('[|<>!#%c]','/') -- action names are text, not gfx menu syntax
  local picker='Choose browser action...'..(name~='' and ' ('..name..')' or '')
  local startup_path=self.r.GetResourcePath()..'/Scripts/__startup.lua'
  local startup_content,startup_err=Startup.read(startup_path)
  local startup,marker_err=Startup.present(startup_content or '')
  if startup_err or marker_err then self.view:note(startup_err or marker_err) end
  local choice=self.g.showmenu(((d&1)~=0 and '!' or '')..'Dock Just the Strip|'..(out and '!' or '')..'Show output strip|'..(show_ip and '!' or '')..'Show item properties|'..(hide_ip and '!' or '')..'Hide item properties when nothing selected||Load theme...|'..(self.following and '!' or '').."Follow REAPER's theme|"..(full and '!' or '')..'Try full theme artwork (experimental)|'..(smart and '!' or '')..'Use FTC Smart-freeze|'..(model.custom_fx_browser and '!' or '')..'Use custom FX browser|'..picker..'|'..(model.custom_fx_browser_toggle and '!' or '')..'Use script toggle as running/closed (optional)|'..(keep and '!' or '')..'Show last selected track when none is selected|'..(esc and '!' or '')..'Escape closes Just the Strip|'..(model.gang and '!' or '')..'Edit all selected tracks together|Close Just the Strip||'..(self.view.options.show_notes~=false and '!' or '')..'Show notes|>Notes source|'..(self.view.options.notes_source~='tk' and '!' or '')..'SWS|<'..(self.view.options.notes_source=='tk' and '!' or '')..'TK Notes and Workbench|'..(startup and '!' or '')..'Run on REAPER startup')
  if choice==1 then
    local nextdock=(d&1)~=0 and (d&(~1)) or (d|1)
    self.g.dock(nextdock);self:put('dock',nextdock,true);self.view:clear_drag()
  elseif choice==2 then self:set_output(not out)
  elseif choice==3 then self:set_show_item_props(not show_ip)
  elseif choice==4 then self:set_hide_item_props_empty(not hide_ip)
  elseif choice==5 then self:choose_theme()
  elseif choice==6 then self:follow()
  elseif choice==7 then
    self.view.options.full_theme_artwork=not full;self.view:clear_drag()
    -- Swap between the borrowed look and the theme's own artwork; a recognised theme is left alone.
    local t=self.theme and (self.theme.borrowed or self.theme.layout=='generic' and not self.theme.full_art) and Theme.resolve(self.theme_path,self:env())
    if t then self:apply(t,self.theme_path);self:live_params() end
  elseif choice==8 then self:set_smart_freeze(not smart)
  elseif choice==9 then self:set_custom_fx_browser(not model.custom_fx_browser)
  elseif choice==10 then self:choose_browser_action()
  elseif choice==11 then self:set_browser_toggle(not model.custom_fx_browser_toggle)
  elseif choice==12 then self:set_keep_last_track(not keep)
  elseif choice==13 then self:set_escape_closes(not esc)
  elseif choice==14 then self:set_gang(not model.gang)
  elseif choice==15 then self:stop()
  elseif choice==16 then self:set_show_notes(self.view.options.show_notes==false)
  elseif choice==17 then self:set_notes_source('sws')
  elseif choice==18 then self:set_notes_source('tk')
  elseif choice==19 then
    local _,message=Startup.toggle(startup_path,self.entry);self.view:note(message)
  end
end
function M:set_show_notes(on)
  self.view.notes:finish(true)
  self.view.options.show_notes=on==true;self:put('show_notes',on and '1' or '0',true)
end
function M:set_notes_source(source)
  if source~='sws' and source~='tk' then return end
  self.view.notes:finish(true)
  self.view.options.notes_source=source;self:put('notes_source',source,true)
end
function M:set_output(on)
  self.view.options.output_strip=on;self:put('output_strip',on and '1' or '0',true)
end
function M:set_show_item_props(on)
  on=on==true;self.view.options.show_item_props=on;self:put('show_item_props',on and '1' or '0',true)
end
function M:set_hide_item_props_empty(on)
  on=on==true;self.view.options.hide_item_props_empty=on;self:put('hide_item_props_empty',on and '1' or '0',true)
end
function M:set_smart_freeze(on)
  on=on==true;self.view.options.smart_freeze=on;self:put('smart_freeze',on and '1' or '0',true)
end
-- Off unless chosen: with no track selected the strip shows "Select a track", as it always has.
function M:set_keep_last_track(on)
  on=on==true;self.view.model.keep_last=on;self:put('keep_last_track',on and '1' or '0',true)
end
-- Off unless chosen: an edit on the inspected strip then also reaches the other selected tracks, as in REAPER's mixer.
function M:set_gang(on)
  on=on==true;self.view.model.gang=on;self.view:clear_drag();self:put('gang_selected',on and '1' or '0',true)
end
-- Off unless chosen: Escape is easy to hit by accident while the Inspector has keyboard focus.
function M:set_escape_closes(on)
  on=on==true;self.escape_closes=on;self:put('escape_closes',on and '1' or '0',true)
end
function M:set_custom_fx_browser(on)
  local model=self.view.model
  model.custom_fx_browser=on==true;model.pending_add=nil;model.pending_replace=nil
  self:put('custom_fx_browser',on==true and '1' or '0',true)
end
function M:set_browser_toggle(on)
  local model=self.view.model
  model.custom_fx_browser_toggle=on==true;model.pending_add=nil;model.pending_replace=nil
  self:put('custom_fx_browser_toggle',on==true and '1' or '0',true)
end
function M:finish_browser_picker()
  local prompt=self.browser_picker;if not prompt then return true end
  self.browser_picker=nil -- release once, including when the native finish call throws
  local ok=pcall(prompt,-1,0,0)
  if not ok then
    self.browser_picker_failed=true -- native ownership is uncertain: do not open another session
    if self.view then self.view.options.status='Could not finish the Actions-window chooser; close it manually.' end
  end
  return ok
end
function M:choose_browser_action()
  if self.closed or self.browser_picker then return end
  if self.browser_picker_failed then return end
  local r=self.r;local model=self.view.model
  if not r.PromptForAction or not r.ReverseNamedCommandLookup or not r.NamedCommandLookup
      or not r.SectionFromUniqueID or not r.kbd_getTextFromCmd then
    self.view.options.status='Actions-window chooser unavailable; browser choice unchanged.';return
  end
  local action=model:resolve_browser_action(model.custom_fx_browser_action)
  self.browser_picker=r.PromptForAction
  local ok,result=pcall(self.browser_picker,1,action and action.command or 0,0)
  if not ok or result==-1 then
    self:finish_browser_picker();self.view.options.status='Actions-window chooser unavailable; browser choice unchanged.'
  end
end
function M:poll_browser_picker()
  if not self.browser_picker then return end
  local ok,cmd=pcall(self.browser_picker,0,0,0)
  if ok and cmd==0 then return end
  if not self:finish_browser_picker() then return end
  if ok and cmd==-1 then return end
  local model=self.view.model
  local action=ok and model:action_identity(cmd)
  if not action then self.view.options.status='Action unavailable; browser choice unchanged.';return end
  if action.id~=model.custom_fx_browser_action then self:set_browser_toggle(false) end
  model.custom_fx_browser_action=action.id;self:put('custom_fx_browser_action',action.id,true)
  model.custom_fx_browser_path='';self:put('custom_fx_browser_path','',true)
  self:set_custom_fx_browser(true);self.view.options.status=''
end
-- One-time upgrade. An explicit new disabled choice wins over any old TK preference.
function M:restore_browser()
  local model=self.view.model
  if self:get('custom_fx_browser_migrated')~='1' then
    if self:get('custom_fx_browser')=='' and self:get('custom_fx_browser_path')==''
        and self:get('custom_fx_browser_action')=='' then
      local old=self:get('tk_fx_browser')
      if old=='main' or old=='mini' then
        local path=model:tk_script_path(old)
        if path then self:put('custom_fx_browser_path',path,true) end
        self:put('custom_fx_browser','1',true)
      end
    end
    self:put('custom_fx_browser_migrated','1',true)
  end
  model.custom_fx_browser=self:get('custom_fx_browser')=='1'
  model.custom_fx_browser_path=self:get('custom_fx_browser_path')
  model.custom_fx_browser_toggle=self:get('custom_fx_browser_toggle')=='1'
  if self:get('custom_fx_browser_action_migrated')~='1' then
    if self:get('custom_fx_browser_action')=='' and model:browser_script_valid(model.custom_fx_browser_path) then
      local cmd=model:script_command(model.custom_fx_browser_path,true)
      local action=model:action_identity(cmd)
      if action then self:put('custom_fx_browser_action',action.id,true) end
    end
    self:put('custom_fx_browser_action_migrated','1',true)
  end
  model.custom_fx_browser_action=self:get('custom_fx_browser_action')
end
function M:start()
  -- Direct/CLI duplicates ask the exact incumbent to stop; never steal its registry.
  local incumbent=self:get('owner')
  if incumbent~='' then self:put('stop',incumbent);self.r.defer(function() end);return false end
  self.owner=tostring(self.r.time_precise())..':'..tostring(self)
  self:put('owner',self.owner);self:put('stop','');self.r.atexit(function() self:stop() end)
  if self.r.set_action_options then self.r.set_action_options(1) end
  self.r.defer(function() end) -- suppress REAPER automatic undo on every entry/exit path
  self:migrate()
  -- No saved choice means "use whatever theme REAPER is using", and keep up when it changes.
  -- ('theme_choice', not the 'theme' key of 0.3 and earlier, which was saved without the user choosing.)
  local saved=self:get('theme_choice');local err
  self.following=saved=='';self.theme_path=self.following and self:current() or saved;self.followed=self.theme_path
  if self.theme_path=='' then err='REAPER did not report its theme; use Load theme...'
  else self.theme,err=Theme.resolve(self.theme_path,self:env()) end
  self.g.ext_retina=1
  local w=clamp(tonumber(self:get('width')) or 170,128,800)
  local h=clamp(tonumber(self:get('height')) or 700,430,1800)
  local d=math.floor(tonumber(self:get('dock')) or 0)
  self.g.init('Just the Strip',w,h,d)
  local saved_fmt=self:get('item_time_fmt')
  self.view=View.new(self.r,self.g,Model.new(self.r),self.theme,{
    load_theme=function() self:choose_theme() end,menu=function() self:menu() end,status=err or '',
    output_strip=self:get('output_strip')~='0',set_output=function(on) self:set_output(on) end,
    show_item_props=self:get('show_item_props')~='0',
    show_notes=self:get('show_notes')~='0',notes_source=self:get('notes_source')=='tk' and 'tk' or 'sws',
    notes_collapsed=self:get('notes_collapsed')=='1',notes_out_collapsed=self:get('notes_out_collapsed')=='1',
    on_notes_collapse=function(side,on) self:put(side=='right' and 'notes_out_collapsed' or 'notes_collapsed',on and '1' or '0',true) end,
    hide_item_props_empty=self:get('hide_item_props_empty')=='1',
    sections={
      item=self:get('item_sec_item')=='1',
      take=self:get('item_sec_take')=='1',
      pitch=self:get('item_sec_pitch')=='1',
      source=self:get('item_sec_source')=='1',
    },
    on_section_change=function(k,on) self:put('item_sec_'..k,on and '1' or '0',true) end,
    time_fmt=saved_fmt~='' and saved_fmt or 'time',
    on_time_fmt_change=function(fmt) self:put('item_time_fmt',fmt,true) end,
    smart_freeze=self:get('smart_freeze')=='1',set_smart_freeze=function(on) self:set_smart_freeze(on) end})
  self:restore_browser()
  self.view.model.keep_last=self:get('keep_last_track')=='1'
  self.view.model.gang=self:get('gang_selected')=='1'
  self.escape_closes=self:get('escape_closes')=='1'
  self:put('error',err or '');self:receipt('running');return true
end
function M:frame()
  if self.closed then return false end
  if not self:owned() then self:stop();return false end
  if self.following and self.frames%30==0 then -- about once a second: has REAPER switched theme?
    if self:current()~=self.followed then self:follow() end
    self:live_params()
  end
  local key=self.g.getchar()
  local consumed=key>=0 and self.view.notes:key(key,self.g.mouse_cap or 0)
  if key<0 or (key==27 and self.escape_closes and not consumed) or self:get('stop')==self.owner then self:stop();return false end
  self:poll_browser_picker()
  self.view:frame();self.frames=self.frames+1
  if not self.closed then self:receipt('running') end
  return not self.closed
end
function M:run()
  local function tick()
    local ok,again=xpcall(function() return self:frame() end,debug.traceback)
    if not ok then
      self:put('error',again);self:stop('error')
      if self.r.ShowConsoleMsg then self.r.ShowConsoleMsg('Just the Strip: '..again..'\n') end
    elseif again then self.r.defer(tick) end
  end
  local ok,started=xpcall(function() return self:start() end,debug.traceback)
  if not ok then self:put('error',started);self:stop('error');error(started) end
  if started then self.r.defer(tick) end
end
return M
