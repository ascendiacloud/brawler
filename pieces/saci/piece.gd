extends "res://kit/boss.gd"
## SACI, under the arches of Rio. STORYBOARD
## 0.0-0.9 s  A dust devil full of leaves zigzags in from the right, with a red cap tip showing over it.
## 0.9-2.1 s  It stops, its ribbons open and fly off, and he drops out of it on his one leg, bounces, tips the cap, blows a ring.
## Fight      He never walks: he hops, and each hop crouches, flies and lands. Every trick shows in his body first:
##   kick     coils low with the leg folded, spins in the air with the leg straight out (guard, or step away)
##   whirl    stirs the air with a finger until a dust devil stands beside him, then it wanders off (another lane)
##   cap      takes the cap off and winds it far behind; it flies low, turns and comes back (guard or jump, twice)
##   fake     phase 2: goes into a devil that splits in two around you; the one with the red tip is him (another lane)
##   smoke    phase 2: chest swells, the pipe glows, then a slow fat cloud rolls out (another lane, and wait)
##   storm    phase 3: spins the cap over his head; three devils cross in three lanes (the edges of the street, or weave)
##   After a trick he puts his thumb to his nose and laughs. That is the moment to hit him.
## Weakness   While the cap flies he is bareheaded and hides his hair with his hands. Hit him then: the cap falls to the
##            floor, he cannot vanish, he hops after it in panic, and every blow counts double until he wears it again.
## A hit      white flash, he leans away from the blow, the cap swings late, a star burst; out of a trick he also freezes.
## Defeat     The cap is knocked off, he sits down and sulks, a small bottle hops in, drinks him up, corks itself and hops away.
const SKIN := Color("7a4a35")
const HAIR := Color("2c1c22")
const CAP := Color("e2322f")
const SHORTS := Color("2f8f5b")
const ROPE := Color("ffd25e")
const DUST := Color("e3b98c")
const DUST_LIT := Color("fff0cf")
const DUST_DARK := Color("8d5a6b")
const LEAF := Color("7cc242")
const EMBER := Color("ff9a3c")
const CAP_LIVE := 104

func info() -> Dictionary:
	return {"kind": "boss", "title": "Saci", "city": "rio", "seconds": 99, "intro": 126, "outro": 215}

func start() -> void:
	s.boss = {"x": 690.0, "y": 420.0, "half": 36.0, "tall": 165.0, "hp": 344 if s.players == 1 else 660, "z": 0.0}
	s.rest = 40
	s.turn = 0
	s.since = 0
	s.last_pick = ""
	s.from = Vector2(690, 420)
	s.to = Vector2(690, 420)
	s.fake_x = 0.0
	s.hit_at = -100
	s.hit_dir = 1.0
	s.stop = 0
	s.hop = 0
	s.land = [-100, 0.0, 0.0]
	s.lag = 0.0
	s.old_x = 690.0
	s.cap = {"on": "head", "x": 0.0, "y": 0.0, "z": 0.0}
	s.aim = 690.0
	s.away = 1.0

func moves() -> Dictionary:
	return {
		"kick": {"warn": 30, "live": 12, "wide": 170, "deep": 62, "damage": 14, "guard": true, "jump": false},
		"whirl": {"warn": 42, "live": 120, "wide": 88, "deep": 48, "damage": 15, "guard": false, "jump": false},
		"cap": {"warn": 34, "live": CAP_LIVE, "wide": 62, "deep": 42, "damage": 12, "guard": true, "jump": true},
		"fake": {"warn": 46, "live": 62, "wide": 88, "deep": 48, "damage": 16, "guard": false, "jump": false},
		"smoke": {"warn": 40, "live": 130, "wide": 130, "deep": 58, "damage": 11, "guard": false, "jump": false},
		"storm": {"warn": 54, "live": 112, "wide": 84, "deep": 34, "damage": 15, "guard": false, "jump": false},
	}

func poses() -> Array:
	return [["intro", "dust devil comes in, opens, he drops on one leg, tips the cap, blows a smoke ring, 126 ticks"],
		["idle", "stands on one leg, knee giving, arms balancing, cap tip swinging, loop"],
		["hop", "crouch 7 ticks, fly with the leg folded 15, land and squash 4"],
		["kick", "coils low 30 ticks, spins in the air with the leg straight out 12, lands"],
		["whirl", "finger high, stirring, 42 ticks, then sends it off with an open hand"],
		["cap", "cap in hand, wound far behind 34 ticks, throws, then both hands over the hair until it returns, 104"],
		["bare", "panic: hops after the cap on the floor, hands on the head"], ["wear", "scoops the cap up and pulls it down hard, 18 ticks"],
		["smoke", "chest swells, cheeks round, ember bright 40 ticks, blows leaning forward"],
		["vanish", "spins thin inside the ribbons, 18 ticks; the same backwards to come out"],
		["fake", "only the red tip shows over one of two devils"], ["dizzy", "thrown out of the devil, sits swaying, 80 ticks"],
		["storm", "cap spinning on a finger high over the head, 54 ticks"], ["taunt", "thumb on the nose, fingers waving, shoulders laughing"],
		["phase", "stamps, laughs with the head back, leaves burst out"], ["hurt", "leans away from the blow, 7 ticks"],
		["defeat", "cap flies off, sits with crossed arms, stretches into the bottle; cork; the bottle hops away, 215 ticks"]]

# ---------------------------------------------------------------- behaviour

func boss_tick() -> void:
	var b: Dictionary = s.boss
	if s.t == intro_ticks():
		play("laugh")
	if s.stop > 0:                 # a short freeze on a hit, only when no attack is running
		s.stop -= 1
		if s.strikes.is_empty():
			b.t -= 1
			return
	s.lag = lerpf(s.lag, clampf((b.x - s.old_x) * b.dir, -9.0, 9.0), 0.16)
	s.old_x = b.x
	var h := nearest_hero()
	_steer()
	match b.st:
		"idle":
			_hop(h.x - b.dir * 128.0, h.y)
			if s.hop == 0:
				b.dir = 1 if h.x > b.x else -1
				if b.t >= s.rest:
					_choose(h)
		"kick":
			b.z = 34.0 * Kit.swell(Kit.span(b.t, 24, 48))
			if b.t == 30:
				play("whoosh")
			if b.t >= 30 and b.t < 42:
				b.x = clampf(b.x + b.dir * 5.0, 50.0, 910.0)
			if b.t == 48:
				_landed()
			if b.t >= 58:
				_taunt()
		"whirl":
			if b.t == 10 or b.t == 42:
				play("wind")
			if b.t >= 66:
				_taunt()
		"smoke":
			if b.t == 40:
				play("puff")
			if b.t >= 72:
				_taunt()
		"cap":
			if b.t == 34:
				play("cap")
				s.cap.on = "fly"
			if b.t >= 34 + CAP_LIVE:
				s.cap.on = "head"
				play("catch")
				_taunt()
		"bare":
			_hop(s.cap.x, s.cap.y)
			if s.hop == 0:
				b.dir = 1 if s.cap.x > b.x else -1
				if absf(b.x - s.cap.x) < 22.0 and b.t >= 80 or b.t >= 210:
					go("wear")
		"wear":
			if b.t == 9:
				s.cap.on = "head"
				play("catch")
			if b.t >= 22:
				_vanish(h)
		"vanish":
			if b.t == 2:
				play("wind")
			if b.t >= 18:
				go("ride")
		"ride":
			var u := Kit.ease_io(Kit.span(b.t, 0, 28))
			var way: Vector2 = s.from.lerp(s.to, u)
			b.x = way.x
			b.y = clampf(way.y + 26.0 * sin(u * TAU), 366.0, 476.0)
			if b.t >= 28:
				b.dir = 1 if h.x > b.x else -1
				go("pop")
		"pop":
			if b.t == 12:
				_landed()
			if b.t >= 20:
				_rest()
		"fake":
			if b.t == 2:
				play("wind")
			if b.t == 20:
				var left := clampf(h.x - 290.0, 70.0, 890.0)
				var right := clampf(h.x + 290.0, 70.0, 890.0)
				var side := rand_int(0, 1)
				b.x = left if side == 0 else right
				s.fake_x = right if side == 0 else left
				b.y = h.y
				b.dir = 1 if side == 0 else -1
				strike("fake", b.x, b.y, b.dir * 8.6)
				play("laugh")
			if b.t == 66:
				play("wind")
			if b.t > 66:
				b.x = clampf(b.x + b.dir * 8.6, 60.0, 900.0)
				s.fake_x -= b.dir * 8.6
			if b.t >= 128:
				b.dir = 1 if h.x > b.x else -1
				go("pop")
		"dizzy":
			if b.t >= 80:
				_rest()
		"storm":
			if b.t == 6 or b.t == 54:
				play("wind")
			if b.t >= 120:
				_taunt()
		"taunt":
			if b.t == 4:
				play("laugh")
			if b.t >= [52, 44, 34][s.phase - 1]:
				_rest()
		"phase":
			if b.t == 8 or b.t == 24:
				_landed()
			if b.t >= 58:
				_vanish(h)

