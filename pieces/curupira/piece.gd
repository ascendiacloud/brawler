extends "res://kit/boss.gd"
## CURUPIRA, in the park of Curitiba. STORYBOARD
## My own look for the red-haired guardian: small, wiry, green as moss, a forest thing and no man: a collar of araucaria needles, a kilt of bark,
## a spear cut from a branch. His hair is a fire that is alive. His feet are big and point BACKWARD, in every pose.
## 0.0-2.5 s  An empty street. Footprints walk in from the right, one by one, their toes pointing the wrong way. Leaves spin up,
##            he is standing there, and his hair catches fire with a thump.
## Fight      He never walks: he hops, leaves prints, and vaults over your head on the spear.
##   spear    leans far back with the spear drawn, then one long thrust (guard)
##   root     lifts one heel high, stamps; a line of roots runs along the street (jump)
##   ambush   the false trail. He turns to leaves; prints march one way; a bush shakes at that end. He comes from the HEELS' end:
##            a second bush grows there with two eyes in it, then he shoots out low (step to another lane)
##   nuts     from phase 2: winds up like a pitcher, pine nuts fall and sprout (guard)
##   birds    from phase 2: two fingers in the mouth, a whistle; blue jays dive on the marked spots (step away)
##   wake     phase 3: spear planted, the forest answers: great roots break the street in turns, first here, then there, then jays
## Weakness   The prints tell the truth read from heel to toe. Hit him in the bush or while he flies out: he turns over in the air,
##            lands on his back with the backward feet kicking, his fire down to a few embers, and takes double.
## Defeat     He laughs, bows, turns to leaves, and an araucaria grows where he stood. A blue jay comes to sit on it.
const SKIN := Color("8fbf74")
const LEAF := Color("2f8a4e")
const PINE := Color("1f6447")
const YOUNG := Color("8fd14f")
const WOOD := Color("8a5a38")
const ROOT := Color("a8703f")
const FIRE := [Color("d9281e"), Color("ff7a1a"), Color("ffd84a")]
const EMBER := Color("ffb347")
const JAY := Color("2f6fe0")
const NUT := Color("a8432a")
const CREAM := Color("f6e6c2")

func info() -> Dictionary:
	return {"kind": "boss", "title": "Curupira", "city": "curitiba", "seconds": 99, "intro": 150, "outro": 240}

func start() -> void:
	s.boss = {"x": 700.0, "y": 420.0, "half": 38.0, "tall": 160.0, "hp": 460 if s.players == 1 else 980, "z": 0.0}
	s.rest = 26
	s.turn = 0
	s.face = -1.0
	s.drag = Vector2.ZERO     # what the air does to the fire
	s.from_x = 700.0          # start and end of a hop or a vault
	s.to_x = 700.0
	s.lie = 1                 # where the toes of the false trail point
	s.trail_y = 420.0
	s.stop = 0
	s.stop_by = 0
	s.prints = []
	s.plants = []             # roots, sprouts, bushes: they grow with a push, settle, and go back
	s.fx = []
	s.last = {}
	s.from = {}

func moves() -> Dictionary:
	return {
		"spear": {"warn": 32, "live": 7, "wide": 230, "deep": 48, "damage": 14, "guard": true, "jump": false},
		"root": {"warn": 38, "live": 74, "wide": 74, "deep": 48, "damage": 14, "guard": false, "jump": true},
		"ambush": {"warn": 46, "live": 78, "wide": 92, "deep": 46, "damage": 18, "guard": false, "jump": false},
		"nuts": {"warn": 50, "live": 7, "wide": 92, "deep": 48, "damage": 12, "guard": true, "jump": false},
		"birds": {"warn": 56, "live": 9, "wide": 108, "deep": 48, "damage": 14, "guard": false, "jump": false},
		"wake": {"warn": 62, "live": 12, "wide": 146, "deep": 150, "damage": 17, "guard": false, "jump": false},
	}

func poses() -> Array:
	return [["intro", "prints walk in, a spin of leaves, he stands there, the hair catches fire, 150 ticks"], ["idle", "crouched on bent knees, weight from heel to heel, hair burning, loop"],
		["hop", "sideways hop, 24 ticks, both feet land heel first with the toes behind"], ["vault", "plants the spear, turns over the hero, 38 ticks"],
		["spear", "leans back 28 ticks, long thrust, holds 8, pulls home"], ["root", "one backward foot high for 26 ticks, stamps the heel"],
		["vanish", "arms crossed, spins into leaves, 26 ticks"], ["lurk", "two eyes and the tips of the fire in a bush, 46 ticks"],
		["dash", "flat and low behind the spear, feet trailing, up to 78 ticks"], ["nuts", "pitcher's wind up, throws high"],
		["whistle", "two fingers in the mouth, chest out, the other arm calls"], ["wake", "spear planted with both hands, body arched, hair doubled"],
		["flat", "on his back, backward feet kicking the air, embers, 130 ticks"], ["phase", "beats his chest, the fire doubles, 60 ticks"],
		["defeat", "laughs 60, bows 40, leaves; an araucaria grows and a blue jay lands on it"]]

# ---------------------------------------------------------------- behaviour

func boss_tick() -> void:
	var b: Dictionary = s.boss
	_age()
	if s.stop > 0:
		_hold()
		return
	_arrivals()
	var x0: float = b.x
	var h := nearest_hero()
	match b.st:
		"idle":
			b.dir = 1 if h.x > b.x else -1
			if b.t >= s.rest:
				_choose(h)
			elif b.t % 24 == 1:
				_plan_hop(h)
			if b.st == "idle":
				_hop(h)
		"vault":
			var u := Kit.span(b.t, 8, 34)
			b.x = lerpf(s.from_x, s.to_x, Kit.ease_io(u))
			b.z = 138.0 * Kit.swell(u)
			if b.t == 8:
				play("whoosh")
			if b.t == 34:
				b.z = 0.0
				b.dir = -b.dir
				_land()
			if b.t >= 40:
				_choose(h)
		"spear":
			if b.t == 31:
				play("thrust")
			if b.t >= 68:
				_rest()
		"root":
			if b.t == 37:
				play("stamp")
				_puff("dust", b.x + b.dir * 26.0, b.y)
			if b.t >= 72:
				_rest()
		"nuts":
			if b.t == 24:
				play("throw")
			if b.t >= 60:
				_rest()
		"birds":
			if b.t == 12:
				play("whistle")
			if b.t == 42:
				play("caw")
			if b.t >= 70:
				_rest()
		"wake":
			if b.t == 16:
				play("stamp")
			if b.t == 52:
				for i in 3:
					strike("wake", 240.0 + i * 320.0, 420.0)
			if b.t == 100:
				play("whistle")
				_call_birds()
			if b.t >= 150:
				_rest()
		"vanish":
			if b.t == 6:
				play("leaves")
				_puff("leaves", b.x, b.y - 80.0)
			if b.t >= 26:
				s.trail_y = h.y
				s.lie = 1 if rand_int(0, 1) == 0 else -1
				b.x = -200.0
				go("trail")
		"trail":
			if b.t % 8 == 1 and b.t < 56:
				var i: int = b.t / 8
				_print(480.0 + s.lie * (-255.0 + i * 85.0), s.trail_y + (9.0 if i % 2 == 0 else -9.0), s.lie, 130, true)
				play("pat")
			if b.t == 58:
				_plant("bush", 480.0 + s.lie * 400.0, s.trail_y, 70)
				play("rustle")
			if b.t >= 72:
				b.x = 480.0 - s.lie * 400.0
				b.y = s.trail_y
				b.dir = s.lie
				s.face = float(s.lie)
				x0 = b.x
				_to("ambush")
				_plant("bush", b.x, b.y + 1.0, 62)
				strike("ambush", b.x, b.y, b.dir * 9.6)
				play("rustle")
		"ambush":
			if b.t == 45:
				play("thrust")
				_puff("leaves", b.x, b.y - 50.0)
			if b.t >= 46 and b.t < 124:
				b.x = clampf(b.x + b.dir * 9.6, 60.0, 900.0)
				if b.t % 9 == 0:
					_print(b.x, b.y, -b.dir, 60, false)
			if b.t >= 138:
				_rest()
		"flat":
			b.z = 74.0 * Kit.swell(Kit.span(b.t, 0, 22)) + 30.0 * Kit.swell(Kit.span(b.t, 110, 130))
			if b.t < 22:
				b.x = clampf(b.x - b.dir * 3.0, 60.0, 900.0)
			if b.t == 22:
				play("thump")
				_puff("dust", b.x, b.y)
			if b.t >= 130:
				b.z = 0.0
				_puff("flare", b.x, b.y - 150.0)
				play("flame")
				_rest()
		"phase":
			if b.t == 14 or b.t == 24 or b.t == 34:
				play("stamp")
			if b.t >= 60:
				_rest()
	if b.st != "ambush" or b.t > 0:
		s.face = move_toward(s.face, float(b.dir), 0.2)
	var wind := Vector2(clampf((x0 - b.x) * 4.5, -44.0, 44.0), 0.0) if absf(x0 - b.x) < 60.0 else Vector2.ZERO
	s.drag = s.drag.lerp(wind, 0.16)
	s.last = _pose(b)

