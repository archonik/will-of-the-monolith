-- Usage: luajit test/quests.lua (from the repo root)
-- Plays quest 0 against a stubbed game: Charon calls the Prophet once, for a story-mode Monolith only, and the
-- Prophet's kit is given once. The game skips a misspelled name silently, so every name is followed to its file.
local function read(path) local f = assert(io.open("gamedata/" .. path)); local s = f:read("*a"); f:close(); return s end

local info, story, faction, spawned, tasks, bag, money = {}, true, "monolith", {}, {}, {}, 0
local env = setmetatable({
  db = {actor = "actor"},
  IsStoryMode = function() return story end,
  get_actor_true_community = function() return faction end,
  give_info = function(i) info[i] = true end,
  vector = function() return {set = function(_, x, y, z) return x .. "," .. y .. "," .. z end} end,
  alife_create = function(sec, pos) table.insert(spawned, sec .. "@" .. pos) end,
  get_story_object_id = function(sid) return sid end,
  task_manager = {get_task_manager = function() return {give_task = function(_, id, giver) table.insert(tasks, id .. "<" .. giver) end} end},
  alife_create_item = function(sec, owner) assert(owner == "actor"); bag[sec] = (bag[sec] or 0) + 1 end,
  news_manager = {relocate_item = function() end},
  dialogs = {relocate_money = function(_, n, dir) assert(dir == "in"); money = money + n end},
  grok_bo = {invincible_npcs_sections = {}},
}, {__index = _G})
local chunk = assert(loadfile("gamedata/scripts/wotm_quests.script"))
setfenv(chunk, env)()
env.on_game_start()

local dialogs, texts = read("configs/gameplay/dialogs_wotm.xml"), read("configs/text/eng/st_wotm_quests.xml")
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
assert(task:find("[wotm_seek_the_prophet]", 1, true) and task:find("\nstoryline = true\n"), "a yellow story quest")
assert(task:find("\ntarget = wotm_prophet\n"), "the marker leads to the Prophet")
has_text(task:match("\ntitle = ([%w_]+)"))
has_text(task:match("\ndescr = ([%w_]+)"))
local done = task:match("\ncondlist_0 = {%+([%w_]+)} complete")
assert(done and not info[done], "still open before the meeting")

talk("wotm_prophet_meet")
assert(info[done], "the meeting completes the quest")
assert(bag.itm_basickit == 1 and bag.itm_artefactskit == 2 and money == 20000, "the starter kit of the design")
assert(not offered("wotm_prophet_meet"), "the kit is given once")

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
