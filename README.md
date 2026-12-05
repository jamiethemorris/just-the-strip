# Just the Strip

A theme-aware dockable track and item inspector for REAPER, inspired by Logic's inspector.

There are a number of REAPER inspectors available, but I built this one because I wanted something that looks essentially identical to REAPER's own mixer, the way Logic's does. Rather than trying to parse every possible WALTER script, it reads your active theme's artwork and uses hand-made layouts for REAPER's stock themes and a set of popular community themes.

It runs on REAPER's built-in Lua and `gfx` only. You don't need ReaImGui, SWS, the JS extension, or any extra packages or theme files.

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
- **Use custom FX browser** / **Choose browser action...:** choose your preferred FX-browser action from REAPER's Main Actions list for Add FX, empty FX slots and Replace FX. The choice is remembered even when the option is off. Choosing an action does not run it. REAPER's browser remains the default and the fallback if the chosen action is unavailable or the clicked strip is not the browser's selected-track target. TK FX Browser and Mini retain their automatic show/hide integration when their script action is chosen directly; other actions use track monitoring for placement and replacement, with limited window-state detection.
- **Use script toggle as running/closed (optional):** leave off unless your chosen browser's action reports on/off to mean running/closed. When enabled, an on action is not run again and an observed on-to-off change cancels pending Add/Replace work. It cannot bring a hidden generic browser forward. Without this feedback, another click runs the action again; its own repeat-run behaviour applies.
- **Show last selected track when none is selected:** off by default. When on, deselecting every track keeps the last selected one on screen (drawn as an unselected strip) instead of "Select a track". Its controls still work, but Freeze and the "for selected tracks" slot actions need the track selected in REAPER. It lets go if the track is deleted or you switch project tabs.
- **Escape closes Just the Strip:** off by default so hitting Escape doesn't close the panel by accident.
- **Close Just the Strip:** stops the script (you can also close the window or run the action again).

### Custom browser compatibility

Custom browsers must add FX to the selected track. Select an FX-browser action, not an unrelated command: the Actions list also contains actions that edit projects or control transport, and Just the Strip cannot determine an arbitrary action's purpose. Just the Strip does not change track selection or inspect an action's internal targeting. Pending custom-browser placement/replacement expires after two minutes and is cancelled when the selected target/project changes, the action becomes unavailable, or the browser preference changes. Without usable lifecycle feedback, closing the browser alone cannot cancel it; an unrelated FX added to that track during the pending operation may be treated as the requested FX. Third-party browser compatibility still needs checking in REAPER.

## Item properties

At the top of the inspector (when the window is wide enough for two strips), REAPER's item properties are organized into four collapsible sections:

- **Item properties:** position, length, fades and fade curves, timebase, and mix behavior.
- **Take properties:** take name, start in source, pitch, volume, pan, channel mode, normalize, and take envelopes.
- **Pitch / time properties:** pitch shift and time-stretch settings.
- **Take media source:** source file details and actions.

Click any section header to expand or collapse it. Open/closed choices are remembered.

## Output strip

When the window is wide enough for two strips, a second full strip appears on the right showing where the selected track is routed:

- By default, it shows the **master** track, or the track's **parent folder** if it's inside one.
- Click any **track send** in the send rack to switch the output strip to that destination track. Click the pinned **Master send / Parent send** row at the bottom of the send rack to switch back. A small bar on the left marks which destination is currently shown, and the choice is remembered per track until you close Just the Strip.
- Everything on the output strip works directly on that destination track (fader, pan, mute, FX, sends, automation). It updates automatically when you select a different track or delete the destination.
- Right-click the Master/Parent send row to toggle the master/parent send on or off.
- MIDI and hardware output rows aren't tracks, so clicking them opens REAPER's routing window instead.
- The master strip omits track-only controls (record arm, monitoring, input, record mode, polarity, and its own output row) and shows inserts only in its rack. When wide enough, its meter shows per-channel peaks and loudness.

If you turn off **Show output strip** or narrow the window to a single strip, clicking a send opens the routing window instead.

## Controls

Top to bottom on a track strip:

