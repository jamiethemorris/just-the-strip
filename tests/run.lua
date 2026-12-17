-- Offline synthetic-host tests, never a REAPER integration test.
local tests, passed = {}, 0
local function test(name, f) tests[#tests + 1] = {name, f} end
local function eq(a,b) assert(a == b, tostring(a)..' ~= '..tostring(b)) end
local root = './'
-- Existing fixed-coordinate contracts describe the original strip with Notes hidden.
-- Keep every old assertion intact; Notes-enabled geometry and interactions have their own tests below.
local function strip_view()
  local View=dofile("inspector/view.lua")
  local new=View.new
  View.new=function(r,g,model,theme,options)
    options=options or {};if options.show_notes==nil then options.show_notes=false end
    return new(r,g,model,theme,options)
  end
  return View
end
-- Fixed repository-owned contracts by default; JTS_TEST_RESOURCE_PATH opts into
-- the installed-artwork audit. Both modes run every geometry/mutation assertion.
local THEME_HOME = dofile('tests/synthetic.lua').resource_path()..'/ColorThemes/'
local REAPERTIPS = THEME_HOME..'Reapertips Theme_Custom2.ReaperTheme'
-- The tests' stand-in for "any theme without a layout of its own": Flat Madness unpacked with one rectangle of its mixer script
-- changed, so it is read as generic (own artwork, Inspector arrangement).
local function flat_generic(h)
  local dir=h.cache..'/flat-generic'
  local f=io.open(dir..'/rtconfig.txt','rb')
  if not f then
    local zip=h.GetResourcePath()..'/ColorThemes/Flat Madness CI 5.1.0 Dark.ReaperThemeZip'
    assert(os.execute('mkdir -p "'..dir..'-x" "'..dir..'" && unzip -q -o "'..zip..'" "FM*" -d "'..dir..'-x" && cp -R "'..dir..'-x"/FM*/. "'..dir..'/"'))
    f=assert(io.open(dir..'/rtconfig.txt','rb'));local cfg=f:read('a');f:close()
    local changed,n=cfg:gsub('%[7 102 22 20%]','[7 102 22 21]');assert(n==1)
    f=assert(io.open(dir..'/rtconfig.txt','wb'));f:write(changed)
  end
  f:close();return dir
end
-- A private resource folder with no stock Default 7: a theme without a layout
-- stays generic. Inputs are absolute paths in both fixture and installed modes.
local function without_stock(h) h.GetResourcePath=function() return h.cache..'/no-reaper' end end
-- The reverse: link the selected stock input into a private resource folder,
-- so resolving and caching never write to the input resource folder.
local function with_stock(h)
  local real,res=h.GetResourcePath(),h.cache..'/stock-reaper'
  assert(os.execute('mkdir -p "'..res..'/ColorThemes" && ln -sf "'..real..'/ColorThemes/Default_7.0.ReaperThemeZip" "'..res..'/ColorThemes/"'))
  h.real_res=real;h.GetResourcePath=function() return res end
end

test('theme resolves ui_img and reads valid PNG dimensions', function()
  local Theme = dofile(root..'inspector/theme.lua')
  local t = assert(Theme.resolve(REAPERTIPS))
  eq(t.dir, THEME_HOME..'Reapertips Theme_Custom2')
  eq(t.row_height, 17)
  local p = assert(Theme.asset(t, 'mcp_recarm_off', 2))
  eq(p.width, 216); eq(p.height,48); eq(p.scale,2)
  assert(p.path:find('/200/',1,true))
end)

test('selected-track snapshot is read-only at startup and selection change', function()
  local h = dofile('tests/synthetic.lua').host()
  local m = dofile('inspector/model.lua').new(h)
  local s = m:snapshot()
  eq(s.name,'Synth'); eq(s.guid,'{A}');eq(#s.fx,1);eq(s.fx[1].name,'VSTi: Synth')
  eq(s.sends[1].name,'Reverb');eq(s.peaks[1],0.5);eq(s.peaks[2],0.25)
  h.selected=h.b;eq(m:snapshot().guid,'{B}')
  h.selected=nil;eq(m:snapshot(),nil)
  eq(#h.writes,0);eq(#h.undos,0)
end)

test('explicit control handlers target only owner with bounded volume and balanced undo', function()
  local h=dofile('tests/synthetic.lua').host();local Model=dofile('inspector/model.lua');local m=Model.new(h)
  local token=m:snapshot()
  for _,k in ipairs({'B_MUTE','I_SOLO','B_PHASE','I_RECARM'}) do
    assert(m:toggle(token,k));eq(h.a.values[k],1);assert(m:toggle(token,k));eq(h.a.values[k],0)
  end
  for _,expected in ipairs({1,2,0}) do assert(m:toggle(token,'I_RECMON'));eq(h.a.values.I_RECMON,expected) end
  assert(m:set(token,'D_VOL',999));assert(math.abs(h.a.values.D_VOL-10^(12/20))<1e-10)
  assert(m:set(token,'D_VOL',-1));eq(h.a.values.D_VOL,0)
  assert(m:set(token,'D_PAN',-9));eq(h.a.values.D_PAN,-1)
  assert(not m:set(token,'I_FOLDERDEPTH',1));assert(not m:set(token,'D_VOL',0/0))
  eq(h.open,0);eq(#h.undos,#h.writes)
  local writes=#h.writes
  h.selected=h.b;assert(not m:set(token,'D_VOL',1));eq(#h.writes,writes)
  h.selected=h.a;assert(not m:set(token,'D_VOL',1)) -- selection epoch was invalidated
  token=m:snapshot();h.a.valid=false;assert(not m:set(token,'D_VOL',1))
  h.a.valid=true;token=m:snapshot();h.project={};assert(not m:set(token,'D_VOL',1))
  eq(#h.writes,writes)
  h.project=token.project;token=m:snapshot();local fx=token.fx[1]
  h.fx[1].guid='{REPLACED}';assert(not m:open_fx(token,fx));eq(#h.writes,writes)
  token=m:snapshot();assert(m:open_fx(token,token.fx[1]));eq(h.writes[#h.writes][1],'fx')
  local v=Model.volume_mapping(h)
  eq(v.to_gain(0),0);assert(math.abs(v.to_gain(1)-10^(12/20))<1e-10)
  assert(math.abs(v.to_gain(v.to_position(1))-1)<1e-10)
  assert(v.to_position(0)==0 and v.to_position(1)>0 and v.to_position(1)<1)
end)

test('bitmap state cropping removes guide perimeter and selects real sprite axes', function()
  local Theme=dofile('inspector/theme.lua');local theme=assert(Theme.resolve(REAPERTIPS))
  local g={dest=-1,x=0,y=0,images={},blits={}}
  g.loadimg=function(i,p) g.images[i]=p;return i end
  g.setimgdim=function() end
  -- Synthetic guide perimeter on a sprite with fixed/reference PNG dimensions.
  g.getpixel=function()
    local p=g.images[g.dest] or ''
    if p:find('mcp_fxlist_norm',1,true) and (g.x==0 or g.y==0) then return 1,0,1 end
    return 0.2,0.2,0.2
  end
  g.blit=function(...) g.blits[#g.blits+1]={...} end
  local b=dofile('inspector/bitmaps.lua').new(g,theme,2)
  local a=assert(b:get('mcp_fxlist_norm'))
  eq(a.x,1);eq(a.y,1);eq(a.w,72);eq(a.h,90)
  assert(b:draw('mcp_fxlist_norm',2,0,0,160,17,2))
  local bl=g.blits[#g.blits];eq(bl[4],1);assert(bl[5]>=61 and bl[5]+bl[7]<=91)
  g.blits={};assert(b:draw('mcp_mute_off',1,2,3,21,20,2))
  bl=g.blits[#g.blits];eq(bl[4],42);eq(bl[6],42);eq(bl[7],40)
  assert(b.count>=2);b:clear();eq(b.count,0)
end)

test('gfx frame uses theme bitmaps and click/drag dispatch keeps selection ownership', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local Model=dofile('inspector/model.lua');local m=Model.new(h)
  local Theme=dofile('inspector/theme.lua');local th=assert(Theme.resolve(REAPERTIPS))
  local v=strip_view().new(h,g,m,th)
  v:frame();eq(v.scale,2);eq(#h.writes,0);assert(#g.blits>10);assert(v.bitmaps.count>6)
  assert(v.bitmaps.cache.mcp_idxbg_sel and v.bitmaps.cache.mcp_fxlist_empty,'footer and empty slots use the theme art')
  local function at(id,cap,dy)
    local hit=assert(v.hits[id],id);g.mouse_x=(hit.x+hit.w/2)*v.scale;g.mouse_y=(hit.y+hit.h/2+(dy or 0))*v.scale;g.mouse_cap=cap;v:frame()
  end
  at('B_MUTE',1);eq(h.a.values.B_MUTE,1);at('B_MUTE',0)
  local w0=#h.writes;at('fx1',1);eq(#h.writes,w0);at('fx1',0);eq(h.writes[#h.writes][1],'fx') -- an FX slot can be dragged, so its click acts on release
  at('D_VOL',1);local before=#h.writes;h.selected=h.b
  g.mouse_y=g.mouse_y-50;v:frame();eq(#h.writes,before);assert(v.drag==nil)
  g.mouse_cap=0;v:frame();at('D_PAN',1);before=#h.writes;h.b.valid=false
  g.mouse_x=g.mouse_x+40;v:frame();eq(#h.writes,before);assert(v.drag==nil)
  g.mouse_cap=0;v:frame();eq(#h.writes,before)
  h.selected=h.a;v:frame();at('D_VOL',1);before=#h.writes;h.project={};g.mouse_y=1;v:frame();eq(#h.writes,before)
  g.mouse_cap=0;h.selected=nil;v:frame();eq(#h.writes,before)
end)

test('application startup/receipt/duplicate/stop never edits projects or selects tracks', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local App=dofile('inspector/app.lua');local app=App.new(h,g)
  eq(#h.writes,0);assert(app:start());assert(g.initialized);eq(g.title,'Just the Strip');eq(#h.writes,0);eq(#h.undos,0)
  app:frame();eq(h.ext['JustTheStrip/frame_count'],'1');eq(h.ext['JustTheStrip/current_track_guid'],'{A}')
  assert(tonumber(h.ext['JustTheStrip/assets_loaded'])>6)
  local otherg=fake.gfx();local other=App.new(h,otherg);assert(not other:start());assert(not otherg.initialized)
  assert(not app:frame());eq(h.ext['JustTheStrip/status'],'stopped');eq(h.ext['JustTheStrip/owner'],nil)
  app:stop();eq(#h.writes,0)
  -- Escape closes only when the menu option is on (off by default); the choice is remembered.
  local restarted=App.new(h,g);assert(restarted:start());g.key=27;assert(restarted:frame(),'Escape is ignored by default');eq(#h.writes,0)
  g.key=0;g.menu=0;restarted:menu();assert(g.menus[#g.menus]:find('|Escape closes Just the Strip|Edit all selected tracks together|Close Just the Strip',1,true))
  g.menu=13;restarted:menu();eq(h.ext['JustTheStrip/escape_closes'],'1')
  g.menu=0;restarted:menu();assert(g.menus[#g.menus]:find('|!Escape closes Just the Strip|Edit all selected tracks together|Close Just the Strip',1,true))
  g.key=27;assert(not restarted:frame());assert(restarted.closed)
  local kept=App.new(h,g);g.key=0;assert(kept:start());assert(kept:frame());g.key=27;assert(not kept:frame(),'remembered across restarts')
  local off=App.new(h,g);g.key=0;assert(off:start());g.menu=13;off:menu();eq(h.ext['JustTheStrip/escape_closes'],'0');g.key=27;assert(off:frame());g.key=0;off:stop();eq(#h.writes,0)
end)

test('settings saved under the pre-rename ReaperInspector section are carried over once and never revived', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx();without_stock(h)
  local App=dofile('inspector/app.lua');eq(App.SECTION,'JustTheStrip');eq(App.LEGACY_SECTION,'ReaperInspector')
  local zip='tests/fixtures/Zipped theme.ReaperThemeZip';h.theme_file=zip
  local legacy={theme_choice=REAPERTIPS,dock='0',width='300',height='900',output_strip='0',show_item_props='0',
    hide_item_props_empty='1',item_sec_item='1',item_sec_take='1',item_sec_pitch='1',item_sec_source='1',
    item_time_fmt='beats',smart_freeze='1',tk_fx_browser='mini',escape_closes='1'}
  for k,v in pairs(legacy) do h.ext['ReaperInspector/'..k]=v end
  -- Not settings: 0.3's 'theme' key and runtime receipts/registry stay behind.
  local runtime={theme='/old/0.3/value.ReaperTheme',owner='stale-owner',stop='stale-owner',status='error',frame_count='999',
    error='old error',current_track_guid='{OLD}'}
  for k,v in pairs(runtime) do h.ext['ReaperInspector/'..k]=v end
  h.ext['JustTheStrip/height']='640'                                -- already saved under the new name: kept
  local app=App.new(h,g);assert(app:start())
  eq(h.ext['JustTheStrip/migrated_from_reaper_inspector'],'1')
  for k,v in pairs(legacy) do eq(h.ext['JustTheStrip/'..k],k=='height' and '640' or v) end
  eq(h.ext['JustTheStrip/theme'],nil);eq(h.ext['JustTheStrip/error'],'');eq(h.ext['JustTheStrip/stop'],'')
  eq(h.ext['JustTheStrip/owner'],app.owner);eq(h.ext['JustTheStrip/status'],'running');eq(h.ext['JustTheStrip/frame_count'],'0')
  eq(h.ext['JustTheStrip/current_track_guid'],'')
  for k,v in pairs(legacy) do eq(h.ext['ReaperInspector/'..k],v) end -- the old section is only read
  eq(h.ext['ReaperInspector/owner'],'stale-owner')
  -- The carried-over values are the ones in use.
  eq(app.following,false);eq(app.theme_path,REAPERTIPS);eq(g.w,600);eq(g.h,1280)
  eq(app.view.options.output_strip,false);eq(app.view.options.show_item_props,false);eq(app.view.options.hide_item_props_empty,true)
  eq(app.view.options.smart_freeze,true);eq(app.view.model.custom_fx_browser,true);eq(app.escape_closes,true)
  -- Clearing a carried-over choice under the new name stays cleared across restarts.
  g.menu=6;app:menu();eq(app.following,true);eq(h.ext['JustTheStrip/theme_choice'],'')
  g.menu=9;app:menu();eq(app.view.model.custom_fx_browser,false);eq(h.ext['JustTheStrip/custom_fx_browser'],'0')
  g.menu=13;app:menu();eq(h.ext['JustTheStrip/escape_closes'],'0')
  app:stop()
  for _=1,2 do
    local again=App.new(h,g);assert(again:start())
    eq(again.following,true);eq(again.theme_path,zip);eq(h.ext['JustTheStrip/theme_choice'],'')
    eq(again.view.model.custom_fx_browser,false);eq(again.escape_closes,false)
    eq(h.ext['ReaperInspector/theme_choice'],REAPERTIPS)
    again:stop()
  end
  -- Without any old settings the marker is still written once, and nothing else is invented.
  local fresh=fake.host();without_stock(fresh);local fg=fake.gfx()
  local first=App.new(fresh,fg);assert(first:start())
  eq(fresh.ext['JustTheStrip/migrated_from_reaper_inspector'],'1');eq(fresh.ext['JustTheStrip/theme_choice'],nil);eq(first.following,true)
  first:stop()
  fresh.ext['ReaperInspector/theme_choice']=REAPERTIPS            -- appearing later (e.g. an old copy run again) is not picked up
  local later=App.new(fresh,fg);assert(later:start());eq(later.following,true);eq(fresh.ext['JustTheStrip/theme_choice'],nil);later:stop()
  eq(#h.writes,0);eq(#h.undos,0);eq(#fresh.writes,0)
end)

test('entrypoint is relative-path safe and schedules without project mutation', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  _G.reaper,_G.gfx=h,g
  dofile('Just the Strip.lua')
  assert(g.initialized);eq(#h.writes,0);eq(#h.undos,0);assert(#h.frames>=1)
  h.exit();_G.reaper=nil;_G.gfx=nil
end)

test('pink guides fix sprite margins so the input arrow is never stretched', function()
  local fake=dofile('tests/synthetic.lua');local g=fake.gfx()
  local Theme=dofile('inspector/theme.lua');local theme=assert(Theme.resolve(REAPERTIPS))
  local size=assert(Theme.asset(theme,'mcp_recinput',2))
  -- Synthetic perimeter shaped like the installed art: 3 px left margin, 27 px right and bottom.
  g.getpixel=function()
    local w,h=size.width,size.height
    if (g.y==0 and g.x<4) or (g.y==h-1 and g.x>=w-28) or (g.x==w-1 and g.y>=h-28) then return 1,0,1 end
    return .2,.2,.2
  end
  local b=dofile('inspector/bitmaps.lua').new(g,theme,2)
  local a=assert(b:get('mcp_recinput'))
  eq(a.margin[1],3);eq(a.margin[2],0);eq(a.margin[3],27);eq(a.margin[4],27)
  assert(b:draw('mcp_recinput',0,5,100,111,16,2));eq(#g.blits,3)
  local left,mid,right=g.blits[1],g.blits[2],g.blits[3]
  eq(left[6],3);eq(left[10],3);eq(right[6],27);eq(right[10],27) -- caps stay 1:1
  eq(left[8],10);eq(right[8]+right[10],232);eq(mid[10],222-30);eq(g.mode,4)
  for _,bl in ipairs(g.blits) do eq(bl[7],bl[11]) end -- nothing is scaled vertically
end)

test('yellow overhang then pink margin: number footer art keeps its cap and is never stretched', function()
  local fake=dofile('tests/synthetic.lua');local g=fake.gfx()
  local Theme=dofile('inspector/theme.lua');local theme=assert(Theme.resolve(REAPERTIPS))
  local size=assert(Theme.asset(theme,'mcp_idxbg_sel',2))
  g.getpixel=function()
    local w,h=size.width,size.height
    if g.x==0 and g.y<9 then return 1,1,0 end
    if g.x==0 and g.y<49 then return 1,0,1 end
    if g.y==0 and g.x<3 then return 1,0,1 end
    if g.x==w-1 and g.y==h-1 then return 1,1,0 end
    if (g.y==h-1 and g.x>=w-3) or (g.x==w-1 and g.y>=h-3) then return 1,0,1 end
    return .2,.2,.2
  end
  local b=dofile('inspector/bitmaps.lua').new(g,theme,2)
  local a=assert(b:get('mcp_idxbg_sel'))
  eq(a.over[2],8);eq(a.margin[2],40);eq(a.margin[4],2);eq(a.margin[1],2);eq(a.margin[3],2)
  assert(b:draw('mcp_idxbg_sel',0,0,100,86,21,2))
  local top=g.blits[1];eq(top[9],200-8) -- overhang sits above the control rectangle
  for _,bl in ipairs(g.blits) do eq(bl[7],bl[11]) end
end)

test('mixer-style FX names drop the type prefix and vendor but keep user renames', function()
  local label=dofile('inspector/model.lua').fx_label
  eq(label('VST3i: Kontakt 8 (Native Instruments)'),'Kontakt 8')
  eq(label('VSTi: Kontakt 8 (Native Instruments) (64 out)'),'Kontakt 8')
  eq(label('JS: Volume Adjustment'),'Volume Adjustment');eq(label('CLAP: Vital (Matt Tytel)'),'Vital')
  eq(label('My chain (wide)'),'My chain (wide)');eq(label('VST: (odd)'),'(odd)')
end)

test('uncoloured track uses the theme grey panel, coloured track its own colour', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local Theme=dofile('inspector/theme.lua')
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),assert(Theme.resolve(REAPERTIPS)))
  local function has(r,gr,b)
    for _,c in ipairs(g.calls) do
      if c[1]=='set' and math.abs(c[2]*255-r)<.6 and math.abs(c[3]*255-gr)<.6 and math.abs(c[4]*255-b)<.6 then return true end
    end
  end
  v:frame();assert(has(121.6,121.6,121.6),'neutral selected panel');assert(not has(190,164,43),'no invented mustard')
  g.calls={};h.GetTrackColor=function() return 0x1000000|1 end
  v:frame();assert(has(204*.8,179*.8,49*.8),'track colour dimmed by the theme amount')
end)

test('slot clicks and menus act only on the verified FX; empty slots open the chain', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local Theme=dofile('inspector/theme.lua')
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),assert(Theme.resolve(REAPERTIPS)))
  v:frame()
  local function press(id,cap)
    local hit=assert(v.hits[id],id);g.mouse_x=(hit.x+hit.w/2)*v.scale;g.mouse_y=(hit.y+hit.h/2)*v.scale
    g.mouse_cap=cap;v:frame();g.mouse_cap=0;v:frame()
  end
  local drawn=false
  for _,c in ipairs(g.calls) do if c[1]=='drawstr' and c[2]=='Synth' then drawn=true end end
  assert(drawn,'short FX name drawn')
  press('fx1',1);eq(h.writes[#h.writes][4],3)                       -- open floating window
  h.floating={};press('fx1',1);eq(h.writes[#h.writes][4],2);h.floating=nil -- click again hides it
  press('fx1',1|8);eq(h.fx[1].enabled,false);eq(h.open,0)             -- shift-click bypass, undo closed
  local at_x,at_y;local show=g.showmenu;g.showmenu=function(str) at_x,at_y=g.x,g.y;return show(str) end
  local function pick(label) -- position of a selectable entry in the last menu string
    local n=0
    for part in (g.menus[#g.menus]..'|'):gmatch('([^|]*)|') do
      if part~='' and part:sub(1,1)~='>' then n=n+1;if part:gsub('^[<!#]+','')==label then return n end end
    end
    error('no menu entry '..label)
  end
  g.menu=0;press('fx1',2);local str=g.menus[#g.menus]
  assert(str:find('Add FX...|',1,true)==1 and str:find('!Bypass FX',1,true) and str:find('#Paste FX',1,true) and str:find('Bypass FX slot for all tracks',1,true))
  assert(str:find('#Run FX in parallel with previous FX',1,true),'first slot has no previous FX')
  g.menu=pick('Bypass FX');press('fx1',2);eq(h.fx[1].enabled,true)   -- right-click menu: Bypass FX
  eq(at_x,g.mouse_x);eq(at_y,g.mouse_y)                              -- menu opens at the pointer
  local w=#h.writes;h.touched=h.a
  press('fxadd2',1);eq(#h.writes,w);eq(#h.commands,1);eq(h.commands[1],40271) -- Add FX browser only, no chain
  h.GetToggleCommandStateEx=function() return 1 end
  press('fxadd2',1);eq(#h.commands,3);eq(#h.writes,w)                       -- already open: close, reopen
  h.touched=h.b;press('fxadd2',1);eq(#h.commands,3);eq(h.writes[#h.writes][4],1);assert(not v.notice) -- other track touched: chain, without a message
  press('FX',1);eq(h.writes[#h.writes][4],1)
  press('I_FXEN',1);eq(h.a.values.I_FXEN,0)
  -- copy, then paste after the slot; cut clears the clipboard once moved
  g.menu=pick('Copy FX');press('fx1',2);g.menu=0;press('fx1',2);g.menu=pick('Paste FX');press('fx1',2)
  local c=h.writes[#h.writes];eq(c[1],'fxcopy');eq(c[3],0);eq(c[5],1);eq(c[6],false);assert(v.model.clip)
  assert(v.model:fx_copy(v.snapshot,v.snapshot.fx[1],true));assert(v.model:fx_paste(v.snapshot,0));eq(h.writes[#h.writes][6],true);eq(v.model.clip,nil)
  h.GetUserInputs=function() return true,'Lead, wide' end
  g.menu=pick('Rename FX instance');press('fx1',2);eq(h.fx[1].renamed_name,'Lead, wide')
  g.menu=pick('Add container');press('fx1',2);eq(h.fx[2].name,'Container')
  g.menu=0;v:frame();press('fx2',2);g.menu=pick('Run FX in parallel with previous FX');press('fx2',2);eq(h.fx[2].parallel,'1')
  g.menu=pick('Bypass FX slot for all tracks');press('fx1',2);eq(h.fx[1].enabled,false);eq(h.open,0)
  press('fx1',1|4);eq(h.writes[#h.writes][4],1)                       -- cmd-click: FX chain
  press('fx1',1|4|8);eq(h.fx[1].offline,true)                         -- shift+cmd-click: offline
  local s=v.snapshot;local stale=s.fx[1];h.fx[1].guid='{OTHER}'
  local before=#h.writes;assert(not v.model:fx_edit(s,stale,'delete'));eq(#h.writes,before)
  g.menu=0
end)

test('send, routing, automation and input controls stay scoped to the inspected track', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local Theme=dofile('inspector/theme.lua');local Model=dofile('inspector/model.lua');local m=Model.new(h)
  local v=strip_view().new(h,g,m,assert(Theme.resolve(REAPERTIPS)))
  v:frame();local s=v.snapshot;local send=s.sends[1]
  eq(send.kind,'send');eq(send.name,'Reverb')
  assert(m:send_edit(s,send,'mute'));eq(h.send.mute,1)
  h.send.dest={};local before=#h.writes
  assert(not m:send_edit(s,send,'remove'),'send that moved is refused');eq(#h.writes,before)
  h.send.dest=h.b;h.send.mute=0;s=m:snapshot();send=s.sends[1]
  assert(m:send_slot_mute(s,send,true));eq(h.send.mute,1)
  assert(m:goto_send_dest(s,send));eq(h.selected,h.b);eq(h.commands[#h.commands],40913);h.commands=nil
  h.selected=h.a;s=m:snapshot();send=s.sends[1]
  assert(m:send_edit(s,send,'remove'));eq(h.send.present,false)
  assert(not m:add_send(s,h.a),'no send to itself');assert(m:add_send(s,h.b))
  local targets=m:send_targets(s);eq(#targets,1);eq(targets[1].track,h.b)
  h.touched=h.b;local ok,why=m:routing(s);assert(not ok and why=='touch');eq(h.commands,nil)
  h.touched=h.a;assert(m:routing(s));eq(h.commands[1],40293)
  assert(m:set(s,'I_AUTOMODE',3));eq(h.a.values.I_AUTOMODE,3);assert(m:set(s,'I_AUTOMODE',99));eq(h.a.values.I_AUTOMODE,5)
  assert(m:set(s,'I_RECINPUT',4096+(63<<5)));eq(h.a.values.I_RECINPUT,6112)
  eq(v:input_label(6112),'MIDI: All: All channels');eq(v:input_label(-1),'None');eq(v:input_label(1024),'Input 1 / Input 2')
  eq(h.open,0);h.selected=h.b;assert(not m:add_send(s,h.b));assert(not m:set(s,'I_AUTOMODE',0))
end)

test('a full rack shows a scrollbar and scrolls one row past the end to an empty slot', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),assert(Theme.resolve(REAPERTIPS)))
  g.ext_retina=2;g.w=244;g.h=1400;v:frame()
  local rows=v.fx_box.rows;assert(rows>=3)
  eq(v.fx_bar,nil);eq(v.send_bar,nil)                         -- one FX, one send: nothing to scroll
  for i=2,rows-1 do h.fx[i]={name='FX '..i,guid='{FX'..i..'}',enabled=true} end
  v:frame();eq(v.fx_bar,nil);assert(v.hits['fxadd'..rows])     -- one free slot left: still no bar
  h.fx[rows]={name='FX '..rows,guid='{FX'..rows..'}',enabled=true}
  v:frame();assert(v.fx_bar,'full rack shows its scrollbar');eq(v.hits['fxadd'..rows],nil)
  g.mouse_x=20;g.mouse_y=40
  g.mouse_wheel=-120;v:frame();eq(v.fx_offset,1);v:frame();assert(v.hits['fxadd'..rows],'empty slot reachable')
  g.mouse_wheel=-120;v:frame();v:frame();eq(v.fx_offset,1)     -- and no further (clamped on the next draw)
  -- empty send slot: left-click opens routing, right-click opens the menu
  local hit=assert(v.hits.sendadd2);g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;h.touched=h.a;local menus=#(g.menus or {})
  g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame();eq(h.commands[#h.commands],40293);eq(#(g.menus or {}),menus)
  g.mouse_cap=2;v:frame();g.mouse_cap=0;v:frame();eq(#g.menus,menus+1)
  eq(#h.writes,0)
end)

test('output strip: master by default, clicked send destination, parent folder, fully editable, scoped', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua');local Model=dofile('inspector/model.lua');local m=Model.new(h)
  local set_calls={}
  local v=strip_view().new(h,g,m,assert(Theme.resolve(REAPERTIPS)),{set_output=function(on) set_calls[#set_calls+1]=on end})
  local function size(w) g.ext_retina=2;g.w=w*2;g.h=1400;v:frame() end
  local function press(id,cap)
    local hit=assert(v.hits[id],id);g.mouse_x=(hit.x+hit.w/2)*v.scale;g.mouse_y=(hit.y+hit.h/2)*v.scale
    g.mouse_cap=cap;v:frame();g.mouse_cap=0;v:frame()
  end
  size(171);eq(v.out_snapshot,nil);assert(v.hits.output,'output row exists even without room for the strip')
  h.commands={};h.touched=h.a;press('send1',1);eq(#h.commands,0);eq(v.choice['{A}'],nil) -- too narrow: no output selection or routing
  size(180);local o=assert(v.out_snapshot);eq(o.track,h.master);assert(o.master);eq(v.shown_main,true)
  assert(v.hits['out:D_VOL'] and v.hits['out:B_MUTE'] and v.hits['out:FX'] and v.hits['out:fx1'])
  for _,id in ipairs({'out:I_RECARM','out:I_RECMON','out:I_SOLO','out:I_RECINPUT','out:I_RECMODE','out:output'}) do eq(v.hits[id],nil) end
  eq(v.hits['out:sendadd1'],nil);eq(v.hits['out:send1'],nil);eq(v.out.send_box.rows,0) -- the master strip shows inserts only
  eq(o.loudness,h.Track_GetPeakInfo(h.master,1024));eq(o.mono,false);eq(v.snapshot.loudness,nil)
  assert(v.hits.D_VOL.x+v.hits.D_VOL.w<=90 and v.hits['out:D_VOL'].x>=90,'strips sit side by side')
  press('out:B_MUTE',1);eq(h.master.values.B_MUTE,1);eq(h.a.values.B_MUTE,0)
  local hit=v.hits['out:D_VOL'];g.mouse_x=(hit.x+hit.w/2)*2;g.mouse_y=hit.fader_y*2;g.mouse_cap=1;v:frame()
  g.mouse_y=g.mouse_y+60;v:frame();g.mouse_cap=0;v:frame()
  assert(h.master.values.D_VOL<1,'output fader moves the output track');eq(h.a.values.D_VOL,1)
  local commands=#h.commands
  press('send1',1);eq(#h.commands,commands);eq(v.out_snapshot.track,h.b);eq(v.shown_send.index,0) -- send click switches the strip
  press('out:B_MUTE',1);eq(h.b.values.B_MUTE,1)
  press('output',1);eq(v.out_snapshot.track,h.master)                                         -- output row switches back
  h.a.values.I_MIDIHWOUT=0;h.GetMIDIOutputName=function() return true,'MIDI Interface' end;v:frame()
  eq(v.snapshot.sends[1].kind,'midi');press('send1',1);eq(#h.commands,commands);eq(v.out_snapshot.track,h.master)
  h.a.values.I_MIDIHWOUT=-1;v:frame()
  h.a.parent=h.b;v:frame();eq(v.out_snapshot.track,h.b)                                        -- folder child: parent send
  local label=false
  for _,c in ipairs(g.calls) do if c[1]=='drawstr' and c[2]=='Parent send' then label=true end end
  assert(label);h.a.parent=nil;v:frame()
  g.menu=1;press('output',2);eq(h.a.values.B_MAINSEND,0);assert(g.menus[#g.menus]:find('!Master send',1,true))
  g.menu=2;press('output',2);eq(set_calls[1],false);g.menu=0
  -- the output token dies with its owner or its track
  local token=v.out_snapshot;assert(m:set(token,'D_PAN',.2))
  h.master.valid=false;assert(not m:set(token,'D_PAN',.4));h.master.valid=true
  h.selected=h.b;assert(not m:set(token,'D_PAN',.4));eq(h.master.values.D_PAN,.2)
  h.selected=h.a;v.options.output_strip=false;v:frame();eq(v.out_snapshot,nil);eq(v.hits['out:D_VOL'],nil)
  eq(h.open,0)
end)

test('output strip toggle lives in the Inspector menu and is remembered', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local app=dofile('inspector/app.lua').new(h,g);assert(app:start())
  eq(app.view.options.output_strip,true)
  g.menu=2;app:menu();eq(app.view.options.output_strip,false);eq(h.ext['JustTheStrip/output_strip'],'0')
  assert(g.menus[#g.menus]:find('!Show output strip',1,true))
  app:stop();local again=dofile('inspector/app.lua').new(h,g);assert(again:start());eq(again.view.options.output_strip,false)
  again:menu();eq(again.view.options.output_strip,true);again:stop();eq(#h.writes,0)
end)

test('experimental artwork menu can preview and restore generic artwork without changing layout', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local App=dofile('inspector/app.lua')
  h.theme_file=flat_generic(h);local res=h.GetResourcePath();without_stock(h)
  local app=App.new(h,g);assert(app:start());app:frame()
  local v=app.view;eq(v.theme.layout,'generic')
  assert(not v.bitmaps.cache.mcp_volthumb)
  local old=v.hits.D_VOL
  g.menu=7;v.drag={};app:menu();eq(v.drag,nil);app:frame()
  eq(v.theme.layout,'generic');assert(v.bitmaps.cache.mcp_volthumb)
  for _,k in ipairs({'x','y','w','h'}) do eq(v.hits.D_VOL[k],old[k]) end
  app:menu();assert(g.menus[#g.menus]:find('!Try full theme artwork',1,true));app:frame()
  assert(not v.bitmaps.cache.mcp_volthumb)
  app:menu();app:stop();local again=App.new(h,g);assert(again:start());again:frame()
  assert(not again.view.bitmaps.cache.mcp_volthumb);again:stop();eq(#h.writes,0)
  -- CSIX-BASIC is recognised by its mixer script: generic arrangement, own artwork, no switch needed.
  -- Its pan knob face is a stack of frames, drawn instead of a generated line.
  h.theme_file=res..'/ColorThemes/CSIX-BASIC.ReaperThemeZip'
  local csix=App.new(h,g);assert(csix:start())
  local pointers=0;csix.view.pointer=function() pointers=pointers+1 end
  g.blits={};csix:frame()
  eq(csix.view.theme.layout,'generic');assert(csix.view.theme.full_art);eq(csix.view.options.full_theme_artwork,nil)
  eq(pointers,0);assert(csix.view.bitmaps.cache.mcp_volthumb)
  local stack=assert(csix.view.bitmaps.cache.mcp_pan_knob_stack);local drawn
  for _,b in ipairs(g.blits) do if b[1]==stack.slot then eq(b[6],stack.w);eq(b[7],stack.w);eq(b[10],24);eq(b[11],24);eq(b[5],30*stack.w);drawn=true end end
  assert(drawn)
  local Theme=dofile('inspector/theme.lua')
  local env={cache=h.cache..'/csix',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  local changed,n=csix.view.theme.rtconfig:gsub('%[5 8 37 20%]','[5 8 39 20]')
  assert(n>0);os.execute('mkdir -p "'..env.cache..'"')
  local f=assert(io.open(env.cache..'/rtconfig.txt','w'));f:write(changed);f:close()
  local other=assert(Theme.resolve(env.cache,env));eq(other.layout,'generic');assert(not other.full_art)
  csix:stop();eq(#h.writes,0)
end)

test('CSIX strips read their edition\'s text colours and match the mixer at the record tab, readout and footer', function()
  local fake=dofile('tests/synthetic.lua')
  local App,Theme=dofile('inspector/app.lua'),dofile('inspector/theme.lua')
  local function open(file,bare)
    local h,g=fake.host(),fake.gfx();h.theme_file=file:find('^/') and file or h.GetResourcePath()..'/ColorThemes/'..file
    if bare then without_stock(h) end
    local app=App.new(h,g);assert(app:start());app:frame();return app,h,g
  end
  local function rgb(c) return c and table.concat(c,',') end
  local function shown(g,r,gr,b) -- text drawn in this colour
    local cur,n;n=0
    for _,c in ipairs(g.calls) do
      if c[1]=='set' then cur=c
      elseif c[1]=='drawstr' and cur and math.abs(cur[2]-r/255)<1e-6 and math.abs(cur[3]-gr/255)<1e-6 and math.abs(cur[4]-b/255)<1e-6 then n=n+1 end
    end
    return n
  end
  local app,h,g=open('CSIX-BASIC.ReaperThemeZip')
  local c=app.view.theme.csix
  eq(rgb(c.readout),'100,200,255');eq(rgb(c.vol_sel),'255,255,255');eq(rgb(c.vol),'210,210,210')
  eq(rgb(c.idx_sel),'38,38,38');eq(rgb(c.idx),'200,200,200');eq(rgb(c.name_sel),'235,255,255')
  assert(shown(g,100,200,255)>0,'peak readout uses the edition colour');assert(shown(g,235,255,255)>0,'selected name colour')
  assert(app.view.bitmaps.cache.mcp_vol_label,'the readout box art is drawn');assert(app.view.bitmaps.cache.mcp_namebg)
  -- The record tab's art ends 2 pt inside its 36 pt cell, which the mixer's 76 pt strip clips: the cell reaches 2 pt past the edge.
  local flat,fh,fg=open(flat_generic(fake.host()),true)
  eq(app.view.hits.I_RECARM.x,flat.view.hits.I_RECARM.x+2);eq(app.view.hits.I_RECARM.w,36)
  -- Another edition's own colours come from its script, not from BASIC's.
  local env={cache=h.cache..'/csix-colors',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  local function variant(from,to)
    local changed,n=app.view.theme.rtconfig:gsub(from,to);assert(n>0,from);os.execute('mkdir -p "'..env.cache..'"')
    local f=assert(io.open(env.cache..'/rtconfig.txt','w'));f:write(changed);f:close();return assert(Theme.resolve(env.cache,env))
  end
  local t=variant('%[100 200 255 255 255 180 255 255%]','[0 150 255 255 255 180 255 255]')
  eq(rgb(t.csix.readout),'0,150,255');assert(t.full_art);eq(t.csix.idx_sel[1],38)
  t=variant('%?track_selected %[38 38 38%] %[200 200 200%]','?track_selected [255 150 0] [38 38 38]')
  eq(rgb(t.csix.idx_sel),'255,150,0');eq(rgb(t.csix.idx),'38,38,38')
  -- CSIX-AE-Narrow/SX differ in the mixer geometry (the pan section is 35 pt, the polarity button moves, the fader sits over the
  -- meter): a one-value change in that script must not borrow BASIC's arrangement.
  t=variant('%[0 0 0 36%] %[0 0 0 45%]','[0 0 0 35] [0 0 0 45]')
  eq(t.layout,'generic');assert(not t.full_art);eq(t.csix,nil)
  app:stop();flat:stop()
end)

test('double-clicking a track name renames that strip; the master has no rename', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),assert(Theme.resolve(REAPERTIPS)))
  g.ext_retina=2;g.w=360;g.h=1400;v:frame()
  local asked,reply=0,nil
  h.GetUserInputs=function(_,_,_,current) asked=asked+1;eq(current,h.a.name);return reply~=nil,reply end
  local function click(id)
    local hit=assert(v.hits[id],id);g.mouse_x=(hit.x+hit.w/2)*2;g.mouse_y=(hit.y+hit.h/2)*2
    g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  end
  click('name');eq(asked,0)                                  -- a single click does nothing
  reply='Lead, wide';click('name');eq(asked,1);eq(h.a.name,'Lead, wide');eq(h.open,0)
  local writes=#h.writes
  click('name');reply=nil;click('name');eq(asked,2);eq(#h.writes,writes)   -- cancelled: no edit
  reply='Lead, wide';click('name');click('name');eq(#h.writes,writes)      -- unchanged: no undo point
  eq(v.out_snapshot.track,h.master);eq(v.hits['out:name'],nil)
end)

test('the Inspector follows the theme REAPER is using until one is chosen by hand', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx();without_stock(h)
  local App=dofile('inspector/app.lua')
  local zip='tests/fixtures/Zipped theme.ReaperThemeZip'
  local app=App.new(h,g);assert(app:start());eq(app.following,true);eq(app.theme_path,REAPERTIPS);eq(app.theme.layout,'reapertips')
  h.theme_file=zip
  for _=1,31 do app:frame() end                                   -- REAPER switched theme: picked up within a second
  eq(app.theme_path,zip);eq(app.theme.layout,'generic');eq(app.view.theme,app.theme)
  h.theme_file='/nonexistent/Missing.ReaperTheme'
  for _=1,31 do app:frame() end;assert(app.view.options.status~='','an unreadable theme reports an error')
  eq(app.theme_path,zip)                                          -- and keeps the last good one
  assert(app:load_path(REAPERTIPS));eq(app.following,false);eq(h.ext['JustTheStrip/theme_choice'],REAPERTIPS)
  h.theme_file=zip;for _=1,31 do app:frame() end;eq(app.theme_path,REAPERTIPS)   -- a hand-picked theme stays
  app:stop();app=App.new(h,g);assert(app:start());eq(app.following,false);eq(app.theme_path,REAPERTIPS)
  g.menu=6;app:menu();eq(app.following,true);eq(app.theme_path,zip);eq(h.ext['JustTheStrip/theme_choice'],'')
  assert(g.menus[#g.menus]:find("Follow REAPER's theme",1,true))
  app:stop()
  h.ext['JustTheStrip/theme']='/old/0.3/value.ReaperTheme'     -- the pre-0.4 key is ignored
  h.theme_file=REAPERTIPS;app=App.new(h,g);assert(app:start());eq(app.following,true);eq(app.theme_path,REAPERTIPS);app:stop()
  eq(#h.writes,0)
end)

test('a theme with no layout, or none that loads, borrows the stock Default 7; without one nothing changes', function()
  local fake=dofile('tests/synthetic.lua');local h=fake.host();with_stock(h)
  local Theme=dofile('inspector/theme.lua')
  local zip,missing='tests/fixtures/Zipped theme.ReaperThemeZip','/nonexistent/Classic.ReaperTheme'
  local stock=h.GetResourcePath()..'/ColorThemes/Default_7.0'
  local env={cache=h.cache..'/borrow',mkdir=h.RecursiveCreateDirectory,stock=stock}
  local t=assert(Theme.resolve(zip,env))
  eq(t.layout,'default7');eq(t.borrowed,true);eq(t.borrowed_for,zip);eq(t.live,nil);assert(t.source:find('Default_7.0.ReaperThemeZip',1,true))
  local u=assert(Theme.resolve(missing,env));eq(u.layout,'default7');eq(u.borrowed_for,missing)
  -- the checkbox's own_art keeps a loadable theme's own artwork, but cannot help one that does not load
  env.own_art=true
  local own=assert(Theme.resolve(zip,env));eq(own.layout,'generic');eq(own.borrowed,nil)
  eq(assert(Theme.resolve(missing,env)).borrowed,true);env.own_art=nil
  -- a recognised theme, and the stock theme itself, are never replaced
  local r=assert(Theme.resolve(REAPERTIPS,env));eq(r.layout,'reapertips');eq(r.borrowed,nil)
  local d7=assert(Theme.resolve(stock..'.ReaperThemeZip',env));eq(d7.layout,'default7');eq(d7.borrowed,nil)
  -- the .ReaperTheme beside the archive is tried when the archive is not there
  local only=h.cache..'/borrow-only/Default_7.0';os.execute('mkdir -p "'..h.cache..'/borrow-only"')
  local f=assert(io.open(h.real_res..'/ColorThemes/Default_7.0.ReaperTheme','rb'));local ini=f:read('a');f:close()
  f=assert(io.open(only..'.ReaperTheme','wb'));f:write((ini:gsub('ui_img=[^\r\n]*',function() return 'ui_img='..stock..'.ReaperThemeZip' end)));f:close()
  env.stock=only;local viaini=assert(Theme.resolve(zip,env));eq(viaini.layout,'default7');eq(viaini.borrowed,true)
  -- no stock, or a stock that is not Default 7: today's result
  env.stock='/nonexistent/Default_7.0';eq(Theme.resolve(zip,env).layout,'generic');eq(Theme.resolve(zip,env).borrowed,nil)
  local _,err=Theme.resolve(missing,env);assert(err and err:find('Cannot read'))
  env.stock='tests/fixtures/Zipped theme';eq(Theme.resolve(zip,env).layout,'generic');eq(Theme.resolve(zip,env).borrowed,nil)
  assert(not Theme.resolve(missing,env));eq(Theme.resolve(zip,{cache=env.cache,mkdir=env.mkdir}).layout,'generic')   -- no env.stock at all: as before
  _,err=Theme.resolve('bad\npath',{stock=stock});eq(err,'Invalid theme path')
end)

test('the borrowed Default 7 keeps the follow check, the remembered choice and the checkbox working on the original theme', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx();with_stock(h)
  local App=dofile('inspector/app.lua')
  local zip,missing='tests/fixtures/Zipped theme.ReaperThemeZip','/nonexistent/Classic.ReaperTheme'
  local stockzip=h.GetResourcePath()..'/ColorThemes/Default_7.0.ReaperThemeZip'
  local made,mk=0,h.RecursiveCreateDirectory;h.RecursiveCreateDirectory=function(...) made=made+1;return mk(...) end
  h.ThemeLayout_GetParameter=function(i) if i==0 then return 'mcpBgColR','',42 end end
  h.theme_file=zip
  local app=App.new(h,g);assert(app:start());local t=app.theme
  eq(t.layout,'default7');eq(t.borrowed,true);eq(app.theme_path,zip);eq(app.view.options.status,'');eq(app.following,true)
  local loads=made
  for _=1,95 do app:frame() end
  eq(app.theme,t);eq(t.live,nil);eq(made,loads)                       -- no live values, no reload loop
  h.theme_file=missing;for _=1,31 do app:frame() end                  -- REAPER switched to an unloadable look: still noticed
  eq(app.theme_path,missing);eq(app.theme.borrowed_for,missing);eq(app.theme.layout,'default7');eq(app.view.options.status,'')
  h.theme_file=stockzip;for _=1,31 do app:frame() end                 -- the genuine stock theme: live values apply
  eq(app.theme.layout,'default7');eq(app.theme.borrowed,nil);eq(app.theme.live.mcpBgColR,42)
  h.theme_file=REAPERTIPS;for _=1,31 do app:frame() end;eq(app.theme.layout,'reapertips');eq(app.theme.live.mcpBgColR,42)
  -- the checkbox swaps the borrowed look and the theme's own artwork; a recognised theme is left alone
  local same=app.theme;g.menu=7;app:menu();eq(app.theme,same);app:menu()
  h.theme_file=zip;for _=1,31 do app:frame() end;eq(app.theme.borrowed,true)
  app:menu();eq(app.view.options.full_theme_artwork,true);eq(app.theme.layout,'generic');eq(app.theme.borrowed,nil);eq(app.theme_path,zip)
  app:frame();eq(app.view.theme,app.theme);for _=1,31 do app:frame() end;eq(app.theme.layout,'generic')
  h.theme_file=missing;for _=1,31 do app:frame() end;eq(app.theme.borrowed_for,missing);eq(app.view.options.status,'')
  h.theme_file=zip;for _=1,31 do app:frame() end;eq(app.theme.layout,'generic')
  app:menu();eq(app.view.options.full_theme_artwork,false);eq(app.theme.borrowed,true);eq(app.theme.live,nil);for _=1,31 do app:frame() end;eq(app.theme.live,nil)
  -- a hand-loaded theme is remembered as that file, not as the stock theme
  assert(app:load_path(zip));eq(app.following,false);eq(h.ext['JustTheStrip/theme_choice'],zip);eq(app.theme.borrowed,true)
  h.theme_file=REAPERTIPS;for _=1,31 do app:frame() end;eq(app.theme_path,zip)
  -- a hand-picked path that cannot be read is reported and changes nothing
  local ok,lerr=app:load_path(missing);eq(ok,false);assert(lerr and lerr~='');eq(app.theme_path,zip);eq(h.ext['JustTheStrip/theme_choice'],zip);assert(app.view.options.status~='')
  app:stop();app=App.new(h,g);assert(app:start());eq(app.following,false);eq(app.theme_path,zip);eq(app.theme.borrowed_for,zip);eq(app.theme.live,nil)
  app:stop();eq(#h.writes,0)
end)

test('without a stock Default 7, unrecognised and unloadable themes behave as before', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx();without_stock(h)
  local App=dofile('inspector/app.lua')
  local zip,missing='tests/fixtures/Zipped theme.ReaperThemeZip','/nonexistent/Classic.ReaperTheme'
  h.theme_file=zip;local app=App.new(h,g);assert(app:start())
  eq(app.theme.layout,'generic');eq(app.theme.borrowed,nil);eq(app.view.options.status,'')
  h.theme_file=missing;for _=1,31 do app:frame() end
  assert(app.view.options.status~='');eq(app.theme.layout,'generic');eq(app.theme_path,zip)   -- the error, and the last good theme kept
  g.menu=5;app:menu();eq(app.theme.layout,'generic');app:stop()
  h.theme_file=missing;app=App.new(h,g);assert(app:start());eq(app.theme,nil);assert(app.view.options.status~='');app:stop()
  eq(#h.writes,0)
end)

test('theme archives: read in place, only requested images copied to the cache, checksums enforced', function()
  local Theme=dofile('inspector/theme.lua');local Unzip=dofile('inspector/unzip.lua')
  local fake=dofile('tests/synthetic.lua');local h=fake.host()
  local env={cache=h.cache..'/zip',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  os.execute('rm -rf "'..env.cache..'"')
  local zip='tests/fixtures/Zipped theme.ReaperThemeZip'
  local before=assert(io.open(zip,'rb')):read('a')
  local t=assert(Theme.resolve(zip,env))
  eq(t.row_height,21);eq(t.layout,'generic');eq(t.colors.mcp_fx_normal[1],1);eq(t.colors.mcp_fx_normal[3],3)
  assert(t.dir:find(env.cache,1,true)==1 and t.dir:find('Zipped theme%-%x%x%x%x%x%x%x%x$'))
  local a=assert(Theme.asset(t,'mcp_stored',2));eq(a.width,6);eq(a.height,4);eq(a.scale,2)
  local d=assert(Theme.asset(t,'mcp_deflated',2));eq(d.width,40);eq(d.height,30);eq(d.scale,1)   -- only a 100% copy exists
  eq(Theme.asset(t,'mcp_absent',2),nil)
  eq(assert(io.open(a.path,'rb')):read('a'),assert(Unzip.read(t.zip,'Zipped_unpacked/200/mcp_stored.png')))
  eq(Theme.asset(t,'mcp_stored',2).path,a.path)                                                -- second use reads the cached copy
  -- a .ReaperTheme that points at the archive supplies colour overrides
  local side=assert(Theme.resolve('tests/fixtures/Zipped theme.ReaperTheme',env))
  eq(side.colors.mcp_fx_normal[1],9);eq(side.colors.mcp_sends_normal[1],4);eq(side.dir,t.dir)
  local _,err=Theme.resolve(zip);assert(err:find('cache'))
  -- damage is reported, never drawn
  local bad=env.cache..'/bad.ReaperThemeZip';local at=before:find('IDAT',1,true)
  local f=assert(io.open(bad,'wb'));f:write(before:sub(1,at+5)..string.char((before:byte(at+6)+1)%256)..before:sub(at+7));f:close()
  local z=assert(Unzip.open(bad));local data,why=Unzip.read(z,'Zipped_unpacked/200/mcp_stored.png');eq(data,nil);assert(why:find('checksum'))
  eq(Unzip.open('README.md'),nil)
  eq(assert(io.open(zip,'rb')):read('a'),before)
end)

test('generic strip borrows only compatible mute and solo art and preserves clicks', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local env={cache=h.cache..'/generic-art',mkdir=h.RecursiveCreateDirectory}
  local theme=assert(Theme.resolve(flat_generic(h),env))
  eq(theme.layout,'generic')
  -- The synthetic gfx does not decode PNGs. Model the measured pink perimeter
  -- of this theme's 200% mute/solo sheets; the offline preview uses the real pixels.
  local getpixel=g.getpixel
  g.getpixel=function()
    local p=g.images[g.dest] or ''
    if (p:find('/200/track_mute_',1,true) or p:find('/200/track_solo_',1,true)) and
      (g.x==0 or g.y==0 or g.x==121 or g.y==41) then return 1,0,1 end
    return getpixel()
  end
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme)
  g.ext_retina=2;g.w=244;g.h=1400;v:frame()
  local drawn={}
  for _,b in ipairs(g.blits) do
    local n=g.images[b[1]]:match('([^/]+)%.png$'):gsub('^%d+_','')
    drawn[n]=true
    assert(n:find('^mcp_fxlist_') or n:find('^mcp_sendlist_') or n=='track_mute_off' or n=='track_solo_off',n)
  end
  assert(drawn.track_mute_off and drawn.track_solo_off,'theme buttons actually blitted')
  eq(#v.bitmaps.missing,0)
  local text={};for _,c in ipairs(g.calls) do if c[1]=='drawstr' then text[c[2]]=true end end
  for _,label in ipairs({'rec','FX','I/O','trim'}) do assert(text[label],label) end
  for _,id in ipairs({'B_MUTE','I_SOLO','I_RECARM','I_RECMON','FX','I_FXEN','D_VOL','D_PAN','I_AUTOMODE','fx1','output'}) do assert(v.hits[id],id) end
  local hit=v.hits.B_MUTE;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(h.a.values.B_MUTE,1);eq(h.open,0)
  -- A sheet with an incomplete third frame falls back to the labelled button.
  local a=assert(v.bitmaps.cache.track_mute_on);a.w=121
  g.calls={};g.blits={};v:frame()
  local plain=false;for _,c in ipairs(g.calls) do if c[1]=='drawstr' and c[2]=='M' then plain=true end end
  assert(plain);for _,b in ipairs(g.blits) do assert(b[1]~=a.slot) end
end)

test('cache folder names are plain ASCII whatever the archive is called, and a failed cache is reported', function()
  local Theme=dofile('inspector/theme.lua')
  local fake=dofile('tests/synthetic.lua');local h=fake.host()
  local env={cache=h.cache..'/dash',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  os.execute('rm -rf "'..env.cache..'"');env.mkdir(env.cache)
  local zip=env.cache..'/Zipped \226\128\147 Th\195\168me.ReaperThemeZip'      -- en dash and an accent in the name
  local f=assert(io.open(zip,'wb'));f:write(assert(io.open('tests/fixtures/Zipped theme.ReaperThemeZip','rb')):read('a'));f:close()
  local previous=os.setlocale(nil,'ctype');os.setlocale('en_US.UTF-8','ctype')   -- as inside a desktop application
  local ok,err=pcall(function()
    local t=assert(Theme.resolve(zip,env))
    assert(not t.dir:sub(#env.cache+1):find('[^A-Za-z0-9 _%-/]'),t.dir)
    assert(Theme.asset(t,'mcp_stored',2),'image cached');eq(t.error,nil)
    -- a cache that cannot be written says so instead of quietly losing the artwork
    local stuck=assert(Theme.resolve(zip,{cache='/nonexistent/just-the-strip',mkdir=function() end}))
    eq(Theme.asset(stuck,'mcp_stored',2),nil);assert(stuck.error and stuck.error:find('cache'))
  end)
  os.setlocale(previous,'ctype');assert(ok,err)
end)

test('Reapertips v1.95 gets its own strip: every control from its own artwork at native size', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/v195',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  local theme=assert(Theme.resolve(home..'Reapertips Theme.ReaperThemeZip',env))
  eq(theme.layout,'reapertips2');eq(theme.version,1);eq(theme.param('mcp_sidebar_w'),86);eq(theme.param('absent',7),7)
  eq(assert(Theme.resolve(REAPERTIPS)).layout,'reapertips')                      -- v1.90 keeps the first layout
  local light=assert(Theme.resolve(home..'Reapertips Theme \226\128\147 Light.ReaperThemeZip',env))
  eq(light.version,3);eq(light.param('mcp_dim_sel_strength'),0)
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  local function at(hgt) g.ext_retina=2;g.w=172;g.h=hgt*2;v:frame() end
  at(500);eq(#v.bitmaps.missing,0)                                                -- short strip: input box only
  local arm,mute,solo,fx=v.hits.I_RECARM,v.hits.B_MUTE,v.hits.I_SOLO,v.hits.FX
  eq(arm.w,21);eq(arm.h,21);eq(mute.w,21);eq(mute.x,arm.x);eq(solo.y-mute.y,23)
  eq(fx.x,5);eq(fx.w,57);eq(v.hits.I_FXEN.x,62);eq(v.hits.I_FXEN.w,18)
  assert(v.hits.I_RECINPUT and v.hits.I_RECINPUT.w<60);eq(v.hits.I_RECMODE,nil)
  assert(v.hits.I_AUTOMODE.y<v.hits.B_PHASE.y,'envelope sits above polarity in v1.95')
  eq(v.hits.D_VOL.x,31);assert(v.layout.meter)
  at(700)                                                                         -- tall strip: full-width input box and record mode
  assert(v.hits.I_RECINPUT.w>70 and v.hits.I_RECMODE and v.hits.I_RECMODE.y>v.hits.I_RECINPUT.y)
  for _,id in ipairs({'D_PAN','IO','I_RECMON','name','output','fx1'}) do assert(v.hits[id],id) end
  local hit=v.hits.B_MUTE;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(h.a.values.B_MUTE,1)
  g.w=130;v:frame();for _,id in ipairs({'D_VOL','B_MUTE','I_RECARM','FX'}) do local k=v.hits[id];assert(k.x>=0 and k.x+k.w<=66,id) end
end)

test('6-style keeps v1.90 geometry and adapts Default 6 to its native art and section sizes', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/d6',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  local theme=assert(Theme.resolve(home..'Default_6.0.ReaperThemeZip',env))
  local custom=assert(Theme.resolve(REAPERTIPS))
  eq(theme.layout,custom.layout);eq(theme.row_height,16)
  local View,Model=strip_view(),dofile('inspector/model.lua')
  local v=View.new(h,g,Model.new(h),theme,{output_strip=false})
  for _,density in ipairs({1,1.5,2}) do
    g.ext_retina=density;g.w=188;g.h=2186;v:frame()
    assert(v.bitmaps.cache.mcp_pan_knob_small);eq(v.bitmaps.cache.mcp_pan_knob_large,nil)
    assert(v.hits.I_RECINPUT and v.hits.INFX and v.hits.I_RECMODE)
    assert(v.hits.I_RECINPUT.y<v.hits.INFX.y and v.hits.INFX.y<v.hits.I_RECMODE.y)
    assert(v.bitmaps.cache.mcp_fx_in_empty_ol)
    assert(v.hits.D_PAN.w<28);assert(v.hits.D_VOL and v.hits.IO and v.hits.B_PHASE)
    eq(#v.bitmaps.missing,0)
  end
  g.ext_retina=2;g.w=172;g.h=800;v:frame();eq(v.hits.INFX,nil);eq(v.hits.I_RECINPUT,nil)
  assert(v.hits.I_RECMODE);eq(#h.writes,0)
  local c=View.new(h,g,Model.new(h),custom,{output_strip=false})
  g.h=2186;c:frame();assert(c.bitmaps.cache.mcp_pan_knob_large);eq(c.hits.D_PAN.w,28);eq(c.hits.INFX,nil)
  v:frame();local hit=v.hits.INFX
  g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(h.writes[#h.writes][1],'fx');eq(h.writes[#h.writes][3],0x1000000)
  eq(assert(Theme.resolve(home..'Instrument_6_MTL.ReaperThemeZip',env)).layout,'generic')
end)

test('6-style recognises compatible geometry without relying on a theme name', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local Theme,View,Model=dofile('inspector/theme.lua'),strip_view(),dofile('inspector/model.lua')
  local home=THEME_HOME
  local dir=h.cache..'/6-style-variant'
  local env={cache=dir,mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  local stock=assert(Theme.resolve(home..'Default_6.0.ReaperThemeZip',env))
  local neptune=assert(Theme.resolve(home..'Neptune VI.ReaperThemeZip',env))
  local jmod=assert(Theme.resolve(home..'Neptune VI_JMod.ReaperTheme',env))
  local function render(theme)
    local v=View.new(h,g,Model.new(h),theme,{output_strip=false})
    g.ext_retina=2;g.w=188;g.h=1500;v:frame();return v
  end
  local base=render(stock)
  for _,theme in ipairs({neptune,jmod}) do
    eq(theme.layout,stock.layout);assert(theme.stock6)
    local v=render(theme)
    assert(v.bitmaps.cache.mcp_pan_knob_small and v.bitmaps.cache.mcp_volthumb)
    eq(v.hits.I_RECARM.y,v.hits.INFX.y+base.hits.I_RECARM.y-base.hits.INFX.y-2)
    eq(v.hits.name.h,base.hits.name.h+1)
  end
  eq(#h.writes,0)
  local function classify(cfg)
    local f=assert(io.open(dir..'/rtconfig.txt','w'));f:write(cfg);f:close()
    return assert(Theme.resolve(dir,env)).layout
  end
  eq(classify(neptune.rtconfig),stock.layout)
  local changed,n=neptune.rtconfig:gsub('(%[0 19 21 )20(%])','%138%2',1)
  eq(n,1);eq(classify(changed),'generic')
  changed,n=neptune.rtconfig:gsub('%[0 %-2 36 24%]','[0 -12 36 24]',1)
  eq(n,1);eq(classify(changed),'generic')
  for _,file in ipairs({'phaselab-theme-2.0-colored.ReaperThemeZip','phaselab-theme-2.0-uncolored.ReaperThemeZip',
      'phaselab-theme-uncoloredTCP_1.3_Custom.ReaperTheme','phaselab-theme-uncoloredTCP_1.3.zip'}) do
    local theme=assert(Theme.resolve(home..file,env))
    assert(theme.stock6,file..' resolved as '..theme.layout)
    local v=render(theme)
    for _,id in ipairs({'I_RECARM','B_MUTE','I_SOLO'}) do eq(v.hits[id].w,20);eq(v.hits[id].h,20) end
    eq(v.hits.I_RECARM.x,v.hits.I_RECMON.x)
    eq(v.hits.D_VOL.w,24);eq(v.hits.FX.w,base.hits.FX.w-1)
    assert(v.bitmaps.cache.mcp_volthumb and v.bitmaps.cache.mcp_recarm_off)
    assert(v.bitmaps.cache.track_mute_off and v.bitmaps.cache.track_phase_norm)
    eq(classify(theme.rtconfig),stock.layout)
  end
end)

test('PhaseLab colour bar stays behind the controls; pan marker and record-arm surround come from its art', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local chosen,tall=true,true
  h.IsTrackSelected=function(track) return chosen and track==h.a end
  local Theme,View,Model=dofile('inspector/theme.lua'),strip_view(),dofile('inspector/model.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/phasefooter',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  -- The synthetic gfx does not decode PNGs: model the measured guide lines of the 200% art.
  g.getpixel=function()
    local name=(g.images[g.dest] or ''):match('/200_([%w_]+)%.png$')
    if tall and (name=='mcp_idxbg' or name=='mcp_idxbg_sel') and g.x==0 then
      if g.y<2285 then return 1,1,0 end
      if g.y<2325 then return 1,0,1 end
    elseif (name=='mcp_recarm_off_ol' or name=='mcp_mute_off_ol') and ((g.y==0 and g.x<15) or (g.x==0 and g.y<3)) then
      return 1,0,1
    end
    return .2,.2,.2
  end
  local function frame(theme)
    local v=View.new(h,g,Model.new(h),theme,{output_strip=false})
    local pointers=0;v.pointer=function() pointers=pointers+1 end
    g.w=188;g.h=1500;g.blits={};v:frame()
    local first,last={}, {}
    for i,b in ipairs(g.blits) do
      local name=g.images[b[1]]:match('/200_([%w_]+)%.png$') or g.images[b[1]]:match('([%w_]+)%.png$')
      first[name]=first[name] or i;last[name]=i
    end
    return v,first,last,pointers
  end
  local theme=assert(Theme.resolve(home..'phaselab-theme-2.0-colored.ReaperThemeZip',env))
  eq(theme.colors.col_seltrack2[1],73)
  local v,first,last,pointers=frame(theme)
  assert(first.mcp_bgsel and first.mcp_bgsel<first.mcp_idxbg_sel,'mixer background goes under the colour bar')
  assert(first.mcp_extmixbgsel<first.mcp_fxlist_bg and first.mcp_fxlist_bg<first.mcp_fxlist_norm,'insert list background sits between rack backing and cells')
  eq(v.hits.I_RECARM.y,v.layout.S-16) -- the theme's own offset: its surround must meet the fader panel
  eq(first.mcp_idxbg,nil)
  for _,front in ipairs({'mcp_fx_norm','mcp_pan_knob_small','mcp_recarm_off','mcp_volthumb','mcp_recmode_in'}) do
    assert(first[front] and last.mcp_idxbg_sel<first[front],front..' must be drawn over the colour bar')
  end
  for _,b in ipairs(g.blits) do
    if g.images[b[1]]:match('/200_mcp_idxbg_sel%.png$') then
      assert(b[9]>=v.layout.T*2 and b[9]+b[11]<=g.h,'colour bar left the lower strip')
      eq(b[7],b[11]) -- never stretched vertically
    end
  end
  -- The theme's own marker frames replace the generated pointer line.
  eq(pointers,0)
  local stack=g.blits[first.mcp_pan_knob_stack];eq(stack[6],40);eq(stack[7],40);eq(stack[5],17*40)
  assert(first.mcp_pan_knob_small<first.mcp_pan_knob_stack)
  -- The record-arm surround is the button's guided overlay; an overlay without guide lines is not one.
  assert(first.mcp_recarm_off<first.mcp_recarm_off_ol)
  h.a.values.I_RECARM=1
  local _,armed=frame(theme)
  assert(armed.mcp_recarm_on and not armed.mcp_recarm_on_ol and not armed.mcp_recarm_off_ol)
  h.a.values.I_RECARM=0;chosen=false
  local _,plain=frame(theme)
  assert(plain.mcp_idxbg and plain.mcp_bg and not plain.mcp_idxbg_sel and not plain.mcp_bgsel)
  -- Stock 6 has no such art: its footer stays in the footer and REAPER's pointer line remains.
  local stock=assert(Theme.resolve(home..'Default_6.0.ReaperThemeZip',env));tall=false
  local _,sfirst,_,spointers=frame(stock)
  eq(spointers,1);eq(sfirst.mcp_pan_knob_stack,nil)
  assert(sfirst.mcp_mute_off<sfirst.mcp_mute_off_ol,'stock overlay (button shadow) follows its button')
  for _,b in ipairs(g.blits) do
    if g.images[b[1]]:match('mcp_idxbg') then assert(b[9]>=g.h-60,'stock footer left its tile') end
  end
  eq(#h.writes,0)
end)

test('6-style uses the guided mixer background behind pan without covering the footer', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.IsTrackSelected=function(track) return track==h.a end
  local Theme,View,Model=dofile('inspector/theme.lua'),strip_view(),dofile('inspector/model.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/panbg',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  local function render(theme,margin)
    g.w=376;g.h=1500;g.blits={}
    g.getpixel=function()
      if (g.images[g.dest] or ''):match('/200_mcp_bg[^/]*%.png$') then
        -- Actual 200% PNG guides: two pink pixels along the top, a longer left guide.
        if (g.x==0 and g.y<margin) or (g.y==0 and g.x<2) then return 1,0,1 end
      end
      return .3,.3,.3
    end
    local v=View.new(h,g,Model.new(h),theme);v.choice[h.a.guid]=h.b;v:frame();return v
  end
  local function draws(v)
    local count={}
    for _,b in ipairs(g.blits) do
      local asset=g.images[b[1]]:match('/200_(mcp_bg%a*)%.png$')
      if asset then
        local T,S=v.layout.T,v.layout.S
        eq(b[5],65);eq(b[9],(T+32)*2);eq(b[11],(S-T-32)*2)
        count[asset]=(count[asset] or 0)+b[10]
      end
    end
    return count
  end
  local neptune=assert(Theme.resolve(home..'Neptune VI.ReaperThemeZip',env))
  local v=render(neptune,324);local count=draws(v)
  eq(count.mcp_bgsel,188);eq(count.mcp_bg,188)
  eq(next(draws(render(neptune,66))),nil) -- same structure, but the protected area no longer fits
  eq(next(draws(render(assert(Theme.resolve(home..'Default_6.0.ReaperThemeZip',env)),66))),nil)
  eq(#h.writes,0)
end)

test('Default 6 and 7 families paint theme rack backing before slots and fall back if absent', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local Theme,View,Model=dofile('inspector/theme.lua'),strip_view(),dofile('inspector/model.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/rackbg',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  g.w=376;g.h=1500
  local load=g.loadimg;local missing={}
  g.loadimg=function(i,path)
    if missing[path:match('([^/]+)%.png$')] then return -1 end
    return load(i,path)
  end
  local function render(theme)
    g.blits={};View.new(h,g,Model.new(h),theme):frame()
    local names={}
    for _,b in ipairs(g.blits) do
      local name=g.images[b[1]]:match('([^/]+)%.png$')
      names[#names+1]=name
    end
    return names
  end
  for _,file in ipairs({'Neptune VI.ReaperThemeZip','MK_Colored_Stripes_v5.3.ReaperThemeZip'}) do
    local theme=assert(Theme.resolve(home..file,env))
    missing={}
    local names=render(theme)
    assert(names[1]=='mcp_extmixbgsel',file..': '..tostring(names[1]))
    assert(names[2]:match('mcp_fxlist_norm$'))
    assert(table.concat(names,','):find(',mcp_extmixbg,',1,true)) -- unselected output strip
    missing.mcp_extmixbgsel=true
    eq(render(theme)[1],'mcp_extmixbg')
    missing.mcp_extmixbg=true
    eq(render(theme)[1],names[2])
  end
  eq(#h.writes,0)
end)

test('Reapertips racks composite selected artwork over track colour before drawing slots', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local Theme,View,Model=dofile('inspector/theme.lua'),strip_view(),dofile('inspector/model.lua')
  local selected=true
  h.IsTrackSelected=function(t) return t==h.a and selected end
  h.GetTrackColor=function(t) return t==h.a and 0x1000001 or 0 end
  h.ColorFromNative=function() return 230,40,160 end
  g.w=344;g.h=1800
  for _,file in ipairs({'Reapertips Theme_Custom2.ReaperTheme','Reapertips Theme.ReaperThemeZip','Reapertips Theme \226\128\147 Light.ReaperThemeZip'}) do
    local theme=assert(Theme.resolve(THEME_HOME..file,{cache=h.cache..'/tips-rack',mkdir=h.RecursiveCreateDirectory}))
    local v=View.new(h,g,Model.new(h),theme)
    local rect=v.rect;local draw
    local events={}
    v.rect=function(self,x,y,w,ht,color)
      events[#events+1]={kind='rect',x=x,y=y,color=color}
      return rect(self,x,y,w,ht,color)
    end
    v:frame()
    draw=v.bitmaps.draw
    v.bitmaps.draw=function(self,name,...)
      events[#events+1]={kind='art',name=name}
      return draw(self,name,...)
    end
    for _,state in ipairs({true,false}) do
      selected=state;events={};v:frame()
      local backing,slot,under
      for i,e in ipairs(events) do
        if not backing and e.kind=='rect' and e.x==0 and e.y==0 then under=e.color end
        if not backing and e.name==(state and 'mcp_extmixbgsel' or 'mcp_extmixbg') then backing=i end
        if not slot and e.name=='mcp_fxlist_norm' then slot=i end
      end
      assert(backing and slot and backing<slot,file..': rack artwork must precede slots')
      eq(under[1],230);eq(under[2],40);eq(under[3],160)
    end
  end
  eq(#h.writes,0)
end)

test('rack backing with touching vertical guides stretches a middle row, not the black foot', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local Theme,View,Model=dofile('inspector/theme.lua'),strip_view(),dofile('inspector/model.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/reark',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  local theme=assert(Theme.resolve(home..'reARK_6.73.ReaperThemeZip',env))
  g.getpixel=function()
    if (g.images[g.dest] or ''):match('/200_mcp_extmixbgsel%.png$') then
      -- Guide runs from the real 85x9 reARK selected backing.
      local x,y=g.x,g.y
      if y==0 and x<2 or x==84 and y==8 then return 1,1,0 end
      if x==0 and y==1 or x==84 and y>=2 and y<8 or y==0 and x>=2 and x<25 or y==8 and x>=61 and x<84 then return 1,0,1 end
    end
    return .2,.2,.2
  end
  g.w=188;g.h=1500
  local v=View.new(h,g,Model.new(h),theme,{output_strip=false});v:frame()
  local stretched=false
  for _,b in ipairs(g.blits) do
    if g.images[b[1]]:match('/200_mcp_extmixbgsel%.png$') and b[11]>10 then
      eq(b[5],2);eq(b[7],1);stretched=true
    end
  end
  assert(stretched,'missing stretched rack backing')
end)

test('Default 7 gets its own strip, built from base art plus overlays, following Theme Adjuster values', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/d7',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  local theme=assert(Theme.resolve(home..'Default_7.0.ReaperThemeZip',env))
  eq(theme.layout,'default7');eq(theme.row_height,18);eq(theme.param('LayoutA-verboseMcp'),0);eq(theme.param('mcpBgColR'),129)
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  local function at(hgt) g.ext_retina=2;g.w=184;g.h=hgt*2;v:frame() end
  at(640);eq(#v.bitmaps.missing,0)
  local loaded={};for _,p in pairs(g.images) do loaded[p:match('([^/]+)%.png$'):gsub('^200_','')]=true end
  for _,n in ipairs({'track_mute_off','track_mute_off_ol','track_recarm_off_ol','mcp_io_s_ol','mcp_fx_norm','track_fxon_v_ol','dropdownBg_h','tcp_pan_knob_small','mcp_volthumb'}) do assert(loaded[n],n) end
  local mute,solo,io,fx,byp,env_,phase=v.hits.B_MUTE,v.hits.I_SOLO,v.hits.IO,v.hits.FX,v.hits.I_FXEN,v.hits.I_AUTOMODE,v.hits.B_PHASE
  eq(mute.w,20);eq(mute.h,20);eq(mute.x,92-32+6);eq(solo.y,mute.y+20);eq(io.y,solo.y+26);eq(io.h,22)
  eq(fx.y,io.y+28);eq(byp.y,fx.y+20);eq(byp.h,16);eq(env_.y,byp.y+22);eq(phase.y,env_.y+28)
  eq(v.hits.I_RECINPUT.w,80);eq(v.hits.I_RECMODE.w,40);assert(v.hits.INFX);eq(v.hits.I_RECARM.w,24)
  local compact=v.hits.D_PAN.y-v.hits.I_RECINPUT.y
  theme.live={['LayoutA-verboseMcp']=1};v:frame()                        -- Theme Adjuster: verbose
  eq(v.hits.IO.h,32);eq(v.hits.D_PAN.y-v.hits.I_RECINPUT.y,compact+14);eq(theme.param('LayoutA-verboseMcp'),1)
  theme.live={['LayoutA-mcpNormalShowRoute']=0};v:frame();eq(v.hits.IO,nil);assert(v.hits.FX.y<fx.y)
  theme.live=nil
  at(470);assert(v.hits.B_MUTE and v.hits.FX);eq(v.hits.B_PHASE,nil)      -- short strip: lowest buttons are left out, not squeezed
  for _,k in pairs(v.hits) do assert(k.y+k.h<=470+.01,k.id) end
  local hit=v.hits.INFX;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(h.writes[#h.writes][1],'fx');eq(h.writes[#h.writes][3],0x1000000)   -- input FX chain
end)

test('80gray: every supported edition gets the theme\'s own rows, sizes and colours; a changed script stays generic', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/g80',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  for _,edition in ipairs({'Classic','D3','Everforest Light','MP Classic','MP Machine','MP Octagon','MP Pro','MP Ristretto','MP Spectrum'}) do
    local t=assert(Theme.resolve(home..'80gray v2.2 '..edition..'.ReaperThemeZip',env))
    eq(t.layout,'gray80');eq(t.row_height,14);eq(t.send_row_height,18)
    for _,k in ipairs({'bg','bg_sel','idx','idx_sel','on_light','on_dark','bar','bar_sel','label','readout','line'}) do assert(t.gray80[k],edition..' '..k) end
  end
  local theme=assert(Theme.resolve(home..'80gray v2.2 Classic.ReaperThemeZip',env))
  eq(theme.gray80.bg[1],45);eq(theme.gray80.bg_sel[1],57);eq(theme.gray80.bar_sel[1],211);eq(theme.gray80.bar[1],38)
  eq(theme.param('p_mcp_indicator_width'),3);eq(theme.param('p_mcp_diagram_height'),16)
  local light=assert(Theme.resolve(home..'80gray v2.2 Everforest Light.ReaperThemeZip',env));eq(light.gray80.bg[1],255);eq(light.gray80.label[1],92)
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;g.blits={};g.calls={};v:frame() end
  -- The theme's default 63 pt strip: every control where its script puts it.
  at(63,700);eq(#v.bitmaps.missing,0)
  local T,RS,RB=v.layout.T,v.layout.S,v.layout.B
  eq(RS,T+44);eq(RB,700-16-16-4-16)
  local k=v.hits
  local function box(hit,x,y,w,hh) eq(hit.x,x);eq(hit.y,y);eq(hit.w,w);eq(hit.h,hh) end
  box(k.FX,3.5,T+3,22,18);box(k.I_FXEN,25.5,T+3,13,18);box(k.I_AUTOMODE,40,T+4,22,18);box(k.B_PHASE,46,T+23,13,18)
  box(k.D_PAN,2,T+24,41,14);box(k.B_MUTE,43,RS,18,18);box(k.I_SOLO,43,RS+18,18,18);box(k.IO,43,RS+37,20,20)
  box(k.I_RECARM,45,RB-14,14,14);box(k.I_RECMON,45,RB-29,14,14);box(k.INFX,45,RB-44,14,14)
  box(k.D_VOL,2,RS,16,RB-RS);box(k.meter,23,RS+1,17,RB-RS-2);eq(k.I_RECINPUT,nil)
  local loaded={};for _,p in pairs(g.images) do loaded[p:match('([^/]+)%.png$')]=true end
  for _,n in ipairs({'track_mute_off','track_solo_off','track_recarm_off','track_monitor_off','track_fx_in_empty','track_env','track_phase_norm','mcp_volbg','mcp_volthumb','mcp_panbg','mcp_panthumb','mcp_custom_meter_bg','mcp_diagram_dot'}) do assert(loaded[n],n) end
  local routing;for n in pairs(loaded) do if n:match('^mcp_io') then routing=true end end;assert(routing)
  -- Wider panels: controls keep their size; the right column follows the edge, the top pair stays centred.
  for _,w in ipairs({63,86,122,200}) do
    at(w,700);k=v.hits
    eq(k.B_MUTE.x,w-20);eq(k.B_MUTE.w,18);eq(k.I_RECARM.x,w-18);eq(k.FX.x,-5+(w-46)/2);eq(k.meter.w,w-46)
    local order={}
    for _,id in ipairs({'FX','I_FXEN','I_AUTOMODE','B_PHASE','D_PAN','B_MUTE','I_SOLO','IO','I_RECARM','I_RECMON','INFX','D_VOL','meter','name'}) do order[#order+1]=assert(k[id],id) end
    for i,a in ipairs(order) do
      assert(a.x>=0 and a.x+a.w<=w+.01 and a.y+a.h<=700.01,a.id..' leaves the strip at '..w)
      for j=i+1,#order do local b=order[j]
        assert(a.x+a.w<=b.x or b.x+b.w<=a.x or a.y+a.h<=b.y or b.y+b.h<=a.y,a.id..' overlaps '..b.id..' at '..w)
      end
    end
  end
  -- Stereo and dual pan swap the slider for two knobs; send rows are taller than insert rows.
  h.a.values.I_PANMODE=5;at(86,700);box(v.hits.D_PAN,-3+40/3,T+24,17,17);box(v.hits.D_WIDTH,12+40*.66,T+24,17,17)
  h.a.values.I_PANMODE=6;at(86,700);assert(v.hits.D_DUALPANL and v.hits.D_DUALPANR);eq(v.hits.D_PAN,nil)
  h.a.values.I_PANMODE=3;at(86,700)
  eq(v.hits.fxadd2.y-v.hits.fx1.y,14);eq(v.hits.output.h,18)
  local hit=v.hits.B_MUTE;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(h.writes[#h.writes][2],'B_MUTE');eq(#h.writes,1)
  -- Master as the output strip: its own bottom rows, a solo button and a working mono switch; none on a track.
  v.options.output_strip=true;at(200,700);k=v.hits
  assert(k['out:I_SOLO'] and k['out:MONO'] and k['out:IO']);eq(k['out:B_PHASE'],nil);eq(k['out:name'],nil);eq(k.MONO,nil)
  eq(k['out:MONO'].y,T+23);eq(k['out:MONO'].x,100+100-20)
  eq(k['out:D_VOL'].h,(700-16-4-16)-RS)                       -- no routing-diagram row under the master
  local before=#h.writes;h.commands={}
  hit=k['out:MONO'];g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(h.commands[#h.commands],40917);eq(#h.commands,1);eq(#h.writes,before)
  assert(not dofile('inspector/model.lua').new(h):master_mono(v.snapshot),'only the master has a mono switch')
  -- Recognised by its script, not its name: one changed size falls back to the generic strip.
  local changed,n=theme.rtconfig:gsub('%[26 __y 18 18 0 0 0 0%]','[26 __y 20 18 0 0 0 0]')
  assert(n>0);os.execute('mkdir -p "'..env.cache..'/changed"')
  local f=assert(io.open(env.cache..'/changed/rtconfig.txt','w'));f:write(changed);f:close()
  local other=assert(Theme.resolve(env.cache..'/changed',env));eq(other.layout,'generic');eq(other.gray80,nil);eq(other.send_row_height,nil)
end)

test('theFRXST: name on top, racks inside the strip, bottom-anchored panel; the meter gives way on narrow strips', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/frxst',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  local theme=assert(Theme.resolve(home..'theFRXST 3.three.ReaperThemeZip',env))
  eq(theme.layout,'frxst');eq(theme.row_height,23);eq(theme.send_row_height,27)
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;v:frame() end
  -- The theme's own 124 pt strip: each control at the script's rectangle, 1 pt lower as the mixer shows it.
  at(124,800);eq(#v.bitmaps.missing,0)
  local k=v.hits;local function Y(y) return 800-343+y end
  local function box(hit,x,y,w,hh) eq(hit.x,x);eq(hit.y,y);eq(hit.w,w);eq(hit.h,hh) end
  box(k.FX,7,Y(59),25,25);box(k.I_FXEN,30,Y(61),20,21);box(k.IO,94,Y(59),22,25)
  box(k.I_RECINPUT,7,Y(84),80,25);box(k.INFX,87,Y(84),30,25);box(k.I_RECMON,9,Y(109),106,25)
  box(k.D_PAN,13,Y(169),36,21);box(k.I_AUTOMODE,7,Y(226),25,25);box(k.B_PHASE,32,Y(226),22,25)
  box(k.B_MUTE,13,Y(262),36,25);box(k.I_SOLO,13,Y(287),36,25);box(k.I_RECARM,13,Y(312),36,25)
  box(k.D_VOL,52,Y(145),22,191);box(k.meter,77,Y(145)+1,36,189)
  eq(k.D_WIDTH,nil)                                                   -- shown, but only live in stereo pan mode
  eq(k.fx1.y,23);eq(k.fx1.x,5);eq(k.fxadd2.y-k.fx1.y,23);eq(k.output.h,27);assert(k.output.y+27<=Y(51))
  eq(k.name.y,0);assert(k.name.y+k.name.h<=k.fx1.y)
  -- Narrower and wider panels: left column and fader stay put, right-hand controls follow the edge,
  -- and the meter takes the difference until there is no room for it.
  for _,w in ipairs({86,100,124,172}) do
    at(w,800);k=v.hits;local d=w-124
    eq(k.IO.x,94+d);eq(k.INFX.x,87+d);eq(k.I_RECINPUT.w,80+d);eq(k.I_RECMON.w,106+d);eq(k.D_VOL.x,52);eq(k.B_MUTE.x,13)
    eq(k.meter~=nil,38+d>=10);eq(v.layout.meter,38+d>=10)
    if k.meter then eq(k.meter.w,36+d);assert(k.meter.x+k.meter.w<=w-4) end
    local order={}
    for _,id in ipairs({'name','FX','I_FXEN','IO','I_RECINPUT','INFX','I_RECMON','D_PAN','I_AUTOMODE','B_PHASE','B_MUTE','I_SOLO','I_RECARM','D_VOL'}) do order[#order+1]=assert(k[id],id) end
    if k.meter then order[#order+1]=k.meter end
    for i,a in ipairs(order) do
      assert(a.x>=0 and a.x+a.w<=w+.01 and a.y+a.h<=800.01,a.id..' leaves the strip at '..w)
      for j=i+1,#order do local b=order[j]
        -- Two pairs of the theme's own rectangles overlap by 2 pt.
        local own=(a.id=='FX' and b.id=='I_FXEN') or (a.id=='B_PHASE' and b.id=='D_VOL')
        assert(own or a.x+a.w<=b.x or b.x+b.w<=a.x or a.y+a.h<=b.y or b.y+b.h<=a.y,a.id..' overlaps '..b.id..' at '..w)
      end
    end
  end
  h.a.values.I_PANMODE=5;at(124,800);box(v.hits.D_WIDTH,13,Y(194),36,21)
  h.a.values.I_PANMODE=6;at(124,800);assert(v.hits.D_DUALPANL and v.hits.D_DUALPANR);eq(v.hits.D_PAN,nil)
  h.a.values.I_PANMODE=3
  -- Master as the output strip: its own rows, mono switch, no input rows.
  v.options.output_strip=true;at(248,800);k=v.hits
  box(k['out:MONO'],124+12,Y(138),35,25);box(k['out:D_VOL'],124+49,Y(88),22,249);box(k['out:B_MUTE'],124+12,Y(262),36,25)
  assert(k['out:I_SOLO'] and k['out:IO'] and k['out:FX']);eq(k['out:I_RECINPUT'],nil);eq(k['out:I_RECMON'],nil);eq(k['out:I_RECARM'],nil);eq(k['out:name'],nil)
  local before=#h.writes
  local hit=k.I_SOLO;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(#h.writes,before+1);eq(h.writes[#h.writes][2],'I_SOLO')
  -- Recognised by its script: one changed rectangle falls back to the generic strip.
  local changed,n=theme.rtconfig:gsub('%[13 262 36 25 0 1 0 1%]','[13 262 38 25 0 1 0 1]')
  assert(n>0);os.execute('mkdir -p "'..env.cache..'/changed"')
  local f=assert(io.open(env.cache..'/changed/rtconfig.txt','w'));f:write(changed);f:close()
  local other=assert(Theme.resolve(env.cache..'/changed',env));eq(other.layout,'generic');eq(other.send_row_height,nil)
end)

test('Mydaw: top rows hang from the panel top, the button column and name from the bottom, at any strip width', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/mydaw',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  local theme=assert(Theme.resolve(home..'Mydaw.ReaperThemeZip',env))
  eq(theme.layout,'mydaw');eq(theme.row_height,15);eq(theme.send_row_height,18)
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;v:frame() end
  -- The theme's default 80 pt strip with its full 380 pt panel.
  at(80,800);eq(#v.bitmaps.missing,0)
  local k=v.hits;local T=420;local function B(y) return 800-380+y end
  local function box(hit,x,y,w,hh) assert(math.abs(hit.x-x)<.001,hit.id..' x '..hit.x);eq(hit.y,y);eq(hit.w,w);eq(hit.h,hh) end
  local x0=14                                                        -- 0.33 of the width, less the fraction of a pixel, minus 12
  box(k.FX,4,T+4,24,15);box(k.I_FXEN,51,T+4,24,15);box(k.I_RECINPUT,4,T+31,72,15)
  box(k.INFX,4,T+50,15,15);box(k.I_RECMON,30,T+50,21,15);box(k.I_RECMODE,61,T+50,15,15);box(k.IO,4,T+69,72,15)
  box(k.meter,80*.66-6,T+110,15,246);box(k.D_VOL,80*.66+5,T+103,22,246)
  box(k.D_PAN,x0-7,B(227),38,38);box(k.B_MUTE,x0,B(274),25,25);box(k.B_PHASE,x0,B(303),25,15)
  box(k.I_SOLO,x0,B(322),25,15);box(k.I_RECARM,x0,B(341),25,15);box(k.name,0,B(359),80,21)
  eq(k.fxadd2.y-k.fx1.y,15);eq(k.output.h,18);assert(k.output.y+18<=T)
  for _,w in ipairs({68,74,80,86,120}) do
    for _,mode in ipairs({3,5,6}) do
      h.a.values.I_PANMODE=mode;at(w,700);k=v.hits
      local ids={'FX','I_FXEN','I_RECINPUT','INFX','I_RECMON','I_RECMODE','IO','B_MUTE','B_PHASE','I_SOLO','I_RECARM','name','meter'}
      for _,id in ipairs(mode==6 and {'D_DUALPANL','D_DUALPANR'} or mode==5 and {'D_PAN','D_WIDTH'} or {'D_PAN'}) do ids[#ids+1]=id end
      if mode==6 then eq(k.D_PAN,nil) else eq(k.D_PAN.w,(mode==3 and w>74) and 38 or 25) end
      local order={}
      for _,id in ipairs(ids) do order[#order+1]=assert(k[id],id..' at '..w) end
      for i,a in ipairs(order) do
        assert(a.x>=0 and a.x+a.w<=w+.01 and a.y+a.h<=700.01,a.id..' leaves the strip at '..w)
        for j=i+1,#order do local b=order[j]
          assert(a.x+a.w<=b.x or b.x+b.w<=a.x or a.y+a.h<=b.y or b.y+b.h<=a.y,a.id..' overlaps '..b.id..' at '..w)
        end
      end
      assert(k.D_VOL.x+k.D_VOL.w<=w+.01 and k.D_VOL.x>=k.meter.x)  -- the fader's slot lies over the meter's right side
    end
  end
  h.a.values.I_PANMODE=3
  -- Master as the output strip: menu art, centred routing, mono switch, no input rows; its meter takes the width.
  v.options.output_strip=true;at(240,800);k=v.hits
  box(k['out:B_MUTE'],120+13,B(266),25,25);box(k['out:MONO'],120+13,B(333),25,15);box(k['out:meter'],120+50,T+110,53,238) -- the master's bottom rows sit 8 pt higher
  box(k['out:IO'],120+24,T+31,72,15)
  assert(k['out:I_SOLO'] and k['out:FX'] and k['out:D_PAN']);eq(k['out:I_RECINPUT'],nil);eq(k['out:I_RECARM'],nil);eq(k['out:B_PHASE'],nil);eq(k['out:name'],nil)
  at(172,800);eq(v.hits['out:meter'].w,19)
  local before=#h.writes
  local hit=v.hits.I_SOLO;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(#h.writes,before+1);eq(h.writes[#h.writes][2],'I_SOLO')
  -- Recognised by its script: one changed rectangle falls back to the generic strip.
  local changed,n=theme.rtconfig:gsub('%[low_ident{0} sm47{0} s25{0} s25{0} 0 1 0 1%]','[low_ident{0} sm47{0} s26{0} s25{0} 0 1 0 1]')
  assert(n>0);os.execute('mkdir -p "'..env.cache..'/changed"')
  local f=assert(io.open(env.cache..'/changed/rtconfig.txt','w'));f:write(changed);f:close()
  local other=assert(Theme.resolve(env.cache..'/changed',env));eq(other.layout,'generic');eq(other.send_row_height,nil)
end)

test('CSIX AE-Narrow / SX: one layout for all six editions, bottom-up from the panel, the meter taking extra width', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/csixsx',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  for _,name in ipairs({'AE-Narrow-dark','AE-Narrow-light','AE-Narrow-slate','SX-dark','SX-light','SX-loom'}) do
    local t=assert(Theme.resolve(home..'CSIX-'..name..'.ReaperThemeZip',env),name);eq(t.layout,'csixsx');assert(t.csix and t.csix.vol,name)
  end
  eq(Theme.resolve(home..'CSIX-BASIC.ReaperThemeZip',env).layout,'generic')       -- a different script: not this layout
  local theme=assert(Theme.resolve(home..'CSIX-AE-Narrow-dark.ReaperThemeZip',env))
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;v:frame() end
  local function box(hit,x,y,w,hh) assert(math.abs(hit.x-x)<.01,hit.id..' x '..hit.x);eq(hit.y,y);assert(math.abs(hit.w-w)<.01,hit.id..' w '..hit.w);eq(hit.h,hh) end
  -- The 84 pt strip of the native screenshot, 313 pt panel (measured: the panel's rows are 2 px per point).
  at(84,563);eq(#v.bitmaps.missing,0);eq(v.layout.L,313)
  -- Rack text: mcp.fxlist/sendlist.font 11 is user_font10 (Roboto, 400, 20 px), not the condensed bold 16 px sibling; the pinned
  -- 'Master send' row draws with the 'list' slot, so slots 2 (inserts, Master send) and 5 (sends) must be the same font.
  local function slot(i) for n=#g.calls,1,-1 do local c=g.calls[n];if c[1]=='setfont' and c[2]==i and c[3] then return c[3]..' '..c[4]..' '..c[5] end end end
  eq(slot(2),'Roboto 25 0');eq(slot(5),slot(2));eq(slot(4),'Roboto Condensed 25 0')
  local k,T=v.hits,250
  box(k.FX,5,T+8,42.33,20);box(k.I_FXEN,47.33,T+8,31.67,20);box(k.D_PAN,30,T+35,26,26)
  box(k.I_RECINPUT,6,T+77,73,16);box(k.INFX,6,T+93,30,12);box(k.I_RECMODE,6,T+105,29,16);box(k.B_PHASE,35,T+105,16,17)
  box(k.meter,6,T+157,29,105);box(k.D_VOL,38,T+155,21,107);box(k.I_RECARM,52,T+117,32,22);box(k.I_RECMON,61,T+139,21,20)
  box(k.B_MUTE,60,T+161,21,20);box(k.I_SOLO,60,T+184,21,20);box(k.IO,59,T+213,23,22);box(k.name,0,T+266,84,27)
  eq(k.output.h,16);assert(k.output.y+16<=T)
  -- Pan and width knobs are a cap plus a value-indexed frame over it (no generated pointer): hard left, stereo pan, centre, hard right.
  local pointers=0;local pointer=v.pointer;v.pointer=function() pointers=pointers+1 end
  local function art(pattern) -- first blit order and device-pixel extent of one image
    local o,x1,y1,x2,y2
    for i,b in ipairs(g.blits) do if g.images[b[1]]:match(pattern) then
      o=o or i;x1,y1=math.min(x1 or b[8],b[8]),math.min(y1 or b[9],b[9]);x2,y2=math.max(x2 or 0,b[8]+b[10]),math.max(y2 or 0,b[9]+b[11])
    end end
    return o,x1,y1,x2,y2
  end
  local function frame_of(pattern) for _,b in ipairs(g.blits) do if g.images[b[1]]:match(pattern) then return (b[5]-v.bitmaps.cache[pattern:match('(mcp_%a+_knob_stack)')].y)/b[6] end end end
  local function knob_check(id,cap,stack,frame,hit)
    local co,cx1,cy1,cx2,cy2=art(cap);local so,sx1,sy1,sx2,sy2=art(stack)
    assert(co and so and co<so,id..': cap first, frame over it')
    eq(frame_of(stack),frame)
    eq(sx1,hit.x*2);eq(sy1,hit.y*2);eq(sx2-sx1,52);eq(sy2-sy1,52)            -- the frame fills the 26 pt hit box
    assert(cx1<=sx1 and cy1<=sy1 and cx2>=sx2 and cy2>=sy2,id..': cap covers its frame')
    assert(math.abs((cx1+cx2)-(sx1+sx2))<=2 and math.abs((cy1+cy2)-(sy1+sy2))<=2,id..': cap centred on its frame')
  end
  h.a.values.D_PAN=-1;h.a.values.I_PANMODE=3;g.blits={};at(84,563);k=v.hits
  knob_check('hard left','_mcp_pan_knob_large%.png$','_mcp_pan_knob_stack%.png$',0,k.D_PAN)
  eq(art('mcp_width_knob'),nil);eq(art('mcp_wid_knob_stack'),nil)
  h.a.values.D_PAN=1;g.blits={};at(84,563);knob_check('hard right','_mcp_pan_knob_large%.png$','_mcp_pan_knob_stack%.png$',60,v.hits.D_PAN)
  h.a.values.D_PAN=0;g.blits={};at(84,563);knob_check('centre','_mcp_pan_knob_large%.png$','_mcp_pan_knob_stack%.png$',30,v.hits.D_PAN)
  h.a.values.I_PANMODE=5;h.a.values.D_PAN=-1;h.a.values.D_WIDTH=.85;g.blits={};at(84,563);k=v.hits
  box(k.D_PAN,14,T+35,26,26);box(k.D_WIDTH,47,T+35,26,26)                  -- 10+d/2 and 43+d/2 (d=8): two 26 pt knobs, pan left of width
  knob_check('stereo pan','_mcp_pan_knob_large%.png$','_mcp_pan_knob_stack%.png$',0,k.D_PAN)
  knob_check('stereo width','_mcp_width_knob_large%.png$','_mcp_wid_knob_stack%.png$',28,k.D_WIDTH) -- +85% of the -100..+100% frames
  h.a.values.I_PANMODE=6;h.a.values.D_DUALPANL=-1;h.a.values.D_DUALPANR=.4;g.blits={};at(84,563)
  eq(art('mcp_pan_knob'),nil);eq(art('mcp_wid_knob'),nil);eq(pointers,0)    -- dual pan is two bars, no knob art
  h.a.values.I_PANMODE=nil;h.a.values.D_PAN=0;h.a.values.D_WIDTH=nil;h.a.values.D_DUALPANL=nil;h.a.values.D_DUALPANR=nil
  v.pointer=pointer;g.blits={};at(84,563);k=v.hits
  for _,w in ipairs({78,84,86,96,120}) do
    for _,mode in ipairs({3,5,6}) do
      h.a.values.I_PANMODE=mode;at(w,700);k=v.hits
      local ids={'FX','I_FXEN','I_RECINPUT','INFX','I_RECMODE','B_PHASE','I_RECMON','I_RECARM','IO','B_MUTE','I_SOLO','name','D_VOL'}
      eq(v.layout.meter,true);ids[#ids+1]='meter'
      for _,id in ipairs(mode==6 and {'D_DUALPANL','D_DUALPANR'} or mode==5 and {'D_PAN','D_WIDTH'} or {'D_PAN'}) do ids[#ids+1]=id end
      local order={}
      for _,id in ipairs(ids) do order[#order+1]=assert(k[id],id..' at '..w) end
      for i,a in ipairs(order) do
        assert(a.x>=0 and a.x+a.w<=w+.01 and a.y+a.h<=700.01,a.id..' leaves the strip at '..w)
        for j=i+1,#order do local b=order[j]
          assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,a.id..' overlaps '..b.id..' at '..w)
        end
      end
    end
  end
  h.a.values.I_PANMODE=3
  -- The meter takes the width the script's nchan_offs gives it; the fader and buttons keep their distance to it.
  at(96,563);eq(v.hits.meter.w,41);eq(v.hits.D_VOL.x,v.hits.meter.x+v.hits.meter.w+3)
  -- Master as the output strip: no input, arm or monitor rows, a mono/stereo switch in their place.
  v.options.output_strip=true;at(172,563);k=v.hits
  assert(k['out:I_SOLO'] and k['out:IO'] and k['out:FX'] and k['out:MONO'] and k['out:D_PAN']);eq(k['out:I_RECINPUT'],nil);eq(k['out:I_RECMON'],nil);eq(k['out:I_RECARM'],nil);eq(k['out:name'],nil)
  local before=#h.writes
  local hit=v.hits.I_SOLO;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(#h.writes,before+1);eq(h.writes[#h.writes][2],'I_SOLO')
  -- Recognised by its script: one changed rectangle falls back to the generic strip.
  local changed,n=theme.rtconfig:gsub('%[6 2 65 16%]','[6 2 64 16]')
  assert(n>0);os.execute('mkdir -p "'..env.cache..'/changed"')
  local f=assert(io.open(env.cache..'/changed/rtconfig.txt','w'));f:write(changed);f:close()
  eq(assert(Theme.resolve(env.cache..'/changed',env)).layout,'generic')
end)

test('Flat Madness: the macro\'s rows from the panel top and bottom, three strip widths, the meter taking extra width', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/flatmadness',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  -- CI and SI, Bright and Dark share one mixer script; each edition's own adjuster defaults come with it.
  for _,name in ipairs({'CI 5.1.0 Dark','CI 5.1.0 Bright','SI 5.1.0 Dark','SI 5.1.0 Bright'}) do
    local t=assert(Theme.resolve(home..'Flat Madness '..name..'.ReaperThemeZip',env),name);eq(t.layout,'flatmadness')
    eq(t.bright,name:find('Bright')~=nil);eq(t.param('saturncmcp',0),t.bright and 120 or 80);eq(t.row_height,16)
  end
  local theme=assert(Theme.resolve(home..'Flat Madness CI 5.1.0 Dark.ReaperThemeZip',env))
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;v:frame() end
  local function box(hit,x,y,w,hh) assert(math.abs(hit.x-x)<.01,hit.id..' x '..hit.x);eq(hit.y,y);assert(math.abs(hit.w-w)<.01,hit.id..' w '..hit.w);eq(hit.h,hh) end
  local function blit(pattern) -- the pieces of one image: first blit's slot, extent in device pixels
    local x1,y1,x2,y2,last
    for _,b in ipairs(g.blits) do if g.images[b[1]]:match(pattern) then
      x1,y1=math.min(x1 or b[8],b[8]),math.min(y1 or b[9],b[9]);x2,y2=math.max(x2 or 0,b[8]+b[10]),math.max(y2 or 0,b[9]+b[11]);last=b
    end end
    return x1,y1,x2,y2,last
  end
  -- The strip of the native screenshot: 94 pt wide, 314 pt panel (measured; the script's 320 pt frame hangs from the bottom).
  at(94,564);eq(#v.bitmaps.missing,0);eq(v.layout.L,314)
  local k,T=v.hits,250;local function B(y) return T+314-320+y end
  box(k.I_RECARM,7,T+8,18,20);box(k.I_RECMODE,25,T+8,20,20);box(k.I_RECMON,49,T+8,22,20);box(k.I_AUTOMODE,7,T+31,64,20)
  box(k.I_RECINPUT,7,T+54,64,20);box(k.name,0,T+78,94,18);box(k.FX,6,T+102,22,20);box(k.I_FXEN,28,T+102,18,20);box(k.INFX,46,T+102,26,20)
  box(k.D_PAN,6,T+124,20,20);box(k.meter,4,T+168,35,106);box(k.D_VOL,45,T+168,19,106)
  box(k.B_MUTE,68,T+166,20,18);box(k.I_SOLO,68,T+184,20,18);box(k.B_PHASE,70,B(252),17,17);box(k.IO,68,B(274),20,22)
  eq(k.fxadd2.y-k.fx1.y,16);assert(k.output.y+16<=T)
  -- Artwork as the mixer stacks it: the selected card art over the panel, 1 pt left of the strip's edge; a 13 pt slot in each 16 pt row;
  -- the fader's tall image from its cap's top down to the groove's end.
  local x1,y1,x2,y2=blit('mcp_adjust_bgsel%.png$');eq(x1,-2);eq(y1,T*2);eq(x2,186);eq(y2,(T+314)*2)
  x1,y1,x2,y2=blit('mcp_fxlist_empty%.png$');eq(x1,-3);eq(y1,32);eq(x2-x1,186)  -- the second row: the first holds the plug-in
  local _,_,_,_,cap=blit('mcp_volthumb%.png$');eq(cap[10],38);eq(cap[9]+cap[11],(T+168+106)*2)
  assert(blit('mcp_idxbg_sel%.png$'),'footer art');assert(blit('gloss%.png$'),'gloss over the button groups')
  -- Three widths of the script (80, 94, 114 pt): the columns keep their places and the meter takes what lies beyond.
  at(96,564);eq(v.hits.meter.w,37);eq(v.hits.D_VOL.x,47);eq(v.hits.B_MUTE.x,70)
  at(86,564);eq(v.hits.meter.w,29);eq(v.hits.D_VOL.x,37);eq(v.hits.B_MUTE.x,60)
  at(114,564);eq(v.hits.meter.w,55);eq(v.hits.D_VOL.x,65);eq(v.hits.B_MUTE.x,88)
  at(140,564);eq(v.hits.meter.w,81);eq(v.hits.B_MUTE.x,114)
  -- Pan modes, widths and heights: nothing overlaps or leaves the strip, in one strip or two.
  for _,hgt in ipairs({409,454,600}) do
    for _,w in ipairs({80,86,94,96,114}) do
      for _,mode in ipairs({3,5,6}) do
        h.a.values.I_PANMODE=mode;at(w,hgt);k=v.hits
        local ids={'FX','I_FXEN','INFX','I_RECARM','I_RECMODE','I_RECMON','I_AUTOMODE','I_RECINPUT','name','B_MUTE','I_SOLO','B_PHASE','IO','D_VOL','meter'}
        for _,id in ipairs(mode==6 and {'D_DUALPANL','D_DUALPANR'} or mode==5 and {'D_PAN','D_WIDTH'} or {'D_PAN'}) do ids[#ids+1]=id end
        if mode==6 then eq(k.D_PAN,nil) end
        local order={}
        for _,id in ipairs(ids) do order[#order+1]=assert(k[id],id..' at '..w) end
        for i,a in ipairs(order) do
          assert(a.x>=0 and a.x+a.w<=w+.01 and a.y>=0 and a.y+a.h<=hgt+.01,a.id..' leaves the strip at '..w..'x'..hgt)
          for j=i+1,#order do local b=order[j]
            assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,a.id..' overlaps '..b.id..' at '..w..'x'..hgt)
          end
        end
        assert(k.D_VOL.x>=k.meter.x+k.meter.w and k.IO.y+k.IO.h<=hgt)
      end
    end
  end
  h.a.values.I_PANMODE=3
  -- Master as the output strip: a track-style strip without the input and arm rows, a tall mono switch above routing, an unselected card.
  v.options.output_strip=true;g.blits={};at(188,564);k=v.hits
  assert(k['out:I_SOLO'] and k['out:IO'] and k['out:FX'] and k['out:D_PAN'] and k['out:I_AUTOMODE'])
  for _,id in ipairs({'I_RECARM','I_RECMODE','I_RECMON','I_RECINPUT','INFX','B_PHASE','name'}) do eq(k['out:'..id],nil) end
  box(k['out:MONO'],94+68,B(220),20,50);box(k['out:IO'],94+68,B(274),20,22);assert(blit('mcp_adjust_bg%.png$'),'the unselected master draws the plain card')
  local before=#h.writes
  local hit=v.hits.I_SOLO;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(#h.writes,before+1);eq(h.writes[#h.writes][2],'I_SOLO')
  -- Recognised by its script: one changed rectangle falls back to the generic strip.
  local changed,n=theme.rtconfig:gsub('%[3 172 20 22 0 1 0 1%]','[3 172 20 23 0 1 0 1]')
  assert(n>0);os.execute('mkdir -p "'..env.cache..'/changed"')
  local f=assert(io.open(env.cache..'/changed/rtconfig.txt','w'));f:write(changed);f:close()
  eq(assert(Theme.resolve(env.cache..'/changed',env)).layout,'generic')
end)

test('iconEX: the macro\'s rows from the panel top and bottom, the track colour only in the art\'s slot, selection as a cap', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/iconex',mkdir=function(p) os.execute('mkdir -p \"'..p..'\"') end}
  -- Dark, Hybrid and Light share one mixer macro; only colours differ (track number, selected name), read from it.
  local want={Dark={255,160},Hybrid={170,150},Light={170,150}}
  for _,name in ipairs({'Dark','Hybrid','Light'}) do
    local t=assert(Theme.resolve(home..'iconEX '..name..'.ReaperThemeZip',env),name);eq(t.layout,'iconex')
    eq(t.ix.idx_sel[1],want[name][1]);eq(t.ix.idx[1],want[name][2]);eq(t.ix.name_sel[1],name=='Light' and 96 or 230)
    eq(t.row_height,16);eq(t.font,'Helvetica Neue');eq(t.param('mcplabelbrightness_Df',0),name=='Light' and 100 or 175);eq(t.param('mcp_solid_color_Df',0),1)
  end
  eq(assert(Theme.resolve(home..'iconEX Dark.ReaperTheme',env)).layout,'iconex')
  local theme=assert(Theme.resolve(home..'iconEX Dark.ReaperThemeZip',env))
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;g.blits={};g.calls={};v:frame() end
  local function box(hit,x,y,w,hh) assert(math.abs(hit.x-x)<.01,hit.id..' x '..hit.x);eq(hit.y,y);assert(math.abs(hit.w-w)<.01,hit.id..' w '..hit.w);eq(hit.h,hh) end
  local function blit(pattern) -- the pieces of one image: extent in device pixels, last piece
    local x1,y1,x2,y2,last
    for _,b in ipairs(g.blits) do if g.images[b[1]]:match(pattern) then
      x1,y1=math.min(x1 or b[8],b[8]),math.min(y1 or b[9],b[9]);x2,y2=math.max(x2 or 0,b[8]+b[10]),math.max(y2 or 0,b[9]+b[11]);last=b
    end end
    return x1,y1,x2,y2,last
  end
  -- The strip of the native screenshot: 80 pt wide, 300 pt panel from 222 pt below the strip's top (hit boxes sit 1 pt left of the
  -- script's x, as the panel does).
  local T=220;local function B(y) return T+300-319+y end
  at(80,520);eq(#v.bitmaps.missing,0);eq(v.layout.L,300);local k=v.hits
  box(k.I_RECARM,7,T+8,18,20);box(k.I_RECMODE,25,T+8,20,20);box(k.I_RECMON,49,T+8,22,20);box(k.I_AUTOMODE,7,T+31,64,20)
  box(k.I_RECINPUT,7,T+54,64,20);box(k.name,0,T+78,80,18);box(k.FX,5,T+102,22,20);box(k.I_FXEN,27,T+102,18,20);box(k.INFX,46,T+102,26,20)
  box(k.D_PAN,6,T+124,20,20);box(k.meter,7,T+166,18,90);box(k.D_VOL,29,T+168,19,86)
  box(k.B_MUTE,54,T+166,20,18);box(k.I_SOLO,54,T+184,20,18);box(k.B_PHASE,56,B(256),17,17);box(k.IO,54,B(279),20,18)
  eq(k.fxadd2.y-k.fx1.y,16);assert(k.output.y+16<=T)
  -- Artwork: the panel art 1 pt left of the strip's edge and a point taller than the frame, the selected cap over it, the fader's tall image from its
  -- cap's top down to the groove's end (the cap's top row is the middle of the image).
  local x1,y1,x2,y2=blit('mcp_color_bg%.png$');eq(x1,-2);eq(y1,T*2);eq(x2,158);eq(y2,(T+301)*2)       -- (the synthetic gfx reads no guide pixels: no overhang)
  x1,y1,x2,y2=blit('mcp_sol1_bgsel%.png$');eq(x1,-2);eq(y1,T*2)
  local _,_,_,vy2,cap=blit('mcp_volthumb%.png$');eq(cap[10],39);eq(cap[8],58);eq(vy2,(T+254)*2);eq(cap[5],v.bitmaps.cache.mcp_volthumb.height//2)
  -- The fill's bottom corners are rounded as in the native strip (its last four rows narrow by 4, 2, 1, 1 px): the last rows are narrower blits of the art's last row.
  local rows={};for _,b in ipairs(g.blits) do if g.images[b[1]]:match('mcp_volthumb%.png$') and b[11]==1 then rows[#rows+1]=b[10] end end
  eq(#rows,6);assert(rows[1]<rows[6] and rows[1]<=39-6,'the corner rows narrow towards the bottom')
  -- The track's colour is one fill under the panel's top 160 pt, seen through the art's slot; nothing else takes it.
  local function fills(r,gg,b) -- rect calls drawn in one colour
    local out,cur={}
    for _,c in ipairs(g.calls) do
      -- (the sends' level bars, in the destination's colour at 40%, are not the strip's own fills)
      if c[1]=='set' then cur=c elseif c[1]=='rect' and cur and cur[5]~=.4 and math.abs(cur[2]*255-r)<1 and math.abs(cur[3]*255-gg)<1 and math.abs(cur[4]*255-b)<1 then out[#out+1]=c end
    end
    return out
  end
  local f=fills(68,68,68);eq(#f,1);eq(f[1][3],T*2);eq(f[1][5],320)          -- no colour: the theme's selected-track grey (col_seltrack)
  h.GetTrackColor=function() return 1 end                                   -- the host's stand-in colour is 204,179,49
  at(80,520);f=fills(204,179,49);eq(#f,1);eq(f[1][3],T*2);eq(f[1][5],320)
  h.GetTrackColor=function() return 0 end
  -- Pan modes, widths and heights: nothing overlaps or leaves the strip, in one strip or two.
  for _,hgt in ipairs({409,454,600}) do
    for _,w in ipairs({80,86,96}) do
      for _,mode in ipairs({3,5,6}) do
        h.a.values.I_PANMODE=mode;at(w,hgt);k=v.hits
        eq(v.layout.L,math.max(300,math.min(320,hgt-220)))
        local ids={'FX','I_FXEN','INFX','I_RECARM','I_RECMODE','I_RECMON','I_AUTOMODE','I_RECINPUT','name','B_MUTE','I_SOLO','B_PHASE','IO','D_VOL','meter'}
        for _,id in ipairs(mode==6 and {'D_DUALPANL','D_DUALPANR'} or mode==5 and {'D_PAN','D_WIDTH'} or {'D_PAN'}) do ids[#ids+1]=id end
        if mode==6 then eq(k.D_PAN,nil) end
        local order={}
        for _,id in ipairs(ids) do order[#order+1]=assert(k[id],id..' at '..w) end
        for i,a in ipairs(order) do
          assert(a.x>=-1.01 and a.x+a.w<=w+.01 and a.y>=0 and a.y+a.h<=hgt+.01,a.id..' leaves the strip at '..w..'x'..hgt)
          for j=i+1,#order do local b=order[j]
            assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,a.id..' overlaps '..b.id..' at '..w..'x'..hgt)
          end
        end
        assert(k.D_VOL.x>=k.meter.x+k.meter.w and k.IO.y+k.IO.h<=hgt)
      end
    end
  end
  h.a.values.I_PANMODE=3
  -- Width beyond the native 80 pt goes to the meter; the fader and the button column move with it.
  at(96,520);eq(v.hits.meter.w,34);eq(v.hits.D_VOL.x,45);eq(v.hits.B_MUTE.x,70);eq(v.hits.FX.x,5)
  -- Master as the output strip: a track-style strip without the input and arm rows, a mono switch above routing, an unselected panel.
  v.options.output_strip=true;at(172,520);k=v.hits
  assert(k['out:I_SOLO'] and k['out:IO'] and k['out:FX'] and k['out:D_PAN'] and k['out:I_AUTOMODE'])
  for _,id in ipairs({'I_RECARM','I_RECMODE','I_RECMON','I_RECINPUT','INFX','B_PHASE','name'}) do eq(k['out:'..id],nil) end
  box(k['out:MONO'],86+54+6,B(222),20,48);assert(k['out:MONO'].y>=k['out:I_SOLO'].y+18 and k['out:MONO'].y+48<=k['out:IO'].y)
  for _,b in ipairs(g.blits) do if g.images[b[1]]:match('mcp_sol1_bgsel%.png$') then assert(b[8]<172,'only the selected strip draws the cap') end end
  local before=#h.writes
  local hit=v.hits.I_SOLO;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(#h.writes,before+1);eq(h.writes[#h.writes][2],'I_SOLO')
  -- Hybrid and Light draw from their own art with the same rows.
  for _,name in ipairs({'Hybrid','Light'}) do
    local t2=assert(Theme.resolve(home..'iconEX '..name..'.ReaperThemeZip',env))
    local v2=strip_view().new(h,g,dofile('inspector/model.lua').new(h),t2,{output_strip=false})
    g.ext_retina=2;g.w=160;g.h=1040;g.blits={};v2:frame();eq(#v2.bitmaps.missing,0);box(v2.hits.D_VOL,29,T+168,19,86)
  end
  -- Recognised by its script: one changed rectangle falls back to the generic strip.
  local changed,n=theme.rtconfig:gsub('%[6 102 22 20%]','[6 102 22 21]')
  assert(n==1);os.execute('mkdir -p \"'..env.cache..'/changed\"')
  local f2=assert(io.open(env.cache..'/changed/rtconfig.txt','w'));f2:write(changed);f2:close()
  eq(assert(Theme.resolve(env.cache..'/changed',env)).layout,'generic')
end)

test('nvk_THEME: the script\'s top-down rows over a fader that takes what is left, bottom rows hung from the strip\'s end, one script for Dark and Light', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/nvk',mkdir=function(p) os.execute('mkdir -p \"'..p..'\"') end}
  -- Dark and Light ship the same rtconfig.txt (and the same mixer artwork); recognition reads the script, never the file name.
  for _,name in ipairs({'Dark','Light'}) do
    local t=assert(Theme.resolve(home..'nvk_THEME_'..name..'.ReaperThemeZip',env),name);eq(t.layout,'nvk')
    eq(t.row_height,16);eq(t.font,'Verdana');eq(t.param('mcp_PaddingSize_param',0),3);eq(t.param('color_SelectionOpacity_param',0),28)
    eq(assert(Theme.resolve(home..'nvk_THEME_'..name..'.ReaperTheme',env)).layout,'nvk')
  end
  local theme=assert(Theme.resolve(home..'nvk_THEME_Dark.ReaperThemeZip',env))
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;g.blits={};g.calls={};v:frame() end
  local function box(hit,x,y,w,hh) assert(math.abs(hit.x-x)<.01,hit.id..' x '..hit.x);assert(math.abs(hit.y-y)<.01,hit.id..' y '..hit.y);assert(math.abs(hit.w-w)<.01,hit.id..' w '..hit.w);assert(math.abs(hit.h-hh)<.01,hit.id..' h '..hit.h) end
  -- The native screenshot's strip: 86 pt wide, 525 pt tall, stereo pan. Every box is the script's rectangle at 200% (a 3 pt padding):
  -- the racks' box from y 30 (a fifth of the height), routing 3 pt below it, then automation, pan, fader (what is left), record row, mute row.
  h.a.values.I_PANMODE=5
  at(86,525);eq(#v.bitmaps.missing,0);local k=v.hits
  box(k.I_RECMODE,3,3,24,24);box(k.I_RECINPUT,27,3,54,24)
  box(k.fx1,3,30,78,16)
  box(k.IO,3,138,24,24);box(k.FX,30,138,24,24);box(k.I_FXEN,57,138,24,24);box(k.I_AUTOMODE,3,165,24,24)
  box(k.D_PAN,3,192,36,36);box(k.D_WIDTH,45,192,36,36)
  box(k.D_VOL,3,231,24,185);box(k.meter,30,231,51,185)
  box(k.INFX,3,419,24,24);box(k.I_RECARM,30,419,24,24);box(k.I_RECMON,57,419,24,24)
  box(k.B_MUTE,3,446,24,24);box(k.I_SOLO,30,446,24,24);box(k.B_PHASE,57,446,24,24);box(k.name,3,473,78,24)
  assert(k.D_VOL.bottom-k.D_VOL.top==185-28)
  -- The track's colour is the number pill's fill, nothing else (the host's stand-in colour is 204,179,49); a plain track gets the theme's grey.
  local function fills(r,gg,b)
    local out,cur={}
    for _,c in ipairs(g.calls) do
      -- (the sends' level bars, in the destination's colour at 40%, are not the strip's own fills)
      if c[1]=='set' then cur=c elseif c[1]=='rect' and cur and cur[5]~=.4 and math.abs(cur[2]*255-r)<1 and math.abs(cur[3]*255-gg)<1 and math.abs(cur[4]*255-b)<1 then out[#out+1]=c end
    end
    return out
  end
  local f=fills(150,150,150);eq(#f,1);eq(f[1][3],500*2);eq(f[1][4],78*2)       -- selected, no colour: the pill's grey
  h.GetTrackColor=function() return 1 end;at(86,525)
  f=fills(204,179,49);eq(#f,1);eq(f[1][3],500*2);eq(#fills(204,179,49),1)
  h.GetTrackColor=function() return 0 end
  -- Pan modes, widths and heights: nothing overlaps or leaves the strip; the script's own rules decide what is shown.
  for _,hgt in ipairs({340,409,454,600}) do
    for _,w in ipairs({80,86,96,120}) do
      for _,mode in ipairs({3,5,6}) do
        h.a.values.I_PANMODE=mode;at(w,hgt);k=v.hits
        local ids={'I_RECMODE','I_RECINPUT','fx1','output','INFX','I_RECARM','I_RECMON','B_MUTE','I_SOLO','B_PHASE','name','D_VOL','meter'}
        for _,id in ipairs(mode==6 and {'D_DUALPANL','D_DUALPANR'} or mode==5 and {'D_PAN','D_WIDTH'} or {'D_PAN'}) do ids[#ids+1]=id end
        if mode==6 then eq(k.D_PAN,nil) end
        local order={}
        for _,id in ipairs(ids) do
          if k[id] then order[#order+1]=k[id] else assert(id:match('^D_') and hgt<400,id..' missing at '..w..'x'..hgt) end -- only the pan row may be dropped, by the script's own rule
        end
        for _,id in ipairs({'FX','I_FXEN','IO','I_AUTOMODE'}) do if k[id] then order[#order+1]=k[id] end end
        assert(v.fx_box.rows+v.send_box.rows+1>=3,'racks keep 3 rows at '..hgt) -- inserts, sends and the pinned master send
        for i,a in ipairs(order) do
          assert(a.x>=0 and a.x+a.w<=w+.01 and a.y>=0 and a.y+a.h<=hgt+.01,a.id..' leaves the strip at '..w..'x'..hgt)
          for j=i+1,#order do local b=order[j]
            assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,a.id..' overlaps '..b.id..' at '..w..'x'..hgt)
          end
        end
        assert(k.D_VOL.h>=40,'fader too short at '..hgt)
      end
    end
  end
  h.a.values.I_PANMODE=3
  -- Over 420 pt the racks' box is a fifth of the height (the script's own rule).
  -- Below that limit the theme drops the box; the Inspector keeps it (a fifth of the height, at least 3 rows) and the fader gives up the room.
  at(86,409);assert(v.fx_box.rows+v.send_box.rows+1>=4);assert(math.abs(v.hits.IO.y-(30+409/5+3))<.01);box(v.hits.fx1,3,30,78,16)
  assert(v.hits.D_VOL.h>=80);assert(v.hits.fx1.action and v.hits.output.action)
  at(86,340);assert(v.fx_box.rows+v.send_box.rows+1>=3);box(v.hits.fx1,3,30,78,16);assert(v.hits.output.y+16<=30+340/5+.01)
  local b0=#h.writes;g.mouse_x,g.mouse_y=0,0;v.hits.fx1.action(8);assert(#h.writes>b0,'a rack row acts on a short strip')  -- shift-click bypasses the insert
  at(86,454);box(v.hits.fx1,3,30,78,16);assert(math.abs(v.hits.IO.y-(30+454/5+3))<.01)
  at(86,600);assert(math.abs(v.hits.IO.y-(30+600/5+3))<.01)
  -- Width beyond the native 86 pt goes to the right-hand columns and the meter; the left column stays put.
  at(96,525);k=v.hits
  box(k.B_MUTE,3,446,24,24);box(k.I_SOLO,35,446,24,24);box(k.B_PHASE,67,446,24,24);box(k.meter,30,231,61,185);box(k.I_FXEN,67,138,24,24)
  -- Master as the output strip: no input, arm, polarity or name rows, a mono switch beside automation, the mute pair centred.
  v.options.output_strip=true;at(172,525);k=v.hits
  assert(k['out:B_MUTE'] and k['out:I_SOLO'] and k['out:IO'] and k['out:FX'] and k['out:D_PAN'] and k['out:I_AUTOMODE'] and k['out:D_VOL'])
  for _,id in ipairs({'I_RECARM','I_RECMODE','I_RECMON','I_RECINPUT','INFX','B_PHASE','name'}) do eq(k['out:'..id],nil) end
  local mo=k['out:MONO'];assert(mo and math.abs(mo.y-k['out:I_AUTOMODE'].y)<.01 and mo.x>k['out:I_AUTOMODE'].x+24)
  local mu,so=k['out:B_MUTE'],k['out:I_SOLO'];assert(math.abs(mu.y-446)<.01 and math.abs(so.x-mu.x-27)<.01 and mu.x>86+10)
  assert(math.abs(k['out:IO'].y-(30+525/3+3))<.01) -- its box is a third of the height
  assert(math.abs(mu.x-(86+16))<.01,'measured: the native pair starts 16 pt into the strip');eq(k['out:D_WIDTH'],nil)
  h.master.values.I_PANMODE=5;at(172,525);k=v.hits   -- the master's second knob (width) in stereo pan, as in the native mixer
  box(k['out:D_PAN'],86+2,262,36,36);box(k['out:D_WIDTH'],86+44,262,36,36);h.master.values.I_PANMODE=nil
  -- Click through to the model.
  local before=#h.writes
  local hit=v.hits.I_SOLO;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(#h.writes,before+1);eq(h.writes[#h.writes][2],'I_SOLO')
  -- Light draws the same rows from the same script.
  local t2=assert(Theme.resolve(home..'nvk_THEME_Light.ReaperThemeZip',env))
  local v2=strip_view().new(h,g,dofile('inspector/model.lua').new(h),t2,{output_strip=false})
  g.ext_retina=2;g.w=172;g.h=1050;g.blits={};v2:frame();eq(#v2.bitmaps.missing,0);box(v2.hits.D_VOL,3,231,24,185)
  -- Recognised by its script: one changed rectangle falls back to the generic strip.
  local changed,n=theme.rtconfig:gsub('set mcpLargeButtonWidth%s+%+ %* scale 48','set mcpLargeButtonWidth + * scale 49')
  assert(n==1);os.execute('mkdir -p \"'..env.cache..'/changed\"')
  local f2=assert(io.open(env.cache..'/changed/rtconfig.txt','w'));f2:write(changed);f2:close()
  eq(assert(Theme.resolve(env.cache..'/changed',env)).layout,'generic')
end)

test('TK Theme (Dark and Light): its default strip in rounded windows from one script, the edition\'s colours, the master\'s own macro', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/tk',mkdir=function(p) os.execute('mkdir -p \"'..p..'\"') end}
  -- A Default 7 derivative recognised by the statements it draws (never its file name), in both editions and both file forms; each
  -- edition's colours come from its own script. Stock Default 7 keeps the Default 7 strip.
  local want={Dark={wash={255,255,255},line={58,86,98},name={200,200,200},text={121,156,169},master_line={205,212,222},master_rms={42,168,116}},
    Light={wash={10,127,208},line={138,158,169},name={16,48,61},text={65,92,104},master_line={38,42,48},master_rms={0,110,70}}}
  for edition,c in pairs(want) do
    for _,ext in ipairs({'.ReaperThemeZip','.ReaperTheme'}) do
      local t=assert(Theme.resolve(home..'TK Theme '..edition..ext,env),edition..ext);eq(t.layout,'default7');assert(t.tk,edition..ext)
      eq(t.row_height,18);eq(t.font,'Inter')
      for key,rgb in pairs(c) do for i=1,3 do eq(t.tk[key][i],rgb[i]) end end
    end
  end
  eq(assert(Theme.resolve(home..'TK Theme Light.ReaperThemeZip',env)).tk.name_mix[1],.45);eq(assert(Theme.resolve(home..'TK Theme Dark.ReaperThemeZip',env)).tk.name_mix,nil)
  local stock=assert(Theme.resolve(home..'Default_7.0.ReaperThemeZip',env));eq(stock.layout,'default7');eq(stock.tk,nil)
  local theme=assert(Theme.resolve(home..'TK Theme Dark.ReaperThemeZip',env))
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;g.blits={};g.calls={};v:frame() end
  local function box(hit,x,y,w,hh) assert(hit,'missing');assert(math.abs(hit.x-x)<.01,hit.id..' x '..hit.x);assert(math.abs(hit.y-y)<.01,hit.id..' y '..hit.y);assert(math.abs(hit.w-w)<.01,hit.id..' w '..hit.w);assert(math.abs(hit.h-hh)<.01,hit.id..' h '..hit.h) end
  -- The native strip: 100 pt wide, its lower 322 pt (input 54, pan 38, fader box 178, name 28, number 4 + 20) under the racks. The script's
  -- rectangles; the button column as measured in the native mixer (22 pt apart), polarity left out at this height by the script's own chain.
  at(100,600);eq(#v.bitmaps.missing,0);local k=v.hits
  box(k.I_RECINPUT,8,286,84,20);box(k.I_RECMODE,8,308,40,20);box(k.INFX,72,308,20,20);box(k.D_PAN,6,348,88,20)
  box(k.meter,10,392.5,30,123.5);box(k.D_VOL,42,380,25,136);box(k.I_RECMON,15,520,20,20);box(k.I_RECARM,42.5,520,24,20)
  box(k.B_MUTE,70,380,20,20);box(k.I_SOLO,70,402,20,20);box(k.FX,70,424,20,20);box(k.I_FXEN,70,446,20,20);box(k.IO,70,468,20,20)
  box(k.I_AUTOMODE,70,490,20,20);eq(k.B_PHASE,nil);box(k.name,0,548,100,28)
  local loaded={};for _,p in pairs(g.images) do loaded[p:match('([^/]+)%.png$'):gsub('^200_','')]=true end
  for _,n in ipairs({'tcpGlass','mcp_mute_off_ol','mcp_io_s_ol','mcp_fx_norm','track_fxon_v_ol','mcp_panthumb','mcp_volthumb','mcp_recarm_off_ol','meter_strip_v'}) do assert(loaded[n],n) end
  -- Strip colour: the theme's grey with the track's colour at 30%, under the 25% selection overlay (the host's colour is 204,179,49).
  local function fills(r,gg,b,tol)
    local out,cur={}
    for _,c in ipairs(g.calls) do
      if c[1]=='set' then cur=c elseif c[1]=='rect' and cur and math.abs(cur[2]*255-r)<(tol or 1) and math.abs(cur[3]*255-gg)<(tol or 1) and math.abs(cur[4]*255-b)<(tol or 1) then out[#out+1]=c end
    end
    return out
  end
  h.GetTrackColor=function() return 1 end;at(100,600)
  local f=fills(129.1,125.6,100);eq(#f,1);eq(f[1][3],278*2);eq(f[1][4],100*2)          -- selected: the strip under the windows
  f=fills(204,179,49);assert(#f>=3,'the colour in the pan line, the fader line and the number row') -- (and the number row at the strip's foot)
  local foot=false;for _,c in ipairs(f) do if c[3]==(548+32)*2 and c[5]==20*2 then foot=true end end;assert(foot)
  h.IsTrackSelected=function() return false end;at(100,600);eq(#fills(87.1,82.4,48.3),1)  -- unselected: no overlay
  h.IsTrackSelected=nil;h.GetTrackColor=function() return 0 end
  -- Pan modes, widths and heights: required controls are present, nothing overlaps or leaves the strip, the racks keep three rows (inserts,
  -- sends and the pinned master send). The theme hides input and pan on short strips; the Inspector keeps them and shortens the fader box.
  for _,hgt in ipairs({340,400,446,470,522,600,900}) do
    for _,w in ipairs({66,80,100,122}) do
      for _,mode in ipairs({3,5,6}) do
        h.a.values.I_PANMODE=mode;at(w,hgt);k=v.hits
        local ids={'fx1','output','I_RECINPUT','I_RECMODE','INFX','D_VOL','I_RECARM','B_MUTE','I_SOLO','FX','I_FXEN','name'}
        for _,id in ipairs(mode==6 and {'D_DUALPANL','D_DUALPANR'} or mode==5 and {'D_PAN','D_WIDTH'} or {'D_PAN'}) do ids[#ids+1]=id end
        if w>=80 then ids[#ids+1]='meter';ids[#ids+1]='I_RECMON' else eq(k.meter,nil);eq(v.layout.meter,false) end
        if mode==6 then eq(k.D_PAN,nil) end
        local order={}
        for _,id in ipairs(ids) do assert(k[id],id..' missing at '..w..'x'..hgt..' mode '..mode);order[#order+1]=k[id] end
        for _,id in ipairs({'IO','I_AUTOMODE','B_PHASE'}) do if k[id] then order[#order+1]=k[id] end end
        assert(v.fx_box.rows+v.send_box.rows+1>=3,'racks keep 3 rows at '..hgt)
        for i,a in ipairs(order) do
          assert(a.x>=0 and a.x+a.w<=w+.01 and a.y>=0 and a.y+a.h<=hgt+.01,a.id..' leaves the strip at '..w..'x'..hgt)
          for j=i+1,#order do local b=order[j]
            assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,a.id..' overlaps '..b.id..' at '..w..'x'..hgt)
          end
        end
        assert(k.D_VOL.h>=60,'fader too short at '..hgt)
      end
    end
  end
  -- Growing the strip never loses a control or a rack row: the fader box grows to its native 178 pt first, then the racks.
  for _,mode in ipairs({3,5,6}) do
    h.a.values.I_PANMODE=mode;local seen,rows={},0
    for hgt=340,900,2 do
      at(100,hgt);local n=v.fx_box.rows+v.send_box.rows
      assert(n>=rows,'rack rows drop at '..hgt);rows=n
      for id in pairs(seen) do assert(v.hits[id],id..' disappears at '..hgt) end
      for id in pairs(v.hits) do seen[id]=true end
    end
    assert(seen.IO and seen.I_AUTOMODE and not seen.B_PHASE)
  end
  h.a.values.I_PANMODE=3;at(100,900);box(v.hits.D_PAN,6,900-322+70,88,20) -- (tall: the lower strip stays at its native 322 pt)
  -- Pan modes: stereo pan's two sliders side by side, dual pan's two thin ones.
  h.a.values.I_PANMODE=5;at(100,600);box(v.hits.D_PAN,6,348,44,20);box(v.hits.D_WIDTH,50,348,44,20)
  h.a.values.I_PANMODE=6;at(100,600);box(v.hits.D_DUALPANL,6,349,88,10);box(v.hits.D_DUALPANR,6,359,88,10);h.a.values.I_PANMODE=3
  -- Short strip: the fader box shrinks to 102 pt (mute, solo and the FX pair), the racks still act.
  at(100,340);k=v.hits;box(k.B_MUTE,70,340-246+102,20,20);eq(k.IO,nil);assert(k.FX and k.I_FXEN and k.D_VOL.h>=60)
  local b0=#h.writes;g.mouse_x,g.mouse_y=0,0;v.hits.fx1.action(8);assert(#h.writes>b0,'a rack row acts on a short strip')
  local hit=v.hits.I_SOLO;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(h.writes[#h.writes][2],'I_SOLO');g.mouse_x,g.mouse_y=0,0
  -- Master as the output strip, from its own macro: pan, a fader box with the volume above the meter, its own button order (mono, mute,
  -- solo, routing, FX, automation; its REAPER menu button drawn, inert) and a 32 pt name; no input, arm, monitor, polarity or number.
  v.options.output_strip=true
  local mseen={}
  for hgt=340,900,2 do -- growing never loses a master control or rack row
    at(200,hgt)
    for id in pairs(mseen) do assert(v.hits[id],id..' disappears from the master at '..hgt) end
    for id in pairs(v.hits) do if id:match('^out:') then mseen[id]=true end end
  end
  for _,hgt in ipairs({340,446,600,900}) do
    at(200,hgt);k=v.hits
    for _,id in ipairs({'MONO','B_MUTE','I_SOLO','FX','I_FXEN','D_PAN','D_VOL','meter'}) do assert(k['out:'..id],id..' missing on the master at '..hgt) end
    for _,id in ipairs({'I_RECARM','I_RECMODE','I_RECMON','I_RECINPUT','INFX','B_PHASE','name'}) do eq(k['out:'..id],nil) end
    local order={}
    -- (a value's text, 'type:', is a hit of its own on top of the control it is printed on)
    for id,a in pairs(k) do if id:match('^out:') and not id:match('^out:fx') and not id:match('^out:send') and not id:match('^out:type:') then order[#order+1]=a end end
    for i,a in ipairs(order) do
      assert(a.x>=100-.01 and a.x+a.w<=200+.01 and a.y+a.h<=hgt+.01,a.id..' leaves the master at '..hgt)
      for j=i+1,#order do local b=order[j]
        assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,a.id..' overlaps '..b.id..' on the master at '..hgt)
      end
    end
  end
  -- The native master (measured): its lower 358 pt (pan 38, fader box 288, name 32); the meter's scale from the readout box's top (the box is
  -- the part above 0 dB), its 12 pt loudness footer under the lanes; the keys one 22 pt pitch apart, centred from 20 pt into the box.
  at(200,600);k=v.hits
  box(k['out:D_PAN'],106,258,88,20);box(k['out:meter'],108,304,30,244);box(k['out:D_VOL'],142,304,25,256)
  box(k['out:MONO'],172,290,20,20);box(k['out:B_MUTE'],172,312,20,20);box(k['out:I_SOLO'],172,334,20,20);box(k['out:IO'],172,356,20,20)
  box(k['out:FX'],172,378,20,20);box(k['out:I_FXEN'],172,400,20,20);box(k['out:I_AUTOMODE'],172,422,20,20)
  local art={};for _,p in pairs(g.images) do art[p:match('([^/]+)%.png$'):gsub('^200_','')]=true end;assert(art.mixer_menu,'the Menu art')
  at(200,900);box(v.hits['out:D_PAN'],106,900-358+16,88,20) -- (tall: the master's lower strip stays at its native 358 pt)
  at(200,340);k=v.hits;box(k['out:MONO'],172,340-246+48,20,20);eq(k['out:I_AUTOMODE'],nil);assert(k['out:I_FXEN'] and k['out:D_VOL'].h>=60) -- (short: a 176 pt box)
  v.options.output_strip=false
  -- Light draws the same rows from the same script.
  local t2=assert(Theme.resolve(home..'TK Theme Light.ReaperThemeZip',env))
  local v2=strip_view().new(h,g,dofile('inspector/model.lua').new(h),t2,{output_strip=false})
  g.ext_retina=2;g.w=200;g.h=1200;g.blits={};v2:frame();eq(#v2.bitmaps.missing,0);box(v2.hits.D_VOL,42,380,25,136);box(v2.hits.IO,70,468,20,20)
  -- Recognised by its script: one changed rectangle leaves it on the Default 7 strip, as before.
  local changed,n=theme.rtconfig:gsub('%* Scale %[8 30 40 20%]','* Scale [8 30 41 20]')
  assert(n==1);os.execute('mkdir -p \"'..env.cache..'/changed\"')
  local f2=assert(io.open(env.cache..'/changed/rtconfig.txt','w'));f2:write(changed);f2:close()
  local back=assert(Theme.resolve(env.cache..'/changed',env));eq(back.layout,'default7');eq(back.tk,nil)
end)

test('TK Theme Bit: font-setting updates retain recognition without accepting changed row heights or geometry (fixed script contract; installed-artwork mode is opt-in)', function()
  local h=dofile('tests/synthetic.lua').host()
  local Theme=dofile('inspector/theme.lua')
  local env={cache=h.cache..'/bit-font',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  local source=assert(Theme.resolve(THEME_HOME..'TK Theme Bit.ReaperThemeZip',env))
  local function classify(font,from,to)
    local cfg,n=source.rtconfig:gsub('set mcp%.fxlist%.font[^\r\n]*',font)
    assert(n==1)
    if from then cfg,n=cfg:gsub(from,to);assert(n==1) end
    env.mkdir(env.cache..'/fixture')
    local f=assert(io.open(env.cache..'/fixture/rtconfig.txt','w'));f:write(cfg);f:close()
    return assert(Theme.resolve(env.cache..'/fixture',env)).layout
  end
  local old='set mcp.fxlist.font Scale{0}==1 [2 20 40 200] Scale{0}==1.25 [18 25 50 250] Scale{0}==1.5 [7 30 60 300] [12 40 80 400]'
  local updated='set mcp.fxlist.font Scale{0}==1 [2 20 80 200] Scale{0}==1.25 [18 25 100 250] Scale{0}==1.5 [7 30 120 300] [12 40 160 400]'
  eq(classify(old),'bit')
  eq(classify(updated),'bit')
  eq(classify((updated:gsub('%[2 20 80 200%]','[2 21 80 200]'))),'generic')
  eq(classify((updated:gsub('%[12 40 160 400%]','[12 42 160 400]'))),'generic')
  eq(classify((updated:gsub('%[2 20 80 200%]','[3 20 80 200]'))),'generic')
  eq(classify(updated,'set mcp%.volume %+ %[0 bitMBoxY%] %* Scale %+ %[46 3 31 124%]',
    'set mcp.volume + [0 bitMBoxY] * Scale + [46 3 30 124]'),'generic')
  eq(classify(updated,'set master%.mcp%.volume %+ %[0 bitMBoxY%] %* Scale %+ %[46 3 31 124%]',
    'set master.mcp.volume + [0 bitMBoxY] * Scale + [46 3 30 124]'),'generic')
end)

test('TK Theme Bit: its name block on top, the racks in its devices area, its bottom block from the script, the master\'s own keys', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/bit',mkdir=function(p) os.execute('mkdir -p \"'..p..'\"') end}
  -- Recognised by the statements its track and master macros draw, in both file forms; 20 pt list rows, the sends in the FX list's font
  -- (the script names none for them, which REAPER shows far too small).
  for _,ext in ipairs({'.ReaperThemeZip','.ReaperTheme'}) do
    local t=assert(Theme.resolve(home..'TK Theme Bit'..ext,env),ext);eq(t.layout,'bit');eq(t.row_height,20);eq(t.send_row_height,20)
    eq(t.font,'Inter');eq(t.fonts.sends[1],t.fonts.list[1]);eq(t.tk,nil)
  end
  local stock=dofile('inspector/theme.lua').resolve(home..'TK Theme Bit.ReaperThemeZip',{cache=env.cache,mkdir=env.mkdir,stock=home..'Default_7.0'})
  eq(stock.layout,'bit');eq(stock.borrowed,nil) -- (no longer borrows the stock Default 7)
  local theme=assert(Theme.resolve(home..'TK Theme Bit.ReaperThemeZip',env))
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;g.blits={};g.calls={};v:frame() end
  local function box(hit,x,y,w,hh) assert(hit,'missing');assert(math.abs(hit.x-x)<.01,hit.id..' x '..hit.x);assert(math.abs(hit.y-y)<.01,hit.id..' y '..hit.y);assert(math.abs(hit.w-w)<.01,hit.id..' w '..hit.w);assert(math.abs(hit.h-hh)<.01,hit.id..' h '..hit.h) end
  -- The native strip (88 x 595 pt): the script's rectangles, from the bottom: meter box h-139 (fader [46 3 31 124], meter [31 3 13 124]), dB h-160,
  -- pan h-181, rec S M h-204, output h-224, input h-240, the sends area's keys at h-280; name block 0-40, '+' at 4,44, the racks from 55.
  at(88,595);eq(#v.bitmaps.missing,0);local k=v.hits
  box(k.name,0,0,88,40);box(k.ADD_FX,2,42,14,13);box(k.fx1,1,55,82,20)
  box(k.B_PHASE,9,315,16,16);box(k.I_AUTOMODE,56,315,22,16);box(k.I_RECMON,4,355,16,16);box(k.I_RECINPUT,20,355,64,16);box(k.IO,4,371,76,16)
  box(k.I_RECARM,4,391,26,20);box(k.I_SOLO,31,391,26,20);box(k.B_MUTE,58,391,26,20);box(k.D_PAN,4,414,80,18)
  box(k.meter,31,459,13,124);box(k.D_VOL,46,459,31,124)
  for _,id in ipairs({'FX','I_FXEN','I_RECMODE','INFX','D_WIDTH'}) do eq(k[id],nil) end -- (none on its strip; the inserts are reached through the racks)
  local loaded={};for _,p in pairs(g.images) do loaded[p:match('([^/]+)%.png$'):gsub('^200_','')]=true end
  for _,n in ipairs({'bit_plus','bit_mscale','bit_m_minus10','mcp_pan_knob_stack','mcp_vol_knob_stack','mcp_recinput','mcp_fxlist_norm','mcp_solo_off'}) do assert(loaded[n],n) end
  -- The fader's fill frame follows REAPER's knob curve: 0 dB the middle frame, -4.13 dB frame 53.4 of 120 (measured), +12 dB the last.
  local F=v.hits.D_VOL.mapping;assert(F)
  assert(math.abs(F.to_position(1)-.5)<1e-9);assert(math.abs(F.to_position(10^(-4.13/20))*120-53.3)<.2);assert(math.abs(F.to_position(10^(12/20))-1)<1e-9)
  for _,p in ipairs({.1,.3,.5,.7,.9}) do assert(math.abs(F.to_position(F.to_gain(p))-p)<1e-9) end
  -- A drag along the fader goes through that curve: from the 0 dB fill's top to the fader's top is +12 dB.
  local fv=v.hits.D_VOL;g.mouse_x=(fv.x+10)*2;g.mouse_y=fv.fader_y*2;g.mouse_cap=1;v:frame();g.mouse_y=fv.top*2;v:frame();g.mouse_cap=0;v:frame()
  local wv=h.writes[#h.writes];eq(wv[2],'D_VOL');assert(math.abs(wv[3]-10^(12/20))<1e-6,wv[3]);h.a.values.D_VOL=1;g.mouse_x,g.mouse_y=0,0
  -- Name block: the track's colour (the theme's grey without one), its 200 grey outline only when selected.
  local function fills(r,gg,b)
    local out,cur={}
    for _,c in ipairs(g.calls) do
      -- (the sends' level bars, in the destination's colour at 40%, are not the strip's own fills)
      if c[1]=='set' then cur=c elseif c[1]=='rect' and cur and cur[5]~=.4 and math.abs(cur[2]*255-r)<1 and math.abs(cur[3]*255-gg)<1 and math.abs(cur[4]*255-b)<1 then out[#out+1]=c end
    end
    return out
  end
  at(88,595);eq(#fills(87,87,85),2);eq(#fills(200,200,200),4) -- (the name block and the colour bar; the outline's four sides)
  h.IsTrackSelected=function() return false end;at(88,595);eq(#fills(200,200,200),0);eq(#fills(36,36,36),1);h.IsTrackSelected=nil
  h.GetTrackColor=function() return 1 end;at(88,595);eq(#fills(204,179,49),2);h.GetTrackColor=function() return 0 end
  -- Widths, heights and pan modes: the required controls are present, inside the strip and apart; the racks keep three rows (an insert, a
  -- send and the pinned master send). Short strips first give up the empty send-list room, then shorten the meter box (to 60 pt).
  for _,hgt in ipairs({340,360,386,400,446,470,522,595,900}) do
    for _,w in ipairs({66,80,88,122}) do
      for _,mode in ipairs({3,5,6}) do
        h.a.values.I_PANMODE=mode;at(w,hgt);k=v.hits
        local ids={'name','ADD_FX','fx1','output','B_PHASE','I_AUTOMODE','I_RECMON','I_RECINPUT','IO','I_RECARM','I_SOLO','B_MUTE','meter','D_VOL'}
        for _,id in ipairs(mode==6 and {'D_DUALPANL','D_DUALPANR'} or mode==5 and {'D_PAN','D_WIDTH'} or {'D_PAN'}) do ids[#ids+1]=id end
        local order={}
        for _,id in ipairs(ids) do assert(k[id],id..' missing at '..w..'x'..hgt..' mode '..mode);order[#order+1]=k[id] end
        if k.freeze then order[#order+1]=k.freeze end
        assert(v.fx_box.rows+v.send_box.rows+1>=3,'racks keep 3 rows at '..w..'x'..hgt..' mode '..mode)
        for i,a in ipairs(order) do
          assert(a.x>=0 and a.x+a.w<=w+.01 and a.y>=0 and a.y+a.h<=hgt+.01,a.id..' leaves the strip at '..w..'x'..hgt)
          for j=i+1,#order do local b=order[j]
            assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,a.id..' overlaps '..b.id..' at '..w..'x'..hgt..' mode '..mode)
          end
        end
        assert(k.D_VOL.h>=54,'fader too short at '..hgt)
      end
    end
  end
  -- Growing the strip never loses a control or a rack row.
  for _,mode in ipairs({3,5,6}) do
    h.a.values.I_PANMODE=mode;local seen,rows={},0
    for hgt=340,900,2 do
      at(88,hgt);local n=v.fx_box.rows+v.send_box.rows
      assert(n>=rows,'rack rows drop at '..hgt);rows=n
      for id in pairs(seen) do assert(v.hits[id],id..' disappears at '..hgt) end
      for id in pairs(v.hits) do seen[id]=true end
    end
  end
  -- A wider strip: the fields and keys take the extra width, the routing row keeps its 76 pt (its art carries the text), the meter group is centred.
  h.a.values.I_PANMODE=3;at(122,595);k=v.hits;box(k.D_PAN,4,414,114,18);box(k.IO,4,371,76,16);box(k.I_RECINPUT,20,355,98,16);box(k.B_MUTE,75,391,26,20);box(k.D_VOL,63,459,31,124)
  -- Pan modes: stereo pan's width and dual pan's right pan take a row under the pan, which lifts the rows above it by 21 pt.
  h.a.values.I_PANMODE=5;at(88,595);box(v.hits.D_WIDTH,4,414,80,18);box(v.hits.D_PAN,4,393,80,18);box(v.hits.I_RECARM,4,370,26,20)
  h.a.values.I_PANMODE=6;at(88,595);box(v.hits.D_DUALPANR,4,414,80,18);box(v.hits.D_DUALPANL,4,393,80,18);h.a.values.I_PANMODE=3
  -- Short strips: at 340 pt the send-list room is gone and the meter box is 84 pt; at 316 its shortest, 60 pt, with three rack rows left.
  -- The racks still act (an insert opens, solo toggles through its own hit box).
  at(88,316);box(v.hits.D_VOL,46,316-139+70+3,31,54);eq(v.fx_box.rows+v.send_box.rows+1,3)
  at(88,340);k=v.hits;box(k.D_VOL,46,340-139+46+3,31,78);box(k.B_PHASE,9,340-134-84+2,16,16)
  local b0=#h.writes;g.mouse_x,g.mouse_y=0,0;k.fx1.action(8);assert(#h.writes>b0,'a rack row acts on a short strip')
  local hit=v.hits.I_SOLO;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(h.writes[#h.writes][2],'I_SOLO');g.mouse_x,g.mouse_y=0,0
  -- The '+' adds an FX (the Inspector's own add-FX path); the -10 dB key is the theme's custom action, drawn but inert.
  at(88,595);assert(v.hits.ADD_FX.action);for id in pairs(v.hits) do assert(not id:lower():match('minus'),id) end
  -- Master as the output strip, from its own macro: name block, inserts only, automation, its disabled record key (drawn, inert), S, M, pan,
  -- dB and the meter box; no polarity, input, output or arm.
  v.options.output_strip=true
  for _,hgt in ipairs({340,446,595,900}) do
    at(176,hgt);k=v.hits
    for _,id in ipairs({'ADD_FX','fx1','I_AUTOMODE','I_SOLO','B_MUTE','D_PAN','D_VOL','meter'}) do assert(k['out:'..id],id..' missing on the master at '..hgt) end
    for _,id in ipairs({'I_RECARM','I_RECMON','I_RECINPUT','IO','B_PHASE','name','output','send1'}) do eq(k['out:'..id],nil) end
    local order={}
    for id,a in pairs(k) do if id:match('^out:') and not id:match('^out:fx') then order[#order+1]=a end end
    for i,a in ipairs(order) do
      assert(a.x>=88-.01 and a.x+a.w<=176+.01 and a.y+a.h<=hgt+.01,a.id..' leaves the master at '..hgt)
      for j=i+1,#order do local b=order[j]
        assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,a.id..' overlaps '..b.id..' on the master at '..hgt)
      end
    end
  end
  at(176,595);k=v.hits
  box(k['out:I_AUTOMODE'],88+56,315,22,16);box(k['out:I_SOLO'],88+31,391,26,20);box(k['out:B_MUTE'],88+58,391,26,20)
  box(k['out:D_PAN'],88+4,414,80,18);box(k['out:D_VOL'],88+46,459,31,124);box(k['out:meter'],88+31,459,13,124)
  v.options.output_strip=false
  -- Recognised by its script: one changed rectangle leaves it generic.
  local changed,n=theme.rtconfig:gsub('set mcp%.volume %+ %[0 bitMBoxY%] %* Scale %+ %[46 3 31 124%]','set mcp.volume + [0 bitMBoxY] * Scale + [46 3 30 124]')
  assert(n==1);os.execute('mkdir -p \"'..env.cache..'/changed\"')
  local f2=assert(io.open(env.cache..'/changed/rtconfig.txt','w'));f2:write(changed);f2:close()
  eq(assert(Theme.resolve(env.cache..'/changed',env)).layout,'generic')
end)

test('Horizon (Dark and Light): lists from the top, rows from the bottom, the meter and fader taking what is left, one script for both editions', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/horizon',mkdir=function(p) os.execute('mkdir -p \"'..p..'\"') end}
  -- Dark and Light ship the same rtconfig.txt; recognition reads the script, never the file name.
  for _,name in ipairs({'Horizon_Dark_Theme.ReaperThemeZip','Horizon_Dark_Theme.ReaperTheme','Horizon_Theme.ReaperThemeZip'}) do
    local t=assert(Theme.resolve(home..name,env),name);eq(t.layout,'horizon');eq(t.row_height,10);eq(t.font,'Arimo')
  end
  local theme=assert(Theme.resolve(home..'Horizon_Dark_Theme.ReaperThemeZip',env))
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;g.blits={};g.calls={};v:frame() end
  local function box(hit,x,y,w,hh) assert(math.abs(hit.x-x)<.01,hit.id..' x '..hit.x);assert(math.abs(hit.y-y)<.01,hit.id..' y '..hit.y);assert(math.abs(hit.w-w)<.01,hit.id..' w '..hit.w);assert(math.abs(hit.h-hh)<.01,hit.id..' h '..hit.h) end
  -- The native screenshot's strip: 62 pt wide, 527 pt tall, stereo pan (every box measured against it).
  h.a.values.I_PANMODE=5
  at(62,527);eq(#v.bitmaps.missing,0);local k=v.hits
  box(k.FX,4,4,53,9);box(k.I_FXEN,49,4,8,9);box(k.fx1,3,13.5,53.5,10);box(k.IO,4,167,53,9)
  box(k.D_PAN,10.75,178,20,20);box(k.D_WIDTH,30.75,178,20,20)
  box(k.D_VOL,30.5,211,26.5,163.5);box(k.meter,6.5,213.5,21.5,158.5)
  box(k.I_RECINPUT,2,389,57,16);box(k.INFX,2,405,12,16);box(k.I_RECMODE,12,405,47,16)
  box(k.B_PHASE,10,423,20,20);box(k.I_AUTOMODE,32,423,20,20);box(k.I_RECARM,10,445,21,20);box(k.I_RECMON,31,445,21,20)
  box(k.B_MUTE,10,467,21,20);box(k.I_SOLO,31,467,21,20);box(k.name,2,489,57,20)
  -- Pan modes, widths and heights: nothing overlaps or leaves the strip; the racks stay clickable at every height.
  for _,hgt in ipairs({340,409,454,600}) do
    for _,w in ipairs({62,86,96,120}) do
      for _,mode in ipairs({3,5,6}) do
        h.a.values.I_PANMODE=mode;at(w,hgt);k=v.hits
        local ids={'fx1','output','B_MUTE','I_SOLO','name','D_VOL','meter','IO','FX'}
        for _,id in ipairs(mode==6 and {'D_DUALPANL','D_DUALPANR'} or mode==5 and {'D_PAN','D_WIDTH'} or {'D_PAN'}) do ids[#ids+1]=id end
        local order={}
        for _,id in ipairs(ids) do assert(k[id],id..' missing at '..w..'x'..hgt);order[#order+1]=k[id] end
        if mode==6 then eq(k.D_PAN,nil) end
        assert(k.fx1.action and k.output.action)
        assert(v.fx_box.rows+v.send_box.rows+1>=3,'racks keep 3 rows at '..hgt)
        for i,a in ipairs(order) do
          assert(a.x>=0 and a.x+a.w<=w+.01 and a.y>=0 and a.y+a.h<=hgt+.01,a.id..' leaves the strip at '..w..'x'..hgt)
          for j=i+1,#order do local b=order[j]
            assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,a.id..' overlaps '..b.id..' at '..w..'x'..hgt)
          end
        end
        assert(k.D_VOL.h>=40,'fader too short at '..hgt)
      end
    end
  end
  h.a.values.I_PANMODE=5
  -- A short strip gives the input rows up (the fader gives way first); the racks and mute/solo stay.
  at(62,340);assert(v.hits.I_RECINPUT==nil and v.hits.I_RECARM==nil and v.hits.B_MUTE and v.hits.fx1.action)
  local b0=#h.writes;g.mouse_x,g.mouse_y=0,0;v.hits.fx1.action(8);assert(#h.writes>b0,'a rack row acts on a short strip')
  local vh=v.hits.D_VOL.h;at(62,600);assert(v.hits.I_RECINPUT and v.hits.I_RECARM and v.hits.D_VOL.h>vh)
  -- Wider strips share the extra width between the meter and the fader; the bottom rows stay centred.
  at(96,527);k=v.hits;assert(k.meter.w>21.5+10 and k.D_VOL.w>26.5+10);assert(math.abs((k.B_MUTE.x+k.I_SOLO.x+21)/2-96/2)<1.01)
  -- Master as the output strip: no input, arm or polarity, a mono switch in the polarity place, the same rows otherwise.
  v.options.output_strip=true;at(172,527);k=v.hits
  assert(k['out:B_MUTE'] and k['out:I_SOLO'] and k['out:IO'] and k['out:FX'] and k['out:D_PAN'] and k['out:I_AUTOMODE'] and k['out:D_VOL'])
  for _,id in ipairs({'I_RECARM','I_RECMODE','I_RECMON','I_RECINPUT','INFX','B_PHASE','name'}) do eq(k['out:'..id],nil) end
  box(k['out:MONO'],108,445,20,20);box(k['out:I_AUTOMODE'],130,445,20,20);box(k['out:B_MUTE'],108,467,21,20);box(k['out:I_SOLO'],129,467,21,20)
  assert(k['out:D_VOL'].h>k.D_VOL.h,'the master has no input or record rows, so its fader is taller')
  -- Click through to the model.
  local before=#h.writes
  local hit=v.hits.I_SOLO;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(#h.writes,before+1);eq(h.writes[#h.writes][2],'I_SOLO')
  -- Light draws the same rows from the same script.
  local t2=assert(Theme.resolve(home..'Horizon_Theme.ReaperThemeZip',env))
  local v2=strip_view().new(h,g,dofile('inspector/model.lua').new(h),t2,{output_strip=false})
  g.ext_retina=2;g.w=124;g.h=1054;g.blits={};v2:frame();eq(#v2.bitmaps.missing,0);box(v2.hits.D_VOL,30.5,211,26.5,163.5)
  -- Recognised by its script: one changed rectangle falls back to the generic strip.
  local changed,n=theme.rtconfig:gsub('set idx_size(%s+)%* scale 16','set idx_size%1* scale 17')
  assert(n==1);os.execute('mkdir -p \"'..env.cache..'/changed\"')
  local f2=assert(io.open(env.cache..'/changed/rtconfig.txt','w'));f2:write(changed);f2:close()
  eq(assert(Theme.resolve(env.cache..'/changed',env)).layout,'generic')
end)

test('WT Imperial V5: the script\'s blocks from the top over a fader that takes what is left, a 400 pt group hung from the bottom, centred in wider strips', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/imperial',mkdir=function(p) os.execute('mkdir -p \"'..p..'\"') end}
  for _,name in ipairs({'WT_Imperial_V5_WIPsnapshot_build.ReaperThemeZip','WT_Imperial_V5_WIPsnapshot_build.ReaperTheme'}) do
    local t=assert(Theme.resolve(home..name,env),name);eq(t.layout,'imperial');eq(t.row_height,14)
  end
  for _,name in ipairs({'WT_Imperial.ReaperThemeZip','Imperial_LCS-mod-dark_v3.ReaperThemeZip'}) do -- the siblings write other rectangles: their own layout
    eq(assert(Theme.resolve(home..name,env),name).layout,'imperial2')
  end
  local theme=assert(Theme.resolve(home..'WT_Imperial_V5_WIPsnapshot_build.ReaperThemeZip',env))
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;g.blits={};g.calls={};v:frame() end
  local function box(hit,x,y,w,hh) assert(hit,'missing box');assert(math.abs(hit.x-x)<.01,hit.id..' x '..hit.x);assert(math.abs(hit.y-y)<.01,hit.id..' y '..hit.y);assert(math.abs(hit.w-w)<.01,hit.id..' w '..hit.w);assert(math.abs(hit.h-hh)<.01,hit.id..' h '..hit.h) end
  -- The native screenshot's strip: 94 pt wide, 1092 pt tall (every box measured against it and the script).
  at(94,1092);eq(#v.bitmaps.missing,0);local k=v.hits
  box(k.meter,6,6,38,88);box(k.I_RECINPUT,4,100,85,11);box(k.IO,18,138,16,16);box(k.INFX,61,135,21,21)
  box(k.I_AUTOMODE,9,172,76,29);box(k.FX,10,201,73,38);box(k.I_FXEN,66,210,16,16);box(k.fx1,10,248,74,14)
  box(k.I_RECARM,50,511,34,22);box(k.I_RECMON,16,545,21,21);box(k.I_RECMODE,8,566,77,34);box(k.D_PAN,26,624,42,42)
  box(k.name,0,694,94,18);box(k.I_SOLO,47,725,35,35);box(k.D_VOL,22,774,30,306);box(k.B_PHASE,71,790,14,14);box(k.B_MUTE,71,826,14,14)
  -- The script's own height: the racks' box gives way to a fader 18 pt shorter (three rows are the floor).
  at(94,874);k=v.hits;box(k.I_AUTOMODE,9,172,76,22);box(k.FX,10,194,73,32);box(k.D_VOL,22,574,30,288);box(k.name,0,494,94,18)
  -- Pan modes, widths and heights: nothing overlaps or leaves the strip; rack rows, pan, name, mute, solo and the fader stay at every height.
  for _,hgt in ipairs({340,409,454,600,874}) do
    for _,w in ipairs({86,94,96,120}) do
      for _,mode in ipairs({3,5,6}) do
        h.a.values.I_PANMODE=mode;at(w,hgt);k=v.hits
        local ids={'fx1','output','B_MUTE','I_SOLO','B_PHASE','name','D_VOL'}
        for _,id in ipairs(mode==6 and {'D_DUALPANL','D_DUALPANR'} or mode==5 and {'D_PAN','D_WIDTH'} or {'D_PAN'}) do ids[#ids+1]=id end
        for _,id in ipairs({'meter','I_RECINPUT','INFX','IO','I_AUTOMODE','FX','I_RECARM','I_RECMON','I_RECMODE'}) do if k[id] then ids[#ids+1]=id end end
        local order={}
        for _,id in ipairs(ids) do assert(k[id],id..' missing at '..w..'x'..hgt);order[#order+1]=k[id] end
        if mode==6 then eq(k.D_PAN,nil) end
        assert(k.fx1.action and k.output.action)
        assert(v.fx_box.rows+v.send_box.rows+1>=3,'racks keep 3 rows at '..hgt)
        for i,a in ipairs(order) do
          assert(a.x>=0 and a.x+a.w<=w+.01 and a.y>=0 and a.y+a.h<=hgt+.01,a.id..' leaves the strip at '..w..'x'..hgt)
          for j=i+1,#order do local b=order[j]
            assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,a.id..' overlaps '..b.id..' at '..w..'x'..hgt)
          end
        end
        assert(k.D_VOL.h>=90,'fader too short at '..hgt)
        assert(math.abs((k.B_MUTE.x+14/2)-(w-94)/2-78)<.01,'the 94 pt arrangement is centred at '..w)
      end
    end
  end
  -- A short strip gives the blocks above the racks up (the fader gives way first); the racks, pan, name, solo and mute stay.
  h.a.values.I_PANMODE=3;at(94,340);k=v.hits
  assert(k.I_RECARM==nil and k.I_RECINPUT==nil and k.meter==nil and k.I_AUTOMODE==nil and k.FX==nil and k.B_MUTE and k.fx1.action)
  local vh=k.D_VOL.h;local b0=#h.writes;g.mouse_x,g.mouse_y=0,0;k.fx1.action(8);assert(#h.writes>b0,'a rack row acts on a short strip')
  at(94,600);assert(v.hits.I_RECINPUT and v.hits.FX and v.hits.D_VOL.h>vh)
  at(94,1092);assert(v.hits.I_RECARM and v.hits.I_RECMODE and v.hits.I_AUTOMODE.h==29)
  -- Master as the output strip: no input, arm, record mode, polarity or name; a mono switch and solo, the same rows otherwise.
  v.options.output_strip=true;h.a.values.I_PANMODE=3;at(188,874);k=v.hits
  assert(k['out:B_MUTE'] and k['out:I_SOLO'] and k['out:IO'] and k['out:FX'] and k['out:D_PAN'] and k['out:I_AUTOMODE'] and k['out:D_VOL'] and k['out:MONO'] and k['out:meter'])
  for _,id in ipairs({'I_RECARM','I_RECMODE','I_RECMON','I_RECINPUT','INFX','B_PHASE','name'}) do eq(k['out:'..id],nil) end
  box(k['out:MONO'],108,505,42,51);box(k['out:I_SOLO'],151,507,35,35)
  assert(k['out:D_VOL'].h>=k.D_VOL.h,'the master has no record rows, so its fader is at least as tall')
  for _,w in ipairs({86,96,120}) do -- the master's rows stay inside its strip and clear of each other at every width
    at(w*2,454);k=v.hits;local ids={'out:MONO','out:I_SOLO','out:D_VOL','out:B_MUTE','out:D_PAN','out:fx1'}
    for i,id in ipairs(ids) do local a=assert(k[id],id..' missing');assert(a.x>=w-.01 and a.x+a.w<=w*2+.01,id..' leaves its strip at '..w)
      for j=i+1,#ids do local b=k[ids[j]];assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,id..' overlaps '..ids[j]..' at '..w) end end
  end
  -- Click through to the model.
  v.options.output_strip=false;at(94,874)
  local before=#h.writes
  local hit=v.hits.I_SOLO;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(#h.writes,before+1);eq(h.writes[#h.writes][2],'I_SOLO')
  -- Recognised by its script: one changed rectangle falls back to the generic strip.
  local changed,n=theme.rtconfig:gsub('set mcp.solo(%s+)%[47 507 35 35','set mcp.solo%1[47 508 35 35')
  assert(n==1);os.execute('mkdir -p \"'..env.cache..'/changed\"')
  local f2=assert(io.open(env.cache..'/changed/rtconfig.txt','w'));f2:write(changed);f2:close()
  eq(assert(Theme.resolve(env.cache..'/changed',env)).layout,'generic')
end)

test('Older Imperial siblings (WT Imperial, Imperial LCS-mod dark): one layout on two sets of numbers, a printed background cut into bands, blocks dropping on short strips, the master as the output strip', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/imperial2',mkdir=function(p) os.execute('mkdir -p \"'..p..'\"') end}
  local function box(hit,x,y,w,hh) assert(hit,'missing box');assert(math.abs(hit.x-x)<.01,hit.id..' x '..hit.x);assert(math.abs(hit.y-y)<.01,hit.id..' y '..hit.y);assert(math.abs(hit.w-w)<.01,hit.id..' w '..hit.w);assert(math.abs(hit.h-hh)<.01,hit.id..' h '..hit.h) end
  local specs={
    {key='wt',file='WT_Imperial',row=14,w=94,
     edits={'set mcp.solo(%s+)%[47 507 35 35','set mcp.solo%1[47 508 35 35','set master.mcp.mono(%s+)%[14 505 42 58','set master.mcp.mono%1[14 506 42 58'},
     native=function(k) -- the script's rectangles on the 94 x 874 design, bottom ones hung 220 pt lower (the screenshot's 1094 pt strip)
       box(k.meter,9,7,24,100);box(k.I_RECINPUT,44,98,40,10);box(k.IO,17,137,18,23);box(k.INFX,60,135,21,24);box(k.I_AUTOMODE,12,183,12,12);box(k.FX,11,211,21,24)
       box(k.I_FXEN,66,213,18,23);box(k.fx1,11,253,72,14);box(k.I_RECARM,50,513,34,22);box(k.I_RECMON,16,548,21,24);box(k.I_RECMODE,32,579,22,21)
       box(k.D_PAN,29,629,36,36);box(k.name,21,695,72,20);box(k.I_SOLO,47,727,35,35);box(k.B_PHASE,71,792,14,14);box(k.B_MUTE,71,828,14,14);box(k.D_VOL,22,776,30,306) end,
     rows={12,3},
     m5=function(k) box(k.D_PAN,18,620,58,12);box(k.D_WIDTH,18,667,58,12) end,
     m6=function(k) box(k.D_DUALPANL,12,637,27,27);box(k.D_DUALPANR,53,637,27,27) end,
     at874=function(k) box(k.I_AUTOMODE,12,183,12,12);box(k.FX,11,211,21,24);box(k.fx1,11,253,72,14);box(k.D_PAN,29,445,36,36);box(k.name,21,511,72,20);box(k.D_VOL,22,592,30,270);box(k.I_SOLO,47,543,35,35) end,
     master=function(k) box(k['out:meter'],114,21,78,131);box(k['out:IO'],182,579,18,23);box(k['out:I_AUTOMODE'],118,183,12,12);box(k['out:FX'],112,211,21,24)
       box(k['out:fx1'],108,253,89,14);box(k['out:D_PAN'],134,629,36,36);box(k['out:MONO'],108,725,42,51);box(k['out:I_SOLO'],158,727,35,35);box(k['out:B_MUTE'],176,828,14,14);box(k['out:D_VOL'],119,776,30,306) end},
    {key='lcs',file='Imperial_LCS-mod-dark_v3',row=12,w=70,
     edits={'set mcp.solo(%s+)%[40 507 24 24','set mcp.solo%1[40 508 24 24','set master.mcp.mono(%s+)%[64 506 42 56','set master.mcp.mono%1[64 507 42 56'},
     native=function(k) -- the base layout (70 pt strip, the unnamed layout REAPER shows as Default), rack following the strip's width
       box(k.meter,11,7,50,100);box(k.I_RECINPUT,7,493,53,9);box(k.IO,5,137,18,22);box(k.INFX,52,133,15,15);box(k.I_AUTOMODE,15,159,40,12);box(k.FX,2,174,21,24)
       box(k.I_FXEN,49,176,18,23);box(k.fx1,4,215,60,12);box(k.I_RECARM,30,523,34,22);box(k.I_RECMON,8,524,14,14);box(k.I_RECMODE,24,562,22,21)
       box(k.D_PAN,17,603,36,36);box(k.name,0,695,70,20);box(k.I_SOLO,40,727,24,24);box(k.B_PHASE,46,674,14,14);box(k.B_MUTE,5,727,24,24);box(k.D_VOL,20,776,30,306) end,
     rows={16,5},
     m5=function(k) box(k.D_PAN,6,605,58,12);box(k.D_WIDTH,6,640,58,12) end,
     m6=function(k) box(k.D_DUALPANL,6,608,27,27);box(k.D_DUALPANR,37,608,27,27) end,
     at874=function(k) box(k.I_AUTOMODE,15,159,40,12);box(k.FX,2,174,21,24);box(k.fx1,4,215,60,12);box(k.D_PAN,17,383,36,36);box(k.name,0,475,70,20);box(k.D_VOL,20,556,30,306);box(k.I_SOLO,40,507,24,24) end,
     master=function(k) box(k['out:meter'],90,21,78,131);box(k['out:IO'],158,579,18,23);box(k['out:I_AUTOMODE'],105,183,50,12);box(k['out:FX'],88,211,21,24)
       box(k['out:fx1'],84,253,89,12);box(k['out:D_PAN'],110,628,36,36);box(k['out:MONO'],134,726,42,50);box(k['out:B_MUTE'],84,728,35,33);box(k['out:D_VOL'],95,776,30,306);eq(k['out:I_SOLO'],nil) end},
  }
  for _,spec in ipairs(specs) do
    for _,ext in ipairs({'.ReaperThemeZip','.ReaperTheme'}) do
      local t=assert(Theme.resolve(home..spec.file..ext,env),spec.file..ext);eq(t.layout,'imperial2');eq(t.imp2,spec.key);eq(t.row_height,spec.row)
    end
    local theme=assert(Theme.resolve(home..spec.file..'.ReaperThemeZip',env))
    local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
    local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;g.blits={};g.calls={};v:frame() end
    -- The native screenshot's strip: its width, 1094 pt tall, balance pan; every box is the script's rectangle (the rack's rows 14 or 12 pt).
    h.a.values.I_PANMODE=3;at(spec.w,1094);eq(spec.file..':'..table.concat(v.bitmaps.missing,','),spec.file..':');spec.native(v.hits);eq(v.fx_box.rows,spec.rows[1]);eq(v.send_box.rows,spec.rows[2])
    h.a.values.I_PANMODE=5;at(spec.w,1094);spec.m5(v.hits)
    h.a.values.I_PANMODE=6;at(spec.w,1094);spec.m6(v.hits);eq(v.hits.D_PAN,nil)
    -- The script's own height: the racks give up 18 pt steps of the fader first; the blocks stay.
    h.a.values.I_PANMODE=3;at(spec.w,874);spec.at874(v.hits)
    -- Pan modes, widths and heights: nothing overlaps or leaves the strip; rack rows, pan, name, mute, solo, polarity and the fader stay at every height.
    for _,hgt in ipairs({340,409,454,600,874,1094}) do
      for _,w in ipairs({86,94,96,120}) do
        for _,mode in ipairs({3,5,6}) do
          h.a.values.I_PANMODE=mode;at(w,hgt);local k=v.hits
          local ids={}
          for id in pairs(k) do ids[#ids+1]=id end
          table.sort(ids)
          for _,id in ipairs({'fx1','output','B_MUTE','I_SOLO','B_PHASE','name','D_VOL'}) do assert(k[id],id..' missing at '..w..'x'..hgt) end
          for _,id in ipairs(mode==6 and {'D_DUALPANL','D_DUALPANR'} or mode==5 and {'D_PAN','D_WIDTH'} or {'D_PAN'}) do assert(k[id],id..' missing at '..w..'x'..hgt) end
          if mode==6 then eq(k.D_PAN,nil) end
          assert(k.fx1.action and k.output.action)
          assert(v.fx_box.rows+v.send_box.rows+1>=3,'racks keep 3 rows at '..hgt)
          for i,a in ipairs(ids) do local A=k[a]
            assert(A.x>=0 and A.x+A.w<=w+.01 and A.y>=0 and A.y+A.h<=hgt+.01,a..' leaves the strip at '..w..'x'..hgt)
            for j=i+1,#ids do local B=k[ids[j]]
              assert(A.x+A.w<=B.x+.01 or B.x+B.w<=A.x+.01 or A.y+A.h<=B.y+.01 or B.y+B.h<=A.y+.01,a..' overlaps '..ids[j]..' at '..w..'x'..hgt)
            end
          end
          assert(k.D_VOL.h>=90,'fader too short at '..hgt)
        end
      end
    end
    -- Rows only ever appear as the strip grows: no block, and no rack row, a shorter strip shows is hidden on a taller one.
    do local seen,rows={}
      for hgt=340,900,10 do
        h.a.values.I_PANMODE=3;at(spec.w,hgt);local k=v.hits;local n=v.fx_box.rows+v.send_box.rows
        for _,id in ipairs({'meter','I_RECINPUT','IO','I_AUTOMODE','FX','I_RECARM','I_RECMON','I_RECMODE'}) do assert(k[id] or not seen[id],spec.file..': '..id..' vanishes at '..hgt);seen[id]=seen[id] or k[id]~=nil end
        assert(not rows or n>=rows,spec.file..': racks lose rows at '..hgt..' ('..n..' after '..(rows or 0)..')');rows=n
      end
    end
    -- A short strip gives the blocks above the racks up (the fader gives way first); the racks, pan, name, mute and solo stay.
    h.a.values.I_PANMODE=3;at(spec.w,340);local k=v.hits
    assert(k.I_RECARM==nil and k.I_RECINPUT==nil and k.meter and k.I_AUTOMODE==nil and k.FX==nil and k.IO==nil and k.B_MUTE and k.B_PHASE and k.fx1.action)
    local vh=k.D_VOL.h;local b0=#h.writes;g.mouse_x,g.mouse_y=0,0;k.fx1.action(8);assert(#h.writes>b0,'a rack row acts on a short strip')
    at(spec.w,600);assert(v.hits.I_RECINPUT and v.hits.FX and v.hits.meter and v.hits.IO and v.hits.D_VOL.h>vh and v.hits.I_RECARM==nil)
    at(spec.w,1094);assert(v.hits.I_RECARM and v.hits.I_RECMODE and v.hits.I_AUTOMODE and v.hits.I_RECMON)
    -- Wider strips centre the arrangement (the LCS rack follows the width); a narrower one crops it without nudging more than its edges.
    at(96,454);if spec.key=='wt' then box(v.hits.B_MUTE,72,296,14,14) else box(v.hits.fx1,4,6,86,12);box(v.hits.B_MUTE,18,195,24,24) end
    at(86,454);if spec.key=='wt' then box(v.hits.B_MUTE,67,296,14,14);box(v.hits.name,17,163,69,20) else box(v.hits.fx1,4,6,76,12);box(v.hits.B_MUTE,13,195,24,24) end
    -- The master as the output strip (its own 118 pt background): mono switch, mute, solo only where the theme's master has one; no input, arm, record mode, polarity.
    v.options.output_strip=true;h.a.values.I_PANMODE=3;at(188,454);k=v.hits
    for _,id in ipairs({'I_RECARM','I_RECMODE','I_RECMON','I_RECINPUT','INFX','B_PHASE','name'}) do eq(k['out:'..id],nil) end
    for _,id in ipairs({'B_MUTE','D_PAN','D_VOL','MONO','fx1'}) do assert(k['out:'..id],id..' missing on the master') end
    at(spec.w+118,1094);spec.master(v.hits)
    h.a.values.I_PANMODE=5;h.master.values.I_PANMODE=5;at(236,1094);k=v.hits;assert(k['out:D_PAN'] and k['out:D_WIDTH'])     -- the Inspector's other pan modes use the track's rectangles beside the master's knob
    for _,w in ipairs({86,96,120}) do for _,hgt in ipairs({340,454,874}) do for _,mode in ipairs({3,5,6}) do
      h.a.values.I_PANMODE=mode;h.master.values.I_PANMODE=mode;at(w*2,hgt);k=v.hits
      local ids={};for id in pairs(k) do if id:sub(1,4)=='out:' then ids[#ids+1]=id end end;table.sort(ids)
      for _,id in ipairs({'out:MONO','out:B_MUTE','out:D_VOL','out:fx1'}) do assert(k[id],id..' missing at '..w..'x'..hgt) end
      for i,id in ipairs(ids) do local A=k[id];assert(A.x>=v.out.ox-.01 and A.x+A.w<=w*2+.01 and A.y>=0 and A.y+A.h<=hgt+.01,id..' leaves its strip at '..w..'x'..hgt)
        for j=i+1,#ids do local B=k[ids[j]];assert(A.x+A.w<=B.x+.01 or B.x+B.w<=A.x+.01 or A.y+A.h<=B.y+.01 or B.y+B.h<=A.y+.01,id..' overlaps '..ids[j]..' at '..w..'x'..hgt..'/'..mode) end end
    end end end
    h.master.values.I_PANMODE=nil;h.a.values.I_PANMODE=3
    -- Click through to the model (the track's solo; the master's mono and mute go through the same hits).
    v.options.output_strip=false;at(spec.w,1094)
    local before=#h.writes
    local hit=v.hits.I_SOLO;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
    eq(#h.writes,before+1);eq(h.writes[#h.writes][2],'I_SOLO')
    -- Recognised by its script: one changed rectangle in the track's or in the master's statements falls back to the generic strip.
    local function changed(pattern,repl)
      local c,n=theme.rtconfig:gsub(pattern,repl,1);assert(n==1,pattern)
      os.execute('mkdir -p \"'..env.cache..'/changed\"')
      local f2=assert(io.open(env.cache..'/changed/rtconfig.txt','w'));f2:write(c);f2:close()
      return assert(Theme.resolve(env.cache..'/changed',env)).layout
    end
    eq(changed(spec.edits[1],spec.edits[2]),'generic');eq(changed(spec.edits[3],spec.edits[4]),'generic')
  end
end)

test('Theme Adjuster values are read live only while following REAPER\'s theme', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local params={{'LayoutA-verboseMcp',1},{'selDot',0}}
  h.ThemeLayout_GetParameter=function(i) local p=params[i+1];if p then return p[1],'',p[2],0,0,1 end;return nil end
  local App=dofile('inspector/app.lua')
  local app=App.new(h,g);assert(app:start());app:frame()
  eq(app.theme.live['LayoutA-verboseMcp'],1);eq(app.theme.param('selDot',1),0);eq(app.theme.param('absent',5),5)
  assert(app:load_path(REAPERTIPS));app:frame();eq(app.theme.live,nil)   -- a pinned theme uses its own defaults
  app:stop();eq(#h.writes,0)
end)

test('narrow panels drop the meter before controls can collide; double-click resets the fader', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),assert(Theme.resolve(REAPERTIPS)))
  for _,width in ipairs({66,74,86,122,200}) do
    g.ext_retina=2;g.w=width*2;g.h=1400;v:frame()
    eq(v.layout.meter,width>=86);eq(v.hits.meter~=nil,width>=86)
    local f,b=v.hits.D_VOL,v.hits.B_MUTE
    assert(f.x>=0 and f.x+f.w<=b.x,'fader collides with buttons at '..width)
    if v.hits.meter then assert(v.hits.meter.x+v.hits.meter.w<=f.x+2,'meter collides with fader at '..width) end
  end
  h.a.values.D_VOL=.25;v:frame()
  local hit=v.hits.D_VOL;g.mouse_x=(hit.x+hit.w/2)*2;g.mouse_y=(hit.top+5)*2
  g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame();local moved=h.a.values.D_VOL
  g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame();eq(h.a.values.D_VOL,1);assert(moved~=1)
end)

test('pan modes expose bounded independent controls and refuse stale mode writes', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local m=dofile('inspector/model.lua').new(h)
  local env={cache=h.cache..'/pan',mkdir=h.RecursiveCreateDirectory}
  local Theme=dofile('inspector/theme.lua');local View=strip_view()
  local dir=h.GetResourcePath()..'/ColorThemes/'
  for _,theme in ipairs({assert(Theme.resolve(REAPERTIPS)),assert(Theme.resolve(dir..'Reapertips Theme.ReaperThemeZip',env)),
    assert(Theme.resolve(dir..'Default_6.0.ReaperThemeZip',env)),assert(Theme.resolve(dir..'Default_7.0.ReaperThemeZip',env)),
    assert(Theme.resolve(dir..'Neptune VI.ReaperThemeZip',env))}) do
    h.a.values.I_PANMODE=5;h.a.values.D_WIDTH=.77;h.master.values.I_PANMODE=6
    h.master.values.D_DUALPANL=-1;h.master.values.D_DUALPANR=1
    g.w=368;g.h=1400
    local v=View.new(h,g,m,theme);v:frame();eq(v.snapshot.D_WIDTH,.77)
    local pan,width=v.hits.D_PAN,v.hits.D_WIDTH
    assert(pan and width and pan.x+pan.w<=width.x,theme.layout)
    local left,right=v.hits['out:D_DUALPANL'],v.hits['out:D_DUALPANR']
    assert(left and right and left.w>left.h and left.y+left.h<=right.y,theme.layout)
    eq(v.hits['out:D_PAN'],nil)
    g.mouse_x=(width.x+width.w/2)*2;g.mouse_y=(width.y+5)*2;g.mouse_cap=1;v:frame()
    g.mouse_x=g.mouse_x-10;v:frame();g.mouse_cap=0;v:frame()
    assert(math.abs(h.a.values.D_WIDTH-.67)<1e-8);eq(h.a.values.D_PAN,0)
    g.mouse_x=(left.x+left.w/2)*2;g.mouse_y=(left.y+left.h/2)*2;g.mouse_cap=1;v:frame()
    g.mouse_x=g.mouse_x+left.w;v:frame();assert(h.master.values.D_DUALPANL>-.2);eq(h.master.values.D_DUALPANR,1)
    h.master.values.I_PANMODE=5;local n=#h.writes
    g.mouse_x=g.mouse_x+10;v:frame();eq(#h.writes,n);eq(v.drag,nil)
    g.mouse_cap=0;v:frame()
    assert(m:set(v.snapshot,'D_WIDTH',-4));eq(h.a.values.D_WIDTH,-1)
    assert(not m:set(v.snapshot,'D_DUALPANR',0))
  end
end)

test('Default 7 derivatives are detected by normal mixer structure', function()
  local h=dofile('tests/synthetic.lua').host();local Theme=dofile('inspector/theme.lua')
  local env={cache=h.cache..'/d7-derivatives',mkdir=h.RecursiveCreateDirectory}
  for _,name in ipairs({'Default_7.0_LCS_Flat-Anti-Theme.ReaperThemeZip','Default_7.0_WT_TheAntiTheme.ReaperTheme',
    'Default_7.0_WT_TheAntiTheme_custom.ReaperTheme','Default_7_Dark_7.ReaperTheme',
    'LCS_Flat-7.ReaperThemeZip','MK_Colored_Stripes_v5.3.ReaperThemeZip'}) do
    local theme=assert(Theme.resolve(h.GetResourcePath()..'/ColorThemes/'..name,env));assert(theme.layout=='default7',name)
    eq(theme.tk,nil) -- (TK Theme's own strip is recognised from statements none of them have)
  end
end)

test('Studio Graphite Console reuses Default 7 only with compatible normal track and master geometry', function()
  local h=dofile('tests/synthetic.lua').host();local Theme=dofile('inspector/theme.lua')
  local env={cache=h.cache..'/graphite-recognition',mkdir=h.RecursiveCreateDirectory}
  local sample
  for _,edition in ipairs({'',' - Amethyst',' - Cobalt',' - Ember',' - Rose Quartz',' - Volt'}) do
    for _,ext in ipairs({'.ReaperThemeZip','.ReaperTheme'}) do
      local t=assert(Theme.resolve(THEME_HOME..'Studio Graphite Console'..edition..ext,env))
      eq(t.layout,'default7');eq(t.graphite,true);eq(t.borrowed,nil);eq(t.tk,nil)
      eq(t.row_height,18);eq(t.param('mcpBgColR'),30);eq(t.param('masterMcpBgColG'),45)
      sample=t
    end
  end
  local d=env.cache..'/renamed';env.mkdir(d)
  local function resolve(cfg)
    local f=assert(io.open(d..'/rtconfig.txt','w'));f:write(cfg);f:close()
    return assert(Theme.resolve(d))
  end
  -- Case, comments and continuations are syntax, not identity. No source filename is needed.
  local cfg=sample.rtconfig:gsub('endMacro','endmacro'):gsub('set mcpFormW','; fixture comment\nset mcpFormW')
  eq(resolve(cfg).graphite,true)
  local continued=cfg:gsub('set mcpFormW ', 'set mcpFormW \\\n ')
  eq(resolve(continued:gsub('\n','\r\n')).graphite,true)
  local cosmetic=cfg:gsub("mcpBgColR([^\n]-) 30",'mcpBgColR%1 41')
  eq(resolve(cosmetic).graphite,true)
  for _,change in ipairs({{'[6 6 -12 20]','[6 6 -12 21]'}, {'[-26 6 25 -36]','[-26 6 26 -36]'},
    {'[0 0 0 24]','[0 0 0 25]'}, {'[0 18 80 80]','[0 19 80 80]'},
    {'[0 0 24]','[0 0 25]'}, {'[0 6 -24 -26]','[0 6 -24 -27]'},
    {'[0 mcp.custom.sectionPan{3}] * -1','[10 mcp.custom.sectionPan{3}] * -1'}}) do
    local escaped=change[1]:gsub('%p','%%%0');local changed,n=cfg:gsub(escaped,change[2]);assert(n>0)
    local t=resolve(changed);eq(t.layout,'generic');eq(t.graphite,nil)
  end
  eq(resolve("; Studio Graphite Console\nset mcp.size [88 360]").layout,'generic')
  local stock=assert(Theme.resolve(THEME_HOME..'Default_7.0.ReaperThemeZip',env));eq(stock.graphite,nil)
end)

test('Studio Graphite Console keeps tinted dark bodies, selected tops and dark labels on the shared strip', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local selected=true;h.IsTrackSelected=function(t) return t==h.a and selected end
  local Theme=dofile('inspector/theme.lua')
  local t=assert(Theme.resolve(THEME_HOME..'Studio Graphite Console.ReaperThemeZip',
    {cache=h.cache..'/graphite-view',mkdir=h.RecursiveCreateDirectory}))
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),t,{output_strip=false})
  local rects,labels={},{}
  local rect,text=v.rect,v.text
  v.rect=function(self,x,y,w,hh,col) rects[#rects+1]={x=x,y=y,w=w,h=hh,col=col};return rect(self,x,y,w,hh,col) end
  v.text=function(self,str,x,y,w,hh,col,...) labels[str]=col;return text(self,str,x,y,w,hh,col,...) end
  local function at(w,height,scale)
    rects,labels={},{};g.w=w*scale;g.h=height*scale;g.ext_retina=scale;v:frame()
  end
  local function painted(y,height,wanted)
    for _,r in ipairs(rects) do
      if r.x==0 and r.y==y and r.h==height then
        local ok=true;for i=1,#wanted do if math.abs((r.col[i] or 255)-wanted[i])>.001 then ok=false end end
        if ok then return true end
      end
    end
    return false
  end
  h.GetTrackColor=function(track) return track==h.a and 0x1000001 or 0 end
  h.ColorFromNative=function() return 60,140,200 end
  at(122,640,2)
  local base={60*.3+30*.7,140*.3+33*.7,200*.3+36*.7}
  assert(painted(v.layout.T,v.layout.L,base),'no white selection wash across the fader body')
  assert(painted(v.layout.B,24,{10,12,14,70}),'name fill stays translucent and dark')
  assert(painted(620,20,{152,194,226}),'selected footer mixes half the track colour with its neutral lift')
  eq(labels.Synth[1],245);eq(labels.Synth[2],247)
  eq(labels['1'][1],230) -- number contrast follows the raw track colour, not its pale selected footer
  assert(v.bitmaps.cache.console_mcp_shade,'native shade artwork must be used')
  selected=false;at(122,640,2)
  assert(painted(620,20,{60,140,200}),'unselected footer retains the exact track colour')
  assert(labels.Synth[1]~=245,'held/unselected name is not the selected white')
  local shadeDraws=0
  local draw=v.bitmaps.draw
  v.bitmaps.draw=function(self,name,...)
    if name=='console_mcp_shade' then shadeDraws=shadeDraws+1 end
    return draw(self,name,...)
  end
  t.live={customColorDepthParam=0};at(122,640,2)
  eq(shadeDraws,0)
  assert(painted(v.layout.B,24,{38,38,38}),'zero tint uses opaque neutral name fill')
  assert(not painted(v.layout.B,24,{10,12,14,70}),'zero tint must not retain translucent name fill')
  t.live={customColorDepthParam=30};at(122,640,2)
  assert(shadeDraws>0,'positive tint restores shade')
  t.live=nil
  for _,scale in ipairs({1,2}) do for _,w in ipairs({88,122,200}) do for _,height in ipairs({400,470,640}) do
    for _,mode in ipairs({0,3,5,6}) do
      h.a.values.I_PANMODE=mode;at(w,height,scale)
      for _,id in ipairs({'B_MUTE','I_SOLO','FX','D_VOL','meter','name','output','I_RECINPUT'}) do assert(v.hits[id],id) end
      if mode==5 then assert(v.hits.D_PAN and v.hits.D_WIDTH)
      elseif mode==6 then assert(v.hits.D_DUALPANL and v.hits.D_DUALPANR)
      else assert(v.hits.D_PAN);eq(v.hits.D_WIDTH,nil) end
      for id,hit in pairs(v.hits) do assert(hit.x>=0 and hit.x+hit.w<=w+.01 and hit.y>=0 and hit.y+hit.h<=height+.01,id) end
    end
  end end end
  h.a.values.I_PANMODE=3;at(122,640,2)
  local hit=assert(v.hits.B_MUTE);g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(h.writes[#h.writes][2],'B_MUTE')
  v.options.output_strip=true;at(244,640,2)
  for _,id in ipairs({'out:D_VOL','out:meter','out:B_MUTE','out:FX'}) do assert(v.hits[id],id) end
  eq(v.hits['out:I_RECINPUT'],nil);eq(v.hits['out:I_RECARM'],nil)
end)

test('Default 7 mixer colours follow simple aliases without overriding direct settings', function()
  local h=dofile('tests/synthetic.lua').host();local Theme=dofile('inspector/theme.lua')
  local env={cache=h.cache..'/bg-alias',mkdir=h.RecursiveCreateDirectory};local dir=h.GetResourcePath()..'/ColorThemes/'
  local mk=assert(Theme.resolve(dir..'MK_Colored_Stripes_v5.3.ReaperThemeZip',env))
  local stock=assert(Theme.resolve(dir..'Default_7.0.ReaperThemeZip',env))
  eq(stock.param('mcpBgColR',-1),129)
  for _,key in ipairs({'mcpBgColR','mcpBgColG','mcpBgColB'}) do eq(mk.param(key,-1),51) end
  mk.live={tcpBgColAll=76,mcpBgColG=0}
  eq(mk.param('mcpBgColR',-1),76);eq(mk.param('mcpBgColG',-1),0);eq(mk.param('mcpBgColB',-1),76)
  local d=env.cache..'/fixture';env.mkdir(d)
  local f=assert(io.open(d..'/rtconfig.txt','w'));f:write([[
set mcpBgColR loop
set loop mcpBgColR
set mcpBgColG bright
set mcpBgColG + bright 4
set mcpBgColB bright
define_parameter mcpBgColB 'Direct blue' 19 0 255
define_parameter bright 'Brightness' 51 0 255
]],stock.rtconfig:gsub('\ndefine_parameter mcpBgCol[RGB][^\r\n]*',''));f:close()
  local sample=assert(Theme.resolve(d))
  eq(sample.layout,'default7');eq(sample.param('mcpBgColR',-1),-1)
  eq(sample.param('mcpBgColG',-1),-1)
  eq(sample.param('mcpBgColB',-1),19)
end)

test('stock themes request their own font and draw Default 7 pan cap without enlargement', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local Theme=dofile('inspector/theme.lua');local View=strip_view()
  local env={cache=h.cache..'/pan-art',mkdir=h.RecursiveCreateDirectory};local dir=h.GetResourcePath()..'/ColorThemes/'
  local v=View.new(h,g,dofile('inspector/model.lua').new(h),assert(Theme.resolve(dir..'Default_6.0.ReaperThemeZip',env)))
  g.w=184;v:frame()
  local function font(face) for _,c in ipairs(g.calls) do if c[1]=='setfont' and c[2]==1 and c[3]==face then return true end end end
  assert(font('Calibri'))
  g.calls={};g.blits={};v.theme=assert(Theme.resolve(dir..'Default_7.0.ReaperThemeZip',env));v:frame()
  assert(font('Inter'))
  local slot=v.bitmaps.cache.tcp_pan_knob_small.slot;local found=false
  for _,b in ipairs(g.blits) do if b[1]==slot then found=true;eq(b[6],b[10]);eq(b[7],b[11]) end end
  assert(found)
  assert(v.bitmaps.cache.tcp_pan_knob_stack,'stock Default 7 uses the theme marker stack')
  h.a.values.I_PANMODE=5;h.a.values.D_WIDTH=1;v:frame()
  assert(v.bitmaps.cache.mcp_width_knob_small,'the stereo width cap has distinct art')
end)

test('Default 7 family draws theme pan cap and value-indexed marker without a generated line', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local Theme=dofile('inspector/theme.lua');local View=strip_view()
  local env={cache=h.cache..'/pan-frames',mkdir=h.RecursiveCreateDirectory}
  for _,item in ipairs({{'Default_7_Dark_7.ReaperTheme',25},{'Default_7.0_WT_TheAntiTheme.ReaperTheme',41},
    {'Default_7.0_LCS_Flat-Anti-Theme.ReaperThemeZip',41},{'Default_7.0_WT_TheAntiTheme_custom.ReaperTheme',41}}) do
    local theme=assert(Theme.resolve(h.GetResourcePath()..'/ColorThemes/'..item[1],env))
    local v=View.new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
    g.w=184;g.h=1400
    for _,mode in ipairs({3,5}) do
      h.a.values.I_PANMODE=mode;h.a.values.D_WIDTH=1
      for _,p in ipairs({-1,0,1}) do
        local pointers=0;v.pointer=function() pointers=pointers+1 end
        h.a.values.D_PAN=p;g.blits={};v:frame()
        local cap=assert(v.bitmaps.cache.tcp_pan_knob_small,item[1]..': cap')
        local stack=assert(v.bitmaps.cache.tcp_pan_knob_stack,item[1]..': marker stack')
        local drawn=false;local frame=math.floor((p+1)*(item[2]-1)/2+.5)
        for _,b in ipairs(g.blits) do
          if b[1]==stack.slot then eq(b[5],frame*40);eq(b[6],40);eq(b[7],40);eq(b[10],40);eq(b[11],40);drawn=true end
        end
        assert(drawn and cap.slot<stack.slot);eq(pointers,0)
      end
    end
  end
  eq(#h.writes,0)
end)

test('stereo width uses theme frames and paints shared backing before the pan face', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local Theme=dofile('inspector/theme.lua');local View=strip_view()
  local env={cache=h.cache..'/width-frames',mkdir=h.RecursiveCreateDirectory};local dir=h.GetResourcePath()..'/ColorThemes/'
  g.w=188;g.h=1500;h.a.values.I_PANMODE=5
  for _,case in ipairs({{'Default_7.0.ReaperThemeZip','tcp_wid_knob_stack',25,true},
    {'LCS_Flat-7.ReaperThemeZip','mcp_wid_knob_stack',35},
    {'MK_Colored_Stripes_v5.3.ReaperThemeZip','mcp_wid_knob_stack',35},
    {'Reapertips Theme_Custom2.ReaperTheme','tcp_wid_knob_stack',73}}) do
    local theme=assert(Theme.resolve(dir..case[1],env))
    local v=View.new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
    for _,w in ipairs({-1,0,.33,1}) do
      g.blits={};h.a.values.D_WIDTH=w;v:frame()
      local a=assert(v.bitmaps.cache[case[2]],case[1]..': width stack')
      local marker,back,pan
      for i,b in ipairs(g.blits) do
        if b[1]==a.slot then marker=i;eq(b[5],a.y+math.floor((w+1)*(case[3]-1)/2+.5)*a.w) end
        if case[4] then
          if b[1]==v.bitmaps.cache.mcp_width_knob_small.slot then back=i end
          if b[1]==v.bitmaps.cache.tcp_pan_knob_small.slot then pan=i end
        end
      end
      assert(marker,case[1]..': width frame drawn')
      if case[4] then assert(back<pan and pan<marker,'backing must not cover the pan cap') end
    end
  end
  eq(#h.writes,0)
end)

test('dual-pan track refuses balance writes at model boundary', function()
  local h=dofile('tests/synthetic.lua').host();h.a.values.I_PANMODE=6
  local m=dofile('inspector/model.lua').new(h);local token=m:snapshot()
  assert(not m:set(token,'D_PAN',.8));eq(#h.writes,0)
end)

test('theme paths are literal data including spaces/apostrophes and invalid load retains current theme', function()
  local Theme=dofile('inspector/theme.lua')
  local theme=assert(Theme.resolve('tests/fixtures/Quoted theme.ReaperTheme'))
  eq(theme.dir,"tests/fixtures/theme's [safe] assets");eq(theme.row_height,19)
  eq(assert(Theme.resolve('"tests/fixtures/theme\'s [safe] assets/"')).dir,theme.dir)
  assert(not Theme.resolve('tests/fixtures/missing.ReaperTheme'))
  assert(not Theme.resolve('bad\npath'));assert(not Theme.resolve('bad\0path'))
  assert(not Theme.resolve("x'; os.execute('false'); --"))
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx();without_stock(h)
  local app=dofile('inspector/app.lua').new(h,g);assert(app:start());local before=app.theme
  assert(not app:load_path('/not/a/theme'));eq(app.theme,before)
  g.menu=2;h.GetUserInputs=function() return true,"tests/fixtures/theme's [safe] assets" end
  app:choose_theme();eq(app.theme.dir,theme.dir);eq(h.ext['JustTheStrip/theme_choice'],theme.dir)
  g.menu=1;app:menu();eq(g.dockstate&1,1);app:menu();eq(g.dockstate&1,0)
  eq(#h.writes,0);app:stop()
end)

test('native volume mapping roundtrips zero/unity/maximum with exact bounds', function()
  local Model=dofile('inspector/model.lua')
  local r={DB2SLIDER=function(d) return d+150 end,SLIDER2DB=function(s) return s-150 end}
  local v=Model.volume_mapping(r);assert(v.native);eq(v.to_gain(-1),0)
  eq(v.to_position(0),0);eq(v.to_position(999),1)
  for _,gain in ipairs({.0001,.1,1,10^(12/20)}) do assert(math.abs(v.to_gain(v.to_position(gain))-gain)<1e-9) end
  assert(math.abs(v.to_gain(10)-10^(12/20))<1e-9)
end)

test('draw frame supports retina, nonretina, short viewport and read-only list scrolling', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  for i=2,30 do h.fx[i]={name='FX '..i,guid='{FX'..i..'}',enabled=true} end
  local theme=assert(dofile('inspector/theme.lua').resolve(REAPERTIPS))
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme)
  for _,size in ipairs({{170,700,2},{128,430,1},{240,900,1.5}}) do
    g.ext_retina=size[3];g.w=size[1]*size[3];g.h=size[2]*size[3];v:frame()
    eq(v.width,size[1]);eq(v.height,size[2]);assert(v.hits.D_VOL);assert(v.hits.D_PAN)
  end
  g.mouse_x=10*v.scale;g.mouse_y=50*v.scale;g.mouse_wheel=-120;v:frame();eq(v.fx_offset,1);eq(g.mouse_wheel,0)
  h.GetOS=function() return 'Win64' end;g.ext_retina=2;g.w=170;g.h=700;v:frame();eq(v.scale,1);eq(v.width,170)
  eq(#h.writes,0)
end)

test('setter exceptions close undo blocks and held mouse at startup does not click', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local m=dofile('inspector/model.lua').new(h);h.SetMediaTrackInfo_Value=function() error('synthetic failure') end
  assert(not m:set(m:snapshot(),'D_VOL',.5));eq(h.open,0)
  g.mouse_cap=1;g.mouse_x=260;g.mouse_y=830
  local theme=assert(dofile('inspector/theme.lua').resolve(REAPERTIPS))
  local v=strip_view().new(h,g,m,theme);v:frame();eq(#h.writes,0);assert(not v.drag)
end)

test('modified send sprites use integral rows and clamp last state within guide crop', function()
  local fake=dofile('tests/synthetic.lua');local g=fake.gfx()
  g.getpixel=function() return g.x==0 and 1 or .2,0,g.x==0 and 1 or .2 end
  local Theme=dofile('inspector/theme.lua');local b=dofile('inspector/bitmaps.lua').new(g,assert(Theme.resolve(REAPERTIPS)),2)
  for state=0,2 do b:draw('mcp_sendlist_norm',state,0,0,160,17,2) end
  eq(g.blits[1][5],1);eq(g.blits[1][7],32)
  eq(g.blits[2][5],33);eq(g.blits[2][7],32)
  eq(g.blits[3][5],65);eq(g.blits[3][7],30)
end)

test('production UI handlers with synthetic clicks cover all controls and fader endpoints', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local Model=dofile('inspector/model.lua');local Theme=dofile('inspector/theme.lua')
  local v=strip_view().new(h,g,Model.new(h),assert(Theme.resolve(REAPERTIPS)));v:frame()
  local function point(id,cap)
    local hit=assert(v.hits[id]);g.mouse_x=(hit.x+hit.w/2)*v.scale;g.mouse_y=(hit.y+hit.h/2)*v.scale;g.mouse_cap=cap;v:frame()
  end
  for _,id in ipairs({'I_RECARM','I_RECMON','B_MUTE','I_SOLO','B_PHASE'}) do
    point(id,1);eq(h.a.values[id],1);point(id,0)
  end
  point('D_VOL',1);local hit=v.hits.D_VOL
  -- Keep the original captured thumb offset when hitting absolute endpoints.
  local offset=v.drag.offset
  g.mouse_y=(hit.top+offset)*v.scale;v:frame();assert(math.abs(h.a.values.D_VOL-10^(12/20))<1e-8)
  g.mouse_y=(hit.bottom+offset)*v.scale;v:frame();eq(h.a.values.D_VOL,0)
  g.mouse_cap=0;v:frame();point('D_PAN',1);g.mouse_x=g.mouse_x+30;v:frame();assert(h.a.values.D_PAN>0)
  g.mouse_cap=0;v:frame();eq(h.b.values.D_VOL,1);eq(h.b.values.D_PAN,0)
end)

test('native track repaint is requested only after successful explicit changes', function()
  local fake=dofile('tests/synthetic.lua');local h=fake.host()
  local m=dofile('inspector/model.lua').new(h);local t=m:snapshot();eq(h.refresh,nil)
  assert(m:toggle(t,'B_MUTE'));eq(h.refresh,1);eq(h.arrange,1)
  assert(m:set(t,'B_MUTE',1));eq(h.refresh,1) -- unchanged values are no-ops
end)

test('Apple Silicon macOS uses Retina framebuffer and native-sized controls', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  g.ext_retina=2;g.w=414;g.h=1810
  local Theme=dofile('inspector/theme.lua')
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),assert(Theme.resolve(REAPERTIPS)))
  v:frame();eq(v.scale,2);eq(v.width,207);eq(v.height,905)
  eq(v.hits.B_MUTE.w*v.scale,42)
  eq(#h.writes,0)
end)

test('tall docks give surplus height to lists, not an elongated fader', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),assert(Theme.resolve(REAPERTIPS)))
  local previous_rows=0
  for _,height in ipairs({700,905,1200}) do
    g.ext_retina=2;g.w=414;g.h=height*2;v:frame()
    local travel=v.hits.D_VOL.bottom-v.hits.D_VOL.top
    assert(travel>=120 and travel<=190,'fader travel stretched: '..travel)
    local lower=v.layout.L;eq(height-v.layout.T,lower)
    assert(lower>=300 and lower<=380,'lower strip not bounded: '..lower)
    assert(v.fx_box.rows>previous_rows,'extra dock height must grow FX rack')
    previous_rows=v.fx_box.rows
    assert(v.hits.B_PHASE,'phase control retained')
  end
  eq(#h.writes,0)
end)

test('ReaTools (Classic, Dark, DarkBlack): the script\'s 80 pt strip on a printed background hung from the bottom, racks kept at three rows by cutting rows from it, the master as the output strip', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/reatools',mkdir=function(p) os.execute('mkdir -p \"'..p..'\"') end}
  for _,ed in ipairs({'Classic','Dark','DarkBlack'}) do -- the editions' scripts share the geometry; only colours and art differ
    local t=assert(Theme.resolve(home..'ReaTools '..ed..' V2.49.2.ReaperThemeZip',env),ed);eq(t.layout,'reatools');eq(t.row_height,18)
    eq(assert(Theme.resolve(home..'ReaTools '..ed..' V2.49.2.ReaperTheme',env),ed).layout,'reatools')
  end
  local theme=assert(Theme.resolve(home..'ReaTools Dark V2.49.2.ReaperThemeZip',env))
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;g.blits={};g.calls={};v:frame() end
  local function box(hit,x,y,w,hh) assert(hit,'missing box');assert(math.abs(hit.x-x)<.01,hit.id..' x '..hit.x);assert(math.abs(hit.y-y)<.01,hit.id..' y '..hit.y);assert(math.abs(hit.w-w)<.01,hit.id..' w '..hit.w);assert(math.abs(hit.h-hh)<.01,hit.id..' h '..hit.h) end
  -- The native screenshot's strip: 80 pt wide, 785 pt tall (the script's 957 pt design less 172 pt; every box measured against it and the script).
  at(80,785);eq(#v.bitmaps.missing,0);local k=v.hits
  eq(v.send_box.rows,1);eq(v.send_bar,nil) -- one send fills the one-row rack, but no scrollbar sliver at the row's end (measured: 8 x 16 px of 153 grey over the face at 2 px/pt)
  box(k.fx1,3,20,73,18);box(k.send1,3,132,73,18);box(k.output,3,152,44,18);box(k.freeze,47,152,29,18);box(k.I_RECINPUT,5,192,69,18);box(k.I_RECMODE,5.75,210,55.25,17);box(k.INFX,61,210,12,17)
  box(k.I_AUTOMODE,5,245,69,17);box(k.FX,6,279,48,19);box(k.I_FXEN,54,276,21,28);box(k.D_PAN,23,304,34,36);box(k.I_RECMON,9,370,28,20);box(k.I_RECARM,41,370,28,20)
  box(k.I_SOLO,9,395,28,20);box(k.B_MUTE,41,395,28,20);box(k.D_VOL,12,422,28,235);box(k.meter,57,420.5,12.5,232);box(k.B_PHASE,22,670,31,26);box(k.name,4,697,73,15);box(k.IO,8,734,60,26)
  -- Stereo pan (a width knob) and dual pan (two bars of knobs): neither overlaps the other.
  h.a.values.I_PANMODE=5;at(80,785);k=v.hits;box(k.D_PAN,5,304,34,36);box(k.D_WIDTH,40,304,34,36)
  h.a.values.I_PANMODE=6;at(80,785);k=v.hits;box(k.D_DUALPANL,5,304,34,36);box(k.D_DUALPANR,40,304,34,36);eq(k.D_PAN,nil)
  -- Pan modes, widths and heights: nothing overlaps or leaves the strip; rack rows, pan, name, mute, solo and the fader stay at every height.
  for _,hgt in ipairs({340,409,454,600,785,957}) do
    for _,w in ipairs({86,96,120}) do
      for _,mode in ipairs({3,5,6}) do
        h.a.values.I_PANMODE=mode;at(w,hgt);k=v.hits
        local ids={'fx1','output','B_MUTE','I_SOLO','name','D_VOL'}
        for _,id in ipairs(mode==6 and {'D_DUALPANL','D_DUALPANR'} or mode==5 and {'D_PAN','D_WIDTH'} or {'D_PAN'}) do ids[#ids+1]=id end
        for _,id in ipairs({'meter','I_RECINPUT','INFX','IO','I_AUTOMODE','FX','I_FXEN','I_RECARM','I_RECMON','I_RECMODE','B_PHASE'}) do if k[id] then ids[#ids+1]=id end end
        local order={}
        for _,id in ipairs(ids) do assert(k[id],id..' missing at '..w..'x'..hgt);order[#order+1]=k[id] end
        assert(k.fx1.action and k.output.action)
        assert(v.fx_box.rows+v.send_box.rows+1>=3,'racks keep 3 rows at '..hgt)
        for i,a in ipairs(order) do
          assert(a.x>=0 and a.x+a.w<=w+.01 and a.y>=0 and a.y+a.h<=hgt+.01,a.id..' leaves the strip at '..w..'x'..hgt)
          for j=i+1,#order do local b=order[j]
            assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,a.id..' overlaps '..b.id..' at '..w..'x'..hgt)
          end
        end
        assert(k.D_VOL.h>=90,'fader too short at '..hgt)
        assert(math.abs((k.B_MUTE.x+14)-(w-80)/2-55)<.01,'the 80 pt arrangement is centred at '..w) -- mute's left edge is 41 pt in
      end
    end
  end
  -- A short strip gives blocks up in the theme\'s own order (the fader first); the racks, pan, name, solo and mute stay, and a rack row acts.
  h.a.values.I_PANMODE=3;at(86,340);k=v.hits
  assert(k.I_RECARM==nil and k.I_RECINPUT==nil and k.I_AUTOMODE==nil and k.FX==nil and k.B_MUTE and k.D_PAN and k.fx1.action)
  local short=k.D_VOL.h;local b0=#h.writes;k.fx1.action(8);assert(#h.writes>b0,'a rack row acts on a short strip')
  at(86,600);assert(v.hits.D_VOL.h>short);assert(v.hits.I_RECINPUT and v.hits.FX and v.hits.I_AUTOMODE and v.hits.D_VOL.h<235) -- 600 pt keeps every block and gives up fader only
  at(86,785);assert(v.hits.I_RECARM and v.hits.I_RECMODE and v.hits.I_AUTOMODE and v.hits.FX and v.hits.D_VOL.h==235)
  -- Master as the output strip: no input, arm, monitor, record mode, polarity or pan; a MONO switch, solo and mute, the same rows otherwise.
  v.options.output_strip=true;h.a.values.I_PANMODE=3;at(172,785);k=v.hits
  box(k['out:MONO'],95,209,68,17);box(k['out:I_AUTOMODE'],94,243.5,69,17);box(k['out:I_SOLO'],98,394,28,20);box(k['out:B_MUTE'],130,394,28,20);box(k['out:D_VOL'],91,421,28,235);box(k['out:IO'],98,732,60,27)
  for _,id in ipairs({'I_RECARM','I_RECMODE','I_RECMON','I_RECINPUT','INFX','B_PHASE','D_PAN','name'}) do eq(k['out:'..id],nil) end
  for _,hgt in ipairs({340,409,454,600,785}) do
    for _,w in ipairs({86,96,120}) do -- the master\'s rows stay inside its strip and clear of each other at every width and height
      at(w*2,hgt);k=v.hits;local ids={'out:MONO','out:I_SOLO','out:D_VOL','out:B_MUTE','out:fx1','out:output'}
      for i,id in ipairs(ids) do local a=k[id];if a then assert(a.x>=w-.01 and a.x+a.w<=w*2+.01 and a.y>=0 and a.y+a.h<=hgt+.01,id..' leaves its strip at '..w..'x'..hgt)
        for j=i+1,#ids do local b=k[ids[j]];if b then assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,id..' overlaps '..ids[j]..' at '..w..'x'..hgt) end end end end
      assert(k['out:fx1'] and k['out:fx1'].action and k['out:B_MUTE'] and k['out:I_SOLO'] and k['out:D_VOL'],'master keeps its rack, mute, solo and fader at '..hgt)
    end
  end
  -- Click through to the model.
  v.options.output_strip=false;at(80,785)
  local before=#h.writes
  local hit=v.hits.I_SOLO;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(#h.writes,before+1);eq(h.writes[#h.writes][2],'I_SOLO')
  -- Recognised by its script: one changed rectangle falls back to the generic strip.
  local changed,n=theme.rtconfig:gsub('set mcp%.solo(%s+)%* scale %[9 567 28 20','set mcp.solo%1* scale [9 568 28 20')
  assert(n==1);os.execute('mkdir -p \"'..env.cache..'/changed\"')
  local f2=assert(io.open(env.cache..'/changed/rtconfig.txt','w'));f2:write(changed);f2:close()
  eq(assert(Theme.resolve(env.cache..'/changed',env)).layout,'generic')
end)
test('ReaTools translucent artwork uses script brightness and stays inside the centred card', function()
  local fake=dofile('tests/synthetic.lua');local Theme=dofile('inspector/theme.lua')
  for _,ed in ipairs({'Classic','Dark','DarkBlack'}) do
    local h,g=fake.host(),fake.gfx();h.GetOS=function() return 'macOS-arm64' end
    local theme=assert(Theme.resolve(THEME_HOME..'ReaTools '..ed..' V2.49.2.ReaperThemeZip',{cache=h.cache..'/rt-backing-'..ed,mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}))
    local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=true})
    g.w=384;g.h=1570;v:frame()
    local rects={};local rect=v.rect
    v.rect=function(self,x,y,w,hh,color) rects[#rects+1]={x=x,y=y,w=w,h=hh,color=color};return rect(self,x,y,w,hh,color) end
    for _,s in ipairs({v.snapshot,v.out_snapshot}) do
      rects={};g.blits={}
      local rg=v:rtrows(s,785,96)
      v:rtback(s,785,96,rg,{selected=not s.master,colors=theme.colors})
      eq(rects[1].color[1],theme.colors.col_mixerbg[1],ed..' margins use mixer background')
      local brightness=theme.param(s.master and 'MasterBG' or 'tcpBgColR',58)
      eq(rects[2].color[1],brightness,ed..' script brightness, without guessed dimming')
      for _,b in ipairs(g.blits) do
        assert(b[8]>=rg.bx*2 and b[8]+b[10]<=(rg.bx+80)*2,ed..' artwork must not grow side rails in wider panels')
      end
    end
  end
end)
test('ReaTools nameplates retain normal/selected art, custom track colours and the master face', function()
  local fake=dofile('tests/synthetic.lua');local Theme=dofile('inspector/theme.lua')
  for _,ed in ipairs({'Classic','Dark','DarkBlack'}) do
    local h,g=fake.host(),fake.gfx();h.GetOS=function() return 'macOS-arm64' end
    local theme=assert(Theme.resolve(THEME_HOME..'ReaTools '..ed..' V2.49.2.ReaperThemeZip',{cache=h.cache..'/rt-name-'..ed,mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}))
    local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=true})
    g.w=344;g.h=1570;v:frame()
    local rect,text,draw=v.rect,v.text,v.bitmaps.draw
    local fills,inks,images={},{},{}
    v.rect=function(self,x,y,w,hh,color) if y==697 and w==73 and hh==15 then fills[#fills+1]=color end;return rect(self,x,y,w,hh,color) end
    v.text=function(self,label,x,y,w,hh,color,...) if label=='Synth' or label=='MASTER' then inks[label]=color end;return text(self,label,x,y,w,hh,color,...) end
    v.bitmaps.draw=function(self,name,...) images[name]=true;return draw(self,name,...) end
    local custom={40,90,210}
    for _,sel in ipairs({true,false}) do
      for _,colored in ipairs({true,false}) do
        fills={};inks={};images={}
        local s=v.snapshot;local rg=v:rtrows(s,785,80)
        v:lowerrt(s,80,785,{g=rg,selected=sel,custom=colored,base=custom,colors=theme.colors})
        local want=colored and custom or nil -- plain tracks keep the normal/selected field printed in the card art
        eq(#fills,want and 1 or 0)
        if want then for i=1,3 do eq(fills[1][i],want[i]) end end
        local ink=sel and theme.colors.col_tcp_textsel or theme.colors.col_tcp_text
        for i=1,3 do eq(inks.Synth[i],ink[i]) end
      end
    end
    for _,sel in ipairs({true,false}) do
      images={};inks={}
      v:lowerrt(v.out_snapshot,80,785,{g=v:rtrows(v.out_snapshot,785,80),selected=sel,colors=theme.colors})
      local art=sel and 'mcp_main_namebg_sel' or 'mcp_main_namebg'
      assert(images[art] and v.bitmaps:get(art,true),'master must use its own normal/selected name face')
      local ink=theme.colors[sel and 'col_tcp_textsel' or 'col_tcp_text']
      for i=1,3 do eq(inks.MASTER[i],ink[i]) end
    end
  end
end)
test('ReaTools master selection stays independent and both narrow strips retain real button hits below item properties', function()
  local fake=dofile('tests/synthetic.lua');local Theme=dofile('inspector/theme.lua')
  for _,ed in ipairs({'Classic','Dark','DarkBlack'}) do
    local h,g=fake.host(),fake.gfx();h.GetOS=function() return 'macOS-arm64' end
    local selected,master_selected=true,false
    h.IsTrackSelected=function(t) return t==h.master and master_selected or t==h.a and selected end
    local theme=assert(Theme.resolve(THEME_HOME..'ReaTools '..ed..' V2.49.2.ReaperThemeZip',{cache=h.cache..'/rt-states-'..ed,mkdir=h.RecursiveCreateDirectory}))
    local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=true,show_item_props=false})
    local function at(w,height) g.ext_retina=2;g.w=w*2;g.h=height*2;g.blits={};v:frame() end
    local function drawn(name)
      local a=assert(v.bitmaps:get(name,true),name)
      for _,b in ipairs(g.blits) do if b[1]==a.slot then return true end end
      return false
    end
    for _,sel in ipairs({true,false}) do
      for _,msel in ipairs({true,false}) do
        selected,master_selected=sel,msel
        for _,height in ipairs({340,600,785}) do
          for _,w in ipairs({160,172,192,240}) do
            at(w,height)
            assert(drawn(sel and 'mcp_idxbg_sel' or 'mcp_idxbg'),'track follows actual selection')
            assert(drawn(msel and 'mcp_main_namebg_sel' or 'mcp_main_namebg'),'master follows its own selection, not its owner')
            for _,id in ipairs({'B_MUTE','I_SOLO','D_VOL','fx1','out:B_MUTE','out:I_SOLO','out:D_VOL','out:fx1'}) do
              local a=assert(v.hits[id],id)
              assert(a.x>=0 and a.x+a.w<=w and a.y>=0 and a.y+a.h<=height,id..' stays inside resized strips')
            end
          end
        end
      end
    end
    -- A real pointer inside each button must write only to its own model target, also with the panel's vertical origin.
    h.CountSelectedMediaItems=function() return 0 end
    for _,panel in ipairs({false,true}) do
      v.options.show_item_props=panel;v.options.hide_item_props_empty=false
      at(160,520)
      assert((v.top_h>0)==panel,'item panel origin exercised')
      for _,case in ipairs({{'B_MUTE',h.a},{'out:B_MUTE',h.master}}) do
        local hit=assert(v.hits[case[1]]);assert(hit.y>=v.top_h)
        local before=#h.writes;local old=case[2].values.B_MUTE
        g.mouse_x=(hit.x+hit.w/2)*2;g.mouse_y=(hit.y+hit.h/2)*2
        g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
        eq(#h.writes,before+1);eq(h.writes[#h.writes][1],case[2]);eq(h.writes[#h.writes][2],'B_MUTE')
        eq(case[2].values.B_MUTE,old==0 and 1 or 0)
      end
    end
  end
end)
test('ReaTools fits two native cards at 160 pt and send clicks use that same threshold', function()
  local fake=dofile('tests/synthetic.lua');local Theme=dofile('inspector/theme.lua')
  for _,ed in ipairs({'Classic','Dark','DarkBlack'}) do
    local h,g=fake.host(),fake.gfx();h.GetOS=function() return 'macOS-arm64' end
    local theme=assert(Theme.resolve(THEME_HOME..'ReaTools '..ed..' V2.49.2.ReaperThemeZip',
      {cache=h.cache..'/rt-pair-'..ed,mkdir=h.RecursiveCreateDirectory}))
    local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{show_item_props=false})
    local function at(width,scale) g.ext_retina=scale;g.w=width*scale;g.h=700*scale;v:frame() end
    for _,scale in ipairs({1,2}) do
      at(159,scale);eq(v.out_snapshot,nil)
      at(160,scale);eq(assert(v.out_snapshot).track,h.master)
      for _,id in ipairs({'B_MUTE','D_VOL','out:B_MUTE','out:D_VOL','out:meter'}) do
        local hit=assert(v.hits[id],id);local left=id:sub(1,4)=='out:' and 80 or 0
        assert(hit.x>=left and hit.x+hit.w<=left+80,id)
      end
      v.hits.send1.action(0);v:frame();eq(v.out_snapshot.track,h.b)
      v.options.output_strip=false;at(160,scale);eq(v.out_snapshot,nil)
      v.options.output_strip=true;v.choice[h.a.guid]=nil
    end
    h.CountSelectedMediaItems=function() return 0 end
    v.options.show_item_props=true;v.options.hide_item_props_empty=false
    at(159,2);eq(v.top_h,0);eq(v.out_snapshot,nil)
    at(160,2);assert(v.top_h>0);assert(v.out_snapshot)
  end
end)

test('ReaTools card sampling keeps pan rows unscaled and compresses only the guide stretch band', function()
  local fake=dofile('tests/synthetic.lua');local Theme=dofile('inspector/theme.lua')
  for _,ed in ipairs({'Classic','Dark','DarkBlack'}) do
    local h,g=fake.host(),fake.gfx();h.GetOS=function() return 'macOS-arm64' end
    local theme=assert(Theme.resolve(THEME_HOME..'ReaTools '..ed..' V2.49.2.ReaperThemeZip',{cache=h.cache..'/rt-guides-'..ed,mkdir=h.RecursiveCreateDirectory}))
    local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{show_item_props=false,output_strip=false})
    g.w=160;g.h=1570;v:frame()
    -- Observed guide geometry, not theme pixels: 162 x 1216 content, fixed margins 79/665/77/433.
    local a=assert(v.bitmaps:get('mcp_idxbg_sel',true))
    a.x,a.y,a.w,a.h=1,1,162,1216;a.margin={79,665,77,433}
    g.blits={}
    v:rtback(v.snapshot,785,80,v:rtrows(v.snapshot,785,80),{selected=true,colors=theme.colors})
    local bands={}
    for _,b in ipairs(g.blits) do if b[1]==a.slot and b[8]==0 then bands[#bands+1]=b end end
    eq(#bands,3)
    for i,want in ipairs({{1,665,354,665},{666,118,1019,116},{784,433,1135,433}}) do
      local b=bands[i];eq(b[5],want[1]);eq(b[7],want[2]);eq(b[9],want[3]);eq(b[11],want[4])
    end
    local columns={}
    for _,b in ipairs(g.blits) do if b[1]==a.slot and b[9]==354 then columns[#columns+1]=b end end
    eq(#columns,3)
    for i,want in ipairs({{1,79,0,79},{80,6,79,4},{86,77,83,77}}) do
      local b=columns[i];eq(b[4],want[1]);eq(b[6],want[2]);eq(b[8],want[3]);eq(b[10],want[4])
    end
  end
end)
test('paRt pairs at 98 pt with native-width controls and keeps properties fields at a usable width', function()
  local fake=dofile('tests/synthetic.lua');local Theme=dofile('inspector/theme.lua')
  for _,ed in ipairs({'Dark','Dimmed','Light'}) do
    local h,g=fake.host(),fake.gfx();h.GetOS=function() return 'macOS-arm64' end
    h.CountSelectedMediaItems=function() return 0 end
    local theme=assert(Theme.resolve(THEME_HOME..'paRt - '..ed..'.ReaperThemeZip',
      {cache=h.cache..'/part-native-pair-'..ed,mkdir=h.RecursiveCreateDirectory}))
    local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{hide_item_props_empty=false})
    local function at(width,height,scale)
      g.ext_retina=scale;g.w=width*scale;g.h=height*scale;v:frame()
    end
    for _,scale in ipairs({1,2}) do
      at(97,700,scale);eq(v.out_snapshot,nil)
      for _,height in ipairs({340,520,791}) do
        for _,mode in ipairs({3,5,6}) do
          h.a.values.I_PANMODE=mode;at(98,height,scale)
          eq(assert(v.out_snapshot).track,h.master);eq(v.top_h,0)
          for _,id in ipairs({'B_MUTE','I_SOLO','FX','D_VOL','meter','name','fx1','out:B_MUTE','out:FX','out:D_VOL','out:meter','out:fx1'}) do
            local hit=assert(v.hits[id],id);local left=id:sub(1,4)=='out:' and 49 or 0
            assert(hit.x>=left and hit.x+hit.w<=left+49 and hit.y>=0 and hit.y+hit.h<=height,id)
          end
        end
      end
      at(98,700,scale);v.hits.send1.action(0);v:frame();eq(v.out_snapshot.track,h.b)
      v.choice[h.a.guid]=nil;v:frame()
      for _,case in ipairs({{'B_MUTE',h.a},{'out:B_MUTE',h.master}}) do
        local hit=assert(v.hits[case[1]]);local before=#h.writes
        g.mouse_x=(hit.x+hit.w/2)*scale;g.mouse_y=(hit.y+hit.h/2)*scale
        g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
        eq(#h.writes,before+1);eq(h.writes[#h.writes][1],case[2])
      end
      v.options.output_strip=false;at(98,700,scale);eq(v.out_snapshot,nil)
      v.options.output_strip=true
      at(159,700,scale);eq(v.top_h,0)
      at(160,700,scale);assert(v.top_h>0 and v.out_snapshot)
    end
  end
end)

test('paRt native-width routing labels fit beside an icon-only Freeze without changing either action', function()
  local fake=dofile('tests/synthetic.lua');local Theme=dofile('inspector/theme.lua')
  for _,ed in ipairs({'Dark','Dimmed','Light'}) do
    local h,g=fake.host(),fake.gfx();h.GetOS=function() return 'macOS-arm64' end
    local theme=assert(Theme.resolve(THEME_HOME..'paRt - '..ed..'.ReaperThemeZip',
      {cache=h.cache..'/part-compact-'..ed,mkdir=h.RecursiveCreateDirectory}))
    local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{})
    local flakes,drawn={},{};local snowflake=v.snowflake
    v.snowflake=function(self,X2,Y2,r,c) flakes[#flakes+1]={X2,Y2,r};return snowflake(self,X2,Y2,r,c) end
    g.drawstr=function(text,flags,right) drawn[#drawn+1]={text=text,x=g.x,y=g.y,right=right,dest=g.dest} end
    for _,scale in ipairs({1,2}) do
      -- A scale-aware stand-in for the theme's Tahoma list font; real metrics are also checked in the Pillow previews.
      g.measurestr=function(text) return #text*6*scale,12*scale end
      local function at(width,height)
        flakes,drawn={},{};g.ext_retina=scale;g.w=width*scale;g.h=height*scale;v:frame()
      end
      local function press(id,cap)
        local hit=assert(v.hits[id],id);g.mouse_x=(hit.x+hit.w/2)*scale;g.mouse_y=(hit.y+hit.h/2)*scale
        g.mouse_cap=cap;v:frame();g.mouse_cap=0;v:frame();g.mouse_x,g.mouse_y=0,0
      end
      for _,parent in ipairs({false,true}) do
        h.a.parent=parent and h.b or nil
        for _,frozen in ipairs({0,2}) do
          h.a.values.I_FREEZECOUNT=frozen
          for _,width in ipairs({49,98}) do
            for _,height in ipairs({340,791}) do
              at(width,height)
              local out,fz=assert(v.hits.output),assert(v.hits.freeze)
              assert(out.x+out.w<=fz.x and fz.x+fz.w<=49,'routing and Freeze hits stay apart inside the native strip')
              eq(#flakes,1);eq(v.hits['out:freeze'],nil)
              local label
              for _,d in ipairs(drawn) do if d.dest==-1 and d.y>=out.y*scale and d.y<(out.y+out.h)*scale then
                if d.text==(parent and 'Prnt' or 'Mstr') then label=d end
                assert(d.text~='Freeze' and d.text~='Frz' and not d.text:find('Frozen',1,true),'tiny Freeze has no text')
              end end
              assert(label,'compact routing label is drawn')
              assert(g.measurestr(label.text)<=label.right-label.x,'compact routing label is not clipped')
              local fl=flakes[1]
              assert(fl[1]/2-fl[3]*scale>=fz.x*scale-.5 and fl[1]/2+fl[3]*scale<=(fz.x+fz.w)*scale+.5,'snowflake stays in its own hit')
              h.commands={};press('freeze',1);eq(#h.commands,1);eq(h.commands[1],frozen==0 and 41223 or 41644)
              g.menu=0;press('output',2);assert(g.menus[#g.menus]:find(parent and 'Parent send' or 'Master send',1,true),'menu keeps the full name')
              local before=#h.writes;local main=h.a.values.B_MAINSEND
              g.menu=1;press('output',2);eq(#h.writes,before+1);eq(h.writes[#h.writes][1],h.a);eq(h.writes[#h.writes][2],'B_MAINSEND');eq(h.a.values.B_MAINSEND,main==0 and 1 or 0)
              if width==98 then
                v.hits.send1.action(0);v:frame();eq(v.out_snapshot.track,h.b)
                v.hits.output.action(0);v:frame();eq(v.out_snapshot.track,parent and h.b or h.master)
                eq(v.hits['out:freeze'],nil)
              end
            end
          end
        end
      end
    end
  end
end)

test('paRt (Dark, Dimmed, Light): the script\'s 49 pt strip centred in wider ones, rows dropping from the bottom on short strips, the meter and fader taking what is left, the master as the output strip', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/part',mkdir=function(p) os.execute('mkdir -p \"'..p..'\"') end}
  for _,ed in ipairs({'Dark','Dimmed','Light'}) do -- one script, three sets of colours and art
    local t=assert(Theme.resolve(home..'paRt - '..ed..'.ReaperThemeZip',env),ed);eq(t.layout,'part');eq(t.row_height,17)
    assert(t.pt.track_bg and t.pt.select_bar and t.pt.zero,ed..' reads its own colours')
  end
  eq(assert(Theme.resolve(home..'paRt - Dark.ReaperTheme',env)).layout,'part')
  local theme=assert(Theme.resolve(home..'paRt - Dark.ReaperThemeZip',env))
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;g.blits={};g.calls={};v:frame() end
  local function box(hit,x,y,w,hh) assert(hit,'missing box');assert(math.abs(hit.x-x)<.01,hit.id..' x '..hit.x);assert(math.abs(hit.y-y)<.01,hit.id..' y '..hit.y);assert(math.abs(hit.w-w)<.01,hit.id..' w '..hit.w);assert(math.abs(hit.h-hh)<.01,hit.id..' h '..hit.h) end
  -- The native screenshot's strip: 49 pt wide (48 and a 1 pt gap), 791 pt tall; every row measured against it (pixel columns and rows at 2 px per pt).
  at(49,791);eq(#v.bitmaps.missing,0);local k=v.hits
  box(k.fx1,5,4,40,17);box(k.I_RECINPUT,6,146.78,36,14);box(k.I_RECMODE,4,163.78,18,14);box(k.INFX,4,186.78,18,14);box(k.FX,4,203.78,21,14);box(k.I_FXEN,25,203.78,18,14)
  box(k.IO,4,226.78,18,14);box(k.B_PHASE,25,226.78,18,14);box(k.B_MUTE,4,243.78,18,14);box(k.I_SOLO,25,243.78,18,14);box(k.I_RECARM,4,266.78,18,14);box(k.I_RECMON,25,266.78,18,14)
  box(k.I_AUTOMODE,4,283.78,39,14);box(k.D_PAN,5,300.78,38,10);box(k.meter,5,327.78,16,413.22);box(k.D_VOL,28,326.78,12,415.22);box(k.name,0,773,48,18)
  -- Stereo pan (a width bar under the pan bar) and dual pan (two pan bars): neither overlaps the other.
  h.a.values.I_PANMODE=5;at(49,791);k=v.hits;box(k.D_PAN,5,300.78,38,10);box(k.D_WIDTH,5,313.78,38,10)
  h.a.values.I_PANMODE=6;at(49,791);k=v.hits;box(k.D_DUALPANL,5,300.78,38,10);box(k.D_DUALPANR,5,313.78,38,10);eq(k.D_PAN,nil)
  -- Heights, widths and pan modes: nothing overlaps or leaves the strip; the rack rows, pan, name, mute, solo and the fader stay at every height.
  for _,hgt in ipairs({340,409,454,600,791}) do
    for _,w in ipairs({86,96,120}) do
      for _,mode in ipairs({3,5,6}) do
        h.a.values.I_PANMODE=mode;at(w,hgt);k=v.hits
        local ids={'fx1','output','B_MUTE','I_SOLO','name','D_VOL','meter'}
        for _,id in ipairs(mode==6 and {'D_DUALPANL','D_DUALPANR'} or mode==5 and {'D_PAN','D_WIDTH'} or {'D_PAN'}) do ids[#ids+1]=id end
        for _,id in ipairs({'I_RECINPUT','INFX','IO','FX','I_FXEN','I_RECARM','I_RECMON','I_RECMODE','B_PHASE','I_AUTOMODE'}) do if k[id] then ids[#ids+1]=id end end
        local order={}
        for _,id in ipairs(ids) do assert(k[id],id..' missing at '..w..'x'..hgt);order[#order+1]=k[id] end
        assert(k.fx1.action and k.output.action)
        assert(v.fx_box.rows+v.send_box.rows+1>=3,'racks keep 3 rows at '..hgt)
        for i,a in ipairs(order) do
          assert(a.x>=0 and a.x+a.w<=w+.01 and a.y>=0 and a.y+a.h<=hgt+.01,a.id..' leaves the strip at '..w..'x'..hgt)
          for j=i+1,#order do local b=order[j]
            assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,a.id..' overlaps '..b.id..' at '..w..'x'..hgt..' mode '..mode)
          end
        end
        assert(k.D_VOL.h>=60,'fader too short at '..hgt)
        eq(k.B_MUTE.x,math.floor((w-1-39)/2)) -- the 39 pt rows are centred in the strip, 4 pt in on the native one
      end
    end
  end
  -- A short strip drops rows from the bottom up (automation first); the rack, mute, solo, pan, name and fader stay, and a rack row acts.
  h.a.values.I_PANMODE=3;at(86,340);k=v.hits
  assert(k.I_AUTOMODE==nil and k.I_RECARM==nil and k.B_MUTE and k.I_SOLO and k.D_PAN and k.name and k.D_VOL and k.fx1.action)
  local short=k.D_VOL.h;local b0=#h.writes;k.fx1.action(8);assert(#h.writes>b0,'a rack row acts on a short strip')
  local kept=0;for _,hgt in ipairs({340,409,454,600,791}) do at(86,hgt);local n=0;for _,id in ipairs({'I_RECINPUT','I_RECMODE','INFX','FX','IO','B_MUTE','I_RECARM','I_AUTOMODE'}) do if v.hits[id] then n=n+1 end end;assert(n>=kept,'rows only come back as the strip grows');kept=n end
  at(86,791);assert(v.hits.I_RECARM and v.hits.I_RECMODE and v.hits.I_AUTOMODE and v.hits.INFX and v.hits.IO and v.hits.D_VOL.h>short)
  -- The master as the output strip: no input, arm, monitor, record mode, input FX, automation or name; FX, routing, a stereo/mono switch, mute and solo, the meter, the fader and two pan bars.
  v.options.output_strip=true;h.a.values.I_PANMODE=3;at(172,791);k=v.hits
  box(k['out:FX'],109,86.1,21,14);box(k['out:I_FXEN'],130,86.1,18,14);box(k['out:IO'],109,103.1,18,14);box(k['out:MONO'],130,103.1,18,14);box(k['out:B_MUTE'],109,120.1,18,14);box(k['out:I_SOLO'],130,120.1,18,14)
  for _,id in ipairs({'I_RECARM','I_RECMODE','I_RECMON','I_RECINPUT','INFX','B_PHASE','I_AUTOMODE','name'}) do eq(k['out:'..id],nil) end
  for _,hgt in ipairs({340,409,454,600,791}) do
    for _,w in ipairs({86,96,120}) do -- the master\'s rows stay inside its strip and clear of each other at every width and height
      at(w*2,hgt);k=v.hits;local ids={'out:MONO','out:I_SOLO','out:D_VOL','out:D_PAN','out:B_MUTE','out:FX','out:I_FXEN','out:IO','out:fx1','out:meter'}
      for i,id in ipairs(ids) do local a=k[id];assert(a,id..' missing at '..w..'x'..hgt);assert(a.x>=w-.01 and a.x+a.w<=w*2+.01 and a.y>=0 and a.y+a.h<=hgt+.01,id..' leaves its strip at '..w..'x'..hgt)
        for j=i+1,#ids do local b=k[ids[j]];assert(b);assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,id..' overlaps '..ids[j]..' at '..w..'x'..hgt) end end
      assert(k['out:fx1'].action and k['out:D_VOL'].h>=60,'master keeps its rack and a fader at '..hgt)
    end
  end
  -- Click through to the model.
  v.options.output_strip=false;at(49,791)
  local before=#h.writes
  local hit=v.hits.I_SOLO;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(#h.writes,before+1);eq(h.writes[#h.writes][2],'I_SOLO')
  -- Recognised by its script: one changed statement falls back to the generic strip.
  local changed,n=theme.rtconfig:gsub('(set VAL_mcp_h%s+)400','%1401')
  assert(n==1);os.execute('mkdir -p \"'..env.cache..'/changed\"')
  local f2=assert(io.open(env.cache..'/changed/rtconfig.txt','w'));f2:write(changed);f2:close()
  eq(assert(Theme.resolve(env.cache..'/changed',env)).layout,'generic')
end)
test('Realogix: the script\'s 72 pt strip, racks kept at three rows by lowering the blocks above the fader, the master as the output strip', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/realogix',mkdir=function(p) os.execute('mkdir -p \"'..p..'\"') end}
  local t=assert(Theme.resolve(home..'Realogix.ReaperThemeZip',env));eq(t.layout,'realogix');eq(t.row_height,17)
  eq(assert(Theme.resolve(home..'Realogix.ReaperTheme',env)).layout,'realogix')
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),t,{output_strip=false})
  local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;g.blits={};g.calls={};v:frame() end
  local function box(hit,x,y,w,hh) assert(hit,'missing box');assert(math.abs(hit.x-x)<.01,hit.id..' x '..hit.x);assert(math.abs(hit.y-y)<.01,hit.id..' y '..hit.y);assert(math.abs(hit.w-w)<.01,hit.id..' w '..hit.w);assert(math.abs(hit.h-hh)<.01,hit.id..' h '..hit.h) end
  -- The native screenshot's strip: 72 pt wide, 805 pt tall (the script's 902 pt design less 97 pt), stereo pan: every box is the script's rectangle at that height.
  h.a.values.I_PANMODE=5;at(72,805);eq(#v.bitmaps.missing,0);local k=v.hits
  box(k.I_RECINPUT,5,306,50,18);box(k.INFX,55,306,16,19);box(k.FX,5,332,49,18);box(k.I_FXEN,54,332,14,18);box(k.I_AUTOMODE,5,358,70,18);box(k.IO,5,384,70,18)
  box(k.D_WIDTH,32,439,31,31);box(k.D_PAN,11,475,31,31);box(k.B_PHASE,44,536,22,20);box(k.D_VOL,2,553,29,181);box(k.meter,46,562,18,142)
  box(k.I_RECMON,33,713,15,18);box(k.I_RECARM,48,709,24,20);box(k.B_MUTE,6,740,30,20);box(k.I_SOLO,36,740,31,20);box(k.name,5,762,64,18)
  -- Balance pan is one knob; dual pan two knobs; below 800 pt stereo and dual pan are two bars.
  h.a.values.I_PANMODE=3;at(72,805);k=v.hits;assert(k.D_PAN and not k.D_WIDTH)
  h.a.values.I_PANMODE=6;at(72,805);k=v.hits;box(k.D_DUALPANL,11,475,31,31);box(k.D_DUALPANR,32,439,31,31);eq(k.D_PAN,nil)
  h.a.values.I_PANMODE=5;at(72,700);k=v.hits;box(k.D_PAN,1,365,72,19);box(k.D_WIDTH,1,385,72,19)
  -- Heights, widths and pan modes: nothing overlaps or leaves the strip; the rack rows, pan, name, mute, solo, polarity or arm and the fader stay at every height.
  for _,hgt in ipairs({340,409,423,424,454,534,575,600,633,723,785,805,900}) do
    for _,w in ipairs({86,96,120}) do
      for _,mode in ipairs({3,5,6}) do
        h.a.values.I_PANMODE=mode;at(w,hgt);k=v.hits
        local ids={'fx1','output','B_MUTE','I_SOLO','name','D_VOL','meter','I_RECARM','I_RECMON'}
        for _,id in ipairs(mode==6 and {'D_DUALPANL','D_DUALPANR'} or mode==5 and {'D_PAN','D_WIDTH'} or {'D_PAN'}) do ids[#ids+1]=id end
        for _,id in ipairs({'I_RECINPUT','INFX','FX','I_FXEN','I_AUTOMODE','IO','B_PHASE'}) do if k[id] then ids[#ids+1]=id end end
        local order={}
        for _,id in ipairs(ids) do assert(k[id],id..' missing at '..w..'x'..hgt..' mode '..mode);order[#order+1]=k[id] end
        assert(k.fx1.action and k.output.action)
        assert(v.fx_box.rows+v.send_box.rows+1>=3,'racks keep 3 rows at '..hgt)
        for i,a in ipairs(order) do
          assert(a.x>=0 and a.x+a.w<=w+.01 and a.y>=0 and a.y+a.h<=hgt+.01,a.id..' leaves the strip at '..w..'x'..hgt)
          for j=i+1,#order do local b=order[j]
            if a.id~='meter' and b.id~='meter' then
              assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,a.id..' overlaps '..b.id..' at '..w..'x'..hgt..' mode '..mode)
            end
          end
        end
        assert(k.D_VOL.h>=100,'fader too short at '..hgt)
        eq(k.B_MUTE.x,6+(w-72)//2) -- the 72 pt arrangement is centred in a wider strip
      end
    end
  end
  -- Rows only ever appear as the strip grows: what a shorter strip shows (the rows between the racks and the pan, the racks themselves) a taller one keeps.
  for _,mode in ipairs({3,5,6}) do
    h.a.values.I_PANMODE=mode;local seen,rows={}
    for hgt=340,900,10 do
      at(86,hgt);k=v.hits;local n=v.fx_box.rows+v.send_box.rows
      for _,id in ipairs({'FX','I_AUTOMODE','IO','I_RECINPUT','I_RECMON','I_RECARM','B_PHASE'}) do assert(k[id] or not seen[id],id..' vanishes at '..hgt..' mode '..mode);seen[id]=seen[id] or k[id]~=nil end
      if hgt<=720 then assert(not rows or n>=rows,'racks lose rows at '..hgt..' mode '..mode);rows=n end -- (above 723 pt the script's input field and above 800 its larger pan take space from the racks)
    end
  end
  -- A short strip lowers the blocks above the fader and then drops routing, automation, FX; the racks, pan, name, mute, solo and fader stay, and a rack row acts.
  h.a.values.I_PANMODE=3;at(86,340);k=v.hits
  assert(k.FX==nil and k.I_AUTOMODE==nil and k.B_MUTE and k.D_PAN and k.D_VOL and k.fx1.action)
  local short=k.D_VOL.h;local b0=#h.writes;k.fx1.action(8);assert(#h.writes>b0,'a rack row acts on a short strip')
  at(86,805);assert(v.hits.I_RECINPUT and v.hits.FX and v.hits.I_AUTOMODE and v.hits.IO and v.hits.D_VOL.h==181 and v.hits.D_VOL.h>short)
  -- The master as the output strip: no input, arm, monitor, polarity or width; a mono switch in the arm slot; the rest as a track.
  v.options.output_strip=true;h.a.values.I_PANMODE=5;at(172,805);k=v.hits -- two strips need 172 pt: 86 each, the 72 pt arrangement 7 pt in
  box(k['out:MONO'],126,709,39,20);box(k['out:B_MUTE'],99,740,30,20);box(k['out:I_SOLO'],129,740,31,20);box(k['out:D_VOL'],95,553,29,181)
  for _,id in ipairs({'I_RECARM','I_RECMON','I_RECINPUT','INFX','B_PHASE','D_WIDTH','name'}) do eq(k['out:'..id],nil) end
  for _,hgt in ipairs({340,454,600,805}) do
    for _,w in ipairs({86,96,120}) do -- the master's rows stay inside its strip and clear of each other at every width and height
      at(w*2,hgt);k=v.hits;local ids={'out:MONO','out:I_SOLO','out:D_VOL','out:D_PAN','out:B_MUTE','out:fx1'} -- (the master's rack is inserts only)
      for i,id in ipairs(ids) do local a=k[id];assert(a,id..' missing at '..w..'x'..hgt);assert(a.x>=w-.01 and a.x+a.w<=w*2+.01 and a.y>=0 and a.y+a.h<=hgt+.01,id..' leaves its strip at '..w..'x'..hgt)
        for j=i+1,#ids do local b=k[ids[j]];assert(b);assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,id..' overlaps '..ids[j]..' at '..w..'x'..hgt) end end
      assert(k['out:fx1'].action and k['out:D_VOL'].h>=100,'master keeps its rack and a fader at '..hgt)
    end
  end
  -- Click through to the model.
  v.options.output_strip=false;at(72,805)
  local before=#h.writes
  local hit=v.hits.I_SOLO;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(#h.writes,before+1);eq(h.writes[#h.writes][2],'I_SOLO')
  -- Recognised by its script: one changed rectangle falls back to the generic strip.
  local changed,n=t.rtconfig:gsub('set mcp%.solo(%s+)%[36 837 31 23','set mcp.solo%1[36 838 31 23')
  assert(n==1);os.execute('mkdir -p \"'..env.cache..'/changed\"')
  local f2=assert(io.open(env.cache..'/changed/rtconfig.txt','w'));f2:write(changed);f2:close()
  eq(assert(Theme.resolve(env.cache..'/changed',env)).layout,'generic')
end)

test('Default 3.0 and 4.0: the old stock strips, one layout on two geometries, racks kept at four rows, the master as the output strip', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/default34',mkdir=function(p) os.execute('mkdir -p \"'..p..'\"') end}
  local function box(hit,x,y,w,hh) assert(hit,'missing box');assert(math.abs(hit.x-x)<.01,hit.id..' x '..hit.x);assert(math.abs(hit.y-y)<.01,hit.id..' y '..hit.y);assert(math.abs(hit.w-w)<.01,hit.id..' w '..hit.w);assert(math.abs(hit.h-hh)<.01,hit.id..' h '..hit.h) end
  local specs={
    {n=3,w=72,h=806,edit=function(rt) return rt:gsub('mcp_vupeakheight 4','mcp_vupeakheight 5') end,optional={},
     ref=function(k) -- the native strip (72 x 806 pt), balance pan: the measured rectangles
       box(k.B_MUTE,31,432.5,19.5,20);box(k.I_SOLO,50.5,432.5,20,20);box(k.name,4,455,63,15);box(k.B_PHASE,50.5,472.5,20,20);box(k.IO,50.5,492.5,20,20);box(k.I_AUTOMODE,50.5,512.5,20,20)
       box(k.FX,51.5,533.5,20,20);box(k.I_FXEN,50.5,553.5,20,12);box(k.I_RECARM,50.5,706.5,20,20);box(k.I_RECMON,50.5,726.5,20,20);box(k.I_RECMODE,50.5,746.5,20,20)
       box(k.D_VOL,2.5,472.5,22,292.5);box(k.D_PAN,9.5,769,53.5,16) end},
    -- (4.0's edit changes the first mute/solo rectangle, the default block's: the named layouts repeat it)
    {n=4,w=73,h=818,edit=function(rt) return rt:gsub('set mcp%.solo %+ mcp_column_anchor %[0 21 17 18','set mcp.solo + mcp_column_anchor [0 22 17 18',1) end,optional={'I_RECMODE','I_AUTOMODE','B_PHASE'},
     ref=function(k) -- the native strip (73 x 818 pt), balance pan: the script's rectangles at its 374 pt panel
       box(k.B_MUTE,48,549,17,18);box(k.I_SOLO,48,570,17,18);box(k.I_RECMON,48,591,17,12);box(k.I_RECMODE,48,603,17,22);box(k.I_AUTOMODE,48,628,17,26);box(k.B_PHASE,49,657,15,16)
       box(k.I_FXEN,3,447,23,14);box(k.FX,3,461,23,17);box(k.IO,30,447,39,31);box(k.D_PAN,4,509,30,30);box(k.D_VOL,9,563,17,228);box(k.I_RECARM,41,759,20,33) end},
  }
  for _,sp in ipairs(specs) do
    local t=assert(Theme.resolve(home..'Default_'..sp.n..'.0.ReaperThemeZip',env));eq(t.layout,'default34');eq(t.d34,sp.n);eq(t.row_height,14)
    eq(assert(Theme.resolve(home..'Default_'..sp.n..'.0.ReaperTheme',env)).layout,'default34')
    local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),t,{output_strip=false})
    local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;g.blits={};g.calls={};v:frame() end
    h.a.values.I_PANMODE=3;at(sp.w,sp.h);eq(#v.bitmaps.missing,0);sp.ref(v.hits)
    eq(v.fx_box.y,sp.n==4 and 13 or 0) -- the native lists start at 0 pt (3.0) and 13 pt (4.0, measured from its screenshot)
    -- Stereo pan is two controls, dual pan two others; balance is one.
    h.a.values.I_PANMODE=5;at(sp.w,sp.h);assert(v.hits.D_PAN and v.hits.D_WIDTH and not v.hits.D_DUALPANL)
    h.a.values.I_PANMODE=6;at(sp.w,sp.h);assert(v.hits.D_DUALPANL and v.hits.D_DUALPANR and not v.hits.D_PAN)
    -- Heights, widths and pan modes: nothing overlaps or leaves the strip; the racks (four rows and a send), pan, name, mute, solo, arm and the fader stay.
    for _,hgt in ipairs({340,409,454,600,sp.h,900}) do
      for _,w in ipairs({86,96,120}) do
        for _,mode in ipairs({3,5,6}) do
          h.a.values.I_PANMODE=mode;at(w,hgt);local k=v.hits
          local ids={'fx1','output','B_MUTE','I_SOLO','name','D_VOL','meter','I_RECARM','I_RECMON','FX','I_FXEN','IO'}
          for _,id in ipairs(mode==6 and {'D_DUALPANL','D_DUALPANR'} or mode==5 and {'D_PAN','D_WIDTH'} or {'D_PAN'}) do ids[#ids+1]=id end
          for _,id in ipairs(sp.optional) do if k[id] then ids[#ids+1]=id end end
          local order={}
          for _,id in ipairs(ids) do assert(k[id],id..' missing at '..w..'x'..hgt..' mode '..mode);order[#order+1]=k[id] end
          assert(k.fx1.action and k.output.action)
          assert(v.fx_box.rows+v.send_box.rows+1>=4,'racks keep four rows at '..hgt)
          for i,a in ipairs(order) do
            assert(a.x>=0 and a.x+a.w<=w+.01 and a.y>=0 and a.y+a.h<=hgt+.01,a.id..' leaves the strip at '..w..'x'..hgt)
            for j=i+1,#order do local b=order[j]
              if a.id~='meter' and b.id~='meter' and not (a.id=='D_VOL' or b.id=='D_VOL') then -- (the fader's hit box is its whole groove)
                assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,a.id..' overlaps '..b.id..' at '..w..'x'..hgt..' mode '..mode)
              end
            end
          end
          assert(k.D_VOL.h>=100,'fader too short at '..hgt)
        end
      end
    end
    -- Optional rows only come back as the strip grows (a taller strip never hides what a shorter one shows).
    h.a.values.I_PANMODE=3
    local kept=0;for _,hgt in ipairs({340,409,454,600,sp.h}) do at(86,hgt);local n=0;for _,id in ipairs({'I_RECMODE','I_AUTOMODE','B_PHASE','I_RECMON','FX','IO'}) do if v.hits[id] then n=n+1 end end;assert(n>=kept,'rows only come back as the strip grows');kept=n end
    at(86,340);local short=v.hits.D_VOL.h;local b0=#h.writes;v.hits.fx1.action(8);assert(#h.writes>b0,'a rack row acts on a short strip')
    at(86,sp.h);assert(v.hits.D_VOL.h>short,'the fader is shorter on a short strip')
    -- The master as the output strip: no arm, monitor, record mode, phase or solo; a mono switch; FX, routing, mute, pan, fader, meter and its inserts.
    v.options.output_strip=true;h.a.values.I_PANMODE=3
    for _,hgt in ipairs({340,409,454,600,sp.h}) do
      for _,w in ipairs({86,96,120}) do
        at(w*2,hgt);local k=v.hits;local ids={'out:MONO','out:B_MUTE','out:D_VOL','out:D_PAN','out:FX','out:IO','out:fx1','out:meter'}
        for _,id in ipairs({'I_RECARM','I_RECMON','I_RECMODE','B_PHASE','I_SOLO','name'}) do eq(k['out:'..id],nil) end
        for i,id in ipairs(ids) do local a=k[id];assert(a,id..' missing at '..w..'x'..hgt);assert(a.x>=w-.01 and a.x+a.w<=w*2+.01 and a.y>=0 and a.y+a.h<=hgt+.01,id..' leaves its strip at '..w..'x'..hgt)
          for j=i+1,#ids do local b=k[ids[j]];assert(b);if id~='out:meter' and ids[j]~='out:meter' and id~='out:D_VOL' and ids[j]~='out:D_VOL' then assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,id..' overlaps '..ids[j]..' at '..w..'x'..hgt) end end end
        assert(k['out:fx1'].action and k['out:D_VOL'].h>=100,'master keeps its rack and a fader at '..hgt)
      end
    end
    -- Send rows wear the theme's send art and text colours: neither theme ships midihw art, so a MIDI output is a normal send (dark text, as measured
    -- in the native strip), and the pinned Master send row is drawn as a send row too, not as an insert.
    v.options.output_strip=false;h.a.values.I_MIDIHWOUT=0;h.GetMIDIOutputName=function() return true,'MIDI Interface' end
    at(sp.w,sp.h);eq(v.snapshot.sends[1].kind,'midi')
    local norm,midihw=0,0;for _,b in ipairs(g.blits) do local img=g.images[b[1]] or '';if img:find('mcp_sendlist_norm%.png$') then norm=norm+1 elseif img:find('mcp_sendlist_midihw%.png$') then midihw=midihw+1 end end
    eq(midihw,0);eq(norm,3) -- the MIDI send, the track send and the Master send row
    local cur,midic;for _,c in ipairs(g.calls) do if c[1]=='set' then cur=c elseif c[1]=='drawstr' and c[2]=='MIDI Interface' then midic=cur end end
    assert(midic and math.abs(midic[2]*255-40)<.5 and math.abs(midic[3]*255-40)<.5,'a MIDI send reads in the theme\'s dark 0x282828')
    h.a.values.I_MIDIHWOUT=-1;h.GetMIDIOutputName=function() return false,'' end
    -- Click through to the model.
    v.options.output_strip=false;at(sp.w,sp.h)
    local before=#h.writes
    local hit=v.hits.I_SOLO;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
    eq(#h.writes,before+1);eq(h.writes[#h.writes][2],'I_SOLO')
    -- Recognised by its own script: one changed statement or rectangle falls back to the generic strip.
    local changed,n=sp.edit(t.rtconfig)
    assert(n==1);os.execute('mkdir -p \"'..env.cache..'/changed'..sp.n..'\"')
    local f2=assert(io.open(env.cache..'/changed'..sp.n..'/rtconfig.txt','w'));f2:write(changed);f2:close()
    eq(assert(Theme.resolve(env.cache..'/changed'..sp.n,env)).layout,'generic')
  end
end)

test('Echolot (FeedTheCat mod): the script\'s 102 pt strip, racks kept at three rows by lowering the blocks above the fader, narrower and wider strips, the master as the output strip', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/echolot',mkdir=function(p) os.execute('mkdir -p \"'..p..'\"') end}
  local t=assert(Theme.resolve(home..'Echolot_FTC.ReaperThemeZip',env));eq(t.layout,'echolot');eq(t.row_height,23)
  eq(assert(Theme.resolve(home..'Echolot_FTC.ReaperTheme',env)).layout,'echolot')
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),t,{output_strip=false})
  local function at(w,hgt) g.ext_retina=2;g.w=w*2;g.h=hgt*2;g.blits={};g.calls={};v:frame() end
  local function box(hit,x,y,w,hh) assert(hit,'missing box');assert(math.abs(hit.x-x)<.01,hit.id..' x '..hit.x);assert(math.abs(hit.y-y)<.01,hit.id..' y '..hit.y);assert(math.abs(hit.w-w)<.01,hit.id..' w '..hit.w);assert(math.abs(hit.h-hh)<.01,hit.id..' h '..hit.h) end
  -- The native screenshot's strip: 102 pt wide, 791 pt tall (the script's 702 pt design plus 89 pt), stereo pan: every box is the script's rectangle at that height.
  h.a.values.I_PANMODE=5;at(102,791);eq(#v.bitmaps.missing,0);local k=v.hits
  box(k.FX,22,2,74,16);box(k.I_FXEN,5,3,14,14);box(k.fx1,6,20,92,23);box(k.IO,4,451,94,16);box(k.B_PHASE,5,472,20,20);box(k.I_AUTOMODE,29,472,20,20)
  box(k.B_MUTE,5,496,20,20);box(k.I_SOLO,29,496,20,20);box(k.I_RECARM,53,496,20,20);box(k.I_RECMON,77,496,20,20)
  box(k.D_PAN,34,521,34,34);box(k.D_WIDTH,72,526,24,27);box(k.D_VOL,40,566,22,157);box(k.meter,68,576,26,127);box(k.name,6,741,90,16)
  -- Balance pan is one knob; dual pan two; width exists only in stereo pan.
  h.a.values.I_PANMODE=3;at(102,791);k=v.hits;assert(k.D_PAN and not k.D_WIDTH)
  h.a.values.I_PANMODE=6;at(102,791);k=v.hits;assert(k.D_DUALPANL and k.D_DUALPANR and not k.D_PAN)
  -- Heights, widths and pan modes: nothing overlaps or leaves the strip; the rack rows, pan, name, mute, solo, arm, monitor and the fader stay at every height.
  for _,hgt in ipairs({340,409,454,600,791,900}) do
    for _,w in ipairs({86,96,102,120}) do
      for _,mode in ipairs({3,5,6}) do
        h.a.values.I_PANMODE=mode;at(w,hgt);k=v.hits
        local ids={'fx1','output','B_MUTE','I_SOLO','name','D_VOL','meter','I_RECARM','I_RECMON'}
        for _,id in ipairs(mode==6 and {'D_DUALPANL','D_DUALPANR'} or mode==5 and {'D_PAN','D_WIDTH'} or {'D_PAN'}) do ids[#ids+1]=id end
        for _,id in ipairs({'FX','I_FXEN','IO','B_PHASE','I_AUTOMODE'}) do if k[id] then ids[#ids+1]=id end end
        local order={}
        for _,id in ipairs(ids) do assert(k[id],id..' missing at '..w..'x'..hgt..' mode '..mode);order[#order+1]=k[id] end
        assert(k.fx1.action and k.output.action)
        assert(v.fx_box.rows+v.send_box.rows+1>=3,'racks keep 3 rows at '..hgt)
        for i,a in ipairs(order) do
          assert(a.x>=0 and a.x+a.w<=w+.01 and a.y>=0 and a.y+a.h<=hgt+.01,a.id..' leaves the strip at '..w..'x'..hgt)
          for j=i+1,#order do local b=order[j]
            if a.id~='meter' and b.id~='meter' then
              assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,a.id..' overlaps '..b.id..' at '..w..'x'..hgt..' mode '..mode)
            end
          end
        end
        assert(k.D_VOL.h>=100,'fader too short at '..hgt)
      end
    end
  end
  -- A short strip lowers the blocks above the fader, then drops routing, polarity and automation (never the reverse as the strip grows); a rack row acts.
  h.a.values.I_PANMODE=3;at(86,340);k=v.hits
  assert(k.FX==nil and k.IO==nil and k.B_PHASE==nil and k.B_MUTE and k.D_PAN and k.D_VOL and k.fx1.action)
  local short=k.D_VOL.h;local b0=#h.writes;k.fx1.action(8);assert(#h.writes>b0,'a rack row acts on a short strip')
  local kept=0;for _,hgt in ipairs({340,409,454,600,791}) do at(86,hgt);local n=0;for _,id in ipairs({'FX','IO','B_PHASE','I_AUTOMODE'}) do if v.hits[id] then n=n+1 end end;assert(n>=kept,'rows only come back as the strip grows');kept=n end
  at(86,791);assert(v.hits.FX and v.hits.IO and v.hits.B_PHASE and v.hits.D_VOL.h==157 and v.hits.D_VOL.h>short)
  -- The master as the output strip (two strips need 172 pt): no phase, arm, monitor or name box; a mono switch; mute, solo, automation, pan, fader and its inserts.
  v.options.output_strip=true;h.a.values.I_PANMODE=3
  for _,hgt in ipairs({340,454,600,791}) do
    for _,w in ipairs({86,96,120}) do
      at(w*2,hgt);k=v.hits;local ids={'out:MONO','out:I_SOLO','out:D_VOL','out:D_PAN','out:B_MUTE','out:I_AUTOMODE','out:fx1'} -- (the master's rack is inserts only)
      for _,id in ipairs({'I_RECARM','I_RECMON','B_PHASE','name','output'}) do eq(k['out:'..id],nil) end
      for i,id in ipairs(ids) do local a=k[id];assert(a,id..' missing at '..w..'x'..hgt);assert(a.x>=w-.01 and a.x+a.w<=w*2+.01 and a.y>=0 and a.y+a.h<=hgt+.01,id..' leaves its strip at '..w..'x'..hgt)
        for j=i+1,#ids do local b=k[ids[j]];assert(b);assert(a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01,id..' overlaps '..ids[j]..' at '..w..'x'..hgt) end end
      assert(k['out:fx1'].action and k['out:D_VOL'].h>=100,'master keeps its rack and a fader at '..hgt)
    end
  end
  -- Click through to the model.
  v.options.output_strip=false;h.a.values.I_PANMODE=5;at(102,791)
  local before=#h.writes
  local hit=v.hits.I_SOLO;g.mouse_x=(hit.x+5)*2;g.mouse_y=(hit.y+5)*2;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(#h.writes,before+1);eq(h.writes[#h.writes][2],'I_SOLO')
  -- Recognised by its script: one changed rectangle falls back to the generic strip (as does the original edition's different script).
  local changed,n=t.rtconfig:gsub('(set mcp%.solo h<103 %[0%] h<224 %[29 )25','%126')
  assert(n==1);os.execute('mkdir -p \"'..env.cache..'/changed\"')
  local f2=assert(io.open(env.cache..'/changed/rtconfig.txt','w'));f2:write(changed);f2:close()
  eq(assert(Theme.resolve(env.cache..'/changed',env)).layout,'generic')
end)

test('send knobs: Default 4.0, Horizon and WT Imperial V5 draw the theme\'s own knob art on each send row, turned or framed by the send level', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/sendknobs',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  local alphas={}
  g.blit=function(...) g.blits[#g.blits+1]={...};alphas[#g.blits]=g.a end
  local function blits(pat) local r={};for i,b in ipairs(g.blits) do if (g.images[b[1]] or ''):find(pat) then r[#r+1]={b=b,a=alphas[i]} end end return r end
  local function run(file,w,hgt,midi)
    local t=assert(Theme.resolve(home..file,env))
    local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),t,{output_strip=false})
    if midi then h.a.values.I_MIDIHWOUT=0;h.GetMIDIOutputName=function() return true,'MIDI Interface' end
    else h.a.values.I_MIDIHWOUT=-1;h.GetMIDIOutputName=function() return false,'' end end
    h.a.values.I_PANMODE=3;g.ext_retina=2;g.w=w*2;g.h=hgt*2;g.blits={};alphas={};g.calls={};v:frame()
    return v
  end
  -- Default 4.0: a disc and a cap turned from the minimum (7 o'clock) by the level; empty slots show the faint disc at the minimum; a MIDI output has none.
  local v=run('Default_4.0.ReaperThemeZip',73,818,false);eq(#v.bitmaps.missing,0)
  local pos=v.mapping.to_position(.5)
  local disc,cap=blits('mcp_sendlist_knob_bg%.png$'),blits('mcp_sendlist_knob%.png$')
  assert(#cap>=3 and #disc==#cap,'every send slot wears a knob');local whole,faint=0,0
  for _,c in ipairs(cap) do
    if c.a==1 then whole=whole+1;assert(math.abs(c.b[3]-(2*pos-1)*math.pi*5/6)<1e-9,'the send\'s cap is turned by its level')
    else faint=faint+1;assert(math.abs(c.a-.125)<1e-9 and math.abs(c.b[3]+math.pi*5/6)<1e-9,'an empty slot is faint, at the minimum') end
  end
  eq(whole,1);eq(faint,#cap-1);eq(v.bitmaps.alpha,nil)
  v=run('Default_4.0.ReaperThemeZip',73,818,true);eq(v.snapshot.sends[1].kind,'midi');eq(#blits('mcp_sendlist_knob%.png$'),#cap-1)
  -- Default 3.0 ships no knob art, and nothing is drawn for it.
  v=run('Default_3.0.ReaperThemeZip',72,806,false);eq(#blits('mcp_sendlist_knob%.png$'),0)
  -- Horizon: a frame of its knob stack picked by the level, faint on empty slots.
  v=run('Horizon_Theme.ReaperThemeZip',62,527,false);eq(#v.bitmaps.missing,0)
  local st=blits('mcp_send_knob_stack%.png$');assert(#st>=3)
  local art=v.bitmaps:get('mcp_send_knob_stack',true);local frames=art.h//art.w;local frame=math.floor(pos*(frames-1)+.5);local whole=0
  for _,s in ipairs(st) do
    if s.a==1 then whole=whole+1;eq(s.b[5],art.y+frame*art.w) else assert(math.abs(s.a-.125)<1e-9);eq(s.b[5],art.y) end
  end
  eq(whole,1);eq(v.bitmaps.alpha,nil)
  -- WT Imperial V5: disc and cap on every send row; WT Imperial (identical art, the same 14 pt rows) the same, at the same place in its row.
  -- Imperial LCS-mod's 12 pt rows would leave the 16 pt disc overhanging by 4 pt (V5's own overhang is 2): none.
  v=run('WT_Imperial_V5_WIPsnapshot_build.ReaperThemeZip',94,1092,false);eq(#v.bitmaps.missing,0)
  assert(v.send_box.rows>=3);eq(#blits('mcp_sendlist_knob_bg%.png$'),v.send_box.rows);eq(#blits('mcp_sendlist_knob%.png$'),v.send_box.rows)
  local v5disc=blits('mcp_sendlist_knob_bg%.png$')[1].b
  v=run('WT_Imperial.ReaperThemeZip',94,1092,false);eq(#v.bitmaps.missing,0);eq(v.theme.layout,'imperial2');eq(v.theme.row_height,14)
  assert(v.send_box.rows>=3);eq(#blits('mcp_sendlist_knob_bg%.png$'),v.send_box.rows);eq(#blits('mcp_sendlist_knob%.png$'),v.send_box.rows)
  local wtdisc=blits('mcp_sendlist_knob_bg%.png$')[1].b
  eq(wtdisc[10],v5disc[10]);eq(wtdisc[11],v5disc[11]) -- (the disc's own size, in the same 14 pt rows)
  for _,k in ipairs(blits('mcp_sendlist_knob_bg%.png$')) do assert(k.a==1 or math.abs(k.a-.125)<1e-9) end -- (a real send's whole, an empty slot's faint)
  v=run('Imperial_LCS-mod-dark_v3.ReaperThemeZip',94,1092,false);eq(v.theme.row_height,12);eq(#blits('mcp_sendlist_knob%.png$'),0);eq(#blits('mcp_sendlist_knob_bg%.png$'),0)
end)

test('cosmetic fixes: Horizon/paRt meter glyph, Imperial LCS master logo, ReaTools master accent bands', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/cosmetic3',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  local function has_blit(pat) for _,b in ipairs(g.blits) do if (g.images[b[1]] or ''):find(pat) then return true end end return false end
  -- Horizon and paRt: meter_mute when muted, meter_unsolo when another track is soloed and this one is not, neither when active.
  for _,spec in ipairs({{'Horizon_Theme.ReaperThemeZip',62,527},{'paRt - Dark.ReaperThemeZip',49,791}}) do
    local t=assert(Theme.resolve(home..spec[1],env))
    local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),t,{output_strip=false})
    g.ext_retina=2;g.w=spec[2]*2;g.h=spec[3]*2
    h.a.values.B_MUTE=0;h.a.values.I_SOLO=0;h.AnyTrackSolo=function() return false end
    g.blits={};v:frame();assert(not has_blit('meter_mute%.png$') and not has_blit('meter_unsolo%.png$'))
    h.a.values.B_MUTE=1;g.blits={};v:frame();assert(has_blit('meter_mute%.png$'))
    h.a.values.B_MUTE=0;h.AnyTrackSolo=function() return true end;g.blits={};v:frame();assert(has_blit('meter_unsolo%.png$'))
    h.a.values.I_SOLO=1;g.blits={};v:frame();assert(not has_blit('meter_unsolo%.png$'))
  end
  h.a.values.B_MUTE=0;h.a.values.I_SOLO=0;h.AnyTrackSolo=function() return false end
  -- Imperial LCS-mod master: logo restored when fader is shortened, and inert mixer_menu skipped when it would overlap the logo.
  local tlcs=assert(Theme.resolve(home..'Imperial_LCS-mod-dark_v3.ReaperThemeZip',env))
  local vlcs=strip_view().new(h,g,dofile('inspector/model.lua').new(h),tlcs,{output_strip=true})
  for _,hgt in ipairs({340,409,454,600,700,900}) do
    g.ext_retina=2;g.w=200*2;g.h=hgt*2;g.blits={};vlcs:frame()
    eq(#vlcs.bitmaps.missing,0)
  end
  -- ReaTools master: top (12 pt) and bottom (13 pt) accent bands load ci/mcp_masterlabelcolor and draw even when track colour bars are hidden.
  local trt=assert(Theme.resolve(home..'ReaTools Dark V2.49.2.ReaperThemeZip',env))
  local vrt=strip_view().new(h,g,dofile('inspector/model.lua').new(h),trt,{output_strip=true})
  g.ext_retina=2;g.w=180*2;g.h=785*2;g.calls={};vrt:frame()
  assert(vrt.bitmaps:get('ci/mcp_masterlabelcolor',true)~=nil,'master accent colour art loaded')
  local top_band,bot_band=false,false
  for _,c in ipairs(g.calls) do
    if c[1]=='rect' and c[2]>=180 and c[4]==156 and c[3]==6 and c[5]==24 then top_band=true end
    if c[1]=='rect' and c[2]>=180 and c[4]==156 and c[3]==(785-17)*2 and c[5]==26 then bot_band=true end
  end
  assert(top_band and bot_band,'master top and bottom accent bands drawn')
end)

-- ---------------------------------------------------------------------------------------------------------------------
-- Freeze button (Kanban t_4c87e0fd)
-- A fake resource folder whose reaper-kb.ini names FeedTheCat's two Smart-freeze scripts (plus decoys); the lookup maps their ids.
local function ftc_host(h,opts)
  opts=opts or {}
  local dir=h.cache..'/freeze-reaper'
  assert(os.execute('mkdir -p "'..dir..'"'))
  local f=assert(io.open(dir..'/reaper-kb.ini','wb'))
  f:write('[Actions]\r\nKEY 1 65 _SWS_ABOUT 0\r\n')
  f:write('SCR 4 0 RS1111111111111111111111111111111111111111 "Custom: Not Smart-freeze selected tracks.lua" "Other/Not Smart-freeze selected tracks.lua"\r\n')
  f:write('SCR 4 0 RS2222222222222222222222222222222222222222 "Custom: Smart-freeze selected tracks.lua.bak" "FTC Tools/Freeze/Smart-freeze selected tracks.lua.bak"\r\n')
  if not opts.none then
    f:write('SCR 4 0 RS0123456789abcdef0123456789abcdef01234567 "Custom: Smart-freeze selected tracks.lua" "FTC Tools\\Freeze\\SMART-FREEZE SELECTED TRACKS.LUA"\r\n')
    f:write('SCR 4 0 RSfeedbeeffeedbeeffeedbeeffeedbeeffeedbee "Custom: Smart-freeze settings.lua" "FTC Tools/Freeze/Smart-freeze settings.lua"\r\n')
  end
  f:close()
  h.GetResourcePath=function() return dir end
  h.lookups={}
  local map={['_RS0123456789abcdef0123456789abcdef01234567']=55001,['_RSfeedbeeffeedbeeffeedbeeffeedbeeffeedbee']=55002}
  if opts.unresolved then map={} end
  h.NamedCommandLookup=function(name) h.lookups[#h.lookups+1]=name;return map[name] or 0 end
  return dir
end

test('Freeze model: reads I_FREEZECOUNT, finds FTC Smart-freeze dynamically, and refuses stale/output/master targets', function()
  local h=dofile('tests/synthetic.lua').host();local Model=dofile('inspector/model.lua');local m=Model.new(h)
  eq(m:snapshot().freeze,0);h.a.values.I_FREEZECOUNT=3;eq(m:snapshot().freeze,3);h.a.values.I_FREEZECOUNT=0
  -- No lookup function / no reaper-kb.ini: no Smart-freeze, and nothing is ever written
  eq(m:ftc_command('tracks'),nil)
  ftc_host(h,{none=true});eq(m:ftc_command('tracks'),nil);eq(m:ftc_command('settings'),nil);eq(#h.lookups,0)
  ftc_host(h,{unresolved=true});eq(m:ftc_command('tracks'),nil);eq(h.lookups[1],'_RS0123456789abcdef0123456789abcdef01234567') -- id found, REAPER does not know it: nil
  ftc_host(h);eq(m:ftc_command('tracks'),55001);eq(m:ftc_command('settings'),55002) -- case-insensitive, backslash paths, decoys ignored
  eq(h.lookups[#h.lookups],'_RSfeedbeeffeedbeeffeedbeeffeedbeeffeedbee')
  local s=m:snapshot();local sel=h.selected
  for mode,cmd in pairs({unfreeze=41644,stereo=41223,mono=40901,multi=40877}) do
    h.commands={};local ok,note=m:freeze_track(s,mode);assert(ok);eq(note,nil);eq(#h.commands,1);eq(h.commands[1],cmd)
  end
  h.commands={};local ok,note=m:freeze_track(s,'smart');assert(ok);eq(note,nil);eq(h.commands[1],55001)
  h.commands={};assert(m:smart_freeze_settings());eq(h.commands[1],55002)
  assert(not m:freeze_track(s,'bogus'))
  -- Smart-freeze missing: the stereo freeze runs instead and the caller is told
  ftc_host(h,{none=true});h.commands={};ok,note=m:freeze_track(s,'smart');assert(ok);eq(note,'fallback');eq(h.commands[1],41223)
  h.commands={};assert(not m:smart_freeze_settings());eq(#h.commands,0)
  -- Guards: a stale token, the master and an output (owner) snapshot are all refused
  h.commands={};h.selected=h.b;assert(not m:freeze_track(s,'stereo'));assert(not m:freeze_track(s,'unfreeze'));eq(#h.commands,0)
  h.selected=h.a;local fresh=m:snapshot();local mt=m:output_snapshot(fresh,h.master)
  assert(mt.master and mt.owner);assert(not m:freeze_track(mt,'stereo'));eq(#h.commands,0)
  local plain=m:read(fresh.project,h.master,'{MASTER}');assert(plain.master);assert(not m:freeze_track(plain,'stereo'));eq(#h.commands,0)
  h.a.parent=h.b;local ob=m:output_snapshot(fresh,h.b);assert(ob.owner and not ob.master);assert(not m:freeze_track(ob,'stereo'));eq(#h.commands,0)
  h.a.parent=nil;assert(not m:freeze_track(nil,'stereo'))
  eq(h.selected,h.a);eq(#h.writes,0);eq(#h.undos,0);eq(sel,h.a)
end)

test('Freeze button: inspected strip only, never overlapping or losing rack rows, on every height and width', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/freezeb',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  local specs={{'Default_7.0.ReaperThemeZip',3},{'Default_6.0.ReaperThemeZip',3},{REAPERTIPS,3},{'Default_3.0.ReaperThemeZip',4},{'Default_4.0.ReaperThemeZip',4},
    {'paRt - Dark.ReaperThemeZip',3},{'ReaTools Dark V2.49.2.ReaperThemeZip',3},{'Flat Madness CI 5.1.0 Dark.ReaperThemeZip',0},{'Horizon_Theme.ReaperThemeZip',3},
    {'Imperial_LCS-mod-dark_v3.ReaperThemeZip',3},{'nvk_THEME_Dark.ReaperThemeZip',3}}
  local checked=0
  for _,sp in ipairs(specs) do
    local path=sp[1]:find('/',1,true) and sp[1] or home..sp[1]
    local theme=assert(Theme.resolve(path,env),path)
    if theme then
      local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
      for _,mode in ipairs({3,5,6}) do
        local prev_rows=0
        for _,hgt in ipairs({340,380,409,454,520,600,700,900}) do
          for _,w in ipairs({86,96,120,188}) do
            h.a.values.I_PANMODE=mode;g.ext_retina=2;g.w=w*2;g.h=hgt*2;v:frame();local k=v.hits
            local fz,out=k.freeze,k.output
            local rows=v.fx_box.rows+v.send_box.rows+(out and 1 or 0)
            if w==86 and mode==3 then assert(rows>=prev_rows,theme.layout..' rack rows only grow with the strip ('..hgt..')');prev_rows=rows end
            if out and sp[2]>0 then
              assert(fz,theme.layout..' Freeze visible at '..w..'x'..hgt..' mode '..mode)
              assert(fz.action and fz.menu,'Freeze is clickable');assert(fz.w>=10 and fz.h>=7,theme.layout..' Freeze is a usable size at '..w..'x'..hgt)
              assert(fz.x>=0 and fz.x+fz.w<=w+.01 and fz.y>=0 and fz.y+fz.h<=hgt+.01,theme.layout..' Freeze inside the strip at '..w..'x'..hgt)
              local function hit(a,b) return not (a.x+a.w<=b.x+.01 or b.x+b.w<=a.x+.01 or a.y+a.h<=b.y+.01 or b.y+b.h<=a.y+.01) end
              for _,o in ipairs(v.order) do
                -- (Default 3.0's own output row already touches its mute button by 1.5 pt at 700 pt; Freeze adds no overlap of its own)
                if o~=fz and not (o.id~='output' and hit(out,o)) then assert(fz.x+fz.w<=o.x+.01 or o.x+o.w<=fz.x+.01 or fz.y+fz.h<=o.y+.01 or o.y+o.h<=fz.y+.01,
                  theme.layout..' Freeze overlaps '..o.id..' at '..w..'x'..hgt..' mode '..mode) end
              end
              assert(fz.y+fz.h<=v.layout.T+.01 or fz.y+fz.h<=hgt,'Freeze stays above the lower controls')
              checked=checked+1
            end
          end
        end
      end
      -- Racks never fall below their minimum because of Freeze: compare with the output strip of a parent folder, which is the same
      -- plan without the button (so wherever that keeps the minimum, the inspected strip keeps it too, and never has fewer than one row less).
      v.options.output_strip=true;h.a.parent=h.b;h.a.values.I_PANMODE=3
      for _,hgt in ipairs({340,380,409,454,520,600,700,900,1100}) do
        g.ext_retina=2;g.w=2*2*100;g.h=hgt*2;v:frame()
        if v.out_snapshot and v.hits.freeze then
          local mine=v.fx_box.rows+v.send_box.rows+1;local plain=v.out.fx_box.rows+v.out.send_box.rows+1
          assert(mine>=plain-1,theme.layout..' Freeze costs at most one rack row at '..hgt)
          if plain>=sp[2]+2 then assert(mine>=sp[2],theme.layout..' racks keep their minimum at '..hgt) end
        end
      end
      h.a.parent=nil;v.options.output_strip=false
      -- The output strip (master, or a parent folder) never has one, and neither does a master that is inspected.
      v.options.output_strip=true;h.a.values.I_PANMODE=3;g.w=2*2*200;g.h=900*2;v:frame()
      eq(v.hits['out:freeze'],nil);assert(v.hits.freeze or theme.layout=='flatmadness')
      h.a.parent=h.b;v:frame();assert(v.out_snapshot and v.out_snapshot.owner);eq(v.hits['out:freeze'],nil);h.a.parent=nil
      v.options.output_strip=false
    end
  end
  assert(checked>=900,'enough Freeze geometry checked: '..checked)
  -- A master track selected in REAPER has no Freeze button either.
  local theme=assert(Theme.resolve(home..'Default_7.0.ReaperThemeZip',env))
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  h.selected=h.master;h.master.color=nil;g.ext_retina=2;g.w=240;g.h=1800;v:frame();assert(v.snapshot.master);eq(v.hits.freeze,nil);h.selected=h.a
  eq(#h.writes,0)
end)

test('Master / Parent label: its capitals are centred on its face like Freeze\'s, so side by side they share one baseline', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/masterlabel',mkdir=function(p) os.execute('mkdir -p \"'..p..'\"') end}
  local drawn
  g.drawstr=function(text,...) drawn[#drawn+1]={text=text,y=g.y,flags=select(1,...)} end
  local pairs_checked,stacked=0,0
  for _,file in ipairs({'Default_7.0.ReaperThemeZip','Default_6.0.ReaperThemeZip','Default_4.0.ReaperThemeZip','Default_3.0.ReaperThemeZip','Horizon_Theme.ReaperThemeZip',
      'paRt - Dark.ReaperThemeZip','WT_Imperial.ReaperThemeZip','Imperial_LCS-mod-dark_v3.ReaperThemeZip',REAPERTIPS}) do
    local path=file:find('/',1,true) and file or home..file
    local theme=assert(Theme.resolve(path,env),path)
    if theme then
      local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
      for _,parent in ipairs({false,true}) do
        h.a.parent=parent and h.b or nil
        for _,hgt in ipairs({340,380,409,454,520,600,700,900}) do
          for _,w in ipairs({86,120,188}) do
            drawn={};g.ext_retina=2;g.w=w*2;g.h=hgt*2;v:frame()
            local label,fz
            for _,d in ipairs(drawn) do
              if d.text=='Master' or d.text=='Parent' then label=d end
              if d.text=='Freeze' or d.text=='Frz' then fz=fz or d end
            end
            if label and fz then eq(label.y,fz.y,file..' Master/Freeze baseline at '..w..'x'..hgt);pairs_checked=pairs_checked+1 end
            for _,d in ipairs(drawn) do if d.text=='Master send' or d.text=='Parent send' then
              assert(d.y>=0 and d.y<=hgt*2,'stacked label is drawn inside the strip');stacked=stacked+1 end end
          end
        end
      end
      h.a.parent=nil
    end
  end
  assert(pairs_checked>=20,'enough Master/Freeze pairs compared: '..pairs_checked);assert(stacked>=20,'enough stacked labels drawn: '..stacked)
end)

test('Freeze narrowing keeps the snowflake centred and drops only text when the group cannot fit', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),nil,{output_strip=false})
  local flakes={};local snowflake=v.snowflake
  v.snowflake=function(self,X2,Y2,r,c) flakes[#flakes+1]={X2,Y2,r};return snowflake(self,X2,Y2,r,c) end
  for _,scale in ipairs({1,2}) do
    g.ext_retina=scale;g.w=120*scale;g.h=800*scale;v:frame()
    g.measurestr=function(text) return #text*5*scale,10*scale end
    for _,frozen in ipairs({0,1,2}) do
      local s=v.snapshot;s.freeze=frozen
      for _,width in ipairs({20,40,80}) do
        flakes={};g.calls={};v.hits={};v.ox=0
        local hit=v:freeze_button(s,0,20,width,17)
        eq(#flakes,1);eq(hit.w,width);assert(hit.action and hit.menu)
        local label
        for _,c in ipairs(g.calls) do if c[1]=='drawstr' and c[2]~='F' then label=c[2] end end
        if width==20 then
          assert(label==nil or label=='','tiny Freeze draws no abbreviated word')
          assert(math.abs(flakes[1][1]/2-width*scale/2)<=.5,'icon-only group is centred without a trailing label gap')
        elseif width==40 then eq(label,'Frz')
        else eq(label,frozen==0 and 'Freeze' or frozen==1 and 'Frozen' or 'Frozen x2') end
      end
    end
  end
end)

test('Freeze button: styling, left click (stereo / Smart-freeze / fallback / unfreeze), right-click menu and remembered option', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local home=THEME_HOME
  local env={cache=h.cache..'/freezec',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}
  local theme=assert(Theme.resolve(home..'Default_7.0.ReaperThemeZip',env))
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
  local flakes=0;local snowflake=v.snowflake
  v.snowflake=function(self,...) flakes=flakes+1;return snowflake(self,...) end
  local function at(w,hgt) flakes=0;g.ext_retina=2;g.w=w*2;g.h=hgt*2;g.calls={};g.mouse_x,g.mouse_y,g.mouse_cap=0,0,0;v:frame() end
  local function press(id,cap) local hit=assert(v.hits[id],id);g.mouse_x=(hit.x+hit.w/2)*v.scale;g.mouse_y=(hit.y+hit.h/2)*v.scale;g.mouse_cap=cap;v:frame();g.mouse_cap=0;v:frame() end
  local function drawn(text) for _,c in ipairs(g.calls) do if c[1]=='drawstr' and c[2]==text then return true end end return false end
  local function icy() for _,c in ipairs(g.calls) do if c[1]=='set' and math.abs(c[2]*255-62)<.6 and math.abs(c[3]*255-138)<.6 and math.abs(c[4]*255-196)<.6 then return true end end return false end
  local function pick(label) local n=0
    for part in (g.menus[#g.menus]..'|'):gmatch('([^|]*)|') do if part~='' and part:sub(1,1)~='>' then n=n+1;if part:gsub('^[<!#]+','')==label then return n end end end
    error('no menu entry '..label) end
  local function has(label) for part in (g.menus[#g.menus]..'|'):gmatch('([^|]*)|') do if part:gsub('^[<!#]+','')==label then return part end end end
  -- Unfrozen: a dark pill labelled Freeze; frozen: icy blue "Frozen" (x2 when it holds two freezes and the width fits)
  at(188,800);assert(drawn('Freeze'));assert(not icy());assert(not drawn('Frozen'))
  h.a.values.I_FREEZECOUNT=1;at(188,800);assert(drawn('Frozen'));assert(icy())
  h.a.values.I_FREEZECOUNT=2;at(188,800);assert(drawn('Frozen x2') or drawn('Frozen'));assert(icy())
  h.a.values.I_FREEZECOUNT=1;at(86,340);assert(icy());assert(drawn('Frozen') or drawn('Frz'));eq(flakes,1)
  h.a.values.I_FREEZECOUNT=0;at(86,340);assert(drawn('Freeze') or drawn('Frz'));assert(not icy());eq(flakes,1)
  -- Left click: stereo freeze by default, never touching selection, undo or the project directly
  at(120,800);h.commands={};press('freeze',1);eq(h.commands[1],41223);eq(#h.commands,1);eq(h.selected,h.a);eq(#h.writes,0);eq(#h.undos,0)
  -- Frozen: a left click unfreezes
  h.a.values.I_FREEZECOUNT=1;at(120,800);h.commands={};press('freeze',1);eq(h.commands[1],41644);eq(#h.commands,1)
  -- Smart-freeze preferred and installed: its action; not installed: a stereo freeze and a brief note
  h.a.values.I_FREEZECOUNT=0;v.options.smart_freeze=true;ftc_host(h);at(120,800);h.commands={};press('freeze',1);eq(h.commands[1],55001)
  h.a.values.I_FREEZECOUNT=1;at(120,800);h.commands={};press('freeze',1);eq(h.commands[1],41644) -- frozen still unfreezes
  h.a.values.I_FREEZECOUNT=0;ftc_host(h,{none=true});v.root.notice=nil;at(120,800);h.commands={};press('freeze',1)
  eq(h.commands[1],41223);assert(v.root.notice and v.root.notice.text:find('Smart%-freeze'),'a note tells the user it fell back')
  v.options.smart_freeze=false
  -- Right click: menu lists every choice, Smart-freeze greyed without FTC, Unfreeze greyed until frozen, checkbox for the remembered option
  at(120,800);g.menu=0;press('freeze',2);local m=g.menus[#g.menus]
  for _,l in ipairs({'Freeze track to stereo','Freeze track to mono','Freeze track to multichannel','Smart-freeze track (FTC)','Unfreeze track','Use FTC Smart-freeze by default'}) do assert(has(l),l) end
  assert(g.menus[#g.menus]:find('#Smart-freeze track (FTC)',1,true),'greyed without FTC')
  assert(g.menus[#g.menus]:find('#Unfreeze track',1,true),'greyed while not frozen');assert(not g.menus[#g.menus]:find('Smart-freeze settings...',1,true))
  assert(not g.menus[#g.menus]:find('!Use FTC Smart-freeze by default',1,true))
  g.menu=pick('Freeze track to mono');press('freeze',2);eq(h.commands[#h.commands],40901)
  g.menu=pick('Freeze track to multichannel');press('freeze',2);eq(h.commands[#h.commands],40877)
  g.menu=pick('Freeze track to stereo');press('freeze',2);eq(h.commands[#h.commands],41223)
  ftc_host(h);h.a.values.I_FREEZECOUNT=1;at(120,800);g.menu=0;press('freeze',2)
  assert(not g.menus[#g.menus]:find('#Smart-freeze track (FTC)',1,true) and has('Smart-freeze track (FTC)'));assert(has('Smart-freeze settings...'))
  assert(not g.menus[#g.menus]:find('#Unfreeze track',1,true) and has('Unfreeze track'))
  g.menu=pick('Smart-freeze track (FTC)');press('freeze',2);eq(h.commands[#h.commands],55001)
  g.menu=pick('Smart-freeze settings...');press('freeze',2);eq(h.commands[#h.commands],55002)
  g.menu=pick('Unfreeze track');press('freeze',2);eq(h.commands[#h.commands],41644)
  -- Without the app's callback the option still toggles on the view; with it, it persists (below)
  g.menu=pick('Use FTC Smart-freeze by default');press('freeze',2);eq(v.options.smart_freeze,true)
  g.menu=0;press('freeze',2);assert(g.menus[#g.menus]:find('!Use FTC Smart-freeze by default',1,true))
  -- Stale target: the selection moved but the frame did not run yet: nothing is sent
  h.a.values.I_FREEZECOUNT=0;at(120,800);local hit=v.hits.freeze;h.selected=h.b;h.commands={};hit.action(1);eq(#h.commands,0)
  g.menu=pick('Use FTC Smart-freeze by default');hit.menu();eq(#h.commands,0)
  h.selected=h.a;eq(#h.writes,0)
end)

test('Freeze: Smart-freeze choice is remembered in ExtState, shown in the Inspector menu, and restored on startup', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local App=dofile('inspector/app.lua');ftc_host(h);h.theme_file=REAPERTIPS
  local app=App.new(h,g);assert(app:start())
  eq(app.view.options.smart_freeze,false);eq(h.ext['JustTheStrip/smart_freeze'],nil)
  g.menu=0;app:menu();assert(g.menus[#g.menus]:find('|Use FTC Smart-freeze|Use custom FX browser|Choose browser action...|Use script toggle as running/closed (optional)|Show last selected track when none is selected|Escape closes Just the Strip|Edit all selected tracks together|Close Just the Strip',1,true),'unchecked entry in the Inspector menu')
  g.menu=8;app:menu();eq(app.view.options.smart_freeze,true);eq(h.ext['JustTheStrip/smart_freeze'],'1')
  g.menu=0;app:menu();assert(g.menus[#g.menus]:find('|!Use FTC Smart-freeze|Use custom FX browser',1,true),'checked entry')
  g.menu=15;app:menu();assert(app.closed,'Close Just the Strip is entry 15')
  -- restart: loaded from ExtState; the button's own menu toggles it back through the app's callback
  local again=App.new(h,g);assert(again:start());eq(again.view.options.smart_freeze,true)
  again.view.options.set_smart_freeze(false);eq(again.view.options.smart_freeze,false);eq(h.ext['JustTheStrip/smart_freeze'],'0')
  again:stop();local third=App.new(h,g);assert(third:start());eq(third.view.options.smart_freeze,false)
  -- through the real hit: right-click the button, tick the checkbox
  third:frame();g.ext_retina=2;g.w=2*240;g.h=2*900;third:frame()
  local hit=assert(third.view.hits.freeze);g.mouse_x=(hit.x+hit.w/2)*third.view.scale;g.mouse_y=(hit.y+hit.h/2)*third.view.scale
  g.menu=0;g.mouse_cap=2;third:frame();g.mouse_cap=0;third:frame()
  local n=0;for part in (g.menus[#g.menus]..'|'):gmatch('([^|]*)|') do if part~='' and part:sub(1,1)~='>' then n=n+1 end end
  g.menu=n;g.mouse_cap=2;third:frame();g.mouse_cap=0;third:frame()
  eq(third.view.options.smart_freeze,true);eq(h.ext['JustTheStrip/smart_freeze'],'1')
  third:stop();eq(#h.writes,0);eq(h.selected,h.a)
end)

-- A fake resource folder whose reaper-kb.ini names TK FX Browser and/or its Mini edition (plus TK's helper actions as decoys).
local function tk_host(h,main,mini)
  local dir=h.cache..'/tk-reaper'
  assert(os.execute('mkdir -p "'..dir..'/Scripts/TK Scripts/FX"'))
  local f=assert(io.open(dir..'/reaper-kb.ini','wb'))
  f:write('SCR 4 0 RS91b4ebc04851e852213217e8b9a4691304730009 "Custom: TK_FX_BROWSER_TOGGLE_VISIBILITY.lua" "TK Scripts/FX/TK_FX_BROWSER_TOGGLE_VISIBILITY.lua"\r\n')
  f:write('SCR 4 0 RS4f95a38ae4ed25e12f5e0672dd272ae18c88e6ca "Custom: TK_FX_BROWSER_Mini_TOGGLE_VISIBILITY.lua" "TK Scripts/FX/TK_FX_BROWSER_Mini_TOGGLE_VISIBILITY.lua"\r\n')
  if mini then f:write('SCR 4 0 RS34da29838dc81d4f746fb5d5f78dbcd528fdccd6 "Custom: TK_FX_BROWSER Mini.lua" "TK Scripts/FX/TK_FX_BROWSER Mini.lua"\r\n') end
  if main then f:write('SCR 4 0 RSf7ad518475afabaca1169de44f70a95c8f933ddc "Custom: TK_FX_BROWSER.lua" "TK Scripts/FX/TK_FX_BROWSER.lua"\r\n') end
  f:close()
  h.GetResourcePath=function() return dir end
  local map={['_RSf7ad518475afabaca1169de44f70a95c8f933ddc']=56001,['_RS34da29838dc81d4f746fb5d5f78dbcd528fdccd6']=56002}
  h.NamedCommandLookup=function(name) return map[name] or 0 end
  for _,entry in ipairs({{main,'TK_FX_BROWSER.lua'},{mini,'TK_FX_BROWSER Mini.lua'}}) do
    local path=dir..'/Scripts/TK Scripts/FX/'..entry[2]
    if entry[1] then local script=assert(io.open(path,'wb'));script:write('-- synthetic browser');script:close()
    else os.remove(path) end
  end
end

local function custom_browser_rig(name)
  local h=dofile('tests/synthetic.lua').host()
  local dir=h.cache..'/custom-browser-'..name
  assert(os.execute('mkdir -p "'..dir..'/Scripts"'))
  local path=dir..'/Scripts/Browser.lua'
  local f=assert(io.open(path,'wb'));f:write('error("third-party scripts must not be dofile\'d")');f:close()
  f=assert(io.open(dir..'/reaper-kb.ini','wb'));f:close()
  h.GetResourcePath=function() return dir end
  h.NamedCommandLookup=function() return 0 end
  h.registers={};h.AddRemoveReaScript=function(...)
    h.registers[#h.registers+1]={...};return 57001
  end
  h.touched=h.a;h.commands={}
  local m=dofile('inspector/model.lua').new(h)
  m.custom_fx_browser=true;m.custom_fx_browser_path=path
  return h,m,path,dir
end

test('Custom FX browser: registered main-section exact paths are reused; otherwise register a validated script and launch only its action', function()
  local h,m,path,dir=custom_browser_rig('launch');local s=m:snapshot()
  local f=assert(io.open(dir..'/reaper-kb.ini','wb'))
  f:write('SCR 4 0 RS111 "Custom: Browser.lua" "elsewhere/Browser.lua"\n')
  f:write('SCR 4 32060 RS222 "Custom: Browser.lua" "'..path..'"\n')
  f:write('SCR 4 0 RS333 "Custom: Browser.lua" "Browser.lua"\n');f:close()
  h.NamedCommandLookup=function(name) return ({_RS111=57011,_RS222=57022,_RS333=57033})[name] or 0 end
  assert(m:add_fx(s));eq(h.commands[1],57033);eq(#h.registers,0)
  h.NamedCommandLookup=function() return 0 end;h.commands={}
  assert(m:add_fx(s));eq(h.commands[1],57001);eq(#h.registers,1)
  local reg=h.registers[1];eq(reg[1],true);eq(reg[2],0);eq(reg[3],path);eq(reg[4],true)
  -- The existing action is cached for this exact path, not re-registered on every click.
  assert(m:add_fx(s));eq(#h.registers,1)
  -- Revalidate disk availability before using even a cached action.
  assert(os.remove(path));h.commands={};assert(m:add_fx(s));eq(h.commands[1],40271)
  eq(h.selected,h.a);eq(#h.writes,0)
end)

test('Custom FX browser: generic toggles are ignored by default; optional running feedback avoids rerun and cancels only after seen on then off', function()
  local h,m=custom_browser_rig('toggle');local s=m:snapshot();local state=1
  h.GetToggleCommandStateEx=function(_,cmd) return cmd==57001 and state or 0 end
  assert(m:add_fx(s));eq(#h.commands,1) -- arbitrary action toggles do not establish visibility
  m.custom_fx_browser_toggle=true;h.commands={}
  assert(m:fx_replace_start(s,s.fx[1]));eq(#h.commands,0)
  state=0;assert(not m:poll_replace());eq(m.pending_replace,nil) -- seen on at start, no deferred poll needed
  assert(m:fx_add_at_slot_start(s,3));eq(#h.commands,1)
  assert(not m:poll_add());assert(m.pending_add) -- off before any on is not a close signal
  state=1;assert(not m:poll_add());assert(m.pending_add.seen_open)
  state=0;assert(not m:poll_add());eq(m.pending_add,nil)
  -- Unsupported toggle (-1), missing API, and lost feedback must not be interpreted as a close.
  for _,toggle in ipairs({'unsupported','missing','lost'}) do
    h.GetToggleCommandStateEx=function() return state end
    if toggle=='missing' then h.GetToggleCommandStateEx=nil end
    state=toggle=='lost' and 1 or -1;assert(m:fx_replace_start(s,s.fx[1]))
    state=-1;assert(not m:poll_replace());assert(m.pending_replace)
    h.clock=h.clock+121;assert(not m:poll_replace());eq(m.pending_replace,nil)
  end
  eq(#h.writes,0)
end)

test('Custom FX browser: native fallback and strict target guards never register, launch or select on behalf of another target', function()
  for _,reason in ipairs({'off','missing','invalid-extension','relative','registration-failed','registration-unavailable',
      'output','held','master-selected','stale','foreign-project'}) do
    local h,m,path=custom_browser_rig('guard-'..reason);local s=m:snapshot();local token=s
    h.SetOnlyTrackSelected=function() error('browser must never change selection') end
    if reason=='off' then m.custom_fx_browser=false
    elseif reason=='missing' then assert(os.remove(path))
    elseif reason=='invalid-extension' then m.custom_fx_browser_path=path..'.txt'
    elseif reason=='relative' then m.custom_fx_browser_path='Browser.lua'
    elseif reason=='registration-failed' then h.AddRemoveReaScript=function() return 0 end
    elseif reason=='registration-unavailable' then h.AddRemoveReaScript=nil
    elseif reason=='output' then token=m:output_snapshot(s,h.master);h.touched=h.master
    elseif reason=='held' then m.keep_last=true;h.selected=nil;token=m:snapshot()
    elseif reason=='master-selected' then h.IsTrackSelected=function(t) return t==h.master end
    elseif reason=='stale' then h.selected=h.b
    elseif reason=='foreign-project' then h.project={} end
    local ok,why=m:add_fx(token)
    if reason=='stale' or reason=='foreign-project' then assert(not ok);eq(#h.commands,0)
    else assert(ok);eq(why,nil);eq(h.commands[1],40271) end
    eq(#h.registers,0);eq(#h.writes,0);eq(#h.undos,0)
  end
  local h,m,path,dir=custom_browser_rig('extensions')
  for _,ext in ipairs({'lua','LUA','eel','py'}) do
    local p=dir..'/Scripts/Allowed.'..ext;local f=assert(io.open(p,'wb'));f:close()
    assert(m:browser_script_valid(p),ext)
  end
  assert(os.execute('mkdir -p "'..dir..'/Directory.lua"'))
  for _,p in ipairs({false,123,'',dir..'/Directory.lua',path..'\0',path..'\n',path..'.js'}) do
    assert(not m:browser_script_valid(p),tostring(p))
  end
end)

test('Custom FX browser: asynchronous add and replace cancel on target/project/token/path changes and deadlines starting at zero', function()
  for _,operation in ipairs({'add','replace'}) do
    for _,reason in ipairs({'selected','project','invalid','epoch','target','timeout','removed','path','disabled'}) do
      local h,m,path=custom_browser_rig(operation..'-'..reason);h.clock=0
      local s=m:snapshot();local key=operation=='add' and 'pending_add' or 'pending_replace'
      local function poll() if operation=='add' then return m:poll_add() else return m:poll_replace() end end
      if operation=='add' then assert(m:fx_add_at_slot_start(s,3)) else assert(m:fx_replace_start(s,s.fx[1])) end
      assert(m[key]);eq(m[key].started,0)
      if reason=='selected' then h.selected=h.b
      elseif reason=='project' then h.project={}
      elseif reason=='invalid' then h.a.valid=false
      elseif reason=='epoch' then h.selected=h.b;m:context();h.selected=h.a
      elseif reason=='target' then h.IsTrackSelected=function(t) return t==h.master end
      elseif reason=='timeout' then h.clock=121
      elseif reason=='removed' then assert(os.remove(path))
      elseif reason=='path' then m.custom_fx_browser_path=path..'.other.lua'
      elseif reason=='disabled' then m.custom_fx_browser=false end
      h.fx[#h.fx+1]={guid='{LATE}',name='Unrelated addition',enabled=true}
      assert(not poll(),operation..' '..reason);eq(m[key],nil);eq(#h.writes,0);eq(#h.undos,0)
    end
  end
end)

test('Custom FX browser: track monitoring handles synchronous and deferred script additions for Add-at-slot and Replace', function()
  for _,operation in ipairs({'add','replace'}) do
    for _,synchronous in ipairs({false,true}) do
      local h,m=custom_browser_rig(operation..'-success-'..tostring(synchronous));local s=m:snapshot()
      local function append() h.fx[#h.fx+1]={guid='{CUSTOMNEW}',name='New',enabled=true,slot=9} end
      h.TrackFX_CopyToTrack=function(st,si,dt,di,move)
        eq(st,dt);assert(move);local fx=table.remove(h.fx,si+1);table.insert(h.fx,di+1,fx)
        h.writes[#h.writes+1]={'fxcopy'}
      end
      h.GetToggleCommandStateEx=function(_,cmd) return cmd==40147 and 1 or -1 end
      h.TrackFX_GetNamedConfigParm=function(_,i,key) assert(key=='chain_index_to_slot');return true,tostring(h.fx[i+1].slot or 0) end
      h.TrackFX_SetNamedConfigParm=function(_,i,key,value) eq(key,'slot_hint');h.fx[i+1].slot=tonumber(value);return true end
      local dispatch=h.Main_OnCommandEx
      h.Main_OnCommandEx=function(...) dispatch(...);if synchronous then append() end end
      if operation=='add' then assert(m:fx_add_at_slot_start(s,3)) else assert(m:fx_replace_start(s,s.fx[1])) end
      if not synchronous then append() end
      assert(operation=='add' and m:poll_add() or m:poll_replace())
      if operation=='add' then eq(#h.fx,2);eq(h.fx[2].guid,'{CUSTOMNEW}');eq(h.fx[2].slot,3)
      else eq(#h.fx,1);eq(h.fx[1].guid,'{CUSTOMNEW}');eq(h.fx[1].slot,0) end
      eq(h.selected,h.a);eq(h.open,0);eq(#h.undos,1)
    end
  end
end)

test('Custom FX browser: Replace identifies the new GUID even when a script inserts before the original FX', function()
  local h,m=custom_browser_rig('replace-insert');local s=m:snapshot()
  assert(m:fx_replace_start(s,s.fx[1]))
  table.insert(h.fx,1,{guid='{INSERTED}',name='New',enabled=true})
  local copied
  h.TrackFX_CopyToTrack=function(_,i) copied=h.fx[i+1].guid end
  assert(m:poll_replace());eq(copied,'{INSERTED}')
  eq(#h.fx,1);eq(h.fx[1].guid,'{INSERTED}')
end)

test('TK FX Browser: Add FX and Replace FX use the chosen edition (start or show), else REAPER\'s browser; pending work ends when it is hidden', function()
  local h=dofile('tests/synthetic.lua').host();local Model=dofile('inspector/model.lua');local m=Model.new(h)
  tk_host(h,true,true);h.touched=h.a
  assert(m:tk_script_path('main') and m:tk_script_path('mini') and not m:tk_script_path('other'))
  local s=m:snapshot()
  -- Option off: REAPER's browser, and TK's state is never written
  h.commands={};local ok,why=m:add_fx(s);assert(ok);eq(why,nil);eq(h.commands[1],40271);eq(h.ext['TK_FX_BROWSER/visibility'],nil)
  -- Main chosen, not running (a stale saved "running" flag without a fresh heartbeat does not count): its action starts it
  m.custom_fx_browser=true;m.custom_fx_browser_path=m:tk_script_path('main');h.ext['TK_FX_BROWSER/running']='true';h.ext['TK_FX_BROWSER/heartbeat']=tostring(h.clock-60)
  h.commands={};ok,why=m:add_fx(s);assert(ok);eq(why,'main');eq(#h.commands,1);eq(h.commands[1],56001);eq(h.ext['TK_FX_BROWSER/visibility'],'visible')
  -- Mini chosen, running and hidden: shown through its flag, no action run, and the main edition is left alone
  m.custom_fx_browser_path=m:tk_script_path('mini');h.ext['TK_FX_BROWSER/visibility']='hidden'
  h.ext['TK_FX_BROWSER_MINI/running']='true';h.ext['TK_FX_BROWSER_MINI/heartbeat']=tostring(h.clock);h.ext['TK_FX_BROWSER_MINI/visibility']='hidden'
  h.commands={};ok,why=m:add_fx(s);assert(ok);eq(why,'mini');eq(#h.commands,0)
  eq(h.ext['TK_FX_BROWSER_MINI/visibility'],'visible');eq(h.ext['TK_FX_BROWSER/visibility'],'hidden')
  -- Replace FX: the plug-in TK's browser appends takes the old one's place
  local fx=s.fx[1];h.writes={};assert(m:fx_replace_start(s,fx));eq(m.pending_replace.tk,'mini');eq(#h.commands,0)
  assert(not m:poll_replace());assert(m.pending_replace.seen_open)
  h.fx[#h.fx+1]={guid='{TKNEW}',name='VST3: New',enabled=true};assert(m:poll_replace());eq(m.pending_replace,nil)
  eq(h.writes[1][1],'fxcopy');eq(h.writes[2][4],'delete')
  -- Replace FX abandoned: hiding the browser ends the wait, so a plug-in added later replaces nothing
  h.fx={{guid='{FX1}',name='VSTi: Synth',enabled=true}};s=m:snapshot();assert(m:fx_replace_start(s,s.fx[1]));m:poll_replace()
  h.ext['TK_FX_BROWSER_MINI/visibility']='hidden';m:poll_replace();eq(m.pending_replace,nil)
  -- Not this track (TK adds to the first selected track), or the chosen edition is not installed: REAPER's browser
  local out=m:output_snapshot(s,h.master);h.touched=h.master;h.commands={};ok,why=m:add_fx(out);assert(ok);eq(why,nil);eq(h.commands[1],40271)
  eq(h.ext['TK_FX_BROWSER_MINI/visibility'],'hidden')
  tk_host(h,true,false);h.ext['TK_FX_BROWSER_MINI/running']='false';h.touched=h.a
  h.commands={};ok,why=m:add_fx(s);assert(ok);eq(why,nil);eq(h.commands[1],40271)
end)

-- Documented native action APIs, with session-local numeric IDs and stable named IDs.
local function action_host(h)
  h.actions={ [57001]={id='_RSabc123',name='Custom: Browser | show'}, [40271]={name='Track: Insert FX'} }
  h.NamedCommandLookup=function(id) for cmd,a in pairs(h.actions) do if a.id==id then return cmd end end;return 0 end
  h.ReverseNamedCommandLookup=function(cmd) local a=h.actions[cmd];return a and a.id and a.id:sub(2) or '' end
  h.SectionFromUniqueID=function(section) eq(section,0);return 'main-section' end
  h.kbd_getTextFromCmd=function(cmd,section) eq(section,'main-section');return h.actions[cmd] and h.actions[cmd].name or '' end
  h.prompts={};h.prompt_result=0
  h.PromptForAction=function(mode,init,section)
    eq(section,0);h.prompts[#h.prompts+1]={mode,init,section}
    if mode==0 then return h.prompt_result end
    return 0
  end
end

test('Custom FX browser: native picker is nonblocking, never executes, and preserves cancellation and unrelated settings', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  action_host(h);h.theme_file=REAPERTIPS
  local App=dofile('inspector/app.lua')
  local app=App.new(h,g);assert(app:start());eq(app.view.model.custom_fx_browser,false)
  g.menu=0;app:menu();assert(g.menus[#g.menus]:find('|Use custom FX browser|Choose browser action...',1,true))
  g.menu=10;app:menu();app:menu();eq(#h.prompts,1);eq(h.prompts[1][1],1);eq(h.prompts[1][2],0)
  app:frame();eq(h.prompts[2][1],0);eq(app.view.model.custom_fx_browser,false)
  h.prompt_result=57001;app:frame();eq(h.prompts[4][1],-1)
  eq(app.view.model.custom_fx_browser_action,'_RSabc123');eq(app.view.model.custom_fx_browser,true)
  eq(h.ext['JustTheStrip/custom_fx_browser_action'],'_RSabc123');eq(h.ext['JustTheStrip/custom_fx_browser'],'1')
  assert(not h.commands);eq(#h.writes,0);eq(#h.undos,0)
  g.menu=0;app:menu();assert(g.menus[#g.menus]:find('Custom: Browser / show',1,true),'name cannot inject menu entries')
  g.menu=11;app:menu();eq(app.view.model.custom_fx_browser_toggle,true)
  g.menu=10;app:menu();eq(h.prompts[#h.prompts][2],57001)
  h.prompt_result=-1;app:frame();eq(h.prompts[#h.prompts][1],-1)
  eq(app.view.model.custom_fx_browser_action,'_RSabc123');eq(app.view.model.custom_fx_browser_toggle,true)
  g.menu=9;app:menu();eq(app.view.model.custom_fx_browser,false)
  g.menu=8;app:menu();eq(app.view.options.smart_freeze,true)
  app:stop()
  h.actions[59001]=h.actions[57001];h.actions[57001]=nil -- next session assigned a different numeric ID
  local again=App.new(h,g);assert(again:start())
  eq(again.view.model.custom_fx_browser,false);eq(again.view.model.custom_fx_browser_action,'_RSabc123');eq(again.view.model.custom_fx_browser_toggle,true)
  g.menu=10;again:menu();eq(h.prompts[#h.prompts][2],59001);h.prompt_result=40271;again:frame()
  eq(again.view.model.custom_fx_browser_action,'40271');eq(again.view.model.custom_fx_browser_toggle,false)
  eq(h.ext['JustTheStrip/custom_fx_browser_toggle'],'0');again:stop()
end)

test('Browser actions: stable named IDs survive numeric reassignment; built-ins stay numeric and malformed or deleted actions fall back', function()
  local fake=dofile('tests/synthetic.lua');local h=fake.host();action_host(h);h.touched=h.a
  local m=dofile('inspector/model.lua').new(h);local s=m:snapshot()
  eq(m:action_identity(57001).id,'_RSabc123');eq(m:action_identity(40271).id,'40271')
  h.actions[59001]=h.actions[57001];h.actions[57001]=nil
  eq(m:resolve_browser_action('_RSabc123').command,59001)
  h.AddRemoveReaScript=function() error('action choices must never register scripts') end
  m.custom_fx_browser=true;m.custom_fx_browser_action='_RSabc123'
  assert(m:add_fx(s));eq(h.commands[1],59001)
  m.custom_fx_browser_action='40271';assert(m:add_fx(s));eq(h.commands[2],40271)
  h.actions[59002]={id='_S&M_SHOWFXCHAIN',name='SWS/S&M: Show FX chain'}
  eq(m:action_identity(59002).id,'_S&M_SHOWFXCHAIN')
  eq(m:resolve_browser_action('_S&M_SHOWFXCHAIN').command,59002)
  for _,id in ipairs({false,123,{},'', '0','-1','1.5','nan','1e5',' 40271','040271','2147483648',
      '99999999999999999999999999999999999999999','_','_RSabc123\n','_bad name','57001','59001','_deleted'}) do
    eq(m:resolve_browser_action(id),nil,tostring(id))
  end
  for _,cmd in ipairs({false,'40271',{},0,-1,1.5,math.huge,0/0,2147483648}) do eq(m:action_identity(cmd),nil) end
  for _,change in ipairs({'deleted','no-name','bad-name','no-section','no-reverse','no-named','no-text'}) do
    action_host(h);m.custom_fx_browser_action='_RSabc123';h.commands={}
    if change=='deleted' then h.actions[57001]=nil
    elseif change=='no-name' then h.actions[57001].name=''
    elseif change=='bad-name' then h.actions[57001].name='Bad\nname'
    elseif change=='no-section' then h.SectionFromUniqueID=function() return nil end
    elseif change=='no-reverse' then h.ReverseNamedCommandLookup=nil
    elseif change=='no-named' then h.NamedCommandLookup=nil
    elseif change=='no-text' then h.kbd_getTextFromCmd=nil end
    assert(m:add_fx(s));eq(h.commands[1],40271);eq(m.custom_fx_browser_action,'_RSabc123')
  end
  eq(#h.writes,0);eq(#h.undos,0)
end)

test('Browser picker: cancellation, stop, window close, lost ownership and errors release exactly one owned session', function()
  local fake=dofile('tests/synthetic.lua');local App=dofile('inspector/app.lua')
  for _,reason in ipairs({'cancel','stop','window','escape','external-stop','ownership','begin-error','poll-error','frame-error','finish-error'}) do
    local h,g=fake.host(),fake.gfx();action_host(h)
    h.ext['JustTheStrip/custom_fx_browser_action']='40271';h.ext['JustTheStrip/custom_fx_browser']='0'
    local native=h.PromptForAction
    h.PromptForAction=function(mode,...)
      local result=native(mode,...)
      if (mode==1 and reason=='begin-error') or (mode==0 and reason=='poll-error') or (mode==-1 and reason=='finish-error') then error(reason) end
      return result
    end
    local app=App.new(h,g);assert(app:start());app:choose_browser_action()
    if reason=='cancel' then h.prompt_result=-1;app:frame()
    elseif reason=='stop' then app:stop()
    elseif reason=='finish-error' then h.prompt_result=57001;app:frame();app:choose_browser_action()
    elseif reason=='window' then g.key=-1;app:frame()
    elseif reason=='escape' then app.escape_closes=true;g.key=27;app:frame()
    elseif reason=='external-stop' then h.ext['JustTheStrip/stop']=app.owner;app:frame()
    elseif reason=='ownership' then h.ext['JustTheStrip/owner']='foreign';app:frame();eq(h.ext['JustTheStrip/owner'],'foreign')
    elseif reason=='poll-error' then app:frame()
    elseif reason=='frame-error' then
      app.view.frame=function() error('frame error') end
      app.start=function() return true end;app:run();h.frames[#h.frames]()
    end
    app:stop();app:stop();h.exit()
    local begin,finish=0,0
    for _,call in ipairs(h.prompts) do if call[1]==1 then begin=begin+1 elseif call[1]==-1 then finish=finish+1 end end
    eq(begin,1);eq(finish,1);eq(app.browser_picker,nil)
    eq(h.ext['JustTheStrip/custom_fx_browser_action'],'40271');eq(h.ext['JustTheStrip/custom_fx_browser'],'0')
    assert(not h.commands);eq(#h.writes,0)
  end
  for _,missing in ipairs({'PromptForAction','ReverseNamedCommandLookup','NamedCommandLookup','SectionFromUniqueID','kbd_getTextFromCmd'}) do
    local h,g=fake.host(),fake.gfx();action_host(h);h[missing]=nil
    local app=App.new(h,g);assert(app:start());app:choose_browser_action();eq(#h.prompts,0)
    eq(app.view.model.custom_fx_browser,false);assert(app.view.options.status~='');app:stop()
  end
end)

test('Browser settings: malformed, unavailable and older saved choices survive restore, unrelated edit and restart without registration', function()
  local fake=dofile('tests/synthetic.lua');local App=dofile('inspector/app.lua')
  for _,id in ipairs({'0','-1','1.5',' 40271','2147483648','57001','_RSabc123\n','_deleted'}) do
    local h,g=fake.host(),fake.gfx();action_host(h);h.touched=h.a
    h.ext['JustTheStrip/custom_fx_browser_action']=id;h.ext['JustTheStrip/custom_fx_browser']='1'
    h.ext['JustTheStrip/custom_fx_browser_path']='/retained/missing.lua';h.ext['JustTheStrip/custom_fx_browser_toggle']='1'
    h.AddRemoveReaScript=function() error('malformed state must not register') end
    local app=App.new(h,g);assert(app:start());app:set_smart_freeze(true);g.menu=0;app:menu()
    assert(app.view.model:add_fx(app.view.model:snapshot()));eq(h.commands[1],40271);app:stop()
    local again=App.new(h,g);assert(again:start())
    eq(again.view.model.custom_fx_browser_action,id);eq(again.view.model.custom_fx_browser_path,'/retained/missing.lua')
    eq(again.view.model.custom_fx_browser,true);eq(again.view.model.custom_fx_browser_toggle,true);again:stop()
  end
  for _,result in ipairs({false,'57001',-2,1.5,2147483648,math.huge,0/0,99999}) do
    local h,g=fake.host(),fake.gfx();action_host(h)
    h.ext['JustTheStrip/custom_fx_browser_action']='40271';h.ext['JustTheStrip/custom_fx_browser_toggle']='1'
    local app=App.new(h,g);assert(app:start());app:choose_browser_action();h.prompt_result=result;app:frame()
    eq(app.browser_picker,nil);eq(h.prompts[#h.prompts][1],-1)
    eq(app.view.model.custom_fx_browser_action,'40271');eq(app.view.model.custom_fx_browser,false)
    eq(app.view.model.custom_fx_browser_toggle,true);assert(not h.commands);app:stop()
  end
end)

test('Browser actions: add/replace cancels before late GUID mutation on identity, config, target, token, project, deadline or opted-in close', function()
  local fake=dofile('tests/synthetic.lua')
  for _,operation in ipairs({'add','replace'}) do
    for _,reason in ipairs({'action','command','deleted','path-config','toggle-config','disabled','selected','project','token','timeout','closed'}) do
      local h=fake.host();action_host(h);h.touched=h.a;h.clock=0
      local m=dofile('inspector/model.lua').new(h);m.custom_fx_browser=true;m.custom_fx_browser_action='_RSabc123'
      m.custom_fx_browser_path='';m.custom_fx_browser_toggle=reason=='closed'
      h.GetToggleCommandStateEx=function() return 1 end
      local s=m:snapshot();local key=operation=='add' and 'pending_add' or 'pending_replace'
      if operation=='add' then assert(m:fx_add_at_slot_start(s,4)) else assert(m:fx_replace_start(s,s.fx[1])) end
      if reason=='action' then m.custom_fx_browser_action='40271'
      elseif reason=='command' then h.actions[59001]=h.actions[57001];h.actions[57001]=nil
      elseif reason=='deleted' then h.actions[57001]=nil
      elseif reason=='path-config' then m.custom_fx_browser_path='/new.lua'
      elseif reason=='toggle-config' then m.custom_fx_browser_toggle=true
      elseif reason=='disabled' then m.custom_fx_browser=false
      elseif reason=='selected' then h.selected=h.b
      elseif reason=='project' then h.project={}
      elseif reason=='token' then m.epoch=m.epoch+1
      elseif reason=='timeout' then h.clock=121
      elseif reason=='closed' then
        h.GetToggleCommandStateEx=function() return 0 end
        -- Closure must be observed before this later insertion: insertion plus auto-close between
        -- ticks is also a successful browser result, not evidence of an unrelated addition.
        if operation=='add' then assert(not m:poll_add()) else assert(not m:poll_replace()) end
        eq(m[key],nil)
      end
      h.fx[#h.fx+1]={guid='{LATE}',name='Unrelated addition',enabled=true}
      local result=operation=='add' and m:poll_add() or m:poll_replace()
      assert(not result,operation..' '..reason);eq(m[key],nil);eq(#h.writes,0);eq(#h.undos,0)
    end
  end
end)

local function closing_browser_rig(browser,operation)
  local h=dofile('tests/synthetic.lua').host();local m=dofile('inspector/model.lua').new(h)
  local state=1;h.touched=h.a
  if browser=='generic' then
    action_host(h);m.custom_fx_browser=true;m.custom_fx_browser_action='_RSabc123';m.custom_fx_browser_toggle=true
  elseif browser=='tk' then
    tk_host(h,true,false);m.custom_fx_browser=true;m.custom_fx_browser_path=m:tk_script_path('main')
    h.ext['TK_FX_BROWSER/running']='true';h.ext['TK_FX_BROWSER/heartbeat']=tostring(h.clock)
  end
  h.GetToggleCommandStateEx=function(_,cmd) return cmd==40147 and 1 or state end
  h.TrackFX_GetNamedConfigParm=function(_,i,key) eq(key,'chain_index_to_slot');return true,tostring(h.fx[i+1].slot or 0) end
  h.TrackFX_SetNamedConfigParm=function(_,i,key,value) eq(key,'slot_hint');h.fx[i+1].slot=tonumber(value);return true end
  h.TrackFX_CopyToTrack=function(st,si,dt,di,move)
    eq(st,dt);assert(move);local fx=table.remove(h.fx,si+1);table.insert(h.fx,di+1,fx)
    h.writes[#h.writes+1]={'fxcopy'}
  end
  local s=m:snapshot();local key=operation=='add' and 'pending_add' or 'pending_replace'
  if operation=='add' then assert(m:fx_add_at_slot_start(s,3)) else assert(m:fx_replace_start(s,s.fx[1])) end
  local function poll() if operation=='add' then return m:poll_add() else return m:poll_replace() end end
  assert(not poll());assert(m[key].seen_open)
  local function close() state=0;h.ext['TK_FX_BROWSER/visibility']='hidden' end
  local function insert() table.insert(h.fx,1,{guid='{INSERTED}',name='New',enabled=true,slot=9}) end
  return h,m,key,poll,close,insert
end

test('Browser completion: Add-at-slot and Replace process insertion plus auto-close between ticks for native, optional generic and TK browsers', function()
  for _,browser in ipairs({'native','generic','tk'}) do
    for _,operation in ipairs({'add','replace'}) do
      local h,m,key,poll,close,insert=closing_browser_rig(browser,operation)
      insert();close();assert(poll(),browser..' '..operation);eq(m[key],nil)
      if operation=='add' then eq(#h.fx,2);eq(h.fx[2].guid,'{INSERTED}');eq(h.fx[2].slot,3)
      else eq(#h.fx,1);eq(h.fx[1].guid,'{INSERTED}');eq(h.fx[1].slot,0) end
      eq(#h.undos,1);eq(h.open,0);eq(h.selected,h.a)
    end
  end
end)

test('Browser cancellation: observed close without insertion cancels Add-at-slot and Replace before a later insertion', function()
  for _,browser in ipairs({'native','generic','tk'}) do
    for _,operation in ipairs({'add','replace'}) do
      local h,m,key,poll,close,insert=closing_browser_rig(browser,operation)
      close();assert(not poll());eq(m[key],nil);insert();assert(not poll())
      eq(#h.fx,2);eq(h.fx[1].guid,'{INSERTED}');eq(h.fx[1].slot,9)
      eq(h.fx[2].guid,'{FX1}');eq(#h.writes,0);eq(#h.undos,0)
    end
  end
end)

test('Browser picker to registered action: synchronous and non-tail insertions preserve GUID-based Add-at-slot and Replace', function()
  local fake=dofile('tests/synthetic.lua');local App=dofile('inspector/app.lua')
  for _,operation in ipairs({'add','replace'}) do
    for _,synchronous in ipairs({false,true}) do
      local h,_,path,dir=custom_browser_rig('picker-'..operation..tostring(synchronous));local g=fake.gfx()
      local f=assert(io.open(dir..'/reaper-kb.ini','wb'))
      f:write('SCR 4 0 RSabc123 "Custom: Browser.lua" "'..path..'"\n');f:close()
      action_host(h);h.AddRemoveReaScript=function() error('native chooser must not register') end
      local app=App.new(h,g);assert(app:start());app:choose_browser_action();h.prompt_result=57001;app:frame()
      eq(#h.commands,0);local m=app.view.model;eq(m.custom_fx_browser_toggle,false)
      local s=m:snapshot();local function insert() table.insert(h.fx,1,{guid='{INSERTED}',name='New',enabled=true,slot=9}) end
      h.TrackFX_CopyToTrack=function(st,si,dt,di,move)
        eq(st,dt);assert(move);local fx=table.remove(h.fx,si+1);table.insert(h.fx,di+1,fx)
        h.writes[#h.writes+1]={'fxcopy'}
      end
      h.GetToggleCommandStateEx=function(_,cmd) return cmd==40147 and 1 or 0 end
      h.TrackFX_GetNamedConfigParm=function(_,i,key) eq(key,'chain_index_to_slot');return true,tostring(h.fx[i+1].slot or 0) end
      h.TrackFX_SetNamedConfigParm=function(_,i,key,value) eq(key,'slot_hint');h.fx[i+1].slot=tonumber(value);return true end
      local dispatch=h.Main_OnCommandEx
      h.Main_OnCommandEx=function(...) dispatch(...);if synchronous then insert() end end
      if operation=='add' then assert(m:fx_add_at_slot_start(s,3)) else assert(m:fx_replace_start(s,s.fx[1])) end
      if not synchronous then insert() end
      if operation=='add' then
        assert(m:poll_add());eq(#h.fx,2);eq(h.fx[2].guid,'{INSERTED}');eq(h.fx[2].slot,3)
      else assert(m:poll_replace());eq(#h.fx,1);eq(h.fx[1].guid,'{INSERTED}');eq(h.fx[1].slot,0) end
      eq(h.commands[1],57001);eq(#h.commands,1);eq(#h.undos,1);eq(h.open,0);eq(h.selected,h.a);app:stop()
    end
  end
end)

test('Browser action migration: exact registered legacy path and both TK editions retain enablement and feedback without startup registration', function()
  local fake=dofile('tests/synthetic.lua');local App=dofile('inspector/app.lua')
  for _,which in ipairs({'custom','main','mini'}) do
    for _,enabled in ipairs({'0','1'}) do
      local h,g=fake.host(),fake.gfx();local path,dir,id,cmd
      if which=='custom' then
        local m;h,m,path,dir=custom_browser_rig('migration-'..enabled)
        id='_RSabc123';cmd=57001
        local f=assert(io.open(dir..'/reaper-kb.ini','wb'))
        f:write('SCR 4 0 RSaaa "Custom: Browser.lua" "Other/Browser.lua"\n')
        f:write('SCR 4 32060 RSbbb "Custom: Browser.lua" "'..path..'"\n')
        f:write('SCR 4 0 RSabc123 "Custom: Browser.lua" "'..path..'"\n');f:close()
      else
        tk_host(h,true,true)
        local m=dofile('inspector/model.lua').new(h);path=m:tk_script_path(which)
        cmd=which=='main' and 56001 or 56002
        id=which=='main' and '_RSf7ad518475afabaca1169de44f70a95c8f933ddc' or '_RS34da29838dc81d4f746fb5d5f78dbcd528fdccd6'
        h.ext['JustTheStrip/tk_fx_browser']=which
      end
      action_host(h);h.actions={[cmd]={id=id,name='User-renamed browser'}}
      h.AddRemoveReaScript=function() error('migration must not register') end
      if which=='custom' or enabled=='0' then
        h.ext['JustTheStrip/custom_fx_browser_path']=path;h.ext['JustTheStrip/custom_fx_browser']=enabled
      end
      h.ext['JustTheStrip/custom_fx_browser_toggle']='1'
      local app=App.new(h,g);assert(app:start());local m=app.view.model
      eq(m.custom_fx_browser_action,id);eq(m.custom_fx_browser_path,path)
      eq(m.custom_fx_browser,enabled=='1');eq(m.custom_fx_browser_toggle,true)
      eq(h.ext['JustTheStrip/custom_fx_browser_action_migrated'],'1');assert(not h.commands or #h.commands==0)
      app:set_smart_freeze(true);app:stop()
      local again=App.new(h,g);assert(again:start());eq(again.view.model.custom_fx_browser_action,id)
      eq(again.view.model.custom_fx_browser,enabled=='1');eq(again.view.model.custom_fx_browser_toggle,true)
      h.touched=h.a;h.commands={};local s=again.view.model:snapshot()
      assert(again.view.model:add_fx(s));eq(h.commands[1],enabled=='1' and cmd or 40271)
      again:stop()
      -- The one-time marker prevents an old path/edition from repopulating a deliberately cleared action.
      h.ext['JustTheStrip/custom_fx_browser_action']='';h.ext['JustTheStrip/custom_fx_browser']='0'
      local third=App.new(h,g);assert(third:start());eq(third.view.model.custom_fx_browser_action,'');third:stop()
    end
  end
  -- A legacy path with no registration remains intact and may register only on explicit browser use.
  local h,m,path=custom_browser_rig('unregistered-migration');local g=fake.gfx();action_host(h);h.actions={}
  h.ext['JustTheStrip/custom_fx_browser_path']=path;h.ext['JustTheStrip/custom_fx_browser']='1'
  local app=App.new(h,g);assert(app:start());eq(#h.registers,0);eq(app.view.model.custom_fx_browser_action,'')
  eq(app.view.model.custom_fx_browser_path,path);assert(app.view.model:add_fx(app.view.model:snapshot()))
  eq(#h.registers,1);eq(h.commands[1],57001);app:stop()
end)

test('Browser migration: explicit action wins over stale TK and a foreign-section TK registration is never selected', function()
  local fake=dofile('tests/synthetic.lua');local App=dofile('inspector/app.lua')
  local h,g=fake.host(),fake.gfx();tk_host(h,true,true);action_host(h)
  h.ext['JustTheStrip/custom_fx_browser_action']='_RSabc123';h.ext['JustTheStrip/tk_fx_browser']='main'
  local app=App.new(h,g);assert(app:start())
  eq(app.view.model.custom_fx_browser,false);eq(app.view.model.custom_fx_browser_path,'')
  eq(app.view.model.custom_fx_browser_action,'_RSabc123');app:stop()
  local path=h.GetResourcePath()..'/reaper-kb.ini';local f=assert(io.open(path,'rb'));local kb=f:read('a');f:close()
  f=assert(io.open(path,'wb'));f:write('SCR 4 32060 RSabc "Custom: TK_FX_BROWSER.lua" "Foreign/TK_FX_BROWSER.lua"\n',kb);f:close()
  local m=dofile('inspector/model.lua').new(h)
  eq(m:tk_script_path('main'),h.GetResourcePath()..'/Scripts/TK Scripts/FX/TK_FX_BROWSER.lua')
end)

test('Browser actions: only the actual registered TK script path invokes full/Mini visibility; wrappers and display names stay generic', function()
  local fake=dofile('tests/synthetic.lua')
  for _,which in ipairs({'main','mini'}) do
    local h=fake.host();tk_host(h,true,true)
    local m=dofile('inspector/model.lua').new(h);local path=m:tk_script_path(which)
    local id=which=='main' and '_RSf7ad518475afabaca1169de44f70a95c8f933ddc' or '_RS34da29838dc81d4f746fb5d5f78dbcd528fdccd6'
    local cmd=which=='main' and 56001 or 56002
    action_host(h);h.actions={[cmd]={id=id,name='Renamed'},[57001]={id='_wrapper123',name='TK_FX_BROWSER.lua'}}
    h.AddRemoveReaScript=function() error('new choices never register') end
    m.custom_fx_browser=true;m.custom_fx_browser_action=id;h.touched=h.a;h.commands={}
    local section=which=='main' and 'TK_FX_BROWSER' or 'TK_FX_BROWSER_MINI'
    h.ext[section..'/running']='true';h.ext[section..'/heartbeat']=tostring(h.clock);h.ext[section..'/visibility']='hidden'
    local s=m:snapshot();assert(m:fx_replace_start(s,s.fx[1]));eq(m.pending_replace.tk,which)
    eq(#h.commands,0);eq(h.ext[section..'/visibility'],'visible');assert(not m:poll_replace())
    h.ext[section..'/visibility']='hidden';assert(not m:poll_replace());eq(m.pending_replace,nil)
    m.custom_fx_browser_action='_wrapper123';assert(m:add_fx(s));eq(h.commands[1],57001)
    eq(h.ext[section..'/visibility'],'hidden')
    m.custom_fx_browser_action=id;assert(os.remove(path));h.commands={}
    assert(m:add_fx(s));eq(h.commands[1],40271)
  end
end)

test('Custom FX browser: both legacy TK choices migrate once to a remembered absolute path without reviving disabled choices', function()
  local fake=dofile('tests/synthetic.lua');local App=dofile('inspector/app.lua')
  for _,which in ipairs({'main','mini'}) do
    local h,g=fake.host(),fake.gfx();tk_host(h,true,true);h.theme_file=REAPERTIPS
    h.ext['JustTheStrip/tk_fx_browser']=which
    local app=App.new(h,g);assert(app:start())
    local expected=app.view.model:tk_script_path(which)
    eq(app.view.model.custom_fx_browser_path,expected);eq(app.view.model.custom_fx_browser,true)
    eq(h.ext['JustTheStrip/custom_fx_browser_path'],expected);eq(h.ext['JustTheStrip/custom_fx_browser_migrated'],'1')
    g.menu=9;app:menu();app:stop()
    h.ext['JustTheStrip/tk_fx_browser']=which=='main' and 'mini' or 'main'
    local again=App.new(h,g);assert(again:start());eq(again.view.model.custom_fx_browser,false)
    eq(again.view.model.custom_fx_browser_path,expected);again:stop()
  end
  for _,choice in ipairs({'','bogus','0','main'}) do
    local h,g=fake.host(),fake.gfx();tk_host(h,true,true);h.theme_file=REAPERTIPS
    h.ext['JustTheStrip/tk_fx_browser']=choice
    h.ext['JustTheStrip/migrated_from_reaper_inspector']='1'
    h.ext['ReaperInspector/tk_fx_browser']='mini' -- an old stale saved choice must not return
    if choice=='main' then h.ext['JustTheStrip/custom_fx_browser']='0' end
    local app=App.new(h,g);assert(app:start());eq(app.view.model.custom_fx_browser,false)
    eq(app.view.model.custom_fx_browser_path,'');app:stop()
  end
  -- A retained path/new setting is authoritative even if the old edition is still saved.
  local h,g=fake.host(),fake.gfx();tk_host(h,true,true);h.theme_file=REAPERTIPS
  h.ext['JustTheStrip/tk_fx_browser']='main';h.ext['JustTheStrip/custom_fx_browser_path']='/saved/missing.lua'
  local app=App.new(h,g);assert(app:start());eq(app.view.model.custom_fx_browser,false)
  eq(app.view.model.custom_fx_browser_path,'/saved/missing.lua');app:stop()
  -- A missing old registration keeps the enabled intent, falls back natively, and does not later auto-pick another edition.
  h,g=fake.host(),fake.gfx();tk_host(h,false,false);h.theme_file=REAPERTIPS;h.touched=h.a
  h.ext['JustTheStrip/tk_fx_browser']='mini';app=App.new(h,g);assert(app:start())
  eq(app.view.model.custom_fx_browser,true);eq(app.view.model.custom_fx_browser_path,'')
  h.commands={};assert(app.view.model:add_fx(app.view.model:snapshot()));eq(h.commands[1],40271);app:stop()
  tk_host(h,true,true);app=App.new(h,g);assert(app:start());eq(app.view.model.custom_fx_browser_path,'');app:stop()
end)

test('Custom FX browser: TK full and Mini retain their heartbeat/visibility protocols for pending Add-at-slot and Replace', function()
  for _,which in ipairs({'main','mini'}) do
    for _,operation in ipairs({'add','replace'}) do
      for _,close in ipairs({'hidden','heartbeat'}) do
        local h=dofile('tests/synthetic.lua').host();tk_host(h,true,true)
        local m=dofile('inspector/model.lua').new(h);m.custom_fx_browser=true;m.custom_fx_browser_path=m:tk_script_path(which)
        local section=which=='main' and 'TK_FX_BROWSER' or 'TK_FX_BROWSER_MINI'
        h.ext[section..'/running']='true';h.ext[section..'/heartbeat']=tostring(h.clock);h.ext[section..'/visibility']='hidden'
        local s=m:snapshot();h.commands={}
        if operation=='add' then assert(m:fx_add_at_slot_start(s,4)) else assert(m:fx_replace_start(s,s.fx[1])) end
        eq(#h.commands,0);eq(h.ext[section..'/visibility'],'visible')
        local key=operation=='add' and 'pending_add' or 'pending_replace'
        local function poll() if operation=='add' then return m:poll_add() else return m:poll_replace() end end
        assert(not poll());assert(m[key].seen_open)
        if close=='hidden' then h.ext[section..'/visibility']='hidden' else h.clock=h.clock+3 end
        assert(not poll());eq(m[key],nil)
        h.fx[#h.fx+1]={guid='{LATE}',name='Unrelated',enabled=true};assert(not poll());eq(#h.writes,0)
        -- Even a live heartbeat cannot authorize a removed script path.
        assert(os.remove(m.custom_fx_browser_path));h.touched=h.a;h.commands={}
        h.ext[section..'/heartbeat']=tostring(h.clock);assert(m:add_fx(s));eq(h.commands[1],40271)
      end
    end
  end
end)

-- Pointer-driven rig for the drag tests: a 180 pt panel (inspected strip + output strip), three FX, mouse positions in points.
local function drag_rig(width)
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  h.fx={{guid='{FX1}',name='VST: One',enabled=true},{guid='{FX2}',name='VST: Two',enabled=true},{guid='{FX3}',name='VST: Three',enabled=true}}
  local Theme=dofile('inspector/theme.lua');local m=dofile('inspector/model.lua').new(h)
  local v=strip_view().new(h,g,m,assert(Theme.resolve(REAPERTIPS)))
  g.ext_retina=2;g.w=(width or 180)*2;g.h=1400;v:frame()
  local R={h=h,g=g,v=v,m=m}
  function R.mouse(x,y,cap) g.mouse_x=x*v.scale;g.mouse_y=y*v.scale;g.mouse_cap=cap;v:frame() end
  function R.center(id) local hit=assert(v.hits[id],id);return hit.x+hit.w/2,hit.y+hit.h/2 end
  function R.press(id,cap) local x,y=R.center(id);R.mouse(x,y,1|(cap or 0)) end
  function R.release() R.mouse(g.mouse_x/v.scale,g.mouse_y/v.scale,0) end
  -- the pointer on the boundary above slot `k` of an FX rack (view `box` = v.fx_box or v.out.fx_box), at column of hit `id`
  function R.slot(box,k) return box.y+k*box.row+1 end
  -- numbers of writes and closed undo blocks, to prove nothing happened
  function R.state() return #h.writes,#h.undos end
  function R.drew(name,r,gg,b) -- was a colour set and then a rect drawn?
    for i,c in ipairs(g.calls) do if c[1]=='set' and math.abs(c[2]-r/255)<1e-6 and math.abs(c[3]-gg/255)<1e-6 and math.abs(c[4]-b/255)<1e-6 and g.calls[i+1] and g.calls[i+1][1]==name then return g.calls[i+1] end end
  end
  function R.text(str) for _,c in ipairs(g.calls) do if c[1]=='drawstr' and c[2]==str then return true end end return false end
  return R
end

test('FX drag: reorder up and down within a rack, no-op drops write nothing, nothing happens mid-drag', function()
  local R=drag_rig();local h,g,v=R.h,R.g,R.v
  local box=v.fx_box;assert(box.rows>=4 and box.row>0)
  local x,y=R.center('fx3')
  local w,u=R.state()
  -- up: fx3 (index 2) to the top boundary
  R.press('fx3');R.mouse(x,R.slot(box,0),1);R.mouse(x,R.slot(box,0),1)
  eq(R.state(),w);assert(v.drag and v.drag.moved)                         -- mid-drag: the project is untouched
  R.release();local c=h.writes[#h.writes];eq(c[1],'fxcopy');eq(c[2],h.a);eq(c[3],2);eq(c[4],h.a);eq(c[5],0);eq(c[6],true)
  eq(#h.writes,w+1);eq(#h.undos,u+1);eq(h.undos[#h.undos],'Just the Strip: move FX');eq(h.open,0);eq(v.drag,nil)
  assert(not h.commands);for _,wr in ipairs(h.writes) do assert(wr[1]~='fx','a drag never floats the plug-in') end
  -- down: fx1 (index 0) to the bottom boundary of the three plug-ins lands after them: insertion 3 -> index 2
  w,u=R.state();R.press('fx1');R.mouse(x,R.slot(box,3),1);R.release()
  c=h.writes[#h.writes];eq(c[3],0);eq(c[5],2);eq(c[6],true);eq(#h.undos,u+1)
  -- one step down: slot 2 above fx3 -> index 1
  R.press('fx1');R.mouse(x,R.slot(box,2),1);R.release();c=h.writes[#h.writes];eq(c[3],0);eq(c[5],1)
  -- below the last plug-in (an empty row) still means the end of the list
  R.press('fx2');R.mouse(x,R.slot(box,box.rows-1),1);R.release();c=h.writes[#h.writes];eq(c[3],1);eq(c[5],2)
  -- no-ops: its own top and bottom boundary
  w,u=R.state()
  R.press('fx2');R.mouse(x,R.slot(box,1),1);R.release();eq(R.state(),w)
  R.press('fx2');R.mouse(x,R.slot(box,2),1);R.release();eq(#h.undos,u);eq(#h.writes,w)
  -- dropped off any rack: cancelled
  R.press('fx2');R.mouse(x,box.y+box.h+120,1);R.release();eq(#h.writes,w);eq(#h.undos,u);eq(h.open,0)
end)

test('FX drag: onto the output strip moves, Cmd copies, with insertion line and label while dragging', function()
  local R=drag_rig();local h,g,v=R.h,R.g,R.v
  assert(v.out_snapshot and v.out_snapshot.track==h.master)
  local ob=v.out.fx_box;local ox=select(1,R.center('out:fx1'))
  local x=R.center('fx1')
  -- plain: moves into the master's rack before its second plug-in
  local w,u=R.state()
  R.press('fx1');g.calls={};R.mouse(ox,R.slot(ob,1),1)
  assert(R.drew('rect',90,185,255),'insertion line in the output rack');local ln=R.drew('rect',90,185,255)
  eq(ln[5],4)                                                              -- 2 pt at 2 px/pt
  assert(ln[2]>=(v.out.ox)*2,'the line sits in the output strip');assert(R.text('Move: One'))
  eq(R.state(),w)
  R.release();local c=h.writes[#h.writes];eq(c[1],'fxcopy');eq(c[2],h.a);eq(c[3],0);eq(c[4],h.master);eq(c[5],1);eq(c[6],true)
  eq(h.undos[#h.undos],'Just the Strip: move FX');eq(#h.undos,u+1);eq(h.open,0)
  -- Cmd held: copy to the end of the master rack, labelled so
  R.press('fx2',4);g.calls={};R.mouse(ox,R.slot(ob,ob.rows-1),1|4)
  assert(R.text('+ Copy: Two'));assert(R.drew('rect',90,185,255))
  R.release();c=h.writes[#h.writes];eq(c[3],1);eq(c[4],h.master);eq(c[5],3);eq(c[6],false);eq(h.undos[#h.undos],'Just the Strip: copy FX')
  -- and back from the output strip into the inspected rack
  R.press('out:fx3');R.mouse(x,R.slot(v.fx_box,0),1);R.release()
  c=h.writes[#h.writes];eq(c[2],h.master);eq(c[3],2);eq(c[4],h.a);eq(c[5],0);eq(c[6],true)
  -- the line is gone once the drag ends; idle frames draw none and write nothing
  g.calls={};R.mouse(x,100,0);assert(not R.drew('rect',90,185,255));eq(v.drag,nil)
end)

test('FX drag: stale track, GUID, project or destination cancels cleanly; clicks and modifier clicks still work', function()
  local R=drag_rig();local h,g,v=R.h,R.g,R.v
  local box=v.fx_box;local x=R.center('fx1');local ox=R.center('out:fx1')
  local w,u=R.state()
  -- the plug-in is replaced while it is dragged
  R.press('fx2');R.mouse(x,R.slot(box,0),1);assert(v.drag);h.fx[2].guid='{OTHER}';R.mouse(x,R.slot(box,0)+1,1);eq(v.drag,nil)
  R.release();eq(R.state(),w);h.fx[2].guid='{FX2}'
  -- another track is selected mid-drag
  R.press('fx2');R.mouse(x,R.slot(box,0),1);h.selected=h.b;R.mouse(x,R.slot(box,0),1);eq(v.drag,nil);R.release();eq(R.state(),w)
  h.selected=h.a;R.mouse(0,0,0)
  -- the destination track dies before the drop
  R.press('fx1');R.mouse(ox,R.slot(v.out.fx_box,1),1);h.master.valid=false;R.release();eq(R.state(),w);h.master.valid=true;v:frame()
  -- the model refuses direct stale / foreign / invalid drops without any undo block
  local s=v.snapshot;local fx=s.fx[2];local o=v.out_snapshot
  assert(not R.m:fx_move(s,fx,s,0/0,false));assert(not R.m:fx_move(s,fx,{},0,false));eq(R.state(),w)
  local foreign={};for k,val in pairs(o) do foreign[k]=val end;foreign.project={}
  assert(not R.m:fx_move(s,fx,foreign,0,false));eq(R.state(),w)
  h.fx[2].guid='{OTHER}';assert(not R.m:fx_move(s,fx,s,0,false));h.fx[2].guid='{FX2}';eq(R.state(),w)
  assert(not R.m:fx_move(s,fx,s,1,false));assert(not R.m:fx_move(s,fx,s,2,false));eq(R.state(),w) -- same slot: refused, no empty undo block
  assert(R.m:fx_move(s,fx,s,99,false));local c=h.writes[#h.writes];eq(c[5],2);eq(c[6],true)       -- clamped, then adjusted for its own slot
  assert(R.m:fx_move(s,fx,s,-5,true));c=h.writes[#h.writes];eq(c[5],0);eq(c[6],false)             -- copy on the same track may land anywhere
  assert(R.m:fx_move(s,fx,s,1,true));eq(h.writes[#h.writes][5],1);eq(h.open,0)
  -- clicks that do not travel 4 pt still do what they always did
  w=#h.writes;R.mouse(x,100,0)
  R.press('fx1');R.release();c=h.writes[#h.writes];eq(c[1],'fx');eq(c[4],3);eq(#h.writes,w+1)                   -- float
  R.press('fx1',4);R.release();c=h.writes[#h.writes];eq(c[1],'fx');eq(c[4],1)                                   -- Cmd: chain
  local hit=v.hits.fx1;R.mouse(x,hit.y+hit.h/2,1);R.mouse(x+2,hit.y+hit.h/2+2,1);R.release();eq(h.writes[#h.writes][4],3) -- 2.8 pt jitter is a click
  R.press('fx1',8);R.release();eq(h.fx[1].enabled,false);eq(h.writes[#h.writes][4],'enabled')                    -- Shift: bypass
  R.press('fx1',4|8);R.release();eq(h.fx[1].offline,true)                                                        -- Shift+Cmd: offline
  R.press('fx1',16|8);R.release();eq(h.fx[1].enabled,true)                                                       -- Alt+Shift: slot bypass (toggled again)
  local n=#h.fx;R.press('fx3',16);R.release();eq(#h.fx,n-1)                                                      -- Alt: delete
  -- right-click still opens the menu and cancels any press
  g.menu=0;local menus=#(g.menus or {});R.press('fx1');g.mouse_cap=1|2;v:frame();eq(#g.menus,menus+1);eq(v.drag,nil);R.release()
  eq(h.open,0)
end)

-- Sends: a rig where each send keeps its level, with a hardware output and (optionally) a MIDI output above the track send.
local function send_rig(width)
  local R=drag_rig(width);local h=R.h
  local vol={send=.5,hw=.25}
  h.hw=true
  h.GetTrackNumSends=function(_,cat) if cat==0 then return h.send.present and 1 or 0 elseif cat==1 then return h.hw and 1 or 0 end return 0 end
  h.GetTrackSendInfo_Value=function(_,cat,_,k)
    if k=='P_DESTTRACK' then return h.send.dest elseif k=='B_MUTE' then return h.send.mute end
    if k=='D_VOL' then return cat==1 and vol.hw or vol.send end
    return 0
  end
  h.SetTrackSendInfo_Value=function(t,cat,i,k,val)
    h.writes[#h.writes+1]={'send',t,k,val,cat,i}
    if k=='D_VOL' then if cat==1 then vol.hw=val else vol.send=val end elseif k=='B_MUTE' then h.send.mute=val end
    return true
  end
  R.vol=vol;R.v:frame()
  return R
end

test('continuous strip controls: each multi-frame drag is one undo, including ganged followers and the output strip', function()
  for _,out in ipairs({false,true}) do
    for _,case in ipairs({{'D_VOL',3},{'D_PAN',3},{'D_PAN',5},{'D_WIDTH',5},{'D_DUALPANL',6},{'D_DUALPANR',6}}) do
      local R=drag_rig();local h,v,m=R.h,R.v,R.m;local key,mode=case[1],case[2]
      local t=out and h.master or h.a
      t.values.I_PANMODE=mode;t.values[key]=key=='D_VOL' and 1 or .2
      h.b.values.I_PANMODE=mode;h.b.values[key]=key=='D_VOL' and .5 or -.2
      h.CountSelectedTracks=function() return 2 end
      h.GetSelectedTrack=function(_,i) return i==0 and h.a or h.b end
      m.gang=true;v:frame()
      local hit=assert(v.hits[(out and 'out:' or '')..key]);local x,y=hit.x+hit.w*.25,hit.y+hit.h/2
      if key=='D_VOL' then y=hit.fader_y end
      R.mouse(x,y,0);R.mouse(x,y,1)
      R.mouse(x+4,y+8,1);R.mouse(x+8,y+16,1);R.mouse(x+12,y+24,1)
      eq(#h.undos,0);eq(h.open or 0,0);assert(#h.writes>=3)
      R.release();eq(#h.undos,1);eq(h.undos[1],'Just the Strip: '..key);eq(m.drag_edit,nil)
      if out then eq(h.b.values[key],key=='D_VOL' and .5 or -.2)
      elseif key=='D_VOL' then assert(math.abs(h.b.values[key]-.5*t.values[key])<1e-9)
      else assert(math.abs(h.b.values[key]-(-.2+t.values[key]-.2))<1e-9) end
      -- A separate drag, even of the same control, must not merge with its predecessor.
      h.clock=h.clock+1;R.mouse(x,y,0);R.mouse(x,y,1);R.mouse(x+5,y+10,1);R.release()
      eq(#h.undos,2);eq(m.drag_edit,nil)
    end
  end
end)

test('continuous undo: invalidated targets and right-click finish changed drags exactly once without more writes', function()
  for _,kind in ipairs({'D_PAN','send','hw'}) do
    local cases={'selection','guid','deleted','project','menu'}
    cases[#cases+1]=kind=='D_PAN' and 'mode' or 'route'
    for _,why in ipairs(cases) do
      local R=send_rig();local h,v,m=R.h,R.v,R.m
      h.a.values.I_PANMODE=3;v:frame()
      local id=kind=='D_PAN' and kind or kind=='hw' and 'send1' or 'send2'
      local hit=v.hits[id];local x,y=hit.x+hit.w*.25,hit.y+hit.h/2
      R.mouse(x,y,0);R.mouse(x,y,1);R.mouse(x,y-10,1)
      eq(#h.undos,0);local w=#h.writes
      if why=='selection' then h.selected=h.b
      elseif why=='guid' then h.a.guid='{REPLACED}'
      elseif why=='deleted' then h.a.valid=false
      elseif why=='mode' then h.a.values.I_PANMODE=6
      elseif why=='route' then if kind=='hw' then h.hw=false else h.send.dest=h.master end
      elseif why=='project' then
        local old=h.project;h.project={}
        h.EnumProjects=function(i) if i==-1 or i==0 then return h.project,'' elseif i==1 then return old,'' end end
        h.Undo_OnStateChangeEx2=function(p,label,flags,track)
          eq(p,old);eq(flags,1);eq(track,-1);eq(h.open or 0,0);h.undos[#h.undos+1]=label
        end
      end
      R.mouse(x,y-20,why=='menu' and 3 or 1)
      eq(v.drag,nil);eq(m.drag_edit,nil);eq(#h.undos,1);eq(#h.writes,w);eq(h.open or 0,0)
      R.release();eq(#h.undos,1);eq(#h.writes,w)
    end
  end
end)

test('continuous undo: stationary and clamped drags are empty; typed values, resets and buttons remain separate', function()
  local R=send_rig();local h,v,m=R.h,R.v,R.m
  local hit=v.hits.D_VOL;local x,y=hit.x+hit.w/2,hit.fader_y
  R.mouse(x,y,0);R.mouse(x,y,1);R.mouse(x,y,1);R.release()
  eq(#h.writes,0);eq(#h.undos,0);eq(m.drag_edit,nil)
  for _,kind in ipairs({'D_PAN','D_WIDTH','D_DUALPANL','D_DUALPANR'}) do
    h.a.values.I_PANMODE=kind:find('DUAL') and 6 or 5;v:frame();h.clock=h.clock+1
    hit=v.hits[kind];x,y=hit.x+hit.w*.25,hit.y+hit.h/2
    R.mouse(x,y,0);R.mouse(x,y,1);R.release();eq(#h.undos,0);eq(m.drag_edit,nil)
  end
  R.vol.hw=0;v:frame();x,y=R.center('send1');R.mouse(x,y,0);R.press('send1');R.mouse(x,y+30,1);R.release()
  eq(#h.undos,0);eq(#h.writes,0);eq(m.drag_edit,nil)
  -- An ordinary discrete write interrupts a pending live edit, never becomes part of it.
  h.clock=h.clock+1;h.a.values.I_PANMODE=3;v:frame()
  x,y=R.center('send2');R.mouse(x,y,0);R.press('send2');R.mouse(x,y-10,1)
  local s=m:snapshot();assert(m:toggle(s,'B_MUTE'));eq(#h.undos,2)
  eq(h.undos[1],'Just the Strip: send volume');eq(h.undos[2],'Just the Strip: B_MUTE')
  R.release();eq(#h.undos,2)
  h.GetUserInputs=function() return true,'-6' end
  v:enter_value(m:snapshot(),'D_VOL');eq(#h.undos,3)
  h.clock=h.clock+2;v:frame();hit=v.hits.D_VOL;x,y=hit.x+hit.w/2,hit.fader_y
  R.mouse(x,y,0);R.mouse(x,y,1);R.release();local u=#h.undos
  h.clock=h.clock+.1;R.mouse(x,y,1);R.release();eq(h.a.values.D_VOL,1);eq(#h.undos,u+1)
end)

test('continuous undo: stop, window close, Escape, external stop, atexit and frame errors flush the captured edit', function()
  for _,how in ipairs({'stop','window','escape','external','atexit','ownership','error','theme','dock','gang'}) do
    for _,id in ipairs({'D_PAN','send1'}) do
      local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
      h.a.values.I_PANMODE=3
      local level=.5;local get,set=h.GetTrackSendInfo_Value,h.SetTrackSendInfo_Value
      h.GetTrackSendInfo_Value=function(t,cat,i,k) if k=='D_VOL' then return level end return get(t,cat,i,k) end
      h.SetTrackSendInfo_Value=function(t,cat,i,k,val) if k=='D_VOL' then level=val end return set(t,cat,i,k,val) end
      local app=dofile('inspector/app.lua').new(h,g);app:run();assert(app.view);app:frame()
      local v=app.view;local hit=v.hits[id];local x,y=hit.x+hit.w*.25,hit.y+hit.h/2
      local function mouse(yy,cap) g.mouse_x=x*v.scale;g.mouse_y=yy*v.scale;g.mouse_cap=cap;app:frame() end
      mouse(y,0);mouse(y,1);mouse(y-10,1);assert(v.model.drag_edit);eq(#h.undos,0)
      if how=='stop' then app:stop()
      elseif how=='window' then g.key=-1;app:frame()
      elseif how=='escape' then app.escape_closes=true;g.key=27;app:frame()
      elseif how=='external' then h.ext['JustTheStrip/stop']=app.owner;app:frame()
      elseif how=='atexit' then h.exit()
      elseif how=='ownership' then h.ext['JustTheStrip/owner']='other';app:frame()
      elseif how=='error' then
        v.frame=function() error('synthetic frame error') end
        h.frames[#h.frames]()
      elseif how=='theme' then app:apply(app.theme,app.theme_path)
      elseif how=='dock' then g.menu=1;app:menu()
      elseif how=='gang' then app:set_gang(true) end
      eq(v.model.drag_edit,nil);eq(v.drag,nil);eq(#h.undos,1);eq(h.open or 0,0)
      app:stop();h.exit();eq(#h.undos,1)
    end
  end
end)

test('continuous undo: a notification failure during app shutdown is reported without blocking browser, owner or window cleanup', function()
  for _,how in ipairs({'stop','window','atexit'}) do
    local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
    local app=dofile('inspector/app.lua').new(h,g);assert(app:start());app:frame()
    local v=app.view;local hit=v.hits.D_VOL;local x,y=hit.x+hit.w/2,hit.fader_y
    local function mouse(yy,cap) g.mouse_x=x*v.scale;g.mouse_y=yy*v.scale;g.mouse_cap=cap;app:frame() end
    mouse(y,0);mouse(y,1);mouse(y+10,1);assert(v.model.drag_edit.changed)
    local notified,browser_closed,tooltip_closed,bitmaps_closed,window_closed=0,0,0,0,0
    h.Undo_OnStateChangeEx2=function() notified=notified+1;error('synthetic undo notification failed') end
    app.browser_picker=function(mode) eq(mode,-1);browser_closed=browser_closed+1 end
    v.tip_text='synthetic tooltip'
    h.TrackCtl_SetToolTip=function(text) eq(text,'');tooltip_closed=tooltip_closed+1 end
    local clear=v.bitmaps.clear
    v.bitmaps.clear=function(bitmaps) bitmaps_closed=bitmaps_closed+1;clear(bitmaps) end
    local quit=g.quit
    g.quit=function() window_closed=window_closed+1;quit() end
    local reported={};h.ShowConsoleMsg=function(text) reported[#reported+1]=text end
    h.ext['JustTheStrip/stop']=app.owner
    local ok,err=pcall(function()
      if how=='stop' then app:stop() elseif how=='window' then g.key=-1;app:frame() else h.exit() end
    end)
    assert(ok,tostring(err));eq(app.closed,true);eq(v.drag,nil);eq(v.model.drag_edit,nil)
    eq(notified,1);eq(browser_closed,1);eq(tooltip_closed,1);eq(bitmaps_closed,1);eq(window_closed,1)
    eq(app.browser_picker,nil);eq(h.GetExtState('JustTheStrip','owner'),'');eq(h.GetExtState('JustTheStrip','stop'),'')
    eq(h.GetExtState('JustTheStrip','status'),'error')
    assert(h.GetExtState('JustTheStrip','error'):find('synthetic undo notification failed',1,true))
    eq(#reported,1);assert(reported[1]:find('synthetic undo notification failed',1,true))
    assert(h.GetExtState('JustTheStrip','width')~='');assert(h.GetExtState('JustTheStrip','height')~='')
    app:stop();h.exit()
    eq(notified,1);eq(browser_closed,1);eq(window_closed,1);eq(#reported,1)
  end
end)

test('continuous undo: setter errors or false returns capture partial ganged writes, but an unchanged failure is empty', function()
  for _,send in ipairs({false,true}) do
    for _,partial in ipairs({false,true}) do
      for _,throws in ipairs({false,true}) do
        local R=send_rig();local h,m=R.h,R.m;local s=m:snapshot();local key=send and 'send volume' or 'D_VOL'
        local drag=m:begin_drag(s,key)
        local setter=send and h.SetTrackSendInfo_Value or h.SetMediaTrackInfo_Value
        local function failing(...)
          if partial then setter(...) end
          if throws then error('synthetic setter error') end
          return false
        end
        if send then h.SetTrackSendInfo_Value=failing else h.SetMediaTrackInfo_Value=failing end
        local ok
        if send then ok=m:send_volume(s,s.sends[2],.8,drag) else ok=m:set(s,key,.8,nil,drag) end
        eq(ok,false);eq(m.drag_edit,nil);eq(#h.undos,partial and 1 or 0);eq(h.open or 0,0)
        m:end_drag(drag);eq(#h.undos,partial and 1 or 0)
      end
    end
  end
  local R=drag_rig();local h,m=R.h,R.m
  h.CountSelectedTracks=function() return 2 end;h.GetSelectedTrack=function(_,i) return i==0 and h.a or h.b end;m.gang=true
  local s=m:snapshot();local drag=m:begin_drag(s,'D_VOL');local setter=h.SetMediaTrackInfo_Value
  h.SetMediaTrackInfo_Value=function(t,k,value) if t==h.b then error('follower failed') end return setter(t,k,value) end
  eq(m:set(s,'D_VOL',.5,m:gang_start(s,'D_VOL'),drag),false)
  eq(h.a.values.D_VOL,.5);eq(h.b.values.D_VOL,1);eq(#h.undos,1);eq(m.drag_edit,nil)
end)

test('continuous undo: zero-Y fader cap movement and horizontal send drags do not create rounding-only edits', function()
  for _,gain in ipairs({.3,.72,1.23456789}) do
    local R=send_rig();local h,v,m=R.h,R.v,R.m
    h.a.values.D_VOL=gain;h.b.values.D_VOL=.123456789
    h.CountSelectedTracks=function() return 2 end;h.GetSelectedTrack=function(_,i) return i==0 and h.a or h.b end;m.gang=true
    R.vol.send=gain;v:frame()
    local hit=v.hits.D_VOL;local x,y=hit.x+hit.w/2,hit.fader_y
    R.mouse(x,y,0);R.mouse(x,y,1);R.mouse(x+10,y,1);R.mouse(x+15,y,1|8);R.release()
    eq(#h.undos,0);eq(#h.writes,0)
    eq(h.a.values.D_VOL,gain);eq(h.b.values.D_VOL,.123456789)
    h.clock=h.clock+1;x,y=R.center('send2');R.mouse(x,y,0);R.press('send2');R.mouse(x+10,y,1);R.release()
    eq(#h.undos,0);eq(#h.writes,0);eq(R.vol.send,gain);eq(m.drag_edit,nil)
  end
end)

test('continuous send levels: hardware and track sends on either strip notify once after multiple live frames', function()
  for _,out in ipairs({false,true}) do
    for _,id in ipairs({'send1','send2'}) do
      local R=send_rig();local h,v=R.h,R.v
      if out then R.press('send2');R.release();eq(v.out_snapshot.track,h.b);h.clock=h.clock+1 end
      local name=(out and 'out:' or '')..id;local x,y=R.center(name)
      R.mouse(x,y,0);R.press(name)
      for step=1,3 do R.mouse(x,y-step*5,1);eq(#h.undos,0);eq(h.open or 0,0) end
      eq(#h.writes,3);eq(h.writes[1][2],out and h.b or h.a);eq(h.writes[1][5],id=='send1' and 1 or 0)
      R.release();eq(#h.undos,1);eq(v.model.drag_edit,nil);eq(v.drag,nil)
    end
  end
end)

test('continuous undo: a closed project is forgotten without notifying a stale native pointer', function()
  local R=send_rig();local h,m=R.h,R.m;local s=m:snapshot();local drag=m:begin_drag(s,'D_VOL')
  assert(m:set(s,'D_VOL',.5,nil,drag));h.project={}
  m:end_drag();eq(m.drag_edit,nil);eq(#h.undos,0);eq(h.open or 0,0)
end)

test('send drag: vertical drag sets the level (up louder), Shift is fine, bounded, hardware output vs track send, no output switch', function()
  local R=send_rig();local h,g,v=R.h,R.g,R.v
  local MAX=10^(12/20);local map=v.mapping
  eq(v.snapshot.sends[1].kind,'hw');eq(v.snapshot.sends[2].kind,'send')
  local x,y=R.center('send2')
  -- track send (cat 0): 30 pt up = +0.25 of the 0..1 position
  local w,u=R.state()
  R.press('send2');R.mouse(x,y-30,1)
  local pos=map.to_position(.5)+30/120
  local c=h.writes[#h.writes];eq(c[1],'send');eq(c[3],'D_VOL');eq(c[5],0);eq(c[6],0);eq(c[2],h.a)
  assert(math.abs(c[4]-map.to_gain(pos))<1e-9,'30 pt up');assert(c[4]>.5)
  R.mouse(x,y-40,1);R.mouse(x,y-30,1)
  eq(#h.undos,u) -- live tweaks are not individual undo points, nor an open native block
  eq(h.open or 0,0);R.release()
  eq(v.choice['{A}'],nil);eq(v.shown_send,nil);eq(v.out_snapshot.track,h.master);assert(not h.commands) -- the drag is not a click
  -- Previously one undo per write; a continuous drag now commits once on release.
  eq(#h.undos,u+1);eq(h.open or 0,0);eq(h.undos[#h.undos],'Just the Strip: send volume')
  -- down: the same distance back
  R.press('send2');R.mouse(x,y+30,1);R.release();assert(math.abs(R.vol.send-map.to_gain(pos-.25))<1e-9)
  -- Shift: a tenth of the travel
  R.vol.send=.5;R.mouse(x,y,0);R.press('send2',8);R.mouse(x,y-30,1|8);R.release()
  assert(math.abs(R.vol.send-map.to_gain(map.to_position(.5)+.025))<1e-9,'Shift = 0.1x')
  eq(h.send.mute,0)                                                                                      -- and the Shift drag is no mute click
  -- bounded
  R.press('send2');R.mouse(x,y-400,1);R.release();assert(math.abs(R.vol.send-MAX)<1e-9)
  R.press('send2');R.mouse(x,y+400,1);R.release();eq(R.vol.send,0)
  -- while it moves the dragged row reads its level in place of its name, as the mixer's does
  local function named() local n=0;for _,c in ipairs(g.calls) do if c[1]=='drawstr' and c[2]=='Reverb' then n=n+1 end end;return n end
  g.calls={};v:frame();eq(named(),2)                                              -- (the host names both rows Reverb)
  R.vol.send=.5;g.calls={};R.press('send2');R.mouse(x,y-30,1);g.calls={};R.mouse(x,y-30,1)
  local db=20*math.log(R.vol.send,10);assert(R.text(('%.2fdB'):format(db)),'live dB readout '..db);eq(named(),1)
  R.mouse(x,y+600,1);g.calls={};R.mouse(x,y+600,1);assert(R.text('-inf'));R.release()
  g.calls={};R.mouse(x,y,0);assert(not R.text('-inf'))
  -- hardware output (cat 1) is a different send list from the track sends (cat 0)
  R.vol.send=.5;local hx,hy=R.center('send1');R.press('send1');R.mouse(hx,hy-12,1);R.release()
  c=h.writes[#h.writes];eq(c[3],'D_VOL');eq(c[5],1);eq(c[6],0);assert(math.abs(R.vol.hw-map.to_gain(map.to_position(.25)+.1))<1e-9);eq(R.vol.send,.5)
  -- the output strip's own sends can be dragged too (select the send destination, then drag a row of that strip)
  R.press('send2');R.release();eq(v.out_snapshot.track,h.b);assert(v.hits['out:send2'])
  local ox,oy=R.center('out:send2');h.clock=h.clock+5;R.press('out:send2');R.mouse(ox,oy-60,1);R.release()
  c=h.writes[#h.writes];eq(c[2],h.b);eq(c[5],0);assert(math.abs(R.vol.send-map.to_gain(map.to_position(.5)+.5))<1e-9)
  eq(v.out_snapshot.track,h.b);eq(h.open,0)
end)

test('send drag: MIDI sends never drag, stale targets cancel, and the model refuses everything but verified audio sends', function()
  local R=send_rig();local h,g,v=R.h,R.g,R.v;local m=R.m
  h.a.values.I_MIDIHWOUT=0;h.GetMIDIOutputName=function() return true,'MIDI Interface' end;v:frame()
  eq(v.snapshot.sends[2].kind,'midi');local x,y=R.center('send2')
  local w,u=R.state();R.press('send2');R.mouse(x,y-40,1);R.release();eq(R.state(),w);eq(v.drag,nil)
  local s=v.snapshot;local midi,hw,send=s.sends[2],s.sends[1],s.sends[3]
  assert(not m:send_volume(s,midi,.5));assert(not m:send_volume(s,{kind='nope',index=0},.5));assert(not m:send_volume(s,nil,.5))
  assert(not m:send_volume(s,send,0/0));assert(not m:send_volume(s,send,math.huge));assert(not m:send_volume(s,send,'1'));eq(R.state(),w)
  assert(not m:send_volume(s,{kind='hw',index=3,volume=1},.5));assert(not m:send_volume(s,{kind='hw',index=-1,volume=1},.5));eq(R.state(),w)
  -- level: clamped to 0..+12 dB, repeated values are not rewritten
  assert(m:send_volume(s,send,99));assert(math.abs(R.vol.send-10^(12/20))<1e-12);eq(h.writes[#h.writes][5],0)
  w,u=R.state();assert(m:send_volume(s,send,99));eq(R.state(),w)                                        -- no-op write skipped
  assert(m:send_volume(s,send,-3));eq(R.vol.send,0);assert(m:send_volume(s,hw,.7));eq(R.vol.hw,.7);eq(h.writes[#h.writes][5],1)
  eq(h.open,0);eq(h.undos[#h.undos],'Just the Strip: send volume')
  -- the track send now points elsewhere (stale), another track is selected, or the project changed
  h.send.dest={};w=#h.writes;assert(not m:send_volume(s,send,.3));eq(#h.writes,w);h.send.dest=h.b
  local ok=m:send_volume(s,send,.3);assert(ok)
  h.selected=h.b;assert(not m:send_volume(s,send,.6));assert(not m:send_volume(s,hw,.6));h.selected=h.a
  assert(not m:send_volume(s,send,.6))                                                                    -- (selection epoch moved on)
  -- stale mid-drag: the destination changes while the row is dragged
  s=m:snapshot();v:frame();x,y=R.center('send3');R.mouse(x,y,0)
  R.press('send3');R.mouse(x,y-20,1);assert(v.drag);local w2=#h.writes;h.send.dest=h.master;R.mouse(x,y-40,1)
  eq(v.drag,nil);eq(#h.writes,w2);R.release();eq(#h.writes,w2);h.send.dest=h.b
  -- another track becomes the selection mid-drag
  v:frame();R.press('send3');R.mouse(x,y-20,1);w2=#h.writes;h.selected=h.b;R.mouse(x,y-40,1);eq(v.drag,nil);R.release();eq(#h.writes,w2);eq(h.open,0)
end)

test('send double-click: routing window for audio sends, single click still picks the output, modifier clicks stay edits', function()
  local R=send_rig();local h,g,v=R.h,R.g,R.v;h.hw=false;v:frame()
  eq(v.snapshot.sends[1].kind,'send')
  local x,y=R.center('send1')
  local function click(cap) R.press('send1',cap);R.release() end
  -- a single click selects the destination in the output strip and opens nothing
  h.touched=h.a;h.clock=100;click(0);eq(v.choice['{A}'],h.b);eq(v.out_snapshot.track,h.b);assert(not h.commands);assert(not v.notice)
  -- a second click inside 0.35 s: REAPER's routing window (last-touched track)
  h.clock=100.2;click(0);eq(h.commands[#h.commands],40293);eq(#h.commands,1);eq(v.last_click,nil)
  -- the third click is a fresh single click again
  h.clock=100.3;click(0);eq(#h.commands,1)
  -- too slow: two single clicks
  h.clock=105;click(0);h.clock=106;click(0);eq(#h.commands,1)
  -- another track was touched last: no window, a note instead
  h.touched=h.b;h.clock=110;click(0);h.clock=110.1;click(0);eq(#h.commands,1);assert(v.notice and v.notice.text:find('Click this track in REAPER once',1,true))
  v.notice=nil
  -- no output strip (narrow panel): a single click opens nothing
  h.touched=h.a;h.clock=120;R.mouse(0,0,0);local g_w=g.w;g.w=171*2;v:frame();eq(v.out_snapshot,nil)
  h.clock=120;click(0);eq(#h.commands,1);g.w=g_w;v:frame()
  -- modifiers: Shift mutes, even right after another click; no routing
  local n=#h.commands
  h.clock=130;click(0);h.clock=130.1;click(8);eq(h.send.mute,1);eq(#h.commands,n);eq(h.writes[#h.writes][3],'B_MUTE')
  h.clock=140;click(8);eq(h.send.mute,0);h.clock=140.1;click(8);eq(h.send.mute,1);eq(#h.commands,n)
  h.send.mute=0;h.clock=150;click(16|8);eq(h.send.mute,1);eq(#h.commands,n)                                  -- Alt+Shift: slot mute
  h.send.mute=0;h.clock=160;click(16);eq(h.send.present,false);eq(#h.commands,n);eq(h.open,0)               -- Alt: remove
end)

test('hardware send names open routing only on double-click; empty rows still open on single-click', function()
  local R=send_rig();local h,g,v=R.h,R.g,R.v
  h.touched=h.a;h.clock=100
  local function click(id,cap) R.press(id,cap);R.release() end
  eq(v.snapshot.sends[1].kind,'hw')
  click('send1');assert(not h.commands);local n=0                               -- hardware output: no routing on the first click
  h.clock=100.1;click('send1');eq(#h.commands,n+1);eq(h.commands[1],40293)         -- double-click opens routing
  h.clock=110;R.mouse(0,0,0);click('sendadd3');eq(#h.commands,n+2)                               -- an empty slot: unchanged
  h.clock=120;R.mouse(0,0,0);eq(#h.writes,0);eq(#h.undos,0)
end)

test('replace FX: opens Add FX, swaps the newly added plug-in into the old slot, and cancels cleanly on close or track switch', function()
  local R=drag_rig();local h,g,v=R.h,R.g,R.v
  h.touched=h.a;local browser=0
  h.GetToggleCommandStateEx=function(_,id) return id==40271 and browser or 0 end
  h.Main_OnCommandEx=function(id)
    h.commands=h.commands or {};h.commands[#h.commands+1]=id
    if id==40271 then browser=browser==1 and 0 or 1 end
  end
  h.TrackFX_CopyToTrack=function(st,si,dt,di,move)
    h.writes[#h.writes+1]={'fxcopy',st,si,dt,di,move}
    local item=h.fx[si+1]
    if move then table.remove(h.fx,si+1) end
    table.insert(h.fx,di+1,item)
  end
  local function rclick(id) local x,y=R.center(id);R.mouse(x,y,2);R.mouse(x,y,0) end
  -- Empty slot has no Replace FX... entry; populated slot does (right after Add FX...)
  g.menu=0;rclick('fxadd4');assert(not g.menus[#g.menus]:find('Replace FX%.%.%.'))
  g.menu=2;rclick('fx2');assert(g.menus[#g.menus]:find('Add FX%.%.%.|Replace FX%.%.%.'))
  eq(h.commands[#h.commands],40271);eq(browser,1);assert(v.model.pending_replace)
  -- User picks a new plug-in in Add FX (appended at end): next frame moves it into slot 2 (index 1) and removes old {FX2}
  h.fx[#h.fx+1]={guid='{NEW}',name='VST3: Pro-Q 4',enabled=true}
  h.undos={};v:frame()
  eq(v.model.pending_replace,nil)
  eq(#h.fx,3);eq(h.fx[1].guid,'{FX1}');eq(h.fx[2].guid,'{NEW}');eq(h.fx[3].guid,'{FX3}')
  eq(#h.undos,1);eq(h.undos[1],'Just the Strip: replace FX')
  -- Browser closes without adding an FX: pending replace cancels cleanly so later additions don't delete anything
  browser=0;g.menu=2;rclick('fx1');assert(v.model.pending_replace);v:frame()
  browser=0;v:frame();eq(v.model.pending_replace,nil)
  h.fx[#h.fx+1]={guid='{LATE}',name='VST3: Delay',enabled=true}
  v:frame();eq(#h.fx,4);eq(h.fx[1].guid,'{FX1}')
  -- Track switch while pending also cancels cleanly
  browser=0;g.menu=2;rclick('fx1');assert(v.model.pending_replace)
  h.selected=h.b;v:frame();eq(v.model.pending_replace,nil)
end)

test('send tooltip: shows native TrackCtl_SetToolTip on send hover and live drag, and clears on leave or menu', function()
  local R=drag_rig();local h,g,v=R.h,R.g,R.v
  local tips={}
  h.b.values.IP_TRACKNUMBER=12
  h.GetMousePosition=function() return 400,300 end
  h.TrackCtl_SetToolTip=function(fmt,x,y,top) tips[#tips+1]={fmt=fmt,x=x,y=y,top=top} end
  -- Hovering over track send1 shows REAPER-style "Send: Track 12 'Reverb': -6.02dB"
  local sx,sy=R.center('send1')
  R.mouse(sx,sy,0)
  eq(#tips,1);eq(tips[1].fmt,"Send: Track 12 'Reverb': -6.02dB");eq(tips[1].x,416);eq(tips[1].y,316);eq(tips[1].top,true)
  -- Hovering the same send again refreshes the tooltip each frame so REAPER's own UI tooltips cannot replace it
  R.mouse(sx,sy,0);eq(#tips,2);eq(tips[2].fmt,"Send: Track 12 'Reverb': -6.02dB")
  -- Dragging updates the tooltip live with the new level
  R.mouse(sx,sy,1);R.mouse(sx,sy-24,1)
  assert(#tips>=2 and tips[#tips].fmt:find("^Send: Track 12 'Reverb': ") and tips[#tips].fmt~=tips[1].fmt)
  R.release()
  -- Moving off the send row clears the tooltip with an empty string
  R.mouse(0,0,0)
  eq(tips[#tips].fmt,'')
  -- Opening a right-click menu while hovering clears the tooltip cleanly
  R.mouse(sx,sy,0);assert(tips[#tips].fmt~='')
  g.menu=0;R.mouse(sx,sy,2);assert(tips[#tips].fmt=='' or tips[#tips-1].fmt=='')
end)

test('tooltips: foreign tooltips are cleared while the pointer is on the strip; a hidden docked tab stays silent', function()
  local R=drag_rig();local h,g,v=R.h,R.g,R.v
  local tips={}
  h.GetMousePosition=function() return 400,300 end
  h.TrackCtl_SetToolTip=function(fmt) tips[#tips+1]=fmt end
  -- on the strip but not on a send: cleared every frame, so another script's tooltip cannot linger
  local x,y=R.center('fx1')
  R.mouse(x,y,0);R.mouse(x,y,0);eq(#tips,2);eq(tips[1],'');eq(tips[2],'')
  -- off the window: nothing of ours to clear, other windows' tooltips are left alone
  R.mouse(-50,y,0);eq(#tips,2)
  -- hidden behind another docker tab (supported, not visible): no send tooltip, no clearing of the visible tab's own
  local sx,sy=R.center('send1')
  g.flags=1;R.mouse(sx,sy,0);R.mouse(x,y,0);eq(#tips,2)
  -- visible again: the send tooltip is back
  g.flags=1|4;R.mouse(sx,sy,0);eq(#tips,3);assert(tips[3]:find('^Send: '))
  -- hidden while a send tooltip is up: it is taken down once
  g.flags=1;R.mouse(sx,sy,0);R.mouse(sx,sy,0);eq(#tips,4);eq(tips[4],'')
end)

test('pan right-click menu sets pan mode and pan law; interactions return keyboard focus to REAPER main window', function()
  local R=drag_rig();local h,g,v=R.h,R.g,R.v
  local main_hwnd={}
  local focused={}
  h.GetMainHwnd=function() return main_hwnd end
  h.BR_Win32_SetFocus=function(w) focused[#focused+1]=w end
  h.a.values.I_PANMODE=3;h.a.values.D_PANLAW=-1;v:frame()
  local px,py=R.center('D_PAN')
  -- Right-click pan knob shows Pan mode and Pan law choices with current values checked
  g.menu=0;R.mouse(px,py,2);R.mouse(px,py,0)
  local m=g.menus[#g.menus]
  assert(m:find('!Pan mode: Stereo balance / mono pan'));assert(m:find('!Pan law: Project default'))
  assert(m:find('Pan mode: Stereo pan'));assert(m:find('Pan law: %-3%.0 dB'))
  eq(focused[#focused],main_hwnd) -- closing the menu returned focus to REAPER
  -- Pick "Pan mode: Stereo pan" (entry 4) and "Pan law: -6.0 dB" (entry 11)
  g.menu=4;R.mouse(px,py,2);R.mouse(px,py,0);eq(h.a.values.I_PANMODE,5)
  px,py=R.center('D_PAN')
  g.menu=11;R.mouse(px,py,2);R.mouse(px,py,0);assert(math.abs(h.a.values.D_PANLAW-0.5)<1e-6)
  -- Clicking a control (Mute) returns keyboard focus on release; clicking an FX to float it keeps focus on the new window
  local f0=#focused
  local mx,my=R.center('B_MUTE');R.mouse(mx,my,1);R.mouse(mx,my,0)
  eq(#focused,f0+1);eq(focused[#focused],main_hwnd)
  local f1=#focused
  local fx,fy=R.center('fx1');R.mouse(fx,fy,1);R.mouse(fx,fy,0)
  eq(#focused,f1)
end)

test('empty FX slots: mirrors REAPER 40147 slots, add/container/paste/drag/delete/replace/slot-bypass', function()
  local R=drag_rig();local h,g,v=R.h,R.g,R.v
  h.touched=h.a
  local allow_empty,browser=1,0
  local tracks={[h.a]=h.fx,[h.b]={{guid='{BFX1}',name='VST3: Comp',enabled=true,slot_hint=2}}}
  -- Implement REAPER 7.75+ effective slot calculation on both tracks
  local function eff_slots(list)
    local out,prev={},-1
    for i,f in ipairs(list) do
      local hint=f.slot_hint
      local s=(allow_empty==1 and hint and hint>=0) and math.max(prev+1,hint) or (prev+1)
      out[i]=s;prev=s
    end
    return out
  end
  h.TrackFX_GetCount=function(t) return #(tracks[t] or {}) end
  h.TrackFX_GetFXName=function(t,i) local f=(tracks[t] or {})[i+1];return f~=nil,f and f.name or '' end
  h.TrackFX_GetFXGUID=function(t,i) local f=(tracks[t] or {})[i+1];return f and f.guid or '' end
  h.TrackFX_GetEnabled=function(t,i) local f=(tracks[t] or {})[i+1];return f and f.enabled or false end
  h.TrackFX_GetOffline=function(t,i) local f=(tracks[t] or {})[i+1];return f and f.offline or false end
  h.TrackFX_SetEnabled=function(t,i,on) local f=(tracks[t] or {})[i+1];if f then f.enabled=on end end
  h.TrackFX_Delete=function(t,i) local list=tracks[t];if list and list[i+1] then table.remove(list,i+1);return true end;return false end
  h.TrackFX_AddByName=function(t,name)
    local list=tracks[t];list[#list+1]={guid='{NEW'..#list..'}',name=name,enabled=true,slot_hint=-1};return #list-1
  end
  h.TrackFX_CopyToTrack=function(st,si,dt,di,move)
    local sl,dl=tracks[st],tracks[dt];local item=sl[si+1]
    if move then table.remove(sl,si+1) else item={guid='{CP'..#dl..'}',name=item.name,enabled=item.enabled,slot_hint=item.slot_hint} end
    table.insert(dl,di+1,item)
  end
  h.TrackFX_GetNamedConfigParm=function(t,idx,k)
    local list=tracks[t] or {};local slots=eff_slots(list)
    if k=='chain_index_to_slot' then
      if not slots[idx+1] then return false,'' end
      return true,tostring(slots[idx+1])
    elseif k=='chain_slot_to_index' then
      local before=0
      for i,s in ipairs(slots) do
        if s==idx then return true,tostring(i-1) end
        if s<idx then before=i end
      end
      return true,'empty:'..before
    elseif k=='slot_hint' then
      local f=list[idx+1];return f~=nil,tostring(f and f.slot_hint or -1)
    end
    return false,''
  end
  h.TrackFX_SetNamedConfigParm=function(t,idx,k,val)
    local f=(tracks[t] or {})[idx+1];if not f then return false end
    if k=='slot_hint' then f.slot_hint=tonumber(val) or -1;return true end
    return false
  end
  h.GetToggleCommandStateEx=function(_,id)
    if id==40147 then return allow_empty end
    if id==40271 then return browser end
    return 0
  end
  h.Main_OnCommandEx=function(id)
    h.commands=h.commands or {};h.commands[#h.commands+1]=id
    if id==40147 then allow_empty=allow_empty==1 and 0 or 1
    elseif id==40271 then browser=browser==1 and 0 or 1 end
  end
  h.CountTracks=function() return 2 end
  h.GetTrack=function(_,i) return i==0 and h.a or h.b end

  -- Track A has EQ at slot 1 and Limiter at slot 3 (slots 0 and 2 are empty)
  tracks[h.a]={{guid='{EQ}',name='VST3: EQ',enabled=true,slot_hint=1},{guid='{LIM}',name='VST3: Limiter',enabled=true,slot_hint=3}}
  v:frame()
  eq(v.snapshot.fx_empty_slots,true);eq(v.snapshot.fx_slot_count,4)
  assert(v.hits.fxadd1 and v.hits.fx2 and v.hits.fxadd3 and v.hits.fx4)
  eq(v.snapshot.fx_slots[2].guid,'{EQ}');eq(v.snapshot.fx_slots[4].guid,'{LIM}')

  -- Right-click menu exposes and toggles "Allow empty slots in TCP/MCP FX lists" (40147)
  local function rclick(id) local x,y=R.center(id);R.mouse(x,y,2);R.mouse(x,y,0) end
  g.menu=0;rclick('fxadd1');assert(g.menus[#g.menus]:find('!Allow empty slots in TCP/MCP FX lists',1,true))
  allow_empty=0;v:frame()
  assert(v.hits.fx1 and v.hits.fx2 and v.hits.fxadd3) -- compact when off
  allow_empty=1;v:frame()
  assert(v.hits.fxadd1 and v.hits.fx2 and v.hits.fxadd3 and v.hits.fx4)

  -- Clicking empty slot 2 (fxadd3) opens Add FX and moves the newly added plugin into slot 2
  browser=0;local x3,y3=R.center('fxadd3');R.mouse(x3,y3,1);R.mouse(x3,y3,0)
  eq(h.commands[#h.commands],40271);assert(v.model.pending_add);eq(v.model.pending_add.target_slot,2)
  tracks[h.a][#tracks[h.a]+1]={guid='{SAT}',name='VST3: Sat',enabled=true,slot_hint=-1}
  v:frame()
  eq(v.model.pending_add,nil)
  eq(tracks[h.a][1].guid,'{EQ}');eq(tracks[h.a][2].guid,'{SAT}');eq(tracks[h.a][3].guid,'{LIM}')
  eq(eff_slots(tracks[h.a])[1],1);eq(eff_slots(tracks[h.a])[2],2);eq(eff_slots(tracks[h.a])[3],3)

  -- Slot bypass (Alt+Shift+Cmd+Click on slot 2) bypasses Sat (chain idx 1, slot 2) on track A AND Comp (chain idx 0, slot 2) on track B!
  local x2,y2=R.center('fx3');R.mouse(x2,y2,1|4|8|16);R.mouse(x2,y2,0)
  eq(tracks[h.a][2].enabled,false);eq(tracks[h.b][1].enabled,false);eq(tracks[h.a][1].enabled,true)

  -- Drag FX from slot 1 (EQ) to empty slot 0 (fxadd1): moves EQ to slot 0 while keeping Sat at 2 and Lim at 3
  local sx,sy=R.center('fx2');local dx,dy=R.center('fxadd1')
  R.mouse(sx,sy,1);R.mouse(dx,dy,1);R.mouse(dx,dy,0);v:frame()
  eq(tracks[h.a][1].guid,'{EQ}');eq(eff_slots(tracks[h.a])[1],0)
  eq(tracks[h.a][2].guid,'{SAT}');eq(eff_slots(tracks[h.a])[2],2)
  eq(tracks[h.a][3].guid,'{LIM}');eq(eff_slots(tracks[h.a])[3],3)

  -- Delete Sat (slot 2) leaves slot 2 empty and keeps EQ at 0 and Lim at 3
  local delx,dely=R.center('fx3');R.mouse(delx,dely,1|16);R.mouse(delx,dely,0);v:frame()
  eq(#tracks[h.a],2);eq(eff_slots(tracks[h.a])[1],0);eq(eff_slots(tracks[h.a])[2],3)

  -- Replace Lim (slot 3) preserves slot 3 instead of collapsing
  browser=0;g.menu=2;rclick('fx4');assert(v.model.pending_replace)
  tracks[h.a][#tracks[h.a]+1]={guid='{PROL}',name='VST3: Pro-L',enabled=true,slot_hint=-1}
  v:frame()
  eq(#tracks[h.a],2);eq(tracks[h.a][2].guid,'{PROL}');eq(eff_slots(tracks[h.a])[2],3)

  -- Add container at empty slot 2 puts Container in slot 2
  g.menu=2;rclick('fxadd3');v:frame() -- menu on empty slot: 1=Add FX..., 2=Add container
  eq(#tracks[h.a],3);eq(tracks[h.a][2].name,'Container');eq(eff_slots(tracks[h.a])[2],2);eq(eff_slots(tracks[h.a])[3],3)

  -- Older REAPER (<7.75): GetToggleCommandStateEx(0, 40147) returns -1 -> menu hides the toggle and layout is compact
  allow_empty=-1;v:frame()
  eq(v.snapshot.fx_empty_slots,false);eq(v.snapshot.fx_empty_slots_avail,false)
  g.menu=0;rclick('fx1');assert(not g.menus[#g.menus]:find('Allow empty slots',1,true))
end)

-- Synthetic media item host helper for Item Properties tests.
local function attach_items(h, items)
  h.selected_items = items or {}
  h.state_cc = 1
  h.GetAppVersion = function() return '7.86/macOS-arm64' end
  h.GetProjectStateChangeCount = function() return h.state_cc end
  h.CountSelectedMediaItems = function() return #h.selected_items end
  h.GetSelectedMediaItem = function(_, i) return h.selected_items[i + 1] end
  local base_validate = h.ValidatePtr2
  h.ValidatePtr2 = function(proj, ptr, kind)
    if kind == 'MediaItem*' or kind == 'MediaItem_Take*' then
      return proj == h.project and ptr and ptr.valid == true
    end
    return base_validate(proj, ptr, kind)
  end
  h.GetMediaItemInfo_Value = function(it, k) return it.values[k] or 0 end
  h.SetMediaItemInfo_Value = function(it, k, v) it.values[k] = v; h.state_cc = h.state_cc + 1; return true end
  h.UpdateItemInProject = function() end
  h.CountTakes = function(it) return #(it.takes or {}) end
  h.GetTake = function(it, i) return it.takes and it.takes[i + 1] end
  h.GetActiveTake = function(it) return it.takes and it.takes[(it.values.I_CURTAKE or 0) + 1] end
  h.GetTakeName = function(tk) return tk.name or '' end
  h.GetMediaItemTakeInfo_Value = function(tk, k) return tk.values[k] or 0 end
  h.SetMediaItemTakeInfo_Value = function(tk, k, v) tk.values[k] = v; h.state_cc = h.state_cc + 1; return true end
  h.GetSetMediaItemTakeInfo_String = function(tk, k, v, set)
    if k ~= 'P_NAME' then return false, '' end
    if set then tk.name = v; h.state_cc = h.state_cc + 1 end
    return true, tk.name or ''
  end
  h.TakeIsMIDI = function(tk) return tk.midi == true end
  h.GetMediaItemTake_Source = function(tk) return tk.source end
  h.SetMediaItemTake_Source = function(tk, src) tk.source = src; h.state_cc = h.state_cc + 1; return true end
  h.PCM_Source_CreateFromFile = function(path)
    return { type = 'WAVE', channels = 2, length = 3.5, path = path, section = false, reversed = false }
  end
  h.PCM_Source_GetSectionInfo = function(src)
    return true, src.section == true, src.sec_start or 0, src.sec_len or 0, src.reversed == true
  end
  h.GetMediaSourceParent = function(src) return src.parent end
  h.GetMediaSourceType = function(src) return src.type or 'WAVE' end
  h.GetMediaSourceNumChannels = function(src) return src.channels or 2 end
  h.GetMediaSourceLength = function(src) return src.length or 0, false end
  h.GetMediaSourceFileName = function(src) return src.path or '' end
  h.GetItemStateChunk = function(it) return true, it.chunk or '' end
  h.SetItemStateChunk = function(it, chunk)
    it.chunk = chunk
    h.state_cc = h.state_cc + 1
    local tk = h.GetActiveTake(it)
    if tk and tk.source then
      local sb = chunk:match('<SOURCE SECTION\n(.-)\n>\n')
      if sb then
        local mode = tonumber(sb:match('MODE (%d+)')) or 0
        tk.source.section = (mode & 1) ~= 0
        tk.source.reversed = (mode & 2) ~= 0
        tk.source.sec_start = tonumber(sb:match('STARTPOS ([%d%.%-]+)')) or 0
        tk.source.sec_len = tonumber(sb:match('LENGTH ([%d%.%-]+)')) or 0
      else
        tk.source.section = false
        tk.source.reversed = false
      end
    end
    return true
  end
  h.EnumPitchShiftModes = function(i)
    local names = { [0] = 'SoundTouch', [1] = 'élastique 3.3.3 Pro', [2] = 'Rubber Band Library' }
    if names[i] then return true, names[i] end
    return false, ''
  end
  h.EnumPitchShiftSubModes = function(algo, sub)
    if algo == 1 then
      local subs = { [0] = 'Normal', [1] = 'Preserve Formants (Lower Pitch)' }
      return subs[sub] or ''
    end
    return ''
  end
end

local function make_item(name, opts)
  opts = opts or {}
  local src = {
    type = 'WAVE', channels = 2, length = 4.995,
    path = '/tmp/' .. name,
    section = opts.section == true,
    sec_start = opts.sec_start or 0,
    sec_len = opts.sec_len or 4.995,
    reversed = opts.reversed == true,
  }
  local tk = {
    valid = true, name = name, source = src,
    values = {
      D_STARTOFFS = opts.startoffs or 0, D_PITCH = opts.pitch or 0,
      D_PLAYRATE = opts.playrate or 1, B_PPITCH = opts.ppitch ~= nil and opts.ppitch or 1,
      D_VOL = opts.vol or 1, D_PAN = opts.pan or 0,
      I_CHANMODE = opts.chanmode or 0, I_PITCHMODE = opts.pitchmode or -1,
      F_STRETCHFADESIZE = opts.stretchfade or 0.0025, I_STRETCHFLAGS = opts.stretchflags or 0,
    },
  }
  local it = {
    valid = true,
    values = {
      D_POSITION = opts.pos or 4.0, D_LENGTH = opts.len or 4.995, D_SNAPOFFSET = 0,
      D_FADEINLEN = opts.fadein or 0, D_FADEOUTLEN = opts.fadeout or 0,
      C_FADEINSHAPE = 0, C_FADEOUTSHAPE = 0,
      D_FADEINDIR = 0, D_FADEOUTDIR = 0,
      D_FADEINDIR_NEW = 0.19, D_FADEOUTDIR_NEW = 0.50,
      D_FADEINDIR2_NEW = 0, D_FADEOUTDIR2_NEW = 0,
      C_BEATATTACHMODE = -1, C_AUTOSTRETCH = 0, I_MIXFLAG = -1,
      B_LOOPSRC = 0, B_MUTE = 0, C_LOCK = 0, B_ALLTAKESPLAY = 0, I_CURTAKE = 0,
    },
    takes = { tk },
    chunk = '<ITEM\nPOSITION 4\nLENGTH 4.995\nLOCK 0\nNAME "' .. name .. '"\n<SOURCE WAVE\nFILE "/tmp/' .. name .. '"\n>\n>\n',
  }
  return it, tk
end

test('Item Properties model: reads/writes all 4 sections, preserves phase sign, handles multi-selection and chunks', function()
  local fake = dofile('tests/synthetic.lua'); local h = fake.host()
  local it1, tk1 = make_item('chant.wav', { pos = 4.0, len = 4.995, vol = 1.0 })
  local it2, tk2 = make_item('riser.wav', { pos = 8.0, len = 4.995, vol = 0.5 })
  attach_items(h, { it1, it2 })
  local ItemModel = dofile('inspector/item_model.lua')
  local m = ItemModel.new(h)

  local s = m:snapshot()
  eq(s.count, 2); eq(s.mixed.D_POSITION, true); eq(s.mixed.D_LENGTH, nil)
  eq(s.mixed.T_VOL_ABS, true); eq(s.fade_v2, true)
  eq(s.D_FADEINDIR_NEW, 0.19); eq(s.D_FADEOUTDIR_NEW, 0.50)

  -- Batch item property edits apply to all selected items with balanced undo
  assert(m:toggle_item_flag(s, 'B_MUTE', 'Mute'))
  eq(it1.values.B_MUTE, 1); eq(it2.values.B_MUTE, 1); eq(h.open, 0)
  assert(m:set_item_timebase(s, 1, 1))
  eq(it1.values.C_BEATATTACHMODE, 1); eq(it1.values.C_AUTOSTRETCH, 1)
  assert(m:set_fade_shape(s, 'in', 2))
  eq(it1.values.C_FADEINSHAPE, 2); eq(it1.values.D_FADEINDIR_NEW, 0.5)
  assert(m:toggle_no_autofades(s))
  eq(m:snapshot().no_autofades, true)
  assert(m:toggle_no_autofades(m:snapshot()))
  eq(m:snapshot().no_autofades, false)

  -- Take phase invert flips sign of D_VOL; subsequent volume edit preserves inverted polarity
  h.selected_items = { it1 }
  s = m:snapshot()
  assert(m:toggle_take_phase(s))
  eq(tk1.values.D_VOL, -1.0); eq(m:snapshot().T_PHASE_INV, true)
  assert(m:set_take_vol(m:snapshot(), 0.5))
  eq(tk1.values.D_VOL, -0.5); eq(m:snapshot().T_PHASE_INV, true)
  assert(m:toggle_take_phase(m:snapshot()))
  eq(tk1.values.D_VOL, 0.5); eq(m:snapshot().T_PHASE_INV, false)

  -- Pitch/stretch mode packing and stretch flags upper-bit preservation
  tk1.values.I_STRETCHFLAGS = 16 -- upper bit set
  assert(m:set_pitch_mode(m:snapshot(), 1, 1))
  eq(tk1.values.I_PITCHMODE, (1 << 16) | 1)
  eq(m:snapshot().pitch_algo, 1); eq(m:snapshot().pitch_sub, 1)
  assert(m:set_stretch_mode(m:snapshot(), 4))
  eq(tk1.values.I_STRETCHFLAGS, 16 | 4)

  -- Section chunk enable/disable roundtrip
  assert(m:set_section(m:snapshot(), true, 1.0, 2.5, 0.01))
  local s_sec = m:snapshot()
  eq(s_sec.src_section, true); eq(s_sec.source.sec_start, 1.0); eq(s_sec.source.sec_len, 2.5)
  assert(m:set_section(s_sec, false))
  eq(m:snapshot().src_section, false)

  -- Stale snapshot refused
  it1.valid = false
  eq(m:set_item_value(s_sec, 'D_POSITION', 12), false)
end)

test('ReaTools properties sections stay usable at the same 160 pt threshold as paired strips', function()
  local fake=dofile('tests/synthetic.lua');local Theme=dofile('inspector/theme.lua')
  for _,edition in ipairs({'Classic','Dark','DarkBlack'}) do
    local h,g=fake.host(),fake.gfx();h.GetOS=function() return 'macOS-arm64' end
    attach_items(h,{make_item('properties.wav')})
    local theme=assert(Theme.resolve(THEME_HOME..'ReaTools '..edition..' V2.49.2.ReaperThemeZip',
      {cache=h.cache..'/rt-properties-'..edition,mkdir=h.RecursiveCreateDirectory}))
    local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),theme)
    for _,section in ipairs({'item','take','pitch','source'}) do
      v.item_panel.open={item=false,take=false,pitch=false,source=false}
      v.item_panel.open[section]=true
      for _,scale in ipairs({1,2}) do
        g.ext_retina=scale;g.w=160*scale;g.h=1000*scale;v:frame()
        assert(v.top_h>80 and v.out_snapshot,'expanded properties and paired strips stay visible')
        assert(v.hits['item:hdr:'..section])
        local fields=0
        for id,hit in pairs(v.hits) do
          if id:sub(1,5)=='item:' then
            assert(hit.x>=0 and hit.x+hit.w<=160 and hit.y>=0 and hit.y+hit.h<=v.top_h,id)
            fields=fields+1
          end
        end
        assert(fields>4,'expanded section exposes its fields')
      end
    end
  end
end)

test('Item Properties panel: top full-width layout, hide-when-empty default, disclosure persistence, fade dropdown, and shifted strip hits', function()
  local fake = dofile('tests/synthetic.lua'); local h, g = fake.host(), fake.gfx()
  h.GetOS = function() return 'macOS-arm64' end
  h.theme_file = REAPERTIPS
  local it1 = make_item('GIO_MET_vocal_riser_chant.wav')
  attach_items(h, {})
  local App = dofile('inspector/app.lua')
  local app = App.new(h, g); assert(app:start())
  g.ext_retina = 2; g.w = 2 * 220; g.h = 2 * 820

  -- Default: hide_item_props_empty=false -> shows 4 closed headers even when no item is selected
  app:frame()
  assert(app.view.top_h > 60, 'collapsed headers shown by default when no item is selected')
  assert(not app.view.hits['item:hdr:item'], 'headers disabled when no item is selected')

  -- Check "Hide item properties when nothing selected" (menu entry 4): hides panel when empty
  g.menu = 4; app:menu(); eq(h.ext['JustTheStrip/hide_item_props_empty'], '1')
  app:frame()
  eq(app.view.top_h, 0)

  -- Uncheck it again so closed headers remain visible when empty
  g.menu = 4; app:menu(); eq(h.ext['JustTheStrip/hide_item_props_empty'], '0')

  -- Select an item: sections start closed until opened; click Item properties header to open it
  h.selected_items = { it1 }
  app:frame()
  local item_hdr = assert(app.view.hits['item:hdr:item'])
  g.mouse_x = (item_hdr.x + 20) * app.view.scale
  g.mouse_y = (item_hdr.y + item_hdr.h / 2) * app.view.scale
  g.mouse_cap = 1; app:frame(); g.mouse_cap = 0; app:frame()
  local top_open = app.view.top_h
  assert(top_open > 150, 'Item properties section expanded')
  assert(app.view.hits['item:fade_box_in'], 'visual fade-in curve box hit registered')
  assert(app.view.hits['item:fade_box_out'], 'visual fade-out curve box hit registered')
  local mute_hit = assert(app.view.hits.B_MUTE, 'track strip mute hit still present below item panel')
  assert(mute_hit.y >= top_open, 'track strip controls sit below item properties panel')

  -- Verify Master send label is drawn inside the Master send button (regression for oy offset)
  g.calls = {}
  local orig_drawstr = g.drawstr
  local master_y
  g.drawstr = function(txt, ...)
    if txt == 'Master send' or txt == 'Master' then master_y = g.y / app.view.scale end
    return orig_drawstr(txt, ...)
  end
  app:frame()
  g.drawstr = orig_drawstr
  local out_hit = assert(app.view.hits.output, 'output button hit exists')
  assert(master_y and master_y >= out_hit.y - 2 and master_y <= out_hit.y + out_hit.h,
    ('Master send text (%s) must stay on its button [%s..%s]'):format(tostring(master_y), out_hit.y, out_hit.y + out_hit.h))

  -- Clicking track mute below the item panel still toggles the track mute cleanly
  g.mouse_x = (mute_hit.x + mute_hit.w / 2) * app.view.scale
  g.mouse_y = (mute_hit.y + mute_hit.h / 2) * app.view.scale
  g.mouse_cap = 1; app:frame(); g.mouse_cap = 0; app:frame()
  eq(h.a.values.B_MUTE, 1)

  -- Clicking Take properties header expands it and remembers state in ExtState
  local take_hdr = assert(app.view.hits['item:hdr:take'])
  g.mouse_x = (take_hdr.x + 20) * app.view.scale
  g.mouse_y = (take_hdr.y + take_hdr.h / 2) * app.view.scale
  g.mouse_cap = 1; app:frame(); g.mouse_cap = 0; app:frame()
  eq(h.ext['JustTheStrip/item_sec_take'], '1')
  assert(app.view.hits['item:take_vol_sl'], 'Take properties volume slider visible when expanded')

  -- Clicking visual fade-in box opens the graphical 7-shape dropdown + Low pass fade
  local fb = assert(app.view.hits['item:fade_box_in'])
  g.mouse_x = (fb.x + fb.w / 2) * app.view.scale
  g.mouse_y = (fb.y + fb.h / 2) * app.view.scale
  g.mouse_cap = 1; app:frame(); g.mouse_cap = 0; app:frame()
  assert(app.view.item_panel.fade_popup, 'graphical fade popup opened')
  assert(math.abs(app.view.item_panel.fade_popup.y - (fb.y + fb.h)) <= 2, 'fade popup anchors directly below clicked fade box')
  local opt2 = assert(app.view.hits['item:fade_opt_2'], 'graphical shape option 2 rendered')
  assert(app.view.hits['item:fade_lpf'], 'Low pass fade option rendered')
  g.mouse_x = (opt2.x + opt2.w / 2) * app.view.scale
  g.mouse_y = (opt2.y + opt2.h / 2) * app.view.scale
  g.mouse_cap = 1; app:frame(); g.mouse_cap = 0; app:frame()
  eq(it1.values.C_FADEINSHAPE, 2)
  eq(app.view.item_panel.fade_popup, nil)

  -- Reopen fade-in popup and toggle Low pass fade
  fb = assert(app.view.hits['item:fade_box_in'])
  g.mouse_x = (fb.x + fb.w / 2) * app.view.scale
  g.mouse_y = (fb.y + fb.h / 2) * app.view.scale
  g.mouse_cap = 1; app:frame(); g.mouse_cap = 0; app:frame()
  local lpf = assert(app.view.hits['item:fade_lpf'])
  g.mouse_x = (lpf.x + lpf.w / 2) * app.view.scale
  g.mouse_y = (lpf.y + lpf.h / 2) * app.view.scale
  g.mouse_cap = 1; app:frame(); g.mouse_cap = 0; app:frame()
  eq(it1.values.I_FADELPF, 1)
  eq(app.view.item_panel.fade_popup, nil)

  -- Expanding all 4 sections on a shorter window caps top_h (preserving strip height) and enables wheel scrolling
  app.view.item_panel.open.pitch = true
  app.view.item_panel.open.source = true
  g.h = 2 * 560; app:frame()
  assert(app.view.top_h <= 220, 'item panel capped so mixer strip retains >= 340 pt')
  assert(app.view.item_panel.content_h > app.view.top_h, 'content overflows into scrollable area')
  g.mouse_x = 80 * app.view.scale; g.mouse_y = 40 * app.view.scale; g.mouse_wheel = -120
  app:frame()
  assert(app.view.item_panel.scroll > 0, 'mouse wheel scrolls item properties panel')
  g.h = 2 * 820; app:frame()

  -- Dragging the shifted track fader below the open Item Properties panel moves track volume
  local fhit = assert(app.view.hits.D_VOL, 'track fader hit exists')
  g.mouse_x = (fhit.x + fhit.w / 2) * app.view.scale
  g.mouse_y = (fhit.fader_y + (fhit.oy or 0)) * app.view.scale
  g.mouse_cap = 1; app:frame()
  g.mouse_y = g.mouse_y + 40 * app.view.scale; app:frame()
  g.mouse_cap = 0; app:frame()
  assert(h.a.values.D_VOL < 1, 'shifted track fader moves volume cleanly')

  -- Narrow panel (< 172 pt) hides Item properties gracefully
  g.w = 2 * 140; app:frame()
  eq(app.view.top_h, 0)

  -- Restart remembers disclosure states and hide-when-empty preference
  g.w = 2 * 220
  app:stop()
  local again = App.new(h, g); assert(again:start())
  eq(again.view.options.hide_item_props_empty, false)
  eq(again.view.item_panel.open.take, true)
  again:stop()
end)

-- Self-contained palette fixtures: unlike installed-theme tests these need no theme archive or live host.
local function item_palette(theme, tones, absent)
  local ItemView = dofile('inspector/item_view.lua')
  local fake = dofile('tests/synthetic.lua')
  local h, g = fake.host(), fake.gfx()
  h.CountSelectedMediaItems = function() return 0 end
  local v = {r=h, g=g, theme=theme, mx=-1, my=-1, rect=function() end}
  v.bitmaps = {
    get=function(_, name)
      if absent or not tones[name] then return nil end
      return {w=60, h=108, scale=2, over={0,0,0,0}}
    end,
    tone=function(_, name) return tones[name] end,
  }
  local panel = ItemView.new(v)
  local pal
  panel.draw_header = function(_, _, _, _, _, _, p) pal=p end
  eq(panel:draw(220,820),74)
  return pal, panel, v
end

local function rgb_eq(a,b)
  for i=1,3 do assert(math.abs(a[i]-b[i])<0.01, ('channel %d: %s ~= %s'):format(i,a[i],b[i])) end
end

test('Item Properties matches stock 6 rack tone and normal cell artwork', function()
  local ink, accent = {191,191,191}, {90,180,70}
  local p = item_palette({layout='reapertips',stock6=true,colors={mcp_fx_normal=ink,col_vumid=accent}},
    {mcp_extmixbg={72,72,72},mcp_fxlist_norm={38,38,38}})
  rgb_eq(p.bg,{72,72,72})
  eq(p.cell_art,'mcp_fxlist_norm');rgb_eq(p.cell_text,ink);rgb_eq(p.accent,accent)
end)

test('Item Properties headers and buttons use their own cell ink without dimming empty headers', function()
  local p, panel, v = item_palette({layout='part',colors={mcp_fx_normal={0,0,0}}},
    {track_custom_insert_bg={45,45,45},mcp_fxlist_norm={113,210,174}})
  local sprites, texts = {}, {}
  v.sprite=function(_,name,...) sprites[#sprites+1]={name,v.bitmaps.alpha,...};return true end
  v.text=function(_,s,x,y,w,h,c) texts[s]=c end
  v.px=function(_,x) return x end;v.pxx=v.px
  v.hit=function() return {} end
  panel.draw_header=dofile('inspector/item_view.lua').draw_header
  panel:draw_header('item','Item properties',nil,0,220,p,false)
  eq(sprites[1][1],'mcp_fxlist_norm');eq(sprites[1][2],nil)
  rgb_eq(texts['Item properties'],{0,0,0});rgb_eq(texts['▸'],texts['Item properties'])
  assert(p.text[1]>180,'panel field ink must remain readable on the dark rack')
  panel:draw_button('test',4,22,80,17,'Button',p,{disabled=true})
  eq(sprites[2][2],.55);eq(v.bitmaps.alpha,nil)
end)

test('Item Properties palette covers dark/light families, borrowed stock, and generic/nil fallback', function()
  local fixtures = {
    {'default7',{38,38,38},'mcp_extmixbg'}, {'gray80',{242,239,223},'mcp_extmixbg'},
    {'frxst',{0,0,0},'mcp_bg'}, {'mydaw',{141,141,141},'mcp_fxlist_bg'},
    {'csixsx',{206,206,206},'mcp_fxlist_bg'}, {'csix',{73,75,78}},
    {'flatmadness',{56,56,56},'mcp_fxlist_bg'}, {'iconex',{239,239,239},'mcp_fxlist_bg'},
    {'nvk',{65,65,65},'mcp_fxlist_bg',{31,31,31}},
    {'horizon',{37,38,39},'mcp_top3_bgsel',{37,38,39}},
    {'imperial',{43,50,54},'mcp_extmixbg',{3,3,3}},
    {'imperial2',{62,73,78},'mcp_bg',{78,91,98}}, {'reatools',{36,36,36}},
    {'part',{45,45,45},'track_custom_insert_bg'}, {'part',{61,61,61},'track_custom_insert_bg'},
    {'part',{131,131,131},'track_custom_insert_bg'},
    {'realogix',{91,91,91},'mcp_bg',{98,98,98}},
    {'default34',{64,64,64},'mcp_extmixbg'}, {'echolot',{42,44,45},'mcp_fxlist_bg'},
    {'bit',{10,10,10}}, {'generic',{191,201,211}},
  }
  for _, f in ipairs(fixtures) do
    local theme={layout=f[1],colors={col_mixerbg={191,201,211},mcp_fx_normal={205,205,205},col_vumid={40,180,90}}}
    local tones={mcp_fxlist_norm=f[1]=='generic' and {210,210,210} or {38,38,38}}
    if f[3] then tones[f[3]]=f[4] or f[2] end
    local p=item_palette(theme,tones)
    rgb_eq(p.bg,f[2]);rgb_eq(p.accent,{40,180,90})
    local marker = f[1]=='frxst' or f[1]=='iconex' or f[1]=='bit' or f[1]=='reatools'
    eq(p.flat,f[1]=='iconex')
    eq(p.has_cell_art,not marker)
    if not marker then eq(p.cell_art,'mcp_fxlist_norm') end
    local function lum(c) return .212*c[1]+.701*c[2]+.087*c[3] end
    assert(math.abs(lum(p.text)-lum(p.bg))>=85, f[1]..' panel contrast')
    assert(math.abs(lum(p.label)-lum(p.bg))>=60, f[1]..' label contrast')
    assert(math.abs(lum(p.border)-lum(p.bg))>=24, f[1]..' border contrast')
  end
  for _, bg in ipairs({{37,41,48},{213,217,223}}) do
    local p=item_palette({layout='default7',tk={},colors={mcp_fx_normal={16,48,61}}},{mcp_extmixbg=bg})
    rgb_eq(p.bg,bg);eq(p.light,bg[1]>145)
  end
  local borrowed=item_palette({layout='default7',borrowed=true,colors={mcp_fx_normal={38,38,38}}},
    {mcp_extmixbg={38,38,38},mcp_fxlist_norm={255,255,255}})
  rgb_eq(borrowed.bg,{38,38,38});rgb_eq(borrowed.cell_text,{38,38,38})
  local d3=item_palette({layout='default34',d34=3,colors={}},{mcp_bg={205,211,211}})
  rgb_eq(d3.bg,{205,211,211})
  local full=item_palette({layout='generic',full_art=true,colors={col_seltrack={55,60,65}}},{})
  rgb_eq(full.bg,{55,60,65})
  local niltheme=item_palette(nil,{})
  rgb_eq(niltheme.bg,{38,39,42});eq(niltheme.has_cell_art,false)
end)

test('Item Properties uses compatible send cells or clean fallback when artwork is absent or unsuitable', function()
  local theme={layout='generic',colors={col_mixerbg={230,230,230},mcp_fx_normal={25,25,25}}}
  local p,panel,v=item_palette(theme,{mcp_sendlist_norm={210,210,210}})
  eq(p.cell_art,'mcp_sendlist_norm')
  local draws={}
  v.sprite=function(_,name) draws[#draws+1]=name;return false end
  v.rect=function() draws[#draws+1]='fallback' end
  v.text=function() end;v.px=function(_,x) return x end;v.pxx=v.px
  panel.draw_header=dofile('inspector/item_view.lua').draw_header
  panel:draw_header('item','Header',nil,0,220,p,false)
  eq(draws[1],'mcp_sendlist_norm');eq(draws[2],'fallback')
  p=item_palette(theme,{},true);eq(p.has_cell_art,false)
  local unknown=item_palette(theme,{mcp_fxlist_norm={0,0,0}})
  eq(unknown.has_cell_art,false) -- unknown transparent/opaque faces must not invert the panel's safe ink
  -- Too-tall art and large yellow-guide overhangs cannot safely fit an 18 pt header.
  panel.draw_header=function(_,_,_,_,_,_,pal) p=pal end
  v.bitmaps.get=function() return {w=10,h=600,scale=1,over={0,0,0,0}} end
  panel:draw(220,820);eq(p.has_cell_art,false)
  v.bitmaps.get=function() return {w=10,h=54,scale=1,over={0,8,0,0}} end
  panel:draw(220,820);eq(p.has_cell_art,false)
end)

test('Item Properties rejects marker-only list sprites as header/button faces', function()
  for _,layout in ipairs({'frxst','iconex','bit'}) do
    local p=item_palette({layout=layout,colors={mcp_fx_normal={180,180,180}}},
      {mcp_bg={0,0,0},mcp_fxlist_bg={38,38,38},mcp_fxlist_norm={255,255,255},mcp_sendlist_norm={255,255,255}})
    eq(p.has_cell_art,false)
  end
end)

test('Reapertips palettes and dropdown artwork retain their approved treatment', function()
  for _,layout in ipairs({'reapertips','reapertips2'}) do
    local ink={216,216,216}
    local p,panel,v=item_palette({layout=layout,version=2,colors={mcp_fx_normal=ink}},
      {mcp_fxlist_norm={38,38,38},custom_mcp_dropdown_bg={40,40,40},custom_mcp_dropdown_arrow={200,200,200}})
    eq(p.is_rt,true);rgb_eq(p.bg,{61,61,61});rgb_eq(p.field,{37,37,37});rgb_eq(p.text,ink)
    eq(p.has_cell_art,true);eq(p.has_dd_art,true);eq(p.has_dd_arrow,true)
    local drawn,labels={},{}
    v.sprite=function(_,name) drawn[#drawn+1]={name,v.bitmaps.alpha};return true end
    v.text=function(_,s,x,y,w,h,c) labels[s]=c end
    v.hit=function() return {} end
    panel.draw_header=dofile('inspector/item_view.lua').draw_header
    panel:draw_header('item','Item properties',nil,0,220,p,false)
    eq(drawn[1][1],'mcp_fxlist_norm');eq(drawn[1][2],nil)
    rgb_eq(labels['Item properties'],ink);rgb_eq(labels['▸'],ink)
    panel:draw_field('menu',4,20,80,16,'Time',p,{dropdown=true})
    eq(drawn[2][1],'custom_mcp_dropdown_bg');eq(drawn[3][1],'custom_mcp_dropdown_arrow')
  end
end)

-- Fixed layout contracts by default; installed-artwork mode uses the same assertions.
test('Every strip layout translates direct graphics calls exactly once below Item Properties', function()
  local fake=dofile('tests/synthetic.lua')
  local Theme,View,Model=dofile('inspector/theme.lua'),strip_view(),dofile('inspector/model.lua')
  local home=THEME_HOME
  local names={'Default_6.0','Default_7.0','TK Theme Dark','TK Theme Light','80gray v2.2 Classic',
    'theFRXST 3.three','Mydaw','CSIX-SX-dark','CSIX-DM-Onyx','Flat Madness CI 5.1.0 Dark','iconEX Light',
    'nvk_THEME_Dark','nvk_THEME_Light','Horizon_Dark_Theme','Horizon_Theme',
    'WT_Imperial_V5_WIPsnapshot_build','WT_Imperial','Imperial_LCS-mod-dark_v3','ReaTools Dark V2.49.2',
    'paRt - Dark','paRt - Dimmed','paRt - Light','Realogix','Default_3.0','Default_4.0','Echolot_FTC','TK Theme Bit'}
  for _,name in ipairs(names) do
    local h,g=fake.host(),fake.gfx()
    h.GetOS=function() return 'macOS-arm64' end
    h.GetTrackColor=function() return 1 end -- exercises the older Imperials' direct name-band tint
    local t=assert(Theme.resolve(home..name..'.ReaperThemeZip',{cache=h.cache..'/item-offset',mkdir=h.RecursiveCreateDirectory}))
    local v=View.new(h,g,Model.new(h),t,{show_item_props=false,output_strip=false})
    g.w,g.h=244,1040;v:frame()
    -- Force a nonzero seam correction: the ordinary gfx fixture returns one flat tone everywhere.
    local original=v.bitmaps.tone
    v.bitmaps.tone=function(bm,art,left,x,y)
      if y and (x==4 or x==5) and art:match('^mcp_.*bg') then return {y,y,y} end
      return original(bm,art,left,x,y)
    end
    local calls
    for _,kind in ipairs({'rect','line','muladdrect','drawstr'}) do
      g[kind]=function(...)
        if g.dest~=-1 and g.dest~=nil then return end
        local a={...}
        calls[#calls+1]=kind=='drawstr' and {kind,g.y,a[4]} or {kind,a[2],kind=='line' and a[4] or nil}
      end
    end
    local function render(oy)
      calls={};v.ox,v.oy,v.mx,v.my=0,oy,-1,-1;v.hits={};v.bitmaps.oy_px=v:px(oy)
      v:strip(v.snapshot,122,520)
      return calls
    end
    local plain,shifted=render(0),render(74)
    eq(#plain,#shifted);assert(#plain>0,name..' must actually draw')
    for i,a in ipairs(plain) do
      local b=shifted[i];eq(a[1],b[1])
      for j=2,3 do
        if a[j] then assert(b[j]-a[j]==148, name..' '..a[1]..' Y delta '..tostring(b[j]-a[j])) end
      end
    end
  end
end)

test('keep last track: off by default; when on, an unselected track stays on show, guarded, and is dropped once it is gone', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local Model=dofile('inspector/model.lua');local m=Model.new(h)
  -- Off (the default): nothing selected shows nothing, exactly as before
  local s=m:snapshot();eq(s.guid,'{A}');eq(s.held,false);h.selected=nil;eq(m:snapshot(),nil)
  -- On: the last selected track stays, the same token keeps working for direct edits, and a new selection takes over
  m.keep_last=true;h.selected=h.a;s=m:snapshot();eq(s.held,false)
  h.selected=nil;local k=m:snapshot();eq(k.guid,'{A}');eq(k.held,true);assert(m:valid(s) and m:valid(k))
  assert(m:set(k,'B_MUTE',1));eq(h.a.values.B_MUTE,1);eq(h.open,0)
  -- REAPER's selected-track actions would miss it: freeze is refused with a reason, "selected tracks" slot actions do nothing
  h.commands={};local ok,why=m:freeze_track(k,'stereo');eq(ok,false);eq(why,'select');eq(#h.commands,0)
  ok,why=m:freeze_track(s,'unfreeze');eq(ok,false);eq(why,'select');eq(#h.commands,0) -- an older token of the same track too
  local undos=#h.undos
  assert(not m:fx_slot_bypass(k,k.fx[1],false));assert(not m:send_slot_mute(k,k.sends[1],false));eq(#h.undos,undos);eq(h.fx[1].enabled,true)
  assert(m:fx_slot_bypass(k,k.fx[1],true));eq(h.fx[1].enabled,false) -- "all tracks" does not depend on the selection
  h.selected=h.b;local b=m:snapshot();eq(b.guid,'{B}');eq(b.held,false);assert(not m:valid(k))
  h.selected=nil;eq(m:snapshot().guid,'{B}')
  -- Another project tab: nothing of this one is shown there; coming back, the track is on show again
  local p1,p2=h.project,{};h.project=p2;eq(m:snapshot(),nil);h.project=p1;eq(m:snapshot().guid,'{B}')
  -- Deleted: back to "Select a track", and it does not return if the pointer becomes valid again
  local held=m:snapshot();h.b.valid=false;eq(m:snapshot(),nil);assert(not m:valid(held));h.b.valid=true;eq(m:snapshot(),nil)
  -- Same pointer, different track (GUID changed): not shown either
  h.selected=h.a;m:snapshot();h.selected=nil;h.a.guid='{A2}';eq(m:snapshot(),nil);h.a.guid='{A}'
  -- Turned off while holding: nothing shown, and the held token is dead
  h.selected=h.a;m:snapshot();h.selected=nil;held=m:snapshot();assert(held);m.keep_last=false;eq(m:snapshot(),nil);assert(not m:valid(held))

  -- The view: drawn as an unselected strip, Freeze explains itself, "selected tracks" entries are greyed
  h=fake.host();g=fake.gfx();h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local theme=assert(Theme.resolve(os.getenv('HOME')..'/Library/Application Support/REAPER/ColorThemes/Default_7.0.ReaperThemeZip',
    {cache=h.cache..'/freezec',mkdir=function(p) os.execute('mkdir -p "'..p..'"') end}))
  local v=strip_view().new(h,g,Model.new(h),theme,{output_strip=false});v.model.keep_last=true
  local function press(id,cap)
    local hit=assert(v.hits[id],id);g.mouse_x=(hit.x+hit.w/2)*v.scale;g.mouse_y=(hit.y+hit.h/2)*v.scale
    g.mouse_cap=cap;v:frame();g.mouse_cap=0;v:frame()
  end
  local function drawn(text) for _,c in ipairs(g.calls) do if c[1]=='drawstr' and c[2]==text then return true end end return false end
  v:frame();h.selected=nil;g.calls={};v:frame();assert(not drawn('Select a track'));assert(v.snapshot and v.snapshot.held)
  h.commands={};press('freeze',1);eq(#h.commands,0);assert(v.root.notice and v.root.notice.text:find('Select this track'),'freeze says why it did nothing')
  g.menu=0;press('fx1',2);assert(g.menus[#g.menus]:find('|#Bypass FX slot for selected tracks|Bypass FX slot for all tracks',1,true))
  press('send1',2);assert(g.menus[#g.menus]:find('|#Mute send slot for selected tracks|Mute send slot for all tracks',1,true))
  h.selected=h.a;v:frame();press('fx1',2);assert(g.menus[#g.menus]:find('|Bypass FX slot for selected tracks|',1,true))
  eq(#h.undos,0)

  -- The app: unticked menu entry, remembered across a restart
  h=fake.host();g=fake.gfx();local App=dofile('inspector/app.lua');local app=App.new(h,g);assert(app:start())
  eq(app.view.model.keep_last,false);h.selected=nil;app:frame();eq(app.view.snapshot,nil)
  g.menu=0;app:menu();assert(g.menus[#g.menus]:find('|Show last selected track when none is selected|Escape closes Just the Strip|Edit all selected tracks together|Close Just the Strip',1,true))
  g.menu=12;app:menu();eq(app.view.model.keep_last,true);eq(h.ext['JustTheStrip/keep_last_track'],'1')
  g.menu=0;app:menu();assert(g.menus[#g.menus]:find('|!Show last selected track when none is selected|',1,true))
  h.selected=h.a;app:frame();h.selected=nil;app:frame();eq(app.view.snapshot.guid,'{A}');eq(h.ext['JustTheStrip/current_track_guid'],'{A}')
  app:stop()
  local again=App.new(h,g);assert(again:start());eq(again.view.model.keep_last,true)
  g.menu=12;again:menu();eq(again.view.model.keep_last,false);eq(h.ext['JustTheStrip/keep_last_track'],'0');again:stop()
  eq(#h.writes,0)
end)

test('send knob: a double-click sets 0 dB and opens nothing; a single click on it neither picks the output nor opens routing; the name keeps its double-click', function()
  local R=send_rig();local h,g,v=R.h,R.g,R.v;h.hw=false;v:frame()
  local hit=v.hits.send1;local knob=assert(hit.grab.knob,'the send row carries its knob')
  assert(knob.x>=hit.x and knob.x+knob.w<=hit.x+hit.w,'knob inside its row')
  local kx,ky=knob.x+knob.w/2,hit.y+hit.h/2
  local function knob_click(cap) R.mouse(kx,ky,1|(cap or 0));R.release() end
  h.touched=h.a;h.clock=100;local w,u=R.state()
  knob_click();eq(v.choice['{A}'],nil);assert(not h.commands);eq(#h.writes,w)        -- one click: nothing
  h.clock=100.2;knob_click()                                                          -- two: 0 dB
  eq(R.vol.send,1);eq(#h.writes,w+1);eq(h.undos[#h.undos],'Just the Strip: send volume');eq(h.open,0)
  assert(not h.commands,'no routing window');eq(v.choice['{A}'],nil)
  h.clock=100.3;knob_click();eq(#h.writes,w+1)                                        -- a third is a fresh single click
  h.clock=110;knob_click();h.clock=110.1;knob_click();eq(#h.writes,w+1)               -- already 0 dB: no undo point
  -- the name still opens routing on a double-click, and Shift on the knob is still the mixer's mute
  local x,y=R.center('send1');assert(x<knob.x)
  h.clock=120;R.press('send1');R.release();h.clock=120.2;R.press('send1');R.release();eq(h.commands[#h.commands],40293);eq(R.vol.send,1)
  h.clock=130;knob_click(8);eq(h.send.mute,1);knob_click(8)
  -- a click on the name and then one on the knob (or the reverse) is no double-click of either kind
  R.vol.send=.5;v:frame();local n=#h.commands
  h.clock=132;R.press('send1');R.release();h.clock=132.1;knob_click();eq(R.vol.send,.5);eq(#h.commands,n)
  h.clock=134;knob_click();h.clock=134.1;R.press('send1');R.release();eq(R.vol.send,.5);eq(#h.commands,n)
  R.vol.send=1;v:frame()
  -- a hardware output's knob too (category 1)
  h.hw=true;v:frame();eq(v.snapshot.sends[1].kind,'hw')
  local hk=assert(v.hits.send1.grab.knob);local hy=v.hits.send1.y+v.hits.send1.h/2
  h.clock=140;R.mouse(hk.x+2,hy,1);R.release();h.clock=140.1;R.mouse(hk.x+2,hy,1);R.release();eq(R.vol.hw,1)
  -- dragging from the knob is still the level drag
  h.hw=false;v:frame();R.mouse(kx,ky,1);R.mouse(kx,ky+30,1);R.release();assert(R.vol.send<1)
end)

test('typed values: volume, pan and width text is read as REAPER prints it; anything else is refused', function()
  local V=strip_view()
  local function near(a,b) assert(a and math.abs(a-b)<1e-9,tostring(a)..' ~= '..tostring(b)) end
  near(V.parse_gain('0'),1);near(V.parse_gain('-6'),10^(-6/20));near(V.parse_gain('+3 dB'),10^(3/20));near(V.parse_gain('-4,5dB'),10^(-4.5/20))
  eq(V.parse_gain('-inf'),0);eq(V.parse_gain(' -INF '),0)
  for _,bad in ipairs({'','loud','--3','3 dBFS','nan','1e999'}) do eq(V.parse_gain(bad),nil) end
  near(V.parse_pan('center'),0);near(V.parse_pan('C'),0);near(V.parse_pan('0'),0)
  near(V.parse_pan('30L'),-.3);near(V.parse_pan('30%L'),-.3);near(V.parse_pan('L30'),-.3);near(V.parse_pan('100% right'),1);near(V.parse_pan('45R'),.45)
  near(V.parse_pan('-50'),-.5);near(V.parse_pan('12.5'),.125)
  for _,bad in ipairs({'','left-ish','101R','-3L','150','L'}) do eq(V.parse_pan(bad),nil) end
  near(V.parse_width('85W'),.85);near(V.parse_width('-100%'),-1);near(V.parse_width('0'),0)
  for _,bad in ipairs({'','wide','101'}) do eq(V.parse_width(bad),nil) end
end)

test('typed values: double-clicking the pan text or the volume readout asks for a value; one undo point, bounded, cancel and nonsense change nothing', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local env={cache=h.cache..'/typed',mkdir=h.RecursiveCreateDirectory}
  local dir=h.GetResourcePath()..'/ColorThemes/'
  local under_text=0
  for _,path in ipairs({REAPERTIPS,dir..'Reapertips Theme.ReaperThemeZip',dir..'Default_6.0.ReaperThemeZip',dir..'Default_7.0.ReaperThemeZip'}) do
    h.a.values.D_VOL=1;h.a.values.D_PAN=0;h.a.values.I_PANMODE=3;h.master.values.D_VOL=1;h.writes={};h.undos={}
    local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),assert(Theme.resolve(path,env)))
    g.ext_retina=2;g.w=360;g.h=1800;v:frame()
    local asked,reply,title={},nil,nil
    h.GetUserInputs=function(t,_,_,current) asked[#asked+1]=current;title=t;return reply~=nil,reply end
    local function double(id)
      local hit=assert(v.hits[id],id..' in '..path);g.mouse_x=(hit.x+hit.w/2)*2;g.mouse_y=(hit.y+hit.h/2)*2
      g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame();local once=#asked
      g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame();return once
    end
    local w
    if v.hits['type:D_VOL'] then
      -- the text is clicked before the control it sits on: it is the last hit under the pointer
      local lab=v.hits['type:D_VOL'];local top
      for _,hit in ipairs(v.order) do if lab.x+lab.w/2>=hit.x and lab.x+lab.w/2<hit.x+hit.w and lab.y+lab.h/2>=hit.y and lab.y+lab.h/2<hit.y+hit.h then top=hit end end
      eq(top and top.id,lab.id)
      reply='-6';local once=double('type:D_VOL');eq(once,0);eq(#asked,1);eq(asked[1],'0.00');eq(title,'Volume')
      assert(math.abs(h.a.values.D_VOL-10^(-6/20))<1e-9);eq(#h.undos,1);eq(h.open,0)
      reply='+40';h.clock=h.clock+1;double('type:D_VOL');assert(math.abs(h.a.values.D_VOL-10^(12/20))<1e-9,'bounded at +12 dB')
      reply='-inf';h.clock=h.clock+1;double('type:D_VOL');eq(h.a.values.D_VOL,0)
      w=#h.writes
      reply=nil;h.clock=h.clock+1;double('type:D_VOL');eq(#h.writes,w)                 -- cancelled
      reply='quiet';h.clock=h.clock+1;double('type:D_VOL');eq(#h.writes,w);assert(v.notice and v.notice.text:find('quiet',1,true))
    else assert(path:find('Default_7',1,true),'only Default 7 without its verbose labels prints no volume text: '..path) end
    if v.hits['type:D_PAN'] then
      reply='30L';h.clock=h.clock+1;double('type:D_PAN');eq(title,'Pan');eq(asked[#asked],'center');assert(math.abs(h.a.values.D_PAN+.3)<1e-9)
      v:frame();reply='center';h.clock=h.clock+1;double('type:D_PAN');eq(asked[#asked],'30%L');eq(h.a.values.D_PAN,0)
    else assert(path:find('Default_7',1,true),'only Default 7 without verbose labels prints no pan text: '..path) end
    -- the pan text owns only its double-click: a drag from it still pans, a right-click still opens the pan menu
    local pt,ph=v.hits['type:D_PAN'],v.hits.D_PAN
    if pt and pt.x+pt.w/2>=ph.x and pt.x+pt.w/2<ph.x+ph.w and pt.y+pt.h/2>=ph.y and pt.y+pt.h/2<ph.y+ph.h then
      local px,py=(pt.x+pt.w/2)*2,(pt.y+pt.h/2)*2
      h.clock=h.clock+1;h.a.values.D_PAN=0;v:frame();local n=#asked
      g.mouse_x,g.mouse_y=px,py;g.mouse_cap=1;v:frame();g.mouse_x=px+40;v:frame();g.mouse_cap=0;v:frame()
      assert(h.a.values.D_PAN>0,'a drag from the pan text pans: '..path);eq(#asked,n)
      h.clock=h.clock+1;g.mouse_x=px;g.menus=nil;g.mouse_cap=2;v:frame();g.mouse_cap=0;v:frame()
      assert(g.menus and g.menus[#g.menus]:find('Pan mode: ',1,true),'pan menu under the pan text: '..path)
      h.a.values.D_PAN=0;v:frame();under_text=under_text+1
    end
    -- the output strip's readout is the master's own
    local out=v.hits['out:type:D_VOL']
    if out then w=#h.writes;reply='-3';h.clock=h.clock+1;double('out:type:D_VOL');eq(h.writes[#h.writes][1],h.master);eq(#h.writes,w+1) end
    eq(h.open,0)
  end
  assert(under_text>=2,'the pan text sits on its control in the Reapertips layouts at least')
end)

test('control menus: mute, solo, monitor, record, automation and name right-clicks open their own menu, not the strip options', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua')
  local strip_menu=0
  local v=strip_view().new(h,g,dofile('inspector/model.lua').new(h),assert(Theme.resolve(REAPERTIPS)),{menu=function() strip_menu=strip_menu+1 end})
  g.ext_retina=2;g.w=360;g.h=1400;v:frame()
  local function right(id,choice)
    local hit=assert(v.hits[id],id);g.mouse_x=(hit.x+hit.w/2)*2;g.mouse_y=(hit.y+hit.h/2)*2
    g.menu=choice or 0;g.mouse_cap=2;v:frame();g.mouse_cap=0;v:frame();g.menu=0
    return g.menus and g.menus[#g.menus]
  end
  h.GetTrack=function(_,i) return i==0 and h.a or h.b end
  -- mute: this track, the others, everyone
  eq(right('B_MUTE'),'Mute|Mute all others|Mute exclusive (unmute all others)||Unmute all tracks');eq(strip_menu,0);eq(#h.writes,0)
  right('B_MUTE',2);eq(h.a.values.B_MUTE,0);eq(h.b.values.B_MUTE,1);eq(#h.undos,1)
  right('B_MUTE',3);eq(h.a.values.B_MUTE,1);eq(h.b.values.B_MUTE,0);eq(#h.undos,2)
  assert(right('B_MUTE'):find('^!Mute|'))
  right('B_MUTE',4);eq(h.a.values.B_MUTE,0);eq(h.b.values.B_MUTE,0);eq(#h.undos,3)
  right('B_MUTE',4);eq(#h.undos,3)                                                   -- nothing muted: no undo point
  -- solo: its kinds, exclusive, defeat
  eq(right('I_SOLO'),'Solo in place|Solo (ignore routing)|Solo exclusive (unsolo all others)||Solo defeat||Unsolo all tracks')
  right('I_SOLO',1);eq(h.a.values.I_SOLO,2);assert(right('I_SOLO'):find('^!Solo in place|'))
  right('I_SOLO',2);eq(h.a.values.I_SOLO,1)
  h.b.values.I_SOLO=2;right('I_SOLO',3);eq(h.a.values.I_SOLO,1);eq(h.b.values.I_SOLO,0)
  right('I_SOLO',4);eq(h.a.values.B_SOLO_DEFEAT,1);right('I_SOLO',5);eq(h.a.values.I_SOLO,0)
  -- monitor and automation
  assert(right('I_RECMON'):find('Monitor input: on|Monitor input: tape auto style||Monitor track media when recording',1,true))
  right('I_RECMON',3);eq(h.a.values.I_RECMON,2);right('I_RECMON',4);eq(h.a.values.I_RECMONITEMS,1)
  assert(right('I_AUTOMODE'):find('Trim/Read|Read|Touch',1,true));right('I_AUTOMODE',3);eq(h.a.values.I_AUTOMODE,2)
  -- record arm and input: REAPER's own record menu for the selected track on show, at the pointer; its own choices without it
  assert(right('I_RECARM'):find('Record armed||Monitor input: off',1,true))
  local shown={}
  h.GetMousePosition=function() return 640,480 end
  h.ShowPopupMenu=function(name,x,y,hwnd,ctx) shown[#shown+1]={name,x,y,hwnd,ctx} end
  local menus=#g.menus
  right('I_RECARM');eq(shown[1][1],'track_input');eq(shown[1][2],640);eq(shown[1][3],480);eq(shown[1][5],h.a);eq(#g.menus,menus)
  right('I_RECINPUT');eq(shown[2][1],'track_input')
  right('name');eq(shown[3][1],'track_panel');eq(shown[3][5],h.a);eq(strip_menu,0)
  -- the output strip's track is not the selection: never REAPER's menus (which may act on the selection), and no solo menu for the master
  right('out:B_MUTE');eq(g.menus[#g.menus],'Mute');eq(#shown,3)
  eq(v.hits['out:I_SOLO'],nil)
  -- a track kept on show while nothing is selected: its own record menu, the strip's menu on the name
  v.model.keep_last=true;h.selected=nil;v:frame();eq(v.snapshot.guid,'{A}')
  right('I_RECARM');eq(#shown,3);assert(g.menus[#g.menus]:find('Record armed',1,true))
  right('name');eq(#shown,3);eq(strip_menu,1)
  h.selected=h.a;v:frame()
  -- controls REAPER gives no menu, and the empty background, keep the strip's options
  right('B_PHASE');eq(strip_menu,2)
  eq(h.open,0)
end)

test('ganging: off by default; when on, drags move the other selected tracks by the same amount, buttons and typed values set them alike, one undo point each', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local c={guid='{C}',name='Third',valid=true,values={D_VOL=1,D_PAN=0,B_MUTE=0,I_SOLO=0}}
  local sel={h.a,h.b}
  h.GetSelectedTrack2=function() return sel[1] end
  h.CountSelectedTracks=function() return #sel end
  h.GetSelectedTrack=function(_,i) return sel[i+1] end
  local Model=dofile('inspector/model.lua');local m=Model.new(h)
  local function near(a,b) assert(math.abs(a-b)<1e-9,tostring(a)..' ~= '..tostring(b)) end
  -- off: only the inspected track
  local s=m:snapshot();assert(m:set(s,'D_VOL',.5));eq(h.b.values.D_VOL,1);eq(#m:gang_start(s,'D_VOL').list,0)
  assert(m:toggle(s,'B_MUTE'));eq(h.b.values.B_MUTE,0);m:toggle(s,'B_MUTE');m:set(s,'D_VOL',1)
  -- on: buttons and plain sets reach every selected track, in one undo block
  m.gang=true;h.writes={};h.undos={}
  s=m:snapshot();assert(m:toggle(s,'B_MUTE'));eq(h.a.values.B_MUTE,1);eq(h.b.values.B_MUTE,1);eq(#h.undos,1);eq(#h.writes,2);eq(h.open,0)
  eq(c.values.B_MUTE,0)                                                              -- not selected: untouched
  h.b.values.B_MUTE=0;s=m:snapshot();assert(m:toggle(s,'B_MUTE'));eq(h.a.values.B_MUTE,0);eq(h.b.values.B_MUTE,0);eq(#h.writes,3) -- already there: not rewritten
  -- a drag keeps the tracks' offsets: the same decibels from where each stood, through -inf and back
  h.b.values.D_VOL=.5;s=m:snapshot();local gang=assert(m:gang_start(s,'D_VOL'));eq(#gang.list,1)
  assert(m:set(s,'D_VOL',.5,gang));near(h.b.values.D_VOL,.25)
  assert(m:set(s,'D_VOL',0,gang));eq(h.b.values.D_VOL,0)
  assert(m:set(s,'D_VOL',2,gang));near(h.b.values.D_VOL,1)
  assert(m:set(s,'D_VOL',10^(12/20),gang));near(h.a.values.D_VOL,10^(12/20));near(h.b.values.D_VOL,.5*10^(12/20))
  h.a.values.D_VOL=1;h.b.values.D_VOL=1
  -- pans move by the same amount, each bounded; a follower in another pan mode is left alone
  h.a.values.I_PANMODE=3;h.b.values.I_PANMODE=3;h.b.values.D_PAN=.8
  s=m:snapshot();gang=m:gang_start(s,'D_PAN');assert(m:set(s,'D_PAN',.5,gang));near(h.b.values.D_PAN,1)
  assert(m:set(s,'D_PAN',-.25,gang));near(h.b.values.D_PAN,.55)
  h.b.values.I_PANMODE=6;local before=h.b.values.D_PAN;assert(m:set(s,'D_PAN',.1,gang));eq(h.b.values.D_PAN,before)
  h.b.values.I_PANMODE=3
  -- a follower that is gone, or replaced by another track at the same pointer, is skipped
  s=m:snapshot();gang=m:gang_start(s,'D_VOL');h.b.guid='{B2}';assert(m:set(s,'D_VOL',.5,gang));eq(h.b.values.D_VOL,1);h.b.guid='{B}'
  h.b.valid=false;s=m:snapshot();assert(m:set(s,'D_VOL',.7));eq(h.b.values.D_VOL,1);h.b.valid=true
  -- a fader dragged up from -inf has no amount to pass on: the others stay where they are
  h.a.values.D_VOL=0;h.b.values.D_VOL=1;s=m:snapshot();gang=m:gang_start(s,'D_VOL')
  assert(m:set(s,'D_VOL',.1,gang));near(h.a.values.D_VOL,.1);eq(h.b.values.D_VOL,1)
  h.a.values.D_VOL=1
  -- the drag's company is fixed when it starts: a follower deselected meanwhile drops out, a track selected later does not join
  c.values.D_VOL=1;sel={h.a,h.b,c};s=m:snapshot();gang=m:gang_start(s,'D_VOL');eq(#gang.list,2)
  sel={h.a,h.b};assert(m:set(s,'D_VOL',.5,gang));near(h.b.values.D_VOL,.5);eq(c.values.D_VOL,1)
  h.a.values.D_VOL=1;h.b.values.D_VOL=1
  sel={h.a};s=m:snapshot();gang=m:gang_start(s,'D_VOL');eq(#gang.list,0)
  sel={h.a,h.b};assert(m:set(s,'D_VOL',.5,gang));eq(h.b.values.D_VOL,1)
  h.a.values.D_VOL=1
  -- stale inspected track: nothing anywhere
  local w=#h.writes;s=m:snapshot();sel={h.b,h.a};eq(m:set(s,'D_VOL',.3),false);eq(#h.writes,w);sel={h.a,h.b}
  -- the output strip and a track kept on show never gang
  s=m:snapshot();local o=m:output_snapshot(s,h.master);w=#h.writes;assert(m:set(o,'D_VOL',.5));eq(#h.writes,w+1);eq(h.writes[#h.writes][1],h.master)
  m.keep_last=true;m:snapshot();local held_sel=sel;sel={};h.GetSelectedTrack2=function() return nil end
  s=m:snapshot();eq(s.held,true);eq(#m:followers(s),0)
  h.GetSelectedTrack2=function() return sel[1] end;sel=held_sel;m.keep_last=false
  -- a setter that throws still closes its undo block
  local set=h.SetMediaTrackInfo_Value;h.SetMediaTrackInfo_Value=function() error('boom') end
  s=m:snapshot();eq(m:set(s,'D_VOL',.9),false);eq(h.open,0);h.SetMediaTrackInfo_Value=set

  -- through the strip: a fader drag with the option on moves both, and the app remembers the option
  g=fake.gfx();h.ext={};h.selected=h.a
  local App=dofile('inspector/app.lua');local app=App.new(h,g);assert(app:start());eq(app.view.model.gang,false)
  g.menu=0;app:menu();assert(g.menus[#g.menus]:find('|Edit all selected tracks together|Close Just the Strip',1,true))
  g.menu=14;app:menu();eq(app.view.model.gang,true);eq(h.ext['JustTheStrip/gang_selected'],'1')
  g.menu=0;app:menu();assert(g.menus[#g.menus]:find('|!Edit all selected tracks together|',1,true))
  local v=app.view;h.a.values.D_VOL=1;h.b.values.D_VOL=.5;app:frame()
  local hit=v.hits.D_VOL;local x,y=hit.x+hit.w/2,hit.fader_y
  local function mouse(yy,cap) g.mouse_x=x*v.scale;g.mouse_y=yy*v.scale;g.mouse_cap=cap;app:frame() end
  mouse(y,1);mouse(y+40,1);mouse(y+40,0)
  assert(h.a.values.D_VOL<1);near(h.b.values.D_VOL,.5*h.a.values.D_VOL)
  app:stop()
  local again=App.new(h,g);assert(again:start());eq(again.view.model.gang,true)
  g.menu=14;again:menu();eq(again.view.model.gang,false);eq(h.ext['JustTheStrip/gang_selected'],'0');again:stop()
end)

test('rack cells start where each theme\'s script puts its rack: Reapertips v1.95 3.5 pt in from both edges, Default 7 2 pt, Default 6 1.5 pt, v1.90 at the edge; never left of the strip', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.GetOS=function() return 'macOS-arm64' end
  local Theme=dofile('inspector/theme.lua');local View=strip_view()
  local env={cache=h.cache..'/inset',mkdir=h.RecursiveCreateDirectory}
  local function cells(path,name)
    local theme=assert(Theme.resolve(path,env))
    local v=View.new(h,g,dofile('inspector/model.lua').new(h),theme,{output_strip=false})
    g.ext_retina=2;g.w=244;g.h=1800;g.blits={};g.images={};v:frame()
    local img
    for i,p in pairs(g.images) do if p:match(name..'%.png$') then img=i end end
    assert(img,name..' not loaded for '..path)
    local x0,x1
    for _,b in ipairs(g.blits) do
      if b[1]==img and not (b[8]==0 and b[9]==0) then local x,w=b[8],b[10]; -- (blits to the origin measure the art off screen)
       x0=math.min(x0 or x,x);x1=math.max(x1 or x+w,x+w) end
    end
    return theme.layout,x0,x1
  end
  local dir=h.GetResourcePath()..'/ColorThemes/'
  for _,name in ipairs({'mcp_fxlist_norm','mcp_sendlist_norm'}) do
    local layout,x0,x1=cells(dir..'Reapertips Theme.ReaperThemeZip',name)
    eq(layout,'reapertips2');eq(x0,7);eq(x1,244-7)
  end
  -- the other shared racks: their left end is on the strip (it used to start 1 pt outside it), their right end where it was
  for _,case in ipairs({{REAPERTIPS,'reapertips',0},{dir..'Default_6.0.ReaperThemeZip','reapertips',3},{dir..'Default_7.0.ReaperThemeZip','default7',4}}) do
    local layout,x0,x1=cells(case[1],'mcp_fxlist_norm');eq(layout,case[2]);eq(x0,case[3]);eq(x1,244-6)
    layout,x0,x1=cells(case[1],'mcp_sendlist_norm');eq(x0,case[3]);eq(x1,244-8)
  end
end)

test('send drag feel: a quick drag belongs to the row the pointer rested on, a small move already drags, and neither a held press nor a drag is half a double-click', function()
  local R=send_rig();local h,g,v=R.h,R.g,R.v;h.hw=false;v:frame()
  eq(v.snapshot.sends[1].kind,'send')
  local x,y=R.center('send1');local map=v.mapping
  h.touched=h.a;h.clock=100
  -- the pointer rests on the send; by the frame that shows the button down it is already 30 pt up, over an insert
  R.mouse(x,y,0);R.mouse(x,y,0)
  local over=v.hits.fx3 or v.hits.fx2;assert(y-30<over.y+over.h or y-30<v.hits.send1.y,'30 pt up is off the row')
  local w=#h.writes
  R.mouse(x,y-30,1)
  eq(#h.writes,w+1);eq(h.writes[#h.writes][3],'D_VOL');assert(math.abs(R.vol.send-map.to_gain(map.to_position(.5)+30/120))<1e-9,'the whole travel counts')
  R.mouse(x,y-30,0);eq(#h.writes,w+1);assert(not h.commands,'nothing was clicked');eq(v.choice['{A}'],nil)
  -- ... but a pointer that was on its way (not at rest) clicks what it reaches, and so does one that came from far away
  R.vol.send=.5;v:frame();w=#h.writes
  local ax,ay=R.center('sendadd3')
  R.mouse(x,y,0);R.mouse(x,y+8,0);R.mouse(ax,ay,1);R.release();eq(h.commands[#h.commands],40293);eq(#h.writes,w)
  local n=#h.commands
  local fxx,fxy=R.center('fx1');assert(y-fxy>48)
  R.mouse(x,y,0);R.mouse(x,y,0);h.clock=103;R.mouse(fxx,fxy,1);R.release();eq(h.writes[#h.writes][1],'fx');eq(R.vol.send,.5)
  -- a 2 pt move is a drag already (no click on release)
  w=#h.writes;h.clock=110;R.mouse(x,y,0);R.mouse(x,y,1);R.mouse(x,y-2,1);R.release()
  eq(#h.writes,w+1);assert(R.vol.send>.5);eq(v.choice['{A}'],nil);eq(#h.commands,n)
  -- a drag, then a click straight after: one click (the output strip), not a double-click (routing)
  h.clock=110.1;R.mouse(x,y,0);R.mouse(x,y,1);R.release();eq(v.choice['{A}'],h.b);eq(#h.commands,n)
  -- pressed, held, let go without moving: nothing, and not the first half of a double-click either
  v.choice['{A}']=nil;h.clock=120;R.mouse(x,y,0);R.mouse(x,y,1);h.clock=120.8;R.release();eq(v.choice['{A}'],nil);eq(#h.commands,n)
  h.clock=120.9;R.mouse(x,y,1);R.release();eq(v.choice['{A}'],h.b);eq(#h.commands,n)
  eq(h.open,0)
end)

test('send level bar: from the cell\'s left end, as long as the level is high on the fader, in the destination\'s colour at 40%; none at -inf or for MIDI', function()
  local R=send_rig();local h,g,v=R.h,R.g,R.v;h.hw=false
  local function bars()
    g.calls={};v:frame()
    local out,cur={}
    for _,c in ipairs(g.calls) do if c[1]=='set' then cur=c elseif c[1]=='rect' and cur and cur[5]==.4 then out[#out+1]={cur,c} end end
    return out
  end
  local map=v.mapping
  R.vol.send=1;local b=bars();eq(#b,1)
  local row=v.hits.send1
  local full=b[1][2][4]/map.to_position(1)
  assert(b[1][2][2]>=row.x*2-4 and b[1][2][2]<=row.x*2+16,'starts at the cell\'s left end')
  assert(full<=row.w*2+1 and full>=row.w*2-24,'0 dB is its share of the cell: '..full)
  assert(b[1][2][3]>=row.y*2-2 and b[1][2][3]+b[1][2][5]<=(row.y+row.h)*2+2,'inside the row')
  eq(math.floor(b[1][1][2]*255+.5),128)                                           -- no colour: grey
  R.vol.send=.25;local q=bars();assert(math.abs(q[1][2][4]-full*map.to_position(.25))<=1,'shorter when lower')
  R.vol.send=0;eq(#bars(),0)
  R.vol.send=1;h.GetTrackColor=function(t) return t==h.b and 7 or 0 end;b=bars();eq(#b,1)
  eq(math.floor(b[1][1][2]*255+.5),204);eq(math.floor(b[1][1][3]*255+.5),179)     -- the destination's colour (the host's stand-in)
  h.hw=true;R.vol.hw=1;b=bars();eq(#b,2);eq(math.floor(b[1][1][2]*255+.5),128)    -- a hardware output: grey
  eq(#h.writes,0)
end)

test('Item Properties palette: Neptune, reARK, PhaseLab and CSIX take the strip\'s own dark tone; Default 6 keeps its rack backing', function()
  local ink={205,205,205}
  local function pal(theme,tones) theme.colors=theme.colors or {mcp_fx_normal=ink};return (item_palette(theme,tones)) end
  -- Default 6: backing 72, strip 51: close enough, unchanged
  rgb_eq(pal({layout='reapertips',stock6=true},{mcp_extmixbg={72,72,72},mcp_bg={51,51,51},mcp_fxlist_norm={38,38,38}}).bg,{72,72,72})
  -- Neptune (pale backing) and reARK (black backing): the strip's background
  rgb_eq(pal({layout='reapertips',stock6=true},{mcp_extmixbg={101,101,101},mcp_bg={53,53,53},mcp_fxlist_norm={50,50,50}}).bg,{53,53,53})
  rgb_eq(pal({layout='reapertips',stock6=true},{mcp_extmixbg={0,0,0},mcp_bg={51,51,51},mcp_fxlist_norm={49,73,70}}).bg,{51,51,51})
  -- PhaseLab: its list backdrop; its mixer background image is white and never used
  rgb_eq(pal({layout='reapertips',stock6=true,compact6=true},{mcp_extmixbg={71,73,76},mcp_fxlist_bg={37,39,42},mcp_bg={255,255,255},mcp_fxlist_norm={35,37,40}}).bg,{37,39,42})
  -- CSIX: whichever strip image is not clear, then light ink on it (headers and triangles included)
  local seltrack={205,205,205}
  local function csix(tones) return pal({layout='generic',full_art=true,csix={},colors={mcp_fx_normal={204,204,204},col_seltrack=seltrack,col_mixerbg={57,60,64}}},tones) end
  local p=csix({mcp_bgsel={31,36,42},mcp_bg={0,0,0},mcp_fxlist_norm={51,51,51}})
  rgb_eq(p.bg,{31,36,42});assert(p.text[1]>180 and p.cell_text[1]>180,'light ink on the dark panel and its headers')
  rgb_eq(csix({mcp_bgsel={0,0,0},mcp_bg={32,36,41},mcp_fxlist_norm={255,255,255}}).bg,{32,36,41})
  rgb_eq(csix({mcp_bgsel={0,0,0},mcp_bg={0,0,0},mcp_fxlist_norm={51,51,51}}).bg,{57,60,64})
  -- CSIX AE/SX: dark editions go to 60% of the strip's background; light editions keep their list backdrop
  rgb_eq(pal({layout='csixsx'},{mcp_fxlist_bg={85,85,85},mcp_bg={59,63,67},mcp_fxlist_norm={51,51,51}}).bg,{35,38,40})
  rgb_eq(pal({layout='csixsx'},{mcp_fxlist_bg={206,206,206},mcp_bg={134,135,131},mcp_fxlist_norm={0,0,0}}).bg,{206,206,206})
  -- another theme under the artwork experiment keeps the selection colour
  rgb_eq(pal({layout='generic',full_art=true,colors={mcp_fx_normal=ink,col_seltrack=seltrack}},{mcp_bg={31,36,42},mcp_fxlist_norm={51,51,51}}).bg,seltrack)
end)

test('send drag holds hover on its row and a press seen late on a clickable slot waits to see which was meant', function()
  local R=send_rig();local h,g,v=R.h,R.g,R.v;h.hw=false;h.touched=h.a;v:frame()
  local x,y=R.center('send1');local map=v.mapping
  local fx=v.hits.fx2;local fy=fx.y+fx.h/2;assert(fy<y)
  -- dragged up over an insert: the strip's own pointer stays on the send (hover is drawn from it)
  R.mouse(x,y,0);R.mouse(x,y,0);R.mouse(x,y,1);R.mouse(x,y-10,1)
  R.mouse(x,fy,1)
  eq(v.mx,x);eq(v.my,y);assert(v.drag and v.drag.moved)
  assert(math.abs(R.vol.send-map.to_gain(map.to_position(.5)+(y-fy)/120))<1e-9,'the real pointer still sets the level')
  R.release();eq(v.choice['{A}'],nil);assert(not h.commands)
  -- still moving over the send, then seen down on an empty send slot: a drag if it goes on moving ...
  R.vol.send=.5;v:frame()
  local ax,ay=R.center('sendadd3');assert((ax-x)^2+(ay-(y+3))^2<48^2)
  local w=#h.writes
  h.clock=200;R.mouse(x,y+6,0);R.mouse(x,y+3,0);R.mouse(ax,ay,1)
  assert(v.drag and v.drag.pending);assert(not h.commands,'not clicked on the press')
  R.mouse(ax,ay+10,1);assert(#h.writes>w)
  assert(math.abs(R.vol.send-map.to_gain(map.to_position(.5)-(ay+10-(y+3))/120))<1e-9,'the travel from where it was over the send')
  R.release();assert(not h.commands)
  -- ... and the click on that slot if it does not
  R.vol.send=.5;v:frame();w=#h.writes
  h.clock=210;R.mouse(x,y+6,0);R.mouse(x,y+3,0);R.mouse(ax,ay,1);R.release()
  eq(h.commands[#h.commands],40293);eq(#h.writes,w)
end)

test('send names: disabled or narrow output strip never makes a single click open routing, including MIDI output', function()
  for _,mode in ipairs({'wide','narrow','off'}) do
    for _,kind in ipairs({'send','hw','midi'}) do
      local R=send_rig(mode=='narrow' and 171 or 180);local h,v=R.h,R.v
      if mode=='off' then v.options.output_strip=false end
      if kind=='midi' then
        h.a.values.I_MIDIHWOUT=0;h.GetMIDIOutputName=function() return true,'MIDI Interface' end
      end
      v:frame();h.touched=h.a;h.clock=100
      local id=kind=='hw' and 'send1' or 'send2';eq(v.snapshot.sends[tonumber(id:sub(-1))].kind,kind)
      R.mouse(0,0,0);R.press(id);R.release();assert(not h.commands,'single click must not open Routing: '..mode..' '..kind)
      if kind=='send' and mode=='wide' then eq(v.choice['{A}'],h.b) else eq(v.choice['{A}'],nil) end
      h.clock=100.1;R.press(id);R.release();eq(#h.commands,1);eq(h.commands[1],40293)
      -- Modifier double-clicks must not invoke the name's Routing action, even for non-draggable MIDI output.
      for _,cap in ipairs({4,8,16,8|16}) do
        if kind=='midi' then
          h.clock=h.clock+1;R.press(id,cap);R.release();h.clock=h.clock+.1;R.press(id,cap);R.release()
          eq(#h.commands,1)
        end
      end
      h.clock=h.clock+1;R.mouse(0,0,0)
      v.send_offset=#v.snapshot.sends;v:frame() -- expose the trailing empty slot even when every visible row was occupied
      local empty
      for i=1,v.send_box.rows do if v.hits['sendadd'..i] then empty='sendadd'..i;break end end
      assert(empty,'empty send slot is reachable');R.press(empty);R.release();eq(#h.commands,2);eq(h.commands[2],40293)
      eq(h.open or 0,0)
    end
  end
end)

-- These tests exercise the knob-mode request, not native cursor hiding or virtualized OS input.
test('send knob mode: starts only after movement, survives host-preserved capture bits and releases cleanly with Item Properties visible', function()
  for _,case in ipairs({{'macOS-arm64',2},{'OSX64',1},{'Win64',1},{'Other',1}}) do
    local R=send_rig();local h,g,v=R.h,R.g,R.v
    h.hw=false;h.GetOS=function() return case[1] end
    g.ext_retina=case[2];g.w=360*case[2];g.h=700*case[2];v:frame();eq(v.scale,case[2])
    attach_items(h,{});v:frame();assert(v.top_h>0,'visible Item Properties headers above the strip')
    local x,y=R.center('send1');local start=v.mapping.to_position(.5)
    R.mouse(x,y,0);R.press('send1')
    local d=assert(v.drag);eq(d.moved,false);eq(g.mouse_cap&65536,0);eq(d.last_y,y)
    R.mouse(x,y-6,1);eq(g.mouse_cap,1|65536);eq(d.last_y,y-6)
    v:frame();eq(v.drag,d);eq(g.mouse_cap,1|65536) -- host leaves the script-set bit in place
    eq(v.mx,x);eq(v.my,y);eq(d.pin.y,y);eq(d.hit.id,'send1')
    assert(math.abs(R.vol.send-v.mapping.to_gain(start+6/120))<1e-9,'stationary frame adds no travel or panel-height offset')
    R.mouse(x,y-12,1|8|65536);eq(g.mouse_cap,1|8|65536);eq(v.drag,d)
    local expected=v.mapping.to_gain(start+(6+6*.1)/120)
    assert(math.abs(R.vol.send-expected)<1e-9,'Shift fine drag ignores the capture bit')
    v:frame();eq(g.mouse_cap,1|8|65536);eq(v.drag,d)
    R.mouse(x,y-12,8|65536) -- host preserves knob mode even when the button comes up
    eq(g.mouse_cap,8);eq(v.drag,nil);eq(v.model.drag_edit,nil)
    assert(math.abs(R.vol.send-expected)<1e-9);eq(#h.undos,1);eq(h.open,0);assert(not h.commands)
    -- The cached previous cap can still contain the knob bit; the next press must be a clean single click.
    h.touched=h.a;h.clock=h.clock+1
    R.mouse(x,y,1);assert(v.drag and not v.drag.moved);eq(g.mouse_cap&65536,0)
    R.release();eq(v.choice['{A}'],h.b);assert(not h.commands)
    h.clock=h.clock+.1;R.press('send1');R.release();eq(#h.commands,1);eq(h.commands[1],40293)
  end
end)

test('send knob mode: release and cancellation clear only the knob bit and finish Undo once', function()
  for _,why in ipairs({'release-update','clear','selection','route','menu'}) do
    local R=send_rig();local h,g,v=R.h,R.g,R.v;h.hw=false;v:frame()
    local x,y=R.center('send1')
    R.mouse(x,y,0);R.press('send1');R.mouse(x,y-6,1)
    eq(g.mouse_cap,1|65536);local d=assert(v.drag);local w=#h.writes
    if why=='release-update' then
      g.mouse_cap=8|65536
      assert(v:grab_update(d,g.mouse_cap,true));eq(g.mouse_cap,8)
      v:clear_drag()
    elseif why=='clear' then
      g.mouse_cap=1|8|65536;v:clear_drag();eq(g.mouse_cap,1|8)
    else
      if why=='selection' then h.selected=h.b
      elseif why=='route' then h.send.dest=h.master end
      R.mouse(x,y-6,(why=='menu' and 3 or 1)|65536)
      eq(g.mouse_cap,why=='menu' and 3 or 1)
    end
    eq(v.drag,nil);eq(v.model.drag_edit,nil);eq(#h.undos,1);eq(#h.writes,w);eq(h.open,0)
    v:clear_drag();R.release();eq(g.mouse_cap&65536,0);eq(#h.undos,1);eq(#h.writes,w)
  end
end)

test('send knob mode: older hosts ignoring the bit retain row hover and ordinary pointer travel without extensions', function()
  local R=send_rig();local h,g,v=R.h,R.g,R.v;h.hw=false;v:frame()
  eq(h.JS_Mouse_SetPosition,nil);h.GetMousePosition=nil;g.clienttoscreen=nil
  local x,y=R.center('send1');local start=v.mapping.to_position(.5)
  R.mouse(x,y,0);R.press('send1');R.mouse(x,y-6,1);eq(g.mouse_cap&65536,65536)
  -- Each sample omits the requested bit, as on an older host; the strip still owns hover.
  R.mouse(x,y-9,1);eq(g.mouse_cap&65536,65536);eq(v.mx,x);eq(v.my,y)
  assert(math.abs(R.vol.send-v.mapping.to_gain(start+9/120))<1e-9)
  R.release();eq(g.mouse_cap,0);assert(not h.commands);eq(#h.undos,1)
end)

test('send knob mode: quick-drag lookback and pending presses keep hover separate from virtualized travel', function()
  for _,pending in ipairs({false,true}) do
    local R=send_rig();local h,g,v=R.h,R.g,R.v;h.hw=false
    attach_items(h,{});v:frame();assert(v.top_h>0)
    local x,y=R.center('send1');local start=v.mapping.to_position(.5)
    local rest_y,press_y=y,y-10
    if pending then
      rest_y=y+3;press_y=select(2,R.center('sendadd2'))
      R.mouse(x,y+6,0);R.mouse(x,rest_y,0)
    else R.mouse(x,y,0);R.mouse(x,y,0) end
    R.mouse(x,press_y,1);local d=assert(v.drag)
    eq(d.pin.y,rest_y);eq(d.hit.id,'send1')
    if pending then eq(d.pending,true);eq(d.last_y,rest_y);eq(g.mouse_cap&65536,0)
    else eq(d.last_y,press_y);eq(g.mouse_cap&65536,65536) end
    R.mouse(x,press_y-2,1|65536);eq(d.last_y,press_y-2);eq(g.mouse_cap&65536,65536)
    v:frame();eq(v.mx,x);eq(v.my,rest_y)
    R.mouse(x,press_y-4,1|65536);eq(d.last_y,press_y-4)
    local expected=v.mapping.to_gain(start+(rest_y-press_y+4)/120)
    assert(math.abs(R.vol.send-expected)<1e-9,'lookback travel counts once, then each virtualized delta')
    R.mouse(x,press_y-4,65536);eq(g.mouse_cap,0)
    assert(math.abs(R.vol.send-expected)<1e-9);assert(not h.commands);eq(#h.undos,1)
  end
end)

test('send knob mode: releasing after virtualized drag ignores the host snapping mouse_y back to the cursor anchor', function()
  local R=send_rig();local h,g,v=R.h,R.g,R.v;local map=v.mapping
  -- 1. Turn a track send all the way down to -inf, then release as REAPER stops adding virtualized travel.
  R.vol.send=1;v:frame()
  local x,y=R.center('send2')
  R.mouse(x,y,0);R.press('send2')
  R.mouse(x,y+10,1);eq(g.mouse_cap,1|65536) -- knob mode anchors the real cursor at y+10
  R.mouse(x,y+120,1);eq(R.vol.send,0) -- dragged past -inf in virtualized coordinates
  local w=#h.writes
  R.mouse(x,y+10,0) -- on button release, REAPER drops virtualized offset and reports the anchor y+10
  eq(R.vol.send,0);eq(#h.writes,w);eq(g.mouse_cap&65536,0);eq(v.drag,nil);eq(v.model.drag_edit,nil);eq(#h.undos,1)
  -- 2. Turn a send up a lot from -inf, then release with mouse_y snapping back to the anchor (plain and Shift+65536).
  for _,rel_cap in ipairs({0,8|65536}) do
    R.vol.send=0;h.clock=h.clock+1;v:frame()
    local u=#h.undos
    R.mouse(x,y,0);R.press('send2')
    R.mouse(x,y-6,1);eq(g.mouse_cap,1|65536) -- anchor at y-6
    R.mouse(x,y-96,1) -- 96 pt total upward travel
    local expected=map.to_gain(96/120)
    assert(math.abs(R.vol.send-expected)<1e-9)
    w=#h.writes
    R.mouse(x,y-6,rel_cap) -- release snaps mouse_y back from y-96 to anchor y-6
    assert(math.abs(R.vol.send-expected)<1e-9,'release must not reverse virtualized upward drag')
    eq(#h.writes,w);eq(g.mouse_cap&65536,0);eq(v.drag,nil);eq(v.model.drag_edit,nil);eq(#h.undos,u+1)
  end
  -- 3. Hardware output and output-strip send preserve their dragged levels on release snap-back too.
  R.vol.hw=.5;h.clock=h.clock+1;v:frame()
  local hx,hy=R.center('send1');local hw_start=map.to_position(.5)
  R.mouse(hx,hy,0);R.press('send1');R.mouse(hx,hy-8,1);R.mouse(hx,hy-58,1)
  local hw_expected=map.to_gain(hw_start+58/120);w=#h.writes
  R.mouse(hx,hy-8,0);assert(math.abs(R.vol.hw-hw_expected)<1e-9);eq(#h.writes,w)
  R.press('send2');R.release();eq(v.out_snapshot.track,h.b)
  R.vol.send=.5;h.clock=h.clock+1;v:frame()
  local ox,oy=R.center('out:send2');local out_start=map.to_position(.5)
  R.mouse(ox,oy,0);R.press('out:send2');R.mouse(ox,oy+8,1);R.mouse(ox,oy+48,1)
  local out_expected=map.to_gain(out_start-48/120);w=#h.writes
  R.mouse(ox,oy+8,0);assert(math.abs(R.vol.send-out_expected)<1e-9);eq(#h.writes,w)
  -- 4. A one-frame flick released before knob mode ever starts still updates the level and does not fire a click.
  R.vol.send=.5;h.clock=h.clock+1;v:frame();v.choice['{A}']=nil;h.commands=nil
  local flick_start=map.to_position(.5)
  R.mouse(x,y,0);R.press('send2');eq(g.mouse_cap&65536,0)
  R.mouse(x,y-12,0)
  assert(math.abs(R.vol.send-map.to_gain(flick_start+12/120))<1e-9)
  eq(v.choice['{A}'],nil);assert(not h.commands);eq(g.mouse_cap&65536,0)
end)

test('UI bold caps oversized Imperial V5 section titles without shrinking track numbers or other themes', function()
  local fake=dofile('tests/synthetic.lua')
  local Theme,View,Model=dofile('inspector/theme.lua'),strip_view(),dofile('inspector/model.lua')
  for _,name in ipairs({'WT_Imperial_V5_WIPsnapshot_build','WT_Imperial','Imperial_LCS-mod-dark_v3','Default_7.0'}) do
    local h,g=fake.host(),fake.gfx();h.GetOS=function() return 'macOS-arm64' end
    local a,b=make_item('one.wav'),make_item('two.wav');b.values.B_MUTE=1;attach_items(h,{a,b})
    local th=assert(Theme.resolve(THEME_HOME..name..'.ReaperThemeZip',{cache=h.cache..'/ui-bold',mkdir=h.RecursiveCreateDirectory}))
    local v=View.new(h,g,Model.new(h),th,{output_strip=false,sections={item=true}})
    local fonts,used,current={},{},nil
    local setfont,drawstr=g.setfont,g.drawstr
    g.setfont=function(i,face,size,weight) current=i;if face then fonts[i]={face,size,weight} end;setfont(i,face,size,weight) end
    g.drawstr=function(text,...) used[text]=current;drawstr(text,...) end
    g.w,g.h=376,1800;v:frame()
    eq(used['Item properties'],6);eq(used['–'],6)
    local bold=th.fonts and th.fonts.bold or {12,true}
    local size=bold[1]>16 and 13.6 or bold[1]
    eq(fonts[6][1],bold[3] or th.font);eq(fonts[6][2],math.floor(size*2+.5));eq(fonts[6][3],98)
    eq(fonts[4][2],math.floor(bold[1]*2+.5))
    if name=='WT_Imperial_V5_WIPsnapshot_build' then eq(used['1'],4);eq(fonts[4][2],41);eq(fonts[6][2],27) end
  end
end)

test('Older Imperial paired strips use native track/master proportions and keep pointer and divider origins aligned', function()
  local fake=dofile('tests/synthetic.lua')
  local Theme,View,Model=dofile('inspector/theme.lua'),strip_view(),dofile('inspector/model.lua')
  for _,spec in ipairs({{'WT_Imperial',94},{'Imperial_LCS-mod-dark_v3',70},{'Default_7.0',86}}) do
    local h,g=fake.host(),fake.gfx();h.GetOS=function() return 'macOS-arm64' end
    local th=assert(Theme.resolve(THEME_HOME..spec[1]..'.ReaperThemeZip',{cache=h.cache..'/strip-split',mkdir=h.RecursiveCreateDirectory}))
    local v=View.new(h,g,Model.new(h),th,{show_item_props=false})
    local strip,rect=v.strip,v.rect;local widths={};local divider
    v.strip=function(self,s,w,hh) widths[self.prefix]=w;return strip(self,s,w,hh) end
    v.rect=function(self,x,y,w,hh,c)
      if w==.5 and c[1]==20 and c[2]==20 and c[3]==20 then divider=x end
      return rect(self,x,y,w,hh,c)
    end
    for _,W in ipairs({172,spec[2]+118,237}) do
      g.w,g.h=W*2,1800;g.mouse_x=160*2;v:frame()
      local left=th.layout=='imperial2' and math.floor(W*spec[2]/(spec[2]+118)+.5) or math.floor(W/2)
      eq(widths[''],left);eq(widths['out:'],W-left);eq(v.out.ox,left);eq(v.out.mx,160-left);eq(divider,left-.5)
      eq(v:strip_split(W,{master=false}),math.floor(W/2));eq(v:strip_split(W,nil),math.floor(W/2))
      local hit=assert(v.hits['out:B_MUTE']);assert(hit.x>=left and hit.x+hit.w<=W)
    end
    eq(v:output_min_width(),172)
    local hit=v.hits['out:B_MUTE'];g.mouse_x=(hit.x+hit.w/2)*2;g.mouse_y=(hit.y+hit.h/2)*2
    g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame();eq(h.master.values.B_MUTE,1);eq(h.a.values.B_MUTE,0)
    v.choice[v.snapshot.guid]=h.b;g.w=188*2;v:frame()
    assert(v.out_snapshot and not v.out_snapshot.master);eq(v.out.ox,94)
    v.options.output_strip=false;v:frame();eq(widths[''],g.w/2);eq(v.out_snapshot,nil)
  end
end)

test('Bitmap top overhang clips proportionally only on a screen strip below Item Properties', function()
  local g=dofile('tests/synthetic.lua').gfx()
  local bm=dofile('inspector/bitmaps.lua').new(g,{},2)
  local art={slot=10}
  bm.oy_px=148;bm.clip={20,80}
  bm:blit(art,0,10,100,80,0,-2,100,40)
  local b=assert(g.blits[1]);eq(b[4],20);eq(b[5],14);eq(b[6],60);eq(b[7],76)
  eq(b[8],20);eq(b[9],148);eq(b[10],60);eq(b[11],38)
  bm:blit(art,0,0,100,80,0,-40,100,40);eq(#g.blits,1)
  bm.oy_px=0;bm:blit(art,0,10,100,80,0,-2,100,40)
  b=g.blits[2];eq(b[5],10);eq(b[7],80);eq(b[9],-2);eq(b[11],40)
  bm.oy_px=148;g.dest=5;bm:blit(art,0,10,100,80,0,-2,100,40)
  b=g.blits[3];eq(b[5],10);eq(b[9],-2);eq(b[11],40)
  g.dest=-1;bm.clip=nil;bm:blit(art,0,10,10,3,0,-1,20,6)
  b=g.blits[4];eq(b[5],11);eq(b[7],2);assert(b[5]+b[7]<=13);eq(b[9],148);eq(b[11],5)
end)

test('Older Imperial compact meters survive expanded Item Properties and stay clear of controls and master branding', function()
  local fake=dofile('tests/synthetic.lua')
  local Theme,View,Model=dofile('inspector/theme.lua'),strip_view(),dofile('inspector/model.lua')
  for _,spec in ipairs({{'WT_Imperial',94},{'Imperial_LCS-mod-dark_v3',70}}) do
    local h,g=fake.host(),fake.gfx();h.GetOS=function() return 'macOS-arm64' end;attach_items(h,{make_item('meter.wav')})
    local th=assert(Theme.resolve(THEME_HOME..spec[1]..'.ReaperThemeZip',{cache=h.cache..'/compact-meter',mkdir=h.RecursiveCreateDirectory}))
    local v=View.new(h,g,Model.new(h),th,{sections={item=true,take=true,pitch=true,source=true}})
    local compact={}
    for _,scale in ipairs({1,2}) do for _,W in ipairs({172,spec[2]+118,236}) do
      for _,H in ipairs({540,650,760,900,1100,1500}) do for _,mode in ipairs({3,5,6}) do
        h.a.values.I_PANMODE=mode;h.master.values.I_PANMODE=mode
        g.ext_retina=scale;g.w,g.h=W*scale,H*scale;g.mouse_x,g.mouse_y=10*scale,(H-30)*scale;g.blits={};v:frame()
        assert(v.top_h>74,'expanded properties must take height')
        for _,part in ipairs({{v,v.snapshot,''},{v.out,v.out_snapshot,'out:'}}) do
          local strip,s,prefix=part[1],part[2],part[3]
          local meter=assert(v.hits[prefix..'meter'],spec[1]..' meter missing at '..W..'x'..H..'/'..prefix)
          assert(strip.layout.meter);assert(meter.y>=v.top_h and meter.y+meter.h<=H)
          local rows=strip:oldrows(s,H-v.top_h,prefix=='' and v.out.ox or W-v.out.ox)
          if not rows.top then
            compact[prefix]=true
            local fader=assert(v.hits[prefix..'D_VOL']);assert(meter.x+meter.w<fader.x)
            eq(meter.y,fader.y+3);eq(meter.h,math.max(24,fader.h-4)-2)
            for _,hit in ipairs(v.order) do
              if hit~=meter and hit.id:sub(1,5)~='type:' and hit.id:sub(1,9)~='out:type:' and hit.id:sub(1,5)~='item:' then
                assert(meter.x+meter.w<=hit.x or hit.x+hit.w<=meter.x or meter.y+meter.h<=hit.y or hit.y+hit.h<=meter.y,
                  prefix..' compact meter overlaps '..hit.id)
              end
            end
            -- Master logos are repainted only to the right of the fader; any surviving menu art must also stay clear.
            if s.master then
              for _,bl in ipairs(g.blits) do if (g.images[bl[1]] or ''):match('mixer_menu%.png$') then
                assert((meter.x+meter.w)*scale<=bl[8] or bl[8]+bl[10]<=meter.x*scale or
                  (meter.y+meter.h)*scale<=bl[9] or bl[9]+bl[11]<=meter.y*scale,'compact meter overlaps master menu')
              end end
            end
          end
        end
      end end
    end end
    assert(compact[''] and compact['out:'],'both strips exercise the compact fallback')
    local hit=assert(v.hits.meter);v.peak=2;hit.action();eq(v.peak,0)
    eq(#h.writes,0)
  end
end)

test('Notes JSON preserves containers, strings, null and integer numbers', function()
  local J=dofile('inspector/json.lua')
  local raw='{"a":[],"o":{},"n":3874354175,"huge":123456789012345678901,"k\\u0000ey":"\\uD83C\\uDFB5\\n\\t","null":null}'
  local doc=assert(J.decode(raw));eq(J.kind(doc.a),'array');eq(J.kind(doc.o),'object')
  eq(doc.n,3874354175);eq(math.type(doc.n),'integer');eq(doc['k\0ey'],'🎵\n\t')
  local encoded=J.encode(doc);assert(encoded:find('123456789012345678901',1,true))
  local again=assert(J.decode(encoded));eq(J.kind(again.a),'array');eq(J.kind(again.o),'object');eq(again.n,doc.n)
  for _,bad in ipairs({'{"a":}', '[1,]', '01', '1e', '"\\uD800"', '{"x":1,"x":2}', 'true junk'}) do
    assert(not J.decode(bad),bad)
  end
end)

local function notes_host()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  h.project_notes='project';h.project_tk=''
  h.NF_GetSWSTrackNotes=function(t) return t.notes or '' end
  h.NF_SetSWSTrackNotes=function(t,text) t.notes=text;h.writes[#h.writes+1]={'notes',t,text} end
  h.GetSetProjectNotes=function(p,set,text)
    eq(p,h.project);if set then h.project_notes=text;h.writes[#h.writes+1]={'project_notes',p,text} end
    return h.project_notes
  end
  local track_string=h.GetSetMediaTrackInfo_String
  h.GetSetMediaTrackInfo_String=function(t,key,text,set)
    if key~='P_EXT:TK_NOTES_SHARED' then return track_string(t,key,text,set) end
    if set then t.tk=text;h.writes[#h.writes+1]={'tk',t,text} end
    if t.tk==nil then return false,'' end                     -- as REAPER: a key that was never written reads as failure
    return true,t.tk
  end
  h.GetProjExtState=function(p,ns,key) eq(p,h.project);eq(ns,'TK_NOTES_SHARED');eq(key,'PROJECT::blocks');return h.project_tk~='' and 1 or 0,h.project_tk end
  h.SetProjExtState=function(p,ns,key,text)
    eq(p,h.project);eq(ns,'TK_NOTES_SHARED');eq(key,'PROJECT::blocks');h.project_tk=text;h.writes[#h.writes+1]={'project_tk',p,text};return 1
  end
  return h,g,dofile('inspector/model.lua').new(h)
end

local TK_DOCUMENT='{"version":1,"rev":7,"owner":"tk","updated_at":3,"future":{"empty":[],"color":3874354175},"blocks":[{"id":"one","title":"First","body":"alpha","updated_at":1,"app":{"tk":{"foo":[]},"wb":{"bar":{}}},"images":[{"unknown":true}]},{"id":"two","body":"beta"},{"id":"three","body":"gamma"}]}'

test('Notes model: SWS track and native master writes pin identity, never selection or ganging', function()
  local h,g,m=notes_host();h.a.notes='track'
  local token=m:snapshot();local note=m:read_notes(token,'sws');eq(note.text,'track');assert(not note.readonly)
  h.selected=h.b;m:snapshot();m.gang=true
  assert(m:commit_notes(note,'edited'));eq(h.a.notes,'edited');eq(h.b.notes,nil);eq(#h.undos,1);eq(h.open,0)
  assert(m:commit_notes(m:read_notes(token,'sws'),'edited'));eq(#h.undos,1)
  local master=m:read_notes(m:output_snapshot(m:snapshot(),h.master),'sws');eq(master.text,'project')
  assert(m:commit_notes(master,'native'));eq(h.project_notes,'native');eq(#h.undos,2)
  h.NF_GetSWSTrackNotes=nil;h.NF_SetSWSTrackNotes=nil
  local missing=m:read_notes(token,'sws');assert(missing.readonly);eq(missing.text,'SWS extension needed for track notes')
  assert(not m:commit_notes(missing,'no'));eq(#h.undos,2)
  h.selected=h.master;eq(m:read_notes(m:snapshot(),'sws').text,'native')
end)

test('Notes model: stale GUID, deleted track, closed or switched project refuse without Undo', function()
  for _,invalidate in ipairs({function(h) h.a.valid=false end,function(h) h.a.guid='{NEW}' end,function(h) h.project={} end}) do
    local h,g,m=notes_host();local note=m:read_notes(m:snapshot(),'sws');invalidate(h)
    local ok,why=m:commit_notes(note,'unsafe');assert(not ok);assert(why);eq(#h.writes,0);eq(#h.undos,0)
  end
end)

test('TK notes: plain and base64 read, commit reloads by id and preserves every unrelated field', function()
  local h,g,m=notes_host();local Store=dofile('inspector/notes_store.lua');local J=dofile('inspector/json.lua')
  h.a.tk=TK_DOCUMENT
  local note=m:read_notes(m:snapshot(),'tk');eq(note.text,'alpha');eq(note.count,3);eq(note.block_id,'one')
  h.a.tk=Store.base64_encode(TK_DOCUMENT);eq(m:read_notes(m:snapshot(),'tk',2).text,'beta')
  local external=assert(J.decode(TK_DOCUMENT));external.rev=11;external.blocks[2].body='external'
  external.new_unknown=J.object({v=J.array()});h.a.tk=Store.base64_encode(J.encode(external))
  assert(m:commit_notes(note,'new\r\nbody'));local doc=assert(J.decode(assert(Store.base64_decode(h.a.tk))))
  eq(doc.rev,12);eq(doc.owner,'just_the_strip');eq(doc.blocks[1].body,'new\nbody');assert(doc.updated_at>3)
  eq(doc.blocks[1].updated_at,doc.updated_at);eq(doc.blocks[2].body,'external');eq(doc.blocks[3].body,'gamma')
  eq(doc.future.color,3874354175);eq(math.type(doc.future.color),'integer');eq(J.kind(doc.future.empty),'array')
  eq(J.kind(doc.blocks[1].app.tk.foo),'array');eq(J.kind(doc.blocks[1].app.wb.bar),'object')
  eq(doc.blocks[1].images[1].unknown,true);eq(J.kind(doc.new_unknown.v),'array');eq(#h.undos,1)
  local project=m:read_notes(m:output_snapshot(m:snapshot(),h.master),'tk');assert(m:commit_notes(project,'project tk'))
  eq(assert(J.decode(h.project_tk)).blocks[1].body,'project tk')
end)

test('TK notes: first edit creates current shared document without migration or legacy writes', function()
  local h,g,m=notes_host();local J=dofile('inspector/json.lua');local Store=dofile('inspector/notes_store.lua')
  local note=m:read_notes(m:snapshot(),'tk');eq(note.text,'');assert(not note.readonly)
  assert(m:commit_notes(note,'first'));local d=assert(J.decode(Store.base64_decode(h.a.tk)))
  eq(d.version,1);eq(d.rev,1);eq(d.migration,nil);eq(d.owner,'just_the_strip');eq(#d.blocks,1)
  local b=d.blocks[1];assert(type(b.id)=='string' and b.id~='');eq(b.title,'Notes');eq(b.font_size,14)
  eq(b.font_family,'sans-serif');eq(b.text_color,0xE6EDF3FF);eq(b.align,'left');eq(b.created_at,b.updated_at)
  for _,k in ipairs({'strokes','line_colors','images'}) do assert(type(b[k])=='table' and next(b[k])==nil) end
  eq(J.kind(b.app.tk),'object');eq(J.kind(b.app.wb),'object');eq(#h.writes,1)
end)

test('TK notes: unsupported, malformed, non-list and missing-block documents are never overwritten', function()
  local h,g,m=notes_host()
  for _,raw in ipairs({'{"version":2,"blocks":[{"id":"one","body":"future"}]}','{broken','{"version":1,"blocks":{}}','{"version":1,"rev":1,"blocks":{"a":{"body":"decodable"}}}'}) do
    h.a.tk=raw;local note=m:read_notes(m:snapshot(),'tk');assert(note.readonly)
    if raw:find('future',1,true) then eq(note.text,'future') end
    if raw:find('decodable',1,true) then eq(note.text,'decodable') end
    assert(not m:commit_notes(note,'unsafe'));eq(h.a.tk,raw)
  end
  h.a.tk=TK_DOCUMENT;local note=m:read_notes(m:snapshot(),'tk')
  h.a.tk='{"version":1,"rev":8,"blocks":[{"id":"other","body":"safe"}]}'
  local raw=h.a.tk;local ok,why=m:commit_notes(note,'lost');assert(not ok);assert(why:find('block'));eq(h.a.tk,raw)
  eq(#h.writes,0);eq(#h.undos,0)
end)

local function notes_view(options)
  options=options or {show_item_props=false}
  if options.show_notes==nil then options.show_notes=true end
  local h,g,m=notes_host()
  local theme=assert(dofile('inspector/theme.lua').resolve(REAPERTIPS))
  local v=strip_view().new(h,g,m,theme,options)
  return h,g,v
end
local function notes_click(v,g,id,x)
  local hit=assert(v.hits[id],id)
  g.mouse_x=(hit.x+(x or hit.w/2))*v.scale;g.mouse_y=(hit.y+hit.h/2)*v.scale
  g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
end

test('Notes bands reserve strip height, work narrow, and hidden geometry equals the original layout', function()
  local h,g,v=notes_view({show_notes=false,show_item_props=false})
  v:frame();local before={};for id,hit in pairs(v.hits) do before[id]={hit.x,hit.y,hit.w,hit.h} end
  local old_height=v.height;v.options.show_notes=true;v:frame();assert(v.hits['notes:body'])
  local band=v.hits['notes:body'];assert(v.hits.B_MUTE.y<band.y)
  notes_click(v,g,'B_MUTE');eq(h.a.values.B_MUTE,1)
  notes_click(v,g,'notes:header');assert(v.notes.left.collapsed);assert(not v.hits['notes:body'])
  v.options.show_notes=false;v:frame();eq(v.height,old_height)
  for id,box in pairs(before) do local hit=assert(v.hits[id],id);eq(hit.x,box[1]);eq(hit.y,box[2]);eq(hit.w,box[3]);eq(hit.h,box[4]) end
  g.w=220;v.options.show_notes=true;v.notes.left.collapsed=false;v:frame();assert(v.hits['notes:body']);assert(not v.hits['out:notes:body'])
  notes_click(v,g,'B_MUTE');eq(h.a.values.B_MUTE,0)
end)

test('Notes bands follow each strip target, step through three blocks, and poll without writing', function()
  local h,g,v=notes_view();g.w=440;h.a.notes='left';v:frame()
  eq(v.notes.left.note.text,'left');eq(v.notes.right.note.text,'project')
  h.a.parent=h.b;h.b.notes='parent';v:frame();eq(v.notes.right.note.text,'parent')
  h.a.parent=nil;v.choice[h.a.guid]=h.b;v:frame();eq(v.notes.right.note.text,'parent')
  v.options.notes_source='tk';h.a.tk=TK_DOCUMENT;v:frame();eq(v.notes.left.note.text,'alpha')
  notes_click(v,g,'notes:next');eq(v.notes.left.note.text,'beta');eq(v.notes.left.note.index,2)
  notes_click(v,g,'notes:next');eq(v.notes.left.note.text,'gamma');eq(v.notes.left.note.index,3)
  notes_click(v,g,'notes:prev');eq(v.notes.left.note.text,'beta')
  v.options.notes_source='sws';v:frame();h.a.notes='external';h.clock=h.clock+.51;v:frame()
  eq(v.notes.left.note.text,'external');eq(#h.writes,0);eq(#h.undos,0)
end)

test('Notes editor handles UTF-8, wrapped click placement, newline deletion and navigation', function()
  local E=dofile('inspector/notes_editor.lua');local e=E.new('ab\n🎵é')
  e.caret=#e.text;e:key(8,0);eq(e.text,'ab\n🎵');e:key(8,0);eq(e.text,'ab\n')
  e:key(8,0);eq(e.text,'ab');e:key(13,0);e:key(string.byte('z'),0);eq(e.text,'ab\nz')
  e:key(E.HOME,0);e:key(E.DELETE,0);eq(e.text,'ab\n')
  e:key(E.LEFT,0);eq(e.caret,2);e:key(E.RIGHT,0);eq(e.caret,3)
  e:key(E.UP,0);eq(e.caret,0);e:key(E.END,0);eq(e.caret,2);e:key(E.DOWN,0);eq(e.caret,3)
  e=E.new('abcdéf');local measure=function(s) return utf8.len(s)*5 end
  local rows=e:layout(15,measure);eq(#rows,2);eq(rows[1].text,'abc');eq(rows[2].text,'déf')
  e:click(7,1,15,measure);eq(e.caret,4);e:key(E.DELETE,0);eq(e.text,'abcdf')
  e:key(0x7501F3B5,0);assert(e.text:find('🎵',1,true))
end)

local function notes_app()
  local h,g=notes_host();local app=dofile('inspector/app.lua').new(h,g)
  assert(app:start());assert(app:frame());return h,g,app
end
local function notes_key(app,g,key,cap)
  g.key=key;g.mouse_cap=cap or 0;local alive=app:frame();g.key=0;return alive
end

test('Notes app: typing stays in place; Escape cancels without quitting; outside click commits once', function()
  local h,g,app=notes_app();local v=app.view;app:set_escape_closes(true)
  local focus=0;h.SetCursorContext=function() focus=focus+1 end
  notes_click(v,g,'notes:body',4);assert(v.notes.edit);eq(focus,0)
  assert(notes_key(app,g,string.byte('a')));assert(notes_key(app,g,13));assert(notes_key(app,g,string.byte('b')))
  eq(v.notes.edit.editor.text,'a\nb');eq(#h.writes,0)
  assert(notes_key(app,g,27));assert(not app.closed);assert(not v.notes.edit);eq(h.a.notes,nil);eq(#h.undos,0)
  notes_click(v,g,'notes:body',4);notes_key(app,g,string.byte('x'));notes_click(v,g,'B_MUTE')
  eq(h.a.notes,'x');eq(h.a.values.B_MUTE,1);eq(#h.undos,2);assert(not v.notes.edit)
  app:stop();eq(#h.undos,2)
end)

test('Notes app: paste, UTF-8, Cmd/Ctrl+Enter and caret click placement use the real key path', function()
  local h,g,app=notes_app();local v=app.view
  notes_click(v,g,'notes:body',4);h.CF_GetClipboard=function(...) eq(select('#',...),0);return 'é🎵\r\nend' end
  notes_key(app,g,22,4);eq(v.notes.edit.editor.text,'é🎵\nend')
  local E=dofile('inspector/notes_editor.lua')
  notes_key(app,g,E.HOME);notes_key(app,g,8);eq(v.notes.edit.editor.text,'é🎵end')
  notes_key(app,g,8);eq(v.notes.edit.editor.text,'éend')
  notes_key(app,g,13,32);eq(h.a.notes,'éend');eq(#h.undos,1);assert(not v.notes.edit)
  h.a.notes='abc';h.clock=h.clock+.51;v:frame();local body=v.hits['notes:body']
  -- Synthetic font advances 10 device pixels per ASCII character at scale 2.
  g.mouse_x=(body.x+4+5)*v.scale;g.mouse_y=(body.y+4+3)*v.scale;g.mouse_cap=1;v:frame();g.mouse_cap=0;v:frame()
  eq(v.notes.edit.editor.caret,1);notes_key(app,g,string.byte('X'));notes_key(app,g,13,4);eq(h.a.notes,'aXbc')
  notes_click(v,g,'notes:body',4);h.CF_GetClipboard=nil;local text=v.notes.edit.editor.text;notes_key(app,g,22,4)
  eq(v.notes.edit.editor.text,text);notes_key(app,g,27);app:stop()
end)

test('Notes app: selection commits original target, stale targets refuse, and shutdown flushes only open edits', function()
  local h,g,app=notes_app();local v=app.view
  notes_click(v,g,'notes:body',4);notes_key(app,g,string.byte('a'));h.selected=h.b;app:frame()
  eq(h.a.notes,'a');eq(h.b.notes,nil);assert(not v.notes.edit);eq(#h.undos,1)
  notes_click(v,g,'notes:body',4);notes_key(app,g,string.byte('b'));h.b.guid='{REPLACED}';app:frame()
  eq(h.b.notes,nil);eq(#h.undos,1);assert(v.notice.text:find('discarded'));assert(not v.notes.edit)
  notes_click(v,g,'notes:body',4);notes_key(app,g,string.byte('s'));app:stop();eq(h.b.notes,'s');eq(#h.undos,2)
  app:stop();eq(#h.undos,2)
end)

test('Notes app: visibility, both disclosures and source persist without note writes', function()
  local h,g,app=notes_app();local v=app.view
  eq(v.options.show_notes,true);eq(v.options.notes_source,'sws');g.w=440;v:frame()
  notes_click(v,g,'notes:header');notes_click(v,g,'out:notes:header')
  eq(h.ext['JustTheStrip/notes_collapsed'],'1');eq(h.ext['JustTheStrip/notes_out_collapsed'],'1')
  g.menu=0;app:menu();local menu=g.menus[#g.menus];assert(menu:find('!Show notes',1,true));assert(menu:find('TK Notes and Workbench',1,true))
  g.menu=16;app:menu();eq(v.options.show_notes,false)
  g.menu=18;app:menu();eq(v.options.notes_source,'tk');eq(h.ext['JustTheStrip/notes_source'],'tk');app:stop()
  local again=dofile('inspector/app.lua').new(h,g);assert(again:start());eq(again.view.options.show_notes,false)
  eq(again.view.options.notes_source,'tk');assert(again.view.notes.left.collapsed);assert(again.view.notes.right.collapsed)
  again:set_smart_freeze(true);eq(h.ext['JustTheStrip/notes_source'],'tk');eq(h.ext['JustTheStrip/show_notes'],'0')
  g.menu=17;again:menu();eq(again.view.options.notes_source,'sws');again:stop();eq(#h.writes,0);eq(#h.undos,0)
end)

test('Notes geometry stays clear of both bands with expanded properties across theme layouts', function()
  local Theme=dofile('inspector/theme.lua')
  for _,name in ipairs({'Reapertips Theme_Custom2','Default_6.0','Default_7.0','TK Theme Dark','80gray v2.2 Classic',
    'theFRXST 3.three','Mydaw','CSIX-SX-dark','Flat Madness CI 5.1.0 Dark','iconEX Light','nvk_THEME_Dark',
    'Horizon_Theme','WT_Imperial_V5_WIPsnapshot_build','WT_Imperial','Imperial_LCS-mod-dark_v3',
    'ReaTools Dark V2.49.2','paRt - Dark','Realogix','Default_3.0','Default_4.0','Echolot_FTC'}) do
    local h,g,m=notes_host();attach_items(h,{make_item('notes.wav')})
    local file=name=='Reapertips Theme_Custom2' and REAPERTIPS or THEME_HOME..name..'.ReaperThemeZip'
    local theme=assert(Theme.resolve(file,{cache=h.cache..'/notes-layout',mkdir=h.RecursiveCreateDirectory}))
    local v=strip_view().new(h,g,m,theme,{show_notes=true,hide_item_props_empty=false,sections={item=true,take=true,pitch=true,source=true}})
    for _,height in ipairs({430,700}) do
      g.w=440;g.h=height*2;v:frame();local left=assert(v.hits['notes:header']);local right=assert(v.hits['out:notes:header'])
      for id,hit in pairs(v.hits) do
        if not hit.notes and not id:match('^item:') then
          local band=id:match('^out:') and right or left
          assert(hit.y+hit.h<=band.y+.5,name..' '..height..' '..id..' overlaps Notes')
        end
      end
      notes_click(v,g,'B_MUTE');notes_click(v,g,'out:B_MUTE')
      eq(h.a.values.B_MUTE,h.master.values.B_MUTE)
    end
  end
end)

test('Notes JSON retains high precision numeric tokens in unknown fields and rejects invalid UTF-8', function()
  local J=dofile('inspector/json.lua')
  local raw='{"n":0.1234567890123456789012345,"a":[1.234567890123456789e99],"negative":-9223372036854775808}'
  local doc=assert(J.decode(raw));local encoded=J.encode(doc)
  assert(encoded:find('0.1234567890123456789012345',1,true));assert(encoded:find('1.234567890123456789e99',1,true))
  eq(doc.negative,math.mininteger);assert(not J.decode('"'..string.char(255)..'"'))
end)

test('Notes scrolling reveals the caret, wheel scrolls only the band, and editing wins over polling', function()
  local h,g,app=notes_app();local v=app.view;local E=dofile('inspector/notes_editor.lua')
  h.a.notes='one\ntwo\nthree\nfour\nfive';h.clock=h.clock+.51;v:frame()
  local body=v.hits['notes:body'];g.mouse_x=(body.x+4)*v.scale;g.mouse_y=(body.y+4)*v.scale
  g.mouse_wheel=-120;v:frame();eq(v.notes.left.scroll,1);eq(v.fx_offset,0);eq(v.send_offset,0)
  notes_click(v,g,'notes:body',4);for _=1,6 do notes_key(app,g,E.DOWN) end;notes_key(app,g,E.END)
  assert(v.notes.left.scroll>=2);local row=v.notes.edit.editor:caret_row();assert(row<=v.notes.left.scroll+3)
  notes_key(app,g,string.byte('!'));h.a.notes='external';h.clock=h.clock+1;app:frame()
  assert(v.notes.edit.editor.text:find('!',1,true));notes_key(app,g,27);eq(v.notes.left.note.text,'external');eq(#h.undos,0)
  app:stop()
end)

test('Notes output edits reach native project notes or the destination track and missing TK blocks show a notice', function()
  local h,g,app=notes_app();local v=app.view;g.w=440;v:frame()
  notes_click(v,g,'out:notes:body',4);notes_key(app,g,string.byte('M'));notes_key(app,g,13,4)
  eq(h.project_notes,'Mproject');eq(h.a.notes,nil)
  h.a.parent=h.b;v:frame();notes_click(v,g,'out:notes:body',4);notes_key(app,g,string.byte('P'));notes_key(app,g,13,4)
  eq(h.b.notes,'P');eq(h.project_notes,'Mproject')
  h.a.parent=nil;v.choice[h.a.guid]=h.b;v:frame();notes_click(v,g,'out:notes:body',4);notes_key(app,g,string.byte('S'));notes_key(app,g,13,4)
  eq(h.b.notes,'SP');eq(#h.undos,3)
  app:set_notes_source('tk');h.a.tk=TK_DOCUMENT;v:frame();notes_click(v,g,'notes:body',4);notes_key(app,g,string.byte('X'))
  h.a.tk='{"version":1,"rev":8,"blocks":[{"id":"other","body":"safe"}]}'
  local raw=h.a.tk;notes_key(app,g,13,4);eq(h.a.tk,raw);eq(#h.undos,3);assert(v.notice.text:find('block no longer exists',1,true))
  app:stop()
end)

test('Notes selection changes commit a right-hand master edit even when its destination stays the same', function()
  local h,g,app=notes_app();local v=app.view;g.w=440;v:frame()
  notes_click(v,g,'out:notes:body',4);notes_key(app,g,string.byte('R'));h.selected=h.b;app:frame()
  eq(h.project_notes,'Rproject');assert(not v.notes.edit);eq(#h.undos,1);app:stop()
end)

test('Notes only reserve the visible bands when sizing expanded Item Properties', function()
  local h,g,v=notes_view({show_notes=true,output_strip=false,hide_item_props_empty=false,notes_collapsed=true,
    sections={item=true,take=true,pitch=true,source=true}})
  attach_items(h,{make_item('notes.wav')});g.w=440;v:frame();local top=v.top_h
  v.notes.right.collapsed=true;v:frame();eq(v.top_h,top)
  assert(v.top_h<=v.height-v.notes:height('left')-340)
end)

test('TK notes validate exact version/revision tokens and increment large revisions as integers', function()
  local h,g,m=notes_host();local J=dofile('inspector/json.lua')
  local target=m:output_snapshot(m:snapshot(),h.master)
  for _,fields in ipairs({'"version":1.00000000000000001,"rev":1','"version":1,"rev":1.00000000000000001',
    '"version":1,"rev":9223372036854775807','"version":1,"rev":1e100'}) do
    h.project_tk='{'..fields..',"blocks":[{"id":"a","body":"old"}]}'
    local raw=h.project_tk;local note=m:read_notes(target,'tk');assert(note.readonly,fields)
    assert(not m:commit_notes(note,'new'));eq(h.project_tk,raw)
  end
  eq(#h.writes,0);eq(#h.undos,0)
  for _,value in ipairs({'9007199254740992.0','9007199254740994.0','9223372036854775806.0','7.0','70e-1','9007199254740995.0','9007199254740999.0','90071992547409950e-1'}) do
    h.project_tk='{"version":1.0,"rev":'..value..',"blocks":[{"id":"a","body":"old"}]}'
    local note=m:read_notes(target,'tk');assert(not note.readonly,value);assert(m:commit_notes(note,'new'))
    local doc=assert(J.decode(h.project_tk));eq(math.type(doc.rev),'integer')
    local expected=({['9007199254740992.0']=9007199254740993,['9007199254740994.0']=9007199254740995,
      ['9223372036854775806.0']=math.maxinteger,['7.0']=8,['70e-1']=8,
      ['9007199254740995.0']=9007199254740996,['9007199254740999.0']=9007199254741000,
      ['90071992547409950e-1']=9007199254740996})[value]
    eq(doc.rev,expected);eq(doc.blocks[1].body,'new')
  end
end)

test('Notes editor keeps the caret on the requested row at a soft-wrap boundary', function()
  local E=dofile('inspector/notes_editor.lua')
  local function count(s) return utf8.len(s) end
  local e=E.new('abcdef');e:layout(3,count);e.caret=6
  eq(e:caret_row(),2)
  e:key(E.UP,0);eq(e:caret_row(),1)
  e:key(E.DOWN,0);eq(e:caret_row(),2);eq(e.caret,6)
  local wide=E.new('abcdefghi');wide:layout(3,count);wide.caret=9
  wide:key(E.UP,0);eq(wide:caret_row(),2)
  wide:key(E.UP,0);eq(wide:caret_row(),1)
  local click=E.new('abcdef');click:click(3,0,3,count)
  eq(click:caret_row(),1)
  local hard=E.new('abc\ndef');hard:click(9,0,3,count)
  eq(hard.caret,3);eq(hard:caret_row(),1)
end)

local function notes_selected(e)
  local a,b=e:selection();return a and e.text:sub(a+1,b) or ''
end

test('Notes editor word-at-offset selects words, punctuation and space runs without splitting UTF-8', function()
  local E=dofile('inspector/notes_editor.lua');local e=E.new('héllo,...   wörld 🎵')
  for _,case in ipairs({{0,'héllo'},{#'hé','héllo'},{#'héllo',',...'},{#'héllo,.',',...'},
    {#'héllo,...','   '},{#'héllo,... ','   '},{#'héllo,...   wö','wörld'},
    {#'héllo,...   wörld ','🎵'},{#e.text,'🎵'}}) do
    e.goal=7;e:select_word(case[1]);eq(notes_selected(e),case[2]);eq(e.goal,nil)
    local a,b=e:selection();assert(utf8.len(e.text:sub(1,a)));assert(utf8.len(e.text:sub(1,b)))
  end
  local empty=E.new('');empty:select_word(0);eq(empty.caret,0);eq(notes_selected(empty),'')
end)

test('Notes editor paragraph-at-offset ignores soft wraps, excludes newlines and selects empty lines', function()
  local E=dofile('inspector/notes_editor.lua');local e=E.new('first\nhéllo wörld 🎵 wraps across rows\n\nlast\n')
  local paragraph='héllo wörld 🎵 wraps across rows'
  e:layout(8,function(s) return utf8.len(s) end);assert(#e.rows>5)
  for _,case in ipairs({{0,'first'},{#'first','first'},{#'first\nhéllo wörld ',paragraph},
    {#'first\n'+#paragraph,paragraph},{#'first\n'+#paragraph+1,''}}) do
    -- Offsets refer to hard lines, irrespective of the editor's visual rows.
    e.goal=7;e:select_paragraph(case[1]);eq(notes_selected(e),case[2]);eq(e.goal,nil)
  end
  e:select_paragraph(#e.text-2);eq(notes_selected(e),'last')
  e:select_paragraph(#e.text);eq(notes_selected(e),'');eq(e.caret,#e.text)
  local empty=E.new('');empty:select_paragraph(0);eq(empty.caret,0);eq(notes_selected(empty),'')
end)

test('Notes editor Shift arrows extend, shrink and collapse selections', function()
  local E=dofile('inspector/notes_editor.lua');local e=E.new('abc\ndef')
  e.caret=1;e:key(E.RIGHT,8);eq(e.anchor,1);eq(e.caret,2);eq(notes_selected(e),'b')
  e:key(E.LEFT,8);eq(e.anchor,1);eq(e.caret,1);eq(notes_selected(e),'')
  e:key(E.LEFT,8);eq(notes_selected(e),'a');e:key(E.RIGHT,0);eq(e.caret,1);eq(e.anchor,nil)
  e:key(E.RIGHT,8);e:key(E.LEFT,0);eq(e.caret,1);eq(e.anchor,nil)
  e:key(E.DOWN,8);eq(notes_selected(e),'bc\nd');e:key(E.UP,8);eq(e.caret,1);eq(e.anchor,1)
  e:key(E.DOWN,8);e:key(E.UP,0);eq(e.caret,1);eq(e.anchor,nil)
  e:key(E.END,8);eq(notes_selected(e),'bc');e:key(E.HOME,8);eq(notes_selected(e),'a')
  e:key(E.END,0);eq(e.caret,3);eq(e.anchor,nil)
end)

test('Notes editor word navigation skips punctuation, spaces and newlines without splitting UTF-8', function()
  local E=dofile('inspector/notes_editor.lua')
  for _,mac in ipairs({true,false}) do
    local cap=mac and 16 or 4;local e=E.new('héllo,  wörld\n🎵 x',mac)
    local ends={#'héllo',#'héllo,  wörld',#'héllo,  wörld\n🎵',#e.text}
    for _,pos in ipairs(ends) do e:key(E.RIGHT,cap);eq(e.caret,pos) end
    e:key(E.RIGHT,cap);eq(e.caret,#e.text)
    for _,pos in ipairs({#'héllo,  wörld\n🎵 ',#'héllo,  wörld\n',#'héllo,  ',0}) do
      e:key(E.LEFT,cap);eq(e.caret,pos)
    end
    e:key(E.LEFT,cap);eq(e.caret,0)
    e:key(E.RIGHT,cap|8);eq(notes_selected(e),'héllo')
    e:key(E.RIGHT,cap|8);eq(notes_selected(e),'héllo,  wörld')
    e:key(E.LEFT,cap|8);eq(notes_selected(e),'héllo,  ')
    e:key(E.LEFT,cap|8);eq(notes_selected(e),'');eq(e.anchor,0)
    local plain=E.new('one two',mac);plain.caret=7
    plain:key(E.LEFT,mac and 4 or 16);eq(plain.caret,mac and 0 or 7)
  end
end)

test('Notes editor Home End and macOS Command arrows use visual rows and document bounds', function()
  local E=dofile('inspector/notes_editor.lua');local function count(s) return utf8.len(s) end
  for _,mac in ipairs({true,false}) do
    local e=E.new('abédefghi',mac);e:layout(3,count);e.caret=#'abéd'
    local start,finish=mac and E.LEFT or E.HOME,mac and E.RIGHT or E.END;local cap=mac and 4 or 0
    e:key(start,cap|8);eq(e.caret,#'abé');eq(e:caret_row(),2);eq(notes_selected(e),'d')
    e:key(finish,cap|8);eq(e.caret,#'abéde');eq(e:caret_row(),2);eq(notes_selected(e),'e')
    e:key(start,cap);eq(e.caret,#'abé');eq(e.anchor,nil)
    e:key(E.END,0);eq(e.caret,#'abéde');eq(e:caret_row(),2)
    e:key(E.HOME,0);eq(e.caret,#'abé');eq(e:caret_row(),2)
    -- First soft row ends before its shared boundary, not at the next row's start.
    e.caret=0;e:key(E.END,0);eq(e.caret,#'ab');eq(e:caret_row(),1)
  end
  local e=E.new('one\ntwo\nthree',true);e.caret=5
  e:key(E.UP,4|8);eq(e.caret,0);eq(notes_selected(e),'one\nt')
  e:key(E.DOWN,4|8);eq(e.caret,#e.text);eq(notes_selected(e),'wo\nthree')
  e:key(E.UP,4);eq(e.caret,0);eq(e.anchor,nil)
  e:key(E.DOWN,4);eq(e.caret,#e.text);eq(e.anchor,nil)
end)

test('Notes editor typing, paste and Enter replace a selection; Delete and Backspace remove it', function()
  local E=dofile('inspector/notes_editor.lua')
  for _,key in ipairs({string.byte('X'),13,22,8,E.DELETE,127}) do
    local e=E.new('aé🎵z');e.anchor=1;e.caret=#'aé🎵'
    e:key(key,0,function() return 'p\r\nq' end)
    local replacement=key==string.byte('X') and 'X' or key==13 and '\n' or key==22 and 'p\nq' or ''
    eq(e.text,'a'..replacement..'z');eq(e.caret,1+#replacement);eq(e.anchor,nil)
    -- Reverse selections use the same replacement range.
    e=E.new('aé🎵z');e.anchor=#'aé🎵';e.caret=1;e:insert('R');eq(e.text,'aRz');eq(e.caret,2);eq(e.anchor,nil)
  end
  local e=E.new('abc');e.anchor=0;e.caret=2;e:insert('\255');eq(e.text,'abc');eq(notes_selected(e),'ab')
end)

test('Notes editor word-delete and macOS row-delete preserve UTF-8 and visual boundaries', function()
  local E=dofile('inspector/notes_editor.lua')
  for _,mac in ipairs({true,false}) do
    local e=E.new('héllo,  wörld\n🎵 x',mac);e.caret=#e.text;local cap=mac and 16 or 4
    for _,text in ipairs({'héllo,  wörld\n🎵 ','héllo,  wörld\n','héllo,  ',''}) do
      e:key(8,cap);eq(e.text,text);eq(e.caret,#text)
    end
    e:key(8,cap);eq(e.text,'')
    e=E.new('ab\ncd',mac);e.anchor=1;e.caret=4;e:key(8,cap);eq(e.text,'ad');eq(e.caret,1)
  end
  local e=E.new('abédefghi',true);e:layout(3,function(s) return utf8.len(s) end);e.caret=#'abéde'
  e:key(8,4);eq(e.text,'abéfghi');eq(e.caret,#'abé');eq(e.anchor,nil)
  local e2=E.new('ab\ncd',true);e2.caret=4;e2:key(8,4);eq(e2.text,'ab\nd');eq(e2.caret,3)
end)

test('Notes editor select-all copy cut and unsupported modifiers never insert control characters', function()
  local E=dofile('inspector/notes_editor.lua')
  for _,mac in ipairs({true,false}) do
    for _,keys in ipairs({{1,3,24},{65,67,88},{97,99,120}}) do
      local e=E.new('héllo\n🎵',mac);local copied={}
      local function put(...) eq(select('#',...),1);copied[#copied+1]=...;return true end
      e:key(keys[1],4);eq(notes_selected(e),e.text);eq(e.anchor,0);eq(e.caret,#e.text)
      e:key(keys[2],4,nil,put);eq(copied[1],e.text);eq(notes_selected(e),e.text)
      e:key(keys[3],4,nil,put);eq(copied[2],'héllo\n🎵');eq(e.text,'');eq(e.caret,0);eq(e.anchor,nil)
      e:key(keys[2],4,nil,put);eq(#copied,2)
    end
  end
  local e=E.new('abc',true);e:key(1,4)
  e:key(24,4);eq(e.text,'abc');eq(notes_selected(e),'abc')
  e:key(24,4,nil,function() return false end);eq(e.text,'abc');eq(notes_selected(e),'abc')
  for _,cap in ipairs({4,16,32,4|16,4|32}) do
    for _,key in ipairs({2,26,257,282,string.byte('q'),0x7501F3B5,13}) do
      if key~=13 or (cap&(4|32))==0 then e:key(key,cap);eq(e.text,'abc');eq(notes_selected(e),'abc') end
    end
  end
  eq(e:key(27,8),'cancel');eq(e:key(13,4),'commit');eq(e:key(13,32),'commit');eq(e:key(10,0),'commit')
end)

local function notes_pointer(app,g,x,row,cap)
  local v=app.view;local b=assert(v.notes.left.body)
  g.mouse_x=(b.x+4+x*10/v.scale)*v.scale;g.mouse_y=(b.y+4+row*14+3)*v.scale;g.mouse_cap=cap
  assert(app:frame())
end

test('Notes app double-click starts editing and selects the word under either half of a glyph without writing', function()
  local h,g,app=notes_app();local v=app.view
  h.a.notes='one two';h.clock=h.clock+.51;app:frame();assert(not v.notes.edit)
  notes_pointer(app,g,2.8,0,1);notes_pointer(app,g,2.8,0,0)
  local edit=assert(v.notes.edit);eq(edit.editor.caret,3);eq(notes_selected(edit.editor),'')
  h.clock=h.clock+.15
  notes_pointer(app,g,2.6,0,1);notes_pointer(app,g,2.6,0,0)
  eq(v.notes.edit,edit);eq(notes_selected(edit.editor),'one');eq(#h.writes,0);eq(#h.undos,0)
  notes_key(app,g,27);app:stop();eq(h.a.notes,'one two');eq(#h.writes,0);eq(#h.undos,0)
end)

test('Notes app triple-click selects the whole wrapped hard line; fourth click is a plain caret', function()
  local h,g,app=notes_app();local v=app.view
  local paragraph='one two three four five six seven eight nine ten eleven twelve'
  h.a.notes='before\n'..paragraph..'\nafter';h.clock=h.clock+.51;app:frame()
  local display=v.notes.left.display;assert(#display.rows>4)
  for count=1,3 do
    notes_pointer(app,g,1,2,1);notes_pointer(app,g,1,2,0);h.clock=h.clock+.1
    if count==2 then assert(notes_selected(v.notes.edit.editor)~='') end
  end
  local e=v.notes.edit.editor;eq(notes_selected(e),paragraph);eq(#h.writes,0);eq(#h.undos,0)
  -- The selection's caret may reveal another visual row, but the fourth press still resets the count.
  notes_pointer(app,g,1,2,1);notes_pointer(app,g,1,2,0);eq(e.anchor,nil)
  notes_key(app,g,27);app:stop();eq(#h.writes,0);eq(#h.undos,0)
end)

test('Notes app click count uses consecutive press time and point distance, then restarts after three', function()
  for _,case in ipairs({{.39,.3,true},{.41,0,false},{.1,.5,false}}) do
    local h,g,app=notes_app();local v=app.view
    h.a.notes='one two';h.clock=h.clock+.51;app:frame()
    notes_pointer(app,g,1,0,1);notes_pointer(app,g,1,0,0)
    h.clock=h.clock+case[1]
    notes_pointer(app,g,1+case[2],0,1);notes_pointer(app,g,1+case[2],0,0)
    local e=v.notes.edit.editor
    eq(notes_selected(e),case[3] and 'one' or '');if not case[3] then eq(e.anchor,nil) end
    -- A nearby next press counts from the most recent press, not the original one.
    h.clock=h.clock+.1
    notes_pointer(app,g,1+case[2],0,1);notes_pointer(app,g,1+case[2],0,0)
    eq(notes_selected(e),case[3] and 'one two' or 'one')
    eq(#h.writes,0);eq(#h.undos,0);notes_key(app,g,27);app:stop()
  end
  local h,g,app=notes_app();local v=app.view
  h.a.notes='one two';h.clock=h.clock+.51;app:frame()
  for _,expected in ipairs({'','one','one two','','one'}) do
    notes_pointer(app,g,1,0,1);notes_pointer(app,g,1,0,0)
    eq(notes_selected(v.notes.edit.editor),expected);h.clock=h.clock+.1
  end
  notes_key(app,g,27);app:stop();eq(#h.writes,0);eq(#h.undos,0)
end)

test('Notes app double-click selects punctuation, multiple spaces and UTF-8 runs', function()
  for _,case in ipairs({{2.8,'héllo'},{6.8,',...'},{11.8,'   '},{16.8,'wörld'},{22,'🎵'}}) do
    local h,g,app=notes_app();local v=app.view;g.w=600
    h.a.notes='héllo,...   wörld 🎵';h.clock=h.clock+.51;app:frame()
    for _=1,2 do
      notes_pointer(app,g,case[1],0,1);notes_pointer(app,g,case[1],0,0);h.clock=h.clock+.1
    end
    eq(notes_selected(v.notes.edit.editor),case[2]);eq(#h.writes,0);eq(#h.undos,0)
    notes_key(app,g,27);app:stop()
  end
end)

test('Notes app multi-click never commits a dirty draft and Shift click keeps its anchor', function()
  local h,g,app=notes_app();local v=app.view
  h.a.notes='one two';h.clock=h.clock+.51;app:frame()
  notes_pointer(app,g,0,0,1);notes_pointer(app,g,0,0,0);notes_key(app,g,string.byte('X'))
  for _=1,2 do
    notes_pointer(app,g,1,0,1);notes_pointer(app,g,1,0,0);h.clock=h.clock+.1
  end
  local e=v.notes.edit.editor;eq(notes_selected(e),'Xone');eq(e.anchor,0)
  notes_pointer(app,g,1.5,0,9);notes_pointer(app,g,1.5,0,8)
  eq(e.anchor,0);eq(e.caret,2);eq(notes_selected(e),'Xo')
  eq(h.a.notes,'one two');eq(#h.writes,0);eq(#h.undos,0)
  notes_key(app,g,27);app:stop()
end)

test('Notes app double-click drag extends characters from the press without writes or Undo', function()
  local h,g,app=notes_app();local v=app.view
  h.a.notes='one two';h.clock=h.clock+.51;app:frame()
  notes_pointer(app,g,1,0,1);notes_pointer(app,g,1,0,0);h.clock=h.clock+.1
  notes_pointer(app,g,1,0,1);eq(notes_selected(v.notes.edit.editor),'one')
  notes_pointer(app,g,5,0,1);notes_pointer(app,g,5,0,0)
  eq(notes_selected(v.notes.edit.editor),'ne t');eq(#h.writes,0);eq(#h.undos,0)
  notes_key(app,g,27);app:stop()
end)

test('Notes app triple-click keeps a long wrapped word under the pointer and selects its hard line', function()
  local h,g,app=notes_app();local v=app.view
  local paragraph=string.rep('a',180)
  h.a.notes=paragraph..'\nafter';h.clock=h.clock+.51;app:frame()
  for _=1,3 do
    notes_pointer(app,g,1,0,1);notes_pointer(app,g,1,0,0);h.clock=h.clock+.1
    eq(v.notes.left.scroll,0)
  end
  eq(notes_selected(v.notes.edit.editor),paragraph);eq(#h.writes,0);eq(#h.undos,0)
  notes_key(app,g,27);app:stop()
end)

test('Notes app drag selects across rows, draws row highlights and never commits on drag or release', function()
  local h,g,app=notes_app();local v=app.view
  h.a.notes='abc\ndef\nghi\njkl\nmno';h.clock=h.clock+.51;app:frame()
  notes_pointer(app,g,1,0,1);local e=v.notes.edit.editor;eq(e.caret,1)
  local rect=v.rect;local highlights={}
  v.rect=function(self,x,y,w,height,color)
    if color[4] and color[4]<255 and height==14 then highlights[#highlights+1]={x=x,y=y,w=w,h=height} end
    return rect(self,x,y,w,height,color)
  end
  notes_pointer(app,g,2,1,1);eq(notes_selected(e),'bc\nde');assert(v.notes.edit);eq(#h.writes,0)
  eq(#highlights,2);eq(highlights[1].w,20/v.scale);eq(highlights[2].w,20/v.scale)
  notes_pointer(app,g,2,1,0);eq(notes_selected(e),'bc\nde');eq(#h.undos,0)
  -- Shift-click keeps the press/selection anchor; plain click clears it.
  notes_pointer(app,g,3,2,9);notes_pointer(app,g,3,2,8);eq(e.anchor,1);eq(notes_selected(e),'bc\ndef\nghi')
  notes_pointer(app,g,1,1,1);notes_pointer(app,g,1,1,0);eq(e.caret,5);eq(e.anchor,nil)
  -- Held frames outside the band scroll down, then back up, without outside-click commit.
  notes_pointer(app,g,1,0,1);local drag=v.notes.edit.editor
  notes_pointer(app,g,2,4,1);eq(v.notes.left.scroll,1);eq(drag.caret,14)
  notes_pointer(app,g,3,4,1);eq(v.notes.left.scroll,2);eq(drag.caret,#drag.text)
  notes_pointer(app,g,0,-1,1);eq(v.notes.left.scroll,1);eq(drag.caret,4)
  notes_pointer(app,g,0,-1,1);eq(v.notes.left.scroll,0);eq(drag.caret,0)
  notes_pointer(app,g,0,-1,0);assert(v.notes.edit);eq(#h.undos,0);eq(#h.writes,0)
  notes_key(app,g,27);app:stop()
end)

test('Notes app Shift click starts at the existing caret and copy cut guard optional clipboard APIs', function()
  local h,g,app=notes_app();local v=app.view;h.a.notes='abc def';h.clock=h.clock+.51;app:frame()
  notes_pointer(app,g,1,0,1);notes_pointer(app,g,1,0,0)
  notes_pointer(app,g,3,0,9);notes_pointer(app,g,3,0,8);eq(notes_selected(v.notes.edit.editor),'bc')
  local copied={};h.CF_SetClipboard=function(...) eq(select('#',...),1);copied[#copied+1]=... end
  notes_key(app,g,3,4);eq(copied[1],'bc');eq(notes_selected(v.notes.edit.editor),'bc')
  notes_key(app,g,24,4);eq(copied[2],'bc');eq(v.notes.edit.editor.text,'a def');eq(#h.writes,0)
  notes_key(app,g,1,4);local text=v.notes.edit.editor.text
  h.CF_SetClipboard=nil;notes_key(app,g,24,4);eq(v.notes.edit.editor.text,text)
  h.CF_SetClipboard=function() error('clipboard unavailable') end;notes_key(app,g,24,4);eq(v.notes.edit.editor.text,text)
  h.CF_SetClipboard=function() error('must not call absent API') end
  h.APIExists=function(name) return name~='CF_SetClipboard' end
  notes_key(app,g,24,4);eq(v.notes.edit.editor.text,text)
  notes_key(app,g,27);app:stop();eq(h.a.notes,'abc def');eq(#h.undos,0)
end)

test('Notes app failed paste preserves selection and platform detection drives modifier navigation', function()
  local E=dofile('inspector/notes_editor.lua')
  for _,os in ipairs({'OSX64','macOS-arm64','Win64','Linux'}) do
    local h,g,app=notes_app();h.GetOS=function() return os end
    h.a.notes='one two';h.clock=h.clock+.51;app:frame()
    notes_pointer(app,g,0,0,1);notes_pointer(app,g,0,0,0)
    local e=app.view.notes.edit.editor;eq(e.mac,os=='OSX64' or os=='macOS-arm64')
    notes_key(app,g,E.RIGHT,e.mac and 16 or 4);eq(e.caret,3)
    notes_key(app,g,1,4);h.CF_GetClipboard=function() error('clipboard unavailable') end
    notes_key(app,g,22,4);eq(e.text,'one two');eq(notes_selected(e),'one two')
    notes_key(app,g,27);app:stop();eq(#h.writes,0)
  end
end)

test('Notes editor macOS modified Home End aliases match arrow navigation', function()
  local E=dofile('inspector/notes_editor.lua');local e=E.new('one two three',true)
  e:key(E.END,16|8);eq(notes_selected(e),'one')
  e:key(E.END,16|8);eq(notes_selected(e),'one two')
  e:key(E.HOME,16|8);eq(notes_selected(e),'one ')
  e:key(E.HOME,4);eq(e.caret,0);eq(e.anchor,nil)
  e:key(E.END,4);eq(e.caret,#e.text)
  e.anchor=4;e.caret=7;e:key(E.LEFT,4);eq(e.caret,0);eq(e.anchor,nil)
  e.anchor=7;e.caret=4;e:key(E.RIGHT,4);eq(e.caret,#e.text);eq(e.anchor,nil)
end)

test('Notes editor modified arrows navigate rather than merely collapsing an active selection', function()
  local E=dofile('inspector/notes_editor.lua')
  for _,case in ipairs({{true,16},{true,4},{false,4}}) do
    local e=E.new('one two three',case[1]);e.anchor=0;e.caret=7
    e:key(E.RIGHT,case[2]);eq(e.caret,#e.text);eq(e.anchor,nil)
    e.anchor=#e.text;e.caret=4;e:key(E.LEFT,case[2]);eq(e.caret,0);eq(e.anchor,nil)
  end
end)

test('startup block creation and removal preserve existing bytes', function()
  local Startup=dofile('inspector/startup.lua')
  local path='/Scripts/Just the Strip.lua'
  local block=assert(Startup.enable('',path));assert(block:find('-- BEGIN Just the Strip\n',1,true)==1)
  assert(block:find('pcall(reaper.AddRemoveReaScript, true, 0, '..string.format('%q',path)..', true)',1,true))
  for _,original in ipairs({'','-- user\n','-- user','-- user\r\n','-- user\n\n','-- user\r',
      '-- user\r\n\r\n','this is not Lua\n','error("do not execute")',
      '-- BEGIN Docker Memory\r\ndo\r\nend\r\n-- END Docker Memory'}) do
    local enabled=assert(Startup.enable(original,path))
    eq(enabled:sub(1,#original),original)
    eq(Startup.present(enabled),true)
    eq(assert(Startup.enable(enabled,'/moved.lua')),enabled)
    eq(assert(Startup.disable(enabled)),original)
  end
end)

test('startup markers reject malformed states without replacing foreign content', function()
  local S=dofile('inspector/startup.lua')
  local block=assert(S.enable('','/old.lua'))
  for _,content in ipairs({'-- BEGIN Just the Strip\n',block..block,
      '-- END Just the Strip\n', '-- END Just the Strip\n-- BEGIN Just the Strip\n'}) do
    local _,err=S.present(content);assert(err:find('__startup.lua',1,true))
    local changed,why=S.enable(content,'/new.lua');eq(changed,nil);eq(why,err)
    changed,why=S.disable(content);eq(changed,nil);eq(why,err)
  end
  eq(S.disable('print("-- BEGIN Just the Strip")\n'),'print("-- BEGIN Just the Strip")\n')
  local other='-- BEGIN Docker Memory\ndo\nend\n-- END Docker Memory\n'
  eq(S.disable(block..other),other)
  local original='-- original\n'
  eq(S.disable(assert(S.enable(original,'/old.lua'))..other),original..other)
  eq(S.disable(block:sub(1,-2)), '') -- hand-edited END marker without a final newline
  eq(S.disable('-- user\n'..block),'-- user\n') -- no blank separator to remove
  eq(S.disable(block:gsub('\n','\r\n')), '')
end)

test('startup quoted paths execute with exact host argument counts and guarded registration', function()
  local S=dofile('inspector/startup.lua')
  for _,path in ipairs({'/Scripts/Just the Strip.lua','/Scripts/a"b.lua',[[C:\Users\name\Just the Strip.lua]],'/音楽/é.lua'}) do
    local registered,commands={},{}
    local r={AddRemoveReaScript=function(...)
      eq(select('#',...),4);registered[#registered+1]={...};return 123
    end,Main_OnCommand=function(...)
      eq(select('#',...),2);commands[#commands+1]={...}
    end}
    local block=assert(S.enable('',path))
    assert(load(block,'startup','t',{reaper=r,pcall=pcall}))()
    eq(#registered,1);eq(registered[1][1],true);eq(registered[1][2],0)
    eq(registered[1][3],path);eq(registered[1][4],true)
    eq(#commands,1);eq(commands[1][1],123);eq(commands[1][2],0)
    for _,fail in ipairs({function() error('registration failed') end,function() return 0 end,function() return nil end}) do
      r.AddRemoveReaScript=fail;commands={}
      assert(load(block,'startup','t',{reaper=r,pcall=pcall}))();eq(#commands,0)
    end
  end
end)

test('startup enable refuses nonabsolute entry paths without changing existing blocks', function()
  local S=dofile('inspector/startup.lua')
  for _,path in ipairs({'Just the Strip.lua','./Just the Strip.lua','C:Just the Strip.lua'}) do
    local changed,err=S.enable('',path);eq(changed,nil);assert(err:find('absolute',1,true))
  end
  local block=assert(S.enable('','/Scripts/Just the Strip.lua'))
  eq(S.enable(block,'relative.lua'),block)
end)

local function startup_fixture(name,scripts)
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local dir=h.cache..'/startup-'..name
  assert(os.execute('rm -rf "'..dir..'" && mkdir -p "'..dir..(scripts==false and '' or '/Scripts')..'"'))
  h.GetResourcePath=function() return dir end
  local app=dofile('inspector/app.lua').new(h,g,dir..'/Just the Strip.lua');assert(app:start())
  return app,h,g,dir..'/Scripts/__startup.lua'
end
local function startup_read(path)
  local f=io.open(path,'rb');if not f then return nil end
  local data=assert(f:read('a'));assert(f:close());return data
end
local function startup_write(path,data)
  local f=assert(io.open(path,'wb'));assert(f:write(data));assert(f:close())
end

test('startup menu reads the file every time and writes only on explicit choice', function()
  local S=dofile('inspector/startup.lua')
  local app,h,g,path=startup_fixture('menu')
  eq(startup_read(path),nil);app:frame();eq(startup_read(path),nil)
  g.menu=0;app:menu();assert(g.menus[#g.menus]:find('|Run on REAPER startup',1,true))
  eq(startup_read(path),nil)
  local index,depth=0,0
  for item in g.menus[#g.menus]:gmatch('[^|]+') do
    if item:sub(1,1)=='>' then depth=depth+1 else index=index+1 end
    if item:sub(1,1)=='<' then depth=depth-1 end
    if item=='Run on REAPER startup' then eq(index,19);eq(depth,0) end
  end
  g.menu=19;app:menu()
  local block=assert(startup_read(path));eq(S.present(block),true)
  assert(block:find(string.format('%q',h.GetResourcePath()..'/Just the Strip.lua'),1,true))
  eq(app.view.notice.text,'Just the Strip will start with REAPER')
  g.menu=0;app:menu();assert(g.menus[#g.menus]:find('|!Run on REAPER startup',1,true))
  startup_write(path,assert(S.enable('-- another tool\r\n','/moved/Just the Strip.lua')))
  app:menu();assert(g.menus[#g.menus]:find('|!Run on REAPER startup',1,true))
  g.menu=19;app:menu();eq(startup_read(path),'-- another tool\r\n')
  eq(app.view.notice.text,'Startup entry removed')
  startup_write(path,block);app:menu();eq(startup_read(path),'') -- leave the file, even if now empty
  startup_write(path,block);g.menu=0;app:menu();assert(g.menus[#g.menus]:find('|!Run on REAPER startup',1,true))
  startup_write(path,'');app:menu();assert(g.menus[#g.menus]:find('|Run on REAPER startup',1,true))
  app:stop();eq(startup_read(path),'')
end)

test('startup menu refuses malformed files and missing Scripts directory without writes', function()
  local app,h,g,path=startup_fixture('refused')
  for _,data in ipairs({'-- BEGIN Just the Strip\n','-- BEGIN Just the Strip\n-- BEGIN Just the Strip\n-- END Just the Strip\n'}) do
    startup_write(path,data);g.menu=19;app:menu();eq(startup_read(path),data)
    assert(app.view.notice.text:find('__startup.lua',1,true));assert(app.view.notice.text:find('by hand',1,true))
  end
  app:stop()
  app,h,g,path=startup_fixture('missing',false);g.menu=19;app:menu()
  eq(startup_read(path),nil);assert(app.view.notice.text:find('Could not',1,true));app:stop()
end)

test('startup atomic writes preserve the original and clean temporary files on IO failure', function()
  local app,h,g,path=startup_fixture('io');local original='-- keep these bytes\r\n'
  local open,rename=io.open,os.rename
  for _,failure in ipairs({'read','open','write','close','verify'}) do
    startup_write(path,original);local temp,renamed
    local ok,err=xpcall(function()
      io.open=function(p,mode)
        if failure=='read' and p==path and mode=='rb' then return nil,'denied',13 end
        if p~=path and p:sub(1,#path)==path and mode=='wb' then
          temp=p
          if failure=='open' then return nil,'denied',13 end
          local f=assert(open(p,mode))
          if failure=='write' or failure=='close' then
            return {write=function(_,data)
              if failure=='write' then f:write('partial');return nil,'disk full' end
              return f:write(data)
            end,close=function()
              local closed=f:close();if failure=='close' then return nil,'flush failed' end;return closed
            end}
          end
          return f
        end
        if failure=='verify' and renamed and p==path and mode=='rb' then
          renamed=false;return nil,'readback failed',13
        end
        return open(p,mode)
      end
      os.rename=function(from,to)
        temp=from;if failure=='rename' then return nil,'rename failed' end
        local result,why=rename(from,to);renamed=result;return result,why
      end
      g.menu=19;app:menu()
    end,debug.traceback)
    io.open,os.rename=open,rename
    assert(ok,err);eq(startup_read(path),original)
    if temp then eq(startup_read(temp),nil) end
    assert(app.view.notice.text:find('Could not',1,true),failure)
  end
  app:stop()
end)

test('startup write falls back to writing in place where rename cannot replace a file (Windows)', function()
  local app,h,g,path=startup_fixture('norename');local original='-- keep these bytes\r\n'
  local open,rename=io.open,os.rename
  for _,in_place in ipairs({true,false}) do
    startup_write(path,original);local temp
    local ok,err=xpcall(function()
      os.rename=function(from) temp=from;return nil,'file exists' end
      io.open=function(p,mode)
        if not in_place and p==path and mode=='wb' then return nil,'denied',13 end
        return open(p,mode)
      end
      g.menu=19;app:menu()
    end,debug.traceback)
    io.open,os.rename=open,rename
    assert(ok,err);assert(temp);eq(startup_read(temp),nil)
    if in_place then
      local written=startup_read(path)
      eq(written:sub(1,#original),original);assert(written:find('-- BEGIN Just the Strip',1,true))
      assert(app.view.notice.text:find('will start with REAPER',1,true))
    else
      eq(startup_read(path),original);assert(app.view.notice.text:find('Could not',1,true))
    end
  end
  app:stop()
end)

test('multichannel audio input: label, menu and selection follow track channel count', function()
  local fake=dofile('tests/synthetic.lua');local h,g=fake.host(),fake.gfx()
  local names={[0]='Front Mic',[1]='Guitar 1',[2]='Guitar 2',[3]='SPDIF L',[4]='SPDIF R',[5]='Line 1',
    [6]='Optical 1',[7]='Optical 2',[8]='Optical 3',[9]='Optical 4',[10]='Optical 5',[11]='Optical 6'}
  local num_inputs=12
  h.GetNumAudioInputs=function() return num_inputs end
  h.GetInputChannelName=function(i) return names[i] or '' end
  local Theme=dofile('inspector/theme.lua');local m=dofile('inspector/model.lua').new(h)
  local v=strip_view().new(h,g,m,assert(Theme.resolve(REAPERTIPS)))

  -- Label decoding: multichannel bit 2048 takes precedence over stereo bit 1024 and handles missing nchan safely.
  eq(v:input_label(2048+6,6),'Optical 1..Optical 6 [6 chan]')
  eq(v:input_label(2048+1024+6,6),'Optical 1..Optical 6 [6 chan]')
  eq(v:input_label(2048+6),'Optical 1..')
  eq(v:input_label(2048+6,0),'Optical 1..')
  eq(v:input_label(2048+12,4),'Input 13..Input 16 [4 chan]')

  -- Default 2-channel track omits any multichannel submenu.
  h.a.values.I_NCHAN=2;h.a.values.I_RECINPUT=0
  local s=m:snapshot();eq(s.I_NCHAN,2)
  v:input_menu(s)
  local menu2=g.menus[#g.menus]
  assert(menu2:find('>Input: Mono|',1,true));assert(menu2:find('>Input: Stereo|',1,true))
  eq(menu2:find('channel|',1,true),nil)

  -- 6-channel track shows Input: 6 channel with checked active entry and writes 2048+i on pick.
  h.a.values.I_NCHAN=6;h.a.values.I_RECINPUT=2048+6
  s=m:snapshot();eq(s.I_NCHAN,6)
  -- Index math: None(1), Mono(12 -> 2..13), Stereo(11 -> 14..24), Multi(7 -> 25..31). Pick first multi item (25 -> 2048+0).
  g.menu=25;v:input_menu(s)
  local menu6=g.menus[#g.menus]
  assert(menu6:find('>Input: 6 channel|Front Mic..Line 1 [6 chan]|',1,true),menu6)
  assert(menu6:find('<!Optical 1..Optical 6 [6 chan]|',1,true),menu6)
  eq(h.a.values.I_RECINPUT,2048);eq(h.open,0);eq(#h.undos,1)

  -- When hardware has fewer inputs than track channels, omit the empty multichannel submenu.
  num_inputs=4;g.menu=0;v:input_menu(s)
  eq(g.menus[#g.menus]:find('Input: 6 channel',1,true),nil)

  -- Strip rendering passes s.I_NCHAN to input_label instead of falling back to the mono start channel.
  num_inputs=12;h.a.values.I_RECINPUT=2048+6
  g.calls={};g.w=244;g.h=1400;v:frame()
  local saw_multi=false
  for _,c in ipairs(g.calls) do
    if c[1]=='drawstr' and type(c[2])=='string' and c[2]:find('Optical 1..',1,true) then saw_multi=true;break end
  end
  assert(saw_multi,'strip drew multichannel label')
end)

for _, t in ipairs(tests) do
  local ok, err = xpcall(t[2], debug.traceback)
  if ok then passed = passed + 1; print('PASS '..t[1]) else print('FAIL '..t[1]..'\n'..err) end
end
print(('%d/%d offline tests passed'):format(passed,#tests))
os.exit(passed == #tests and 0 or 1)
