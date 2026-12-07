local M={}
local BEGIN,END='-- BEGIN Just the Strip','-- END Just the Strip'
local MALFORMED='Fix the Just the Strip markers in Scripts/__startup.lua by hand.'
local function locate(content)
  local first,last,begins,ends,pos=nil,nil,0,0,1
  while pos<=#content do
    local nl=content:find('\n',pos,true)
    local line=content:sub(pos,nl and nl-1 or #content):gsub('\r$','')
    if line==BEGIN then begins=begins+1;first=pos end
    if line==END then ends=ends+1;last=nl or #content end
    pos=nl and nl+1 or #content+1
  end
  if begins>1 or ends>1 or begins~=ends or first and last<first then return nil,nil,MALFORMED end
  return first,last
end
function M.present(content)
  local first,_,err=locate(content)
  return first~=nil,err
end
function M.enable(content,path)
  local first,_,err=locate(content)
  if err then return nil,err end
  if first then return content end
  if type(path)~='string' or not (path:match('^[/\\]') or path:match('^%a:[/\\]')) then
    return nil,'Could not determine the absolute Just the Strip entry path.'
  end
  local separator=''
  if content~='' then
    if content:sub(-2)=='\r\n' then separator='\r\n'
    elseif content:sub(-1)=='\n' then separator='\n'
    else separator='\r\n\n' end
  end
  -- CRLF + LF distinguishes an added terminal newline from one already in the
  -- original file. Both are blank-line separators; no sidecar state is needed.
  return content..separator..BEGIN..'\ndo\n'..
    '  local ok, action = pcall(reaper.AddRemoveReaScript, true, 0, '..string.format('%q',path)..', true)\n'..
    '  if ok and action and action ~= 0 then reaper.Main_OnCommand(action, 0) end\nend\n'..END..'\n'
end
function M.disable(content)
  local first,last,err=locate(content)
  if err then return nil,err end
  if not first then return content end
  local prefix=content:sub(1,first-1)
  if prefix:sub(-3)=='\r\n\n' then prefix=prefix:sub(1,-4)
  elseif prefix:sub(-4)=='\r\n\r\n' then prefix=prefix:sub(1,-3)
  elseif prefix:sub(-2)=='\n\n' then prefix=prefix:sub(1,-2) end
  return prefix..content:sub(last+1)
end
function M.read(path)
  local f,err,code=io.open(path,'rb')
  if not f then
    if code==2 then return '',nil,false end
    return nil,'Could not read Scripts/__startup.lua: '..tostring(err)
  end
  local content,why=f:read('a');local closed,close_err=f:close()
  if not content or not closed then return nil,'Could not read Scripts/__startup.lua: '..tostring(why or close_err) end
  return content,nil,true
end
local function write(path,content)
  local f,err=io.open(path,'wb');if not f then return nil,err end
  local written,why=f:write(content);local closed,close_err=f:close()
  if not written or not closed then return nil,why or close_err end
  return true
end
local sequence=0
function M.toggle(path,entry)
  local content,err,exists=M.read(path)
  if not content then return nil,err end
  local present,why=M.present(content);if why then return nil,why end
  local changed;changed,err=(present and M.disable or M.enable)(content,entry)
  if not changed then return nil,err end
  sequence=sequence+1
  local token=tostring({}):gsub('[^%w]','')
  local temp=path..'.jts-'..os.time()..'-'..token..'-'..sequence..'.tmp'
  local _,temp_err,temp_exists=M.read(temp)
  if temp_err or temp_exists then return nil,'Could not create a startup temporary file.' end
  local function failed(message) os.remove(temp);return nil,'Could not update Scripts/__startup.lua: '..tostring(message) end
  local ok;ok,err=write(temp,changed);if not ok then return failed(err) end
  local staged;staged,err=M.read(temp)
  if staged~=changed then return failed(err or 'temporary file verification failed') end
  -- Refuse an edit made while the menu/write was in progress.
  local current,read_err,current_exists=M.read(path)
  if current~=content or current_exists~=exists then return failed(read_err or 'file changed; try again') end
  ok,err=os.rename(temp,path)
  if not ok then
    -- Windows refuses to rename over an existing file: write in place instead.
    -- The readback below catches a failed or partial write and restores the original.
    ok,err=write(path,changed);os.remove(temp)
  end
  local confirmed;confirmed,err=M.read(path)
  if confirmed~=changed then
    -- A post-rename read failure is not success. Restore the original via the
    -- same atomic replacement, never by truncating the user's startup file.
    local restored,restore_err
    if exists then
      restored,restore_err=write(temp,content)
      if restored then restored,restore_err=os.rename(temp,path) end
      if not restored then restored,restore_err=write(path,content);os.remove(temp) end
    else restored,restore_err=os.remove(path) end
    if not restored then return failed('verification failed; restore failed: '..tostring(restore_err)..'; check the file by hand') end
    return failed(err or 'readback verification failed')
  end
  return true,present and 'Startup entry removed' or 'Just the Strip will start with REAPER'
end
return M