func _to(state: String) -> void:
	s.from = s.last
	go(state)

func _rest() -> void:
	_to("idle")
	s.boss.z = 0.0
	s.rest = [46, 34, 24][s.phase - 1]
	s.from_x = s.boss.x
	s.to_x = s.boss.x

## He keeps a spear's length away, on one side or the other, always hopping.
func _plan_hop(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	s.from_x = b.x
	var want: float = clampf(h.x - b.dir * 158.0, 76.0, 884.0)
	var far: float = [46.0, 60.0, 74.0][s.phase - 1]
	s.to_x = b.x + clampf(want - b.x, -far, far)
	if absf(s.to_x - b.x) < 14.0:
		s.to_x = clampf(b.x + (26.0 if rand_int(0, 1) == 0 else -26.0), 76.0, 884.0)

func _hop(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	if b.t < 1:
		return
	var n: int = (b.t - 1) % 24
	var u := Kit.span(n, 5, 18)
	b.x = lerpf(s.from_x, s.to_x, Kit.ease_io(u))
	b.z = 22.0 * Kit.swell(u)
	if n > 4 and n < 18:
		b.y = move_toward(b.y, h.y, 1.8)
	if n == 18:
		_land()

func _land() -> void:
	var b: Dictionary = s.boss
	var way := signf(s.to_x - s.from_x)
	if way == 0.0:
		way = b.dir
	_print(b.x - 13.0, b.y - 5.0, -way, 150, false)
	_print(b.x + 13.0, b.y + 6.0, -way, 150, false)
	_puff("dust", b.x, b.y)
	play("pat")

func _print(x: float, y: float, toes: float, life: int, lit: bool) -> void:
	s.prints.append({"x": x, "y": y, "toes": toes, "t": 0, "life": life, "lit": lit})
	if s.prints.size() > 24:
		s.prints.pop_front()

func _plant(kind: String, x: float, y: float, life: int) -> void:
	s.plants.append({"kind": kind, "x": x, "y": y, "t": 0, "life": life, "n": s.t})
	if s.plants.size() > 26:
		s.plants.pop_front()

func _puff(kind: String, x: float, y: float) -> void:
	s.fx.append({"kind": kind, "x": x, "y": y, "t0": s.t})

func _choose(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	var gap: float = absf(h.x - b.x)
	b.z = 0.0
	b.dir = 1 if h.x > b.x else -1
	var over: float = h.x + b.dir * 175.0
	if b.st == "idle" and gap < 125.0 and rand_int(0, 2) == 0 and over > 70.0 and over < 890.0:
		s.from_x = b.x
		s.to_x = over
		_to("vault")
		return
	s.turn += 1
	var near: String = "spear" if gap < 250.0 else "root"
	var list := [near, "root", "vanish"]
	if s.phase == 2:
		list = ["nuts", near, "vanish", "birds", "root"]
	elif s.phase == 3:
		list = ["wake", near, "vanish", "nuts", "birds", "vanish", "root"]
	var pick: String = list[s.turn % list.size()]
	_to(pick)
	match pick:
		"spear":
			strike("spear", b.x + b.dir * 132.0, b.y)
		"root":
			strike("root", b.x + b.dir * 62.0, b.y, b.dir * 8.4)
		"nuts":
			for one in s.heroes:
				if one.st != "down":
					strike("nuts", one.x, one.y)
			for side in [-1.0, 1.0]:
				strike("nuts", clampf(h.x + side * rand_int(120, 210), 70.0, 890.0), rand_float(380, 462))
		"birds":
			_call_birds()
		"wake":
			for i in 3:
				strike("wake", 80.0 + i * 320.0, 420.0)

func _call_birds() -> void:
	var n := 0
	for one in s.heroes:
		if one.st != "down":
			strike("birds", one.x, one.y)
			n += 1
	for i in 4 - n:
		strike("birds", rand_float(90, 870), rand_float(378, 464))

func boss_hurt(_kind: String, damage: int, h: Dictionary) -> int:
	var b: Dictionary = s.boss
	if b.st in ["phase", "trail"] or b.st == "vanish" and b.t > 8 or b.st == "ambush" and b.t < 12:
		return 0
	var at_x: float = b.x - signf(b.x - h.x) * 24.0
	if s.stop == 0:
		s.stop = 3
		s.stop_by = h.slot
	if b.st == "ambush":
		s.strikes = s.strikes.filter(func(k): return k.name != "ambush")
		b.dir = 1 if h.x > b.x else -1
		_to("flat")
		s.stop = 6
		play("crack")
		_puff("big", at_x, b.y - 80.0)
		_puff("leaves", b.x, b.y - 70.0)
		return damage * 2
	_puff("gold" if b.st == "flat" else "hit", at_x, b.y - b.z - (40.0 if b.st == "flat" else 92.0))
	return damage * 2 if b.st == "flat" else damage

func phase_changed(_phase: int) -> void:
	s.strikes.clear()
	s.boss.z = 0.0
	_to("phase")
	play("flame")
	_puff("flare", s.boss.x, s.boss.y - 150.0)

func bot_goal(_p: int) -> Dictionary:
	if s.boss.st in ["trail", "vanish"]:
		return {"x": 480.0, "y": 420.0, "attack": false}      # he is gone: wait in the middle of the street
	return {"x": s.boss.x, "y": s.boss.y, "attack": s.boss.st != "phase"}

## Hit stop: his body, his warnings and the fist that hit him wait together.
func _hold() -> void:
	s.stop -= 1
	s.boss.t -= 1
	for k in s.strikes:
		if k.t > 0 and k.t < table()[k.name].warn - 1:
			k.t -= 1
	var h: Dictionary = s.heroes[s.stop_by]
	if h.st in ["punch", "kick"]:
		h.t -= 1

func _age() -> void:
	for list in [s.prints, s.plants]:
		for one in list:
			one.t += 1
	s.prints = s.prints.filter(func(p): return p.t < p.life)
	s.plants = s.plants.filter(func(p): return p.t < p.life)
	s.fx = s.fx.filter(func(f): return s.t - f.t0 < 60)
	for h in s.heroes:
		if h.st == "hurt" and h.t == 1:
			_puff("hit", h.x, h.y - h.z - 108.0)

## What a strike leaves on the floor when it arrives.
func _arrivals() -> void:
	var heard := {}
	for k in s.strikes:
		var m: Dictionary = table()[k.name]
		if k.name == "root" and k.t >= m.warn and (k.t - m.warn) % 5 == 0:
			_plant("root", k.x, k.y - 1.0, 34)
			if (k.t - m.warn) % 15 == 0:
				heard["dig"] = true
		if k.t != m.warn:
			continue
		if k.name == "nuts":
			_plant("sprout", k.x, k.y, 130)
			_puff("dust", k.x, k.y)
			heard["pop"] = true
		elif k.name == "birds":
			_puff("feathers", k.x, k.y - 20.0)
			heard["swoop"] = true
		elif k.name == "wake":
			for i in 3:
				_plant("wake", k.x + [-34.0, 36.0, -8.0][i], [374.0, 420.0, 470.0][i], 54)
			_puff("dust", k.x, 420.0)
			heard["burst"] = true
	for name in heard:
		play(name)

func make_sounds() -> Dictionary:
	return {
		"pat": Synth.mix([Synth.tone(210, 120, 0.06, 0.3), Synth.hiss(0.05, 0.2, 0.7)]),
		"stamp": Synth.mix([Synth.tone(120, 48, 0.22, 0.6), Synth.hiss(0.12, 0.35, 0.8)]),
		"dig": Synth.mix([Synth.hiss(0.3, 0.45, 0.82), Synth.tone(82, 58, 0.26, 0.4, "triangle")]),
		"burst": Synth.mix([Synth.tone(70, 36, 0.55, 0.7), Synth.hiss(0.5, 0.6, 0.76), Synth.after(Synth.hiss(0.04, 0.4, 0.2), Synth.hiss(0.05, 0.4, 0.2), 0.09)]),
		"whoosh": Synth.hiss(0.3, 0.32, 0.6),
		"thrust": Synth.mix([Synth.hiss(0.2, 0.5, 0.45), Synth.tone(300, 900, 0.12, 0.18, "triangle")]),
		"throw": Synth.mix([Synth.hiss(0.2, 0.3, 0.5), Synth.tone(420, 760, 0.16, 0.15)]),
		"pop": Synth.after(Synth.mix([Synth.tone(520, 180, 0.08, 0.4), Synth.hiss(0.05, 0.3, 0.4)]), Synth.tone(500, 980, 0.12, 0.18, "triangle"), 0.1),
		"leaves": Synth.after(Synth.hiss(0.3, 0.25, 0.1), Synth.hiss(0.4, 0.2, 0.2), 0.12),
		"rustle": Synth.after(Synth.hiss(0.1, 0.3, 0.15), Synth.after(Synth.hiss(0.1, 0.24, 0.15), Synth.hiss(0.16, 0.3, 0.15), 0.12), 0.12),
		"whistle": Synth.after(Synth.tone(1250, 1900, 0.2, 0.24, "sine", 0.02), Synth.tone(1900, 1500, 0.34, 0.24, "sine", 0.02), 0.2),
		"caw": Synth.after(Synth.tone(820, 640, 0.13, 0.2, "saw", 0.01), Synth.tone(900, 660, 0.16, 0.2, "saw", 0.01), 0.17),
		"swoop": Synth.mix([Synth.hiss(0.25, 0.4, 0.5), Synth.tone(900, 560, 0.14, 0.18, "saw")]),
		"crack": Synth.mix([Synth.tone(260, 60, 0.3, 0.6), Synth.hiss(0.12, 0.6, 0.3), Synth.tone(1200, 400, 0.12, 0.2, "square")]),
		"thump": Synth.mix([Synth.tone(96, 40, 0.3, 0.7), Synth.hiss(0.16, 0.35, 0.8)]),
		"flame": Synth.mix([Synth.hiss(0.7, 0.55, 0.86), Synth.tone(90, 210, 0.4, 0.4)]),
	}

# ---------------------------------------------------------------- the poses. x forward, y up is negative, feet at 0

func _pose(b: Dictionary) -> Dictionary:
	var t: float = b.t
	var br := sin(s.t * 0.09)
	var p := {"hip": Vector2(-2, -50 + br * 1.5), "chest": Vector2(7, -90 + br * 2.5), "head": Vector2(17, -124 + br * 3.0), "a": Vector2(36, -72 + br * 2),
		"b": Vector2(-26, -64 - br * 2), "fa": Vector2(26, 0), "fb": Vector2(-20, 0), "spear": -1.15, "hold": 0.0, "rot": 0.0, "low": 0.0,
		"fire": 1.0, "grin": 0.3, "gone": 0.0}
	match b.st:
		"idle":
			var n := fposmod(t - 1.0, 24.0)
			var air := Kit.swell(Kit.span(n, 5, 18))
			var sink := Kit.swell(Kit.span(n, 0, 6)) + 1.2 * Kit.swell(Kit.span(n, 17, 24))
			for key in ["hip", "chest", "head"]:
				p[key].y += 8.0 * sink
			p.fa += Vector2(-7, -10) * air
			p.fb += Vector2(9, -16) * air
			p.a.y -= 14.0 * air - 6.0 * sink
			p.b += Vector2(-12, -20) * air
		"vault":
			var u := Kit.span(t, 8, 34)
			var on := Kit.span(t, 0, 8) * (1.0 - Kit.span(t, 33, 40))
			p.rot = TAU * Kit.ease_io(u) if u < 1.0 else 0.0
			p.hip.y += 12.0 * Kit.swell(Kit.span(t, 0, 10)) + 12.0 * Kit.swell(Kit.span(t, 33, 40))
			p.fa = p.fa.lerp(Vector2(22, -30), on)
			p.fb = p.fb.lerp(Vector2(-14, -26), on)
			p.a = p.a.lerp(Vector2(34, -96), on)
			p.b = p.b.lerp(Vector2(20, -80), on)
			p.grin = 0.8
		"spear":
			var back := Kit.ease_io(Kit.span(t, 0, 24))
			var hit := Kit.ease_out(Kit.span(t, 29, 34))
			var home := Kit.ease_io(Kit.span(t, 44, 68))
			var on := back * (1.0 - home)
			p.hip += Vector2(-16, 8).lerp(Vector2(26, 12), hit) * on
			p.chest += Vector2(-34, 6).lerp(Vector2(48, 14), hit) * on
			p.head += Vector2(-36, 8).lerp(Vector2(54, 18), hit) * on
			p.a = p.a.lerp(Vector2(-34, -96), back).lerp(Vector2(122, -80), hit).lerp(Vector2(36, -72), home)
			p.b = p.b.lerp(Vector2(36, -98), back).lerp(Vector2(-34, -92), hit).lerp(Vector2(-26, -64), home)
			p.fa = p.fa.lerp(Vector2(20, -12), back * (1.0 - hit)).lerp(Vector2(66, 0), hit * (1.0 - home))
			p.fb = p.fb.lerp(Vector2(-42, 0), on)
			p.spear = lerpf(lerpf(-1.15, -0.03, back), -1.15, home)
			p.hold = -26.0 * on
			p.grin = on
		"root":
			var up := Kit.ease_io(Kit.span(t, 0, 24))
			var hit := Kit.ease_in(Kit.span(t, 30, 37))
			var home := Kit.ease_io(Kit.span(t, 50, 72))
			p.fa = p.fa.lerp(Vector2(46, -78), up).lerp(Vector2(38, 0), hit).lerp(Vector2(26, 0), home)
			var dip := hit * (1.0 - home)
			p.hip += Vector2(-10, -8) * up * (1.0 - hit) + Vector2(8, 16) * dip
			p.chest += Vector2(-20, -6) * up * (1.0 - hit) + Vector2(18, 20) * dip
			p.head += Vector2(-24, -4) * up * (1.0 - hit) + Vector2(26, 26) * dip
			p.a = p.a.lerp(Vector2(20, -140), up).lerp(Vector2(52, -40), hit).lerp(Vector2(36, -72), home)
			p.b = p.b.lerp(Vector2(-46, -118), up).lerp(Vector2(20, -34), hit).lerp(Vector2(-26, -64), home)
			p.grin = up * (1.0 - home)
		"nuts":
			var wind := Kit.ease_io(Kit.span(t, 0, 16))
			var thr := Kit.ease_out(Kit.span(t, 20, 27))
			var home := Kit.ease_io(Kit.span(t, 36, 60))
			var on := wind * (1.0 - home)
			p.b = p.b.lerp(Vector2(-54, -56), wind).lerp(Vector2(52, -174), thr).lerp(Vector2(-26, -64), home)
			p.chest += Vector2(-20, 4).lerp(Vector2(24, -4), thr) * on
			p.head += Vector2(-22, 2).lerp(Vector2(26, -8), thr) * on
			p.fa = p.fa.lerp(Vector2(34, -44), wind * (1.0 - thr))
			p.fb = p.fb.lerp(Vector2(-40, -10), thr * (1.0 - home))
			p.grin = on
		"birds", "wake":
			var wake: bool = b.st == "wake"
			var end := 128.0 if wake else 52.0
			var from := 92.0 if wake else 0.0
			var on := Kit.ease_out(Kit.span(t, from, from + 12.0)) * (1.0 - Kit.ease_io(Kit.span(t, end, end + 18.0)))
			if wake:
				var up := Kit.ease_out(Kit.span(t, 0, 12))
				var hit := Kit.ease_in(Kit.span(t, 12, 17))
				var home := Kit.ease_io(Kit.span(t, 84, 98))
				var hum := sin(t * 1.1) * 1.8 * hit * (1.0 - home)
				p.a = p.a.lerp(Vector2(34, -158), up).lerp(Vector2(40, -88 + hum), hit).lerp(Vector2(36, -72), home)
				p.b = p.b.lerp(Vector2(20, -146), up).lerp(Vector2(38, -70 + hum), hit).lerp(Vector2(-26, -64), home)
				p.spear = lerpf(lerpf(-1.15, -PI * 0.5, up), -1.15, home)
				p.chest += Vector2(-8, 4) * hit * (1.0 - home)
				p.head += Vector2(-20 + hum, -4) * hit * (1.0 - home)
				p.fire = 1.0 + 0.75 * hit * (1.0 - home)
				p.grin = up * (1.0 - home)
			p.b = p.b.lerp(p.head + Vector2(19, 9), on)
			p.a = p.a.lerp(Vector2(60, -128 + 14 * sin(t * 0.35)), on)
			p.chest += Vector2(-7, -4) * on
			p.head += Vector2(-9, -8) * on
			p.fire += 0.25 * on
			p.grin *= 1.0 - on
		"vanish":
			var on := Kit.ease_io(Kit.span(t, 0, 8))
			p.a = p.a.lerp(Vector2(-8, -96), on)
			p.b = p.b.lerp(Vector2(24, -92), on)
			p.hip.y += 10.0 * on
			p.chest.y += 14.0 * on
			p.head.y += 18.0 * on
			p.gone = Kit.ease_in(Kit.span(t, 8, 26))
			p.grin = 1.0
		"ambush":
			var go_ := Kit.ease_out(Kit.span(t, 43, 50)) * (1.0 - Kit.ease_io(Kit.span(t, 120, 138)))
			var peek := Kit.overshoot(Kit.span(t, 10, 22))
			p.low = 44.0 * (1.0 - peek) + 12.0 * Kit.swell(Kit.span(t, 32, 46))
			var duck := 1.0 - go_ if t < 100.0 else 0.0
			p.hip += Vector2(-4, 16) * duck
			p.chest += Vector2(-4, 22) * duck
			p.head += Vector2(-2, 26) * duck
			p.hip = p.hip.lerp(Vector2(-22, -42), go_)
			p.chest = p.chest.lerp(Vector2(22, -58), go_)
			p.head = p.head.lerp(Vector2(52, -72), go_)
			p.a = p.a.lerp(Vector2(70, -48), go_)
			p.b = p.b.lerp(Vector2(28, -38), go_)
			p.fa = p.fa.lerp(Vector2(-44 + 16 * cos(t * 0.8), -8 - 10 * sin(t * 0.8)), go_)
			p.fb = p.fb.lerp(Vector2(-44 - 16 * cos(t * 0.8), -8 + 10 * sin(t * 0.8)), go_)
			p.spear = lerpf(-1.15, 0.0, maxf(go_, Kit.span(t, 20, 40) if t < 100.0 else 0.0))
			p.fire = 1.0 + 0.4 * go_
			p.grin = 1.0
		"flat":
			var fall := Kit.ease_out(Kit.span(t, 0, 20))
			var up := Kit.ease_io(Kit.span(t, 110, 130))
			var on := fall * (1.0 - up)
			var kick := sin(t * 0.33)
			p.rot = (-PI * 0.5 - TAU * (1.0 - Kit.span(t, 0, 22))) * (1.0 - up)
			p.low = 34.0 * on
			p.chest = p.chest.lerp(Vector2(2, -92), on)
			p.head = p.head.lerp(Vector2(10, -122 + 2 * sin(t * 0.15)), on)
			p.fa = p.fa.lerp(Vector2(58 + 9 * kick, -40 + 7 * kick), on)
			p.fb = p.fb.lerp(Vector2(56 - 9 * kick, -62 - 7 * kick), on)
			p.a = p.a.lerp(Vector2(0, -142), on)
			p.b = p.b.lerp(Vector2(-6, -40), on)
			p.fire = lerpf(1.0, 0.3, on)
			p.hold = 30.0 * on
			p.spear = lerpf(-1.15, -2.0, on)
			p.grin = 0.0
		"phase":
			var on := Kit.ease_out(Kit.span(t, 0, 10)) * (1.0 - Kit.ease_io(Kit.span(t, 44, 60)))
			var beat := absf(sin(t * PI / 10.0))
			p.a = p.a.lerp(Vector2(44 - 26 * beat, -108), on)
			p.b = p.b.lerp(Vector2(-34 + 34 * beat, -104), on)
			p.chest += Vector2(-6, -8 + 4 * beat) * on
			p.head += Vector2(-12, -12 + 3 * beat) * on
			p.fire = 1.0 + 1.0 * on
			p.grin = 1.0
		"defeat":
			var laugh := Kit.ease_out(Kit.span(t, 0, 12)) * (1.0 - Kit.span(t, 54, 64))
			var ha := absf(sin(t * 0.36))
			var bow := Kit.ease_io(Kit.span(t, 60, 82))
			p.hip += Vector2(0, 5 * ha) * laugh
			p.chest += Vector2(-10, -4 + 7 * ha) * laugh
			p.head += Vector2(-20, -5 + 10 * ha) * laugh
			p.a = p.a.lerp(Vector2(24, -58 + 4 * ha), laugh)
			p.b = p.b.lerp(Vector2(20, -52 + 4 * ha), laugh)
			p.grin = maxf(laugh * (0.6 + 0.4 * ha), 0.5)
			p.hip += Vector2(-14, 2) * bow
			p.chest = p.chest.lerp(Vector2(26, -72), bow)
			p.head = p.head.lerp(Vector2(52, -62), bow)
			p.a = p.a.lerp(Vector2(-52, -104), bow)
			p.b = p.b.lerp(Vector2(20, -56), bow)
			p.fb = p.fb.lerp(Vector2(-34, 0), bow)
			p.spear = lerpf(-1.15, -2.7, bow)
			p.fire = 1.0 - 0.6 * bow
			p.gone = Kit.ease_in(Kit.span(t, 104, 126))
		"intro":
			var on := Kit.overshoot(Kit.span(t, 84, 98))
			p.gone = 1.0 - clampf(on, 0.0, 1.0)
			p.hip.y += 14.0 * (1.0 - on)
			var lit := Kit.overshoot(Kit.span(t, 106, 118))
			p.fire = 0.12 + 0.88 * lit + 0.8 * Kit.swell(Kit.span(t, 106, 136))
			p.head += Vector2(10, 14) * (1.0 - lit) * on + Vector2(-10, -6) * Kit.swell(Kit.span(t, 106, 146))
			p.a = p.a.lerp(Vector2(46, -138), Kit.swell(Kit.span(t, 104, 148)))
			p.grin = Kit.span(t, 106, 116)
	return p

func _now(b: Dictionary) -> Dictionary:
	var p := _pose(b)
	var old: Dictionary = s.last if b.st == "defeat" else s.from
	var u := Kit.ease_io(Kit.span(b.t, 0, 7))
	if u < 1.0 and not old.is_empty():
		for key in p:
			if key != "rot" or b.st != "flat":
				p[key] = lerp(old[key], p[key], u)
	return p

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var b: Dictionary = s.boss
	for p in s.prints:
		_foot_print(c, p)
	if b.st == "intro":                                       # they come from the right, the toes look back to the right
		for i in 6:
			var age: float = b.t - 8.0 - i * 13.0
			if age > 0.0:
				_foot_print(c, {"x": 950.0 - i * 50.0, "y": 420.0 + (9.0 if i % 2 == 0 else -9.0), "toes": 1.0, "t": age, "life": 170, "lit": true})
	for k in s.strikes:
		if k.name == "wake":
			_cracks(c, k)
	draw_warnings(c)
	var order := []
	for h in s.heroes:
		order.append([h.y, 0, h])
	order.append([b.y, 1, b])
	for k in s.strikes:
		order.append([k.y + 2.0, 2, k])
	for p in s.plants:
		order.append([p.y + (1.5 if p.kind == "bush" else 0.0), 3, p])
	order.sort_custom(func(p, q): return p[0] < q[0])
	for one in order:
		match one[1]:
			0: Hero.draw(c, one[2], s.t)
			1: _boss(c, b)
			2: _strike(c, one[2])
			3: _grown(c, one[2])
	for f in s.fx:
		_effect(c, f)

## A print: the sole and four toes. In the trail it glows, so the direction of the toes is the first thing you see.
func _foot_print(c: CanvasItem, p: Dictionary) -> void:
	var t: float = p.t
	var a := minf(Kit.span(t, 0, 5), 1.0 - Kit.span(t, p.life - 30, p.life))
	var at := Vector2(p.x, p.y)
	var toes: float = p.toes
	var k := (1.35 if p.lit else 0.8) * (1.5 - 0.5 * Kit.ease_out(Kit.span(t, 0, 9)))
	var hot: float = 1.0 - Kit.span(t, 10, 90)
	var col: Color = EMBER.lerp(Color("5a2440"), 1.0 - hot) if p.lit else Color("4b2147")
	if p.lit:
		c.draw_set_transform(at, 0.0, Vector2(toes * k, 0.55 * k))
		c.draw_circle(Vector2(2, 0), 27, Color(FIRE[1], 0.26 * a * (0.4 + hot)))
	for pass_n in 2:
		var grow := 3.0 if pass_n == 0 else 0.0
		var paint := Color(Kit.INK if pass_n == 0 else col, a * (0.85 if p.lit else 0.5))
		c.draw_set_transform(at, 0.0, Vector2(toes * k, 0.55 * k))
		c.draw_circle(Vector2(-15, 0), 8 + grow, paint)                   # heel
		c.draw_line(Vector2(-14, 0), Vector2(6, 0), paint, 11 + grow * 2)
		c.draw_circle(Vector2(7, 0), 10 + grow, paint)
		for i in 4:
			c.draw_circle(Vector2(24 - absf(i - 1.2) * 2.4, -14 + i * 9.4), 5.0 - i * 0.5 + grow, paint)
	c.draw_set_transform(Vector2.ZERO)

func _leaf(c: CanvasItem, at: Vector2, ang: float, long: float, col: Color, outline := 2.0) -> void:
	if long < 4.0:
		return
	var d := Vector2.from_angle(ang)
	var n := d.orthogonal() * long * 0.24
	Kit.shape(c, PackedVector2Array([at, at + d * long * 0.4 + n, at + d * long, at + d * long * 0.4 - n]), col, outline)

func _boss(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	if b.st == "trail":
		return
	if b.st == "defeat" and t > 104:
		_tree(c, Vector2(b.x, b.y), t - 108.0)
	var p := _now(b)
	var gone: float = p.gone
	if b.st in ["intro", "vanish", "defeat"]:
		var u := 0.0
		if b.st == "intro":
			u = Kit.span(t, 66, 118)
		elif b.st == "vanish":
			u = Kit.span(t, 2, 40)
		else:
			u = Kit.span(t, 100, 146)
		if u > 0.0 and u < 1.0:
			_whirl(c, Vector2(b.x, b.y), u, t)
	if gone > 0.96:
		return
	var face: float = b.dir if s.over != "" else s.face
	face *= 1.0 if gone == 0.0 else cos(t * 0.7)
	if absf(face) < 0.25:
		face = 0.25 if face >= 0.0 else -0.25
	var z: float = b.z
	Kit.shadow(c, Vector2(b.x, b.y), (118.0 if b.st != "flat" else 160.0) * (1.0 - gone), z)
	var recoil: float = maxf(b.flash - 2, 0.0) * 2.4
	if b.st != "flat":
		p.chest.x -= recoil
		p.head.x -= recoil * 1.5
	var hip: Vector2 = p.hip
	var body := Transform2D(0.0, Vector2(face * (1.0 - gone * 0.7), 1.0 - gone * 0.5), 0.0, Vector2(b.x, b.y - z + p.low))
	body = body * Transform2D(p.rot, hip) * Transform2D(0.0, -hip)
	c.draw_set_transform_matrix(body)
	if b.st == "ambush" and t < 44.0:                            # in the bush: only the tips of the fire and the spear
		var up := Kit.overshoot(Kit.span(t, 10, 22))
		if up > 0.05:
			_fire(c, Vector2(6, -34 - 14 * up), 0.35 + 0.35 * up, Vector2.ZERO)
			_spear(c, Vector2(26, -44), p.spear, -10.0)
	else:
		_body(c, b, p)
	c.draw_set_transform_matrix(Transform2D())
	if b.st == "flat" and t > 24.0 and t < 112.0:
		for i in 4:
			var a: float = t * 0.12 + i * TAU / 4
			_leaf(c, Vector2(b.x - b.dir * 74 + cos(a) * 34, b.y - 66 + sin(a) * 10), a + 1.0, 17, YOUNG)
	if b.st in ["birds", "wake"]:
		var from := 10.0 if b.st == "birds" else 100.0
		var mouth := Vector2(b.x + b.dir * 34, b.y - 124)
		for i in 3:
			var u := Kit.span(t, from + i * 7, from + 26 + i * 7)
			if u > 0.0 and u < 1.0:
				var arc := PackedVector2Array()
				for j in 9:
					arc.append(mouth + Vector2(b.dir * cos(-0.8 + j * 0.16), sin(-0.8 + j * 0.16)) * (14 + 74 * Kit.ease_out(u)))
				c.draw_polyline(arc, Color(Kit.INK, 1.0 - u), 9)
				c.draw_polyline(arc, Color(CREAM, 1.0 - u), 5)
	if b.st == "spear" and t > 29.0 and t < 42.0:
		var u := Kit.span(t, 29, 42)
		for i in 3:
			var y: float = b.y - 80 + (i - 1) * 15
			c.draw_line(Vector2(b.x + b.dir * (60 + 70 * u), y), Vector2(b.x + b.dir * (190 + 60 * u - absf(i - 1) * 40), y), Color(CREAM, 0.9 * (1.0 - u)), 6.0 * (1.0 - u) + 1)
	if b.st == "ambush" and t > 46.0 and t < 126.0:
		for i in 5:
			var y: float = b.y - 20 - i * 16
			var long: float = 40.0 + 50.0 * Kit.noise(i + int(t) / 3)
			c.draw_line(Vector2(b.x - b.dir * 70, y), Vector2(b.x - b.dir * (70 + long), y), Color(CREAM, 0.5), 4)

func _tint(col: Color) -> Color:
	return Color.WHITE if s.boss.flash > 4 else col

## The living fire. Tongues of three colours; the tips are late, and the wind of his moves bends them.
func _fire(c: CanvasItem, at: Vector2, size: float, drag: Vector2) -> void:
	for layer in 4:                                              # 0 is the ink behind them all
		var n: int = [9, 9, 7, 5][layer]
		var k: float = [1.0, 1.0, 0.72, 0.42][layer] * size
		var col: Color = Kit.INK if layer == 0 else _tint(FIRE[layer - 1])
		for i in n:
			var u := float(i) / (n - 1)
			var a := lerpf(-3.5, -0.55, u)
			var root := at + Vector2(cos(a) * 17, sin(a) * 15 - 3)
			var flick := 0.78 + 0.22 * sin(s.t * 0.31 + i * 2.3 + layer) + 0.12 * sin(s.t * 0.53 + i * 4.1)
			var long := (34.0 + 34.0 * sin(u * PI) + (10.0 if i % 2 == 0 else 0.0)) * k * flick
			var up := Vector2(cos(a) * 0.62 - 0.28, sin(a) * 0.8 - 0.5).normalized()
			var side := up.orthogonal()
			var wave := sin(s.t * 0.22 + i * 1.7) * 7.0 * k
			var mid := root + up * long * 0.55 + side * wave * 0.6 + drag * 0.35 * k
			var tip := root + up * long + side * -wave + drag * k
			var fat := (12.0 - layer) * (0.45 + 0.55 * k)
			if layer == 0:
				fat += 4.0
				tip += (tip - mid).normalized() * 7.0
			c.draw_circle(root, fat, col)
			c.draw_line(root, mid, col, fat * 1.9)
			c.draw_circle(mid, fat * 0.78, col)
			var d := (tip - mid).normalized().orthogonal() * fat * 0.78
			if mid.distance_squared_to(tip) > 9.0:
				c.draw_colored_polygon(PackedVector2Array([mid + d, tip, mid - d]), col)
	for i in 5:
		var u := fposmod(s.t * 0.021 + Kit.noise(i), 1.0)
		var q := at + Vector2((Kit.noise(i + 5) - 0.6) * 50 + sin(u * 9 + i) * 7, -34 - u * 66 * size) + drag * (0.7 + u)
		c.draw_circle(q, 3.6 * (1.0 - u) * minf(size, 1.4), FIRE[2] if i % 2 == 0 else FIRE[1])

func _body(c: CanvasItem, b: Dictionary, p: Dictionary) -> void:
	var skin := _tint(SKIN)
	var far := _tint(SKIN.darkened(0.3))
	var hip: Vector2 = p.hip
	var chest: Vector2 = p.chest
	var head: Vector2 = p.head
	var fire: float = p.fire * [0.92, 1.06, 1.22][s.phase - 1]
	var drag := Vector2(s.drag.x * signf(s.face), 0.0) if s.over == "" and b.st != "intro" else Vector2.ZERO
	var reach_a: Vector2 = p.a
	var reach_b: Vector2 = p.b
	var hand_a := chest + (reach_a - chest).limit_length(76.0)
	var hand_b := chest + (reach_b - chest).limit_length(76.0)
	_arm(c, chest + Vector2(-9, 4), hand_b, far)
	_leg(c, hip + Vector2(-7, 4), p.fb, far)
	if b.st == "nuts" and b.t < 22:
		for i in 3:
			_nut(c, hand_b + Vector2(-6 + i * 8, -10 - (i % 2) * 8), -1.2 + i * 0.5, 0.8)
	Kit.limb(c, hip, chest, 15, 19, skin, 3.5)
	for i in 3:                                                  # rings of bark on the chest
		c.draw_arc(chest.lerp(hip, 0.25 + i * 0.24) + Vector2(3, -9), 11, 0.5, 2.4, 6, skin.darkened(0.3), 2.5)
	_leg(c, hip + Vector2(6, 5), p.fa, skin)
	for i in 8:                                                  # kilt of bark, swinging
		var a := lerpf(2.75, 0.35, i / 7.0) + sin(s.t * 0.11 + i * 0.6) * 0.08 + drag.x * 0.006
		_leaf(c, hip + Vector2(-15 + i * 4.3, 1), a, 33 + (i % 2) * 7, _tint(WOOD if i % 2 == 0 else Color("d79a3c")))
	c.draw_line(hip + Vector2(-16, 0), hip + Vector2(17, -1), Kit.INK, 9)
	c.draw_line(hip + Vector2(-15, 0), hip + Vector2(16, -1), _tint(ROOT), 5)
	_fire(c, head, fire, drag)
	Kit.limb(c, chest + Vector2(3, -12), head + Vector2(-2, 8), 8, 8, skin, 3)
	for i in 9:                                                  # collar of araucaria needles
		var a := lerpf(3.35, -0.2, i / 8.0) + sin(s.t * 0.13 + i) * 0.05
		_leaf(c, chest + Vector2(-9 + i * 2.6, -11), a, 30 + (i % 3) * 5, _tint(LEAF if i % 2 == 0 else PINE))
	_face(c, b, head, p.grin, skin)
	_spear(c, hand_a, p.spear, p.hold)
	_arm(c, chest + Vector2(8, 3), hand_a, skin)

func _arm(c: CanvasItem, from: Vector2, hand: Vector2, col: Color) -> void:
	var elbow := Kit.joint(from, hand, 40, 40, -1)
	Kit.limb(c, from, elbow, 9, 7, col, 3)
	Kit.limb(c, elbow, hand, 7.5, 6, col, 3)
	var cuff := elbow.lerp(hand, 0.72)
	var d := (hand - elbow).normalized().orthogonal() * 8
	c.draw_line(cuff - d, cuff + d, _tint(YOUNG), 6)
	Kit.disc(c, hand, 8.5, col, 3)

## The foot is the character: heel in front, long toes behind.
func _leg(c: CanvasItem, from: Vector2, foot: Vector2, col: Color) -> void:
	var ankle := foot + Vector2(4, -13)
	var knee := Kit.joint(from, ankle, 29, 29, 1)
	Kit.limb(c, from, knee, 11, 9, col, 3)
	Kit.limb(c, knee, ankle, 9, 6.5, col, 3)
	var sole := PackedVector2Array([foot + Vector2(15, -2), foot + Vector2(13, -13), foot + Vector2(0, -16), foot + Vector2(-20, -11), foot + Vector2(-29, -2)])
	Kit.shape(c, sole, col, 3.5)
	for i in 4:
		Kit.disc(c, foot + Vector2(-36 + i * 5.5, -4 - i * 2.6), 6.2 - i * 0.6, col.lightened(0.14), 2.5)
		c.draw_circle(foot + Vector2(-39 + i * 5.5, -5 - i * 2.6), 2.2, _tint(CREAM))
	var d := (ankle - knee).normalized().orthogonal() * 8.5
	c.draw_line(ankle - d - Vector2(0, 3), ankle + d - Vector2(0, 3), Kit.INK, 9)
	c.draw_line(ankle - d - Vector2(0, 3), ankle + d - Vector2(0, 3), _tint(YOUNG), 5)

func _spear(c: CanvasItem, hand: Vector2, ang: float, hold: float) -> void:
	var d := Vector2.from_angle(ang)
	var n := d.orthogonal()
	var butt := hand - d * (70 + hold)
	var tip := hand + d * (92 - hold)
	Kit.limb(c, butt, tip, 4.5, 4, _tint(WOOD), 3)
	for i in 4:
		var q := butt.lerp(tip, 0.18 + i * 0.2)
		c.draw_line(q - n * 4 - d * 3, q + n * 4 + d * 3, _tint(WOOD.darkened(0.4)), 2.5)
	_leaf(c, tip - d * 14, ang + 2.4, 17, _tint(YOUNG))
	_leaf(c, tip - d * 20, ang - 2.3, 15, _tint(LEAF))
	Kit.shape(c, PackedVector2Array([tip - d * 3, tip + d * 8 + n * 10, tip + d * 38, tip + d * 8 - n * 10]), _tint(CREAM), 3.5)
	c.draw_line(tip + d * 2, tip + d * 28, _tint(ROOT), 2.5)

func _face(c: CanvasItem, b: Dictionary, at: Vector2, grin: float, skin: Color) -> void:
	_leaf(c, at + Vector2(-10, 0), 2.75, 32, skin, 3)             # pointed ear
	Kit.disc(c, at, 22, skin, 3.5)
	Kit.shape(c, PackedVector2Array([at + Vector2(16, -7), at + Vector2(31, 3), at + Vector2(18, 7)]), skin, 3)
	c.draw_circle(at + Vector2(14, 0), 8, skin)
	var dazed: bool = b.st == "flat"
	var glow: Color = [Color("ffe36b"), Color("ffc02e"), Color("ff6a3a")][s.phase - 1]
	for x: float in [2.0, 15.0]:
		var e := at + Vector2(x, -5)
		if dazed or b.st == "defeat" and b.t < 60:
			c.draw_arc(e, 5, PI + 0.3, TAU - 0.3, 7, Kit.INK, 3.5)
		else:
			c.draw_circle(e, 7.4, Kit.INK)
			c.draw_circle(e, 5.6, glow)
			c.draw_line(e + Vector2(2, -4), e + Vector2(2, 4), Kit.INK, 2.6)
			c.draw_line(e + Vector2(-7, -8), e + Vector2(6, -5 if x < 9 else -8), Kit.INK, 4)
	c.draw_line(at + Vector2(-13, 4), at + Vector2(-5, 7), _tint(CREAM), 3)     # two marks of white clay
	c.draw_line(at + Vector2(-14, 9), at + Vector2(-6, 12), _tint(CREAM), 3)
	if b.st == "birds" and b.t > 8 and b.t < 54:
		c.draw_circle(at + Vector2(16, 11), 4, Kit.INK)
	elif grin > 0.15:
		var open := clampf(grin * 1.6 - 0.8, 0.0, 1.0) if b.st in ["phase", "defeat", "flat"] else 0.0
		var top := PackedVector2Array()
		var low := PackedVector2Array()
		for i in 8:                                              # a sly crooked smile; the mouth opens only to laugh and to shout
			var u := i / 7.0
			var q := at + Vector2(-3 + u * 23, 8 + 4.5 * sin(u * PI) - 5.0 * u)
			top.append(q)
			low.append(q + Vector2(0, 1.0 + 10.0 * open * sin(u * PI)))
		if open > 0.1:
			low.reverse()
			c.draw_colored_polygon(top + low, Color("7a2436"))
			c.draw_polyline(low, Kit.INK, 3)
		c.draw_polyline(top, Kit.INK, 3.5)
		Kit.shape(c, PackedVector2Array([at + Vector2(12, 9), at + Vector2(17, 7), at + Vector2(15, 14)]), _tint(CREAM), 1.8)
	else:
		c.draw_arc(at + Vector2(10, 15), 5, PI, TAU, 7, Kit.INK, 3)

func _whirl(c: CanvasItem, at: Vector2, u: float, t: float) -> void:
	for i in 26:
		var a := t * (0.24 + 0.1 * Kit.noise(i)) + i * 2.4
		var h := fposmod(Kit.noise(i + 30) + u * 1.4, 1.0)
		var r := (24 + 44 * sin(h * PI)) * Kit.swell(u) + 90.0 * Kit.span(u, 0.7, 1.0) * Kit.noise(i + 9)
		var q := at + Vector2(cos(a) * r, -h * 165 + sin(a) * r * 0.28)
		_leaf(c, q, a * 1.7, (15 + 9 * Kit.noise(i)) * minf(1.0, (1.0 - u) * 5.0) + 2.0, [LEAF, YOUNG, FIRE[1]][i % 3])

# ---------------------------------------------------------------- the forest

func _nut(c: CanvasItem, at: Vector2, ang: float, k: float) -> void:
	var d := Vector2.from_angle(ang)
	var n := d.orthogonal()
	Kit.shape(c, PackedVector2Array([at + d * 19 * k, at + (d * 8 + n * 8) * k, at + (n * 9 - d * 6) * k, at - d * 15 * k + n * 3 * k, at - d * 15 * k - n * 3 * k, at + (-n * 9 - d * 6) * k, at + (d * 8 - n * 8) * k]), NUT, 3)
	c.draw_line(at + n * 3 * k - d * 7 * k, at + n * 2 * k + d * 9 * k, NUT.lightened(0.45), 3.5 * k)
	c.draw_circle(at - d * 13 * k, 4 * k, CREAM)

## A root out of the ground: a thick hook, 0 to 1 grown.
func _root(c: CanvasItem, at: Vector2, high: float, bend: float, fat: float, n: int) -> void:
	if high < 5.0:
		return
	var pts := PackedVector2Array()
	for i in 7:
		var u := i / 6.0
		pts.append(at + Vector2(bend * (u * u * 1.1 - 0.35 * sin(u * PI)) + 3.0 * sin(u * 7.0 + n), -high * sin(u * PI * 0.56) / sin(PI * 0.56)))
	for i in 6:
		c.draw_line(pts[i], pts[i + 1], Kit.INK, fat * (1.0 - i / 7.0) * 2 + 7)
		c.draw_circle(pts[i], fat * (1.0 - i / 7.0) + 3.5, Kit.INK)
	for i in 6:
		var r := fat * (1.0 - i / 7.0)
		c.draw_line(pts[i], pts[i + 1], ROOT, r * 2)
		c.draw_circle(pts[i + 1], r * 0.86, ROOT)
	for i in 5:
		c.draw_line(pts[i] + Vector2(-fat * 0.35, 0), pts[i + 1] + Vector2(-fat * 0.3, 0), ROOT.lightened(0.3), maxf(fat * 0.3 * (1.0 - i / 7.0), 1.5))
	for i in [2, 4]:
		_leaf(c, pts[i], (-0.5 if i == 2 else -2.5), fat * 1.3 + 4, YOUNG)

func _clods(c: CanvasItem, at: Vector2, k: float, wide: float, n: int) -> void:
	for i in 6:
		var x := (i - 2.5) / 2.5
		Kit.disc(c, at + Vector2(x * wide * 0.5, 3 + 3 * Kit.noise(n + i)), (5 + 6 * Kit.noise(n + i * 3)) * k + 1.0, Color("6b3a4a"), 2.5)

func _grown(c: CanvasItem, p: Dictionary) -> void:
	var t: float = p.t
	var n: int = p.n
	var at := Vector2(p.x, p.y)
	var up := Kit.overshoot(Kit.span(t, 0, 10 if p.kind != "sprout" else 26)) * (1.0 - Kit.ease_in(Kit.span(t, p.life - 14, p.life)))
	match p.kind:
		"root":
			_clods(c, at, up, 52, n)
			_root(c, at + Vector2(-9, 0), 58 * up, 22 if n % 2 == 0 else -22, 8, n)
			_root(c, at + Vector2(12, 3), 38 * up, -16 if n % 2 == 0 else 16, 6, n + 1)
		"wake":
			_clods(c, at, up, 96, n + int(at.y))
			var side := 1.0 if int(at.x) % 2 == 0 else -1.0
			_root(c, at + Vector2(-side * 28, 2), 84 * up, -side * 34, 10, n + 2)
			_root(c, at, 148 * up, side * (46 + 5 * sin(t * 0.3)), 17, n)
		"sprout":
			_clods(c, at, minf(up, 1.0) * 0.6, 30, n)
			if up > 0.1:
				var top := at + Vector2(sin(s.t * 0.08 + n) * 2, -34 * up)
				Kit.limb(c, at, top, 3, 2, ROOT, 2.5)
				for i in 5:
					_leaf(c, top, -PI * 0.5 + (i - 2) * 0.62, 20 * up, YOUNG if i % 2 == 0 else LEAF)
		"bush":
			var shake := sin(t * 1.4) * 4.0 * Kit.swell(Kit.span(fposmod(t, 24.0), 2, 18))
			for i in 9:
				var u := (i - 4) / 4.0
				var q := at + Vector2(u * 50 * up + shake * (1.0 - absf(u) * 0.4), -20 * up)
				for j in 3:
					_leaf(c, q + Vector2(0, 14 - j * 9), -PI * 0.5 + u * 0.95 + (j - 1) * 0.55 + sin(s.t * 0.12 + i) * 0.06, (50 - 16 * absf(u) + 9 * Kit.noise(i * 3 + j)) * up + 1.0, [PINE, LEAF, LEAF.lightened(0.12)][(i + j) % 3])
			if s.boss.st == "ambush" and absf(s.boss.x - at.x) < 4.0 and t > 12.0 and t < 47.0:
				var open := 1.0 if fposmod(t, 21.0) > 3.0 else 0.2          # the eyes over the leaves
				for x: float in [6.0, 27.0]:
					c.draw_set_transform(at + Vector2(s.boss.dir * x + shake, -50), 0.0, Vector2(1, open))
					c.draw_circle(Vector2.ZERO, 11, Kit.INK)
					c.draw_circle(Vector2.ZERO, 8, FIRE[2])
					c.draw_line(Vector2(2, -6), Vector2(2, 6), Kit.INK, 3)
				c.draw_set_transform(Vector2.ZERO)

func _cracks(c: CanvasItem, k: Dictionary) -> void:
	var m: Dictionary = table()[k.name]
	var u := Kit.span(k.t, 0, m.warn)
	if k.t > m.warn:
		return
	for i in 7:
		var a := TAU * i / 7.0 + 0.3
		var p := PackedVector2Array([Vector2(k.x, k.y)])
		for j in 4:
			var r := (j + 1) / 4.0 * Kit.ease_out(u)
			p.append(Vector2(k.x + cos(a + (Kit.noise(i * 5 + j) - 0.5) * 0.5) * 70 * r, k.y + sin(a + (Kit.noise(i * 5 + j) - 0.5) * 0.5) * 62 * r))
		c.draw_polyline(p, Kit.INK, 7.0 * u + 1)
		c.draw_polyline(p, YOUNG, 3.0 * u)
	for i in 5:                                                             # pebbles jump before the roots come
		var hop := absf(sin(k.t * 0.5 + i)) * 12 * u
		Kit.disc(c, Vector2(k.x + (Kit.noise(i + 60) - 0.5) * 120, k.y + (Kit.noise(i + 70) - 0.5) * 100 - hop), 5, Color("6b3a4a"), 2)

func _bird(c: CanvasItem, at: Vector2, way: float, flap: float, ang: float, k := 1.0) -> void:
	c.draw_set_transform(at, ang * way, Vector2(way * k, k))
	var wing := lerpf(-34, 22, flap)
	if absf(wing) < 9.0:                                                     # a wing seen edge on has no area
		wing = 9.0 if wing > 0.0 else -9.0
	Kit.shape(c, PackedVector2Array([Vector2(-2, -4), Vector2(-20, wing * 0.8), Vector2(-34, wing), Vector2(-18, 3)]), JAY.darkened(0.3), 3)
	Kit.shape(c, PackedVector2Array([Vector2(-16, -5), Vector2(-46, -8), Vector2(-50, 2), Vector2(-16, 6)]), JAY.darkened(0.15), 3)
	Kit.limb(c, Vector2(-13, 0), Vector2(6, -1), 9, 11, JAY, 3)
	Kit.disc(c, Vector2(15, -5), 9, Color("23233a"), 3)
	c.draw_line(Vector2(8, -13), Vector2(1, -18), Color("23233a"), 5)
	Kit.shape(c, PackedVector2Array([Vector2(22, -8), Vector2(38, -2), Vector2(22, 0)]), Color("3a3a4c"), 2.5)
	c.draw_circle(Vector2(17, -7), 2.4, FIRE[2])
	Kit.shape(c, PackedVector2Array([Vector2(7, -6), Vector2(-7, wing), Vector2(-26, wing * 1.25), Vector2(-9, 3)]), JAY.lightened(0.12), 3)
	c.draw_set_transform(Vector2.ZERO)

func _strike(c: CanvasItem, k: Dictionary) -> void:
	var m: Dictionary = table()[k.name]
	var at := Vector2(k.x, k.y)
	var live: bool = k.t > m.warn
	match k.name:
		"nuts":
			var u := Kit.span(k.t, 25, m.warn)
			if u <= 0.0 or live:
				return
			var from := Vector2(s.boss.x + s.boss.dir * 50, s.boss.y - 178)
			var q := from.lerp(at + Vector2(0, -8), u) - Vector2(0, 170 * Kit.swell(u))
			Kit.shadow(c, at, 26 + 40 * u, 60 * (1.0 - u))
			_nut(c, q, k.t * 0.42 + k.id, 1.25)
		"birds":
			var way := 1.0 if k.id % 2 == 0 else -1.0
			var far := Vector2(at.x - way * 210, 70 + 20 * (k.id % 3))
			Kit.shadow(c, at, 30 + 50 * Kit.span(k.t, 0, m.warn), 0)
			if k.t < m.warn - 14:
				var a: float = k.t * 0.13 + k.id
				var enter := Kit.ease_out(Kit.span(k.t, 4, 30))
				_bird(c, far + Vector2(cos(a) * 26, sin(a) * 12 - 170 * (1.0 - enter)), way, 0.5 + 0.5 * sin(k.t * 0.6 + k.id), 0.0, 1.1)
			else:
				var u := Kit.ease_in(Kit.span(k.t, m.warn - 14, m.warn + 1))
				var q := far.lerp(at - Vector2(0, 40), u)
				if live:
					var v := Kit.span(k.t, m.warn, m.warn + m.live)
					q = at + Vector2(way * 90 * v, -40 - 60 * v * v)
				for i in 3:
					c.draw_line(q - Vector2(way * (40 + i * 16), 52 - i * 12), q - Vector2(way * (90 + i * 16), 120 - i * 12), Color(CREAM, 0.6), 4)
				_bird(c, q, way, 0.08, 0.95 if not live else -0.2, 1.3)
		"root":
			if live:
				for i in 5:
					Kit.disc(c, at + Vector2(signf(k.vx) * (14 + i * 7), 2 - absf(sin(k.t * 0.8 + i)) * 20), 5.5 - i * 0.6, Color("6b3a4a"), 2)
			else:
				var u := Kit.span(k.t, 0, m.warn)
				_clods(c, at, u * (0.9 + 0.2 * sin(k.t * 0.9)), 50, k.id)
		"wake":
			pass

func _effect(c: CanvasItem, f: Dictionary) -> void:
	var age: float = s.t - f.t0
	var at := Vector2(f.x, f.y)
	var n: int = f.t0
	match f.kind:
		"hit":
			Kit.burst(c, at, age, 36, CREAM, n)
		"gold":
			Kit.burst(c, at, age, 52, FIRE[2], n)
		"big":
			Kit.burst(c, at, age * 0.7, 88, FIRE[2], n)
			Kit.burst(c, at, age, 54, YOUNG, n + 9)
		"dust":
			if age < 20.0:
				var u := age / 20.0
				for i in 6:
					c.draw_circle(at + Vector2((i - 2.5) * (8 + 14 * u), 2 - 9 * u * Kit.noise(i)), (8 - 5 * u) * (0.6 + 0.6 * Kit.noise(i + n)), Color(0.86, 0.68, 0.72, 0.65 * (1.0 - u)))
		"flare":
			if age < 26.0:
				var u := Kit.ease_out(age / 26.0)
				for i in 13:
					var d := Vector2.from_angle(TAU * i / 13.0)
					c.draw_line(at + d * (20 + 80 * u), at + d * (36 + 104 * u), FIRE[i % 3], 10.0 * (1.0 - u) + 0.5)
		"leaves", "feathers":
			if age < 44.0:
				var u := age / 44.0
				var many := 16 if f.kind == "leaves" else 7
				for i in many:
					var d := Vector2.from_angle(TAU * i / many + Kit.noise(n + i)) * (18 + 100 * Kit.ease_out(u) * (0.5 + 0.6 * Kit.noise(n + i + 9)))
					var q := at + d + Vector2(sin(age * 0.2 + i) * 6, 60 * u * u)
					_leaf(c, q, age * 0.15 + i * 2.0, 18 * (1.0 - u) + 3, [LEAF, YOUNG, PINE][i % 3] if f.kind == "leaves" else [JAY, JAY.lightened(0.3), CREAM][i % 3], 2.0)

# ---------------------------------------------------------------- the end

func _tuft(c: CanvasItem, at: Vector2, r: float) -> void:
	if r < 3.0:
		return
	for i in 9:
		_leaf(c, at, PI + PI * i / 8.0 + sin(s.t * 0.05 + i) * 0.04, r * (1.0 + 0.16 * (i % 2)), PINE if i % 2 == 0 else LEAF, 2.5)
	c.draw_circle(at - Vector2(0, r * 0.1), r * 0.42, LEAF.lightened(0.12))

## An araucaria, the tree of the city: bare trunk, a candle-holder of branches on top.
func _tree(c: CanvasItem, at: Vector2, t: float) -> void:
	var g := Kit.overshoot(Kit.span(t, 0, 46))
	if g <= 0.02:
		return
	var sway := sin(s.t * 0.05) * 3.0 * Kit.span(t, 20, 60)
	Kit.shadow(c, at, 210 * minf(g, 1.0))
	for side in [-1.0, 1.0]:
		_root(c, at + Vector2(side * 12, 4), 20 * g, side * 48, 8, 3)
	var top := at + Vector2(sway, -286 * g)
	Kit.limb(c, at, top, 19 * minf(g, 1.0) + 1, 10 * minf(g, 1.0) + 1, ROOT, 4)
	for i in 9:
		var q := at.lerp(top, 0.05 + i * 0.09)
		c.draw_arc(q + Vector2(0, -6), 13 - i * 0.6, 0.4, 2.4, 6, WOOD.darkened(0.25), 3)
	for tier in 3:
		var open := Kit.overshoot(Kit.span(t, 22 + tier * 7, 56 + tier * 7))
		if open <= 0.03:
			continue
		var root := at.lerp(top, 0.7 + tier * 0.14)
		for side in [-1.0, 1.0]:
			var long: float = [118.0, 92.0, 56.0][tier] * open
			var elbow := root + Vector2(side * long * 0.6, 10 - tier * 6)
			var tip := root + Vector2(side * long + sway, -22 - tier * 10)
			Kit.limb(c, root, elbow, 7, 5, ROOT.darkened(0.12), 3)
			Kit.limb(c, elbow, tip, 5, 4, ROOT.darkened(0.12), 3)
			_tuft(c, elbow + Vector2(0, -6), 27 * open)
			_tuft(c, tip, 34 * open)
	_tuft(c, top + Vector2(0, -4), 40 * Kit.overshoot(Kit.span(t, 40, 66)))
	if t > 62.0:
		var u := Kit.ease_out(Kit.span(t, 62, 102))
		var perch := top + Vector2(-92, 6)
		var q := Vector2(perch.x - 330 * (1.0 - u), perch.y - 60 * Kit.swell(u) - 30 * (1.0 - u))
		_bird(c, q, 1.0, 0.5 + 0.5 * sin(t * 0.7) if u < 0.98 else 0.62, 0.0, 1.05)
