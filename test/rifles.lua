-- Usage: luajit test/rifles.lua (from the repo root)
-- A scope whose section or model is missing crashes the game the moment the player attaches it.
local function read(path) local f = assert(io.open(path, "rb"), path) local s = f:read("*a") f:close() return s end
local sections, now = {}, nil
for line in read("gamedata/configs/mod_system_wotm_ak12_m1.ltx"):gmatch("[^\r\n]+") do
  line = line:gsub(";.*", "")
  local name = line:match("^%[(.-)%]")
  if name then
    assert(not sections[name], name .. " twice")
    now = {}
    sections[name] = now
  end
  local key, value = line:match("^([%w_]+)%s*=%s*(.-)%s*$")
  if key then now[key] = value end
end
local function model(name)
  local hud = sections[assert(sections[name], name .. " is missing").hud]
  return read("gamedata/meshes/" .. hud.item_visual:gsub("\\", "/"))
end

local LAUNCHER = "wpn_eft_ak74_gl_gp34_diff"
local common = sections.wotm_ak12_rifle
for _, name in ipairs({"wotm_ak12_rifle", "wpn_wotm_ak12_mono_kit"}) do
  read("gamedata/meshes/" .. sections[name].visual:gsub("\\", "/"))
  read("gamedata/textures/" .. sections[name].icons_texture:gsub("\\", "/") .. ".dds")
end
local rifles = {"wpn_wotm_ak12"}
for scope in common.scopes:gmatch("[^,%s]+") do table.insert(rifles, "wpn_wotm_ak12_" .. scope) end
assert(#rifles == 21, "the rifle, 19 scopes and the Tactical Kit")
for _, name in ipairs(rifles) do
  local kit = name == "wpn_wotm_ak12_mono_kit"
  local ogf = model(name)
  local function has(texture) return ogf:find(texture, 1, true) ~= nil end
  assert(has("wotm_ak12_m1_" .. (kit and "camo" or "green")) and not has("wpn_mak12_body"), name .. " is painted")
  assert(has("laserbeam") and has("laserdot") and has("foregrip"), name .. " has its laser and foregrip")
  assert(has(kit and "wpn_mag_60rnd" or "wpn_mag_ak74_45") and not has("wpn_mak12_mag_"), name .. " has our magazine")
  assert(has(LAUNCHER) == kit, "only the Monolith's Light can carry a launcher")
end
assert(common.grenade_launcher_status == "0" and common.ammo_mag_size == "45" and common.laser_status == "true")
local light = sections.wpn_wotm_ak12_mono_kit
assert(light.ammo_mag_size == "60" and light.laser_status == "true" and light.script_binding == "wotm_ak12.bind")
assert(model("wpn_wotm_ak12_mono_kit"):find("voodoo", 1, true) and model("wpn_wotm_ak12_mono_kit"):find("m300c", 1, true), "the thermal sight and the flashlight")
assert(read("gamedata/configs/items/settings/mod_magnifier_switch_mappings_wotm.ltx"):find("wpn_wotm_ak12_mono_kit_off = wpn_wotm_ak12_mono_kit", 1, true))
assert(light.s3ds_image_type == "2" and sections.wpn_wotm_ak12_mono_kit_off.s3ds_image_type == "0", "heat only through the thermal sight")
-- 3DSS ignores inherited s3ds_ keys, so with the thermal sight aside the ACOG was black (seen in game 2026-12-28).
for key, value in pairs(light) do
  if key:find("^s3ds_") and key ~= "s3ds_image_type" then
    assert(sections.wpn_wotm_ak12_mono_kit_off[key] == value, key .. " is missing with the thermal sight aside")
  end
end
assert(sections.wpn_wotm_ak12_mono_kit_hud.fire_bone2 == "wpn_body", "the foregrip's bone is hidden under a launcher, so grenades can't start there")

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
assert(loadfile("gamedata/scripts/wotm_ak12.script"))()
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
print("ok")
