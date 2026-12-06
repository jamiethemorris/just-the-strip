# Synthetic theme contracts

These are test inputs, not themes for use in REAPER and not visual goldens.
The normal `lua tests/run.lua` suite uses them without REAPER, installed themes,
Python, or a GUI. Run from the repository root; Lua 5.3+ and the existing POSIX
file tools (`mkdir`, `unzip`, `cp`, `ln`, `rm`) are the suite prerequisites.
Use a fresh disposable `TMPDIR` for isolated verification and a 120-second suite
timeout. All output and mutated fixtures go below that directory, never here.

## Files and ownership

- `data.lua` is the authoritative, **fixed** contract data. Its final `themes`
  map associates reference filenames with `{script, settings, image-map}` indices.
  Numbered script blocks have a representative filename comment. Shared entries
  avoid repeating identical inputs. Settings contain only relevant numeric
  colours and synthetic LOGFONT records with the observed face name. Image maps
  explicitly state filename, density subfolder and dimensions. Recognition-only
  editions deliberately omit artwork those tests do not exercise; an empty image
  map does not mean the real theme has no artwork. The production asset lookup still decides scale and
  fallback; the fixture does not replace that decision.
- `pngs.bin` contains repository-authored, opaque grey RGB PNGs, each framed by
  big-endian `width`, `height`, `byte-length` uint32 values. Every PNG has IHDR,
  compressed IDAT, IEND and valid CRCs; these are **not** PNG header stubs.
  Shapes/sprite dimensions are represented, not third-party pixels or guides.
- `generate_pngs.py` uses only Python's standard library to regenerate that pool
  from the explicit dimensions in `data.lua`. `python3
  tests/fixtures/themes/generate_pngs.py --check` checks freshness. It never reads
  installed resources or production recognition code. Python is not needed by
  the Lua suite.
- `../../theme_fixtures.lua` assembles disposable `.ReaperTheme` sidecars,
  stored-ZIP archives and the old Reapertips `ui_img` directory from these fixed
  data and PNGs. It has its own small ZIP writer and does not load the production
  theme recognizer or archive reader to prepare their test inputs.

## Provenance and deliberate limits

The reference filenames below identify local, read-only installed resources used
when authoring these contracts against repository base `cd396d3`. PNG dimensions
were read from the reference files' IHDR records. Short technical geometry,
parameter/default, colour and recognition-marker excerpts were selected from
those scripts to state the renderer's existing contracts. No complete theme
script or third-party artwork is included. Macro framing, parameter labels,
archive paths and the grey pixels are synthetic; these snippets are deliberately
not usable WALTER themes. The normal run neither reads installed resources nor
derives expected inputs from the production recognizers. Treat `data.lua` as
reviewed fixture source: do not regenerate it from a changed recognizer to make
a failure pass.

The same 101 test bodies still exercise dimensions, density/fallback, stored and
deflated archive reads/checksums, colour/settings parsing, recognition, rejected
geometry mutations, pan modes, hit boxes, height/width sweeps, clicks/drags,
selection ownership and Item Properties translations. The two multi-theme Freeze
loops now require every named theme to resolve rather than silently omitting one.
As before, `synthetic.lua` does not decode PNG pixels: tests supply explicit pink/
yellow-guide and tone functions where those matter. Grey PNGs cannot establish
installed-artwork validity, guide content, colour fidelity, native rendering,
third-party theme-update compatibility or live REAPER acceptance.

## Studio Graphite Console contract

The added Graphite contract covers the base theme and Amethyst, Cobalt, Ember,
Rose Quartz and Volt archives, plus synthetic archive-pointing sidecars. Their
normal track macro is identical after whitespace/comment normalization; the
master macro differs only in RMS-readout colour/brightness, which the reused
track-style master does not draw. The settings consumed here are shared. The
real archives have different accent artwork, so sharing this neutral-grey image
map is recognition/geometry coverage, not proof of identical appearance.

