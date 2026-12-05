-- Materialize fixed test inputs into a disposable resource folder. Never loads
-- production recognizers, reads installed themes or changes the fixture sources.
local M = {}
local function read(path)
  local f=assert(io.open(path,'rb'));local data=f:read('a');f:close();return data
end
local function write(path,data)
  local f=assert(io.open(path,'wb'));assert(f:write(data));f:close()
end
local function mkdir(path)
  assert(os.execute("mkdir -p '"..path:gsub("'","'\\''").."'"))
end
local function crc32(data)
  local crc=0xffffffff
  for i=1,#data do
    crc=crc~data:byte(i)
    for _=1,8 do crc=(crc>>1)~((crc&1)~=0 and 0xedb88320 or 0) end
  end
  return (~crc)&0xffffffff
end
-- Independent stored-ZIP writer, not the production reader under test.
local function archive(entries)
  local body,central,offset={},{},0
  local names={};for name in pairs(entries) do names[#names+1]=name end;table.sort(names)
  for _,name in ipairs(names) do
    local data=entries[name];local crc,size=crc32(data),#data
    local record=string.pack('<I4I2I2I2I2I2I4I4I4I2I2',0x04034b50,20,0,0,0,0,crc,size,size,#name,0)..name..data
    body[#body+1]=record
    central[#central+1]=string.pack('<I4I2I2I2I2I2I2I4I4I4I2I2I2I2I2I4I4',
      0x02014b50,20,20,0,0,0,0,crc,size,size,#name,0,0,0,0,0,offset)..name
    offset=offset+#record
  end
  local directory=table.concat(central)
  return table.concat(body)..directory..string.pack('<I4I2I2I2I2I4I4I2',0x06054b50,0,0,#names,#names,#directory,offset,0)
end
function M.create(resource)
  local fixtures=dofile('tests/fixtures/themes/data.lua')
  local pool=read('tests/fixtures/themes/pngs.bin');local pngs,pos={},1
  while pos<=#pool do
    local w,h,n;w,h,n,pos=string.unpack('>I4I4I4',pool,pos)
    pngs[w..'x'..h]=pool:sub(pos,pos+n-1);pos=pos+n
  end
  assert(pos==#pool+1,'truncated PNG pool')
  local home=resource..'/ColorThemes';mkdir(home)
  for name,spec in pairs(fixtures.themes) do
    local cfg,ini,images=fixtures.scripts[spec[1]],fixtures.settings[spec[2]],fixtures.images[spec[3]]
    if name=='Reapertips Theme_Custom2.ReaperTheme' then
      -- The old fixture exercises a real ui_img directory and scale subfolders,
      -- not just archives (and does not need an env.cache to resolve).
      local dir=home..'/Reapertips Theme_Custom2';mkdir(dir)
      write(dir..'/rtconfig.txt',cfg)
      for image,size in pairs(images) do
        local path=dir..'/'..image;mkdir(path:match('^(.*)/'));write(path,assert(pngs[size],size))
      end
      write(home..'/'..name,'[REAPER]\nui_img=Reapertips Theme_Custom2\n'..ini)
    elseif name:match('%.ReaperTheme$') then
      -- Sidecars share their sibling's synthetic archive, with explicit overrides.
      local zip=name:gsub('%.ReaperTheme$','.ReaperThemeZip')
      write(home..'/'..name,'[REAPER]\nui_img='..zip..'\n'..ini)
    else
      local prefix=name:find('Flat Madness',1,true) and 'FM_fixture/' or 'fixture/'
      local entries={['Fixture.ReaperTheme']='[REAPER]\nui_img='..prefix..'\n'..ini,[prefix..'rtconfig.txt']=cfg}
      for image,size in pairs(images) do entries[prefix..image]=assert(pngs[size],size) end
      write(home..'/'..name,archive(entries))
      local sidecar=name:gsub('%.ReaperThemeZip$','.ReaperTheme')
      if sidecar~=name and not fixtures.themes[sidecar] then
        write(home..'/'..sidecar,'[REAPER]\nui_img='..name..'\n'..ini)
      end
    end
  end
  -- Some reference sidecars point at private unpacked forks rather than having
  -- a sibling archive. Write those fixed contracts as archives too.
  for name,spec in pairs(fixtures.themes) do
    if name:match('%.ReaperTheme$') and name~='Reapertips Theme_Custom2.ReaperTheme' then
      local zip=name:gsub('%.ReaperTheme$','.ReaperThemeZip')
      if not fixtures.themes[zip] then
        local prefix='fixture/'
        local entries={['Fixture.ReaperTheme']='[REAPER]\nui_img='..prefix..'\n'..fixtures.settings[spec[2]],
          [prefix..'rtconfig.txt']=fixtures.scripts[spec[1]]}
        for image,size in pairs(fixtures.images[spec[3]]) do entries[prefix..image]=assert(pngs[size],size) end
        write(home..'/'..zip,archive(entries))
      end
    end
  end
end
local resource
function M.resource_path()
  if resource then return resource end
  local installed=os.getenv('JTS_TEST_RESOURCE_PATH')
  if installed then
    assert(installed:sub(1,1)=='/' and not installed:find('[\r\n%z]'),
      'JTS_TEST_RESOURCE_PATH must be an absolute REAPER resource folder')
    resource=installed:gsub('/+$','')
  else
    local tmp=os.getenv('TMPDIR') or '/tmp'
    resource=tmp:gsub('/+$','')..'/just-the-strip-tests/resources'
    M.create(resource)
  end
  return resource
end
return M
