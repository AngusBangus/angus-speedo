--!nonstrict
-- Angus Speedo 5: tachometer, digital speed, gear, fuel, engine health, nitrous.
-- Everything is drawn upright: the game stretches turned sprites into ellipses, so
-- the lit arc is made of pieces cut in place (scripts\angus_speedo\arc.png) and
-- the needle is a row of round dots. Speed, engine RPM, fuel and engine health are the
-- game's own readings. The gear is worked out from RPM against road speed: each gear has
-- its own ratio, so a shift shows the moment the engine drops or jumps to another one.
-- Aircraft have no dial. Only cars, motorbikes and quads are asked for their gears.
-- Edit the values below and save: VISE reloads the script on its own.

local Draw = require("ui_kit_draw")

-- generated: lit arc pieces {u1, v1, u2, v2, x, y, w, h} (x, y: top-left from the dial centre, 512 = dial)
local ARC = { atlas = { 1024, 256 }, chunk = {
  { 0.224609, 0.000000, 0.300781, 0.433594, -216, 48, 78, 111 },
  { 0.000000, 0.000000, 0.033203, 0.476562, -223, -61, 34, 122 },
  { 0.068359, 0.000000, 0.145508, 0.437500, -216, -160, 79, 112 },
  { 0.378906, 0.000000, 0.488281, 0.308594, -160, -216, 112, 79 },
  { 0.599609, 0.000000, 0.718750, 0.132812, -61, -223, 122, 34 },
  { 0.489258, 0.000000, 0.598633, 0.308594, 48, -216, 112, 79 },
  { 0.146484, 0.000000, 0.223633, 0.437500, 137, -160, 79, 112 },
  { 0.034180, 0.000000, 0.067383, 0.476562, 189, -61, 34, 122 },
  { 0.301758, 0.000000, 0.377930, 0.433594, 138, 48, 78, 111 },
}, slot = {
  { 0.704102, 0.480469, 0.730469, 0.585938, -165, 132, 27, 27 },
  { 0.731445, 0.480469, 0.758789, 0.585938, -170, 127, 28, 27 },
  { 0.759766, 0.480469, 0.787109, 0.585938, -175, 122, 28, 27 },
  { 0.788086, 0.480469, 0.816406, 0.585938, -180, 116, 29, 27 },
  { 0.817383, 0.480469, 0.844727, 0.585938, -184, 110, 28, 27 },
  { 0.343750, 0.597656, 0.372070, 0.695312, -189, 105, 29, 25 },
  { 0.373047, 0.597656, 0.401367, 0.695312, -193, 99, 29, 25 },
  { 0.402344, 0.597656, 0.430664, 0.695312, -196, 93, 29, 25 },
  { 0.695312, 0.597656, 0.723633, 0.691406, -200, 87, 29, 24 },
  { 0.724609, 0.597656, 0.752930, 0.691406, -203, 80, 29, 24 },
  { 0.929688, 0.597656, 0.958008, 0.687500, -206, 74, 29, 23 },
  { 0.958984, 0.597656, 0.987305, 0.687500, -209, 67, 29, 23 },
  { 0.175781, 0.707031, 0.204102, 0.792969, -212, 61, 29, 22 },
  { 0.205078, 0.707031, 0.233398, 0.792969, -214, 54, 29, 22 },
  { 0.410156, 0.707031, 0.437500, 0.789062, -216, 48, 28, 21 },
  { 0.523438, 0.707031, 0.551758, 0.785156, -218, 41, 29, 20 },
  { 0.552734, 0.707031, 0.580078, 0.785156, -219, 34, 28, 20 },
  { 0.753906, 0.707031, 0.781250, 0.781250, -221, 27, 28, 19 },
  { 0.782227, 0.707031, 0.809570, 0.781250, -222, 20, 28, 19 },
  { 0.000000, 0.800781, 0.026367, 0.871094, -222, 13, 27, 18 },
  { 0.109375, 0.800781, 0.135742, 0.867188, -223, 6, 27, 17 },
  { 0.136719, 0.800781, 0.163086, 0.867188, -223, -1, 27, 17 },
  { 0.328125, 0.800781, 0.353516, 0.863281, -223, -8, 26, 16 },
  { 0.164062, 0.800781, 0.190430, 0.867188, -223, -16, 27, 17 },
  { 0.191406, 0.800781, 0.217773, 0.867188, -223, -23, 27, 17 },
  { 0.027344, 0.800781, 0.053711, 0.871094, -222, -31, 27, 18 },
  { 0.810547, 0.707031, 0.837891, 0.781250, -222, -39, 28, 19 },
  { 0.838867, 0.707031, 0.866211, 0.781250, -221, -46, 28, 19 },
  { 0.581055, 0.707031, 0.608398, 0.785156, -219, -54, 28, 20 },
  { 0.609375, 0.707031, 0.637695, 0.785156, -218, -61, 29, 20 },
  { 0.438477, 0.707031, 0.465820, 0.789062, -216, -69, 28, 21 },
  { 0.234375, 0.707031, 0.262695, 0.792969, -214, -76, 29, 22 },
  { 0.263672, 0.707031, 0.291992, 0.792969, -212, -83, 29, 22 },
  { 0.000000, 0.707031, 0.028320, 0.796875, -209, -90, 29, 23 },
  { 0.029297, 0.707031, 0.057617, 0.796875, -206, -97, 29, 23 },
  { 0.753906, 0.597656, 0.782227, 0.691406, -203, -104, 29, 24 },
  { 0.783203, 0.597656, 0.811523, 0.691406, -200, -111, 29, 24 },
  { 0.431641, 0.597656, 0.459961, 0.695312, -196, -118, 29, 25 },
  { 0.460938, 0.597656, 0.489258, 0.695312, -193, -124, 29, 25 },
  { 0.490234, 0.597656, 0.518555, 0.695312, -189, -130, 29, 25 },
  { 0.845703, 0.480469, 0.873047, 0.585938, -184, -137, 28, 27 },
  { 0.874023, 0.480469, 0.902344, 0.585938, -180, -143, 29, 27 },
  { 0.903320, 0.480469, 0.930664, 0.585938, -175, -149, 28, 27 },
  { 0.931641, 0.480469, 0.958984, 0.585938, -170, -154, 28, 27 },
  { 0.264648, 0.480469, 0.291992, 0.589844, -165, -160, 28, 28 },
  { 0.292969, 0.480469, 0.320312, 0.589844, -160, -165, 28, 28 },
  { 0.321289, 0.480469, 0.347656, 0.589844, -154, -170, 27, 28 },
  { 0.348633, 0.480469, 0.375000, 0.589844, -149, -175, 27, 28 },
  { 0.719727, 0.000000, 0.746094, 0.113281, -143, -180, 27, 29 },
  { 0.375977, 0.480469, 0.402344, 0.589844, -137, -184, 27, 28 },
  { 0.747070, 0.000000, 0.771484, 0.113281, -130, -189, 25, 29 },
  { 0.772461, 0.000000, 0.796875, 0.113281, -124, -193, 25, 29 },
  { 0.797852, 0.000000, 0.822266, 0.113281, -118, -196, 25, 29 },
  { 0.823242, 0.000000, 0.846680, 0.113281, -111, -200, 24, 29 },
  { 0.847656, 0.000000, 0.871094, 0.113281, -104, -203, 24, 29 },
  { 0.872070, 0.000000, 0.894531, 0.113281, -97, -206, 23, 29 },
  { 0.895508, 0.000000, 0.917969, 0.113281, -90, -209, 23, 29 },
  { 0.918945, 0.000000, 0.940430, 0.113281, -83, -212, 22, 29 },
  { 0.941406, 0.000000, 0.962891, 0.113281, -76, -214, 22, 29 },
  { 0.403320, 0.480469, 0.423828, 0.589844, -69, -216, 21, 28 },
  { 0.963867, 0.000000, 0.983398, 0.113281, -61, -218, 20, 29 },
  { 0.424805, 0.480469, 0.444336, 0.589844, -54, -219, 20, 28 },
  { 0.445312, 0.480469, 0.463867, 0.589844, -46, -221, 19, 28 },
  { 0.464844, 0.480469, 0.483398, 0.589844, -39, -222, 19, 28 },
  { 0.959961, 0.480469, 0.977539, 0.585938, -31, -222, 18, 27 },
  { 0.978516, 0.480469, 0.995117, 0.585938, -23, -223, 17, 27 },
  { 0.000000, 0.597656, 0.016602, 0.703125, -16, -223, 17, 27 },
  { 0.327148, 0.597656, 0.342773, 0.699219, -8, -223, 16, 26 },
  { 0.017578, 0.597656, 0.034180, 0.703125, -1, -223, 17, 27 },
  { 0.035156, 0.597656, 0.051758, 0.703125, 6, -223, 17, 27 },
  { 0.052734, 0.597656, 0.070312, 0.703125, 13, -222, 18, 27 },
  { 0.484375, 0.480469, 0.502930, 0.589844, 20, -222, 19, 28 },
  { 0.503906, 0.480469, 0.522461, 0.589844, 27, -221, 19, 28 },
  { 0.523438, 0.480469, 0.542969, 0.589844, 34, -219, 20, 28 },
  { 0.000000, 0.480469, 0.019531, 0.593750, 41, -218, 20, 29 },
  { 0.543945, 0.480469, 0.564453, 0.589844, 48, -216, 21, 28 },
  { 0.020508, 0.480469, 0.041992, 0.593750, 54, -214, 22, 29 },
  { 0.042969, 0.480469, 0.064453, 0.593750, 61, -212, 22, 29 },
  { 0.065430, 0.480469, 0.087891, 0.593750, 67, -209, 23, 29 },
  { 0.088867, 0.480469, 0.111328, 0.593750, 74, -206, 23, 29 },
  { 0.112305, 0.480469, 0.135742, 0.593750, 80, -203, 24, 29 },
  { 0.136719, 0.480469, 0.160156, 0.593750, 87, -200, 24, 29 },
  { 0.161133, 0.480469, 0.185547, 0.593750, 93, -196, 25, 29 },
  { 0.186523, 0.480469, 0.210938, 0.593750, 99, -193, 25, 29 },
  { 0.211914, 0.480469, 0.236328, 0.593750, 105, -189, 25, 29 },
  { 0.565430, 0.480469, 0.591797, 0.589844, 110, -184, 27, 28 },
  { 0.237305, 0.480469, 0.263672, 0.593750, 116, -180, 27, 29 },
  { 0.592773, 0.480469, 0.619141, 0.589844, 122, -175, 27, 28 },
  { 0.620117, 0.480469, 0.646484, 0.589844, 127, -170, 27, 28 },
  { 0.647461, 0.480469, 0.674805, 0.589844, 132, -165, 28, 28 },
  { 0.675781, 0.480469, 0.703125, 0.589844, 137, -160, 28, 28 },
  { 0.071289, 0.597656, 0.098633, 0.703125, 142, -154, 28, 27 },
  { 0.099609, 0.597656, 0.126953, 0.703125, 147, -149, 28, 27 },
  { 0.127930, 0.597656, 0.156250, 0.703125, 151, -143, 29, 27 },
  { 0.157227, 0.597656, 0.184570, 0.703125, 156, -137, 28, 27 },
  { 0.519531, 0.597656, 0.547852, 0.695312, 160, -130, 29, 25 },
  { 0.548828, 0.597656, 0.577148, 0.695312, 164, -124, 29, 25 },
  { 0.578125, 0.597656, 0.606445, 0.695312, 167, -118, 29, 25 },
  { 0.812500, 0.597656, 0.840820, 0.691406, 171, -111, 29, 24 },
  { 0.841797, 0.597656, 0.870117, 0.691406, 174, -104, 29, 24 },
  { 0.058594, 0.707031, 0.086914, 0.796875, 177, -97, 29, 23 },
  { 0.087891, 0.707031, 0.116211, 0.796875, 180, -90, 29, 23 },
  { 0.292969, 0.707031, 0.321289, 0.792969, 183, -83, 29, 22 },
  { 0.322266, 0.707031, 0.350586, 0.792969, 185, -76, 29, 22 },
  { 0.466797, 0.707031, 0.494141, 0.789062, 188, -69, 28, 21 },
  { 0.638672, 0.707031, 0.666992, 0.785156, 189, -61, 29, 20 },
  { 0.667969, 0.707031, 0.695312, 0.785156, 191, -54, 28, 20 },
  { 0.867188, 0.707031, 0.894531, 0.781250, 193, -46, 28, 19 },
  { 0.895508, 0.707031, 0.922852, 0.781250, 194, -39, 28, 19 },
  { 0.054688, 0.800781, 0.081055, 0.871094, 195, -31, 27, 18 },
  { 0.218750, 0.800781, 0.245117, 0.867188, 196, -23, 27, 17 },
  { 0.246094, 0.800781, 0.272461, 0.867188, 196, -16, 27, 17 },
  { 0.354492, 0.800781, 0.379883, 0.863281, 197, -8, 26, 16 },
  { 0.273438, 0.800781, 0.299805, 0.867188, 196, -1, 27, 17 },
  { 0.300781, 0.800781, 0.327148, 0.867188, 196, 6, 27, 17 },
  { 0.082031, 0.800781, 0.108398, 0.871094, 195, 13, 27, 18 },
  { 0.923828, 0.707031, 0.951172, 0.781250, 194, 20, 28, 19 },
  { 0.952148, 0.707031, 0.979492, 0.781250, 193, 27, 28, 19 },
  { 0.696289, 0.707031, 0.723633, 0.785156, 191, 34, 28, 20 },
  { 0.724609, 0.707031, 0.752930, 0.785156, 189, 41, 29, 20 },
  { 0.495117, 0.707031, 0.522461, 0.789062, 188, 48, 28, 21 },
  { 0.351562, 0.707031, 0.379883, 0.792969, 185, 54, 29, 22 },
  { 0.380859, 0.707031, 0.409180, 0.792969, 183, 61, 29, 22 },
  { 0.117188, 0.707031, 0.145508, 0.796875, 180, 67, 29, 23 },
  { 0.146484, 0.707031, 0.174805, 0.796875, 177, 74, 29, 23 },
  { 0.871094, 0.597656, 0.899414, 0.691406, 174, 80, 29, 24 },
  { 0.900391, 0.597656, 0.928711, 0.691406, 171, 87, 29, 24 },
  { 0.607422, 0.597656, 0.635742, 0.695312, 167, 93, 29, 25 },
  { 0.636719, 0.597656, 0.665039, 0.695312, 164, 99, 29, 25 },
  { 0.666016, 0.597656, 0.694336, 0.695312, 160, 105, 29, 25 },
  { 0.185547, 0.597656, 0.212891, 0.703125, 156, 110, 28, 27 },
  { 0.213867, 0.597656, 0.242188, 0.703125, 151, 116, 29, 27 },
  { 0.243164, 0.597656, 0.270508, 0.703125, 147, 122, 28, 27 },
  { 0.271484, 0.597656, 0.298828, 0.703125, 142, 127, 28, 27 },
  { 0.299805, 0.597656, 0.326172, 0.703125, 138, 132, 27, 27 },
} }

