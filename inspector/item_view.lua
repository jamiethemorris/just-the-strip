local ItemModel = dofile((debug.getinfo(1, 'S').source:sub(2):match('^(.*[/\\])') or './') .. 'item_model.lua')

local M = {}
M.__index = M

M.MIN_WIDTH = 172 -- default for callers without a theme-specific strip threshold
local HEADER_H = 18
local PAD = 4
local GAP = 3

local function clamp(v, a, b) return math.max(a, math.min(b, v)) end

local function db_from_gain(g)
  if not g or g <= 0 then return -150 end
  return 20 * math.log(g, 10)
end

local function gain_from_db(d)
  if d <= -149.9 then return 0 end
  return 10 ^ (d / 20)
end

local function format_db(g)
  if not g or g <= 0 then return '-inf' end
  local d = db_from_gain(g)
  if math.abs(d) < 0.005 then d = 0 end
  return ('%+.2fdB'):format(d):gsub('^%+0%.00', '0.00')
end

local function format_pan(p)
  p = clamp(p or 0, -1, 1)
  local pct = math.floor(math.abs(p) * 100 + 0.5)
  if pct == 0 then return 'center' end
  return ('%d%%%s'):format(pct, p < 0 and 'L' or 'R')
end

local function parse_pan(str)
  if type(str) ~= 'string' then return nil end
  str = str:match('^%s*(.-)%s*$'):lower()
  if str == 'c' or str == 'center' or str == '0' then return 0 end
  local n, side = str:match('^([%d%.]+)%%?%s*([lr])$')
  if n and side then
    local v = clamp(tonumber(n) / 100, 0, 1)
    return side == 'l' and -v or v
  end
  local plain = tonumber((str:gsub('%%', '')))
  if plain then
    if math.abs(plain) > 1 then plain = plain / 100 end
    return clamp(plain, -1, 1)
  end
  return nil
end

-- Evaluate a normalized fade curve y(t) in [0, 1] for t in [0, 1].
-- For fade-in: rises 0 -> 1. For fade-out: falls 1 -> 0.
local function eval_fade_curve(t, is_out, shape, dir, dir2)
  local u = is_out and (1 - t) or t
  local y
  -- Apply legacy shape baseline when dir/dir2 are both near zero.
  if math.abs(dir or 0) < 1e-4 and math.abs(dir2 or 0) < 1e-4 then
    if shape == 1 then y = math.sqrt(u)
    elseif shape == 2 then y = u * u
    elseif shape == 3 then y = u ^ 0.35
    elseif shape == 4 then y = u ^ 3.0
    elseif shape == 5 then y = 0.5 - 0.5 * math.cos(u * math.pi)
    elseif shape == 6 then
      local s = 0.5 - 0.5 * math.cos(u * math.pi)
      y = 0.5 - 0.5 * math.cos(s * math.pi)
    else y = u end
    return clamp(y, 0, 1)
  end
  -- Smooth curvature + S-curve approximation matching REAPER's visual curve preview.
  local s = clamp(dir2 or 0, -1, 1)
  if math.abs(s) > 1e-4 then
    local k = 1 + math.abs(s) * 2.5
    if s > 0 then
      if u < 0.5 then u = 0.5 * ((2 * u) ^ k)
      else u = 1 - 0.5 * ((2 * (1 - u)) ^ k) end
    else
      if u < 0.5 then u = 0.5 * ((2 * u) ^ (1 / k))
      else u = 1 - 0.5 * ((2 * (1 - u)) ^ (1 / k)) end
    end
  end
  local c = clamp(dir or 0, -1, 1)
  local exp = 2 ^ (c * 2.2)
  y = clamp(u, 0, 1) ^ exp
  return clamp(y, 0, 1)
end

local function luma(c) return 0.212 * c[1] + 0.701 * c[2] + 0.087 * c[3] end
local function mix(a, b, t)
  return {
    math.floor(a[1] + (b[1] - a[1]) * t + 0.5),
    math.floor(a[2] + (b[2] - a[2]) * t + 0.5),
    math.floor(a[3] + (b[3] - a[3]) * t + 0.5),
  }
end
local function shift(c, d)
  return { clamp(c[1] + d, 0, 255), clamp(c[2] + d, 0, 255), clamp(c[3] + d, 0, 255) }
end

