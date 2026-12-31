-- Usage: luajit test/quests.lua (from the repo root)
-- Plays quests 0 to 5, the finale, the repeat raids and Charon's other jobs against a stubbed game: Charon calls the Vessel once, for a story-mode Monolith only, and
-- meeting him ends quest 0; in quest 1 the player finds two plans and brings the Vessel a prototype; in quest 2 the player holds the CNPP gate; in quest 3 they take a case out of X-16; in quest 4 two cases from an army truck; in quest 5 a spy takes the place of an army captain. The game skips a misspelled name silently, so every name is followed to its file.
local function read(path) local f = assert(io.open("00 - Base/gamedata/" .. path)); local s = f:read("*a"); f:close(); return s end

local psi_storm_started
local info, story, faction, spawned, tasks, at_once = {}, true, "monolith", {}, {}
local env = setmetatable({
  IsStoryMode = function() return story end,
  get_actor_true_community = function() return faction end,
  set_actor_true_community = function(new, now) faction, at_once = new, now end,
  give_info = function(i) info[i] = true end,
  vector = function() return {set = function(_, x, y, z) return x .. "," .. y .. "," .. z end} end,
  alife_create = function(sec, pos) table.insert(spawned, sec .. "@" .. pos) end,
  get_story_object_id = function(sid) return sid end,
  task_manager = {get_task_manager = function() return {give_task = function(_, id, giver) table.insert(tasks, id .. "<" .. giver) end} end},
  has_alife_info = function(i) return info[i] or false end,
  RegisterScriptCallback = function() end, task_functor = {}, task_status_functor = {}, xr_effects = {}, xr_conditions = {},
  surge_manager_ignore_npc = {ignore_npc = {}},
  psi_storm_manager = {CPsiStormManager = {start = function() psi_storm_started() end}},
  xr_wounded = {action_wounded = {execute = function(self) return not self.suicide and "grenade" or "down" end}},
  grok_bo = {invincible_npcs_sections = {}}, game_statistics = {actor_achievements = {}}, game_difficulties = {get_eco_factor = function(what) assert(what == "goodwill"); return 1 end},
}, {__index = _G})
env._G = env
env.CAI_Stalker__BeforeHitCallback = function() return "GAMMA's" end
local chunk = assert(loadfile("00 - Base/gamedata/scripts/wotm_quests.script"))
setfenv(chunk, env)()
env.on_game_start()

local dialogs, texts = read("configs/gameplay/dialogs_wotm.xml"), read("configs/text/eng/st_wotm_quests.xml") .. read("configs/text/eng/st_wotm_items.xml")
local function has_text(key) assert(texts:match('id="' .. key .. '">%s*<text>[^<]'), key .. " has a text") end
assert(not texts:find("Prophet"), "he has one name, the Vessel; only the ids keep the old one")
local function offered(id)
  local d = assert(dialogs:match('<dialog id="' .. id .. '">(.-)</dialog>'), id .. " exists")
  for i in d:gmatch("<has_info>([%w_]+)") do if not info[i] then return false end end
  for i in d:gmatch("<dont_has_info>([%w_]+)") do if info[i] then return false end end
  for f in d:match("^(.-)<phrase_list>"):gmatch("<precondition>wotm_quests%.([%w_]+)") do if not env[f]() then return false end end
  return d
end
local before = {} -- what the player had done when they first heard a line
local function talk(id)
  local d, n = assert(offered(id), id .. " is offered"), "0"
  if not before[id] then before[id] = {}; for i in pairs(info) do before[id][i] = true end end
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
assert(not offered("wotm_prophet_meet"), "the Vessel waits until Charon has sent the player")

talk("wotm_charon_seek")
assert(#spawned == 1 and spawned[1] == "wotm_prophet@-17.2063,0.1437,203.5494", "the Vessel stands in the Palace of Culture")
assert(tasks[1] == "wotm_seek_the_prophet<lider_monolith_haron", "Charon gives the quest")
assert(not offered("wotm_charon_seek"), "a second talk would spawn a second Vessel")

local task = read("configs/misc/task/tm_wotm.ltx")
assert(task:match("%[wotm_seek_the_prophet%]([^%[]+)"):find("\nstoryline = true\n"), "a yellow story quest")
assert(task:find("\ntarget = wotm_prophet\n"), "the marker leads to the Vessel")
has_text(task:match("\ntitle = ([%w_]+)"))
has_text(task:match("\ndescr = ([%w_]+)"))
local done = task:match("\ncondlist_0 = {%+([%w_]+)} complete")
assert(done and not info[done], "still open before the meeting")

talk("wotm_prophet_meet")
assert(info[done], "the meeting completes the quest")
assert(not offered("wotm_prophet_meet"), "he introduces himself once")
-- nothing starts before the player has said yes to it
local accepted = 0
for phrase in dialogs:gmatch("<phrase id=.-</phrase>") do
  if phrase:find("wotm_quests.start_", 1, true) or phrase:find("wotm_quests.call_prophet", 1, true) or phrase:find("wotm_quests.finish_plans", 1, true) or phrase:find("<give_info>wotm_prophet_met<", 1, true) then
    assert(phrase:find("<text>st_wotm_accept<", 1, true), "every quest is accepted with For the Monolith!"); accepted = accepted + 1
  end
end
assert(accepted == 9 and texts:find("<text>For the Monolith!<", 1, true), "all nine; Charon's repeatable jobs are taken in GAMMA's own way")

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
assert(char:find("<actor_dialog>wotm_prophet_meet<", 1, true), "the Vessel has his dialogue")
assert(char:find("<actor_dialog>actor_break_dialog<", 1, true), "the player can end the conversation")
has_text(char:match("<name>([%w_]+)"))
has_text(char:match("<bio>([%w_]+)"))
local sys = read("configs/mod_system_wotm.ltx")
for _, f in ipairs({"dialogs_wotm", "npc_profile_wotm", "character_desc_wotm"}) do assert(sys:find("= " .. f .. "\n"), f .. " is loaded") end

-- Quest 1: The Regenerator. Its spots are on Jupiter, and level vertices of another level would be wrong.
local squads, released, item_at, given, money = {}, {}, {}, {}, 0
local ini, inv, level_name, actor_pos = read("configs/misc/squad_descr/squad_descr_wotm.ltx"), {}, "pripyat", nil
local function field(sec, key) -- also from the section it inherits
  local parent, body = ini:match("%[" .. sec .. "%]:?([%w_]*)([^%[]*)")
  return body and (body:match("\n" .. key .. " = ([^\n]+)") or field(parent, key))
end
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
  name = function() return level_name end, object_by_id = function() end, vertex_in_direction = function(v, h) return v .. "+" .. h end, vertex_position = function(v) return v end}
env.alife_create = function(sec, pos, lvid, gvid)
  assert(level_name == ((sec:find("^wotm_raid") or sec:find("^wotm_defend")) and "l12_stancia" or sec:find("^wotm_lab") and "l08u_brainlab" or sec:find("^wotm_convoy") and "l02_garbage" or (sec:find("^wotm_captain") or sec:find("^wotm_spy")) and "l11_pripyat" or (sec:find("^wotm_prophet_") or sec:find("^wotm_brothers")) and "l11_pripyat" or (sec:find("^wotm_x18") or sec:find("^wotm_finale_exit")) and "l04_darkvalley" or (sec:find("^wotm_impostor") or sec:find("^wotm_finale")) and "k01_darkscape" or "jupiter") and lvid and gvid, sec .. " is placed on its own level")
  if not field(sec, "faction") then item_at[sec] = pos; return pos end
  local key = field(sec, "story_id") or sec
  next_id = next_id + 1
  local squad = {id = next_id, pos = pos, position = pos, lvid = lvid, npcs = {}, at = {}, section_name = function() return sec end}
  function squad:add_new_member_forced(npc, at, v) table.insert(self.npcs, {id = self.id * 100 + #self.npcs, spawned = at, object = {section = npc, team = 0, squad = 0, id = self.id * 100 + #self.npcs, position = self.pos,
    section_name = function() return npc end, alive = function(o) return not o.dead end, set_rank = function(o, rank) o.rank = rank end}}); table.insert(self.at, v) end
  function squad:squad_members() local i = 0; return function() i = i + 1; return self.npcs[i] end end
  function squad:remove_squad() squads[key] = nil end
  assert(not squads[key], sec .. " comes once")
  squads[key] = squad
  return squad