local OPT = {
	units = "mph", -- "mph" or "kmh"
	right = 40, -- gap from the right edge (UI units; the screen is 1080 high)
	bottom = 30, -- gap from the bottom edge
	size = 300, -- dial diameter (UI units)
	needle_spring = 1100, -- higher: snappier needle
	needle_damping = 0.85, -- below 1: a little overshoot, like a real needle
	aspect = 0, -- 0: the screen's own shape. Still stretched? Type it in: 21 / 9, 32 / 9, 3440 / 1440
	low_fuel = 0.15, -- fuel share where the fuel gauge turns red
}

local MS_TO = if OPT.units == "kmh" then 3.6 else 2.236936
local FACE = if OPT.units == "kmh" then "face_kmh" else "face_mph"
local START, SWEEP = 135, 270
local RED_FROM = 0.82
local CHARS = "0123456789NR-"
local CELL_W, ATLAS_W, ATLAS_H = 96, 1248, 128
local MINT = { 120, 230, 200 }
local RED = { 255, 60, 90 }

local function call(name: string, sig: string, ...: any): (boolean, ...any)
	return pcall(vise.native.call, name, sig, ...)
end
local function valid(h: any): boolean
	return type(h) == "string" and vise.native.handle_valid(h)
end
local function key(k: string): boolean
	local ok, d = pcall(vise.input.is_down, k)
	return ok and d == true
