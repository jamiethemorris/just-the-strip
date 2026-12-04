local M = {}
M.__index = M

local function clamp(v, a, b) return math.max(a, math.min(b, v)) end

-- Native REAPER Main section action IDs used for item/take dialogs and operations.
M.CMD = {
  NORMALIZE        = 40108, -- Item properties: Normalize items (peak)
  NORMALIZE_DIALOG = 42460, -- Item properties: Normalize items (peak/RMS/LUFS)...
  TAKE_ENVELOPES   = 41974, -- Take: Show take envelopes dialog
  SOURCE_PROPS     = 40011, -- Item properties: Show media item source properties
  TOGGLE_REVERSE   = 41051, -- Item properties: Toggle take reverse
}

M.TIMEBASES = {
  { id = 'default',     label = 'Track/project default',    mode = -1, auto = 0 },
  { id = 'time',        label = 'Time',                     mode = 0,  auto = 0 },
  { id = 'beats_all',   label = 'Beats (pos, len, rate)',   mode = 1,  auto = 0 },
  { id = 'beats_pos',   label = 'Beats (position only)',    mode = 2,  auto = 0 },
  { id = 'beats_auto',  label = 'Beats (auto-stretch)',     mode = 1,  auto = 1 },
}

M.MIX_MODES = {
  { id = -1, label = 'Project default' },
  { id = 0,  label = 'Enclosed replaces' },
  { id = 1,  label = 'Always mix' },
  { id = 2,  label = 'Later replaces earlier' },
}

M.CHAN_MODES = {
  { id = 0, label = 'Normal' },
  { id = 1, label = 'Reverse stereo' },
  { id = 2, label = 'Mono (downmix)' },
  { id = 3, label = 'Mono (Left)' },
  { id = 4, label = 'Mono (Right)' },
}

M.STRETCH_MODES = {
  { id = 0, label = 'Project default' },
  { id = 1, label = 'Balanced' },
  { id = 3, label = 'Tonal-optimized' },
  { id = 4, label = 'Transient-optimized' },
  { id = 5, label = 'No pre-echo reduction' },
  { id = 2, label = 'Tonal (legacy)' },
}

M.FADE_SHAPES = {
  { id = 0, label = 'Linear',              dir = 0.0,   dir2 = 0.0 },
  { id = 1, label = 'Fast start',          dir = -0.5,  dir2 = 0.0 },
  { id = 2, label = 'Fast end',            dir = 0.5,   dir2 = 0.0 },
  { id = 3, label = 'Sharp start',         dir = -0.85, dir2 = 0.0 },
  { id = 4, label = 'Sharp end',           dir = 0.85,  dir2 = 0.0 },
  { id = 5, label = 'Slow start / end',    dir = 0.0,   dir2 = 0.5 },
  { id = 6, label = 'Steep S-curve',       dir = 0.0,   dir2 = 0.85 },
}

M.TIME_FORMATS = {
  { id = 'time',    mode = 0, label = 'Time' },
  { id = 'beats',   mode = 2, label = 'Beats' },
  { id = 'seconds', mode = 3, label = 'Seconds' },
  { id = 'samples', mode = 4, label = 'Samples' },
  { id = 'hmsf',    mode = 5, label = 'H:M:S:F' },
}

function M.new(host)
  return setmetatable({ r = host, chunk_cache = {} }, M)
end

-- Check whether an item pointer is still valid in the given project.
function M:valid_item(project, item)
  if item == nil or not self.r.ValidatePtr2 then return false end
  local ok, v = pcall(self.r.ValidatePtr2, project, item, 'MediaItem*')
  return ok and v == true
end

function M:valid_take(project, take)
  if take == nil or not self.r.ValidatePtr2 then return false end
  local ok, v = pcall(self.r.ValidatePtr2, project, take, 'MediaItem_Take*')
  return ok and v == true
end

function M:valid_snap(snap)
  if not snap or not snap.items or #snap.items == 0 then return false end
  local p = self.r.EnumProjects(-1, '')
  if p ~= snap.project then return false end
  for _, entry in ipairs(snap.items) do
    if not self:valid_item(p, entry.item) then return false end
  end
  return true
end

-- Check whether REAPER supports 7.81+ 2-parameter fade curvature keys.
function M:has_fade_v2()
  if self._fade_v2 ~= nil then return self._fade_v2 end
  local r = self.r
  local ver = r.GetAppVersion and tostring(r.GetAppVersion()) or ''
  local maj, min = ver:match('^(%d+)%.(%d+)')
  if maj and min then
    maj, min = tonumber(maj), tonumber(min)
    self._fade_v2 = (maj > 7) or (maj == 7 and min >= 81)
  else
    self._fade_v2 = false
  end
  return self._fade_v2
end

