-- Small JSON codec for shared notes. Tagged containers retain [] versus {}, including
-- empty containers. Decimal/exponent and out-of-range numeric tokens stay boxed,
-- not rounded doubles. integer_field reads exact schema integers from either kind.
local M={}
local function tagged(kind,value) return setmetatable(value or {},{__json_kind=kind}) end
function M.kind(value)
  local mt=type(value)=='table' and getmetatable(value)
  return mt and mt.__json_kind
end
function M.array(value) return tagged('array',value) end
function M.object(value) return tagged('object',value) end
M.null=tagged('null')
-- Schema fields must not be validated through a rounded double. Decimal/exponent
-- spellings are accepted only when their exact value fits a Lua integer.
function M.integer_field(container,key)
  local value=container[key]
  if type(value)=='number' then return math.tointeger(value) end
  if M.kind(value)~='number' then return nil end
  local token=value.token
  local mantissa,exp=token:match('^(.-)[eE]([+-]?%d+)$')
  mantissa=mantissa or token
  local negative=mantissa:sub(1,1)=='-'
  local fraction=mantissa:match('%.(%d+)$') or ''
  local digits=mantissa:gsub('[-.]',''):gsub('^0+','')
  if digits=='' then return 0 end
  -- Larger exponents cannot describe an in-range nonzero integer for these inputs.
  if exp and #exp:gsub('^[+-]',''):gsub('^0+','')>6 then return nil end
  local shift=(exp and tonumber(exp) or 0)-#fraction
  if shift<0 then
    local tail=#digits+shift
    if tail<1 or digits:sub(tail+1):find('[^0]') then return nil end
    digits=digits:sub(1,tail)
  else
    if #digits+shift>19 then return nil end
    digits=digits..string.rep('0',shift)
  end
  if #digits>19 then return nil end
  local integer=tonumber((negative and '-' or '')..digits)
  return math.type(integer)=='integer' and integer or nil
end
local escapes={['"']='\\"',['\\']='\\\\',['\b']='\\b',['\f']='\\f',['\n']='\\n',['\r']='\\r',['\t']='\\t'}
local function quote(s)
  return '"'..s:gsub('[%z\1-\31\\"]',function(c) return escapes[c] or ('\\u%04x'):format(c:byte()) end)..'"'
end
function M.encode(value)
  local active={}
  local function encode(v,depth)
    assert(depth<128,'JSON nesting too deep')
    local t,k=type(v),M.kind(v)
    if k=='null' then return 'null' end
    if k=='number' then return v.token end
    if t=='string' then return quote(v) end
    if t=='boolean' then return tostring(v) end
    if t=='number' then
      assert(v==v and math.abs(v)~=math.huge,'Non-finite JSON number')
      return math.type(v)=='integer' and tostring(v) or ('%.17g'):format(v)
    end
    assert(t=='table' and (k=='array' or k=='object'),'JSON container must be tagged')
    assert(not active[v],'JSON cycle');active[v]=true
    local parts={}
    if k=='array' then
      for i=1,#v do parts[i]=encode(v[i],depth+1) end
    else
      for key,item in pairs(v) do
        assert(type(key)=='string','JSON object key must be text')
        parts[#parts+1]=quote(key)..':'..encode(item,depth+1)
      end
      table.sort(parts)
    end
    active[v]=nil
    return (k=='array' and '[' or '{')..table.concat(parts,',')..(k=='array' and ']' or '}')
  end
  return encode(value,0)
end
function M.decode(text)
  if type(text)~='string' then return nil,'JSON must be text' end
  local i,n=1,#text
  local function fail() error('Invalid JSON at byte '..i,0) end
  local function ws() local _,last=text:find('^[ \t\r\n]*',i);i=(last or i-1)+1 end
  local function hex()
    local s=text:sub(i,i+3)
    if #s~=4 or s:find('[^%x]') then fail() end
    i=i+4;return tonumber(s,16)
  end
  local function str()
    if text:sub(i,i)~='"' then fail() end
    i=i+1;local parts={};local start=i
    while i<=n do
      local c=text:sub(i,i)
      if c=='"' then
        parts[#parts+1]=text:sub(start,i-1);i=i+1
        local value=table.concat(parts);if not utf8.len(value) then fail() end
        return value
      end
      if c:byte()<32 then fail() end
      if c=='\\' then
        parts[#parts+1]=text:sub(start,i-1);i=i+1;c=text:sub(i,i);i=i+1
        local simple={['"']='"',['\\']='\\',['/']='/',b='\b',f='\f',n='\n',r='\r',t='\t'}
        if c=='u' then
          local cp=hex()
          if cp>=0xD800 and cp<=0xDBFF then
            if text:sub(i,i+1)~='\\u' then fail() end
            i=i+2;local low=hex()
            if low<0xDC00 or low>0xDFFF then fail() end
            cp=0x10000+(cp-0xD800)*1024+low-0xDC00
          elseif cp>=0xDC00 and cp<=0xDFFF then fail() end
          parts[#parts+1]=utf8.char(cp)
        elseif simple[c] then parts[#parts+1]=simple[c]
        else fail() end
        start=i
      else i=i+1 end
    end
    fail()
  end
  local parse
  parse=function(depth)
    if depth>=128 then fail() end
    ws();local c=text:sub(i,i)
    if c=='"' then return str() end
    if c=='{' or c=='[' then
      local array=c=='[';local out=array and M.array() or M.object();local close=array and ']' or '}'
      i=i+1;ws()
      if text:sub(i,i)==close then i=i+1;return out end
      while true do
        local key
        if not array then
          ws();key=str();ws()
          if out[key]~=nil or text:sub(i,i)~=':' then fail() end
          i=i+1
        end
        local value=parse(depth+1)
        if array then out[#out+1]=value else out[key]=value end
        ws();c=text:sub(i,i);i=i+1
        if c==close then return out end
        if c~=',' then fail() end
      end
    end
    for literal,value in pairs({['true']=true,['false']=false,['null']=M.null}) do
      if text:sub(i,i+#literal-1)==literal then i=i+#literal;return value end
    end
    local start=i
    if c=='-' then i=i+1 end
    c=text:sub(i,i)
    if c=='0' then i=i+1
    elseif c:match('[1-9]') then
      repeat i=i+1 until not text:sub(i,i):match('%d')
    else fail() end
    if text:sub(i,i)=='.' then
      i=i+1;if not text:sub(i,i):match('%d') then fail() end
      repeat i=i+1 until not text:sub(i,i):match('%d')
    end
    c=text:sub(i,i)
    if c=='e' or c=='E' then
      i=i+1;c=text:sub(i,i)
      if c=='+' or c=='-' then i=i+1 end
      if not text:sub(i,i):match('%d') then fail() end
      repeat i=i+1 until not text:sub(i,i):match('%d')
    end
    local token=text:sub(start,i-1);local number=tonumber(token)
    if math.type(number)=='integer' and not token:find('[.eE]') then return number end
    return tagged('number',{token=token})
  end
  local ok,value=pcall(function()
    local v=parse(0);ws();if i<=n then fail() end
    return v
  end)
  if ok then return value end
  return nil,value
end
return M