The short script excerpt fixes normal track/master rectangles, row sizing and
200%-normalized height thresholds. Tests reject altered input, fader, name,
list-row and master geometry, including with lowercase `endmacro`; renamed,
commented and continued/CRLF scripts still resolve. The image map states only the
art used by these checks. `console_mcp_shade` adds one original flat-grey PNG size
through the existing generator; no third-party artwork or complete script is
included. Portable drawing checks cover selected/unselected finish, both display
densities, widths, heights, pan modes and a real synthetic mute write. They do not
establish native master parity or live visual acceptance.

## ReaTools appearance contracts

Classic, Dark and DarkBlack now share the existing neutral-grey ReaTools image
map, including the normal/selected master-name faces (98 × 20 at 200%). Their
settings remain separate. These dimensions were checked read-only against the
installed V2.49.2 archives; the PNG pool still contains only repository-authored
grey pixels. The tests cover script brightness, bounded side art, custom/plain
name fields, independent master selection and narrow/short two-strip button hits
with and without the Item Properties origin. Actual alpha/composited colour is
checked separately with local preview renders, not the synthetic pixel host.

## Explicit installed-resource checks

To run all the Lua assertions with real local inputs instead, set an **absolute
REAPER resource folder** (the parent of `ColorThemes`):

```sh
JTS_TEST_RESOURCE_PATH="/path/to/REAPER" lua tests/run.lua
```

This mode requires the complete reference collection used by those tests,
including the historical/custom filenames; it never skips absent inputs and does
not fall back to synthetic fixtures. Give it a fresh disposable `TMPDIR` too.
Installed inputs are read-only: extraction, mutations, symlinks and caches go to
`TMPDIR/just-the-strip-tests`. No live REAPER API is loaded in either mode.

The separate, optional real-pixel decoder/guide audit accepts an unpacked folder:

```sh
python3 tests/asset_audit.py --theme-dir "/path/to/Reapertips Theme_Custom2"
```

It also honours `JTS_TEST_RESOURCE_PATH` for its default Reapertips folder. This
checks pixels, unlike the synthetic gfx, but is still not a live-host test.

## Reference script identities

The SHA-256 values below identify the reference `rtconfig.txt` after UTF-8 decode
(with replacement for invalid bytes) and UTF-8 re-encoding, before excerpting.
Sidecars may refer to the same script with different colour settings. These
identities are provenance only: the normal suite does not require their sources
and does not hash or match a current installation against them.

