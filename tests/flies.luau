-- You sit in one vehicle of each kind; every question the script asks about it is counted.
-- sh tests/flies.sh
local GEARS, MODEL = "VEHICLE::_GET_NUM_AVAILABLE_VEHICLE_GEARS", "ENTITY::GET_ENTITY_MODEL"
local kind, sit, silent = "car", "", false
local seen, drawn = {}, 0
local tick
local IS = { HELI = "heli", PLANE = "plane", CAR = "car", BIKE = "bike", BICYCLE = "bicycle", QUADBIKE = "quad" }
local vise = {
	joaat = function(n) return n end, log = function() end, on_tick = function(f) tick = f end, on_unload = function() end,
	input = { is_down = function() return false end, pad_is_down = function() return false end },
	gameui = { picture_load = function(_, n) return n end },
	native = { available = function() return true end, handle_valid = function(h) return h ~= "" end, call = function(n, _, a)
		if a == sit and sit ~= "" then seen[n] = (seen[n] or 0) + 1 end
		local what = string.match(n, "IS_THIS_MODEL_A_(%u+)")
		if what then return a == IS[what] or what == "BIKE" and a == "bicycle" end      -- the game calls a bicycle a bike too
		if n == "PLAYER::PLAYER_PED_ID" then return "me" elseif n == "PED::GET_VEHICLE_PED_IS_USING" then return sit
		elseif n == MODEL then return if silent then nil else kind elseif n == "ENTITY::GET_ENTITY_SPEED" then return 10 elseif n == "ENTITY::GET_ENTITY_SPEED_VECTOR" then return 0, 10, 0
		elseif n == GEARS then return 6 elseif n == "VEHICLE::GET_VEHICLE_ENVEFF_SCALE" then return -1 elseif n == "SPRITE" then drawn += 1 end
		return nil
	end },
}
local Draw = { state = { skipped = false }, GAME = { native = "SPRITE", sig = "" }, width = function() return 1920 end, begin_frame = function() end, end_frame = function() end, set_alpha = function() end, round_rect = function() end, set_screen = function() end }
SPEEDO(vise, function() return Draw end)
local good, bad = 0, 0
local function check(w, y) if y then good += 1 else bad += 1 print("  FAIL " .. w) end end
local function run(k, h, frames) kind, sit, seen, drawn = k, h, {}, 0 for _ = 1, frames do tick(1 / 30) end end
local function foot() run("", "", 60) end
for _, k in { "heli", "plane" } do
	foot() run(k, k .. "1", 200)
	local other = 0 for n in seen do if n ~= MODEL then other += 1 end end
	check(k .. ": asked nothing but its model", other == 0) check(k .. ": looked up once", seen[MODEL] == 1) check(k .. ": no dial", drawn == 0)
end
for _, k in { "car", "bike", "quad" } do foot() run(k, k .. "1", 200) check(k .. ": its gears are read once", seen[GEARS] == 1) check(k .. ": a dial", drawn > 0) end
for _, k in { "bicycle", "boat", "train" } do foot() run(k, k .. "1", 200) check(k .. ": never asked for gears", seen[GEARS] == nil) check(k .. ": a dial", drawn > 0) end
-- straight from a car into a helicopter, the dial still fading; then the same handle on another vehicle
run("car", "car2", 60) run("heli", "heli2", 200) check("car to helicopter: gears not asked", seen[GEARS] == nil)
foot() run("car", "heli2", 60) check("a handle used again: looked up afresh", seen[GEARS] == 1)
-- the game does not say what it is: left alone, then a car without its gears
foot() silent = true run("heli", "x", 59) check("no answer yet: left alone", drawn == 0 and seen["ENTITY::GET_ENTITY_SPEED"] == nil)
run("heli", "x", 100) check("never an answer: a dial, gears not asked", drawn > 0 and seen[GEARS] == nil)
print(good .. " checks passed, " .. bad .. " failed")
if bad > 0 then error("failed") end
