-- Usage: luajit test/rifles.lua (from the repo root)
-- A scope whose section or model is missing crashes the game the moment the player attaches it.
local function read(path) local f = assert(io.open(path, "rb"), path) local s = f:read("*a") f:close() return s end
local SHARED, SIGHTS = "00 - Base/gamedata/configs/mod_system_wotm_ak12_m1.ltx", "00 - Base/gamedata/configs/mod_system_wotm_ak12_m1_sights.ltx"
local function read_sections(...)
  local sections, made_from, now = {wpn_ak12_m1 = {}, addons_table = {}}, {}, nil -- the two are GAMMA's
  for _, file in ipairs({...}) do
    for line in read(file):gmatch("[^\r\n]+") do
      line = line:gsub(";.*", "")
      local change, name, parents = line:match("^(!?)%[(.-)%]:?(.*)$")
      if name then
        assert((sections[name] ~= nil) == (change == "!"), name .. " twice, or a change to nothing")
        now = sections[name] or {}
        sections[name], made_from[name] = now, made_from[name] or parents
      end
      local key, value = line:match("^([%w_]+)%s*=%s*(.-)%s*$")
      if key then now[key] = value end
    end
  end
  return sections, made_from
end
local sections, made_from = read_sections(SHARED, SIGHTS)
local function model(name)
  local hud = sections[assert(sections[name], name .. " is missing").hud]
  return read("00 - Base/gamedata/meshes/" .. hud.item_visual:gsub("\\", "/"))
end

