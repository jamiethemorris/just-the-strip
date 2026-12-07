-- @description Just the Strip: theme-native track inspector for REAPER
-- @author jamiethemorris
-- @version 0.9.0
-- @provides
--   inspector/app.lua
--   inspector/bitmaps.lua
--   inspector/item_model.lua
--   inspector/item_view.lua
--   inspector/json.lua
--   inspector/notes_editor.lua
--   inspector/notes_store.lua
--   inspector/notes_view.lua
--   inspector/model.lua
--   inspector/startup.lua
--   inspector/theme.lua
--   inspector/unzip.lua
--   inspector/view.lua
-- @link https://github.com/jamiethemorris/just-the-strip
-- Keep the inspector/ directory beside this entrypoint. No extensions required.
local source=debug.getinfo(1,'S').source
assert(source:sub(1,1)=='@','Load Just the Strip from its saved Lua file')
local directory=source:sub(2):match('^(.*[/\\])') or './'
local App=dofile(directory..'inspector/app.lua')
App.new(reaper,gfx,source:sub(2)):run()