-- Read item chunk with lightweight caching keyed by project state change count + item pointer.
function M:item_chunk(project, item)
  local r = self.r
  if not r.GetItemStateChunk then return '' end
  local cc = r.GetProjectStateChangeCount and r.GetProjectStateChangeCount(project) or -1
  if self.chunk_cc ~= cc or self.chunk_proj ~= project then
    self.chunk_cc, self.chunk_proj, self.chunk_cache = cc, project, {}
  end
  local cached = self.chunk_cache[item]
  if cached ~= nil then return cached end
  local ok, chunk = r.GetItemStateChunk(item, '', false)
  chunk = ok and tostring(chunk) or ''
  self.chunk_cache[item] = chunk
  return chunk
end

function M:invalidate_chunks()
  self.chunk_cc = nil
  self.chunk_cache = {}
end

local function parse_no_autofades(chunk)
  local flag = tonumber(chunk:match('\nFADEFLAG (%-?%d+)')) or 0
  return (flag & 1) ~= 0
end

local function set_chunk_no_autofades(chunk, on)
  local cur = tonumber(chunk:match('\nFADEFLAG (%-?%d+)')) or 0
  local next_flag = on and (cur | 1) or (cur & (~1))
  if chunk:find('\nFADEFLAG %-?%d+') then
    if next_flag == 0 then
      return (chunk:gsub('\nFADEFLAG %-?%d+', '', 1))
    end
    return (chunk:gsub('\nFADEFLAG %-?%d+', '\nFADEFLAG ' .. tostring(next_flag), 1))
  elseif next_flag ~= 0 then
    local out, n = chunk:gsub('(\nLOCK [^\n]*)', '%1\nFADEFLAG ' .. tostring(next_flag), 1)
    if n == 0 then
      out = chunk:gsub('(\nLENGTH [^\n]*)', '%1\nFADEFLAG ' .. tostring(next_flag), 1)
    end
    return out
  end
  return chunk
end

-- Extract the base file path, type, channels and length for a take's PCM source (unwrapping SECTION).
function M:read_source(take)
  local r = self.r
  if not take or not r.GetMediaItemTake_Source then return nil end
  local src = r.GetMediaItemTake_Source(take)
  if not src then return nil end

  local is_section, sec_start, sec_len, sec_fade, is_reversed = false, 0, 0, 0, false
  if r.PCM_Source_GetSectionInfo then
    local ok, sec, offs, len, rev = r.PCM_Source_GetSectionInfo(src)
    if ok then
      is_section = sec == true
      sec_start = offs or 0
      sec_len = len or 0
      is_reversed = rev == true
    end
  end

  local raw_type = r.GetMediaSourceType and r.GetMediaSourceType(src, '') or ''
  local base = src
  if r.GetMediaSourceParent then
    local guard = 0
    while guard < 8 do
      local parent = r.GetMediaSourceParent(base)
      if not parent or parent == base then break end
      base = parent
      guard = guard + 1
    end
  end

  local base_type = r.GetMediaSourceType and r.GetMediaSourceType(base, '') or raw_type
  local channels = r.GetMediaSourceNumChannels and r.GetMediaSourceNumChannels(base) or 0
  local length, is_qn = 0, false
  if r.GetMediaSourceLength then
    length, is_qn = r.GetMediaSourceLength(base)
  end
  local path = r.GetMediaSourceFileName and r.GetMediaSourceFileName(base, '') or ''
  local filename = path:match('([^/\\]+)$') or path

  return {
    src = src,
    base = base,
    raw_type = raw_type,
    type = base_type ~= '' and base_type or raw_type,
    channels = channels or 0,
    length = length or 0,
    is_qn = is_qn == true,
    path = path,
    filename = filename,
    is_section = is_section,
    sec_start = sec_start,
    sec_len = sec_len,
    sec_fade = sec_fade,
    is_reversed = is_reversed,
  }
end

-- Read section fade (seconds) from the item chunk for the active take when Section is enabled.
local function read_chunk_section_fade(chunk)
  local fade = chunk:match('\nOVERLAP ([%d%.%-]+)')
  return tonumber(fade) or 0
end

-- Aggregate a field across all selected items, tracking whether values are mixed.
local function agg_num(list, getter, tol)
  tol = tol or 1e-6
  local first, mixed
  for i, entry in ipairs(list) do
    local v = getter(entry)
    if v ~= nil then
      if first == nil then first = v
      elseif math.abs(v - first) > tol then mixed = true end
    end
  end
  return first, mixed == true
end

local function agg_bool(list, getter)
  local first, mixed
  for _, entry in ipairs(list) do
    local v = getter(entry)
    if v ~= nil then
      v = v == true
      if first == nil then first = v
      elseif v ~= first then mixed = true end
    end
  end
  return first == true, mixed == true
end