end
local function pad(b: string): boolean
	if vise.input.pad_is_down == nil then
		return false
	end
	local ok, d = pcall(vise.input.pad_is_down, b)
	return ok and d == true
end
local function log(m: string)
	vise.log("angus_speedo: " .. m)
end

-- Textures ------------------------------------------------------------------

type Tex = { key: string, hash: number }
local tex: { [string]: Tex } = {}
local tex_ready = false
local tex_next_try = 0
local tex_tries = 0
local NAMES = { FACE, "arc", "dot", "glow", "digits", "icons" }

local function load_textures(now: number)
	if tex_ready or now < tex_next_try or tex_tries >= 10 then
		return
	end
	tex_tries += 1
	tex_next_try = now + 1
	local g = (vise :: any).gameui
	if type(g) ~= "table" or type(g.picture_load) ~= "function" then
		log("this VISE can't load pictures")
		tex_tries = 10
		return
	end
	local all = true
	for _, n in NAMES do
		if tex[n] == nil then
			local name = "angus_speedo4_" .. n
			local ok, k, why = pcall(g.picture_load, "angus_speedo/" .. n .. ".png", name)
			if ok and type(k) == "string" then
				tex[n] = { key = k, hash = vise.joaat(name) }
			else
				all = false
				if tex_tries == 10 then
					log("picture " .. n .. " not loaded: " .. tostring(if ok then why else k))
				end
			end
		end
	end
	if all then
		tex_ready = true
		log("textures loaded")
	end
