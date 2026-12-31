-- Usage: luajit test/drops.lua (from the repo root)
-- Who carries the rewards of the two endings. The achievements' texts promise them, and before an ending nobody may see one:
-- it would tell that there is something to earn.
local settings, earned, player, saves, callbacks, given, roll = {}, {}, "stalker", 0, {}, {}, 1
local actor = {}
local function load_script() -- a new game: the script starts anew, the settings stay
  local env
  env = setmetatable({
    axr_main = {config = {
      r_value = function(_, sec, key, typ)
        if sec == "character_creation" then -- the faction menu's choice, emptied once the player is there
          assert(key == "new_game_faction" and typ == 3)
          return not actor and player or nil
        end
        assert(sec == "wotm" and typ == 1)
        return settings[key]
      end,
      w_value = function(_, sec, key, value) assert(sec == "wotm"); settings[key] = value end,
      save = function() saves = saves + 1 end,
    }},
    game_achievements = {has_achievement = function(id) return earned[id] or false end},
    get_actor_true_community = function() assert(actor, "the game crashes here without a player"); return player end,
    alife_create_item = function(sec, npc) given[#given + 1] = sec; return npc end,
    xrs_rnd_npc_loadout = {create_item_on_npc = function(_, squad, comm, rank, visual, id, slot)
      assert(squad == "squad" and comm and rank and visual == "visual" and id == 7, "GAMMA gets all it needs")
      given[#given + 1] = "GAMMA's " .. slot
    end},
    math = setmetatable({random = function(n) assert(n == 100); return roll end}, {__index = math}),
    RegisterScriptCallback = function(name, f) callbacks[name] = f end,
  }, {__index = _G})
  local chunk = assert(loadfile("00 - Base/gamedata/scripts/wotm_drops.script"))
  setfenv(chunk, env)()
  env.on_game_start()
  return env
end
local env = load_script()
env.db = {actor = actor}
local function spawn(rank, sec) -- as xrs_rnd_npc_loadout.on_creation
  given = {}
  for _, slot in ipairs({"primary", "secondary", "extra"}) do
    env.xrs_rnd_npc_loadout.create_item_on_npc({section_name = function() return sec or "sim_default_monolith_4" end}, "squad", "monolith", rank, "visual", 7, slot)
  end
  return table.concat(given, ", ")
end
local GAMMA = "GAMMA's primary, GAMMA's secondary, GAMMA's extra"
local RIFLE = "wpn_wotm_ak12, GAMMA's secondary, wotm_ak12_kit, GAMMA's extra"
local LIGHT = "wpn_wotm_ak12_mono_kit, GAMMA's secondary, wotm_ak12_kit, mono_kit, GAMMA's extra" -- one main gun, and nobody loses his grenades
local LADDER = {"novice", "trainee", "experienced", "professional", "veteran", "expert", "master", "legend"}
local ladder
function ladder(who, expected, new_game)
  if new_game == nil then ladder(who, expected, true) end -- both the first soldiers, placed before there is a player, and later ones
  actor = not new_game and {} or nil
  env.db = {actor = actor}
  player = who
  local want = GAMMA
  for _, rank in ipairs(LADDER) do
    want = expected[rank] or want -- the same as the rank below, unless told otherwise
    assert(spawn(rank) == want, who .. " meets a " .. rank .. " with " .. spawn(rank))
  end
end

ladder("stalker", {}) ladder("monolith", {})

env.unlock("will")
assert(saves == 1, "it is written at once")
ladder("stalker", {master = RIFLE}) ladder("monolith", {veteran = RIFLE})

env.unlock("odds")
env = load_script()
ladder("stalker", {master = RIFLE, legend = LIGHT}) -- a new playthrough
ladder("monolith", {veteran = RIFLE, master = LIGHT})

for _, sec in ipairs({"lider_monolith_haron", "sim_default_monolith_trader", "sim_monolith_sniper", "wotm_brother", "sim_default_stalker_4"}) do
  assert(spawn("legend", sec) == GAMMA, sec .. " keeps his own gun")
end
player, roll = "stalker", 100
assert(spawn("legend") == GAMMA, "most carry a gun of GAMMA's")
roll = env.LIGHT + 1
assert(spawn("legend") == "wpn_wotm_ak12, GAMMA's secondary, GAMMA's extra", "who misses the Light may still have the plain rifle")

-- the settings were reset: the save brings back what it has earned, and nothing else
settings, saves, roll = {}, 0, 1
callbacks.on_game_load()
assert(saves == 0 and spawn("legend") == GAMMA)
earned.wotm_will = true
callbacks.on_game_load() callbacks.on_game_load()
assert(saves == 1 and spawn("legend") == RIFLE)
print("ok")
