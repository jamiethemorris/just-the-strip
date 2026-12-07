# Just the Strip

A theme-aware dockable track and item inspector for REAPER, inspired by Logic's inspector.

There are a number of REAPER inspectors available, but I built this one because I wanted something that looks essentially identical to REAPER's own mixer, the way Logic's does. Rather than trying to parse every possible WALTER script, it reads your active theme's artwork and uses hand-made layouts for REAPER's stock themes and a set of popular community themes.

It runs on REAPER's built-in Lua and `gfx` only (no extensions required). Hidden-cursor knob mode while dragging send levels requires REAPER 7.83 or newer; on older versions, send drags still work with a normal pointer.

## Install

**ReaPack:** go to Extensions → ReaPack → Import repositories…, paste:

```
https://github.com/jamiethemorris/just-the-strip/raw/main/index.xml
```

then install **Just the Strip** from Browse packages. It shows up in the Actions list as `Script: Just the Strip.lua`.

**Manually:** download the repository and keep `Just the Strip.lua` next to the `inspector/` folder (you can put them anywhere). In REAPER's Actions list, choose **ReaScript → Load**, pick `Just the Strip.lua`, and run it.

**Updating:** close Just the Strip and run the action again. You don't need to restart REAPER.

There is no theme artwork bundled. Just the Strip reads the images from whichever theme REAPER is currently using.

## Window and menu

Widen the window to show the output strip on the right alongside the selected track, or narrow it to hide the output strip and show just the single channel. When the window is wide enough for two strips, the item properties panel also appears across the top.

Right-click empty panel space for Just the Strip's menu:

- **Dock Just the Strip:** dock or undock the window.
- **Show output strip:** turn the right-hand output strip on or off.
- **Show item properties** / **Hide item properties when nothing selected:** show or hide the item properties panel at the top, or collapse it automatically when no media item is selected.
- **Load theme...** / **Follow REAPER's theme:** pin a specific `.ReaperTheme`, `.ReaperThemeZip`, or unpacked theme folder, or follow whatever theme REAPER is using.
- **Try full theme artwork (experimental):** for unrecognized themes, swaps the Default 7 fallback for a plain built-in strip dressed with more of that theme's own artwork. Control positions stay fixed, missing art falls back to drawn controls, and some images may not fit perfectly. Starts off each time you open Just the Strip.
- **Use FTC Smart-freeze:** use FeedTheCat's Smart-freeze when freezing a track (if installed).
- **Use custom FX browser** / **Choose browser action...:** pick another FX browser script to open for Add FX, empty FX slots, and Replace FX. Just the Strip remembers the script even when this option is off. REAPER's built-in browser is the default, and Just the Strip falls back to it if the script is missing or if you click a strip that isn't the selected track. TK FX Browser and Mini keep their automatic show/hide support; other scripts work by watching the track for newly added FX to place or replace them, without full window tracking.
- **Use script toggle as running/closed (optional):** leave this off unless your browser script uses its REAPER action toggle state (on/off) to report whether it's open or closed. When on, Just the Strip won't launch the script again while it's already open (though it can't bring a hidden window to the front), and closing the browser cancels a pending Add or Replace FX. When off, clicking again simply runs the script again and leaves repeat-run behavior up to the script.
- **Show last selected track when none is selected:** off by default. When on, deselecting every track keeps the last selected one on screen (drawn as an unselected strip) instead of "Select a track". Its controls still work, but Freeze and the "for selected tracks" slot actions need the track selected in REAPER. It lets go if the track is deleted or you switch project tabs.
- **Escape closes Just the Strip:** off by default so hitting Escape doesn't close the panel by accident.
- **Edit all selected tracks together:** off by default. When on, and more than one track is selected, changes you make on the inspected strip also apply to the other selected tracks: dragging the fader or pan moves them by the same amount (a fader dragged up from -inf leaves the others where they are), while buttons, menus, double-click resets and typed values set them to the same value. The output strip never does this. Each change is still a single undo step.
- **Close Just the Strip:** stops the script (you can also close the window or run the action again).
- **Run on REAPER startup:** start Just the Strip when REAPER opens, without SWS. This edits only its own marked block in `Scripts/__startup.lua`; other startup entries are left alone. The checkmark follows the file, including hand edits. If you already start Just the Strip from an SWS startup action, remove that action: starting it twice closes it again (`set_action_options(1)` stops the running instance).

### Custom browser compatibility