end

-- One upright sprite: centre cx, cy and size w, h in UI units.
local function sprite(t: Tex, cx: number, cy: number, w: number, h: number,
	r: number, g: number, b: number, a: number, u1: number?, v1: number?, u2: number?, v2: number?)
	if a <= 0.003 then
		return
	end
	local W = Draw.width()
	pcall(vise.native.call, Draw.GAME.native, Draw.GAME.sig, t.key, t.hash,
		cx / W, cy / 1080, w / W, h / 1080, 0,
		math.floor(r + 0.5), math.floor(g + 0.5), math.floor(b + 0.5), math.floor(math.clamp(a, 0, 1) * 255 + 0.5),
		u1 or 0, v1 or 0, u2 or 1, v2 or 1)
end

local function glyph(ch: string, cx: number, cy: number, h: number, a: number, r: number?, g: number?, b: number?)
	local i = string.find(CHARS, ch, 1, true)
	if i == nil then
		return
	end
	local w = h * CELL_W / ATLAS_H
	local u1 = ((i - 1) * CELL_W + 0.5) / ATLAS_W
	local u2 = (i * CELL_W - 0.5) / ATLAS_W
	sprite(tex.digits, cx, cy, w, h, r or 255, g or 255, b or 255, a, u1, 0.5 / ATLAS_H, u2, 1 - 0.5 / ATLAS_H)
end

