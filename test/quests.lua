-- Usage: luajit test/quests.lua (from the repo root)
-- Plays quests 0 and 1 against a stubbed game: Charon calls the Prophet once, for a story-mode Monolith only, and
-- meeting him ends quest 0; in quest 1 the player finds two plans and brings the Prophet a prototype. The game skips a misspelled name silently, so every name is followed to its file.
local function read(path) local f = assert(io.open("gamedata/" .. path)); local s = f:read("*a"); f:close(); return s end

local info, story, faction, spawned, tasks = {}, true, "monolith", {}, {}
local env = setmetatable({
  IsStoryMode = function() return story end,
  get_actor_true_community = function() return faction end,
  give_info = function(i) info[i] = true end,
  vector = function() return {set = function(_, x, y, z) return x .. "," .. y .. "," .. z end} end,
  alife_create = function(sec, pos) table.insert(spawned, sec .. "@" .. pos) end,
  get_story_object_id = function(sid) return sid end,
  task_manager = {get_task_manager = function() return {give_task = function(_, id, giver) table.insert(tasks, id .. "<" .. giver) end} end},
  has_alife_info = function(i) return info[i] or false end,
  RegisterScriptCallback = function() end, task_functor = {}, task_status_functor = {},
  grok_bo = {invincible_npcs_sections = {}},
}, {__index = _G})
local chunk = assert(loadfile("gamedata/scripts/wotm_quests.script"))
setfenv(chunk, env)()
env.on_game_start()

local dialogs, texts = read("configs/gameplay/dialogs_wotm.xml"), read("configs/text/eng/st_wotm_quests.xml") .. read("configs/text/eng/st_wotm_items.xml")
local function has_text(key) assert(texts:match('id="' .. key .. '">%s*<text>[^<]'), key .. " has a text") end
local function offered(id)
  local d = assert(dialogs:match('<dialog id="' .. id .. '">(.-)</dialog>'), id .. " exists")
  for i in d:gmatch("<has_info>([%w_]+)") do if not info[i] then return false end end
  for i in d:gmatch("<dont_has_info>([%w_]+)") do if info[i] then return false end end
  for f in d:gmatch("<precondition>wotm_quests%.([%w_]+)") do if not env[f]() then return false end end
  return d
end
local function talk(id)
  local d, n = assert(offered(id), id .. " is offered"), "0"
  while n do
    local phrase = assert(d:match('<phrase id="' .. n .. '">(.-)</phrase>'), id .. " phrase " .. n)
    has_text(phrase:match("<text>([%w_]+)"))
    for f in phrase:gmatch("<action>wotm_quests%.([%w_]+)") do env[f]() end
    for i in phrase:gmatch("<give_info>([%w_]+)") do info[i] = true end
    n = phrase:match("<next>(%d+)")
  end
end

story = false
assert(not offered("wotm_charon_seek"), "story mode only")
story, faction = true, "stalker"
assert(not offered("wotm_charon_seek"), "Monolith only")
faction = "monolith"
assert(not offered("wotm_prophet_meet"), "the Prophet waits until Charon has sent the player")

