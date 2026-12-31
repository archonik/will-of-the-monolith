-- Usage: luajit test/check.lua (from the repo root)
-- Runs wotm_recipes.script against a stubbed workshop. Outside the quest the workshop must be exactly GAMMA's:
-- the recipes are a quest reward, and a leftover or reordered entry would show in every player's game.
local function read(path) local f = assert(io.open(path)); local s = f:read("*a"); f:close(); return s end

local info = {}
local UI = {}
function UI:ListRecipes() self.listed = (self.listed or 0) + 1 end

local env = setmetatable({
  has_alife_info = function(i) return info[i] or false end,
  ui_workshop = {UIWorkshopCraft = UI},
  -- as in G.A.M.M.A. Arti Recipes Overhaul: only 6, 8 or 10 fields (2 to 4 ingredients), others are dropped silently
  workshop_autoinject = {add_recipe = function(recipes, tab, t, ach, sec)
    if #t ~= 6 and #t ~= 8 and #t ~= 10 then return end
    local r = {sec = sec, tool = tonumber(t[1]), rsp = t[2]}
    for i = 3, #t, 2 do r[(i - 1) / 2] = {t[i], t[i + 1] > 4 and t[i + 1] - ach or t[i + 1]} end
    table.insert(recipes[tab], r)
  end},
}, {__index = _G})
local chunk = assert(loadfile("00 - Base/gamedata/scripts/wotm_recipes.script"))
setfenv(chunk, env)
chunk()
env.on_game_start()