-- icons.png: fuel pump, engine, nitrous bottle in 96 px cells
local function icon(i: number, cx: number, cy: number, s: number, c: { number }, a: number)
	sprite(tex.icons, cx, cy, s, s, c[1], c[2], c[3], a, (i * 96 + 0.5) / 288, 0.5 / 96, ((i + 1) * 96 - 0.5) / 288, 1 - 0.5 / 96)
end

-- one arc piece at its own place on the dial (pieces are cut for a 512 dial)
local function arc_piece(p: { number }, cx: number, cy: number, D: number, a: number)
	local k = D / 512
	local w, h = p[7] * k, p[8] * k
	sprite(tex.arc, cx + p[5] * k + w / 2, cy + p[6] * k + h / 2, w, h, 255, 255, 255, a, p[1], p[2], p[3], p[4])
end

-- a small level bar
local function bar(x: number, y: number, w: number, h: number, frac: number, c: { number }, a: number)
	Draw.set_alpha(a)
	Draw.round_rect(x, y, w, h, h / 2, { 255, 255, 255, 0.12 })
	if frac > 0.01 then
		Draw.round_rect(x, y, math.max(h, w * math.clamp(frac, 0, 1)), h, h / 2, { c[1], c[2], c[3], 0.95 })
	end
	Draw.set_alpha(1)
end

-- The screen's shape: without it everything is drawn for 16:9 and an ultrawide stretches it.
local screen_at, screen_said = -1, ""
local function read_screen(now: number)
	if now < screen_at or type(Draw.set_screen) ~= "function" then
		return
	end
	screen_at = now + 5
	if OPT.aspect > 0 then
		Draw.set_screen(1080 * OPT.aspect, 1080)
		return
	end
	local bw, bh = buffer.create(16), buffer.create(16)
	local w, h = 0, 0
	if call("GRAPHICS::GET_ACTUAL_SCREEN_RESOLUTION", "buf,buf->", bw, bh) then
		w, h = buffer.readi32(bw, 0), buffer.readi32(bh, 0)
	end
	local ok_a, ratio = call("GRAPHICS::GET_SCREEN_ASPECT_RATIO", "->f32")
	local good = ok_a and type(ratio) == "number" and ratio > 1 and ratio < 6
	if w >= 320 and h >= 200 then
		-- the two can differ (an ultrawide picture in a 16:9 game): the wider one is what you see
		Draw.set_screen(if good and ratio > w / h + 0.02 then h * ratio else w, h)
	elseif good then
		Draw.set_screen(1080 * ratio, 1080)
	end
	local said = string.format("screen %d x %d, shape %.3f", w, h, if good then ratio else 0)
	if said ~= screen_said then
		screen_said = said
		log(said)
	end
end

-- The gear, from the engine's RPM and the road speed. In one gear RPM / speed is always the
-- same number, and each gear has its own. They are learned as you drive, for each car.
local G = { n = 6, gear = 1, ratio = {} :: { [number]: number }, steady = 0, mean = 0, sure = false }
function G.reset(n: number)
	G.n, G.gear, G.ratio, G.steady, G.mean, G.sure = n, 1, {}, 0, 0, false
end
function G.step(rpm: number, ms: number, dt: number, guess: number, gas: boolean): number
	if ms < 0.6 then
		G.gear, G.steady, G.sure = 1, 0, true -- every car pulls away in first
		return 1
	end
	if ms < 2.5 or rpm < 100 then
		G.steady = 0
		return G.gear
	end
	local k = rpm / ms
	-- a gear that is known: past halfway to it counts, so the shift shows while it happens
	local best, off = nil :: number?, math.huge
	for g, q in G.ratio do
		local d = math.abs(math.log(k / q))
		if d < off then
			best, off = g, d
		end
	end
	if best ~= nil and off < 0.10 then
		G.gear = best
	end
	-- the same number for a moment: the clutch is closed, this is a gear
	if G.mean > 0 and math.abs(k / G.mean - 1) < 0.03 then
		G.steady += dt
		G.mean += (k - G.mean) * 0.2
	else
		G.steady, G.mean = 0, k
	end
	if G.steady < 0.10 then
		return G.gear
	end
	if best ~= nil and off < 0.06 then
		if G.ratio[best] then
			G.ratio[best] += (G.mean - G.ratio[best]) * 0.05
		end
		return G.gear
	end
	if best ~= nil and off < 0.10 then
		return G.gear
	end
	-- coasting with the clutch open sits at idle: that is no gear
	if not gas and rpm < 1100 then
		return G.gear
	end
	if next(G.ratio) == nil then
		G.gear = if G.sure then 1 else math.clamp(guess, 1, G.n) -- got in while it rolled: the best guess until you stop once
		G.ratio[G.gear] = G.mean
		return G.gear
	end
	-- a new one: above the known gear with the next higher ratio, below the one with the next lower
	local over, under = 0, G.n + 1
	for g, q in G.ratio do
		if q > G.mean and g > over then
			over = g
		elseif q < G.mean and g < under then
			under = g
		end
	end
	if over + 1 < under then
		local g = if over > 0 then over + 1 else under - 1
		if g >= 1 and g <= G.n then
			G.ratio[g], G.gear = G.mean, g
		end
	elseif not G.sure or G.ratio[1] ~= nil and G.mean > G.ratio[1] * 1.1 then
		G.ratio = {} -- counted wrong (or other parts on the car): learn again
	end
	return G.gear
