# Development

Back to [README.md](README.md).

**Verification status (0.8.0):** each hand-made theme family and the Freeze button have been checked in REAPER on macOS (at least one representative edition per family; secondary colour editions and some pan modes were checked offline only via `tests/preview.py`). All 74 offline synthetic-host tests pass. Non-macOS Retina paths and a live ReaPack install remain unverified.

## Mutation and lifecycle boundaries

Construction, launch, drawing, selection changes and shutdown make no track/project edits. Settings and diagnostics use only the `JustTheStrip` ExtState section; on first start, saved settings are copied once from the pre-rename `ReaperInspector` section, which is only read. No REAPER INI/theme/project files are written by this code.

Every control write validates the current project, selected pointer, pointer validity, track GUID and selection generation. FX actions additionally recheck the plug-in's GUID at its slot, and send actions recheck that the slot still points at the same destination track; a stale target is refused. Drag capture is pinned to that identity; a selection change, deleted track or project switch cancels it rather than transferring the drag to another track. There is no grouping or selected-track ganging through these direct setters.

Each changed value owns a complete project-scoped Undo block within one callback, including setter exceptions. No Undo block is held across `defer`; this initial safety-first implementation can create several small Undo entries during a drag. Native grouping/undo consolidation is not promised. `defer` also suppresses automatic action Undo on no-op/duplicate/startup paths.

Registered reruns use supported `set_action_options(1)` when available. Direct/CLI duplicate starts request the incumbent's scoped stop and do not create another gfx window or steal its registry. Cleanup removes only the matching owner. Nonpersistent owner/stop state disappears on a REAPER restart; an unverified live owner is never reclaimed by a timer.

## Runtime receipt for read-only host verification

The `JustTheStrip` ExtState section exposes nonpersistent keys:

| Key | Meaning |
| --- | --- |
| `owner` | Unique active instance token; removed on clean stop |
| `status` | `running`, `stopped` or `error`; retained for inspection |
| `frame_count` | Completed UI frame count |
| `current_track_guid`, `current_track_name` | Last displayed track, empty if none |
| `current_project` | Last displayed project pointer string, diagnostic only |
| `theme_source`, `theme_directory` | Resolved theme source and asset location |
| `assets_loaded`, `assets_missing` | Successfully loaded image count and missing names |
| `error` | Last load/runtime error, empty if none |

Read these with `reaper.GetExtState('JustTheStrip', key)`. Receipts are per-field, not atomic snapshots; compare `frame_count` around a multi-key read if needed. Before a track is selected, artwork is lazily unloaded and `assets_loaded` can legitimately be zero. Stop retains the last receipt while releasing its owner. Persistent settings are the menu and panel choices (`theme_choice`, `dock`, `width`, `height`, `output_strip`, `show_item_props`, `hide_item_props_empty`, `item_sec_*`, `item_time_fmt`, `smart_freeze`, `tk_fx_browser`, `escape_closes`). They are copied once from the `ReaperInspector` section of releases before the rename, without overwriting any value already saved under `JustTheStrip`; the persistent `migrated_from_reaper_inspector` key records that this was done, so a choice cleared later is not brought back. Runtime keys and the 0.3 `theme` key are not copied.

For a read-only host smoke harness, `dofile('/absolute/path/inspector/app.lua')` returns the constructor (`App.new(reaper, gfx)`); `start()`, `frame()` and idempotent `stop()` are exposed. Importing modules does not start the application. The ordinary entrypoint alone runs the deferred scheduler. Do not use the synthetic test host as evidence of native readbacks.

## Offline checks

Run from this directory:

```sh
lua tests/run.lua
luac -p 'Just the Strip.lua' inspector/*.lua tests/*.lua
python3 tests/asset_audit.py
```

The Lua suite exercises the production modules with explicitly synthetic host/gfx APIs: read-only startup/selection, click handlers and menus, guide-margin slicing, FX/send identity checks, volume and pan modes, stale drag cancellation, balanced Undo on exceptions, theme/path handling, docking/stop/rerun lifecycle, and layout at several widths, heights and densities.

The Lua suite and the audit read the artwork of installed copies of the Reapertips theme (`ColorThemes/Reapertips Theme_Custom2`, a v1.90 copy, plus the stock v1.95 `Reapertips Theme.ReaperThemeZip`, its Light variant and REAPER's own `Default_7.0.ReaperThemeZip`), which are not in this repository; without them most tests cannot run.

The Python stdlib audit decodes every installed PNG Just the Strip can draw (48 sprites × 3 densities) and checks that no guide pixels sit inside the cropped art.

`tests/preview.py` is a developer aid that renders one frame to a PNG without REAPER, for comparing layout against a screenshot. It needs a private Python environment with `lupa`, `pillow` and `numpy`; Just the Strip itself does not. Its fonts and blending are approximations, so it is not evidence of what REAPER draws. `diagnostics/preview_0.3.0.png` is its output for the output strip.

## Official API reference

The implementation was checked against the official ReaScript reference fetched during this build:

https://www.reaper.fm/sdk/reascript/reascripthelp.html

Relevant sections: `gfx.blit`, `gfx.dock`, `gfx.loadimg`, `gfx.getpixel`, `gfx.triangle`, `gfx.showmenu`, `gfx.ext_retina`, `set_action_options`, `GetSelectedTrack2`, `ValidatePtr2`, `DB2SLIDER`, `SLIDER2DB`, `SetMediaTrackInfo_Value` and project-scoped Undo. Available APIs are still determined by the installed host. Actual host verification and screenshot matching remain a separate acceptance gate.

## Releasing a new version

Bump `@version` in `Just the Strip.lua`, commit, tag the commit `vX.Y.Z`, add a matching `<version>` block to `index.xml` whose file links point at that tag, then push the branch and the tag. ReaPack users get it on their next synchronise. The `v0.3.0`–`v0.8.0` tags predate the rename, so their `index.xml` entries keep `Reaper%20Inspector.lua` as the main file; new version blocks link `Just%20the%20Strip.lua`.