local ui = setmetatable({recipes = {{{sec = "a"}, {sec = "b"}, {sec = "c"}}, {{sec = "d"}}}}, {__index = UI})
local function shown()
  ui:ListRecipes()
  local s = {}
  for i, r in ipairs(ui.recipes[1]) do s[i] = r.sec end
  assert(#ui.recipes[2] == 1, "other tabs untouched")
  return table.concat(s, " ")
end
local TECH, ART, REG = "wotm_regenerator_technical", "wotm_regenerator_artifact", "wotm_regenerator"

assert(shown() == "a b c", "nothing of ours before the quest")
assert(ui.listed == 1, "GAMMA's own ListRecipes still runs")
info.wotm_regenerator_active = true
assert(shown() == "a b c", "the quest alone teaches nothing")
info.wotm_plans_done = true
local all = table.concat({"a b c", TECH, ART, REG}, " ")
assert(shown() == all, "handing in the plans teaches all three recipes at once")
assert(shown() == all, "reopening the workshop adds nothing twice")

-- The amounts the design fixes; the achievement that saves one part elsewhere must not change them.
local want = {
  [TECH] = "prt_i_capacitors 10 prt_i_copper 5 prt_i_scrap 25 batteries_exo 2",
  [ART] = "af_dummy_battery 1 mutant_part_heart_bloodsucker 5 mutant_part_heart_chimera 2 mutant_part_brain_burer 3",
  [REG] = TECH .. " 1 " .. ART .. " 1",
}
local items, texts = read("00 - Base/gamedata/configs/items/items/items_wotm.ltx"), read("00 - Base/gamedata/configs/text/eng/st_wotm_items.xml")
for _, r in ipairs(ui.recipes[1]) do
  if want[r.sec] then
    local s = {}
    for i, c in ipairs(r) do s[i] = c[1] .. " " .. c[2] end
    assert(table.concat(s, " ") == want[r.sec], r.sec .. " ingredients")
    assert(r.tool == (r.sec == ART and 6 or 2), r.sec .. ": an artifact is fused in the melter, the rest needs Advanced Tools")
    assert(r.rsp == "recipe_advanced_0", r.sec .. " needs no recipe book")
  end
end

info.wotm_regenerator_active = nil
assert(shown() == "a b c", "gone when the quest ends, in GAMMA's order, though the Vessel has the plans")

-- Every result, both plans, the cases of quests 3 and 4 and the dead drop's documents exist as quest items with its texts. With an i_arty kind the Technical
-- Part would eat its ingredients and give nothing: the workshop creates artefacts only from artefact ingredients.
want.wotm_plans_technical, want.wotm_plans_artifact = true, true
want.wotm_lab_data, want.wotm_convoy_uniform, want.wotm_convoy_armor, want.wotm_documents = true, true, true, true
for sec in pairs(want) do
  local body = (items .. "\n["):match("%[" .. sec .. "%]:tch_quest(\n.-)\n%[")
  assert(body, sec .. " is a tch_quest item")
  assert(not body:find("kind"), sec .. " keeps the i_quest kind")
  assert(body:find("\nquest_item%s*= true"), sec .. " cannot be sold")
  assert(not body:find("\nuse1_"), sec .. " has no action, it is only carried")
  for _, field in ipairs({"inv_name", "inv_name_short", "description"}) do
    local key = body:match("\n" .. field .. "%s*= (st_wotm[%w_]+)")
    assert(key, sec .. " has its own " .. field)
    assert(texts:match('id="' .. key .. '">%s*<text>[^<]'), key .. " has a text")
  end
end

-- Every icon of ours lies inside our own sheet.
local dds = read("00 - Base/gamedata/textures/ui/ui_wotm.dds")
local function u32(o) local a, b, c, d = dds:byte(o + 1, o + 4); return a + b * 256 + c * 65536 + d * 16777216 end
local height, width, icons = u32(12), u32(16), 0
for body in items:gmatch("%b[]:tch_quest(\n[^%[]+)") do
  if body:find("\nicons_texture%s*= ui\\ui_wotm\n") then
    local function grid(k) return tonumber(body:match("\ninv_grid_" .. k .. "%s*= (%d+)") or 1) * 50 end
    assert(grid("x") + grid("width") <= width and grid("y") + grid("height") <= height, "an icon is off the sheet")
    icons = icons + 1
  end
end
assert(icons == 3, "the prototype and its two parts have their own icons")

-- Marking a spot: one line has to hold all a quest needs to place somebody there, and be on disk before the game can crash
local line, on_disk, told
local at = function(x, y, z) return function() return {x = x, y = y, z = z} end end
local marker = setmetatable({printf = function(f, ...) line = f:format(...) end, flush = function() on_disk = line end,
  level = {name = function() return "zaton" end}, actor_menu = {set_msg = function(_, s) told = s end},
  db = {actor = {position = at(1, 2, 3), direction = at(0, 9, -1), level_vertex_id = function() return 40 end, game_vertex_id = function() return 50 end}}}, {__index = _G})
setfenv(assert(loadfile("00 - Base/gamedata/scripts/wotm.script")), marker)()
marker.mark("burer1")
assert(on_disk == "WOTM burer1 zaton pos 1,2,3 dir 0,-1 lv 40 gv 50" and told == "Marked burer1")

-- The game ignores a wrong item section without a word, and the player would search for the item
local got = {}
marker.ini_sys = {section_exist = function(_, sec) return sec == "medkit" end}
marker.alife_create_item = function(sec, to) assert(sec == "medkit" and to == marker.db.actor); got[#got + 1] = sec end
marker.give("medkit", 3); marker.give("medkit")
assert(#got == 4, "as many as asked for, one without a number")
marker.give("medkti")
assert(#got == 4 and told:find("medkti"), "says what it doesn't know")

-- Finding a squad: also on another level, where only the game's list of everybody knows it, and a distance would mean nothing
local there = "zaton"
local squad = {m_game_vertex_id = 7, position = {x = 1.5, y = 2.5, z = 43.5, distance_to = function() return 40.7 end},
  clsid = function() return "squad" end, npc_count = function() return 3 end}
marker.get_story_se_object = function(sid) return sid == "hunters" and squad or nil end
marker.alife = function() return {level_name = function(_, id) assert(id == 70); return there end} end
marker.game_graph = function() return {vertex = function(_, gv) return {level_id = function() return gv * 10 end} end} end
marker.clsid = {online_offline_group_s = "squad"}
marker.where("hunters")
assert(told == "hunters: zaton 1,2,43, 40 m away, 3 alive" and on_disk == "WOTM " .. told, told)
there = "jupiter"; marker.where("hunters")
assert(told == "hunters: jupiter 1,2,43, 3 alive", told)
marker.where("nobody")
assert(told == "nobody is not in the Zone")

-- players also get GitHub's "Source code" zip, which only installs when the repo has the folders the installer asks for
local folders = 0
for source in read("fomod/ModuleConfig.xml"):gmatch('<folder source="([^"]+)"') do
  assert(io.open((source:gsub("\\", "/")))):close()
  folders = folders + 1
end
assert(folders == 2, "the mod and the GOAT patch")

print("ok")