end
env.ini_sys = {r_string_ex = function(_, sec, key) return field(sec, key) end, r_float_ex = function(_, sec, key) return tonumber(field(sec, key)) end}
env.parse_names = function(s) local t = {}; for n in s:gmatch("[%w_]+") do t[#t + 1] = n end; return t end
env.change_team_squad_group = function(o, _, _, group) o.group = group end
env.disable_info = function(i) info[i] = nil end
local function find_item(sec) assert(item_at[sec], sec .. " exists"); return {id = sec, section = function() return sec end} end
env.get_story_se_object = function(sec) return squads[sec] end
env.get_story_se_item = find_item
env.SIMBOARD = {smarts_by_names = {jup_b219 = {id = "factory"}}}
env.game_graph = function() return {vertex = function(_, v) return {level_id = function() return v == 1115 and "k01_darkscape" or type(v) == "number" and level_name or v end} end} end -- all other numbers are here
env.alife_object = function(id) for _, s in pairs(squads) do if s.id == id then return s end end end
env.dialogs = {relocate_money = function(_, n, dir) assert(dir == "in"); money = money + n end}
local goodwill, told = {monolith = 0, greh = 0}, 0
env.game_relations = {change_factions_community_num = function(c, id, n) assert(id == 0); goodwill[c] = goodwill[c] + n end}
env.dialogs_mlr = {show_goodwill_change_message = function(c, _, _, gain) assert(goodwill[c] and gain); told = told + 1 end}
local function liked(times) return goodwill.monolith == times * 150 and goodwill.greh == times * 150 and told == times * 2 end
env.alife_create_item = function(sec, owner) assert(owner == env.db.actor); given[#given + 1] = sec end
local told_by_tip
env.game = {translate_string = function(s) return s end}
env.news_manager = {relocate_item = function() end, send_tip = function(_, text) told_by_tip = text end}
env.alife_release = function(o) released[o:section()] = true end
env.RegisterScriptCallback = function(name, f) callbacks[name] = f end
local events, kept = {}, {}
env.CreateTimeEvent = function(_, act, _, f) events[act] = f end
env.ResetTimeEvent = function(_, act) assert(events[act], act .. " goes on") end
env.release_item_manager = {unmark_item = function(id) kept[id] = true end}
local function item(sec) return {section = function() return sec end} end
env.db = {actor = {
  id = function() return 0 end, section = function() return "actor" end,
  object = function(_, sec) return inv[sec] end,
  position = function() return actor_pos end,
  game_vertex_id = function() return level_name end,
  is_talking = function() return false end,
  iterate_inventory = function(_, f, owner) for _, o in pairs(inv) do f(owner, o) end end,
}}
setfenv(chunk, env)()
env.on_game_start()

faction = "stalker"
assert(not offered("wotm_prophet_plans"), "the Vessel has work for the Monolith only")
faction, info.wotm_prophet_met = "monolith", nil
assert(not offered("wotm_prophet_plans"), "quest 0 comes first")
info.wotm_prophet_met = true
assert(not offered("wotm_prophet_deliver"), "nothing to hand over yet")
assert(not info.wotm_marked, "meeting the Vessel binds nobody yet")
talk("wotm_prophet_plans")
assert(info.wotm_marked, "accepting his first quest makes the pact")
assert(info.wotm_regenerator_active, "the recipes are switched on")
assert(tasks[2] == "wotm_plans_quest<wotm_prophet" and next(item_at) == nil and #given == 0, "the Vessel gives the quest and no items")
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
      local info_name, without, item_name, ours = c:match("^%+([%w_]+)$"), c:match("^%-([%w_]+)$"), c:match("^=actor_has_item%(([%w_]+)%)$"), c:match("^=(wotm_[%w_]+)$")
      assert(info_name or without or item_name or ours, "unknown condition " .. c)
      ok = ok and (info_name and info[info_name] or without and not info[without] or item_name and inv[item_name] or ours and env.xr_conditions[ours]())
    end
    if ok then return value or entry end
  end
end
local function text() local t = pick("descr"); has_text(t); return t end

step()
assert(not next(squads) and target() == "factory", "nothing happens before Jupiter, the marker leads to the factory")
level_name, actor_pos = "jupiter", vec(467, 27.7, -161) -- where the player arrives from Pripyat
step() step() step()
assert(not squads.wotm_factory_exit, "the way out is free until the player has both plans")
assert(item_at.wotm_plans_technical and item_at.wotm_plans_artifact, "both plans lie in the factory")
assert(target() == "wotm_plans_technical" and text() == "st_wotm_plans_quest_search", "search for them")
assert(spots.wotm_plans_technical == 1 and spots.wotm_plans_artifact == 1, "both plans are on the map, whichever the player reaches first")

local exit_comes
local factory_posts = read("configs/scripts/wotm_factory.ltx")
do
local FACTORY = { -- the user's numbers and ranks, 2026-12-30
  dogs = {"dog", "dog", "dog", "dog"}, pseudodogs = {"pseudodog", "pseudodog"}, dogs2 = {"dog", "dog", "dog", "dog"},
  merc1 = {"veteran", "experienced", "experienced"}, merc2 = {"veteran", "experienced", "experienced"}, merc3 = {"veteran", "experienced", "experienced"}, merc4 = {"master", "experienced", "experienced"},
  eco1 = {"veteran", "trainee"}, eco2 = {"experienced", "trainee"}, eco3 = {"veteran", "experienced"}, eco4 = {"master", "veteran"}, eco5 = {"experienced", "trainee"}, eco6 = {"veteran", "trainee"},
  sniper = {"sniper"}, exit = {"master", "veteran", "veteran", "experienced", "experienced"},
}
local SIDE = {merc1 = "front", merc2 = "front", merc4 = "front", eco3 = "hall", eco4 = "hall", eco5 = "hall", eco6 = "hall", sniper = "hall"} -- the user's: each fights as one squad
local RANK = {trainee = 5000, experienced = 9000, veteran = 20000, master = 42000, sniper = 42000}
local factory_guns, factory_groups = read("configs/items/settings/npc_loadouts/mod_npc_loadouts_wotm.ltx"), {}
local function waits_at_factory(name)
  local sec, who = "wotm_factory_" .. name, FACTORY[name]
  local s = assert(squads[sec], sec .. " is there")
  local community = name:find("^eco") and "ecolog" or RANK[who[1]] and "killer" or "monster"
  assert(#s.npcs == #who and field(sec, "faction") == community, sec .. " has its members and faction")
  local group, side = s.npcs[1].object.group, SIDE[name] or name
  assert((factory_groups[group] or side) == side and (factory_groups[side] or group) == group, sec .. " knows what its side sees, and nobody else")
  factory_groups[group], factory_groups[side] = side, group
  for i, m in ipairs(s.npcs) do
    local npc = m.object.section
    if community == "monster" then
      assert(npc:find(who[i], 1, true) == 1, sec .. " are " .. who[i] .. "s")
    else
      assert(npc:match("^wotm_factory_(%a+)_") == (community == "killer" and "merc" or "ecolog") and npc:match("_(%a+)$") == who[i], sec .. ": " .. who[i])
      assert(m.object.rank == RANK[who[i]] and field(npc, "custom_data") == "scripts\\wotm_factory.ltx", npc .. " has its rank and knows its post")
      local guns = who[i] == "sniper" and "wotm_loadout_merc_sniper" or community .. "_" .. who[i]
      assert(factory_guns:find("\n" .. npc .. " = " .. guns .. "\n", 1, true), npc .. " has the guns of its rank")
    end
  end
  if community == "monster" then
    local home
    callbacks.monster_on_net_spawn({set_home = function(_, v, near, far) home = v; assert(near < far and far <= 50, "it does not run into the factory") end, position = function() return s.pos end}, {group_id = s.id})
    assert(home == s.lvid, sec .. " stays around its mark")
  elseif name ~= "exit" then
    local beh, spot = factory_posts:match("%[beh@" .. name .. "%]:beh@([%w_]+)\n.-pt1 = (%d+),600000,guard | look:")
    assert(tonumber(spot) == s.lvid and factory_posts:find("{=check_squad_name(" .. sec .. ")} beh@" .. name .. ",", 1, true), sec .. " holds the marked spot")
    assert(beh == (name == "sniper" and "base" or "keeps_post"), sec .. " does not run at the player across the factory")
  end
end
for name in pairs(FACTORY) do if name ~= "exit" then waits_at_factory(name) end end
assert(factory_posts:match("%[logic%]\n([^%[]+)"):find("\ncombat_type = {=check_squad_name(wotm_factory_sniper)} camper, nil\n", 1, true), "the sniper shoots from his post, everybody else fights as usual; the game reads this from [logic] only")
assert(factory_guns:find("\n[wotm_loadout_merc_sniper]\nprimary = wotm_merc_sniper_primary\nsecondary = killer_master_secondary\n", 1, true), "without the list he would come unarmed")
local rifles = assert(factory_guns:match("%[wotm_merc_sniper_primary%]\n(.+)$"))
for rifle in rifles:gmatch("[^\n]+") do assert(rifle:find("^wpn_[%w_]+:r:%d:%d+$"), "GAMMA's form: weapon, sight, ammo, weight") end
assert(factory_posts:find("\n[beh@keeps_post]:beh@base\ncombat_ignore_cond = {=wotm_keeps_post} true, false\ncombat_ignore_keep_when_attacked = true\n", 1, true), "the guards ask before they give chase, also after a hit")
local clock = 0
env.time_global = function() return clock end
local function under_fire(name) -- would that squad fight somebody it only heard, 60 m away?
  local s = squads["wotm_factory_" .. name]
  env.get_object_squad = function() return s end
  return not env.xr_conditions.wotm_keeps_post({id = function() return "heard" end, position = function() return vec(s.pos.x + 60, s.pos.y, s.pos.z) end}, {position = function() return s.pos end, see = function() return false end})
end
clock = 31000
callbacks.squad_on_npc_death(squads.wotm_factory_sniper, {})
assert(under_fire("eco3") and under_fire("eco6") and not under_fire("eco1") and not under_fire("merc1"), "a shot at the sniper alarms his whole side, and nobody else")
for name in pairs(FACTORY) do
  if name:find("^eco") or name:find("^merc") then
    local s, sees = squads["wotm_factory_" .. name], false
    local him, other, shooter = name, name .. "2", name .. "3" -- linked squads remember together, so each squad gets its own
    clock = clock + 31000
    env.get_object_squad = function() return s end
    local function ignores(away, id)
      return env.xr_conditions.wotm_keeps_post({id = function() return id or him end, position = function() return vec(s.pos.x + away, s.pos.y, s.pos.z) end},
        {position = function() return vec(s.pos.x + 13, s.pos.y, s.pos.z) end, see = function() return sees end})
    end
    assert(ignores(60), name .. " stays where it was marked while the player fights elsewhere")
    sees = true
    assert(not ignores(60), name .. " fights whom it sees")
    sees = false
    assert(not ignores(60), name .. " comes after a player it has seen, also behind the next corner (played 2026-12-30: it gave up at once)")
    assert(ignores(60, other), name .. " does not come after others because of him")
    callbacks.squad_on_npc_death(s, {})
    sees = true
    assert(not ignores(60, shooter), name .. " fights whoever shoots at it")
    sees, clock = false, clock + 31000
    assert(not ignores(60, shooter), name .. " still comes after him when the alarm is over")
    assert(ignores(60, other), name .. " calms down about everybody it has not seen")
  end
end
-- Played 2026-12-30: whoever was not shot at stood by. One who fights the player brings his whole side, and nobody else
local online, enemy_of, told = {}, {}, {}
local function go_online(name)
  for _, m in ipairs(squads["wotm_factory_" .. name].npcs) do
    local id = m.object.id
    env.db.storage[id] = {}
    online[id] = {best_enemy = function() return enemy_of[id] and {id = function() return enemy_of[id] end} end, make_object_visible_somewhen = function(_, whom) assert(whom == env.db.actor); told[name] = (told[name] or 0) + 1 end}
  end
end
env.db.storage, env.level.object_by_id = {}, function(id) return online[id] end
local function comes(name) -- a guard of that squad, who does not see the player 60 m from his post
  local s = squads["wotm_factory_" .. name]
  env.get_object_squad = function() return s end
  return not env.xr_conditions.wotm_keeps_post({id = function() return 0 end, position = function() return vec(s.pos.x + 60, s.pos.y, s.pos.z) end}, {position = function() return s.pos end, see = function() return false end})
end
for name in pairs(FACTORY) do if name ~= "exit" then go_online(name) end end
enemy_of[squads.wotm_factory_eco5.npcs[1].object.id] = 77
step()
assert(not next(told), "a guard who fights a mutant calls nobody to the player")
assert(not comes("merc4") and not comes("eco3"), "nobody has called yet")
for _, caller in ipairs({"eco5", "sniper", "merc2", "merc3", "eco1"}) do
  local side = SIDE[caller] or caller
  told, enemy_of = {}, {[squads["wotm_factory_" .. caller].npcs[1].object.id] = 0}
  step()
  for name in pairs(FACTORY) do
    local calls = (SIDE[name] or name) == side and #FACTORY[name] - (name == caller and 1 or 0) or 0
    assert((told[name] or 0) == calls, caller .. " fights the player: " .. name .. (calls > 0 and " hears of it" or " does not"))
    if calls > 0 and name ~= "sniper" then assert(comes(name), name .. " leaves its post for him") end
  end
end
assert(not comes("eco2"), "the room next door waits for its own turn")
enemy_of, online = {}, {}
function exit_comes()
  waits_at_factory("exit") -- mercenaries, not UNISG: this is the first quest
  go_online("exit"); go_online("merc1")
  told, enemy_of = {}, {[squads.wotm_factory_exit.npcs[1].object.id] = 0}
  step()
  assert(told.exit == 4 and not told.merc1, "the patrol fights together")
  for _, m in ipairs(squads.wotm_factory_exit.npcs) do assert(env.db.storage[m.object.id].__wounded_execution_lockout > 1e9, "nobody in the patrol sits down behind a tree while the player hides (played 2026-12-30)") end
  assert(not env.db.storage[squads.wotm_factory_merc1.npcs[1].object.id].__wounded_execution_lockout, "inside, waiting in ambush is GAMMA's")
  enemy_of, online = {}, {}
end
end
actor_pos = vec(359.5, 27.5, -320.9)
step()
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
assert(target() == "wotm_plans_artifact" and not squads.wotm_factory_exit, "one plan is not enough")
assert(not offered("wotm_prophet_plans_found"), "nor for the Vessel")
inv.wotm_plans_artifact = item("wotm_plans_artifact")
step() step()
exit_comes()
assert(target() == "wotm_prophet" and text() == "st_wotm_plans_quest_return", "back to the Vessel")
for _, sec in ipairs({"wotm_plans_technical", "wotm_plans_artifact"}) do
  inv[sec] = nil; step()
  assert(target() == sec and text() == "st_wotm_plans_quest_search" and not offered("wotm_prophet_plans_found"), "whoever drops one has to fetch it again")
  inv[sec] = item(sec); step()
end
inv.wotm_regenerator = item("wotm_regenerator")
assert(not offered("wotm_prophet_deliver"), "part 1 closes before the prototype is accepted")
inv.wotm_regenerator = nil
assert(not info[quest_done], "still open")
talk("wotm_prophet_plans_found")
assert(not offered("wotm_prophet_plans_found"), "paid once, also while the plans are still on their way out of the backpack")
assert(released.wotm_plans_technical and released.wotm_plans_artifact, "he keeps the plans")
assert(told_by_tip == "st_wotm_recipes_known", "the player hears of the recipes"); has_text(told_by_tip)
inv.wotm_plans_technical, inv.wotm_plans_artifact, released = nil, nil, {}
assert(target() == "wotm_prophet" and text() == "st_wotm_plans_quest_return", "no search for them in the moment before the task closes")
assert(info[quest_done] and money == 30000 and table.concat(given, " ") == "itm_artefactskit", "30,000 RU and the melter for the Battery")
assert(liked(1), "150 goodwill with the Monolith and with Sin for the plans")
assert(info.wotm_regenerator_active, "the recipes stay for part 2")

assert(tasks[3] == "wotm_regenerator_quest<wotm_prophet", "part 2 follows at once")
open("wotm_regenerator_quest")
assert(pick("target") == nil and text() == "st_wotm_regenerator_quest_craft", "now build it")
assert(not offered("wotm_prophet_deliver"), "nothing to hand over yet")

inv.wotm_regenerator, inv.wotm_regenerator_technical, inv.bread = item("wotm_regenerator"), item("wotm_regenerator_technical"), item("bread")
assert(pick("target") == "wotm_prophet" and text() == "st_wotm_regenerator_quest_deliver", "back to the Vessel")
assert(not info[quest_done], "still open")
talk("wotm_prophet_deliver")
assert(info[quest_done] and not info.wotm_regenerator_active, "the quest ends and the recipes go")
assert(money == 50000 and #given == 2 and given[2] == "helm_metro", "20,000 RU more and the Apocalypse helmet")
assert(liked(2), "and for the Regenerator")
assert(released.wotm_regenerator and released.wotm_regenerator_technical and not released.bread, "he takes the quest items only")
assert(not offered("wotm_prophet_deliver") and not offered("wotm_prophet_plans"), "once")

-- Quest 2: The Raid
local now, health, hud, army, saved, psy = 0, 1, nil, -500, {}, 1
env.time_global = function() return now end
env.arszi_psy = {get_psy_health = function() return psy end, change_psy_health = function(d) psy = psy + d end}
env.sound_object = setmetatable({s2d = 0}, {__call = function() return {play_no_feedback = function() end} end})
local jolts = 0
env.level.add_pp_effector = function() jolts = jolts + 1 end
env.level.add_cam_effector = function() end
local device, device_data
env.placeable_furniture = {create_object = function(sec, pos, rot, lvid, gvid) assert(not device, "one Regenerator"); device = {sec = sec, pos = pos, lvid = lvid}; return 77 end}
env.hf_obj_manager = {update_data = function(id, d) assert(id == 77); device_data = d end}
local healed, limbs, options = 0, {}, nil
env.zzz_player_injuries = {maxhp = {head = 10, torso = 20}, health = {head = 9, torso = 5}}
env.utils_obj = {save_var = function(_, k, v) limbs[k] = v end}
env.db.actor.change_health = function(_, h) healed = healed + h end
env.db.actor.bleeding = 0
env.actor_menu = {set_msg = function(_, s) has_text(s); hud = s end}
env.game = {translate_string = function(s) if not s:find("^st_dyn_news_comm_") then has_text(s) end; return s end} -- those are GAMMA's
env.news_manager.send_tip = function(_, s) hud = s end
local enemy = "army"
env.relation_registry = {community_goodwill = function(c, id) assert(c == enemy and id == 0); return army end, set_community_goodwill = function(c, id, n) assert(c == enemy and id == 0); army = n end}
env.strformat = string.format
env.save_var = function(_, k, v) saved[k] = v end
env.load_var = function(_, k, d) return saved[k] or d end
env.get_story_object_id = function(sec) return (sec == "wotm_prophet" or sec == "lider_monolith_haron" or squads[sec]) and sec end
env.SIMBOARD.smarts_by_names.aes_smart_terrain_monolit_blockpost4 = {id = "gate"}
env.db.actor.set_health_ex = function(_, h) health = h end
local looks = "monolith"
env.gameplay_disguise = {is_actor_disguised = function() return looks ~= "monolith" end, get_default_comm = function() return "monolith" end, set_comm = function(c) looks = c end}

info.wotm_regenerator_done = nil
assert(not offered("wotm_prophet_raid"), "quest 1 comes first")
local factory = squads
info.wotm_regenerator_done, squads = true, {}
talk("wotm_prophet_raid")
assert(tasks[4] == "wotm_raid_quest<wotm_prophet" and not offered("wotm_prophet_raid"), "the Vessel sends the player once")
open("wotm_raid_quest")
local raid_functor, raid_task = assert(env.task_status_functor[quest:match("\nstatus_functor = ([%w_]+)")], "the raid runs"), {}
local function raid() return raid_functor(raid_task) end
target = assert(env.task_functor[quest:match("\ntarget_functor = ([%w_]+)")], "the marker follows the raid")
local storm_running = false
env.level.get_time_factor = function() return 6 end
env.xr_conditions.surge_started = function() return storm_running end
local function surge() -- whether an emission and a psi storm may start
  local f = {allow = true}; callbacks.on_before_surge(f)
  local storm; local m = setmetatable({skip_psi_storm = function(s) assert(s.game_time_factor == 6); storm = false end}, {__index = env.psi_storm_manager.CPsiStormManager})
  psi_storm_started = function() storm = true end
  m:start()
  assert(storm == f.allow, "psi storms are treated like emissions")
  return storm
end
local function count(what) local n = 0; for sec in pairs(squads) do if sec:find(what) then n = n + 1 end end; return n end

level_name, actor_pos = "pripyat", vec(387, 0, -1)
assert(raid() == nil and not next(squads) and target() == "gate" and text() == "st_wotm_raid_quest_go", "the marker leads to the gate")
level_name, actor_pos = "l12_stancia", vec(918, 0, -412) -- where the road from Pripyat arrives
now = now + 100000
raid(); now = now + 100000
assert(raid() == nil and not info.wotm_raid_started and count("_%d_%d") == 0 and surge(), "no soldiers before the player is at the gate, however long it takes")
assert(target() == "wotm_raid_guards_inside", "the marker leads to the entrance")
for _, post in ipairs({"outside1", "outside2", "inside"}) do
  local s = squads["wotm_raid_guards_" .. post]
  assert(#s.npcs == 2, "two guards " .. post)
  assert(s.npcs[1].object.section == "wotm_raid_guard_master", "one of them a master")
end
actor_pos = nil
for x in read("scripts/wotm_quests.script"):gmatch("local GATE = vector%(%):set%(([^)]+)%)") do local a, b, c = x:match("(%S+), (%S+), (%S+)"); actor_pos = vec(tonumber(a), tonumber(b), tonumber(c)) end
local gate = actor_pos
looks, storm_running = "army", true; raid()
assert(looks == "army", "a disguise holds until the attack is announced")
assert(not info.wotm_raid_started, "a storm that is already on ends first")
storm_running = false; raid()
assert(count("_%d_%d") == 0 and hud == "st_wotm_raid_coming" and text() == "st_wotm_raid_quest_defend" and not surge(), "a warning first, and no emission from now on")

raid()
assert(looks == "monolith" and hud == "st_wotm_no_disguise", "then nobody can pass for a soldier")

local ranks = {wotm_raid_experienced = {6000, 9999}, wotm_raid_veteran = {16000, 23999}, wotm_raid_master = {35000, 49999}, wotm_raid_legend = {50000, 1e9}} -- GAMMA's ladder
local expected = {{wotm_raid_experienced = 16}, {wotm_raid_veteran = 16}, {wotm_raid_master = 4, wotm_raid_veteran = 12}, {wotm_raid_legend = 4, wotm_raid_master = 12}}
local loadouts = read("configs/items/settings/npc_loadouts/mod_npc_loadouts_wotm.ltx")
local function soldiers(wave)
  local all = {}
  for n = 1, 4 do for _, m in ipairs(squads["wotm_raid_" .. wave .. "_" .. n].npcs) do all[#all + 1] = m.object end end
  return all
end
raid()
for wave = 1, 4 do
  now = now + (wave == 1 and 59000 or 29000); raid()
  assert(count("_%d_%d") == (wave - 1) * 4, "a minute before the first wave, 30 seconds before wave " .. wave)
  now = now + 2000; raid(); raid()
  assert(count("_%d_%d") == wave * 4 and hud == "st_wotm_raid_wave_" .. wave, "wave " .. wave .. " comes, once")
  local all, kinds, places = soldiers(wave), {}, {}
  for _, o in ipairs(all) do
    kinds[o.section] = (kinds[o.section] or 0) + 1
    local r = ranks[o.section]
    assert(o.rank and o.rank >= r[1] and o.rank <= r[2], o.section .. " has the rank it is named for")
    assert(loadouts:find("\n" .. o.section .. " = army_" .. o.section:match("_(%a+)$") .. "\n"), o.section .. " has the guns of that rank")
  end
  for kind, n in pairs(expected[wave]) do assert(kinds[kind] == n, "wave " .. wave .. ": " .. n .. " " .. kind) end
  assert(#all == 16, "16 soldiers")
  for n = 1, 4 do
    local s = squads["wotm_raid_" .. wave .. "_" .. n]
    assert(not places[s.lvid], "four squads, four places"); places[s.lvid] = true
    local d = s.pos:distance_to(gate)
    assert(d > 50 and d < 250, "they appear away from the gate, but near enough to fight")
  end
  assert(tostring(target()):match("^%d+$"), "the marker shows a soldier")
  army = army - 100
  if wave > 1 then for _, o in ipairs(soldiers(wave - 1)) do o.dead = true end end
  for i = 1, 13 do all[i].dead = true end
  for _ = 1, 2 do now = now + 200000; raid() end
  assert(count("_%d_%d") == wave * 4, "3 left: no new wave")
  all[14].dead = true; raid()
end
now = now + 200000
assert(raid() == nil and not info.wotm_raid_won and not offered("wotm_prophet_raid_won"), "the last wave has to die to the last man")
-- Leaving
actor_pos = vec(gate.x, gate.y, gate.z - 190); raid()
assert(hud ~= "st_wotm_raid_leaving", "190 m away is still at the entrance")
actor_pos = vec(gate.x, gate.y, gate.z - 210)
assert(raid() == nil and hud == "st_wotm_raid_leaving", "a warning first")
now = now + 29000
assert(raid() == nil and health == 1, "30 seconds to come back")
actor_pos = gate; raid(); actor_pos = vec(gate.x, gate.y, gate.z - 210); raid()
now = now + 29000
assert(raid() == nil and health == 1, "coming back resets it")
now = now + 2000
assert(raid() == "fail" and health == 0 and hud == "st_wotm_raid_deserted", "a deserter dies")
health, actor_pos = 1, gate; raid(); level_name = "pripyat"; raid(); now = now + 31000
assert(raid() == "fail" and health == 0, "another level is no way out")
health, level_name = 1, "l12_stancia"
raid()

for _, s in pairs(squads) do for _, m in ipairs(s.npcs) do m.object.dead = true end end
raid()
assert(info.wotm_raid_won and army == -500 and surge(), "the raid is beaten, its kills cost nothing with the army, emissions are back")
assert(target() == "wotm_prophet" and text() == "st_wotm_raid_quest_return" and not info[quest_done], "back to the Vessel")
level_name, actor_pos, now = "pripyat", vec(0, 0, 0), now + 100000
assert(raid() == nil and raid() == nil and health == 1, "the player may leave now")
money, given = 0, {}
talk("wotm_prophet_raid_won")
assert(info[quest_done] and money == 20000 and table.concat(given, " ") == "wpn_wotm_ak12" .. (" ammo_5.45x39_fmj"):rep(6), "20,000 RU, the AK-12 and 90 rounds")
assert(liked(3), "and for the raid")
assert(not offered("wotm_prophet_raid_won"), "paid once")
local posts = read("configs/scripts/wotm_raid_guards.ltx")
for _, post in ipairs({"outside1", "outside2", "inside"}) do
  local s = squads["wotm_raid_guards_" .. post]
  assert(posts:find("[beh@" .. post .. "]:beh@base\npt1 = 600000,guard | pos:" .. ("%.4f,%.4f,%.4f"):format(s.pos.x, s.pos.y, s.pos.z) .. " look:", 1, true), post .. ": the guards stand where they were placed")
  assert(post == "inside" and posts:find(", beh@inside\n", 1, true) or posts:find("{=check_squad_name(wotm_raid_guards_" .. post .. ")} beh@" .. post .. ",", 1, true), post .. " is theirs")
  for _, m in ipairs(s.npcs) do assert(field(m.object.section, "custom_data") == "scripts\\wotm_raid_guards.ltx", m.object.section .. " knows where") end
end
assert(read("configs/scripts/wotm_raid_army.ltx"):find("\ntarget = {!is_squad_commander} commander, actor\n", 1, true), "the soldiers come for the player")
for wave = 1, 4 do for _, o in ipairs(soldiers(wave)) do assert(field(o.section, "custom_data") == "scripts\\wotm_raid_army.ltx", o.section .. " knows it") end end
for sec, s in pairs(squads) do s.scripted_target = nil; s.section_name = function() return sec end; callbacks.squad_on_update(s) end -- an emission ended
local other = {id = 5, section_name = function() return "army_sim_squad_veteran" end}; callbacks.squad_on_update(other)
assert(not other.scripted_target, "GAMMA's squads are left alone")
for sec, s in pairs(squads) do assert(s.scripted_target == tostring(s.id) and field(sec, "story_id") == sec, sec .. " stays in the raid") end
for _, d in ipairs({"raid", "raid_won"}) do assert(char:find("<actor_dialog>wotm_prophet_" .. d .. "<", 1, true), "the Vessel says " .. d) end
info.wotm_raid_won, faction = nil, "stalker"
assert(raid() == "fail" and health == 0 and hud == "st_wotm_pact_broken", "leaving the Monolith fails the raid too, and breaks the pact")
health = 1
assert(not surge(), "still on until the task notices")
info[assert(quest:match("\non_fail = %%%+([%w_]+)%%\n"), "failing is recorded")] = true
assert(surge(), "a lost raid doesn't hold emissions back for good")
faction = "monolith"

-- Charon's repeat raids
local defend = assert(task:match("%[lider_monolith_haron_task_3%]\n([^%[]+)"), "GAMMA finds Charon's tasks by this name")
quest = "\n" .. defend
local function line(key) return (assert(quest:match("\n" .. key .. " = ([^\n]+)"), key)) end
assert(line("title") == "st_wotm_defend_name" and texts:find('"st_wotm_defend_name">%s*<text>Defend CNPP Entrance<'), "its name on the task board")
assert(line("repeat_timeout") == "432000", "every 5 days")
assert(line("precondition") == "{+wotm_raid_done -wotm_left_monolith} true, false", "after quest 2, for the Monolith only")
for _, key in ipairs({"job_descr", "task_complete_descr"}) do has_text(line(key)) end
local function effects(key) -- runs a condlist's effects like the game
  for sign, what in line(key):gmatch("([%+%-=])([%w_]+)") do
    if sign == "=" then assert(env.xr_effects[what], what)() else info[what] = sign == "+" or nil end
  end
end
local defence, defence_task = assert(env.task_status_functor[line("status_functor")]), nil
raid = function() return defence(defence_task) end
target = assert(env.task_functor[line("target_functor")])
local rank_of = {veteran = 20000, master = 42000, legend = 55000}
local function arrive(who) -- accepts the task and comes to the entrance
  defence_task = {stage = 0}
  enemy, army, health, hud = who, -300, 1, nil
  level_name, actor_pos = "pripyat", vec(0, 0, 0)
  assert(text() == "st_wotm_defend_go" and target() ~= "lider_monolith_haron", "the first text is not the last raid's")
  raid()
  assert(text() == "st_wotm_defend_go" and not info.wotm_defend_guards_placed and target() ~= nil, "it begins at the CNPP")
  local names = {"stalker", "isg", "killer", "dolg", "army"}
  local random = math.random
  math.random = function(n) assert(n == #names, "one of five"); for i, f in ipairs(names) do if f == who then return i end end end
  level_name, actor_pos = "l12_stancia", vec(918, 0, -412); raid()
  math.random = random
  assert(count("^wotm_defend") == 0, "nobody is left from the last raid")
  assert(count("guards") == 3, "every post has guards again")
  local taken = {}
  for sec, s in pairs(squads) do if sec:find("guards") then
    local group = s.npcs[1].object.group
    assert(not taken[group], "a new pair does not join another post's"); taken[group] = true
  end end
  actor_pos = gate; raid()
  assert(hud == "st_wotm_defend_coming" and text() == "st_wotm_defend_defend" and not surge(), "a warning, and no emission")
  raid()
end
assert(texts:match('"st_wotm_defend_coming">%s*<text>([^<]+)'):find("%%s"), "it says who is coming")
squads.wotm_raid_guards_inside = nil -- fell in the last raid
local placed = device
for _, who in ipairs({"dolg", "stalker", "isg", "killer", "army"}) do
  arrive(who)
  assert(device == placed, "still one Regenerator")
  for wave, want in ipairs({{master = 4, veteran = 12}, {legend = 4, master = 12}, {legend = 16}}) do
    now = now + (wave == 1 and 59000 or 29000); raid()
    assert(count("^wotm_defend") == (wave - 1) * 4, "a minute first, then 30 seconds")
    now = now + 2000; raid(); raid()
    assert(count("^wotm_defend_" .. who) == wave * 4 and hud == "st_wotm_defend_wave_" .. wave, who .. " wave " .. wave)
    local kinds, all = {}, {}
    for n = 1, 4 do
      local s = assert(squads["wotm_defend_" .. who .. "_" .. wave .. "_" .. n])
      assert(field(s.section_name(), "faction") == who and field(s.section_name(), "story_id") == s.section_name(), "GAMMA's despawner leaves it alone")
      for _, m in ipairs(s.npcs) do
        local sec, kind = m.object.section, m.object.section:match("_(%a+)$")
        all[#all + 1], kinds[kind] = m.object, (kinds[kind] or 0) + 1
        assert(m.object.rank == rank_of[kind], sec .. " has its rank")
        assert(loadouts:find("\n" .. sec .. " = " .. who .. "_" .. kind .. "\n"), sec .. " has the guns of its faction and rank")
        assert(field(sec, "custom_data") == "scripts\\wotm_raid_army.ltx", sec .. " comes for the player")
        local look = sec
        repeat look = ini:match("%[" .. look .. "%]:([%w_]+)") until look:find("^sim_default_")
        assert(look:match("^sim_default_(%a+)_") == (({dolg = "duty", army = "military"})[who] or who), sec .. " looks like one")
      end
    end
    for kind, n in pairs(want) do assert(kinds[kind] == n, "wave " .. wave .. ": " .. n .. " " .. kind) end
    assert(#all == 16 and tostring(target()):match("^%d+$"), "16, and the marker shows one")
    army = army - 100
    for _, o in ipairs(all) do o.dead = true end
    raid()
  end
  raid()
  assert(info.wotm_defend_won and defence_task.stage == tonumber(line("stage_complete")) and army == -300 and surge(), "won: Charon knows, the kills are free, emissions are back")
  assert(target() == "lider_monolith_haron" and text() == "st_wotm_defend_return", "back to Charon")
  level_name, actor_pos, now = "pripyat", vec(0, 0, 0), now + 100000
  assert(raid() == nil, "the player may leave now")
  money, given = 0, {}
  effects("on_complete")
  assert(money == 40000 and table.concat(given, " ") == "medkit_army medkit_army akvatab" and liked(3), "40,000 RU, 2 army medkits, Ibuprofen and no goodwill")
end
local function lost() return 450 - goodwill.monolith end
env.dialogs_mlr.show_goodwill_change_message = function(c, _, _, gain) assert(c == "monolith" and not gain) end
arrive("killer")
now = now + 61000; raid()
army = -900
for i = 1, 4 do for n = 1, i == 4 and 2 or 4 do squads["wotm_defend_killer_1_" .. i].npcs[n].object.dead = true end end
raid() -- 2 left: wave 2 is counting down
actor_pos = vec(gate.x, gate.y, gate.z - 210); raid()
assert(hud == "st_wotm_defend_leaving", "a warning first")
now = now + 31000
assert(raid() == "fail" and health == 1 and hud == "st_wotm_defend_deserted", "leaving loses the raid and does not kill")
effects("on_fail")
assert(lost() == 200 and army == -300 and surge(), "it costs 200 goodwill with the Monolith, none with the attackers, and emissions are back")
arrive("killer") -- the survivors of the lost raid are gone, and the minute starts again
now = now + 59000; raid()
assert(count("^wotm_defend") == 0 and hud == "st_wotm_defend_coming", "a full minute again")
effects("on_fail")
assert(lost() == 400, "cancelling during the raid costs the same as leaving it")
effects("on_fail")
assert(lost() == 400, "cancelling before it starts is free")
info.wotm_defend_started, info.wotm_defend_won = true, true
effects("on_fail")
assert(lost() == 400, "and so is cancelling after the win")
raid = function() return raid_functor(raid_task) end
squads = factory

-- The Regenerator inside the entrance
assert(device.sec == "wotm_regenerator_device" and device_data.is_world_obj and device_data.is_on, "it is on, and nobody can take it")
assert(device.pos:distance_to(gate) < 40, "it stands inside the entrance")
local body = assert(read("configs/items/items/items_wotm.ltx"):match("%[" .. device.sec .. "%]\n([^%[]+)"), "the Regenerator exists")
assert(body:find("placeable\\light_altar.ogf", 1, true) and not body:find("item_section") and not body:find("ui_on"), "nobody can take or switch it")
local function stay(seconds) for _ = 1, seconds do now = now + 1000; callbacks.actor_on_update() end end
local function near(x) return math.abs(x) < 1e-6 end
level_name = "pripyat"; callbacks.actor_on_first_update()
assert(not callbacks.actor_on_update, "nothing runs every frame outside the CNPP")
level_name, actor_pos = "l12_stancia", vec(device.pos.x + 11, device.pos.y, device.pos.z)
callbacks.actor_on_first_update(); callbacks.actor_on_item_take = nil
healed, jolts, psy = 0, 0, 1
stay(100)
assert(healed == 0 and jolts == 0, "nothing 11 m away")
actor_pos = vec(device.pos.x + 9, device.pos.y, device.pos.z)
stay(10)
assert(near(healed - 10 * 0.004) and not next(limbs), "without campfire-regen: twice GAMMA's campfire, health only")
stay(19); assert(jolts == 0, "30 seconds first")
stay(3); assert(jolts == 1 and near(psy - 0.95), "then a jolt, with a little psi damage")
stay(30); assert(jolts == 2, "every 30 seconds")
stay(20); actor_pos = vec(0, 0, 0); stay(20); actor_pos = vec(device.pos.x + 9, device.pos.y, device.pos.z)
jolts = 0; stay(25); assert(jolts == 0, "stepping away starts the 30 seconds again")
info.wotm_lab_done, healed = true, 0; stay(60); assert(jolts == 0 and healed > 0, "calibrated with the data from X-16, it only heals"); info.wotm_lab_done = nil
psy = 0.5; stay(300); assert(psy == 0.5, "it never kills")
env.cozy_campfire_mcm = {get_config = function(k) return ({health_regen = 0.03, limb_regen = 0.1, psy_regen = 0.01})[k] end}
healed, psy = 0, 0.2
stay(5)
assert(near(healed - 5 * 0.06) and near(psy - 0.3), "with campfire-regen: twice its options")
assert(limbs["health.head"] == 10 and limbs["health.torso"] == 6, "limbs too, up to their maximum")
healed = 0; callbacks.actor_on_before_hit({}); stay(4)
assert(healed == 0, "no healing within 5 seconds of a hit")
stay(1); assert(healed > 0, "then it goes on")
env.db.actor.bleeding, healed = 0.1, 0; stay(20); assert(healed == 0, "bleeding is damage too")
env.db.actor.bleeding = 0

-- Quest 3: Calibration
info.wotm_raid_done, info.wotm_left_monolith = nil, nil
assert(not offered("wotm_prophet_lab"), "quest 2 comes first")
info.wotm_raid_done, squads, given = true, {}, {}
goodwill.monolith, goodwill.greh, told, money = 0, 0, 0, 0
env.dialogs_mlr.show_goodwill_change_message = function(c, _, _, gain) assert(gain == (goodwill[c] >= 0), "the message says whether it went up or down"); told = told + 1 end
talk("wotm_prophet_lab")
assert(tasks[#tasks] == "wotm_lab_quest<wotm_prophet" and not offered("wotm_prophet_lab"), "the Vessel sends the player once")
assert(table.concat(given, " ") == "morphine morphine", "with two morphine for the way down")
for _, trigger in ipairs({"yan_test_info", "x16_zasada_2", "x16_zasada_3", "x16_zasada_4", "yan_controller_respawn_01", "brain_snork_respawn_01"}) do
  assert(info[trigger], trigger .. " spawns no more mutants")
end
local function respawns(name) local f = {disabled = false}; callbacks.on_try_respawn({name = function() return name end}, f); return not f.disabled end
assert(not respawns("x162_st_burer") and respawns("yan_smart_terrain_6_4"), "nor do X-16's smart terrains; the rest of the Zone goes on")
local spawner = read("configs/scripts/labx16/mod_x16_spawner_wotm.ltx")
assert(spawner:find("\nactive = {+wotm_lab_given -wotm_lab_done -wotm_left_monolith} sr_idle@wotm, sr_idle@spawner\n", 1, true), "GAMMA's own spawner comes back after the quest")
assert(select(2, spawner:gsub("=spawn_object", "")) == 1 and spawner:find("main_story_3_lab_x16_documents:x16_ghost_deadway:0", 1, true), "it leaves only the documents of GAMMA's story")

assert(read("configs/scripts/labx16/mod_yantar_psi_radiotion_75_wotm.ltx"):find("\nactive = {+yan_labx16_switcher_primary_off} sr_idle@nil, sr_idle@check_story\n", 1, true), "no deadly psi field while the machine is off")

open("wotm_lab_quest")
local lab = assert(env.task_status_functor[quest:match("\nstatus_functor = ([%w_]+)")], "the steps run")
target = assert(env.task_functor[quest:match("\ntarget_functor = ([%w_]+)")], "the marker follows them")
env.SIMBOARD.smarts_by_names.x162_st_snork = {id = "x16"}
local walking
local zone, gone = { -- what an earlier visit left behind: id, kind, level
  [0] = {comm = "zombied", m_game_vertex_id = "l08u_brainlab"}, -- the player, in the worst case
  [3] = {monster = true, m_game_vertex_id = "l08u_brainlab"}, [4] = {comm = "zombied", group_id = 9, m_game_vertex_id = "l08u_brainlab"},
  [5] = {comm = "stalker", m_game_vertex_id = "l08u_brainlab"}, [6] = {monster = true, m_game_vertex_id = "yantar"}, [7] = {m_game_vertex_id = "l08u_brainlab"},
}, {}
for id, o in pairs(zone) do o.id = id; o.community = function() return o.comm end end
local squad_object, release = env.alife_object, env.alife_release
env.alife_object = function(id) return zone[id] end
env.alife_release = function(o) assert(not walking, "a release breaks the engine's walk"); if o.group_id then gone[o.id] = true end return o.group_id ~= nil end -- like GAMMA's
local sim = env.alife
env.alife = function() return {iterate_objects = function(_, f) walking = true; for _, o in pairs(zone) do f(o) end walking = false end, release = function(_, o, now) assert(now and not o.group_id, "a squad member leaves through his squad"); gone[o.id] = true end} end
env.IsMonster = function(o) return o.monster end
env.IsStalker = function(o) return o.comm ~= nil end

level_name = "yantar"
assert(lab() == nil and not next(squads) and not next(gone) and target() == "x16" and text() == "st_wotm_lab_quest_search", "nothing happens before X-16, the marker leads there")
looks = "killer"; lab()
assert(looks == "killer", "a disguise is good for the way to X-16")
level_name = "l08u_brainlab"
lab() lab() lab()
assert(looks == "monolith" and hud == "st_wotm_no_disguise", "but not for walking past the guards")
assert(gone[3] and gone[4] and not gone[5] and not gone[6] and not gone[7] and not gone[0], "X-16's mutants and zombies are gone, and nothing else")
env.alife_object, env.alife_release, env.alife = squad_object, release, sim
assert(item_at.wotm_lab_data and target() == "wotm_lab_data", "the case lies there")
local posts, lab_groups, placed = read("configs/scripts/wotm_lab.ltx"), {}, 0
local lab_ranks = {trainee = {4000, 5999}, experienced = ranks.wotm_raid_experienced, veteran = ranks.wotm_raid_veteran, master = ranks.wotm_raid_master, legend = ranks.wotm_raid_legend}
local function holds(sec, fighters) -- these fighters stand guard where the user marked them
  local s, who = assert(squads["wotm_lab_" .. sec], sec .. " is there"), {}
  placed = placed + 1
  for i, m in ipairs(s.npcs) do
    local npc = m.object.section
    local rank = npc:match("_(%a+)$")
    who[i] = rank
    assert(not lab_groups[m.object.group] or lab_groups[m.object.group] == sec, sec .. " follows its own leader")
    lab_groups[m.object.group] = sec
    assert(field(npc, "custom_data") == "scripts\\wotm_lab.ltx", npc .. " knows its post")
    assert(m.object.rank >= lab_ranks[rank][1] and m.object.rank <= lab_ranks[rank][2], npc .. " has its rank")
    assert(loadouts:find("\n" .. npc .. " = " .. (npc:find("ecolog") and "ecolog_" or "killer_") .. rank .. "\n", 1, true), npc .. " has the guns of its rank")
    assert((npc:find("ecolog") ~= nil) == (sec:find("eco") ~= nil), npc .. " is in the right squad")
  end
  assert(table.concat(who, " ") == fighters, sec .. " is " .. fighters)
  assert(field("wotm_lab_" .. sec, "story_id") == "wotm_lab_" .. sec, sec .. " is safe from the despawner")
  assert(field("wotm_lab_" .. sec, "faction") == (sec:find("eco") and "ecolog" or "killer"), sec .. " has its faction")
  assert(posts:find("{=check_squad_name(wotm_lab_" .. sec .. ")} beh@" .. sec, 1, true) or posts:find(", beh@" .. sec .. "\n", 1, true), sec .. " has a post")
  local base, spot = posts:match("%[beh@" .. sec .. "%]:beh@([%w_]+)\npt1 = (%d+),600000,guard | look:")
  assert(tonumber(spot) == s.lvid, sec .. " starts where it appears, on the same floor")
  assert(base == ((sec:find("^eco") or sec:find("^merc[678]$")) and "keeps_post" or "base"), sec .. ": the hall and its two ends wait, the rest overwhelm the player")
end
holds("merc1", "legend legend legend legend legend")
for _, sec in ipairs({"merc3", "merc4", "merc5"}) do holds(sec, "master master master veteran veteran") end
for _, sec in ipairs({"merc6", "merc7", "merc8"}) do holds(sec, "legend legend") end
holds("eco1", "experienced trainee") holds("eco2", "veteran experienced") holds("eco3", "veteran trainee") holds("eco4", "veteran experienced")
holds("eco5", "master experienced experienced experienced")
assert(count("^wotm_lab_") == placed, "nobody else, and nobody at the exits yet")

-- In the first run nearly everybody ran to the elevator, in the second nobody did: too hard there, then far too easy
assert(posts:find("\n[beh@keeps_post]:beh@base\ncombat_ignore_cond = {=wotm_keeps_post} true, false\ncombat_ignore_keep_when_attacked = true\n", 1, true), "the guards ask before they give chase, also after a hit")
local function ignores(sec, player_away, guard_away, sees)
  local p = squads[sec].pos
  env.get_object_squad = function() return squads[sec] end
  local function at(d) return function() return vec(p.x, p.y - d, p.z) end end -- X-16 goes down
  return env.xr_conditions.wotm_keeps_post({id = function() return 0 end, position = at(player_away)}, {position = at(guard_away), see = function() return sees end})
end
assert(ignores("wotm_lab_merc6", 30, 0, false), "shots elsewhere call nobody away")
assert(not ignores("wotm_lab_merc6", 20, 0, false), "but near his post a guard goes looking")
assert(ignores("wotm_lab_merc6", 20, 13, false), "not away from it, though")
assert(not ignores("wotm_lab_merc6", 60, 13, true), "whoever he sees, he fights")
assert(ignores("wotm_lab_merc6", 60, 13, false), "but X-16's guards don't chase him through the lab, as the factory's do")
for _, hit in ipairs({"npc_on_hit_callback", "squad_on_npc_death"}) do
  now = now + 60000
  if hit == "npc_on_hit_callback" then callbacks[hit]({}, 1) else callbacks[hit](squads.wotm_lab_merc6, {}) end
  assert(not ignores("wotm_lab_merc6", 60, 0, false) and ignores("wotm_lab_eco1", 60, 0, false), "who shoots a guard from the dark has his squad after him, and nobody else")
  now = now + 31000
  assert(ignores("wotm_lab_merc6", 60, 0, false), "until they lose him")
end
env.get_object_squad = function() end
callbacks.npc_on_hit_callback({}, 1)
assert(not env.xr_conditions.wotm_keeps_post({}, {}), "everybody else in the Zone is GAMMA's")

assert(not offered("wotm_prophet_lab_data"), "nothing to hand over yet")
inv.wotm_lab_data = item("wotm_lab_data")
lab() lab()
holds("exit1", "legend master master master") holds("exit2", "master veteran veteran veteran")
assert(count("^wotm_lab_") == placed and target() == "wotm_prophet" and text() == "st_wotm_lab_quest_return", "both ways out are held, and the marker leads to the Vessel")
inv.wotm_lab_data = nil
lab()
assert(count("^wotm_lab_") == placed and target() == "wotm_lab_data", "a dropped case is marked again and brings nobody new")

level_name, inv.wotm_lab_data, inv.rifle = "pripyat", item("wotm_lab_data"), nil
assert(not info[quest_done], "still open")
given, released = {}, {}
talk("wotm_prophet_lab_data")
assert(info[quest_done] and money == 30000 and table.concat(given, " ") == "mono_kit wpn_wotm_ak12" and released.wotm_lab_data, "30,000 RU, the kit and a rifle for it")
assert(goodwill.monolith == 200 and goodwill.greh == 200 and told == 2, "200 goodwill with the Monolith and with Sin")
assert(count("^wotm_lab_") == 0, "the survivors are gone")
assert(respawns("x162_st_burer"), "and the mutants may come back")
for _, rifle in ipairs({"wpn_wotm_ak12", "wpn_wotm_ak12_acog", "wpn_wotm_ak12_mono_kit"}) do
  info.wotm_lab_done, given, inv.rifle, inv.wotm_lab_data = nil, {}, item(rifle), item("wotm_lab_data")
  talk("wotm_prophet_lab_data")
  assert(table.concat(given, " ") == "mono_kit", "no second rifle for a player with " .. rifle)
end
inv.rifle, inv.wotm_lab_data = nil, nil
assert(not offered("wotm_prophet_lab_data"), "paid once")
for _, d in ipairs({"lab", "lab_data"}) do assert(char:find("<actor_dialog>wotm_prophet_" .. d .. "<", 1, true), "the Vessel says " .. d) end
info.wotm_lab_done, info.wotm_left_monolith = nil, true
assert(respawns("x162_st_burer"), "leaving the Monolith frees X-16 too")
faction = "stalker"
assert(lab() == "fail", "and fails the quest")
info.wotm_left_monolith, faction = nil, "monolith"

-- Quest 4: Broken Convoy
info.wotm_lab_done = nil
assert(not offered("wotm_prophet_convoy"), "quest 3 comes first")
info.wotm_lab_done, squads, given, released, item_at = true, {}, {}, {}, {}
goodwill.monolith, goodwill.greh, told, money, army, enemy = 0, 0, 0, 0, -500, "army"
talk("wotm_prophet_convoy")
assert(tasks[#tasks] == "wotm_convoy_quest<wotm_prophet" and not offered("wotm_prophet_convoy") and #given == 0, "the Vessel sends the player once")
open("wotm_convoy_quest")
local convoy = assert(env.task_status_functor[quest:match("\nstatus_functor = ([%w_]+)")], "the steps run")
target = assert(env.task_functor[quest:match("\ntarget_functor = ([%w_]+)")], "the marker follows them")
env.SIMBOARD.smarts_by_names.gar_smart_terrain_1_7 = {id = "outpost"}
level_name = "l01_escape"
assert(convoy() == nil and not next(squads) and target() == "outpost" and text() == "st_wotm_convoy_quest_search", "nothing happens before Garbage, the marker leads there")
level_name = "l02_garbage"
convoy() convoy() convoy()
local truck = assert(item_at.wotm_convoy_truck, "the truck is there")
assert(truck.angle.x < 0 and truck.angle.z > 0, "the truck leans with the ground")
local items = read("configs/items/items/items_wotm.ltx")
local bones = items:match("%[wotm_convoy_truck%]:physic_object\n[^%[]-fixed_bones%s*= ([^\n]+)")
assert(select(2, bones:gsub(",", "")) == 42 and bones:find("^root,"), "all 43 bones of the truck are fixed, or its doors and wheels would swing")
assert(item_at.wotm_convoy_uniform and item_at.wotm_convoy_armor and target() == "wotm_convoy_uniform", "both cases lie there")
local function weight(sec) return items:match("%[" .. sec .. "%]:tch_quest\n[^%[]-\ninv_weight%s*= ([%d.]+)") end
assert(weight("wotm_convoy_uniform") == "9.4" and weight("wotm_convoy_armor") == "8.5", "and they are heavy")

local orders = read("configs/scripts/wotm_convoy.ltx")
local function comes(sec, fighters) -- like holds above: where the user marked it, ranked, armed and safe from the despawner
  local s, who = assert(squads["wotm_convoy_" .. sec], sec .. " is there"), {}
  for i, m in ipairs(s.npcs) do
    local npc = m.object.section
    who[i] = npc:match("_(%a+)$")
    assert(field(npc, "custom_data") == "scripts\\wotm_convoy.ltx", npc .. " has its orders")
    assert(m.object.rank >= lab_ranks[who[i]][1] and m.object.rank <= lab_ranks[who[i]][2], npc .. " has its rank")
    assert(loadouts:find("\n" .. npc .. " = army_" .. who[i] .. "\n", 1, true), npc .. " has the guns of its rank")
  end
  assert(table.concat(who, " ") == fighters, sec .. " is " .. fighters)
  assert(field("wotm_convoy_" .. sec, "story_id") == "wotm_convoy_" .. sec and field("wotm_convoy_" .. sec, "faction") == "army", sec .. " is the army's")
end
for n = 1, 4 do
  comes("guard" .. n, "master veteran veteran veteran")
  assert(orders:find("{=check_squad_name(wotm_convoy_guard" .. n .. ")} beh@guard" .. n .. ",", 1, true), "guard" .. n .. " has a post")
  local base, spot = orders:match("%[beh@guard" .. n .. "%]:beh@([%w_]+)\npt1 = (%d+),600000,guard | look:")
  assert(tonumber(spot) == squads["wotm_convoy_guard" .. n].lvid and base == (n == 1 and "base" or "attacks"), "guard1 stays with the truck, the others leave their posts in the fight")
end
assert(count("^wotm_convoy_") == 4, "the help waits for the guards to die")
assert(orders:match("%[beh@guard1%][^%[]+"):find("\ncombat_ignore_cond = {=wotm_keeps_post} true, false\ncombat_ignore_keep_when_attacked = true\n", 1, true), "guard1 keeps his post like X-16's guards")
assert(ignores("wotm_convoy_guard1", 30, 0, false) and not ignores("wotm_convoy_guard1", 60, 13, true), "around the mark of the convoy")
assert(orders:find("\n[beh@attacks]:beh@base\non_info = {+wotm_convoy_alarm} beh@attack\n", 1, true) and orders:match("%[beh@attack%]([^%[]+)"):find("commander, actor\n", 1, true), "the others go after the player on the alarm")
assert(orders:match("\nactive = [^\n]+"):find(", beh@attack$"), "the help does so at once")

local function by(id) return {id = function() return id end} end
callbacks.npc_on_hit_callback({}, 1, nil, by(77))
callbacks.squad_on_npc_death(squads.wotm_convoy_guard4, {}, {id = 77})
callbacks.squad_on_npc_death(squads.wotm_convoy_guard4, {}, nil)
assert(not info.wotm_convoy_alarm, "a fight with the outpost's loners sends nobody after a player who is far away")
env.get_object_squad = function() return {section_name = function() return "army_sim_squad" end} end
callbacks.npc_on_hit_callback({}, 1, nil, by(0))
assert(not info.wotm_convoy_alarm, "nor does a shot at other soldiers")
env.get_object_squad = function() return squads.wotm_convoy_guard1 end
callbacks.npc_on_hit_callback({}, 1, nil, by(0))
assert(info.wotm_convoy_alarm, "a shot by the player does")
info.wotm_convoy_alarm = nil
callbacks.squad_on_npc_death(squads.wotm_convoy_guard2, {}, {id = 0})
assert(info.wotm_convoy_alarm, "also one that kills")
info.wotm_convoy_alarm = nil
callbacks.actor_on_before_hit({draftsman = item("army_sim_veteran")}); callbacks.actor_on_before_hit({})
assert(not info.wotm_convoy_alarm, "other soldiers and falls are not their fight")
callbacks.actor_on_before_hit({draftsman = item("wotm_convoy_veteran")})
assert(info.wotm_convoy_alarm, "whom one of them shoots, all of them hunt")
for _, rank in ipairs({"veteran", "master", "legend"}) do assert(env.surge_manager_ignore_npc.ignore_npc["wotm_convoy_" .. rank], "no emission kills them, that would call the help") end
env.get_object_squad = function() end

local exposed
env.character_community = function() return "actor_" .. looks end
env.gameplay_disguise.expose_actor = function(_, comm, enemies) assert(comm == "army" and enemies, "costs nothing: they are enemies already"); exposed = true; looks = "monolith" end
local function takes(sec, disguise) -- is the player found out, with the guards after them?
  looks, exposed, info.wotm_convoy_alarm = disguise, false, nil
  callbacks.actor_on_item_take(item(sec))
  assert(exposed == (info.wotm_convoy_alarm or false), "whoever is found out has the squads after them")
  return exposed
end
assert(not callbacks.actor_on_item_take, "a loading save hands the player all they carry, that is not taking a case")
callbacks.actor_on_first_update()
looks = "dolg"; convoy()
assert(looks == "dolg", "GAMMA's disguises hold on the way to the truck")
for _, sec in ipairs({"wotm_convoy_uniform", "wotm_convoy_armor"}) do
  assert(takes(sec, "dolg") and takes(sec, "ecolog"), "but only soldiers may take a case")
  assert(not takes(sec, "army") and looks == "army", "a soldier walks away with it")
  assert(not takes(sec, "monolith"), "nothing to find out without a disguise")
end
assert(not takes("bread", "dolg"), "other things are nobody's business")
level_name = "pripyat"
assert(not takes("wotm_convoy_uniform", "dolg"), "nor is a case dropped on the way home")
level_name, looks = "l02_garbage", "monolith"

army = -510; convoy()
assert(army == -500, "killing the soldiers costs no goodwill")
squads.wotm_convoy_guard1, squads.wotm_convoy_guard2, squads.wotm_convoy_guard3 = nil, nil, nil
local last = squads.wotm_convoy_guard4.npcs
last[1].object.dead = true
convoy()
assert(count("help") == 0, "three guards still manage without help")
for i = 2, 4 do last[i].object.dead = true end
assert(not takes("wotm_convoy_armor", "dolg"), "dead guards find nobody out")
last[3].object.dead, last[4].object.dead = false, false
assert(takes("wotm_convoy_armor", "dolg"), "the last two do")
looks = "monolith"
convoy() convoy()
last[3].object.dead, last[4].object.dead = true, true
assert(takes("wotm_convoy_armor", "dolg"), "and so does the help")
looks = "monolith"
local first, second = squads.wotm_convoy_help1.npcs[1].object.group, squads.wotm_convoy_help2.npcs[1].object.group
assert(first ~= second and math.min(first, second) > last[1].object.group, "the help shares no engine group with the guards still alive")
comes("help1", "legend master master master") comes("help2", "legend master master master")

assert(not offered("wotm_prophet_convoy_cases"), "nothing to hand over yet")
inv.wotm_convoy_uniform = item("wotm_convoy_uniform")
assert(target() == "wotm_convoy_armor" and text() == "st_wotm_convoy_quest_search" and not offered("wotm_prophet_convoy_cases"), "one case is not enough")
inv.wotm_convoy_armor = item("wotm_convoy_armor")
assert(target() == "wotm_prophet" and text() == "st_wotm_convoy_quest_return", "the marker leads to the Vessel")
level_name = "pripyat"
assert(not info[quest_done], "still open")
talk("wotm_prophet_convoy_cases")
assert(info[quest_done] and money == 20000 and #given == 0 and released.wotm_convoy_uniform and released.wotm_convoy_armor, "20,000 RU for both cases")
assert(goodwill.monolith == 200 and goodwill.greh == 200 and told == 2, "200 goodwill with the Monolith and with Sin")
assert(count("^wotm_convoy_") == 0 and released.wotm_convoy_truck, "the survivors and the truck are gone")
assert(not offered("wotm_prophet_convoy_cases"), "paid once")
assert(info.wotm_convoy_alarm, "quest 5 still sees that it came to a fight")
inv.wotm_convoy_uniform, inv.wotm_convoy_armor = nil, nil
for _, d in ipairs({"convoy", "convoy_cases"}) do assert(char:find("<actor_dialog>wotm_prophet_" .. d .. "<", 1, true), "the Vessel says " .. d) end
info.wotm_convoy_done, info.wotm_left_monolith, faction = nil, true, "stalker"
released = {}
assert(convoy() == "fail" and released.wotm_convoy_truck, "leaving the Monolith fails the quest, the truck goes too")
item_at.wotm_convoy_truck, released = nil, {}
env.get_story_se_item = function() end
assert(convoy() == "fail" and not released.wotm_convoy_truck, "also before there is a truck")
env.get_story_se_item = find_item
info.wotm_left_monolith, faction = nil, "monolith"
squads = factory

-- Quest 5: The Captain
local KUZNETSOV = "agr_smart_terrain_1_6_near_2_military_colonel_kovalski"
squads, level_name, info.wotm_convoy_done, info.wotm_convoy_alarm = {}, "l11_pripyat", nil, nil
assert(not offered("wotm_prophet_captain"), "quest 4 comes first")
info.wotm_convoy_done = true
local here = vec(1, 2, 3)
env.db.actor.position = function() return here end
env.db.actor.level_vertex_id = function() return 10 end
env.SIMBOARD.smarts_by_names.agr_smart_terrain_1_6_near_2 = {id = "headquarters"}
local colonel, brought_back, forgotten = {id = 9, alive = function(o) return not o.dead end}, 0, nil
env.get_story_se_object = function(sid) if sid == KUZNETSOV then return colonel end return squads[sid] end
env.get_story_object_id = function(sid) return (sid == "wotm_prophet" or sid == KUZNETSOV or sid == "wotm_spy" and squads.wotm_spy_squad or squads[sid]) and sid end
env.story_objects = {unregister = function(id) forgotten = id end}
env.SIMBOARD.create_squad = function(_, smart, sec) assert(smart.id == "headquarters" and sec == KUZNETSOV .. "_squad"); brought_back = brought_back + 1 end
local captain_step
local online, saved, companions, set_up, dismissed = {}, {}, {}, 0, 0
env.game_object = {friend = 0, neutral = 1, enemy = 2}
env.get_story_object = function(sid) return online[sid] end
env.se_load_var = function(id, name, key) return saved[id .. name .. key] end
env.se_save_var = function(id, name, key, value) saved[id .. name .. key] = value end
env.get_object_squad = function(npc) return npc.squad end
env.sim_offline_combat = {task_squads = {}}
env.db.storage = {[5] = {}, [6] = {}}
env.axr_companions = {companion_squads = companions,
  setup_companion_logic = function(npc, st, loaded, stays) assert(st == env.db.storage[npc:id()] and not loaded and stays); set_up = set_up + 1 end,
  dismiss_special_squad = function(squad) companions[squad.id] = nil; dismissed = dismissed + 1 end}
local function comes_online(sec, id) -- the only member of its squad
  local npc = {health = 1, liking = 2, at = here, squad = assert(squads[sec .. "_squad"], sec .. " is there"), section = function() return sec end, id = function() return id end, name = function() return sec end,
    relation = function(o, who) assert(who == env.db.actor); return o.liking end, force_set_goodwill = function(o, n, who) assert(n == 1000 and who == env.db.actor); o.liking = 0 end,
    position = function(o) return o.at end, level_vertex_id = function() return 30 end, game_vertex_id = function() return 40 end,
    set_health_ex = function(o, h) o.health = h end}
  online[sec] = npc
  callbacks.npc_on_net_spawn(npc)
  return npc
end
local function goes_with_player(npc, others) -- the spy's whole contract, before and after the swap; others join with him
  local before = set_up
  captain_step() captain_step()
  assert(set_up == before + 1 + (others or 0) and companions[npc.squad.id] == npc.squad and env.se_load_var(npc:id(), npc:name(), "companion") and env.se_load_var(npc:id(), npc:name(), "companion_cannot_dismiss"), "one companion, for as long as the quest wants")
  assert(env.sim_offline_combat.task_squads[npc.squad.id], "no fights without the player")
  npc.liking = 2; captain_step()
  assert(npc.liking == 0, "a disguise doesn't cost his friendship")
  local flags = {}
  callbacks.on_enemy_eval(npc, env.db.actor, flags)
  assert(flags.override and flags.result == false, "he never fights the player")
  flags = {}
  callbacks.on_enemy_eval(npc, {id = function() return 77 end, section = function() return "boar_weak" end}, flags); callbacks.on_enemy_eval(item("sim_default_monolith_3"), env.db.actor, flags)
  assert(not flags.override, "everything else is GAMMA's business")
  local function hit(power) return env.CAI_Stalker__BeforeHitCallback(npc, {power = power}, 0) end
  assert(hit(1) == false and npc.health == 0.9, "GAMMA never gets to hurt him, but it does hurt")
  hit(100)
  assert(npc.health == 0.05, "he goes down, whatever hits him")
  hit(100)
  assert(npc.health == 0.05, "and nothing finishes him off")
  npc.health = 0.25; hit(100)
  assert(npc.health == 0.25, "hits on the ground don't keep him there")
  npc.health = 0.35; hit(0.6)
  assert(npc.health == 0.05, "each time for as long")
  assert(env.xr_wounded.action_wounded.execute({object = npc}) == "down" and env.xr_wounded.action_wounded.execute({object = item("sim_default_monolith_3")}) == "grenade", "no grenade for the player who helps him")
  local sec = npc:section()
  assert(field(sec, "story_id") == sec and field(sec .. "_squad", "story_id") == sec .. "_squad", "neither psi storms nor GAMMA's despawner take him")
  assert(#npc.squad.npcs == 1 and npc.squad.npcs[1].object.section == sec, "alone")
  assert(profile:find('<character id="' .. field(sec, "character_profile") .. '">', 1, true), sec .. " has a character")
end
local function hits_kuznetsov() return env.CAI_Stalker__BeforeHitCallback(item(KUZNETSOV), {power = 1}, 0) end

-- without any aggression in quest 4 the captain has 8 men, with any 16
local function escort(alarm)
  squads, info.wotm_captain_given, info.wotm_convoy_alarm = {}, nil, alarm
  talk("wotm_prophet_captain")
  local who = {}
  for i, m in ipairs(squads.wotm_captain_squad.npcs) do
    local sec = m.object.section
    who[i] = sec:match("_(%a+)$")
    assert(loadouts:find("\n" .. sec .. " = army_" .. (i == 1 and "master" or who[i]) .. "\n", 1, true), sec .. " is armed")
    assert(field(sec, "custom_data") == "scripts\\wotm_captain.ltx", sec .. " walks along")
    assert(env.surge_manager_ignore_npc.ignore_npc[sec], "no emission does the player's work")
    if i > 1 then assert(m.object.rank >= lab_ranks[who[i]][1] and m.object.rank <= lab_ranks[who[i]][2], sec .. " has its rank") end
    assert(m.spawned.x == 384.3463 and squads.wotm_captain_squad.at[i] == 839571, "level vertices of a level that isn't loaded would crash the game")
  end
  return table.concat(who, " ")
end
assert(escort(true) == "captain" .. (" legend"):rep(4) .. (" master"):rep(8) .. (" veteran"):rep(4), "the army is on alert")
assert(escort(nil) == "captain" .. (" master"):rep(4) .. (" veteran"):rep(4), "nobody expects anything")
assert(brought_back == 0, "Kuznetsov lives")
local buried -- alife_release would do nothing for him: the dead have no squad
env.safe_release_manager = {release = function(se_obj) assert(type(se_obj.id) == "number"); buried = se_obj end}
colonel.dead = true; escort(nil)
assert(brought_back == 1 and forgotten == 9 and buried == colonel, "without a colonel the quest could not end")
colonel = nil; escort(nil)
assert(brought_back == 2, "also when his body is gone")
colonel = {id = 9, alive = function() return true end}

assert(tasks[#tasks] == "wotm_captain_quest<wotm_prophet" and not offered("wotm_prophet_captain"), "the Vessel sends the player once")
open("wotm_captain_quest")
captain_step = assert(env.task_status_functor[quest:match("\nstatus_functor = ([%w_]+)")], "the steps run")
target = assert(env.task_functor[quest:match("\ntarget_functor = ([%w_]+)")], "the marker follows them")
captain_step()
assert(set_up == 0, "nothing to do while the spy is not there")
callbacks.npc_on_net_spawn(item("sim_default_monolith_3"))
assert(not callbacks.on_enemy_eval, "without a companion of ours the game has nobody to ask us about")
goes_with_player(comes_online("wotm_spy", 5))
assert(hits_kuznetsov() == false, "the quest needs Kuznetsov")
assert(env.CAI_Stalker__BeforeHitCallback(item("wotm_prophet"), {power = 1}, 0) == "GAMMA's", "nobody else is spared")

-- on the road
local captain = squads.wotm_captain_squad
captain_step()
assert(target() == "wotm_captain_squad" and text() == "st_wotm_captain_quest_hunt", "the marker leads to the captain")
assert(captain.scripted_target == tostring(captain.id) and env.sim_offline_combat.task_squads[captain.id], "he stays in Darkscape, and nobody else kills him there")
local road = assert(io.open("00 - Base/gamedata/configs/scripts/wotm_captain.ltx")):read("*a")
assert(road:find("\ntarget = {!is_squad_commander} commander, {=wotm_hunts_player} actor, waypoint\n", 1, true) and road:find("\npath_end = reverse\n", 1, true), "the captain leads them up and down")
assert(tonumber(road:match("\npt1 = (%d+)")) == captain.at[1], "they appear where the road starts")
for i = 1, 10 do
  local pause = assert(road:match("\npt" .. i .. " = %d+,(%-?%d+),guard\n"), "spot " .. i)
  assert((pause == "15000") == (i == 1 or i == 10), "they rest at both ends only")
end

-- the fight
level_name, enemy, army = "k01_darkscape", "army", 300
captain_step()
army = 200; captain_step()
assert(army == 200, "goodwill changes as usual while he is far away")
captain.online = true; captain_step()
army = 60; captain_step()
assert(army == 200, "killing him and his men costs none")
local hunts = assert(env.xr_conditions.wotm_hunts_player)
now = now + 60000
assert(not hunts(), "a player in disguise can walk along")
callbacks.npc_on_hit_callback({squad = captain}, nil, nil, {id = function() return 77 end})
assert(not hunts(), "a mutant's bite is not the player's fault")
callbacks.npc_on_hit_callback({squad = captain}, nil, nil, {id = function() return 0 end})
assert(hunts(), "hit by the player, they come, also when they don't see who shoots")
now = now + 60000
assert(not hunts(), "then they go on")

-- the swap
local dark
env.level.add_pp_effector = function(name) assert(name == "fade_in_out.ppe"); dark = true end
events.wotm_fade, events[1] = nil, nil
squads.wotm_captain_squad, army = nil, 190
local spy, talking = online.wotm_spy, true
env.db.actor.is_talking = function() return talking end
assert(not offered("wotm_spy_captain"), "not while one of them is alive")
captain_step()
assert(army == 200 and offered("wotm_spy_captain") and text() == "st_wotm_captain_quest_swap", "the last kill is free too")
army = 190; captain_step()
assert(army == 190, "later ones are not")
assert(not dark and squads.wotm_spy_squad and target() == "wotm_spy", "nothing happens until the player says so, there may be others to fight")
talk("wotm_spy_captain")
assert(not offered("wotm_spy_captain") and text() == "st_wotm_captain_quest_deliver", "asked once")
captain_step()
assert(not dark, "the player can read to the end")
talking, online.wotm_spy = false, nil; captain_step()
assert(not dark, "the swap waits for the spy")
online.wotm_spy = spy; captain_step()
assert(dark and squads.wotm_spy_squad and not squads.wotm_impostor_squad, "the screen fades first")
dark = nil; captain_step()
assert(not dark, "once")
local hung_up; env.db.actor.stop_talk = function() talking, hung_up = false, true end
talking = true -- they spoke to him again in the dark
assert(events[1]() == true and hung_up and not squads.wotm_spy_squad and dismissed == 1 and not companions[spy.squad.id], "in the dark the spy goes")
online.wotm_spy = nil
callbacks.on_enemy_eval = nil -- as after loading a save
goes_with_player(comes_online("wotm_impostor", 6))
assert(field("wotm_impostor_squad", "faction") == "army" and field("wotm_impostor", "character_profile") == field("wotm_captain", "character_profile"), "and the captain is back, face, voice and all")
assert(not squads.wotm_captain_squad, "no second captain")

-- Kuznetsov
assert(target() == KUZNETSOV and text() == "st_wotm_captain_quest_deliver", "the marker leads to Kuznetsov")
level_name = "l03_agroprom"
looks = "army"
assert(offered("wotm_kuznetsov_soldier") and not offered("wotm_kuznetsov_guide"), "a soldier is the last one of the escort")
looks = "dolg"
assert(offered("wotm_kuznetsov_guide") and not offered("wotm_kuznetsov_soldier"), "anybody else a guide")
online.wotm_impostor.at = vec(1, 2, 30)
assert(not offered("wotm_kuznetsov_guide"), "nothing to say without the captain")
online.wotm_impostor.at = here
assert(not offered("wotm_prophet_captain_planted"), "nothing to report yet")
talk("wotm_kuznetsov_guide")
assert(not offered("wotm_kuznetsov_guide") and not offered("wotm_kuznetsov_soldier"), "once")
assert(info.wotm_captain_guide, "Kuznetsov remembers a guide, who can't live to the end of the quest line")
info.wotm_captain_planted, info.wotm_captain_guide, looks = nil, nil, "army"
talk("wotm_kuznetsov_soldier")
assert(info.wotm_captain_planted and not info.wotm_captain_guide, "a soldier can")
assert(target() == "wotm_prophet" and text() == "st_wotm_captain_quest_return", "the marker leads to the Vessel")
talking = true
captain_step()
assert(not dark, "the player can read to the end")
talking = false; captain_step()
assert(dark and events[1]() == true and not squads.wotm_impostor_squad and dismissed == 2, "then the captain is gone")
dark, online.wotm_impostor = nil, nil; captain_step()
assert(not dark and hits_kuznetsov() == "GAMMA's", "and all is as before")
goodwill.monolith, goodwill.greh, told, money, given = 0, 0, 0, 0, {}
assert(not info[quest_done], "still open")
talk("wotm_prophet_captain_planted")
assert(info[quest_done] and money == 30000 and #given == 0 and liked(1), "30,000 RU, 150 goodwill with the Monolith and with Sin")
assert(not offered("wotm_prophet_captain_planted"), "paid once")
for _, d in ipairs({"captain", "captain_planted"}) do assert(char:find("<actor_dialog>wotm_prophet_" .. d .. "<", 1, true), "the Vessel says " .. d) end
for _, who in ipairs({"wotm_spy", "wotm_captain"}) do
  local c = assert(char:match('<specific_character id="' .. who .. '"(.-)</specific_character>'), who .. " exists")
  has_text(c:match("<name>([%w_]+)")); has_text(c:match("<bio>([%w_]+)"))
  assert(profile:find("<specific_character>" .. who .. "<", 1, true) and c:find("<actor_dialog>dm_is_actor_companion_dialog<", 1, true), who .. " takes orders and gifts")
end
assert(loadouts:find("\nwotm_spy = monolith_veteran\n", 1, true) and loadouts:find("\nwotm_impostor = army_master\n", 1, true), "he brings a gun")

-- leaving the Monolith ends it at any point
info.wotm_captain_dead, info.wotm_captain_taken, info.wotm_captain_planted = nil, nil, nil
squads, level_name = {}, "l11_pripyat"
escort(nil)
comes_online("wotm_spy", 5); captain_step()
faction = "stalker"
assert(captain_step() == "fail" and not next(squads) and not next(companions), "nobody stays behind")
assert(hits_kuznetsov() == "GAMMA's", "and nobody needs Kuznetsov any more")
info.wotm_left_monolith, faction, online = nil, "monolith", {}
assert(captain_step() == nil, "the test goes on")
squads = factory

-- The finale: the Vessel leaves the Zone. Quest 5 ended with a guide or a soldier, and that alone decides how this one ends
do
local FULL = {wotm_prophet_called = true, wotm_prophet_met = true, wotm_marked = true, wotm_plans_done = true, wotm_captain_given = true, wotm_captain_planted = true}
local achieved, prophet, dead_bodies, travelled = {}, nil, {}, nil
local pages, guide_ready = {}, true
env.ui_pda_encyclopedia_tab = {
  unlock_article = function() error("Voiced Actor Refined crashes when it is called directly") end,
  create_interaction = function(kind, key)
    local page = read("configs/plugins/mod_encyclopedia_interactivity_wotm.ltx"):match("%[encyclopedia_interactivity_" .. kind .. "%][^%[]-\n" .. key .. " = ([%w_]+)")
    if guide_ready then pages[#pages + 1] = page; pages[page] = true end
  end,
  is_unlocked_article = function(id) return pages[id] or false end}
env.SendScriptCallback = function(name, id, message) assert(name == "actor_on_achievement_earned"); has_text(message); achieved[#achieved + 1] = id end
local unlocked = {}
env.wotm_drops = {unlock = function(ending) unlocked[ending] = true end}
env.get_story_object_id = function(sid)
  if sid == "wotm_prophet" then return prophet and sid end
  return (sid == KUZNETSOV or sid == "lider_monolith_haron" or sid == "val_space_restrictor_to_darkscape" or squads[sid .. "_squad"] or squads[sid]) and sid
end
env.ChangeLevel = function(pos, lvid, gvid) travelled = {pos = pos, lvid = lvid, gvid = gvid} end
env.xr_effects.kill_squad = function(actor, _, p) assert(actor == env.db.actor); for _, m in ipairs(squads[p[1]].npcs) do m.object.dead = true; dead_bodies[#dead_bodies + 1] = m.id end end
env.level.add_pp_effector = function(name) if name == "fade_in_out.ppe" then dark = true else jolts = jolts + 1 end end
goodwill.army = 0
local step, target
local function members() -- the game knows only those near the player; the Vessel and the captain have their own objects
  env.level.object_by_id = function(id)
    for _, s in pairs(squads) do for _, m in ipairs(s.npcs) do
      if m.id == id then
        m.online = m.online or {squad = s, health = 1, liking = 2, section = m.object.section_name, id = function() return id end, name = function() return "npc" .. id end,
          alive = function() return not m.object.dead end, relation = function(o) return o.liking end, force_set_goodwill = function(o) o.liking = 0 end}
        env.db.storage[id] = env.db.storage[id] or {}
        return m.online
      end
    end end
  end
end
local function set_out(guide) -- to the moment the Vessel and his brothers are with the player
  info = {}; for i in pairs(FULL) do info[i] = true end
  info.wotm_captain_guide = guide
  squads, online, dark, talking, level_name, looks, army, enemy = {}, {}, nil, false, "l11_pripyat", "monolith", 100, "army"
  for id in pairs(companions) do companions[id] = nil end
  for k in pairs(saved) do saved[k] = nil end
  for id in pairs(env.db.storage) do if id > 6 then env.db.storage[id] = nil end end
  prophet = {id = function() return 3 end, section = function() return "wotm_prophet" end, position = function() return here end, level_vertex_id = function() return 30 end, game_vertex_id = function() return 40 end}
  online.wotm_prophet, achieved, dead_bodies, travelled, forgotten = prophet, {}, {}, nil, nil
  assert(not offered("wotm_prophet_finale"), "quest 5 comes first")
  info.wotm_captain_done = true
  talk("wotm_prophet_finale")
  assert(not offered("wotm_prophet_finale"), "asked once")
  open("wotm_finale_quest")
  step = assert(env.task_status_functor[quest:match("\nstatus_functor = ([%w_]+)")], "the steps run")
  target = assert(env.task_functor[quest:match("\ntarget_functor = ([%w_]+)")], "the marker follows them")
  members()
  talking = true; step()
  assert(not dark, "the player can read to the end")
  talking = false; step()
  assert(dark and not squads.wotm_prophet_escort_squad, "the screen fades first")
  local by_squad = env.alife_object
  env.alife_object = function(id) return id == 3 and prophet and {id = 3} or by_squad(id) end
  env.safe_release_manager.release = function(o) assert(o.id == 3); prophet, online.wotm_prophet = nil, nil end -- alife_release does nothing for him, he has no squad
  assert(events[1]() == true, "in the dark")
  env.alife_object = by_squad
  assert(not prophet and forgotten == 3 and squads.wotm_prophet_escort_squad and squads.wotm_brothers_squad, "one Vessel, now with a squad")
  for _, v in ipairs(squads.wotm_brothers_squad.at) do assert(v ~= squads.wotm_prophet_escort_squad.at[1], "nobody stands in the Vessel") end
  comes_online("wotm_prophet_escort", 5)
end
set_out(true)
assert(tasks[#tasks] == "wotm_finale_quest<lider_monolith_haron", "Charon gives it: the Vessel will be gone, and with him his tasks")
captain_step = step; goes_with_player(online.wotm_prophet_escort, 4)
assert(field("wotm_prophet_escort", "character_profile") == "wotm_prophet", "the same Vessel")
local brothers = squads.wotm_brothers_squad
assert(#brothers.npcs == 4 and companions[brothers.id] == brothers, "four brothers come along")
for _, m in ipairs(brothers.npcs) do
  assert(m.object.rank == 55000 and loadouts:find("\n" .. m.object.section .. " = monolith_legend\n", 1, true), "legends")
  assert(m.online.liking == 0 and env.CAI_Stalker__BeforeHitCallback(m.online, {power = 1}, 0) == "GAMMA's", "friends in any disguise, who can die")
end
assert(target() == "val_space_restrictor_to_darkscape" and text() == "st_wotm_finale_quest_escort", "through Dark Valley")
assert(hits_kuznetsov() == "GAMMA's", "a guide never sees Kuznetsov again")

-- who waits where; the user settled every number
local posts = read("configs/scripts/wotm_finale.ltx")
local function ranks(sec) -- L, M and V, for a squad on its mark
  local s, out = assert(squads["wotm_finale_" .. sec], sec .. " waits"), {}
  for i, m in ipairs(s.npcs) do
    local rank = m.object.section:match("^wotm_finale_(%a+)$")
    assert(m.object.rank == lab_ranks[rank][1] or m.object.rank >= lab_ranks[rank][1] and m.object.rank <= lab_ranks[rank][2], rank .. " has its rank")
    assert(field(m.object.section, "custom_data") == "scripts\\wotm_finale.ltx" and env.surge_manager_ignore_npc.ignore_npc[m.object.section], "holds its post, also through an emission")
    assert(loadouts:find("\n" .. m.object.section .. " = army_" .. rank .. "\n", 1, true), rank .. " has its guns")
    out[i] = rank:sub(1, 1):upper()
  end
  assert(field("wotm_finale_" .. sec, "faction") == "army" and field("wotm_finale_" .. sec, "story_id") == "wotm_finale_" .. sec, "safe from the despawner")
  return table.concat(out)
end
local function post(sec) -- the script places them where their logic keeps them
  assert(tonumber(posts:match("%[beh@" .. sec .. "%]:beh@hold\npt1 = (%d+),")) == squads["wotm_finale_" .. sec].lvid, sec .. " stays at its mark")
  assert(posts:find("{=check_squad_name(wotm_finale_" .. sec .. ")} beh@" .. sec, 1, true), sec .. " waits")
end
assert(posts:find("beh@cross1_4, beh@attack\n", 1, true) and not posts:find("cross2", 1, true), "the second wave has no posts and attacks right away")
local function attacks(sec) return env.xr_conditions.wotm_finale_attacks(nil, {squad = squads["wotm_finale_" .. sec]}) end
local function wipe(sec) for _, m in ipairs(squads["wotm_finale_" .. sec].npcs) do m.object.dead = true end end
assert(posts:find("\non_info = {=wotm_finale_attacks} beh@attack\n", 1, true) and posts:find("[beh@attack]\ntarget = {!is_squad_commander} commander, actor\n", 1, true), "from their posts after the player")

here, level_name = vec(145.5, 0.7, 17.3), "l04_darkvalley" -- where the player arrived on 2026-12-29, when the battle was over before they came to it
step()
assert(count("^wotm_x18") == 0, "the battle for X-18 waits for the player")
here = vec(20, 0, -130); step() step()
local fighters = {}
for sec, s in pairs(squads) do local side = sec:match("^wotm_x18_(%a+)"); if side then fighters[side] = (fighters[side] or 0) + #s.npcs end end
assert(fighters.brothers == 12 and fighters.army == 12, "the battle for X-18 is on")
for n = 1, 3 do for _, m in ipairs(squads["wotm_x18_brothers" .. n].npcs) do
  assert(m.object.rank == 42000 and loadouts:find("\n" .. m.object.section .. " = monolith_master\n", 1, true), "masters: 8 weaker ones were all dead within minutes")
end end
local function against(side, n, enemy) -- everybody of this side goes after this squad
  for i = 1, n do assert(squads["wotm_x18_" .. side .. i].scripted_target == enemy, side .. i .. " fights " .. enemy) end
end
against("army", 2, "wotm_x18_brothers1"); against("brothers", 3, "wotm_x18_army1")
local fallen = {wotm_x18_army1 = squads.wotm_x18_army1, wotm_x18_army2 = squads.wotm_x18_army2}
squads.wotm_x18_army1 = nil; step(); against("brothers", 3, "wotm_x18_army2")
squads.wotm_x18_army2 = nil; step()
for i = 1, 3 do local s = squads["wotm_x18_brothers" .. i]; assert(s.scripted_target == tostring(s.id), "the winners stay; on 2026-12-29 the last soldiers walked off") end
for name, squad in pairs(fallen) do squads[name] = squad end; step()
assert(ranks("exit_1") == "MVVV" and ranks("exit_2") == "MVVV", "8 before the exit"); post("exit_1"); post("exit_2")
assert(not attacks("exit_1"), "they wait")
local before = army; army = before - 40; step()
assert(army == before, "kills cost no goodwill")
here = squads.wotm_finale_exit_1.pos; step()
assert(attacks("exit_1") and attacks("exit_2"), "until the player comes near, then both squads come")
here = vec(500, 0, 500); step()
assert(attacks("exit_1"), "and never give up")
local exits = {}
for n = 1, 2 do
  local squad = "wotm_finale_exit_" .. n
  assert(target() == squad, "the marker leads to " .. squad)
  exits[squad], squads[squad] = squads[squad], nil
end
assert(target() == "val_space_restrictor_to_darkscape", "and on to the exit, which didn't happen in game on 2026-12-29")
for name, squad in pairs(exits) do squads[name] = squad end
assert(not env.xr_conditions.wotm_finale_attacks(nil, {}), "a dead one has no squad, which must not crash the game")

here, level_name = vec(-386.7, 1.5, 602.4), "k01_darkscape"; step() step() -- where the player arrives
local expected = {road1_1 = "MVVV", road1_2 = "MVVV", road2_1 = "MVVV", road2_2 = "MVVV", road3_1 = "MVVV", road3_2 = "LMMM", road4_1 = "MVVV", road4_2 = "LMMM", road5_1 = "LMVV", road5_2 = "LLMM",
  cross1_1 = "LMMV", cross1_2 = "LMMV", cross1_3 = "LMMV", cross1_4 = "LMMV"}
for sec, who in pairs(expected) do
  assert(ranks(sec) == who, sec .. " is " .. who); post(sec)
  assert(not attacks(sec), sec .. " waits")
  assert(env.sim_offline_combat.task_squads[squads["wotm_finale_" .. sec].id], "nobody else kills them while the player is away")
end
callbacks.npc_on_hit_callback({squad = squads.wotm_finale_road2_1}, nil, nil, {id = function() return 77 end})
assert(attacks("road2_1") and attacks("road2_2") and not attacks("road3_1"), "a shot from afar brings both squads of an encounter, and nobody else")
callbacks.squad_on_npc_death(squads.wotm_finale_road3_1, nil, nil)
assert(attacks("road3_2"), "so does a kill in one shot")
assert(not surge(), "no emission on the way")
-- the user's wish of 2026-12-30: the reinforcements come up the road, each encounter to the marks of the one before it
for sec in pairs(expected) do
  local n, i = sec:match("^road(%d)_(%d)$")
  local moves = posts:match("%[beh@" .. sec .. "%]:beh@hold\npt1 = [^\n]+\non_info2 = ([^\n]+)\n")
  local before = n and ("road%d"):format(n - 1)
  assert(moves == (n and n ~= "1" and ("{=check_squad_name(wotm_finale_%s) +wotm_finale_%s_beaten} beh@%s_%d"):format(sec, before, before, i) or nil), sec .. " comes to where the last ones fought, and stops there; the crossing is held")
end
assert(posts:match("%[beh@hold%]\n([^%[]+)"):find("\nwalk_anim = assault\n", 1, true), "they run, the player gets a break but not a long one")
local function fall(sec, n) for i = 1, n do squads["wotm_finale_" .. sec].npcs[i].object.dead = true end; step() end
for n = 1, 4 do
  local sec, had_alarm = "road" .. n, info["wotm_finale_road" .. n .. "_alarm"]
  local first, second = sec .. "_" .. 1 + n % 2, sec .. "_" .. 2 - n % 2 -- the last ones are in the one squad here, in the other there
  callbacks.npc_on_hit_callback({squad = squads["wotm_finale_" .. first]}, nil, nil, {id = function() return 77 end})
  step()
  assert(not info["wotm_finale_" .. sec .. "_beaten"], "a fight alone calls nobody")
  fall(first, 4) fall(second, 1)
  assert(not info["wotm_finale_" .. sec .. "_beaten"], "three are left: the player gets no more to fight yet (the user's wish)")
  fall(second, 2)
  assert(info["wotm_finale_" .. sec .. "_beaten"] and not info["wotm_finale_road" .. n + 1 .. "_beaten"], "two are left: the next ones come, and nobody else")
  for _, squad in ipairs({first, second}) do for _, m in ipairs(squads["wotm_finale_" .. squad].npcs) do m.object.dead = nil end end
  info["wotm_finale_" .. sec .. "_alarm"] = had_alarm
end
local coming, mark = squads.wotm_finale_road5_1, squads.wotm_finale_road5_1.position
coming.position = here; step()
assert(attacks("road5_1") and attacks("road5_2"), "they notice the player where they are, not only at their mark")
coming.position, info.wotm_finale_road5_alarm = mark, nil

-- the captain, one of the soldiers for everybody but the player
local impostor = comes_online("wotm_impostor", 6)
step()
assert(impostor.liking == 0, "he can be talked to")
local road = {}
for n = 1, 10 do -- the user's wish of 2026-12-29: one squad at a time
  local squad = ("wotm_finale_road%d_%d"):format(math.ceil(n / 2), 2 - n % 2)
  assert(target() == squad, "the marker leads to " .. squad)
  if n == 10 then
    info.wotm_finale_cross1_alarm = true
    assert(target() ~= squad, "a fight at the crossing comes first")
    info.wotm_finale_cross1_alarm = nil
  end
  road[squad], squads[squad] = squads[squad], nil -- the game removes a dead squad
end
assert(target() == "wotm_impostor", "then to the captain at the crossing")
for name, squad in pairs(road) do squads[name] = squad end
assert(not env.se_load_var(6, "wotm_impostor", "companion"), "he doesn't come along yet")
local function fights(a, b) local f = {}; callbacks.on_enemy_eval(a, b, f); return not f.override end
local soldier, brother = env.level.object_by_id(squads.wotm_finale_cross1_1.npcs[1].id), env.level.object_by_id(brothers.npcs[1].id)
assert(not fights(brother, env.db.actor) and env.xr_wounded.action_wounded.execute({object = brother}) == "down", "no brother turns on the player, however they are dressed")
assert(not fights(brother, impostor) and not fights(impostor, brother) and fights(brother, soldier) and fights(soldier, brother), "nobody goes for him, and he for nobody")
assert(env.CAI_Stalker__BeforeHitCallback(impostor, {power = 100}, 0) == false, "the player can't kill him")
for _, id in ipairs({"wotm_captain_ending_guide", "wotm_captain_ending_soldier", "wotm_prophet_orders"}) do assert(not offered(id), id .. " waits for the end of the fight") end

-- the crossing, the only fight that has to be won
info.wotm_finale_cross1_alarm = true
wipe("cross1_1") wipe("cross1_2") wipe("cross1_3"); step()
assert(target() == squads.wotm_finale_cross1_4.npcs[1].object.id, "nobody has to search for the last ones")
squads.wotm_finale_cross1_4.npcs[1].object.dead = true; now = now + 60000; step()
assert(not squads.wotm_finale_cross2_1, "three are too many for the second wave")
squads.wotm_finale_cross1_4.npcs[2].object.dead = true; step(); now = now + 29000; step()
assert(not squads.wotm_finale_cross2_1, "a pause to reload")
now = now + 1000; hud = nil; step() step()
for n = 1, 4 do assert(ranks("cross2_" .. n) == "LMMV", "as strong as the first") end
assert(hud == "st_wotm_finale_cross2", "with a warning")
for n = 1, 4 do wipe("cross2_" .. n) end; step()
assert(not info.wotm_finale_won, "also those of the first wave")
wipe("cross1_4"); step()
assert(info.wotm_finale_won and surge(), "the road may be left behind")
local soldiers = 0
for sec, s in pairs(squads) do if sec:find("^wotm_finale_") then soldiers = soldiers + #s.npcs end end
assert(soldiers == 80, "80 soldiers")

local groups = {}
for sec, s in pairs(squads) do
  local g = s.npcs[1].object.group
  if not sec:find("^wotm_x18") and not sec:find("^wotm_finale_exit") then assert(g < 32 and not groups[g], sec .. " would share its enemies with " .. tostring(groups[g])); groups[g] = sec end
end

-- his last commands
table.remove(brothers.npcs, 1) -- as the game does with a dead one
assert(target() == "wotm_prophet_escort" and text() == "st_wotm_finale_quest_orders", "the Vessel first")
assert(not offered("wotm_captain_ending_guide"), "the captain after him")
talk("wotm_prophet_orders")
assert(not offered("wotm_prophet_orders"), "said once")
dark, talking = nil, true; step()
assert(#dead_bodies == 0, "the player can read to the end")
talking = false; step()
assert(#dead_bodies == 3 and dark and squads.wotm_prophet_escort_squad and not companions[brothers.id], "those left alive die before the player's eyes")
dark = nil; step()
assert(#dead_bodies == 3 and not dark, "once")
assert(events[1]() == true and not squads.wotm_prophet_escort_squad and squads.wotm_brothers_squad, "then the Vessel is gone, and their bodies stay")
online.wotm_prophet_escort = nil; step()
assert(target() == "wotm_impostor" and text() == "st_wotm_finale_quest_captain", "now the captain")
impostor.liking, before = 2, army; army = before - 40; step()
assert(impostor.liking == 0, "a uniform taken off after the fight must not make an enemy of him, or neither ending could be reached")
assert(army == before, "those left behind on the road may be killed as well")

-- a guide is a witness
assert(offered("wotm_captain_ending_guide") and not offered("wotm_captain_ending_soldier"), "quest 5 has decided")
talk("wotm_captain_ending_guide")
health, jolts, talking = nil, 0, true; step()
assert(not dark, "the player can read to the end")
talking = false; step()
assert(dark and jolts == 1 and not travelled, "a shot to the head, and it gets dark")
events[1]()
assert(travelled.lvid == 98087 and travelled.gvid == 3069 and health == nil, "to Pripyat, and never really dead: Ironman would delete the save")
assert(not offered("wotm_charon_fulfilled"), "not before the player wakes up")
online.wotm_impostor, dark, hud, level_name = nil, nil, nil, "l11_pripyat"; step()
assert(not squads.wotm_impostor_squad, "the captain has done his part")
assert(hud == "st_wotm_finale_fulfilled" and not dark, "The will of the Monolith has been fulfilled")
hud = nil; step()
assert(not hud, "said once")
assert(target() == "lider_monolith_haron" and text() == "st_wotm_finale_quest_return" and not offered("wotm_charon_exceeded"), "Charon waits")
goodwill.monolith, goodwill.greh, told, money, given = 0, 0, 0, 0, {}
talk("wotm_charon_fulfilled")
assert(info[quest_done] and money == 50000 and goodwill.monolith == 200 and goodwill.greh == 200, "50,000 RU, 200 goodwill with the Monolith and with Sin")
assert(#achieved == 1 and achieved[1] == "wotm_will", "the sad ending is one achievement")
assert(unlocked.will and not unlocked.odds, "and one reward")
guide_ready = false; assert(not events.will(), "nothing happens right after a load, so it tries again")
guide_ready = true; assert(events.will() == true and not events.odds, "until the entry is there")
assert(table.concat(pages, " ") == "encyclopedia_achievements_wotm_will", "its page doesn't show the other one"); pages = {}
assert(not info.wotm_marked, "the debt is paid, the player may leave the Monolith")
for sec in pairs(squads) do assert(not sec:find("^wotm_finale") and not sec:find("^wotm_x18"), sec .. " stays behind") end
assert(not offered("wotm_charon_fulfilled"), "paid once")

-- a soldier can come back
colonel, brought_back = nil, 0
set_out(nil)
assert(brought_back == 1 and hits_kuznetsov() == false, "without a colonel he could not end it")
level_name = "k01_darkscape"; step()
impostor = comes_online("wotm_impostor", 6)
info.wotm_finale_won, info.wotm_finale_orders, info.wotm_finale_alone = true, true, true
squads.wotm_prophet_escort_squad, online.wotm_prophet_escort = nil, nil
assert(not offered("wotm_captain_ending_guide"), "quest 5 has decided")
looks = "army"
assert(not offered("wotm_kuznetsov_report"), "nothing to report before the captain has said so")
looks = "monolith"
talk("wotm_captain_ending_soldier")
captain_step = step; goes_with_player(impostor)
assert(target() == "wotm_impostor" and text() == "st_wotm_finale_quest_uniform" and offered("wotm_captain_ending_soldier"), "without the uniform he says again what is needed, for as long as it takes")
level_name = "l03_agroprom"
assert(not offered("wotm_kuznetsov_report"), "Kuznetsov doesn't listen to a Monolith")
looks = "army"
assert(target() == KUZNETSOV and text() == "st_wotm_finale_quest_kuznetsov" and hits_kuznetsov() == false, "in uniform the marker leads to Kuznetsov")
impostor.at = vec(1, 2, 30)
assert(not offered("wotm_kuznetsov_report"), "both of them report")
impostor.at = here
money, given, goodwill.army = 0, {}, 0
talk("wotm_kuznetsov_report")
assert(money == 20000 and table.concat(given, " ") == "medkit_army medkit_army" and goodwill.army == 200, "20,000 RU, two army medkits, 200 goodwill with the army")
assert(not offered("wotm_kuznetsov_report") and not offered("wotm_captain_ending_soldier"), "once")
dark, talking = nil, true; step()
assert(not dark, "the player can read to the end")
talking = false; step()
assert(dark and events[1]() == true and not squads.wotm_impostor_squad, "the captain stays with the army")
assert(target() == "lider_monolith_haron" and text() == "st_wotm_finale_quest_return" and hits_kuznetsov() == "GAMMA's", "back to Charon")
online.wotm_impostor, hud, money = nil, nil, 0
assert(not offered("wotm_charon_fulfilled"), "the player never died")
talk("wotm_charon_exceeded")
assert(money == 50000 and achieved[1] == "wotm_will" and achieved[2] == "wotm_odds" and hud == "st_wotm_finale_exceeded" and not info.wotm_marked, "both achievements")
assert(unlocked.odds, "with their rewards")
assert(events.will() == true and events.odds() == true and #pages == 2, "both pages")
local guide, pictures = read("configs/plugins/mod_encyclopedia_wotm.ltx"), read("configs/ui/textures_descr/ui_wotm_achievements.xml")
for _, id in ipairs(pages) do
  assert(guide:find("\n" .. id .. " = story=1\n", 1, true), id .. " is in the guide, and locked until it is earned")
  has_text(id); has_text(id .. "_text"); assert(pictures:find('id="' .. id .. '_image"', 1, true), id .. " has a picture")
end
local statistics = read("configs/mod_system_wotm.ltx")
for _, id in ipairs(achieved) do
  assert(env.game_statistics.actor_achievements[id], id .. " survives a save")
  assert(statistics:match("!%[achievements%][^%[]-\n" .. id .. "\n"), id .. " is in the statistics (missing in game on 2026-12-29)")
  local entry = assert(statistics:match("\n%[" .. id .. "%]\n([^%[]+)"), id .. " without an entry crashes the PDA")
  for _, key in ipairs({"name", "desc", "hint"}) do has_text(entry:match(key .. " = ([%w_]+)")) end
  assert(pictures:find('id="' .. entry:match("icon = ([%w_]+)") .. '"', 1, true), "its picture")
  assert(entry:find("ignore = true", 1, true), "players of other factions can't get it, and Completionist must not wait for it")
  for _, one in ipairs({"wotm_will", "wotm_odds"}) do
    env.game_achievements = {has_achievement = function(which) return which == one end}
    assert(env[entry:match("functor = wotm_quests%.([%w_]+)")]() == (one == id), id .. " shows only once it is earned")
  end
end
for _, d in ipairs({"prophet_finale", "prophet_orders", "captain_ending_guide", "captain_ending_soldier"}) do assert(char:find("<actor_dialog>wotm_" .. d .. "<", 1, true), d .. " is said") end

-- leaving the Monolith ends it at any point
set_out(nil)
level_name = "k01_darkscape"; step()
faction = "stalker"
assert(step() == "fail" and not next(squads) and not next(companions), "nobody stays behind")
assert(surge() and hits_kuznetsov() == "GAMMA's", "and all is as before")
faction, online, talking = "monolith", {}, false
env.get_story_object_id = function(sid) return (sid == "wotm_prophet" or sid == "lider_monolith_haron" or squads[sid]) and sid end
squads = factory
end

-- Leaving the Monolith fails whatever quest is open, and there is no way back in.
open("wotm_regenerator_quest")
local first = env.task_status_functor[task:match("%[wotm_seek_the_prophet%][^%[]-\nstatus_functor = ([%w_]+)")]
assert(step() == nil and first() == nil, "a Monolith keeps his quests")
assert(quest:match("\nstatus_functor = ([%w_]+)") == "wotm_monolith_only", "part 2 fails the same way")
info, released, faction = {wotm_prophet_called = true, wotm_prophet_met = true, wotm_regenerator_active = true, wotm_marked = true}, {}, "stalker"
inv.wotm_plans_artifact = item("wotm_plans_artifact")
health, hud, talking, hung_up = nil, nil, true, nil
assert(first() == "fail", "quest 0 fails")
assert(health == 0 and hud == "st_wotm_pact_broken" and hung_up, "whoever breaks the pact dies, also in the middle of the talk with the new faction")
health = nil
assert(first() == "fail" and health == nil, "once")
info.wotm_left_monolith, info.wotm_regenerator_active, info.wotm_factory_ready, released = nil, true, true, {}
item_at.wotm_plans_technical, item_at.wotm_plans_artifact, spots.wotm_plans_technical = "a table", "a table", 1
level_name = "pripyat"
assert(step() == "fail", "quest 1 fails, on any level")
assert(spots.wotm_plans_technical == 0, "a failed quest leaves no marker")
assert(not info.wotm_regenerator_active and released.wotm_plans_artifact, "no recipes and no items left behind")
faction, info.wotm_prophet_called, info.wotm_prophet_met = "monolith", nil, nil
assert(not offered("wotm_charon_seek"), "no second chance from Charon")
info.wotm_prophet_called = true
assert(not offered("wotm_prophet_meet"), "nor from the Vessel")
info.wotm_prophet_met = true
assert(not offered("wotm_prophet_plans"), "nor for quest 1")
local function join(new) -- however it happens, the game changes the faction with this
  events.wotm_check_faction = nil
  env.set_actor_true_community(new, "now")
  assert(faction == new and at_once == "now" and events.wotm_check_faction() == true, "one look per change")
end
info = {}; join("stalker")
assert(not info.wotm_left_monolith, "the quest line has not begun")
info = {wotm_prophet_called = true, wotm_prophet_met = true, wotm_marked = true}; join("monolith")
assert(offered("wotm_prophet_plans"), "a Monolith between two quests goes on")
health = nil; join("stalker")
faction = "monolith"
assert(not offered("wotm_prophet_plans") and health == 0, "leaving between two quests counts too")
info, faction, health = {wotm_prophet_called = true, wotm_prophet_met = true, wotm_regenerator_done = true}, "stalker", nil
events.wotm_check_faction = nil; callbacks.on_game_load(); events.wotm_check_faction() -- saved within the second after the change
assert(info.wotm_left_monolith and health == nil, "without the mark, before the pact or after the last quest, nobody dies for it")
faction = "monolith"

for sec, s in pairs(squads) do
  assert(s.scripted_target == tostring(s.id), sec .. " stays at the factory")
  assert(field(sec, "story_id") == sec, sec .. " is safe from the despawner")
  local seen = {}
  for _, v in ipairs(s.at) do assert(not seen[v], sec .. " spawns side by side"); seen[v] = true end
end
local patrol = assert(factory_posts:match("%[beh@exit%]:beh@base\n([^%[]+)"), "the five walk")
assert(patrol:find("path_end = reverse\n", 1, true), "there and back, not straight from the last stop to the first")
for i, spot in ipairs({1374990, squads.wotm_factory_exit.lvid, 1281733}) do assert(patrol:find("pt" .. i .. " = " .. ("%d"):format(spot) .. ",15000,guard | look:", 1, true), "past all three marks, from the middle one") end
for _, d in ipairs({"plans", "plans_found", "deliver"}) do assert(char:find("<actor_dialog>wotm_prophet_" .. d .. "<", 1, true), "the Vessel says " .. d) end

-- Charon and Kuznetsov are GAMMA's characters: their files are patched while they load, and no other file is touched.
local hook, added
local dxml = setmetatable({RegisterScriptCallback = function(_, f) hook = f end}, {__index = _G})
setfenv(assert(loadfile("00 - Base/gamedata/scripts/modxml_wotm.script")), dxml)()
dxml.on_xml_read()
local added_to = {}
local xml = {
  query = function(_, q) return {{q = q, kids = {1, 2}}} end,
  insertFromXMLString = function(_, s, where) added = s; added_to[s] = where.q end,
}
hook("gameplay\\character_desc_bar.xml", xml)
assert(not added, "other characters stay as they are")
hook("gameplay\\character_desc_pripyat.xml", xml)
for _, d in ipairs({"seek", "fulfilled", "exceeded"}) do assert(added_to["<actor_dialog>wotm_charon_" .. d .. "</actor_dialog>"] == "specific_character[id=lider_monolith_haron]", "Charon has his line " .. d) end
hook("gameplay\\character_desc_agroprom.xml", xml)
for _, d in ipairs({"soldier", "guide", "report"}) do assert(added_to["<actor_dialog>wotm_kuznetsov_" .. d .. "</actor_dialog>"] == "specific_character[id=" .. KUZNETSOV .. "]", "Kuznetsov listens to a " .. d) end
hook("gameplay\\AH_dialogs.xml", xml)
assert(added_to[added] == "dialog[id=est_work_kuznecov]", "his storyline, which ends at the CNPP,")
local blocked = env[added:match("<precondition>wotm_quests%.([%w_]+)</precondition>")]
info, faction, story = {}, "monolith", true
assert(not blocked(), "is not for a story-mode Monolith")
faction = "army"
assert(blocked(), "but for everybody else")

-- Charon's other repeatable jobs: without them a player could be stuck, because nobody knows where the mutants are
local running, stash_at, stash, roll = {}, 4711, nil, 1
local CHARON = "lider_monolith_haron"
local function own(id) -- its section, with what it inherits
  local inherits, body = task:match("\n%[" .. id .. "%]:?([%w_]*)([^%[]+)")
  return assert(body, id .. " exists") .. (inherits ~= "" and own(inherits) or "")
end
env.task_manager.get_task_manager = function() return {task_info = running} end
env.treasure_manager = {get_random_stash = function(no_spot, _, near, box) assert(not no_spot and near and box, "a marked box nearby"); return stash_at end,
  set_random_stash = function(no_spot, _, content, id) assert(not no_spot); stash = {id = id, content = content}; env.treasure_manager.caches[id] = "content"; return id end, caches = {}}
local choices_of = {}
env.math = setmetatable({random = function(n) table.insert(choices_of, n); return math.min(roll, n) end}, {__index = math})
env.sim_offline_combat = {task_squads = {}}
env.SIMBOARD.smarts_by_names = setmetatable({}, {__index = function(_, name) return {id = name} end})
env.alife_create = function(sec, pos, lvid, gvid)
  local o = {id = sec, pos = pos, lvid = lvid, npcs = 0, section_name = function() return sec end}
  function o:add_new_member_forced() self.npcs = self.npcs + 1 end
  function o:squad_members() return function() end end
  function o:npc_count() return self.npcs end
  function o:commander_id() return sec .. "_first" end
  function o:remove_squad() squads[sec] = nil end
  if sec:find("^wotm_") then assert(not squads[sec], sec .. " comes once"); squads[sec] = o end
  return o
end
squads, info, faction, inv, level_name = {}, {wotm_prophet_called = true, wotm_prophet_met = true, wotm_marked = true}, "monolith", {}, "l11_pripyat"
local function on_board() -- GAMMA offers what is named after the one who gives it, in his dialogue and on the task board in the PDA
  local found, before = {}, quest
  for id in task:gmatch("\n%[(" .. CHARON .. "_task_[%w_]+)%]") do
    quest = own(id)
    if not running[id] and pick("precondition") == "true" then found[id], found[#found + 1] = true, id end
  end
  quest = before
  return found
end
local function accept(id) -- like the game: on_init runs after the task has read its marker and its text
  assert(on_board()[id], id .. " is offered")
  local effect, p = own(id):match("\non_init = %%=(wotm_[%w_]+)%(?([%w_]*)%)?%%\n")
  running[id] = {stage = 0, current_target = "the last job's", current_descr = "the last job's"}
  env.xr_effects[assert(effect, id .. " is prepared")](nil, nil, {p})
  assert(running[id].current_target == env.task_functor[own(id):match("\ntarget_functor = ([%w_]+)")](id), "the first marker is this job's")
  assert(running[id].current_descr == "st_wotm_" .. id:match("_task_(.+)") .. "_go", "and so is the first text"); has_text(running[id].current_descr)
end
local HUNT, DROP = CHARON .. "_task_hunt_", CHARON .. "_task_dead_drop"
assert(#on_board() == 0, "not before the plans are handed in: nobody knows the ingredients yet")
info.wotm_plans_done = true
assert(#on_board() == 4, "all four jobs")
for _, i in ipairs({"wotm_finale_given", "wotm_finale_orders", "wotm_finale_done"}) do info[i] = true end
assert(#on_board() == 4, "Charon stays when the Vessel leaves the Zone, so his jobs go on")
info.wotm_left_monolith = true; assert(#on_board() == 0, "Monolith only"); info.wotm_left_monolith = nil
for _, id in ipairs(on_board()) do
  quest = own(id)
  for _, key in ipairs({"title", "job_descr", "task_complete_descr"}) do has_text(line(key)) end
  assert(line("stage_complete") == "1", "GAMMA takes a job back at this stage")
  assert(line("icon"):find(id:match("hunt_(.+)") or "informatsiey", 1, true), id .. " shows what it is about")
end
for _, id in ipairs({CHARON .. "_task_3", HUNT .. "chimera", HUNT .. "burer", HUNT .. "bloodsucker", DROP}) do -- the lines below the title on the board
  local card = assert(texts:match('"st_taskboard_details_' .. id .. '">%s*<text>([^<]+)'), id .. " has a card")
  assert(card:find("Location: ", 1, true) and not card:find("Reward"), id .. " says where, and not what it pays")
  assert(not id:find("hunt") or card:find("Species: " .. id:match("hunt_(.)"):upper() .. id:match("hunt_.(.+)"), 1, true), "and what to hunt")
  -- the board finds the place anywhere in the text, and pays 7 times its usual star bonus for the plant
  assert(not card:find("Chernobyl NPP") and not card:find("Monolith"), id .. " gets the board's usual bonus")
  for _, part in ipairs(id:find("hunt") and {"_about", "_go", "_return"} or {}) do
    local said = (card .. " " .. texts:match('"st_wotm_' .. id:match("_task_(.+)") .. part .. '">%s*<text>([^<]+)')):lower()
    for word in said:gmatch("%w+") do assert(not word:find("^%d") and not ({one = 1, two = 1, three = 1, both = 1})[word], id .. " tells how many there are: " .. word) end
  end
end

local function hours(id, n)
  quest = own(id)
  assert(quest:find("\nrepeat_timeout = " .. n * 3600 .. "\n"), id .. " can be repeated after " .. n .. " hours")
  local paid = quest:match("\non_complete = %%([^\n]+)%%")
  assert(paid:find("=reward_random_money%(%d+:%d+%)"), id .. " pays")
  goodwill.monolith, goodwill.greh, told = 0, 0, 0
  env.xr_effects[paid:match("=(wotm_[%w_]+)")]()
  assert(goodwill.monolith == 50 and goodwill.greh == 50, "a small job, a small thank-you")
  local failed = env.xr_effects[assert(quest:match("\non_fail = %%=(wotm_[%w_]+)"), id .. " costs something when it fails")]
  goodwill.monolith, goodwill.greh = 0, 0
  failed()
  assert(goodwill.monolith == -25 and goodwill.greh == -25, "a cancelled job costs what GAMMA's own do")
  faction, info.wotm_left_monolith = "stalker", true; failed(); faction, info.wotm_left_monolith = "monolith", nil
  assert(goodwill.monolith == -25, "but nothing more for leaving the Monolith")
  local factor = env.game_difficulties.get_eco_factor
  env.game_difficulties.get_eco_factor = function() return 1.15 end
  goodwill.monolith = 0; failed(); assert(goodwill.monolith == -28, "GAMMA rounds a loss towards zero")
  env.game_difficulties.get_eco_factor = factor
  return paid
end
for _, hunt in ipairs({{"chimera", "l12_stancia_2", 2}, {"burer", "zaton", 3}, {"bloodsucker", "pripyat", 3}}) do
  local id, sec = HUNT .. hunt[1], "wotm_" .. hunt[1] .. "s"
  hours(id, 8)
  local function hunt_on() return env.task_status_functor[quest:match("\nstatus_functor = ([%w_]+)")](running[id], id) end
  local function marker() return env.task_functor[quest:match("\ntarget_functor = ([%w_]+)")](id) end
  accept(id)
  assert(not on_board()[id], "one hunt of a kind at a time")
  level_name = "l11_pripyat"; hunt_on()
  assert(not squads[sec] and marker(), "nothing on another level, but a marker leads there")
  choices_of = {}; level_name = hunt[2]; hunt_on(); hunt_on()
  assert(squads[sec].npcs == 1 and field(sec, "npc"):find("^" .. hunt[1]) and field(sec, "faction") == "monster", "one of them at least, once")
  -- not the squad: its text in the task tells whether it is a single one
  assert(marker() == sec .. "_first" and running[id].stage == 0 and text() == "st_wotm_hunt_" .. hunt[1] .. "_go", "the marker follows them")
  assert(env.sim_offline_combat.task_squads[sec], "nobody else kills them while the player is away")
  local home
  assert(choices_of[1] == 3 and choices_of[2] == hunt[3], "as many places as were marked in game, and any number of them up to " .. hunt[3])
  for i = 1, 3 do -- after a cancelled hunt they come to any of the places
    roll, running[id] = i, nil; accept(id); hunt_on(); hunt_on()
    assert(squads[sec].npcs == math.min(i, hunt[3]), "as many as the game picked")
    callbacks.monster_on_net_spawn({set_home = function(_, v) home = v end, position = function() return squads[sec].pos end}, {group_id = sec})
    assert(home == squads[sec].lvid, "they stay around the place they came to")
  end
  roll = 1
  squads[sec].npcs = 0
  assert(marker() == CHARON, "the squad is still there for a moment after the last one is dead")
  squads[sec] = nil
  assert(marker() == CHARON, "the marker doesn't go anywhere else first"); hunt_on(); hunt_on()
  assert(running[id].stage == 1 and marker() == CHARON and text() == "st_wotm_hunt_" .. hunt[1] .. "_return", "report to Charon")
  running[id] = nil
  accept(id); hunt_on()
  assert(squads[sec].npcs == 1 and running[id].stage == 0, "a second hunt brings new ones")
  running[id] = nil; accept(id)
  assert(not squads[sec], "nobody is left from a cancelled hunt")
  squads[sec] = {id = sec} -- the game removes them a moment later
  assert(marker() ~= sec .. "_first", "the marker doesn't lead to them"); squads[sec] = nil
  faction = "stalker"; info.wotm_left_monolith = true
  assert(hunt_on() == "fail", "it ends with the quest line")
  faction, info.wotm_left_monolith = "monolith", nil
end

assert(hours(DROP, 24):find("=remove_item(wotm_documents:9)", 1, true), "he takes the documents")
assert(quest:find("=remove_item(wotm_documents:9)%", quest:find("\non_fail"), true), "nobody will take them any more, and they can't be sold")
local function drop(what) return what[quest:match("\n" .. (what == env.task_functor and "target" or "status") .. "_functor = ([%w_]+)")](running[DROP]) end
stash_at = nil
assert(not on_board()[DROP], "without a free stash there is no job that can't be done")
stash_at = 4711
local technical = {} -- a fifth of the recipe, rounded up
for sec, n in read("scripts/wotm_recipes.script"):match('"wotm_regenerator_technical",\n%s*craft = { 2, "recipe_advanced_0", ([^}]+)'):gmatch('"([%w_]+)", (%d+)') do technical[sec] = math.ceil(n / 5) end
local seen = 0
for i = 1, 4 do
  roll, running[DROP] = i, nil
  accept(DROP)
  assert(stash.id == 4711 and stash.content[1] == "wotm_documents", "the documents")
  local part = stash.content[2]
  assert(#stash.content - 1 == technical[part], "and a fifth of one ingredient"); technical[part] = nil; seen = seen + 1
  for n = 2, #stash.content do assert(stash.content[n] == part, "of one kind") end
end
assert(seen == 4 and not next(technical), "any of the four")
inv.wotm_documents = item("wotm_documents"); drop(env.task_status_functor)
assert(running[DROP].stage == 0 and drop(env.task_functor) == 4711 and text() == "st_wotm_dead_drop_go", "documents from the stash of a cancelled job don't count")
inv.wotm_documents = nil; env.treasure_manager.caches[4711] = true; drop(env.task_status_functor) -- opened, but nothing taken yet
assert(running[DROP].stage == 0 and drop(env.task_functor) == 4711 and text() == "st_wotm_dead_drop_go", "the marker leads to the stash")
inv.wotm_documents = item("wotm_documents"); drop(env.task_status_functor)
assert(running[DROP].stage == 1 and drop(env.task_functor) == CHARON and text() == "st_wotm_dead_drop_return", "bring them to Charon")
released = {}; env.finish_lab()
assert(not released.wotm_documents, "another quest's payment doesn't take them")
faction, info.wotm_left_monolith = "stalker", true
assert(drop(env.task_status_functor) == "fail", "it ends with the quest line")
faction, info.wotm_left_monolith = "monolith", nil

-- wotm.quest(n), to test one quest without playing the ones before it: the Vessel offers that quest and no other, and what the
-- quests played above have left behind is there too, or a test after a jump would show things that can't happen
local debugging = setmetatable({wotm_quests = env, printf = function() end, flush = function() end, actor_menu = {set_msg = function() end},
  disable_info = function(i) info[i] = nil end}, {__index = env})
setfenv(assert(loadfile("00 - Base/gamedata/scripts/wotm.script")), debugging)()
local QUESTS = { "wotm_prophet_plans", "wotm_prophet_raid", "wotm_prophet_lab", "wotm_prophet_convoy", "wotm_prophet_captain", "wotm_prophet_finale" }
local HANDED_IN = { [3] = "wotm_prophet_raid_won", [6] = "wotm_prophet_captain_planted" } -- the parts above clear some of these two by hand
local LEFT_OUT = { "^wotm_plans_found$", "^wotm_%a+_ready$", "^wotm_lab_found$", -- only the open quest asks
  "^wotm_raid_started$", "^wotm_raid_lost$", "^wotm_raid_wave_%d$", -- the same
  "^wotm_convoy_help$", "^wotm_convoy_alarm$", "^wotm_captain_guide$", -- the player's doing
  "^x16_", "^yan_", "^brain_" } -- GAMMA's; quest 3 gives them itself
local called, placed, played = 0, 0, {}
env.call_prophet = function() called = called + 1; info.wotm_prophet_called = true end
env.place_device = function() placed = placed + 1 end
local function fresh() for i in pairs(info) do info[i] = nil end end
for n in ipairs(QUESTS) do
  fresh(); called, placed = 0, 0
  info.wotm_regenerator_active = true -- in the middle of quest 1
  debugging.quest(n)
  debugging.quest(n)
  assert(called == 1, "he has to stand there, but only once")
  assert(placed == (n > 2 and 1 or 0), "so does the Regenerator, which quest 2 places: it heals through every later raid")
  for _, d in pairs({QUESTS[n], HANDED_IN[n]}) do for i in pairs(before[d]) do played[i] = true end end
  for i in pairs(info) do assert(played[i], "quest " .. n .. ": nobody has " .. i .. " by then") end
  for i in pairs(played) do
    local fine = info[i] or i == "wotm_regenerator_active"
    for _, left_out in ipairs(LEFT_OUT) do fine = fine or i:find(left_out) end
    assert(fine, "quest " .. n .. " lacks " .. i)
  end
  for d in dialogs:gmatch('<dialog id="(wotm_prophet_[%w_]+)">') do
    assert(not offered(d) == (d ~= QUESTS[n]), "quest " .. n .. ": " .. d)
  end
end
info.wotm_marked, info.wotm_finale_given = nil, true -- as after the finale
for n in ipairs(QUESTS) do debugging.quest(n) end
assert(not info.wotm_marked, "the pact is over: its mark would kill a player who then leaves the Monolith")
fresh()
debugging.quest(0); debugging.quest(7); debugging.quest()
faction = "stalker"; debugging.quest(2)
assert(not next(info), "nor may anybody outside the Monolith get the mark")

print("ok")
