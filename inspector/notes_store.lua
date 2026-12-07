-- Adapter for the current TK shared format. Independent implementation of its
-- documented storage contract: never loads TK code or reads/writes legacy keys.
local here=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])') or './'
local J=dofile(here..'json.lua')
local M={NAMESPACE='TK_NOTES_SHARED',KEY='PROJECT::blocks'}
local alphabet='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
function M.base64_encode(text)
  local out={}
  for i=1,#text,3 do
    local a,b,c=text:byte(i,i+2);local bits=(a<<16)|((b or 0)<<8)|(c or 0)
    out[#out+1]=alphabet:sub((bits>>18)+1,(bits>>18)+1)
    out[#out+1]=alphabet:sub(((bits>>12)&63)+1,((bits>>12)&63)+1)
    out[#out+1]=b and alphabet:sub(((bits>>6)&63)+1,((bits>>6)&63)+1) or '='
    out[#out+1]=c and alphabet:sub((bits&63)+1,(bits&63)+1) or '='
  end
  return table.concat(out)
end
function M.base64_decode(text)
  if type(text)~='string' or #text%4~=0 or text:find('[^%w+/=]') then return nil end
  local out={}
  for i=1,#text,4 do
    local a,b,c,d=text:sub(i,i),text:sub(i+1,i+1),text:sub(i+2,i+2),text:sub(i+3,i+3)
    if a=='=' or b=='=' or (c=='=' and d~='=') or ((c=='=' or d=='=') and i+3~=#text) then return nil end
    local function digit(s) return s=='=' and 0 or (alphabet:find(s,1,true) or 0)-1 end
    a,b,c,d=digit(a),digit(b),digit(c),digit(d)
    if math.min(a,b,c,d)<0 then return nil end
    local bits=(a<<18)|(b<<12)|(c<<6)|d
    out[#out+1]=string.char((bits>>16)&255)
    if text:sub(i+2,i+2)~='=' then out[#out+1]=string.char((bits>>8)&255) end
    if text:sub(i+3,i+3)~='=' then out[#out+1]=string.char(bits&255) end
  end
  return table.concat(out)
end
local function available(r,key)
  return type(r[key])=='function' and (not r.APIExists or r.APIExists(key))
end
function M.raw(r,target,source)
  if source=='tk' then
    if target.master then
      if not available(r,'GetProjExtState') or not available(r,'SetProjExtState') then return '', 'TK project notes unavailable' end
      local _,raw=r.GetProjExtState(target.project,M.NAMESPACE,M.KEY);return raw or ''
    end
    if not available(r,'GetSetMediaTrackInfo_String') then return '', 'TK track notes unavailable' end
    local ok,raw=r.GetSetMediaTrackInfo_String(target.track,'P_EXT:'..M.NAMESPACE,'',false)
    -- REAPER returns false for a P_EXT key that was never written: that is an empty note, not an error.
    if not ok then return '' end
    return raw or ''
  end
  if target.master then
    if not available(r,'GetSetProjectNotes') then return '', 'Project notes unavailable' end
    return r.GetSetProjectNotes(target.project,false,'') or ''
  end
  if not available(r,'NF_GetSWSTrackNotes') or not available(r,'NF_SetSWSTrackNotes') then
    return '', 'SWS extension needed for track notes'
  end
  return r.NF_GetSWSTrackNotes(target.track) or ''
end
local function document(raw,master)
  local text=raw
  if not master and not raw:match('^%s*[{%[]') then text=M.base64_decode(raw) end
  local doc=text and J.decode(text)
  if J.kind(doc)~='object' then return nil,'TK notes read-only: invalid JSON document' end
  local reason
  local revision=J.integer_field(doc,'rev')
  if J.integer_field(doc,'version')~=1 then reason='TK notes read-only: unsupported version'
  elseif J.kind(doc.blocks)~='array' then reason='TK notes read-only: blocks is not a list'
  elseif not revision or revision<0 or revision>=math.maxinteger then
    reason='TK notes read-only: invalid revision'
  else
    local seen={}
    for _,block in ipairs(doc.blocks) do
      if J.kind(block)~='object' or type(block.id)~='string' or block.id=='' or seen[block.id] or type(block.body)~='string' then
        reason='TK notes read-only: invalid block';break
      end
      seen[block.id]=true
    end
    if #doc.blocks==0 then reason='TK notes read-only: add a block in TK' end
  end
  return doc,reason
end
function M.read(r,target,source,index,raw,hint)
  if raw==nil then raw,hint=M.raw(r,target,source) end
  local note={target=target,source=source,raw=raw,text=raw,index=1,count=1,readonly=hint~=nil,hint=hint}
  if hint then note.text=hint;return note end
  if source~='tk' then return note end
  note.text=''
  if raw=='' then note.new=true;return note end
  local doc,reason=document(raw,target.master)
  note.readonly=reason~=nil;note.hint=reason
  local blocks=doc and type(doc.blocks)=='table' and doc.blocks or {}
  if reason and J.kind(blocks)=='object' then
    -- Recover identifiable body text for display only; never coerce this map into
    -- a writable document or serialize it back to the store.
    local recovered={}
    if type(blocks.body)=='string' then recovered[1]=blocks
    else
      local keys={};for key in pairs(blocks) do keys[#keys+1]=key end;table.sort(keys)
      for _,key in ipairs(keys) do
        local block=blocks[key]
        if type(block)=='table' and type(block.body)=='string' then recovered[#recovered+1]=block end
      end
    end
    blocks=recovered
  end
  note.count=math.max(1,#blocks);note.index=math.max(1,math.min(note.count,index or 1))
  local b=blocks[note.index]
  if type(b)=='table' then
    note.text=type(b.body)=='string' and b.body or '';note.block_id=b.id;note.title=type(b.title)=='string' and b.title or ''
  end
  if not doc then note.text='Cannot decode TK notes' end
  return note
end
function M.normalize(text) return text:gsub('\r\n','\n'):gsub('\r','\n') end
-- Prepare a fresh merged payload, with no host mutation. The model owns the Undo and setter.
function M.prepare(r,note,text)
  if note.readonly then return nil,note.hint or 'Notes are read-only' end
  text=M.normalize(text)
  if text==M.normalize(note.text) then return nil,nil end
  local raw,hint=M.raw(r,note.target,note.source)
  if hint then return nil,hint end
  if note.source~='tk' then
    if text==M.normalize(raw) then return nil,nil end
    return text
  end
  local stamp=os.time();local doc,block
  if note.new then
    if raw~='' then return nil,'TK notes changed: reopen the note before editing' end
    local id=r.genGuid and r.genGuid('') or ('jts-%d-%s'):format(stamp,tostring({}):gsub('table: ',''))
    block=J.object({id=id,title='Notes',body=text,created_at=stamp,updated_at=stamp,font_size=14,
      font_family='sans-serif',text_color=0xE6EDF3FF,align='left',strokes=J.array(),line_colors=J.object(),images=J.array(),
      app=J.object({tk=J.object(),wb=J.object()})})
    doc=J.object({version=1,rev=0,blocks=J.array({block})}) -- no migration: TK may still rescue legacy notes
  else
    local reason
    doc,reason=document(raw,note.target.master)
    if reason then return nil,reason end
    for _,b in ipairs(doc.blocks) do if b.id==note.block_id then block=b;break end end
    if not block then return nil,'TK notes block no longer exists; edit discarded' end
    if text==M.normalize(block.body) then return nil,nil end
    block.body=text;block.updated_at=stamp
  end
  doc.rev=J.integer_field(doc,'rev')+1;doc.owner='just_the_strip';doc.updated_at=stamp
  local encoded=J.encode(doc)
  return note.target.master and encoded or M.base64_encode(encoded)
end
return M
