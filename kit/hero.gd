extends RefCounted
## The stand-in fighter. In the real game a drawn fighter takes its place with the same size, speed and reach.
## A hero is a plain dictionary, so it is saved with the rest of the state.
const Kit := preload("res://kit/kit.gd")

const WALK_X := 3.5
const WALK_Y := 2.6
const JUMP_TICKS := 38
const JUMP_HIGH := 88.0
## ticks: how long the move lasts; from..to: the ticks in which it hits; reach: px from foot to foot; z: height of the blow
const PUNCH := {"ticks": 16, "from": 5, "to": 7, "reach": 130.0, "z": 138.0, "damage": 6}
const KICK := {"ticks": 28, "from": 10, "to": 13, "reach": 166.0, "z": 102.0, "damage": 11}
const AIR_KICK := {"ticks": 38, "from": 4, "to": 17, "reach": 140.0, "z": 72.0, "damage": 13}
const HURT_TICKS := 15
const BLINK_TICKS := 60

# one place for each player, up to four
const CLOTH := [Color("21b8a6"), Color("ff8a3c"), Color("7a5cff"), Color("e83f8f")]
const TRIM := [Color("ffe36b"), Color("fff1d6"), Color("9df0ff"), Color("2b2140")]

static func make(slot: int, x: float, y: float, dir: int) -> Dictionary:
	return {"slot": slot, "x": x, "y": y, "z": 0.0, "dir": dir, "st": "idle", "t": 0, "hp": 100, "vx": 0.0,
		"swing": 0, "air": -1, "blink": 0, "last": 0, "buf": 0, "buf_t": 0, "jx": 0.0}

## Reads one input and moves the hero one tick. States: idle walk punch kick jump guard hurt down cheer.
static func step(h: Dictionary, input: int) -> void:
	h.t += 1
	h.blink = maxi(h.blink - 1, 0)
	var pressed: int = input & ~int(h.last)
	h.last = input
	if pressed & (Kit.PUNCH | Kit.KICK | Kit.JUMP):
		h.buf = pressed
		h.buf_t = 8
	h.buf_t = maxi(h.buf_t - 1, 0)
	if h.buf_t == 0:
		h.buf = 0
	var dx := float(int(input & Kit.RIGHT != 0) - int(input & Kit.LEFT != 0))
	var dy := float(int(input & Kit.DOWN != 0) - int(input & Kit.UP != 0))
	match h.st:
		"down", "cheer":
			pass
		"hurt":
			h.x += h.vx
			h.vx *= 0.78
			h.z = maxf(h.z - 7.0, 0.0)
			if h.t >= HURT_TICKS and h.z == 0.0:
				_go(h, "idle")
		"punch", "kick":
			if h.t >= (PUNCH if h.st == "punch" else KICK).ticks:
				_go(h, "idle")
			elif h.st == "punch" and h.t >= 9 and h.buf & Kit.PUNCH:
				_swing(h, "punch")
		"jump":
			h.x += 3.4 * h.jx
			h.y += 1.6 * dy
			var u := float(h.t) / JUMP_TICKS
			h.z = JUMP_HIGH * 4.0 * u * (1.0 - u)
			if h.air >= 0:
				h.air += 1
			elif h.buf & (Kit.PUNCH | Kit.KICK):
				h.air = 0
				h.swing += 1
				h.buf = 0
			if h.t >= JUMP_TICKS:
				h.z = 0.0
				h.air = -1
				_go(h, "idle")
		_:
			if h.buf & Kit.JUMP:
				h.buf = 0
				h.jx = dx
				_go(h, "jump")
			elif h.buf & Kit.PUNCH:
				_swing(h, "punch")
			elif h.buf & Kit.KICK:
				_swing(h, "kick")
			elif input & Kit.GUARD:
				if h.st != "guard":
					_go(h, "guard")
			elif dx != 0.0 or dy != 0.0:
				var k := 0.7071 if dx != 0.0 and dy != 0.0 else 1.0
				h.x += dx * WALK_X * k
				h.y += dy * WALK_Y * k
				if dx != 0.0:
					h.dir = int(dx)
				if h.st != "walk":
					_go(h, "walk")
			elif h.st != "idle":
				_go(h, "idle")
	h.x = clampf(h.x, Kit.X_EDGE, Kit.W - Kit.X_EDGE)
	h.y = clampf(h.y, Kit.Y_BACK, Kit.Y_FRONT)

