local here=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])') or './'
local Notes=dofile(here..'notes_store.lua')
local M = {}; M.__index=M
function M.new(host) return setmetatable({r=host,epoch=0},M) end
function M:context()
  local r=self.r;local p=r.EnumProjects(-1,'')
  local t=r.GetSelectedTrack2(p,0,false)
  if t and not r.ValidatePtr2(p,t,'MediaTrack*') then t=nil end
  local guid=t and r.GetTrackGUID(t) or nil
  if t then self.last={project=p,track=t,guid=guid} end
  -- Optional: with no track selected, keep showing the last one that was. self.held marks that state, in which
  -- anything REAPER does to "the selected tracks" (freeze, slot actions) would miss the track on show.
  self.held=false
  if not t and self.keep_last then
    t,guid=self:last_track(p)
    self.held=t~=nil
  end
  if p~=self.project or t~=self.track or guid~=self.guid then
    self.project,self.track,self.guid=p,t,guid;self.epoch=self.epoch+1
  end
  return p,t,guid
end
-- The mixer shows "Kontakt 8", not "VST3i: Kontakt 8 (Native Instruments)". A user-renamed
-- FX has no type prefix and is left exactly as typed.
function M.fx_label(name)
  local short,n=tostring(name):gsub('^%u%w*: ','')
  if n>0 then
    while true do
      local cut,c=short:gsub('%s*%b()%s*$','')
      if c==0 or cut=='' then break end
      short=cut
    end
  end
  return short
end
-- A send's destination track. REAPER hands scripts a track pointer here; if a build returns a bare
-- number instead, SWS's accessor is used when present.
function M:send_dest(t,i)
  local r=self.r
  local dest=r.GetTrackSendInfo_Value(t,0,i,'P_DESTTRACK')
  if type(dest)=='number' and r.BR_GetMediaTrackSendInfo_Track then dest=r.BR_GetMediaTrackSendInfo_Track(t,0,i,1) end
  return dest
end
function M:is_track(project,track)
  if track==nil or type(track)=='number' then return false end
  local ok,valid=pcall(self.r.ValidatePtr2,project,track,'MediaTrack*')
  return ok and valid==true
end
-- The remembered track, only while it still exists in this project as the same track.
function M:last_track(p)
  local last=self.last
  if not last or last.project~=p then return nil end
  if not self:is_track(p,last.track) or self.r.GetTrackGUID(last.track)~=last.guid then
    self.last=nil;return nil
  end
  return last.track,last.guid
end
function M:snapshot()
  local p,t,guid=self:context();if not t then return nil end
  local s=self:read(p,t,guid)
  s.held=self.held;return s
end
-- Snapshot of the track an inspected track feeds (master, parent folder or a send destination).
-- It is only valid while its owner is still the inspected track and the destination still exists.
function M:output_snapshot(owner,track)
  local r=self.r
  if not owner or track==owner.track or not self:is_track(owner.project,track) then return nil end
  local s=self:read(owner.project,track,r.GetTrackGUID(track))
  s.owner=owner;return s
end
local FX_EMPTY_SLOTS_CMD=40147 -- REAPER 7.75+: "Options: Allow empty slots in TCP/MCP FX lists"
function M:fx_empty_slots_state()
  local r=self.r
  if not r.GetToggleCommandStateEx then return false,false end
  local st=r.GetToggleCommandStateEx(0,FX_EMPTY_SLOTS_CMD)
  return st==1,st>=0
end
function M:fx_slot(t,idx)
  local r=self.r
  if r.TrackFX_GetNamedConfigParm then
    local ok,v=r.TrackFX_GetNamedConfigParm(t,idx,'chain_index_to_slot')
    local n=ok and tonumber(v) or nil
    if n then return math.floor(n) end
  end
  return idx
end
function M:set_slot_hint(t,idx,slot)
  if self.r.TrackFX_SetNamedConfigParm then
    self.r.TrackFX_SetNamedConfigParm(t,idx,'slot_hint',tostring(slot))
  end
end
-- Pin every other FX on `t` to its current effective slot so removing or moving one leaves its slot empty.
function M:pin_fx_slots(t,skip_idx)
  local r=self.r
  if not r.TrackFX_SetNamedConfigParm then return end
  local slots,n={},r.TrackFX_GetCount(t)
  for i=0,n-1 do if i~=skip_idx then slots[i]=self:fx_slot(t,i) end end
  for i=0,n-1 do if slots[i]~=nil then r.TrackFX_SetNamedConfigParm(t,i,'slot_hint',tostring(slots[i])) end end
end
function M:chain_index_for_slot(t,target_slot,skip_idx)
  local r=self.r;local pos=0
  for i=0,r.TrackFX_GetCount(t)-1 do
    if i~=skip_idx and self:fx_slot(t,i)<target_slot then pos=pos+1 end
  end
  return pos
end
function M:toggle_fx_empty_slots(token)
  local r=self.r
  if not self:valid(token) or not r.Main_OnCommandEx then return false end
  r.Main_OnCommandEx(FX_EMPTY_SLOTS_CMD,0,token.project);return true