| Reference filename | Reference script SHA-256 |
|---|---|
| 80gray v2.2 Classic.ReaperThemeZip | `42fa470c8913450e006a4e56aec00247fa1dc2d2823772ef9d0d3312e07057b9` |
| 80gray v2.2 D3.ReaperThemeZip | `20f31fa4e0ebe46b9df55f8257691638fc0326a943ac5c59df8815c17873cbfa` |
| 80gray v2.2 Everforest Light.ReaperThemeZip | `4a6f0d880f7752b013cf9ae3a8d7aff82b785f46d2c5c21cfdafc10f5f92d57f` |
| 80gray v2.2 MP Classic.ReaperThemeZip | `d8ec7604b1f783e2124d60d358599cb5c6da6fc8c2c1fd22a103647b9ef91333` |
| 80gray v2.2 MP Machine.ReaperThemeZip | `2e25c6b4ec11b8ebbb3dee71d01e7455c783356432c0a9c976981ff78bcf6dd8` |
| 80gray v2.2 MP Octagon.ReaperThemeZip | `bd5db970c0f9d90eb9cd151e501f03b4da829a6337f560841c4cac017bb3e98d` |
| 80gray v2.2 MP Pro.ReaperThemeZip | `74be356f30fca1fb84f4f04166fb81f048c91f1440fb89394d057febf907d85a` |
| 80gray v2.2 MP Ristretto.ReaperThemeZip | `065ec5a8cd7624a4114a9e1d27197db8072a214d37cafec95d9cae602e716fc0` |
| 80gray v2.2 MP Spectrum.ReaperThemeZip | `605e73acbf07050e8bcc0f06ec8a01b4cb1e57b7245670293c96b34ab008e2f4` |
| CSIX-AE-Narrow-dark.ReaperThemeZip | `2108b60999cd4a6d9ad939fa2d7ef5a093e6a87dbe56e61f47db17495be9e864` |
| CSIX-AE-Narrow-light.ReaperThemeZip | `5c141a38f7a5d5b07bec5a4ef80f6ad049a74bff0afbbaed9113443e1d39fbb1` |
| CSIX-AE-Narrow-slate.ReaperThemeZip | `0dd1899a27c012b9794e3ccc73686d15b1ead43abd2cbdf75e360fdad8a0f666` |
| CSIX-BASIC.ReaperThemeZip | `f8a65624f9acbb62f5f56d42a7861c4a9f4973be965aad6656d352c2c9655eb1` |
| CSIX-DM-Onyx.ReaperThemeZip | `e2095bf76f8b5c9638fe7ba670bfde7655ba8f8d0aca634af047fe18d26178d5` |
| CSIX-SX-dark.ReaperThemeZip | `0a5581d5ac04a4c87583a747f7f4c5d4f5b74610d063bceab1e341b01d0232fa` |
| CSIX-SX-light.ReaperThemeZip | `91a45551f2425c4d391b2160cf545dc0623733d82de9ac90ddeadeb6be6033c9` |
| CSIX-SX-loom.ReaperThemeZip | `45fe3b21faa135c8665c14e39954a92ee903a922e1b6580554687457cd45c58c` |
| Default_3.0.ReaperTheme | `4dc84d51b597ac51aa7c896390a17063d30c0af8c441cea47d524db8f8f08dd2` |
| Default_3.0.ReaperThemeZip | `4dc84d51b597ac51aa7c896390a17063d30c0af8c441cea47d524db8f8f08dd2` |
| Default_4.0.ReaperTheme | `638c30ca96f362471615fa10479ca78255bee5073a1aceb0fbf6f4835196d3a4` |
| Default_4.0.ReaperThemeZip | `638c30ca96f362471615fa10479ca78255bee5073a1aceb0fbf6f4835196d3a4` |
| Default_6.0.ReaperThemeZip | `2eed23f6b62c8071ca57aa07b71ac60ce218a01864b4e724ee4ff2780ecd536f` |
| Default_7.0.ReaperThemeZip | `7e3ad2636def9297ffa0c8fe8e79bd5250de6bd398722177df92364db2a96c3e` |
| Default_7.0_LCS_Flat-Anti-Theme.ReaperThemeZip | `b05caabd6e2e8fe67933cb97f527d56abca6bd5d83a938ad0a96ee415926c99a` |
| Default_7.0_WT_TheAntiTheme.ReaperTheme | `8f9f26de563bf11e55f1973b7b5f5d4a71a586d726a3bfea32bc8a298d740fb3` |
| Default_7.0_WT_TheAntiTheme_custom.ReaperTheme | `24d526b1f216c314b28ad15423a1bbb8f8ca12d87d47d3c0626f2b833b4c9116` |
| Default_7_Dark_7.ReaperTheme | `81c3eca27b603685ee6a9d146ff4bd3f5674f0a4b278a1466833182239e8f52b` |
| Echolot_FTC.ReaperTheme | `40cc2e4b0f27b4db123edf914393c18108a39b3f89d86d763072edef0d8df692` |
| Echolot_FTC.ReaperThemeZip | `40cc2e4b0f27b4db123edf914393c18108a39b3f89d86d763072edef0d8df692` |
| Flat Madness CI 5.1.0 Bright.ReaperThemeZip | `07e16d3c9f263aff764578c35ad36f2f4150cb3fb78d2afa106483ca99b830c9` |
| Flat Madness CI 5.1.0 Dark.ReaperThemeZip | `742da46cce91ab10fcbef8fa36647be3ab21e177db3db295250aa71ff6c84bd4` |
| Flat Madness SI 5.1.0 Bright.ReaperThemeZip | `b980146b3f507c3e1cf54f3448735664579afbd95647f3cb673efd593fb37c19` |
| Flat Madness SI 5.1.0 Dark.ReaperThemeZip | `cfc9b099020b265c1dfcb974711f369e8ba33f6b75e138ec83546d5b2d9c219c` |
| Horizon_Dark_Theme.ReaperTheme | `4cd9ae36e0e978459279a4af881bc949fdcf0dae951cca1cdcf1632673bb5bd9` |
| Horizon_Dark_Theme.ReaperThemeZip | `4cd9ae36e0e978459279a4af881bc949fdcf0dae951cca1cdcf1632673bb5bd9` |
| Horizon_Theme.ReaperThemeZip | `bc4f06de3171df18cd053b21916aeeb8b6c981b050565b11c71ba93c16d55f69` |
| Imperial_LCS-mod-dark_v3.ReaperTheme | `b7f064d4d657316d31cb54708f70c113c1c9ed65bec3ef1a22aada734f889d42` |
| Imperial_LCS-mod-dark_v3.ReaperThemeZip | `b7f064d4d657316d31cb54708f70c113c1c9ed65bec3ef1a22aada734f889d42` |
| Instrument_6_MTL.ReaperThemeZip | `3ceb37edc89a11f24bee8de3c5407b8cbfd3ea9d3a0910deafa5698bea62d954` |
| LCS_Flat-7.ReaperThemeZip | `ef2dd30fc201e7703cc831a616632734f0c949d0bafe59eb960aeb6a6bd32035` |
| MK_Colored_Stripes_v5.3.ReaperThemeZip | `0d52fc6fa76480a2eaff59fc488cf78913d9e4149d92954a2625ebf3c766632b` |
| Mydaw.ReaperThemeZip | `8999ba122d237e62620350c6848b85f91ea12d29a6da21e231c47e4108a01b8d` |
| Neptune VI.ReaperThemeZip | `94e3d0a49f949110d8ae068c962fc7507a3da81749d2c3342434ba102e861041` |
| Neptune VI_JMod.ReaperTheme | `94e3d0a49f949110d8ae068c962fc7507a3da81749d2c3342434ba102e861041` |
| ReaTools Classic V2.49.2.ReaperTheme | `55e214ccc55b394b7f7ebb4f08d955d8ec87e58923d8ca38b510e25ec7c14be1` |
| ReaTools Classic V2.49.2.ReaperThemeZip | `55e214ccc55b394b7f7ebb4f08d955d8ec87e58923d8ca38b510e25ec7c14be1` |
| ReaTools Dark V2.49.2.ReaperTheme | `cbfa5460fa2e1ba0cfc155e0b5cbfb3796ce8cb9e87f41186e4e9a0161fad6a6` |
| ReaTools Dark V2.49.2.ReaperThemeZip | `cbfa5460fa2e1ba0cfc155e0b5cbfb3796ce8cb9e87f41186e4e9a0161fad6a6` |
| ReaTools DarkBlack V2.49.2.ReaperTheme | `57842f9bf0b40715cece7a3c17385975f3a0f2743760694e0c8eeb642e957b7c` |
| ReaTools DarkBlack V2.49.2.ReaperThemeZip | `57842f9bf0b40715cece7a3c17385975f3a0f2743760694e0c8eeb642e957b7c` |
| Realogix.ReaperTheme | `1da8469159cb658196064198408b6830a1fc851ded706c6e8463d79bb428e59f` |
| Realogix.ReaperThemeZip | `1da8469159cb658196064198408b6830a1fc851ded706c6e8463d79bb428e59f` |
| Reapertips Theme – Light.ReaperThemeZip | `d95806d9e78e858ef7484dd61713763abfff67f91eb9ffc31551116cdc08b65f` |
| Reapertips Theme.ReaperThemeZip | `80790cd4031fff0d6d80606f8cf8d0b7897093d2f7883afacf44b2dc9b67569f` |
| Reapertips Theme_Custom2.ReaperTheme | `adc35347e25e2b1df0dd9b6edd1b4d7f82984f0e8ee788b781e5eb47a92ac792` |
| TK Theme Bit.ReaperTheme | `7528a5ae240c663c21a65ba4a9c285f0f50b28c776e35f1891933656656ec4d6` |
| TK Theme Bit.ReaperThemeZip | `7528a5ae240c663c21a65ba4a9c285f0f50b28c776e35f1891933656656ec4d6` |
| TK Theme Dark.ReaperTheme | `c39a5adbe53a9443a655dad0267130fa9d94458c9155b8567af28314c3e01e9e` |
| TK Theme Dark.ReaperThemeZip | `c39a5adbe53a9443a655dad0267130fa9d94458c9155b8567af28314c3e01e9e` |
| TK Theme Light.ReaperTheme | `3b89ce8a0e7114b37ce18479ff0f41459e51c5b1882278e8eebb8253fb75cf74` |
| TK Theme Light.ReaperThemeZip | `3b89ce8a0e7114b37ce18479ff0f41459e51c5b1882278e8eebb8253fb75cf74` |
| WT_Imperial.ReaperTheme | `2772f33a7d9e91fc03097733b037c79b8c35d8150b113483f8f0a55dc6e6572b` |
| WT_Imperial.ReaperThemeZip | `2772f33a7d9e91fc03097733b037c79b8c35d8150b113483f8f0a55dc6e6572b` |
| WT_Imperial_V5_WIPsnapshot_build.ReaperTheme | `136e23012ec5811604820263f2663b1a345d57b5db1d5ac4b29fe84754218da1` |
| WT_Imperial_V5_WIPsnapshot_build.ReaperThemeZip | `136e23012ec5811604820263f2663b1a345d57b5db1d5ac4b29fe84754218da1` |
| iconEX Dark.ReaperTheme | `3f176390880fffae3d01fa578b4ca7cdca7d7de404a671d9f518266185bbd4fb` |
| iconEX Dark.ReaperThemeZip | `3f176390880fffae3d01fa578b4ca7cdca7d7de404a671d9f518266185bbd4fb` |
| iconEX Hybrid.ReaperThemeZip | `210ce112516f31d50391576f851180ebfb58fd0aad6a7d8542237cfe42fcefec` |
| iconEX Light.ReaperThemeZip | `31757a0188e5cc3b16e0f95d7d74fa6f52de85c9ef87cc81db48279384f5a68a` |
| nvk_THEME_Dark.ReaperTheme | `d7b1c7cb206e7073be7314c2582d3ea7877621788ad38394bf3aaa8af08a266c` |
| nvk_THEME_Dark.ReaperThemeZip | `d7b1c7cb206e7073be7314c2582d3ea7877621788ad38394bf3aaa8af08a266c` |
| nvk_THEME_Light.ReaperTheme | `d7b1c7cb206e7073be7314c2582d3ea7877621788ad38394bf3aaa8af08a266c` |
| nvk_THEME_Light.ReaperThemeZip | `d7b1c7cb206e7073be7314c2582d3ea7877621788ad38394bf3aaa8af08a266c` |
| paRt - Dark.ReaperTheme | `4368b704a82aed6dea42285beb7d279df65f0add831b3a881d94d87b10d38dcf` |
| paRt - Dark.ReaperThemeZip | `4368b704a82aed6dea42285beb7d279df65f0add831b3a881d94d87b10d38dcf` |
| paRt - Dimmed.ReaperThemeZip | `80ba3783119614cca0058a24b47c64552badea77ffb53f5c8113cd78f4617f03` |
| paRt - Light.ReaperThemeZip | `67fe2ad2793ea187bc43df2729df13687a4c61e3db9eab381a84aba717dd47d6` |
| phaselab-theme-2.0-colored.ReaperThemeZip | `cee63f5982edae5340fc22ed19b0d1bdcd77859b2ffb3861a2ff08c9986553de` |
| phaselab-theme-2.0-uncolored.ReaperThemeZip | `cee63f5982edae5340fc22ed19b0d1bdcd77859b2ffb3861a2ff08c9986553de` |
| phaselab-theme-uncoloredTCP_1.3.zip | `3353c075911ec3216a8ca343d178f040b3f4bf047d8d3b8acc834e6f2ee800d1` |
| phaselab-theme-uncoloredTCP_1.3_Custom.ReaperTheme | `b94345676e52c19f5d49ffba276c41a377d7baf7af282e31078a02cc2c4a6723` |
| reARK_6.73.ReaperThemeZip | `cd16dc71b7c4062898d4b2ecaf4fdef88c553533b1a05aa065c5b6a633ded25c` |
| theFRXST 3.three.ReaperThemeZip | `225f42823ac4ec9f154d077812afcc16f1975c5f94b06f067818273885538c18` |