local function agg_str(list, getter)
  local first, mixed
  for _, entry in ipairs(list) do
    local v = getter(entry)
    if v ~= nil then
      v = tostring(v)
      if first == nil then first = v
      elseif v ~= first then mixed = true end
    end
  end
  return first or '', mixed == true
end

-- Build a read-only snapshot of the currently selected media item(s).
function M:snapshot()
  local r = self.r
  if not r.CountSelectedMediaItems or not r.GetSelectedMediaItem then return nil end
  local p = r.EnumProjects(-1, '')
  local count = r.CountSelectedMediaItems(p) or 0
  if count <= 0 then return nil end

  local entries = {}
  for i = 0, count - 1 do
    local item = r.GetSelectedMediaItem(p, i)
    if self:valid_item(p, item) then
      local take = r.GetActiveTake and r.GetActiveTake(item) or nil
      if take and not self:valid_take(p, take) then take = nil end
      entries[#entries + 1] = { item = item, take = take }
    end
  end
  if #entries == 0 then return nil end

  local primary = entries[1]
  local get_i = r.GetMediaItemInfo_Value
  local get_t = r.GetMediaItemTakeInfo_Value
  local fade_v2 = self:has_fade_v2()

  local s = {
    project = p,
    count = #entries,
    items = entries,
    primary = primary.item,
    take = primary.take,
    fade_v2 = fade_v2,
    mixed = {},
  }

  local function read_item_num(key, tol)
    local v, m = agg_num(entries, function(e) return get_i(e.item, key) end, tol)
    s[key] = v or 0
    if m then s.mixed[key] = true end
  end

  local function read_item_bool(key)
    local v, m = agg_bool(entries, function(e) return (get_i(e.item, key) or 0) ~= 0 end)
    s[key] = v
    if m then s.mixed[key] = true end
  end

  read_item_num('D_POSITION', 1e-5)
  read_item_num('D_LENGTH', 1e-5)
  read_item_num('D_SNAPOFFSET', 1e-5)
  read_item_num('D_FADEINLEN', 1e-5)
  read_item_num('D_FADEOUTLEN', 1e-5)
  read_item_num('C_FADEINSHAPE', 0.5)
  read_item_num('C_FADEOUTSHAPE', 0.5)
  read_item_num('I_FADELPF', 0.5)
  s.fadein_lpf = (math.floor(s.I_FADELPF or 0) & 1) ~= 0
  s.fadeout_lpf = (math.floor(s.I_FADELPF or 0) & 2) ~= 0
  read_item_num('D_FADEINDIR', 1e-4)
  read_item_num('D_FADEOUTDIR', 1e-4)
  if fade_v2 then
    read_item_num('D_FADEINDIR_NEW', 1e-4)
    read_item_num('D_FADEOUTDIR_NEW', 1e-4)
    read_item_num('D_FADEINDIR2_NEW', 1e-4)
    read_item_num('D_FADEOUTDIR2_NEW', 1e-4)
  else
    s.D_FADEINDIR_NEW = s.D_FADEINDIR
    s.D_FADEOUTDIR_NEW = s.D_FADEOUTDIR
    s.D_FADEINDIR2_NEW = 0
    s.D_FADEOUTDIR2_NEW = 0
  end
  read_item_num('C_BEATATTACHMODE', 0.5)
  read_item_num('C_AUTOSTRETCH', 0.5)
  read_item_num('I_MIXFLAG', 0.5)
  read_item_bool('B_LOOPSRC')
  read_item_bool('B_MUTE')
  read_item_bool('B_ALLTAKESPLAY')
  do
    local v, m = agg_bool(entries, function(e)
      return (math.floor(get_i(e.item, 'C_LOCK') or 0) & 1) ~= 0
    end)
    s.C_LOCK = v
    if m then s.mixed.C_LOCK = true end
  end
  do
    local v, m = agg_bool(entries, function(e)
      return parse_no_autofades(self:item_chunk(p, e.item))
    end)
    s.no_autofades = v
    if m then s.mixed.no_autofades = true end
  end

  -- Active take list on primary item.
  s.takes = {}
  s.cur_take = math.floor(get_i(primary.item, 'I_CURTAKE') or 0)
  if r.CountTakes and r.GetTake then
    local n = r.CountTakes(primary.item) or 0
    for ti = 0, n - 1 do
      local tk = r.GetTake(primary.item, ti)
      local nm = (tk and r.GetTakeName) and r.GetTakeName(tk) or ''
      s.takes[#s.takes + 1] = { index = ti, take = tk, name = nm }
    end
  end

  -- Take properties (aggregated across selected items that have an active take).
  local take_entries = {}
  for _, e in ipairs(entries) do
    if e.take then take_entries[#take_entries + 1] = e end
  end
  s.has_take = #take_entries > 0

  if s.has_take and get_t then
    local function read_take_num(key, tol)
      local v, m = agg_num(take_entries, function(e) return get_t(e.take, key) end, tol)
      s['T_' .. key] = v or 0
      if m then s.mixed['T_' .. key] = true end
    end

    read_take_num('D_STARTOFFS', 1e-5)
    read_take_num('D_PITCH', 1e-4)
    read_take_num('D_PLAYRATE', 1e-6)
    read_take_num('D_PAN', 1e-4)
    read_take_num('I_CHANMODE', 0.5)
    read_take_num('I_PITCHMODE', 0.5)
    read_take_num('F_STRETCHFADESIZE', 1e-6)
    read_take_num('I_STRETCHFLAGS', 0.5)

    do
      local v, m = agg_bool(take_entries, function(e) return (get_t(e.take, 'B_PPITCH') or 0) ~= 0 end)
      s.T_B_PPITCH = v
      if m then s.mixed.T_B_PPITCH = true end
    end
    do
      local v, m = agg_num(take_entries, function(e) return math.abs(get_t(e.take, 'D_VOL') or 1) end, 1e-5)
      s.T_VOL_ABS = v or 1
      if m then s.mixed.T_VOL_ABS = true end
    end
    do
      local v, m = agg_bool(take_entries, function(e) return (get_t(e.take, 'D_VOL') or 1) < 0 end)
      s.T_PHASE_INV = v
      if m then s.mixed.T_PHASE_INV = true end
    end
    do
      local v, m = agg_str(take_entries, function(e)
        if r.GetSetMediaItemTakeInfo_String then
          local _, nm = r.GetSetMediaItemTakeInfo_String(e.take, 'P_NAME', '', false)
          return nm or ''
        end
        return r.GetTakeName and r.GetTakeName(e.take) or ''
      end)
      s.take_name = v
      if m then s.mixed.take_name = true end
    end

    s.is_midi = r.TakeIsMIDI and r.TakeIsMIDI(primary.take) == true or false

    -- Pitch/stretch mode decoded.
    local pm = math.floor(s.T_I_PITCHMODE or -1)
    if pm < 0 then
      s.pitch_algo = -1
      s.pitch_sub = 0
    else
      s.pitch_algo = (pm >> 16) & 0xFFFF
      s.pitch_sub = pm & 0xFFFF
    end
    s.stretch_mode = math.floor(s.T_I_STRETCHFLAGS or 0) & 7

    -- Take media source info (primary take + reverse/section aggregated).
    local src = self:read_source(primary.take)
    if src then
      if src.is_section then
        src.sec_fade = read_chunk_section_fade(self:item_chunk(p, primary.item))
      end
      s.source = src
      local rev_v, rev_m = agg_bool(take_entries, function(e)
        local si = self:read_source(e.take)
        return si and si.is_reversed or false
      end)
      s.src_reversed = rev_v
      if rev_m then s.mixed.src_reversed = true end
      local sec_v, sec_m = agg_bool(take_entries, function(e)
        local si = self:read_source(e.take)
        return si and si.is_section or false
      end)
      s.src_section = sec_v
      if sec_m then s.mixed.src_section = true end
    end
  end

  return s
end

-- Enumerate REAPER's installed pitch-shift/time-stretch algorithms.
function M:pitch_modes()
  local r = self.r
  local out = { { id = -1, label = 'Project default' } }
  if not r.EnumPitchShiftModes then return out end
  for i = 0, 63 do
    local ok, name = r.EnumPitchShiftModes(i)
    if not ok then break end
    if type(name) == 'string' and name ~= '' then
      out[#out + 1] = { id = i, label = name }
    end
  end
  return out
end

function M:pitch_submodes(algo_id)
  local r = self.r
  local out = {}
  if algo_id < 0 or not r.EnumPitchShiftSubModes then return out end
  for i = 0, 127 do
    local name = r.EnumPitchShiftSubModes(algo_id, i)
    if not name or name == '' then break end
    out[#out + 1] = { id = i, label = name }
  end
  return out
end

function M:pitch_mode_label(algo_id)
  if algo_id == nil or algo_id < 0 then return 'Project default' end
  if self.r.EnumPitchShiftModes then
    local ok, name = self.r.EnumPitchShiftModes(algo_id)
    if ok and name and name ~= '' then return name end
  end
  return 'Mode ' .. tostring(algo_id)
end

function M:pitch_submode_label(algo_id, sub_id)
  if algo_id == nil or algo_id < 0 then return '—' end
  if self.r.EnumPitchShiftSubModes then
    local name = self.r.EnumPitchShiftSubModes(algo_id, sub_id or 0)
    if name and name ~= '' then return name end
  end
  return 'Default'
end

-- Formatting / parsing helpers for time values.
function M:format_time(sec, fmt_id, is_pos)
  sec = tonumber(sec) or 0
  local r = self.r
  local mode = 0
  for _, f in ipairs(M.TIME_FORMATS) do
    if f.id == fmt_id then mode = f.mode; break end
  end
  if is_pos and r.format_timestr_pos then
    local str = r.format_timestr_pos(sec, '', mode)
    if type(str) == 'string' and str ~= '' then return str end
  elseif (not is_pos) and r.format_timestr_len then
    local str = r.format_timestr_len(sec, '', 0, mode)
    if type(str) == 'string' and str ~= '' then return str end
  end
  if fmt_id == 'seconds' then
    return ('%.3f'):format(sec)
  end
  local neg = sec < 0
  local a = math.abs(sec)
  local mins = math.floor(a / 60)
  local rem = a - mins * 60
  return (neg and '-' or '') .. ('%d:%06.3f'):format(mins, rem)
end

function M:parse_time(str, fmt_id, is_pos)
  if type(str) ~= 'string' then return nil end
  str = str:match('^%s*(.-)%s*$')
  if str == '' then return nil end
  -- Direct m:ss.mmm or numeric seconds fallback
  local neg = str:sub(1, 1) == '-'
  local body = neg and str:sub(2) or str
  local mins, secs = body:match('^(%d+):(%d+%.?%d*)$')
  if mins and secs then
    local v = tonumber(mins) * 60 + tonumber(secs)
    return neg and -v or v
  end
  local plain = tonumber(str)
  if plain and (fmt_id == 'time' or fmt_id == 'seconds' or not self.r.parse_timestr_pos) then
    return plain
  end
  local r = self.r
  local mode = 0
  for _, f in ipairs(M.TIME_FORMATS) do
    if f.id == fmt_id then mode = f.mode; break end
  end
  if is_pos and r.parse_timestr_pos then
    return r.parse_timestr_pos(str, mode)
  elseif (not is_pos) and r.parse_timestr_len then
    return r.parse_timestr_len(str, 0, mode)
  end
  return plain
end

-- Undo wrapper ensuring balanced Undo_BeginBlock2/Undo_EndBlock2 and arrange refresh.
function M:edit(snap, label, fn)
  if not self:valid_snap(snap) then return false end
  local r = self.r
  if r.Undo_BeginBlock2 then r.Undo_BeginBlock2(snap.project) end
  local ok, changed = pcall(fn, snap.project, snap.items)
  if r.Undo_EndBlock2 then r.Undo_EndBlock2(snap.project, label, -1) end
  if not ok then error(changed, 0) end
  if changed then
    self:invalidate_chunks()
    if r.UpdateArrange then r.UpdateArrange() end
  end
  return changed == true
end

function M:set_item_value(snap, key, value, label)
  return self:edit(snap, label or ('Just the Strip: ' .. key), function(_, items)
    local r = self.r
    for _, e in ipairs(items) do
      r.SetMediaItemInfo_Value(e.item, key, value)
      if r.UpdateItemInProject then r.UpdateItemInProject(e.item) end
    end
    return true
  end)
end

function M:toggle_item_flag(snap, key, label)
  local next_val = snap[key] and 0 or 1
  if key == 'C_LOCK' then
    return self:edit(snap, label or 'Just the Strip: Lock item', function(_, items)
      local r = self.r
      for _, e in ipairs(items) do
        local cur = math.floor(r.GetMediaItemInfo_Value(e.item, 'C_LOCK') or 0)
        local nv = next_val == 1 and (cur | 1) or (cur & (~1))
        r.SetMediaItemInfo_Value(e.item, 'C_LOCK', nv)
        if r.UpdateItemInProject then r.UpdateItemInProject(e.item) end
      end
      return true
    end)
  end
  return self:set_item_value(snap, key, next_val, label)
end

function M:set_item_timebase(snap, mode, auto)
  return self:edit(snap, 'Just the Strip: Item timebase', function(_, items)
    local r = self.r
    for _, e in ipairs(items) do
      r.SetMediaItemInfo_Value(e.item, 'C_BEATATTACHMODE', mode)
      r.SetMediaItemInfo_Value(e.item, 'C_AUTOSTRETCH', auto or 0)
      if r.UpdateItemInProject then r.UpdateItemInProject(e.item) end
    end
    return true
  end)
end

function M:set_fade_shape(snap, which, shape_id)
  local shape = M.FADE_SHAPES[shape_id + 1] or M.FADE_SHAPES[1]
  local sk = which == 'in' and 'C_FADEINSHAPE' or 'C_FADEOUTSHAPE'
  local dk = which == 'in' and 'D_FADEINDIR' or 'D_FADEOUTDIR'
  local dn1 = which == 'in' and 'D_FADEINDIR_NEW' or 'D_FADEOUTDIR_NEW'
  local dn2 = which == 'in' and 'D_FADEINDIR2_NEW' or 'D_FADEOUTDIR2_NEW'
  return self:edit(snap, 'Just the Strip: Fade ' .. which .. ' shape', function(_, items)
    local r = self.r
    local v2 = self:has_fade_v2()
    for _, e in ipairs(items) do
      r.SetMediaItemInfo_Value(e.item, sk, shape.id)
      r.SetMediaItemInfo_Value(e.item, dk, 0)
      if v2 then
        r.SetMediaItemInfo_Value(e.item, dn1, shape.dir)
        r.SetMediaItemInfo_Value(e.item, dn2, shape.dir2)
      end
      if r.UpdateItemInProject then r.UpdateItemInProject(e.item) end
    end
    return true
  end)
end

function M:set_fade_curve(snap, which, c1, c2)
  local dk = which == 'in' and 'D_FADEINDIR' or 'D_FADEOUTDIR'
  local dn1 = which == 'in' and 'D_FADEINDIR_NEW' or 'D_FADEOUTDIR_NEW'
  local dn2 = which == 'in' and 'D_FADEINDIR2_NEW' or 'D_FADEOUTDIR2_NEW'
  return self:edit(snap, 'Just the Strip: Fade ' .. which .. ' curve', function(_, items)
    local r = self.r
    local v2 = self:has_fade_v2()
    for _, e in ipairs(items) do
      if c1 ~= nil then
        local v = clamp(c1, -1, 1)
        if v2 then r.SetMediaItemInfo_Value(e.item, dn1, v)
        else r.SetMediaItemInfo_Value(e.item, dk, v) end
      end
      if c2 ~= nil and v2 then
        r.SetMediaItemInfo_Value(e.item, dn2, clamp(c2, -1, 1))
      end
      if r.UpdateItemInProject then r.UpdateItemInProject(e.item) end
    end
    return true
  end)
end

function M:toggle_fade_lpf(snap, which)
  local bit = which == 'in' and 1 or 2
  local on = not (which == 'in' and snap.fadein_lpf or snap.fadeout_lpf)
  return self:edit(snap, 'Just the Strip: Low pass fade ' .. which, function(_, items)
    local r = self.r
    for _, e in ipairs(items) do
      local cur = math.floor(r.GetMediaItemInfo_Value(e.item, 'I_FADELPF') or 0)
      local nv = on and (cur | bit) or (cur & (~bit))
      r.SetMediaItemInfo_Value(e.item, 'I_FADELPF', nv)
      if r.UpdateItemInProject then r.UpdateItemInProject(e.item) end
    end
    return true
  end)
end

function M:toggle_no_autofades(snap)
  local r = self.r
  if not r.GetItemStateChunk or not r.SetItemStateChunk then return false end
  local target = not snap.no_autofades
  return self:edit(snap, 'Just the Strip: No autofades', function(p, items)
    for _, e in ipairs(items) do
      local ok, chunk = r.GetItemStateChunk(e.item, '', false)
      if ok and chunk then
        r.SetItemStateChunk(e.item, set_chunk_no_autofades(chunk, target), false)
        if r.UpdateItemInProject then r.UpdateItemInProject(e.item) end
      end
    end
    return true
  end)
end

function M:set_active_take(snap, index)
  return self:edit(snap, 'Just the Strip: Active take', function(_, items)
    local r = self.r
    for _, e in ipairs(items) do
      local n = r.CountTakes and r.CountTakes(e.item) or 0
      if index >= 0 and index < n then
        r.SetMediaItemInfo_Value(e.item, 'I_CURTAKE', index)
        if r.UpdateItemInProject then r.UpdateItemInProject(e.item) end
      end
    end
    return true
  end)
end

function M:set_take_value(snap, key, value, label)
  return self:edit(snap, label or ('Just the Strip: Take ' .. key), function(_, items)
    local r = self.r
    local touched = false
    for _, e in ipairs(items) do
      if e.take then
        r.SetMediaItemTakeInfo_Value(e.take, key, value)
        if r.UpdateItemInProject then r.UpdateItemInProject(e.item) end
        touched = true
      end
    end
    return touched
  end)
end

function M:set_take_vol(snap, abs_gain)
  abs_gain = clamp(abs_gain, 0, 15.848931924611135) -- up to +24 dB
  return self:edit(snap, 'Just the Strip: Take volume', function(_, items)
    local r = self.r
    local touched = false
    for _, e in ipairs(items) do
      if e.take then
        local cur = r.GetMediaItemTakeInfo_Value(e.take, 'D_VOL') or 1
        local sign = cur < 0 and -1 or 1
        r.SetMediaItemTakeInfo_Value(e.take, 'D_VOL', sign * abs_gain)
        if r.UpdateItemInProject then r.UpdateItemInProject(e.item) end
        touched = true
      end
    end
    return touched
  end)
end

function M:toggle_take_phase(snap)
  local target_inv = not snap.T_PHASE_INV
  return self:edit(snap, 'Just the Strip: Invert take phase', function(_, items)
    local r = self.r
    local touched = false
    for _, e in ipairs(items) do
      if e.take then
        local cur = r.GetMediaItemTakeInfo_Value(e.take, 'D_VOL') or 1
        local mag = math.abs(cur)
        if mag == 0 then mag = 1e-12 end
        r.SetMediaItemTakeInfo_Value(e.take, 'D_VOL', target_inv and -mag or mag)
        if r.UpdateItemInProject then r.UpdateItemInProject(e.item) end
        touched = true
      end
    end
    return touched
  end)
end

function M:set_take_name(snap, name)
  if not self.r.GetSetMediaItemTakeInfo_String then return false end
  return self:edit(snap, 'Just the Strip: Rename take', function(_, items)
    local r = self.r
    local touched = false
    for _, e in ipairs(items) do
      if e.take then
        r.GetSetMediaItemTakeInfo_String(e.take, 'P_NAME', name, true)
        if r.UpdateItemInProject then r.UpdateItemInProject(e.item) end
        touched = true
      end
    end
    return touched
  end)
end

function M:set_pitch_mode(snap, algo_id, sub_id)
  local packed = algo_id < 0 and -1 or (((algo_id & 0xFFFF) << 16) | ((sub_id or 0) & 0xFFFF))
  return self:set_take_value(snap, 'I_PITCHMODE', packed, 'Just the Strip: Pitch/stretch mode')
end

function M:set_stretch_mode(snap, mode_bits)
  return self:edit(snap, 'Just the Strip: Stretch marker mode', function(_, items)
    local r = self.r
    local touched = false
    for _, e in ipairs(items) do
      if e.take then
        local cur = math.floor(r.GetMediaItemTakeInfo_Value(e.take, 'I_STRETCHFLAGS') or 0)
        local nv = (cur & (~7)) | (mode_bits & 7)
        r.SetMediaItemTakeInfo_Value(e.take, 'I_STRETCHFLAGS', nv)
        if r.UpdateItemInProject then r.UpdateItemInProject(e.item) end
        touched = true
      end
    end
    return touched
  end)
end

function M:run_action(snap, cmd_id)
  if not self:valid_snap(snap) or not self.r.Main_OnCommandEx then return false end
  self.r.Main_OnCommandEx(cmd_id, 0, snap.project)
  self:invalidate_chunks()
  return true
end

-- Update <SOURCE SECTION> block in an item state chunk for the primary/selected take(s).
-- Pure Lua (no SWS required). Preserves REVERSE and inner <SOURCE ...> verbatim.
local function update_chunk_section(chunk, enabled, start_s, len_s, fade_s)
  local sec_block = chunk:match('<SOURCE SECTION\n(.-)\n>\n')
  if enabled then
    local mode = 1
    if sec_block then
      local existing_mode = tonumber(sec_block:match('MODE (%d+)'))
      if existing_mode then mode = (existing_mode | 1) end
      local inner = sec_block:match('(<SOURCE .*)') or ''
      local rebuilt = ('<SOURCE SECTION\nLENGTH %.14g\nSTARTPOS %.14g\nOVERLAP %.14g\nMODE %d\n%s\n>\n')
        :format(math.max(0.001, len_s or 0), math.max(0, start_s or 0), math.max(0, fade_s or 0), mode, inner)
      return (chunk:gsub('<SOURCE SECTION\n.-\n>\n', function() return rebuilt end, 1))
    else
      local inner = chunk:match('(<SOURCE [^\n]+\n.-\n>)\n')
      if not inner then return nil end
      local rebuilt = ('<SOURCE SECTION\nLENGTH %.14g\nSTARTPOS %.14g\nOVERLAP %.14g\nMODE 1\n%s\n>\n')
        :format(math.max(0.001, len_s or 0), math.max(0, start_s or 0), math.max(0, fade_s or 0), inner)
      return (chunk:gsub('<SOURCE [^\n]+\n.-\n>\n', function() return rebuilt end, 1))
    end
  else
    if not sec_block then return chunk end
    local existing_mode = tonumber(sec_block:match('MODE (%d+)')) or 0
    local rev_only = (existing_mode & 2) ~= 0
    local inner = sec_block:match('(<SOURCE .*)')
    if not inner then return nil end
    if rev_only then
      local rebuilt = ('<SOURCE SECTION\nMODE 2\n%s\n>\n'):format(inner)
      return (chunk:gsub('<SOURCE SECTION\n.-\n>\n', function() return rebuilt end, 1))
    end
    return (chunk:gsub('<SOURCE SECTION\n.-\n>\n', function() return inner .. '\n' end, 1))
  end
end

function M:set_section(snap, enabled, start_s, len_s, fade_s)
  local r = self.r
  if not r.GetItemStateChunk or not r.SetItemStateChunk then return false end
  return self:edit(snap, 'Just the Strip: Source section', function(_, items)
    local touched = false
    for _, e in ipairs(items) do
      local ok, chunk = r.GetItemStateChunk(e.item, '', false)
      if ok and chunk then
        local si = e.take and self:read_source(e.take) or nil
        local s0 = start_s ~= nil and start_s or (si and si.sec_start or 0)
        local l0 = len_s ~= nil and len_s or (si and (si.sec_len > 0 and si.sec_len or si.length) or 1)
        local f0 = fade_s ~= nil and fade_s or (si and si.sec_fade or 0)
        local next_chunk = update_chunk_section(chunk, enabled, s0, l0, f0)
        if next_chunk then
          r.SetItemStateChunk(e.item, next_chunk, false)
          if r.UpdateItemInProject then r.UpdateItemInProject(e.item) end
          touched = true
        end
      end
    end
    return touched
  end)
end

function M:choose_new_file(snap)
  local r = self.r
  if not self:valid_snap(snap) or not r.GetUserFileNameForRead or not r.PCM_Source_CreateFromFile or not r.SetMediaItemTake_Source then
    return false
  end
  local cur = snap.source and snap.source.path or ''
  local ok, path = r.GetUserFileNameForRead(cur, 'Choose new media source file', '')
  if not ok or not path or path == '' then return false end
  return self:edit(snap, 'Just the Strip: Choose new source file', function(_, items)
    local touched = false
    for _, e in ipairs(items) do
      if e.take then
        local src = r.PCM_Source_CreateFromFile(path)
        if src then
          r.SetMediaItemTake_Source(e.take, src)
          if r.UpdateItemInProject then r.UpdateItemInProject(e.item) end
          touched = true
        end
      end
    end
    if touched and r.Main_OnCommandEx then
      r.Main_OnCommandEx(40441, 0, snap.project) -- Peaks: Rebuild peaks for selected items
    end
    return touched
  end)
end

function M:rename_source_file(snap)
  local r = self.r
  if not self:valid_snap(snap) or not snap.source or not snap.source.path or snap.source.path == '' then
    return false, 'No source file to rename'
  end
  if not r.GetUserInputs or not r.PCM_Source_CreateFromFile or not r.SetMediaItemTake_Source then
    return false, 'Rename unavailable'
  end
  local old_path = snap.source.path
  local dir, old_name = old_path:match('^(.*[/\\])([^/\\]+)$')
  if not dir or not old_name then return false, 'Invalid source path' end
  local ok, new_name = r.GetUserInputs('Rename media source file', 1, 'New filename:,extrawidth=260,separator=\n', old_name)
  if not ok or not new_name or new_name == '' or new_name == old_name then return false end
  if new_name:find('[/\\]') then return false, 'Filename cannot contain slashes' end
  local new_path = dir .. new_name
  local check = io.open(new_path, 'rb')
  if check then check:close(); return false, 'A file with that name already exists' end
  -- Bring media offline briefly on macOS/Windows if REAPER holds a handle, rename on disk, then rebind.
  if r.Main_OnCommandEx then r.Main_OnCommandEx(40440, 0, snap.project) end -- Item: Set selected media offline
  local renamed, err = os.rename(old_path, new_path)
  if not renamed then
    if r.Main_OnCommandEx then r.Main_OnCommandEx(40439, 0, snap.project) end -- Item: Set selected media online
    return false, 'Rename failed: ' .. tostring(err)
  end
  local applied = self:edit(snap, 'Just the Strip: Rename source file', function(_, items)
    local touched = false
    for _, e in ipairs(items) do
      if e.take then
        local si = self:read_source(e.take)
        if si and si.path == old_path then
          local src = r.PCM_Source_CreateFromFile(new_path)
          if src then
            r.SetMediaItemTake_Source(e.take, src)
            if r.GetSetMediaItemTakeInfo_String then
              local _, tn = r.GetSetMediaItemTakeInfo_String(e.take, 'P_NAME', '', false)
              if tn == old_name then
                r.GetSetMediaItemTakeInfo_String(e.take, 'P_NAME', new_name, true)
              end
            end
            if r.UpdateItemInProject then r.UpdateItemInProject(e.item) end
            touched = true
          end
        end
      end
    end
    return touched
  end)
  if r.Main_OnCommandEx then r.Main_OnCommandEx(40439, 0, snap.project) end -- Item: Set selected media online
  return applied
end

return M