-- Rack-matched palette. Keep the approved Reapertips v1.90/v1.95 treatment separate.
local function palette(theme, bm)
  local colors = theme and theme.colors or {}
  local is_rt = theme and (theme.layout == 'reapertips2' or (theme.layout == 'reapertips' and not theme.stock6)) or false
  local fx_txt = colors.mcp_fx_normal or { 216, 216, 216 }
  local mixer_bg = colors.col_mixerbg
  local light = (mixer_bg and luma(mixer_bg) > 145) or (luma(fx_txt) < 105)
  local accent = colors.col_vumid or colors.mcp_send_midihw or (light and { 46, 122, 214 } or { 70, 185, 254 })
  local has_cell_art = is_rt and bm and bm:get('mcp_fxlist_norm', true) ~= nil
  local has_dd_art = is_rt and bm and bm:get('custom_mcp_dropdown_bg', true) ~= nil
  local has_dd_arrow = is_rt and bm and bm:get('custom_mcp_dropdown_arrow', true) ~= nil

  if is_rt then
    local bg
    if light then
      bg = mixer_bg or { 206, 208, 212 }
    else
      -- Match the Reapertips rack backdrop directly below (view.lua uses 61,61,61 for v1.90/v1.95 racks).
      bg = (theme.layout == 'reapertips2' and (theme.version or 2) <= 1) and { 51, 51, 51 } or { 61, 61, 61 }
      if mixer_bg and math.abs(luma(mixer_bg) - 61) > 18 then
        bg = mix(mixer_bg, { 61, 61, 61 }, 0.35)
      end
    end
    local text = fx_txt
    local label = mix(text, bg, light and 0.34 or 0.36)
    local dim = mix(text, bg, light and 0.56 or 0.58)
    local field = light and shift(bg, 22) or shift(bg, -24)
    local field_hover = light and shift(bg, 30) or shift(bg, -16)
    local field_disabled = light and shift(bg, 6) or shift(bg, -12)
    local header = light and shift(bg, -12) or shift(bg, -14)
    local header_hover = light and shift(bg, -20) or shift(bg, -6)
    local btn = light and shift(bg, -8) or shift(bg, -10)
    local btn_hover = light and shift(bg, -18) or shift(bg, 2)
    local border = light and shift(bg, -42) or shift(bg, 16)
    local divider = light and shift(bg, -54) or { 22, 22, 24 }
    local slider_bg = light and shift(bg, -22) or shift(bg, -30)
    local hi = light and { 255, 255, 255, 90 } or { 255, 255, 255, 24 }
    return {
      is_rt = true, light = light,
      has_cell_art = has_cell_art, has_dd_art = has_dd_art, has_dd_arrow = has_dd_arrow,
      bg = bg, header = header, header_hover = header_hover,
      border = border, field = field, field_hover = field_hover, field_disabled = field_disabled,
      btn = btn, btn_hover = btn_hover,
      text = text, label = label, dim = dim,
      accent = accent, curve = accent,
      slider_bg = slider_bg, divider = divider, hi = hi,
    }
  end

  -- Match the uncoloured rack/panel, not the arrangement-window background. Only sample
  -- opaque backdrops here: several themes ship a transparent white/black list background.
  local layout = theme and theme.layout
  local function tone(name, x, y)
    return bm and bm.tone and bm:tone(name, false, x, y) or nil
  end
  local function param(name, fallback)
    return theme and theme.param and theme.param(name, fallback) or fallback
  end
  local bg = mixer_bg or { 38, 39, 42 }
  -- A usable dark panel tone: transparent art reads pure black or white, and a light one is not a dark strip's.
  local function dark(c) return c and luma(c) >= 8 and luma(c) <= 120 and c or nil end
  if theme and theme.stock6 or layout == 'stock6' then
    bg = tone('mcp_extmixbg') or { 72, 72, 72 }
    local own = tone('mcp_bg')
    if theme.compact6 then
      bg = dark(tone('mcp_fxlist_bg')) or bg -- PhaseLab: its lists' own backdrop, far darker than the rack's backing
    elseif own and dark(own) and math.abs(luma(bg) - luma(own)) >= 30 then
      bg = own -- a rack backing far from the strip's own background (Neptune's pale one, reARK's black): the strip's
    end
  elseif layout == 'default7' or layout == 'tk' then
    local tk = theme.tk or layout == 'tk'
    bg = tone('mcp_extmixbg') or (tk and {
      param('mcpBgColR', 37), param('mcpBgColG', 41), param('mcpBgColB', 48),
    } or { 38, 38, 38 })
  elseif layout == 'gray80' then
    bg = tone('mcp_extmixbg') or mixer_bg or { 38, 38, 38 }
  elseif layout == 'mydaw' or layout == 'csixsx' or layout == 'flatmadness' or layout == 'iconex' or layout == 'echolot' then
    bg = tone('mcp_fxlist_bg') or mixer_bg or { 61, 61, 61 }
    -- CSIX AE/SX, dark editions: their racks read far darker than that list backdrop (cells cover it). Measured in a
    -- native-height strip: about 60% of the strip's own background tone. The light editions keep the backdrop.
    local own = layout == 'csixsx' and luma(bg) <= 145 and dark(tone('mcp_bg'))
    if own then bg = mix(own, { 0, 0, 0 }, .4) end
  elseif layout == 'frxst' then
    bg = tone('mcp_bg') or { 0, 0, 0 }
  elseif theme and theme.csix and theme.full_art then
    -- CSIX: the strip's own dark background (whichever of its two images is not left clear), not the pale selection colour
    bg = dark(tone('mcp_bgsel')) or dark(tone('mcp_bg')) or dark(mixer_bg) or colors.col_seltrack or { 73, 75, 78 }
  elseif layout == 'csix' or theme and theme.full_art then
    bg = colors.col_seltrack or tone('mcp_bg') or { 73, 75, 78 }
  elseif layout == 'nvk' then
    -- view.lua: grey strip + selection wash, then the 60%-opaque list backdrop.
    local strip = mix({64,64,64}, {255,255,255}, clamp(param('color_SelectionOpacity_param',28)/100,0,1))
    bg = mix(strip, tone('mcp_fxlist_bg') or {31,31,31}, .6)
  elseif layout == 'horizon' then
    local lv = clamp(param('mcp_brightness',1),1,3)
    local tones = theme.tone or {}
    -- The dark tone of the strip's own top panel (the paler strip grey under it read as a different grey from the strip).
    bg = tone(({'mcp_top3_bgsel','mcp_top2_bgsel','mcp_top_bgsel'})[lv]) or {37,38,39}
  elseif layout == 'imperial' then
    bg = mix(colors.col_seltrack or {78,91,98}, tone('mcp_extmixbg') or {3,3,3}, 80/255)
    bg = mix(bg, {0,0,0}, .2) -- the insert backdrop's black wash
  elseif layout == 'imperial2' then
    bg = tone('mcp_bg') or {38,38,38}
    bg = mix(bg, {0,0,0}, .2)
  elseif layout == 'reatools' then
    local base = math.floor(param('tcpBgColR',58)*.88+.5)
    bg = mix({base,base,base}, {10,10,10}, 96/255)
  elseif layout == 'part' then
    bg = tone('track_custom_insert_bg_select') or tone('track_custom_insert_bg') or tone('mcp_extmixbg') or {45,45,45}
  elseif layout == 'realogix' then
    bg = tone('mcp_bg', 6, 20) or {98,98,98}
    bg = mix(bg, {0,0,0}, 18/255)
  elseif layout == 'default34' then
    bg = theme.d34 == 3 and (tone('mcp_bg', 5, 50) or {198,205,205})
      or tone('mcp_extmixbg') or {45,45,45}
  elseif layout == 'bit' then
    bg = {10,10,10} -- the devices area, not the coloured name block
  end

  light = luma(bg) > 145
  local function readable(ink, surface)
    if math.abs(luma(ink)-luma(surface)) >= 85 then return ink end
    return luma(surface) > 127 and {26,26,30} or {224,224,224}
  end
  local text = readable(fx_txt, bg)
  local cell_art, cell_text, cell_label, cell_dim
  -- These families bake FX status marks into their cells (or supply only a marker
  -- on a transparent face). They collide with disclosure glyphs and button labels.
  -- (ReaTools' cells carry dots at their left end, under the disclosure triangle and in every button.)
  local marker_cells = layout == 'frxst' or layout == 'iconex' or layout == 'bit' or layout == 'reatools'
  if bm and not marker_cells then
    for _, name in ipairs({'mcp_fxlist_norm','mcp_sendlist_norm'}) do
      local a = bm:get(name, true)
      -- Reject blank/oversized templates and art whose overhang escapes a compact header.
      if a and a.w > 0 and a.h/3/a.scale >= 5 and a.h/3/a.scale <= 36
        and a.over[2]/a.scale <= 1 and a.over[4]/a.scale <= 1 then
        local face = tone(name, a.w//2, a.h//6)
        if face then
          -- These normal cells are transparent washes, not opaque faces. Their RGB
          -- (often black or white at alpha zero) must not decide the label contrast.
          if layout == 'gray80' or theme and theme.full_art then
            face = bg
          elseif layout == 'default7' and not theme.tk then
            face = mix(bg, face, .5)
          elseif layout == 'csixsx' and light then
            face = mix(bg, face, .2)
          end
          local unknown = not layout or (layout == 'generic' and not theme.full_art)
          -- RGB-only sampling cannot establish an unknown cell's opacity. Keep the
          -- same safe ink on both its source tone and the underlying panel, or fall back.
          local safe = not unknown or (math.abs(luma(text)-luma(face)) >= 85
            and (luma(text)-luma(face))*(luma(text)-luma(bg)) > 0)
          if safe then
            cell_art, cell_text = name, unknown and text or readable(fx_txt, face)
            cell_label, cell_dim = mix(cell_text, face, .28), mix(cell_text, face, .55)
            break
          end
        end
      end
    end
  end
  local label = mix(text, bg, .28)
  return {
    light = light, cell_art = cell_art, cell_text = cell_text, cell_label = cell_label, cell_dim = cell_dim,
    flat = layout == 'iconex', -- nothing in iconEX is outlined: its fields are plain boxes
    has_cell_art = cell_art ~= nil,
    bg = bg, header = shift(bg, light and -12 or 10), header_hover = shift(bg, light and -22 or 20),
    border = shift(bg, light and -50 or 36),
    field = shift(bg, light and 22 or -16), field_hover = shift(bg, light and 30 or -6),
    field_disabled = shift(bg, light and 6 or -6),
    btn = shift(bg, light and -8 or 14), btn_hover = shift(bg, light and -18 or 24),
    text = text, label = label, dim = mix(text, bg, .55),
    accent = accent, curve = accent,
    slider_bg = shift(bg, -24), divider = shift(bg, light and -60 or -24),
    hi = light and {255,255,255,80} or {255,255,255,20},
  }
end

function M.new(view, options)
  options = options or {}
  local sec = options.sections or {}
  return setmetatable({
    view = view,
    model = ItemModel.new(view.r),
    options = options,
    open = {
      item = sec.item == true,
      take = sec.take == true,
      pitch = sec.pitch == true,
      source = sec.source == true,
    },
    time_fmt = options.time_fmt or 'time',
    scroll = 0,
    panel_h = 0,
    content_h = 0,
    drag = nil,
  }, M)
end

function M:enabled()
  return self.options.show_item_props ~= false
end

function M:hide_when_empty()
  return self.options.hide_item_props_empty == true
end

function M:toggle_section(key)
  self.open[key] = not self.open[key]
  if self.options.on_section_change then
    self.options.on_section_change(key, self.open[key])
  end
end

function M:set_time_fmt(fmt_id)
  self.time_fmt = fmt_id
  if self.options.on_time_fmt_change then
    self.options.on_time_fmt_change(fmt_id)
  end
end

-- Compute total content height for the 4 sections given current disclosure states and selection.
function M:measure_height(has_item)
  if not has_item then
    return HEADER_H * 4 + 2
  end
  local h = 2
  -- 1. Item properties
  h = h + HEADER_H
  if self.open.item then
    h = h + 18 + 18 + 25 + 25 + 18 + 18 + 16 + 16 + 18 + 6
  end
  -- 2. Take properties
  h = h + HEADER_H
  if self.open.take then
    h = h + 18 + 18 + 18 + 18 + 18 + 18 + 20 + 6
  end
  -- 3. Pitch / time properties
  h = h + HEADER_H
  if self.open.pitch then
    h = h + 18 + 18 + 18 + 6
  end
  -- 4. Take media source
  h = h + HEADER_H
  if self.open.source then
    h = h + 16 + 16 + 18 + 20 + 6
  end
  return h
end

function M:in_bounds(y, h)
  return y >= 0 and (y + h) <= self.panel_h
end

-- `always`: an outline that is the control itself (a checkbox, a popup's frame), kept even in a theme without outlines.
function M:draw_border(x, y, w, h, c, always)
  if self.flat and not always then return end
  local v = self.view
  local g = v.g
  local X, Y = v:pxx(x), v:px(y)
  local Wd, Hd = v:pxx(x + w) - X, v:px(y + h) - Y
  g.set(c[1] / 255, c[2] / 255, c[3] / 255, (c[4] or 255) / 255)
  g.rect(X, Y, Wd, Hd, 0)
  g.a = 1
end

function M:draw_line(x1, y1, x2, y2, c)
  local v = self.view
  local g = v.g
  g.set(c[1] / 255, c[2] / 255, c[3] / 255, (c[4] or 255) / 255)
  g.line(v:pxx(x1), v:px(y1), v:pxx(x2), v:px(y2), 1)
  g.a = 1
end

function M:hover(x, y, w, h)
  local v = self.view
  return v.mx >= x and v.mx < x + w and v.my >= y and v.my < y + h and v.my >= 0 and v.my < self.panel_h
end

function M:register_hit(id, x, y, w, h, opts)
  if not self:in_bounds(y, h) then return nil end
  local cy0 = math.max(0, y)
  local cy1 = math.min(self.panel_h, y + h)
  if cy1 <= cy0 then return nil end
  local hit = self.view:hit('item:' .. id, x, cy0, w, cy1 - cy0, opts.action, opts.menu)
  hit.item_drag = opts.drag
  hit.double = opts.double
  hit.item_tip = opts.tip
  return hit
end

function M:draw_header(key, title, badge, y, W, pal, enabled)
  if not self:in_bounds(y, HEADER_H) then return end
  local v = self.view
  local hov = enabled and self:hover(0, y, W, HEADER_H)
  local drew_cell = pal.has_cell_art and v:sprite(pal.cell_art or 'mcp_fxlist_norm', hov and 1 or 0, 1, y, W - 2, HEADER_H)
  if not drew_cell then
    v:rect(0, y, W, HEADER_H, hov and pal.header_hover or pal.header)
    if pal.hi then v:rect(0, y, W, 0.5, pal.hi) end
    v:rect(0, y + HEADER_H - 0.5, W, 0.5, pal.divider)
  end
  local arrow = (enabled and self.open[key]) and '▾' or '▸'
  local text = drew_cell and pal.cell_text or pal.text
  v:text(arrow, 6, y, 12, HEADER_H, text, 'main', 0)
  v:text(title, 17, y, W - 24, HEADER_H, text, 'ui_bold', 0)
  if badge and badge ~= '' then
    v:text(badge, 17, y, W - 24, HEADER_H, drew_cell and (pal.cell_label or pal.label) or pal.label, 'main', 2)
  end
  if enabled then
    self:register_hit('hdr:' .. key, 0, y, W, HEADER_H, {
      action = function()
        self:toggle_section(key)
        v.redraw = true
      end,
    })
  end
end

function M:draw_field(id, x, y, w, h, text, pal, opts)
  if not self:in_bounds(y, h) then return end
  opts = opts or {}
  local v = self.view
  local disabled = opts.disabled == true
  local hov = (not disabled) and self:hover(x, y, w, h)
  local drew_dd = false
  if opts.dropdown and pal.has_dd_art then
    local prev_a = v.bitmaps.alpha
    if disabled then v.bitmaps.alpha = 0.55 end
    drew_dd = v:sprite('custom_mcp_dropdown_bg', 0, x, y, w, h) == true
    v.bitmaps.alpha = prev_a
    if drew_dd and hov then self:draw_border(x, y, w, h, pal.accent) end
  end
  if not drew_dd then
    local bg = disabled and pal.field_disabled or (hov and pal.field_hover or pal.field)
    v:rect(x, y, w, h, bg)
    self:draw_border(x, y, w, h, hov and pal.accent or pal.border)
  end
  local tc = disabled and pal.dim or pal.text
  local pad_r = opts.dropdown and 12 or 3
  v:text(text, x + 4, y, math.max(4, w - 4 - pad_r), h, tc, 'main', opts.align or 0)
  if opts.dropdown then
    if pal.has_dd_arrow and drew_dd then
      local prev_a = v.bitmaps.alpha
      if disabled then v.bitmaps.alpha = 0.45 end
      v:sprite('custom_mcp_dropdown_arrow', 0, x + w - 11, y + math.floor((h - 8) / 2), 8, 8)
      v.bitmaps.alpha = prev_a
    else
      v:text('▾', x + w - 10, y, 8, h, disabled and pal.dim or pal.label, 'main', 1)
    end
  end
  if not disabled then
    self:register_hit(id, x, y, w, h, opts)
  end
end

function M:draw_checkbox(id, x, y, w, h, label, checked, mixed, pal, on_toggle, disabled)
  if not self:in_bounds(y, h) then return end
  local v = self.view
  local hov = (not disabled) and self:hover(x, y, w, h)
  local bs = 10
  local by = y + math.floor((h - bs) / 2)
  local bg = disabled and pal.field_disabled or (checked and pal.accent or pal.field)
  v:rect(x, by, bs, bs, bg)
  self:draw_border(x, by, bs, bs, hov and pal.accent or pal.border, true)
  if mixed then
    v:text('–', x, by - 1, bs, bs + 2, pal.text, 'ui_bold', 1)
  elseif checked then
    -- Crisp checkmark
    self:draw_line(x + 2, by + 5, x + 4.5, by + 7.5, { 255, 255, 255 })
    self:draw_line(x + 4.5, by + 7.5, x + 8, by + 2.5, { 255, 255, 255 })
  end
  v:text(label, x + bs + 3, y, math.max(4, w - bs - 3), h, disabled and pal.dim or pal.text, 'main', 0)
  if not disabled and on_toggle then
    self:register_hit(id, x, y, w, h, {
      action = function()
        on_toggle()
        v.redraw = true
      end,
    })
  end
end

function M:draw_button(id, x, y, w, h, label, pal, opts)
  if not self:in_bounds(y, h) then return end
  opts = opts or {}
  local v = self.view
  local disabled = opts.disabled == true
  local hov = (not disabled) and self:hover(x, y, w, h)
  local drew_cell = false
  if pal.has_cell_art then
    local prev_a = v.bitmaps.alpha
    if disabled then v.bitmaps.alpha = 0.55 end
    drew_cell = v:sprite(pal.cell_art or 'mcp_fxlist_norm', hov and 1 or 0, x, y, w, h)
    v.bitmaps.alpha = prev_a
  end
  if not drew_cell then
    v:rect(x, y, w, h, disabled and pal.field_disabled or (hov and pal.btn_hover or pal.btn))
    self:draw_border(x, y, w, h, hov and pal.accent or pal.border)
  end
  local text = drew_cell and (disabled and (pal.cell_dim or pal.dim) or (pal.cell_text or pal.text)) or (disabled and pal.dim or pal.text)
  v:text(label, x + 2, y, math.max(4, w - 4), h, text, 'main', 1)
  if not disabled then
    self:register_hit(id, x, y, w, h, opts)
  end
end

-- Draw a REAPER-style fade curve graphic: dark preview box with shaded attenuated region
-- and a bright curve line (mirrored cleanly for fade-in vs fade-out).
function M:draw_fade_graphic(x, y, w, h, is_out, shape, dir, dir2, pal, bg_col, line_col)
  local v = self.view
  local shade_col = pal.light and { 150, 152, 160, 120 } or { 128, 130, 136, 95 }
  local curve_col = line_col or (pal.light and { 28, 28, 32 } or { 236, 238, 244 })
  v:rect(x, y, w, h, bg_col or (pal.light and { 236, 236, 240 } or { 18, 19, 21 }))
  local ix, iy, iw, ih = x + 1, y + 1, math.max(2, w - 2), math.max(2, h - 2)
  local cols = math.max(8, math.min(48, math.floor(iw)))
  local step_w = iw / cols
  -- Shaded attenuated region above the curve (matches REAPER's fade shape icons)
  for i = 0, cols - 1 do
    local t = (i + 0.5) / cols
    local val = eval_fade_curve(t, is_out, shape, dir, dir2)
    local fill_h = (1 - val) * ih
    if fill_h >= 0.5 then
      v:rect(ix + i * step_w, iy, step_w + 0.5, fill_h, shade_col)
    end
  end
  -- Crisp curve line
  local steps = math.max(12, math.min(32, math.floor(iw / 2)))
  local px0, py0
  for i = 0, steps do
    local t = i / steps
    local val = eval_fade_curve(t, is_out, shape, dir, dir2)
    local px1 = ix + t * iw
    local py1 = iy + (1 - val) * ih
    if px0 then
      self:draw_line(px0, py0, px1, py1, curve_col)
    end
    px0, py0 = px1, py1
  end
end

function M:draw_fade_box(id, x, y, w, h, is_out, shape, dir, dir2, pal, on_click, on_drag)
  if not self:in_bounds(y, h) then return end
  local hov = self:hover(x, y, w, h)
  self:draw_fade_graphic(x, y, w, h, is_out, shape, dir, dir2, pal, hov and pal.field_hover or pal.field)
  self:draw_border(x, y, w, h, hov and pal.accent or pal.border)
  self:register_hit(id, x, y, w, h, {
    action = on_click,
    drag = on_drag,
  })
end

function M:draw_slider(id, x, y, w, h, norm, bipolar, pal, opts)
  if not self:in_bounds(y, h) then return end
  opts = opts or {}
  local v = self.view
  local disabled = opts.disabled == true
  local hov = (not disabled) and self:hover(x, y, w, h)
  local track_h = 6
  local ty = y + math.floor((h - track_h) / 2)
  v:rect(x, ty, w, track_h, pal.slider_bg)
  self:draw_border(x, ty, w, track_h, hov and pal.accent or pal.border)
  norm = clamp(norm or 0, 0, 1)
  if not disabled then
    if bipolar then
      local mid = x + w / 2
      local pos = x + norm * w
      local fx = math.min(mid, pos)
      local fw = math.abs(pos - mid)
      if fw >= 1 then v:rect(fx, ty + 1, fw, track_h - 2, pal.accent) end
    else
      local fw = norm * (w - 2)
      if fw >= 1 then v:rect(x + 1, ty + 1, fw, track_h - 2, pal.accent) end
    end
    local thumb_x = clamp(x + norm * w - 2, x, x + w - 4)
    v:rect(thumb_x, ty - 2, 4, track_h + 4, hov and { 245, 248, 255 } or pal.text)
    self:register_hit(id, x, y, w, h, opts)
  end
end

-- Prompt user for a text/numeric input via REAPER's GetUserInputs.
function M:prompt(title, label, initial, on_value)
  local r = self.view.r
  if not r.GetUserInputs then return end
  self.view.keep_focus = true
  local ok, val = r.GetUserInputs(title, 1, label .. ':,extrawidth=180,separator=\n', tostring(initial or ''))
  if ok and val ~= nil then
    on_value(val)
    self.view.redraw = true
  end
end

function M:open_fade_menu(snap, which, anchor_x, anchor_y)
  if self.fade_popup and self.fade_popup.which == which then
    self.fade_popup = nil
  else
    self.fade_popup = { which = which, x = anchor_x or 8, y = anchor_y or 40 }
  end
  self.view.redraw = true
end

-- Draw floating graphical fade-shape dropdown above the entire Inspector window.
function M:draw_overlay(W, H)
  local pop = self.fade_popup
  if not pop then return end
  local snap = self.snapshot
  if not snap or self.panel_h <= 0 then
    self.fade_popup = nil
    return
  end

  local v = self.view
  local m = self.model
  local pal = palette(v.theme, v.bitmaps)
  local which = pop.which
  local is_out = (which == 'out')
  local cur_shape = math.floor((is_out and snap.C_FADEOUTSHAPE or snap.C_FADEINSHAPE) or 0)
  local cur_lpf = is_out and snap.fadeout_lpf or snap.fadein_lpf

  local pw = math.min(W - 8, 96)
  local pad = 5
  local row_h = 20
  local row_gap = 3
  local lpf_h = 20
  local ph = pad + (#ItemModel.FADE_SHAPES * (row_h + row_gap)) + 4 + lpf_h + pad
  local px = clamp(pop.x - math.floor(pw / 2) + 12, 4, math.max(4, W - pw - 4))
  local py = clamp(pop.y + 2, 4, math.max(4, H - ph - 4))

  v.ox = 0
  v.oy = 0

  -- Full-window backdrop hit so clicking anywhere outside closes the popup cleanly.
  v:hit('item:fade_popup_backdrop', 0, 0, W, H, function()
    self.fade_popup = nil
    v.redraw = true
  end)

  -- Subtle shadow + dark rounded card matching REAPER's fade dropdown
  v:rect(px + 2, py + 2, pw, ph, { 0, 0, 0, 110 })
  v:rect(px, py, pw, ph, pal.light and { 222, 224, 228 } or { 36, 37, 40 })
  self:draw_border(px, py, pw, ph, pal.border, true)

  local rx = px + pad
  local rw = pw - pad * 2
  local ry = py + pad
  for _, sh in ipairs(ItemModel.FADE_SHAPES) do
    local hov = v.mx >= rx and v.mx < rx + rw and v.my >= ry and v.my < ry + row_h
    local active = (cur_shape == sh.id)
    self:draw_fade_graphic(rx, ry, rw, row_h, is_out, sh.id, sh.dir, sh.dir2, pal,
      hov and (pal.light and { 244, 246, 252 } or { 28, 30, 35 }) or nil)
    self:draw_border(rx, ry, rw, row_h, hov and pal.accent or (active and pal.text or pal.border), true)
    v:hit('item:fade_opt_' .. sh.id, rx, ry, rw, row_h, function()
      m:set_fade_shape(snap, which, sh.id)
      self.fade_popup = nil
      v.redraw = true
    end)
    ry = ry + row_h + row_gap
  end

  -- Divider + "Low pass fade" toggle at the bottom (matches REAPER's dropdown)
  v:rect(rx, ry + 1, rw, 1, pal.border)
  ry = ry + 4
  local lpf_hov = v.mx >= px + 2 and v.mx < px + pw - 2 and v.my >= ry and v.my < ry + lpf_h
  if lpf_hov then
    v:rect(px + 2, ry, pw - 4, lpf_h, pal.header_hover)
  end
  local lpf_txt = (cur_lpf and '✓ ' or '') .. 'Low pass fade'
  v:text(lpf_txt, rx + 2, ry, rw - 4, lpf_h, cur_lpf and pal.accent or pal.text, 'main', 0)
  v:hit('item:fade_lpf', px + 2, ry, pw - 4, lpf_h, function()
    m:toggle_fade_lpf(snap, which)
    self.fade_popup = nil
    v.redraw = true
  end)
end

function M:open_time_fmt_menu()
  local items = {}
  for _, f in ipairs(ItemModel.TIME_FORMATS) do
    items[#items + 1] = {
      f.label,
      function()
        self:set_time_fmt(f.id)
        self.view.redraw = true
      end,
      checked = (self.time_fmt == f.id),
    }
  end
  self.view:menu(items)
end

-- Draw the full Item Properties panel at the top of the Inspector window.
-- Returns the vertical height consumed (0 when hidden or narrower than the theme's paired strips).
function M:draw(W, H)
  self.panel_h = 0
  self.content_h = 0
  -- Very narrow themes can pair below the width needed by the properties fields.
  local min_width = math.max(160, self.view.output_min_width and self.view:output_min_width() or M.MIN_WIDTH)
  if not self:enabled() or W < min_width or not self.view.r.CountSelectedMediaItems then
    self.snapshot = nil
    return 0
  end

  local snap = self.model:snapshot()
  self.snapshot = snap

  if not snap and self:hide_when_empty() then
    return 0
  end

  local pal = palette(self.view.theme, self.view.bitmaps)
  self.flat = pal.flat
  local content_h = self:measure_height(snap ~= nil)
  -- Always leave enough vertical room for the mixer strip below (at least 340 pt on normal windows).
  if H < 340 + HEADER_H * 4 + 2 then return 0 end
  local max_h = H - 340
  local panel_h = math.min(content_h, math.max(0, max_h))
  if panel_h <= 0 then return 0 end

  self.content_h = content_h
  self.panel_h = panel_h
  local max_scroll = math.max(0, content_h - panel_h)
  self.scroll = clamp(self.scroll, 0, max_scroll)

  local v = self.view
  local m = self.model
  v.ox = 0
  v.oy = 0
  v:rect(0, 0, W, panel_h, pal.bg)

  local scrollbar_w = max_scroll > 0 and 6 or 0
  local cw = W - scrollbar_w
  local y = -self.scroll

  if not snap then
    self:draw_header('item', 'Item properties', 'No item', y, cw, pal, false); y = y + HEADER_H
    self:draw_header('take', 'Take properties', nil, y, cw, pal, false); y = y + HEADER_H
    self:draw_header('pitch', 'Pitch / time properties', nil, y, cw, pal, false); y = y + HEADER_H
    self:draw_header('source', 'Take media source', nil, y, cw, pal, false)
    v:rect(0, panel_h - 1, W, 1, pal.divider)
    return panel_h
  end

  local count_badge = snap.count > 1 and ('(%d items)'):format(snap.count) or nil
  local ix = PAD
  local iw = cw - PAD * 2
  local fmt = self.time_fmt

  -- =========================================================================
  -- 1. ITEM PROPERTIES
  -- =========================================================================
  self:draw_header('item', 'Item properties', count_badge, y, cw, pal, true)
  y = y + HEADER_H

  if self.open.item then
    y = y + 3
    local half = math.floor((iw - GAP) / 2)
    local lx2 = ix + half + GAP
    local rw2 = iw - half - GAP

    -- Row 1: Position | Length
    do
      local lw = 24
      if self:in_bounds(y, 16) then
        v:text('Pos', ix, y, lw, 16, pal.label, 'main', 0)
        v:text('Len', lx2, y, lw, 16, pal.label, 'main', 0)
      end
      local pos_txt = snap.mixed.D_POSITION and '*' or m:format_time(snap.D_POSITION, fmt, true)
      local len_txt = snap.mixed.D_LENGTH and '*' or m:format_time(snap.D_LENGTH, fmt, false)
      self:draw_field('pos', ix + lw, y, half - lw, 16, pos_txt, pal, {
        align = 2,
        action = function()
          self:prompt('Item position', 'Position (' .. fmt .. ')', pos_txt == '*' and '0:00.000' or pos_txt, function(val)
            local sec = m:parse_time(val, fmt, true)
            if sec and sec >= 0 then m:set_item_value(snap, 'D_POSITION', sec, 'Just the Strip: Item position') end
          end)
        end,
        drag = {
          kind = 'item_num', snap = snap, key = 'D_POSITION', initial = snap.D_POSITION,
          step = 0.01, min = 0, label = 'Just the Strip: Item position',
        },
        menu = function() self:open_time_fmt_menu() end,
      })
      self:draw_field('len', lx2 + lw, y, rw2 - lw, 16, len_txt, pal, {
        align = 2,
        action = function()
          self:prompt('Item length', 'Length (' .. fmt .. ')', len_txt == '*' and '0:01.000' or len_txt, function(val)
            local sec = m:parse_time(val, fmt, false)
            if sec and sec > 0.001 then m:set_item_value(snap, 'D_LENGTH', sec, 'Just the Strip: Item length') end
          end)
        end,
        drag = {
          kind = 'item_num', snap = snap, key = 'D_LENGTH', initial = snap.D_LENGTH,
          step = 0.01, min = 0.001, label = 'Just the Strip: Item length',
        },
        menu = function() self:open_time_fmt_menu() end,
      })
      y = y + 18
    end

    -- Row 2: Snap offset | Time format selector
    do
      local lw = 28
      if self:in_bounds(y, 16) then
        v:text('Snap', ix, y, lw, 16, pal.label, 'main', 0)
      end
      local snap_txt = snap.mixed.D_SNAPOFFSET and '*' or m:format_time(snap.D_SNAPOFFSET, fmt, false)
      local fmt_w = 56
      local snap_w = iw - lw - fmt_w - GAP
      self:draw_field('snap', ix + lw, y, snap_w, 16, snap_txt, pal, {
        align = 2,
        action = function()
          self:prompt('Snap offset', 'Snap offset (' .. fmt .. ')', snap_txt == '*' and '0:00.000' or snap_txt, function(val)
            local sec = m:parse_time(val, fmt, false)
            if sec and sec >= 0 then m:set_item_value(snap, 'D_SNAPOFFSET', sec, 'Just the Strip: Snap offset') end
          end)
        end,
        drag = {
          kind = 'item_num', snap = snap, key = 'D_SNAPOFFSET', initial = snap.D_SNAPOFFSET,
          step = 0.005, min = 0, label = 'Just the Strip: Snap offset',
        },
        double = function() m:set_item_value(snap, 'D_SNAPOFFSET', 0, 'Just the Strip: Reset snap offset'); v.redraw = true end,
      })
      local fmt_lbl = 'Time'
      for _, f in ipairs(ItemModel.TIME_FORMATS) do
        if f.id == fmt then fmt_lbl = f.label; break end
      end
      self:draw_field('time_fmt', ix + lw + snap_w + GAP, y, fmt_w, 16, fmt_lbl, pal, {
        dropdown = true,
        action = function() self:open_time_fmt_menu() end,
      })
      y = y + 18
    end

    -- Rows 3 & 4: Fade In & Fade Out (duration + visual curve box + curve1 + curve2)
    for _, fcfg in ipairs({
      { which = 'in',  lbl = 'In',  len_k = 'D_FADEINLEN',  sh_k = 'C_FADEINSHAPE',  d1_k = 'D_FADEINDIR_NEW',  d2_k = 'D_FADEINDIR2_NEW' },
      { which = 'out', lbl = 'Out', len_k = 'D_FADEOUTLEN', sh_k = 'C_FADEOUTSHAPE', d1_k = 'D_FADEOUTDIR_NEW', d2_k = 'D_FADEOUTDIR2_NEW' },
    }) do
      local lw = 20
      local box_w = 24
      local c_w = 32
      local len_w = math.max(36, iw - lw - box_w - (c_w * 2) - GAP * 3)
      local x_len = ix + lw
      local x_box = x_len + len_w + GAP
      local x_c1 = x_box + box_w + GAP
      local x_c2 = x_c1 + c_w + GAP
      local fy = y + 3

      if self:in_bounds(y, 22) then
        v:text(fcfg.lbl, ix, fy, lw, 16, pal.label, 'main', 0)
      end

      local f_len = snap[fcfg.len_k] or 0
      local f_txt = snap.mixed[fcfg.len_k] and '*' or m:format_time(f_len, fmt, false)
      self:draw_field('fade_len_' .. fcfg.which, x_len, fy, len_w, 16, f_txt, pal, {
        align = 2,
        action = function()
          self:prompt('Fade ' .. fcfg.which, 'Fade ' .. fcfg.which .. ' (' .. fmt .. ')', f_txt == '*' and '0:00.000' or f_txt, function(val)
            local sec = m:parse_time(val, fmt, false)
            if sec and sec >= 0 then m:set_item_value(snap, fcfg.len_k, sec, 'Just the Strip: Fade ' .. fcfg.which) end
          end)
        end,
        drag = {
          kind = 'item_num', snap = snap, key = fcfg.len_k, initial = f_len,
          step = 0.005, min = 0, label = 'Just the Strip: Fade ' .. fcfg.which,
        },
        double = function() m:set_item_value(snap, fcfg.len_k, 0, 'Just the Strip: Clear fade ' .. fcfg.which); v.redraw = true end,
      })

      local d1 = snap[fcfg.d1_k] or 0
      local d2 = snap[fcfg.d2_k] or 0
      local sh = math.floor(snap[fcfg.sh_k] or 0)
      local pop_x, pop_y = x_box, y + 21
      self:draw_fade_box('fade_box_' .. fcfg.which, x_box, y + 1, box_w, 20, fcfg.which == 'out', sh, d1, d2, pal,
        function() self:open_fade_menu(snap, fcfg.which, pop_x, pop_y) end,
        { kind = 'fade_c1', snap = snap, which = fcfg.which, initial = d1 })

      local c1_txt = snap.mixed[fcfg.d1_k] and '*' or ('%.2f'):format(d1)
      self:draw_field('fade_c1_' .. fcfg.which, x_c1, fy, c_w, 16, c1_txt, pal, {
        align = 1,
        action = function()
          self:prompt('Fade ' .. fcfg.which .. ' curve', 'Curve (-1..1)', c1_txt == '*' and '0.00' or c1_txt, function(val)
            local n = tonumber(val)
            if n then m:set_fade_curve(snap, fcfg.which, n, nil) end
          end)
        end,
        drag = { kind = 'fade_c1', snap = snap, which = fcfg.which, initial = d1 },
        double = function() m:set_fade_curve(snap, fcfg.which, 0, nil); v.redraw = true end,
      })

      local c2_txt = snap.mixed[fcfg.d2_k] and '*' or ('%.2f'):format(d2)
      self:draw_field('fade_c2_' .. fcfg.which, x_c2, fy, c_w, 16, c2_txt, pal, {
        align = 1,
        disabled = not snap.fade_v2,
        action = function()
          self:prompt('Fade ' .. fcfg.which .. ' S-curve', 'S-curve (-1..1)', c2_txt == '*' and '0.00' or c2_txt, function(val)
            local n = tonumber(val)
            if n then m:set_fade_curve(snap, fcfg.which, nil, n) end
          end)
        end,
        drag = { kind = 'fade_c2', snap = snap, which = fcfg.which, initial = d2 },
        double = function() m:set_fade_curve(snap, fcfg.which, nil, 0); v.redraw = true end,
      })

      y = y + 25
    end

    -- Row 5: Item timebase
    do
      local lw = 48
      if self:in_bounds(y, 16) then v:text('Timebase', ix, y, lw, 16, pal.label, 'main', 0) end
      local tb_lbl = 'Track/project default'
      local mode = math.floor(snap.C_BEATATTACHMODE or -1)
      local auto = math.floor(snap.C_AUTOSTRETCH or 0)
      if snap.mixed.C_BEATATTACHMODE or snap.mixed.C_AUTOSTRETCH then
        tb_lbl = '*'
      else
        for _, tb in ipairs(ItemModel.TIMEBASES) do
          if tb.mode == mode and (tb.mode ~= 1 or tb.auto == auto) then
            tb_lbl = tb.label; break
          end
        end
      end
      self:draw_field('timebase', ix + lw, y, iw - lw, 16, tb_lbl, pal, {
        dropdown = true,
        action = function()
          local items = {}
          for _, tb in ipairs(ItemModel.TIMEBASES) do
            items[#items + 1] = {
              tb.label,
              function() m:set_item_timebase(snap, tb.mode, tb.auto); v.redraw = true end,
              checked = (not snap.mixed.C_BEATATTACHMODE and mode == tb.mode and (tb.mode ~= 1 or auto == tb.auto)),
            }
          end
          v:menu(items)
        end,
      })
      y = y + 18
    end

    -- Row 6: Item mix behavior
    do
      local lw = 48
      if self:in_bounds(y, 16) then v:text('Mix', ix, y, lw, 16, pal.label, 'main', 0) end
      local mix_id = math.floor(snap.I_MIXFLAG or -1)
      local mix_lbl = snap.mixed.I_MIXFLAG and '*' or 'Project default'
      if not snap.mixed.I_MIXFLAG then
        for _, mm in ipairs(ItemModel.MIX_MODES) do
          if mm.id == mix_id then mix_lbl = mm.label; break end
        end
      end
      self:draw_field('mixflag', ix + lw, y, iw - lw, 16, mix_lbl, pal, {
        dropdown = true,
        action = function()
          local items = {}
          for _, mm in ipairs(ItemModel.MIX_MODES) do
            items[#items + 1] = {
              mm.label,
              function() m:set_item_value(snap, 'I_MIXFLAG', mm.id, 'Just the Strip: Item mix behavior'); v.redraw = true end,
              checked = (not snap.mixed.I_MIXFLAG and mix_id == mm.id),
            }
          end
          v:menu(items)
        end,
      })
      y = y + 18
    end

    -- Row 7: Loop | Mute | Lock
    do
      local cw3 = math.floor(iw / 3)
      self:draw_checkbox('loop', ix, y, cw3, 15, 'Loop', snap.B_LOOPSRC, snap.mixed.B_LOOPSRC, pal,
        function() m:toggle_item_flag(snap, 'B_LOOPSRC', 'Just the Strip: Loop source') end)
      self:draw_checkbox('mute', ix + cw3, y, cw3, 15, 'Mute', snap.B_MUTE, snap.mixed.B_MUTE, pal,
        function() m:toggle_item_flag(snap, 'B_MUTE', 'Just the Strip: Mute item') end)
      self:draw_checkbox('lock', ix + cw3 * 2, y, iw - cw3 * 2, 15, 'Lock', snap.C_LOCK, snap.mixed.C_LOCK, pal,
        function() m:toggle_item_flag(snap, 'C_LOCK', 'Just the Strip: Lock item') end)
      y = y + 16
    end

    -- Row 8: No autofades | Play all takes
    do
      local w_af = math.floor(iw * 0.56)
      self:draw_checkbox('no_autofades', ix, y, w_af, 15, 'No autofades', snap.no_autofades, snap.mixed.no_autofades, pal,
        function() m:toggle_no_autofades(snap) end)
      self:draw_checkbox('play_all', ix + w_af, y, iw - w_af, 15, 'Play all', snap.B_ALLTAKESPLAY, snap.mixed.B_ALLTAKESPLAY, pal,
        function() m:toggle_item_flag(snap, 'B_ALLTAKESPLAY', 'Just the Strip: Play all takes') end)
      y = y + 16
    end

    -- Row 9: Active take dropdown
    do
      local lw = 32
      if self:in_bounds(y, 16) then v:text('Take', ix, y, lw, 16, pal.label, 'main', 0) end
      local take_lbl = '—'
      local cur = snap.takes[snap.cur_take + 1]
      if cur then
        take_lbl = ('%d: %s'):format(cur.index + 1, cur.name ~= '' and cur.name or '(unnamed)')
      end
      self:draw_field('active_take', ix + lw, y, iw - lw, 16, take_lbl, pal, {
        dropdown = true,
        disabled = #snap.takes == 0,
        action = function()
          local items = {}
          for _, tk in ipairs(snap.takes) do
            items[#items + 1] = {
              ('%d: %s'):format(tk.index + 1, tk.name ~= '' and tk.name or '(unnamed)'),
              function() m:set_active_take(snap, tk.index); v.redraw = true end,
              checked = (tk.index == snap.cur_take),
            }
          end
          v:menu(items)
        end,
      })
      y = y + 18 + 3
    end
  end

  -- =========================================================================
  -- 2. TAKE PROPERTIES
  -- =========================================================================
  self:draw_header('take', 'Take properties', nil, y, cw, pal, true)
  y = y + HEADER_H

  if self.open.take then
    y = y + 3
    local has_t = snap.has_take
    local half = math.floor((iw - GAP) / 2)
    local lx2 = ix + half + GAP
    local rw2 = iw - half - GAP

    -- Row 1: Take name
    do
      local lw = 34
      if self:in_bounds(y, 16) then v:text('Name', ix, y, lw, 16, pal.label, 'main', 0) end
      local nm = not has_t and '—' or (snap.mixed.take_name and '*' or (snap.take_name or ''))
      self:draw_field('take_name', ix + lw, y, iw - lw, 16, nm, pal, {
        disabled = not has_t,
        action = function()
          self:prompt('Rename take', 'Take name', nm == '*' and '' or nm, function(val)
            m:set_take_name(snap, val)
          end)
        end,
      })
      y = y + 18
    end

    -- Row 2: Start in source | Pitch adjust (st)
    do
      local lw = 28
      if self:in_bounds(y, 16) then
        v:text('Start', ix, y, lw, 16, pal.label, 'main', 0)
        v:text('Pitch', lx2, y, lw, 16, pal.label, 'main', 0)
      end
      local st_txt = not has_t and '—' or (snap.mixed.T_D_STARTOFFS and '*' or m:format_time(snap.T_D_STARTOFFS, fmt, false))
      local pt_txt = not has_t and '—' or (snap.mixed.T_D_PITCH and '*' or ('%.2f'):format(snap.T_D_PITCH or 0))
      self:draw_field('take_start', ix + lw, y, half - lw, 16, st_txt, pal, {
        align = 2,
        disabled = not has_t,
        action = function()
          self:prompt('Start in source', 'Start offset (' .. fmt .. ')', st_txt == '*' and '0:00.000' or st_txt, function(val)
            local sec = m:parse_time(val, fmt, false)
            if sec and sec >= 0 then m:set_take_value(snap, 'D_STARTOFFS', sec, 'Just the Strip: Start in source') end
          end)
        end,
        drag = {
          kind = 'take_num', snap = snap, key = 'D_STARTOFFS', initial = snap.T_D_STARTOFFS or 0,
          step = 0.01, min = 0, label = 'Just the Strip: Start in source',
        },
        double = function() m:set_take_value(snap, 'D_STARTOFFS', 0, 'Just the Strip: Reset start in source'); v.redraw = true end,
      })
      self:draw_field('take_pitch', lx2 + lw, y, rw2 - lw, 16, pt_txt, pal, {
        align = 2,
        disabled = not has_t,
        action = function()
          self:prompt('Pitch adjust', 'Semitones', pt_txt == '*' and '0' or pt_txt, function(val)
            local n = tonumber(val)
            if n then m:set_take_value(snap, 'D_PITCH', clamp(n, -96, 96), 'Just the Strip: Take pitch') end
          end)
        end,
        drag = {
          kind = 'take_num', snap = snap, key = 'D_PITCH', initial = snap.T_D_PITCH or 0,
          step = 0.1, min = -96, max = 96, label = 'Just the Strip: Take pitch',
        },
        double = function() m:set_take_value(snap, 'D_PITCH', 0, 'Just the Strip: Reset take pitch'); v.redraw = true end,
      })
      y = y + 18
    end

    -- Row 3: Playback rate | Preserve pitch
    do
      local lw = 28
      if self:in_bounds(y, 16) then v:text('Rate', ix, y, lw, 16, pal.label, 'main', 0) end
      local rt_txt = not has_t and '—' or (snap.mixed.T_D_PLAYRATE and '*' or ('%.4f'):format(snap.T_D_PLAYRATE or 1))
      self:draw_field('take_rate', ix + lw, y, half - lw, 16, rt_txt, pal, {
        align = 2,
        disabled = not has_t,
        action = function()
          self:prompt('Playback rate', 'Playback rate', rt_txt == '*' and '1.0' or rt_txt, function(val)
            local n = tonumber(val)
            if n and n > 0.001 then m:set_take_value(snap, 'D_PLAYRATE', clamp(n, 0.01, 100), 'Just the Strip: Playback rate') end
          end)
        end,
        drag = {
          kind = 'take_num', snap = snap, key = 'D_PLAYRATE', initial = snap.T_D_PLAYRATE or 1,
          step = 0.005, min = 0.01, max = 100, label = 'Just the Strip: Playback rate',
        },
        double = function() m:set_take_value(snap, 'D_PLAYRATE', 1, 'Just the Strip: Reset playback rate'); v.redraw = true end,
      })
      self:draw_checkbox('ppitch', lx2, y, rw2, 16, 'Pres. pitch', snap.T_B_PPITCH, snap.mixed.T_B_PPITCH, pal,
        function() m:set_take_value(snap, 'B_PPITCH', snap.T_B_PPITCH and 0 or 1, 'Just the Strip: Preserve pitch') end,
        not has_t)
      y = y + 18
    end

    -- Row 4: Take Volume slider + dB readout
    do
      local lw = 24
      local val_w = 48
      local sl_w = math.max(30, iw - lw - val_w - GAP)
      if self:in_bounds(y, 16) then v:text('Vol', ix, y, lw, 16, pal.label, 'main', 0) end
      local vol = snap.T_VOL_ABS or 1
      local vdb = db_from_gain(vol)
      -- Map -48 dB .. +24 dB onto slider 0..1
      local norm = clamp((vdb + 48) / 72, 0, 1)
      self:draw_slider('take_vol_sl', ix + lw, y, sl_w, 16, norm, false, pal, {
        disabled = not has_t,
        drag = { kind = 'take_vol_slider', snap = snap, slider_x = ix + lw, w = sl_w },
        double = function() m:set_take_vol(snap, 1); v.redraw = true end,
      })
      local vol_txt = not has_t and '—' or (snap.mixed.T_VOL_ABS and '*' or format_db(vol))
      self:draw_field('take_vol_val', ix + lw + sl_w + GAP, y, val_w, 16, vol_txt, pal, {
        align = 2,
        disabled = not has_t,
        action = function()
          self:prompt('Take volume', 'Volume (dB)', vol_txt == '*' and '0.00' or ('%.2f'):format(vdb), function(val)
            local n = tonumber((val:gsub('[dDbB%s]', '')))
            if n then m:set_take_vol(snap, gain_from_db(clamp(n, -150, 24))) end
          end)
        end,
        double = function() m:set_take_vol(snap, 1); v.redraw = true end,
      })
      y = y + 18
    end

    -- Row 5: Take Pan slider + readout
    do
      local lw = 24
      local val_w = 48
      local sl_w = math.max(30, iw - lw - val_w - GAP)
      if self:in_bounds(y, 16) then v:text('Pan', ix, y, lw, 16, pal.label, 'main', 0) end
      local pan = snap.T_D_PAN or 0
      local norm = (clamp(pan, -1, 1) + 1) / 2
      self:draw_slider('take_pan_sl', ix + lw, y, sl_w, 16, norm, true, pal, {
        disabled = not has_t,
        drag = { kind = 'take_pan_slider', snap = snap, slider_x = ix + lw, w = sl_w },
        double = function() m:set_take_value(snap, 'D_PAN', 0, 'Just the Strip: Reset take pan'); v.redraw = true end,
      })
      local pan_txt = not has_t and '—' or (snap.mixed.T_D_PAN and '*' or format_pan(pan))
      self:draw_field('take_pan_val', ix + lw + sl_w + GAP, y, val_w, 16, pan_txt, pal, {
        align = 2,
        disabled = not has_t,
        action = function()
          self:prompt('Take pan', 'Pan (-100%..100% or L/R)', pan_txt == '*' and 'center' or pan_txt, function(val)
            local p = parse_pan(val)
            if p then m:set_take_value(snap, 'D_PAN', p, 'Just the Strip: Take pan') end
          end)
        end,
        double = function() m:set_take_value(snap, 'D_PAN', 0, 'Just the Strip: Reset take pan'); v.redraw = true end,
      })
      y = y + 18
    end

    -- Row 6: Channel mode dropdown | Invert phase
    do
      local lw = 30
      local ph_w = 44
      local ch_w = math.max(40, iw - lw - ph_w - GAP)
      if self:in_bounds(y, 16) then v:text('Chan', ix, y, lw, 16, pal.label, 'main', 0) end
      local cm_id = math.floor(snap.T_I_CHANMODE or 0)
      local cm_lbl = not has_t and '—' or (snap.mixed.T_I_CHANMODE and '*' or ('Ch ' .. tostring(cm_id)))
      if has_t and not snap.mixed.T_I_CHANMODE then
        for _, cm in ipairs(ItemModel.CHAN_MODES) do
          if cm.id == cm_id then cm_lbl = cm.label; break end
        end
      end
      self:draw_field('chan_mode', ix + lw, y, ch_w, 16, cm_lbl, pal, {
        dropdown = true,
        disabled = not has_t,
        action = function()
          local items = {}
          for _, cm in ipairs(ItemModel.CHAN_MODES) do
            items[#items + 1] = {
              cm.label,
              function() m:set_take_value(snap, 'I_CHANMODE', cm.id, 'Just the Strip: Channel mode'); v.redraw = true end,
              checked = (not snap.mixed.T_I_CHANMODE and cm_id == cm.id),
            }
          end
          v:menu(items)
        end,
      })
      self:draw_checkbox('phase_inv', ix + lw + ch_w + GAP, y, ph_w, 16, 'Ø Inv', snap.T_PHASE_INV, snap.mixed.T_PHASE_INV, pal,
        function() m:toggle_take_phase(snap) end,
        not has_t)
      y = y + 18
    end

    -- Row 7: Normalize | Take envelopes...
    do
      local bw1 = math.floor((iw - GAP) * 0.44)
      local bw2 = iw - bw1 - GAP
      self:draw_button('normalize', ix, y, bw1, 17, 'Normalize', pal, {
        disabled = not has_t,
        action = function() m:run_action(snap, ItemModel.CMD.NORMALIZE); v.redraw = true end,
        menu = function()
          v:menu({
            { 'Normalize items (peak)', function() m:run_action(snap, ItemModel.CMD.NORMALIZE); v.redraw = true end },
            { 'Normalize items (peak/RMS/LUFS)...', function() m:run_action(snap, ItemModel.CMD.NORMALIZE_DIALOG); v.redraw = true end },
          })
        end,
      })
      self:draw_button('take_env', ix + bw1 + GAP, y, bw2, 17, 'Take envelopes…', pal, {
        disabled = not has_t,
        action = function() m:run_action(snap, ItemModel.CMD.TAKE_ENVELOPES) end,
      })
      y = y + 20 + 3
    end
  end

  -- =========================================================================
  -- 3. PITCH / TIME PROPERTIES
  -- =========================================================================
  self:draw_header('pitch', 'Pitch / time properties', nil, y, cw, pal, true)
  y = y + HEADER_H

  if self.open.pitch then
    y = y + 3
    local has_t = snap.has_take
    local lw = 34

    -- Row 1: Pitch shift / time stretch algorithm
    do
      if self:in_bounds(y, 16) then v:text('Algo', ix, y, lw, 16, pal.label, 'main', 0) end
      local algo_lbl = not has_t and '—' or (snap.mixed.T_I_PITCHMODE and '*' or m:pitch_mode_label(snap.pitch_algo))
      self:draw_field('pitch_algo', ix + lw, y, iw - lw, 16, algo_lbl, pal, {
        dropdown = true,
        disabled = not has_t,
        action = function()
          local items = {}
          for _, pm in ipairs(m:pitch_modes()) do
            items[#items + 1] = {
              pm.label,
              function() m:set_pitch_mode(snap, pm.id, 0); v.redraw = true end,
              checked = (not snap.mixed.T_I_PITCHMODE and snap.pitch_algo == pm.id),
            }
          end
          v:menu(items)
        end,
      })
      y = y + 18
    end

    -- Row 2: Pitch shift submode
    do
      if self:in_bounds(y, 16) then v:text('Mode', ix, y, lw, 16, pal.label, 'main', 0) end
      local subs = (has_t and snap.pitch_algo and snap.pitch_algo >= 0) and m:pitch_submodes(snap.pitch_algo) or {}
      local sub_lbl = (not has_t or #subs == 0) and '—' or (snap.mixed.T_I_PITCHMODE and '*' or m:pitch_submode_label(snap.pitch_algo, snap.pitch_sub))
      self:draw_field('pitch_sub', ix + lw, y, iw - lw, 16, sub_lbl, pal, {
        dropdown = true,
        disabled = (not has_t) or (#subs == 0),
        action = function()
          local items = {}
          for _, sm in ipairs(subs) do
            items[#items + 1] = {
              sm.label,
              function() m:set_pitch_mode(snap, snap.pitch_algo, sm.id); v.redraw = true end,
              checked = (not snap.mixed.T_I_PITCHMODE and snap.pitch_sub == sm.id),
            }
          end
          v:menu(items)
        end,
      })
      y = y + 18
    end

    -- Row 3: Stretch markers fade size (ms) | Stretch marker mode
    do
      local fade_w = 46
      if self:in_bounds(y, 16) then v:text('Fade', ix, y, lw, 16, pal.label, 'main', 0) end
      local fms = (snap.T_F_STRETCHFADESIZE or 0.0025) * 1000
      local f_txt = not has_t and '—' or (snap.mixed.T_F_STRETCHFADESIZE and '*' or ('%.1fms'):format(fms))
      self:draw_field('stretch_fade', ix + lw, y, fade_w, 16, f_txt, pal, {
        align = 2,
        disabled = not has_t,
        action = function()
          self:prompt('Stretch marker fade size', 'Fade size (ms)', ('%.1f'):format(fms), function(val)
            local n = tonumber((val:gsub('[mMsS%s]', '')))
            if n and n >= 0 then
              m:set_take_value(snap, 'F_STRETCHFADESIZE', clamp(n / 1000, 0, 1), 'Just the Strip: Stretch fade size')
            end
          end)
        end,
        drag = {
          kind = 'take_num', snap = snap, key = 'F_STRETCHFADESIZE', initial = snap.T_F_STRETCHFADESIZE or 0.0025,
          step = 0.0005, min = 0, max = 1, label = 'Just the Strip: Stretch fade size',
        },
        double = function() m:set_take_value(snap, 'F_STRETCHFADESIZE', 0.0025, 'Just the Strip: Reset stretch fade'); v.redraw = true end,
      })
      local sm_id = snap.stretch_mode or 0
      local sm_lbl = not has_t and '—' or (snap.mixed.T_I_STRETCHFLAGS and '*' or 'Project default')
      if has_t and not snap.mixed.T_I_STRETCHFLAGS then
        for _, sm in ipairs(ItemModel.STRETCH_MODES) do
          if sm.id == sm_id then sm_lbl = sm.label; break end
        end
      end
      self:draw_field('stretch_mode', ix + lw + fade_w + GAP, y, iw - lw - fade_w - GAP, 16, sm_lbl, pal, {
        dropdown = true,
        disabled = not has_t,
        action = function()
          local items = {}
          for _, sm in ipairs(ItemModel.STRETCH_MODES) do
            items[#items + 1] = {
              sm.label,
              function() m:set_stretch_mode(snap, sm.id); v.redraw = true end,
              checked = (not snap.mixed.T_I_STRETCHFLAGS and sm_id == sm.id),
            }
          end
          v:menu(items)
        end,
      })
      y = y + 18 + 3
    end
  end

  -- =========================================================================
  -- 4. TAKE MEDIA SOURCE
  -- =========================================================================
  local src = snap.source
  local src_badge = src and src.type and src.type ~= '' and src.type or nil
  self:draw_header('source', 'Take media source', src_badge, y, cw, pal, true)
  y = y + HEADER_H

  if self.open.source then
    y = y + 3
    local has_s = src ~= nil

    -- Row 1: Source summary line
    if self:in_bounds(y, 15) then
      local summary = 'No media source'
      if has_s then
        local ch = src.channels > 0 and (tostring(src.channels) .. 'ch ') or ''
        local dur = m:format_time(src.length, fmt, false)
        summary = ch .. dur .. (src.filename ~= '' and (' · ' .. src.filename) or '')
      end
      v:text(summary, ix, y, iw, 15, has_s and pal.label or pal.dim, 'main', 0)
    end
    y = y + 16

    -- Row 2: Reverse | Section checkboxes
    do
      local half = math.floor(iw / 2)
      self:draw_checkbox('src_reverse', ix, y, half, 15, 'Reverse', snap.src_reversed, snap.mixed.src_reversed, pal,
        function() m:run_action(snap, ItemModel.CMD.TOGGLE_REVERSE) end,
        not has_s)
      self:draw_checkbox('src_section', ix + half, y, iw - half, 15, 'Section', snap.src_section, snap.mixed.src_section, pal,
        function() m:set_section(snap, not snap.src_section) end,
        not has_s)
      y = y + 16
    end

    -- Row 3: Section Start | Length | Fade (enabled only when Section is checked)
    do
      local sec_on = has_s and snap.src_section == true
      local w3 = math.floor((iw - GAP * 2) / 3)
      local rw3 = iw - w3 * 2 - GAP * 2
      local s_txt = has_s and m:format_time(src.sec_start or 0, fmt, false) or '—'
      local l_txt = has_s and m:format_time(src.sec_len > 0 and src.sec_len or src.length, fmt, false) or '—'
      local f_txt = has_s and ('%.1fms'):format((src.sec_fade or 0) * 1000) or '—'

      self:draw_field('sec_start', ix, y, w3, 16, s_txt, pal, {
        align = 2,
        disabled = not sec_on,
        action = function()
          self:prompt('Section start', 'Start (' .. fmt .. ')', s_txt, function(val)
            local sec = m:parse_time(val, fmt, false)
            if sec and sec >= 0 then m:set_section(snap, true, sec, nil, nil) end
          end)
        end,
      })
      self:draw_field('sec_len', ix + w3 + GAP, y, w3, 16, l_txt, pal, {
        align = 2,
        disabled = not sec_on,
        action = function()
          self:prompt('Section length', 'Length (' .. fmt .. ')', l_txt, function(val)
            local sec = m:parse_time(val, fmt, false)
            if sec and sec > 0.001 then m:set_section(snap, true, nil, sec, nil) end
          end)
        end,
      })
      self:draw_field('sec_fade', ix + (w3 + GAP) * 2, y, rw3, 16, f_txt, pal, {
        align = 2,
        disabled = not sec_on,
        action = function()
          self:prompt('Section fade', 'Fade (ms)', ('%.1f'):format((src.sec_fade or 0) * 1000), function(val)
            local n = tonumber((val:gsub('[mMsS%s]', '')))
            if n and n >= 0 then m:set_section(snap, true, nil, nil, n / 1000) end
          end)
        end,
      })
      y = y + 18
    end

    -- Row 4: Properties... | Choose new file... | Rename file...
    do
      local bw = math.floor((iw - GAP * 2) / 3)
      local bw3 = iw - bw * 2 - GAP * 2
      self:draw_button('src_props', ix, y, bw, 17, 'Props…', pal, {
        disabled = not has_s,
        action = function() m:run_action(snap, ItemModel.CMD.SOURCE_PROPS) end,
      })
      self:draw_button('src_choose', ix + bw + GAP, y, bw, 17, 'New file…', pal, {
        disabled = not has_s,
        action = function() m:choose_new_file(snap); v.redraw = true end,
      })
      self:draw_button('src_rename', ix + (bw + GAP) * 2, y, bw3, 17, 'Rename…', pal, {
        disabled = not (has_s and src.path ~= ''),
        action = function()
          local ok, err = m:rename_source_file(snap)
          if not ok and err then v:note(err) end
          v.redraw = true
        end,
      })
      y = y + 20 + 3
    end
  end

  -- Slim scrollbar when content exceeds capped panel height.
  if max_scroll > 0 then
    local sb_x = W - scrollbar_w + 1
    local thumb_h = math.max(18, math.floor(panel_h * (panel_h / content_h)))
    local thumb_y = math.floor((self.scroll / max_scroll) * (panel_h - thumb_h))
    v:rect(W - scrollbar_w, 0, scrollbar_w, panel_h, pal.field)
    v:rect(sb_x, thumb_y + 1, scrollbar_w - 2, thumb_h - 2, pal.border)
  end

  -- Crisp bottom divider separating Item Properties from the track strip(s) below.
  v:rect(0, panel_h - 1, W, 1, pal.divider)
  return panel_h
end

-- Drag lifecycle for item properties controls (sliders, numeric fields, fade curve boxes).
function M:start_drag(hit, mx, my)
  local d = hit.item_drag
  if not d then return false end
  local copy = { hit = hit, x = mx, y = my, moved = false }
  for k, val in pairs(d) do copy[k] = val end
  self.drag = copy
  -- Sliders jump immediately on click.
  if copy.kind == 'take_vol_slider' or copy.kind == 'take_pan_slider' then
    copy.moved = true
    self:update_drag(mx, my, 0)
  end
  return true
end

function M:update_drag(mx, my, cap)
  local d = self.drag
  if not d then return false end
  if not d.moved then
    if math.abs(mx - d.x) < 3 and math.abs(my - d.y) < 3 then return true end
    d.moved = true
  end
  local fine = ((cap or 0) & 8) ~= 0 and 0.1 or 1
  local m = self.model
  if d.kind == 'take_vol_slider' then
    local norm = clamp((mx - d.slider_x) / math.max(1, d.w), 0, 1)
    local vdb = -48 + norm * 72
    m:set_take_vol(d.snap, gain_from_db(vdb))
  elseif d.kind == 'take_pan_slider' then
    local norm = clamp((mx - d.slider_x) / math.max(1, d.w), 0, 1)
    local pan = norm * 2 - 1
    if math.abs(pan) < 0.03 then pan = 0 end
    m:set_take_value(d.snap, 'D_PAN', pan, 'Just the Strip: Take pan')
  elseif d.kind == 'item_num' then
    local delta = ((mx - d.x) - (my - d.y)) * d.step * fine
    local nv = d.initial + delta
    if d.min ~= nil then nv = math.max(d.min, nv) end
    if d.max ~= nil then nv = math.min(d.max, nv) end
    m:set_item_value(d.snap, d.key, nv, d.label)
  elseif d.kind == 'take_num' then
    local delta = ((mx - d.x) - (my - d.y)) * d.step * fine
    local nv = d.initial + delta
    if d.min ~= nil then nv = math.max(d.min, nv) end
    if d.max ~= nil then nv = math.min(d.max, nv) end
    m:set_take_value(d.snap, d.key, nv, d.label)
  elseif d.kind == 'fade_c1' then
    local nv = clamp(d.initial + (d.y - my) / 50 * fine, -1, 1)
    m:set_fade_curve(d.snap, d.which, nv, nil)
  elseif d.kind == 'fade_c2' then
    local nv = clamp(d.initial + (d.y - my) / 50 * fine, -1, 1)
    m:set_fade_curve(d.snap, d.which, nil, nv)
  end
  self.view.redraw = true
  return true
end

function M:finish_drag()
  local d = self.drag
  self.drag = nil
  if not d then return end
  -- If user clicked without dragging on a numeric/fade box, trigger its click action.
  if not d.moved and d.hit and d.hit.action then
    d.hit.action()
  end
end

function M:handle_wheel(mx, my, wheel)
  if self.panel_h <= 0 or my < 0 or my >= self.panel_h then return false end
  local max_scroll = math.max(0, self.content_h - self.panel_h)
  if max_scroll <= 0 then return false end
  self.scroll = clamp(self.scroll - (wheel > 0 and 24 or -24), 0, max_scroll)
  return true
end

M.palette = palette -- shared compact panel colours for the Notes bands
return M