static func _go(h: Dictionary, state: String) -> void:
	h.st = state
	h.t = 0

static func _swing(h: Dictionary, state: String) -> void:
	h.buf = 0
	h.swing += 1
	_go(h, state)

## The blow that is hitting on this tick: {"kind", "reach", "z", "damage"}, or {} when there is none.
static func blow(h: Dictionary) -> Dictionary:
	var m := {}
	var t: int = h.t
	if h.st == "punch":
		m = PUNCH
	elif h.st == "kick":
		m = KICK
	elif h.st == "jump" and h.air >= 0:
		m = AIR_KICK
		t = h.air
	if m.is_empty() or t < m.from or t > m.to:
		return {}
	return {"kind": h.st if h.st != "jump" else "air", "reach": m.reach, "z": m.z + h.z, "damage": m.damage}

## Does the hero's blow touch the thing at (x, y) on the floor, `half` px wide to each side, solid from z0 to z1 px high?
## Returns "punch", "kick", "air" or "". `memory` is a dictionary of the thing: one swing touches it only once.
static func touches(h: Dictionary, memory: Dictionary, x: float, y: float, half: float, z0: float, z1: float) -> String:
	var b := blow(h)
	if b.is_empty() or absf(y - h.y) > Kit.LANE or b.z + 26.0 < z0 or b.z - 75.0 > z1:   # a blow is aimed down at low things
		return ""
	var ahead: float = (x - h.x) * h.dir
	if ahead < -half or ahead - half > b.reach - 30.0:
		return ""
	var key := "swing%d" % h.slot
	if memory.get(key, -1) == h.swing:
		return ""
	memory[key] = h.swing
	return b.kind

## Hits the hero. Returns "hit", "guard" or "" (it was blinking, or already down). damage 0 only knocks him back.
static func hurt(h: Dictionary, damage: int, from_x: float, can_guard := true) -> String:
	if h.blink > 0 or h.st in ["down", "cheer"]:
		return ""
	var away := 1.0 if h.x >= from_x else -1.0
	if can_guard and h.st == "guard":
		h.x = clampf(h.x + away * 14.0, Kit.X_EDGE, Kit.W - Kit.X_EDGE)
		h.blink = 12
		return "guard"
	h.hp = maxi(h.hp - damage, 0)
	h.vx = away * 5.0
	h.air = -1
	h.blink = BLINK_TICKS
	h.dir = -int(away)
	_go(h, "hurt" if h.hp > 0 else "down")
	if h.st == "down":
		h.z = 0.0
	return "hit"

static func cheer(h: Dictionary) -> void:
	if h.st != "down":
		h.z = 0.0
		h.air = -1
		_go(h, "cheer")

# ---------------------------------------------------------------- drawing: x forward, y up, feet at 0