- **Track name:** double-click to rename the track (works on either strip, except the master). REAPER doesn't give scripts an inline text field, so this opens a small "Rename track" dialog. Leaving it blank resets the track to "Track N".
- **FX rack:** click a plug-in to show or hide its floating window, or click an empty slot to add FX. REAPER's built-in "Add FX" browser always targets the last track clicked in REAPER, so if that's a different track, Just the Strip opens the FX chain instead and tells you. Scroll with the mouse wheel once the rack is full.
  - Modifiers match REAPER's default mixer behavior: **Shift-click** bypasses, **Alt/Option-click** removes, **Cmd/Ctrl-click** opens the FX chain, **Shift+Cmd/Ctrl-click** offlines, and **Alt/Option+Shift-click** bypasses that slot across selected tracks (add **Cmd/Ctrl** for all tracks).
  - Right-click opens Just the Strip's own FX menu, modeled on REAPER's (scripts can't open REAPER's native menu). Copy, Cut, and Paste work between tracks inside Just the Strip using its own clipboard.
- **Send rack:** lists hardware outputs, MIDI hardware output (in cyan), and track sends with display-only level knobs. Click a track send to view its destination in the output strip; click an empty slot to open routing, or right-click it to add a send. **Shift-click** mutes, **Alt/Option-click** removes, and **Alt/Option+Shift-click** mutes across selected tracks (add **Cmd/Ctrl** for all tracks).
- **FX button and bypass light:** opens the FX chain and toggles chain bypass.
- **Pan:** follows the track's current pan mode (single knob for balance, pan + width knobs for stereo pan, two horizontal sliders for dual pan). **Shift-drag** for fine control; double-click to reset.
- **Input and record mode:** click for menus covering audio/MIDI inputs and common record modes (ReaRoute and multichannel inputs aren't listed).
- **Record arm, monitoring, mute, solo, polarity:** click to toggle; monitoring cycles off → on → auto. Just the Strip never starts transport or recording.
- **Routing button:** opens REAPER's routing window. Because REAPER only opens routing for the last-touched track, Just the Strip will let you know if the inspected track isn't the last one you clicked in REAPER.
- **Automation button:** opens the automation-mode menu.
- **Volume fader:** drag the cap or lane using REAPER's own fader curve. **Shift-drag** for fine control; double-click to reset to 0 dB.
- **Meter:** stereo peak meter (+6 to −62 dB) with a held-peak readout at the top. Click the meter to clear the peak hold.

When multiple tracks are selected, Just the Strip follows the first selected regular track. The master can appear in the output strip, but isn't inspected as the main track.

## Themes

By default, Just the Strip follows whatever theme REAPER is using and picks up theme switches within about a second. You can also pin a specific theme with **Load theme...**.

Just the Strip recognizes themes by their mixer layout structure rather than by name, so custom mods and community themes built on REAPER's Default 6 or Default 7 will often work automatically using their own artwork and colors, as long as they keep the same basic strip arrangement.

Supported themes with dedicated layouts:

- **REAPER stock themes:** Default 7 (and compatible derivatives such as White Tie's AntiTheme), Default 6 (and compatible derivatives like Neptune VI and PhaseLab), Default 4.0, Default 3.0
- **Community themes:** Reapertips, TK Theme (Dark/Gray/Bit), CSIX, nvk_THEME, Flat Madness, 80gray, paRt, ReaTools, Horizon, theFRXST 3.three, iconEX, WT Imperial V5 / WT Imperial / Imperial LCS-mod dark v3,  Realogix, Mydaw, and Echolot (FeedTheCat's mod)

For unrecognized themes, Just the Strip borrows the stock **Default 7** layout and artwork from REAPER's resource folder. When following REAPER's active theme, supported Theme Adjuster changes (on Default 7, Reapertips v1.95, and 80gray) update live.

For per-theme layout notes, Theme Adjuster coverage, and what isn't reproduced from each theme's native mixer, see [docs/themes.md](docs/themes.md).

## Development

Want to add support for your theme? See [Adding support for a theme](DEVELOPMENT.md#adding-support-for-a-theme) for the files to change, tests to run and what to include in a PR.

For architecture notes, theme internals, ExtState diagnostic keys, offline tests, and release steps, see [DEVELOPMENT.md](DEVELOPMENT.md).