## Whirlwinds wander, and the cap slows, turns and comes home.
func _steer() -> void:
	for k in s.strikes:
		var live: int = k.t - int(table()[k.name].warn)
		if live < 0:
			continue
		if k.name == "whirl":
			k.vy = 0.8 * sin(live * 0.07)
		elif k.name == "cap":
			k.vx = s.boss.dir * 13.0 * (1.0 - 2.0 * (live + 0.5) / CAP_LIVE)
			s.cap.x = k.x
			s.cap.y = k.y
			s.cap.z = 58.0

func _landed() -> void:
	s.land = [s.t, s.boss.x, s.boss.y]
	play("hop")

## One hop at a time; each phase has its own rhythm: easy, then quick and short, then long and high.
func _hop(x: float, y: float) -> void:
	var b: Dictionary = s.boss
	var scared: bool = b.st == "bare"
	var air: int = 11 if scared else [15, 10, 20][s.phase - 1]
	if s.hop == 0 and not scared and absf(x - b.x) < 16.0 and absf(y - b.y) < 9.0 and s.t % 60 > 8:
		return
	s.hop += 1
	if s.hop > 7 and s.hop <= 7 + air:
		b.z = [30.0, 20.0, 54.0][s.phase - 1] * Kit.swell(Kit.span(s.hop, 7, 7 + air))
		b.x = clampf(move_toward(b.x, x, 3.4 if scared else 4.6), 60.0, 900.0)
		b.y = clampf(move_toward(b.y, y, 2.4), 366.0, 476.0)
	if s.hop == 7 + air:
		b.z = 0.0
		_landed()
	if s.hop >= 12 + air:
		s.hop = 0

func _rest() -> void:
	s.boss.z = 0.0
	s.hop = 0
	s.rest = [42, 30, 30][s.phase - 1]
	go("idle")

func _taunt() -> void:
	s.boss.z = 0.0
	go("taunt")

func _vanish(h: Dictionary) -> void:
	s.since = 0
	s.hop = 0
	s.boss.z = 0.0
	s.from = Vector2(s.boss.x, s.boss.y)
	s.to = Vector2(rand_int(620, 830) if h.x < 480.0 else rand_int(130, 340), rand_int(380, 462))
	go("vanish")