end

-- State -----------------------------------------------------------------------

local fade = 0
local top = 160
local gears = 6
local gear = 0
local car_last: string? = nil
local speed_s = 0
local shown = 0
local last_ms = 0
local accel_s = 0
local rpm_t = 0
local needle = 0
local needle_v = 0
local clock = 0
local logged = false
-- slow readings (4 a second)
local next_slow = 0
local fuel: number? = nil
local engine = 1
local has_nos = false
local nos_on = false
local fuel_said = false
local rpm_said = false
local eng_max = 0
local eng_said = false
local fb1, fb2 = buffer.create(32), buffer.create(32)

local function edge(i: number): number
	return (math.clamp(i, 0, gears) / gears) ^ 0.8
end

local function read_slow(car: string)
	local ok_e, e = call("VEHICLE::GET_VEHICLE_ENGINE_HEALTH", "h->f32", car)
	if ok_e and type(e) == "number" and e == e then
		-- GTA VI's engine health isn't on GTA V's 0-1000 scale: measure against the
		-- best this car has read since you got in
		if e > eng_max then
			eng_max = e
		end
		if not eng_said then
			eng_said = true
			log(string.format("engine reading: %.2f", e))
		end
		engine = if eng_max > 0 then math.clamp(e / eng_max, 0, 1) else 1
	end
	local ok_h, h = call("VEHICLE::_HAS_NITROUS", "h->b", car)
	has_nos = ok_h and h == true
	if has_nos then
		local ok_n, n = call("VEHICLE::IS_NITROUS_ACTIVE", "h->b", car)
		nos_on = ok_n and n == true
	else
		nos_on = false
	end
	buffer.fill(fb1, 0, 0)
	buffer.fill(fb2, 0, 0)
	local ok_f = call("VEHICLE::_GET_VEHICLE_PETROL_CAPACITY_AND_LEVEL", "h,buf,buf->", car, fb1, fb2)
	if ok_f then
		local a1, a2 = buffer.readf32(fb1, 0), buffer.readf32(fb2, 0)
		if not fuel_said then
			fuel_said = true
			log(string.format("fuel reading: %.3f %.3f (%.3f %.3f)", a1, a2, buffer.readf32(fb1, 4), buffer.readf32(fb2, 4)))
		end
		local cap, lvl = math.max(a1, a2), math.min(a1, a2)
		if cap == cap and lvl == lvl and cap > 0.01 and cap < 100000 then
			fuel = math.clamp(lvl / cap, 0, 1)
		else
			fuel = nil
		end
	else
		fuel = nil
	end
end

-- Does it fly? A helicopter or plane gets no dial and is asked nothing else. The answer is
-- remembered while you sit in it; until the game gives one the vehicle is left alone.
-- If it still says nothing after 60 frames it counts as a car (its gears stay unasked).
local A = { last = nil :: string?, says = nil :: boolean?, tries = 0 }
function A.flies(v: string): boolean
	if v ~= A.last then
		A.last, A.says, A.tries = v, nil, 0
	end
	if A.says ~= nil then
		return A.says
	end
	A.tries += 1
	local ok_m, model = call("ENTITY::GET_ENTITY_MODEL", "h->u64", v)
	if ok_m and model ~= nil and model ~= 0 then
		local ok_h, heli = call("VEHICLE::IS_THIS_MODEL_A_HELI", "u64->b", model)
		local ok_p, plane = call("VEHICLE::IS_THIS_MODEL_A_PLANE", "u64->b", model)
		if ok_h and heli == true or ok_p and plane == true then
			A.says = true
		elseif ok_h and heli == false and ok_p and plane == false then
			A.says = false
		end
	end
	if A.says == nil and A.tries >= 60 then
		A.says = false
		log("the game does not say what this vehicle is: taken for a car")
	end
	return A.says ~= false
end

-- How many gears. The game reads them from the gearbox without looking whether there is one,
-- and closes when there is none: only what surely has one is asked. nil: not asked, or no answer.
local function read_gears(car: string): number?
	local ok_m, model = call("ENTITY::GET_ENTITY_MODEL", "h->u64", car)
	if not ok_m or model == nil or model == 0 then
		return nil
	end
	-- the game calls a bicycle a bike too
	local ok_b, pedals = call("VEHICLE::IS_THIS_MODEL_A_BICYCLE", "u64->b", model)
	if not ok_b or pedals ~= false then
		return nil
	end
	for _, kind in { "VEHICLE::IS_THIS_MODEL_A_CAR", "VEHICLE::IS_THIS_MODEL_A_BIKE", "VEHICLE::IS_THIS_MODEL_A_QUADBIKE" } do
		local ok_k, yes = call(kind, "u64->b", model)
		if ok_k and yes == true then
			local ok_g, g = call("VEHICLE::_GET_NUM_AVAILABLE_VEHICLE_GEARS", "h->i32", car)
			return if ok_g and type(g) == "number" then g else nil
		end
	end
	return nil
