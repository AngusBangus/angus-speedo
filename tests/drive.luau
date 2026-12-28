-- A made-up car with a real gearbox drives through the whole script; what the dial shows is compared with what the car does.
-- sh tests/run.sh
local FPS = 30
local RATIO = { 13.4, 8.6, 6.1, 4.7, 3.8, 3.2 }      -- gear x final drive
local WHEEL = 0.34
local S = { t = 0, v = 0, rpm = 850, gear = 1, shift = 0, from = 850, gas = false, brake = 0, spin = 1, there = true, aspect = 16 / 9, res = { 2560, 1440 }, norpm = false, rolling = nil }
local function locked(v, g) return v / WHEEL * RATIO[g] * 60 / (2 * math.pi) end
local function car(dt)
	local up, down = 6600, 2100
	if S.shift > 0 then S.shift = math.max(0, S.shift - dt) end
	local force = if S.gas and S.shift == 0 then 5.2 * RATIO[S.gear] / RATIO[1] + 0.8 else 0
	S.v = math.max(0, S.v + (force - 0.02 * S.v - S.brake) * dt)
	local full = locked(S.v, S.gear)
	if S.shift == 0 and S.gas and full > up and S.gear < 6 then S.gear += 1 S.shift = 0.22 S.from = S.rpm
	elseif S.shift == 0 and full < down and S.gear > 1 then S.gear -= 1 S.shift = 0.22 S.from = S.rpm end
	full = locked(S.v, S.gear)
	local idle = if S.gear == 1 and S.gas then 2400 else 850      -- the clutch slips as it pulls away
	local want = math.max(full, idle)
	S.rpm = if S.shift > 0 then want + (S.from - want) * (S.shift / 0.22) else want
	S.rpm *= 1 + (math.random() - 0.5) * 0.008
end
local set, shown = nil, {}
local LOG, tick = {}, nil
local vise = {
	joaat = function(n) return n end, log = function(t) table.insert(LOG, t) end, on_tick = function(f) tick = f end, on_unload = function() end,
	input = { is_down = function(k) return k == "W" and S.gas end, pad_is_down = function() return false end },
	gameui = { picture_load = function(_, n) return n end },
	native = { available = function() return true end, handle_valid = function(h) return h ~= "" end, call = function(n, sig, a, b, c, ...)
		if n == "PLAYER::PLAYER_PED_ID" then return "me" elseif n == "PED::GET_VEHICLE_PED_IS_USING" then return S.there and "car" or ""
		elseif n == "ENTITY::GET_ENTITY_MODEL" then return 5 elseif string.find(n, "IS_THIS_MODEL_A_", 1, true) then return n == "VEHICLE::IS_THIS_MODEL_A_CAR"
		elseif n == "ENTITY::GET_ENTITY_SPEED" then return S.v elseif n == "ENTITY::GET_ENTITY_SPEED_VECTOR" then return 0, S.v, 0 elseif n == "VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING" then return true
		elseif n == "VEHICLE::GET_VEHICLE_ESTIMATED_MAX_SPEED" then return 62 elseif n == "VEHICLE::_GET_NUM_AVAILABLE_VEHICLE_GEARS" then return 6
		elseif n == "VEHICLE::GET_VEHICLE_ENVEFF_SCALE" then return if S.norpm then -1 else S.rpm elseif n == "VEHICLE::GET_VEHICLE_ENGINE_HEALTH" then return 1000 elseif n == "VEHICLE::_HAS_NITROUS" then return false
		elseif n == "GRAPHICS::GET_ACTUAL_SCREEN_RESOLUTION" then buffer.writei32(a, 0, S.res[1]) buffer.writei32(b, 0, S.res[2]) return elseif n == "GRAPHICS::GET_SCREEN_ASPECT_RATIO" then return S.aspect
		elseif n == "SPRITE" then local rest = { ... } table.insert(shown, { key = a, x = c, y = rest[1], w = rest[2], h = rest[3], u1 = rest[9] }) return end
	end },
}
local width = 1920
local Draw = { state = { skipped = false }, GAME = { native = "SPRITE", sig = "" }, width = function() return width end, begin_frame = function() shown = {} end, end_frame = function() end, set_alpha = function() end, round_rect = function() end,
	set_screen = function(w, h) width = 1080 * w / h set = w / h end }