local LAUNCHER = "wpn_eft_ak74_gl_gp34_diff"
local common = sections.wotm_ak12_rifle
local light = sections.wotm_ak12_light
for _, s in ipairs({common, light}) do read("00 - Base/gamedata/textures/" .. s.icons_texture:gsub("\\", "/") .. ".dds") end
local rifles = {"wpn_wotm_ak12"}
for scope in common.scopes:gmatch("[^,%s]+") do table.insert(rifles, "wpn_wotm_ak12_" .. scope) end
assert(#rifles == 21, "the rifle, 19 scopes and the Tactical Kit")
assert(light.scopes == "specter, leupold")
for scope in light.scopes:gmatch("[^,%s]+") do table.insert(rifles, "wpn_wotm_ak12_mono_kit_" .. scope) end
local function on_ground(file) return #read("00 - Base/gamedata/meshes/dynamics/weapons/wotm_ak12_m1/wotm_ak12_m1" .. file .. "_world.ogf") end
for _, colour in ipairs({"blue", "gold"}) do read("00 - Base/gamedata/textures/wpn/wotm_patch_" .. colour .. ".dds") end
for _, name in ipairs(rifles) do
  local kit = name:find("^wpn_wotm_ak12_mono_kit") ~= nil
  local ogf = model(name)
  -- the versions with a scope shared a bare model, so a dropped rifle lost its scope (seen in game 2026-12-29)
  local file = sections[sections[name].hud].item_visual:match("wotm_ak12_m1([^\\]*)_hud%.ogf$")
  assert((sections[name].visual or common.visual):find("\\wotm_ak12_m1" .. file .. "_world.ogf", 1, true), name .. " on the ground is another rifle")
  assert(file == "" or on_ground(file) > on_ground(kit and "_light_bare" or ""), name .. " loses its scope on the ground")
  local function has(texture) return ogf:find(texture, 1, true) ~= nil end
  assert(has("wotm_ak12_m1_" .. (kit and "camo" or "green")) and not has("wpn_mak12_body"), name .. " is painted")
  assert(has("laserbeam") and has("laserdot") and has("foregrip"), name .. " has its laser and foregrip")
  assert(has("wpn_anpeq16a") == kit and has("lewd_laser") == not kit, "the laser on top stands before the iron sights, so only the rifle that always has a scope carries it")
  assert(not has("m300c") and not has("mlok"), name .. " needs a texture of a mod that GAMMA lacks")
  for _, seen in ipairs({ogf, read("00 - Base/gamedata/meshes/dynamics/weapons/wotm_ak12_m1/wotm_ak12_m1" .. file .. "_world.ogf")}) do
    assert((seen:find("wotm_patch_gold", 1, true) ~= nil) == kit and (seen:find("wotm_patch_blue", 1, true) ~= nil) == not kit, name .. " wears the colour of its achievement, a hint at the ending it belongs to")
  end
  assert(has(kit and "wpn_mag_60rnd" or "wpn_mag_ak74_45") and not has("wpn_mak12_mag_"), name .. " has our magazine")
  assert(has(LAUNCHER) == kit, "only the Monolith's Light can carry a launcher")
end
assert(common.grenade_launcher_status == "0" and common.ammo_mag_size == "45" and common.laser_status == "true")
local kit = sections.wpn_wotm_ak12_mono_kit
assert(light.ammo_mag_size == "60" and light.laser_status == "true" and light.script_binding == "wotm_ak12.bind")
assert(model("wpn_wotm_ak12_mono_kit"):find("voodoo", 1, true) and model("wpn_wotm_ak12_mono_kit"):find("surefire_x400_laser", 1, true), "the thermal sight and the flashlight")
assert(read("00 - Base/gamedata/configs/items/settings/mod_magnifier_switch_mappings_wotm.ltx"):find("wpn_wotm_ak12_mono_kit_off = wpn_wotm_ak12_mono_kit", 1, true))
assert(kit.s3ds_image_type == "2" and sections.wpn_wotm_ak12_mono_kit_off.s3ds_image_type == "0", "heat only through the thermal sight")
-- 3DSS ignores inherited s3ds_ keys, so with the thermal sight aside the ACOG was black (seen in game 2026-12-28).
for key, value in pairs(kit) do
  if key:find("^s3ds_") and key ~= "s3ds_image_type" then
    assert(sections.wpn_wotm_ak12_mono_kit_off[key] == value, key .. " is missing with the thermal sight aside")
  end
end
assert(light.canted_sights == "", "the folded thermal sight stands before canted sights")

-- Faster fire alone would make the rewards kick harder than GAMMA's AK-12, whose numbers these are.
local kick = {cam_dispersion = .545, cam_dispersion_inc = .0625, cam_step_angle_horz = 1.08,
  zoom_cam_dispersion = .515, zoom_cam_dispersion_inc = .0525, zoom_cam_step_angle_horz = .98}
for key, value in pairs(kick) do
  assert(math.abs(common[key] / value - .93) < .002 and math.abs(light[key] / value - .87) < .002, key)
end

-- The second way to aim leans away from the folded thermal sight, but a scope with a second sight of its own needs its own aim.
local own_sight, tilted = {specter = true, mono_kit_specter = true, triji = true, mark8_rmr = true, spec_alt = true}, 0
local held = 0
for line in read(SIGHTS):gmatch("[^\r\n]+") do
  local scope, parents = line:match("^%[wpn_wotm_ak12_?(.-)_?hud%]:(.*)$")
  if scope then
    local tilt = parents:find(", wotm_ak12_tilt", 1, true) ~= nil
    assert(tilt == not own_sight[scope], scope .. " leans the wrong way")
    tilted, held = tilted + (tilt and 1 or 0), held + 1
    assert(parents:find(", wotm_ak12_grip", 1, true), scope .. " leaves the foregrip in the air")
    assert((parents:find(", wotm_ak12_light_hud", 1, true) ~= nil) == (scope:find("^mono_kit") ~= nil), scope .. ": the foregrip's bone is hidden under a launcher, so grenades can't start there")
  end
end
assert(held == #rifles and sections.wotm_ak12_light_hud.fire_bone2 == "wpn_body")
-- GAMMA's normal animations hold the handguard behind the foregrip (seen in game 2026-12-28)
for key, value in pairs(sections.wotm_ak12_grip) do
  assert(key:find("^anm_") and value:find("^a12_[%l_]+_w_gl"), key .. " takes the hand off the foregrip")
  assert(not key:find("switch_mode"), "GAMMA takes this animation off its AK-12 and plays its own")
end
assert(tilted == 18 and sections.wotm_ak12_tilt.aim_hud_offset_alt_rot:match("(%S+)$") == "-0.9")

-- GAMMA has no small picture of these scopes to lay over the rifle's icon: without an icon of its own the rifle looks bare
local icons = {["0,0"] = true}
for _, scope in ipairs({"triji", "mark8_rmr", "spec_alt"}) do
  local s = sections["wpn_wotm_ak12_" .. scope]
  local place = s.inv_grid_x .. "," .. s.inv_grid_y
  assert(not icons[place] and s.upgr_icon_y, scope .. " needs an icon of its own")
  icons[place] = true
end

-- the kit that makes the plain rifle from GAMMA's AK-12
local PLAIN_KIT = "wotm_ak12_kit"
local TURNED = "wpn_ak12_m1_" .. PLAIN_KIT -- what GAMMA and GOAT ask for
assert(made_from[PLAIN_KIT] == "mono_kit" and sections.addons_table[PLAIN_KIT] == "scope" and read(SIGHTS):find("\n![wpn_ak12_m1]\n>scopes = " .. PLAIN_KIT .. "\n", 1, true), "GAMMA's AK-12 takes it, and keeps its scopes")
assert(sections[TURNED].parent_section == TURNED, "a kit can't be taken off again, and GOAT stops the game over any other parent")
assert(not sections[TURNED].inv_name and made_from[TURNED] == "", "it must never pass for a rifle in a list of all items")
assert(read("00 - Base/gamedata/configs/items/settings/npc_loadouts/mod_npc_loadouts_wotm.ltx"):find("\n![scope_blacklist]\n" .. PLAIN_KIT .. " = true\n", 1, true), "GAMMA hands soldiers any scope a gun lists; the kit is a reward")
read("00 - Base/gamedata/textures/" .. sections[PLAIN_KIT].icons_texture:gsub("\\", "/") .. ".dds")
local texts = read("00 - Base/gamedata/configs/text/eng/st_wotm_items.xml")
for _, id in ipairs({sections[PLAIN_KIT].inv_name, sections[PLAIN_KIT].description}) do
  assert(texts:find('id="' .. id .. '"', 1, true), id)
end

-- the foregrip and a launcher sit in the same place
object_binder = {update = function() end}
function class(name) return function() _G[name] = setmetatable({}, {__call = function(c, obj) return setmetatable({object = obj}, {__index = c}) end}) end end
local in_hand, launcher, grip, calls = false, false, nil, 0
z_3dss_shared = {
  hud_ready = function() return in_hand end,
  set_bone_visible_both = function(_, bone, visible)
    assert(in_hand, "asking for the first-person model of a rifle that isn't in hand loads it for every copy in the world")
    assert(bone == "muzzle_gl")
    grip, calls = visible, calls + 1
  end,
}
local rifle = {
  bind_object = function(self, b) self.binder = b end,
  weapon_is_grenadelauncher = function() return launcher end,
}

-- swapping sights: GAMMA would hand out a Tactical Kit, and 3DSS would empty the thermal sight's battery
local KIT = "wpn_wotm_ak12_mono_kit"
local saved, world, created = {}, {}, nil
function se_save_var(id, _, key, value) saved[id] = saved[id] or {} saved[id][key] = value end
function se_load_var(id, _, key) return saved[id] and saved[id][key] end
function alife_object(id) return world[id] end
function get_object_by_id(id) return id == 0 and "player" or nil end
function alife_create_item(section, owner) assert(owner == "player") created = section end
function alife_clone_weapon(old, section)
  local new = {id = old.id + 1, parent_id = old.parent_id, section = section}
  world[old.id], world[new.id] = nil, new
  saved[new.id] = {}
  for key, value in pairs(saved[old.id] or {}) do saved[new.id][key] = value end
  return new
end
local function in_game(id) return {id = function() return id end, section = function() return world[id].section end} end
utils_item = {has_scope = function() return "mono_kit" end}
item_weapon = {detach_scope = function() created = "GAMMA's" end}
z_3dss_thermal_battery = {with_scope_attach = function(item, weapon, callback)
  se_save_var(weapon:id(), nil, "3dss_thermal_battery", {version = 2})
  return callback(item, weapon)
end}
assert(loadfile("00 - Base/gamedata/scripts/wotm_ak12.script"))()
for _, sight in ipairs({"specter", "leupold"}) do
  world = {[7] = {id = 7, parent_id = 0, section = KIT}}
  saved = {[7] = {["3dss_thermal_battery"] = {version = 2, main = {section = KIT, charge = .4}}}}
  z_3dss_thermal_battery.with_scope_attach(nil, in_game(7), function() alife_clone_weapon(world[7], KIT .. "_" .. sight) end)
  assert(utils_item.has_scope(world[8].section) == sight)
  item_weapon.detach_scope(in_game(8))
  assert(created == sight and world[9].section == KIT, "the sight comes back, and the ACOG with the thermal sight")
  assert(saved[9]["3dss_thermal_battery"].main.charge == .4, "the thermal sight's battery is as full as before")
end
world = {[7] = {id = 7, parent_id = 0, section = "wpn_wotm_ak12_specter"}}
item_weapon.detach_scope(in_game(7))
assert(created == "GAMMA's" and utils_item.has_scope("wpn_wotm_ak12_specter") == "mono_kit", "other weapons stay GAMMA's business")

local given, flags, gl
db = {actor = "player"}
level = {object_by_id = function(id) return world[id] end}
alife_create_item = function(section, owner) assert(owner == "player") given[#given + 1] = section end
utils_item.get_attached_gl = function() return gl end
bit_and = require("bit").band
utils_stpk = {get_weapon_data = function() return {addon_flags = flags} end, set_weapon_data = function(data) flags = data.addon_flags end}
scripted_canted_irons = {remove_irons = function(weapon) assert(world[weapon.id], "the old rifle is gone already") given[#given + 1] = "canted sight" end}
local function turn(section)
  given = {}
  world = {[7] = {id = 7, parent_id = 0, section = "wpn_ak12_m1"}}
  return alife_clone_weapon(world[7], section).section
end
flags = 7 -- a sight, a launcher, a silencer
assert(turn(TURNED) == "wpn_wotm_ak12" and table.concat(given) == "canted sight" and flags == 7, "the kit makes the rifle of the quest, not one of its own")
gl = "wpn_addon_grenade_launcher"
assert(turn("wpn_ak12_m1_acog") == "wpn_ak12_m1_acog" and #given == 0 and flags == 7, "a scope is still a scope")
assert(turn(TURNED) == "wpn_wotm_ak12" and table.concat(given, " ") == gl .. " canted sight", "what the new rifle can't carry is not lost")
assert(flags == 5, "and doesn't come back with the Tactical Kit")

bind(rifle)
launcher = true
rifle.binder:update(1)
assert(grip == nil, "not before the rifle is drawn")
in_hand = true
rifle.binder:update(1)
assert(grip == false, "a launcher attached in the backpack counts once the rifle is drawn")
launcher = false
rifle.binder:update(1)
rifle.binder:update(1)
assert(grip == true and calls == 2, "back when the launcher comes off, and set only on a change")

-- With GOAT the versions of the AK-12 with a scope are gone, so nothing may be made from them, and a rifle that takes scopes
-- the engine's way stops the game when it is drawn without the bone wpn_scope.
local goat, made_from = read_sections(SHARED, "01 - GOAT Patch/gamedata/configs/mod_system_wotm_ak12_m1_sights.ltx")
for name, parents in pairs(made_from) do assert(not parents:find("wpn_ak12_m1_[^h]"), name .. " is made from a section that GOAT removes") end
local ours = goat.wpn_wotm_ak12
assert(goat.wpn_ak12_m1.owc_weapon_kits == PLAIN_KIT and not goat.wpn_ak12_m1.scopes, "GOAT's own list of kits")
assert(ours.owc_family == "wpn_ak12_m1" and ours.owc_weapon_kits == "mono_kit", "GOAT's rails, and the Tactical Kit")
assert(not goat.wotm_ak12_rifle.scopes and goat.wotm_ak12_light.scopes == "", "GOAT stops the game over a list of scopes")
assert(ours.visual:find("^dynamics\\owc_world\\"), "GOAT hangs sights only on models in this folder when the rifle isn't in hand")
for _, file in ipairs({goat[ours.hud].item_visual, ours.visual}) do
  local ogf = read("01 - GOAT Patch/gamedata/meshes/" .. file:gsub("\\", "/"))
  assert(ogf:find("wpn_scope\0", 1, true), "the game stops when the rifle is drawn: " .. file)
  assert(ogf:find("wotm_ak12_m1_green", 1, true) and ogf:find("wotm_patch_blue", 1, true), "another rifle: " .. file)
end
assert(not model("wpn_wotm_ak12"):find("_owc\0", 1, true), "GAMMA alone lacks GOAT's animations")
local light = goat.wpn_wotm_ak12_mono_kit
assert(made_from[ours.hud]:find("wotm_ak12_grip"), "the left hand on the foregrip")
for _, part in ipairs({"wotm_ak12_grip", "wotm_ak12_tilt", "wotm_ak12_light_hud"}) do
  assert(made_from[light.hud]:find(part), "the Monolith's Light is held and aimed as without GOAT: " .. part)
end
read("00 - Base/gamedata/meshes/" .. goat[light.hud].item_visual:gsub("\\", "/"))
for _, key in ipairs({"aim_hud_offset_pos", "aim_hud_offset_rot", "gl_hud_offset_pos", "gl_hud_offset_rot"}) do
  assert(goat[light.hud][key] and goat[light.hud][key] == goat[light.hud][key .. "_16x9"], "the ACOG would be aimed like the iron sights: " .. key)
end

for _, case in ipairs({{}, {goat = true, patch = true}, {goat = true, advice = "tick its GOAT Patch"}, {patch = true, advice = "without the patch"}}) do
  local set = {["wpn_ak12_m1.owc_rails"] = case.goat or false, ["wpn_wotm_ak12.owc_family"] = case.patch or false}
  ini_sys = {line_exist = function(_, section, key) return set[section .. "." .. key] end}
  local fine, message = pcall(on_game_start)
  assert(fine == not case.advice, "GOAT and its patch only together")
  assert(fine or message:find(case.advice, 1, true), "the player is told what to install")
end
print("ok")