static func _pose(h: Dictionary, clock: int) -> Dictionary:
	var t: float = h.t
	var breath := sin(clock * 0.09 + h.slot) * 1.5
	var p := {"hip": Vector2(-2, 86), "chest": Vector2(3, 134 + breath), "head": Vector2(9, 163 + breath),
		"hand_a": Vector2(34, 128 + breath), "hand_b": Vector2(24, 116 + breath), "foot_a": Vector2(20, 7), "foot_b": Vector2(-22, 7)}
	match h.st:
		"walk":
			var a: float = h.t * 0.24
			p.foot_a = Vector2(cos(a) * 28, 7 + maxf(-sin(a), 0) * 16)
			p.foot_b = Vector2(-cos(a) * 28, 7 + maxf(sin(a), 0) * 16)
			p.hip.y += absf(sin(a)) * 4
			p.chest += Vector2(3, absf(sin(a - 0.3)) * 4)
			p.head += Vector2(4, absf(sin(a - 0.6)) * 4)
			p.hand_a = Vector2(16 - cos(a) * 24, 104 + absf(cos(a)) * 8)
			p.hand_b = Vector2(10 + cos(a) * 24, 104 + absf(cos(a)) * 8)
		"punch":
			var out := Kit.ease_out(Kit.span(t, 3, 5.5)) * (1.0 - Kit.ease_io(Kit.span(t, 9, 16)))
			var back := Kit.swell(Kit.span(t, 0, 5))
			var fist := Vector2(34 - 22 * back, 128).lerp(Vector2(94, 139), out)
			var lean := 14.0 * out - 7.0 * back
			p.hip.x += lean * 0.4
			p.chest.x += lean
			p.head.x += lean * 0.9
			p.foot_a.x += 12 * out
			p["hand_a" if h.swing % 2 == 0 else "hand_b"] = fist
			p["hand_b" if h.swing % 2 == 0 else "hand_a"] = Vector2(26 + lean * 0.5, 124)
		"kick":
			var up := Kit.ease_out(Kit.span(t, 5, 10)) * (1.0 - Kit.ease_io(Kit.span(t, 15, 27)))
			var fold := Kit.swell(Kit.span(t, 1, 11))
			p.foot_a = Vector2(20, 7).lerp(Vector2(106, 104), up) + Vector2(-20, 34) * fold * (1.0 - up)
			p.hip.x += 8 * up
			p.chest += Vector2(-20, -5) * up
			p.head += Vector2(-24, -8) * up
			p.hand_a = Vector2(4, 118).lerp(Vector2(34, 128), 1.0 - up)
			p.hand_b = Vector2(-44, 108).lerp(Vector2(24, 116), 1.0 - up)
		"jump":
			var tuck := Kit.swell(t / JUMP_TICKS)
			p.foot_a = Vector2(18, 7 + 34 * tuck)
			p.foot_b = Vector2(-16, 7 + 18 * tuck)
			p.hand_a = Vector2(30, 128 + 24 * tuck)
			p.hand_b = Vector2(-26, 112 + 26 * tuck)
			if h.air >= 0:
				var k := Kit.ease_out(Kit.span(h.air, 0, 4)) * (1.0 - Kit.span(h.air, 18, 26))
				p.foot_a = p.foot_a.lerp(Vector2(84, 60), k)
				p.chest.x -= 14 * k
				p.head.x -= 14 * k
		"guard":
			p.hip.y -= 6
			p.chest += Vector2(-3, -8)
			p.head += Vector2(-6, -11)
			p.hand_a = Vector2(32, 148)
			p.hand_b = Vector2(26, 128)
		"hurt":
			var k := Kit.swell(Kit.span(t, 0, HURT_TICKS))
			p.chest.x -= 20 * k
			p.head += Vector2(-32, -4) * k
			p.hand_a = Vector2(34, 128).lerp(Vector2(26, 86), k)
			p.hand_b = Vector2(24, 116).lerp(Vector2(20, 158), k)
			p.foot_a.y += 9 * k
		"cheer":
			var hop := absf(sin(t * 0.13))
			for key in ["hip", "chest", "head"]:
				p[key].y += 12 * hop
			p.foot_a.y += 9 * hop
			p.foot_b.y += 9 * hop
			p.hand_a = Vector2(30 + 5 * sin(t * 0.26), 196 + 12 * hop)
			p.hand_b = Vector2(-22, 100 + 12 * hop).lerp(Vector2(-26, 190), Kit.ease_io(Kit.span(t, 20, 40)))
		"down":
			var fall := Kit.ease_in(Kit.span(t, 0, 16))
			var bounce := Kit.swell(Kit.span(t, 16, 26)) * 8
			p.hip = p.hip.lerp(Vector2(-10, 15 + bounce), fall)
			p.chest = p.chest.lerp(Vector2(-58, 15 + bounce), fall)
			p.head = p.head.lerp(Vector2(-88, 17), fall)
			p.hand_a = p.hand_a.lerp(Vector2(-30, 9), fall)
			p.hand_b = p.hand_b.lerp(Vector2(-100, 40 - 30 * Kit.span(t, 16, 24)), fall)
			p.foot_a = p.foot_a.lerp(Vector2(72, 10), fall)
			p.foot_b = p.foot_b.lerp(Vector2(62, 22), fall)
	return p

