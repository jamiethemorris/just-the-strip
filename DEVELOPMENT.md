# Development

Back to [README.md](README.md).

Want to make Just the Strip match another REAPER theme? Start with [Adding support for a theme](#adding-support-for-a-theme). The rest of this page covers tests, host behaviour and release details.

**Verification status (0.8.0):** each hand-made theme family and the Freeze button have been checked in REAPER on macOS (at least one representative edition per family; secondary colour editions and some pan modes were checked offline only via `tests/preview.py`). All 74 offline synthetic-host tests pass. Non-macOS Retina paths and a live ReaPack install remain unverified.

## Adding support for a theme

Theme support means drawing the theme's mixer controls in Just the Strip. Loading its images is only part of the work: most themes also need code that places those controls. Just the Strip does not run WALTER, REAPER's theme layout language.

You only need the theme you are working on for the visual checks. The normal offline suite uses synthetic test themes rather than a collection of installed community themes.

### 1. Check whether an existing layout fits

Load your theme in REAPER, then open Just the Strip. Some Default 6 and Default 7 derivatives already work because they share the stock mixer structure. Check the [supported themes and known differences](docs/themes.md) before adding another layout.

If it falls back to the stock look, inspect the theme's `rtconfig.txt` and compare its mixer section with the recognition checks in `inspector/theme.lua`. A `.ReaperThemeZip` is a ZIP archive; extract a copy somewhere separate rather than editing your installed theme. The accompanying `.ReaperTheme` file contains colours, fonts and the image-folder reference. Older themes may have no WALTER mixer script at all.

### 2. Choose the layout you want to support

Start with the theme's default mixer layout and default Theme Adjuster settings. Take a screenshot with a selected coloured track, an unselected track and the master visible. Record the theme version and settings so someone reviewing the PR can reproduce it.

Compare colour editions before treating them as one family. They may share positions but use different images or colour rules. You do not need to support every alternative layout in the first PR; describe what you have left out.

### 3. Add recognition and drawing

The main files are:

| File | What to change |
| --- | --- |
| `inspector/theme.lua` | Recognise the mixer structure and read any theme-specific values. `layout_of` chooses the supported layout. |
| `inspector/view.lua` | Draw the strip and register its clickable areas. Look at `strip` and the existing `lower*` methods for a similar arrangement. |
| `inspector/bitmaps.lua` | Reuse its image loading, sprite frames and guide-border handling. Change this only if the theme needs behaviour the existing helpers cannot provide. |
| `tests/run.lua` and `tests/fixtures/` | Add offline recognition, geometry and interaction regressions with synthetic theme data. |

Recognise the structure your renderer relies on, not the theme's filename. Accept harmless cosmetic differences, but reject changed positions or sizes that your layout cannot handle. Add a test for each: a compatible variation should keep its layout, and an incompatible rectangle should use the fallback.

Use the theme's mixer rectangles and screenshot to place controls. Check track and master separately. Keep the existing model handlers for actions; drawing a new button should not bypass the checks that prevent an edit from reaching the wrong track. Decorative theme buttons can remain inert if the PR says so.

### 4. Test the layout

Run the [offline checks](#offline-checks), including your new tests. Keep test fixtures small and independent of your installation. Use synthetic images and only the layout/settings data needed by the test; do not add a downloaded theme's artwork or complete script without permission to redistribute it. Tests should use the real resolver and renderer, not replace recognition with a forced layout name.

For an offline picture of your theme, `tests/preview.py` accepts an explicit path:

```sh
python3 tests/preview.py /absolute/path/to/preview.png --theme '/absolute/path/to/My Theme.ReaperThemeZip' --w 122 --h 700 --scale 2
```

This optional preview needs `lupa`, `pillow` and `numpy` in a separate Python environment. Its fonts and blending approximate REAPER's, so compare it with the native screenshot and then check the result in REAPER too. Use a disposable project for click tests.

Check narrow and normal widths, short and tall strips, the master, and balance/stereo/dual pan modes. Check that controls stay inside their clickable areas and that FX/send rows remain accessible on short strips. Try mute, solo and record-arm states as well as the idle view. If a mode or platform has not been checked in REAPER, say so rather than treating an offline render as live verification.

### 5. Send the PR

Include the theme's download link, exact version, supported layout/settings, comparison screenshots, test commands and results, and known differences from the native mixer. Add a row or update the existing entry in [docs/themes.md](docs/themes.md). Keep other theme layouts unchanged and leave release version/tag changes to the maintainer.

## Mutation and lifecycle boundaries

Construction, launch and drawing make no track/project edits. Settings and diagnostics use the `JustTheStrip` ExtState section; on first start, saved settings are copied once from the pre-rename `ReaperInspector` section, which is only read. TK browser integration also writes its documented visibility flag. The browser picker uses a nonblocking Main-section `PromptForAction` session, finished on selection, cancellation or application cleanup; choosing an action never dispatches it. New action choices require no script registration. For a legacy path-only choice, explicit browser use can still register an unregistered script through `AddRemoveReaScript(true, 0, path, true)`; restore never registers it. Just the Strip does not directly write REAPER INI/theme/project files; the explicit Run on REAPER startup menu choice is the one startup-file write, adding or removing only its marked block in `Scripts/__startup.lua` through a same-folder temporary file and rename. Launch, drawing and shutdown never write that file.

Every control write validates the current project, selected pointer, pointer validity, track GUID and selection generation. FX actions additionally recheck the plug-in's GUID at its slot, and send actions recheck that the slot still points at the same destination track; a stale target is refused. Drag capture is pinned to that identity; a selection change, deleted track or project switch cancels it rather than transferring the drag to another track. There is no track grouping through these direct setters. Selected-track ganging is opt-in (`gang_selected`, off by default): the inspected strip's track setters then also write the other selected tracks inside the same Undo block. A drag records each follower's starting value and GUID when it begins and moves it by the same amount (decibels for volume, pan units for pans); other edits write the same value. A drag's followers are those selected when it began: one deselected meanwhile drops out and a track selected later does not join. A follower that is gone, has another GUID, or is in a pan mode without that control is skipped, and a volume drag that starts at -inf moves only its own track. The output strip and a track kept on show while nothing is selected never gang.

Notes writes are the exception to otherwise read-only selection changes and shutdown: only an open user edit can commit then, or on an outside click / Cmd/Ctrl+Enter; Escape discards it. `model.lua` revalidates the captured current project, track pointer and GUID independently of selection, so an edit commits to its original track, never a newly selected one, and never gangs. A changed edit uses one complete project-scoped Undo block; unchanged edits and read-only/missing targets write nothing. SWS track notes use its optional note APIs, master notes use native project notes, and TK uses only the current `TK_NOTES_SHARED` track/project store. TK commits reload the document and locate the block by ID, change only its body/timestamp plus document revision/owner/timestamp, and preserve unknown fields, JSON container kinds and numeric values. Missing blocks and unsupported/malformed documents are refused; first notes omit `migration` to leave TK's legacy rescue available. Polling/drawing never writes; live REAPER, SWS/TK interaction and native Undo restoration remain unverified.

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

Read these with `reaper.GetExtState('JustTheStrip', key)`. Receipts are per-field, not atomic snapshots; compare `frame_count` around a multi-key read if needed. Before a track is selected, artwork is lazily unloaded and `assets_loaded` can legitimately be zero. Stop retains the last receipt while releasing its owner. Persistent settings include `theme_choice`, `dock`, `width`, `height`, `output_strip`, `show_notes`, `notes_collapsed`, `notes_out_collapsed`, `notes_source`, `show_item_props`, `hide_item_props_empty`, `item_sec_*`, `item_time_fmt`, `smart_freeze`, `custom_fx_browser`, `custom_fx_browser_action`, `custom_fx_browser_path`, `custom_fx_browser_toggle`, `keep_last_track`, `gang_selected` and `escape_closes`. Pre-rename choices are copied once from `ReaperInspector`, without overwriting values already saved under `JustTheStrip`; `migrated_from_reaper_inspector` prevents reviving cleared choices. Runtime keys and the 0.3 `theme` key are not copied. The former `tk_fx_browser` choice is upgraded once to a custom-browser path/enablement when no new choice exists; `custom_fx_browser_migrated` prevents repeating that upgrade. The old key is left untouched. The Actions-picker upgrade uses `custom_fx_browser_action_migrated` to migrate registered path choices once without changing enablement. Named actions persist their underscored identifier, resolved afresh rather than saving session-specific numeric IDs; native actions use a validated numeric identifier. Legacy paths remain available for compatibility, but an explicit new action choice clears the old path. Action display names come from REAPER's Main section, not saved text. Generic toggle feedback is opt-in and resets when a different action is chosen; TK's heartbeat/visibility handling remains automatic only when the registered action resolves to the TK script path, not an arbitrary wrapper or renamed action label.

For a read-only host smoke harness, `dofile('/absolute/path/inspector/app.lua')` returns the constructor (`App.new(reaper, gfx)`); `start()`, `frame()` and idempotent `stop()` are exposed. Importing modules does not start the application. The ordinary entrypoint alone runs the deferred scheduler. Do not use the synthetic test host as evidence of native readbacks.

## Offline checks

Run from the repository root. You need Lua 5.3 or later (`lua` and `luac`) and the POSIX file tools `mkdir`, `unzip`, `cp`, `ln` and `rm`. On Windows, use WSL or a comparable POSIX environment; the test harness is not a native Windows runner.

```sh
lua tests/run.lua
luac -p 'Just the Strip.lua' inspector/*.lua tests/*.lua tests/fixtures/themes/data.lua
```

The Lua suite exercises the production modules with explicitly synthetic host/gfx APIs: read-only startup/selection, click handlers and menus, guide-margin slicing, FX/send identity checks, volume and pan modes, stale drag cancellation, balanced Undo on exceptions, theme/path handling, docking/stop/rerun lifecycle, and layout at several widths, heights and densities.

The Lua suite uses repository-owned synthetic theme inputs. You do not need REAPER, Reapertips, personal theme variants or Python to run it. It creates disposable themes and caches under `TMPDIR/just-the-strip-tests` (`/tmp/just-the-strip-tests` if `TMPDIR` is unset). Use a fresh disposable `TMPDIR` for each isolated run and a 120-second suite timeout in automation.

The fixtures keep the dimensions, relevant script statements and settings that the tests depend on, but use plain grey images instead of redistributing theme artwork. The tests still call the real resolver and renderer. They check recognition, layout and interactions, not whether a third-party theme's current artwork looks right. Fixture sources and instructions for extending them are in [tests/fixtures/themes/README.md](tests/fixtures/themes/README.md).

### Optional installed-artwork checks

Maintainers with the original reference collection can run the same assertions against installed files:

```sh
JTS_TEST_RESOURCE_PATH='/absolute/path/to/REAPER' lua tests/run.lua
```

The path is the REAPER resource folder containing `ColorThemes`. This mode requires the full reference collection, including historical/custom variants; missing inputs fail rather than silently skipping tests. It is not required for a contributor's PR. Give it a fresh `TMPDIR` too.

The separate Python stdlib audit decodes 48 sprites at three densities and checks that no guide pixels sit inside the cropped art. It expects an unpacked Reapertips v1.90-compatible artwork folder, which you can choose explicitly:

```sh
python3 tests/asset_audit.py --theme-dir '/absolute/path/to/unpacked/theme/artwork'
```

This audit is specific to that sprite set, not a universal audit for any new theme.

`tests/preview.py` is a developer aid that renders one frame to a PNG without REAPER, for comparing layout against a screenshot. It needs a private Python environment with `lupa`, `pillow` and `numpy`; Just the Strip itself does not. Its fonts and blending are approximations, so it is not evidence of what REAPER draws. `diagnostics/preview_0.3.0.png` is its output for the output strip.

## Official API reference

The implementation was checked against the official ReaScript reference fetched during this build:

https://www.reaper.fm/sdk/reascript/reascripthelp.html

Relevant sections: `gfx.blit`, `gfx.dock`, `gfx.loadimg`, `gfx.getpixel`, `gfx.triangle`, `gfx.showmenu`, `gfx.ext_retina`, `set_action_options`, `GetSelectedTrack2`, `ValidatePtr2`, `DB2SLIDER`, `SLIDER2DB`, `SetMediaTrackInfo_Value` and project-scoped Undo. Available APIs are still determined by the installed host. Actual host verification and screenshot matching remain a separate acceptance gate.

## Releasing a new version

Bump `@version` in `Just the Strip.lua`, commit, tag the commit `vX.Y.Z`, add a matching `<version>` block to `index.xml` whose file links point at that tag, then push the branch and the tag. ReaPack users get it on their next synchronise. The `v0.3.0`–`v0.8.0` tags predate the rename, so their `index.xml` entries keep `Reaper%20Inspector.lua` as the main file; new version blocks link `Just%20the%20Strip.lua`.
