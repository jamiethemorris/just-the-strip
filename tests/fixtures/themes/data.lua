-- Fixed synthetic theme contracts. See README.md for provenance and limitations.
local scripts = {
-- 1: 80gray v2.2 Classic.ReaperThemeZip
[=[
set element ?trackcolor_valid luma>=140 [45 45 45] [242 240 236] color
define_parameter p_mcp_diagram_height '.' 16
define_parameter p_mcp_indicator_width '.' 3
mcp_pan_zeroline 851E1E1E
clear mcp.*
set mcp_narrow dw>60 0 1
set row_trackidx_height 16
set row_bottom_height ?mcp_narrow 29 16
set row_top_height ?mcp_narrow 102 43
set mcp_bg_color track_selected==0 [45 45 45] [57 57 57]
set __c + mcp_bg_color - 255@h * p_mcp_tint@h 2.54
set mcp_indicator_color ?p_mcp_indicator_show_recarm ?recarm ?track_selected [242 119 122] [101 42 44] ?track_selected [211 208 200] [38 38 38] ?track_selected [211 208 200] [38 38 38]
declare_custom_rect mcp.custom.rect2
dynamiccolor mcp.trackidx.color "?track_selected [211 208 200] [160 159 147]"
set mcp.label.color [211 208 200]
set mcp.recarm !mcp_narrow + [28 __y 14 14 0 1 0 1] + * ls 1 * rs 1 .
set mcp.volume ?dw !mcp_volume_use_knob [2 row_slider 16 row_slider_height 0 0 0 1] 0 0
set mcp_meter_pos + [20 row_slider 23 row_slider_height 0 0 1 1] * rs 1
set mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [81 81 81] 0
set mcp.meter.readout.color [116 115 105 0 242 240 236 0]
set mcp.meter.rmsreadout.color [242 240 236 0]
set mcp.pan trackpanmode<=4 [2 __y __w 14 0 0 0 0] 0
set mcp.mute !mcp_narrow + [26 __y 18 18 0 0 0 0] + * ls 1 * rs 1 .
set mcp.fx !mcp_narrow + [-5 __y 22 18 0 0 0 0] + * ls 0.5 * rs 0.5 .
set mcp.fxlist.font [1 14 . . . . . 2]
set mcp.fxlist.margin [4 . 4 . . . . .]
set mcp.sendlist.font [1 18 . . . . . 2]
set mcp.sendlist.margin [4 . 4 . . . . .]
front mcp.custom.rect3
set __c [213 208 200]
clear master.mcp.*
set master.mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [81 81 81] 0
set master.mcp.meter.rmsreadout.color [242 240 236 0]
set __c [30 30 30]
set __c + track_bg_color - 255@h * p_tcp_tint@h 2.54
]=],
-- 2: 80gray v2.2 D3.ReaperThemeZip
[=[
set element ?trackcolor_valid luma>=140 [0 0 0] [255 255 255] color
define_parameter p_mcp_diagram_height '.' 16
define_parameter p_mcp_indicator_width '.' 3
mcp_pan_zeroline FF0A0A0A
clear mcp.*
set mcp_narrow dw>60 0 1
set row_trackidx_height 16
set row_bottom_height ?mcp_narrow 29 16
set row_top_height ?mcp_narrow 102 43
set mcp_bg_color track_selected==0 [171 183 183] [206 213 214]
set __c + mcp_bg_color - 255@h * p_mcp_tint@h 2.54
set mcp_indicator_color ?p_mcp_indicator_show_recarm ?recarm ?track_selected [238 92 145] [184 5 0] ?track_selected [222 227 227] [44 60 65] ?track_selected [222 227 227] [44 60 65]
declare_custom_rect mcp.custom.rect2
dynamiccolor mcp.trackidx.color "?track_selected [18 26 29] [18 26 29]"
set mcp.label.color [18 26 29]
set mcp.recarm !mcp_narrow + [28 __y 14 14 0 1 0 1] + * ls 1 * rs 1 .
set mcp.volume ?dw !mcp_volume_use_knob [2 row_slider 16 row_slider_height 0 0 0 1] 0 0
set mcp_meter_pos + [20 row_slider 23 row_slider_height 0 0 1 1] * rs 1
set mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [103 126 132] 0
set mcp.meter.readout.color [255 255 255 0 255 255 255 0]
set mcp.meter.rmsreadout.color [255 255 255 0]
set mcp.pan trackpanmode<=4 [2 __y __w 14 0 0 0 0] 0
set mcp.mute !mcp_narrow + [26 __y 18 18 0 0 0 0] + * ls 1 * rs 1 .
set mcp.fx !mcp_narrow + [-5 __y 22 18 0 0 0 0] + * ls 0.5 * rs 0.5 .
set mcp.fxlist.font [1 14 . . . . . 2]
set mcp.fxlist.margin [4 . 4 . . . . .]
set mcp.sendlist.font [1 18 . . . . . 2]
set mcp.sendlist.margin [4 . 4 . . . . .]
front mcp.custom.rect3
set __c [255 255 255]
clear master.mcp.*
set master.mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [103 126 132] 0
set master.mcp.meter.rmsreadout.color [255 255 255 0]
set __c [31 39 37]
set __c + track_bg_color - 255@h * p_tcp_tint@h 2.54
]=],
-- 3: 80gray v2.2 Everforest Light.ReaperThemeZip
[=[
set element ?trackcolor_valid luma>=140 [0 0 0] [255 255 255] color
define_parameter p_mcp_diagram_height '.' 16
define_parameter p_mcp_indicator_width '.' 3
mcp_pan_zeroline 855C6A72
clear mcp.*
set mcp_narrow dw>60 0 1
set row_trackidx_height 16
set row_bottom_height ?mcp_narrow 29 16
set row_top_height ?mcp_narrow 102 43
set mcp_bg_color track_selected==0 [255 251 239] [240 242 212]
set __c + mcp_bg_color - 255@h * p_mcp_tint@h 2.54
set mcp_indicator_color ?p_mcp_indicator_show_recarm ?recarm ?track_selected [248 85 82] [255 194 187] ?track_selected [141 161 1] [255 251 239] ?track_selected [141 161 1] [255 251 239]
declare_custom_rect mcp.custom.rect2
dynamiccolor mcp.trackidx.color "?track_selected [92 106 114] [147 159 145]"
set mcp.label.color [92 106 114]
set mcp.recarm !mcp_narrow + [28 __y 14 14 0 1 0 1] + * ls 1 * rs 1 .
set mcp.volume ?dw !mcp_volume_use_knob [2 row_slider 16 row_slider_height 0 0 0 1] 0 0
set mcp_meter_pos + [20 row_slider 23 row_slider_height 0 0 1 1] * rs 1
set mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [166 176 160] 0
set mcp.meter.readout.color [147 159 145 0 255 255 255 0]
set mcp.meter.rmsreadout.color [147 159 145 0]
set mcp.pan trackpanmode<=4 [2 __y __w 14 0 0 0 0] 0
set mcp.mute !mcp_narrow + [26 __y 18 18 0 0 0 0] + * ls 1 * rs 1 .
set mcp.fx !mcp_narrow + [-5 __y 22 18 0 0 0 0] + * ls 0.5 * rs 0.5 .
set mcp.fxlist.font [1 14 . . . . . 2]
set mcp.fxlist.margin [4 . 4 . . . . .]
set mcp.sendlist.font [1 18 . . . . . 2]
set mcp.sendlist.margin [4 . 4 . . . . .]
front mcp.custom.rect3
set __c [92 106 114]
clear master.mcp.*
set master.mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [166 176 160] 0
set master.mcp.meter.rmsreadout.color [147 159 145 0]
set __c [190 197 178]
set __c + track_bg_color - 255@h * p_tcp_tint@h 2.54
]=],
-- 4: 80gray v2.2 MP Classic.ReaperThemeZip
[=[
set element ?trackcolor_valid luma>=140 [39 40 34] [253 255 241] color
define_parameter p_mcp_diagram_height '.' 16
define_parameter p_mcp_indicator_width '.' 3
mcp_pan_zeroline FF161613
clear mcp.*
set mcp_narrow dw>60 0 1
set row_trackidx_height 16
set row_bottom_height ?mcp_narrow 29 16
set row_top_height ?mcp_narrow 102 43
set mcp_bg_color track_selected==0 [39 40 34] [49 50 43]
set __c + mcp_bg_color - 255@h * p_mcp_tint@h 2.54
set mcp_indicator_color ?p_mcp_indicator_show_recarm ?recarm ?track_selected [249 38 114] [101 41 54] ?track_selected [253 255 241] [39 40 34] ?track_selected [253 255 241] [39 40 34]
declare_custom_rect mcp.custom.rect2
dynamiccolor mcp.trackidx.color "?track_selected [253 255 241] [110 112 102]"
set mcp.label.color [253 255 241]
set mcp.recarm !mcp_narrow + [28 __y 14 14 0 1 0 1] + * ls 1 * rs 1 .
set mcp.volume ?dw !mcp_volume_use_knob [2 row_slider 16 row_slider_height 0 0 0 1] 0 0
set mcp_meter_pos + [20 row_slider 23 row_slider_height 0 0 1 1] * rs 1
set mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [87 88 79] 0
set mcp.meter.readout.color [145 146 136 0 253 255 241 0]
set mcp.meter.rmsreadout.color [253 255 241 0]
set mcp.pan trackpanmode<=4 [2 __y __w 14 0 0 0 0] 0
set mcp.mute !mcp_narrow + [26 __y 18 18 0 0 0 0] + * ls 1 * rs 1 .
set mcp.fx !mcp_narrow + [-5 __y 22 18 0 0 0 0] + * ls 0.5 * rs 0.5 .
set mcp.fxlist.font [1 14 . . . . . 2]
set mcp.fxlist.margin [4 . 4 . . . . .]
set mcp.sendlist.font [1 18 . . . . . 2]
set mcp.sendlist.margin [4 . 4 . . . . .]
front mcp.custom.rect3
set __c [253 255 241]
clear master.mcp.*
set master.mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [87 88 79] 0
set master.mcp.meter.rmsreadout.color [253 255 241 0]
set __c [22 22 19]
set __c + track_bg_color - 255@h * p_tcp_tint@h 2.54
]=],
-- 5: 80gray v2.2 MP Machine.ReaperThemeZip
[=[
set element ?trackcolor_valid luma>=140 [39 49 54] [242 255 252] color
define_parameter p_mcp_diagram_height '.' 16
define_parameter p_mcp_indicator_width '.' 3
mcp_pan_zeroline FF161B1E
clear mcp.*
set mcp_narrow dw>60 0 1
set row_trackidx_height 16
set row_bottom_height ?mcp_narrow 29 16
set row_top_height ?mcp_narrow 102 43
set mcp_bg_color track_selected==0 [39 49 54] [48 59 64]
set __c + mcp_bg_color - 255@h * p_mcp_tint@h 2.54
set mcp_indicator_color ?p_mcp_indicator_show_recarm ?recarm ?track_selected [255 109 126] [97 73 78] ?track_selected [242 255 252] [39 49 54] ?track_selected [242 255 252] [39 49 54]
declare_custom_rect mcp.custom.rect2
dynamiccolor mcp.trackidx.color "?track_selected [242 255 252] [107 118 120]"
set mcp.label.color [242 255 252]
set mcp.recarm !mcp_narrow + [28 __y 14 14 0 1 0 1] + * ls 1 * rs 1 .
set mcp.volume ?dw !mcp_volume_use_knob [2 row_slider 16 row_slider_height 0 0 0 1] 0 0
set mcp_meter_pos + [20 row_slider 23 row_slider_height 0 0 1 1] * rs 1
set mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [84 95 98] 0
set mcp.meter.readout.color [139 151 152 0 242 255 252 0]
set mcp.meter.rmsreadout.color [242 255 252 0]
set mcp.pan trackpanmode<=4 [2 __y __w 14 0 0 0 0] 0
set mcp.mute !mcp_narrow + [26 __y 18 18 0 0 0 0] + * ls 1 * rs 1 .
set mcp.fx !mcp_narrow + [-5 __y 22 18 0 0 0 0] + * ls 0.5 * rs 0.5 .
set mcp.fxlist.font [1 14 . . . . . 2]
set mcp.fxlist.margin [4 . 4 . . . . .]
set mcp.sendlist.font [1 18 . . . . . 2]
set mcp.sendlist.margin [4 . 4 . . . . .]
front mcp.custom.rect3
set __c [242 255 252]
clear master.mcp.*
set master.mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [84 95 98] 0
set master.mcp.meter.rmsreadout.color [242 255 252 0]
set __c [22 27 30]
set __c + track_bg_color - 255@h * p_tcp_tint@h 2.54
]=],
-- 6: 80gray v2.2 MP Octagon.ReaperThemeZip
[=[
set element ?trackcolor_valid luma>=140 [40 42 58] [234 242 241] color
define_parameter p_mcp_diagram_height '.' 16
define_parameter p_mcp_indicator_width '.' 3
mcp_pan_zeroline FF161821
clear mcp.*
set mcp_narrow dw>60 0 1
set row_trackidx_height 16
set row_bottom_height ?mcp_narrow 29 16
set row_top_height ?mcp_narrow 102 43
set mcp_bg_color track_selected==0 [40 42 58] [49 52 67]
set __c + mcp_bg_color - 255@h * p_mcp_tint@h 2.54
set mcp_indicator_color ?p_mcp_indicator_show_recarm ?recarm ?track_selected [255 101 122] [95 64 80] ?track_selected [234 242 241] [40 42 58] ?track_selected [234 242 241] [40 42 58]
declare_custom_rect mcp.custom.rect2
dynamiccolor mcp.trackidx.color "?track_selected [234 242 241] [105 109 119]"
set mcp.label.color [234 242 241]
set mcp.recarm !mcp_narrow + [28 __y 14 14 0 1 0 1] + * ls 1 * rs 1 .
set mcp.volume ?dw !mcp_volume_use_knob [2 row_slider 16 row_slider_height 0 0 0 1] 0 0
set mcp_meter_pos + [20 row_slider 23 row_slider_height 0 0 1 1] * rs 1
set mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [83 87 99] 0
set mcp.meter.readout.color [136 141 148 0 234 242 241 0]
set mcp.meter.rmsreadout.color [234 242 241 0]
set mcp.pan trackpanmode<=4 [2 __y __w 14 0 0 0 0] 0
set mcp.mute !mcp_narrow + [26 __y 18 18 0 0 0 0] + * ls 1 * rs 1 .
set mcp.fx !mcp_narrow + [-5 __y 22 18 0 0 0 0] + * ls 0.5 * rs 0.5 .
set mcp.fxlist.font [1 14 . . . . . 2]
set mcp.fxlist.margin [4 . 4 . . . . .]
set mcp.sendlist.font [1 18 . . . . . 2]
set mcp.sendlist.margin [4 . 4 . . . . .]
front mcp.custom.rect3
set __c [234 242 241]
clear master.mcp.*
set master.mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [83 87 99] 0
set master.mcp.meter.rmsreadout.color [234 242 241 0]
set __c [22 24 33]
set __c + track_bg_color - 255@h * p_tcp_tint@h 2.54
]=],
-- 7: 80gray v2.2 MP Pro.ReaperThemeZip
[=[
set element ?trackcolor_valid luma>=140 [45 42 46] [252 252 250] color
define_parameter p_mcp_diagram_height '.' 16
define_parameter p_mcp_indicator_width '.' 3
mcp_pan_zeroline FF19181A
clear mcp.*
set mcp_narrow dw>60 0 1
set row_trackidx_height 16
set row_bottom_height ?mcp_narrow 29 16
set row_top_height ?mcp_narrow 102 43
set mcp_bg_color track_selected==0 [45 42 46] [54 52 56]
set __c + mcp_bg_color - 255@h * p_mcp_tint@h 2.54
set mcp_indicator_color ?p_mcp_indicator_show_recarm ?recarm ?track_selected [255 97 136] [105 61 72] ?track_selected [252 252 250] [45 42 46] ?track_selected [252 252 250] [45 42 46]
declare_custom_rect mcp.custom.rect2
dynamiccolor mcp.trackidx.color "?track_selected [252 252 250] [114 112 114]"
set mcp.label.color [252 252 250]
set mcp.recarm !mcp_narrow + [28 __y 14 14 0 1 0 1] + * ls 1 * rs 1 .
set mcp.volume ?dw !mcp_volume_use_knob [2 row_slider 16 row_slider_height 0 0 0 1] 0 0
set mcp_meter_pos + [20 row_slider 23 row_slider_height 0 0 1 1] * rs 1
set mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [91 89 92] 0
set mcp.meter.readout.color [147 146 147 0 252 252 250 0]
set mcp.meter.rmsreadout.color [252 252 250 0]
set mcp.pan trackpanmode<=4 [2 __y __w 14 0 0 0 0] 0
set mcp.mute !mcp_narrow + [26 __y 18 18 0 0 0 0] + * ls 1 * rs 1 .
set mcp.fx !mcp_narrow + [-5 __y 22 18 0 0 0 0] + * ls 0.5 * rs 0.5 .
set mcp.fxlist.font [1 14 . . . . . 2]
set mcp.fxlist.margin [4 . 4 . . . . .]
set mcp.sendlist.font [1 18 . . . . . 2]
set mcp.sendlist.margin [4 . 4 . . . . .]
front mcp.custom.rect3
set __c [252 252 250]
clear master.mcp.*
set master.mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [91 89 92] 0
set master.mcp.meter.rmsreadout.color [252 252 250 0]
set __c [25 24 26]
set __c + track_bg_color - 255@h * p_tcp_tint@h 2.54
]=],
-- 8: 80gray v2.2 MP Ristretto.ReaperThemeZip
[=[
set element ?trackcolor_valid luma>=140 [44 37 37] [255 241 243] color
define_parameter p_mcp_diagram_height '.' 16
define_parameter p_mcp_indicator_width '.' 3
mcp_pan_zeroline FF191515
clear mcp.*
set mcp_narrow dw>60 0 1
set row_trackidx_height 16
set row_bottom_height ?mcp_narrow 29 16
set row_top_height ?mcp_narrow 102 43
set mcp_bg_color track_selected==0 [44 37 37] [54 47 47]
set __c + mcp_bg_color - 255@h * p_mcp_tint@h 2.54
set mcp_indicator_color ?p_mcp_indicator_show_recarm ?recarm ?track_selected [253 104 131] [103 59 64] ?track_selected [255 241 243] [44 37 37] ?track_selected [255 241 243] [44 37 37]
declare_custom_rect mcp.custom.rect2
dynamiccolor mcp.trackidx.color "?track_selected [255 241 243] [114 105 106]"
set mcp.label.color [255 241 243]
set mcp.recarm !mcp_narrow + [28 __y 14 14 0 1 0 1] + * ls 1 * rs 1 .
set mcp.volume ?dw !mcp_volume_use_knob [2 row_slider 16 row_slider_height 0 0 0 1] 0 0
set mcp_meter_pos + [20 row_slider 23 row_slider_height 0 0 1 1] * rs 1
set mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [91 83 83] 0
set mcp.meter.readout.color [148 138 139 0 255 241 243 0]
set mcp.meter.rmsreadout.color [255 241 243 0]
set mcp.pan trackpanmode<=4 [2 __y __w 14 0 0 0 0] 0
set mcp.mute !mcp_narrow + [26 __y 18 18 0 0 0 0] + * ls 1 * rs 1 .
set mcp.fx !mcp_narrow + [-5 __y 22 18 0 0 0 0] + * ls 0.5 * rs 0.5 .
set mcp.fxlist.font [1 14 . . . . . 2]
set mcp.fxlist.margin [4 . 4 . . . . .]
set mcp.sendlist.font [1 18 . . . . . 2]
set mcp.sendlist.margin [4 . 4 . . . . .]
front mcp.custom.rect3
set __c [255 241 243]
clear master.mcp.*
set master.mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [91 83 83] 0
set master.mcp.meter.rmsreadout.color [255 241 243 0]
set __c [25 21 21]
set __c + track_bg_color - 255@h * p_tcp_tint@h 2.54
]=],
-- 9: 80gray v2.2 MP Spectrum.ReaperThemeZip
[=[
set element ?trackcolor_valid luma>=140 [34 34 34] [247 241 255] color
define_parameter p_mcp_diagram_height '.' 16
define_parameter p_mcp_indicator_width '.' 3
mcp_pan_zeroline FF131313
clear mcp.*
set mcp_narrow dw>60 0 1
set row_trackidx_height 16
set row_bottom_height ?mcp_narrow 29 16
set row_top_height ?mcp_narrow 102 43
set mcp_bg_color track_selected==0 [34 34 34] [44 44 45]
set __c + mcp_bg_color - 255@h * p_mcp_tint@h 2.54
set mcp_indicator_color ?p_mcp_indicator_show_recarm ?recarm ?track_selected [252 97 141] [97 56 65] ?track_selected [247 241 255] [34 34 34] ?track_selected [247 241 255] [34 34 34]
declare_custom_rect mcp.custom.rect2
dynamiccolor mcp.trackidx.color "?track_selected [247 241 255] [105 103 108]"
set mcp.label.color [247 241 255]
set mcp.recarm !mcp_narrow + [28 __y 14 14 0 1 0 1] + * ls 1 * rs 1 .
set mcp.volume ?dw !mcp_volume_use_knob [2 row_slider 16 row_slider_height 0 0 0 1] 0 0
set mcp_meter_pos + [20 row_slider 23 row_slider_height 0 0 1 1] * rs 1
set mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [82 80 83] 0
set mcp.meter.readout.color [139 136 143 0 247 241 255 0]
set mcp.meter.rmsreadout.color [247 241 255 0]
set mcp.pan trackpanmode<=4 [2 __y __w 14 0 0 0 0] 0
set mcp.mute !mcp_narrow + [26 __y 18 18 0 0 0 0] + * ls 1 * rs 1 .
set mcp.fx !mcp_narrow + [-5 __y 22 18 0 0 0 0] + * ls 0.5 * rs 0.5 .
set mcp.fxlist.font [1 14 . . . . . 2]
set mcp.fxlist.margin [4 . 4 . . . . .]
set mcp.sendlist.font [1 18 . . . . . 2]
set mcp.sendlist.margin [4 . 4 . . . . .]
front mcp.custom.rect3
set __c [247 241 255]
clear master.mcp.*
set master.mcp.meter.scale.color.unlit.top ?p_mcp_meter_text_in_bg [82 80 83] 0
set master.mcp.meter.rmsreadout.color [247 241 255 0]
set __c [19 19 19]
set __c + track_bg_color - 255@h * p_tcp_tint@h 2.54
]=],
-- 10: CSIX-AE-Narrow-dark.ReaperThemeZip
[=[
mcp_pan_zeroline 88FFFFFF
define_parameter CSIX '.' 1
define_parameter n1 '.' 0
define_parameter n2 '.' 0
define_parameter n3 '.' 0
define_parameter n6 '.' 0
drawMcp 2.0
set master.mcp.volume.label.color [200 255 255]
set master.mcp.meter.rmsreadout.color [153 204 255 255 0 0 0 0]
set master.mcp.meter.scale.color.unlit.top simpleMaster{0}==1 [140 155 180 200 0 0 0 0] ?track_selected [140 155 180 200 0 0 0 0] [0]
set master.mcp.label.color [184 184 184]
macro drawMcp scale
set nchan_offs ?meterExpMode{0} * - tracknch 2 mcp_meterExp_s{0} [0]
set mcp.size + ?narrowMode{0} + * scale [55 371 0 220] * scale !track_selected !mcp_fxembed{0} [0] [0] [0] + * scale [76 371 0 220] * scale !track_selected !mcp_fxembed{0} [0] [0] [0] + + mcp_meterExp_s{0}>0 [nchan_offs{0}] [0] gapmode{0}>=1 * scale [11] [0] ?sidebarMode{0} [extmixer_w_s{0}] [0]
set fx_sec + [sidebar_sec{2} 0 mcp.size{0}] * scale [0 0 0 33]
set pan_sec + [sidebar_sec{2} fx_sec{3} mcp.size{0}] * scale !panLabelsMode{0} h<hide_pan_s{0} [0 0 0 0] [0 0 0 35] [0 0 0 45]
set in_sec !inputSec{0} * scale [mcp.size{0} 0 0 12] + + [sidebar_sec{2} pan_sec{1}] [0 pan_sec{3} mcp.size{0}] * scale h<hide_input_s{0} [0 4 0 30] h<hide_inputFX_s{0} [0 -1 0 46] !labelsMode{0} [0 -1 0 58] [0 -3 0 56]
set bot_sec_height ?mcp_control_align{0} + * scale 47 * mcp_maxfolderdepth{0} mcp_indent_s + * scale 47 * folderdepth mcp_indent_s
set padding * scale stretch_sec_height{0}<padding_reduction_h{0} stretch_sec_height{0}<padding_reduction_h{1} [0 2] [0 3] [0 4]
set mcp.fxlist.font scale{0}==1 [1 16 0 0 0 0 1 4] scale{0}==1.5 [8 24 0 0 0 0 2 6] [11 32 0 0 0 0 2 8]
set mcp.fxlist.margin * scale + [4 0 2] scale{0}>1 os_type{0}==3 [4 0 2] [0] [0]
set mcp.sendlist.font scale{0}==1 [1 16 0 0 0 0 1 4] scale{0}==1.5 [8 24 0 0 0 0 2 6] [11 32 0 0 0 0 2 8]
set mcp.sendlist.margin mcp.fxlist.margin
set mcp.fx + [fx_sec 0 nchan_offs_twothird{0}] * scale ?narrowMode{0} [4 8 28 20] [5 8 37 20]
set mcp.fxbyp + + [mcp.fx mcp.fx nchan_offs_third{0}] [mcp.fx{2}] * scale ?narrowMode{0} [0 0 19 20] [0 0 29 20]
set mcp.pan ?narrowMode{0} h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [4 6 48 9] [4 13 48 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [8 3 19 19] [8 3 19 19] + [nchan_offs_half{0}] * scale !panLabelsMode{0} [15 2 26 26] [15 2 26 26] h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [7 6 63 9] [7 12 63 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [10 2 26 26] [10 2 26 26] + [nchan_offs_half{0}] * scale !panLabelsMode{0} [26 2 26 26] [26 2 26 26]
set mcp.pan.label ?narrowMode{0} !panLabelsMode{0} [0] + [pan_sec mcp.pan] width_visible{0}!=0 width_visible{0}==2 + [nchan_offs_half{0}] * scale [11 -11 35 9] + [nchan_offs_half{0}] h<hide_input_s{0} [0] * scale [1 20 35 10] + [nchan_offs_half{0}] * scale [10 28 35 10] !panLabelsMode{0} [0] + [pan_sec mcp.pan] width_visible{0}!=0 width_visible{0}==2 + [nchan_offs_half{0}] * scale [19 -11 40 9] + [nchan_offs_half{0}] * scale [5 28 35 10] + [nchan_offs_half{0}] * scale [21 28 35 10]
set mcp.pan.label.color val_color_mcp
set mcp.width ?narrowMode{0} h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [4 16 48 9] [4 23 48 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [31 8 19 19] h<hide_input{0} [31 8 19 19] [31 8 19 19] [0] h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [7 16 63 9] [7 22 63 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [43 2 26 26] [43 2 26 26] [0]
set mcp.width.label ?narrowMode{0} h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [0 0 nchan_offs{0}] * scale !panLabelsMode{0} [0] [4 33 48 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [0] h<hide_input{0} [0] [24 33 30 9] [0] h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [0 0 nchan_offs{0}] * scale !panLabelsMode{0} [0] [7 33 63 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [0] [43 31 30 9] [0]
set mcp.width.label.margin [0 0 0 0 0.5]
set mcp.recinput h<hide_input_s{0} [0] + [in_sec in_sec nchan_offs{0}] * scale ?narrowMode{0} width_visible{0}==3 [0] [6 2 43 16] [6 2 65 16]
set mcp.recinput.color ?track_selected [225 225 225] [200 200 200]
set mcp.fxin h<hide_inputFX_s{0} [0] ?narrowMode{0} + [mcp.recinput mcp.recinput] * scale [0 16 30 12] + [mcp.recinput mcp.recinput] * scale [0 16 30 12]
set mcp.custom.46 h<hide_inputFX_s{0} [0] + [mcp.fxin{0} mcp.fxin] * scale [32 0 11 12]
set mcp.custom.47 h<hide_inputFX_s{0} [0] ?mcp_customButton{0}<4 [0] ?mcp_customButton{0}==6 [0] ?mcp_customButton{0} ?narrowMode{0} [0] + [mcp.fxin{0} mcp.fxin] * scale [43 0 11 12]
set mcp.custom.48 h<hide_inputFX_s{0} [0] ?mcp_customButton{0}<4 [0] ?mcp_customButton{0}==6 [0] ?mcp_customButton{0} ?narrowMode{0} [0] + [mcp.fxin{0} mcp.fxin] * scale [54 0 11 12]
set mcp.recmode + + [in_sec in_sec] [0 mcp.fxin{3}] * scale + ?narrowMode{0} [6 16 41 16] [6 16 41 16] ?mcp.fxin{1} [0 2] [0 1]
set mcp.phase + + + [mcp.recmode mcp.recmode] * scale ?narrowMode{0} [29 0 16 17] [29 0 16 17]
set mcp.meter ?narrowMode{0} + + * scale [0 19 26 -22] [stretch_sec stretch_sec nchan_offs{0} stretch_sec] * scale ?labelsMode{0} [4 4 0 -36] [4 -15 0 -17] + [stretch_sec stretch_sec nchan_offs{0} stretch_sec] * scale !labelsMode{0} [4 4 25 -8] [4 23 25 -27]
set mcp.meter.readout.color [188 238 238 255 255 180 255 255]
set mcp.meter.rmsreadout.color [91 210 255 255 0 0 0 0]
set mcp.meter.scale.color.unlit.top !labelsMode{0} [0 0 0 0 0 0 0 0] ?recarm [191 106 20 255 0 0 0 0] [140 155 180 170 0 0 0 0]
set mcp.recarm !recSec{0} [0] + * scale [0 0 36 24] ?narrowMode{0} - + [mcp.meter{2}] [stretch_sec stretch_sec] * scale [3 17 0] + - [stretch_sec stretch_sec] * scale [-19 17] [mcp.meter{2}]
set mcp.recmon !recSec{0} [0] + + [0 padding] [mcp.recarm mcp.recarm] * scale [9 20 21 20]
set mcp.mute + * scale ?recSec{0} [8 44 21 20] [8 20 21 20] ?narrowMode{0} - + [mcp.meter{2}] [stretch_sec stretch_sec] * scale [3 17 2 2] + - [stretch_sec stretch_sec] * scale [-19 17] [mcp.meter{2}]
set mcp.solo + + [0 padding] [mcp.mute mcp.mute] * scale ?narrowMode{0} [0 18 19 18] [0 21 21 20]
set mcp.volume.label ?narrowMode{0} + [stretch_sec stretch_sec mcp.meter{2}] * scale !labelsMode{0} [1 0 0 0] [1 0 0 23] + [stretch_sec stretch_sec mcp.meter{2} mcp.meter{3}] * scale !labelsMode{0} [1 0 22 0] [1 0 22 0]
set mcp.volume.label.color mcp.volume.label{h}>2 ?track_selected [255 255 255] [210 210 210]
set mcp_env_hide_h * scale ?narrowMode{0} [90 90] [126 136]
set mcp.env !envSec{0} [0] ?mcpHideEnv{0}<1 + [0 stretch_sec{3}] + + [mcp.mute stretch_sec] * scale !labelsMode{0} [1 -20 21 14] [1 -30 21 24] ?narrowMode{0} + [mcp.mute{3} 0] * scale [-20 0] [0]
set mcp_io_hide_h * scale ?narrowMode{0} [90] [100]
set mcp.io stretch_sec_height{0}<mcp_io_hide_h{0} [0] + + * scale [0 6] ?narrowMode{0} + + [mcp.meter{2} mcp.meter{3}] [mcp.meter mcp.meter] * scale [-24 -22] [mcp.solo mcp.solo] * scale !labelsMode{0} [-1 23 23 22] [-1 23 23 22]
set mcp.volume ?narrowMode{0} - - + * [1 1 scale 1] mcpFaderSwap{0}>0 [mcp.meter{0} mcp.solo{1} 22 stretch_sec] + [mcp.meter{0} mcp.solo{1} 23 stretch_sec] * scale [1 0] [mcp.meter{2} mcp.mute{3}] * scale - [0 -2 0 84] [0 0 0 hideMode_h{0}] * scale !recSec{0} [1 0 0 -20] [1 0 0 4] + + + * [1 1 scale 1] [mcp.meter{2} mcp.solo{1} 22 stretch_sec] * scale ?labelsMode{0} [4 -9 0 -25] [4 -26 0 -8] [sidebar_sec{2} 0] * scale !recSec{0} [1 4] [1 -20]
set mcp.label.margin + [0 0 0 0 0.5] * scale [4 2 4 7]
set mcp.label.color glb_trackLabelCol{0}==4 [188 212 217] .
set mcp.trackidx.color ?track_selected [255 255 255] [200 200 200]
set mcp.extmixer.mode [1]
set mcp.label.color tcp.label.color
set mcp.pan.fadermode [1]
set fixture_end 0
endmacro
macro trackLabelColor element
set colorBright lumY_sum{0}>64 ?track_selected [1.4 1.4 1.4] [1.2 1.2 1.2] ?track_selected [1.4 1.4 1.4] [1.0 1.0 1.0]
endmacro
]=],
-- 11: CSIX-AE-Narrow-light.ReaperThemeZip
[=[
mcp_pan_zeroline 88FFFFFF
define_parameter CSIX '.' 1
define_parameter n1 '.' 0
define_parameter n2 '.' 900
define_parameter n3 '.' -25
define_parameter n6 '.' 256
drawMcp 2.0
set master.mcp.volume.label.color [200 255 255]
set master.mcp.meter.rmsreadout.color [138 238 255 255 0 0 0 0]
set master.mcp.meter.scale.color.unlit.top simpleMaster{0}==1 [160 175 200 225 0 0 0 0] ?track_selected [160 175 200 225 0 0 0 0] [0]
set master.mcp.label.color [184 184 184]
macro drawMcp scale
set nchan_offs ?meterExpMode{0} * - tracknch 2 mcp_meterExp_s{0} [0]
set mcp.size + ?narrowMode{0} + * scale [55 371 0 220] * scale !track_selected !mcp_fxembed{0} [0] [0] [0] + * scale [76 371 0 220] * scale !track_selected !mcp_fxembed{0} [0] [0] [0] + + mcp_meterExp_s{0}>0 [nchan_offs{0}] [0] gapmode{0}>=1 * scale [11] [0] ?sidebarMode{0} [extmixer_w_s{0}] [0]
set fx_sec + [sidebar_sec{2} 0 mcp.size{0}] * scale [0 0 0 33]
set pan_sec + [sidebar_sec{2} fx_sec{3} mcp.size{0}] * scale !panLabelsMode{0} h<hide_pan_s{0} [0 0 0 0] [0 0 0 35] [0 0 0 45]
set in_sec !inputSec{0} * scale [mcp.size{0} 0 0 12] + + [sidebar_sec{2} pan_sec{1}] [0 pan_sec{3} mcp.size{0}] * scale h<hide_input_s{0} [0 4 0 30] h<hide_inputFX_s{0} [0 -1 0 46] !labelsMode{0} [0 -1 0 58] [0 -3 0 56]
set bot_sec_height ?mcp_control_align{0} + * scale 47 * mcp_maxfolderdepth{0} mcp_indent_s + * scale 47 * folderdepth mcp_indent_s
set padding * scale stretch_sec_height{0}<padding_reduction_h{0} stretch_sec_height{0}<padding_reduction_h{1} [0 2] [0 3] [0 4]
set mcp.fxlist.font scale{0}==1 [1 16 0 0 0 0 1 4] scale{0}==1.5 [8 24 0 0 0 0 2 6] [11 32 0 0 0 0 2 8]
set mcp.fxlist.margin * scale + [4 0 2] scale{0}>1 os_type{0}==3 [4 0 2] [0] [0]
set mcp.sendlist.font scale{0}==1 [1 16 0 0 0 0 1 4] scale{0}==1.5 [8 24 0 0 0 0 2 6] [11 32 0 0 0 0 2 8]
set mcp.sendlist.margin mcp.fxlist.margin
set mcp.fx + [fx_sec 0 nchan_offs_twothird{0}] * scale ?narrowMode{0} [4 8 28 20] [5 8 37 20]
set mcp.fxbyp + + [mcp.fx mcp.fx nchan_offs_third{0}] [mcp.fx{2}] * scale ?narrowMode{0} [0 0 19 20] [0 0 29 20]
set mcp.pan ?narrowMode{0} h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [4 6 48 9] [4 13 48 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [8 3 19 19] [8 3 19 19] + [nchan_offs_half{0}] * scale !panLabelsMode{0} [15 2 26 26] [15 2 26 26] h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [7 6 63 9] [7 12 63 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [10 2 26 26] [10 2 26 26] + [nchan_offs_half{0}] * scale !panLabelsMode{0} [26 2 26 26] [26 2 26 26]
set mcp.pan.label ?narrowMode{0} !panLabelsMode{0} [0] + [pan_sec mcp.pan] width_visible{0}!=0 width_visible{0}==2 + [nchan_offs_half{0}] * scale [11 -11 35 9] + [nchan_offs_half{0}] h<hide_input_s{0} [0] * scale [1 20 35 10] + [nchan_offs_half{0}] * scale [10 28 35 10] !panLabelsMode{0} [0] + [pan_sec mcp.pan] width_visible{0}!=0 width_visible{0}==2 + [nchan_offs_half{0}] * scale [19 -11 40 9] + [nchan_offs_half{0}] * scale [5 28 35 10] + [nchan_offs_half{0}] * scale [21 28 35 10]
set mcp.pan.label.color val_color_mcp
set mcp.width ?narrowMode{0} h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [4 16 48 9] [4 23 48 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [31 8 19 19] h<hide_input{0} [31 8 19 19] [31 8 19 19] [0] h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [7 16 63 9] [7 22 63 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [43 2 26 26] [43 2 26 26] [0]
set mcp.width.label ?narrowMode{0} h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [0 0 nchan_offs{0}] * scale !panLabelsMode{0} [0] [4 33 48 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [0] h<hide_input{0} [0] [24 33 30 9] [0] h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [0 0 nchan_offs{0}] * scale !panLabelsMode{0} [0] [7 33 63 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [0] [43 31 30 9] [0]
set mcp.width.label.margin [0 0 0 0 0.5]
set mcp.recinput h<hide_input_s{0} [0] + [in_sec in_sec nchan_offs{0}] * scale ?narrowMode{0} width_visible{0}==3 [0] [6 2 43 16] [6 2 65 16]
set mcp.recinput.color ?track_selected [225 225 225] [200 200 200]
set mcp.fxin h<hide_inputFX_s{0} [0] ?narrowMode{0} + [mcp.recinput mcp.recinput] * scale [0 16 30 12] + [mcp.recinput mcp.recinput] * scale [0 16 30 12]
set mcp.custom.46 h<hide_inputFX_s{0} [0] + [mcp.fxin{0} mcp.fxin] * scale [32 0 11 12]
set mcp.custom.47 h<hide_inputFX_s{0} [0] ?mcp_customButton{0}<4 [0] ?mcp_customButton{0}==6 [0] ?mcp_customButton{0} ?narrowMode{0} [0] + [mcp.fxin{0} mcp.fxin] * scale [43 0 11 12]
set mcp.custom.48 h<hide_inputFX_s{0} [0] ?mcp_customButton{0}<4 [0] ?mcp_customButton{0}==6 [0] ?mcp_customButton{0} ?narrowMode{0} [0] + [mcp.fxin{0} mcp.fxin] * scale [54 0 11 12]
set mcp.recmode + + [in_sec in_sec] [0 mcp.fxin{3}] * scale + ?narrowMode{0} [6 16 41 16] [6 16 41 16] ?mcp.fxin{1} [0 2] [0 1]
set mcp.phase + + + [mcp.recmode mcp.recmode] * scale ?narrowMode{0} [29 0 16 17] [29 0 16 17]
set mcp.meter ?narrowMode{0} + + * scale [0 19 26 -22] [stretch_sec stretch_sec nchan_offs{0} stretch_sec] * scale ?labelsMode{0} [4 4 0 -36] [4 -12 0 -20] + [stretch_sec stretch_sec nchan_offs{0} stretch_sec] * scale !labelsMode{0} [4 4 25 -8] [4 23 25 -27]
set mcp.meter.readout.color [202 227 255 255 255 180 255 255]
set mcp.meter.rmsreadout.color [127 238 255 255 0 0 0 0]
set mcp.meter.scale.color.unlit.top !labelsMode{0} [0 0 0 0 0 0 0 0] ?recarm [191 106 20 255 0 0 0 0] [160 175 200 225 0 0 0 0]
set mcp.recarm !recSec{0} [0] + * scale [0 0 36 24] ?narrowMode{0} - + [mcp.meter{2}] [stretch_sec stretch_sec] * scale [3 17 0] + - [stretch_sec stretch_sec] * scale [-19 17] [mcp.meter{2}]
set mcp.recmon !recSec{0} [0] + + [0 padding] [mcp.recarm mcp.recarm] * scale [9 20 21 20]
set mcp.mute + * scale ?recSec{0} [8 44 21 20] [8 20 21 20] ?narrowMode{0} - + [mcp.meter{2}] [stretch_sec stretch_sec] * scale [3 17 2 2] + - [stretch_sec stretch_sec] * scale [-19 17] [mcp.meter{2}]
set mcp.solo + + [0 padding] [mcp.mute mcp.mute] * scale ?narrowMode{0} [0 18 19 18] [0 21 21 20]
set mcp.volume.label ?narrowMode{0} + [stretch_sec stretch_sec mcp.meter{2}] * scale !labelsMode{0} [1 0 0 0] [1 0 0 23] + [stretch_sec stretch_sec mcp.meter{2} mcp.meter{3}] * scale !labelsMode{0} [1 0 22 0] [1 0 22 0]
set mcp.volume.label.color mcp.volume.label{h}>2 ?track_selected [255 255 255] [210 210 210]
set mcp_env_hide_h * scale ?narrowMode{0} [90 90] [126 136]
set mcp.env !envSec{0} [0] ?mcpHideEnv{0}<1 + [0 stretch_sec{3}] + + [mcp.mute stretch_sec] * scale !labelsMode{0} [1 -20 21 14] [1 -30 21 24] ?narrowMode{0} + [mcp.mute{3} 0] * scale [-20 0] [0]
set mcp_io_hide_h * scale ?narrowMode{0} [90] [100]
set mcp.io stretch_sec_height{0}<mcp_io_hide_h{0} [0] + + * scale [0 6] ?narrowMode{0} + + [mcp.meter{2} mcp.meter{3}] [mcp.meter mcp.meter] * scale [-24 -22] [mcp.solo mcp.solo] * scale !labelsMode{0} [-1 23 23 22] [-1 23 23 22]
set mcp.volume ?narrowMode{0} - - + * [1 1 scale 1] mcpFaderSwap{0}>0 [mcp.meter{0} mcp.solo{1} 22 stretch_sec] + [mcp.meter{0} mcp.solo{1} 23 stretch_sec] * scale [1 0] [mcp.meter{2} mcp.mute{3}] * scale - [0 -2 0 84] [0 0 0 hideMode_h{0}] * scale !recSec{0} [1 0 0 -20] [1 0 0 4] + + + * [1 1 scale 1] [mcp.meter{2} mcp.solo{1} 22 stretch_sec] * scale ?labelsMode{0} [4 -9 0 -25] [4 -26 0 -8] [sidebar_sec{2} 0] * scale !recSec{0} [1 4] [1 -20]
set mcp.label.margin + [0 0 0 0 0.5] * scale [4 2 4 7]
set mcp.label.color glb_trackLabelCol{0}==4 [188 212 217] .
set mcp.trackidx.color ?track_selected [255 153 0] [38 38 38]
set mcp.extmixer.mode [1]
set mcp.label.color tcp.label.color
set mcp.pan.fadermode [1]
set fixture_end 0
endmacro
macro trackLabelColor element
set colorBright lumY_sum{0}>64 ?track_selected [1.4 1.4 1.4] [1.2 1.2 1.2] ?track_selected [1.4 1.4 1.4] [1.0 1.0 1.0]
endmacro
]=],
-- 12: CSIX-AE-Narrow-slate.ReaperThemeZip
[=[
mcp_pan_zeroline 88FFFFFF
define_parameter CSIX '.' 1
define_parameter n1 '.' 0
define_parameter n2 '.' 0
define_parameter n3 '.' 0
define_parameter n6 '.' 0
drawMcp 2.0
set master.mcp.volume.label.color [220 255 255]
set master.mcp.meter.rmsreadout.color [153 204 255 255 0 0 0 0]
set master.mcp.meter.scale.color.unlit.top simpleMaster{0}==1 [140 155 180 200 0 0 0 0] ?track_selected [140 155 180 200 0 0 0 0] [0]
set master.mcp.label.color [184 184 184]
macro drawMcp scale
set nchan_offs ?meterExpMode{0} * - tracknch 2 mcp_meterExp_s{0} [0]
set mcp.size + ?narrowMode{0} + * scale [55 371 0 220] * scale !track_selected !mcp_fxembed{0} [0] [0] [0] + * scale [76 371 0 220] * scale !track_selected !mcp_fxembed{0} [0] [0] [0] + + mcp_meterExp_s{0}>0 [nchan_offs{0}] [0] gapmode{0}>=1 * scale [11] [0] ?sidebarMode{0} [extmixer_w_s{0}] [0]
set fx_sec + [sidebar_sec{2} 0 mcp.size{0}] * scale [0 0 0 33]
set pan_sec + [sidebar_sec{2} fx_sec{3} mcp.size{0}] * scale !panLabelsMode{0} h<hide_pan_s{0} [0 0 0 0] [0 0 0 35] [0 0 0 45]
set in_sec !inputSec{0} * scale [mcp.size{0} 0 0 12] + + [sidebar_sec{2} pan_sec{1}] [0 pan_sec{3} mcp.size{0}] * scale h<hide_input_s{0} [0 4 0 30] h<hide_inputFX_s{0} [0 -1 0 46] !labelsMode{0} [0 -1 0 58] [0 -3 0 56]
set bot_sec_height ?mcp_control_align{0} + * scale 47 * mcp_maxfolderdepth{0} mcp_indent_s + * scale 47 * folderdepth mcp_indent_s
set padding * scale stretch_sec_height{0}<padding_reduction_h{0} stretch_sec_height{0}<padding_reduction_h{1} [0 2] [0 3] [0 4]
set mcp.fxlist.font scale{0}==1 [1 16 0 0 0 0 1 4] scale{0}==1.5 [8 24 0 0 0 0 2 6] [11 32 0 0 0 0 2 8]
set mcp.fxlist.margin * scale + [4 0 2] scale{0}>1 os_type{0}==3 [4 0 2] [0] [0]
set mcp.sendlist.font scale{0}==1 [1 16 0 0 0 0 1 4] scale{0}==1.5 [8 24 0 0 0 0 2 6] [11 32 0 0 0 0 2 8]
set mcp.sendlist.margin mcp.fxlist.margin
set mcp.fx + [fx_sec 0 nchan_offs_twothird{0}] * scale ?narrowMode{0} [4 8 28 20] [5 8 37 20]
set mcp.fxbyp + + [mcp.fx mcp.fx nchan_offs_third{0}] [mcp.fx{2}] * scale ?narrowMode{0} [0 0 19 20] [0 0 29 20]
set mcp.pan ?narrowMode{0} h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [4 6 48 9] [4 13 48 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [8 3 19 19] [8 3 19 19] + [nchan_offs_half{0}] * scale !panLabelsMode{0} [15 2 26 26] [15 2 26 26] h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [7 6 63 9] [7 12 63 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [10 2 26 26] [10 2 26 26] + [nchan_offs_half{0}] * scale !panLabelsMode{0} [26 2 26 26] [26 2 26 26]
set mcp.pan.label ?narrowMode{0} !panLabelsMode{0} [0] + [pan_sec mcp.pan] width_visible{0}!=0 width_visible{0}==2 + [nchan_offs_half{0}] * scale [11 -11 35 9] + [nchan_offs_half{0}] h<hide_input_s{0} [0] * scale [1 20 35 10] + [nchan_offs_half{0}] * scale [10 28 35 10] !panLabelsMode{0} [0] + [pan_sec mcp.pan] width_visible{0}!=0 width_visible{0}==2 + [nchan_offs_half{0}] * scale [19 -11 40 9] + [nchan_offs_half{0}] * scale [5 28 35 10] + [nchan_offs_half{0}] * scale [21 28 35 10]
set mcp.pan.label.color val_color_mcp
set mcp.width ?narrowMode{0} h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [4 16 48 9] [4 23 48 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [31 8 19 19] h<hide_input{0} [31 8 19 19] [31 8 19 19] [0] h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [7 16 63 9] [7 22 63 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [43 2 26 26] [43 2 26 26] [0]
set mcp.width.label ?narrowMode{0} h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [0 0 nchan_offs{0}] * scale !panLabelsMode{0} [0] [4 33 48 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [0] h<hide_input{0} [0] [24 33 30 9] [0] h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [0 0 nchan_offs{0}] * scale !panLabelsMode{0} [0] [7 33 63 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [0] [43 31 30 9] [0]
set mcp.width.label.margin [0 0 0 0 0.5]
set mcp.recinput h<hide_input_s{0} [0] + [in_sec in_sec nchan_offs{0}] * scale ?narrowMode{0} width_visible{0}==3 [0] [6 2 43 16] [6 2 65 16]
set mcp.recinput.color ?track_selected [225 225 225] [200 200 200]
set mcp.fxin h<hide_inputFX_s{0} [0] ?narrowMode{0} + [mcp.recinput mcp.recinput] * scale [0 16 30 12] + [mcp.recinput mcp.recinput] * scale [0 16 30 12]
set mcp.custom.46 h<hide_inputFX_s{0} [0] + [mcp.fxin{0} mcp.fxin] * scale [32 0 11 12]
set mcp.custom.47 h<hide_inputFX_s{0} [0] ?mcp_customButton{0}<4 [0] ?mcp_customButton{0}==6 [0] ?mcp_customButton{0} ?narrowMode{0} [0] + [mcp.fxin{0} mcp.fxin] * scale [43 0 11 12]
set mcp.custom.48 h<hide_inputFX_s{0} [0] ?mcp_customButton{0}<4 [0] ?mcp_customButton{0}==6 [0] ?mcp_customButton{0} ?narrowMode{0} [0] + [mcp.fxin{0} mcp.fxin] * scale [54 0 11 12]
set mcp.recmode + + [in_sec in_sec] [0 mcp.fxin{3}] * scale + ?narrowMode{0} [6 16 41 16] [6 16 41 16] ?mcp.fxin{1} [0 2] [0 1]
set mcp.phase + + + [mcp.recmode mcp.recmode] * scale ?narrowMode{0} [29 0 16 17] [29 0 16 17]
set mcp.meter ?narrowMode{0} + + * scale [0 19 26 -22] [stretch_sec stretch_sec nchan_offs{0} stretch_sec] * scale ?labelsMode{0} [4 4 0 -36] [4 -15 0 -17] + [stretch_sec stretch_sec nchan_offs{0} stretch_sec] * scale !labelsMode{0} [4 4 25 -8] [4 23 25 -27]
set mcp.meter.readout.color [188 238 238 255 255 180 255 255]
set mcp.meter.rmsreadout.color [91 210 255 255 0 0 0 0]
set mcp.meter.scale.color.unlit.top !labelsMode{0} [0 0 0 0 0 0 0 0] ?recarm [191 106 20 255 0 0 0 0] [140 155 180 170 0 0 0 0]
set mcp.recarm !recSec{0} [0] + * scale [0 0 36 24] ?narrowMode{0} - + [mcp.meter{2}] [stretch_sec stretch_sec] * scale [3 17 0] + - [stretch_sec stretch_sec] * scale [-19 17] [mcp.meter{2}]
set mcp.recmon !recSec{0} [0] + + [0 padding] [mcp.recarm mcp.recarm] * scale [9 20 21 20]
set mcp.mute + * scale ?recSec{0} [8 44 21 20] [8 20 21 20] ?narrowMode{0} - + [mcp.meter{2}] [stretch_sec stretch_sec] * scale [3 17 2 2] + - [stretch_sec stretch_sec] * scale [-19 17] [mcp.meter{2}]
set mcp.solo + + [0 padding] [mcp.mute mcp.mute] * scale ?narrowMode{0} [0 18 19 18] [0 21 21 20]
set mcp.volume.label ?narrowMode{0} + [stretch_sec stretch_sec mcp.meter{2}] * scale !labelsMode{0} [1 0 0 0] [1 0 0 23] + [stretch_sec stretch_sec mcp.meter{2} mcp.meter{3}] * scale !labelsMode{0} [1 0 22 0] [1 0 22 0]
set mcp.volume.label.color mcp.volume.label{h}>2 ?track_selected [255 255 255] [210 210 210]
set mcp_env_hide_h * scale ?narrowMode{0} [90 90] [126 136]
set mcp.env !envSec{0} [0] ?mcpHideEnv{0}<1 + [0 stretch_sec{3}] + + [mcp.mute stretch_sec] * scale !labelsMode{0} [1 -20 21 14] [1 -30 21 24] ?narrowMode{0} + [mcp.mute{3} 0] * scale [-20 0] [0]
set mcp_io_hide_h * scale ?narrowMode{0} [90] [100]
set mcp.io stretch_sec_height{0}<mcp_io_hide_h{0} [0] + + * scale [0 6] ?narrowMode{0} + + [mcp.meter{2} mcp.meter{3}] [mcp.meter mcp.meter] * scale [-24 -22] [mcp.solo mcp.solo] * scale !labelsMode{0} [-1 23 23 22] [-1 23 23 22]
set mcp.volume ?narrowMode{0} - - + * [1 1 scale 1] mcpFaderSwap{0}>0 [mcp.meter{0} mcp.solo{1} 22 stretch_sec] + [mcp.meter{0} mcp.solo{1} 23 stretch_sec] * scale [1 0] [mcp.meter{2} mcp.mute{3}] * scale - [0 -2 0 84] [0 0 0 hideMode_h{0}] * scale !recSec{0} [1 0 0 -20] [1 0 0 4] + + + * [1 1 scale 1] [mcp.meter{2} mcp.solo{1} 22 stretch_sec] * scale ?labelsMode{0} [4 -9 0 -25] [4 -26 0 -8] [sidebar_sec{2} 0] * scale !recSec{0} [1 4] [1 -20]
set mcp.label.margin + [0 0 0 0 0.5] * scale [4 2 4 7]
set mcp.label.color glb_trackLabelCol{0}==4 [188 212 217] .
set mcp.trackidx.color ?track_selected [255 255 255] [200 200 200]
set mcp.extmixer.mode [1]
set mcp.label.color tcp.label.color
set mcp.pan.fadermode [1]
set fixture_end 0
endmacro
macro trackLabelColor element
set colorBright lumY_sum{0}>64 ?track_selected [1.4 1.4 1.4] [1.2 1.2 1.2] ?track_selected [1.4 1.4 1.4] [1.0 1.0 1.0]
endmacro
]=],
-- 13: CSIX-BASIC.ReaperThemeZip
[=[
mcp_pan_zeroline 88FFFFFF
define_parameter CSIX '.' 1
define_parameter n1 '.' 0
define_parameter n2 '.' 0
define_parameter n3 '.' 0
define_parameter n6 '.' 0
drawMcp 2.0
set master.mcp.volume.label.color master.mcp.volume.label{h}>2 [200 255 255] [38 38 38]
set master.mcp.meter.rmsreadout.color [186 180 127 255 0 0 0 0]
set master.mcp.meter.scale.color.unlit.top simpleMaster{0}==1 [140 155 180 170 0 0 0 0] ?track_selected [140 155 180 170 0 0 0 0] [0]
set master.mcp.label.color [184 184 184]
macro drawMcp scale
set mcp.size + ?narrowMode{0} + * scale [55 371 0 220] * scale !track_selected !mcp_fxembed{0} [0] [0] [0] + * scale [76 371 0 220] * scale !track_selected !mcp_fxembed{0} [0] [0] [0] + + mcp_meterExp_s{0}>0 [nchan_offs{0}] [0] gapmode{0}>=1 * scale [11] [0] ?sidebarMode{0} [extmixer_w_s{0}] [0]
set fx_sec + [sidebar_sec{2} 0 mcp.size{0}] * scale [0 0 0 33]
set pan_sec + [sidebar_sec{2} fx_sec{3} mcp.size{0}] * scale !panLabelsMode{0} h<hide_pan_s{0} [0 0 0 0] [0 0 0 36] [0 0 0 45]
set padding * scale stretch_sec_height{0}<padding_reduction_h{0} stretch_sec_height{0}<padding_reduction_h{1} [0 2] [0 3] [0 4]
set mcp.fxlist.font scale{0}==1 [1 16 0 0 0 0 1 4] scale{0}==1.5 [6 24 0 0 0 0 2 6] [11 32 0 0 0 0 2 8]
set mcp.fxlist.margin * scale + [4 0 4] scale{0}>1 os_type{0}==0 [0] [4] [0]
set mcp.sendlist.font scale{0}==1 [1 16 0 0 0 0 1 4] scale{0}==1.5 [6 24 0 0 0 0 2 6] [11 32 0 0 0 0 2 8]
set mcp.sendlist.margin * scale [4 0 6]
set mcp.fx + [fx_sec 0 nchan_offs_twothird{0}] * scale ?narrowMode{0} [4 8 28 20] [5 8 37 20]
set mcp.fxbyp + + [mcp.fx mcp.fx nchan_offs_third{0}] [mcp.fx{2}] * scale ?narrowMode{0} [0 0 19 20] [0 0 29 20]
set mcp.pan ?narrowMode{0} h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [4 6 48 9] [4 13 48 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [8 3 19 19] [8 3 19 19] + [nchan_offs_half{0}] * scale !panLabelsMode{0} [15 2 26 26] [15 2 26 26] h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [7 6 63 9] [7 12 63 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [10 2 26 26] [10 2 26 26] + [nchan_offs_half{0}] * scale !panLabelsMode{0} [26 2 26 26] [26 2 26 26]
set mcp.pan.label.color val_color
set mcp.width ?narrowMode{0} h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [4 16 48 9] [4 23 48 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [31 8 19 19] h<hide_input{0} [31 8 19 19] [31 8 19 19] [0] h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [7 16 63 9] [7 22 63 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [43 2 26 26] [43 2 26 26] [0]
set mcp.width.label.margin + [0 0 0 0 0.5] os_type{0}==1 * scale [0 0] [0]
set mcp.recinput h<hide_input_s{0} [0] + [in_sec in_sec nchan_offs{0}] * scale ?narrowMode{0} width_visible{0}==3 [0] [6 2 43 16] [6 2 65 16]
set mcp.recinput.color ?track_selected [225 225 225] [200 200 200]
set mcp.meter.readout.color !labelsMode{0} [0 0 0 0 0 0 0 0] [100 200 255 255 255 180 255 255]
set mcp.meter.rmsreadout.color !labelsMode{0} [0 0 0 0 0 0 0 0] [230 223 165 255 0 0 0 0]
set mcp.meter.scale.color.unlit.top !labelsMode{0} [0 0 0 0 0 0 0 0] ?recarm [191 106 20 255 0 0 0 0] [140 155 180 170 0 0 0 0]
set mcp.volume.label.color mcp.volume.label{h}>2 ?track_selected [255 255 255] [210 210 210]
set mcp.recarm !recSec{0} [0] + * scale [0 0 36 24] ?narrowMode{0} - + [mcp.meter{2}] [stretch_sec stretch_sec] * scale [3 17 0] + - [stretch_sec stretch_sec] * scale [-19 17] [mcp.meter{2}]
set mcp.recmon !recSec{0} [0] + + [0 padding] [mcp.recarm mcp.recarm] * scale [9 20 21 20]
set mcp.solo + + [0 padding] [mcp.mute mcp.mute] * scale [0 21 21 20]
set mcp.trackidx.color ?track_selected [38 38 38] [200 200 200]
set fixture_end 0
endmacro
macro trackLabelColor element
set element glb_trackLabelCol{0}==0 ?track_selected [235 255 255] [188 212 217] glb_trackLabelCol{0}==1 ?recarm !track_selected [255 128 0] [255 151 0] ?track_selected [235 255 255] [188 212 217] glb_trackLabelCol{0}==2 !track_selected folderstate==1 [102 210 255] [188 212 217] folderstate==1 [102 255 255] [235 255 255]
endmacro
]=],
-- 14: CSIX-DM-Onyx.ReaperThemeZip
[=[
mcp_pan_zeroline 88FFFFFF
define_parameter CSIX '.' 1
define_parameter n1 '.' 0
define_parameter n2 '.' 0
define_parameter n3 '.' 0
define_parameter n6 '.' 0
drawMcp 2.0
set master.mcp.volume.label.color master.mcp.volume.label{h}>2 [200 225 255] [38 38 38]
set master.mcp.meter.rmsreadout.color [230 223 165 255 0 0 0 0]
set master.mcp.meter.scale.color.unlit.top simpleMaster{0}==1 [140 155 180 200 0 0 0 0] ?track_selected [140 155 180 200 0 0 0 0] [0]
set master.mcp.label.color [184 184 184]
macro drawMcp scale
set mcp.size + ?narrowMode{0} + * scale [55 371 0 220] * scale !track_selected !mcp_fxembed{0} [0] [0] [0] + * scale [76 371 0 220] * scale !track_selected !mcp_fxembed{0} [0] [0] [0] + + mcp_meterExp_s{0}>0 [nchan_offs{0}] [0] gapmode{0}>=1 * scale [11] [0] ?sidebarMode{0} [extmixer_w_s{0}] [0]
set fx_sec + [sidebar_sec{2} 0 mcp.size{0}] * scale [0 0 0 33]
set pan_sec + [sidebar_sec{2} fx_sec{3} mcp.size{0}] * scale !panLabelsMode{0} h<hide_pan_s{0} [0 0 0 0] [0 0 0 36] [0 0 0 45]
set padding * scale stretch_sec_height{0}<padding_reduction_h{0} stretch_sec_height{0}<padding_reduction_h{1} [0 2] [0 3] [0 4]
set mcp.fxlist.font scale{0}==1 [1 16 0 0 0 0 1 4] scale{0}==1.5 [8 24 0 0 0 0 2 6] [11 32 0 0 0 0 2 8]
set mcp.fxlist.margin * scale + [4 0 2] scale{0}>1 os_type{0}==3 [4 0 2] [0] [0]
set mcp.sendlist.font scale{0}==1 [1 16 0 0 0 0 1 4] scale{0}==1.5 [8 24 0 0 0 0 2 6] [11 32 0 0 0 0 2 8]
set mcp.sendlist.margin mcp.fxlist.margin
set mcp.fx + [fx_sec 0 nchan_offs_twothird{0}] * scale ?narrowMode{0} [4 8 28 20] [5 8 37 20]
set mcp.fxbyp + + [mcp.fx mcp.fx nchan_offs_third{0}] [mcp.fx{2}] * scale ?narrowMode{0} [0 0 19 20] [0 0 29 20]
set mcp.pan ?narrowMode{0} h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [4 6 48 9] [4 13 48 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [8 3 19 19] [8 3 19 19] + [nchan_offs_half{0}] * scale !panLabelsMode{0} [15 2 26 26] [15 2 26 26] h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [7 6 63 9] [7 12 63 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [10 2 26 26] [10 2 26 26] + [nchan_offs_half{0}] * scale !panLabelsMode{0} [26 2 26 26] [26 2 26 26]
set mcp.pan.label.color val_color
set mcp.width ?narrowMode{0} h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [4 16 48 9] [4 23 48 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [31 8 19 19] h<hide_input{0} [31 8 19 19] [31 8 19 19] [0] h<hide_pan_s{0} [0] + [pan_sec pan_sec] width_visible{0}==2 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [7 16 63 9] [7 22 63 9] width_visible{0}!=0 + [nchan_offs_half{0}] * scale !panLabelsMode{0} [43 2 26 26] [43 2 26 26] [0]
set mcp.width.label.margin [0 0 0 0 0.5]
set mcp.recinput h<hide_input_s{0} [0] + [in_sec in_sec nchan_offs{0}] * scale ?narrowMode{0} width_visible{0}==3 [0] [6 2 43 16] [6 2 65 16]
set mcp.recinput.color ?track_selected [225 225 225] [170 170 170]
set mcp.meter.readout.color !labelsMode{0} [0 0 0 0 0 0 0 0] [0 200 255 255 255 180 255 255]
set mcp.meter.rmsreadout.color !labelsMode{0} [0 0 0 0 0 0 0 0] [230 223 165 255 0 0 0 0]
set mcp.meter.scale.color.unlit.top !labelsMode{0} [0 0 0 0 0 0 0 0] ?recarm [191 106 20 200 0 0 0 0] [140 155 180 200 0 0 0 0]
set mcp.volume.label.color mcp.volume.label{h}>2 ?track_selected [255 255 255] [180 180 180]
set mcp.recarm !recSec{0} [0] + * scale [0 0 36 24] ?narrowMode{0} - + [mcp.meter{2}] [stretch_sec stretch_sec] * scale [3 17 0] + - [stretch_sec stretch_sec] * scale [-19 17] [mcp.meter{2}]
set mcp.recmon !recSec{0} [0] + + [0 padding] [mcp.recarm mcp.recarm] * scale [9 20 21 20]
set mcp.solo + + [0 padding] [mcp.mute mcp.mute] * scale [0 21 21 20]
set mcp.label.margin + [0 0 0 0 0.5] * scale [4 2 4 7]
set mcp.trackidx.color ?track_selected [0 0 0]
set mcp.extmixer.mode [1]
set mcp.label.color ?track_selected [255 126 126 255] [255 100 100 200]
set mcp.pan.fadermode [1]
set fixture_end 0
endmacro
]=],
-- 15: Default_3.0.ReaperTheme
[=[
use_pngs 1
tcp_showborders 0
mcp_showborders 0
tcp_vupeakwidth 2
mcp_vupeakheight 4
mcp_mastervupeakheight 4
mcp_altmeterpos 0
use_overlays 0
transport_showborders 1
tcp_vol_zeroline 85000000
tcp_pan_zeroline 67000000
mcp_vol_zeroline 85000000
mcp_pan_zeroline 67000000
trans_speed_zeroline 99999999
]=],
-- 16: Default_4.0.ReaperTheme
[=[
clear mcp.*
set mcp.size [73 319]
front mcp.width.label mcp.pan.label mcp.recmon mcp.volume.label
set mcp.folder folderstate<0 [66 300 7 18 0 1 0 1] [0 300 18 18 0 1 0 1]
set mcp.label [1 35 70 18 0 0 0 0]
set mcp.label.margin [2 0 2 0 0.5]
set mcp.label.color ?recarm [255 87 87] [184 184 184]
set mcp_column_anchor [48 105]
set mcp.mute + mcp_column_anchor [0 0 17 18 0 0 0 0]
set mcp.solo + mcp_column_anchor [0 21 17 18 0 0 0 0]
set mcp.recmon + mcp_column_anchor h>273 [0 42 17 14 0 0 0 0] [0 42 17 14 0 0 0 0]
set mcp.recmode + mcp_column_anchor h>273 [0 54 17 22 0 0 0 0] [0]
set mcp.env + mcp_column_anchor h>283 [0 79 17 26 0 0 0 0] h>273 [0 79 17 14 0 0 0 0] h>233 [0 59 17 14 0 0 0 0] [0]
set mcp.phase + mcp_column_anchor h>283 [1 108 15 16 0 0 0 0] h>273 [1 96 15 16 0 0 0 0] h>251 [1 76 15 16 0 0 0 0] [0]
set mcp.recarm [41 260 20 33 0 1 0 1]
set mcp.meter.vu.div [2 1]
set mcp.meter h>273 [27 123 12 166 0 0 0 1] [27 112 12 177 0 0 0 1]
set mcp.meter.readout.color [255 255 255 140 255 255 255 200]
set mcp.volume h>273 [9 119 17 173 0 0 0 1] [9 108 17 184 0 0 0 1]
set mcp.volume.label h>273 [7 105 35 14 0 0 0 0] [7 105 35 3 0 0 0 0]
set mcp.volume.label.color [179 179 179]
set mcp.volume.label.margin h>273 [1 5 0 0 0.5] [52 5 53 0 0.5]
set mcp.pan trackpanmode>=4 [6 62 18 18 0 0 0 0] [4 65 30 30 0 0 0 0]
set mcp.pan.color [51 51 51 191 0 0 0 0]
set mcp.pan.label trackpanmode>=4 [24 63 41 16 0 0 0 0] [31 72 34 16 0 0 0 0]
set mcp.pan.label.color [221 224 224]
set mcp.pan.label.margin [0 0 3 0 1]
set mcp.width trackpanmode>=4 [6 82 18 18 0 0 0 0] [0]
set mcp.width.color [255 255 255 225 0 0 0 0]
set mcp.width.label trackpanmode>=4 [24 83 41 16 0 0 0 0] [0]
set mcp.width.label.color [221 224 224]
set mcp.width.label.margin [0 0 3 0 1]
set mcp.io ?recarm [30 18 39 16 0 0 0 0] [30 3 39 31 0 0 0 0]
set mcp.fx [3 17 23 17 0 0 0 0]
set mcp.fxbyp [3 3 23 14 0 0 0 0]
set mcp.fxin ?recarm [30 3 39 14 0 0 0 0] [0]
set mcp.extmixer.mode [0]
set mcp.trackidx [19 300 35 18 0 1 0 1]
set mcp.trackidx.margin [0 3 0 5 0.5]
set mcp.trackidx.color ?recarm [200 0 0] [67 69 69]
Layout 'fixture terminator'
clear master.mcp.*
set master.mcp.size [121 319]
set master.mcp.fx mcp.fx
set master.mcp.fxbyp mcp.fxbyp
set master.mcp.io [30 3 39 16 0 0 0 0]
set master.mcp.mono trackpanmode<5 [8 52 41 16 0 0 0 0] [8 48 41 16 0 0 0 0]
set master.mcp.label [30 22 48 10 0 0 0 0]
set master.mcp.label.margin [0 0 0 0 0]
set master.mcp.label.color mcp.label.color
set master.mcp.mute + master.mcp_column_anchor [0 0 17 18 0 0 0 0]
set master.mcp.solo + master.mcp_column_anchor [0 21 17 18 0 0 0 0]
set master.mcp.env + master.mcp_column_anchor [0 42 17 26 0 0 0 0]
set master.mcp.volume trackpanmode<5 h>273 [10 91 17 219 0 0 0 1] [10 80 17 230 0 0 0 1] h>273 [10 101 17 209 0 0 0 1] [10 90 17 220 0 0 0 1]
set master.mcp.volume.label trackpanmode<5 h>273 [8 79 82 14 0 0 0 0] [8 79 82 3 0 0 0 0] h>273 [8 89 82 14 0 0 0 0] [8 89 82 3 0 0 0 0]
set master.mcp.volume.label.color h>273 mcp.volume.label.color [83 83 83]
set master.mcp.volume.label.margin [1 5 0 0 0.5]
set master.mcp.meter trackpanmode<5 h>273 [30 97 57 210 0 0 0 1] [30 86 57 221 0 0 0 1] h>273 [30 107 57 200 0 0 0 1] [30 96 57 211 0 0 0 1]
set master.mcp.meter.vu.div [6]
set master.mcp.meter.readout.color [255 255 255 220 255 150 150 255]
set master.mcp.pan trackpanmode<5 [52 45 30 30 0 0 0 0] [54 47 18 18 0 0 0 0]
set master.mcp.pan.color mcp.pan.color
set master.mcp.pan.label trackpanmode<5 [79 52 34 16 0 0 0 0] [72 48 41 16 0 0 0 0]
set master.mcp.pan.label.color mcp.pan.label.color
set master.mcp.pan.label.margin mcp.pan.label.margin
set master.mcp.width trackpanmode<5 [0] [54 66 18 18 0 0 0 0]
set master.mcp.width.color mcp.width.color
set master.mcp.width.label trackpanmode<5 [0] [72 67 41 16 0 0 0 0]
set master.mcp.width.label.color mcp.width.label.color
set master.mcp.width.label.margin mcp.width.label.margin
set master.mcp.menubutton [96 261 24 40 0 1 0 1]
Layout 'fixture terminator'
]=],
-- 17: Default_6.0.ReaperThemeZip
[=[
mcp_pan_zeroline 85000000
drawMcp 2.0
set master.mcp.volume.label.color master.mcp.volume.label{h}>2 [100 100 100] [38 38 38]
set master.mcp.meter.rmsreadout.color [255 255 255 255 0 0 0 0]
set master.mcp.meter.scale.color.unlit.top [255 255 255 120 0 0 0 0]
set master.mcp.label.color [184 184 184]
macro drawMcp scale
set fx_sec + [sidebar_sec{2} 0 mcp.size{0}] * scale [0 0 0 33]
set pan_sec + [sidebar_sec{2} fx_sec{3} mcp.size{0}] * scale !panLabelsMode{0} h<hide_pan_s{0} [0 0 0 6] [0 0 0 28] [0 0 0 48]
set padding * scale stretch_sec_height{0}<padding_reduction_h{0} stretch_sec_height{0}<padding_reduction_h{1} [0 2] [0 3] [0 4]
set mcp.fxlist.font scale==1 [1 16 0 0 0 0 1 4] scale==1.5 [6 24 0 0 0 0 2 6] [11 32 0 0 0 0 2 8]
set mcp.fxlist.margin * [scale scale scale scale 1 scale] [4 0 4 0 0.5 14]
set mcp.sendlist.font scale==1 [1 16 0 0 0 0 1 4] scale==1.5 [6 24 0 0 0 0 2 6] [11 32 0 0 0 0 2 8]
set mcp.sendlist.margin * scale [4 0 4 0 0 0 14]
set mcp.fx + [fx_sec 0 nchan_offs_twothird{0}] * scale ?narrowMode{0} [4 7 28 20] [7 7 43 20]
set mcp.fxbyp + + [mcp.fx mcp.fx nchan_offs_third{0}] [mcp.fx{2}] * scale ?narrowMode{0} [0 0 19 20] [0 0 29 20]
set mcp.pan.label.color val_color
set mcp.width.label.margin [0 0 0 0 0.5]
set mcp.recinput.color ?track_selected [225 225 225] [200 200 200]
set mcp.fxin ?narrowMode{0} [0] h<hide_inputFX_s{0} [0] + [mcp.recinput mcp.recinput] + [nchan_offs{0}] * scale [0 16 75 12]
set mcp.meter.readout.color !labelsMode{0} [0 0 0 0 0 0 0 0] [100 100 100 255 255 183 171 255]
set mcp.meter.scale.color.unlit.top !labelsMode{0} [0 0 0 0 0 0 0 0] ?recarm [255 64 0 255 0 0 0 0] [255 255 255 60 0 0 0 0]
set mcp.volume ?narrowMode{0} + - + [stretch_sec stretch_sec] [nchan_offs_half stretch_sec{3}] * scale [-4 21] * scale [0 0 21 21] - + * [1 1 scale 1] [mcp.meter stretch_sec 21 stretch_sec] [mcp.meter{2} mcp.volume.label{3}] [-2 0 0 mcp.volume.label{3}]
set mcp.volume.label.color mcp.volume.label{h}>2 [100 100 100] [38 38 38]
set mcp.recarm + * scale [0 0 36 24] ?narrowMode{0} - + [mcp.meter{2}] [stretch_sec stretch_sec] * scale [-1 17] + - [stretch_sec stretch_sec] * scale [-27 17] [mcp.meter{2}]
set mcp.mute + + [0 padding] [mcp.recmon mcp.recmon] * scale [0 19 21 20]
set mcp.solo + + [0 padding] [mcp.mute mcp.mute] * scale [0 21 21 20]
set mcp.label + + + * scale gapmode{0}==1 !sidebarMode{0} [14 0 -14 27] [13 0 -13 27] gapmode{0}==2 ?narrowMode{0} [0 0 -12 27] [0 0 -14 27] [0 0 0 26] [0 bot_sec mcp.size{0}] ?mcp_control_align{0} * - mcp_maxfolderdepth folderdepth [0 0 0 mcp_indent_s{0}] [0]
set mcp.trackidx.color ?track_selected [50 50 50] .
set fixture_end 0
endmacro
macro trackLabelColor element
set element ?recarm [255 100 0] ?track_selected [255 255 255] ?trackcolor_valid ?TrackLabelCColor{0} luma{0}<120 + custom_col [80 80 80] custom_col [168 172 172] [168 172 172]
endmacro
]=],
-- 18: Default_7.0.ReaperThemeZip
[=[
macro drawMcp thisLayout
mcp_pan_zeroline 85000000
define_parameter textBrightness '.' 100
define_parameter colorTrackLabels '.' 1
define_parameter customColorDepthParam '.' 30
define_parameter selectStrength '.' 25
define_parameter selInvertLabels '.' 1
define_parameter selDot '.' 1
define_parameter tcpBgColR '.' 129
define_parameter mcpDivOpacity '.' 80
define_parameter mcpBgColR '.' 129
define_parameter mcpBgColG '.' 137
define_parameter mcpBgColB '.' 137
clear mcp.*
set mcp.pan.label.color mcpForm{0}==3 * textBrightnessMult{0} mcpMainSecColBrightness{0}<150 [220 220 220] [38 38 38]
set mcp.width.label.margin mcpForm{0}==3 * [Scale Scale Scale Scale 1] [0 2 12 0 1]
mcpFollow mcp.mute 20 20 0 1 3
mcpFollow mcp.solo 20 20 0 1 3
mcpFollow mcp.io 20 mcpIoH{0} 0 0 3
mcpFollow mcp.env 20 mcpEnvH{0} 0 0 3
set mcp.recarm mcpForm{0}==3 + + [mcp.volume mcp.volume] * [0.5 1] [mcp.volume{2} mcp.volume{3}] * Scale [-12 4 24 20]
set mcp.recmon mcpForm{0}==3 + + + [mcp.meter mcp.meter] * Scale [-10 4 20 20] [0 mcp.meter{3}] * 0.5 [mcp.meter{2}]
set mcp.volume.label.color * textBrightnessMult{0} [150 150 150]
set mcp.meter.readout.color !Layout##thisLayout##-mcpMeterReadout{0} [0 0 0 0 0 0 0 0] * textBrightnessMult{0} [100 100 100 255 255 183 171 255]
set mcp.meter.scale.color.unlit.top !showMcpMeterVals{0} [0 0 0 0 0 0 0 0] ?recarm [255 64 0 255 0 0 0 0] + * - textBrightnessMult{0} 1 [0 0 0 100] [255 255 255 60 0 0 0 0]
set mcp.recinput.color * textBrightnessMult{0} [235 235 235]
set mcp.label.color ?recarm [255 80 100] ?trackcolor_valid ?colorTrackLabels cColorTextOnDark * textBrightnessMult{0} [200 200 200] * textBrightnessMult{0} [200 200 200]
set mcp.trackidx.color tcp.trackidx.color
set mcp.fxlist.font + * Scale [1 18 80 80] Scale{0}==1 [0] Scale{0}==1.5 [5] [10]
set mcp.fxlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [3 0 4 6 0.5 0 20 2]
set mcp.sendlist.font + * Scale [1 18 80 80] Scale{0}==1 [0] Scale{0}==1.5 [5] [10]
set mcp.sendlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [2 0 0 0 0 0 0 0 2]
set mcp.custom.mcpSelBox.color + * / selectStrength{0} 100 [0 0 0 0 0 0 0 255] [0 0 0 0 255 255 255]
define_parameter LayoutA-verboseMcp '.' 0
define_parameter LayoutA-mcpMeterReadout '.' 1
define_parameter LayoutA-mcpMeterVals '.' 0
define_parameter LayoutA-mcpMeterValsSel '.' 0
define_parameter LayoutA-mcpMeterValsRecarm '.' 1
define_parameter LayoutA-mcpNormalDarkButtons '.' 1
define_parameter LayoutA-mcpNormalShowSecIn '.' 300
define_parameter LayoutA-mcpNormalShowSecPan '.' 200
define_parameter LayoutA-mcpNormalShowRoute '.' 1
define_parameter LayoutA-mcpNormalShowSecFx '.' 1
define_parameter LayoutA-mcpNormalShowEnv '.' 1
define_parameter LayoutA-mcpNormalShowPhase '.' 1
define_parameter masterMcpMeterVals '.' 1
define_parameter masterMcpBgColR '.' 51
define_parameter masterMcpBgColG '.' 51
define_parameter masterMcpBgColB '.' 51
masterMcpFollow master.mcp.mono 20 masterMcpMonoH{0} 0 1
masterMcpFollow master.mcp.mute 20 20 -2 0
masterMcpFollow master.mcp.solo 20 20 0 1
masterMcpFollow master.mcp.io 20 masterMcpIoH{0} 0 0
masterMcpFollow master.mcp.env 20 masterMcpEnvH{0} 0 0
set master.mcp.volume.label.color * textBrightnessMult{0} [150 150 150]
set master.mcp.meter.scale.color.unlit.top !masterMcpMeterVals{0} [0 0 0 0 0 0 0 0] * textBrightnessMult{0} [255 255 255 120 0 0 0 0]
set master.mcp.meter.rmsreadout.color !masterMcpMeterVals{0} [0 0 0] * textBrightnessMult{0} [42 168 116]
set master.mcp.label.color * textBrightnessMult{0} [220 220 220]
set mcpForm mcpForm{0}==3
set mcp.custom.sectionPan Layout##thisLayout##-mcpNormalShowSecPan
set mcp.custom.sectionTop Layout##thisLayout##-mcpNormalShowRoute
endmacro
]=],
-- 19: Default_7.0_LCS_Flat-Anti-Theme.ReaperThemeZip
[=[
macro drawMcp thisLayout
mcp_pan_zeroline 85000000
define_parameter textBrightness '.' 100
define_parameter colorTrackLabels '.' 1
define_parameter customColorDepthParam '.' 30
define_parameter selectStrength '.' 25
define_parameter selInvertLabels '.' 1
define_parameter selDot '.' 1
define_parameter tcpBgColR '.' 63
define_parameter mcpDivOpacity '.' 80
define_parameter mcpBgColR '.' 63
define_parameter mcpBgColG '.' 63
define_parameter mcpBgColB '.' 63
clear mcp.*
set mcp.pan.label.color mcpForm{0}==3 * textBrightnessMult{0} mcpMainSecColBrightness{0}<150 [220 220 220] [38 38 38]
set mcp.width.label.margin mcpForm{0}==3 * [Scale Scale Scale Scale 1] [0 6 12 0 1]
mcpFollow mcp.mute 20 20 0 1 3
mcpFollow mcp.solo 20 20 0 1 3
mcpFollow mcp.io 20 mcpIoH{0} 0 0 3
mcpFollow mcp.env 20 mcpEnvH{0} 0 0 3
set mcp.recarm mcpForm{0}==3 + + [mcp.volume mcp.volume] * [0.5 1] [mcp.volume{2} mcp.volume{3}] * Scale [-12 4 24 20]
set mcp.recmon mcpForm{0}==3 + + + [mcp.meter mcp.meter] * Scale [-10 4 20 20] [0 mcp.meter{3}] * 0.5 [mcp.meter{2}]
set mcp.volume.label.color * textBrightnessMult{0} [150 150 150]
set mcp.meter.readout.color !Layout##thisLayout##-mcpMeterReadout{0} [0 0 0 0 0 0 0 0] * textBrightnessMult{0} [100 100 100 255 255 183 171 255]
set mcp.meter.scale.color.unlit.top !showMcpMeterVals{0} [0 0 0 0 0 0 0 0] ?recarm [255 64 0 255 0 0 0 0] + * - textBrightnessMult{0} 1 [0 0 0 100] [255 255 255 60 0 0 0 0]
set mcp.recinput.color * textBrightnessMult{0} [200 200 200]
set mcp.label.color ?recarm [255 80 100] ?trackcolor_valid ?colorTrackLabels cColorTextOnDark * textBrightnessMult{0} [200 200 200] * textBrightnessMult{0} [200 200 200]
set mcp.trackidx.color tcp.trackidx.color
set mcp.fxlist.font + * Scale [1 18 80 80] Scale{0}==1 [0] Scale{0}==1.5 [5] [10]
set mcp.fxlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [3 0 4 6 0.5 0 20 2]
set mcp.sendlist.font + * Scale [1 18 80 80] Scale{0}==1 [0] Scale{0}==1.5 [5] [10]
set mcp.sendlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [2 0 0 0 0 0 0 0 2]
set mcp.custom.mcpSelBox.color + * / selectStrength{0} 100 [0 0 0 0 0 0 0 255] [0 0 0 0 255 255 255]
define_parameter LayoutA-verboseMcp '.' 0
define_parameter LayoutA-mcpMeterReadout '.' 1
define_parameter LayoutA-mcpMeterVals '.' 0
define_parameter LayoutA-mcpMeterValsSel '.' 0
define_parameter LayoutA-mcpMeterValsRecarm '.' 1
define_parameter LayoutA-mcpNormalDarkButtons '.' 1
define_parameter LayoutA-mcpNormalShowSecIn '.' 300
define_parameter LayoutA-mcpNormalShowSecPan '.' 200
define_parameter LayoutA-mcpNormalShowRoute '.' 1
define_parameter LayoutA-mcpNormalShowSecFx '.' 1
define_parameter LayoutA-mcpNormalShowEnv '.' 1
define_parameter LayoutA-mcpNormalShowPhase '.' 1
define_parameter masterMcpMeterVals '.' 1
define_parameter masterMcpBgColR '.' 51
define_parameter masterMcpBgColG '.' 51
define_parameter masterMcpBgColB '.' 51
masterMcpFollow master.mcp.mono 20 masterMcpMonoH{0} 0 1
masterMcpFollow master.mcp.mute 20 20 -2 0
masterMcpFollow master.mcp.solo 20 20 0 1
masterMcpFollow master.mcp.io 20 masterMcpIoH{0} 0 0
masterMcpFollow master.mcp.env 20 masterMcpEnvH{0} 0 0
set master.mcp.volume.label.color * textBrightnessMult{0} [150 150 150]
set master.mcp.meter.scale.color.unlit.top !masterMcpMeterVals{0} [0 0 0 0 0 0 0 0] * textBrightnessMult{0} [255 255 255 120 0 0 0 0]
set master.mcp.meter.rmsreadout.color !masterMcpMeterVals{0} [0 0 0] * textBrightnessMult{0} [42 168 116]
set master.mcp.label.color * textBrightnessMult{0} [220 220 220]
set mcpForm mcpForm{0}==3
set mcp.custom.sectionPan Layout##thisLayout##-mcpNormalShowSecPan
set mcp.custom.sectionTop Layout##thisLayout##-mcpNormalShowRoute
endmacro
]=],
-- 20: Default_7.0_WT_TheAntiTheme.ReaperTheme
[=[
macro drawMcp thisLayout
mcp_pan_zeroline 85000000
define_parameter textBrightness '.' 100
define_parameter colorTrackLabels '.' 1
define_parameter customColorDepthParam '.' 30
define_parameter selectStrength '.' 25
define_parameter selInvertLabels '.' 1
define_parameter selDot '.' 1
define_parameter tcpBgColR '.' 63
define_parameter mcpDivOpacity '.' 80
define_parameter mcpBgColR '.' 63
define_parameter mcpBgColG '.' 63
define_parameter mcpBgColB '.' 63
clear mcp.*
set mcp.pan.label.color mcpForm{0}==3 * textBrightnessMult{0} mcpMainSecColBrightness{0}<150 [220 220 220] [38 38 38]
set mcp.width.label.margin mcpForm{0}==3 * [Scale Scale Scale Scale 1] [0 2 12 0 1]
mcpFollow mcp.mute 20 20 0 1 3
mcpFollow mcp.solo 20 20 0 1 3
mcpFollow mcp.io 20 mcpIoH{0} 0 0 3
mcpFollow mcp.env 20 mcpEnvH{0} 0 0 3
set mcp.recarm mcpForm{0}==3 + + [mcp.volume mcp.volume] * [0.5 1] [mcp.volume{2} mcp.volume{3}] * Scale [-12 4 24 20]
set mcp.recmon mcpForm{0}==3 + + + [mcp.meter mcp.meter] * Scale [-10 4 20 20] [0 mcp.meter{3}] * 0.5 [mcp.meter{2}]
set mcp.volume.label.color * textBrightnessMult{0} [150 150 150]
set mcp.meter.readout.color !Layout##thisLayout##-mcpMeterReadout{0} [0 0 0 0 0 0 0 0] * textBrightnessMult{0} [100 100 100 255 255 183 171 255]
set mcp.meter.scale.color.unlit.top !showMcpMeterVals{0} [0 0 0 0 0 0 0 0] ?recarm [255 64 0 255 0 0 0 0] + * - textBrightnessMult{0} 1 [0 0 0 100] [255 255 255 60 0 0 0 0]
set mcp.recinput.color * textBrightnessMult{0} [200 200 200]
set mcp.label.color ?recarm [255 80 100] ?trackcolor_valid ?colorTrackLabels cColorTextOnDark * textBrightnessMult{0} [200 200 200] * textBrightnessMult{0} [200 200 200]
set mcp.trackidx.color tcp.trackidx.color
set mcp.fxlist.font + * Scale [1 18 80 80] Scale{0}==1 [0] Scale{0}==1.5 [5] [10]
set mcp.fxlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [3 0 4 6 0.5 0 20 2]
set mcp.sendlist.font + * Scale [1 18 80 80] Scale{0}==1 [0] Scale{0}==1.5 [5] [10]
set mcp.sendlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [2 0 0 0 0 0 0 0 2]
set mcp.custom.mcpSelBox.color + * / selectStrength{0} 100 [0 0 0 0 0 0 0 255] [0 0 0 0 255 255 255]
define_parameter LayoutA-verboseMcp '.' 0
define_parameter LayoutA-mcpMeterReadout '.' 1
define_parameter LayoutA-mcpMeterVals '.' 0
define_parameter LayoutA-mcpMeterValsSel '.' 0
define_parameter LayoutA-mcpMeterValsRecarm '.' 1
define_parameter LayoutA-mcpNormalDarkButtons '.' 1
define_parameter LayoutA-mcpNormalShowSecIn '.' 300
define_parameter LayoutA-mcpNormalShowSecPan '.' 200
define_parameter LayoutA-mcpNormalShowRoute '.' 1
define_parameter LayoutA-mcpNormalShowSecFx '.' 1
define_parameter LayoutA-mcpNormalShowEnv '.' 1
define_parameter LayoutA-mcpNormalShowPhase '.' 1
define_parameter masterMcpMeterVals '.' 1
define_parameter masterMcpBgColR '.' 51
define_parameter masterMcpBgColG '.' 51
define_parameter masterMcpBgColB '.' 51
masterMcpFollow master.mcp.mono 20 masterMcpMonoH{0} 0 1
masterMcpFollow master.mcp.mute 20 20 -2 0
masterMcpFollow master.mcp.solo 20 20 0 1
masterMcpFollow master.mcp.io 20 masterMcpIoH{0} 0 0
masterMcpFollow master.mcp.env 20 masterMcpEnvH{0} 0 0
set master.mcp.volume.label.color * textBrightnessMult{0} [150 150 150]
set master.mcp.meter.scale.color.unlit.top !masterMcpMeterVals{0} [0 0 0 0 0 0 0 0] * textBrightnessMult{0} [255 255 255 120 0 0 0 0]
set master.mcp.meter.rmsreadout.color !masterMcpMeterVals{0} [0 0 0] * textBrightnessMult{0} [42 168 116]
set master.mcp.label.color * textBrightnessMult{0} [220 220 220]
set mcpForm mcpForm{0}==3
set mcp.custom.sectionPan Layout##thisLayout##-mcpNormalShowSecPan
set mcp.custom.sectionTop Layout##thisLayout##-mcpNormalShowRoute
endmacro
]=],
-- 21: Default_7_Dark_7.ReaperTheme
[=[
macro drawMcp thisLayout
mcp_pan_zeroline 85000000
define_parameter textBrightness '.' 100
define_parameter colorTrackLabels '.' 1
define_parameter customColorDepthParam '.' 30
define_parameter selectStrength '.' 25
define_parameter selInvertLabels '.' 1
define_parameter selDot '.' 1
define_parameter tcpBgColR '.' 129
define_parameter mcpDivOpacity '.' 80
define_parameter mcpBgColR '.' 129
define_parameter mcpBgColG '.' 137
define_parameter mcpBgColB '.' 137
clear mcp.*
set mcp.recinput.color * textBrightnessMult{0} [235 235 235]
set mcp.pan.label.color mcpForm{0}==3 * textBrightnessMult{0} mcpMainSecColBrightness{0}<150 [220 220 220] [38 38 38]
set mcp.width.label.margin mcpForm{0}==3 * [Scale Scale Scale Scale 1] [0 6 12 0 1]
mcpFollow mcp.mute 20 20 0 1 3
mcpFollow mcp.solo 20 20 0 1 3
mcpFollow mcp.io 20 mcpIoH{0} 0 0 3
mcpFollow mcp.env 20 mcpEnvH{0} 0 0 3
set mcp.recarm mcpForm{0}==3 + + [mcp.volume mcp.volume] * [0.5 1] [mcp.volume{2} mcp.volume{3}] * Scale [-12 4 24 20]
set mcp.recmon mcpForm{0}==3 + + + [mcp.meter mcp.meter] * Scale [-10 4 20 20] [0 mcp.meter{3}] * 0.5 [mcp.meter{2}]
set mcp.volume.label.color * textBrightnessMult{0} [150 150 150]
set mcp.meter.readout.color !Layout##thisLayout##-mcpMeterReadout{0} [0 0 0 0 0 0 0 0] * textBrightnessMult{0} [100 100 100 255 255 183 171 255]
set mcp.meter.scale.color.unlit.top !showMcpMeterVals{0} [0 0 0 0 0 0 0 0] ?recarm [255 64 0 255 0 0 0 0] + * - textBrightnessMult{0} 1 [0 0 0 100] [255 255 255 60 0 0 0 0]
set mcp.label.color ?recarm [255 80 100] ?trackcolor_valid ?colorTrackLabels cColorTextOnDark * textBrightnessMult{0} [200 200 200] * textBrightnessMult{0} [200 200 200]
set mcp.trackidx.color tcp.trackidx.color
set mcp.fxlist.font + * Scale [1 18 80 80] Scale{0}==1 [0] Scale{0}==1.5 [5] [10]
set mcp.fxlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [3 0 4 6 0.5 0 20 2]
set mcp.sendlist.font + * Scale [1 18 80 80] Scale{0}==1 [0] Scale{0}==1.5 [5] [10]
set mcp.sendlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [2 0 0 0 0 0 0 0 2]
define_parameter LayoutA-verboseMcp '.' 1
define_parameter LayoutA-mcpMeterReadout '.' 1
define_parameter LayoutA-mcpMeterVals '.' 1
define_parameter LayoutA-mcpMeterValsSel '.' 1
define_parameter LayoutA-mcpMeterValsRecarm '.' 1
define_parameter LayoutA-mcpNormalDarkButtons '.' 1
define_parameter LayoutA-mcpNormalShowSecIn '.' 300
define_parameter LayoutA-mcpNormalShowSecPan '.' 200
define_parameter LayoutA-mcpNormalShowRoute '.' 1
define_parameter LayoutA-mcpNormalShowSecFx '.' 1
define_parameter LayoutA-mcpNormalShowEnv '.' 1
define_parameter LayoutA-mcpNormalShowPhase '.' 1
define_parameter masterMcpMeterVals '.' 1
define_parameter masterMcpBgColR '.' 51
define_parameter masterMcpBgColG '.' 51
define_parameter masterMcpBgColB '.' 51
masterMcpFollow master.mcp.mono 20 masterMcpMonoH{0} 0 1
masterMcpFollow master.mcp.mute 20 20 -2 0
masterMcpFollow master.mcp.solo 20 20 0 1
masterMcpFollow master.mcp.io 20 masterMcpIoH{0} 0 0
masterMcpFollow master.mcp.env 20 masterMcpEnvH{0} 0 0
set master.mcp.volume.label.color * textBrightnessMult{0} [150 150 150]
set master.mcp.meter.scale.color.unlit.top !masterMcpMeterVals{0} [0 0 0 0 0 0 0 0] * textBrightnessMult{0} [255 255 255 120 0 0 0 0]
set master.mcp.meter.rmsreadout.color !masterMcpMeterVals{0} [0 0 0] * textBrightnessMult{0} [42 168 116]
set master.mcp.label.color * textBrightnessMult{0} [220 220 220]
set mcpForm mcpForm{0}==3
set mcp.custom.sectionPan Layout##thisLayout##-mcpNormalShowSecPan
set mcp.custom.sectionTop Layout##thisLayout##-mcpNormalShowRoute
endmacro
]=],
-- 22: Echolot_FTC.ReaperTheme
[=[
define_parameter Echolot_FTC '.' 1
set tcp.label.color ?track_selected [31 31 31 255 230 189 125 255] [0 0 0 0 38 40 41 255]
set mcp.size [102 702]
set mcp.trackidx + [6 672 90 16 0 1 0 1] folder_offs
set mcp.trackidx.color [189 189 193 255 0 0 0 0]
set mcp.label [6 652 90 16 0 1 0 1]
set mcp.label.color tcp.label.color
set mcp.volume.label h<120 [0] [6 630 90 16 0 1 0 1]
set mcp.volume.label.color h<224 [198 203 206 255 38 40 41 200] [198 203 206 255 0 0 0 0]
set mcp.volume h<224 mcp.volume.label [40 477 22 157 0 1 0 1]
set mcp.meter h<80 [0] h<224 [6 6 90 15 0 0 0 0] [67 486 28 129 0 1 0 1]
set mcp.meter.readout.color [152 152 152 255 255 255 255 255]
set mcp.meter.scale.color.unlit.top h>223 [119 119 120 255 15 15 15 1]
set mcp.pan.fadermode [1]
set mcp.pan.label h<138 [0] h<170 trackpanmode<6 [6 613 45 13 0 1 0 1] [6 613 45 13 0 1 0 1] h<224 trackpanmode<6 [6 613 90 13 0 1 0 1] [6 613 45 13 0 1 0 1] h<275 [0] trackpanmode<6 [2 464 98 13 0 1 0 1] [2 464 49 13 0 1 0 1]
set mcp.pan.label.color h<170 [198 203 206 255 38 40 41 200]
set mcp.pan h<170 mcp.pan.label h<224 trackpanmode<6 [34 581 34 34 0 1 0 1] [12 581 34 34 0 1 0 1] h<275 [0] trackpanmode<6 [34 432 34 34 0 1 0 1] [12 432 34 34 0 1 0 1]
set mcp.width.label h<138 [0] h<170 trackpanmode<6 [51 613 45 13 0 1 0 1] [51 613 45 13 0 1 0 1] h<224 trackpanmode<6 [0] [51 613 45 13 0 1 0 1] h<275 [0] trackpanmode<6 [0] [51 464 49 13 0 1 0 1]
set mcp.width.label.margin [0 2 0 0 0.5]
set mcp.width h<170 mcp.width.label h<224 trackpanmode<6 [72 586 24 27 0 1 0 1] [56 581 34 34 0 1 0 1] h<275 [0] trackpanmode<6 [72 437 24 27 0 1 0 1] [56 432 34 34 0 1 0 1]
set mcp.mute h<103 [0] h<224 [5 25 20 20 0 0 0 0] h<300 [0] [5 407 20 20 0 1 0 1]
set mcp.solo h<103 [0] h<224 [29 25 20 20 0 0 0 0] h<300 [0] [29 407 20 20 0 1 0 1]
set mcp.recarm h<194 [0] h<224 [53 49 20 20 0 0 0 0] h<300 [0] [53 407 20 20 0 1 0 1]
set mcp.recmon h<194 [0] h<224 [77 49 20 20 0 0 0 0] h<300 [0] [77 407 20 20 0 1 0 1]
set mcp.phase h<194 [0] h<224 [5 49 20 20 0 0 0 0] h<324 [0] [5 383 20 20 0 1 0 1]
set mcp.env h<194 [0] h<224 [29 49 20 20 0 0 0 0] h<324 [0] [29 383 20 20 0 1 0 1]
set mcp.recmode [0]
set mcp.extmixer.mode [1]
set mcp.extmixer.position [6 20 92 342 0 0 0 1]
set mcp.fx h<358 [0] [86 5 10 10 0 0 0 0]
set mcp.fxbyp h<358 [0] [6 5 10 10 0 0 0 0]
set mcp.io h<343 [0] [86 364 10 10 0 1 0 1]
set col_width / 84 mcp_fx_columns
set mcp.fxlist.font [16 23 col_width{0} 300 0 0 0 0]
set mcp.fxlist.margin [4 0 4 0 0.5]
set mcp.sendlist.font [16 23]
set mcp.sendlist.margin [4 0 2 0 0]
set master.mcp.size + mcp.size [100]
set master.mcp.label.color tcp.label.color
set master.mcp.volume.label h<101 [0] [6 630 90 16 0 1 0 1]
set master.mcp.volume.label.color mcp.volume.label.color
set master.mcp.volume h<224 master.mcp.volume.label [40 477 22 157 0 1 0 1]
set master.mcp.meter [102 5 94 684 0 0 0 1]
set master.mcp.meter.rmsreadout.color mcp.meter.scale.color.lit.bottom
set master.mcp.meter.scale.color.unlit.top mcp.meter.scale.color.unlit.top
set master.mcp.mute h<83 [0] h<224 [5 5 20 20 0 0 0 0] h<300 [0] [5 407 20 20 0 1 0 1]
set master.mcp.solo h<83 [0] h<224 [29 5 20 20 0 0 0 0] h<300 [0] [29 407 20 20 0 1 0 1]
set master.mcp.menubutton h<83 [0] h<224 [77 5 20 20 0 0 0 0] mcp.phase
set master.mcp.mono h<174 [0] h<224 [5 29 20 20 0 0 0 0] mcp.recmon
set master.mcp.env h<174 [0] h<224 [29 29 20 20 0 0 0 0] mcp.recarm
clear mcp.*
]=],
-- 23: Flat Madness CI 5.1.0 Bright.ReaperThemeZip
[=[
mcp_pan_zeroline 85000000
set bright 1
define_parameter dbscales '.' 0
define_parameter mcpdbscales '.' 1
define_parameter mcp_solid_color '.' 3
define_parameter saturnc '.' 120
define_parameter saturnalpha '.' 255
define_parameter tcp_saturn_ident '.' 10
define_parameter saturncmcp '.' 120
define_parameter saturnalphamcp '.' 255
define_parameter tcp_saturn_identmcp '.' 10
define_parameter gloss '.' 1
define_parameter sendlist '.' 1
clear mcp.*
set mcp.extmixer.mode [1]
set mcp.label.color track_selected=1 + solidcolorpress [160 160 160] + solidcolorpress [120 120 120]
macro drawMCP scale fontsize hugestate meterbridge
set mcp_width hideall=1 [0 0] mcp_fxembed>=1 [114 folderincrease 0 mcp_minheight 112 100] tracknch>7 [114 folderincrease 0 mcp_minheight 112 100] tracknch>3 [94 folderincrease 0 mcp_minheight 92 80] hugestate=1 [114 folderincrease 0 mcp_minheight 112 100] [80 folderincrease 0 mcp_minheight 78 66]
set mspwidBP * scale [80 94 114]
set mcp.custom.trackcolor * scale + [0 0 -8 0] mcp_solid_color=3 [3 152 mcp.size{0} 8] [3 148 mcp.size{0} 9]
set mcp.trackidx * scale [0 300 mcp_width{0} 20 0 1 0 1]
set mcp.trackidx.color ?recarm [255 128 64] ?track_selected [255 255 255] [160 160 160]
set labelpoints * scale [78 18]
set mcp.label [0 labelpoints{0} mcp.size{0} labelpoints{1}]
set mcp_column_anchor w=mspwidBP{2} [86 102] w=mspwidBP{1} [66 102] [52 102]
set mcp.mute * scale h<mcp_flipBP{0} + mcp_column_anchor [-14 64 18 20] + mcp_column_anchor [3 64 20 18]
set mcp.solo * scale h<mcp_flipBP{0} + mcp_column_anchor [4 64 18 20] + mcp_column_anchor [3 82 20 18]
set mcp.recmon * scale folderstate=1 recmon_adjust [50 8 22 20]
set mcp.recmode * scale folderstate=1 recmode_adjust [26 8 20 20]
set mcp.recarm * scale folderstate=1 recarm_adjust [8 8 20 20]
set mcp.recinput * scale folderstate=1 + recinput_adjust [0 0 0 0] [8 54 64 20]
set mcp.recinput.color tcp.recinput.color
set mcp.env * scale [8 31 64 20]
set mcp_meter_main h<mcp_flipBP{0} [6 156 30 30 0 0 0 0] w=mspwidBP{2} [5 158 55 122 0 0 0 1] w=mspwidBP{1} [5 158 35 122 0 0 0 1] [5 158 23 122 0 0 0 1]
set mcp.meter * scale + mcp_meter_main [0 10 0 -10]
set mcp.meter.readout.color [ 160 160 160 255 255 255 255 255]
set mcp.meter.scale.color.unlit.top mcpdbscales=1 [100 100 100 120] [0 0 0 0]
set mcpvol_main w=mspwidBP{2} [66 168 19 112 0 0 0 1] w=mspwidBP{1} [46 168 19 112 0 0 0 1] [32 168 19 112 0 0 0 1]
set mcpvol_label_main w=mspwidBP{2} [48 278 32 22 0 1 0 1] w=mspwidBP{1} [28 278 32 22 0 1 0 1] [14 278 32 22 0 1 0 1]
set mcp.volume.label.color h<mcp_flipBP{0} [255 255 255 200] [180 180 180]
set mcp.pan * scale trackpanmode<4 [7 124 20 20] [7 124 68 10]
set mcp.pan.label * scale trackpanmode>3 [0] [29 124 44 20]
set mcp.phase * scale h<mcpphaseBP{0} [0] + mcp_column_anchor [5 150 17 17 0 1 0 1]
set mcp.width.label.margin [0 2*scale 2*scale 0 1]
set mcp.pan.label.color [150 150 150]
set mcp.pan.fadermode [1]
set mixerwidth [6 136 68 10]
set mcp.io * scale h<mcpphaseBP{1} [0] + mcp_column_anchor [3 172 20 22 0 1 0 1]
set mcp.fxbyp * scale [29 102 18 20]
set mcp.fx * scale [7 102 22 20]
set mcp.fxin * scale [46 102 27 20]
set mcp.extmixer.mode [0]
set mcp.fxlist.font [mcpfont1{0} fxlistmcpMRG{0}]
set mcp.fxlist.margin * scale [10 0 5 15 5]
set mcp.sendlist.font [mcpfont1{0} fxlistmcpMRG{0}]
set mcp.sendlist.margin * scale [5 0 5 5 5]
set mcp.recmode [0]
clear master.mcp.*
set master.mcp.extmixer.position * scale [3 20 73 325 0 0 0 1]
set master.mcp.mono * scale [95 220 20 50 0 1 0 1]
set master.mcp.volume.label.color [200 200 200]
set master.mcp.meter.rmsreadout.color [200 200 200 255 255 255 255 255]
set master.mcp.meter.scale.color.unlit.top mcpdbscales=1 [100 100 100 255] [0 0 0 0]
set master.mcp.mute + master_mcp_column_anchor * scale [1 22 20 18]
]=],
-- 24: Flat Madness CI 5.1.0 Dark.ReaperThemeZip
[=[
mcp_pan_zeroline 85000000
set bright 0
define_parameter dbscales '.' 0
define_parameter mcpdbscales '.' 1
define_parameter mcp_solid_color '.' 3
define_parameter saturnc '.' 80
define_parameter saturnalpha '.' 255
define_parameter tcp_saturn_ident '.' 10
define_parameter saturncmcp '.' 80
define_parameter saturnalphamcp '.' 255
define_parameter tcp_saturn_identmcp '.' 10
define_parameter gloss '.' 1
define_parameter sendlist '.' 1
clear mcp.*
set mcp.extmixer.mode [1]
set mcp.label.color track_selected=1 + solidcolorpress [160 160 160] + solidcolorpress [120 120 120]
macro drawMCP scale fontsize hugestate meterbridge
set mcp_width hideall=1 [0 0] mcp_fxembed>=1 [114 folderincrease 0 mcp_minheight 112 100] tracknch>7 [114 folderincrease 0 mcp_minheight 112 100] tracknch>3 [94 folderincrease 0 mcp_minheight 92 80] hugestate=1 [114 folderincrease 0 mcp_minheight 112 100] [80 folderincrease 0 mcp_minheight 78 66]
set mspwidBP * scale [80 94 114]
set mcp.custom.trackcolor * scale + [0 0 -8 0] mcp_solid_color=3 [3 152 mcp.size{0} 8] [3 148 mcp.size{0} 9]
set mcp.trackidx * scale [0 300 mcp_width{0} 20 0 1 0 1]
set mcp.trackidx.color ?recarm [255 128 64] ?track_selected [255 255 255] [160 160 160]
set labelpoints * scale [78 18]
set mcp.label [0 labelpoints{0} mcp.size{0} labelpoints{1}]
set mcp_column_anchor w=mspwidBP{2} [86 102] w=mspwidBP{1} [66 102] [52 102]
set mcp.mute * scale h<mcp_flipBP{0} + mcp_column_anchor [-14 64 18 20] + mcp_column_anchor [3 64 20 18]
set mcp.solo * scale h<mcp_flipBP{0} + mcp_column_anchor [4 64 18 20] + mcp_column_anchor [3 82 20 18]
set mcp.recmon * scale folderstate=1 recmon_adjust [50 8 22 20]
set mcp.recmode * scale folderstate=1 recmode_adjust [26 8 20 20]
set mcp.recarm * scale folderstate=1 recarm_adjust [8 8 20 20]
set mcp.recinput * scale folderstate=1 + recinput_adjust [0 0 0 0] [8 54 64 20]
set mcp.recinput.color tcp.recinput.color
set mcp.env * scale [8 31 64 20]
set mcp_meter_main h<mcp_flipBP{0} [6 156 30 30 0 0 0 0] w=mspwidBP{2} [5 158 55 122 0 0 0 1] w=mspwidBP{1} [5 158 35 122 0 0 0 1] [5 158 23 122 0 0 0 1]
set mcp.meter * scale + mcp_meter_main [0 10 0 -10]
set mcp.meter.readout.color [ 160 160 160 255 255 255 255 255]
set mcp.meter.scale.color.unlit.top mcpdbscales=1 [100 100 100 120] [0 0 0 0]
set mcpvol_main w=mspwidBP{2} [66 168 19 112 0 0 0 1] w=mspwidBP{1} [46 168 19 112 0 0 0 1] [32 168 19 112 0 0 0 1]
set mcpvol_label_main w=mspwidBP{2} [48 278 32 22 0 1 0 1] w=mspwidBP{1} [28 278 32 22 0 1 0 1] [14 278 32 22 0 1 0 1]
set mcp.volume.label.color h<mcp_flipBP{0} [255 255 255 200] [180 180 180]
set mcp.pan * scale trackpanmode<4 [7 124 20 20] [7 124 68 10]
set mcp.pan.label * scale trackpanmode>3 [0] [29 124 44 20]
set mcp.phase * scale h<mcpphaseBP{0} [0] + mcp_column_anchor [5 150 17 17 0 1 0 1]
set mcp.width.label.margin [0 2*scale 2*scale 0 1]
set mcp.pan.label.color [150 150 150]
set mcp.pan.fadermode [1]
set mixerwidth [6 136 68 10]
set mcp.io * scale h<mcpphaseBP{1} [0] + mcp_column_anchor [3 172 20 22 0 1 0 1]
set mcp.fxbyp * scale [29 102 18 20]
set mcp.fx * scale [7 102 22 20]
set mcp.fxin * scale [46 102 27 20]
set mcp.extmixer.mode [0]
set mcp.fxlist.font [mcpfont1{0} fxlistmcpMRG{0}]
set mcp.fxlist.margin * scale [10 0 5 15 5]
set mcp.sendlist.font [mcpfont1{0} fxlistmcpMRG{0}]
set mcp.sendlist.margin * scale [5 0 5 5 5]
set mcp.recmode [0]
clear master.mcp.*
set master.mcp.extmixer.position * scale [3 20 73 325 0 0 0 1]
set master.mcp.mono * scale [95 220 20 50 0 1 0 1]
set master.mcp.volume.label.color [200 200 200]
set master.mcp.meter.rmsreadout.color [200 200 200 255 255 255 255 255]
set master.mcp.meter.scale.color.unlit.top mcpdbscales=1 [100 100 100 255] [0 0 0 0]
set master.mcp.mute + master_mcp_column_anchor * scale [1 22 20 18]
]=],
-- 25: Horizon_Dark_Theme.ReaperTheme
[=[
defp info1 0
defp info2 0
defp typei_point 0
defp typei_master 1
defp typei_folder 0
defp typei_A_1 1
defp typei_A_2 7
defp typei_A_3 5
defp typei_A_4 8
defp typei_A_5 10
defp typei_B 2
defp typei_C 11
defp typei_D 3
defp typei_E 4
defp typei_F 6
defp typei_G 9
defp typei_point1 0
defp typei_point2 0
defp typei_point5 0
defp unrec_point 0
defp unrec_folder 0
defp unrec_A 0
defp unrec_B 1
defp unrec_C 1
defp unrec_D 0
defp unrec_E 1
defp unrec_F 1
defp unrec_G 1
defp unrec_mcp_align 0
defp sidebut 0
defp meterside_point 0
defp meterside_master 1
defp meterside_folder 0
defp meterside_A 0
defp meterside_B 0
defp meterside_C 0
defp meterside_D 1
defp meterside_E 0
defp meterside_F 0
defp meterside_G 0
defp sh_rec 0
defp aligned 0
defp fixed_but 1
defp main_point.2 0
defp r_side_left 0
defp to_fxio_point 0
defp to_fxio_master 1
defp to_fxio_folder 1
defp to_fxio_A 0
defp to_fxio_B 1
defp to_fxio_C 1
defp to_fxio_D 0
defp to_fxio_E 0
defp to_fxio_F 0
defp to_fxio_G 0
defp tcp_values_poing 0
defp tcp_values_master 2
defp tcp_values_folder 1
defp tcp_values_A 0
defp tcp_values_B 1
defp tcp_values_C 1
defp tcp_values_D 2
defp tcp_values_E 2
defp tcp_values_F 2
defp tcp_values_G 2
defp fxoff 0
defp first_fx 1
defp first_io 0
defp first_info1 0
defp first_info2 0
defp fx_column 1
defp send_column 1
defp mcp_aligned 1
defp mcp_ext_free 0
defp mcp_lvol 1
defp mcp_lvol_p 0
defp main_point.4 0
defp mcp_values_parm 1
defp mcp_fxoff 0
defp swap_trans 1
defp adjuster 1
defp gridbox 0
defp buttons_point 0
defp lasttch_env 1
defp lasttch_parm 0
defp btn_info1 0
defp btn_001 0
defp btn_002 1
defp btn_003 0
defp btn_004 1
defp btn_005 2
defp btn_006 2
defp btn_007 1
defp btn_008 1
defp btn_009 3
defp btn_010 4
defp btn_011 3
defp btn_012 3
defp btn_013 4
defp btn_014 0
defp btn_015 3
defp btn_016 0
defp tcp_space_w 2
defp tcp_space_h 2
defp tcp_folder_size 1
defp list_h_size 1
defp ratio_fxio 55
defp tcp_meter_size 1
defp mcp_space_w 2
defp mcp_space_h 2
defp mcp_size_point 0
defp mcp_size_master 94
defp mcp_size_folder 58
defp mcp_size_A 58
defp mcp_size_B 97
defp mcp_size_C 58
defp mcp_size_D 58
defp mcp_size_E 58
defp mcp_size_F 45
defp mcp_size_G 45
defp mcp_folder_size 1
defp mcp_list_h_size 1
defp mcp_ext_size 50
defp notch_space 0
defp trans_space_w 5
defp trans_space_h 2
defp status_size 260
defp select_size 56
defp fadercolor 0
defp panL_color 4
defp panR_color 1
defp width_color 8
defp tcp_bgcolor 1
defp tcp_brightness 1
defp mcp_bgcolor 1
defp mcp_brightness 1
defp debug_info1 0
defp offset_fix 0
defp offset_fix1 5
defp offset_fix2 5
defp offset_fix3 5
defp offset_fix4 5
defp offset_fix5 0
defp nonhidecoll 0
defp track_sel_dis 0
defp dev 0
mcp_pan_zeroline 01000000
def tone0 0 0 0
def tone1 30 30 31
def tone2 37 38 39
def tone3 42 43 44
def tone4 47 48 50
def tone5 52 54 55
def tone6 57 59 60
def tone7 64 68 69
def tone8 76 81 82
def tone9 86 92 93
def tone10 106 113 113
def tone11 129 137 137
def tone12 147 154 154
def tone13 169 173 172
def tone14 195 198 197
def tone15 222 222 222
def color1 180 30 30
def color2 205 80 0
def color3 210 125 0
def color4 220 180 0
def color5 140 195 0
def color6 60 135 60
def color7 20 190 155
def color8 0 180 200
def color9 10 150 230
def color10 0 120 230
def color11 75 75 240
def color12 100 60 240
def color13 120 55 215
def color14 150 30 220
def color15 175 15 175
def color16 190 30 90
clear mcp.*
macro drawMcp scale layout alt
set m_space_w * scale mcp_space_w
set m_space_h * scale mcp_space_h
set mcp.size + * scale folderstate==1 [mcp_size_folder] [mcp_size_A] * 2 [m_space_w]
set idx_size * scale 16
set label_size * scale 20
set top_w * scale 2
set top_h * scale 2
set mcp.trackidx - [0 h w idx_size] + [0 idx_size 1] [0 mcp_start]
set mcp.trackidx.color tcp.trackidx.color
set mcp.label + - - [0 mcp.trackidx w label_size] [0 label_size 1] [0 m_space_h] - [m_space_w] * 2 [0 0 m_space_w]
set mcp.label.color [white]
set top_block - [m_space_w m_space_w w h] + + [0 0 1] * 2 [0 0 m_space_w] + + [0 0 0 idx_size] + [0 0 0 label_size] + [0 0 0 mcp_align] [0 0 0 input_block] + [0 0 0 m_space_w] * 2 [0 0 0 m_space_h]
set mcp_fx_block - + [top_block top_block top_block mcp_list_h] [top_w top_h] * 2 [0 0 top_w]
set extmixer_max + * 2 top_w + * 2 el_size + * 4 mcp_list_h * 5 m_space_h
set extmixer_size - * * 0.01 mcp_ext_size top_block{3} extmixer_max
set extmixer_size extmixer_size<extmixer_min 0 extmixer_size
set mcp_io_block + + + [top_block top_block top_block mcp_list_h] [0 m_space_h] + [0 mcp_fx_block{3}] !mcp_ext_free extmixer_hide>0 [0 extmixer_size] 0 0 - [top_w top_h] * 2 [0 0 top_w]
set pan_wid_block + + [top_block mcp_io_block top_block el_size] + [0 mcp_io_block{3}] [0 m_space_h] - [top_w] * 2 [0 0 top_w]
set mcp_pan_value_block ?mcp_values_parm + + [top_block pan_wid_block top_block mcp_list_h] + [0 pan_wid_block{3}] [0 m_space_h] - [top_w] * 2 [0 0 top_w] 0
set vol_meter_block_size - + + top_block [top_w top_h] + * ?mcp_values_parm 4 3 [0 m_space_h] + * ?mcp_values_parm 3 2 [0 mcp_list_h] + [0 extmixer_block{3}] [0 el_size] + * 2 [0 0 top_w top_h] + * ?mcp_values_parm 5 3 [0 0 0 m_space_h] + * ?mcp_values_parm 4 2 [0 0 0 mcp_list_h] + [0 0 0 extmixer_block{3}] [0 0 0 el_size]
set buttons_block_size + * 3 el_size * 2 m_space_h
set input_block_size * 2 thi_shelf_h_size
set middle_indent + buttons_block_size + input_block_size m_space_h
set top_block - top_block + [0 0 0 middle_indent] [0 0 0 m_space_h]
set hide_vol_met_size + * scale 100 * 2 m_space_h
set hide_one ?unrec_align_t 1 trackidx==0 1 vol_meter_block{3}<hide_vol_met_size 1 0
set hide_one_size + [0 0 0 input_block_size] [0 0 0 m_space_h]
set hide_two ?unrec_align_t 1 trackidx==0 1 vol_meter_block{3}<hide_vol_met_size 1 0
set hide_two_size + [0 0 0 el_size] [0 0 0 m_space_h]
set hide_thi vol_meter_block{3}<hide_vol_met_size 1 0
set vol_value_block ?mcp_values_parm + + [top_block vol_meter_block top_block mcp_list_h] + [0 vol_meter_block{3}] [0 m_space_h] - [top_w] * 2 [0 0 top_w] 0
set mcp.fx mcp_fx_block
set mcp.fxbyp - + [mcp.fx mcp.fx fxbyp_size mcp.fx] [mcp.fx{2}] [fxbyp_size]
set mcp.io mcp_io_block
set mcp.extmixer.position + extmixer_block [-1 1 4 -2]
set mcp.fxlist.font + [mcp_list_font] + [0 mcp_list_h] [0 2]
set mcp.sendlist.font mcp.fxlist.font
set mcp.fxlist.margin + tcp.fxlist.margin [2 0 2]
set mcp.sendlist.margin tcp.sendlist.margin
set mcp.pan ?hide_five 0 ?top_block + [pan_wid_block pan_wid_block] + trackpanmode<=3 + [0 0 el_size el_size] - * 0.5 [pan_wid_block{2}] * 0.5 [el_size] + trackpanmode==5 - + [0 0 el_size el_size] - * 0.5 [pan_wid_block{2}] * 0.5 [el_size] * scale [10] trackpanmode==6 + * scale [0 0 40 10] - * 0.5 [pan_wid_block{2}] * scale [20] 0 0 0 0
set mcp.pan.fadermode [1]
set mcp.width ?hide_five 0 ?top_block + [pan_wid_block pan_wid_block] + trackpanmode==5 + - + [0 0 el_size el_size] - * 0.5 [pan_wid_block{2}] * 0.5 [el_size] * scale [10] [mcp.pan{2}] trackpanmode==6 + * scale [0 10 40 10] - * 0.5 [pan_wid_block{2}] * scale [20] 0 0 0 0
set mcp.pan.label ?hide_all 0 ?mcp_values_parm trackpanmode<=3 mcp_pan_value_block - mcp_pan_value_block * 0.5 [0 0 mcp_pan_value_block] 0 0
set mcp.width.label ?hide_all 0 trackpanmode>=5 + mcp.pan.label [mcp.pan.label{2}] 0
set mcp.width.label.margin tcp.volume.label.margin
set mtl * [1 1 0.5 1] vol_meter_block
set meter_el - mtl [0 0 meter_el_fix]
set mcp.meter ?hide_all 0 + meter_el scale==1 [2 2 -4 -4] scale==1.5 [3 3 -6 -6] [4 4 -8 -8]
set mcp.meter.readout.color [tone10 0 white]
set mcp.meter.scale.color.unlit.top [tone10]
set vol_resize meter_el{3}<=vol_resize_s 1 0
set mcp.volume + + meter_el [meter_el{2}] [meter_el_fix]
set mcp.volume ?hide_all 0 !vol_resize mcp.volume - + [mcp.volume mcp.volume el_size el_size] * 0.5 [mcp.volume{2} mcp.volume{3}] * 0.5 [el_size el_size]
set volume_borders - - + + mcp.volume [2] [0 volume_spaces] [0 0 3] * 2 [0 0 0 volume_spaces]
set volume_top_side - volume_borders * 0.719 [0 0 0 volume_borders]
set volume_down_side - + volume_borders [0 volume_top_side{3}] [0 0 0 volume_top_side]
set mcp.volumebgline.custom - + [volume_borders volume_borders 2 volume_borders] * 0.5 [volume_borders{2}] [1]
set mcp.volume.label.color tcp.volume.label.color
set mcp.pan.label.color tcp.volume.label.color
set input_block !hide_one + [top_block top_block top_block] + [0 top_block{3}] + [0 m_space_h] [0 0 0 input_block_size] 0
set buttons_block_w * 2 el_size_m
set buttons_block + + [top_block top_block] + [0 0 buttons_block_w] + + [0 top_block{3}] trackidx==0 0 ?hide_one 0 [0 input_block_size] + * ?hide_one 1 2 [0 m_space_h] [0 0 0 buttons_block_size] - * 0.5 [top_block{2}] + * 0.5 [buttons_block_w] [2]
set mcp.mute ?hide_all 0 + [buttons_block buttons_block el_size_m el_size] - [0 buttons_block{3}] [0 el_size]
set mcp.solo ?hide_all 0 + [mcp.mute mcp.mute el_size_m el_size] [mcp.mute{2}]
set mcp.recarm ?unrec 0 !hide_two - [buttons_block mcp.mute el_size_m el_size] + [0 mcp.mute{3}] [0 m_space_h] 0
set mcp.recmon ?unrec 0 !hide_two + [mcp.recarm mcp.recarm el_size_m el_size] [mcp.recarm{2}] 0
set mcp.phase !hide_thi - [buttons_block mcp.mute el_size el_size] !hide_two + * 2 [0 mcp.mute{3}] * 2 [0 m_space_h] + [0 mcp.mute{3}] [0 m_space_h] 0
set mcp.env !hide_thi + [mcp.phase mcp.phase el_size el_size] + [mcp.phase{2}] * scale [2] 0
set mcp.recinput ?unrec 0 !hide_one [input_block input_block input_block input_block] 0
set mcp.recinput.color tcp.recinput.color
set mcp.fxin ?unrec 0 !hide_one + + [input_block mcp.recinput 0 thi_shelf_h_size] * scale [0 0 12] [0 thi_shelf_h_size{3}] 0
set mcp.recmode ?unrec 0 !hide_one - + [mcp.fxin mcp.fxin input_block thi_shelf_h_size] - [mcp.fxin{2}] * scale [2 0 -2] [0 0 mcp.fxin{2}] 0
clear master.mcp.*
macro drawMasterMcp scale
set master.mcp.size + * scale [mcp_size_master] * 2 [m_space_w]
set master.mcp.mute mcp.mute
set master.mcp.mono mcp.phase
set master.mcp.io mcp_io_block
set master.mcp.meter mcp.meter
set master.mcp.meter.rmsreadout.color mcp.meter.readout.color
set master.mcp.meter.scale.color.unlit.top mcp.meter.scale.color.unlit.top
set master.mcp.volume.label.color mcp.volume.label.color
drawMcp 2.0 A 1
drawMasterMcp 2.0
drawMcp 2.0 A 2
drawMcp 2.0 A 3
drawMcp 2.0 A 4
drawMcp 2.0 A 5
drawMcp 2.0 B 1
drawMcp 2.0 C 1
drawMcp 2.0 D 1
drawMcp 2.0 E 1
drawMcp 2.0 F 1
drawMcp 2.0 G 1
]=],
-- 26: Imperial_LCS-mod-dark_v3.ReaperTheme
[=[
clear mcp.*
set mcp.size [70 874]
set mcp.meter tracknch<3 [11 7 50 100 0 0 0 0] [2 7 42 100 0 0 0 0]
set mcp.meter.vu.div tracknch<3 [10 0] [1 -1]
set mcp.meter.readout.color [255 255 255 150 250 150 150 255]
set mcp.recinput [7 273 53 9 0 1 0 01]
set mcp.recinput.color ?recarm [255 160 72] [78 91 102]
set mcp.env [15 159 40 12 0 0 0 0]
set mcp.io [5 137 18 23 0 0 0 0]
set mcp.fxin [52 133 15 15 0 0 0 0]
set mcp.fx [2 174 21 24 0 0 0 0]
set mcp.fxbyp [49 176 18 23 0 0 0 0]
set mcp.extmixer.mode [1]
set mcp.extmixer.position [4 215 60 52 0 0 1 1]
set mcp.pan trackpanmode<4 [17 383 36 36 0 1 0 1] trackpanmode==6 [6 388 27 27 0 1 0 1] [6 385 58 12 0 1 0 1]
set mcp.pan.color [204 204 204 255]
set mcp.pan.label trackpanmode<4 [16 430 38 10 0 1 0 1] trackpanmode==6 [5 427 27 10 0 1 0 1] [6 403 27 10 0 1 0 1]
set mcp.pan.label.color [108 118 123]
set mcp.pan.label.margin [0 0 0 0 0.5]
set mcp.width trackpanmode==5 [6 420 58 12 0 1 0 1] trackpanmode==6 [37 388 27 27 0 1 0 1] [0]
set mcp.width.color [204 204 204 255]
set mcp.width.label trackpanmode==5 [37 403 27 10 0 1 0 1] trackpanmode==6 [37 427 27 10 0 1 0 1] [0]
set mcp.width.label.color [108 118 123]
set mcp.recarm [30 303 34 22 0 1 0 1]
set mcp.recmon [8 304 14 14 0 1 0 1
set mcp.recmode [24 342 22 21 0 1 0 1]
set mcp.phase [46 454 14 14 0 1 0 1]
set mcp.mute [5 507 24 24 0 1 0 1]
set mcp.solo [40 507 24 24 0 1 0 1]
set mcp.volume [20 556 30 306 0 1 0 1]
set mcp.volume.label [14 543 36 7 0 1 0 1]
set mcp.volume.label.margin [0 0 0 0 1]
set mcp.volume.label.color [150 170 184]
set mcp.trackidx [17 457 20 10 0 1 0 1]
set mcp.trackidx.margin [0 0 0 0 0.5]
set mcp.trackidx.color ?recarm [200 0 0] [215 215 215]
set mcp.label [-1 475 71 20 0 1 0 1]
set mcp.label.margin [3 1 3 1 0.5]
set mcp.label.color [30 30 30]
set mcp.folder [50 847 21 24 0 1 0 1]
Layout 'fixture terminator'
clear master.mcp.*
set master.mcp.size [118 874]
set master.mcp.meter [20 21 78 131 0 0 0 0]
set master.mcp.meter.vu.div [12 0]
set master.mcp.meter.readout.color [255 255 255 150 250 150 150 255]
set master.mcp.volume.label [56 158 36 7 0 0 0 0]
set master.mcp.volume.label.margin [0 0 0 0 0]
set master.mcp.volume.label.color [80 100 117]
set master.mcp.env [35 183 50 12 0 0 0 0]
set master.mcp.fx [18 211 21 24 0 0 0 0]
set master.mcp.fxbyp [79 213 18 23 0 0 0 0]
set master.mcp.io [88 359 18 23 0 1 0 1]
set master.mcp.pan trackpanmode<=4 [40 408 36 36 0 1 0 1] [40 408 36 36 0 1 0 1]
set master.mcp.pan.color trackpanmode<=4 [204 204 204 255] [218 118 123 255]
set master.mcp.pan.label [42 457 32 10 0 1 0 1]
set master.mcp.pan.label.color trackpanmode<=4 [108 118 123] [218 118 123]
set master.mcp.pan.label.margin [0 0 0 0 0.5]
set master.mcp.width trackpanmode<=4 [0] [0]
set master.mcp.label [7 475 102 20 0 1 0 1]
set master.mcp.label.margin [3 1 3 1 0.5]
set master.mcp.label.color [30 30 30]
set master.mcp.mute [14 508 35 33 0 1 0 1]
set master.mcp.mono [64 506 42 56 0 1 0 1]
set master.mcp.menubutton [76 603 26 32 0 1 0 1]
set master.mcp.volume [25 556 30 306 0 1 0 1]
set master.mcp.extmixer.mode [1]
set master.mcp.extmixer.position [14 253 89 102 0 0 0 1]
Layout 'fixture terminator'
]=],
-- 27: Instrument_6_MTL.ReaperThemeZip
[=[
mcp_pan_zeroline 0000
clear mcp.*
set mcp.extmixer.mode [0]
set mcp.fxlist.font [-1 19]
set mcp.fxlist.margin [3 0 3 0 0.5]
set mcp.sendlist.font [-1 19]
set mcp.sendlist.margin [4 0 8 0 0]
set mcp.label.color ?recarm [0] [0]
set mcp.trackidx.color [40 40 40]
set mcp.meter.readout.color [153 153 153 255 255 255 255 255]
set mcp.meter.scale.color.unlit.top ?recarm [153 113 76] [102 102 102]
set mcp.volume.label.color [204 204 204]
set mcp.recinput.color ?recarm [255 102 102] [140 140 140]
set mcp.pan.label.color [182 182 182]
set mcp.width.label.margin [2 0 2 0 0.5]
set mcp.volume.fadermode [1]
set mcp.extmixer.mode [1]
set mcp.sendlist.margin [4 0 2 0 0]
clear master.mcp.*
set master.mcp.label.color mcp.label.color
set master.mcp.meter.rmsreadout.color [255 255 255]
set master.mcp.meter.scale.color.unlit.top [102 102 102]
set master.mcp.volume.label.color mcp.volume.label.color
set master.mcp.mute mcp.mute
]=],
-- 28: LCS_Flat-7.ReaperThemeZip
[=[
macro drawMcp thisLayout
mcp_pan_zeroline 85000000
define_parameter textBrightness '.' 100
define_parameter colorTrackLabels '.' 1
define_parameter customColorDepthParam '.' 100
define_parameter selectStrength '.' 25
define_parameter selInvertLabels '.' 1
define_parameter selDot '.' 1
define_parameter tcpBgColR '.' 84
define_parameter mcpDivOpacity '.' 80
define_parameter mcpBgColR '.' 84
define_parameter mcpBgColG '.' 84
define_parameter mcpBgColB '.' 84
clear mcp.*
set mcp.recinput.color * textBrightnessMult{0} [235 235 235]
set mcp.pan.label.color mcpForm{0}==3 * textBrightnessMult{0} mcpMainSecColBrightness{0}<150 [220 220 220] [38 38 38]
set mcp.width.label.margin mcpForm{0}==3 * [Scale Scale Scale Scale 1] [0 6 12 0 1]
mcpFollow mcp.mute 20 20 0 1 3
mcpFollow mcp.solo 20 20 0 1 3
mcpFollow mcp.io 20 mcpIoH{0} 0 0 3
mcpFollow mcp.env 20 mcpEnvH{0} 0 0 3
set mcp.recarm mcpForm{0}==3 + + [mcp.volume mcp.volume] * [0.5 1] [mcp.volume{2} mcp.volume{3}] * Scale [-12 4 24 20]
set mcp.recmon mcpForm{0}==3 + + + [mcp.meter mcp.meter] * Scale [-10 4 20 20] [0 mcp.meter{3}] * 0.5 [mcp.meter{2}]
set mcp.volume.label.color * textBrightnessMult{0} [150 150 150]
set mcp.meter.readout.color !Layout##thisLayout##-mcpMeterReadout{0} [0 0 0 0 0 0 0 0] * textBrightnessMult{0} [100 100 100 255 255 183 171 255]
set mcp.meter.scale.color.unlit.top !showMcpMeterVals{0} [0 0 0 0 0 0 0 0] ?recarm [255 64 0 255 0 0 0 0] + * - textBrightnessMult{0} 1 [0 0 0 100] [255 255 255 60 0 0 0 0]
set mcp.label.color ?recarm [255 80 100] ?trackcolor_valid ?colorTrackLabels cColorTextOnDark * textBrightnessMult{0} [200 200 200] * textBrightnessMult{0} [200 200 200]
set mcp.trackidx.color tcp.trackidx.color
set mcp.fxlist.font + * Scale [1 18 80 80] Scale{0}==1 [0] Scale{0}==1.5 [5] [10]
set mcp.fxlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [3 0 4 6 0.5 0 20 2]
set mcp.sendlist.font + * Scale [1 18 80 80] Scale{0}==1 [0] Scale{0}==1.5 [5] [10]
set mcp.sendlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [2 0 0 0 0 0 0 0 2]
set mcp.custom.mcpSelBox.color + * / selectStrength{0} 100 [0 0 0 0 0 0 0 255] [0 0 0 0 255 255 255]
define_parameter LayoutA-verboseMcp '.' 0
define_parameter LayoutA-mcpMeterReadout '.' 1
define_parameter LayoutA-mcpMeterVals '.' 0
define_parameter LayoutA-mcpMeterValsSel '.' 0
define_parameter LayoutA-mcpMeterValsRecarm '.' 1
define_parameter LayoutA-mcpNormalDarkButtons '.' 1
define_parameter LayoutA-mcpNormalShowSecIn '.' 300
define_parameter LayoutA-mcpNormalShowSecPan '.' 200
define_parameter LayoutA-mcpNormalShowRoute '.' 1
define_parameter LayoutA-mcpNormalShowSecFx '.' 1
define_parameter LayoutA-mcpNormalShowEnv '.' 1
define_parameter LayoutA-mcpNormalShowPhase '.' 1
set mcp.extmixer.mode [1]
define_parameter masterMcpMeterVals '.' 1
define_parameter masterMcpBgColR '.' 51
define_parameter masterMcpBgColG '.' 51
define_parameter masterMcpBgColB '.' 51
masterMcpFollow master.mcp.mono 20 masterMcpMonoH{0} 0 1
masterMcpFollow master.mcp.mute 20 20 -2 0
masterMcpFollow master.mcp.solo 20 20 0 1
masterMcpFollow master.mcp.io 20 masterMcpIoH{0} 0 0
masterMcpFollow master.mcp.env 20 masterMcpEnvH{0} 0 0
set master.mcp.volume.label.color * textBrightnessMult{0} [150 150 150]
set master.mcp.meter.scale.color.unlit.top !masterMcpMeterVals{0} [0 0 0 0 0 0 0 0] * textBrightnessMult{0} [255 255 255 120 0 0 0 0]
set master.mcp.meter.rmsreadout.color !masterMcpMeterVals{0} [0 0 0] * textBrightnessMult{0} [42 168 116]
set master.mcp.label.color * textBrightnessMult{0} [220 220 220]
set mcpForm mcpForm{0}==3
set mcp.custom.sectionPan Layout##thisLayout##-mcpNormalShowSecPan
set mcp.custom.sectionTop Layout##thisLayout##-mcpNormalShowRoute
endmacro
]=],
-- 29: MK_Colored_Stripes_v5.3.ReaperThemeZip
[=[
macro drawMcp thisLayout
define_parameter textBrightness '.' 100
define_parameter tcpBgColAll '.' 51
define_parameter customColorDepthParam '.' 2
define_parameter selectStrength '.' 15
define_parameter colorTrackLabels '.' 1
define_parameter selInvertLabels '.' 0
define_parameter selDot '.' 0
set tcpBgColR tcpBgColAll
set tcpBgColG tcpBgColAll
set tcpBgColB tcpBgColAll
set mcpBgColR tcpBgColR
set mcpBgColG tcpBgColG
set mcpBgColB tcpBgColB
define_parameter LayoutA-verboseMcp '.' 1
define_parameter mcpDivOpacity '.' 180
clear mcp.*
set mcp.recinput.color * textBrightnessMult{0} [185 185 185]
set mcp.pan.label.color mcpForm{0}==3 * textBrightnessMult{0} mcpMainSecColBrightness{0}<120 [180 180 180] [38 38 38]
set mcp.width.label.margin mcpForm{0}==3 * [Scale Scale Scale Scale 1] [0 2 mcpPanWidthCorr{0} 0 1]
mcpFollow mcp.mute 20 20 0 1 3
mcpFollow mcp.io 20 mcpIoH{0} 0 0 3
set mcp.volume.label.color * textBrightnessMult{0} mcpMainSecColBrightness{0}<220 [170 170 170] [18 18 18]
set mcp.meter.readout.color !Layout##thisLayout##-mcpMeterReadout{0} [0 0 0 0 0 0 0 0] * textBrightnessMult{0} [170 170 170 255 30 30 30 255]
set mcp.meter.scale.color.unlit.top * textBrightnessMult{0} !showMcpMeterVals{0} [0 0 0 0 0 0 0 0] ?recarm [235 64 0 255 0 0 0 0] !Layout##thisLayout##-mcpMeterVals{0}==3 + - 1 [0 0 0 100] [90 90 90 0 0 0 0 0]
set mcp.label.color * textBrightnessMult{0} ?recarm [255 80 100] ?trackcolor_valid ?colorTrackLabels cColorTextOnDark * textBrightnessMult{0} [200 200 200] * textBrightnessMult{0} [200 200 200]
set mcp.trackidx.color !NumberSectionSat tcpSectionNumberBrightness{0}>135 [0 0 0 255 0 0 0 0] [255 255 255 255 0 0 0 0] tcpSectionNumberBrightness{0}>138 [0 0 0 255 0 0 0 0] [225 225 225 255 0 0 0 0]
set mcp.fxlist.font + * Scale [mcpFXFontSize MCPfxElmSz{0} 200 200 0 0 2 autoWscroll{0}] Scale{0}==1 [0] Scale{0}==1.5 [5] [10]
set mcp.fxlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [3 0 4 6 0.5 0 20 2]
set mcp.sendlist.font + * Scale [mcpSendFontSize 24 200 200 0 0 2 autoWscroll{0}] Scale{0}==1 [0] Scale{0}==1.5 [5] [10]
set mcp.sendlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [2 0 0 0 0 0 0 0 2]
define_parameter LayoutA-mcpNormalShowRoute '.' 1
define_parameter LayoutA-mcpNormalShowSecFx '.' 1
define_parameter LayoutA-mcpNormalShowEnv '.' 1
define_parameter LayoutA-mcpNormalShowPhase '.' 1
define_parameter LayoutA-mcpMeterVals '.' 1
define_parameter LayoutA-mcpMeterReadout '.' 1
define_parameter masterMcpMeterVals '.' 1
masterMcpFollow master.mcp.mono 20 masterMcpMonoH{0} 0 1
masterMcpFollow master.mcp.mute 20 20 -2 0
masterMcpFollow master.mcp.io 20 masterMcpIoH{0} 0 0
set master.mcp.volume.label.color * textBrightnessMult{0} masterMcpColBrightness{0}<220 [175 175 175] [18 18 18]
set master.mcp.meter.scale.color.unlit.top !masterMcpMeterVals{0} [0 0 0 0 0 0 0 0] * textBrightnessMult{0} !masterMcpMeterVals{0}==3 [255 255 255 150 0 0 0 0] [0 0 0 0 0 0 0 0]
set master.mcp.meter.rmsreadout.color !masterMcpMeterVals{0} [0 0 0] * textBrightnessMult{0} [200 200 200]
set master.mcp.label.color * textBrightnessMult{0} [220 220 220]
set mcpForm mcpForm{0}==3
set mcp.custom.sectionPan Layout##thisLayout##-mcpNormalShowSecPan
set mcp.custom.sectionTop Layout##thisLayout##-mcpNormalShowRoute
endmacro
]=],
-- 30: Mydaw.ReaperThemeZip
[=[
mcp_pan_zeroline 0000
define_parameter p2 '.' 0
define_parameter p6 '.' 80
set s380 * Scale 380
set sm47 * Scale -47
clear mcp.*
set mcp.size [sp6{0} s380{0}]
set mcp.extmixer.mode [0]
set mcp.fx [s4{0} fx_ident{0} s24{0} s15{0} 0 0 0 0]
set fxbyp_x - sp6{0} s29{0}
set mcp.fxlist.font [font_4 s15{0}]
set mcp.fxlist.margin [s4{0} 0 s5{0} 0 0 0 0.5]
set mcp.sendlist.font [font_7 s18{0}]
set mcp.sendlist.margin [s2{0} 0 sm12{0} 0 0]
set mcp.recinput h_maxind{x}<s100{0} [0] + button_position [s4{0} s7{0} wide_ctrl_w{0} s15{0} 0 0 0 0]
set mcp.recinput.color text_color
set mcp.io + button_position [s4{0} s45{0} wide_ctrl_w{0} s15{0} 0 0 0 0]
set meter_x * sp6{0} 0.66
set mcp.meter [meter_x{0} meter_y{0} meter_w{0} meter_h{0} 0 0 0 1]
set mcp.meter.readout.color [255 255 255 255 255 255 255 255]
set mcp.meter.scale.color.unlit.top [255 255 255 155]
set low_button_y + maxfol_global{0} s321{0}
set low_ident * sp6{0} 0.33
set mcp.volume [mcp_vol_x{0} mcp_y{0} s22{0} meter_h{0} 0 0 0 1]
set mcp.volume.label.color text_color
set mcp.mute h_maxind{x}<s242{0} [0] + low_button_ident [low_ident{0} sm47{0} s25{0} s25{0} 0 1 0 1]
set mcp.phase h_maxind{x}<s214{0} [0] + low_button_ident [low_ident{0} sm18{0} s25{0} s15{0} 0 1 0 1]
set mcp.solo h_maxind{x}<s195{0} [0] + low_button_ident [low_ident{0} s1{0} s25{0} s15{0} 0 1 0 1]
set mcp.recarm h_maxind{x}<s176{0} [0] + low_button_ident [low_ident{0} s20{0} s25{0} s15{0} 0 1 0 1]
set mcp.pan.fadermode [1]
set mcp.trackidx.color text_color
set mcp.label + mcpind [0 s359{0} label_w{0} s21{0} 0 1 0 1]
set mcp.label.color [1 1 1]
clear master.mcp.*
set master_chw s120{0}
set master.mcp.meter [meter_x{0} meter_y{0} meter_w{0} meter_h{0} 0 0 0 1]
set master.mcp.meter.scale.color.unlit.top [255 255 255 155]
set master.mcp.volume.label.color text_color
set master.mcp.mono h_maxind{x}<s176{0} [0] + low_button_ident [low_ident{0} s20{0} s25{0} s15{0} 0 1 0 1]
set master.mcp.label.color [1 1 1]
macro drawDefaultMCP scale
]=],
-- 31: Neptune VI.ReaperThemeZip
[=[
mcp_pan_zeroline 85000000
drawMcp 2.0
set master.mcp.volume.label.color master.mcp.volume.label{h}>2 [100 100 100] [38 38 38]
set master.mcp.meter.rmsreadout.color [255 255 255 255 0 0 0 0]
set master.mcp.meter.scale.color.unlit.top [255 255 255 120 0 0 0 0]
set master.mcp.label.color [0 245 41]
macro drawMcp scale
set fx_sec + [sidebar_sec{2} 0 mcp.size{0}] * scale [0 0 0 33]
set pan_sec + [sidebar_sec{2} fx_sec{3} mcp.size{0}] * scale !panLabelsMode{0} h<hide_pan_s{0} [0 0 0 6] [0 0 0 28] [0 0 0 48]
set padding * scale stretch_sec_height{0}<padding_reduction_h{0} stretch_sec_height{0}<padding_reduction_h{1} [0 2] [0 3] [0 4]
set mcp.fxlist.font scale==1 [1 16 0 0 0 0 1 4] scale==1.5 [6 24 0 0 0 0 2 6] [11 32 0 0 0 0 2 8]
set mcp.fxlist.margin * [scale scale scale scale 1 scale] [4 0 4 0 0.5 14]
set mcp.sendlist.font scale==1 [1 16 0 0 0 0 1 4] scale==1.5 [6 24 0 0 0 0 2 6] [11 32 0 0 0 0 2 8]
set mcp.sendlist.margin * scale [4 0 4 0 0 0 14]
set mcp.fx + [fx_sec 0 nchan_offs_twothird{0}] * scale ?narrowMode{0} [4 7 28 20] [7 7 43 20]
set mcp.fxbyp + + [mcp.fx mcp.fx nchan_offs_third{0}] [mcp.fx{2}] * scale ?narrowMode{0} [0 0 19 20] [0 0 29 20]
set mcp.pan.label.color val_color
set mcp.width.label.margin [0 0 0 0 0.5]
set mcp.recinput.color ?track_selected [125 125 125] [125 125 125]
set mcp.fxin ?narrowMode{0} [0] h<hide_inputFX_s{0} [0] + [mcp.recinput mcp.recinput] + [nchan_offs{0}] * scale [0 16 75 12]
set mcp.meter.readout.color !labelsMode{0} [0 0 0 0 0 0 0 0] [100 100 100 255 255 183 171 255]
set mcp.meter.scale.color.unlit.top !labelsMode{0} [0 0 0 0 0 0 0 0] ?recarm [255 64 0 255 0 0 0 0] [255 255 255 60 0 0 0 0]
set mcp.volume ?narrowMode{0} + - + [stretch_sec stretch_sec] [nchan_offs_half stretch_sec{3}] * scale [-4 21] * scale [0 0 21 21] - + * [1 1 scale 1] [mcp.meter stretch_sec 21 stretch_sec] [mcp.meter{2} mcp.volume.label{3}] [-2 0 0 mcp.volume.label{3}]
set mcp.volume.label.color mcp.volume.label{h}>2 [100 100 100] [38 38 38]
set mcp.recarm + * scale [0 -2 36 24] ?narrowMode{0} - + [mcp.meter{2}] [stretch_sec stretch_sec] * scale [-1 17] + - [stretch_sec stretch_sec] * scale [-27 17] [mcp.meter{2}]
set mcp.mute + + [0 padding] [mcp.recmon mcp.recmon] * scale [0 19 21 20]
set mcp.solo + + [0 padding] [mcp.mute mcp.mute] * scale [0 21 21 20]
set mcp.label + + + * scale gapmode{0}==1 !sidebarMode{0} [14 0 -14 27] [13 0 -13 27] gapmode{0}==2 [0 0 -14 27] [0 0 0 27] [0 bot_sec mcp.size{0}] ?mcp_control_align{0} * - mcp_maxfolderdepth folderdepth [0 0 0 mcp_indent_s{0}] [0]
set mcp.trackidx.color ?track_selected [50 50 50] .
set fixture_end 0
endmacro
macro trackLabelColor element
set element ?recarm [255 64 0] ?track_selected [255 255 255] ?trackcolor_valid ?TrackLabelCColor{0} luma{0}<255 + custom_col [50 50 50] custom_col [255 255 255] [255 255 255]
endmacro
]=],
-- 32: ReaTools Classic V2.49.2.ReaperTheme
[=[
mcp_pan_zeroline 85000000
define_parameter p2 '.' 0
define_parameter MasterCol '.' 1
define_parameter MasterBG '.' 95
define_parameter tcpBgColR '.' 95
define_parameter p6 '.' 230
define_parameter p8 '.' 0
set PTGreen [165 239 18]
set PTrecinput [34 34 34]
macro drawMcp scale
clear mcp.*
set mcp.custom.mcpBgBox scale{0}==1 [3 18 73 331 0 0 0 1] scale{0}==2 [6.5 36 146 662.5 0 0 0 1]
set mcp.custom.mcpBgBox.color [0 0 0 0 10 10 10 96]
set mcp.custom.topline * scale [0 0 80 4]
set mcp.custom.sidebg_L scale{0}==1 [1 15 2 334 0 0 0 1] scale{0}==2 [2 30 5 669 0 0 0 1]
set mcp.size * scale [80 957 80 629]
set mcp.custom.fixline * scale [0 955 84 2 0 1 0 1]
set mcp.custom.colorlb * scale p8>=1 [0] [1 940 78 12 0 1 0 1]
set mcp.custom.colorlb2 * scale p8>=1 [0] [1 3 78 12]
set mcp.extmixer.mode [1]
set mcp.extmixer.position * scale [3 20 73 330 0 0 0 1]
set mcp.fxlist.font scale{0}==1 [1 18] scale{0}==2 [8 36]
set mcp.fxlist.margin os_type==0 * scale [16 0 5 0]
set mcp.sendlist.font scale{0}==1 [1 18] scale{0}==2 [8 36]
set mcp.sendlist.margin os_type==0 scale{0}==1 [14 0 3 5] scale{0}==2 [32 0 6 10]
set mcp.recinput scale{0}==1 [5 364 69 17 0 1 0 1] scale{0}==2 [10 728 138 36 0 1 0 1]
set mcp.recinput.color PTrecinput
set mcp.recmode os_type==0 scale{0}==1 [5 382 57 17 0 1 0 1] scale{0}==2 [11 765 114 34 0 1 0 1]
set mcp.recmode os_type==3 scale{0}==1 [5 382 57 17 0 1 0 1] scale{0}==2 [11.5 765 114 34 0 1 0 1]
set mcp.recmode os_type==4 scale{0}==1 [5 382 57 17 0 1 0 1] scale{0}==2 [11.5 765 114 34 0 1 0 1]
set mcp.env scale{0}==1 [5 417 69 17 0 1 0 1] scale{0}==2 [10 834 138 34 0 1 0 1]
set mcp.fx scale{0}==1 [6 451 48 19 0 1 0 1] scale{0}==2 [12 903 96 38 0 1 0 1]
set mcp.fxin scale{0}==1 [62 382 12 17 0 1 0 1] scale{0}==2 [123 765 24 34 0 1 0 1]
set mcp.fxbyp scale{0}==1 [54 448 21 28 0 1 0 1] scale{0}==2 [108 897 42 56 0 1 0 1]
set mcp.custom.knobmn * scale trackpanmode<=3 [3 478 73 34 0 1 0 1] trackpanmode>=5 [0]
set mcp.custom.knobst * scale trackpanmode<=3 [0] trackpanmode>=5 [3 478 73 34 0 1 0 1]
set mcp.pan scale{0}==1 trackpanmode<=3 [17 473 46 46 0 1 0 1] trackpanmode>=5 [-1 473 46 46 0 1 0 1]
set mcp.pan scale{0}==2 trackpanmode<=3 [44 952 72 72 0 1 0 1] trackpanmode>=5 [8 952 72 72 0 1 0 1]
set mcp.custom.mnp scale{0}==2 os_type==0 trackpanmode<=3 [30 1050 36 18 0 1 0 1] trackpanmode==5 [0] trackpanmode==6 [0]
set mcp.custom.mnp scale{0}==2 os_type==3 trackpanmode<=3 [30 1048 36 18 0 1 0 1] trackpanmode==5 [0] trackpanmode==6 [0]
set mcp.pan.fadermode [1]
set mcp.pan.label * scale trackpanmode<=3 [41 519 32 14 0 1 0 1] trackpanmode==5 [9 519 32 14 0 1 0 1] trackpanmode==6 [9 519 32 14 0 1 0 1]
set mcp.pan.label.color PTGreen
set mcp.width scale{0}==1 trackpanmode<=3 [0] trackpanmode>=5 [34 473 46 46 0 1 0 1]
set mcp.width scale{0}==2 trackpanmode<=3 [0] trackpanmode>=5 [78 952 72 72 0 1 0 1]
set mcp.width.label * scale trackpanmode<=3 [0] trackpanmode==5 [42 519 31 14 0 1 0 1] trackpanmode==6 [42 519 31 14 0 1 0 1]
set mcp.width.label.margin scale{0}==1 [0 0 0 0 0.5] scale{0}==2 [0 7 0 0 0.5]
set mcp.recmon * scale [9 542 28 20 0 1 0 1]
set mcp.recarm * scale [41 542 28 20 0 1 0 1]
set mcp.solo * scale [9 567 28 20 0 1 0 1]
set mcp.mute * scale [41 567 28 20 0 1 0 1]
set mcp.volume scale{0}==1 [11 593 29 235 0 1 0 1] scale{0}==2 [24 1188 56 470 0 1 0 1]
set mcp.volume.label * scale [5 831 41 15 0 1 0 1]
set mcp.volume.label.color PTGreen
set mcp.meter * scale p4>0 [57 592 17 233 0 1 0 1] [57 592 13 233 0 1 0 1] ?recarm p10>=1 [42 592 32 233 0 1 0 1] [0]
set mcp.meter.readout.color p4>=1 [255 255 255 p6] [0 0 0 0]
set mcp.meter.scale.color.unlit.top [0]
set mcp.phase * scale [22 842 31 26 0 1 0 1]
set mcp.label * scale [4 869 73 15 0 1 0 1]
set mcp.label.color [0 0 0 0 0 0 0 1] [0 0 0 0 0 0 0 1]
set mcp.trackidx * scale [0 349 80 607 0 1 0 1]
set mcp.trackidx.color ?recarm [191 64 64] PTGreen
set mcp.io * scale [8 906 60 26 0 1 0 1]
drawMcp 2.0
macro drawMasterMcp scale
clear master.mcp.*
set master.mcp.custom.coloridxbg scale{0}==1 [0 15 80 942 0 0 0 1] scale{0}==2 [0 30 160 1883 0 0 0 1]
set master.mcp.custom.idx * scale [0 350 80 609 0 1 0 1]
set master.mcp.custom.label2 * scale [0 942 79 13 0 1 0 1]
set master.mcp.size * scale [80 959 80 629]
set master.mcp.extmixer.position * scale [3 20 73 325 0 0 0 1]
set master.mcp.menubutton * scale [5 365 69 17 0 1 0 1]
set master.mcp.mono * scale [6 383 68 17 0 1 0 1]
set master.mcp.env scale{0}==1 [5 418 69 17 0 1 0 1] scale{0}==2 [11 835 138 34 0 1 0 1]
set master.mcp.fx scale{0}==1 [6 451 48 19 0 1 0 1] scale{0}==2 [12 903 96 38 0 1 0 1]
set master.mcp.fxbyp scale{0}==1 [54 448 21 28 0 1 0 1] scale{0}==2 [108 897 42 56 0 1 0 1]
set master.mcp.solo * scale [9 568 28 20 0 1 0 1]
set master.mcp.mute * scale [41 568 28 20 0 1 0 1]
set master.mcp.volume * scale [2 595 29 235 0 1 0 1]
set master.mcp.volume.label * scale [5 834 41 15 0 1 0 1]
set master.mcp.volume.label.color PTGreen
set master.mcp.meter * scale [31 594 39 234 0 1 0 1]
set master.mcp.meter.rmsreadout.color [255 255 255 p6]
set master.mcp.meter.scale.color.unlit.top [0]
set master.mcp.label * scale [3 869 73 17 0 1 0 1]
set master.mcp.label.color [0 0 0 0 0 0 0 1] [0 0 0 0 0 0 0 1]
set master.mcp.io * scale [9 906 60 27 0 1 0 1]
set master.mcp.meter p5>=1 * scale [28 594 45 234 0 1 0 1]
drawMasterMcp 2.0
]=],
-- 33: ReaTools Dark V2.49.2.ReaperTheme
[=[
mcp_pan_zeroline 85000000
define_parameter p2 '.' 0
define_parameter MasterCol '.' 1
define_parameter MasterBG '.' 58
define_parameter tcpBgColR '.' 58
define_parameter p6 '.' 230
define_parameter p8 '.' 0
set PTGreen [56 209 119]
set PTrecinput [203 203 203]
macro drawMcp scale
clear mcp.*
set mcp.custom.mcpBgBox scale{0}==1 [3 18 73 331 0 0 0 1] scale{0}==2 [6.5 36 146 662.5 0 0 0 1]
set mcp.custom.mcpBgBox.color [0 0 0 0 10 10 10 96]
set mcp.custom.topline * scale [0 0 80 4]
set mcp.custom.sidebg_L scale{0}==1 [1 15 2 334 0 0 0 1] scale{0}==2 [2 30 5 669 0 0 0 1]
set mcp.size * scale [80 957 80 629]
set mcp.custom.fixline * scale [0 955 84 2 0 1 0 1]
set mcp.custom.colorlb * scale p8>=1 [0] [1 940 78 12 0 1 0 1]
set mcp.custom.colorlb2 * scale p8>=1 [0] [1 3 78 12]
set mcp.extmixer.mode [1]
set mcp.extmixer.position * scale [3 20 73 330 0 0 0 1]
set mcp.fxlist.font scale{0}==1 [1 18] scale{0}==2 [8 36]
set mcp.fxlist.margin os_type==0 * scale [16 0 5 0]
set mcp.sendlist.font scale{0}==1 [1 18] scale{0}==2 [8 36]
set mcp.sendlist.margin os_type==0 scale{0}==1 [14 0 3 5] scale{0}==2 [32 0 6 10]
set mcp.recinput scale{0}==1 [5 364 69 17 0 1 0 1] scale{0}==2 [10 728 138 36 0 1 0 1]
set mcp.recinput.color PTrecinput
set mcp.recmode os_type==0 scale{0}==1 [5 382 57 17 0 1 0 1] scale{0}==2 [11 765 114 34 0 1 0 1]
set mcp.recmode os_type==3 scale{0}==1 [5 382 57 17 0 1 0 1] scale{0}==2 [11.5 765 114 34 0 1 0 1]
set mcp.recmode os_type==4 scale{0}==1 [5 382 57 17 0 1 0 1] scale{0}==2 [11.5 765 114 34 0 1 0 1]
set mcp.env scale{0}==1 [5 417 69 17 0 1 0 1] scale{0}==2 [10 834 138 34 0 1 0 1]
set mcp.fx scale{0}==1 [6 451 48 19 0 1 0 1] scale{0}==2 [12 903 96 38 0 1 0 1]
set mcp.fxin scale{0}==1 [62 382 12 17 0 1 0 1] scale{0}==2 [123 765 24 34 0 1 0 1]
set mcp.fxbyp scale{0}==1 [54 448 21 28 0 1 0 1] scale{0}==2 [108 897 42 56 0 1 0 1]
set mcp.custom.knobmn * scale trackpanmode<=3 [3 478 73 34 0 1 0 1] trackpanmode>=5 [0]
set mcp.custom.knobst * scale trackpanmode<=3 [0] trackpanmode>=5 [3 478 73 34 0 1 0 1]
set mcp.pan scale{0}==1 trackpanmode<=3 [17 473 46 46 0 1 0 1] trackpanmode>=5 [-1 473 46 46 0 1 0 1]
set mcp.pan scale{0}==2 trackpanmode<=3 [44 952 72 72 0 1 0 1] trackpanmode>=5 [8 952 72 72 0 1 0 1]
set mcp.custom.mnp scale{0}==2 os_type==0 trackpanmode<=3 [30 1050 36 18 0 1 0 1] trackpanmode==5 [0] trackpanmode==6 [0]
set mcp.custom.mnp scale{0}==2 os_type==3 trackpanmode<=3 [30 1048 36 18 0 1 0 1] trackpanmode==5 [0] trackpanmode==6 [0]
set mcp.pan.fadermode [1]
set mcp.pan.label * scale trackpanmode<=3 [41 519 32 14 0 1 0 1] trackpanmode==5 [9 519 32 14 0 1 0 1] trackpanmode==6 [9 519 32 14 0 1 0 1]
set mcp.pan.label.color PTGreen
set mcp.width scale{0}==1 trackpanmode<=3 [0] trackpanmode>=5 [34 473 46 46 0 1 0 1]
set mcp.width scale{0}==2 trackpanmode<=3 [0] trackpanmode>=5 [78 952 72 72 0 1 0 1]
set mcp.width.label * scale trackpanmode<=3 [0] trackpanmode==5 [42 519 31 14 0 1 0 1] trackpanmode==6 [42 519 31 14 0 1 0 1]
set mcp.width.label.margin scale{0}==1 [0 0 0 0 0.5] scale{0}==2 [0 7 0 0 0.5]
set mcp.recmon * scale [9 542 28 20 0 1 0 1]
set mcp.recarm * scale [41 542 28 20 0 1 0 1]
set mcp.solo * scale [9 567 28 20 0 1 0 1]
set mcp.mute * scale [41 567 28 20 0 1 0 1]
set mcp.volume scale{0}==1 [11 593 29 235 0 1 0 1] scale{0}==2 [24 1188 56 470 0 1 0 1]
set mcp.volume.label * scale [5 831 41 15 0 1 0 1]
set mcp.volume.label.color PTGreen
set mcp.meter * scale p4>0 [57 592 17 233 0 1 0 1] [57 592 13 233 0 1 0 1] ?recarm p10>=1 [42 592 32 233 0 1 0 1] [0]
set mcp.meter.readout.color p4>=1 [255 255 255 p6] [0 0 0 0]
set mcp.meter.scale.color.unlit.top [0]
set mcp.phase * scale [22 842 31 26 0 1 0 1]
set mcp.label * scale [4 869 73 15 0 1 0 1]
set mcp.label.color [0 0 0 0 0 0 0 1] [0 0 0 0 0 0 0 1]
set mcp.trackidx * scale [0 349 80 607 0 1 0 1]
set mcp.trackidx.color ?recarm [191 64 64] PTGreen
set mcp.io * scale [8 906 60 26 0 1 0 1]
drawMcp 2.0
macro drawMasterMcp scale
clear master.mcp.*
set master.mcp.custom.coloridxbg scale{0}==1 [0 15 80 942 0 0 0 1] scale{0}==2 [0 30 160 1883 0 0 0 1]
set master.mcp.custom.idx * scale [0 350 80 609 0 1 0 1]
set master.mcp.custom.label2 * scale [0 942 79 13 0 1 0 1]
set master.mcp.size * scale [80 959 80 629]
set master.mcp.extmixer.position * scale [3 20 73 325 0 0 0 1]
set master.mcp.menubutton * scale [5 365 69 17 0 1 0 1]
set master.mcp.mono * scale [6 383 68 17 0 1 0 1]
set master.mcp.env scale{0}==1 [5 418 69 17 0 1 0 1] scale{0}==2 [11 835 138 34 0 1 0 1]
set master.mcp.fx scale{0}==1 [6 451 48 19 0 1 0 1] scale{0}==2 [12 903 96 38 0 1 0 1]
set master.mcp.fxbyp scale{0}==1 [54 448 21 28 0 1 0 1] scale{0}==2 [108 897 42 56 0 1 0 1]
set master.mcp.solo * scale [9 568 28 20 0 1 0 1]
set master.mcp.mute * scale [41 568 28 20 0 1 0 1]
set master.mcp.volume * scale [2 595 29 235 0 1 0 1]
set master.mcp.volume.label * scale [5 834 41 15 0 1 0 1]
set master.mcp.volume.label.color PTGreen
set master.mcp.meter * scale [31 594 39 234 0 1 0 1]
set master.mcp.meter.rmsreadout.color [255 255 255 p6]
set master.mcp.meter.scale.color.unlit.top [0]
set master.mcp.label * scale [3 869 73 17 0 1 0 1]
set master.mcp.label.color [0 0 0 0 0 0 0 1] [0 0 0 0 0 0 0 1]
set master.mcp.io * scale [9 906 60 27 0 1 0 1]
set master.mcp.meter p5>=1 * scale [28 594 45 234 0 1 0 1]
drawMasterMcp 2.0
]=],
-- 34: ReaTools DarkBlack V2.49.2.ReaperTheme
[=[
mcp_pan_zeroline 85000000
define_parameter p2 '.' 0
define_parameter MasterCol '.' 1
define_parameter MasterBG '.' 20
define_parameter tcpBgColR '.' 20
define_parameter p6 '.' 230
define_parameter p8 '.' 0
set PTGreen [56 209 119]
set PTrecinput [203 203 203]
macro drawMcp scale
clear mcp.*
set mcp.custom.mcpBgBox scale{0}==1 [3 18 73 331 0 0 0 1] scale{0}==2 [6.5 36 146 662.5 0 0 0 1]
set mcp.custom.mcpBgBox.color [0 0 0 0 10 10 10 96]
set mcp.custom.topline * scale [0 0 80 4]
set mcp.custom.sidebg_L scale{0}==1 [1 15 2 334 0 0 0 1] scale{0}==2 [2 30 5 669 0 0 0 1]
set mcp.size * scale [80 957 80 629]
set mcp.custom.fixline * scale [0 955 84 2 0 1 0 1]
set mcp.custom.colorlb * scale p8>=1 [0] [1 940 78 12 0 1 0 1]
set mcp.custom.colorlb2 * scale p8>=1 [0] [1 3 78 12]
set mcp.extmixer.mode [1]
set mcp.extmixer.position * scale [3 20 73 330 0 0 0 1]
set mcp.fxlist.font scale{0}==1 [1 18] scale{0}==2 [8 36]
set mcp.fxlist.margin os_type==0 * scale [16 0 5 0]
set mcp.sendlist.font scale{0}==1 [1 18] scale{0}==2 [8 36]
set mcp.sendlist.margin os_type==0 scale{0}==1 [14 0 3 5] scale{0}==2 [32 0 6 10]
set mcp.recinput scale{0}==1 [5 364 69 17 0 1 0 1] scale{0}==2 [10 728 138 36 0 1 0 1]
set mcp.recinput.color PTrecinput
set mcp.recmode os_type==0 scale{0}==1 [5 382 57 17 0 1 0 1] scale{0}==2 [11 765 114 34 0 1 0 1]
set mcp.recmode os_type==3 scale{0}==1 [5 382 57 17 0 1 0 1] scale{0}==2 [11.5 765 114 34 0 1 0 1]
set mcp.recmode os_type==4 scale{0}==1 [5 382 57 17 0 1 0 1] scale{0}==2 [11.5 765 114 34 0 1 0 1]
set mcp.env scale{0}==1 [5 417 69 17 0 1 0 1] scale{0}==2 [10 834 138 34 0 1 0 1]
set mcp.fx scale{0}==1 [6 451 48 19 0 1 0 1] scale{0}==2 [12 903 96 38 0 1 0 1]
set mcp.fxin scale{0}==1 [62 382 12 17 0 1 0 1] scale{0}==2 [123 765 24 34 0 1 0 1]
set mcp.fxbyp scale{0}==1 [54 448 21 28 0 1 0 1] scale{0}==2 [108 897 42 56 0 1 0 1]
set mcp.custom.knobmn * scale trackpanmode<=3 [3 478 73 34 0 1 0 1] trackpanmode>=5 [0]
set mcp.custom.knobst * scale trackpanmode<=3 [0] trackpanmode>=5 [3 478 73 34 0 1 0 1]
set mcp.pan scale{0}==1 trackpanmode<=3 [17 473 46 46 0 1 0 1] trackpanmode>=5 [-1 473 46 46 0 1 0 1]
set mcp.pan scale{0}==2 trackpanmode<=3 [44 952 72 72 0 1 0 1] trackpanmode>=5 [8 952 72 72 0 1 0 1]
set mcp.custom.mnp scale{0}==2 os_type==0 trackpanmode<=3 [30 1050 36 18 0 1 0 1] trackpanmode==5 [0] trackpanmode==6 [0]
set mcp.custom.mnp scale{0}==2 os_type==3 trackpanmode<=3 [30 1048 36 18 0 1 0 1] trackpanmode==5 [0] trackpanmode==6 [0]
set mcp.pan.fadermode [1]
set mcp.pan.label * scale trackpanmode<=3 [41 519 32 14 0 1 0 1] trackpanmode==5 [9 519 32 14 0 1 0 1] trackpanmode==6 [9 519 32 14 0 1 0 1]
set mcp.pan.label.color PTGreen
set mcp.width scale{0}==1 trackpanmode<=3 [0] trackpanmode>=5 [34 473 46 46 0 1 0 1]
set mcp.width scale{0}==2 trackpanmode<=3 [0] trackpanmode>=5 [78 952 72 72 0 1 0 1]
set mcp.width.label * scale trackpanmode<=3 [0] trackpanmode==5 [42 519 31 14 0 1 0 1] trackpanmode==6 [42 519 31 14 0 1 0 1]
set mcp.width.label.margin scale{0}==1 [0 0 0 0 0.5] scale{0}==2 [0 7 0 0 0.5]
set mcp.recmon * scale [9 542 28 20 0 1 0 1]
set mcp.recarm * scale [41 542 28 20 0 1 0 1]
set mcp.solo * scale [9 567 28 20 0 1 0 1]
set mcp.mute * scale [41 567 28 20 0 1 0 1]
set mcp.volume scale{0}==1 [11 593 29 235 0 1 0 1] scale{0}==2 [24 1188 56 470 0 1 0 1]
set mcp.volume.label * scale [5 831 41 15 0 1 0 1]
set mcp.volume.label.color PTGreen
set mcp.meter * scale p4>0 [57 592 17 233 0 1 0 1] [57 592 13 233 0 1 0 1] ?recarm p10>=1 [42 592 32 233 0 1 0 1] [0]
set mcp.meter.readout.color p4>=1 [255 255 255 p6] [0 0 0 0]
set mcp.meter.scale.color.unlit.top [0]
set mcp.phase * scale [22 842 31 26 0 1 0 1]
set mcp.label * scale [4 869 73 15 0 1 0 1]
set mcp.label.color [0 0 0 0 0 0 0 1] [0 0 0 0 0 0 0 1]
set mcp.trackidx * scale [0 349 80 607 0 1 0 1]
set mcp.trackidx.color ?recarm [191 64 64] PTGreen
set mcp.io * scale [8 906 60 26 0 1 0 1]
drawMcp 2.0
macro drawMasterMcp scale
clear master.mcp.*
set master.mcp.custom.coloridxbg scale{0}==1 [0 15 80 942 0 0 0 1] scale{0}==2 [0 30 160 1883 0 0 0 1]
set master.mcp.custom.idx * scale [0 350 80 609 0 1 0 1]
set master.mcp.custom.label2 * scale [0 942 79 13 0 1 0 1]
set master.mcp.size * scale [80 959 80 629]
set master.mcp.extmixer.position * scale [3 20 73 325 0 0 0 1]
set master.mcp.menubutton * scale [5 365 69 17 0 1 0 1]
set master.mcp.mono * scale [6 383 68 17 0 1 0 1]
set master.mcp.env scale{0}==1 [5 418 69 17 0 1 0 1] scale{0}==2 [11 835 138 34 0 1 0 1]
set master.mcp.fx scale{0}==1 [6 451 48 19 0 1 0 1] scale{0}==2 [12 903 96 38 0 1 0 1]
set master.mcp.fxbyp scale{0}==1 [54 448 21 28 0 1 0 1] scale{0}==2 [108 897 42 56 0 1 0 1]
set master.mcp.solo * scale [9 568 28 20 0 1 0 1]
set master.mcp.mute * scale [41 568 28 20 0 1 0 1]
set master.mcp.volume * scale [2 595 29 235 0 1 0 1]
set master.mcp.volume.label * scale [5 834 41 15 0 1 0 1]
set master.mcp.volume.label.color PTGreen
set master.mcp.meter * scale [31 594 39 234 0 1 0 1]
set master.mcp.meter.rmsreadout.color [255 255 255 p6]
set master.mcp.meter.scale.color.unlit.top [0]
set master.mcp.label * scale [3 869 73 17 0 1 0 1]
set master.mcp.label.color [0 0 0 0 0 0 0 1] [0 0 0 0 0 0 0 1]
set master.mcp.io * scale [9 906 60 27 0 1 0 1]
set master.mcp.meter p5>=1 * scale [28 594 45 234 0 1 0 1]
drawMasterMcp 2.0
]=],
-- 35: Realogix.ReaperTheme
[=[
mcp_pan_zeroline
define_parameter Realogix '.' 2
define_parameter p3 '.' 8
define_parameter p8 '.' 1
set h1 339
set h2 363
set h3 389
set h4 414
set h5 mcp_wantextmix>1 423 421
set h6 464
set h7 505
set h8 563
set h13 723
set h14 800
set h9 555
set h10 587
set h11 622
set h12 652
clear master.mcp.*
set master.mcp.size [115 973]
set master.mcp.mute [09 921 31 23 0 1 0 1]
set master.mcp.mono [39 921 37 23 0 1 0 1]
set master.mcp.solo [75 921 31 23 0 1 0 1]
set master.mcp.volume [8 885 100 23 0 1 0 1]
set master.mcp.volume.label [7 862 101 21 0 1 0 1]
set master.mcp.volume.label.color [102 165 215]
set master.mcp.meter [8 654 99 194 0 1 0 1]
set master.mcp.meter.rmsreadout.color [59 123 137 0]
set master.mcp.meter.scale.color.unlit.top [0 0 0 0]
set master.mcp.menubutton h<364 mcp_iconsize=0 [7 620 108 18 0 1 0 1]
set master.mcp.menubutton h>h2{0} [0]
set master.mcp.menubutton h>h6{0} [7 623 108 18 0 1 0 1]
set master.mcp.pan.label h>h9{0} [7 594 101 19 0 1 0 1]
set master.mcp.pan.label.color [91 181 54]
set master.mcp.pan h>h9{0} [43 544 31 31 0 1 0 1]
set master.mcp.io h>h1{0} [7 622 108 18 0 1 0 1]
set master.mcp.io h>h4{0} [7 597 108 18 0 1 0 1]
set master.mcp.io h>h4{0} [0]
set master.mcp.io h>h11{0} [7 507 108 18 0 1 0 1]
set master.mcp.env h>379 [7 598 108 18 0 1 0 1]
set master.mcp.env h>h4{0} [0]
set master.mcp.env h>h10{0} [7 507 108 18 0 1 0 1]
set master.mcp.env h>h11{0} [7 481 108 18 0 1 0 1]
set master.mcp.fx h>405 [7 574 108 18 0 1 0 1]
set master.mcp.fx h>h4{0} [7 547 108 18 0 1 0 1]
set master.mcp.fx h>h4{0} [0]
set master.mcp.fx h>h12{0} [7 455 108 18 0 1 0 1]
set master.mcp.fxbyp h>405 [88 574 19 18 0 1 0 1]
set master.mcp.fxbyp h>h4{0} [88 547 19 18 0 1 0 1]
set master.mcp.fxbyp h>h4{0} [0]
set master.mcp.fxbyp h>h12{0} [88 455 19 18 0 1 0 1]
set master.mcp.extmixer.position h>h4{0} [6 10 104 632 0 0 0 1]
set master.mcp.extmixer.position h>h6{0} [6 10 104 604 0 0 0 1]
set master.mcp.extmixer.position h>h9{0} [6 10 104 520 0 0 0 1]
set master.mcp.extmixer.position h>h10{0} [6 10 104 488 0 0 0 1]
set master.mcp.extmixer.position h>h11{0} [6 10 104 463 0 0 0 1]
set master.mcp.extmixer.position h>h12{0} [6 10 104 437 0 0 0 1]
set master.mcp.fxlist.margin [6 0 5 0 0.5]
set master.mcp.sendlist.margin [5 0 5 0]
clear mcp.*
set sends_offs mcp_wantextmix>1 70 0
set pan_mode h>h14{0} 2 trackpanmode>4 1 0
set pan_offs pan_mode{0}==2 60 0
set mcp.size [72 902]
set mcp.trackidx + [-1 880 73 20 0 1 0 1] folder_offs
set mcp.trackidx.color ?recarm [207 95 95] ?track_selected [195 195 195] [175 175 175]
set mcp.label [5 859 64 18 0 1 0 1]
set mcp.label.margin [5 0 5 0 0.5]
set mcp.label.color ?recarm [207 95 95] [160 160 160]
set mcp.mute [6 837 31 23 0 1 0 1]
set mcp.solo [36 837 31 23 0 1 0 1]
set mcp.recarm [47 806 33 23 0 1 0 1]
set mcp.recmon [33 810 15 18 0 1 0 1]
set mcp.meter + [45 658 20 144 0 1 0 1] inf_offs
set mcp.meter.scale.color.unlit.top [0 0 0]
set mcp.meter.readout.color [0]
set mcp.volume - [2 650 29 181 0 1 0 1] / [p5{0}] 2
set mcp.volume.label h>h4{0} [8 621 72 42 0 1 0 1]
set mcp.volume.label.color ?track_selected [22 22 22] [17 17 17]
set mcp.phase h>h4{0} [44 633 22 20 0 1 0 1]
set mcp.pan h>330 [21 596 31 31 0 1 0 1]
set mcp.pan h>h4{0} [21 572 31 31 0 1 0 1]
set mcp.pan h>h0{0} pan_mode{0}==1 [1 592 72 19 0 1 0 1]
set mcp.pan h>h4{0} pan_mode{0}==1 [1 567 72 19 0 1 0 1]
set mcp.pan.fadermode [1]
set mcp.pan pan_mode{0}==2 - mcp.pan [10]
set mcp.pan.label h>h0{0} [6 633 61 18 0 1 0 1]
set mcp.pan.label h>h4{0} [6 609 61 18 0 1 0 1]
set mcp.pan.label.color [91 181 54]
set mcp.width h>h4{0} [32 536 31 31 0 1 0 1]
set mcp.width h>328 pan_mode{0}==1 [1 612 72 19 0 1 0 1]
set mcp.width h>h4{0} pan_mode{0}==1 [1 587 72 19 0 1 0 1]
set mcp.width pan_mode{0}==0 [0]
set mcp.width.label h>394 [5 532 63 18 0 1 0 1]
set mcp.width.label h>h4{0} [5 507 63 18 0 1 0 1]
set mcp.width.label.margin pan_mode{0}==1 [0 1 0 0 0.5] [7 0 7 0 0.5]
set mcp.width.label.color [198 176 64]
set mcp.width.label pan_mode{0}<1 [0]
set mcp.recinput h>h0{0} [6 633 61 18 0 1 0 1]
set mcp.recinput h>h4{0} [6 609 61 18 0 1 0 1]
set mcp.recinput h>h13{0} [5 470 62 18 0 1 0 1]
set mcp.recinput h>h14{0} [5 403 62 18 0 1 0 1]
set mcp.recinput.color [102 165 215]
set mcp.recinput !recarm h<=h13{0} [0]
set mcp.fxin h>h0{0} [55 633 16 19 0 1 0 1]
set mcp.fxin h>h4{0} [55 609 16 19 0 1 0 1]
set mcp.fxin h>h14{0} [55 403 16 19 0 1 0 1]
set mcp.fxin !recarm h<h14{0} [0]
set mcp.io h>h1{0} [5 567 70 18 0 1 0 1]
set mcp.io h>h4{0} [5 543 70 18 0 1 0 1]
set mcp.io h>h5{0} [0]
set mcp.io h>h7{0} [5 542 70 18 0 1 0 1]
set mcp.io h>h14{0} [5 541 70 18 0 1 0 1]
set mcp.env h>h2{0} [5 543 70 18 0 1 0 1]
set mcp.env h>h4{0} [5 518 70 18 0 1 0 1]
set mcp.env h>h5{0} [0]
set mcp.env h>h6{0} [5 542 70 18 0 1 0 1]
set mcp.env h>h7{0} [5 518 70 18 0 1 0 1]
set mcp.env h>h14{0} [5 515 70 18 0 1 0 1]
set mcp.fx h>h3{0} [5 519 70 18 0 1 0 1]
set mcp.fx h>h4{0} [5 493 70 18 0 1 0 1]
set mcp.fx h>h5{0} [0]
set mcp.fx h>h8{0} [5 494 70 18 0 1 0 1]
set mcp.fx h>h14{0} [5 489 70 18 0 1 0 1]
set mcp.fxbyp h>h3{0} [54 519 14 18 0 1 0 1]
set mcp.fxbyp h>h4{0} [54 493 14 18 0 1 0 1]
set mcp.fxbyp h>h5{0} [0]
set mcp.fxbyp h>h8{0} [54 494 14 18 0 1 0 1]
set mcp.fxbyp h>h14{0} [54 489 14 18 0 1 0 1]
set mcp.extmixer.mode [1]
set mcp.extmixer.position h>h5{0} [5 10 64 549 0 0 0 1]
set mcp.extmixer.position h>h6{0} [5 10 64 525 0 0 0 1]
set mcp.extmixer.position h>h7{0} [5 10 64 501 0 0 0 1]
set mcp.extmixer.position h>h8{0} [5 10 64 477 0 0 0 1]
set mcp.extmixer.position h>h13{0} [5 10 64 453 0 0 0 1]
set mcp.extmixer.position h>h14{0} [5 10 64 445 0 0 0 1]
set mcp.io - mcp.io pan_offs@y
set mcp.env - mcp.env pan_offs@y
set mcp.fx - mcp.fx pan_offs@y
set mcp.fxbyp - mcp.fxbyp pan_offs@y
set mcp.extmixer.position - mcp.extmixer.position pan_offs@h
set mcp.fxlist.margin [6 0 5 0 0.5]
set mcp.sendlist.margin [5 0 5 0]
set mcp.fxlist.font [4 17 0 0 2]
set mcp.sendlist.font [4 17 0 0 2]
]=],
-- 36: Reapertips Theme – Light.ReaperThemeZip
[=[
; Reapertips synthetic contract
mcp_pan_zeroline 85000000
set theme_version 3
define_parameter mcp_tint_sel_strength '.' 80
define_parameter mcp_dim_sel_strength '.' 00
define_parameter mcp_sel_strength '.' 10
define_parameter mcp_idx_tint_strength '.' 70
define_parameter mcp_idx_dim_strength '.' 10
define_parameter mcp_idx_sel_strength '.' 50
define_parameter mcp_sel_gradient '.' 1
define_parameter mcp_sidebar_w '.' 86
define_parameter text_luma_thres '.' 120
set mcp_bg_color theme_version>1 [0 0 0 0 61 61 61] [0 0 0 0 51 51 51]
macro drawMcp scale
set mcp.trackidx.color trackidx_bg_luma<=text_luma_thres bright_text_color dark_text_color
set mcp.fxlist.font [list_font row_h 0 0 line_spacing 0 scrollbar_gap scrollbar_size]
set mcp.sendlist.font [list_font row_h 0 0 line_spacing 0 scrollbar_gap scrollbar_size]
set mcp.fxlist.margin + * scale [2 0 2 0 0 14] 0.5@ls
set mcp.sendlist.margin * scale [3 0 0 0 0 14]
set mcp.pan.label.color mcp_text_color
set mcp.width.label.margin + + 0.5@ls * 2 stereo_pan_sym_offs@w main_font_voffs@y
set mcp.volume.label.color theme_version>1 [200 200 200] [100 100 100]
set mcp.meter.readout.color !labels_mode [0] theme_version>1 [140 140 140 255 255 183 171 255] [100 100 100 255 255 183 171 255]
set mcp.meter.rmsreadout.color mcp.meter.readout.color
set mcp.meter.scale.color.unlit.top !labels_mode [0] ?recarm [255 64 0 255 0 0 0 0] theme_version>1 [255 255 255 180 0 0 0 0] [255 255 255 60 0 0 0 0]
set mcp.recinput.color ?track_selected [225 225 225] [200 200 200]
set mcp.fxin in_sec{w}<hide_input_fx_w [0] h<hide_input_fx_h [0] + + [in_sec mcp.recinput] * scale [0 16 75 12] / - in_sec{w} * scale 75 2@x
set mcp.label.color label_text_color
clear mcp.*
macro drawMasterMcp scale
set master.mcp.volume.label.color theme_version>1 [200 200 200] [100 100 100]
set master.mcp.meter.rmsreadout.color master.mcp.meter.readout.color
set master.mcp.meter.scale.color.unlit.top ?is_strip [0] theme_version>1 [255 255 255 180 0 0 0 0] [255 255 255 120 0 0 0 0]
set master.mcp.label.color label_text_color
]=],
-- 37: Reapertips Theme.ReaperThemeZip
[=[
; Reapertips synthetic contract
mcp_pan_zeroline 85000000
set theme_version 1
define_parameter mcp_tint_sel_strength '.' 100
define_parameter mcp_dim_sel_strength '.' 20
define_parameter mcp_sel_strength '.' 0
define_parameter mcp_idx_tint_strength '.' 100
define_parameter mcp_idx_dim_strength '.' 25
define_parameter mcp_idx_sel_strength '.' 50
define_parameter mcp_sel_gradient '.' 1
define_parameter mcp_sidebar_w '.' 86
define_parameter text_luma_thres '.' 100
set mcp_bg_color theme_version>1 [0 0 0 0 61 61 61] [0 0 0 0 51 51 51]
macro drawMcp scale
set mcp.trackidx.color trackidx_bg_luma<=text_luma_thres bright_text_color dark_text_color
set mcp.fxlist.font [list_font row_h 0 0 line_spacing 0 scrollbar_gap scrollbar_size]
set mcp.sendlist.font [list_font row_h 0 0 line_spacing 0 scrollbar_gap scrollbar_size]
set mcp.fxlist.margin + * scale [2 0 2 0 0 14] 0.5@ls
set mcp.sendlist.margin * scale [3 0 0 0 0 14]
set mcp.pan.label.color mcp_text_color
set mcp.width.label.margin + + 0.5@ls * 2 stereo_pan_sym_offs@w main_font_voffs@y
set mcp.volume.label.color theme_version>1 [200 200 200] [100 100 100]
set mcp.meter.readout.color !labels_mode [0] theme_version>1 [140 140 140 255 255 183 171 255] [100 100 100 255 255 183 171 255]
set mcp.meter.rmsreadout.color mcp.meter.readout.color
set mcp.meter.scale.color.unlit.top !labels_mode [0] ?recarm [255 64 0 255 0 0 0 0] theme_version>1 [255 255 255 180 0 0 0 0] [255 255 255 60 0 0 0 0]
set mcp.recinput.color ?track_selected [225 225 225] [200 200 200]
set mcp.fxin in_sec{w}<hide_input_fx_w [0] h<hide_input_fx_h [0] + + [in_sec mcp.recinput] * scale [0 16 75 12] / - in_sec{w} * scale 75 2@x
set mcp.label.color label_text_color
clear mcp.*
macro drawMasterMcp scale
set master.mcp.volume.label.color theme_version>1 [200 200 200] [100 100 100]
set master.mcp.meter.rmsreadout.color master.mcp.meter.readout.color
set master.mcp.meter.scale.color.unlit.top ?is_strip [0] theme_version>1 [255 255 255 180 0 0 0 0] [255 255 255 120 0 0 0 0]
set master.mcp.label.color label_text_color
]=],
-- 38: Reapertips Theme_Custom2.ReaperTheme
[=[
; Reapertips synthetic contract
mcp_pan_zeroline 85000000
set theme_version 1
define_parameter mcp_tint_sel_strength '.' 100
define_parameter mcp_dim_sel_strength '.' 20
define_parameter mcp_sel_strength '.' 0
define_parameter mcp_idx_tint_strength '.' 100
define_parameter mcp_idx_dim_strength '.' 25
define_parameter text_luma_thres '.' 100
macro drawMcp scale
clear mcp.*
set fx_sec + [sidebar_sec{2} 0 mcp.size{0}] * scale [0 0 0 33]
set padding * scale stretch_sec_height{0}<padding_reduction_h{0} stretch_sec_height{0}<padding_reduction_h{1} [0 2] [0 3] [0 4]
set mcp.fxlist.font [list_font row_h{0} 0 0 line_spacing{0} 0 scrollbar_size{0} scrollbar_size{1}]
set mcp.sendlist.font [list_font row_h{0} 0 0 line_spacing{0} 0 scrollbar_size{0} scrollbar_size{1}]
set mcp.fxlist.margin + * scale [5 0 4 0 0 14] 0.5@ls
set mcp.sendlist.margin + * scale [6 0 8 0 0 0 14] scale==1.5 0.5@x 0
set mcp.fx + [fx_sec 0 nchan_offs_twothird{0}] * scale ?narrowMode{0} [4 7 28 20] [7 7 43 20]
set mcp.fxbyp + + [mcp.fx mcp.fx nchan_offs_third{0}] [mcp.fx{2}] * scale ?narrowMode{0} [0 0 19 20] [0 0 29 20]
set mcp.pan.label.color mcp_text_color
set mcp.width.label.margin [0 0 0 0 0.5]
set mcp.recinput.color ?track_selected [225 225 225] [200 200 200]
set mcp.fxin ?narrowMode{0} [0] h<hide_inputFX_s{0} [0] + [mcp.recinput mcp.recinput] + [nchan_offs{0}] * scale [0 16 75 12]
set mcp.meter.readout.color !labelsMode{0} [0 0 0 0 0 0 0 0] theme_version>1 [140 140 140 255 255 183 171 255] [100 100 100 255 255 183 171 255]
set mcp.meter.scale.color.unlit.top !labelsMode{0} [0 0 0 0 0 0 0 0] ?recarm [255 64 0 255 0 0 0 0] theme_version>1 [255 255 255 180 0 0 0 0] [255 255 255 60 0 0 0 0]
set mcp.volume ?narrowMode{0} + - + [stretch_sec stretch_sec] [nchan_offs_half stretch_sec{3}] * scale [-4 21] * scale [0 0 21 21] - + * [1 1 scale 1] [mcp.meter stretch_sec 21 stretch_sec] [mcp.meter{2} mcp.volume.label{3}] [-2 0 0 mcp.volume.label{3}]
set mcp.volume.label.color mcp.volume.label{h}>2 theme_version>1 [200 200 200] [100 100 100] theme_version>1 [100 100 100] [38 38 38]
set mcp.mute + + [0 padding] [mcp.recmon mcp.recmon] * scale [0 19 21 20]
set mcp.solo + + [0 padding] [mcp.mute mcp.mute] * scale [0 21 21 20]
set mcp.label.color track_name_text_color
set mcp.trackidx.color ?track_selected [24 24 24] .
set mcp.recmode [0]
set mcp.extmixer.mode [1]
macro drawMasterMcp scale
clear master.mcp.*
set master.mcp.volume.label.color master.mcp.volume.label{h}>2 theme_version>1 [70 185 254] [100 100 100] [38 38 38]
set master.mcp.meter.rmsreadout.color [217 217 217 217 0 0 0 0]
set master.mcp.meter.scale.color.unlit.top theme_version>1 [255 255 255 180 0 0 0 0] [255 255 255 120 0 0 0 0]
set master.mcp.label.color [184 184 184]
]=],
-- 39: TK Theme Bit.ReaperTheme
[=[
clear mcp.*
set mcp.size * Scale + [88 400 88] [bitMX{0} 0 bitMX{0}]
set mcp.custom.bitMBg.color ?track_selected [0 0 0 0 46 46 46 255] [0 0 0 0 36 36 36 255]
set mcp.custom.bitMDark.color [0 0 0 0 10 10 10 255]
set mcp.custom.bitMSep + [w 0 0 h] * Scale [-2 0 2 0]
set bitMCol ?trackcolor_valid [0 0 0 0 trackcolor_r trackcolor_g trackcolor_b 255] [0 0 0 0 87 87 85 255]
set mcp.custom.bitMBar + [0 h w 0] * Scale [0 -6 -1 6]
set bitMSplit trackpanmode>=5 h>=bitMSplitNeed{0} [1] [0] [0]
set bitMShift * bitMSplit{0} * Scale{0} 21
set bitMHeadH h>=bitMNeedOut{0} * Scale{0} 40 bitMHeadFill{0}
set mcp.custom.bitMHead + [0 0 w bitMHeadH{0}] * Scale [0 0 -1 0]
set mcp.label.color ?trackcolor_valid bitLum{0}>150 [24 24 24] [245 245 245] [235 235 235]
set mcp.trackidx.color mcp.label.color
set bitMSelCol [0 0 0 0 200 200 200 255]
set mcp.custom.bitMSelR ?track_selected + [w 0 0 bitMHeadH{0}] * Scale [-2 0 1 0] [0]
set bitMBoxY + h * Scale{0} -139
set bitMDbY + h * Scale{0} -160
set bitMPanY + + h * Scale{0} -181 * -1 bitMShift{0}
set bitMWidY + h * Scale{0} -181
set bitMKeyY + + h * Scale{0} -204 * -1 bitMShift{0}
set bitMOutY + + h * Scale{0} -224 * -1 bitMShift{0}
set bitMInY + + h * Scale{0} -240 * -1 bitMShift{0}
set bitMSndY + + h * Scale{0} -282 * -1 bitMShift{0}
set bitMDevY * Scale{0} 41
set bitMListY * Scale{0} 55
set bitMInnerW + w * Scale{0} -5
set mcp.custom.bitMPlus h>=bitMNeedDev{0} * Scale [4 44 10 10] [0]
set mcp.fxlist.font Scale{0}==1 [2 20 80 200] Scale{0}==1.25 [18 25 100 250] Scale{0}==1.5 [7 30 120 300] [12 40 160 400]
set mcp.sendlist.font Scale{0}==1 [2 14 80 200] Scale{0}==1.25 [18 18 100 250] Scale{0}==1.5 [7 21 120 300] [12 28 160 400]
set mcp.fxlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [18 0 4 0 0 0 20 2]
set mcp.extmixer.mode [1]
set mcp.recmon h>=bitMNeedIn{0} + [0 bitMInY] * Scale [4 0 16 16] [0]
set mcp.recinput h>=bitMNeedIn{0} + [0 bitMInY] * Scale + [20 0 64 16] [0 0 bitMX{0} 0] [0]
set mcp.recinput.color [215 215 215]
set mcp.io h>=bitMNeedOut{0} + [0 bitMOutY] * Scale [4 0 76 16] [0]
set mcp.phase h>=bitMNeedSnd{0} + [0 bitMSndY] * Scale [9 2 16 16] [0]
set mcp.custom.bitMMinus h>=bitMNeedSnd{0} + [0 bitMSndY] * Scale [30 2 22 16] [0]
set mcp.env h>=bitMNeedSnd{0} + [0 bitMSndY] * Scale [56 2 22 16] [0]
set mcp.recarm + [0 bitMKeyY] * Scale + [4 0 26 20] [bitMRo{0} 0 bitMK{0} 0]
set mcp.solo + [0 bitMKeyY] * Scale + [31 0 26 20] [bitMSo{0} 0 bitMK{0} 0]
set mcp.mute + [0 bitMKeyY] * Scale + [58 0 26 20] [bitMMo{0} 0 bitMK{0} 0]
set mcp.pan + [0 bitMPanY] * Scale + [4 0 80 18] [0 0 bitMX{0} 0]
set mcp.pan.fadermode [1]
set mcp.width bitMSplit{0}>0 + [0 bitMWidY] * Scale + [4 0 80 18] [0 0 bitMX{0} 0] [0]
set mcp.custom.bitMVolBg + [0 bitMDbY] * Scale + [4 0 80 18] [0 0 bitMX{0} 0]
set mcp.custom.bitMVolBg.color [0 0 0 0 3 3 3 255]
set mcp.volume.label.margin * [Scale Scale Scale Scale 1] [0 0 5 0 1]
set mcp.volume.label.color [255 98 64]
set mcp.custom.bitMMtrBg + [0 bitMBoxY] * Scale + [4 0 80 130] [0 0 bitMX{0} 0]
set mcp.custom.bitMScale + [0 bitMBoxY] * Scale + [4 3 26 124] [bitMH{0} 0 0 0]
set mcp.meter + [0 bitMBoxY] * Scale + [31 3 13 124] [bitMH{0} 0 0 0]
set mcp.meter.readout.color [0 0 0 0 0 0 0 0]
set mcp.meter.scale.color.unlit.top [0 0 0 0 0 0 0 0]
set mcp.volume + [0 bitMBoxY] * Scale + [46 3 31 124] [bitMH{0} 0 0 0]
set mcp.volume.fadermode [1]
clear master.mcp.*
set master.mcp.size * Scale + [88 400 88] [bitMX{0} 0 bitMX{0}]
set master.mcp.label.color ?trackcolor_valid bitLum{0}>150 [24 24 24] [245 245 245] [235 235 235]
set master.mcp.env h>=bitMNeedSnd{0} + [0 bitMSndY] * Scale [56 2 22 16] [0]
set master.mcp.custom.bitMRecDis + [0 bitMKeyY] * Scale + [4 0 26 20] [bitMRo{0} 0 bitMK{0} 0]
set master.mcp.pan + [0 bitMPanY] * Scale + [4 0 80 18] [0 0 bitMX{0} 0]
set master.mcp.volume.label.color [255 98 64]
set master.mcp.meter.scale.color.unlit.top [0 0 0 0 0 0 0 0]
set master.mcp.volume + [0 bitMBoxY] * Scale + [46 3 31 124] [bitMH{0} 0 0 0]
set master.mcp.io [0]
macro drawMcp Scale
]=],
-- 40: TK Theme Dark.ReaperTheme
[=[
macro drawMcp thisLayout
mcp_pan_zeroline 85000000
define_parameter textBrightness '.' 100
define_parameter colorTrackLabels '.' 1
define_parameter customColorDepthParam '.' 30
define_parameter selectStrength '.' 25
define_parameter selInvertLabels '.' 0
define_parameter selDot '.' 1
define_parameter tcpBgColR '.' 37
define_parameter mcpDivOpacity '.' 80
define_parameter mcpBgColR '.' 37
define_parameter mcpBgColG '.' 41
define_parameter mcpBgColB '.' 48
clear mcp.*
set sectionBottomH * Scale + 52 thisMcpfolderIndent{0}
set mcp.custom.sectionTop mcpForm{0}==3 + [tkSbX 0 mcpWidth{0}] * Scale tkHUn{0}>Layout##thisLayout##-mcpNormalShowSecIn{0} [0 0 0 54] [0]
set mcp.custom.recinputBg_h mcpForm{0}==3 !mcp.custom.sectionTop{3} [0] + [mcp.custom.sectionTop] + [0 0 mcpWidth{0}] * Scale [8 8 -16 20]
set mcp.custom.recmodeBg_h mcpForm{0}==3 !mcp.custom.sectionTop{3} [0] + [mcp.custom.sectionTop] * Scale [8 30 40 20]
set mcp.fxin mcpForm{0}==3 !mcp.custom.sectionTop{3} [0] + + [mcp.custom.sectionTop] [mcp.custom.sectionTop{2}] * Scale [-28 30 20 20]
set mcp.custom.sectionPan mcpForm{0}==3 + + [tkSbX 0 mcpWidth{0}] [0 mcp.custom.sectionTop{3}] tkHUn{0}<Layout##thisLayout##-mcpNormalShowSecPan{0} [0] * Scale tkMKnSec{0}>0 [0 0 0 48] [0 0 0 38]
set mcp.pan.label mcpForm{0}==3 mcp.custom.sectionPan{3}==0 [0] + [mcp.custom.sectionPan mcp.custom.sectionPan mcp.custom.sectionPan] * Scale [0 4 0 16]
set mcp.pan.label.color mcpForm{0}==3 * textBrightnessMult{0} [121 156 169]
set mcp.pan mcpForm{0}==3 mcp.custom.sectionPan{3}==0 [0] trackpanmode==6 + [mcp.custom.sectionPan mcp.custom.sectionPan mcp.custom.sectionPan] * Scale [6 17 -12 10] trackpanmode>=4 + + [mcp.custom.sectionPan mcp.custom.sectionPan] [0 0 tkMcpPanH{0}] * Scale [6 16 0 20] + [mcp.custom.sectionPan mcp.custom.sectionPan mcp.custom.sectionPan] * Scale [6 16 -12 20]
set mcp.width mcpForm{0}==3 mcp.custom.sectionPan{3}==0 [0] trackpanmode==6 + [mcp.custom.sectionPan mcp.custom.sectionPan mcp.custom.sectionPan] * Scale [6 27 -12 10] trackpanmode>=4 + + + [mcp.custom.sectionPan mcp.custom.sectionPan] [tkMcpPanH{0}] [0 0 tkMcpPanH{0}] * Scale [6 16 0 20] [0]
set mcp.width.label.margin mcpForm{0}==3 * [Scale Scale Scale Scale 1] [0 2 12 0 1]
set mcpIoH 20
set mcpEnvH 20
set previous mcpForm{0}==3 + [mcp.custom.sectionButtons mcp.custom.sectionButtons] * Scale [2 10 0 0]
mcpFollow mcp.mute 20 20 0 1 3
mcpFollow mcp.solo 20 20 0 1 3
mcpFollow mcp.fxGroup 20 40 0 0 3
mcpFollow mcp.io 20 mcpIoH{0} 0 0 3
mcpFollow mcp.env 20 mcpEnvH{0} 0 0 3
mcpFollow mcp.phase 20 20 0 0 3
set mcp.meter mcpForm{0}==3 + + * Scale [10 10 -38 -42] [mcp.custom.mcpDarkBox mcp.custom.mcpDarkBox mcp.custom.mcpDarkBox mcp.custom.mcpDarkBox] * [0 1 0 -1] [0 mcp.volume.label{3} 0 mcp.volume.label{3}]
set mcp.volume mcpForm{0}==3 + + [mcp.custom.mcpDarkBox mcp.custom.mcpDarkBox 0 mcp.custom.mcpDarkBox] + [mcp.custom.mcpDarkBox{2}] * Scale [-26 10 25 -42] * [0 1 0 -1] [0 mcp.volume.label{3} 0 mcp.volume.label{3}]
set mcp.recarm mcpForm{0}==3 + + [mcp.volume mcp.volume] * [0.5 1] [mcp.volume{2} mcp.volume{3}] * Scale [-12 4 24 20]
set mcp.recmon mcpForm{0}==3 + + + [mcp.meter mcp.meter] * Scale [-10 4 20 20] [0 mcp.meter{3}] * 0.5 [mcp.meter{2}]
set mcp.volume.label.color * textBrightnessMult{0} [121 156 169]
set mcp.meter.readout.color !Layout##thisLayout##-mcpMeterReadout{0} [0 0 0 0 0 0 0 0] * textBrightnessMult{0} [121 156 169 255 255 255 255 255]
set mcp.meter.scale.color.unlit.top !showMcpMeterVals{0} [0 0 0 0 0 0 0 0] ?recarm [255 64 0 255 0 0 0 0] + * - textBrightnessMult{0} 1 [0 0 0 100] [255 255 255 60 0 0 0 0]
set mcp.custom.mcpNameBg mcpForm{0}==3 + + [0 mcp.custom.sectionBottom mcpWidth] * Scale + [0 0 0 28] [0 0 0 mcpFolderBalance{0}] [0 0 sidebarWidth]
set mcp.label.margin mcpForm{0}==3 * [Scale Scale Scale Scale 1] [8 4 8 0 0.5]
set mcp.custom.mcpIdxBg mcpForm{0}==3 + + [0 mcp.custom.mcpNameBg mcpWidth] * Scale [0 4 0 20] [0 mcp.custom.mcpNameBg{3} sidebarWidth]
set mcp.recinput.color * textBrightnessMult{0} [121 156 169]
set mcp.label.color ?recarm [255 59 107] ?tkNameAccent [54 185 255] ?trackcolor_valid ?colorTrackLabels cColorTextOnDark * textBrightnessMult{0} [200 200 200] * textBrightnessMult{0} [200 200 200]
set mcp.trackidx.color tkMcNumBright{0}>128 - [150 150 150] * textBrightnessMult{0} [100 100 100] + * textBrightnessMult{0} [110 110 110] [120 120 120]
set mcp.fxlist.font + * Scale [1 18 80 80] Scale{0}==1 [0] Scale{0}==1.5 [5] [10]
set mcp.fxlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [3 0 4 6 0.5 0 20 2]
set mcp.sendlist.font + * Scale [1 18 80 80] Scale{0}==1 [0] Scale{0}==1.5 [5] [10]
set mcp.sendlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [2 0 0 0 0 0 0 0 2]
set tkMcGlI * Scale [tkMcGM{0} tkMcGM{0} tkMcGM2{0} tkMcGMn{0}]
set tkMcpCol ?trackcolor_valid [0 0 0 0 trackcolor_r trackcolor_g trackcolor_b 255] [0 0 0 0 58 86 98 255]
set mcp.custom.tkVolLine !mcp.volume{2} [0] mcp.volume{3}<mcpVolKnobH{0} [0] + + [mcp.volume mcp.volume 0 mcp.volume] [tkMcpVolC{0}] * Scale [-1.5 0 3 0]
set mcp.custom.tkPanLine mcpForm{0}==3 !mcp.pan{2} [0] trackpanmode<6 + [mcp.pan mcp.pan mcp.pan] * Scale [4 8.5 -8 3] [0] [0]
set mcp.custom.tkGlassTop mcpForm{0}>=2 mcp.custom.sectionTop{3}>0 + mcp.custom.sectionTop tkMcGlI [0] [0]
set mcp.custom.tkGlassMain mcpForm{0}==3 + [tkSbX mcp.custom.mcpDarkBox{1} mcpWidth{0} mcp.custom.mcpDarkBox{3}] tkMcGlI mcpForm{0}==2 + mcp.custom.mcpDarkBox tkMcGlI + mcp.custom.mcpDarkBox * Scale [1 0 -2 0]
set mcp.custom.mcpSelBox.color + * / selectStrength{0} 100 [0 0 0 0 0 0 0 255] [0 0 0 0 255 255 255]
define_parameter LayoutA-verboseMcp '.' 0
define_parameter LayoutA-mcpMeterReadout '.' 1
define_parameter LayoutA-mcpMeterVals '.' 0
define_parameter LayoutA-mcpMeterValsSel '.' 0
define_parameter LayoutA-mcpMeterValsRecarm '.' 1
define_parameter LayoutA-mcpNormalDarkButtons '.' 1
define_parameter LayoutA-mcpNormalShowSecIn '.' 300
define_parameter LayoutA-mcpNormalShowSecPan '.' 200
define_parameter LayoutA-mcpNormalShowRoute '.' 1
define_parameter LayoutA-mcpNormalShowSecFx '.' 1
define_parameter LayoutA-mcpNormalShowEnv '.' 1
define_parameter LayoutA-mcpNormalShowPhase '.' 1
define_parameter masterMcpMeterVals '.' 1
define_parameter masterMcpBgColR '.' 37
define_parameter masterMcpBgColG '.' 41
define_parameter masterMcpBgColB '.' 48
set master.mcp.custom.sectionPan + [0 0 master.mcp.size{0}] * Scale tkMMNoPan{0}>0 [0 0 0 0] tkMMKnSec{0}>0 [0 0 0 48] [0 0 0 38]
set tkMBtmH * Scale 32
set tkMBtnW * Scale 32
set previous + [master.mcp.custom.sectionButtons master.mcp.custom.sectionButtons] * Scale [4 10 0 0]
masterMcpFollow master.mcp.mono 20 masterMcpMonoH{0} 0 1
masterMcpFollow master.mcp.mute 20 20 -2 0
masterMcpFollow master.mcp.solo 20 20 0 1
masterMcpFollow master.mcp.io 20 masterMcpIoH{0} 0 0
masterMcpFollow master.mcp.fxGroup 20 40 0 0
masterMcpFollow master.mcp.env 20 masterMcpEnvH{0} 0 0
set master.mcp.volume.label + [master.mcp.custom.darkBox master.mcp.custom.darkBox master.mcp.custom.darkBox 0] !masterMcpVals{0} [0] * Scale [0 4 0 20]
set master.mcp.volume.label.color * textBrightnessMult{0} [121 156 169]
set master.mcp.meter + master.mcp.custom.darkBox * Scale !masterMcpVals{0} [8 10 -38 -18] [8 24 -38 -32]
set master.mcp.meter.scale.color.unlit.top !masterMcpMeterVals{0} [0 0 0 0 0 0 0 0] * textBrightnessMult{0} [255 255 255 120 0 0 0 0]
set master.mcp.meter.rmsreadout.color !masterMcpMeterVals{0} [0 0 0] * textBrightnessMult{0} [42 168 116]
set master.mcp.volume + + [master.mcp.meter master.mcp.meter 0 master.mcp.meter] [master.mcp.meter{2}] * Scale [4 0 25]
set master.mcp.label.color * textBrightnessMult{0} [198 241 255]
set master.mcp.custom.tkVolLine.color tkMLine
set master.mcp.custom.tkGlassMain + [0 master.mcp.custom.sectionPan{3} master.mcp.size{0} tkMDbH{0}] * Scale [4 4 -8 -4]
set master.mcp.custom.tkGlassName !master.mcp.label{3} [0] + master.mcp.label * Scale [4 4 -8 -8]
set master.mcp.custom.tkVolLine.color [0 0 0 0 205 212 222 255]
set mcpForm mcpForm{0}==3
set mcp.custom.sectionPan Layout##thisLayout##-mcpNormalShowSecPan
set mcp.custom.sectionTop Layout##thisLayout##-mcpNormalShowRoute
endmacro
]=],
-- 41: TK Theme Light.ReaperTheme
[=[
macro drawMcp thisLayout
mcp_pan_zeroline 85000000
define_parameter textBrightness '.' 100
define_parameter colorTrackLabels '.' 1
define_parameter customColorDepthParam '.' 30
define_parameter selectStrength '.' 25
define_parameter selInvertLabels '.' 0
define_parameter selDot '.' 1
define_parameter tcpBgColR '.' 213
define_parameter mcpDivOpacity '.' 80
define_parameter mcpBgColR '.' 213
define_parameter mcpBgColG '.' 217
define_parameter mcpBgColB '.' 223
clear mcp.*
set sectionBottomH * Scale + 52 thisMcpfolderIndent{0}
set mcp.custom.sectionTop mcpForm{0}==3 + [tkSbX 0 mcpWidth{0}] * Scale tkHUn{0}>Layout##thisLayout##-mcpNormalShowSecIn{0} [0 0 0 54] [0]
set mcp.custom.recinputBg_h mcpForm{0}==3 !mcp.custom.sectionTop{3} [0] + [mcp.custom.sectionTop] + [0 0 mcpWidth{0}] * Scale [8 8 -16 20]
set mcp.custom.recmodeBg_h mcpForm{0}==3 !mcp.custom.sectionTop{3} [0] + [mcp.custom.sectionTop] * Scale [8 30 40 20]
set mcp.fxin mcpForm{0}==3 !mcp.custom.sectionTop{3} [0] + + [mcp.custom.sectionTop] [mcp.custom.sectionTop{2}] * Scale [-28 30 20 20]
set mcp.custom.sectionPan mcpForm{0}==3 + + [tkSbX 0 mcpWidth{0}] [0 mcp.custom.sectionTop{3}] tkHUn{0}<Layout##thisLayout##-mcpNormalShowSecPan{0} [0] * Scale tkMKnSec{0}>0 [0 0 0 48] [0 0 0 38]
set mcp.pan.label mcpForm{0}==3 mcp.custom.sectionPan{3}==0 [0] + [mcp.custom.sectionPan mcp.custom.sectionPan mcp.custom.sectionPan] * Scale [0 4 0 16]
set mcp.pan.label.color mcpForm{0}==3 * textBrightnessMult{0} [65 92 104]
set mcp.pan mcpForm{0}==3 mcp.custom.sectionPan{3}==0 [0] trackpanmode==6 + [mcp.custom.sectionPan mcp.custom.sectionPan mcp.custom.sectionPan] * Scale [6 17 -12 10] trackpanmode>=4 + + [mcp.custom.sectionPan mcp.custom.sectionPan] [0 0 tkMcpPanH{0}] * Scale [6 16 0 20] + [mcp.custom.sectionPan mcp.custom.sectionPan mcp.custom.sectionPan] * Scale [6 16 -12 20]
set mcp.width mcpForm{0}==3 mcp.custom.sectionPan{3}==0 [0] trackpanmode==6 + [mcp.custom.sectionPan mcp.custom.sectionPan mcp.custom.sectionPan] * Scale [6 27 -12 10] trackpanmode>=4 + + + [mcp.custom.sectionPan mcp.custom.sectionPan] [tkMcpPanH{0}] [0 0 tkMcpPanH{0}] * Scale [6 16 0 20] [0]
set mcp.width.label.margin mcpForm{0}==3 * [Scale Scale Scale Scale 1] [0 2 12 0 1]
set mcpIoH 20
set mcpEnvH 20
set previous mcpForm{0}==3 + [mcp.custom.sectionButtons mcp.custom.sectionButtons] * Scale [2 10 0 0]
mcpFollow mcp.mute 20 20 0 1 3
mcpFollow mcp.solo 20 20 0 1 3
mcpFollow mcp.fxGroup 20 40 0 0 3
mcpFollow mcp.io 20 mcpIoH{0} 0 0 3
mcpFollow mcp.env 20 mcpEnvH{0} 0 0 3
mcpFollow mcp.phase 20 20 0 0 3
set mcp.meter mcpForm{0}==3 + + * Scale [10 10 -38 -42] [mcp.custom.mcpDarkBox mcp.custom.mcpDarkBox mcp.custom.mcpDarkBox mcp.custom.mcpDarkBox] * [0 1 0 -1] [0 mcp.volume.label{3} 0 mcp.volume.label{3}]
set mcp.volume mcpForm{0}==3 + + [mcp.custom.mcpDarkBox mcp.custom.mcpDarkBox 0 mcp.custom.mcpDarkBox] + [mcp.custom.mcpDarkBox{2}] * Scale [-26 10 25 -42] * [0 1 0 -1] [0 mcp.volume.label{3} 0 mcp.volume.label{3}]
set mcp.recarm mcpForm{0}==3 + + [mcp.volume mcp.volume] * [0.5 1] [mcp.volume{2} mcp.volume{3}] * Scale [-12 4 24 20]
set mcp.recmon mcpForm{0}==3 + + + [mcp.meter mcp.meter] * Scale [-10 4 20 20] [0 mcp.meter{3}] * 0.5 [mcp.meter{2}]
set mcp.volume.label.color * textBrightnessMult{0} [65 92 104]
set mcp.meter.readout.color !Layout##thisLayout##-mcpMeterReadout{0} [0 0 0 0 0 0 0 0] * textBrightnessMult{0} [16 48 61 255 255 255 255 255]
set mcp.meter.scale.color.unlit.top !showMcpMeterVals{0} [0 0 0 0 0 0 0 0] ?recarm [255 64 0 255 0 0 0 0] + * - textBrightnessMult{0} 1 [0 0 0 100] [0 0 0 120 0 0 0 0]
set mcp.custom.mcpNameBg mcpForm{0}==3 + + [0 mcp.custom.sectionBottom mcpWidth] * Scale + [0 0 0 28] [0 0 0 mcpFolderBalance{0}] [0 0 sidebarWidth]
set mcp.label.margin mcpForm{0}==3 * [Scale Scale Scale Scale 1] [8 4 8 0 0.5]
set mcp.custom.mcpIdxBg mcpForm{0}==3 + + [0 mcp.custom.mcpNameBg mcpWidth] * Scale [0 4 0 20] [0 mcp.custom.mcpNameBg{3} sidebarWidth]
set mcp.recinput.color * textBrightnessMult{0} [65 92 104]
set mcp.label.color ?recarm [200 30 60] ?tkNameAccent [10 127 208] ?trackcolor_valid ?colorTrackLabels + * 0.45 [trackcolor_r trackcolor_g trackcolor_b] * 0.55 [16 48 61] * textBrightnessMult{0} [16 48 61] * textBrightnessMult{0} [16 48 61]
set mcp.trackidx.color tkMcNumBright{0}>128 - [150 150 150] * textBrightnessMult{0} [100 100 100] + * textBrightnessMult{0} [110 110 110] [120 120 120]
set mcp.fxlist.font + * Scale [1 18 80 80] Scale{0}==1 [0] Scale{0}==1.5 [5] [10]
set mcp.fxlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [3 0 4 6 0.5 0 20 2]
set mcp.sendlist.font + * Scale [1 18 80 80] Scale{0}==1 [0] Scale{0}==1.5 [5] [10]
set mcp.sendlist.margin * [Scale Scale Scale Scale 1 Scale Scale Scale] [2 0 0 0 0 0 0 0 2]
set tkMcGlI * Scale [tkMcGM{0} tkMcGM{0} tkMcGM2{0} tkMcGMn{0}]
set tkMcpCol ?trackcolor_valid [0 0 0 0 trackcolor_r trackcolor_g trackcolor_b 255] [0 0 0 0 138 158 169 255]
set mcp.custom.tkVolLine !mcp.volume{2} [0] mcp.volume{3}<mcpVolKnobH{0} [0] + + [mcp.volume mcp.volume 0 mcp.volume] [tkMcpVolC{0}] * Scale [-1.5 0 3 0]
set mcp.custom.tkPanLine mcpForm{0}==3 !mcp.pan{2} [0] trackpanmode<6 + [mcp.pan mcp.pan mcp.pan] * Scale [4 8.5 -8 3] [0] [0]
set mcp.custom.tkGlassTop mcpForm{0}>=2 mcp.custom.sectionTop{3}>0 + mcp.custom.sectionTop tkMcGlI [0] [0]
set mcp.custom.tkGlassMain mcpForm{0}==3 + [tkSbX mcp.custom.mcpDarkBox{1} mcpWidth{0} mcp.custom.mcpDarkBox{3}] tkMcGlI mcpForm{0}==2 + mcp.custom.mcpDarkBox tkMcGlI + mcp.custom.mcpDarkBox * Scale [1 0 -2 0]
set mcp.custom.mcpSelBox.color + * / selectStrength{0} 100 [0 0 0 0 0 0 0 255] [0 0 0 0 10 127 208]
define_parameter LayoutA-verboseMcp '.' 0
define_parameter LayoutA-mcpMeterReadout '.' 1
define_parameter LayoutA-mcpMeterVals '.' 0
define_parameter LayoutA-mcpMeterValsSel '.' 0
define_parameter LayoutA-mcpMeterValsRecarm '.' 1
define_parameter LayoutA-mcpNormalDarkButtons '.' 1
define_parameter LayoutA-mcpNormalShowSecIn '.' 300
define_parameter LayoutA-mcpNormalShowSecPan '.' 200
define_parameter LayoutA-mcpNormalShowRoute '.' 1
define_parameter LayoutA-mcpNormalShowSecFx '.' 1
define_parameter LayoutA-mcpNormalShowEnv '.' 1
define_parameter LayoutA-mcpNormalShowPhase '.' 1
define_parameter masterMcpMeterVals '.' 1
define_parameter masterMcpBgColR '.' 213
define_parameter masterMcpBgColG '.' 217
define_parameter masterMcpBgColB '.' 223
set master.mcp.custom.sectionPan + [0 0 master.mcp.size{0}] * Scale tkMMNoPan{0}>0 [0 0 0 0] tkMMKnSec{0}>0 [0 0 0 48] [0 0 0 38]
set tkMBtmH * Scale 32
set tkMBtnW * Scale 32
set previous + [master.mcp.custom.sectionButtons master.mcp.custom.sectionButtons] * Scale [4 10 0 0]
masterMcpFollow master.mcp.mono 20 masterMcpMonoH{0} 0 1
masterMcpFollow master.mcp.mute 20 20 -2 0
masterMcpFollow master.mcp.solo 20 20 0 1
masterMcpFollow master.mcp.io 20 masterMcpIoH{0} 0 0
masterMcpFollow master.mcp.fxGroup 20 40 0 0
masterMcpFollow master.mcp.env 20 masterMcpEnvH{0} 0 0
set master.mcp.volume.label + [master.mcp.custom.darkBox master.mcp.custom.darkBox master.mcp.custom.darkBox 0] !masterMcpVals{0} [0] * Scale [0 4 0 20]
set master.mcp.volume.label.color * textBrightnessMult{0} [65 92 104]
set master.mcp.meter + master.mcp.custom.darkBox * Scale !masterMcpVals{0} [8 10 -38 -18] [8 24 -38 -32]
set master.mcp.meter.scale.color.unlit.top !masterMcpMeterVals{0} [0 0 0 0 0 0 0 0] * textBrightnessMult{0} [0 0 0 140 0 0 0 0]
set master.mcp.meter.rmsreadout.color !masterMcpMeterVals{0} [0 0 0] * textBrightnessMult{0} [0 110 70]
set master.mcp.volume + + [master.mcp.meter master.mcp.meter 0 master.mcp.meter] [master.mcp.meter{2}] * Scale [4 0 25]
set master.mcp.label.color * textBrightnessMult{0} [16 48 61]
set master.mcp.custom.tkVolLine.color tkMLine
set master.mcp.custom.tkGlassMain + [0 master.mcp.custom.sectionPan{3} master.mcp.size{0} tkMDbH{0}] * Scale [4 4 -8 -4]
set master.mcp.custom.tkGlassName !master.mcp.label{3} [0] + master.mcp.label * Scale [4 4 -8 -8]
set master.mcp.custom.tkVolLine.color [0 0 0 0 38 42 48 255]
set mcpForm mcpForm{0}==3
set mcp.custom.sectionPan Layout##thisLayout##-mcpNormalShowSecPan
set mcp.custom.sectionTop Layout##thisLayout##-mcpNormalShowRoute
endmacro
]=],
-- 42: WT_Imperial.ReaperTheme
[=[
clear mcp.*
set mcp.size [94 874]
set mcp.meter tracknch<3 [9 7 24 100 0 0 0 0] [2 7 42 100 0 0 0 0]
set mcp.meter.vu.div tracknch<3 [4 0] [1 -1]
set mcp.meter.readout.color [255 255 255 150 250 150 150 255]
set mcp.recinput [44 98 40 10 0 0 0 0]
set mcp.recinput.color ?recarm [255 160 72] [78 91 102]
set mcp.trackidx [2 479 17 13 0 1 0 1]
set mcp.trackidx.margin [0 0 0 1 0.5]
set mcp.trackidx.color ?recarm [255 100 100] [163 171 179]
set mcp.label [21 475 72 20 0 1 0 1]
set mcp.label.margin [3 1 3 1 0.5]
set mcp.label.color [80 80 80]
set mcp.volume [22 556 30 306 0 1 0 1]
set mcp.volume.label [47 21 36 7 0 0 0 0]
set mcp.volume.label.margin [0 0 0 0 1]
set mcp.volume.label.color [80 100 117]
set mcp.pan trackpanmode<4 [29 409 36 36 0 1 0 1] trackpanmode==6 [12 417 27 27 0 1 0 1] [18 400 58 12 0 1 0 1]
set mcp.pan.color [204 204 204 255]
set mcp.pan.label trackpanmode<4 [31 457 32 10 0 1 0 1] trackpanmode==6 [9 455 30 10 0 1 0 1] [12 416 30 10 0 1 0 1]
set mcp.pan.label.color [108 118 123]
set mcp.pan.label.margin [0 0 0 0 0.5]
set mcp.width trackpanmode==5 [18 447 58 12 0 1 0 1] trackpanmode==6 [53 417 27 27 0 1 0 1] [0]
set mcp.width.color [204 204 204 255]
set mcp.width.label trackpanmode==5 [11 432 32 10 0 1 0 1] trackpanmode==6 [51 455 32 10 0 1 0 1] [0]
set mcp.width.label.color [108 118 123]
set mcp.width.label.margin [0 0 0 0 0.5]
set mcp.io [17 137 18 23 0 0 0 0]
set mcp.fxin [60 135 21 24 0 0 0 0]
set mcp.fx [11 211 21 24 0 0 0 0]
set mcp.fxbyp [66 213 18 23 0 0 0 0]
set mcp.recarm [50 293 34 22 0 1 0 1]
set mcp.recmon [16 328 21 24 0 1 0 1]
set mcp.recmode [32 359 22 21 0 1 0 1]
set mcp.phase [71 572 14 14 0 1 0 1]
set mcp.mute [71 608 14 14 0 1 0 1]
set mcp.solo [47 507 35 35 0 1 0 1]
set mcp.folder + + folderstate<0 [0 18] [0] * folderdepth [0 -18] [65 770 26 32 0 1 0 1]
set mcp.env [12 183 12 12 0 0 0 0]
set mcp.extmixer.mode [1]
set mcp.extmixer.position [11 253 72 16 0 0 0 1]
Layout 'fixture terminator'
clear master.mcp.*
set master.mcp.size [118 874]
set master.mcp.meter [20 21 78 131 0 0 0 0]
set master.mcp.meter.vu.div [12 0]
set master.mcp.meter.readout.color [255 255 255 150 250 150 150 255]
set master.mcp.volume.label [56 158 36 7 0 0 0 0]
set master.mcp.volume.label.margin [0 0 0 0 0]
set master.mcp.volume.label.color [80 100 117]
set master.mcp.env [24 183 12 12 0 0 0 0]
set master.mcp.fx [18 211 21 24 0 0 0 0]
set master.mcp.fxbyp [79 213 18 23 0 0 0 0]
set master.mcp.io [88 359 18 23 0 1 0 1]
set master.mcp.pan [40 409 36 36 0 1 0 1]
set master.mcp.pan.color [204 204 204 255]
set master.mcp.pan.label [42 457 32 10 0 1 0 1]
set master.mcp.pan.label.color [108 118 123]
set master.mcp.pan.label.margin [0 0 0 0 0.5]
set master.mcp.label !0 [0 475 117 20 0 1 0 1]
set master.mcp.label.margin [3 1 3 1 0.5]
set master.mcp.label.color [160 160 160]
set master.mcp.solo [64 507 35 35 0 1 0 1]
set master.mcp.mute [82 608 14 14 0 1 0 1]
set master.mcp.menubutton [76 638 26 32 0 1 0 1]
set master.mcp.mono [14 505 42 58 0 1 0 1]
set master.mcp.volume [25 556 30 306 0 1 0 1]
set master.mcp.extmixer.mode [1]
set master.mcp.extmixer.position [14 253 89 16 0 0 0 1]
Layout 'fixture terminator'
]=],
-- 43: WT_Imperial_V5_WIPsnapshot_build.ReaperTheme
[=[
mcp_pan_zeroline 00000000
set need_extmix_h + 4 mcp_wantextmix<=2 38 mcp_wantextmix==3 68 mcp_wantextmix==4 40 mcp_wantextmix==5 61 mcp_wantextmix==6 73 mcp_wantextmix==7 87
set have_extmix_h - - - - - - - h 400 block_top{h} block_auto{h} block_fx{h} block_recmode{h} block_monitor{h} block_pan{h}
set lost_extmixer have_extmix_h{0}<need_extmix_h{0} 1 0
set block_extmixer + + [0 block_top{h}] [0 block_auto{h}] [0 block_fx{h}]
set block_extmixer - - - - - [0 block_extmixer 74 h] [0 0 0 400] [0 0 0 block_extmixer{1}] [0 0 0 block_recmode{h}] [0 0 0 block_monitor{h}] [0 0 0 block_pan{h}]
macro draw_mcp
clear mcp.*
set mcp.size [94 874 0 397]
set h_delta - h mcp.size{y}
set block_top [0 0 0 172]
set block_auto h<dividers_hide{0} [0 0 0 22] [0 0 0 29]
set block_fx [0 0 0 45]
set block_monitor [0 0 0 71]
set block_recmode h<dividers_hide{0} [0 0 0 26] [0 0 0 38]
set block_pan [0 0 0 93]
set block_auto ?lost_extmixer{0} [0] [0 block_top{h} 94 block_auto{h}]
set block_fx ?lost_extmixer{0} [0] + [0 block_auto{h} 94 block_fx] [0 block_top{h}]
set block_recmode ?lost_extmixer{0} [0] + - - [0 h] [0 400] [0 block_pan{h}] * [0 -1 0 1] block_recmode{h}
set block_monitor ?lost_extmixer{0} [0] + - - - [0 h] [0 400] [0 block_recmode{h}] [0 block_pan{h}] * [0 -1 0 1] block_monitor{h}
set block_top ?lost_extmixer{0} [0] [0 0 94 block_top]
set block_pan ?lost_extmixer{0} [0] + - [0 h] [0 400] * [0 -1 0 1] block_pan{h}
set mcp.volume.label block_top{h}<1 [0] [52 22 37 7]
set mcp.volume.label.color [30 150 168]
set mcp.meter block_top{h}<1 [0] [6 6 38 88]
set mcp.meter.readout.color [168 103 80 150 224 110 79 255]
set mcp.meter.scale.color.unlit.top ?recarm [255 0 0 255 0 0 0 255] [64 22 0 0]
set mcp.meter.scale.color.unlit.bottom ?recarm [255 0 89 255 0 0 0 255] [33 0 10 0]
set mcp.recinput block_top{h}<1 [0] [4 100 85 11]
imageshift mcp.recinput recarm 2 2
set mcp.recinput.color ?recarm [255 60 60] [66 113 127]
set mcp.io block_top{h}<1 [0] [18 138 16 16]
set mcp.fxin block_top{h}<1 [0] [61 135 21 21]
set mcp.env block_auto{h}<1 [0] + [0 block_auto] block_auto{h}<27 [9 0 76 23] [9 0 76 30]
set mcp.fx block_fx{h}<1 [0] + [0 block_fx] block_auto{h}<27 [10 0 73 32] [10 0 73 38]
set mcp.fxbyp block_fx{h}<1 [0] + [0 block_fx] block_auto{h}<27 [66 3 16 16] [66 9 16 16]
set mcp.extmixer.mode [1]
set mcp.extmixer.position + block_extmixer [10 2 0 -2]
set mcp.recmon block_monitor{h}<1 [0] + [0 block_monitor] [16 55 21 21]
set mcp.recarm block_monitor{h}<1 [0] + [0 block_monitor] [50 21 34 22]
set mcp.recmode block_recmode{h}<1 [0] + [0 block_recmode] block_recmode{h}<38 [8 0 77 33] [8 4 77 35]
set mcp.pan block_pan{h}<1 [0] + [0 block_pan] trackpanmode<4 [26 25 42 42] trackpanmode==6 [12 35 28 28] [9 23 75 19]
set mcp.pan.fadermode trackpanmode==5 [0] [1]
set mcp.pan.color [204 204 204 255]
set mcp.pan.label block_pan{h}<1 [0] + [0 block_pan] trackpanmode<4 [31 74 32 10] trackpanmode==6 [11 72 30 10] [51 7 31 10]
set mcp.pan.label.color [30 150 168]
set mcp.width block_pan{h}<1 [0] + [0 block_pan] trackpanmode==5 [9 65 75 19] trackpanmode==6 [53 35 28 28] [0]
set mcp.width.fadermode trackpanmode==6 [1] [0]
set mcp.width.label block_pan{h}<1 [0] + [0 block_pan] trackpanmode==5 [51 49 32 10] trackpanmode==6 [51 72 32 10] [0]
set mcp.width.label.color [30 150 168]
set mcp.width.label.margin [0 0 0 0 0.5]
set mcp.label [0 476 94 18 0 1 0 1]
imageshift mcp.label trackcolor_valid 3 3
imageshift mcp.label recarm 2 3
set mcp.label.margin [5 1 5 1 0.5]
set mcp.label.color ?recarm [255 180 180] ?trackcolor_valid + [trackcolor_r trackcolor_g trackcolor_b] [100 100 100] [128 251 255]
set mcp.volume [22 556 30 306 0 1 0 1]
set mcp.phase [71 572 14 14 0 1 0 1]
set mcp.mute [71 608 14 14 0 1 0 1]
set mcp.solo [47 507 35 35 0 1 0 1]
set mcp.trackidx [56 851 29 17 0 1 0 1]
set mcp.trackidx.color ?recarm [200 30 30] [204 204 204]
set dividers_hide 960
set mcp.trackidx.color ?recarm [200 30 30] [80 80 80]
set mcp.sendlist.margin [4 0 3 0 0]
set mcp.pan.label.color [102 102 102]
set mcp.volume.fadermode [1]
set mcp.volume.label.color - mcp.label.color [80 80 80]
set mcp.pan.fadermode [1]
set mcp.meter.readout.color [168 103 80 150 235 189 146 255]
set mcp.meter.scale.color.unlit.top [235 200 178 0 0]
set mcp.recinput.color ?recarm [112 75 52] [168 103 80]
macro draw_mcp_master
clear master.mcp.*
set master.mcp.size [118 874 0 397]
set block_top h<meter_h{x} [0 0 0 0] [0 0 94 174]
set block_auto h<auto_h{x} [0 0 0 0] h<auto_s{x} [11 block_top{h} 94 22] [11 block_top{h} 94 29]
set block_monitor h<monitor_h{x} [0 0 0 0] [0 0 0 109]
set block_pan h<pan_h{x} [0 0 0 0] [0 0 0 93]
set block_insert - - - - + + [0 block_top{h}] [0 block_auto{h} 94 476] [0 0 0 h_delta] [0 0 0 block_top{h}] [0 0 0 block_auto{h}] [0 0 0 block_monitor{h}] [0 0 0 block_pan{h}]
set block_pan + + + [0 block_top{h}] [0 block_auto{h}] [0 block_insert{h}] [12 block_monitor{h} 94 block_pan]
set master.mcp.meter block_top{h}<1 [0] [13 13 92 150]
set master.mcp.meter.rmsreadout.color mcp.meter.scale.color.lit.bottom
set master.mcp.meter.scale.color.unlit.top [33 0 10 0 0 0 0 0]
set master.mcp.volume.label [32 478 79 13 0 1 0 1]
set master.mcp.volume.label.color [128 251 255]
set master.mcp.env block_auto{h}<1 [0] + [block_auto block_auto] block_auto{h}<27 [9 0 76 23] [9 0 76 30]
set master.mcp.fx block_insert{h}<1 [0] h<fx_h{x} [0] + [0 block_insert] block_auto{h}<27 [21 0 73 32] [21 0 73 38]
set master.mcp.fxbyp block_insert{h}<1 [0] h<fx_h{x} [0] + [0 block_insert] block_auto{h}<27 [80 3 16 16] [80 9 16 16]
set master.mcp.extmixer.position block_insert{h}<1 [0] + [0 block_insert 0 block_insert] h<fx_h{x} [10 2 98 -6] master.mcp.fx{h}<38 [10 41 98 -45] [10 47 98 -51]
set master.mcp.io block_monitor{h}<1 [0] [82 346 16 16 0 1 0 1]
set master.mcp.label block_monitor{h}<1 [0] [0 475 3 3 0 1 0 1]
set master.mcp.pan block_pan{h}<1 [0] + [block_pan block_pan] trackpanmode<4 [26 25 42 42] trackpanmode==6 [12 35 28 28] [9 23 75 19]
set master.mcp.pan.fadermode trackpanmode==5 [0] [1]
set master.mcp.pan.label block_pan{h}<1 [0] + [block_pan block_pan] trackpanmode<4 [31 74 32 10] trackpanmode==6 [11 72 30 10] [51 7 31 10]
set master.mcp.width block_pan{h}<1 [0] + [block_pan block_pan] trackpanmode==5 [9 65 75 19] trackpanmode==6 [53 35 28 28] [0]
set master.mcp.width.fadermode trackpanmode==6 [1] [0]
set master.mcp.width.label block_pan{h}<1 [0] + [block_pan block_pan] trackpanmode==5 [51 49 32 10] trackpanmode==6 [51 72 32 10] [0]
set master.mcp.solo [64 507 35 35 0 1 0 1]
set master.mcp.mute [82 608 14 14 0 1 0 1]
set master.mcp.menubutton [76 638 26 32 0 1 0 1]
set master.mcp.mono [14 505 42 58 0 1 0 1]
set master.mcp.volume [25 556 30 306 0 1 0 1]
set meter_h 638
set auto_s 912
set auto_h 887
set fx_h 770
set monitor_h 912
set pan_h 729
draw_mcp
Layout 'a1-- Default'
draw_mcp
]=],
-- 44: iconEX Dark.ReaperTheme
[=[
mcp_pan_zeroline 85000000
set bright 1
define_parameter a1 '.' 0
define_parameter a2 '.' 0
define_parameter mcp_solid_color_Df '.' 1
define_parameter mcplabelbrightness_Df '.' 175
define_parameter mcpdbscales_Df '.' 1
define_parameter a3 '.' 0
define_parameter a4 '.' 0
clear mcp.*
set mcp.extmixer.mode [1]
set mcp.label.color track_selected=1 + solidcolorpress [160 160 160] + solidcolorpress [120 120 120]
macro drawMCP scale fontsize hugestate narrow lttype
set mcp_width hideall=1 [0 0] mcp_fxembed>=1 [114 folderincrease 0 mcp_minheight 112 100] hugestate=1 [114 folderincrease 0 mcp_minheight 112 100] [80 folderincrease 0 mcp_minheight 78 60]
set mcp.size * scale narrow=1 [50 518 0 300 450] [mcp_width{0} 320 0 mcp_minheight mcp_width{4} mcp_width{5}]
set mspwidBP * scale [80 94 114]
set mcp.custom.colrcover * scale [0 0 300 160]
set mcp.custom.trackcolor * scale mcp_solid_color##lttype=3 [0 152 mcp.size{0} 12] [0 150 mcp.size{0} 5]
set mcp.custom.sol1bg mcp_solid_color##lttype=2 mcp_sol1bg_main [0]
set mcp.custom.sol1bgsel mcp_solid_color##lttype<=2 mcp_sol1bg_mainsel [0]
set mcp.custom.colorbg mcp_solid_color##lttype=1 mcp_colorbg_main [0]
set mcp.custom.adjustbgsel mcp_solid_color##lttype=3 mcp_adjustbg_mainsel [0]
set mcp.trackidx * scale [0 300 mcp_width{0} 20 0 1 0 1]
set mcp.trackidx.color ?recarm [255 128 64] ?track_selected [255 255 255] [160 160 160]
set labelpoints * scale [78 18]
set mcp.label [0 labelpoints{0} mcp.size{0} labelpoints{1}]
set mcp_column_anchor w=mspwidBP{2} [86 102] w=mspwidBP{1} [66 102] [52 102]
set mcp.mute * scale h<mcp_flipBP{0} + mcp_column_anchor [-14 64 18 20] + mcp_column_anchor [3 64 20 18]
set mcp.solo * scale h<mcp_flipBP{0} + mcp_column_anchor [4 64 18 20] + mcp_column_anchor [3 82 20 18]
set mcp.recmon * scale folderstate=1 recmon_adjust [50 8 22 20]
set mcp.recmode * scale folderstate=1 recmode_adjust [26 8 20 20]
set mcp.recarm * scale folderstate=1 recarm_adjust [8 8 20 20]
set mcp.recinput * scale folderstate=1 + recinput_adjust [0 0 0 0] [8 54 64 20]
set mcp.recinput.color tcp.recinput.color
set mcp.env * scale [8 31 64 20]
set mcp_meter_main h<mcp_flipBP{0} [6 156 30 30 0 0 0 0] w=mspwidBP{2} [5 158 55 118 0 0 0 1] w=mspwidBP{1} [5 158 35 118 0 0 0 1] [8 156 18 118 0 0 0 1]
set mcp.meter * scale + mcp_meter_main [0 10 0 -10]
set mcp.meter.readout.color [160 160 160 255 255 255 255 255]
set mcp.meter.scale.color.unlit.top mcpdbscales##lttype=1 [100 100 100 120] [0 0 0 0]
set mcpvol_main w=mspwidBP{2} [66 168 19 106 0 0 0 1] w=mspwidBP{1} [46 168 19 106 0 0 0 1] [30 168 19 106 0 0 0 1]
set mcp.volume.margin * scale [0 10 0 10]
set mcpvol_label_main w=mspwidBP{2} [40 280 44 18 0 1 0 1] w=mspwidBP{1} [20 280 44 18 0 1 0 1] [6 279 44 18 0 1 0 1]
set mcppanswitch mcppanslider##lttype=1 [6 126 68 20] [7 124 20 20]
set mcp.pan * scale trackpanmode<4 mcppanswitch [6 124 68 10]
set labelmcpswitch mcppanslider##lttype=1 mcp.pan * scale [29 124 44 20]
set mcp.phase * scale h<mcpphaseBP{0} [0] + mcp_column_anchor [5 154 17 17 0 1 0 1]
set mcp.width.label.margin [0 2*scale 2*scale 0 1]
set mcp.pan.label.color mcppanslider##lttype=1 [255 255 255 120] [120 120 120]
set mcp.pan.fadermode [1]
set mixerwidth [6 136 68 10]
set mcp.io * scale h<mcpphaseBP{1} [0] + mcp_column_anchor [3 177 20 18 0 1 0 1]
set mcp.fxbyp * scale [28 102 18 20]
set mcp.fx * scale [6 102 22 20]
set mcp.fxin * scale [46 102 27 20]
set mcp.fxlist.font [mcpfont1{0} fxlistmcpMRG{0}]
set mcp.fxlist.margin * scale [10 0 5 15 5]
set mcp.sendlist.font [mcpfont1{0} fxlistmcpMRG{0}]
set mcp.sendlist.margin * scale [5 0 5 5 5]
set mcp.label.color track_selected=1 [230 230 230] [mcplabelbrightness##lttype mcplabelbrightness##lttype mcplabelbrightness##lttype 0]
set mcp.recmode [0]
set mcp.label.color track_selected=1 [255 255 255] mbcolor
clear master.mcp.*
set master.mcp.extmixer.position * scale [3 20 73 325 0 0 0 1]
set master.mcp.mono * scale [95 220 20 50 0 1 0 1]
set master.mcp.volume.label.color [160 160 160]
set master.mcp.meter.rmsreadout.color [200 200 200 255 255 255 255 255]
set master.mcp.meter.scale.color.unlit.top mcp.meter.scale.color.unlit.top
set master.mcp.mute + master_mcp_column_anchor * scale [1 22 20 18]
drawMCP 2 2 0 0 _Df
]=],
-- 45: iconEX Hybrid.ReaperThemeZip
[=[
mcp_pan_zeroline 85000000
set bright 1
define_parameter a1 '.' 0
define_parameter a2 '.' 0
define_parameter mcp_solid_color_Df '.' 1
define_parameter mcplabelbrightness_Df '.' 175
define_parameter mcpdbscales_Df '.' 1
define_parameter a3 '.' 0
define_parameter a4 '.' 0
clear mcp.*
set mcp.extmixer.mode [1]
set mcp.label.color track_selected=1 + solidcolorpress [160 160 160] + solidcolorpress [120 120 120]
macro drawMCP scale fontsize hugestate narrow lttype
set mcp_width hideall=1 [0 0] mcp_fxembed>=1 [114 folderincrease 0 mcp_minheight 112 100] hugestate=1 [114 folderincrease 0 mcp_minheight 112 100] [80 folderincrease 0 mcp_minheight 78 60]
set mcp.size * scale narrow=1 [50 518 0 300 450] [mcp_width{0} 320 0 mcp_minheight mcp_width{4} mcp_width{5}]
set mspwidBP * scale [80 94 114]
set mcp.custom.colrcover * scale [0 0 300 160]
set mcp.custom.trackcolor * scale mcp_solid_color##lttype=3 [0 152 mcp.size{0} 12] [0 150 mcp.size{0} 5]
set mcp.custom.sol1bg mcp_solid_color##lttype=2 mcp_sol1bg_main [0]
set mcp.custom.sol1bgsel mcp_solid_color##lttype<=2 mcp_sol1bg_mainsel [0]
set mcp.custom.colorbg mcp_solid_color##lttype=1 mcp_colorbg_main [0]
set mcp.custom.adjustbgsel mcp_solid_color##lttype=3 mcp_adjustbg_mainsel [0]
set mcp.trackidx * scale [0 300 mcp_width{0} 20 0 1 0 1]
set mcp.trackidx.color ?recarm [255 128 64] ?track_selected [170 170 170] [150 150 150]
set labelpoints * scale [78 18]
set mcp.label [0 labelpoints{0} mcp.size{0} labelpoints{1}]
set mcp_column_anchor w=mspwidBP{2} [86 102] w=mspwidBP{1} [66 102] [52 102]
set mcp.mute * scale h<mcp_flipBP{0} + mcp_column_anchor [-14 64 18 20] + mcp_column_anchor [3 64 20 18]
set mcp.solo * scale h<mcp_flipBP{0} + mcp_column_anchor [4 64 18 20] + mcp_column_anchor [3 82 20 18]
set mcp.recmon * scale folderstate=1 recmon_adjust [50 8 22 20]
set mcp.recmode * scale folderstate=1 recmode_adjust [26 8 20 20]
set mcp.recarm * scale folderstate=1 recarm_adjust [8 8 20 20]
set mcp.recinput * scale folderstate=1 + recinput_adjust [0 0 0 0] [8 54 64 20]
set mcp.recinput.color tcp.recinput.color
set mcp.env * scale [8 31 64 20]
set mcp_meter_main h<mcp_flipBP{0} [6 156 30 30 0 0 0 0] w=mspwidBP{2} [5 158 55 118 0 0 0 1] w=mspwidBP{1} [5 158 35 118 0 0 0 1] [8 156 18 118 0 0 0 1]
set mcp.meter * scale + mcp_meter_main [0 10 0 -10]
set mcp.meter.readout.color [160 160 160 255 255 255 255 255]
set mcp.meter.scale.color.unlit.top mcpdbscales##lttype=1 [100 100 100 120] [0 0 0 0]
set mcpvol_main w=mspwidBP{2} [66 168 19 106 0 0 0 1] w=mspwidBP{1} [46 168 19 106 0 0 0 1] [30 168 19 106 0 0 0 1]
set mcp.volume.margin * scale [0 10 0 10]
set mcpvol_label_main w=mspwidBP{2} [40 280 44 18 0 1 0 1] w=mspwidBP{1} [20 280 44 18 0 1 0 1] [6 279 44 18 0 1 0 1]
set mcppanswitch mcppanslider##lttype=1 [6 126 68 20] [7 124 20 20]
set mcp.pan * scale trackpanmode<4 mcppanswitch [6 124 68 10]
set labelmcpswitch mcppanslider##lttype=1 mcp.pan * scale [29 124 44 20]
set mcp.phase * scale h<mcpphaseBP{0} [0] + mcp_column_anchor [5 154 17 17 0 1 0 1]
set mcp.width.label.margin [0 2*scale 2*scale 0 1]
set mcp.pan.label.color mcppanslider##lttype=1 [255 255 255 120] [120 120 120]
set mcp.pan.fadermode [1]
set mixerwidth [6 136 68 10]
set mcp.io * scale h<mcpphaseBP{1} [0] + mcp_column_anchor [3 177 20 18 0 1 0 1]
set mcp.fxbyp * scale [28 102 18 20]
set mcp.fx * scale [6 102 22 20]
set mcp.fxin * scale [46 102 27 20]
set mcp.fxlist.font [mcpfont1{0} fxlistmcpMRG{0}]
set mcp.fxlist.margin * scale [10 0 5 15 5]
set mcp.sendlist.font [mcpfont1{0} fxlistmcpMRG{0}]
set mcp.sendlist.margin * scale [5 0 5 5 5]
set mcp.label.color track_selected=1 [230 230 230] [mcplabelbrightness##lttype mcplabelbrightness##lttype mcplabelbrightness##lttype 0]
set mcp.recmode [0]
set mcp.label.color track_selected=1 [255 255 255] mbcolor
clear master.mcp.*
set master.mcp.extmixer.position * scale [3 20 73 325 0 0 0 1]
set master.mcp.mono * scale [95 220 20 50 0 1 0 1]
set master.mcp.volume.label.color [160 160 160]
set master.mcp.meter.rmsreadout.color [200 200 200 255 255 255 255 255]
set master.mcp.meter.scale.color.unlit.top mcp.meter.scale.color.unlit.top
set master.mcp.mute + master_mcp_column_anchor * scale [1 22 20 18]
drawMCP 2 2 0 0 _Df
]=],
-- 46: iconEX Light.ReaperThemeZip
[=[
mcp_pan_zeroline 85000000
set bright 1
define_parameter a1 '.' 0
define_parameter a2 '.' 0
define_parameter mcp_solid_color_Df '.' 1
define_parameter mcplabelbrightness_Df '.' 100
define_parameter mcpdbscales_Df '.' 1
define_parameter a3 '.' 0
define_parameter a4 '.' 0
clear mcp.*
set mcp.extmixer.mode [1]
set mcp.label.color track_selected=1 + solidcolorpress [160 160 160] + solidcolorpress [120 120 120]
macro drawMCP scale fontsize hugestate narrow lttype
set mcp_width hideall=1 [0 0] mcp_fxembed>=1 [114 folderincrease 0 mcp_minheight 112 100] hugestate=1 [114 folderincrease 0 mcp_minheight 112 100] [80 folderincrease 0 mcp_minheight 78 60]
set mcp.size * scale narrow=1 [50 518 0 300 450] [mcp_width{0} 320 0 mcp_minheight mcp_width{4} mcp_width{5}]
set mspwidBP * scale [80 94 114]
set mcp.custom.colrcover * scale [0 0 300 160]
set mcp.custom.trackcolor * scale mcp_solid_color##lttype=3 [0 152 mcp.size{0} 12] [0 150 mcp.size{0} 5]
set mcp.custom.sol1bg mcp_solid_color##lttype=2 mcp_sol1bg_main [0]
set mcp.custom.sol1bgsel mcp_solid_color##lttype<=2 mcp_sol1bg_mainsel [0]
set mcp.custom.colorbg mcp_solid_color##lttype=1 mcp_colorbg_main [0]
set mcp.custom.adjustbgsel mcp_solid_color##lttype=3 mcp_adjustbg_mainsel [0]
set mcp.trackidx * scale [0 300 mcp_width{0} 20 0 1 0 1]
set mcp.trackidx.color ?recarm [255 128 64] ?track_selected [170 170 170] [150 150 150]
set labelpoints * scale [78 18]
set mcp.label [0 labelpoints{0} mcp.size{0} labelpoints{1}]
set mcp_column_anchor w=mspwidBP{2} [86 102] w=mspwidBP{1} [66 102] [52 102]
set mcp.mute * scale h<mcp_flipBP{0} + mcp_column_anchor [-14 64 18 20] + mcp_column_anchor [3 64 20 18]
set mcp.solo * scale h<mcp_flipBP{0} + mcp_column_anchor [4 64 18 20] + mcp_column_anchor [3 82 20 18]
set mcp.recmon * scale folderstate=1 recmon_adjust [50 8 22 20]
set mcp.recmode * scale folderstate=1 recmode_adjust [26 8 20 20]
set mcp.recarm * scale folderstate=1 recarm_adjust [8 8 20 20]
set mcp.recinput * scale folderstate=1 + recinput_adjust [0 0 0 0] [8 54 64 20]
set mcp.recinput.color tcp.recinput.color
set mcp.env * scale [8 31 64 20]
set mcp_meter_main h<mcp_flipBP{0} [6 156 30 30 0 0 0 0] w=mspwidBP{2} [5 158 55 118 0 0 0 1] w=mspwidBP{1} [5 158 35 118 0 0 0 1] [8 156 18 118 0 0 0 1]
set mcp.meter * scale + mcp_meter_main [0 10 0 -10]
set mcp.meter.readout.color [160 160 160 255 255 255 255 255]
set mcp.meter.scale.color.unlit.top mcpdbscales##lttype=1 [100 100 100 120] [0 0 0 0]
set mcpvol_main w=mspwidBP{2} [66 168 19 106 0 0 0 1] w=mspwidBP{1} [46 168 19 106 0 0 0 1] [30 168 19 106 0 0 0 1]
set mcp.volume.margin * scale [0 10 0 10]
set mcpvol_label_main w=mspwidBP{2} [40 280 44 18 0 1 0 1] w=mspwidBP{1} [20 280 44 18 0 1 0 1] [6 279 44 18 0 1 0 1]
set mcppanswitch mcppanslider##lttype=1 [6 126 68 20] [7 124 20 20]
set mcp.pan * scale trackpanmode<4 mcppanswitch [6 124 68 10]
set labelmcpswitch mcppanslider##lttype=1 mcp.pan * scale [29 124 44 20]
set mcp.phase * scale h<mcpphaseBP{0} [0] + mcp_column_anchor [5 154 17 17 0 1 0 1]
set mcp.width.label.margin [0 2*scale 2*scale 0 1]
set mcp.pan.label.color mcppanslider##lttype=1 [255 255 255 120] [120 120 120]
set mcp.pan.fadermode [1]
set mixerwidth [6 136 68 10]
set mcp.io * scale h<mcpphaseBP{1} [0] + mcp_column_anchor [3 177 20 18 0 1 0 1]
set mcp.fxbyp * scale [28 102 18 20]
set mcp.fx * scale [6 102 22 20]
set mcp.fxin * scale [46 102 27 20]
set mcp.fxlist.font [mcpfont1{0} fxlistmcpMRG{0}]
set mcp.fxlist.margin * scale [10 0 5 15 5]
set mcp.sendlist.font [mcpfont1{0} fxlistmcpMRG{0}]
set mcp.sendlist.margin * scale [5 0 5 5 5]
set mcp.label.color track_selected=1 [96 96 96] [mcplabelbrightness##lttype mcplabelbrightness##lttype mcplabelbrightness##lttype 0]
set mcp.recmode [0]
set mcp.label.color track_selected=1 [255 255 255] mbcolor
clear master.mcp.*
set master.mcp.extmixer.position * scale [3 20 73 325 0 0 0 1]
set master.mcp.mono * scale [95 220 20 50 0 1 0 1]
set master.mcp.volume.label.color [160 160 160]
set master.mcp.meter.rmsreadout.color [200 200 200 255 255 255 255 255]
set master.mcp.meter.scale.color.unlit.top mcp.meter.scale.color.unlit.top
set master.mcp.mute + master_mcp_column_anchor * scale [1 22 20 18]
drawMCP 2 2 0 0 _Df
]=],
-- 47: nvk_THEME_Dark.ReaperTheme
[=[
define_parameter color_TextColorThresh_param '.' 233
define_parameter color_picker_DefaultTextColor_r_param '.' 200
define_parameter color_picker_DefaultTextColor_g_param '.' 200
define_parameter color_picker_DefaultTextColor_b_param '.' 200
define_parameter color_SelectionOpacity_param '.' 28
define_parameter color_ColorDepth_param '.' 100
define_parameter mcp_MeterSize_param '.' 100
define_parameter mcp_PaddingSize_param '.' 3
set yLimit - mcp.mute{1} * scale 128
macro drawMcp scale Layout
clear mcp.*
set mcpX_margin * scale mcp_PaddingSize_param{0}
set mcpXStartingMargin + * scale mcp_PaddingSize_param{0} scale==1 1 scale==1.5 1 scale==2 2
set mcpSizeWidth + + * scale [72] * 2 mcpXStartingMargin{0} * 2 mcpX_margin{0}
set mcpRealWidth - w scale==1 2 scale==1.5 2 scale==2 4
set mcp.custom.idxSection - - + [mcpXStartingMargin mcpMainSection{3} mcpRealWidth] * scale [0 -22 0 22] * 2 [0 0 mcpX_margin] [0 mcpYStartingMargin]
set mcp.trackidx.color !trackcolor_valid ?track_selected [28 28 28 255] [color_picker_DefaultTextColor_r_param{0} color_picker_DefaultTextColor_g_param{0} color_picker_DefaultTextColor_b_param{0} 255]
set mcp.custom.labelSection - + [mcp.custom.idxSection mcp.custom.idxSection mcp.custom.idxSection] * scale [0 -24 0 24] [0 mcpY_margin]
set mcp.label.color mcp_ColorMode_DropDown_param{0}>0 [200 200 200 255] ?track_selected [28 28 28 255] [200 200 200 255]
set mcp.mute + - [mcpXStartingMargin mcp.custom.labelSection{1}] [0 mcpY_margin] * scale [0 -24 24 24]
set mcp.solo + + mcp.mute [mcp.mute{2}] [mcpX_margin]
set mcp.phase + + mcp.solo [mcp.solo{2}] [mcpX_margin]
set mcp.fxin ?mcpHideRecMisc{0} [0] - mcp.mute + [0 mcpY_margin] [0 mcp.mute{3}]
set mcp.recarm ?mcpHideRecMisc{0} [0] - mcp.solo + [0 mcpY_margin] [0 mcp.solo{3}]
set mcp.recmon ?mcpHideRecMisc{0} [0] - mcp.phase + [0 mcpY_margin] [0 mcp.phase{3}]
set mcp.custom.recarmBG + + mcp.recarm [0 0 mcp.recmon{2}] [0 0 mcpX_margin]
set mcpRecInputSection mcpMainSection{3}<=mcpTopSecHeightTh{0} [0] - + [mcpXStartingMargin mcpY_margin mcpRealWidth] * scale [0 0 0 24] * 2 [0 0 mcpX_margin]
set mcp.recmode ?mcpHideRecMisc{0} [0] + [mcpRecInputSection{0} mcpRecInputSection{1} 0 mcpRecInputSection{3}] * scale [0 0 24]
set mcp.recinput + [mcp.recmode{0} mcp.recmode{1} mcpRecInputWidth{0} mcp.recmode{3}] [mcp.recmode{2}]
set mcp.recinput.color [color_picker_DefaultTextColor_r_param{0} color_picker_DefaultTextColor_g_param{0} color_picker_DefaultTextColor_b_param{0} 255 0 0 0 1]
set mcpExtMixerHeightLimit * scale 420
set mcp.extmixer.mode [1]
set mcpExtmixerH mcpMainSection{3}<=mcpExtMixerHeightLimit{0} [0] / mcpMainSection{3} mcpMainSection{3}>extmixerHeightFactorThreshscaled{0} extmixerHeightFactorMaxparam extmixerHeightFactorMinparam
set mcp.extmixer.position + + [mcpXStartingMargin mcpRecInputSection{1} mcpExtmixerW{0} mcpExtmixerH{0} 0 0 0 0] [0 mcpRecInputSection{3}] mcpMainSection{3}>mcpExtMixerHeightLimit{0} [0 mcpY_margin]
set mcp.fxlist.font + + [font_FXInserts_param{0}] * scale [0 mcp_fx_insert_height_param{0}] scale{0}==1 [0] scale{0}==1.5 [5] [10]
set mcp.sendlist.font + + [font_FXInserts_param{0}] * scale [0 mcp_fx_insert_height_param{0}] scale{0}==1 [0] scale{0}==1.5 [5] [10]
set mcp.io + + + [mcpXStartingMargin{0} mcp.extmixer.position{1}] * scale [0 0 24 24] [0 mcpY_margin] [0 mcp.extmixer.position{3}]
set mcpLargeButtonWidth + * scale 48 mcpX_margin
set mcp.custom.fx_background + + + [mcp.io{0} mcp.io{1} mcpLargeButtonWidth{0}] * scale [0 0 0 24] [mcp.io{2}] [mcpX_margin]
set mcp.fx + [mcp.custom.fx_background{0} mcp.custom.fx_background{1}] * scale [0 0 24 24]
set mcp.fxbyp + + [mcp.custom.fx_background{0} mcp.custom.fx_background{1}] * scale [-25 0 24 24] [mcp.custom.fx_background{2}]
set mcp.env + + + [mcpXStartingMargin{0} mcp.io{1}] * scale [0 0 24 24] [0 mcpY_margin] [0 mcp.io{3}]
set mcp.custom.custom_fx + + mcp.env [mcp.env{2}] [mcpX_margin]
set mcp.custom.custom_fx2 + + mcp.custom.custom_fx [mcp.custom.custom_fx{2}] [mcpX_margin]
set mcp.pan + + [mcpPanX{0} mcp.env{1} mcpPanWidthW{0} mcpPanWidthW{0}] [0 mcp.env{3}] [0 mcpY_margin]
set mcp.pan trackpanmode==6 + + + [mcpPanX{0} mcp.env{1} mcp.custom.idxSection{2}] [0 mcp.env{3}] [0 mcpY_margin] * scale [0 0 0 16] .
set mcp.width + + mcp.pan [mcpPanWidthDistance{0}] [mcp.pan{2}]
set mcp.width trackpanmode==6 + + mcp.pan [0 mcp.pan{3}] [0 mcpY_margin] .
set mcpVolumeAboveNeighbour ?isOverstepping_mcp.fx{0} mcp.extmixer.position{0}>1 mcp.extmixer.position mcpRecInputSection ?isOverstepping_mcp.env{0} mcp.fx ?isOverstepping_mcp.pan{0} mcp.env mcp.width
set mcpVolumeHeight - mcpVolumeBelowNeighbour{1} + + + * 2 mcpY_margin mcpVolumeAboveNeighbour{1} mcpVolumeAboveNeighbour{3} * scale [0 4]
set mcpVolumeSection mcpMainSection{3}<=mcpVolSecHeightTh{0} [0] - + [mcpVolumeSectionX{0} mcpVolumeBelowNeighbour 0 mcpVolumeHeight{0}] * scale [0 0 24] + [0 mcpY_margin] [0 mcpVolumeHeight{0}]
set mcp.meter + + [mcpVolumeSection mcpVolumeSection mcpLargeButtonWidth{0} mcpVolumeSection] [mcpVolumeSection{2}] [mcpX_margin]
set mcp.recmode [0]
define_parameter master_mcp_mPaddingSize_param '.' 3
define_parameter master_mcp_MeterSize_param '.' 100
set yLimit - master.mcp.mute{1} * scale 128
macro drawMasterMcp scale Layout
clear master.mcp.*
set mmcpXStartingMargin + * scale master_mcp_mPaddingSize_param{0} 1
set mmcpSizeWidth + + * scale [72] * 2 mmcpXStartingMargin{0} * 2 mmcpX_margin{0}
set master.mcp.custom.idxSection - - + [mmcpXStartingMargin h mmcpMSWidthNoBlackMargin] * scale [0 -22 0 22] * 2 [0 0 mmcpX_margin] [0 mmcpYStartingMargin]
set master.mcp.label.color ?track_selected [0 0 0] [color_picker_DefaultTextColor_r_param{0} color_picker_DefaultTextColor_g_param{0} color_picker_DefaultTextColor_b_param{0} 255]
set master.mcp.custom.firstRow - + + [0 master.mcp.custom.idxSection{1}] / [mmcpMSWidth] 2 * scale [-42 -24 84 24] [0 mmcpY_margin]
set firstButton + [mmcpXStartingMargin master.mcp.custom.firstRow{1}] * scale [0 0 24 24]
set master.mcp.mute - + [mmcpMuteX{0} master.mcp.custom.firstRow{1}] * scale [-24 -24 24 24] [0 mmcpY_margin]
set mmcpExtmixerH h<=mmcpExtMixerHeightLimit{0} [0] / h h>extmixerHeightFactorThresh{0} masterExtmixerHeightFactorMaxparam masterExtmixerHeightFactorMinparam
set master.mcp.io + + + [mmcpXStartingMargin{0} mmcpIOAboveNB{1}] * scale [0 0 24 24] [0 mmcpY_margin] [0 mmcpIOAboveNB{3}]
set master.mcp.env + + + [mmcpXStartingMargin{0} master.mcp.io{1}] * scale [0 0 24 24] [0 mmcpY_margin] [0 master.mcp.io{3}]
set master.mcp.mono + + master.mcp.custom.fx_background [0 master.mcp.custom.fx_background{3}] [0 mmcpY_margin]
set mmcpVolumeHeight - mmcpVolumeBelowNeighbour{1} + + + * 2 mmcpY_margin mmcpVolumeAboveNeighbour{1} mmcpVolumeAboveNeighbour{3} * scale [0 4]
set master.mcp.volumeSection - + [firstButton{0} mmcpVolumeBelowNeighbour 0 mmcpVolumeHeight{0}] * scale [0 0 24] + [0 mmcpY_margin] [0 mmcpVolumeHeight{0}]
set master.mcp.meter [secondButton{0} master.mcp.volumeSection{1} mmcpLargeButtonWidth{0} master.mcp.volumeSection{3}]
]=],
-- 48: paRt - Dark.ReaperTheme
[=[
define_parameter par_colors_track_track_bg_select_tint '.' 103
define_parameter par_colors_track_track_bg_select_tone '.' 422
define_parameter par_colors_track_track_bg_tint '.' 155
define_parameter par_colors_track_track_bg_tone '.' 440
define_parameter par_colors_track_track_colorbar_intensity '.' 466
define_parameter par_colors_track_track_label_bg_tone '.' 484
define_parameter par_colors_track_track_label_select_tone '.' 345
define_parameter par_colors_track_track_label_text_tone '.' 507
define_parameter par_colors_track_track_selectionframe_tint '.' 164
define_parameter par_colors_track_track_selectionframe_tone '.' 198
define_parameter par_mcp_gen_highlight_selection '.' 134
define_parameter par_mcp_gen_highlight_selectionframe '.' 1
set VAL_Unit SCALE>2 2 SCALE>1 2 1
set VAL_Pad SCALE>=2 6 SCALE>1 4 2
set VAL_Border SCALE>=2.5 2 SCALE>=2 2 1
set VAL_Button SCALE>=2.5 [45 35] SCALE>=2.25 [41 32] SCALE>=2 [36 28] SCALE>=1.75 [32 25] SCALE>=1.5 [27 21] SCALE>=1.25 [23 18] [18 14]
set VAL_Knob SCALE>=2.5 45 SCALE>=2.25 41 SCALE>=2 36 SCALE>=1.75 32 SCALE>=1.5 27 SCALE>=1.25 23 18
set VAL_MCP_Label SCALE>=2.5 35 SCALE>=2.25 32 SCALE>=2 28 SCALE>=1.75 24 SCALE>=1.5 21 SCALE>=1.25 18 14
set VAL_insert_slot SCALE>=2.5 42 SCALE>=2.25 38 SCALE>=2 34 SCALE>=1.75 31 SCALE>=1.5 26 SCALE>=1.25 21 16
set VAL_Fader SCALE>=2.5 [31 7 25 5] SCALE>=2.25 [29 6 22 4] SCALE>=2 [24 6 20 4] SCALE>=1.75 [22 6 18 3] SCALE>=1.5 [19 4 15 3] SCALE>=1.25 [17 3 13 2] [12 3 10 2]
set VAL_mcp_inserts_min_h + VAL_rounding_constant{0} - * SCALE 30 VAL_rounding_constant{0}
set VAL_mcp_w_button_slim + VAL_Unit{0} VAL_Button{0}
set VAL_mcp_w_button_wide + VAL_Unit{0} + * 2 VAL_Button{0} VAL_mcp_spacing_x{0}
set VAL_mcp_w_button_large + VAL_Unit{0} + * 4 VAL_Button{0} * 3 VAL_mcp_spacing_x{0}
set THEME_color_track_neutral [112 210 173]
set THEME_color_track_frame [10 10 10]
set THEME_color_tcp_empty_space [36 36 36]
set THEME_color_mcp_empty_space [36 36 36]
set THEME_color_track_bg [75 75 75]
set THEME_color_track_label_bg [45 45 45]
set THEME_color_track_label_text [140 140 140]
set THEME_color_envcp_bg THEME_color_track_bg
set THEME_color_envcp_label_bg THEME_color_track_label_bg
set THEME_color_envcp_label_text THEME_color_track_label_text
set THEME_color_select_bar [45 45 45 0 220 220 220 0]
set THEME_color_colorbar_offset [0 0 0 0]
set THEME_color_icon_bg [64 64 64 0 69 69 69 0]
set THEME_color_master_icon_bg [44 44 44 0 50 50 50 0]
set THEME_color_meter_text [125 125 125 0]
set THEME_color_meter_shadow [1 1 1 0]
set THEME_color_meter_readout [255 255 255]
set THEME_color_button_text_off [220 220 220]
set THEME_color_button_text_on [1 1 1]
set THEME_color_button_bg_off [45 45 45]
set THEME_color_readout_font [166 166 166]
set THEME_color_red [210 101 101]
set THEME_color_infobox_text [25 25 25]
macro MAC_DrawMcp SCALE
clear mcp.*
MAC_DrawMcp_Setup_Track SCALE "mcp" "track"
MAC_DrawMcp_Label_Track SCALE "mcp" "track"
MAC_DrawMcp_Inserts SCALE "mcp" "track"
MAC_DrawMcp_Buttons_Track SCALE "mcp" "track"
MAC_DrawMcp_Meter_Top SCALE "mcp" "track"
MAC_DrawMcp_Faders_Top SCALE "mcp" "track"
MAC_DrawMcp_Meter_Bottom SCALE "mcp" "track"
MAC_DrawMcp_Meter_Format_Track SCALE "mcp" "track"
MAC_DrawMcp_Faders_Bottom SCALE "mcp" "track"
MAC_DrawMcp_Size SCALE "mcp" "track"
clear master.mcp.*
MAC_DrawMcp_Setup_Master SCALE "master.mcp" "master"
MAC_DrawMcp_Label_Master SCALE "master.mcp" "master"
MAC_DrawMcp_Inserts SCALE "master.mcp" "master"
MAC_DrawMcp_PostInsert_Master SCALE "master.mcp" "master"
MAC_DrawMcp_Buttons_Master SCALE "master.mcp" "master"
MAC_DrawMcp_Meter_Top SCALE "master.mcp" "master"
MAC_DrawMcp_Faders_Top SCALE "master.mcp" "master"
MAC_DrawMcp_Meter_Bottom SCALE "master.mcp" "master"
MAC_DrawMcp_Meter_Format_Master SCALE "master.mcp" "master"
MAC_DrawMcp_Faders_Bottom SCALE "master.mcp" "master"
MAC_DrawMcp_Size SCALE "master.mcp" "master"
set VAL_mcp_h 400
MAC_DrawMcp_Buttons_SingleButton SCALE 4 WALTER_ELEMENT PARAMETER_SECTION "recmode" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 8 WALTER_ELEMENT PARAMETER_SECTION "fxin" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 16 WALTER_ELEMENT PARAMETER_SECTION "fx" 1
MAC_DrawMcp_Buttons_SingleButton SCALE 32 WALTER_ELEMENT PARAMETER_SECTION "io" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 64 WALTER_ELEMENT PARAMETER_SECTION "phase" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 128 WALTER_ELEMENT PARAMETER_SECTION "mute" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 256 WALTER_ELEMENT PARAMETER_SECTION "solo" 1
MAC_DrawMcp_Buttons_SingleButton SCALE 512 WALTER_ELEMENT PARAMETER_SECTION "recarm" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 1024 WALTER_ELEMENT PARAMETER_SECTION "recmon" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 2048 WALTER_ELEMENT PARAMETER_SECTION "env" 1
MAC_DrawMcp_Buttons_SingleButton SCALE 2 WALTER_ELEMENT PARAMETER_SECTION "fx" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 4 WALTER_ELEMENT PARAMETER_SECTION "io" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 8 WALTER_ELEMENT PARAMETER_SECTION "mono" 1
MAC_DrawMcp_Buttons_SingleButton SCALE 16 WALTER_ELEMENT PARAMETER_SECTION "mute" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 32 WALTER_ELEMENT PARAMETER_SECTION "solo" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 64 WALTER_ELEMENT PARAMETER_SECTION "env" 1
mcp_pan_zeroline 60FFFFFF
]=],
-- 49: paRt - Dimmed.ReaperThemeZip
[=[
define_parameter par_colors_track_track_bg_select_tint '.' 103
define_parameter par_colors_track_track_bg_select_tone '.' 422
define_parameter par_colors_track_track_bg_tint '.' 155
define_parameter par_colors_track_track_bg_tone '.' 440
define_parameter par_colors_track_track_colorbar_intensity '.' 466
define_parameter par_colors_track_track_label_bg_tone '.' 484
define_parameter par_colors_track_track_label_select_tone '.' 345
define_parameter par_colors_track_track_label_text_tone '.' 507
define_parameter par_colors_track_track_selectionframe_tint '.' 164
define_parameter par_colors_track_track_selectionframe_tone '.' 198
define_parameter par_mcp_gen_highlight_selection '.' 134
define_parameter par_mcp_gen_highlight_selectionframe '.' 1
set VAL_Unit SCALE>2 2 SCALE>1 2 1
set VAL_Pad SCALE>=2 6 SCALE>1 4 2
set VAL_Border SCALE>=2.5 2 SCALE>=2 2 1
set VAL_Button SCALE>=2.5 [45 35] SCALE>=2.25 [41 32] SCALE>=2 [36 28] SCALE>=1.75 [32 25] SCALE>=1.5 [27 21] SCALE>=1.25 [23 18] [18 14]
set VAL_Knob SCALE>=2.5 45 SCALE>=2.25 41 SCALE>=2 36 SCALE>=1.75 32 SCALE>=1.5 27 SCALE>=1.25 23 18
set VAL_MCP_Label SCALE>=2.5 35 SCALE>=2.25 32 SCALE>=2 28 SCALE>=1.75 24 SCALE>=1.5 21 SCALE>=1.25 18 14
set VAL_insert_slot SCALE>=2.5 42 SCALE>=2.25 38 SCALE>=2 34 SCALE>=1.75 31 SCALE>=1.5 26 SCALE>=1.25 21 16
set VAL_Fader SCALE>=2.5 [31 7 25 5] SCALE>=2.25 [29 6 22 4] SCALE>=2 [24 6 20 4] SCALE>=1.75 [22 6 18 3] SCALE>=1.5 [19 4 15 3] SCALE>=1.25 [17 3 13 2] [12 3 10 2]
set VAL_mcp_inserts_min_h + VAL_rounding_constant{0} - * SCALE 30 VAL_rounding_constant{0}
set VAL_mcp_w_button_slim + VAL_Unit{0} VAL_Button{0}
set VAL_mcp_w_button_wide + VAL_Unit{0} + * 2 VAL_Button{0} VAL_mcp_spacing_x{0}
set VAL_mcp_w_button_large + VAL_Unit{0} + * 4 VAL_Button{0} * 3 VAL_mcp_spacing_x{0}
set THEME_color_track_neutral [112 210 173]
set THEME_color_track_frame [20 20 20]
set THEME_color_tcp_empty_space [77 77 77]
set THEME_color_mcp_empty_space [77 77 77]
set THEME_color_track_bg [112 112 112]
set THEME_color_track_label_bg [73 73 73]
set THEME_color_track_label_text [194 194 194]
set THEME_color_envcp_bg THEME_color_track_bg
set THEME_color_envcp_label_bg THEME_color_track_label_bg
set THEME_color_envcp_label_text THEME_color_track_label_text
set THEME_color_select_bar [55 55 55 0 235 235 235 0]
set THEME_color_colorbar_offset [25 25 25 0]
set THEME_color_icon_bg [112 112 112 0 117 117 117 0]
set THEME_color_master_icon_bg [50 50 50 0 55 55 55 0]
set THEME_color_meter_text [125 125 125 0]
set THEME_color_meter_shadow [1 1 1 0]
set THEME_color_meter_readout [255 255 255]
set THEME_color_button_text_off [235 235 235]
set THEME_color_button_text_on [10 10 10]
set THEME_color_button_bg_off [61 61 61]
set THEME_color_readout_font [195 195 195]
set THEME_color_red [238 117 117]
set THEME_color_infobox_text [35 35 35]
macro MAC_DrawMcp SCALE
clear mcp.*
MAC_DrawMcp_Setup_Track SCALE "mcp" "track"
MAC_DrawMcp_Label_Track SCALE "mcp" "track"
MAC_DrawMcp_Inserts SCALE "mcp" "track"
MAC_DrawMcp_Buttons_Track SCALE "mcp" "track"
MAC_DrawMcp_Meter_Top SCALE "mcp" "track"
MAC_DrawMcp_Faders_Top SCALE "mcp" "track"
MAC_DrawMcp_Meter_Bottom SCALE "mcp" "track"
MAC_DrawMcp_Meter_Format_Track SCALE "mcp" "track"
MAC_DrawMcp_Faders_Bottom SCALE "mcp" "track"
MAC_DrawMcp_Size SCALE "mcp" "track"
clear master.mcp.*
MAC_DrawMcp_Setup_Master SCALE "master.mcp" "master"
MAC_DrawMcp_Label_Master SCALE "master.mcp" "master"
MAC_DrawMcp_Inserts SCALE "master.mcp" "master"
MAC_DrawMcp_PostInsert_Master SCALE "master.mcp" "master"
MAC_DrawMcp_Buttons_Master SCALE "master.mcp" "master"
MAC_DrawMcp_Meter_Top SCALE "master.mcp" "master"
MAC_DrawMcp_Faders_Top SCALE "master.mcp" "master"
MAC_DrawMcp_Meter_Bottom SCALE "master.mcp" "master"
MAC_DrawMcp_Meter_Format_Master SCALE "master.mcp" "master"
MAC_DrawMcp_Faders_Bottom SCALE "master.mcp" "master"
MAC_DrawMcp_Size SCALE "master.mcp" "master"
set VAL_mcp_h 400
MAC_DrawMcp_Buttons_SingleButton SCALE 4 WALTER_ELEMENT PARAMETER_SECTION "recmode" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 8 WALTER_ELEMENT PARAMETER_SECTION "fxin" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 16 WALTER_ELEMENT PARAMETER_SECTION "fx" 1
MAC_DrawMcp_Buttons_SingleButton SCALE 32 WALTER_ELEMENT PARAMETER_SECTION "io" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 64 WALTER_ELEMENT PARAMETER_SECTION "phase" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 128 WALTER_ELEMENT PARAMETER_SECTION "mute" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 256 WALTER_ELEMENT PARAMETER_SECTION "solo" 1
MAC_DrawMcp_Buttons_SingleButton SCALE 512 WALTER_ELEMENT PARAMETER_SECTION "recarm" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 1024 WALTER_ELEMENT PARAMETER_SECTION "recmon" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 2048 WALTER_ELEMENT PARAMETER_SECTION "env" 1
MAC_DrawMcp_Buttons_SingleButton SCALE 2 WALTER_ELEMENT PARAMETER_SECTION "fx" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 4 WALTER_ELEMENT PARAMETER_SECTION "io" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 8 WALTER_ELEMENT PARAMETER_SECTION "mono" 1
MAC_DrawMcp_Buttons_SingleButton SCALE 16 WALTER_ELEMENT PARAMETER_SECTION "mute" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 32 WALTER_ELEMENT PARAMETER_SECTION "solo" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 64 WALTER_ELEMENT PARAMETER_SECTION "env" 1
mcp_pan_zeroline 60FFFFFF
]=],
-- 50: paRt - Light.ReaperThemeZip
[=[
define_parameter par_colors_track_track_bg_select_tint '.' 103
define_parameter par_colors_track_track_bg_select_tone '.' 422
define_parameter par_colors_track_track_bg_tint '.' 155
define_parameter par_colors_track_track_bg_tone '.' 440
define_parameter par_colors_track_track_colorbar_intensity '.' 466
define_parameter par_colors_track_track_label_bg_tone '.' 484
define_parameter par_colors_track_track_label_select_tone '.' 345
define_parameter par_colors_track_track_label_text_tone '.' 507
define_parameter par_colors_track_track_selectionframe_tint '.' 164
define_parameter par_colors_track_track_selectionframe_tone '.' 198
define_parameter par_mcp_gen_highlight_selection '.' 134
define_parameter par_mcp_gen_highlight_selectionframe '.' 1
set VAL_Unit SCALE>2 2 SCALE>1 2 1
set VAL_Pad SCALE>=2 6 SCALE>1 4 2
set VAL_Border SCALE>=2.5 2 SCALE>=2 2 1
set VAL_Button SCALE>=2.5 [45 35] SCALE>=2.25 [41 32] SCALE>=2 [36 28] SCALE>=1.75 [32 25] SCALE>=1.5 [27 21] SCALE>=1.25 [23 18] [18 14]
set VAL_Knob SCALE>=2.5 45 SCALE>=2.25 41 SCALE>=2 36 SCALE>=1.75 32 SCALE>=1.5 27 SCALE>=1.25 23 18
set VAL_MCP_Label SCALE>=2.5 35 SCALE>=2.25 32 SCALE>=2 28 SCALE>=1.75 24 SCALE>=1.5 21 SCALE>=1.25 18 14
set VAL_insert_slot SCALE>=2.5 42 SCALE>=2.25 38 SCALE>=2 34 SCALE>=1.75 31 SCALE>=1.5 26 SCALE>=1.25 21 16
set VAL_Fader SCALE>=2.5 [31 7 25 5] SCALE>=2.25 [29 6 22 4] SCALE>=2 [24 6 20 4] SCALE>=1.75 [22 6 18 3] SCALE>=1.5 [19 4 15 3] SCALE>=1.25 [17 3 13 2] [12 3 10 2]
set VAL_mcp_inserts_min_h + VAL_rounding_constant{0} - * SCALE 30 VAL_rounding_constant{0}
set VAL_mcp_w_button_slim + VAL_Unit{0} VAL_Button{0}
set VAL_mcp_w_button_wide + VAL_Unit{0} + * 2 VAL_Button{0} VAL_mcp_spacing_x{0}
set VAL_mcp_w_button_large + VAL_Unit{0} + * 4 VAL_Button{0} * 3 VAL_mcp_spacing_x{0}
set THEME_color_track_neutral [112 210 173]
set THEME_color_track_frame [40 40 40]
set THEME_color_tcp_empty_space [214 214 214]
set THEME_color_mcp_empty_space [214 214 214]
set THEME_color_track_bg [190 190 190]
set THEME_color_track_label_bg [160 160 160]
set THEME_color_track_label_text [10 10 10]
set THEME_color_envcp_bg THEME_color_track_bg
set THEME_color_envcp_label_bg THEME_color_track_label_bg
set THEME_color_envcp_label_text THEME_color_track_label_text
set THEME_color_select_bar [107 107 107 0 245 245 245 0]
set THEME_color_colorbar_offset [50 50 50 0]
set THEME_color_icon_bg [190 190 190 0 195 195 195 0]
set THEME_color_master_icon_bg [135 135 135 0 140 140 140 0]
set THEME_color_meter_text [125 125 125 0]
set THEME_color_meter_shadow [1 1 1 0]
set THEME_color_meter_readout [255 255 255]
set THEME_color_button_text_off [255 255 255]
set THEME_color_button_text_on [30 30 30]
set THEME_color_button_bg_off [131 131 131]
set THEME_color_readout_font [1 1 1]
set THEME_color_red [234 154 154]
set THEME_color_infobox_text [50 50 50]
macro MAC_DrawMcp SCALE
clear mcp.*
MAC_DrawMcp_Setup_Track SCALE "mcp" "track"
MAC_DrawMcp_Label_Track SCALE "mcp" "track"
MAC_DrawMcp_Inserts SCALE "mcp" "track"
MAC_DrawMcp_Buttons_Track SCALE "mcp" "track"
MAC_DrawMcp_Meter_Top SCALE "mcp" "track"
MAC_DrawMcp_Faders_Top SCALE "mcp" "track"
MAC_DrawMcp_Meter_Bottom SCALE "mcp" "track"
MAC_DrawMcp_Meter_Format_Track SCALE "mcp" "track"
MAC_DrawMcp_Faders_Bottom SCALE "mcp" "track"
MAC_DrawMcp_Size SCALE "mcp" "track"
clear master.mcp.*
MAC_DrawMcp_Setup_Master SCALE "master.mcp" "master"
MAC_DrawMcp_Label_Master SCALE "master.mcp" "master"
MAC_DrawMcp_Inserts SCALE "master.mcp" "master"
MAC_DrawMcp_PostInsert_Master SCALE "master.mcp" "master"
MAC_DrawMcp_Buttons_Master SCALE "master.mcp" "master"
MAC_DrawMcp_Meter_Top SCALE "master.mcp" "master"
MAC_DrawMcp_Faders_Top SCALE "master.mcp" "master"
MAC_DrawMcp_Meter_Bottom SCALE "master.mcp" "master"
MAC_DrawMcp_Meter_Format_Master SCALE "master.mcp" "master"
MAC_DrawMcp_Faders_Bottom SCALE "master.mcp" "master"
MAC_DrawMcp_Size SCALE "master.mcp" "master"
set VAL_mcp_h 400
MAC_DrawMcp_Buttons_SingleButton SCALE 4 WALTER_ELEMENT PARAMETER_SECTION "recmode" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 8 WALTER_ELEMENT PARAMETER_SECTION "fxin" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 16 WALTER_ELEMENT PARAMETER_SECTION "fx" 1
MAC_DrawMcp_Buttons_SingleButton SCALE 32 WALTER_ELEMENT PARAMETER_SECTION "io" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 64 WALTER_ELEMENT PARAMETER_SECTION "phase" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 128 WALTER_ELEMENT PARAMETER_SECTION "mute" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 256 WALTER_ELEMENT PARAMETER_SECTION "solo" 1
MAC_DrawMcp_Buttons_SingleButton SCALE 512 WALTER_ELEMENT PARAMETER_SECTION "recarm" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 1024 WALTER_ELEMENT PARAMETER_SECTION "recmon" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 2048 WALTER_ELEMENT PARAMETER_SECTION "env" 1
MAC_DrawMcp_Buttons_SingleButton SCALE 2 WALTER_ELEMENT PARAMETER_SECTION "fx" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 4 WALTER_ELEMENT PARAMETER_SECTION "io" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 8 WALTER_ELEMENT PARAMETER_SECTION "mono" 1
MAC_DrawMcp_Buttons_SingleButton SCALE 16 WALTER_ELEMENT PARAMETER_SECTION "mute" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 32 WALTER_ELEMENT PARAMETER_SECTION "solo" CUR_Linebreak
MAC_DrawMcp_Buttons_SingleButton SCALE 64 WALTER_ELEMENT PARAMETER_SECTION "env" 1
mcp_pan_zeroline 80000000
]=],
-- 51: phaselab-theme-2.0-colored.ReaperThemeZip
[=[
mcp_pan_zeroline 85000000
drawMcp 2.0
set master.mcp.volume.label.color master.mcp.volume.label{h}>2 [135 135 135] [38 38 38]
set master.mcp.meter.rmsreadout.color [255 255 255 200 0 0 0 0]
set master.mcp.meter.scale.color.unlit.top [255 255 255 120 0 0 0 0]
set master.mcp.label.color [184 184 184 255 0 0 0 0]
set master.mcp.io [0]
macro drawMcp scale
set fx_sec + [sidebar_sec{2} 0 mcp.size{0}] * scale [0 0 0 33]
set pan_sec + [sidebar_sec{2} fx_sec{3} mcp.size{0}] * scale !panLabelsMode{0} h<hide_pan_s{0} [0 0 0 6] [0 0 0 28] [0 0 0 48]
set padding * scale stretch_sec_height{0}<padding_reduction_h{0} stretch_sec_height{0}<padding_reduction_h{1} [0 2] [0 3] [0 4]
set mcp.fxlist.font scale==1 [1 16] scale==1.5 [6 24] [11 32]
set mcp.fxlist.margin * [scale scale scale scale 1 scale] [4 0 4 0 0.5 2]
set mcp.sendlist.font scale==1 [1 16] scale==1.5 [6 24] [11 32]
set mcp.sendlist.margin * scale [4 0 4 0 0 0 14]
set mcp.fx + [fx_sec 0 nchan_offs_twothird{0}] * scale ?narrowMode{0} [4 7 28 20] [7 7 42 20]
set mcp.pan.label.color val_color
set mcp.width.label.margin [0 0 0 0 0.5]
set mcp.recinput.color ?track_selected [130 130 130] [inputTextBrightness{0} inputTextBrightness{0} inputTextBrightness{0}]
set mcp.fxin ?narrowMode{0} [0] h<hide_inputFX_s{0} [0] + [mcp.recinput mcp.recinput] + [nchan_offs{0}] * scale [0 16 76 12]
set mcp.meter.readout.color !labelsMode{0} [0 0 0 0 0 0 0 0] [100 100 100 255 255 183 171 255]
set mcp.meter.scale.color.unlit.top !labelsMode{0} [0 0 0 0 0 0 0 0] ?recarm [205 205 205 180 0 0 0 0] [205 205 205 110 0 0 0 0]
set mcp.volume ?narrowMode{0} + - + [stretch_sec stretch_sec] [nchan_offs_half stretch_sec{3}] * scale [-4 21] * scale [0 0 20 20] - + * [1 1 scale 1] [mcp.meter stretch_sec 21 stretch_sec] [mcp.meter{2} mcp.volume.label{3}] [-4 0 0 mcp.volume.label{3}]
set mcp.volume.label.color mcp.volume.label{h}>2 [100 100 100] [38 38 38]
set mcp.recarm + * scale [0 0 20 20] ?narrowMode{0} - + [mcp.meter{2}] [stretch_sec stretch_sec] * scale [-8 16] + - [stretch_sec stretch_sec] * scale [-36 16] [mcp.meter{2}]
set mcp.recmon + + [0 padding] [mcp.recarm mcp.recarm] * scale [0 19 21 20]
set mcp.mute + + [0 padding] [mcp.recmon mcp.recmon] * scale [0 19 20 20]
set mcp.solo + + [0 padding] [mcp.mute mcp.mute] * scale [0 21 20 20]
set mcp.label + + + * scale gapmode{0}==1 !sidebarMode{0} [14 0 -14 27] [13 0 -13 27] gapmode{0}==2 [0 0 -14 27] [0 0 0 27] [0 bot_sec mcp.size{0}] ?mcp_control_align{0} * - mcp_maxfolderdepth folderdepth [0 0 0 mcp_indent_s{0}] [0]
set mcp.trackidx.color ?track_selected [50 50 50] .
set fixture_end 0
endmacro
]=],
-- 52: phaselab-theme-uncoloredTCP_1.3.zip
[=[
mcp_pan_zeroline 85000000
drawMcp 2.0
set master.mcp.volume.label.color master.mcp.volume.label{h}>2 [100 100 100] [38 38 38]
set master.mcp.meter.rmsreadout.color [255 255 255 255 0 0 0 0]
set master.mcp.meter.scale.color.unlit.top [255 255 255 120 0 0 0 0]
set master.mcp.label.color [184 184 184]
macro drawMcp scale
set fx_sec + [sidebar_sec{2} 0 mcp.size{0}] * scale [0 0 0 33]
set pan_sec + [sidebar_sec{2} fx_sec{3} mcp.size{0}] * scale !panLabelsMode{0} h<hide_pan_s{0} [0 0 0 6] [0 0 0 28] [0 0 0 48]
set padding * scale stretch_sec_height{0}<padding_reduction_h{0} stretch_sec_height{0}<padding_reduction_h{1} [0 2] [0 3] [0 4]
set mcp.fxlist.font scale==1 [1 16] scale==1.5 [6 24] [11 32]
set mcp.fxlist.margin * [scale scale scale scale 1 scale] [4 0 4 0 0.5 2]
set mcp.sendlist.font scale==1 [1 16] scale==1.5 [6 24] [11 32]
set mcp.sendlist.margin * scale [4 0 4 0 0 0 14]
set mcp.fx + [fx_sec 0 nchan_offs_twothird{0}] * scale ?narrowMode{0} [4 7 28 20] [7 7 42 20]
set mcp.pan.label.color val_color
set mcp.width.label.margin [0 0 0 0 0.5]
set mcp.recinput.color ?track_selected [130 130 130] [inputTextBrightness{0} inputTextBrightness{0} inputTextBrightness{0}]
set mcp.fxin ?narrowMode{0} [0] h<hide_inputFX_s{0} [0] + [mcp.recinput mcp.recinput] + [nchan_offs{0}] * scale [0 16 76 12]
set mcp.meter.readout.color !labelsMode{0} [0 0 0 0 0 0 0 0] [100 100 100 255 255 183 171 255]
set mcp.meter.scale.color.unlit.top !labelsMode{0} [0 0 0 0 0 0 0 0] ?recarm [255 64 0 255 0 0 0 0] [255 255 255 60 0 0 0 0]
set mcp.volume ?narrowMode{0} + - + [stretch_sec stretch_sec] [nchan_offs_half stretch_sec{3}] * scale [-4 21] * scale [0 0 20 20] - + * [1 1 scale 1] [mcp.meter stretch_sec 21 stretch_sec] [mcp.meter{2} mcp.volume.label{3}] [-4 0 0 mcp.volume.label{3}]
set mcp.volume.label.color mcp.volume.label{h}>2 [100 100 100] [38 38 38]
set mcp.recarm + * scale [0 0 20 20] ?narrowMode{0} - + [mcp.meter{2}] [stretch_sec stretch_sec] * scale [-8 16] + - [stretch_sec stretch_sec] * scale [-36 16] [mcp.meter{2}]
set mcp.recmon + + [0 padding] [mcp.recarm mcp.recarm] * scale [0 19 21 20]
set mcp.mute + + [0 padding] [mcp.recmon mcp.recmon] * scale [0 19 20 20]
set mcp.solo + + [0 padding] [mcp.mute mcp.mute] * scale [0 21 20 20]
set mcp.label + + + * scale gapmode{0}==1 !sidebarMode{0} [14 0 -14 27] [13 0 -13 27] gapmode{0}==2 [0 0 -14 27] [0 0 0 27] [0 bot_sec mcp.size{0}] ?mcp_control_align{0} * - mcp_maxfolderdepth folderdepth [0 0 0 mcp_indent_s{0}] [0]
set mcp.trackidx.color ?track_selected [50 50 50] .
set fixture_end 0
endmacro
]=],
-- 53: reARK_6.73.ReaperThemeZip
[=[
mcp_pan_zeroline 85000000
drawMcp 2.0
set master.mcp.volume.label.color master.mcp.volume.label{h}>2 [100 100 100] [38 38 38]
set master.mcp.meter.rmsreadout.color [255 255 255 255 0 0 0 0]
set master.mcp.meter.scale.color.unlit.top [255 255 255 120 0 0 0 0]
set master.mcp.label.color [184 184 184]
macro drawMcp scale
set fx_sec + [sidebar_sec{2} 0 mcp.size{0}] * scale [0 0 0 33]
set pan_sec + [sidebar_sec{2} fx_sec{3} mcp.size{0}] * scale !panLabelsMode{0} h<hide_pan_s{0} [0 0 0 6] [0 0 0 28] [0 0 0 48]
set padding * scale stretch_sec_height{0}<padding_reduction_h{0} stretch_sec_height{0}<padding_reduction_h{1} [0 2] [0 3] [0 4]
set mcp.fxlist.font scale==1 [1 16 0 0 0 0 1 4] scale==1.5 [6 24 0 0 0 0 2 6] [11 32 0 0 0 0 2 8]
set mcp.fxlist.margin * [scale scale scale scale 1 scale] [4 0 4 0 0.5 14]
set mcp.sendlist.font scale==1 [1 20 0 0 0 0 1 4] scale==1.5 [6 28 0 0 0 0 2 6] [11 36 0 0 0 0 2 8]
set mcp.sendlist.margin * scale [4 0 4 0 0 0 14]
set mcp.fx + [fx_sec 0 nchan_offs_twothird{0}] * scale ?narrowMode{0} [4 7 28 20] [7 7 43 20]
set mcp.fxbyp + + [mcp.fx mcp.fx nchan_offs_third{0}] [mcp.fx{2}] * scale ?narrowMode{0} [0 0 19 20] [0 0 29 20]
set mcp.pan.label.color val_color
set mcp.width.label.margin [0 0 0 0 0.5]
set mcp.recinput.color ?track_selected [225 225 225] [200 200 200]
set mcp.fxin ?narrowMode{0} [0] h<hide_inputFX_s{0} [0] + [mcp.recinput mcp.recinput] + [nchan_offs{0}] * scale [0 16 75 12]
set mcp.meter.readout.color !labelsMode{0} [0 0 0 0 0 0 0 0] [100 100 100 255 255 175 194 255]
set mcp.meter.scale.color.unlit.top !labelsMode{0} [0 0 0 0 0 0 0 0] ?recarm [231 75 75 230 0 0 0 0] [255 255 255 60 0 0 0 0]
set mcp.volume ?narrowMode{0} + - + [stretch_sec stretch_sec] [nchan_offs_half stretch_sec{3}] * scale [-4 21] * scale [0 0 21 21] - + * [1 1 scale 1] [mcp.meter stretch_sec 21 stretch_sec] [mcp.meter{2} mcp.volume.label{3}] [-2 0 0 mcp.volume.label{3}]
set mcp.volume.label.color mcp.volume.label{h}>2 [100 100 100] [38 38 38]
set mcp.recarm + * scale [0 0 36 24] ?narrowMode{0} - + [mcp.meter{2}] [stretch_sec stretch_sec] * scale [-1 17] + - [stretch_sec stretch_sec] * scale [-27 17] [mcp.meter{2}]
set mcp.mute + + [0 padding] [mcp.recmon mcp.recmon] * scale [0 19 21 20]
set mcp.solo + + [0 padding] [mcp.mute mcp.mute] * scale [0 21 21 20]
set mcp.label + + + * scale gapmode{0}==1 !sidebarMode{0} [14 0 -14 27] [13 0 -13 27] gapmode{0}==2 ?narrowMode{0} [0 0 -12 27] [0 0 -14 27] [0 0 0 26] [0 bot_sec mcp.size{0}] ?mcp_control_align{0} * - mcp_maxfolderdepth folderdepth [0 0 0 mcp_indent_s{0}] [0]
set mcp.trackidx.color ?track_selected [50 50 50] .
set mcp.extmixer.mode [1]
set fixture_end 0
endmacro
macro trackLabelColor element
set element ?track_selected [235 235 235] ?trackcolor_valid ?TrackLabelCColor{0} luma{0}<120 + custom_col [80 80 80] custom_col [120 120 120] [120 120 120]
endmacro
]=],
-- 54: theFRXST 3.three.ReaperThemeZip
[=[
mcp_pan_zeroline 00000000
clear mcp.*
set mcp.size [124 344]
set mcp.pan.fadermode [1]
set mcp.extmixer.mode [1]
set mcp.extmixer.position + low_marg2 [4 26 118 26 0 0 0 1]
set mcp.fxlist.margin [10 0 5 0 0 1 0 4]
set mcp.fxlist.font [8 23 0 0 0 0 0 4]
set mcp.sendlist.font [8 27 0 0 0 0 0 4]
set mcp.fx h<373 [0] [7 59 25 25 0 1 0 1]
set mcp.io h<373 [0] [94 59 22 25 0 1 0 1]
set mcp.recinput h<350 [0] [7 84 80 25 0 1 0 1]
set mcp.recmon h<324 [0] [9 109 106 25 0 1 0 1]
set mcp.pan h<252 [0] [13 169 36 21 0 1 0 1]
set mcp.width h<226 [0] [13 194 36 21 0 1 0 1]
set mcp.mute h<168 [0] [13 262 36 25 0 1 0 1]
set mcp.recarm h<132 [0] [13 312 36 25 0 1 0 1]
set mcp.volume h<132 [4 318 70 25 0 1 0 1] h<290 [52 90 22 246 0 0 0 1] [52 145 22 191 0 1 0 1]
set mcp.meter h<290 [76 90 38 247 0 0 0 1] [76 145 38 191 0 1 0 1]
set mcp.custom.panelbg h<375 [4 83 116 258 0 0 0 1] [4 54 116 287 0 1 0 1]
set mcp.custom.panelbg.color !track_selected [0 0 0 0 38 38 38 255] ?track_selected [0 0 0 0 64 64 64 255]
set mcp.width.label.margin [0 0 0 0 0.5]
set mcp.trackidx.color [160 160 160]
set mcp.volume.label.color [160 160 160]
set mcp.pan.label.color [160 160 160]
set mcp.recinput.color [157 157 157]
set mcp.meter.scale.color.unlit.top [170 170 170]
set mcp.meter.readout.color [255 255 255 255 193 255 240 255]
clear master.mcp.*
set master.mcp.mono h<290 [0] [12 138 35 25 0 1 0 1]
set master.mcp.volume h<148 [4 318 50 25 0 1 0 1] h<347 [49 90 22 246 0 0 0 1] [49 88 22 249 0 1 0 1]
set master.mcp.volume.label.color [160 160 160]
set master.mcp.meter.scale.color.unlit.top [160 160 160]
set master.mcp.meter.rmsreadout.color [255 255 255 255 193 255 240 255]
; custom_mcp_paneltopleft
]=],
}
-- Studio Graphite Console: synthetic framing and fixed normal-strip contracts.
local graphite_script=#scripts+1
scripts[graphite_script]=[=[
define_parameter textBrightness '.' 100
define_parameter colorTrackLabels '.' 1
define_parameter customColorDepthParam '.' 30
define_parameter selectStrength '.' 25
define_parameter selDot '.' 1
define_parameter mcpDivOpacity '.' 80
define_parameter mcpBgColR '.' 30
define_parameter mcpBgColG '.' 33
define_parameter mcpBgColB '.' 36
define_parameter masterMcpBgColR '.' 43
define_parameter masterMcpBgColG '.' 45
define_parameter masterMcpBgColB '.' 48
define_parameter LayoutA-verboseMcp '.' 0
define_parameter LayoutA-mcpMeterReadout '.' 1
define_parameter LayoutA-mcpMeterValsSel '.' 1
define_parameter LayoutA-mcpMeterValsRecarm '.' 1
define_parameter LayoutA-mcpNormalDarkButtons '.' 1
define_parameter LayoutA-mcpNormalShowSecIn '.' 300
define_parameter LayoutA-mcpNormalShowSecPan '.' 200
define_parameter LayoutA-mcpNormalShowRoute '.' 1
define_parameter LayoutA-mcpNormalShowSecFx '.' 1
define_parameter LayoutA-mcpNormalShowEnv '.' 1
define_parameter LayoutA-mcpNormalShowPhase '.' 1
macro drawMcp thisLayout Scale
set mcpHeightAt200 / - h * Scale thisMcpfolderIndent{0} * 0.5 Scale
set mcpFormW * Scale [52 88]
set mcpForm mcpWidth{0}<mcpFormW{0} [1] mcpWidth{0}<mcpFormW{1} [2] [3]
set mcp.custom.sectionTop mcpForm{0}==3 + [sidebarWidth mcpListH{0} mcpWidth{0}] * Scale mcpHeightAt200{0}>Layout##thisLayout##-mcpNormalShowSecIn{0} [0 0 0 50] [0]
set mcp.custom.recinputBg_h mcpForm{0}==3 !mcp.custom.sectionTop{3} [0] + [mcp.custom.sectionTop mcp.custom.sectionTop] + [0 0 mcpWidth{0}] * Scale [6 6 -12 20]
set mcp.custom.recmodeBg_h mcpForm{0}==3 !mcp.custom.sectionTop{3} [0] + [mcp.custom.sectionTop mcp.custom.sectionTop] * Scale [6 30 40 20]
set mcp.custom.sectionPan mcpForm{0}==3 + + [sidebarWidth mcpListH{0} mcpWidth{0}] [0 mcp.custom.sectionTop{3}] mcpHeightAt200{0}<Layout##thisLayout##-mcpNormalShowSecPan{0} [0] * Scale !Layout##thisLayout##-verboseMcp{0} [0 0 0 30] [0 0 0 46]
set mcp.custom.sectionButtons mcpForm{0}==3 + [sidebarWidth] + [mcpWidth{0} mcp.custom.sectionPan] - + * Scale [-32 0 32] [0 mcp.custom.sectionPan{3} 0 h] + + [0 0 0 mcp.custom.sectionPan{1}] [0 0 0 mcp.custom.sectionPan{3}] [0 0 0 sectionBottomH{0}]
set mcp.custom.mcpDarkBox mcpForm{0}==3 + + [sidebarWidth mcp.custom.sectionPan w h] [0 mcp.custom.sectionPan{3}] * -1 + + [0 0 mcp.custom.sectionButtons sectionBottomH] [0 0 sidebarWidth mcp.custom.sectionPan{1}] [0 0 0 mcp.custom.sectionPan{3}]
set mcp.meter mcpForm{0}==3 + + * Scale [4 6 -32 -36] [mcp.custom.mcpDarkBox mcp.custom.mcpDarkBox mcp.custom.mcpDarkBox mcp.custom.mcpDarkBox] * [0 1 0 -1] [0 mcp.volume.label{3} 0 mcp.volume.label{3}]
set mcp.volume mcpForm{0}==3 + + [mcp.custom.mcpDarkBox mcp.custom.mcpDarkBox 0 mcp.custom.mcpDarkBox] + [mcp.custom.mcpDarkBox{2}] * Scale [-26 6 25 -36] * [0 1 0 -1] [0 mcp.volume.label{3} 0 mcp.volume.label{3}]
set mcp.recarm mcpForm{0}==3 + + [mcp.volume mcp.volume] * [0.5 1] [mcp.volume{2} mcp.volume{3}] * Scale [-12 4 24 20]
mcpFollow mcp.mute 20 20 0 1 3
mcpFollow mcp.solo 20 20 0 1 3
mcpFollow mcp.io 20 mcpIoH{0} 0 0 3
set mcp.custom.mcpNameBg mcpForm{0}==3 + + [0 mcp.custom.sectionBottom mcpWidth] * Scale + [0 0 0 24] [0 0 0 mcpFolderBalance{0}] [0 0 sidebarWidth]
set mcp.custom.mcpIdxBg mcpForm{0}==3 + + [0 mcp.custom.mcpNameBg mcpWidth] * Scale [0 0 0 20] [0 mcp.custom.mcpNameBg{3} sidebarWidth]
set mcp.fxlist.font + * Scale [0 18 80 80] Scale{0}==1 [7] Scale{0}==1.5 [10] [16]
set mcp.sendlist.font + * Scale [0 18 80 80] Scale{0}==1 [7] Scale{0}==1.5 [10] [16]
set mcpTintRatio 0
custom mcp.custom.panelShade '' 0 '' 'console_mcp_shade'
set mcp.custom.panelShade customColorRatio{0}>0 + [0 0 mcp.size{0} 0 0 0 1 1] * Scale [0 0 0 360] [0]
endMacro
macro drawMasterMcp Scale
set master.mcp.custom.sectionPan + [0 0 master.mcp.size{0}] * Scale + [0 0 -32] !masterMcpVals{0} [0 0 0 30] [0 0 0 46]
set master.mcp.custom.darkBox - + + * Scale [6 0 -38] [0 master.mcp.custom.sectionPan master.mcp.size{0} h] [0 master.mcp.custom.sectionPan{3}] [0 0 0 master.mcp.custom.sectionPan]
set master.mcp.meter + master.mcp.custom.darkBox * Scale + !masterMcpLabels{0} [0 6 -24 -12] [0 6 -24 -26] !masterMcpVals{0} [0] [0 14 0 -14]
set master.mcp.volume + + [master.mcp.meter master.mcp.meter 0 master.mcp.meter] [master.mcp.meter{2}] * Scale [0 0 24]
endMacro
]=]
local settings = {
[=[
mcp_fx_normal=13160659
mcp_fx_bypassed=6910836
mcp_fx_offlined=5471186
mcp_sends_normal=13160659
mcp_sends_muted=6910836
mcp_send_midihw=13408614
mcp_list_scrollbar=6910836
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=3750201
col_seltrack2=-13816531
col_mixerbg=1973790
col_tcp_text=13160659
col_tcp_textsel=13160659
lb_font=0000000000000000000000000000000000000000000000000000000043616c6962726900
]=],
[=[
mcp_fx_normal=14214629
mcp_fx_bypassed=9211020
mcp_fx_offlined=6523876
mcp_sends_normal=14214629
mcp_sends_muted=9211020
mcp_send_midihw=13408614
mcp_list_scrollbar=8553090
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=14079438
col_seltrack2=-4737109
col_mixerbg=2434847
col_tcp_text=1907218
col_tcp_textsel=1907218
lb_font=0000000000000000000000000000000000000000000000000000000043616c6962726900
]=],
[=[
mcp_fx_normal=3683632
mcp_fx_bypassed=10530982
mcp_fx_offlined=2522613
mcp_sends_normal=7498332
mcp_sends_muted=9543571
mcp_send_midihw=12948538
mcp_list_scrollbar=9543571
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=13955824
col_seltrack2=-1049601
col_mixerbg=11716030
col_tcp_text=7498332
col_tcp_textsel=7498332
lb_font=0000000000000000000000000000000000000000000000000000000043616c6962726900
]=],
[=[
mcp_fx_normal=15859709
mcp_fx_bypassed=6713454
mcp_fx_offlined=2070525
mcp_sends_normal=15859709
mcp_sends_muted=6713454
mcp_send_midihw=15718758
mcp_list_scrollbar=6713454
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=2830897
col_seltrack2=-14538713
col_mixerbg=1250838
col_tcp_text=15859709
col_tcp_textsel=15859709
lb_font=0000000000000000000000000000000000000000000000000000000043616c6962726900
]=],
[=[
mcp_fx_normal=16580594
mcp_fx_bypassed=7894635
mcp_fx_offlined=7385855
mcp_sends_normal=16580594
mcp_sends_muted=7894635
mcp_send_midihw=15848828
mcp_list_scrollbar=7894635
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=4209456
col_seltrack2=-13225689
col_mixerbg=1973014
col_tcp_text=16580594
col_tcp_textsel=16580594
lb_font=0000000000000000000000000000000000000000000000000000000043616c6962726900
]=],
[=[
mcp_fx_normal=15856362
mcp_fx_bypassed=7826793
mcp_fx_offlined=6200319
mcp_sends_normal=15856362
mcp_sends_muted=7826793
mcp_send_midihw=12308892
mcp_list_scrollbar=7826793
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=4404273
col_seltrack2=-12965336
col_mixerbg=2168854
col_tcp_text=15856362
col_tcp_textsel=15856362
lb_font=0000000000000000000000000000000000000000000000000000000043616c6962726900
]=],
[=[
mcp_fx_normal=16448764
mcp_fx_bypassed=7499890
mcp_fx_offlined=6789372
mcp_sends_normal=16448764
mcp_sends_muted=7499890
mcp_send_midihw=15260792
mcp_list_scrollbar=7499890
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=3683382
col_seltrack2=-13751763
col_mixerbg=1710105
col_tcp_text=16448764
col_tcp_textsel=16448764
lb_font=0000000000000000000000000000000000000000000000000000000043616c6962726900
]=],
[=[
mcp_fx_normal=15987199
mcp_fx_bypassed=6973810
mcp_fx_offlined=7376371
mcp_sends_normal=15987199
mcp_sends_muted=6973810
mcp_send_midihw=13425285
mcp_list_scrollbar=6973810
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=3092278
col_seltrack2=-14342868
col_mixerbg=1381657
col_tcp_text=15987199
col_tcp_textsel=15987199
lb_font=0000000000000000000000000000000000000000000000000000000043616c6962726900
]=],
[=[
mcp_fx_normal=16773623
mcp_fx_bypassed=7104361
mcp_fx_offlined=5477373
mcp_sends_normal=16773623
mcp_sends_muted=7104361
mcp_send_midihw=15127642
mcp_list_scrollbar=7104361
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=2960428
col_seltrack2=-14540254
col_mixerbg=1250067
col_tcp_text=16773623
col_tcp_textsel=16773623
lb_font=0000000000000000000000000000000000000000000000000000000043616c6962726900
]=],
[=[
mcp_fx_normal=13421772
mcp_fx_bypassed=8558260
mcp_fx_offlined=8159402
mcp_sends_normal=13421772
mcp_sends_muted=8750502
mcp_send_midihw=13421619
mcp_list_scrollbar=10058342
col_vubot=1199114
col_vumid=2529558
col_vutop=6412407
col_vuclip=9659
col_seltrack=13487565
col_seltrack2=-2137614698
col_mixerbg=2038553
col_tcp_text=1907218
col_tcp_textsel=1907218
lb_font=00000000000000000000000000000000000000000000000000000000526f626f746f00
]=],
[=[
mcp_fx_normal=15461355
mcp_fx_bypassed=8436223
mcp_fx_offlined=10066431
mcp_sends_normal=14277081
mcp_sends_muted=7434236
mcp_send_midihw=16777113
mcp_list_scrollbar=12166551
col_vubot=1199114
col_vumid=2529558
col_vutop=6412407
col_vuclip=9659
col_seltrack=13487565
col_seltrack2=-2138206835
col_mixerbg=6580584
col_tcp_text=1907218
col_tcp_textsel=1907218
lb_font=00000000000000000000000000000000000000000000000000000000526f626f746f00
]=],
[=[
mcp_fx_normal=13421772
mcp_fx_bypassed=8558260
mcp_fx_offlined=8159402
mcp_sends_normal=13421772
mcp_sends_muted=8750502
mcp_send_midihw=13421619
mcp_list_scrollbar=10058342
col_vubot=1199114
col_vumid=2529558
col_vutop=6412407
col_vuclip=9659
col_seltrack=13487565
col_seltrack2=-2137614698
col_mixerbg=3156520
col_tcp_text=1907218
col_tcp_textsel=1907218
lb_font=00000000000000000000000000000000000000000000000000000000526f626f746f00
]=],
[=[
mcp_fx_normal=13421772
mcp_fx_bypassed=557309
mcp_fx_offlined=4473318
mcp_sends_normal=16777164
mcp_sends_muted=4013528
mcp_send_midihw=13421619
mcp_list_scrollbar=3355443
col_vubot=13395507
col_vumid=16750899
col_vutop=16764006
col_vuclip=9659
col_seltrack=13487565
col_seltrack2=-2138206835
col_mixerbg=4209721
col_tcp_text=1907218
col_tcp_textsel=1907218
lb_font=00000000000000000000000000000000000000000000000000000000526f626f746f00
]=],
[=[
mcp_fx_normal=13421772
mcp_fx_bypassed=557309
mcp_fx_offlined=4473318
mcp_sends_normal=16777164
mcp_sends_muted=4013528
mcp_send_midihw=13421619
mcp_list_scrollbar=8410943
col_vubot=3300386
col_vumid=4753971
col_vutop=6863429
col_vuclip=9659
col_seltrack=13487565
col_seltrack2=-2137614698
col_mixerbg=2038553
col_tcp_text=1907218
col_tcp_textsel=1907218
lb_font=00000000000000000000000000000000000000000000000000000000526f626f746f00
]=],
[=[
mcp_fx_normal=13425113
mcp_fx_bypassed=11187711
mcp_fx_offlined=13421760
mcp_sends_normal=2631720
mcp_sends_muted=66070
col_vubot=9159764
col_vumid=2928781
col_vutop=23551
col_vuclip=255
col_seltrack=13425113
col_seltrack2=-2134061888
col_mixerbg=2434847
col_tcp_text=1907218
col_tcp_textsel=1907218
lb_font=00000000000000000000000000000000000000000000000000000000417269616c00
]=],
[=[
mcp_fx_normal=10790052
mcp_fx_bypassed=6522520
mcp_fx_offlined=6513560
mcp_sends_normal=10724259
mcp_sends_muted=6522520
mcp_send_midihw=2631720
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=255
col_seltrack=13816530
col_seltrack2=-2134522427
col_mixerbg=3355443
col_tcp_text=1907218
col_tcp_textsel=1907218
lb_font=00000000000000000000000000000000000000000000000000000000417269616c00
]=],
[=[
mcp_fx_normal=12566463
mcp_fx_bypassed=4295379
mcp_fx_offlined=4013528
mcp_sends_normal=12566463
mcp_sends_muted=4013528
mcp_send_midihw=11590912
mcp_list_scrollbar=16777215
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=9013633
col_seltrack2=-2138470015
col_mixerbg=3355443
col_tcp_text=1907218
col_tcp_textsel=1907218
lb_font=0000000000000000000000000000000000000000000000000000000043616c6962726900
]=],
[=[
mcp_fx_normal=2500134
mcp_fx_bypassed=48863
mcp_fx_offlined=5969407
mcp_sends_normal=12566463
mcp_sends_muted=4013528
mcp_send_midihw=14086505
mcp_list_scrollbar=16777215
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=9013633
col_seltrack2=-2138470015
col_mixerbg=3355443
col_tcp_text=1907218
col_tcp_textsel=1907218
lb_font=00000000000000000000000000000000000000000000000000000000496e74657200
]=],
[=[
mcp_fx_normal=10526880
mcp_fx_bypassed=48863
mcp_fx_offlined=5969407
mcp_sends_normal=12566463
mcp_sends_muted=4013528
mcp_send_midihw=14086505
mcp_list_scrollbar=16777215
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=9013633
col_seltrack2=-2138470015
col_mixerbg=3355443
col_tcp_text=1907218
col_tcp_textsel=1907218
lb_font=0000000000000000000000000000000000000000000000000000000043616c6962726900
]=],
[=[
mcp_fx_normal=10526880
mcp_fx_bypassed=48863
mcp_fx_offlined=5969407
mcp_sends_normal=12566463
mcp_sends_muted=4013528
mcp_send_midihw=14086505
mcp_list_scrollbar=16777215
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=9013633
col_seltrack2=-2138470015
col_mixerbg=3355443
col_tcp_text=1907218
col_tcp_textsel=1907218
lb_font=00000000000000000000000000000000000000000000000000000000496e74657200
]=],
[=[
mcp_fx_normal=2500134
mcp_fx_bypassed=4671458
mcp_fx_offlined=4227327
mcp_sends_normal=10723484
mcp_sends_muted=6914198
mcp_send_midihw=11590912
mcp_list_scrollbar=9342087
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=9079168
col_seltrack2=-2138404480
col_mixerbg=1710618
col_tcp_text=1907218
col_tcp_textsel=1907218
lb_font=0000000000000000000000000000000000000000000000000000000043616c6962726900
]=],
[=[
mcp_fx_normal=2171169
mcp_fx_bypassed=1973790
mcp_fx_offlined=10263708
mcp_sends_normal=16774619
mcp_sends_muted=9737364
mcp_send_midihw=16774619
mcp_list_scrollbar=16774624
col_vubot=7264573
col_vumid=7264573
col_vutop=7264573
col_vuclip=4210943
col_seltrack=3815735
col_seltrack2=-2144128464
col_mixerbg=2105118
col_tcp_text=16774619
col_tcp_textsel=16774619
lb_font=00000000000000000000000000000000000000000000000000000000417269616c00
]=],
[=[
mcp_fx_normal=8750469
mcp_fx_bypassed=11372821
mcp_fx_offlined=4406780
mcp_sends_normal=4868938
mcp_sends_muted=14328345
mcp_send_midihw=202
mcp_list_scrollbar=12566463
col_vubot=15841342
col_vumid=15841342
col_vutop=15841342
col_vuclip=255
col_seltrack=16777208
col_seltrack2=-2141496485
col_mixerbg=3158064
col_tcp_text=14671839
col_tcp_textsel=4210752
lb_font=0000000000000000000000000000000000000000000000000000000048656c766574696361204e65756500
]=],
[=[
mcp_fx_normal=7237230
mcp_fx_bypassed=9794048
mcp_fx_offlined=196768
mcp_sends_normal=10526880
mcp_sends_muted=11432980
mcp_send_midihw=202
mcp_list_scrollbar=9211020
col_vubot=15841342
col_vumid=15841342
col_vutop=15841342
col_vuclip=255
col_seltrack=16777208
col_seltrack2=-2141496485
col_mixerbg=2631720
col_tcp_text=14869212
col_tcp_textsel=4210752
lb_font=0000000000000000000000000000000000000000000000000000000048656c766574696361204e65756500
]=],
[=[
mcp_fx_normal=7566708
mcp_fx_bypassed=11372821
mcp_fx_offlined=4406780
mcp_sends_normal=4868938
mcp_sends_muted=12694272
mcp_send_midihw=202
mcp_list_scrollbar=12566463
col_vubot=15841342
col_vumid=15841342
col_vutop=15841342
col_vuclip=255
col_seltrack=16777208
col_seltrack2=-2141496485
col_mixerbg=3158064
col_tcp_text=14671839
col_tcp_textsel=4210752
lb_font=0000000000000000000000000000000000000000000000000000000048656c766574696361204e65756500
]=],
[=[
mcp_fx_normal=14606046
mcp_fx_bypassed=9465049
mcp_fx_offlined=7434602
mcp_sends_normal=14606046
mcp_sends_muted=11316649
mcp_send_midihw=14606046
mcp_list_scrollbar=2039326
col_vubot=3966780
col_vumid=1693465
col_vutop=45823
col_vuclip=1908169
col_seltrack=3289135
col_seltrack2=-2144589014
col_mixerbg=2565669
col_tcp_text=10132115
col_tcp_textsel=16777215
lb_font=000000000000000000000000000000000000000000000000000000004172696d6f2053656d69426f6c6400
]=],
[=[
mcp_fx_normal=14606046
mcp_fx_bypassed=9465049
mcp_fx_offlined=7434602
mcp_sends_normal=14606046
mcp_sends_muted=11316649
mcp_send_midihw=14606046
mcp_list_scrollbar=2039326
col_vubot=3966780
col_vumid=1693465
col_vutop=45823
col_vuclip=1908169
col_seltrack=3289135
col_seltrack2=-2144589014
col_mixerbg=3289135
col_tcp_text=10132115
col_tcp_textsel=16777215
lb_font=000000000000000000000000000000000000000000000000000000004172696d6f2053656d69426f6c6400
]=],
[=[
mcp_fx_normal=8091244
mcp_fx_bypassed=3092073
mcp_fx_offlined=1776411
mcp_sends_normal=8091244
mcp_sends_muted=3092073
mcp_send_midihw=13289667
col_vubot=1599264
col_vumid=65280
col_vutop=65535
col_vuclip=255
col_seltrack=2500134
col_seltrack2=-2144983514
col_mixerbg=2500134
col_tcp_text=1776411
col_tcp_textsel=1776411
lb_font=000000000000000000000000000000000000000000000000000000005461686f6d6100
]=],
[=[
mcp_fx_normal=13421772
mcp_fx_bypassed=6645093
mcp_fx_offlined=6710886
mcp_sends_normal=13355979
mcp_sends_muted=8421504
mcp_send_midihw=13421772
mcp_list_scrollbar=2631720
col_vubot=8440934
col_vumid=6736998
col_vutop=6737024
col_vuclip=6710886
col_seltrack=4605510
col_seltrack2=-2144128205
col_mixerbg=3355443
col_tcp_text=12632256
col_tcp_textsel=12632256
lb_font=00000000000000000000000000000000000000000000000000000000417269616c00
]=],
[=[
mcp_fx_normal=2500134
mcp_fx_bypassed=48863
mcp_fx_offlined=5969407
mcp_sends_normal=12566463
mcp_sends_muted=4013528
mcp_send_midihw=14086505
mcp_list_scrollbar=16777215
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=6579300
col_seltrack2=-2140904348
col_mixerbg=3355443
col_tcp_text=1907218
col_tcp_textsel=1907218
lb_font=0000000000000000000000000000000000000000000000000000000043616c6962726900
]=],
[=[
mcp_fx_normal=1579032
mcp_fx_bypassed=11184810
mcp_fx_offlined=7895220
mcp_sends_normal=10540386
mcp_sends_muted=7765739
mcp_send_midihw=13290186
mcp_list_scrollbar=9605778
col_vubot=3438144
col_vumid=6142061
col_vutop=5272831
col_vuclip=4343551
col_seltrack=855309
col_seltrack2=-2146628339
col_mixerbg=2039583
col_tcp_text=13485487
col_tcp_textsel=1907218
lb_font=0000000000000000000000000000000000000000000000000000000043616c6962726900
]=],
[=[
mcp_fx_normal=592137
mcp_fx_bypassed=10197915
mcp_fx_offlined=15132390
mcp_sends_normal=592137
mcp_sends_muted=10197915
mcp_send_midihw=592137
mcp_list_scrollbar=9211020
col_vubot=3845188
col_vumid=4973657
col_vutop=589823
col_vuclip=255
col_seltrack=10395294
col_seltrack2=-2139127937
col_mixerbg=6579300
col_tcp_text=16777215
col_tcp_textsel=16777215
lb_font=00000000000000000000000000000000000000000000000000000000417269616c00
]=],
[=[
mcp_fx_normal=12566463
mcp_fx_bypassed=3856383
mcp_fx_offlined=2366701
mcp_sends_normal=16549563
mcp_sends_muted=2366701
mcp_send_midihw=2749696
mcp_list_scrollbar=2500134
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=8224125
col_seltrack2=-2139259523
col_mixerbg=2500134
col_tcp_text=8224125
col_tcp_textsel=986895
lb_font=0000000000000000000000000000000000000000000000000000000043616c6962726900
]=],
[=[
mcp_fx_normal=0
mcp_fx_bypassed=16777215
mcp_fx_offlined=10921638
mcp_sends_normal=0
mcp_sends_muted=16777215
mcp_send_midihw=1315860
mcp_list_scrollbar=12632256
col_vubot=8746248
col_vumid=11446843
col_vutop=11446843
col_vuclip=242427
col_seltrack=6239507
col_seltrack2=-2141244141
col_mixerbg=3881787
col_tcp_text=0
col_tcp_textsel=16736009
lb_font=00000000000000000000000000000000000000000000000000000000417269616c00
]=],
[=[
mcp_fx_normal=14211288
mcp_fx_bypassed=14211288
mcp_fx_offlined=10921638
mcp_sends_normal=14211288
mcp_sends_muted=16777215
mcp_send_midihw=1315860
mcp_list_scrollbar=12632256
col_vubot=8746248
col_vumid=11446843
col_vutop=11446843
col_vuclip=242427
col_seltrack=6239250
col_seltrack2=-2141244398
col_mixerbg=2368548
col_tcp_text=13421772
col_tcp_textsel=0
lb_font=00000000000000000000000000000000000000000000000000000000417269616c00
]=],
[=[
mcp_fx_normal=14211288
mcp_fx_bypassed=14211288
mcp_fx_offlined=10921638
mcp_sends_normal=14211288
mcp_sends_muted=16777215
mcp_send_midihw=1315860
mcp_list_scrollbar=12632256
col_vubot=16384
col_vumid=45056
col_vutop=109822
col_vuclip=255
col_seltrack=6239250
col_seltrack2=-2141244398
col_mixerbg=1842204
col_tcp_text=13421772
col_tcp_textsel=0
lb_font=00000000000000000000000000000000000000000000000000000000417269616c00
]=],
[=[
mcp_fx_normal=15646093
mcp_fx_bypassed=8746338
mcp_fx_offlined=7039885
mcp_sends_normal=7655134
mcp_sends_muted=5468799
mcp_send_midihw=2631720
mcp_list_scrollbar=9211020
col_vubot=2320938
col_vumid=3116600
col_vutop=376793
col_vuclip=7158467
col_seltrack=5066061
col_seltrack2=-2143601861
col_mixerbg=2039583
col_tcp_text=12040119
col_tcp_textsel=13553358
lb_font=00000000000000000000000000000000000000000000000000000000417269616c00
]=],
[=[
mcp_fx_normal=15066597
mcp_fx_bypassed=3117503
mcp_fx_offlined=4935614
mcp_sends_normal=6803454
mcp_sends_muted=6643428
mcp_send_midihw=16693574
mcp_list_scrollbar=9211020
col_vubot=12477994
col_vumid=16693574
col_vutop=16693574
col_vuclip=4530687
col_seltrack=11776947
col_seltrack2=-2137417319
col_mixerbg=4013373
col_tcp_text=16119285
col_tcp_textsel=16777215
lb_font=00000000000000000000000000000000000000000000000000000000466972612053616e7300
]=],
[=[
mcp_fx_normal=14211288
mcp_fx_bypassed=3899040
mcp_fx_offlined=3816092
mcp_sends_normal=6803454
mcp_sends_muted=6643428
mcp_send_midihw=16693574
mcp_list_scrollbar=9211020
col_vubot=12477994
col_vumid=16693574
col_vutop=16693574
col_vuclip=4530687
col_seltrack=10000536
col_seltrack2=-2138930558
col_mixerbg=3355443
col_tcp_text=14277081
col_tcp_textsel=15132390
lb_font=00000000000000000000000000000000000000000000000000000000466972612053616e7300
]=],
[=[
mcp_fx_normal=13487565
mcp_fx_bypassed=7237230
mcp_fx_offlined=5921465
mcp_sends_normal=10526880
mcp_sends_muted=6250335
mcp_send_midihw=13150870
mcp_list_scrollbar=16777215
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=3158064
col_seltrack2=2368548
col_mixerbg=131586
col_tcp_text=1907218
col_tcp_textsel=1907218
lb_font=00000000000000000000000000000000000000000000000000000000496e74657200
]=],
[=[
mcp_fx_normal=16773574
mcp_fx_bypassed=8484182
mcp_fx_offlined=7027711
mcp_sends_normal=16773574
mcp_sends_muted=5069567
mcp_send_midihw=16759094
mcp_list_scrollbar=11304751
col_vubot=16759094
col_vumid=3060479
col_vutop=7027711
col_vuclip=7027711
col_seltrack=3945519
col_seltrack2=-2144327387
col_mixerbg=1972502
col_tcp_text=16773574
col_tcp_textsel=16773574
lb_font=00000000000000000000000000000000000000000000000000000000496e746572204d656469756d00
]=],
[=[
mcp_fx_normal=4010000
mcp_fx_bypassed=9668722
mcp_fx_offlined=4923356
mcp_sends_normal=4010000
mcp_sends_muted=2239700
mcp_send_midihw=13664010
mcp_list_scrollbar=14066523
col_vubot=16759094
col_vumid=3060479
col_vutop=7027711
col_vuclip=7027711
col_seltrack=15986926
col_seltrack2=-2132813355
col_mixerbg=13485503
col_tcp_text=4010000
col_tcp_textsel=4010000
lb_font=00000000000000000000000000000000000000000000000000000000496e746572204d656469756d00
]=],
[=[
mcp_fx_normal=8091244
mcp_fx_bypassed=3092073
mcp_fx_offlined=1776411
mcp_sends_normal=8091244
mcp_sends_muted=3092073
mcp_send_midihw=7109739
col_vubot=1599264
col_vumid=65280
col_vutop=65535
col_vuclip=255
col_seltrack=6445902
col_seltrack2=-2141037746
col_mixerbg=2500134
col_tcp_text=1776411
col_tcp_textsel=1776411
lb_font=000000000000000000000000000000000000000000000000000000005461686f6d6100
]=],
[=[
mcp_fx_normal=11250603
mcp_fx_bypassed=5066061
mcp_fx_offlined=5066061
mcp_sends_normal=11250603
mcp_sends_muted=5066061
mcp_send_midihw=5066061
mcp_list_scrollbar=5197647
col_vubot=15841342
col_vumid=0
col_vutop=6052956
col_vuclip=6053119
col_seltrack=4473924
col_seltrack2=-2141496485
col_mixerbg=1973790
col_tcp_text=11250603
col_tcp_textsel=11250603
lb_font=0000000000000000000000000000000000000000000000000000000048656c766574696361204e65756500
]=],
[=[
mcp_fx_normal=7960953
mcp_fx_bypassed=7960953
mcp_fx_offlined=7960953
mcp_sends_normal=7960953
mcp_sends_muted=7960953
mcp_send_midihw=7960953
mcp_list_scrollbar=5197647
col_vubot=15841342
col_vumid=0
col_vutop=6052956
col_vuclip=6053119
col_seltrack=15724527
col_seltrack2=-2131759121
col_mixerbg=16777215
col_tcp_text=11250603
col_tcp_textsel=11250603
lb_font=0000000000000000000000000000000000000000000000000000000048656c766574696361204e65756500
]=],
[=[
mcp_fx_normal=7960953
mcp_fx_bypassed=7960953
mcp_fx_offlined=7960953
mcp_sends_normal=7960953
mcp_sends_muted=7960953
mcp_send_midihw=7960953
mcp_list_scrollbar=5197647
col_vubot=15841342
col_vumid=0
col_vutop=16777215
col_vuclip=6053119
col_seltrack=15724527
col_seltrack2=-2131759121
col_mixerbg=16777215
col_tcp_text=11250603
col_tcp_textsel=11250603
lb_font=0000000000000000000000000000000000000000000000000000000048656c766574696361204e65756500
]=],
[=[
mcp_fx_normal=14474460
mcp_fx_bypassed=4295379
mcp_fx_offlined=4013528
mcp_sends_normal=12566463
mcp_sends_muted=4013528
mcp_send_midihw=11590912
mcp_list_scrollbar=9211020
col_vubot=12566272
col_vumid=11393536
col_vutop=9829888
col_vuclip=9659
col_seltrack=6579300
col_seltrack2=-2140904348
col_mixerbg=2631720
col_tcp_text=1907218
col_tcp_textsel=1907218
lb_font=0000000000000000000000000000000000000000000000000000000056657264616e6100
]=],
[=[
mcp_fx_normal=0
mcp_fx_bypassed=10533237
mcp_fx_offlined=8487297
mcp_sends_normal=1513239
mcp_sends_muted=10279405
mcp_send_midihw=0
mcp_list_scrollbar=16777215
col_vubot=8765771
col_vumid=8765771
col_vutop=8765771
col_vuclip=3289718
col_seltrack=2368548
col_seltrack2=-2145115100
col_mixerbg=2368548
col_tcp_text=15263976
col_tcp_textsel=15263976
lb_font=000000000000000000000000000000000000000000000000000000005461686f6d6100
]=],
[=[
mcp_fx_normal=0
mcp_fx_bypassed=12176026
mcp_fx_offlined=9868950
mcp_sends_normal=0
mcp_sends_muted=11853557
mcp_send_midihw=0
mcp_list_scrollbar=16777215
col_vubot=9882980
col_vumid=9882980
col_vutop=9882980
col_vuclip=4474017
col_seltrack=5066061
col_seltrack2=-2142417587
col_mixerbg=5066061
col_tcp_text=16777215
col_tcp_textsel=16777215
lb_font=000000000000000000000000000000000000000000000000000000005461686f6d6100
]=],
[=[
mcp_fx_normal=0
mcp_fx_bypassed=13229734
mcp_fx_offlined=11908533
mcp_sends_normal=0
mcp_sends_muted=10410227
mcp_send_midihw=0
mcp_list_scrollbar=16777215
col_vubot=11919757
col_vumid=11919757
col_vutop=11919757
col_vuclip=5855674
col_seltrack=14079702
col_seltrack2=-2133403946
col_mixerbg=14079702
col_tcp_text=0
col_tcp_textsel=0
lb_font=000000000000000000000000000000000000000000000000000000005461686f6d6100
]=],
[=[
mcp_fx_normal=12566463
mcp_fx_bypassed=7171437
mcp_fx_offlined=4013528
mcp_sends_normal=12566463
mcp_sends_muted=4013528
mcp_send_midihw=11590912
mcp_list_scrollbar=16777215
col_vubot=9869595
col_vumid=10597428
col_vutop=6333391
col_vuclip=5852892
col_seltrack=4341565
col_seltrack2=-2142352567
col_mixerbg=2499361
col_tcp_text=13814982
col_tcp_textsel=13810552
lb_font=000000000000000000000000000000000000000000000000000000005562756e747500
]=],
[=[
mcp_fx_normal=12566463
mcp_fx_bypassed=7171437
mcp_fx_offlined=4013528
mcp_sends_normal=12566463
mcp_sends_muted=4013528
mcp_send_midihw=11590912
mcp_list_scrollbar=16777215
col_vubot=12566272
col_vumid=11393536
col_vutop=15263976
col_vuclip=9659
col_seltrack=5723991
col_seltrack2=-2144325584
col_mixerbg=2500134
col_tcp_text=13216614
col_tcp_textsel=10783828
lb_font=000000000000000000000000000000000000000000000000000000005562756e747500
]=],
[=[
mcp_fx_normal=10476602
mcp_fx_bypassed=4276704
mcp_fx_offlined=15962947
mcp_sends_normal=4702178
mcp_sends_muted=4276704
mcp_send_midihw=16756806
mcp_list_scrollbar=10394010
col_vubot=7176734
col_vumid=9480487
col_vutop=8173095
col_vuclip=4333540
col_seltrack=13158600
col_seltrack2=-2134325048
col_mixerbg=2631720
col_tcp_text=1513239
col_tcp_textsel=1907218
lb_font=0000000000000000000000000000000000000000000000000000000040417269616c20556e69636f6465204d5300
]=],
[=[
mcp_fx_normal=9211020
mcp_fx_bypassed=6645093
mcp_fx_offlined=2894892
mcp_sends_normal=10526880
mcp_sends_muted=986895
mcp_send_midihw=3618615
mcp_list_scrollbar=16777215
col_vubot=11184640
col_vumid=10405376
col_vutop=8907264
col_vuclip=2704561
col_seltrack=3289650
col_seltrack2=-2144851928
col_mixerbg=0
col_tcp_text=16777215
col_tcp_textsel=0
lb_font=0000000000000000000000000000000000000000000000000000000056657264616e6100
]=],
}
local images = {
{
  ["mcp_custom_meter_bg.png"]="5x5",
  ["mcp_diagram_bg.png"]="1x1",
  ["mcp_diagram_dot.png"]="5x5",
  ["mcp_extmixbg.png"]="7x4",
  ["mcp_fxlist_empty.png"]="12x35",
  ["mcp_fxlist_norm.png"]="12x35",
  ["mcp_io_s.png"]="267x20",
  ["mcp_pan_knob_stack.png"]="17x3417",
  ["mcp_panbg.png"]="18x16",
  ["mcp_panthumb.png"]="23x26",
  ["mcp_send_knob_stack.png"]="18x3600",
  ["mcp_sendlist_empty.png"]="21x56",
  ["mcp_sendlist_norm.png"]="21x56",
  ["mcp_stereo.png"]="54x18",
  ["mcp_volbg.png"]="18x31",
  ["mcp_volthumb.png"]="16x40",
  ["mixer_menu.png"]="465x16",
  ["track_divider_b_out.png"]="5x5",
  ["track_divider_b_out_sel.png"]="5x5",
  ["track_divider_r.png"]="5x5",
  ["track_divider_r_sel.png"]="5x5",
  ["track_divider_t.png"]="5x5",
  ["track_divider_t_out.png"]="5x5",
  ["track_divider_t_out_sel.png"]="5x5",
  ["track_divider_t_sel.png"]="5x5",
  ["track_env.png"]="66x18",
  ["track_fx_in_empty.png"]="42x14",
  ["track_fx_norm.png"]="66x18",
  ["track_fxon_v.png"]="39x18",
  ["track_monitor_off.png"]="42x14",
  ["track_mute_off.png"]="54x18",
  ["track_mute_on.png"]="54x18",
  ["track_phase_norm.png"]="39x18",
  ["track_recarm_off.png"]="42x14",
  ["track_solo_off.png"]="54x18",
},
{
},
{
  ["200/mcp_bg.png"]="52x273",
  ["200/mcp_bgsel.png"]="12x274",
  ["200/mcp_env.png"]="128x50",
  ["200/mcp_extmixbg.png"]="85x7",
  ["200/mcp_extmixbgsel.png"]="85x7",
  ["200/mcp_fx_in_empty.png"]="3x3",
  ["200/mcp_fx_in_empty_ol.png"]="180x24",
  ["200/mcp_fx_norm.png"]="170x41",
  ["200/mcp_fxlist_bg.png"]="85x4",
  ["200/mcp_fxlist_empty.png"]="74x104",
  ["200/mcp_fxlist_norm.png"]="74x104",
  ["200/mcp_idxbg.png"]="22x56",
  ["200/mcp_idxbg_sel.png"]="22x61",
  ["200/mcp_io_s.png"]="140x62",
  ["200/mcp_monitor_off.png"]="126x40",
  ["200/mcp_mute_off.png"]="126x40",
  ["200/mcp_namebg.png"]="11x88",
  ["200/mcp_pan_knob_large.png"]="50x50",
  ["200/mcp_pan_knob_stack.png"]="60x3660",
  ["200/mcp_panbg.png"]="136x20",
  ["200/mcp_panthumb.png"]="24x45",
  ["200/mcp_phase_norm.png"]="96x34",
  ["200/mcp_recarm_off.png"]="216x48",
  ["200/mcp_recinput.png"]="48x34",
  ["200/mcp_recmode_in.png"]="248x34",
  ["200/mcp_send_knob_stack.png"]="46x4646",
  ["200/mcp_sendlist_bg.png"]="85x4",
  ["200/mcp_sendlist_empty.png"]="74x98",
  ["200/mcp_sendlist_norm.png"]="74x98",
  ["200/mcp_solo_off.png"]="126x40",
  ["200/mcp_solo_on.png"]="126x40",
  ["200/mcp_stereo.png"]="152x68",
  ["200/mcp_vol_label.png"]="65x49",
  ["200/mcp_volbg.png"]="51x61",
  ["200/mcp_volthumb.png"]="47x104",
  ["200/mcp_wid_knob_stack.png"]="60x1860",
  ["200/mcp_width_knob_large.png"]="50x50",
  ["200/mcp_widthbg.png"]="136x20",
  ["200/mcp_widththumb.png"]="24x45",
  ["200/track_fxon_v.png"]="116x42",
},
{
  ["200/mcp_pan_knob_large.png"]="50x50",
  ["mcp_env.png"]="66x32",
  ["mcp_extmixbg.png"]="43x4",
  ["mcp_extmixbgsel.png"]="43x4",
  ["mcp_fx_norm.png"]="86x22",
  ["mcp_fxlist_bg.png"]="43x4",
  ["mcp_fxlist_empty.png"]="38x53",
  ["mcp_fxlist_norm.png"]="38x53",
  ["mcp_idxbg_sel.png"]="12x31",
  ["mcp_io_s.png"]="71x32",
  ["mcp_monitor_off.png"]="63x20",
  ["mcp_mute_off.png"]="63x20",
  ["mcp_namebg.png"]="8x39",
  ["mcp_pan_knob_stack.png"]="30x1830",
  ["mcp_phase_norm.png"]="48x18",
  ["mcp_recarm_off.png"]="108x24",
  ["mcp_recinput.png"]="25x18",
  ["mcp_recmode_in.png"]="125x18",
  ["mcp_send_knob_stack.png"]="46x4646",
  ["mcp_sendlist_bg.png"]="43x4",
  ["mcp_sendlist_empty.png"]="38x50",
  ["mcp_sendlist_norm.png"]="38x50",
  ["mcp_solo_off.png"]="63x20",
  ["mcp_vol_label.png"]="36x56",
  ["mcp_volbg.png"]="89x28",
  ["mcp_volthumb.png"]="24x53",
  ["track_fxon_v.png"]="59x22",
},
{
  ["200/mcp_env.png"]="128x62",
  ["200/mcp_extmixbgsel.png"]="85x7",
  ["200/mcp_fx_norm.png"]="170x41",
  ["200/mcp_fxlist_bg.png"]="85x4",
  ["200/mcp_fxlist_empty.png"]="74x104",
  ["200/mcp_fxlist_norm.png"]="74x104",
  ["200/mcp_idxbg_sel.png"]="22x57",
  ["200/mcp_io_s.png"]="140x62",
  ["200/mcp_monitor_off.png"]="126x40",
  ["200/mcp_mute_off.png"]="126x40",
  ["200/mcp_namebg.png"]="11x61",
  ["200/mcp_pan_knob_large.png"]="50x50",
  ["200/mcp_pan_knob_stack.png"]="60x3660",
  ["200/mcp_phase_norm.png"]="96x36",
  ["200/mcp_recarm_off.png"]="216x48",
  ["200/mcp_recinput.png"]="48x34",
  ["200/mcp_recmode_in.png"]="248x34",
  ["200/mcp_send_knob_stack.png"]="46x4646",
  ["200/mcp_sendlist_bg.png"]="85x4",
  ["200/mcp_sendlist_norm.png"]="74x98",
  ["200/mcp_solo_off.png"]="126x40",
  ["200/mcp_vol_label.png"]="71x88",
  ["200/mcp_volbg.png"]="180x53",
  ["200/mcp_volthumb.png"]="47x104",
  ["200/track_fxon_v.png"]="116x42",
},
{
  ["200/mcp_bgsel.png"]="12x274",
  ["200/mcp_extmixbgsel.png"]="85x7",
  ["200/mcp_fx_in_empty.png"]="3x3",
  ["200/mcp_fx_in_empty_ol.png"]="180x24",
  ["200/mcp_fx_norm.png"]="170x41",
  ["200/mcp_fxlist_bg.png"]="85x4",
  ["200/mcp_fxlist_empty.png"]="74x104",
  ["200/mcp_fxlist_norm.png"]="74x104",
  ["200/mcp_idxbg_sel.png"]="22x61",
  ["200/mcp_io_s.png"]="140x62",
  ["200/mcp_monitor_off.png"]="126x40",
  ["200/mcp_mute_off.png"]="126x40",
  ["200/mcp_namebg.png"]="11x88",
  ["200/mcp_pan_knob_large.png"]="50x50",
  ["200/mcp_pan_knob_stack.png"]="60x3660",
  ["200/mcp_phase_norm.png"]="96x34",
  ["200/mcp_recarm_off.png"]="216x48",
  ["200/mcp_recinput.png"]="48x34",
  ["200/mcp_recmode_in.png"]="248x34",
  ["200/mcp_send_knob_stack.png"]="46x4646",
  ["200/mcp_sendlist_bg.png"]="85x4",
  ["200/mcp_sendlist_empty.png"]="74x98",
  ["200/mcp_sendlist_norm.png"]="74x98",
  ["200/mcp_solo_off.png"]="126x40",
  ["200/mcp_vol_label.png"]="65x49",
  ["200/mcp_volbg.png"]="51x61",
  ["200/mcp_volthumb.png"]="47x104",
  ["200/track_fxon_v.png"]="116x42",
},
{
  ["mcp_bg.png"]="73x303",
  ["mcp_bgsel.png"]="73x303",
  ["mcp_env.png"]="60x20",
  ["mcp_fx_norm.png"]="60x20",
  ["mcp_fxlist_bg.png"]="73x10",
  ["mcp_fxlist_byp.png"]="69x42",
  ["mcp_fxlist_empty.png"]="65x42",
  ["mcp_fxlist_norm.png"]="69x42",
  ["mcp_io_s.png"]="60x20",
  ["mcp_monitor_off.png"]="60x20",
  ["mcp_mute_off.png"]="60x20",
  ["mcp_panbg.png"]="35x22",
  ["mcp_panthumb.png"]="23x26",
  ["mcp_phase_norm.png"]="60x20",
  ["mcp_recarm_off.png"]="60x20",
  ["mcp_recmode_in.png"]="60x20",
  ["mcp_sendlist_bg.png"]="70x42",
  ["mcp_sendlist_empty.png"]="65x42",
  ["mcp_sendlist_norm.png"]="69x42",
  ["mcp_solo_off.png"]="60x20",
  ["mcp_solo_on.png"]="60x20",
  ["mcp_stereo.png"]="60x20",
  ["mcp_volbg.png"]="22x224",
  ["mcp_volthumb.png"]="23x56",
  ["track_fxon_v.png"]="60x12",
},
{
  ["mcp_bg.png"]="30x323",
  ["mcp_bgsel.png"]="30x323",
  ["mcp_env.png"]="53x28",
  ["mcp_fx_norm.png"]="69x17",
  ["mcp_fxlist_bg.png"]="72x8",
  ["mcp_fxlist_byp.png"]="9x44",
  ["mcp_fxlist_empty.png"]="9x44",
  ["mcp_fxlist_norm.png"]="9x44",
  ["mcp_io_s.png"]="119x33",
  ["mcp_monitor_off.png"]="51x14",
  ["mcp_pan_knob_large.png"]="32x32",
  ["mcp_pan_knob_small.png"]="20x22",
  ["mcp_recarm_off.png"]="60x33",
  ["mcp_recmode_in.png"]="51x22",
  ["mcp_sendlist_bg.png"]="72x4",
  ["mcp_sendlist_empty.png"]="34x44",
  ["mcp_sendlist_knob.png"]="22x22",
  ["mcp_sendlist_knob_bg.png"]="13x15",
  ["mcp_sendlist_norm.png"]="34x44",
  ["mcp_stereo.png"]="123x16",
  ["mcp_vol_label.png"]="37x16",
  ["mcp_volbg.png"]="19x161",
  ["mcp_volthumb.png"]="21x46",
  ["track_fxon_v.png"]="69x14",
  ["track_mute_off.png"]="51x18",
  ["track_phase_norm.png"]="45x16",
  ["track_solo_off.png"]="51x18",
  ["track_solo_on.png"]="51x18",
},
{
  ["150/mcp_bgsel.png"]="6x54",
  ["150/mcp_env.png"]="98x47",
  ["150/mcp_fx_in_empty.png"]="3x3",
  ["150/mcp_fx_in_empty_ol.png"]="341x32",
  ["150/mcp_fx_norm.png"]="128x32",
  ["150/mcp_idxbg_sel.png"]="8x67",
  ["150/mcp_io_s.png"]="107x47",
  ["150/mcp_monitor_off.png"]="96x30",
  ["150/mcp_mute_off.png"]="96x30",
  ["150/mcp_mute_off_ol.png"]="98x35",
  ["150/mcp_pan_knob_small.png"]="32x35",
  ["150/mcp_phase_norm.png"]="72x27",
  ["150/mcp_recarm_off.png"]="162x36",
  ["150/mcp_recinput.png"]="37x26",
  ["150/mcp_recmode_in.png"]="188x26",
  ["150/mcp_send_knob_stack.png"]="21x525",
  ["150/mcp_sendlist_empty.png"]="57x74",
  ["150/mcp_sendlist_norm.png"]="57x74",
  ["150/mcp_solo_off.png"]="96x30",
  ["150/mcp_solo_off_ol.png"]="98x35",
  ["150/mcp_volbg.png"]="131x56",
  ["150/mcp_volthumb.png"]="36x80",
  ["150/track_fxon_v.png"]="86x32",
  ["200/mcp_bg.png"]="6x70",
  ["200/mcp_bgsel.png"]="6x70",
  ["200/mcp_env.png"]="128x62",
  ["200/mcp_fx_in_empty.png"]="3x3",
  ["200/mcp_fx_in_empty_ol.png"]="452x41",
  ["200/mcp_fx_norm.png"]="170x41",
  ["200/mcp_fxlist_empty.png"]="74x104",
  ["200/mcp_fxlist_norm.png"]="74x104",
  ["200/mcp_idxbg.png"]="10x90",
  ["200/mcp_idxbg_sel.png"]="10x90",
  ["200/mcp_io_s.png"]="140x62",
  ["200/mcp_monitor_off.png"]="126x40",
  ["200/mcp_mute_off.png"]="126x40",
  ["200/mcp_mute_off_ol.png"]="128x46",
  ["200/mcp_pan_knob_small.png"]="42x46",
  ["200/mcp_panbg.png"]="136x20",
  ["200/mcp_panthumb.png"]="24x45",
  ["200/mcp_phase_norm.png"]="97x36",
  ["200/mcp_recarm_off.png"]="216x48",
  ["200/mcp_recinput.png"]="48x34",
  ["200/mcp_recmode_in.png"]="248x34",
  ["200/mcp_send_knob_stack.png"]="56x2800",
  ["200/mcp_sendlist_empty.png"]="74x98",
  ["200/mcp_sendlist_norm.png"]="74x98",
  ["200/mcp_solo_off.png"]="126x40",
  ["200/mcp_solo_off_ol.png"]="128x46",
  ["200/mcp_volbg.png"]="174x53",
  ["200/mcp_volthumb.png"]="47x104",
  ["200/mcp_width_knob_small.png"]="42x46",
  ["200/mcp_widthbg.png"]="136x20",
  ["200/mcp_widththumb.png"]="24x45",
  ["200/track_fxon_v.png"]="116x42",
  ["mcp_bgsel.png"]="6x38",
  ["mcp_env.png"]="65x32",
  ["mcp_extmixbg.png"]="85x4",
  ["mcp_extmixbgsel.png"]="85x4",
  ["mcp_fx_in_empty.png"]="3x3",
  ["mcp_fx_in_empty_ol.png"]="227x21",
  ["mcp_fx_norm.png"]="86x22",
  ["mcp_fxlist_empty.png"]="38x53",
  ["mcp_fxlist_norm.png"]="38x53",
  ["mcp_idxbg_sel.png"]="6x46",
  ["mcp_io_s.png"]="71x32",
  ["mcp_monitor_off.png"]="63x20",
  ["mcp_mute_off.png"]="63x20",
  ["mcp_mute_off_ol.png"]="65x24",
  ["mcp_pan_knob_small.png"]="22x24",
  ["mcp_phase_norm.png"]="48x18",
  ["mcp_recarm_off.png"]="108x24",
  ["mcp_recinput.png"]="25x18",
  ["mcp_recmode_in.png"]="125x18",
  ["mcp_send_knob_stack.png"]="28x700",
  ["mcp_sendlist_empty.png"]="38x50",
  ["mcp_sendlist_norm.png"]="38x50",
  ["mcp_solo_off.png"]="63x20",
  ["mcp_solo_off_ol.png"]="65x24",
  ["mcp_volbg.png"]="88x55",
  ["mcp_volthumb.png"]="24x53",
  ["track_fxon_v.png"]="59x22",
},
{
  ["200/dropdownBg_h.png"]="58x42",
  ["200/mcp_env.png"]="122x66",
  ["200/mcp_env_ol.png"]="134x66",
  ["200/mcp_fx_norm.png"]="120x40",
  ["200/mcp_fxlist_empty.png"]="42x122",
  ["200/mcp_fxlist_norm.png"]="42x122",
  ["200/mcp_io_s.png"]="122x66",
  ["200/mcp_io_s_ol.png"]="134x66",
  ["200/mcp_monitor_off.png"]="120x40",
  ["200/mcp_panbg.png"]="114x22",
  ["200/mcp_panthumb.png"]="28x37",
  ["200/mcp_phase_norm.png"]="10x10",
  ["200/mcp_phase_norm_ol.png"]="122x38",
  ["200/mcp_recinput.png"]="54x58",
  ["200/mcp_recmode_in.png"]="242x82",
  ["200/mcp_send_knob_stack.png"]="34x850",
  ["200/mcp_sendlist_empty.png"]="82x110",
  ["200/mcp_sendlist_norm.png"]="82x110",
  ["200/mcp_volbg.png"]="50x42",
  ["200/mcp_volthumb.png"]="47x104",
  ["200/mcp_width_knob_small.png"]="86x42",
  ["200/mcp_widthbg.png"]="114x22",
  ["200/mcp_widththumb.png"]="28x37",
  ["200/tcp_pan_knob_small.png"]="42x46",
  ["200/tcp_pan_knob_stack.png"]="40x1000",
  ["200/tcp_selectionDot_sel.png"]="16x16",
  ["200/tcp_wid_knob_stack.png"]="40x1000",
  ["200/track_fx_in_empty.png"]="120x40",
  ["200/track_fxon_v.png"]="10x10",
  ["200/track_fxon_v_ol.png"]="122x38",
  ["200/track_mute_off.png"]="120x40",
  ["200/track_mute_off_ol.png"]="122x46",
  ["200/track_recarm_off.png"]="10x20",
  ["200/track_recarm_off_ol.png"]="146x50",
  ["200/track_solo_off.png"]="120x40",
  ["200/track_solo_off_ol.png"]="122x46",
  ["mcp_extmixbg.png"]="8x7",
},
{
  ["200/dropdownBg_h.png"]="58x46",
  ["200/mcp_env.png"]="122x66",
  ["200/mcp_env_ol.png"]="134x66",
  ["200/mcp_fx_norm.png"]="120x40",
  ["200/mcp_fxlist_empty.png"]="42x122",
  ["200/mcp_fxlist_norm.png"]="42x122",
  ["200/mcp_io_s.png"]="122x66",
  ["200/mcp_io_s_ol.png"]="134x66",
  ["200/mcp_monitor_off.png"]="120x40",
  ["200/mcp_phase_norm.png"]="10x10",
  ["200/mcp_phase_norm_ol.png"]="122x38",
  ["200/mcp_recinput.png"]="54x58",
  ["200/mcp_recmode_in.png"]="242x82",
  ["200/mcp_send_knob_stack.png"]="34x1360",
  ["200/mcp_sendlist_empty.png"]="82x110",
  ["200/mcp_sendlist_norm.png"]="82x110",
  ["200/mcp_volbg.png"]="50x42",
  ["200/mcp_volthumb.png"]="47x104",
  ["200/mcp_width_knob_small.png"]="86x42",
  ["200/tcp_pan_knob_small.png"]="42x46",
  ["200/tcp_pan_knob_stack.png"]="40x1640",
  ["200/tcp_selectionDot_sel.png"]="16x16",
  ["200/tcp_wid_knob_stack.png"]="40x1640",
  ["200/track_fx_in_empty.png"]="60x20",
  ["200/track_fx_in_empty_ol.png"]="122x46",
  ["200/track_fxon_v.png"]="10x10",
  ["200/track_fxon_v_ol.png"]="122x38",
  ["200/track_mute_off.png"]="120x40",
  ["200/track_mute_off_ol.png"]="122x46",
  ["200/track_recarm_off.png"]="10x20",
  ["200/track_recarm_off_ol.png"]="146x50",
  ["200/track_solo_off.png"]="120x40",
  ["200/track_solo_off_ol.png"]="122x46",
  ["mcp_extmixbg.png"]="8x7",
},
{
  ["200/dropdownBg_h.png"]="58x42",
  ["200/mcp_env.png"]="122x66",
  ["200/mcp_env_ol.png"]="134x66",
  ["200/mcp_fx_norm.png"]="120x40",
  ["200/mcp_fxlist_empty.png"]="42x122",
  ["200/mcp_fxlist_norm.png"]="42x122",
  ["200/mcp_io_s.png"]="122x66",
  ["200/mcp_io_s_ol.png"]="134x66",
  ["200/mcp_monitor_off.png"]="120x40",
  ["200/mcp_phase_norm.png"]="10x10",
  ["200/mcp_phase_norm_ol.png"]="122x38",
  ["200/mcp_recinput.png"]="54x58",
  ["200/mcp_recmode_in.png"]="242x82",
  ["200/mcp_send_knob_stack.png"]="34x850",
  ["200/mcp_sendlist_empty.png"]="82x110",
  ["200/mcp_sendlist_norm.png"]="82x110",
  ["200/mcp_volbg.png"]="50x42",
  ["200/mcp_volthumb.png"]="47x104",
  ["200/mcp_width_knob_small.png"]="86x42",
  ["200/tcp_pan_knob_small.png"]="42x46",
  ["200/tcp_pan_knob_stack.png"]="40x1000",
  ["200/tcp_selectionDot_sel.png"]="16x16",
  ["200/tcp_wid_knob_stack.png"]="40x1000",
  ["200/track_fx_in_empty.png"]="120x40",
  ["200/track_fxon_v.png"]="10x10",
  ["200/track_fxon_v_ol.png"]="122x38",
  ["200/track_mute_off.png"]="120x40",
  ["200/track_mute_off_ol.png"]="122x46",
  ["200/track_recarm_off.png"]="10x20",
  ["200/track_recarm_off_ol.png"]="146x50",
  ["200/track_solo_off.png"]="120x40",
  ["200/track_solo_off_ol.png"]="122x46",
  ["mcp_extmixbg.png"]="8x7",
},
{
  ["mcp_bg.png"]="25x65",
  ["mcp_bgsel.png"]="25x65",
  ["mcp_fx_norm.png"]="30x10",
  ["mcp_fx_norm_ol.png"]="308x18",
  ["mcp_fxlist_bg.png"]="25x25",
  ["mcp_fxlist_byp.png"]="96x65",
  ["mcp_fxlist_empty.png"]="96x65",
  ["mcp_fxlist_norm.png"]="96x65",
  ["mcp_idxbg_sel.png"]="20x22",
  ["mcp_io_s.png"]="30x10",
  ["mcp_io_s_ol.png"]="308x21",
  ["mcp_master_volthumb.png"]="23x39",
  ["mcp_pan_knob_stack_1.png"]="4386x34",
  ["mcp_send_knob_stack.png"]="28x3612",
  ["mcp_sendlist_bg.png"]="25x25",
  ["mcp_sendlist_empty.png"]="96x65",
  ["mcp_sendlist_norm.png"]="96x65",
  ["mcp_volbg.png"]="62x159",
  ["mcp_volthumb.png"]="23x39",
  ["mcp_wid_knob_stack_1.png"]="3098x29",
  ["mcp_wid_knob_stack_2.png"]="4386x34",
  ["meter_bg_mcp.png"]="33x136",
  ["mixer_menu.png"]="60x20",
  ["track_env.png"]="60x20",
  ["track_fxon_v.png"]="30x10",
  ["track_monitor_off.png"]="60x20",
  ["track_mute_off.png"]="60x20",
  ["track_phase_norm.png"]="60x20",
  ["track_recarm_off.png"]="60x20",
  ["track_solo_off.png"]="60x20",
  ["track_solo_on.png"]="60x20",
  ["track_stereo.png"]="60x20",
},
{
  ["200/gloss.png"]="36x40",
  ["200/mcp_adjust_bg.png"]="172x378",
  ["200/mcp_adjust_bgsel.png"]="172x378",
  ["200/mcp_fx_in_empty.png"]="170x42",
  ["200/mcp_fxlist_bg.png"]="98x38",
  ["200/mcp_fxlist_empty.png"]="54x110",
  ["200/mcp_fxlist_norm.png"]="46x74",
  ["200/mcp_idxbg.png"]="126x446",
  ["200/mcp_idxbg_sel.png"]="126x446",
  ["200/mcp_io_s.png"]="120x44",
  ["200/mcp_main_fadercover.png"]="30x9",
  ["200/mcp_phase_norm.png"]="102x34",
  ["200/mcp_send_knob_stack.png"]="36x2340",
  ["200/mcp_sendlist_bg.png"]="98x38",
  ["200/mcp_sendlist_empty.png"]="41x107",
  ["200/mcp_sendlist_norm.png"]="80x98",
  ["200/mcp_stereo.png"]="120x100",
  ["200/mcp_volbg.png"]="48x224",
  ["200/mcp_volthumb.png"]="39x4416",
  ["200/tcp_pan_knob_stack.png"]="40x1400",
  ["200/tcp_pan_knob_stack_2.png"]="138x1182",
  ["200/tcp_pan_labelbg.png"]="46x28",
  ["200/tcp_recinput.png"]="44x32",
  ["200/tcp_wid_knob_stack_2.png"]="138x1182",
  ["200/track_env.png"]="386x42",
  ["200/track_fx_norm.png"]="134x42",
  ["200/track_fxon_v.png"]="110x42",
  ["200/track_monitor_off.png"]="132x40",
  ["200/track_mute_off.png"]="122x42",
  ["200/track_mute_on.png"]="122x42",
  ["200/track_recarm_off.png"]="120x40",
  ["200/track_recmode_in.png"]="120x40",
  ["200/track_solo_off.png"]="122x42",
  ["200/track_solo_on.png"]="122x42",
  ["mcp_extmixbg.png"]="72x6",
  ["mcp_fxlist_bg.png"]="50x20",
  ["mcp_fxlist_empty.png"]="28x56",
  ["mcp_fxlist_norm.png"]="24x38",
  ["mcp_idxbg_sel.png"]="64x224",
  ["mcp_io_s.png"]="60x22",
  ["mcp_phase_norm.png"]="51x17",
  ["mcp_send_knob_stack.png"]="17x850",
  ["mcp_sendlist_bg.png"]="50x20",
  ["mcp_sendlist_empty.png"]="86x56",
  ["mcp_sendlist_norm.png"]="41x50",
  ["mcp_volbg.png"]="25x113",
  ["mcp_volthumb.png"]="20x2208",
  ["tcp_pan_knob_stack.png"]="20x700",
  ["track_fxon_v.png"]="56x22",
  ["track_mute_off.png"]="62x22",
  ["track_solo_off.png"]="62x22",
},
{
  ["200/mcp_fxlist_byp.png"]="24x68",
  ["200/mcp_fxlist_empty.png"]="24x68",
  ["200/mcp_fxlist_norm.png"]="24x68",
  ["200/mcp_master_volthumb.png"]="126x211",
  ["200/mcp_sendlist_empty.png"]="24x68",
  ["200/mcp_sendlist_norm.png"]="24x68",
  ["200/mcp_top3_bg.png"]="23x23",
  ["200/mcp_top3_bgsel.png"]="23x23",
  ["200/mcp_volthumb.png"]="126x211",
  ["200/meter_bg_mcp.png"]="21x21",
  ["200/tcp_knob_bg.png"]="40x40",
  ["200/tcp_namebg_custom.png"]="42x42",
  ["200/tcp_pan_knob_stack.png"]="40x2920",
  ["200/tcp_recinput.png"]="66x34",
  ["200/tcp_value_bg.png"]="22x22",
  ["200/tcp_wid_knob_stack.png"]="40x2920",
  ["200/track_button3_bg.png"]="40x40",
  ["200/track_button3_bgsel.png"]="40x40",
  ["200/track_button3_left_bg.png"]="42x40",
  ["200/track_button3_left_bgsel.png"]="42x40",
  ["200/track_button3_right_bg.png"]="42x40",
  ["200/track_button3_right_bgsel.png"]="42x40",
  ["200/track_env.png"]="120x40",
  ["200/track_fx_in_empty.png"]="72x32",
  ["200/track_fx_norm.png"]="62x22",
  ["200/track_fxon_v.png"]="50x22",
  ["200/track_io_s.png"]="158x22",
  ["200/track_layout_type_ad_audio.png"]="40x40",
  ["200/track_layout_type_audio.png"]="40x40",
  ["200/track_layout_type_master.png"]="40x40",
  ["200/track_monitor_off.png"]="126x40",
  ["200/track_mute_off.png"]="126x40",
  ["200/track_phase_norm.png"]="120x40",
  ["200/track_recarm_off.png"]="126x40",
  ["200/track_recmode_in.png"]="230x34",
  ["200/track_solo_off.png"]="126x40",
  ["200/track_solo_on.png"]="126x40",
  ["200/track_stereo.png"]="120x40",
  ["mcp_send_knob_stack.png"]="40x3800",
},
{
  ["200/mcp_fxlist_byp.png"]="24x68",
  ["200/mcp_fxlist_empty.png"]="24x68",
  ["200/mcp_fxlist_norm.png"]="24x68",
  ["200/mcp_master_volthumb.png"]="126x211",
  ["200/mcp_sendlist_empty.png"]="24x68",
  ["200/mcp_sendlist_norm.png"]="24x68",
  ["200/mcp_top3_bg.png"]="23x23",
  ["200/mcp_top3_bgsel.png"]="23x23",
  ["200/mcp_volthumb.png"]="126x211",
  ["200/meter_bg_mcp.png"]="21x21",
  ["200/meter_mute.png"]="20x20",
  ["200/meter_unsolo.png"]="20x20",
  ["200/tcp_knob_bg.png"]="40x40",
  ["200/tcp_namebg_custom.png"]="42x42",
  ["200/tcp_pan_knob_stack.png"]="40x2920",
  ["200/tcp_recinput.png"]="66x34",
  ["200/tcp_value_bg.png"]="22x22",
  ["200/tcp_wid_knob_stack.png"]="40x2920",
  ["200/track_button3_bg.png"]="40x40",
  ["200/track_button3_bgsel.png"]="40x40",
  ["200/track_button3_left_bg.png"]="42x40",
  ["200/track_button3_left_bgsel.png"]="42x40",
  ["200/track_button3_right_bg.png"]="42x40",
  ["200/track_button3_right_bgsel.png"]="42x40",
  ["200/track_env.png"]="120x40",
  ["200/track_fx_in_empty.png"]="72x32",
  ["200/track_fx_norm.png"]="62x22",
  ["200/track_fxon_v.png"]="50x22",
  ["200/track_io_s.png"]="158x22",
  ["200/track_layout_type_ad_audio.png"]="40x40",
  ["200/track_layout_type_audio.png"]="40x40",
  ["200/track_layout_type_master.png"]="40x40",
  ["200/track_monitor_off.png"]="126x40",
  ["200/track_mute_off.png"]="126x40",
  ["200/track_mute_on.png"]="126x40",
  ["200/track_phase_norm.png"]="120x40",
  ["200/track_recarm_off.png"]="126x40",
  ["200/track_recmode_in.png"]="230x34",
  ["200/track_solo_off.png"]="126x40",
  ["200/track_solo_on.png"]="126x40",
  ["200/track_stereo.png"]="120x40",
  ["mcp_send_knob_stack.png"]="40x3800",
},
{
  ["mcp_bg.png"]="72x1050",
  ["mcp_bgsel.png"]="72x1050",
  ["mcp_env.png"]="120x12",
  ["mcp_extmixbg.png"]="99x38",
  ["mcp_extmixbgsel.png"]="99x38",
  ["mcp_fx_in_empty.png"]="45x15",
  ["mcp_fx_norm.png"]="63x24",
  ["mcp_fx_norm_ol.png"]="116x28",
  ["mcp_fxlist_bg.png"]="27x9",
  ["mcp_fxlist_byp.png"]="9x44",
  ["mcp_fxlist_empty.png"]="9x44",
  ["mcp_fxlist_norm.png"]="9x44",
  ["mcp_io_s.png"]="54x23",
  ["mcp_io_s_ol.png"]="197x56",
  ["mcp_main_namebg.png"]="91x20",
  ["mcp_mainbg.png"]="120x876",
  ["mcp_monitor_off.png"]="42x14",
  ["mcp_monitor_off_ol.png"]="80x76",
  ["mcp_mute_off.png"]="105x35",
  ["mcp_mute_off_ol.png"]="128x60",
  ["mcp_namebg.png"]="91x20",
  ["mcp_pan_knob_large.png"]="58x60",
  ["mcp_pan_knob_small.png"]="33x54",
  ["mcp_pan_label.png"]="40x18",
  ["mcp_panbg.png"]="64x24",
  ["mcp_panthumb.png"]="19x28",
  ["mcp_phase_norm.png"]="42x14",
  ["mcp_phase_norm_ol.png"]="50x28",
  ["mcp_recarm_off.png"]="102x22",
  ["mcp_recarm_off_ol.png"]="146x63",
  ["mcp_recmode_in.png"]="66x21",
  ["mcp_recmode_in_ol.png"]="170x25",
  ["mcp_sendlist_bg.png"]="27x9",
  ["mcp_sendlist_empty.png"]="9x44",
  ["mcp_sendlist_knob_bg.png"]="13x16",
  ["mcp_sendlist_norm.png"]="9x44",
  ["mcp_solo_off.png"]="105x35",
  ["mcp_solo_off_ol.png"]="128x60",
  ["mcp_solo_on.png"]="105x35",
  ["mcp_solo_on_ol.png"]="152x64",
  ["mcp_stereo.png"]="126x58",
  ["mcp_volbg.png"]="61x308",
  ["mcp_volthumb.png"]="47x71",
  ["mcp_width_knob_small.png"]="33x56",
  ["mcp_widthbg.png"]="70x51",
  ["mcp_widththumb.png"]="19x26",
  ["meter_ol_mcp.png"]="96x116",
  ["meter_ol_mcp_master.png"]="90x156",
  ["mixer_menu.png"]="78x32",
  ["track_fxon_v.png"]="54x23",
},
{
  ["200/dropdownBg_h.png"]="58x42",
  ["200/mcp_env.png"]="122x66",
  ["200/mcp_env_ol.png"]="134x66",
  ["200/mcp_fx_norm.png"]="120x40",
  ["200/mcp_fxlist_empty.png"]="42x122",
  ["200/mcp_fxlist_norm.png"]="42x122",
  ["200/mcp_io_s.png"]="122x66",
  ["200/mcp_io_s_ol.png"]="134x66",
  ["200/mcp_monitor_off.png"]="120x40",
  ["200/mcp_pan_knob_small.png"]="46x48",
  ["200/mcp_pan_knob_stack.png"]="40x1400",
  ["200/mcp_phase_norm.png"]="10x10",
  ["200/mcp_phase_norm_ol.png"]="122x38",
  ["200/mcp_recinput.png"]="54x58",
  ["200/mcp_recmode_in.png"]="242x82",
  ["200/mcp_send_knob_stack.png"]="40x1880",
  ["200/mcp_sendlist_empty.png"]="82x110",
  ["200/mcp_sendlist_norm.png"]="82x110",
  ["200/mcp_volbg.png"]="50x42",
  ["200/mcp_volthumb.png"]="49x104",
  ["200/mcp_wid_knob_stack.png"]="40x1400",
  ["200/mcp_width_knob_small.png"]="46x48",
  ["200/tcp_selectionDot_sel.png"]="16x16",
  ["200/track_fx_in_empty.png"]="120x40",
  ["200/track_fxon_v.png"]="10x10",
  ["200/track_fxon_v_ol.png"]="122x38",
  ["200/track_mute_off.png"]="120x40",
  ["200/track_recarm_off.png"]="10x20",
  ["200/track_recarm_off_ol.png"]="146x50",
  ["200/track_solo_off.png"]="120x40",
  ["mcp_extmixbg.png"]="8x7",
},
{
  ["dropdownBg_h.png"]="30x22",
  ["mcp_env.png"]="68x32",
  ["mcp_extmixbg.png"]="8x7",
  ["mcp_extmixbgsel.png"]="8x7",
  ["mcp_fx_norm.png"]="60x20",
  ["mcp_fxlist_empty.png"]="22x62",
  ["mcp_fxlist_norm.png"]="22x62",
  ["mcp_io_s.png"]="62x34",
  ["mcp_io_s_ol.png"]="68x34",
  ["mcp_monitor_off.png"]="60x20",
  ["mcp_pan_knob_small.png"]="24x25",
  ["mcp_pan_knob_stack.png"]="20x700",
  ["mcp_recinput.png"]="28x30",
  ["mcp_recmode_in.png"]="122x42",
  ["mcp_send_knob_stack.png"]="28x700",
  ["mcp_sendlist_empty.png"]="42x62",
  ["mcp_sendlist_norm.png"]="50x74",
  ["mcp_volbg.png"]="26x22",
  ["mcp_volthumb.png"]="26x53",
  ["mcp_wid_knob_stack.png"]="20x700",
  ["mcp_width_knob_small.png"]="24x25",
  ["track_fx_in_empty.png"]="60x20",
  ["track_fxon_v.png"]="10x10",
  ["track_fxon_v_ol.png"]="62x20",
  ["track_mute_off.png"]="60x20",
  ["track_mute_off_ol.png"]="62x24",
  ["track_recarm_off.png"]="60x20",
  ["track_solo_off.png"]="60x20",
  ["track_solo_off_ol.png"]="62x24",
},
{
  ["200/mcp_fxlist_bg.png"]="70x62",
  ["200/mcp_io_s.png"]="432x30",
  ["200/mcp_recinput.png"]="144x30",
  ["200/mixer_menu.png"]="96x30",
  ["200/render.png"]="96x30",
  ["200/track_fx_in_empty.png"]="90x30",
  ["200/track_fx_norm.png"]="150x30",
  ["200/track_fxholder.png"]="72x30",
  ["200/track_fxon_v.png"]="150x30",
  ["200/track_monitor_off.png"]="126x30",
  ["200/track_phase_norm.png"]="150x30",
  ["200/track_recarm_off.png"]="150x30",
  ["200/track_recmode_in.png"]="90x30",
  ["200/track_solo_off.png"]="150x30",
  ["200/track_solo_on.png"]="150x30",
  ["200/track_stereo.png"]="150x30",
  ["mcp_bg.png"]="48x80",
  ["mcp_bgsel.png"]="48x80",
  ["mcp_extmixbg.png"]="29x20",
  ["mcp_extmixbgsel.png"]="29x20",
  ["mcp_fxlist_empty.png"]="86x59",
  ["mcp_fxlist_norm.png"]="86x59",
  ["mcp_main_namebg.png"]="5x20",
  ["mcp_pan_knob_stack_1.png"]="114x14706",
  ["mcp_pan_knob_stack_2.png"]="27x1187",
  ["mcp_send_knob_stack.png"]="14x14",
  ["mcp_sendlist_empty.png"]="86x59",
  ["mcp_sendlist_norm.png"]="71x44",
  ["mcp_vol_label.png"]="52x19",
  ["mcp_volthumb.png"]="15x20",
  ["mcp_wid_knob_stack_2.png"]="27x1187",
  ["track_mute_off.png"]="167x17",
},
{
  ["200/mcp_bg.png"]="6x400",
  ["200/mcp_bgsel.png"]="6x400",
  ["200/mcp_env.png"]="128x62",
  ["200/mcp_fx_in_empty.png"]="1x1",
  ["200/mcp_fx_in_empty_ol.png"]="452x41",
  ["200/mcp_fx_norm.png"]="170x41",
  ["200/mcp_fxlist_empty.png"]="74x104",
  ["200/mcp_fxlist_norm.png"]="74x104",
  ["200/mcp_idxbg.png"]="10x90",
  ["200/mcp_idxbg_sel.png"]="10x90",
  ["200/mcp_io_s.png"]="140x62",
  ["200/mcp_monitor_off.png"]="126x40",
  ["200/mcp_mute_off.png"]="126x40",
  ["200/mcp_mute_off_ol.png"]="1x1",
  ["200/mcp_pan_knob_small.png"]="42x46",
  ["200/mcp_panbg.png"]="84x20",
  ["200/mcp_panthumb.png"]="24x45",
  ["200/mcp_phase_norm.png"]="97x36",
  ["200/mcp_recarm_off.png"]="216x48",
  ["200/mcp_recinput.png"]="48x34",
  ["200/mcp_recmode_in.png"]="248x34",
  ["200/mcp_send_knob_stack.png"]="56x2800",
  ["200/mcp_sendlist_empty.png"]="74x98",
  ["200/mcp_sendlist_norm.png"]="74x98",
  ["200/mcp_solo_off.png"]="126x40",
  ["200/mcp_solo_off_ol.png"]="1x1",
  ["200/mcp_volbg.png"]="174x53",
  ["200/mcp_volthumb.png"]="47x104",
  ["200/mcp_width_knob_small.png"]="42x46",
  ["200/mcp_widthbg.png"]="84x20",
  ["200/mcp_widththumb.png"]="24x45",
  ["200/track_fxon_v.png"]="116x42",
  ["mcp_extmixbg.png"]="85x4",
  ["mcp_extmixbgsel.png"]="85x4",
},
{
  ["200/mcp_bgsel.png"]="6x400",
  ["200/mcp_env.png"]="128x62",
  ["200/mcp_fx_in_empty.png"]="1x1",
  ["200/mcp_fx_in_empty_ol.png"]="452x41",
  ["200/mcp_fx_norm.png"]="170x41",
  ["200/mcp_fxlist_empty.png"]="74x104",
  ["200/mcp_fxlist_norm.png"]="74x104",
  ["200/mcp_idxbg_sel.png"]="10x90",
  ["200/mcp_io_s.png"]="140x62",
  ["200/mcp_monitor_off.png"]="126x40",
  ["200/mcp_mute_off.png"]="126x40",
  ["200/mcp_mute_off_ol.png"]="1x1",
  ["200/mcp_pan_knob_small.png"]="42x46",
  ["200/mcp_phase_norm.png"]="97x36",
  ["200/mcp_recarm_off.png"]="216x48",
  ["200/mcp_recinput.png"]="48x34",
  ["200/mcp_recmode_in.png"]="248x34",
  ["200/mcp_send_knob_stack.png"]="56x2800",
  ["200/mcp_sendlist_empty.png"]="74x98",
  ["200/mcp_sendlist_norm.png"]="74x98",
  ["200/mcp_solo_off.png"]="126x40",
  ["200/mcp_solo_off_ol.png"]="1x1",
  ["200/mcp_volbg.png"]="174x53",
  ["200/mcp_volthumb.png"]="47x104",
  ["200/track_fxon_v.png"]="116x42",
  ["mcp_extmixbgsel.png"]="85x4",
},
{
  ["200/ci/mcp_knobmn.png"]="438x68",
  ["200/ci/mcp_knobst.png"]="438x68",
  ["200/ci/mcp_maincustombg.png"]="480x1218",
  ["200/ci/mcp_masterlabelcolor.png"]="78x11",
  ["200/ci/tcp_mnptxt.png"]="108x18",
  ["200/mcp_env.png"]="414x34",
  ["200/mcp_fx_in_empty.png"]="72x34",
  ["200/mcp_fx_norm.png"]="288x38",
  ["200/mcp_fxlist_byp.png"]="172x118",
  ["200/mcp_fxlist_empty.png"]="172x118",
  ["200/mcp_fxlist_norm.png"]="172x118",
  ["200/mcp_idxbg.png"]="164x1218",
  ["200/mcp_idxbg_sel.png"]="164x1218",
  ["200/mcp_io_s.png"]="360x52",
  ["200/mcp_main_namebg.png"]="98x20",
  ["200/mcp_main_namebg_sel.png"]="98x20",
  ["200/mcp_monitor_off.png"]="168x40",
  ["200/mcp_mute_off.png"]="168x40",
  ["200/mcp_pan_knob_stack.png"]="72x3528",
  ["200/mcp_phase_norm.png"]="186x52",
  ["200/mcp_recarm_off.png"]="168x40",
  ["200/mcp_recinput.png"]="142x38",
  ["200/mcp_recmode_in.png"]="342x34",
  ["200/mcp_sendlist_empty.png"]="172x118",
  ["200/mcp_sendlist_norm.png"]="172x118",
  ["200/mcp_solo_off.png"]="168x40",
  ["200/mcp_solo_on.png"]="168x40",
  ["200/mcp_stereo.png"]="408x34",
  ["200/mcp_volthumb.png"]="94x142",
  ["200/mcp_wid_knob_stack.png"]="72x3528",
  ["200/mixer_menu.png"]="414x34",
  ["200/track_fxon_v.png"]="126x56",
},
{
  ["mcp_bg.png"]="74x685",
  ["mcp_bgsel.png"]="74x685",
  ["mcp_env.png"]="219x20",
  ["mcp_fx_in_empty.png"]="50x21",
  ["mcp_fx_norm.png"]="219x20",
  ["mcp_fxlist_bg.png"]="70x42",
  ["mcp_fxlist_byp.png"]="86x59",
  ["mcp_fxlist_empty.png"]="86x59",
  ["mcp_fxlist_norm.png"]="86x59",
  ["mcp_io_s.png"]="219x20",
  ["mcp_monitor_off.png"]="47x20",
  ["mcp_mute_off.png"]="95x22",
  ["mcp_pan_knob_large.png"]="50x50",
  ["mcp_pan_knob_stack_1.png"]="31x3100",
  ["mcp_pan_knob_stack_2.png"]="42x2110",
  ["mcp_pan_label.png"]="74x21",
  ["mcp_phase_norm.png"]="68x22",
  ["mcp_recarm_off.png"]="101x29",
  ["mcp_recinput.png"]="74x21",
  ["mcp_send_knob_stack.png"]="28x700",
  ["mcp_sendlist_bg.png"]="70x42",
  ["mcp_sendlist_empty.png"]="86x59",
  ["mcp_sendlist_norm.png"]="86x65",
  ["mcp_solo_off.png"]="95x22",
  ["mcp_solo_on.png"]="95x22",
  ["mcp_stereo.png"]="119x22",
  ["mcp_volbg.png"]="58x230",
  ["mcp_volthumb.png"]="47x71",
  ["mcp_wid_knob_stack.png"]="31x3100",
  ["mcp_wid_knob_stack_2.png"]="42x2110",
  ["mcp_wid_label.png"]="74x21",
  ["mcp_width_knob_large.png"]="50x50",
  ["meter_bg_mcp.png"]="42x188",
  ["track_fxon_v.png"]="44x18",
},
{
  ["200/custom_mcp_dropdown_arrow.png"]="16x16",
  ["200/custom_mcp_dropdown_bg.png"]="20x20",
  ["200/custom_mcp_recarm_bg.png"]="60x48",
  ["200/custom_mcp_sel_gradient.png"]="3x82",
  ["200/mcp_env.png"]="120x40",
  ["200/mcp_fx_norm.png"]="170x41",
  ["200/mcp_fxlist_empty.png"]="74x92",
  ["200/mcp_fxlist_norm.png"]="74x92",
  ["200/mcp_io_s.png"]="140x62",
  ["200/mcp_monitor_off.png"]="126x40",
  ["200/mcp_mute_off.png"]="126x40",
  ["200/mcp_mute_on.png"]="126x40",
  ["200/mcp_pan_knob_large.png"]="52x55",
  ["200/mcp_pan_knob_small.png"]="44x47",
  ["200/mcp_panbg.png"]="21x18",
  ["200/mcp_panthumb.png"]="24x45",
  ["200/mcp_phase_norm.png"]="96x36",
  ["200/mcp_recarm_off.png"]="126x42",
  ["200/mcp_recmode_in.png"]="153x32",
  ["200/mcp_send_knob_stack.png"]="46x2300",
  ["200/mcp_sendlist_empty.png"]="74x98",
  ["200/mcp_sendlist_norm.png"]="74x98",
  ["200/mcp_solo_off.png"]="126x40",
  ["200/mcp_volbg.png"]="44x26",
  ["200/mcp_volthumb.png"]="50x107",
  ["200/mcp_width_knob_small.png"]="44x47",
  ["200/tcp_wid_knob_stack.png"]="36x2628",
  ["200/track_fxon_v.png"]="110x41",
},
{
  ["150/mcp_env.png"]="98x47",
  ["150/mcp_fx_norm.png"]="128x32",
  ["150/mcp_fxlist_norm.png"]="54x77",
  ["150/mcp_idxbg_sel.png"]="8x67",
  ["150/mcp_io_s.png"]="107x47",
  ["150/mcp_monitor_off.png"]="96x30",
  ["150/mcp_mute_off.png"]="96x30",
  ["150/mcp_pan_knob_large.png"]="40x42",
  ["150/mcp_phase_norm.png"]="72x27",
  ["150/mcp_recarm_off.png"]="162x36",
  ["150/mcp_recinput.png"]="37x26",
  ["150/mcp_recmode_in.png"]="188x26",
  ["150/mcp_send_knob_stack.png"]="23x1150",
  ["150/mcp_sendlist_empty.png"]="54x73",
  ["150/mcp_sendlist_norm.png"]="54x73",
  ["150/mcp_solo_off.png"]="96x30",
  ["150/mcp_volbg.png"]="126x56",
  ["150/mcp_volthumb.png"]="40x82",
  ["150/track_fxon_v.png"]="86x32",
  ["200/mcp_env.png"]="128x62",
  ["200/mcp_fx_dis.png"]="170x41",
  ["200/mcp_fx_empty.png"]="170x41",
  ["200/mcp_fx_norm.png"]="170x41",
  ["200/mcp_fxlist_byp.png"]="74x92",
  ["200/mcp_fxlist_empty.png"]="74x92",
  ["200/mcp_fxlist_norm.png"]="74x92",
  ["200/mcp_fxlist_off.png"]="74x92",
  ["200/mcp_idxbg_sel.png"]="10x90",
  ["200/mcp_io.png"]="140x62",
  ["200/mcp_io_s.png"]="140x62",
  ["200/mcp_io_s_dis.png"]="140x62",
  ["200/mcp_monitor_off.png"]="126x40",
  ["200/mcp_monitor_on.png"]="126x40",
  ["200/mcp_mute_off.png"]="126x40",
  ["200/mcp_mute_on.png"]="126x40",
  ["200/mcp_pan_knob_large.png"]="52x55",
  ["200/mcp_pan_knob_small.png"]="44x47",
  ["200/mcp_panbg.png"]="136x20",
  ["200/mcp_panthumb.png"]="24x45",
  ["200/mcp_phase_inv.png"]="96x36",
  ["200/mcp_phase_norm.png"]="96x36",
  ["200/mcp_recarm_off.png"]="216x48",
  ["200/mcp_recarm_on.png"]="216x48",
  ["200/mcp_recinput.png"]="49x34",
  ["200/mcp_recmode_in.png"]="248x34",
  ["200/mcp_send_knob_stack.png"]="46x2300",
  ["200/mcp_sendlist_empty.png"]="74x96",
  ["200/mcp_sendlist_midihw.png"]="74x96",
  ["200/mcp_sendlist_mute.png"]="74x96",
  ["200/mcp_sendlist_norm.png"]="74x96",
  ["200/mcp_solo_off.png"]="126x40",
  ["200/mcp_solo_on.png"]="126x40",
  ["200/mcp_volbg.png"]="168x53",
  ["200/mcp_volthumb.png"]="50x107",
  ["200/mcp_width_knob_small.png"]="44x47",
  ["200/mcp_widthbg.png"]="136x20",
  ["200/mcp_widththumb.png"]="24x45",
  ["200/tcp_wid_knob_stack.png"]="36x2628",
  ["200/track_fxempty_v.png"]="110x41",
  ["200/track_fxoff_v.png"]="110x41",
  ["200/track_fxon_v.png"]="110x41",
  ["mcp_env.png"]="65x32",
  ["mcp_fx_norm.png"]="86x22",
  ["mcp_fxlist_empty.png"]="38x53",
  ["mcp_fxlist_norm.png"]="38x53",
  ["mcp_idxbg_sel.png"]="6x46",
  ["mcp_io_s.png"]="71x32",
  ["mcp_monitor_off.png"]="63x20",
  ["mcp_mute_off.png"]="63x20",
  ["mcp_pan_knob_large.png"]="28x29",
  ["mcp_phase_norm.png"]="48x18",
  ["mcp_recarm_off.png"]="108x24",
  ["mcp_recinput.png"]="25x18",
  ["mcp_recmode_in.png"]="125x18",
  ["mcp_send_knob_stack.png"]="23x1150",
  ["mcp_sendlist_empty.png"]="38x50",
  ["mcp_sendlist_norm.png"]="38x50",
  ["mcp_solo_off.png"]="63x20",
  ["mcp_volbg.png"]="85x55",
  ["mcp_volthumb.png"]="27x53",
  ["track_fxon_v.png"]="56x22",
},
{
  ["200/bit_m_minus10.png"]="132x32",
  ["200/bit_mscale.png"]="52x248",
  ["200/bit_plus.png"]="20x20",
  ["200/bit_rec_dis.png"]="52x40",
  ["200/mcp_env.png"]="132x32",
  ["200/mcp_fxlist_byp.png"]="54x122",
  ["200/mcp_fxlist_empty.png"]="54x122",
  ["200/mcp_fxlist_norm.png"]="54x122",
  ["200/mcp_io_s.png"]="456x32",
  ["200/mcp_monitor_off.png"]="96x32",
  ["200/mcp_mute_off.png"]="156x40",
  ["200/mcp_pan_knob_stack.png"]="161x3638",
  ["200/mcp_phase_norm.png"]="96x32",
  ["200/mcp_recarm_off.png"]="156x40",
  ["200/mcp_recinput.png"]="54x58",
  ["200/mcp_send_knob_stack.png"]="36x2304",
  ["200/mcp_sendlist_empty.png"]="82x110",
  ["200/mcp_sendlist_norm.png"]="82x110",
  ["200/mcp_solo_off.png"]="156x40",
  ["200/mcp_solo_on.png"]="156x40",
  ["200/mcp_vol_knob_stack.png"]="63x30010",
  ["200/mcp_wid_knob_stack.png"]="161x3638",
  ["meter_strip_v.png"]="32x148",
},
{
  ["200/dropdownBg_h.png"]="58x42",
  ["200/mcp_env.png"]="122x46",
  ["200/mcp_env_ol.png"]="122x46",
  ["200/mcp_fx_in_empty.png"]="120x40",
  ["200/mcp_fx_norm.png"]="120x40",
  ["200/mcp_fxlist_byp.png"]="42x122",
  ["200/mcp_fxlist_empty.png"]="42x122",
  ["200/mcp_fxlist_norm.png"]="42x122",
  ["200/mcp_io_s.png"]="122x46",
  ["200/mcp_io_s_ol.png"]="122x46",
  ["200/mcp_monitor_off.png"]="120x40",
  ["200/mcp_mute_off.png"]="120x40",
  ["200/mcp_mute_off_ol.png"]="122x46",
  ["200/mcp_panbg.png"]="114x22",
  ["200/mcp_panthumb.png"]="28x37",
  ["200/mcp_recarm_off.png"]="10x20",
  ["200/mcp_recarm_off_ol.png"]="146x50",
  ["200/mcp_recinput.png"]="54x58",
  ["200/mcp_recmode_in.png"]="242x82",
  ["200/mcp_recmode_in_ol.png"]="254x46",
  ["200/mcp_send_knob_stack.png"]="34x850",
  ["200/mcp_sendlist_empty.png"]="82x110",
  ["200/mcp_sendlist_norm.png"]="82x110",
  ["200/mcp_solo_off.png"]="120x40",
  ["200/mcp_solo_off_ol.png"]="122x46",
  ["200/mcp_solo_on.png"]="120x40",
  ["200/mcp_stereo.png"]="122x46",
  ["200/mcp_stereo_ol.png"]="122x46",
  ["200/mcp_volbg.png"]="50x42",
  ["200/mcp_volthumb.png"]="47x104",
  ["200/mixer_menu.png"]="120x40",
  ["200/mixer_menu_ol.png"]="122x46",
  ["200/tcpGlass.png"]="48x48",
  ["200/tcp_selectionDot.png"]="16x16",
  ["200/tcp_selectionDot_sel.png"]="16x16",
  ["200/track_fxon_v.png"]="120x40",
  ["200/track_fxon_v_ol.png"]="122x46",
  ["mcp_extmixbg.png"]="8x7",
  ["meter_bg_v.png"]="6x6",
  ["meter_clip_v.png"]="4x8",
  ["meter_strip_v.png"]="32x2",
},
{
  ["200/dropdownBg_h.png"]="58x42",
  ["200/mcp_env.png"]="122x46",
  ["200/mcp_env_ol.png"]="122x46",
  ["200/mcp_fx_in_empty.png"]="120x40",
  ["200/mcp_fx_norm.png"]="120x40",
  ["200/mcp_fxlist_byp.png"]="42x122",
  ["200/mcp_fxlist_empty.png"]="42x122",
  ["200/mcp_fxlist_norm.png"]="42x122",
  ["200/mcp_io_s.png"]="122x46",
  ["200/mcp_io_s_ol.png"]="122x46",
  ["200/mcp_monitor_off.png"]="120x40",
  ["200/mcp_mute_off.png"]="120x40",
  ["200/mcp_mute_off_ol.png"]="122x46",
  ["200/mcp_panbg.png"]="114x22",
  ["200/mcp_panthumb.png"]="28x37",
  ["200/mcp_recarm_off.png"]="10x20",
  ["200/mcp_recarm_off_ol.png"]="146x50",
  ["200/mcp_recinput.png"]="54x58",
  ["200/mcp_recmode_in.png"]="242x82",
  ["200/mcp_recmode_in_ol.png"]="254x46",
  ["200/mcp_send_knob_stack.png"]="34x850",
  ["200/mcp_sendlist_empty.png"]="82x110",
  ["200/mcp_sendlist_norm.png"]="82x110",
  ["200/mcp_solo_off.png"]="120x40",
  ["200/mcp_solo_off_ol.png"]="122x46",
  ["200/mcp_solo_on.png"]="120x40",
  ["200/mcp_volbg.png"]="50x42",
  ["200/mcp_volthumb.png"]="47x104",
  ["200/tcpGlass.png"]="48x48",
  ["200/tcp_selectionDot_sel.png"]="16x16",
  ["200/track_fxon_v.png"]="120x40",
  ["200/track_fxon_v_ol.png"]="122x46",
  ["mcp_extmixbg.png"]="8x7",
  ["meter_bg_v.png"]="6x6",
  ["meter_clip_v.png"]="4x8",
  ["meter_strip_v.png"]="32x2",
},
{
  ["mcp_bgsel.png"]="96x876",
  ["mcp_env.png"]="36x12",
  ["mcp_env_ol.png"]="224x25",
  ["mcp_fx_in_empty.png"]="63x24",
  ["mcp_fx_norm.png"]="63x24",
  ["mcp_fx_norm_ol.png"]="116x28",
  ["mcp_fxlist_bg.png"]="27x9",
  ["mcp_fxlist_byp.png"]="9x44",
  ["mcp_fxlist_empty.png"]="9x44",
  ["mcp_fxlist_norm.png"]="9x44",
  ["mcp_io_s.png"]="54x23",
  ["mcp_io_s_ol.png"]="203x98",
  ["mcp_mainbg.png"]="120x876",
  ["mcp_monitor_off.png"]="63x24",
  ["mcp_monitor_off_ol.png"]="125x70",
  ["mcp_mute_off.png"]="42x14",
  ["mcp_mute_off_ol.png"]="50x28",
  ["mcp_pan_knob_large.png"]="82x73",
  ["mcp_pan_knob_small.png"]="70x67",
  ["mcp_pan_label.png"]="40x18",
  ["mcp_panbg.png"]="64x24",
  ["mcp_panthumb.png"]="19x28",
  ["mcp_phase_norm.png"]="42x14",
  ["mcp_phase_norm_ol.png"]="50x28",
  ["mcp_recarm_off.png"]="102x22",
  ["mcp_recarm_off_ol.png"]="146x63",
  ["mcp_recmode_in.png"]="66x21",
  ["mcp_recmode_in_ol.png"]="170x25",
  ["mcp_sendlist_bg.png"]="27x9",
  ["mcp_sendlist_empty.png"]="9x44",
  ["mcp_sendlist_knob.png"]="22x22",
  ["mcp_sendlist_knob_bg.png"]="13x16",
  ["mcp_sendlist_norm.png"]="9x44",
  ["mcp_solo_off.png"]="105x35",
  ["mcp_solo_off_ol.png"]="128x60",
  ["mcp_solo_on.png"]="105x35",
  ["mcp_solo_on_ol.png"]="152x64",
  ["mcp_stereo.png"]="126x58",
  ["mcp_volbg.png"]="58x308",
  ["mcp_volthumb.png"]="47x71",
  ["mcp_width_knob_small.png"]="39x55",
  ["mcp_widthbg.png"]="70x51",
  ["mcp_widththumb.png"]="19x26",
  ["meter_ol_mcp.png"]="96x116",
  ["meter_ol_mcp_master.png"]="90x156",
  ["mixer_menu.png"]="78x32",
  ["track_fxon_v.png"]="54x23",
},
{
  ["mcp_bg.png"]="96x406",
  ["mcp_bgsel.png"]="96x406",
  ["mcp_env.png"]="230x32",
  ["mcp_extmixbg.png"]="78x24",
  ["mcp_fx_in_empty.png"]="2x2",
  ["mcp_fx_in_empty_ol.png"]="119x53",
  ["mcp_fx_norm.png"]="221x40",
  ["mcp_fxlist_bg.png"]="27x9",
  ["mcp_fxlist_byp.png"]="9x44",
  ["mcp_fxlist_empty.png"]="9x44",
  ["mcp_fxlist_norm.png"]="9x44",
  ["mcp_io_s.png"]="48x16",
  ["mcp_io_s_ol.png"]="245x132",
  ["mcp_master_vol_label.png"]="120x47",
  ["mcp_monitor_off.png"]="2x2",
  ["mcp_monitor_off_ol.png"]="218x76",
  ["mcp_mute_off.png"]="42x14",
  ["mcp_mute_off_ol.png"]="50x28",
  ["mcp_namebg.png"]="284x48",
  ["mcp_pan_knob_large.png"]="85x76",
  ["mcp_pan_knob_small.png"]="73x67",
  ["mcp_pan_knob_stack.png"]="28x1400",
  ["mcp_pan_knob_stack_1.png"]="42x4242",
  ["mcp_pan_label.png"]="40x18",
  ["mcp_panbg.png"]="85x38",
  ["mcp_panthumb.png"]="19x28",
  ["mcp_phase_norm.png"]="42x14",
  ["mcp_phase_norm_ol.png"]="50x28",
  ["mcp_recarm_off.png"]="102x22",
  ["mcp_recarm_off_ol.png"]="146x63",
  ["mcp_recinput.png"]="190x133",
  ["mcp_recmode_in.png"]="233x37",
  ["mcp_sendlist_bg.png"]="27x9",
  ["mcp_sendlist_empty.png"]="9x44",
  ["mcp_sendlist_knob.png"]="22x22",
  ["mcp_sendlist_knob_bg.png"]="13x16",
  ["mcp_sendlist_norm.png"]="9x44",
  ["mcp_solo_off.png"]="105x35",
  ["mcp_solo_off_ol.png"]="128x60",
  ["mcp_solo_on.png"]="105x35",
  ["mcp_solo_on_ol.png"]="152x64",
  ["mcp_stereo.png"]="126x58",
  ["mcp_vol_label.png"]="43x24",
  ["mcp_volbg.png"]="58x308",
  ["mcp_volthumb.png"]="53x82",
  ["mcp_wid_knob_stack.png"]="28x1400",
  ["mcp_width_knob_small.png"]="43x56",
  ["mcp_widthbg.png"]="85x39",
  ["mcp_widththumb.png"]="19x28",
  ["meter_ol_mcp.png"]="96x116",
  ["track_fxon_v.png"]="74x15",
  ["track_fxon_v_ol.png"]="113x33",
},
{
  ["200/mcp_color_bg.png"]="180x552",
  ["200/mcp_fx_in_empty.png"]="170x42",
  ["200/mcp_fxlist_bg.png"]="98x38",
  ["200/mcp_fxlist_empty.png"]="54x110",
  ["200/mcp_fxlist_norm.png"]="44x110",
  ["200/mcp_io_s.png"]="120x36",
  ["200/mcp_phase_norm.png"]="102x34",
  ["200/mcp_send_knob_stack.png"]="80x2400",
  ["200/mcp_sendlist_bg.png"]="98x38",
  ["200/mcp_sendlist_empty.png"]="170x110",
  ["200/mcp_sendlist_norm.png"]="80x98",
  ["200/mcp_sol1_bgsel.png"]="172x378",
  ["200/mcp_stereo.png"]="120x100",
  ["200/mcp_volbg.png"]="62x102",
  ["200/mcp_volthumb.png"]="40x4416",
  ["200/tcp_pan_knob_stack.png"]="40x1400",
  ["200/tcp_pan_knob_stack_2.png"]="138x1182",
  ["200/tcp_wid_knob_stack_2.png"]="138x1182",
  ["200/track_env.png"]="386x42",
  ["200/track_fx_norm.png"]="198x60",
  ["200/track_fxon_v.png"]="108x40",
  ["200/track_monitor_off.png"]="132x42",
  ["200/track_mute_off.png"]="122x42",
  ["200/track_recarm_off.png"]="120x42",
  ["200/track_recmode_in.png"]="120x42",
  ["200/track_solo_off.png"]="122x42",
  ["200/track_solo_on.png"]="122x42",
},
{
  ["200/mcp_color_bg.png"]="180x552",
  ["200/mcp_fx_in_empty.png"]="170x42",
  ["200/mcp_fxlist_bg.png"]="98x38",
  ["200/mcp_fxlist_empty.png"]="54x110",
  ["200/mcp_fxlist_norm.png"]="44x110",
  ["200/mcp_io_s.png"]="120x36",
  ["200/mcp_phase_norm.png"]="102x34",
  ["200/mcp_send_knob_stack.png"]="80x2400",
  ["200/mcp_sendlist_bg.png"]="98x38",
  ["200/mcp_sendlist_empty.png"]="170x110",
  ["200/mcp_sendlist_norm.png"]="76x98",
  ["200/mcp_sol1_bgsel.png"]="172x378",
  ["200/mcp_volbg.png"]="62x102",
  ["200/mcp_volthumb.png"]="40x4416",
  ["200/tcp_pan_knob_stack.png"]="40x1400",
  ["200/track_env.png"]="386x42",
  ["200/track_fx_norm.png"]="198x60",
  ["200/track_fxon_v.png"]="108x40",
  ["200/track_monitor_off.png"]="132x42",
  ["200/track_mute_off.png"]="122x42",
  ["200/track_recarm_off.png"]="120x42",
  ["200/track_recmode_in.png"]="120x42",
  ["200/track_solo_on.png"]="122x42",
},
{
  ["200/mcp_color_bg.png"]="180x552",
  ["200/mcp_fx_in_empty.png"]="170x42",
  ["200/mcp_fxlist_bg.png"]="98x38",
  ["200/mcp_fxlist_empty.png"]="54x110",
  ["200/mcp_fxlist_norm.png"]="44x110",
  ["200/mcp_io_s.png"]="120x36",
  ["200/mcp_phase_norm.png"]="102x34",
  ["200/mcp_send_knob_stack.png"]="80x2400",
  ["200/mcp_sendlist_bg.png"]="98x38",
  ["200/mcp_sendlist_empty.png"]="170x110",
  ["200/mcp_sendlist_norm.png"]="76x98",
  ["200/mcp_sol1_bgsel.png"]="172x378",
  ["200/mcp_volthumb.png"]="40x4416",
  ["200/tcp_pan_knob_stack.png"]="40x1400",
  ["200/track_env.png"]="386x42",
  ["200/track_fx_norm.png"]="199x60",
  ["200/track_fxon_v.png"]="108x40",
  ["200/track_monitor_off.png"]="132x42",
  ["200/track_mute_off.png"]="122x42",
  ["200/track_recarm_off.png"]="120x42",
  ["200/track_recmode_in.png"]="120x42",
  ["200/track_solo_off.png"]="122x42",
  ["200/track_solo_on.png"]="122x42",
  ["mcp_volbg.png"]="62x102",
},
{
  ["200/mcp_custom_TrackCorners.png"]="42x42",
  ["200/mcp_custom_VolFader_BG.png"]="50x50",
  ["200/mcp_custom_customFX.png"]="144x48",
  ["200/mcp_custom_customFX2.png"]="144x48",
  ["200/mcp_custom_idxBG.png"]="82x46",
  ["200/mcp_custom_idxBG_sel.png"]="82x46",
  ["200/mcp_custom_namebg.png"]="50x50",
  ["200/mcp_custom_namebg_sel.png"]="50x50",
  ["200/mcp_custom_quad_off.png"]="144x48",
  ["200/mcp_custom_recarm_bg.png"]="66x50",
  ["200/mcp_custom_stereo_off.png"]="144x48",
  ["200/mcp_custom_surround_off.png"]="144x48",
  ["200/mcp_fxlist_bg.png"]="18x18",
  ["200/mcp_pan_knob_stack.png"]="72x1944",
  ["200/mcp_panbg.png"]="40x34",
  ["200/mcp_panthumb.png"]="33x32",
  ["200/mcp_send_knob_stack.png"]="80x2400",
  ["200/mcp_volthumb.png"]="48x56",
  ["200/mcp_wid_knob_stack.png"]="72x1944",
  ["200/tcp_custom_fx_BG.png"]="18x18",
  ["200/tcp_recinput.png"]="58x50",
  ["200/track_env.png"]="144x48",
  ["200/track_fx_in_empty.png"]="144x48",
  ["200/track_fx_norm.png"]="144x48",
  ["200/track_fxon_v.png"]="144x48",
  ["200/track_io_s.png"]="144x48",
  ["200/track_monitor_off.png"]="144x48",
  ["200/track_mute_off.png"]="144x48",
  ["200/track_phase_norm.png"]="144x48",
  ["200/track_recarm_off.png"]="144x48",
  ["200/track_recmode_in.png"]="144x48",
  ["200/track_solo_off.png"]="144x48",
  ["200/track_solo_on.png"]="144x48",
  ["200/track_stereo.png"]="290x50",
  ["mcp_custom_Pan_Knob_BG.png"]="36x36",
  ["mcp_fxlist_byp.png"]="36x62",
  ["mcp_fxlist_norm.png"]="36x62",
  ["mcp_sendlist_norm.png"]="36x62",
},
{
  ["200/mcp_custom_TrackCorners.png"]="42x42",
  ["200/mcp_custom_VolFader_BG.png"]="50x50",
  ["200/mcp_custom_customFX.png"]="144x48",
  ["200/mcp_custom_customFX2.png"]="144x48",
  ["200/mcp_custom_idxBG_sel.png"]="82x46",
  ["200/mcp_custom_namebg_sel.png"]="50x50",
  ["200/mcp_custom_recarm_bg.png"]="66x50",
  ["200/mcp_fxlist_bg.png"]="18x18",
  ["200/mcp_pan_knob_stack.png"]="72x1944",
  ["200/mcp_send_knob_stack.png"]="80x2400",
  ["200/mcp_volthumb.png"]="48x56",
  ["200/tcp_custom_fx_BG.png"]="18x18",
  ["200/tcp_recinput.png"]="58x50",
  ["200/track_env.png"]="144x48",
  ["200/track_fx_in_empty.png"]="144x48",
  ["200/track_fx_norm.png"]="144x48",
  ["200/track_fxon_v.png"]="144x48",
  ["200/track_io_s.png"]="144x48",
  ["200/track_monitor_off.png"]="144x48",
  ["200/track_mute_off.png"]="144x48",
  ["200/track_phase_norm.png"]="144x48",
  ["200/track_recarm_off.png"]="144x48",
  ["200/track_recmode_in.png"]="144x48",
  ["200/track_solo_off.png"]="144x48",
  ["200/track_solo_on.png"]="144x48",
  ["mcp_custom_Pan_Knob_BG.png"]="36x36",
  ["mcp_fxlist_byp.png"]="36x62",
  ["mcp_fxlist_norm.png"]="36x62",
  ["mcp_sendlist_norm.png"]="36x62",
},
{
  ["200/mcp_fxlist_byp.png"]="42x170",
  ["200/mcp_fxlist_empty.png"]="42x170",
  ["200/mcp_fxlist_norm.png"]="42x170",
  ["200/mcp_panbg.png"]="62x62",
  ["200/mcp_panbg_vert.png"]="62x62",
  ["200/mcp_panthumb.png"]="138x66",
  ["200/mcp_panthumb_vert.png"]="66x138",
  ["200/mcp_sendlist_empty.png"]="42x170",
  ["200/mcp_sendlist_norm.png"]="42x170",
  ["200/mcp_volbg.png"]="62x62",
  ["200/mcp_volthumb.png"]="66x138",
  ["200/mcp_widthbg.png"]="62x62",
  ["200/mcp_widthbg_vert.png"]="62x62",
  ["200/mcp_widththumb.png"]="138x66",
  ["200/mcp_widththumb_vert.png"]="66x138",
  ["200/meter_custom_border.png"]="34x34",
  ["200/track_custom_bg_frame.png"]="38x30",
  ["200/track_custom_colorbar_frame.png"]="38x30",
  ["200/track_custom_env_icon.png"]="36x28",
  ["200/track_custom_fader_frame.png"]="42x42",
  ["200/track_custom_insert_bg.png"]="42x30",
  ["200/track_custom_insert_bg_select.png"]="42x30",
  ["200/track_custom_label_frame.png"]="38x30",
  ["200/track_custom_label_fxin.png"]="38x30",
  ["200/track_custom_label_recmode.png"]="38x30",
  ["200/track_custom_master.png"]="38x30",
  ["200/track_custom_recinput_off.png"]="38x30",
  ["200/track_custom_selmarker_frame.png"]="38x30",
  ["200/track_env.png"]="110x30",
  ["200/track_fx_in_empty.png"]="110x30",
  ["200/track_fx_norm.png"]="110x30",
  ["200/track_fxon_v.png"]="110x30",
  ["200/track_io_s.png"]="110x30",
  ["200/track_monitor_off.png"]="110x30",
  ["200/track_mute_off.png"]="110x30",
  ["200/track_mute_on.png"]="110x30",
  ["200/track_phase_norm.png"]="110x30",
  ["200/track_recarm_off.png"]="110x30",
  ["200/track_recmode_in.png"]="110x30",
  ["200/track_solo_off.png"]="110x30",
  ["200/track_solo_on.png"]="110x30",
  ["200/track_stereo.png"]="110x30",
  ["meter_mute.png"]="16x16",
  ["meter_unsolo.png"]="16x16",
},
{
  ["200/mcp_fxlist_empty.png"]="42x170",
  ["200/mcp_fxlist_norm.png"]="42x170",
  ["200/mcp_panbg.png"]="62x62",
  ["200/mcp_panthumb.png"]="138x66",
  ["200/mcp_sendlist_norm.png"]="42x170",
  ["200/mcp_volbg.png"]="62x62",
  ["200/mcp_volthumb.png"]="66x138",
  ["200/mcp_widthbg.png"]="62x62",
  ["200/mcp_widththumb.png"]="138x66",
  ["200/meter_custom_border.png"]="34x34",
  ["200/track_custom_bg_frame.png"]="38x30",
  ["200/track_custom_colorbar_frame.png"]="38x30",
  ["200/track_custom_env_icon.png"]="36x28",
  ["200/track_custom_fader_frame.png"]="42x42",
  ["200/track_custom_insert_bg_select.png"]="42x30",
  ["200/track_custom_label_frame.png"]="38x30",
  ["200/track_custom_label_fxin.png"]="38x30",
  ["200/track_custom_label_recmode.png"]="38x30",
  ["200/track_custom_recinput_off.png"]="38x30",
  ["200/track_custom_selmarker_frame.png"]="38x30",
  ["200/track_env.png"]="110x30",
  ["200/track_fx_in_empty.png"]="110x30",
  ["200/track_fx_norm.png"]="110x30",
  ["200/track_fxon_v.png"]="110x30",
  ["200/track_io_s.png"]="110x30",
  ["200/track_monitor_off.png"]="110x30",
  ["200/track_mute_off.png"]="110x30",
  ["200/track_phase_norm.png"]="110x30",
  ["200/track_recarm_off.png"]="110x30",
  ["200/track_recmode_in.png"]="110x30",
  ["200/track_solo_off.png"]="110x30",
},
{
  ["200/mcp_bg.png"]="6x70",
  ["200/mcp_bgsel.png"]="6x70",
  ["200/mcp_env.png"]="134x62",
  ["200/mcp_fx_in_empty.png"]="3x3",
  ["200/mcp_fx_in_empty_ol.png"]="458x38",
  ["200/mcp_fx_norm.png"]="170x42",
  ["200/mcp_fxlist_empty.png"]="74x104",
  ["200/mcp_fxlist_norm.png"]="74x104",
  ["200/mcp_idxbg.png"]="6x2366",
  ["200/mcp_idxbg_sel.png"]="6x2366",
  ["200/mcp_io_s.png"]="600x254",
  ["200/mcp_monitor_off.png"]="126x40",
  ["200/mcp_pan_knob_small.png"]="46x48",
  ["200/mcp_pan_knob_stack.png"]="40x1400",
  ["200/mcp_recarm_off.png"]="116x40",
  ["200/mcp_recarm_off_ol.png"]="218x50",
  ["200/mcp_recarm_on.png"]="120x40",
  ["200/mcp_recarm_on_ol.png"]="218x50",
  ["200/mcp_recinput.png"]="50x34",
  ["200/mcp_recmode_in.png"]="242x34",
  ["200/mcp_recmode_in_ol.png"]="242x38",
  ["200/mcp_send_knob_stack.png"]="56x2800",
  ["200/mcp_sendlist_empty.png"]="74x98",
  ["200/mcp_sendlist_norm.png"]="74x98",
  ["200/mcp_solo_off.png"]="3x3",
  ["200/mcp_solo_off_ol.png"]="122x46",
  ["200/mcp_vol_label.png"]="81x5",
  ["200/mcp_volbg.png"]="174x53",
  ["200/mcp_volthumb.png"]="42x89",
  ["200/track_fxon_v.png"]="110x42",
  ["200/track_mute_off.png"]="4x4",
  ["200/track_mute_off_ol.png"]="122x46",
  ["200/track_phase_norm.png"]="4x4",
  ["200/track_phase_norm_ol.png"]="96x40",
  ["mcp_extmixbg.png"]="85x4",
  ["mcp_extmixbgsel.png"]="85x4",
  ["mcp_fxlist_bg.png"]="84x4",
  ["mcp_namebg.png"]="5x7",
  ["mcp_sendlist_bg.png"]="72x4",
},
{
  ["200/mcp_bgsel.png"]="6x70",
  ["200/mcp_env.png"]="134x62",
  ["200/mcp_fx_in_empty.png"]="3x3",
  ["200/mcp_fx_in_empty_ol.png"]="458x38",
  ["200/mcp_fx_norm.png"]="170x42",
  ["200/mcp_fxlist_empty.png"]="74x104",
  ["200/mcp_fxlist_norm.png"]="74x104",
  ["200/mcp_idxbg_sel.png"]="6x2366",
  ["200/mcp_io_s.png"]="600x254",
  ["200/mcp_monitor_off.png"]="126x40",
  ["200/mcp_pan_knob_small.png"]="46x48",
  ["200/mcp_pan_knob_stack.png"]="40x1400",
  ["200/mcp_recarm_off.png"]="116x40",
  ["200/mcp_recarm_off_ol.png"]="218x50",
  ["200/mcp_recinput.png"]="50x34",
  ["200/mcp_recmode_in.png"]="242x34",
  ["200/mcp_recmode_in_ol.png"]="242x38",
  ["200/mcp_send_knob_stack.png"]="56x2800",
  ["200/mcp_sendlist_empty.png"]="74x98",
  ["200/mcp_sendlist_norm.png"]="74x98",
  ["200/mcp_solo_off.png"]="3x3",
  ["200/mcp_solo_off_ol.png"]="122x46",
  ["200/mcp_volbg.png"]="174x53",
  ["200/mcp_volthumb.png"]="42x89",
  ["200/track_fxon_v.png"]="110x42",
  ["200/track_mute_off.png"]="4x4",
  ["200/track_mute_off_ol.png"]="122x46",
  ["200/track_phase_norm.png"]="4x4",
  ["200/track_phase_norm_ol.png"]="96x40",
  ["mcp_extmixbgsel.png"]="85x4",
  ["mcp_fxlist_bg.png"]="84x4",
  ["mcp_sendlist_bg.png"]="72x4",
},
{
  ["200/mcp_bgsel.png"]="6x70",
  ["200/mcp_env.png"]="128x62",
  ["200/mcp_extmixbgsel.png"]="85x9",
  ["200/mcp_fx_in_empty.png"]="3x3",
  ["200/mcp_fx_in_empty_ol.png"]="452x41",
  ["200/mcp_fx_norm.png"]="170x41",
  ["200/mcp_fxlist_empty.png"]="74x104",
  ["200/mcp_fxlist_norm.png"]="74x104",
  ["200/mcp_idxbg_sel.png"]="10x90",
  ["200/mcp_io_s.png"]="140x62",
  ["200/mcp_monitor_off.png"]="126x40",
  ["200/mcp_mute_off.png"]="126x40",
  ["200/mcp_pan_knob_small.png"]="42x46",
  ["200/mcp_phase_norm.png"]="96x36",
  ["200/mcp_recarm_off.png"]="216x48",
  ["200/mcp_recinput.png"]="49x34",
  ["200/mcp_recmode_in.png"]="248x34",
  ["200/mcp_send_knob_stack.png"]="46x2300",
  ["200/mcp_sendlist_empty.png"]="74x98",
  ["200/mcp_sendlist_norm.png"]="74x98",
  ["200/mcp_solo_off.png"]="126x40",
  ["200/mcp_volbg.png"]="174x53",
  ["200/mcp_volthumb.png"]="47x104",
  ["200/track_fxon_v.png"]="116x41",
},
{
  ["custom_mcp_label.png"]="15x15",
  ["custom_mcp_panelbotleft.png"]="7x7",
  ["custom_mcp_panelbotleft2.png"]="7x7",
  ["custom_mcp_panelbotright.png"]="7x7",
  ["custom_mcp_panelbotright2.png"]="7x7",
  ["custom_mcp_paneltopleft.png"]="7x7",
  ["custom_mcp_paneltopleft2.png"]="7x7",
  ["custom_mcp_paneltopright.png"]="7x7",
  ["custom_mcp_paneltopright2.png"]="7x7",
  ["mcp_bg.png"]="156x504",
  ["mcp_bgsel.png"]="156x306",
  ["mcp_fx_in_empty.png"]="90x25",
  ["mcp_fx_norm.png"]="75x25",
  ["mcp_fxlist_empty.png"]="36x71",
  ["mcp_fxlist_norm.png"]="36x65",
  ["mcp_mute_off.png"]="108x25",
  ["mcp_recarm_off.png"]="108x25",
  ["mcp_send_knob_stack.png"]="27x777",
  ["mcp_sendlist_empty.png"]="36x83",
  ["mcp_sendlist_norm.png"]="36x83",
  ["mcp_solo_off.png"]="108x25",
  ["mcp_solo_on.png"]="108x25",
  ["mcp_stereo.png"]="105x25",
  ["mcp_vol_label.png"]="52x27",
  ["mcp_volbg.png"]="24x24",
  ["mcp_volthumb.png"]="22x26",
  ["mcp_wid_knob_stack.png"]="38x863",
  ["mixer_menu.png"]="108x25",
  ["tcp_pan_knob_stack.png"]="38x863",
  ["tcp_recinput.png"]="71x27",
  ["track_env.png"]="75x25",
  ["track_fxon_v.png"]="60x21",
  ["track_io_s.png"]="66x25",
  ["track_monitor_off.png"]="318x25",
  ["track_phase_norm.png"]="66x25",
},
}
local graphite_settings=#settings+1
settings[graphite_settings]=[=[
mcp_fx_normal=14209997
mcp_fx_bypassed=7651818
mcp_fx_offlined=5969407
mcp_sends_normal=14407634
mcp_sends_muted=4013528
mcp_send_midihw=14086505
mcp_list_scrollbar=16777215
col_mixerbg=1841688
lb_font=00000000000000000000000000000000000000000000000000000000496e74657200
]=]
local graphite_images=#images+1
images[graphite_images]={
  ["200/dropdownBg_h.png"]="58x42",
  ["200/console_mcp_shade.png"]="46x290",
  ["200/mcp_env.png"]="122x66",
  ["200/mcp_env_ol.png"]="134x66",
  ["200/mcp_fx_norm.png"]="120x40",
  ["200/mcp_fxlist_empty.png"]="42x122",
  ["200/mcp_fxlist_norm.png"]="42x122",
  ["200/mcp_io_s.png"]="122x66",
  ["200/mcp_io_s_ol.png"]="134x66",
  ["200/mcp_monitor_off.png"]="120x40",
  ["200/mcp_phase_norm.png"]="10x10",
  ["200/mcp_phase_norm_ol.png"]="122x38",
  ["200/mcp_recinput.png"]="54x58",
  ["200/mcp_recmode_in.png"]="242x82",
  ["200/mcp_send_knob_stack.png"]="34x850",
  ["200/mcp_sendlist_empty.png"]="82x110",
  ["200/mcp_sendlist_norm.png"]="82x110",
  ["200/mcp_volbg.png"]="50x42",
  ["200/mcp_volthumb.png"]="47x104",
  ["200/mcp_width_knob_small.png"]="86x42",
  ["200/tcp_pan_knob_small.png"]="42x46",
  ["200/tcp_pan_knob_stack.png"]="40x1000",
  ["200/tcp_wid_knob_stack.png"]="40x1000",
  ["200/tcp_selectionDot.png"]="16x16",
  ["200/tcp_selectionDot_sel.png"]="16x16",
  ["200/track_fx_in_empty.png"]="120x40",
  ["200/track_fxon_v.png"]="10x10",
  ["200/track_fxon_v_ol.png"]="122x38",
  ["200/track_mute_off.png"]="120x40",
  ["200/track_mute_off_ol.png"]="122x46",
  ["200/track_recarm_off.png"]="10x20",
  ["200/track_recarm_off_ol.png"]="146x50",
  ["200/track_solo_off.png"]="120x40",
  ["200/track_solo_off_ol.png"]="122x46",
  ["mcp_extmixbg.png"]="8x7",
}
return {scripts=scripts, settings=settings, images=images, themes={
  ["Studio Graphite Console.ReaperThemeZip"]={graphite_script,graphite_settings,graphite_images},
  ["Studio Graphite Console - Amethyst.ReaperThemeZip"]={graphite_script,graphite_settings,graphite_images},
  ["Studio Graphite Console - Cobalt.ReaperThemeZip"]={graphite_script,graphite_settings,graphite_images},
  ["Studio Graphite Console - Ember.ReaperThemeZip"]={graphite_script,graphite_settings,graphite_images},
  ["Studio Graphite Console - Rose Quartz.ReaperThemeZip"]={graphite_script,graphite_settings,graphite_images},
  ["Studio Graphite Console - Volt.ReaperThemeZip"]={graphite_script,graphite_settings,graphite_images},

  ["80gray v2.2 Classic.ReaperThemeZip"]={1,1,1},
  ["80gray v2.2 D3.ReaperThemeZip"]={2,2,2},
  ["80gray v2.2 Everforest Light.ReaperThemeZip"]={3,3,2},
  ["80gray v2.2 MP Classic.ReaperThemeZip"]={4,4,2},
  ["80gray v2.2 MP Machine.ReaperThemeZip"]={5,5,2},
  ["80gray v2.2 MP Octagon.ReaperThemeZip"]={6,6,2},
  ["80gray v2.2 MP Pro.ReaperThemeZip"]={7,7,2},
  ["80gray v2.2 MP Ristretto.ReaperThemeZip"]={8,8,2},
  ["80gray v2.2 MP Spectrum.ReaperThemeZip"]={9,9,2},
  ["CSIX-AE-Narrow-dark.ReaperThemeZip"]={10,10,3},
  ["CSIX-AE-Narrow-light.ReaperThemeZip"]={11,11,2},
  ["CSIX-AE-Narrow-slate.ReaperThemeZip"]={12,12,2},
  ["CSIX-BASIC.ReaperThemeZip"]={13,13,4},
  ["CSIX-DM-Onyx.ReaperThemeZip"]={14,14,5},
  ["CSIX-SX-dark.ReaperThemeZip"]={10,10,6},
  ["CSIX-SX-light.ReaperThemeZip"]={11,11,2},
  ["CSIX-SX-loom.ReaperThemeZip"]={12,12,2},
  ["Default_3.0.ReaperTheme"]={15,15,7},
  ["Default_3.0.ReaperThemeZip"]={15,15,7},
  ["Default_4.0.ReaperTheme"]={16,16,8},
  ["Default_4.0.ReaperThemeZip"]={16,16,8},
  ["Default_6.0.ReaperThemeZip"]={17,17,9},
  ["Default_7.0.ReaperThemeZip"]={18,18,10},
  ["Default_7.0_LCS_Flat-Anti-Theme.ReaperThemeZip"]={19,19,11},
  ["Default_7.0_WT_TheAntiTheme.ReaperTheme"]={20,20,11},
  ["Default_7.0_WT_TheAntiTheme_custom.ReaperTheme"]={19,19,11},
  ["Default_7_Dark_7.ReaperTheme"]={21,21,12},
  ["Echolot_FTC.ReaperTheme"]={22,22,13},
  ["Echolot_FTC.ReaperThemeZip"]={22,22,13},
  ["Flat Madness CI 5.1.0 Bright.ReaperThemeZip"]={23,23,2},
  ["Flat Madness CI 5.1.0 Dark.ReaperThemeZip"]={24,24,14},
  ["Flat Madness SI 5.1.0 Bright.ReaperThemeZip"]={23,25,2},
  ["Flat Madness SI 5.1.0 Dark.ReaperThemeZip"]={24,24,2},
  ["Horizon_Dark_Theme.ReaperTheme"]={25,26,15},
  ["Horizon_Dark_Theme.ReaperThemeZip"]={25,26,15},
  ["Horizon_Theme.ReaperThemeZip"]={25,27,16},
  ["Imperial_LCS-mod-dark_v3.ReaperTheme"]={26,28,17},
  ["Imperial_LCS-mod-dark_v3.ReaperThemeZip"]={26,28,17},
  ["Instrument_6_MTL.ReaperThemeZip"]={27,29,2},
  ["LCS_Flat-7.ReaperThemeZip"]={28,30,18},
  ["MK_Colored_Stripes_v5.3.ReaperThemeZip"]={29,31,19},
  ["Mydaw.ReaperThemeZip"]={30,32,20},
  ["Neptune VI.ReaperThemeZip"]={31,33,21},
  ["Neptune VI_JMod.ReaperTheme"]={31,33,22},
  ["ReaTools Classic V2.49.2.ReaperTheme"]={32,34,23},
  ["ReaTools Classic V2.49.2.ReaperThemeZip"]={32,34,23},
  ["ReaTools Dark V2.49.2.ReaperTheme"]={33,35,23},
  ["ReaTools Dark V2.49.2.ReaperThemeZip"]={33,35,23},
  ["ReaTools DarkBlack V2.49.2.ReaperTheme"]={34,36,23},
  ["ReaTools DarkBlack V2.49.2.ReaperThemeZip"]={34,36,23},
  ["Realogix.ReaperTheme"]={35,37,24},
  ["Realogix.ReaperThemeZip"]={35,37,24},
  ["Reapertips Theme – Light.ReaperThemeZip"]={36,38,2},
  ["Reapertips Theme.ReaperThemeZip"]={37,39,25},
  ["Reapertips Theme_Custom2.ReaperTheme"]={38,39,26},
  ["TK Theme Bit.ReaperTheme"]={39,40,27},
  ["TK Theme Bit.ReaperThemeZip"]={39,40,27},
  ["TK Theme Dark.ReaperTheme"]={40,41,28},
  ["TK Theme Dark.ReaperThemeZip"]={40,41,28},
  ["TK Theme Light.ReaperTheme"]={41,42,29},
  ["TK Theme Light.ReaperThemeZip"]={41,42,29},
  ["WT_Imperial.ReaperTheme"]={42,28,30},
  ["WT_Imperial.ReaperThemeZip"]={42,28,30},
  ["WT_Imperial_V5_WIPsnapshot_build.ReaperTheme"]={43,43,31},
  ["WT_Imperial_V5_WIPsnapshot_build.ReaperThemeZip"]={43,43,31},
  ["iconEX Dark.ReaperTheme"]={44,44,32},
  ["iconEX Dark.ReaperThemeZip"]={44,44,32},
  ["iconEX Hybrid.ReaperThemeZip"]={45,45,33},
  ["iconEX Light.ReaperThemeZip"]={46,46,34},
  ["nvk_THEME_Dark.ReaperTheme"]={47,47,35},
  ["nvk_THEME_Dark.ReaperThemeZip"]={47,47,35},
  ["nvk_THEME_Light.ReaperTheme"]={47,47,36},
  ["nvk_THEME_Light.ReaperThemeZip"]={47,47,36},
  ["paRt - Dark.ReaperTheme"]={48,48,37},
  ["paRt - Dark.ReaperThemeZip"]={48,48,37},
  ["paRt - Dimmed.ReaperThemeZip"]={49,49,38},
  ["paRt - Light.ReaperThemeZip"]={50,50,38},
  ["phaselab-theme-2.0-colored.ReaperThemeZip"]={51,51,39},
  ["phaselab-theme-2.0-uncolored.ReaperThemeZip"]={51,51,40},
  ["phaselab-theme-uncoloredTCP_1.3.zip"]={52,52,40},
  ["phaselab-theme-uncoloredTCP_1.3_Custom.ReaperTheme"]={52,52,40},
  ["reARK_6.73.ReaperThemeZip"]={53,53,41},
  ["theFRXST 3.three.ReaperThemeZip"]={54,54,42},
}}