func _choose(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	s.since += 1
	if s.since > 3:
		_vanish(h)
		return
	s.turn += 1
	var list: Array = [["cap", "kick", "whirl", "kick"], ["fake", "cap", "smoke", "kick", "whirl"], ["storm", "cap", "fake", "kick", "smoke"]][s.phase - 1]
	var pick: String = list[(s.turn + rand_int(0, 1)) % list.size()]
	if pick == "kick" and absf(h.x - b.x) > 230.0:
		pick = "cap"
	if pick == s.last_pick:
		pick = list[(list.find(pick) + 1) % list.size()]
	s.last_pick = pick
	go(pick)
	b.z = 0.0
	match pick:
		"kick":
			strike("kick", b.x + b.dir * 70.0, b.y, b.dir * 5.0)
		"whirl":
			strike("whirl", clampf(b.x + b.dir * 84.0, 40.0, 920.0), b.y, b.dir * 6.0)
		"cap":
			strike("cap", b.x + b.dir * 50.0, b.y, b.dir * 13.0)
		"smoke":
			strike("smoke", b.x + b.dir * 96.0, b.y, b.dir * 3.0)
		"storm":
			var side := 1.0 if rand_int(0, 1) == 0 else -1.0
			for i in 3:
				var way := side if i != 1 else -side
				strike("storm", 480.0 - way * [340.0, 430.0, 340.0][i], [389.0, 421.0, 453.0][i], way * [7.4, 6.4, 7.4][i])

func boss_hurt(_kind: String, damage: int, hero: Dictionary) -> int:
	var b: Dictionary = s.boss
	if b.st in ["vanish", "ride", "phase"] or b.st == "fake" and (b.t < 20 or b.t > 66):
		return 0
	s.hit_at = s.t
	s.hit_dir = 1.0 if b.x >= hero.x else -1.0
	s.stop = 4
	var real := damage
	if b.st == "fake":               # you found him: he is thrown out
		s.strikes = s.strikes.filter(func(k): return k.name != "fake")
		go("dizzy")
		play("crack")
	elif s.cap.on != "head":
		real = damage * 2
		if b.st == "cap":
			s.strikes = s.strikes.filter(func(k): return k.name != "cap")
			s.cap = {"on": "floor", "x": clampf(s.cap.x, 70.0, 890.0), "y": s.cap.y, "z": 0.0}
			s.hop = 0
			go("bare")
			play("crack")
	if b.hp <= real:
		s.cap = {"on": "head", "x": b.x, "y": b.y, "z": 0.0}
		play("bottle")
		# the last blow knocks him clear of the heroes and the edges, so the sulk and the bottle are seen
		var aim := clampf(b.x + 150.0 * s.hit_dir, 190.0, 770.0)
		for h in s.heroes:
			var hx: float = h.x
			if absf(hx - aim) < 140.0:
				aim = hx + (140.0 if aim >= hx else -140.0)
				if aim < 170.0 or aim > 790.0:
					aim = hx + (-140.0 if aim > hx else 140.0)
		s.aim = clampf(aim, 150.0, 810.0)
		var mean := 0.0
		for h in s.heroes:
			mean += float(h.x) / s.heroes.size()
		s.away = 1.0 if s.aim >= mean else -1.0       # the bottle comes and goes on the side away from the heroes
	return real

func phase_changed(_phase: int) -> void:
	s.strikes.clear()
	s.cap.on = "head"
	s.boss.z = 0.0
	s.hop = 0
	s.turn = 1 if s.phase == 2 else 2
	go("phase")
	play("roar")

func bot_goal(_p: int) -> Dictionary:
	return {"x": s.boss.x, "y": s.boss.y, "attack": not s.boss.st in ["vanish", "ride", "fake", "phase"]}

func make_sounds() -> Dictionary:
	var ha := Synth.tone(620, 430, 0.1, 0.3, "triangle", 0.01)
	var hop := Synth.mix([Synth.tone(210, 80, 0.1, 0.35), Synth.hiss(0.07, 0.2, 0.5)])
	var clink := Synth.mix([Synth.tone(1900, 1850, 0.12, 0.16), Synth.tone(2850, 2800, 0.08, 0.08)])
	# the whole defeat in one sound: the cap goes, the bottle hops in, drinks, corks, hops away
	var end := Synth.after(Synth.tone(900, 200, 0.4, 0.35, "triangle"), clink, 1.0)
	end = Synth.after(end, clink, 1.25)
	end = Synth.after(end, Synth.mix([Synth.tone(180, 1500, 0.6, 0.35, "triangle", 0.2), Synth.hiss(0.6, 0.3, 0.6)]), 1.75)
	end = Synth.after(end, Synth.tone(300, 900, 0.09, 0.6), 2.25)
	for i in 3:
		end = Synth.after(end, clink, 2.72 + i * 0.3)
	return {
		"hop": hop,
		"laugh": Synth.after(ha, Synth.after(ha, Synth.after(Synth.tone(700, 480, 0.1, 0.3, "triangle", 0.01), Synth.tone(560, 300, 0.22, 0.3, "triangle", 0.01), 0.12), 0.12), 0.12),
		"whoosh": Synth.mix([Synth.hiss(0.24, 0.4, 0.6), Synth.tone(260, 620, 0.16, 0.2)]),
		"wind": Synth.mix([Synth.hiss(0.8, 0.4, 0.88), Synth.tone(240, 420, 0.7, 0.1, "triangle", 0.2)]),
		"puff": Synth.hiss(0.6, 0.45, 0.8),
		"cap": Synth.after(Synth.hiss(0.12, 0.35, 0.3), Synth.after(Synth.hiss(0.12, 0.28, 0.3), Synth.hiss(0.12, 0.2, 0.3), 0.13), 0.13),
		"catch": Synth.mix([Synth.tone(300, 520, 0.09, 0.35), Synth.hiss(0.05, 0.3, 0.2)]),
		"crack": Synth.mix([Synth.tone(1100, 160, 0.3, 0.35, "triangle"), Synth.hiss(0.2, 0.4, 0.4)]),
		"roar": Synth.mix([Synth.tone(300, 760, 0.6, 0.28, "saw", 0.1), Synth.hiss(0.8, 0.45, 0.85)]),
		"bottle": end,
	}

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var b: Dictionary = s.boss
	draw_warnings(c)
	if b.st == "fake" and b.t >= 20 and b.t < 66:     # the false one threatens in the same way: only the red tip tells
		c.draw_set_transform(Vector2(s.fake_x, b.y), 0.0, Vector2(44, 24))
		c.draw_circle(Vector2.ZERO, 1.0, Color(1.0, 0.25, 0.2, 0.16))
		c.draw_circle(Vector2.ZERO, (b.t - 20) / 46.0, Color(1.0, 0.25, 0.2, 0.16))
		c.draw_set_transform(Vector2.ZERO)
	var order := [[b.y, 1, b]]
	for h in s.heroes:
		order.append([h.y, 0, h])
	for k in s.strikes:
		order.append([k.y + 1.0, 2, k])
	if s.cap.on == "floor":
		order.append([s.cap.y - 1.0, 3, s.cap])
	order.sort_custom(func(p, q): return p[0] < q[0])
	for one in order:
		match one[1]:
			0:
				Hero.draw(c, one[2], s.t)
			1:
				_boss_all(c, b)
			2:
				_strike(c, one[2])
			3:
				Kit.shadow(c, Vector2(s.cap.x, s.cap.y), 54)
				_loose_cap(c, Vector2(s.cap.x, s.cap.y - 8 - 5 * absf(sin(s.t * 0.2))), sin(s.t * 0.2) * 0.12, 1.0)
	_dust(c, s.t - int(s.land[0]), Vector2(s.land[1], s.land[2]))
	Kit.burst(c, Vector2(b.x - s.hit_dir * 20.0, b.y - b.z - 96.0), s.t - s.hit_at, 46.0 if s.cap.on != "head" else 34.0, ROPE if s.cap.on != "head" else DUST_LIT, s.hit_at)

func _dust(c: CanvasItem, age: float, at: Vector2) -> void:
	if age < 0.0 or age >= 16.0:
		return
	var u := age / 16.0
	for i in 6:
		var side := -1.0 if i % 2 == 0 else 1.0
		var p := at + Vector2(side * (10 + (14 + 9 * i) * Kit.ease_out(u)), 2 - (4 + 3 * i) * u)
		c.draw_circle(p, (4 + 4 * Kit.noise(i)) * (1.0 - u) + 1.0, Color(DUST_LIT if i < 3 else DUST, 0.8 * (1.0 - u)))

## A whirlwind: separate ribbons, each a band that winds part of the way round, the far halves first and darker.
## open: 0 tight, 1 the ribbons have flown apart. tip: how much of a red cap shows over it.
func _devil(c: CanvasItem, at: Vector2, high: float, wide: float, n: int, size: float, open := 0.0, tip := 0.0) -> void:
	if size <= 0.14 or open >= 0.92:
		return
	Kit.shadow(c, at, wide * 0.8 * size)
	var clock: float = s.t
	var rows := 9
	for front in 2:
		if front == 1 and tip > 0.0:
			var top := at + Vector2(_sway(clock, 1.0, n), -high * size - 4)
			_cap_shape(c, top + Vector2(0, 16 - 22 * tip), 1.0, sin(clock * 0.3) * 5.0, 0.0, CAP)
		for i in rows:
			var u := (i + 0.5) / rows
			var r := (13.0 + (wide * 0.5 - 13.0) * pow(u, 0.75)) * size * (1.0 + 1.3 * open) * (0.86 + 0.28 * Kit.noise(i * 5 + n))
			var mid := at + Vector2(_sway(clock, u, n) * size, -high * u * size * (1.0 + 0.3 * open))
			var turn := clock * (0.34 - 0.13 * u) + i * 2.1 + n
			var from := PI if front == 0 else 0.0           # back half, then front half
			var thick := (7.0 + 9.0 * u) * size * (1.0 - open)
			var a0 := from + 0.5 + 0.5 * sin(turn)
			var a1 := from + PI - 0.5 + 0.5 * sin(turn * 0.7 + 1.0)
			var up := PackedVector2Array()
			var low := PackedVector2Array()
			for j in 9:
				var q := j / 8.0
				var a := lerpf(a0, a1, q)
				var p := mid + Vector2(cos(a) * r, sin(a) * r * 0.27 - (q - 0.5) * 13.0 * size)
				var w := thick * (0.08 + 0.92 * sin(PI * clampf(q, 0.02, 0.98)))
				up.append(p - Vector2(0, w * 0.5))
				low.append(p + Vector2(0, w * 0.5))
			low.reverse()
			var band := up.duplicate()
			band.append_array(low)
			var col := DUST_DARK if front == 0 else (DUST_LIT if i % 3 == 0 else DUST)
			c.draw_colored_polygon(band, Color(col, (0.75 if front == 0 else 0.92) * (1.0 - open)))
			if front == 1:
				c.draw_polyline(low, Color(Kit.INK, 0.75 * (1.0 - open)), 2.0)
	for i in 7:
		var u := fposmod(Kit.noise(i + n) + clock * 0.011, 1.0)
		var a := clock * 0.21 + i * 2.4
		var p := at + Vector2(cos(a) * wide * (0.3 + 0.36 * u) * size * (1.0 + 2.0 * open), -high * u * size + sin(a) * 9)
		_leaf(c, p, a * 1.7, 7.0 * size, LEAF if i % 3 != 0 else Color("e055b8"))
	for i in 5:
		var a := clock * 0.3 + i * TAU / 5.0
		c.draw_circle(at + Vector2(cos(a) * wide * 0.36 * size, sin(a) * 6 - 2), (5 + 4 * Kit.noise(i + n)) * size, Color(DUST_LIT, 0.6 * (1.0 - open)))

func _sway(clock: float, u: float, n: int) -> float:
	return sin(clock * 0.11 + n + u * 3.4) * 13.0 * u

func _leaf(c: CanvasItem, p: Vector2, a: float, r: float, col: Color) -> void:
	var d := Vector2(cos(a), sin(a)) * r
	var o := d.orthogonal() * 0.45
	c.draw_colored_polygon(PackedVector2Array([p - d * 1.35, p + o * 1.7, p + d * 1.35, p - o * 1.7]), Kit.INK)
	c.draw_colored_polygon(PackedVector2Array([p - d, p + o, p + d, p - o]), col)

func _strike(c: CanvasItem, k: Dictionary) -> void:
	var m: Dictionary = table()[k.name]
	var live: float = k.t - m.warn
	var at := Vector2(k.x, k.y)
	var out: float = Kit.ease_io(Kit.span(live, m.live - 14, m.live))
	match k.name:
		"whirl":
			_devil(c, at, 158, 104, k.id, Kit.ease_io(Kit.span(k.t, 4, 40)) * (1.0 + 0.08 * Kit.swell(Kit.span(live, 0, 12))), out)
		"storm":
			_devil(c, at, 176, 100, k.id * 3, Kit.ease_io(Kit.span(k.t, 2, 46)), out)
		"cap":
			if live > 0.0:
				Kit.shadow(c, at, 56, 58)
				for i in 3:
					var a: float = s.t * 0.7 - i * 0.9
					c.draw_arc(at + Vector2(-k.vx * i * 1.2, -58), 30 - i * 4, a, a + 1.9, 10, Color(DUST_LIT, 0.55 - 0.15 * i), 4)
				_loose_cap(c, at + Vector2(0, -58), s.t * 0.55, 1.05)
		"smoke":
			if live > 0.0:
				_cloud(c, at, Kit.ease_out(Kit.span(live, 0, 22)), out, k.id)

func _cloud(c: CanvasItem, at: Vector2, grown: float, gone: float, n: int) -> void:
	Kit.shadow(c, at, 124 * grown * (1.0 - gone))
	var a := 0.9 * (1.0 - gone)
	var lobes := []
	for i in 10:
		var u := i / 10.0
		var p := at + Vector2(sin(i * 2.4 + s.t * 0.03) * 44 * grown, -14 - 112 * u * grown + sin(s.t * 0.06 + i) * 5)
		lobes.append([p, (20 + 15 * Kit.noise(i + n)) * grown * (1.0 + 0.5 * gone)])
	for tone in 4:
		for l in lobes:
			var p: Vector2 = l[0]
			var r: float = l[1]
			if tone == 0:
				c.draw_circle(p, r + 3, Color(Kit.INK, a))
			elif tone == 1:
				c.draw_circle(p, r, Color(0.42, 0.36, 0.52, a))
			elif tone == 2:
				c.draw_circle(p + Vector2(-3, -5), r * 0.78, Color(0.63, 0.56, 0.7, a))
			else:
				c.draw_circle(p + Vector2(-6, -10), r * 0.36, Color(0.87, 0.82, 0.88, a))
	for i in 3:
		var p: Vector2 = lobes[i * 3 + 1][0]
		c.draw_arc(p, 11, s.t * 0.05 + i, s.t * 0.05 + i + 4.2, 12, Color(0.26, 0.2, 0.36, a), 3)

## A rounded chain of parts with one common outline.
func _chain(c: CanvasItem, pts: Array, radii: Array, col: Color) -> void:
	for layer in 3:
		for i in pts.size():
			var p: Vector2 = pts[i]
			var r: float = radii[i]
			if layer == 0:
				r += 3.0
			elif layer == 2:
				p += Vector2(-0.3, -0.38) * r
				r *= 0.36
			var paint := Kit.INK if layer == 0 else col if layer == 1 else col.lightened(0.24)
			c.draw_circle(p, r, paint)
			if i > 0:
				var q: Vector2 = pts[i - 1]
				var rq: float = radii[i - 1]
				if layer == 0:
					rq += 3.0
				elif layer == 2:
					q += Vector2(-0.3, -0.38) * rq
					rq *= 0.36
				if p.distance_to(q) > 1.0:
					var side := (p - q).orthogonal().normalized()
					c.draw_colored_polygon(PackedVector2Array([q + side * rq, p + side * r, p - side * r, q - side * rq]), paint)

## The cap, from its band at `at`: it falls back and its tip arrives late.
func _cap_shape(c: CanvasItem, at: Vector2, size: float, lag: float, lift: float, col: Color) -> void:
	var pts := [at, at + Vector2(-2 - lag * 0.4, -20 - lift * 0.3) * size, at + Vector2(-13 - lag * 1.3, -36 - lift) * size,
		at + Vector2(-30 - lag * 2.4, -36 - lift * 2.0) * size, at + Vector2(-42 - lag * 3.4, -24 - lift * 3.0) * size]
	_chain(c, pts, [18.0 * size, 16.0 * size, 11.0 * size, 7.0 * size, 5.0 * size], col)
	_chain(c, [at + Vector2(-17, 3) * size, at + Vector2(17, 1) * size], [5.0 * size, 5.0 * size], col.darkened(0.28))

func _loose_cap(c: CanvasItem, at: Vector2, a: float, size: float) -> void:
	c.draw_set_transform(at, a, Vector2.ONE * size)
	_cap_shape(c, Vector2(6, 10), 1.0, 0.0, 0.0, CAP)
	c.draw_set_transform(Vector2.ZERO)

func _boss_all(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	var at := Vector2(b.x, b.y)
	match b.st:
		"intro":
			var u := Kit.ease_io(Kit.span(s.t, 0, 54))
			var p := at + Vector2(330.0 * (1.0 - u), sin(u * TAU * 1.5) * 34.0 * (1.0 - u))
			if s.t >= 58:
				_saci(c, b, 1.0)
			_devil(c, p, 180, 124, 5, 1.0, Kit.ease_io(Kit.span(s.t, 54, 78)), 1.0 - Kit.span(s.t, 54, 60))
		"vanish":
			var u := Kit.ease_io(Kit.span(t, 0, 16))
			_saci(c, b, 1.0 - u)
			_devil(c, at, 170, 112, 5, u, 0.0, u)
		"ride":
			_devil(c, at, 170, 112 - 26 * Kit.swell(t / 28.0), 5, 1.0, 0.0, 1.0)
		"pop":
			_saci(c, b, Kit.ease_out(Kit.span(t, 0, 10)))
			_devil(c, at, 170, 112, 5, 1.0, Kit.ease_out(Kit.span(t, 0, 18)))
		"fake":
			if t < 20:
				var u := Kit.ease_io(Kit.span(t, 0, 16))
				_saci(c, b, 1.0 - u)
				_devil(c, at, 170, 112, 5, u * (1.0 - 0.7 * Kit.ease_in(Kit.span(t, 15, 20))))
			else:
				var u := Kit.overshoot(Kit.span(t, 20, 36))
				var peek := Kit.ease_io(Kit.span(t, 28, 40)) * (0.8 + 0.2 * sin(t * 0.4))
				var spent := Kit.ease_io(Kit.span(t, 76, 98))
				_devil(c, Vector2(s.fake_x, b.y - 1), 170, 112, 9, u, spent)
				_devil(c, at, 170, 112, 5, u, 0.0, peek)
		"defeat":
			_defeat(c, b)
		_:
			_saci(c, b, 1.0)

## body: 1 solid, 0 spun thin into the wind.
func _saci(c: CanvasItem, b: Dictionary, body: float) -> void:
	if body <= 0.04:
		return
	var t: float = b.t
	var beat := sin(s.t * 0.13)
	var foot := Vector2(3, -7)
	var hip := Vector2(-2, -60 + beat * 1.5)
	var chest := Vector2(3, -98 + beat * 2.0)
	var head := Vector2(9, -130 + beat * 2.0)
	var hand_a := Vector2(38, -82 + beat * 4)
	var hand_b := Vector2(-34, -78 - beat * 4)
	var z: float = b.z
	var lift := 0.0                 # the cap tip rises
	var lag: float = s.lag
	var turn := 1.0
	var tilt := 0.0
	var squash := 0.0
	var smile := 0.6
	var ember := 0.35 + 0.2 * sin(s.t * 0.08)
	var cheeks := 0.0
	var cap_on: bool = s.cap.on == "head"
	var in_hand := false
	var spin_cap := false
	var worried := not cap_on
	match b.st:
		"intro":
			var fall := Kit.ease_in(Kit.span(s.t, 58, 74))
			z = 74.0 * (1.0 - fall) + 16.0 * Kit.swell(Kit.span(s.t, 74, 86))
			squash = 0.3 * Kit.swell(Kit.span(s.t, 73, 82)) + 0.14 * Kit.swell(Kit.span(s.t, 86, 94))
			turn = cos((1.0 - Kit.ease_out(Kit.span(s.t, 58, 78))) * TAU * 1.5)
			lift = 9.0 * (1.0 - fall)
			var tip := Kit.ease_io(Kit.span(s.t, 88, 98)) * (1.0 - Kit.ease_io(Kit.span(s.t, 114, 126)))
			hand_a = hand_a.lerp(Vector2(26, -146), tip)
			hand_b = hand_b.lerp(Vector2(-26, -64), tip)
			head += Vector2(4, 7) * tip
			smile = 1.0
			ember = 1.0 - Kit.span(s.t, 104, 124)
		"idle", "bare":
			var air: int = 11 if b.st == "bare" else [15, 10, 20][s.phase - 1]
			var n: float = s.hop
			if n > 0:
				squash = 0.2 * Kit.swell(Kit.span(n, 0, 9)) + 0.24 * Kit.swell(Kit.span(n, 6 + air, 12 + air))
				var fly := Kit.swell(Kit.span(n, 6, 8 + air))
				foot += Vector2(-12, -17) * fly
				chest.x += 7 * fly
				head.x += 9 * fly
				hand_a += Vector2(6, -34) * fly
				hand_b += Vector2(-10, -30) * fly
				lift = 7.0 * (Kit.span(n, 7, 7 + air) - 0.4) * fly
			if b.st == "bare":
				hand_a = head + Vector2(17, -15 + beat * 3)
				hand_b = head + Vector2(-17, -15 - beat * 3)
				tilt = sin(t * 0.5) * 0.05
				if absf(b.x - s.cap.x) < 22.0:
					hand_a = Vector2(36, -24)
					squash += 0.12
		"wear":
			var down := 1.0 - Kit.ease_io(Kit.span(t, 2, 9))
			squash = 0.3 * down + 0.16 * Kit.swell(Kit.span(t, 9, 18))
			hand_a = Vector2(32, -20) if t < 6 else head + Vector2(17, -12)
			hand_b = head + Vector2(-17, -12)
			smile = 1.0
		"kick":
			var coil := Kit.overshoot(Kit.span(t, 0, 18)) * (1.0 - Kit.span(t, 24, 30))
			squash = 0.27 * coil + 0.26 * Kit.swell(Kit.span(t, 46, 57))
			tilt = -0.3 * coil
			hand_a = hand_a.lerp(Vector2(-34, -92), coil)
			hand_b = hand_b.lerp(Vector2(-48, -56), coil)
			lag -= 5.0 * coil
			var out := Kit.ease_out(Kit.span(t, 26, 31)) * (1.0 - Kit.ease_io(Kit.span(t, 41, 48)))
			foot = foot.lerp(Vector2(102, -66), out)
			hip = hip.lerp(Vector2(14, -62), out)
			chest = chest.lerp(Vector2(-18, -88), out)
			head = head.lerp(Vector2(-32, -116), out)
			hand_a = hand_a.lerp(Vector2(-2, -134), out)
			hand_b = hand_b.lerp(Vector2(-66, -70), out)
			if t > 31 and t < 42:
				var spin := cos((t - 31) / 11.0 * TAU)
				turn = signf(spin) * maxf(absf(spin), 0.3)
			smile = 1.0
		"whirl":
			var up := Kit.overshoot(Kit.span(t, 0, 14)) * (1.0 - Kit.span(t, 40, 45))
			var sent := Kit.ease_out(Kit.span(t, 41, 47)) * (1.0 - Kit.ease_io(Kit.span(t, 54, 66)))
			hand_a = hand_a.lerp(Vector2(38, -166) + Vector2(cos(t * 0.5) * 16, sin(t * 0.5) * 7), up).lerp(Vector2(72, -98), sent)
			hand_b = hand_b.lerp(Vector2(-26, -64), up)
			tilt = -0.1 * up + 0.2 * sent
			squash = 0.07 * up * (1.0 + sin(t * 0.5)) + 0.1 * sent
		"cap":
			var back := Kit.ease_io(Kit.span(t, 4, 20))
			var out := Kit.ease_out(Kit.span(t, 31, 37))
			var hide := Kit.ease_io(Kit.span(t, 46, 56)) * (1.0 - Kit.ease_io(Kit.span(t, 122, 132)))
			var grab := Kit.ease_io(Kit.span(t, 122, 134))
			in_hand = t < 34
			cap_on = false
			worried = t > 40
			hand_a = hand_a.lerp(head + Vector2(8, -22), Kit.ease_out(Kit.span(t, 0, 5))).lerp(Vector2(-62, -112), back).lerp(Vector2(76, -86), out)
			hand_a = hand_a.lerp(head + Vector2(17, -15), hide).lerp(Vector2(48, -74), grab)
			hand_b = hand_b.lerp(Vector2(38, -104), back * (1.0 - out)).lerp(head + Vector2(-17, -15 + 3 * sin(t * 0.6)), hide)
			tilt = -0.26 * back * (1.0 - out) + 0.24 * out * (1.0 - Kit.span(t, 42, 52))
			squash = 0.17 * back * (1.0 - out)
			if hide > 0.5:
				z = 9.0 * absf(sin(t * 0.28))
		"smoke":
			var full := Kit.ease_io(Kit.span(t, 0, 30)) * (1.0 - Kit.span(t, 38, 44))
			var blow := Kit.ease_out(Kit.span(t, 38, 44)) * (1.0 - Kit.ease_io(Kit.span(t, 58, 72)))
			cheeks = full
			ember = 0.4 + 0.6 * full
			chest += Vector2(-10 * full + 16 * blow, -7 * full)
			head += Vector2(-16 * full + 22 * blow, -8 * full + 8 * blow)
			hand_a = hand_a.lerp(Vector2(40, -112), maxf(full, blow))
			hand_b = hand_b.lerp(Vector2(-42, -56), full)
			smile = 0.1
		"storm":
			var up := Kit.overshoot(Kit.span(t, 0, 16)) * (1.0 - Kit.ease_io(Kit.span(t, 104, 118)))
			cap_on = t >= 112
			worried = false
			spin_cap = t < 112
			hand_a = hand_a.lerp(Vector2(16, -178), up)
			hand_b = hand_b.lerp(Vector2(-56, -112), up)
			z = 15.0 * absf(sin(t * 0.19)) * up
			squash = 0.12 * maxf(0.0, cos(t * 0.38)) * up
			smile = 1.0
		"taunt":
			var up := Kit.overshoot(Kit.span(t, 0, 10)) * (1.0 - Kit.ease_io(Kit.span(t, 28, 40)) if s.phase == 3 else 1.0)
			var shake := absf(sin(t * 0.42))
			hand_a = hand_a.lerp(head + Vector2(26, 3), up)
			hand_b = hand_b.lerp(Vector2(-25, -62), up)
			head += Vector2(4 - 4 * shake, -4 * shake) * up
			chest.y -= 4 * shake * up
			tilt = 0.1 * up
			smile = 1.0
		"dizzy":
			var down := Kit.overshoot(Kit.span(t, 0, 12)) * (1.0 - Kit.ease_io(Kit.span(t, 66, 80)))
			z = 30.0 * Kit.swell(Kit.span(t, 0, 12))
			hip = hip.lerp(Vector2(-14, -17), down)
			chest = chest.lerp(Vector2(-14, -54), down)
			head = head.lerp(Vector2(-10 + sin(t * 0.17) * 9, -84), down)
			foot = foot.lerp(Vector2(42, -8), down)
			hand_a = hand_a.lerp(Vector2(20, -12), down)
			hand_b = hand_b.lerp(Vector2(-46, -9), down)
			lag += sin(t * 0.17) * 4
			smile = 0.0
		"phase":
			var up := Kit.overshoot(Kit.span(t, 6, 20)) * (1.0 - Kit.ease_io(Kit.span(t, 46, 58)))
			z = 26.0 * absf(sin(Kit.span(t, 0, 24) * TAU))
			hand_a = hand_a.lerp(Vector2(66, -150 + sin(t * 0.9) * 4), up)
			hand_b = hand_b.lerp(Vector2(-64, -150 - sin(t * 0.9) * 4), up)
			head += Vector2(-7, -3) * up
			lift = 8.0 * up
			smile = 1.0
			ember = 1.0
		"pop":
			z = 20.0 * Kit.swell(Kit.span(t, 0, 12))
			squash = 0.25 * Kit.swell(Kit.span(t, 11, 20))
	if body < 1.0:
		turn = cos(s.t * 0.9) * (0.35 + 0.65 * body)
		lift += 6.0
	if b.flash > 0:
		var lean: float = b.flash / 7.0
		tilt += 0.24 * lean * s.hit_dir * b.dir
		lag += 6.0 * lean * s.hit_dir * b.dir
		squash += 0.08 * lean
		smile = 0.0
	Kit.shadow(c, Vector2(b.x, b.y), 64, z)
	if absf(turn) < 0.16:
		turn = 0.16
	var size := Vector2(turn * b.dir * (1.0 + squash * 0.45), (1.0 - squash) * (0.55 + 0.45 * body))
	c.draw_set_transform(Vector2(b.x, b.y - z), tilt * b.dir, size)
	var look := {"foot": foot, "hip": hip, "chest": chest, "head": head, "hand_a": hand_a, "hand_b": hand_b, "smile": smile, "ember": ember,
		"cheeks": cheeks, "cap": cap_on, "lag": lag, "lift": lift, "worried": worried, "white": b.flash > 3, "in_hand": in_hand,
		"spin": spin_cap, "wave": b.st == "taunt", "sulk": false}
	_figure(c, look)
	c.draw_set_transform(Vector2.ZERO)
	_smoke_line(c, Vector2(b.x, b.y - z) + Vector2((head.x + 34) * size.x, (head.y - 2) * size.y), body)
	if b.st == "phase":
		for i in 14:
			var a := i * TAU / 14.0 + Kit.noise(i)
			var u := Kit.ease_out(Kit.span(t, 6, 50))
			if u > 0.0 and u < 1.0:
				_leaf(c, Vector2(b.x, b.y - 90) + Vector2(cos(a) * 150, sin(a) * 90 + 40 * u) * u, a + t * 0.2, 10 * (1.0 - u * 0.6), LEAF if i % 3 else CAP)
	if b.st == "dizzy" and t < 70:
		for i in 3:
			var a := t * 0.13 + i * TAU / 3.0
			_leaf(c, Vector2(b.x - b.dir * 10 + cos(a) * 36, b.y - 142 + sin(a) * 9), a, 6, ROPE)
	if worried and b.st in ["bare", "cap"]:
		for i in 3:
			var u := fposmod(t * 0.045 + i / 3.0, 1.0)
			var from := Vector2(b.x + (i - 1) * 22, b.y - z - 152)
			var p := from + Vector2((i - 1) * 20 * u, -18 * u + 30 * u * u)
			Kit.disc(c, p, 4.0 * (1.0 - u * 0.5), Color("9fe3ff"), 1.5)

func _smoke_line(c: CanvasItem, at: Vector2, body: float) -> void:
	if body < 1.0:
		return
	var b: Dictionary = s.boss
	for i in 4:
		var u := fposmod(s.t * 0.014 + i * 0.25, 1.0)
		c.draw_circle(at + Vector2(sin(s.t * 0.05 + i * 2) * 5 - b.dir * s.lag * 5 * u, -40 * u), 2.0 + 5.0 * u, Color(0.95, 0.92, 0.96, 0.5 * (1.0 - u)))
	if b.st == "intro" and s.t > 104:                     # the smoke ring of the entrance
		var u := Kit.span(s.t, 104, 126)
		c.draw_set_transform(at + Vector2(b.dir * 56 * Kit.ease_out(u), -8 - 12 * u), 0.0, Vector2(0.55, 1.0))
		c.draw_arc(Vector2.ZERO, 7 + 18 * u, 0, TAU, 20, Color(1, 0.97, 0.95, 0.95 * (1.0 - u * u)), 6.0 - 3.0 * u)
		c.draw_set_transform(Vector2.ZERO)

func _figure(c: CanvasItem, p: Dictionary) -> void:
	var white: bool = p.white
	var skin := Color.WHITE if white else SKIN
	var shorts := Color.WHITE if white else SHORTS
	var red := Color.WHITE if white else CAP
	var foot: Vector2 = p.foot
	var hip: Vector2 = p.hip
	var chest: Vector2 = p.chest
	var head: Vector2 = p.head
	var hand_a: Vector2 = p.hand_a
	var hand_b: Vector2 = p.hand_b
	var sh_b := chest + Vector2(-11, -4)
	_chain(c, [sh_b, Kit.joint(sh_b, hand_b, 28, 28, -1), hand_b], [7.0, 6.0, 7.5], skin.darkened(0.22))
	# the one leg: strong, the knee forward
	var knee := Kit.joint(hip, foot, 33, 33, -1 if foot.x < hip.x + 40 else 1)
	_chain(c, [hip, knee, foot], [12.0, 9.5, 7.0], skin)
	_chain(c, [foot, foot + Vector2(15, 1)], [6.5, 5.5], skin)
	_chain(c, [hip + Vector2(0, 2), hip.lerp(knee, 0.72)], [15.5, 14.0], shorts)
	_chain(c, [hip + Vector2(0, -5), chest], [13.5, 17.0], skin)
	_chain(c, [hip + Vector2(-13, -9), hip + Vector2(13, -9)], [4.0, 4.0], ROPE if not white else skin)
	_chain(c, [hip + Vector2(11, -8), hip + Vector2(15 - p.lag, 7)], [3.0, 2.0], ROPE if not white else skin)
	_chain(c, [chest + Vector2(2, -10), head + Vector2(-2, 8)], [7.0, 7.0], skin)
	_face(c, p, head, skin, white)
	if p.cap:
		_cap_shape(c, head + Vector2(-2, -13), 1.0, p.lag, p.lift, red)
	else:
		for i in 7:
			var a := PI + 0.1 + i * 0.44
			c.draw_circle(head + Vector2(-2, -3) + Vector2(cos(a) * 18, sin(a) * 16), 9.5, Kit.INK)
		for i in 7:
			var a := PI + 0.1 + i * 0.44
			c.draw_circle(head + Vector2(-2, -3) + Vector2(cos(a) * 18, sin(a) * 16), 7.0, HAIR.lightened(0.06 + 0.05 * (i % 2)) if not white else skin)
	var sh_a := chest + Vector2(10, -3)
	if p.sulk:
		_chain(c, [chest + Vector2(-13, -2), chest + Vector2(-13, 16), chest + Vector2(16, 12)], [7.0, 6.5, 7.0], skin.darkened(0.12))
		_chain(c, [sh_a + Vector2(3, 0), chest + Vector2(17, 18), chest + Vector2(-12, 11)], [7.5, 6.5, 7.0], skin)
		return
	if p.in_hand:
		_cap_shape(c, hand_a + Vector2(-2, 4), 0.95, 2.0, 2.0, red)
	if p.spin:                          # the cap turns flat on the finger: its width beats
		var w := cos(s.t * 0.55)
		var at := hand_a + Vector2(0, -14)
		for i in 2:
			c.draw_arc(at + Vector2(0, -6), 34.0 + i * 9, s.t * 0.5 + i * 2, s.t * 0.5 + i * 2 + 2.0, 10, Color(DUST_LIT, 0.8), 4)
		_chain(c, [at, at + Vector2(-w * 12, -17), at + Vector2(-w * 30, -20), at + Vector2(-w * 42, -11)], [14.0, 11.0, 7.0, 5.0], red)
	_chain(c, [sh_a, Kit.joint(sh_a, hand_a, 28, 28, -1), hand_a], [7.5, 6.5, 8.0], skin)
	if p.wave:                          # thumb on the nose, four fingers waving
		for i in 4:
			var a := -1.5 + i * 0.52 + sin(s.t * 0.5 + i * 0.9) * 0.22
			_chain(c, [hand_a + Vector2(cos(a), sin(a)) * 6, hand_a + Vector2(cos(a), sin(a)) * 18], [3.2, 2.8], skin)

func _face(c: CanvasItem, p: Dictionary, head: Vector2, skin: Color, white: bool) -> void:
	_chain(c, [head + Vector2(-14, 0), head + Vector2(-26, -9)], [6.0, 2.0], skin.darkened(0.1))      # a pointed ear
	var chin: float = 3.0 * p.cheeks
	_chain(c, [head, head + Vector2(6, 9)], [18.5, 12.0 + chin], skin)
	if white:
		return
	c.draw_circle(head + Vector2(20, 3), 4.5, skin.lightened(0.1))                                     # nose
	c.draw_arc(head + Vector2(20, 3), 5.0, -0.9, 1.7, 8, Kit.INK, 2)
	var wide := 1.25 if p.worried else 1.0
	for i in 2:
		var e := head + Vector2(1 + i * 12, -3)
		c.draw_circle(e, 5.6 * wide, Kit.INK)
		c.draw_circle(e, 4.4 * wide, Color("fff6e0"))
		c.draw_circle(e + Vector2(1.6, 0.4), 2.5 if not p.worried else 1.7, Kit.INK)
		var brow := -4.0 if p.worried else 3.0
		if p.sulk:
			brow = 5.0
		c.draw_line(e + Vector2(-6, -7 - brow * (0.6 if i == 0 else -0.6)), e + Vector2(6, -7 + brow * (0.6 if i == 0 else -0.6)), Kit.INK, 3)
	var mouth := head + Vector2(8, 11)
	if p.sulk:
		c.draw_arc(mouth + Vector2(0, 6), 6, PI + 0.3, TAU - 0.3, 8, Kit.INK, 3)
	elif p.worried:
		c.draw_circle(mouth + Vector2(1, 1), 4.5, Kit.INK)
	elif p.smile > 0.5:
		var open: float = (p.smile - 0.4) * 11.0
		c.draw_colored_polygon(PackedVector2Array([mouth + Vector2(-9, -3), mouth + Vector2(8, -4), mouth + Vector2(5, open), mouth + Vector2(-4, open)]), Kit.INK)
		c.draw_line(mouth + Vector2(-7, -2), mouth + Vector2(6, -3), Color("fff6e0"), 3)
	else:
		c.draw_line(mouth + Vector2(-5, 0), mouth + Vector2(6, -1), Kit.INK, 3)
	if p.sulk:
		return
	var bowl := head + Vector2(34, 11)
	_chain(c, [head + Vector2(16, 13), bowl + Vector2(-3, 4)], [2.2, 2.2], Color("c98a4b"))
	_chain(c, [bowl + Vector2(0, 3), bowl + Vector2(1, -6)], [5.5, 6.5], Color("8a4b2a"))
	var glow: float = p.ember
	c.draw_circle(bowl + Vector2(1, -10), 11.0 * glow, Color(EMBER, 0.35))
	c.draw_circle(bowl + Vector2(1, -10), 4.5, EMBER.lerp(Color("fff3b0"), glow))

# ---------------------------------------------------------------- the end: sulk, bottle, gone

func _defeat(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	var aim: float = s.aim                   # set by the last blow: clear of the heroes and the edges
	var knock := Kit.ease_out(Kit.span(t, 0, 16))
	var ground := Vector2(lerpf(b.x, aim, knock), b.y)
	var side: float = s.away                               # the bottle comes from the side away from the heroes and leaves by it
	var spot := ground + Vector2(side * 74, 6)
	# the cap: up, over and down, then it lies there
	var fly := Kit.span(t, 0, 34)
	var cap_at := ground + Vector2(-side * 84 * fly, -140 * (1.0 - fly) - 4 - 90 * Kit.swell(fly) - 12 * Kit.swell(Kit.span(t, 34, 46)) - 8)
	Kit.shadow(c, ground + Vector2(-side * 84 * fly, 0), 52, 140 * (1.0 - fly))
	_loose_cap(c, cap_at, 0.0 if t >= 34 else fly * TAU, 1.0)
	# he sits and sulks, then is drunk up
	var drunk := Kit.ease_in(Kit.span(t, 104, 136))
	if drunk < 0.97:
		var down := Kit.overshoot(Kit.span(t, 8, 26))
		var huff := Kit.swell(Kit.span(t, 48, 64)) * 4.0
		var tap := maxf(0.0, sin(t * 0.45)) * 5.0 * Kit.span(t, 34, 40)
		var neck := spot + Vector2(0, -58)
		var pull := Kit.ease_io(Kit.span(t, 92, 106)) * 0.16
		var at := ground.lerp(neck, drunk) + Vector2(0, -20 * Kit.swell(drunk) - 48 * Kit.swell(Kit.span(t, 0, 16)))
		Kit.shadow(c, ground, 80 * (1.0 - drunk))
		c.draw_set_transform(at, (pull * side + drunk * side * 1.5) + sin(t * 1.4) * pull * 0.2, Vector2(b.dir * (1.0 - drunk) * (1.0 - pull), (1.0 - drunk) * (1.0 + pull + 0.7 * Kit.swell(drunk))))
		_figure(c, {"foot": Vector2(3, -7).lerp(Vector2(42, -9 - tap), down), "hip": Vector2(-2, -60).lerp(Vector2(-12, -17), down),
			"chest": Vector2(3, -98).lerp(Vector2(-10, -54 - huff), down), "head": Vector2(9, -130).lerp(Vector2(-6, -86 - huff + 4), down),
			"hand_a": Vector2(38, -110), "hand_b": Vector2(-40, -110), "smile": 0.0, "ember": 0.0, "cheeks": huff * 0.25, "cap": false,
			"lag": 0.0, "lift": 0.0, "worried": t < 22 or t > 96, "white": t < 5, "in_hand": false, "spin": false, "wave": false, "sulk": t >= 22})
		c.draw_set_transform(Vector2.ZERO)
		if t > 92:
			for i in 9:                                     # the air runs into the neck
				var u := fposmod(t * 0.05 + i / 9.0, 1.0)
				var a := i * 2.4 + u * 4.0
				var p := neck.lerp(ground + Vector2(cos(a) * 70, -60 + sin(a) * 60), 1.0 - u)
				c.draw_line(p, p.lerp(neck, 0.22), Color(DUST_LIT, 0.9 * u), 2 + 4 * (1.0 - u))
	if t < 46:
		return
	# the bottle: three hops in, a gulp, the cork, and hops away with two eyes inside
	var x := spot.x
	var lift := 0.0
	var fat := 0.0
	if t < 88:
		var u := (t - 46) / 14.0
		x += side * 60.0 * (3.0 - minf(floorf(u) + Kit.ease_io(fposmod(u, 1.0)), 3.0))
		lift = 30.0 * Kit.swell(fposmod(u, 1.0))
		fat = 0.18 * (1.0 - Kit.span(fposmod(u, 1.0), 0.0, 0.2))
	elif t < 164:
		fat = 0.1 * sin(t * 0.9) * Kit.span(t, 104, 116) * (1.0 - Kit.span(t, 134, 138)) + 0.3 * Kit.swell(Kit.span(t, 134, 146))
	else:
		var u := (t - 164) / 17.0
		x += side * 92.0 * (floorf(u) + Kit.ease_io(fposmod(u, 1.0)))
		lift = 44.0 * Kit.swell(fposmod(u, 1.0))
		fat = 0.22 * (1.0 - Kit.span(fposmod(u, 1.0), 0.0, 0.2))
	Kit.shadow(c, Vector2(x, spot.y), 48, lift)
	c.draw_set_transform(Vector2(x, spot.y - lift), side * 0.12 * sin(lift * 0.05), Vector2(1.0 + fat, 1.0 - fat))
	var glass := PackedVector2Array([Vector2(-19, 0), Vector2(-23, -5), Vector2(-23, -28), Vector2(-17, -38), Vector2(-8, -43), Vector2(-7, -56),
		Vector2(-10, -58), Vector2(-10, -62), Vector2(10, -62), Vector2(10, -58), Vector2(7, -56), Vector2(8, -43), Vector2(17, -38), Vector2(23, -28), Vector2(23, -5), Vector2(19, 0)])
	Kit.shape(c, glass, Color("3fae8c"), 3.5)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-15, -4), Vector2(-18, -8), Vector2(-18, -26), Vector2(-12, -34), Vector2(12, -34), Vector2(18, -26), Vector2(18, -8), Vector2(15, -4)]), Color("1f6a63"))
	if t > 132:
		for i in 5:
			var a := t * 0.35 + i * TAU / 5.0
			c.draw_circle(Vector2(cos(a) * 11, -18 + sin(a) * 8), 4.5, Color(DUST, 0.7))
		for i in 2:
			var e := Vector2(-6 + i * 12, -20)
			c.draw_circle(e, 5.0, Color("fff6e0"))
			c.draw_circle(e + Vector2(side * 1.6, 0.5), 2.3, Kit.INK)
			c.draw_line(e + Vector2(-5, -8 + i * 5), e + Vector2(5, -3 - i * 5), Kit.INK, 3)
	c.draw_line(Vector2(-14, -28), Vector2(-14, -11), Color("d6fff0"), 4)
	c.draw_line(Vector2(-3, -53), Vector2(-3, -45), Color("d6fff0"), 3)
	var cork := Kit.ease_in(Kit.span(t, 124, 138))
	if t > 122:
		Kit.shape(c, PackedVector2Array([Vector2(-6, -56), Vector2(-8, -72), Vector2(8, -72), Vector2(6, -56)]) if cork >= 1.0 else
			PackedVector2Array([Vector2(-6, -56 - 90 * (1.0 - cork)), Vector2(-8, -72 - 90 * (1.0 - cork)), Vector2(8, -72 - 90 * (1.0 - cork)), Vector2(6, -56 - 90 * (1.0 - cork))]), Color("c98a4b"), 3)
	c.draw_set_transform(Vector2.ZERO)
	Kit.burst(c, Vector2(x, spot.y - 62), t - 138, 30, ROPE, 3)