local function need(n) if n == "ui_kit_draw" then return Draw end error(n) end
SPEEDO(vise, need)
local CHARS = "0123456789NR-"
local function dial()      -- gear and speed as drawn
	local d = {}
	for _, p in shown do if string.find(p.key, "digits", 1, true) then table.insert(d, p) end end
	table.sort(d, function(a, b) return a.y < b.y end)
	local g = d[#d]
	local function ch(p) local i = math.floor((p.u1 * 1248 - 0.5) / 96 + 0.5) + 1 return string.sub(CHARS, i, i) end
	local n = {} for i = 1, #d - 1 do table.insert(n, d[i]) end table.sort(n, function(a, b) return a.x < b.x end)
	local s = "" for _, p in n do s ..= ch(p) end
	return if g then ch(g) else "?", tonumber(s) or -1
end
local function tip() local far, best = -1, nil for _, p in shown do if string.find(p.key, "_dot", 1, true) then best = p end end return best end
local function angle() local f, t for _, p in shown do if string.find(p.key, "_face_", 1, true) then f = p end end t = tip() if not f or not t then return 0 end
	local a = math.deg(math.atan2((t.y - f.y) * 1080, (t.x - f.x) * width)) - 135 return ((a % 360) + (a % 360 > 315 and -360 or 0)) / 270 * 8000 end
math.randomseed(7)
local R = { n = 0, gear = 0, late = {}, sp = 0, spmax = 0, rp = 0 }
local wait = nil
local function run(sec, count)
	for _ = 1, math.floor(sec * FPS) do
		local was = S.gear
		car(1 / FPS) S.t += 1 / FPS
		tick(1 / FPS)
		local g, v = dial()
		if count and S.v > 1 then
			R.n += 1
			if tonumber(g) == S.gear then R.gear += 1 if wait then table.insert(R.late, S.t - wait) wait = nil end end
			local e = math.abs(v - S.v * 2.236936) R.sp += e R.spmax = math.max(R.spmax, e) R.rp += math.abs(angle() - S.rpm)
		end
		if S.gear ~= was then wait = S.t end
	end
end
run(1) S.gas = true run(26, true) S.gas, S.brake = false, 0.5 run(8, true) S.brake = 7 run(5, true) S.brake = 0 S.gas = true run(20, true) S.gas, S.brake = false, 9 run(6, true) S.brake = 0
local late, worst = 0, 0 for _, l in R.late do late += l worst = math.max(worst, l) end
local gr = 100 * R.gear / R.n
print(string.format("right gear %.0f %% of the time, a shift shows after %.2f s (worst %.2f, %d shifts), speed off by %.1f mph (worst %.1f), needle off by %.0f rpm", gr, late / math.max(1, #R.late), worst, #R.late, R.sp / R.n, R.spmax, R.rp / R.n))
if NEW then
	local good, bad = 0, 0 local function check(w, y) if y then good += 1 else bad += 1 print("  FAIL " .. w) end end
	check("the right gear", gr > 88) check("a shift shows within 0.35 s", late / #R.late < 0.35) check("speed as it is", R.spmax < 1.1) check("the needle on the engine", R.rp / R.n < 400) check("16:9", math.abs(width - 1920) < 1)
	-- got in while it rolls, in fourth
	S.there = false run(2) S.v, S.gear, S.shift = 27, 4, 0 S.gas = true S.there = true run(3) S.gas, S.brake = false, 8 run(7) S.brake, S.gas = 0, true R.n, R.gear, R.late = 0, 0, {} run(22, true) check(string.format("got in while rolling: right after the first stop (%.0f %%)", 100 * R.gear / R.n), R.gear / R.n > 0.85)
	S.res, S.aspect = { 3440, 1440 }, 3440 / 1440 run(6) check("ultrawide by its size", math.abs(set - 3440 / 1440) < 0.01) S.res = { 3840, 2160 } run(6) check("ultrawide, the game says 16:9", math.abs(set - 3440 / 1440) < 0.01) S.res, S.aspect = { 1920, 1080 }, 0 run(6) check("and back", math.abs(set - 16 / 9) < 0.01)
	S.norpm = true S.gas = true run(5) local g = dial() check("no RPM (a boat): as before", tonumber(g) ~= nil)
	print(good .. " checks passed, " .. bad .. " failed")
end