Custom browsers must add FX to the selected track. Select an FX-browser action, not an unrelated command: the Actions list also contains actions that edit projects or control transport, and Just the Strip cannot determine an arbitrary action's purpose. Just the Strip does not change track selection or inspect an action's internal targeting. Pending custom-browser placement/replacement expires after two minutes and is cancelled when the selected target/project changes, the action becomes unavailable, or the browser preference changes. Without usable lifecycle feedback, closing the browser alone cannot cancel it; an unrelated FX added to that track during the pending operation may be treated as the requested FX. Third-party browser compatibility still needs checking in REAPER.

## Item properties

At the top of the inspector (when the window is wide enough for two strips), REAPER's item properties are organized into four collapsible sections:

- **Item properties:** position, length, fades and fade curves, timebase, and mix behavior.
- **Take properties:** take name, start in source, pitch, volume, pan, channel mode, normalize, and take envelopes.
- **Pitch / time properties:** pitch shift and time-stretch settings.
- **Take media source:** source file details and actions.

Click any section header to expand or collapse it. Open/closed choices are remembered.

## Notes

A collapsible **Notes** band sits below each strip, including in a single-strip window. The left band shows the inspected track's notes; the right band shows the output track's own notes (parent folder or send destination). A master strip shows project notes. Open bands show about three wrapped lines; use the mouse wheel for longer notes. Each band's disclosure state is remembered. **Show notes** in the options menu is on by default; turning it off restores the original strip space.

Choose **Notes source** in the options menu:

- **SWS** (default): SWS track notes and REAPER's native project notes. Track notes need the SWS extension; without it, the track band is read-only, but project notes still work.
- **TK Notes and Workbench**: TouristKiller's current shared notes format, used by TK Notes, TK Workbench and TK Workbench 2. The header's block counter and arrows switch between blocks; create or delete blocks in TK. Just the Strip edits only the displayed block's plain body text, preserving other blocks, formatting and attachments. Unsupported or invalid documents stay read-only.

SWS and TK notes are separate stores; switching sources does not copy notes between them. Click the text to edit in place. Enter adds a line; Backspace, Delete, arrows and Home/End move or edit without splitting UTF-8 characters. Cmd/Ctrl+V pastes when SWS clipboard support is available. Click outside or press Cmd/Ctrl+Enter to save; Escape cancels without closing Just the Strip. A selection change saves to the original track if it still exists; stale targets are refused. External changes refresh while you are not editing.

Double-click selects a word (or a punctuation/whitespace run); triple-click selects the whole paragraph between newlines, even across wrapped rows.

Drag, Shift-click or Shift+arrows/Home/End to select text; on macOS, Option+Left/Right jumps by word, Cmd+Left/Right by visual row, Cmd+Up/Down to the note boundaries, and Shift extends these moves. Option+Backspace deletes the previous word, Cmd+Backspace deletes to the visual row start, and Cmd+A/C/X selects all/copies/cuts (copy/cut need SWS clipboard support); other platforms use Ctrl for word navigation, word deletion and A/C/X, with Home/End for visual rows, and are unverified live.

Notes have been tried in REAPER on macOS. The Windows and Linux key handling is covered by offline tests only.

## Output strip

When the window is wide enough for two strips, a second full strip appears on the right showing where the selected track is routed:

- By default, it shows the **master** track, or the track's **parent folder** if it's inside one.
- Click any **track send** in the send rack to switch the output strip to that destination track. Click the pinned **Master send / Parent send** row at the bottom of the send rack to switch back. A small bar on the left marks which destination is currently shown, and the choice is remembered per track until you close Just the Strip.
- Everything on the output strip works directly on that destination track (fader, pan, mute, FX, sends, automation). It updates automatically when you select a different track or delete the destination.
- Right-click the Master/Parent send row to toggle the master/parent send on or off.
- MIDI and hardware output rows aren't tracks, so double-click them to open REAPER's routing window.
- The master strip omits track-only controls (record arm, monitoring, input, record mode, polarity, and its own output row) and shows inserts only in its rack. When wide enough, its meter shows per-channel peaks and loudness.

If you turn off **Show output strip** or narrow the window to a single strip, double-click a send's name to open the routing window.

## Controls

Top to bottom on a track strip:

- **Track name:** double-click to rename the track (works on either strip, except the master). REAPER doesn't give scripts an inline text field, so this opens a small "Rename track" dialog. Leaving it blank resets the track to "Track N".
- **FX rack:** click a plug-in to show or hide its floating window, or click an empty slot to add FX. REAPER's built-in "Add FX" browser always targets the last track clicked in REAPER, so if that's a different track, Just the Strip opens the FX chain instead and tells you. Scroll with the mouse wheel once the rack is full.
  - Modifiers match REAPER's default mixer behavior: **Shift-click** bypasses, **Alt/Option-click** removes, **Cmd/Ctrl-click** opens the FX chain, **Shift+Cmd/Ctrl-click** offlines, and **Alt/Option+Shift-click** bypasses that slot across selected tracks (add **Cmd/Ctrl** for all tracks).
  - Right-click opens Just the Strip's own FX menu, modeled on REAPER's (scripts can't open REAPER's native menu). Copy, Cut, and Paste work between tracks inside Just the Strip using its own clipboard.