end

vise.on_tick(function(dt: number)
	if not vise.native.available() then
		return
	end
	dt = math.clamp(dt, 0, 0.1)
	clock += dt
	load_textures(clock)
	read_screen(clock)

	local ok_me, me = call("PLAYER::PLAYER_PED_ID", "->h")
	local car: string? = nil
	if ok_me and valid(me) then
		local ok_c, c = call("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", me, false)
		if not ok_c or not valid(c) then
			A.last = nil -- on foot: the next one is looked up afresh
		elseif not A.flies(c) then
			car = c
		end
	end

	local ms, back, running = 0, false, true
	if car ~= nil then
		local ok_s, v = call("ENTITY::GET_ENTITY_SPEED", "h->f32", car)
		if ok_s and type(v) == "number" then
			ms = v
		end
		local ok_v, _, vy = call("ENTITY::GET_ENTITY_SPEED_VECTOR", "h,b->v3", car, true)
		back = ok_v and type(vy) == "number" and vy < -0.5
		local ok_r, r = call("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING", "h->b", car)
		running = not ok_r or r ~= false
		if car ~= car_last then
			car_last = car
			local ok_t, t = call("VEHICLE::GET_VEHICLE_ESTIMATED_MAX_SPEED", "h->f32", car)
			top = if ok_t and type(t) == "number" and t > 1 then t * MS_TO else 160
			local g = read_gears(car)
			gears = if g ~= nil and g >= 1 and g <= 10 then g else 6
			speed_s, shown, gear = ms * MS_TO, ms * MS_TO, 0
			G.reset(gears)
			next_slow = 0
			eng_max, eng_said, engine = 0, false, 1
			if not logged then
				logged = true
				log(string.format("car found (%d gears, top %.0f)", gears, top))
			end
		end
		if clock >= next_slow then
			next_slow = clock + 0.25
			read_slow(car)
		end
		fade = math.min(1, fade + dt * 3)
	else
		fade = math.max(0, fade - dt * 3)
		if fade <= 0 then
			car_last, needle, needle_v = nil, 0, 0
			return
		end
	end

	local speed = ms * MS_TO
	speed_s = speed
	local accel = if dt > 0 then (ms - last_ms) / dt else 0
	last_ms = ms
	accel_s += (accel - accel_s) * math.clamp(dt * 6, 0, 1)
	local gas = key("W") or pad("RIGHT_TRIGGER") or pad("RT") or accel_s > 1.2

	local f = math.clamp(speed_s / math.max(top, 1), 0, 1.1)
	-- the game's engine RPM (the function carries another one's name in the lists; -1: this vehicle has none)
	local ok_rpm, rpm = false, nil :: any
	if car ~= nil then
		ok_rpm, rpm = call("VEHICLE::GET_VEHICLE_ENVEFF_SCALE", "h->f32", car)
	end
	local real = ok_rpm and type(rpm) == "number" and rpm == rpm and rpm >= 50 and rpm < 30000
	if not rpm_said and real then
		rpm_said = true
		log(string.format("engine RPM is the game's own: %.0f", rpm))
	end

	if car == nil or not running then
		gear = 0
	elseif back then
		gear = -1
	elseif speed_s < 1.5 then
		gear = if gas then 1 else 0
	else
		if gear < 1 then
			gear = 1
		end
		while gear < gears and f > edge(gear) + 0.005 do
			gear += 1
		end
		while gear > 1 and f < edge(gear - 1) - 0.04 do
			gear -= 1
		end
	end
	if real and running and gear >= 1 then
		gear = G.step(rpm, ms, dt, gear, gas)
	elseif ms < 0.6 then
		G.gear, G.steady, G.sure = 1, 0, true
	end

	local IDLE = 0.088
	local target: number
	if car == nil or not running then
		target = 0
	elseif gear == -1 then
		target = math.clamp(IDLE + speed_s / 28, IDLE, 0.6)
	elseif gear == 0 then
		target = if gas then 0.5 else IDLE
	else
		local prop = 0.93 * f / math.max(edge(gear), 0.01)
		target = math.max(IDLE, prop)
		if gas and gear == 1 and prop < 0.32 then
			target = math.max(target, 0.22 + 0.4 * prop)
		end
		if gas and gear == gears and prop > 0.95 then
			target = 0.97
		end
	end
	if real and running and car ~= nil then
		target = math.clamp(rpm / 8000, 0, 1) -- the dial goes to 8 x 1000
	elseif running and car ~= nil and target >= 0.95 then
		target = 0.93 + 0.04 * (0.5 + 0.5 * math.sin(clock * 38))
	end
	rpm_t = if real then target else rpm_t + (target - rpm_t) * math.clamp(dt * 7, 0, 1)

	local k = OPT.needle_spring
	local c = 2 * math.sqrt(k) * OPT.needle_damping
	local aim = rpm_t
	if not real and running and car ~= nil and rpm_t < 0.14 then
		aim += 0.003 * math.sin(clock * 31) + 0.002 * math.sin(clock * 17.3)
	end
	local steps = math.max(1, math.ceil(dt / 0.008))
	local h = dt / steps
	for _ = 1, steps do
		needle_v += (k * (aim - needle) - c * needle_v) * h
		needle += needle_v * h
	end
	needle = math.clamp(needle, 0, 1.01)
	-- the number: as it is, only a flicker of less than half a unit is held back
	if math.abs(speed_s - shown) > 0.5 or speed_s < 0.5 then
		shown = speed_s
	end

	if not tex_ready then
		return
	end

	-- Drawing -----------------------------------------------------------------
	Draw.begin_frame(dt)
	if Draw.state.skipped then
		return
	end
	local D = OPT.size
	local cx = Draw.width() - OPT.right - D / 2
	local cy = 1080 - OPT.bottom - D / 2
	local a = fade
	local R = D / 2

	sprite(tex[FACE], cx, cy, D, D, 255, 255, 255, a)

	-- lit arc: whole 30-degree pieces, then 2-degree pieces up to the needle
	local L = SWEEP * math.clamp(needle, 0, 1)
	local kc = math.min(9, math.floor(L / 30))
	for i = 1, kc do
		arc_piece(ARC.chunk[i], cx, cy, D, a)
	end
	local jn = math.floor(L / 2)
	for j = kc * 15, math.min(jn, 135) - 1 do
		arc_piece(ARC.slot[j + 1], cx, cy, D, a)
	end
	if jn < 135 and L > 0.05 then
		arc_piece(ARC.slot[jn + 1], cx, cy, D, a * (L - 2 * jn) / 2)
	end

	-- needle: a soft red glow, then a tapered row of round dots, hot at the tip
	local th = math.rad(START + L)
	local co, si = math.cos(th), math.sin(th)
	-- 4.2: 3 glow blobs (was 6) and 16 needle dots (was 30), each a little bigger: fewer sprites a frame
	for i = 0, 2 do
		local r = R * (0.42 + 0.45 * i / 2)
		local gr = R * 0.13
		sprite(tex.glow, cx + r * co, cy + r * si, gr * 2, gr * 2, 255, 50, 40, a * 0.32)
	end
	local N = 16
	for i = 0, N - 1 do
		local t = i / (N - 1)
		local r = R * (0.40 + 0.475 * t)
		local rad = R * (0.024 - 0.008 * t)
		sprite(tex.dot, cx + r * co, cy + r * si, rad * 2, rad * 2,
			200 + 55 * t, 30 + 170 * t * t, 28 + 150 * t * t, a)
	end

	-- speed
	local s = tostring(math.floor(math.max(shown, 0) + 0.5))
	local gh = D * 0.20
	local adv = gh * 0.60
	for i = 1, #s do
		glyph(string.sub(s, i, i), cx + (i - (#s + 1) / 2) * adv, cy - D * 0.03, gh, a)
	end

	-- gear
	local gch = if gear == -1 then "R" elseif gear == 0 then "N" else tostring(gear)
	if car == nil or not running then
		gch = "-"
	end
	local hot = needle >= RED_FROM
	glyph(gch, cx, cy + D * 0.5 * 0.665, D * 0.105, a, 255, if hot then 70 else 255, if hot then 90 else 255)

	-- fuel (left of the gear) and engine health (right)
	local gy = cy + D * 0.30
	local isz = D * 0.06
	local bw, bh = D * 0.12, D * 0.016
	if fuel ~= nil then
		local low = (fuel :: number) <= OPT.low_fuel
		local blink = if low and math.floor(clock * 2) % 2 == 0 then 0.35 else 1
		local fc = if low then RED else MINT
		icon(0, cx - D * 0.155, gy, isz, fc, a * blink)
		bar(cx - D * 0.215, gy + isz * 0.62, bw, bh, fuel :: number, fc, a)
	end
	local ec = if engine < 0.25 then RED elseif engine < 0.5 then { 255, 170, 60 } else MINT
	local eblink = if engine < 0.25 and math.floor(clock * 2) % 2 == 0 then 0.35 else 1
	icon(1, cx + D * 0.155, gy, isz, ec, a * eblink)
	bar(cx + D * 0.095, gy + isz * 0.62, bw, bh, engine, ec, a)

	-- nitrous: shows on cars that have it, lights up while it fires
	if has_nos then
		local nc = if nos_on then { 90, 200, 255 } else { 255, 255, 255 }
		icon(2, cx, cy - D * 0.19, D * 0.055, nc, a * (if nos_on then 1 else 0.45))
	end

	Draw.end_frame()
end)

log("loaded v5.0 (" .. OPT.units .. ": upright arc, dot needle, fuel, engine, nitrous)")