static func _v(p: Vector2) -> Vector2:
	return Vector2(p.x, -p.y)

static func draw(c: CanvasItem, h: Dictionary, clock: int) -> void:
	Kit.shadow(c, Vector2(h.x, h.y), 78 if h.st != "down" else 150, h.z)
	if h.blink > 0 and h.st != "hurt" and (h.blink / 3) % 2 == 1:
		return
	var p := _pose(h, clock)
	var cloth: Color = CLOTH[h.slot]
	var trim: Color = TRIM[h.slot]
	var skin := Color("d9a074")
	var dark := cloth.darkened(0.35)
	c.draw_set_transform(Vector2(h.x, h.y - h.z), 0.0, Vector2(h.dir, 1))
	var hip := _v(p.hip)
	var chest := _v(p.chest)
	var head := _v(p.head)
	var hand_a := _v(p.hand_a)
	var hand_b := _v(p.hand_b)
	var foot_a := _v(p.foot_a)
	var foot_b := _v(p.foot_b)
	var elbow_b := Kit.joint(chest + Vector2(-9, 3), hand_b, 35, 35, -1)
	Kit.limb(c, chest + Vector2(-9, 3), elbow_b, 9, 8, skin.darkened(0.18))
	Kit.limb(c, elbow_b, hand_b, 8, 7, skin.darkened(0.18))
	Kit.disc(c, hand_b, 10, trim.darkened(0.2))
	var knee_b := Kit.joint(hip + Vector2(-7, 0), foot_b, 43, 43, 1)
	Kit.limb(c, hip + Vector2(-7, 0), knee_b, 14, 11, dark.darkened(0.2))
	Kit.limb(c, knee_b, foot_b, 11, 8, dark.darkened(0.2))
	Kit.limb(c, foot_b, foot_b + Vector2(13, 1), 8, 6, trim.darkened(0.25))
	var knee_a := Kit.joint(hip + Vector2(6, 0), foot_a, 43, 43, 1)
	Kit.limb(c, hip + Vector2(6, 0), knee_a, 15, 12, dark)
	Kit.limb(c, knee_a, foot_a, 12, 8, dark)
	Kit.limb(c, foot_a, foot_a + Vector2(14, 1), 8, 6, trim)
	Kit.limb(c, hip, chest, 16, 21, cloth)
	c.draw_line(hip + Vector2(-15, -5), hip + Vector2(15, -5), trim, 6)
	# the loose ends of the head band follow the body late
	var wave := sin(clock * 0.17) * 6 + (10.0 if h.st == "walk" else 0.0)
	for i in 2:
		var tail := PackedVector2Array([head + Vector2(-15, -5), head + Vector2(-29, 1 + i * 7 - wave * 0.4), head + Vector2(-43, 7 + i * 9 - wave)])
		c.draw_polyline(tail, Kit.INK, 8)
		c.draw_polyline(tail, trim, 4)
	Kit.limb(c, chest + Vector2(2, -12), head, 7, 7, skin)
	Kit.disc(c, head, 17, skin)
	c.draw_line(head + Vector2(-17, -5), head + Vector2(17, -7), trim, 7)
	var elbow_a := Kit.joint(chest + Vector2(7, 3), hand_a, 35, 35, -1)
	Kit.limb(c, chest + Vector2(7, 3), elbow_a, 10, 9, skin)
	Kit.limb(c, elbow_a, hand_a, 9, 8, skin)
	Kit.disc(c, hand_a, 11, trim)
	c.draw_set_transform(Vector2.ZERO)