- **Send rack:** lists hardware outputs, MIDI hardware output (in cyan), and track sends with level knobs. Click a track send to view its destination in the output strip; click an empty slot to open routing, or right-click it to add a send. **Shift-click** mutes, **Alt/Option-click** removes, and **Alt/Option+Shift-click** mutes across selected tracks (add **Cmd/Ctrl** for all tracks). Drag a send up or down to change its level: the name shows the level while you drag, and a bar behind the name (in the destination track's color) shows how high it is. On REAPER 7.83+, dragging a send hides the cursor in native knob mode (older versions keep the normal pointer). Double-click a send's knob to set it to 0 dB; double-click its name to open the routing window.
- **FX button and bypass light:** opens the FX chain and toggles chain bypass.
- **Pan:** follows the track's current pan mode (single knob for balance, pan + width knobs for stereo pan, two horizontal sliders for dual pan). **Shift-drag** for fine control; double-click to reset. Double-click the pan text (such as "center") to type an exact value, like `30L`, `30R` or `center`. Right-click for pan mode and pan law.
- **Input and record mode:** click for menus covering audio/MIDI inputs and common record modes (ReaRoute and multichannel inputs aren't listed).
- **Record arm, monitoring, mute, solo, polarity:** click to toggle; monitoring cycles off → on → auto. Just the Strip never starts transport or recording.
- **Right-click menus:** mute, solo, monitoring, record arm, input, record mode and automation each have their own right-click menu. On the selected track, right-clicking record arm or the input opens REAPER's own record menu, and the track name opens REAPER's track menu. The output strip, and a track kept on screen while nothing is selected, get Just the Strip's own shorter menus instead, because REAPER's menus can act on the track selection.
- **Routing button:** opens REAPER's routing window. Because REAPER only opens routing for the last-touched track, Just the Strip will let you know if the inspected track isn't the last one you clicked in REAPER.
- **Automation button:** opens the automation-mode menu.
- **Volume fader:** drag the cap or lane using REAPER's own fader curve. **Shift-drag** for fine control; double-click to reset to 0 dB. Double-click the volume text to type an exact value in dB (`-inf` for silence).
- **Meter:** stereo peak meter (+6 to −62 dB) with a held-peak readout at the top. Click the meter to clear the peak hold.

Changed fader, pan/width/dual-pan and send/hardware-output level drags emit one undo notification on release or cancellation; typed values, double-click resets and button edits remain separate. Offline synthetic-host tests verify these notifications and cleanup; native REAPER Undo/Redo restoration remains unverified.

When multiple tracks are selected, Just the Strip follows the first selected regular track. The master can appear in the output strip, but isn't inspected as the main track.

## Themes

By default, Just the Strip follows whatever theme REAPER is using and picks up theme switches within about a second. You can also pin a specific theme with **Load theme...**.

Just the Strip recognizes themes by their mixer layout structure rather than by name, so custom mods and community themes built on REAPER's Default 6 or Default 7 will often work automatically using their own artwork and colors, as long as they keep the same basic strip arrangement.

Supported themes with dedicated layouts:

- **REAPER stock themes:** Default 7 (and compatible derivatives such as White Tie's AntiTheme and Studio Graphite Console), Default 6 (and compatible derivatives like Neptune VI and PhaseLab), Default 4.0, Default 3.0
- **Community themes:** Reapertips, TK Theme (Dark/Gray/Bit), CSIX, nvk_THEME, Flat Madness, 80gray, paRt, ReaTools, Horizon, theFRXST 3.three, Studio Graphite Console, iconEX, WT Imperial V5 / WT Imperial / Imperial LCS-mod dark v3,  Realogix, Mydaw, and Echolot (FeedTheCat's mod)

For unrecognized themes, Just the Strip borrows the stock **Default 7** layout and artwork from REAPER's resource folder. When following REAPER's active theme, supported Theme Adjuster changes (for example on Default 7 or Reapertips) update live.

For per-theme layout notes, Theme Adjuster coverage, and what isn't reproduced from each theme's native mixer, see [docs/themes.md](docs/themes.md).

## Development

Want to add support for your theme? See [Adding support for a theme](DEVELOPMENT.md#adding-support-for-a-theme) for the files to change, tests to run and what to include in a PR.

For architecture notes, theme internals, ExtState diagnostic keys, offline tests, and release steps, see [DEVELOPMENT.md](DEVELOPMENT.md).