end
function M:read(p,t,guid)
  local r=self.r;local _,name=r.GetTrackName(t)
  local s={project=p,track=t,guid=guid,epoch=self.epoch,name=name,color=r.GetTrackColor(t),fx={},fx_slots={},sends={},peaks={}}
  s.master=r.GetMasterTrack~=nil and r.GetMasterTrack(p)==t
  s.parent=not s.master and r.GetParentTrack and r.GetParentTrack(t) or nil
  for _,k in ipairs({'D_VOL','D_PAN','D_WIDTH','D_DUALPANL','D_DUALPANR','D_PANLAW','B_MUTE','I_SOLO','B_PHASE','I_RECARM','I_RECMON','IP_TRACKNUMBER','I_RECINPUT',
    'I_NCHAN','I_PANMODE','I_AUTOMODE','I_FXEN','I_RECMODE','B_MAINSEND','I_MIDIHWOUT','B_SOLO_DEFEAT','I_RECMONITEMS'}) do
    s[k]=r.GetMediaTrackInfo_Value(t,k)
  end
  local empty_slots,empty_avail=self:fx_empty_slots_state()
  s.fx_empty_slots=empty_slots;s.fx_empty_slots_avail=empty_avail
  local max_slot=-1
  for i=0,r.TrackFX_GetCount(t)-1 do
    local _,n=r.TrackFX_GetFXName(t,i,'')
    local slot=empty_slots and self:fx_slot(t,i) or i
    if slot<=max_slot then slot=max_slot+1 end
    local fx={index=i,slot=slot,guid=r.TrackFX_GetFXGUID(t,i),name=n,label=M.fx_label(n),
      enabled=r.TrackFX_GetEnabled(t,i),offline=r.TrackFX_GetOffline(t,i)}
    s.fx[#s.fx+1]=fx;s.fx_slots[slot+1]=fx
    max_slot=slot
  end
  s.fx_slot_count=max_slot+1
  -- Rack order follows the mixer: hardware outputs, the MIDI hardware output, then track sends.
  local hw=r.GetTrackNumSends(t,1)
  for i=0,hw-1 do
    local _,n=r.GetTrackSendName(t,i,'')
    s.sends[#s.sends+1]={kind='hw',index=i,name=n,volume=r.GetTrackSendInfo_Value(t,1,i,'D_VOL'),
      mute=r.GetTrackSendInfo_Value(t,1,i,'B_MUTE')~=0}
  end
  if not s.master and s.I_MIDIHWOUT>=0 and r.GetMIDIOutputName then
    local ok,n=r.GetMIDIOutputName((math.floor(s.I_MIDIHWOUT)>>5)&31,'')
    s.sends[#s.sends+1]={kind='midi',name=ok and n~='' and n or 'MIDI output'}
  end
  for i=0,r.GetTrackNumSends(t,0)-1 do
    local _,n=r.GetTrackSendName(t,hw+i,'')
    local dest=self:send_dest(t,i)
    local dest_num=dest and self:is_track(p,dest) and math.floor(r.GetMediaTrackInfo_Value(dest,'IP_TRACKNUMBER') or 0) or nil
    s.sends[#s.sends+1]={kind='send',index=i,name=n,dest=dest,dest_num=dest_num,
      color=dest_num and r.GetTrackColor(dest) or nil, -- (the destination's colour: the level bar in the send's cell)
      volume=r.GetTrackSendInfo_Value(t,0,i,'D_VOL'),mute=r.GetTrackSendInfo_Value(t,0,i,'B_MUTE')~=0}
  end
  s.freeze=math.floor(r.GetMediaTrackInfo_Value(t,'I_FREEZECOUNT') or 0) -- how many freezes the track holds (0: not frozen)
  s.receives=r.GetTrackNumSends(t,-1)
  s.anysolo=r.AnyTrackSolo~=nil and r.AnyTrackSolo(p) and true or false -- some track is soloed: a track that is not is silenced by it (REAPER marks the meter)
  s.recfx=r.TrackFX_GetRecCount and r.TrackFX_GetRecCount(t) or 0
  s.peaks={r.Track_GetPeakInfo(t,0),r.Track_GetPeakInfo(t,1)}
  if s.master then -- the master meter's loudness readout and the master mono switch
    s.loudness=r.Track_GetPeakInfo(t,1024);s.vumode=r.GetMediaTrackInfo_Value(t,'I_VUMODE')
    s.mono=r.GetToggleCommandStateEx~=nil and r.GetToggleCommandStateEx(0,40917)==1
  end
  return s
end
-- Notes are captured edits, not selected-track gestures: selection can change, but
-- the project must still be current and the captured track pointer/GUID must agree.
function M:notes_valid(target)
  return target and self.r.EnumProjects(-1,'')==target.project
    and self:is_track(target.project,target.track) and self.r.GetTrackGUID(target.track)==target.guid
    and (self.r.GetMasterTrack(target.project)==target.track)==target.master
end
function M:read_notes(token,source,index,raw,hint)
  local target={project=token.project,track=token.track,guid=token.guid,master=token.master==true}
  return Notes.read(self.r,target,source,index,raw,hint)
end
function M:notes_raw(token,source) return Notes.raw(self.r,token,source) end
function M:commit_notes(note,text)
  if not note or not self:notes_valid(note.target) then return false,'Notes target changed or vanished; edit discarded' end
  local ok,payload,why=pcall(Notes.prepare,self.r,note,text)
  if not ok then return false,'Could not prepare notes: '..tostring(payload) end
  if why then return false,why end
  if payload==nil then return true end -- unchanged edits never open Undo
  if not self:notes_valid(note.target) then return false,'Notes target changed or vanished; edit discarded' end
  local r,t=self.r,note.target
  local written,err=self:edit(t,'Edit notes',function()
    if note.source=='tk' then
      if t.master then return r.SetProjExtState(t.project,Notes.NAMESPACE,Notes.KEY,payload)>0 end
      return r.GetSetMediaTrackInfo_String(t.track,'P_EXT:'..Notes.NAMESPACE,payload,true)
    elseif t.master then r.GetSetProjectNotes(t.project,true,payload)
    else r.NF_SetSWSTrackNotes(t.track,payload) end
    return true
  end)
  if not written then return false,'Could not save notes: '..tostring(err or 'setter refused') end
  return true
end
local MAX_GAIN=10^(12/20)
local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
function M.volume_mapping(r)
  if type(r.DB2SLIDER)=='function' and type(r.SLIDER2DB)=='function' then
    local lo,hi=r.DB2SLIDER(-150),r.DB2SLIDER(12)
    if hi>lo then
      return {
        native=true,
        to_gain=function(p) p=clamp(p,0,1);return p==0 and 0 or 10^(r.SLIDER2DB(lo+p*(hi-lo))/20) end,
        to_position=function(g) return g<=0 and 0 or clamp((r.DB2SLIDER(20*math.log(g,10))-lo)/(hi-lo),0,1) end
      }
    end
  end
  return {native=false,to_gain=function(p) return MAX_GAIN*clamp(p,0,1)^3 end,
    to_position=function(g) return clamp(g/MAX_GAIN,0,1)^(1/3) end}
end
function M:valid(token)
  if not token then return false end
  if token.owner then
    local r=self.r
    return self:valid(token.owner) and self:is_track(token.project,token.track) and r.GetTrackGUID(token.track)==token.guid
  end
  local p,t,g=self:context()
  return t~=nil and p==token.project and t==token.track and g==token.guid and self.epoch==token.epoch
end
-- Continuous controls write live, then notify once. Never leave a native undo block open
-- across deferred frames: it would also swallow unrelated REAPER actions.
-- Undo_OnStateChangeEx2's TRACKCFG (1) includes track/master gain, pan and routing.
function M:begin_drag(token,label)
  self:end_drag()
  if not self:valid(token) then return nil end
  local edit={token=token,label=label}
  self.drag_edit=edit;return edit
end
function M:end_drag(edit)
  edit=edit or self.drag_edit
  if not edit or self.drag_edit~=edit then return end
  self.drag_edit=nil
  if not edit.changed then return end
  -- A switched-away project may still be open; a closed project pointer must not be used.
  local r=self.r;local i=0
  while true do
    local p=r.EnumProjects(i,'')
    if not p then return end
    if p==edit.token.project then
      r.Undo_OnStateChangeEx2(p,'Just the Strip: '..edit.label,1,-1);return
    end
    i=i+1
  end
end
-- Discrete edits keep their complete project-scoped block. Only an explicitly captured
-- continuous control can defer its notification; typed/reset/button edits never join it.
function M:edit(token,label,fn,drag,changed)
  local r=self.r
  if drag then
    if drag~=self.drag_edit or drag.token~=token or drag.label~=label then return false end
    local ok,result=pcall(fn)
    local read_ok,did_change=pcall(changed)
    drag.changed=drag.changed or not read_ok or did_change
    if not ok or result==false then self:end_drag(drag) end
    if not ok then return false,result end
    if result~=false then r.TrackList_AdjustWindows(false);r.UpdateArrange() end
    return result~=false
  end
  self:end_drag()
  r.Undo_BeginBlock2(token.project)
  local ok,result=pcall(fn)
  r.Undo_EndBlock2(token.project,'Just the Strip: '..label,-1)
  if not ok then return false,result end
  if result~=false then r.TrackList_AdjustWindows(false);r.UpdateArrange() end
  return result~=false
end
local bounds={D_VOL={0,MAX_GAIN},D_PAN={-1,1},D_PANLAW={-1,2.5},I_PANMODE={-1,6},B_MUTE={0,1},I_SOLO={0,2},B_SOLO_DEFEAT={0,1},I_RECMONITEMS={0,1},B_PHASE={0,1},I_RECARM={0,1},I_RECMON={0,2},
  I_FXEN={0,1},B_MAINSEND={0,1},I_AUTOMODE={0,5},I_RECMODE={0,16},I_RECINPUT={-1,8191}}
local pan={D_PAN=true,D_WIDTH=true,D_DUALPANL=true,D_DUALPANR=true}
for k in pairs(pan) do bounds[k]={-1,1} end
-- Whether `key` can be written on a track in pan mode `mode` (a pan control only exists in its own mode).
local function pan_allowed(key,mode)
  if key=='D_PAN' then return mode~=6 end
  if key=='D_WIDTH' then return mode==5 end
  if key=='D_DUALPANL' or key=='D_DUALPANR' then return mode==6 end
  return true
end
local function fit(key,value)
  value=clamp(value,bounds[key][1],bounds[key][2])
  if key~='D_VOL' and key~='D_PANLAW' and not pan[key] then value=math.floor(value) end
  return value
end
-- Optional (self.gang, off unless chosen): the other selected tracks, which then take the inspected strip's edits too.
-- Never for the output strip, nor for a track kept on show while nothing is selected.
function M:followers(token)
  local r,out=self.r,{}
  if not self.gang or token.owner or self.held or not r.CountSelectedTracks then return out end
  for i=0,r.CountSelectedTracks(token.project)-1 do
    local t=r.GetSelectedTrack(token.project,i)
    if t and t~=token.track and self:is_track(token.project,t) then out[#out+1]=t end
  end
  return out
end
-- Taken when a fader or pan drag starts: where the dragged control and each follower's stood. The drag then moves the
-- followers by the same amount (decibels for volume, pan units for the pans) from there, so their offsets survive even a
-- pass through -inf. Its list is the drag's whole company (empty when nobody follows): a track selected later does not
-- join, and one deselected meanwhile drops out.
function M:gang_start(token,key)
  local r,list=self.r,{}
  if key~='D_VOL' and not pan[key] then return nil end
  for _,t in ipairs(self:followers(token)) do
    list[#list+1]={track=t,guid=r.GetTrackGUID(t),initial=r.GetMediaTrackInfo_Value(t,key)}
  end
  return {key=key,lead=r.GetMediaTrackInfo_Value(token.track,key),list=list}
end
-- What a follower gets for the inspected track's new `value`: the same move from where it stood (a drag), else the same
-- value. Nil: left as it is (a fader dragged up from -inf has no amount in decibels to pass on).
local function follow_value(key,value,gang,f)
  if not gang then return value end
  if key~='D_VOL' then return f.initial+(value-gang.lead) end
  if gang.lead>0 then
    if value==gang.lead then return f.initial end -- no-movement must not round a follower's gain
    return f.initial*value/gang.lead
  end
  return nil
end
-- `gang` is M:gang_start's result while dragging; without it the other selected tracks (when the option is on) get the same value.
function M:set(token,key,value,gang,drag)
  if not bounds[key] or type(value)~='number' or value~=value or math.abs(value)==math.huge or not self:valid(token) then return false end
  local r=self.r
  if pan[key] then
    local mode=r.GetMediaTrackInfo_Value(token.track,'I_PANMODE')
    if mode~=token.I_PANMODE or not pan_allowed(key,mode) then return false end
  end
  value=fit(key,value)
  local writes={}
  if r.GetMediaTrackInfo_Value(token.track,key)~=value then writes[1]={token.track,value} end
  if gang and gang.key~=key then gang=nil end
  local selected,others={},{}
  for _,t in ipairs(self:followers(token)) do
    selected[t]=true
    if not gang then others[#others+1]={track=t} end
  end
  if gang then others=gang.list end
  for _,f in ipairs(others) do
    local t=f.track
    local same=selected[t] and (not f.guid or r.GetTrackGUID(t)==f.guid)
    if same and (not pan[key] or pan_allowed(key,r.GetMediaTrackInfo_Value(t,'I_PANMODE'))) then
      local v=follow_value(key,value,gang,f)
      if v~=nil then v=fit(key,v) end
      if v~=nil and r.GetMediaTrackInfo_Value(t,key)~=v then writes[#writes+1]={t,v} end
    end
  end
  if #writes==0 then return true end
  if drag then for _,w in ipairs(writes) do w[3]=r.GetMediaTrackInfo_Value(w[1],key) end end
  return self:edit(token,key,function()
    local ok=true
    for _,w in ipairs(writes) do ok=r.SetMediaTrackInfo_Value(w[1],key,w[2]) and ok end
    return ok
  end,drag,function()
    for _,w in ipairs(writes) do if r.GetMediaTrackInfo_Value(w[1],key)~=w[3] then return true end end
    return false
  end)
end
local toggles={B_MUTE=true,I_SOLO=true,B_PHASE=true,I_RECARM=true,I_RECMON=true,I_FXEN=true,B_MAINSEND=true,B_SOLO_DEFEAT=true,I_RECMONITEMS=true}
function M:toggle(token,key)
  if not self:valid(token) or not toggles[key] then return false end
  local v=self.r.GetMediaTrackInfo_Value(token.track,key)
  return self:set(token,key,key=='I_RECMON' and (v+1)%3 or (v==0 and 1 or 0))
end
-- The mute and solo buttons' menu entries that reach other tracks, in one undo step: 'only' (this track on, every other
-- off), 'others' (this track off, every other on) and 'clear' (all off). The master is not among them.
function M:exclusive(token,key,mode)
  if (key~='B_MUTE' and key~='I_SOLO') or not self:valid(token) or token.master then return false end
  local r=self.r
  local this,rest
  if mode=='only' then this,rest=1,0 elseif mode=='others' then this,rest=0,1 elseif mode=='clear' then this,rest=0,0 else return false end
  local writes={}
  for i=0,r.CountTracks(token.project)-1 do
    local t=r.GetTrack(token.project,i)
    local now=t and r.GetMediaTrackInfo_Value(t,key)
    local want=t==token.track and this or rest
    -- (a track that is already soloed keeps its kind of solo)
    if t and (now~=0)~=(want~=0) then writes[#writes+1]={t,want} end
  end
  if #writes==0 then return true end
  return self:edit(token,key,function()
    for _,w in ipairs(writes) do r.SetMediaTrackInfo_Value(w[1],key,w[2]) end
  end)
end
-- One of REAPER's own context menus for the inspected track ('track_panel', 'track_input', 'track_routing'), at the pointer.
-- Only for the selected track on show: those menus' entries may act on the selection, which the output strip's track and a
-- track kept on show are not part of. False: the caller shows its own menu instead.
function M:native_menu(token,name)
  local r=self.r
  if not r.ShowPopupMenu or not r.GetMousePosition or not self:valid(token) or token.owner or token.master or self.held then return false end
  local x,y=r.GetMousePosition()
  r.ShowPopupMenu(name,math.floor(x or 0),math.floor(y or 0),nil,token.track)
  return true
end
-- "Master track: Toggle stereo/mono (L+R)", the action behind the mixer's master mono button.
function M:master_mono(token)
  local r=self.r
  if not self:valid(token) or not token.master or not r.Main_OnCommandEx then return false end
  r.Main_OnCommandEx(40917,0,token.project);return true
end
-- Same guard as every other write, under the name the freeze code reads best with.
function M:verify(token) return self:valid(token) end
-- FeedTheCat's Smart-freeze scripts are found through REAPER's own action list (reaper-kb.ini is only read, never
-- written): a SCR line names the script's path, and "_" + its RS id resolves to the session's command id.
local FTC={tracks='smart-freeze selected tracks.lua',settings='smart-freeze settings.lua'}
function M:ftc_command(which) return self:script_command(FTC[which]) end
local function absolute_path(path)
  return path:sub(1,1)=='/' or path:match('^%a:[/\\]')~=nil or path:match('^\\\\')~=nil
end
function M:script_command(tail,exact,named)
  local r=self.r
  if not tail or not r.GetResourcePath or not r.NamedCommandLookup then return nil end
  local f=io.open(r.GetResourcePath()..'/reaper-kb.ini','rb');if not f then return nil end
  local id,found
  for line in f:lines() do
    local section,rs,path=line:match('^SCR%s+%d+%s+(%d+)%s+(RS%x+)%s+"[^"]*"%s+"([^"]*)"')
    if not rs then section,rs,path=line:match('^SCR%s+%d+%s+(%d+)%s+(RS%x+)%s+"[^"]*"%s+(%S+)') end
    if rs and path then
      local full=absolute_path(path) and path or r.GetResourcePath()..'/Scripts/'..path
      local cmp=path:lower():gsub('\\','/')
      local matches=section=='0' and cmp:sub(-#tail)==tail and (#cmp==#tail or cmp:sub(-#tail-1,-#tail-1)=='/')
      if exact then
        local a,b=full:gsub('\\','/'),tail:gsub('\\','/')
        if r.GetOS and r.GetOS():match('Win') then a,b=a:lower(),b:lower() end
        matches=section=='0' and a==b
      end
      if named then matches=section=='0' and '_'..rs==named end
      if matches then id,found=rs,full;break end
    end
  end
  f:close()
  if not id then return nil end
  local cmd=r.NamedCommandLookup('_'..id)
  return cmd and cmd~=0 and cmd or nil,found
end
-- REAPER's freeze actions work on the selected tracks (the inspected track is the first one); selection is never changed.
local FREEZE={unfreeze=41644,stereo=41223,mono=40901,multi=40877}
function M:freeze_track(token,mode)
  local r=self.r
  if not token or token.master or token.owner or not r.Main_OnCommandEx or not self:verify(token) then return false end
  if self.held then return false,'select' end -- REAPER freezes the selected tracks, and this one is not selected
  local cmd,note=FREEZE[mode],nil
  if mode=='smart' then
    cmd=self:ftc_command('tracks')
    if not cmd then cmd,note=FREEZE.stereo,'fallback' end
  end
  if not cmd then return false end
  r.Main_OnCommandEx(cmd,0,token.project)
  return true,note
end
function M:smart_freeze_settings()
  local r=self.r;local cmd=r.Main_OnCommandEx and self:ftc_command('settings')
  if not cmd then return false end
  r.Main_OnCommandEx(cmd,0,0);return true
end
-- FX slots are addressed by index, so the GUID is rechecked before every use.
function M:fx_ok(token,fx)
  return self:valid(token) and fx~=nil and self.r.TrackFX_GetFXGUID(token.track,fx.index)==fx.guid
end
-- The input (record) FX chain lives at index 0x1000000 of the same track.
function M:open_input_fx(token)
  if not self:valid(token) then return false end
  self.r.TrackFX_Show(token.track,0x1000000,1);return true
end
function M:open_fx(token,fx)
  if not self:fx_ok(token,fx) then return false end
  local r=self.r
  local floating=r.TrackFX_GetFloatingWindow and r.TrackFX_GetFloatingWindow(token.track,fx.index)
  r.TrackFX_Show(token.track,fx.index,floating and 2 or 3);return true
end
function M:fx_chain(token,fx)
  if not self:valid(token) or (fx and not self:fx_ok(token,fx)) then return false end
  self.r.TrackFX_Show(token.track,fx and fx.index or 0,1);return true
end
function M:fx_edit(token,fx,what)
  if not self:fx_ok(token,fx) then return false end
  local r,t,i=self.r,token.track,fx.index
  if what=='bypass' then return self:edit(token,'FX bypass',function() r.TrackFX_SetEnabled(t,i,not r.TrackFX_GetEnabled(t,i)) end) end
  if what=='offline' then return self:edit(token,'FX offline',function() r.TrackFX_SetOffline(t,i,not r.TrackFX_GetOffline(t,i)) end) end
  if what=='delete' then
    local keep_slots=self:fx_empty_slots_state()
    return self:edit(token,'remove FX',function()
      if keep_slots then self:pin_fx_slots(t,i) end
      return r.TrackFX_Delete(t,i)
    end)
  end
  return false
end
function M:fx_parallel(token,fx,mode)
  if not self:fx_ok(token,fx) or not self.r.TrackFX_SetNamedConfigParm then return false end
  return self:edit(token,'FX parallel',function() return self.r.TrackFX_SetNamedConfigParm(token.track,fx.index,'parallel',tostring(mode)) end)
end
-- The name as stored (empty for an unnamed track, which REAPER displays as "Track N").
function M:track_name(token)
  local r=self.r
  if not self:valid(token) or token.master or not r.GetSetMediaTrackInfo_String then return nil end
  local ok,name=r.GetSetMediaTrackInfo_String(token.track,'P_NAME','',false)
  return ok and name or ''
end
function M:rename(token,name)
  if type(name)~='string' or self:track_name(token)==nil then return false end
  return self:edit(token,'rename track',function() return self.r.GetSetMediaTrackInfo_String(token.track,'P_NAME',name,true) end)
end
function M:fx_rename(token,fx,name)
  if not self:fx_ok(token,fx) or type(name)~='string' or not self.r.TrackFX_SetNamedConfigParm then return false end
  return self:edit(token,'rename FX',function() return self.r.TrackFX_SetNamedConfigParm(token.track,fx.index,'renamed_name',name) end)
end
function M:add_container(token,target_slot)
  if not self:valid(token) then return false end
  self.pending_add=nil
  local r=self.r;local slotted=target_slot~=nil and self:fx_empty_slots_state()
  return self:edit(token,'add container',function()
    local idx=r.TrackFX_AddByName(token.track,'Container',false,-1)
    if idx<0 then return false end
    if slotted then
      local slot=math.max(0,math.floor(target_slot))
      local dest=self:chain_index_for_slot(token.track,slot,idx)
      if idx~=dest then r.TrackFX_CopyToTrack(token.track,idx,token.track,dest,true) end
      self:set_slot_hint(token.track,dest,slot)
    end
    return true
  end)
end
-- The Inspector's own FX clipboard (REAPER's is not reachable from scripts). It remembers the
-- source by track pointer and FX GUID and looks the slot up again when pasting.
function M:fx_copy(token,fx,cut)
  if not self:fx_ok(token,fx) then return false end
  self.clip={project=token.project,track=token.track,guid=fx.guid,cut=cut==true};return true
end
function M:fx_paste(token,position,target_slot)
  local c,r=self.clip,self.r
  if not c or not self:valid(token) or c.project~=token.project or not r.ValidatePtr2(c.project,c.track,'MediaTrack*') then return false end
  self.pending_add=nil
  local src
  for i=0,r.TrackFX_GetCount(c.track)-1 do if r.TrackFX_GetFXGUID(c.track,i)==c.guid then src=i;break end end
  if not src then self.clip=nil;return false end
  local slotted=target_slot~=nil and self:fx_empty_slots_state()
  local ok
  if slotted then
    local slot=math.max(0,math.floor(target_slot))
    ok=self:edit(token,c.cut and 'move FX' or 'paste FX',function()
      if c.cut then self:pin_fx_slots(c.track,src) end
      local skip=(c.cut and c.track==token.track) and src or nil
      local dest=self:chain_index_for_slot(token.track,slot,skip)
      if not (c.cut and c.track==token.track and src==dest) then
        r.TrackFX_CopyToTrack(c.track,src,token.track,dest,c.cut)
      end
      self:set_slot_hint(token.track,dest,slot)
    end)
  else
    local dest=math.max(0,math.min(r.TrackFX_GetCount(token.track),math.floor(position or 1e9)))
    local keep_slots=c.cut and self:fx_empty_slots_state()
    ok=self:edit(token,c.cut and 'move FX' or 'paste FX',function()
      if keep_slots then self:pin_fx_slots(c.track,src) end
      r.TrackFX_CopyToTrack(c.track,src,token.track,dest,c.cut)
    end)
  end
  if ok and c.cut then self.clip=nil end
  return ok
end
-- Drag-and-drop of one verified FX: moves (or copies) it into `dst` so that it ends up before the plug-in now at `dest_idx`
-- (0 = first, #FX = last), or directly into empty UI slot `target_slot` when empty FX slots are enabled.
-- Both ends are checked again, and a drop that would change nothing writes nothing (no empty undo block).
function M:fx_move(src,fx,dst,dest_idx,copy,target_slot,insert_slot)
  local r=self.r
  if not self:fx_ok(src,fx) or not self:valid(dst) or src.project~=dst.project then return false end
  copy=copy==true
  if target_slot~=nil then
    if type(target_slot)~='number' or target_slot~=target_slot or target_slot<0 then return false end
    local slot=math.floor(target_slot)
    if not copy and src.track==dst.track and (fx.slot or self:fx_slot(src.track,fx.index))==slot then return false end
    return self:edit(dst,copy and 'copy FX' or 'move FX',function()
      if not copy then self:pin_fx_slots(src.track,fx.index) end
      local skip=(not copy and src.track==dst.track) and fx.index or nil
      local target=self:chain_index_for_slot(dst.track,slot,skip)
      if not (not copy and src.track==dst.track and fx.index==target) then
        r.TrackFX_CopyToTrack(src.track,fx.index,dst.track,target,not copy)
      end
      self:set_slot_hint(dst.track,target,slot)
    end)
  end
  if type(dest_idx)~='number' or dest_idx~=dest_idx then return false end
  local target=math.floor(clamp(dest_idx,0,r.TrackFX_GetCount(dst.track)))
  if not copy and src.track==dst.track then
    if target==fx.index or target==fx.index+1 then return false end -- already there
    if target>fx.index then target=target-1 end                       -- the plug-in leaves its old slot first
  end
  local slotted=self:fx_empty_slots_state()
  return self:edit(dst,copy and 'copy FX' or 'move FX',function()
    if slotted and not copy then self:pin_fx_slots(src.track,fx.index) end
    r.TrackFX_CopyToTrack(src.track,fx.index,dst.track,target,not copy)
    if slotted then self:set_slot_hint(dst.track,target,insert_slot~=nil and insert_slot or -1) end
  end)
end
-- "Slot for selected/all tracks" entries: apply this slot's new state to the same slot elsewhere.
function M:scope(token,all)
  local r,out=self.r,{}
  if all then for i=0,r.CountTracks(token.project)-1 do out[#out+1]=r.GetTrack(token.project,i) end
  else for i=0,r.CountSelectedTracks(token.project)-1 do out[#out+1]=r.GetSelectedTrack(token.project,i) end end
  return out
end
function M:fx_slot_bypass(token,fx,all)
  if not self:fx_ok(token,fx) or (not all and self.held) then return false end
  local r=self.r;local on=not r.TrackFX_GetEnabled(token.track,fx.index)
  local slotted=self:fx_empty_slots_state() and r.TrackFX_GetNamedConfigParm~=nil
  local slot=slotted and (fx.slot or self:fx_slot(token.track,fx.index)) or nil
  return self:edit(token,'bypass FX slot',function()
    for _,t in ipairs(self:scope(token,all)) do
      if slotted then
        local ok,v=r.TrackFX_GetNamedConfigParm(t,slot,'chain_slot_to_index')
        if ok then
          local idx=tonumber(v) -- "empty:x" returns nil, skipping tracks with nothing in this slot
          if idx and idx>=0 then r.TrackFX_SetEnabled(t,math.floor(idx),on) end
        elseif r.TrackFX_GetCount(t)>fx.index then
          r.TrackFX_SetEnabled(t,fx.index,on)
        end
      elseif r.TrackFX_GetCount(t)>fx.index then
        r.TrackFX_SetEnabled(t,fx.index,on)
      end
    end
  end)
end
function M:send_slot_mute(token,send,all)
  if not self:send_ok(token,send) or (not all and self.held) then return false end
  local r=self.r;local mute=send.mute and 0 or 1
  return self:edit(token,'mute send slot',function()
    for _,t in ipairs(self:scope(token,all)) do if r.GetTrackNumSends(t,0)>send.index then r.SetTrackSendInfo_Value(t,0,send.index,'B_MUTE',mute) end end
  end)
end
-- Selects the destination track and scrolls to it; the Inspector then follows the selection.
function M:goto_send_dest(token,send)
  local r=self.r
  if not self:send_ok(token,send) or not self:is_track(token.project,send.dest) then return false end
  r.SetOnlyTrackSelected(send.dest)
  if r.SetMixerScroll then r.SetMixerScroll(send.dest) end
  if r.Main_OnCommandEx then r.Main_OnCommandEx(40913,0,token.project) end -- scroll selected track into view
  return true
end
-- TouristKiller's TK FX Browser or its Mini edition are recognised by the selected script's filename.
-- Each publishes "running", a per-frame "heartbeat" and a "visibility" flag in ExtState; showing
-- a running one is writing that flag, as TK's own toggle actions do. "running" is saved to disk, so the heartbeat is what proves it.
local TKFX={main={'TK_FX_BROWSER','tk_fx_browser.lua'},mini={'TK_FX_BROWSER_MINI','tk_fx_browser mini.lua'}}
function M:tk_script_path(which)
  if not TKFX[which] then return nil end
  local _,path=self:script_command(TKFX[which][2]);return path
end
function M:browser_script_valid(path)
  if type(path)~='string' or path:find('%c') or not absolute_path(path) then return false end
  local ext=path:lower():match('%.([^./\\]+)$')
  if ext~='lua' and ext~='eel' and ext~='py' then return false end
  local f=io.open(path,'rb');if not f then return false end
  local _,err=f:read(0);f:close();return err==nil
end
function M:tk_alive(which)
  local r=self.r;local section=TKFX[which] and TKFX[which][1]
  if not section or not r.GetExtState or r.GetExtState(section,'running')~='true' then return false end
  local beat=tonumber(r.GetExtState(section,'heartbeat'))
  return beat~=nil and r.time_precise~=nil and math.abs(r.time_precise()-beat)<2
end
function M:tk_visible(which)
  return self:tk_alive(which) and self.r.GetExtState(TKFX[which][1],'visibility')~='hidden'
end
-- TK's browser adds to the current project's first selected track (the master when that is selected). It is used only
-- when that is this track; anything else (the output strip, another project tab) keeps REAPER's own browser.
function M:browser_target(token)
  local r=self.r
  if r.EnumProjects(-1)~=token.project then return false end
  local master=r.GetMasterTrack and r.GetMasterTrack(token.project)
  local target=master and r.IsTrackSelected and r.IsTrackSelected(master) and master or r.GetSelectedTrack(token.project,0)
  return target==token.track
end
function M:browser_command(path)
  local r=self.r
  if self.registered_browser and self.registered_browser.path==path then return self.registered_browser.command end
  local cmd=self:script_command(path,true)
  if cmd then return cmd end
  if not r.AddRemoveReaScript then return nil end
  -- Let REAPER own execution and script context; never dofile third-party scripts.
  cmd=r.AddRemoveReaScript(true,0,path,true)
  if type(cmd)~='number' or cmd<=0 then return nil end
  self.registered_browser={path=path,command=cmd};return cmd
end
local function command_number(cmd)
  return type(cmd)=='number' and cmd>0 and cmd<=2147483647 and cmd%1==0
end
-- Names and availability come from REAPER's Main section, never from saved display text.
function M:action_identity(cmd)
  local r=self.r
  if not command_number(cmd) or not r.ReverseNamedCommandLookup or not r.NamedCommandLookup
      or not r.SectionFromUniqueID or not r.kbd_getTextFromCmd then return nil end
  local section=r.SectionFromUniqueID(0);if not section then return nil end
  local name=r.kbd_getTextFromCmd(cmd,section)
  if type(name)~='string' or name=='' or name:find('%c') then return nil end
  local named=r.ReverseNamedCommandLookup(cmd)
  local id
  if named==nil or named=='' then id=string.format('%d',cmd)
  elseif type(named)=='string' and named:sub(1,1)~='_' and not named:find('[%c%s]') then
    id='_'..named;if r.NamedCommandLookup(id)~=cmd then return nil end
  else return nil end
  local path
  if id:sub(1,1)=='_' then local _;_,path=self:script_command('',false,id) end
  return {id=id,command=cmd,name=name,path=path}
end
function M:resolve_browser_action(id)
  if type(id)~='string' or id=='' then return nil end
  local cmd
  if id:sub(1,1)=='_' and #id>1 and not id:find('[%c%s]') and self.r.NamedCommandLookup then cmd=self.r.NamedCommandLookup(id)
  elseif id:match('^[1-9]%d*$') and (#id<10 or (#id==10 and id<='2147483647')) then cmd=tonumber(id) end
  local action=self:action_identity(cmd)
  if action and action.id==id then return action end
end
function M:custom_browser_show(token)
  local r=self.r;local path=self.custom_fx_browser_path
  if not self.custom_fx_browser or not r.Main_OnCommandEx or not self:browser_target(token) then return false end
  local action,cmd
  if self.custom_fx_browser_action~=nil and self.custom_fx_browser_action~='' then
    action=self:resolve_browser_action(self.custom_fx_browser_action)
    if not action then return false end
    path,cmd=action.path,action.command
  else
    -- Legacy path-only choices may register only on this explicit browser-use path, never during restore.
    if not self:browser_script_valid(path) then return false end
    cmd=self:browser_command(path)
  end
  if not cmd or (path and not self:browser_script_valid(path)) then return false end
  local filename=path and path:match('([^/\\]+)$'):lower();local which
  for name,b in pairs(TKFX) do if filename==b[2] then which=name;break end end
  local b=TKFX[which]
  if b and r.GetExtState and r.SetExtState then
    if not self:tk_alive(which) then
      r.Main_OnCommandEx(cmd,0,token.project)
    end
    r.SetExtState(b[1],'visibility','visible',true)
    return which
  end

  -- A toggle may mean an unrelated script option. Only an explicit user opt-in treats it as lifecycle feedback.
  local feedback=self.custom_fx_browser_toggle==true
  local on=feedback and r.GetToggleCommandStateEx and r.GetToggleCommandStateEx(0,cmd)==1
  if not on then r.Main_OnCommandEx(cmd,0,token.project) end
  on=on or (feedback and r.GetToggleCommandStateEx and r.GetToggleCommandStateEx(0,cmd)==1)
  return {command=cmd,feedback=feedback,seen_open=on==true}
end
-- Opens REAPER's "Add FX to track" browser without the FX chain, as a mixer slot click does.
-- The browser (40271, a toggle) targets the last-touched track, so it is only used when that is
-- this track; it is closed first if already open so it re-targets. Otherwise the chain is the
-- fallback: an empty chain brings up its own Add FX window, a populated one returns 'chain'.
function M:add_fx(token)
  if not self:valid(token) then return false end
  local r=self.r
  local custom=self:custom_browser_show(token);if custom then return true,custom end
  if r.Main_OnCommandEx and r.GetLastTouchedTrack and r.GetLastTouchedTrack()==token.track then
    if r.GetToggleCommandStateEx and r.GetToggleCommandStateEx(0,40271)==1 then r.Main_OnCommandEx(40271,0,token.project) end
    r.Main_OnCommandEx(40271,0,token.project);return true
  end
  local n=r.TrackFX_GetCount(token.track)
  r.TrackFX_Show(token.track,math.max(0,n-1),1)
  return true,n>0 and 'chain' or nil
end
-- Replace FX...: opens REAPER's Add FX browser (or chain fallback) and watches for one new plug-in on the same track.
-- As soon as it lands, moves it into the replaced slot and deletes the original plug-in in one Undo block.
function M:pending_browser(p,why)
  p.use_browser=why==nil
  p.tk=type(why)=='string' and TKFX[why] and why or nil
  p.custom=type(why)=='table' and why or nil
  p.browser_path=(p.tk or p.custom) and self.custom_fx_browser_path or nil
  if p.tk or p.custom then
    p.browser_action=self.custom_fx_browser_action
    p.browser_config_path=self.custom_fx_browser_path
    p.browser_toggle=self.custom_fx_browser_toggle
    if p.browser_action and p.browser_action~='' then
      local action=self:resolve_browser_action(p.browser_action)
      p.browser_path=action and action.path
      p.browser_command=action and action.command
    end
  end
  p.seen_open=p.custom and p.custom.seen_open or false
  return p
end
function M:pending_fx_valid(p)
  if not self:valid(p.token) then return false end
  local now=self.r.time_precise and self.r.time_precise() or 0
  if now-p.started>120 then return false end -- zero is a valid start time
  if p.tk or p.custom then
    if not self.custom_fx_browser or self.custom_fx_browser_action~=p.browser_action
        or self.custom_fx_browser_path~=p.browser_config_path
        or self.custom_fx_browser_toggle~=p.browser_toggle or not self:browser_target(p.token) then return false end
    if p.browser_action and p.browser_action~='' then
      local action=self:resolve_browser_action(p.browser_action)
      return action~=nil and action.command==p.browser_command and action.path==p.browser_path
        and (not action.path or self:browser_script_valid(action.path))
    end
  end
  if p.browser_path then
    return self.custom_fx_browser and self.custom_fx_browser_path==p.browser_path
      and self:browser_target(p.token) and self:browser_script_valid(p.browser_path)
  end
  return true
end
local function fx_guids(r,track,count)
  local guids={}
  for i=0,count-1 do local guid=r.TrackFX_GetFXGUID(track,i);if guid then guids[guid]=true end end
  return guids
end
function M:fx_replace_start(token,fx)
  if not self:fx_ok(token,fx) then return false end
  self.pending_add=nil
  local r=self.r
  local p={token=token,old_guid=fx.guid,prev_count=r.TrackFX_GetCount(token.track),
    started=r.time_precise and r.time_precise() or 0}
  p.prev_guids=fx_guids(r,token.track,p.prev_count)
  local ok,why=self:add_fx(token)
  if not ok then return false end
  self.pending_replace=self:pending_browser(p,why)
  return true
end
function M:poll_replace()
  local p=self.pending_replace;if not p then return false end
  local r=self.r
  if not self:pending_fx_valid(p) then self.pending_replace=nil;return false end
  local t=p.token.track;local count=r.TrackFX_GetCount(t);local old_idx
  for i=0,count-1 do if r.TrackFX_GetFXGUID(t,i)==p.old_guid then old_idx=i;break end end
  if not old_idx then self.pending_replace=nil;return false end
  if count>p.prev_count then
    local new_idx=count-1
    for i=count-1,0,-1 do
      local guid=r.TrackFX_GetFXGUID(t,i)
      if guid and not p.prev_guids[guid] then new_idx=i;break end
    end
    local new_guid=r.TrackFX_GetFXGUID(t,new_idx)
    local old_slot=self:fx_empty_slots_state() and self:fx_slot(t,old_idx) or nil
    self.pending_replace=nil
    return self:edit(p.token,'replace FX',function()
      r.TrackFX_CopyToTrack(t,new_idx,t,old_idx,true)
      for i=0,r.TrackFX_GetCount(t)-1 do
        if r.TrackFX_GetFXGUID(t,i)==p.old_guid then r.TrackFX_Delete(t,i);break end
      end
      if old_slot~=nil then
        for i=0,r.TrackFX_GetCount(t)-1 do
          if r.TrackFX_GetFXGUID(t,i)==new_guid then self:set_slot_hint(t,i,old_slot);break end
        end
      end
    end)
  end
  if self:browser_closed(p) then self.pending_replace=nil end
  return false
end
-- A pending add/replace is abandoned once the browser it opened has been seen open and then closed (or hidden).
function M:browser_closed(p)
  local r=self.r;local open
  if p.tk then open=self:tk_visible(p.tk)
  elseif p.custom then
    if not p.custom.feedback or not r.GetToggleCommandStateEx then return false end
    local state=r.GetToggleCommandStateEx(0,p.custom.command)
    if state~=0 and state~=1 then return false end -- NA/lost feedback is not a close signal
    open=state==1
  elseif p.use_browser and r.GetToggleCommandStateEx then open=r.GetToggleCommandStateEx(0,40271)==1
  else return false end
  if open then p.seen_open=true;return false end
  return p.seen_open
end
-- Add FX into a specific empty slot when REAPER's empty FX slots option is enabled.
function M:fx_add_at_slot_start(token,target_slot)
  if not self:valid(token) or type(target_slot)~='number' or target_slot<0 then return false end
  self.pending_replace=nil
  local r=self.r
  local t=token.track;local count=r.TrackFX_GetCount(t);local guids=fx_guids(r,t,count)
  local p={token=token,target_slot=math.floor(target_slot),prev_count=count,prev_guids=guids,
    started=r.time_precise and r.time_precise() or 0}
  local ok,why=self:add_fx(token)
  if not ok then return false end
  self.pending_add=self:pending_browser(p,why)
  return true
end
function M:poll_add()
  local p=self.pending_add;if not p then return false end
  local r=self.r
  if not self:pending_fx_valid(p) then self.pending_add=nil;return false end
  local t=p.token.track;local count=r.TrackFX_GetCount(t)
  if count<p.prev_count then self.pending_add=nil;return false end
  if count>p.prev_count then
    local new_idx=count-1
    for i=count-1,0,-1 do
      local g=r.TrackFX_GetFXGUID(t,i)
      if g and not p.prev_guids[g] then new_idx=i;break end
    end
    self.pending_add=nil
    if self:fx_empty_slots_state() and self:fx_slot(t,new_idx)~=p.target_slot then
      return self:edit(p.token,'add FX at slot',function()
        local dest=self:chain_index_for_slot(t,p.target_slot,new_idx)
        if new_idx~=dest then r.TrackFX_CopyToTrack(t,new_idx,t,dest,true) end
        self:set_slot_hint(t,dest,p.target_slot)
      end)
    end
    return true
  end
  if self:browser_closed(p) then self.pending_add=nil end
  return false
end
-- REAPER only exposes its routing window for the last-touched track; refuse rather than open another track's.
function M:routing(token)
  if not self:valid(token) then return false end
  local r=self.r
  if not r.Main_OnCommandEx or not r.GetLastTouchedTrack or r.GetLastTouchedTrack()~=token.track then return false,'touch' end
  r.Main_OnCommandEx(40293,0,token.project);return true
end
function M:send_ok(token,send)
  return self:valid(token) and send~=nil and send.kind=='send'
    and self:send_dest(token.track,send.index)==send.dest
end
function M:send_edit(token,send,what)
  if not self:send_ok(token,send) then return false end
  local r,t,i=self.r,token.track,send.index
  if what=='mute' then
    return self:edit(token,'send mute',function() return r.SetTrackSendInfo_Value(t,0,i,'B_MUTE',send.mute and 0 or 1) end)
  end
  if what=='remove' then return self:edit(token,'remove send',function() return r.RemoveTrackSend(t,0,i) end) end
  return false
end
-- Level of an audio send (track send or hardware output), as the mixer's send faders set it. MIDI sends have none.
function M:send_volume(token,send,value,drag)
  local r=self.r
  if send==nil or type(value)~='number' or value~=value or math.abs(value)==math.huge then return false end
  local cat
  if send.kind=='send' then
    if not self:send_ok(token,send) then return false end
    cat=0
  elseif send.kind=='hw' then
    if not self:valid(token) or type(send.index)~='number' or send.index<0 or send.index>=r.GetTrackNumSends(token.track,1) then return false end
    cat=1
  else return false end
  value=clamp(value,0,MAX_GAIN)
  local before=r.GetTrackSendInfo_Value(token.track,cat,send.index,'D_VOL')
  if before==value then return true end
  return self:edit(token,'send volume',function() return r.SetTrackSendInfo_Value(token.track,cat,send.index,'D_VOL',value) end,drag,
    function() return r.GetTrackSendInfo_Value(token.track,cat,send.index,'D_VOL')~=before end)
end
function M:send_targets(token,limit)
  local out={};if not self:valid(token) then return out end
  local r=self.r
  for i=0,math.min(r.CountTracks(token.project),limit or 80)-1 do
    local t=r.GetTrack(token.project,i)
    if t and t~=token.track then local _,n=r.GetTrackName(t);out[#out+1]={track=t,name=n,number=i+1} end
  end
  return out
end
function M:add_send(token,dest)
  if not self:valid(token) or dest==nil or dest==token.track or not self.r.ValidatePtr2(token.project,dest,'MediaTrack*') then return false end
  return self:edit(token,'add send',function() return self.r.CreateTrackSend(token.track,dest)>=0 end)
end
return M