talk("wotm_charon_seek")
assert(#spawned == 1 and spawned[1] == "wotm_prophet@-17.2063,0.1437,203.5494", "the Prophet stands in the Palace of Culture")
assert(tasks[1] == "wotm_seek_the_prophet<lider_monolith_haron", "Charon gives the quest")
assert(not offered("wotm_charon_seek"), "a second talk would spawn a second Prophet")

local task = read("configs/misc/task/tm_wotm.ltx")
assert(task:match("%[wotm_seek_the_prophet%]([^%[]+)"):find("\nstoryline = true\n"), "a yellow story quest")
assert(task:find("\ntarget = wotm_prophet\n"), "the marker leads to the Prophet")
has_text(task:match("\ntitle = ([%w_]+)"))
has_text(task:match("\ndescr = ([%w_]+)"))
local done = task:match("\ncondlist_0 = {%+([%w_]+)} complete")
assert(done and not info[done], "still open before the meeting")

talk("wotm_prophet_meet")
assert(info[done], "the meeting completes the quest")
assert(not offered("wotm_prophet_meet"), "he introduces himself once")

-- He gives every later main quest, so he must exist, be found by the marker and stay alive.
local npc = read("configs/misc/squad_descr/squad_descr_wotm.ltx")
assert(npc:find("[wotm_prophet]:stalker", 1, true) and npc:find("\nstory_id = wotm_prophet\n"), "the marker finds him")
assert(npc:find("custom_data = scripts\\wotm_prophet.ltx", 1, true), "he has his own behaviour")
local logic = read("configs/scripts/wotm_prophet.ltx")
assert(logic:find("\ninvulnerable = true\n") and env.grok_bo.invincible_npcs_sections.wotm_prophet, "nobody can kill him")
assert(logic:find("pos:-17.2063,0.1437,203.5494 ", 1, true), "he stays where he spawns")
local profile, char = read("configs/gameplay/npc_profile_wotm.xml"), read("configs/gameplay/character_desc_wotm.xml")
assert(npc:find("\ncharacter_profile = wotm_prophet\n") and profile:find('<character id="wotm_prophet">', 1, true), "profile")
assert(profile:find("<specific_character>wotm_prophet<", 1, true) and char:find('<specific_character id="wotm_prophet"', 1, true), "character")
assert(char:find("<actor_dialog>wotm_prophet_meet<", 1, true), "the Prophet has his dialogue")
assert(char:find("<actor_dialog>actor_break_dialog<", 1, true), "the player can end the conversation")
has_text(char:match("<name>([%w_]+)"))
has_text(char:match("<bio>([%w_]+)"))
local sys = read("configs/mod_system_wotm.ltx")
for _, f in ipairs({"dialogs_wotm", "npc_profile_wotm", "character_desc_wotm"}) do assert(sys:find("= " .. f .. "\n"), f .. " is loaded") end

-- Quest 1: The Regenerator. Its spots are on Jupiter, and level vertices of another level would be wrong.
local squads, released, item_at, given, money = {}, {}, {}, {}, 0
local ini, inv, level_name, actor_pos = read("configs/misc/squad_descr/squad_descr_wotm.ltx"), {}, "pripyat", nil
local function field(sec, key) return ini:match("%[" .. sec .. "%][^%[]-\n" .. key .. " = ([^\n]+)") end
local function vec(x, y, z)
  return {x = x, y = y, z = z, distance_to = function(a, b) return math.sqrt((a.x-b.x)^2 + (a.y-b.y)^2 + (a.z-b.z)^2) end}
end
local callbacks = {}
local next_id = 100
env.vector = function() return {set = function(_, x, y, z) return vec(x, y, z) end, setHP = function(_, h) return h end} end
local spots = {}
env.level = {
  map_has_object_spot = function(id, spot) assert(spot == "storyline_task_location", "yellow"); return spots[id] or 0 end,
  map_add_object_spot = function(id, _, hint) has_text(hint); spots[id] = (spots[id] or 0) + 1 end,
  map_remove_object_spot = function(id) spots[id] = spots[id] - 1 end,
  name = function() return level_name end, vertex_in_direction = function(v, h) return v .. "+" .. h end, vertex_position = function(v) return v end}
env.alife_create = function(sec, pos, lvid, gvid)
  assert(level_name == "jupiter" and lvid and gvid, sec .. " is placed on Jupiter")
  if not field(sec, "faction") then item_at[sec] = pos; return end
  next_id = next_id + 1
  local squad = {id = next_id, pos = pos, lvid = lvid, npcs = {}, at = {}, section_name = function() return sec end}
  function squad:add_new_member_forced(npc, _, v) table.insert(self.npcs, {object = {section = npc, team = 0, squad = 0}}); table.insert(self.at, v) end
  function squad:squad_members() local i = 0; return function() i = i + 1; return self.npcs[i] end end
  assert(not squads[sec], sec .. " comes once")
  squads[sec] = squad
  return squad
end
env.ini_sys = {r_string_ex = function(_, sec, key) return field(sec, key) end}
env.parse_names = function(s) local t = {}; for n in s:gmatch("[%w_]+") do t[#t + 1] = n end; return t end
env.change_team_squad_group = function(o, _, _, group) o.group = group end
env.disable_info = function(i) info[i] = nil end
env.get_story_se_item = function(sec) assert(item_at[sec], sec .. " exists"); return {id = sec} end
env.SIMBOARD = {smarts_by_names = {jup_b219 = {id = "factory"}}}
env.alife_object = function(id) for _, s in pairs(squads) do if s.id == id then return s end end end
env.dialogs = {relocate_money = function(_, n, dir) assert(dir == "in"); money = money + n end}
env.alife_create_item = function(sec, owner) assert(owner == env.db.actor); given[#given + 1] = sec end
env.news_manager = {relocate_item = function() end}
env.alife_release = function(o) released[o:section()] = true end
env.RegisterScriptCallback = function(name, f) callbacks[name] = f end
local events, kept = {}, {}
env.CreateTimeEvent = function(_, act, _, f) events[act] = f end
env.ResetTimeEvent = function(_, act) assert(events[act], act .. " goes on") end
env.release_item_manager = {unmark_item = function(id) kept[id] = true end}
local function item(sec) return {section = function() return sec end} end
env.db = {actor = {
  object = function(_, sec) return inv[sec] end,
  position = function() return actor_pos end,
  iterate_inventory = function(_, f, owner) for _, o in pairs(inv) do f(owner, o) end end,
}}
setfenv(chunk, env)()
env.on_game_start()

faction = "stalker"
assert(not offered("wotm_prophet_plans"), "the Prophet has work for the Monolith only")
faction, info.wotm_prophet_met = "monolith", nil
assert(not offered("wotm_prophet_plans"), "quest 0 comes first")
info.wotm_prophet_met = true
assert(not offered("wotm_prophet_deliver"), "nothing to hand over yet")
talk("wotm_prophet_plans")
assert(info.wotm_regenerator_active, "the recipes are switched on")
assert(tasks[2] == "wotm_plans_quest<wotm_prophet" and next(item_at) == nil and #given == 0, "the Prophet gives the quest and no items")
assert(not offered("wotm_prophet_plans"), "once")

local quest, quest_done
local function open(sec)
  quest = assert(task:match("%[" .. sec .. "%]([^%[]+)"), sec .. " exists")
  assert(quest:find("\nstoryline = true\n"), "a yellow story quest")
  has_text(quest:match("\ntitle = ([%w_]+)"))
  quest_done = quest:match("\ncondlist_0 = {%+([%w_]+)} complete")
end
open("wotm_plans_quest")
local step = assert(env.task_status_functor[quest:match("\nstatus_functor = ([%w_]+)")], "the steps run")
local target = assert(env.task_functor[quest:match("\ntarget_functor = ([%w_]+)")], "the marker follows the steps")
local function pick(key) -- the first entry of the condlist whose conditions hold, like the game
  for entry in (quest:match("\n" .. key .. " = ([^\n]+)") .. ","):gmatch("%s*([^,]+),") do
    local conds, value = entry:match("^{(.-)}%s*([%w_]+)$")
    local ok = true
    for c in (conds or ""):gmatch("%S+") do
      local info_name, item_name = c:match("^%+([%w_]+)$"), c:match("^=actor_has_item%(([%w_]+)%)$")
      assert(info_name or item_name, "unknown condition " .. c)
      ok = ok and (info_name and info[info_name] or item_name and inv[item_name])
    end
    if ok then return value or entry end
  end
end
local function text() local t = pick("descr"); has_text(t); return t end

step()
assert(not next(squads) and target() == "factory", "nothing happens before Jupiter, the marker leads to the factory")
level_name, actor_pos = "jupiter", vec(467, 27.7, -161) -- where the player arrives from Pripyat
step() step() step()
assert(squads.wotm_ecolog_squad and #squads.wotm_ecolog_squad.npcs == 8, "8 ecologists wait first")
assert(not squads.wotm_snork_1 and not squads.wotm_unisg_squad, "ecologists, then mutants, then UNISG")
assert(item_at.wotm_plans_technical and item_at.wotm_plans_artifact, "both plans lie in the factory")
assert(target() == "wotm_plans_technical" and text() == "st_wotm_plans_quest_search", "search for them")
assert(spots.wotm_plans_technical == 1 and spots.wotm_plans_artifact == 1, "both plans are on the map, whichever the player reaches first")

actor_pos = vec(443.4, 26.5, -256.3)
step()
assert(not squads.wotm_snork_1, "no mutants while the player fights at the ecologists' spot")
actor_pos = vec(359.5, 27.5, -320.9)
step() step()
local groups = {}
for _, sec in ipairs({"wotm_bloodsucker_1", "wotm_bloodsucker_2", "wotm_snork_1", "wotm_snork_2", "wotm_snork_3", "wotm_snork_4"}) do
  local s = assert(squads[sec], sec .. " waits inside")
  local kind = sec:match("wotm_(%a+)_")
  assert(#s.npcs == 2, sec .. ": two at every mark")
  for _, m in ipairs(s.npcs) do assert(m.object.section:find(kind, 1, true) == 1, sec .. " is a " .. kind) end
  assert(not groups[s.npcs[1].object.group], "each keeps to its own room")
  groups[s.npcs[1].object.group] = true
  local home
  callbacks.monster_on_net_spawn({set_home = function(_, v, near, far) home = v; assert(near < far and far <= 50, "it does not come out of the factory") end}, {group_id = s.id})
  assert(home == s.lvid, sec .. " stays around its mark")
end
callbacks.monster_on_net_spawn({set_home = function() error("not ours") end}, {group_id = 65535})
callbacks.monster_on_net_spawn({set_home = function() error("not ours") end}, {group_id = 5})

inv.wotm_plans_technical = item("wotm_plans_technical")
step() step()
assert(spots.wotm_plans_technical == 0 and spots.wotm_plans_artifact == 1, "a plan in the backpack is off the map")
inv.wotm_plans_technical, level_name = nil, "pripyat"
step()
assert(spots.wotm_plans_technical == 1, "a plan dropped on another level is back on the map")
inv.wotm_plans_technical, level_name = item("wotm_plans_technical"), "jupiter"
step()
for id, sec in pairs({[7] = "wotm_plans_technical", [8] = "bread"}) do
  callbacks.actor_on_item_drop({section = function() return sec end, id = function() return id end})
end
assert(events[7]() == true and kept[7] and not events[8], "the game never cleans up a dropped plan, which exists once; other items are not ours")
assert(target() == "wotm_plans_artifact" and not squads.wotm_unisg_squad, "one plan is not enough")
inv.wotm_plans_technical, info.wotm_plans_technical = nil, true -- read before the second one is found
item_at.wotm_plans_technical = nil
step()
assert(spots.wotm_plans_technical == 0, "a read plan stays off the map")
inv.wotm_plans_artifact = item("wotm_plans_artifact")
step() step()
assert(squads.wotm_unisg_squad and #squads.wotm_unisg_squad.npcs == 4, "then 4 UNISG block the exit")
assert(target() == nil and text() == "st_wotm_plans_quest_read", "now read them")
assert(not offered("wotm_prophet_plans_read"), "picking them up is not enough")
inv.wotm_plans_artifact, info.wotm_plans_artifact, info.wotm_plans_technical = nil, true, nil
assert(not offered("wotm_prophet_plans_read") and text() == "st_wotm_plans_quest_read", "nor is reading either one alone")
info.wotm_plans_technical = true
assert(target() == "wotm_prophet" and text() == "st_wotm_plans_quest_return", "back to the Prophet")
inv.wotm_regenerator = item("wotm_regenerator")
assert(not offered("wotm_prophet_deliver"), "part 1 closes before the prototype is accepted")
inv.wotm_regenerator = nil
assert(not info[quest_done], "still open")
talk("wotm_prophet_plans_read")
assert(info[quest_done] and money == 30000 and table.concat(given, " ") == "itm_artefactskit wotm_plans_assembly", "30,000 RU, the melter for the Battery and the third plans")
assert(not offered("wotm_prophet_plans_read"), "paid once")
assert(info.wotm_regenerator_active, "the recipes stay for part 2")

assert(tasks[3] == "wotm_regenerator_quest<wotm_prophet", "part 2 follows at once")
open("wotm_regenerator_quest")
inv.wotm_plans_artifact = item("wotm_plans_artifact") -- a spare
assert(pick("target") == nil and text() == "st_wotm_regenerator_quest_craft", "now build it")
assert(not offered("wotm_prophet_deliver"), "nothing to hand over yet")

inv.wotm_regenerator, inv.wotm_regenerator_technical, inv.bread = item("wotm_regenerator"), item("wotm_regenerator_technical"), item("bread")
assert(pick("target") == "wotm_prophet" and text() == "st_wotm_regenerator_quest_deliver", "back to the Prophet")
assert(not info[quest_done], "still open")
talk("wotm_prophet_deliver")
assert(info[quest_done] and not info.wotm_regenerator_active, "the quest ends and the recipes go")
assert(money == 50000 and #given == 3 and given[3] == "helm_metro", "20,000 RU more and the Apocalypse helmet")
assert(released.wotm_regenerator and released.wotm_regenerator_technical and released.wotm_plans_artifact and not released.bread, "he takes the quest items only")
assert(not offered("wotm_prophet_deliver") and not offered("wotm_prophet_plans"), "once")

-- Leaving the Monolith fails whatever quest is open, and there is no way back in.
local first = env.task_status_functor[task:match("%[wotm_seek_the_prophet%][^%[]-\nstatus_functor = ([%w_]+)")]
assert(step() == nil and first() == nil, "a Monolith keeps his quests")
assert(quest:match("\nstatus_functor = ([%w_]+)") == "wotm_monolith_only", "part 2 fails the same way")
info, released, faction = {wotm_prophet_called = true, wotm_prophet_met = true, wotm_regenerator_active = true}, {}, "stalker"
inv.wotm_plans_artifact = item("wotm_plans_artifact")
assert(first() == "fail", "quest 0 fails")
info.wotm_left_monolith, info.wotm_regenerator_active, info.wotm_factory_ready, released = nil, true, true, {}
item_at.wotm_plans_technical, item_at.wotm_plans_artifact, spots.wotm_plans_technical = "a table", "a table", 1
level_name = "pripyat"
assert(step() == "fail", "quest 1 fails, on any level")
assert(spots.wotm_plans_technical == 0, "a failed quest leaves no marker")
assert(not info.wotm_regenerator_active and released.wotm_plans_artifact, "no recipes and no items left behind")
faction, info.wotm_prophet_called, info.wotm_prophet_met = "monolith", nil, nil
assert(not offered("wotm_charon_seek"), "no second chance from Charon")
info.wotm_prophet_called = true
assert(not offered("wotm_prophet_meet"), "nor from the Prophet")
info.wotm_prophet_met = true
assert(not offered("wotm_prophet_plans"), "nor for quest 1")
callbacks.on_game_load()
local watch = events.wotm_watch_faction
info, faction = {}, "stalker"
assert(watch() == false and not info.wotm_left_monolith, "the quest line has not begun")
info, faction = {wotm_prophet_called = true, wotm_prophet_met = true}, "monolith"
assert(watch() == false and offered("wotm_prophet_plans"), "a Monolith between two quests goes on")
faction = "stalker"
watch()
faction = "monolith"
assert(not offered("wotm_prophet_plans"), "leaving between two quests counts too")

for sec, s in pairs(squads) do
  assert(s.scripted_target == tostring(s.id), sec .. " stays at the factory")
  assert(field(sec, "story_id") == sec, sec .. " is safe from the despawner")
  local seen = {}
  for _, v in ipairs(s.at) do assert(not seen[v], sec .. " spawns side by side"); seen[v] = true end
end
local logic1 = read("configs/scripts/wotm_factory.ltx")
assert(field("wotm_unisg_squad", "faction") == "isg" and logic1:find("\nactive = {=npc_community(isg)} beh@unisg, beh@ecolog\n", 1, true), "each squad walks its own patrol")
assert(logic1:find("\npath_end = reverse\n"), "there and back, not straight from the last stop to the first")
for sec, beh in pairs({wotm_ecolog_squad = "ecolog", wotm_unisg_squad = "unisg"}) do
  for _, m in ipairs(squads[sec].npcs) do
    assert(field(m.object.section, "custom_data") == "scripts\\wotm_factory.ltx", m.object.section .. " patrols")
  end
  local path = assert(logic1:match("%[beh@" .. beh .. "%]:beh@base([^%[]+)"), beh .. " has a patrol")
  assert(path:find("\npt2 = 15000,guard | pos:" .. squads[sec].pos.x, 1, true), beh .. " spawns at the corner, its second stop")
  assert(path:find("\npt1 = ") and path:find("\npt3 = "), beh .. " walks an L")
end
for _, d in ipairs({"plans", "plans_read", "deliver"}) do assert(char:find("<actor_dialog>wotm_prophet_" .. d .. "<", 1, true), "the Prophet says " .. d) end

-- Charon is GAMMA's character: his file is patched while it loads, and no other file is touched.
local hook, added
local dxml = setmetatable({RegisterScriptCallback = function(_, f) hook = f end}, {__index = _G})
setfenv(assert(loadfile("gamedata/scripts/modxml_wotm.script")), dxml)()
dxml.on_xml_read()
local xml = {
  query = function(_, q) assert(q == "specific_character[id=lider_monolith_haron]"); return {{kids = {1, 2}}} end,
  insertFromXMLString = function(_, s) added = s end,
}
hook("gameplay\\character_desc_bar.xml", xml)
assert(not added, "other characters stay as they are")
hook("gameplay\\character_desc_pripyat.xml", xml)
assert(added == "<actor_dialog>wotm_charon_seek</actor_dialog>", "Charon has his line")

print("ok")
