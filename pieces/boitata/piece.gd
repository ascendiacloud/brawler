extends "res://kit/boss.gd"
## BOITATA, on the lagoon front of Porto Alegre. STORYBOARD
## 0.0-2.7 s  Fire runs in from the right along the far side, turns at the left edge and comes back in front: the long
##            body has drawn a ring round the street. The head rears up, all the eyes along the body open, it roars.
## Fight      The head never stops; every joint of the body passes where the head has passed. Each attack in the body:
##   lunge    neck pulled back in an S, jaw wide, then the head shoots down one lane (change lane). It ends chin on the
##            floor, blinking, flames low: THE WEAK MOMENT, blows count double
##   sweep    the whole snake runs out of the picture, then stands across the street as a wall and crosses it (jump); before the far
##            edge it lifts off and flies away over the heads
##   embers   head thrown up, it coughs fire at the sky, which falls on marked spots (walk out)
##   ring     phase 2: runs round a hero, the coil tightens and a column of fire goes up (jump, or walk out)
##   glare    phase 2: every eye shuts but the great one, which turns white, then a straight beam (guard, change lane)
##   eight    phase 3: a burning figure of eight over all the floor (jump the head); it leaves the snake dizzy
## Pace       phase 2 hides its lunges between other attacks, phase 3 lunges twice before it tires. The fire turns blue,
##            joint after joint from the head to the tail, at each change.
## Hits       the head whips back, white for 3 ticks, sparks; on the floor it bounces and the eyes squeeze shut.
## Defeat     The fire goes out from the tail to the head. Every joint leaves fireflies, which wind up into the sky.
const JOINTS := 44
const GAP := 24.0       # px between two joints
const GRAIN := 8.0      # px between two remembered points of the path
const LONG := 1056.0
const EYE := Color("fff3a8")
const BODY := [Color("c7361b"), Color("a8324a"), Color("3a46b8")]
const LIT := [Color("ff8a1f"), Color("ff7a3a"), Color("58b4ff")]
const FIRE := [Color("ff6a14"), Color("ff7d1e"), Color("3f8dff")]
const HOT := [Color("ffd84a"), Color("ffe27a"), Color("e2fbff")]
const COLD := [Color("2f62e8"), Color("3d7dff"), Color("7a4dff")]

func info() -> Dictionary:
	return {"kind": "boss", "title": "Boitata", "city": "porto_alegre", "seconds": 99, "intro": 165, "outro": 230}

func start() -> void:
	s.boss = {"x": 690.0, "y": 440.0, "half": 46.0, "tall": 86.0, "hp": 320 if s.players == 1 else 570, "z": 70.0}
	s.rest = 50
	s.turn = 0
	s.again = 0
	s.hz = 105.0          # height of the head
	s.neck = 1.0          # 1: the neck stands up behind the head, 0: the neck follows the path
	s.vel = Vector2.ZERO
	s.hx = 690.0          # the head, also far outside the picture
	s.side = 1.0
	s.mid = Vector2(480, 420)
	s.ang = 0.0
	s.rad = Vector2(150, 50)
	s.hit_at = -100
	s.stop = 0
	s.phase_at = -1000
	s.trail = []
	var from := _intro_far(1.0)
	for i in range(int(LONG / GRAIN) + 4, -1, -1):
		s.trail.append(_intro_path(from - i * GRAIN))

func moves() -> Dictionary:
	return {
		"lunge": {"warn": 42, "live": 28, "wide": 104, "deep": 44, "damage": 17, "guard": false, "jump": false},
		"sweep": {"warn": 44, "live": 121, "wide": 56, "deep": 300, "damage": 15, "guard": false, "jump": true},
		"embers": {"warn": 54, "live": 9, "wide": 124, "deep": 56, "damage": 14, "guard": false, "jump": false},
		"ring": {"warn": 64, "live": 10, "wide": 270, "deep": 92, "damage": 16, "guard": false, "jump": true},
		"glare": {"warn": 46, "live": 26, "wide": 860, "deep": 40, "damage": 15, "guard": true, "jump": false},
		"eight": {"warn": 46, "live": 168, "wide": 88, "deep": 44, "damage": 16, "guard": false, "jump": true},
	}

func poses() -> Array:
	return [["intro", "runs in along the far side, turns, comes back in front, rears and roars, 165 ticks"],
		["roam", "head high on an S neck, weaving, body follows its path, loop"],
		["lunge", "neck pulls back 42 ticks with the jaw opening, shoots flat 28 ticks"],
		["stun", "chin on the floor, eyes blinking, flames low, 105 ticks"],
		["out", "runs flat out of the picture, joint after joint"],
		["sweep", "lies across the street as a wall, head at the far end, waves run through it"],
		["embers", "head thrown back, throat swells, coughs three times upward, 54 ticks"],
		["ring", "runs round a hero 64 ticks, coil tightens, column of fire 10 ticks"],
		["glare", "body eyes shut, great eye swells and turns white 46 ticks, beam 26 ticks"],
		["eight", "runs a figure of eight, jaw low, 46 + 168 ticks"], ["hurt", "head whips back, 7 ticks"],
		["phase", "roars straight up, new colour runs from head to tail, 62 ticks"],
		["defeat", "falls, goes dark from tail to head, each joint becomes fireflies, 230 ticks"]]

# ---------------------------------------------------------------- the path of the head

func _intro_far(u: float) -> float:
	return -40.0 + 1700.0 * (u * (2.0 - u) * 0.6 + u * 0.4)

## Along the far side, round the left edge, back in front. d in px from the right edge.
func _intro_path(d: float) -> Vector2:
	if d < 920.0:
		return Vector2(1090.0 - d, 370.0 + 7.0 * sin(d * 0.02))
	if d < 1170.0:
		var a := PI * (d - 920.0) / 250.0
		return Vector2(170.0 - 100.0 * sin(a), 418.0 - 50.0 * cos(a))
	var e := d - 1170.0
	return Vector2(170.0 + e, 468.0 - 28.0 * Kit.ease_io(Kit.span(e, 250, 500)))

func _to(x: float, y: float) -> void:
	s.hx = x
	s.boss.x = clampf(x, -200.0, Kit.W + 200.0)
	s.boss.y = y
	var head := Vector2(x, y)
	var last: Vector2 = s.trail[-1]
	var n := 0
	while last.distance_to(head) >= GRAIN and n < 12:
		last = last.move_toward(head, GRAIN)
		s.trail.append(last)
		n += 1
	while s.trail.size() > int(LONG / GRAIN) + 4:
		s.trail.pop_front()

## The head swims toward a point: it turns and gathers speed, it never slides.
func _swim(goal: Vector2, speed: float, grip := 0.07) -> void:
	var at := Vector2(s.hx, s.boss.y)
	var want := (goal - at).limit_length(speed * 12.0) / 12.0
	var v: Vector2 = s.vel
	v = v.lerp(want, grip)
	s.vel = v
	_to(at.x + v.x, clampf(at.y + v.y, 352.0, 488.0))

func _head_to(z: float, neck: float, k := 0.12) -> void:
	s.hz = lerpf(s.hz, z, k)
	s.neck = lerpf(s.neck, neck, k)
	s.boss.z = maxf(s.hz - 34.0, 0.0)

# ---------------------------------------------------------------- behaviour

func boss_tick() -> void:
	var b: Dictionary = s.boss
	if s.stop > 0:                 # a short freeze on a hit, only when no attack is running
		s.stop -= 1
		if s.strikes.is_empty():
			b.t -= 1
			return
	var h := nearest_hero()
	var t: int = b.t
	match b.st:
		"idle":
			_head_to(105.0 + 8.0 * sin(s.t * 0.08), 1.0)
			b.dir = 1 if h.x > b.x else -1
			var side := -float(b.dir)
			if h.x + side * 230.0 < 80.0 or h.x + side * 230.0 > 880.0:
				side = -side
			var goal := Vector2(h.x + side * 210.0 + 60.0 * cos(s.t * 0.05), h.y + 44.0 * sin(s.t * 0.065))
			_swim(goal, 4.6 + s.phase * 0.5)
			if t >= s.rest and b.x > 60.0 and b.x < 900.0:
				_choose(h)
		"lunge":
			_lunge(b, t)
		"stun":
			_head_to(0.0, 0.9, 0.3)
			if t < 14:
				_to(clampf(b.x + b.dir * (14 - t) * 0.5, 60.0, 900.0), b.y)
			if t >= 105:
				_rest()
		"out":
			_head_to(24.0, 0.0)
			var pace: float = minf(6.0 + t * 0.5, 17.0)
			_to(s.hx + s.side * pace, b.y + (395.0 - b.y) * 0.04)
			b.dir = int(s.side)
			if s.hx < -LONG - 60.0 or s.hx > Kit.W + LONG + 60.0:
				_wall()
		"sweep":
			_head_to(70.0 + 420.0 * Kit.ease_in(Kit.span(t, 134, 190)), 0.35, 0.2)
			if t == 44:
				play("sweep")
			if t > 44:
				for i in s.trail.size():
					s.trail[i] += Vector2(b.dir * 6.8, 0)
				s.hx += b.dir * 6.8
				b.x = s.hx
			if t >= 194:
				s.vel = Vector2(-b.dir * 5.0, 0)
				_rest()
				s.rest += 40
		"embers":
			_head_to(150.0, 1.0, 0.1)
			_swim(Vector2(b.x, b.y), 1.0)
			if t in [16, 26, 36]:
				play("cough")
			if t == 54:
				play("fall")
			if t >= 84:
				_rest()
		"ring":
			_ring(b, t)
		"glare":
			_head_to(92.0, 1.0)
			var lane: Vector2 = s.mid
			_to(b.x, move_toward(b.y, lane.y, 3.0))
			if t == 4:
				play("charge")
			if t == 46:
				play("beam")
			if t >= 92:
				_rest()
		"eight":
			_eight(b, t)
		"phase":
			_head_to(150.0, 1.0)
			_swim(Vector2(480.0, 420.0), 2.0)
			if t >= 62:
				_rest()

func _lunge(b: Dictionary, t: int) -> void:
	var lane: Vector2 = s.mid
	if t <= 42:
		_head_to(96.0, 1.0)
		_to(b.x, move_toward(b.y, lane.y, 3.2))
		if t == 42:
			play("lunge")
		return
	_head_to(6.0, 0.6, 0.3)
	var x: float = clampf(b.x + b.dir * 13.0, 56.0, 904.0)
	_to(x, b.y)
	if t >= 70 or x == 56.0 or x == 904.0:
		s.strikes.clear()
		if s.phase == 3 and s.again == 0:
			s.again = 1
			_start_lunge(nearest_hero())
			return
		s.again = 0
		go("stun")
		play("thud")

func _start_lunge(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	go("lunge")
	b.dir = 1 if h.x > b.x else -1
	s.mid = Vector2(b.x, clampf(h.y, 366.0, 476.0))
	s.vel = Vector2.ZERO
	strike("lunge", b.x + b.dir * 46.0, s.mid.y, b.dir * 13.0)
	play("hiss")

## Outside the picture the body is laid across the street, head at the far side.
func _wall() -> void:
	var b: Dictionary = s.boss
	var x := 8.0 if s.side < 0.0 else 952.0
	b.dir = 1 if s.side < 0.0 else -1
	go("sweep")
	s.trail.clear()
	for i in range(int(LONG / GRAIN) + 3, -1, -1):
		s.trail.append(Vector2(x, 372.0 + i * GRAIN))
	_to(x, 370.0)
	s.neck = 0.0
	strike("sweep", x, 420.0, b.dir * 6.8)
	play("rumble")

func _ring(b: Dictionary, t: int) -> void:
	_head_to(20.0, 0.0)
	var mid: Vector2 = s.mid
	var rad: Vector2 = s.rad
	rad = rad.lerp(Vector2(152.0, 50.0), 0.09)
	s.rad = rad
	if t < 74:
		s.ang += 0.125 * Kit.ease_out(Kit.span(t, 0, 16)) * s.side
		var was: float = s.hx
		_to(mid.x + cos(s.ang) * rad.x, clampf(mid.y + sin(s.ang) * rad.y, 352.0, 488.0))
		if absf(s.hx - was) > 2.0:
			b.dir = 1 if s.hx > was else -1
	if t == 64:
		play("pillar")
	if t >= 92:
		s.vel = Vector2(b.dir * 5.0, 0)
		_rest()

func _eight(b: Dictionary, t: int) -> void:
	_head_to(16.0, 0.0)
	if t <= 46:
		_swim(Vector2(480.0, 420.0), 9.0, 0.12)
		var near := Vector2(480.0, 420.0) + (Vector2(s.hx, b.y) - Vector2(480.0, 420.0)).limit_length(13.0 * (46 - t))
		_to(near.x, near.y)          # the head arrives on the warned place when the danger begins, never faster than a lunge
		if t == 46:
			play("lunge")
		if t < 46:
			return
	var a := TAU * float(t - 46) / 168.0
	var goal := Vector2(480.0 + 350.0 * sin(a) * s.side, 420.0 + 54.0 * sin(a * 2.0))
	var was := Vector2(s.hx, b.y)
	_to(lerpf(was.x, goal.x, 0.5), lerpf(was.y, goal.y, 0.5))
	if absf(s.hx - was.x) > 1.0:
		b.dir = 1 if s.hx > was.x else -1
	for k in s.strikes:
		k.vx = s.hx - k.x
		k.vy = b.y - k.y
	if t == 130:
		play("lunge")
	if t >= 214:
		go("stun")
		play("thud")

func _rest() -> void:
	go("idle")
	s.rest = [52, 42, 30][s.phase - 1]

func _choose(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	var list := ["lunge", "embers", "lunge", "sweep"]
	if s.phase == 2:
		list = ["ring", "lunge", "glare", "lunge", "embers", "lunge", "sweep"]
	if s.phase == 3:
		list = ["eight", "lunge", "ring", "glare", "lunge", "sweep", "lunge", "embers"]
	var pick: String = list[int(s.turn) % list.size()]
	s.turn += 1
	b.dir = 1 if h.x > b.x else -1
	match pick:
		"lunge":
			_start_lunge(h)
		"sweep":
			go("out")
			s.side = -1.0 if b.x < 480.0 else 1.0
			play("hiss")
		"embers":
			go("embers")
			for one in s.heroes:
				if one.st != "down":
					strike("embers", one.x, one.y)
			for i in 2 + int(s.phase):
				strike("embers", clampf(h.x + (i - 1.5) * 190.0 + rand_float(-40, 40), 70.0, 890.0), rand_float(376, 466))
		"ring":
			go("ring")
			var one: Dictionary = s.heroes[rand_int(0, s.players - 1)]
			if one.st == "down":
				one = h
			var mid := Vector2(clampf(one.x, 190.0, 770.0), clampf(one.y, 404.0, 436.0))
			s.mid = mid
			var off := Vector2(b.x - mid.x, (b.y - mid.y) * 3.0)
			s.ang = off.angle()
			s.rad = Vector2(maxf(off.length(), 60.0), maxf(off.length(), 60.0) / 3.0)
			s.side = 1.0 if rand_int(0, 1) == 1 else -1.0
			strike("ring", mid.x, mid.y)
			play("rumble")
		"glare":
			go("glare")
			s.vel = Vector2.ZERO
			s.mid = Vector2(b.x, clampf(h.y, 366.0, 476.0))
			strike("glare", b.x + b.dir * 480.0, s.mid.y)
		"eight":
			go("eight")
			s.side = 1.0 if h.x > 480.0 else -1.0
			strike("eight", 480.0, 420.0)
			play("roar")

func boss_hurt(_kind: String, damage: int, _hero: Dictionary) -> int:
	if s.boss.st == "phase":           # in the sweep the head counts while it is in reach: no long wait
		return 0
	s.hit_at = s.t
	s.stop = 3                     # the head stops for 3 ticks; on the floor it is already still, and the stun keeps its length
	if s.boss.st == "stun":
		s.stop = 0
		play("crack")
		return damage * 2
	return ceili(damage * 0.5)

func phase_changed(_phase: int) -> void:
	s.strikes.clear()
	s.turn = 0
	s.again = 0
	s.phase_at = s.t
	s.vel = Vector2.ZERO
	go("phase")
	play("roar")

## A casual player hits the head when it lies there or hangs near, and otherwise waits in the middle.
func bot_goal(_p: int) -> Dictionary:
	var b: Dictionary = s.boss
	if b.st in ["stun", "idle", "embers", "glare"] and b.x > 60.0 and b.x < 900.0:
		return {"x": b.x, "y": b.y, "attack": true}
	return {"x": 480.0, "y": 425.0, "attack": false}

func make_sounds() -> Dictionary:
	return {
		"roar": Synth.mix([Synth.tone(190, 60, 0.9, 0.4, "saw", 0.1), Synth.tone(97, 41, 1.0, 0.4, "square", 0.05), Synth.hiss(0.9, 0.4, 0.7)]),
		"hiss": Synth.hiss(0.55, 0.3, 0.1),
		"lunge": Synth.mix([Synth.hiss(0.4, 0.6, 0.75), Synth.tone(420, 90, 0.3, 0.3, "saw")]),
		"thud": Synth.mix([Synth.tone(95, 34, 0.4, 0.8), Synth.hiss(0.3, 0.5, 0.85)]),
		"crack": Synth.mix([Synth.tone(760, 210, 0.12, 0.4, "square"), Synth.hiss(0.14, 0.4, 0.3)]),
		"rumble": Synth.mix([Synth.tone(48, 62, 0.9, 0.5, "triangle", 0.2), Synth.hiss(0.9, 0.4, 0.94)]),
		"sweep": Synth.after(Synth.hiss(0.9, 0.5, 0.88), Synth.hiss(0.9, 0.4, 0.8), 0.5),
		"cough": Synth.mix([Synth.tone(170, 320, 0.16, 0.4, "saw"), Synth.hiss(0.2, 0.4, 0.6)]),
		"fall": Synth.mix([Synth.tone(140, 40, 0.35, 0.6), Synth.after(Synth.hiss(0.3, 0.5, 0.6), Synth.hiss(0.4, 0.3, 0.2), 0.12)]),
		"pillar": Synth.mix([Synth.hiss(0.8, 0.6, 0.8), Synth.tone(70, 260, 0.5, 0.45, "triangle")]),
		"charge": Synth.tone(240, 1250, 0.68, 0.2, "sine", 0.3),
		"beam": Synth.mix([Synth.tone(1300, 900, 0.5, 0.22, "square"), Synth.tone(110, 80, 0.5, 0.4, "saw")]),
	}

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	draw_warnings(c)
	var b: Dictionary = s.boss
	var body := _joints(b)
	_light(c, body)
	var heroes := []
	for h in s.heroes:
		heroes.append(h)
	heroes.sort_custom(func(p, q): return p.y < q.y)
	var head_y: float = b.y
	if s.over == "" and s.t < intro_ticks():
		head_y = body[0].y
	for layer in heroes.size() + 1:
		var from: float = -9999.0 if layer == 0 else heroes[layer - 1].y
		var to: float = 9999.0 if layer == heroes.size() else heroes[layer].y
		_body(c, b, body, from, to)
		if head_y >= from and head_y < to:
			_head(c, b, body)
		for k in s.strikes:
			if k.y >= from and k.y < to:
				_strike(c, k)
		if layer < heroes.size():
			Hero.draw(c, heroes[layer], s.t)
	if b.st == "ring":
		_pillar(c, b.t, true)
	if s.over == "win":
		_fireflies(c, b, body)
	var hit_age: int = s.t - s.hit_at
	Kit.burst(c, Vector2(b.x, b.y - s.hz - 34.0), hit_age, 62.0 if b.st == "stun" else 36.0, _tone(HOT, 0), s.hit_at)

## Colour of a joint: the new one runs down the body when the phase changes.
func _tone(list: Array, i: int) -> Color:
	var n: int = s.phase - 1
	if n > 0 and s.t - s.phase_at < i * 1.3 + 6.0:
		n -= 1
	return list[n]

func _radius(i: int) -> float:
	var u := float(i) / JOINTS
	return lerpf(27.0, 6.0, u * u) - 5.0 * maxf(1.0 - i * 0.3, 0.0)

## Every joint: x, y on the floor and z = height. Joint 0 is the head.
func _joints(b: Dictionary) -> Array:
	var out := []
	var early: bool = s.t < intro_ticks()
	var far := _intro_far(Kit.span(s.t, 4, 128)) if early else 0.0
	var trail: Array = s.trail
	var n := trail.size()
	var head := Vector2(s.hx, b.y)
	var last: Vector2 = trail[-1]
	var frac := head.distance_to(last)
	var hz: float = s.hz
	var neck: float = s.neck
	var dir: float = b.dir
	var t: float = b.t
	if early:
		head = _intro_path(far)
		var up := Kit.overshoot(Kit.span(s.t, 112, 140))
		hz = lerpf(18.0, 105.0, up)
		neck = clampf(up, 0.0, 1.0)
		dir = -1.0 if far < 1045.0 else 1.0
		if s.t > 128:
			dir = -1.0
	var pull := Vector2.ZERO
	if b.st == "lunge" and t <= 46:
		pull = Vector2(-dir * 74.0, -26.0) * Kit.ease_io(Kit.span(t, 2, 34)) * (1.0 - Kit.ease_in(Kit.span(t, 39, 46)))
		pull.x += sin(t * 1.7) * 2.0 * Kit.span(t, 26, 40)
	elif b.st == "embers":
		for beat in [16, 26, 36]:
			pull += Vector2(-dir * 16.0, 24.0) * Kit.swell(Kit.span(t, beat - 8, beat + 5))
	elif b.st == "glare":
		pull = Vector2(-dir * 26.0, 8.0) * Kit.ease_io(Kit.span(t, 0, 30)) * (1.0 - Kit.ease_out(Kit.span(t, 45, 49)))
		pull += Vector2(-dir * 18.0, 0.0) * Kit.swell(Kit.span(t, 46, 80))
	elif b.st == "stun":
		pull.y = -34.0 * Kit.swell(Kit.span(t, 0, 13)) - 10.0 * Kit.swell(Kit.span(t, 13, 21))
	elif b.st == "defeat":
		pull.y = -40.0 * Kit.swell(Kit.span(t, 0, 26))
		hz *= 1.0 - Kit.ease_in(Kit.span(t, 6, 26))
	var hit: float = Kit.swell(Kit.span(float(s.t - s.hit_at), -1, 13))
	pull += Vector2(-dir * 24.0, -12.0 if b.st == "stun" else 8.0) * hit
	var step_x := lerpf(20.0, 9.0, Kit.span(hz, 0, 100))
	var alive := 0.0 if s.over == "win" else 1.0
	var squeeze := 0.0
	if b.st == "ring":
		squeeze = 0.42 * Kit.ease_in(Kit.span(t, 54, 65)) * (1.0 - Kit.ease_io(Kit.span(t, 74, 92)))
	var mid: Vector2 = s.mid
	for i in JOINTS:
		var d := i * GAP
		var p := head
		if early:
			p = _intro_path(far - d)
		elif d <= frac:
			p = head.move_toward(last, d)
		else:
			var q := (d - frac) / GRAIN
			var k := mini(int(q), n - 2)
			var near: Vector2 = trail[n - 1 - k]
			p = near.lerp(trail[n - 2 - k], q - int(q))
		var z := 0.0
		var w := neck * (1.0 - Kit.ease_io(Kit.span(i, 4, 10)))
		if i > 0 and w > 0.0:
			p = p.lerp(head + Vector2(-dir * (i * step_x + 13.0 * sin(i * 0.85) * neck), 0), w)
		z = hz * (1.0 - Kit.ease_io(Kit.span(i, 0, 9)))
		if i < 10:
			var f := (1.0 - i / 10.0) * (1.0 - i / 10.0)
			p.x += pull.x * f
			z -= pull.y * f
		var wave := sin(s.t * 0.13 - i * 0.55) * alive
		if i > 3:
			p.y += wave * 3.0
			z += maxf(wave, 0.0) * 5.0
			if b.st == "sweep":
				z += 420.0 * Kit.ease_in(Kit.span(t, 134, 190))
				p.x += sin(s.t * 0.2 - i * 0.9) * 7.0
		if squeeze > 0.0 and i < 34:
			p = mid + (p - mid) * (1.0 - squeeze)
			z += squeeze * 60.0
		out.append(Vector3(p.x, p.y, maxf(z, 0.0)))
	return out

func _at(j: Vector3, r: float) -> Vector2:
	return Vector2(j.x, j.y - j.z - r)

## How strongly a joint burns: low when tired, out when beaten.
func _heat(b: Dictionary, i: int) -> float:
	if s.over == "win":
		return 1.0 - Kit.span(b.t, 22 + (JOINTS - i) * 2.5, 34 + (JOINTS - i) * 2.5)
	if b.st == "stun":
		return lerpf(1.0, 0.45, Kit.span(b.t, 0, 16) * (1.0 - Kit.span(b.t, 88, 105)))
	if b.st == "phase":
		return 1.0 + 1.1 * Kit.swell(Kit.span(b.t, i * 1.1, i * 1.1 + 20))
	return 1.0

## How much of its fire the body behind the neck shows: all of it only while the body itself hurts: in the sweep.
func _harm(b: Dictionary) -> float:
	if b.st != "sweep":
		return 0.6
	var m: Dictionary = table().sweep
	var end: float = m.warn + m.live
	return lerpf(0.6, 1.0, Kit.span(b.t, 0, 20) * (1.0 - Kit.span(b.t, end, end + 20)))

func _light(c: CanvasItem, body: Array) -> void:
	var b: Dictionary = s.boss
	for i in range(0, JOINTS, 2):
		var j: Vector3 = body[i]
		if j.x < -90.0 or j.x > 1050.0 or j.y > 560.0:
			continue
		var heat := _heat(b, i)
		if heat <= 0.0:
			continue
		var col := _tone(FIRE, i)
		col.a = 0.13 * minf(heat, 1.4)
		c.draw_set_transform(Vector2(j.x, j.y), 0.0, Vector2(1.0, 0.3))
		c.draw_circle(Vector2.ZERO, _radius(i) * 3.1 + 5.0 * sin(s.t * 0.3 + i), col)
		c.draw_circle(Vector2.ZERO, _radius(i) * 1.15, Color(0.1, 0.02, 0.08, 0.4))
	c.draw_set_transform(Vector2.ZERO)

## A lick of fire, bent, from a broad foot to a point.
func _lick(c: CanvasItem, at: Vector2, dir: Vector2, long: float, wide: float, bend: float, col: Color) -> void:
	var n := dir.orthogonal()
	c.draw_colored_polygon(PackedVector2Array([at + n * wide, at + dir * long * 0.5 + n * (wide * 0.62 + bend * 0.4),
		at + dir * long + n * bend, at + dir * long * 0.42 - n * (wide * 0.55 - bend * 0.3), at - n * wide]), col)

func _body(c: CanvasItem, b: Dictionary, body: Array, from: float, to: float) -> void:
	var seen := []
	for i in range(JOINTS - 1, 0, -1):
		var j: Vector3 = body[i]
		if j.y >= from and j.y < to and j.x > -70.0 and j.x < 1030.0 and j.y - j.z < 600.0 and _heat(b, i) > 0.0:
			seen.append(i)
	# fire behind the skin: it licks toward the tail and up; low behind the neck while the body cannot hurt
	var harm := _harm(b)
	for i: int in seen:
		var r := _radius(i)
		var p := _at(body[i], r)
		var back := (_at(body[mini(i + 1, JOINTS - 1)], r) - p)
		if back.length() < 0.5:
			back = Vector2(1, 0)
		var heat := _heat(b, i)
		var flick := 0.75 + 0.5 * Kit.noise(i * 31 + int(s.t / 4) * 7)
		var wag := sin(s.t * 0.31 + i * 1.7)
		var dir := (back.normalized() * 0.85 + Vector2(0, -1.0)).normalized()
		var long := (r * 1.5 + 16.0) * flick * heat * (1.0 if i < 6 else harm)
		_lick(c, p + Vector2(0, -r * 0.3), dir, long * 1.45, r * 0.8, wag * 6.0, _tone(COLD, i))
		_lick(c, p + Vector2(0, -r * 0.3), dir, long * 1.12, r * 0.68, wag * 5.0, _tone(FIRE, i))
		if i % 2 == 0:
			_lick(c, p + Vector2(0, -r * 0.4), dir, long * 0.8, r * 0.42, wag * 3.0, _tone(HOT, i))
	# ink, then skin: neighbours in the same layer melt into one tube
	for i: int in seen:
		var r := _radius(i)
		var p := _at(body[i], r)
		c.draw_circle(p, r + 3.5, Kit.INK)
		if i > 1:
			c.draw_line(p, _at(body[i - 1], _radius(i - 1)), Kit.INK, r * 2.0 + 7.0)
	var white: bool = b.flash > 4
	for i: int in seen:
		var r := _radius(i)
		var p := _at(body[i], r)
		var heat := minf(_heat(b, i), 1.0)
		var skin := Color.WHITE if white and i < 9 else Color("4a3a44").lerp(_tone(BODY, i), heat)
		c.draw_circle(p, r, skin)
		if i > 1:
			c.draw_line(p, _at(body[i - 1], _radius(i - 1)), skin, r * 2.0)
	for i: int in seen:
		var r := _radius(i)
		var p := _at(body[i], r)
		var heat := minf(_heat(b, i), 1.0)
		if i > 1:
			var q := _at(body[i - 1], _radius(i - 1))
			c.draw_line(p + Vector2(0, -r * 0.62), q + Vector2(0, -r * 0.62), Color("6b5560").lerp(_tone(LIT, i), heat), r * 0.42)
			c.draw_line(p + Vector2(0, r * 0.72), q + Vector2(0, r * 0.72), Color("352733").lerp(_tone(BODY, i).darkened(0.4), heat), r * 0.36)
		if i % 3 == 0 and i < 40:
			_body_eye(c, b, p, r, i)
		elif r > 9.0:
			c.draw_line(p + Vector2(-r * 0.2, -r * 0.35), p + Vector2(r * 0.15, r * 0.4), _tone(BODY, i).darkened(0.35), 3.0)

## The eyes it has eaten: they look at the nearest hero, and all shut before the glare or when it is tired.
func _body_eye(c: CanvasItem, b: Dictionary, p: Vector2, r: float, i: int) -> void:
	var open := 1.0
	if s.t < intro_ticks():
		open = Kit.overshoot(Kit.span(s.t, 118 + i * 0.5, 130 + i * 0.5))
	elif b.st == "glare":
		open = 1.0 - Kit.span(b.t, i * 0.4, 8 + i * 0.4) * (1.0 - Kit.span(b.t, 74, 86))
	elif b.st == "stun":
		open = 0.25 + 0.25 * sin(b.t * 0.3 + i)
	elif s.over == "win":
		open = 1.3 * _heat(b, i)
	elif (s.t + i * 37) % 170 < 8:
		open = 0.0
	if open < 0.12:
		c.draw_line(p + Vector2(-r * 0.5, 0), p + Vector2(r * 0.5, 0), Kit.INK, 3.5)
		return
	c.draw_set_transform(p, 0.0, Vector2(1.0, clampf(open, 0.1, 1.2) * 0.8))
	c.draw_circle(Vector2.ZERO, r * 0.64, Kit.INK)
	c.draw_circle(Vector2.ZERO, r * 0.5, EYE)
	var h := nearest_hero()
	var look := Vector2(h.x - p.x, h.y - 100.0 - p.y).limit_length(r * 0.2)
	c.draw_circle(look, r * 0.24, Color("7a1230"))
	c.draw_set_transform(Vector2.ZERO)

func _head(c: CanvasItem, b: Dictionary, body: Array) -> void:
	var t: float = b.t
	var heat := _heat(b, 0)
	if heat <= 0.0:
		return
	var early: bool = s.t < intro_ticks()
	var dir: float = b.dir
	var jaw := 0.12 + 0.06 * sin(s.t * 0.11)
	var tilt := 0.05 * sin(s.t * 0.08)
	var eye := 1.0
	var charge := 0.0
	if early:
		var far := _intro_far(Kit.span(s.t, 4, 128))
		dir = 1.0 if far >= 1045.0 and s.t <= 128 else -1.0
		var roar := Kit.swell(Kit.span(s.t, 126, 162))
		jaw += 0.75 * roar
		tilt -= 0.4 * roar
	match b.st:
		"lunge":
			var ready := Kit.ease_io(Kit.span(t, 4, 34))
			jaw = lerpf(0.12, 0.95, ready) * (1.0 - 0.75 * Kit.span(t, 62, 70))
			tilt = -0.32 * ready * (1.0 - Kit.span(t, 40, 46)) + 0.08
			charge = ready
		"stun":
			jaw = 0.1 + 0.12 * absf(sin(t * 0.09))
			tilt = 0.06 + 0.04 * sin(t * 0.12)
			eye = 0.12 + 0.55 * maxf(sin(t * 0.38), 0.0)
		"embers":
			tilt = -0.85 * Kit.ease_io(Kit.span(t, 0, 14)) * (1.0 - Kit.ease_io(Kit.span(t, 48, 70)))
			for beat in [16, 26, 36]:
				jaw += 0.85 * Kit.swell(Kit.span(t, beat - 4, beat + 7))
			charge = 0.8
		"ring", "eight", "out":
			jaw = 0.45 + 0.1 * sin(t * 0.4)
			charge = 0.5
		"glare":
			charge = 0.3
			eye = 1.0 + 0.7 * Kit.ease_io(Kit.span(t, 4, 42)) * (1.0 - Kit.span(t, 72, 84))
		"phase":
			var up := Kit.overshoot(Kit.span(t, 4, 18)) * (1.0 - Kit.ease_io(Kit.span(t, 46, 60)))
			jaw = 0.12 + 0.85 * up
			tilt = -0.75 * up
			charge = up
		"defeat":
			eye = 1.0 - Kit.span(t, 100, 128)
			jaw = 0.4 * (1.0 - Kit.span(t, 20, 50))
	if s.t - s.hit_at < 10:
		eye = 0.1
		tilt -= 0.25 * Kit.swell(Kit.span(float(s.t - s.hit_at), -1, 10))
	var j: Vector3 = body[0]
	var at := Vector2(j.x, j.y - j.z - 27.0)
	var skin := _tone(BODY, 0)
	var lit := _tone(LIT, 0)
	if b.flash > 4:
		skin = Color.WHITE
		lit = Color.WHITE
	skin = Color("4a3a44").lerp(skin, minf(heat, 1.0))
	lit = Color("6b5560").lerp(lit, minf(heat, 1.0))
	c.draw_set_transform(at, tilt * dir, Vector2(dir * 1.12, 1.12))
	# the crown of fire, late behind the head
	for ring in 3:
		var col: Color = [_tone(COLD, 0), _tone(FIRE, 0), _tone(HOT, 0)][ring]
		for i in 6:
			var a := -2.9 + i * 0.24
			var long := (78.0 - i * 6.0 - ring * 17.0) * heat * (0.8 + 0.4 * Kit.noise(i * 13 + int(s.t / 4) * 5 + ring))
			_lick(c, Vector2(-22.0 + i * 7.0, -12.0 - i * 2.0), Vector2(cos(a), sin(a)), maxf(long, 4.0), 11.0 - ring * 3.0, 7.0 * sin(s.t * 0.27 + i), col)
	# lower jaw, turning at its hinge
	var hinge := Vector2(-16, 8)
	var low := PackedVector2Array()
	for p: Vector2 in [Vector2(-10, -8), Vector2(22, 0), Vector2(58, -3), Vector2(70, 4), Vector2(58, 13), Vector2(20, 18), Vector2(-14, 12)]:
		low.append(hinge + p.rotated(jaw))
	if jaw > 0.2:
		var glow := _tone(HOT, 0) if charge > 0.0 else Color("7a1230")
		c.draw_colored_polygon(PackedVector2Array([hinge, Vector2(52, 6), hinge + Vector2(56, 0).rotated(jaw)]), Color("5a1028").lerp(glow, charge))
	Kit.shape(c, low, skin.darkened(0.22), 4.0)
	for x in [40.0, 54.0]:
		var foot: Vector2 = hinge + Vector2(x, 0).rotated(jaw)
		Kit.shape(c, PackedVector2Array([foot + Vector2(-5, 0), foot + Vector2(1, -13).rotated(jaw), foot + Vector2(5, 0)]), Color("fff1d6"), 2.0)
	# skull: heavy brow, blunt nose
	var skull := PackedVector2Array([Vector2(-36, 14), Vector2(-40, -8), Vector2(-26, -28), Vector2(-2, -38), Vector2(20, -34), Vector2(34, -22), Vector2(58, -17), Vector2(70, -5), Vector2(66, 6), Vector2(34, 9), Vector2(0, 11)])
	Kit.shape(c, skull, skin, 4.0)
	c.draw_polyline(PackedVector2Array([Vector2(-32, -9), Vector2(-21, -23), Vector2(-1, -32), Vector2(17, -29)]), lit, 7.0)
	c.draw_line(Vector2(36, -16), Vector2(56, -12), lit, 5.0)
	c.draw_line(Vector2(-8, 6), Vector2(62, 2), skin.darkened(0.45), 3.0)
	Kit.shape(c, PackedVector2Array([Vector2(46, 5), Vector2(53, 25), Vector2(60, 4)]), Color("fff1d6"), 2.5)
	Kit.shape(c, PackedVector2Array([Vector2(26, 8), Vector2(31, 20), Vector2(37, 7)]), Color("fff1d6"), 2.5)
	c.draw_circle(Vector2(61, -7), 3.0, Kit.INK)
	for i in 3:
		c.draw_circle(Vector2(-26 + i * 9, 1 - i * 2), 5.5, Kit.INK)
		c.draw_circle(Vector2(-26 + i * 9, 1 - i * 2), 3.6, EYE if eye > 0.3 else skin.darkened(0.3))
	# the great eye
	var o := Vector2(12, -15)
	if eye < 0.2:
		c.draw_polyline(PackedVector2Array([o + Vector2(-13, -3), o + Vector2(0, 4), o + Vector2(13, -3)]), Kit.INK, 5.0)
	else:
		var white_hot := Kit.span(eye, 1.05, 1.6)
		var rr := 13.0 * maxf(eye, 0.75)
		c.draw_circle(o, rr + 3.5, Kit.INK)
		c.draw_circle(o, rr, EYE.lerp(Color.WHITE, white_hot))
		if eye < 0.75:
			c.draw_line(o + Vector2(-13, -7), o + Vector2(13, -7), skin.darkened(0.25), 11.0)
		if white_hot < 0.7:
			c.draw_line(o + Vector2(3, -8), o + Vector2(3, 8), Color("7a1230"), 6.0)
		else:
			for i in 6:
				var a: float = i * TAU / 6.0 + s.t * 0.15
				c.draw_line(o + Vector2(cos(a), sin(a)) * (rr + 6.0), o + Vector2(cos(a), sin(a)) * (rr + 20.0 + 6.0 * sin(s.t * 0.9 + i)), Color.WHITE, 3.0)
	c.draw_line(o + Vector2(-16, -17), o + Vector2(18, -9), Kit.INK, 6.0)
	c.draw_set_transform(Vector2.ZERO)
	if b.st == "stun" and s.over == "":
		for i in 5:
			var a: float = t * 0.11 + i * TAU / 5.0
			var spark := at + Vector2(cos(a) * 52.0, -62.0 + sin(a) * 13.0)
			c.draw_circle(spark, 6.5, Kit.INK)
			c.draw_circle(spark, 4.5, EYE)
	if b.st == "embers":
		for beat in [16, 26, 36]:
			var u := Kit.span(t, beat, beat + 22)
			if u > 0.0 and u < 1.0:
				_ball(c, at + Vector2(dir * (34.0 + 60.0 * u), -40.0 - 420.0 * u), 15.0, Vector2(0, 1))

func _ball(c: CanvasItem, at: Vector2, r: float, tail: Vector2) -> void:
	var wag := sin(s.t * 0.6 + at.x) * 6.0
	_lick(c, at, tail, r * 4.4, r * 1.0, wag, _tone(COLD, 0))
	_lick(c, at, tail, r * 3.4, r * 0.85, wag, _tone(FIRE, 0))
	c.draw_circle(at, r + 3.0, Kit.INK)
	c.draw_circle(at, r, _tone(FIRE, 0))
	c.draw_circle(at - tail * r * 0.25, r * 0.6, _tone(HOT, 0))

func _strike(c: CanvasItem, k: Dictionary) -> void:
	var m: Dictionary = table()[k.name]
	var live: bool = k.t > m.warn
	if k.name == "embers":
		if not live:
			var u := Kit.ease_in(Kit.span(k.t, 26, m.warn))
			if k.t > 26:
				for i in 3:
					var off := Vector2((i - 1) * 36.0, (i % 2) * 14.0 - 6.0)
					_ball(c, Vector2(k.x, k.y - 14.0) + off + Vector2(0, -(470.0 + i * 40.0) * (1.0 - u)), 13.0, Vector2(0, -1))
		else:
			var u := Kit.span(k.t, m.warn, m.warn + m.live)
			for i in 7:
				var a := -PI * (0.12 + 0.76 * i / 6.0)
				var foot := Vector2(k.x + (i - 3) * 15.0, k.y + (i % 2) * 8.0)
				_lick(c, foot, Vector2(cos(a), sin(a)), 30.0 + 76.0 * Kit.swell(0.25 + u * 0.7), 13.0, 5.0, _tone(FIRE if i % 2 == 0 else COLD, 0))
				_lick(c, foot, Vector2(cos(a), sin(a)), 14.0 + 44.0 * Kit.swell(0.25 + u * 0.7), 8.0, 3.0, _tone(HOT, 0))
	elif k.name == "glare":
		var dir: float = s.boss.dir
		var from := Vector2(s.boss.x + dir * 24.0, k.y - s.hz - 42.0)
		var end := 980.0 if dir > 0.0 else -20.0
		if not live:
			if k.t > 18:
				c.draw_line(from, Vector2(end, from.y), Color(1, 1, 0.9, 0.15 + 0.35 * Kit.span(k.t, 18, m.warn)), 2.0)
			return
		var u := Kit.span(k.t, m.warn, m.warn + m.live)
		var fat := 30.0 * Kit.ease_out(Kit.span(u, 0.0, 0.15)) * (1.0 - Kit.ease_in(Kit.span(u, 0.7, 1.0))) + 1.0
		for pass_n in 3:
			var half: float = fat * [1.0, 0.68, 0.36][pass_n]
			var up := PackedVector2Array([from])
			var down := PackedVector2Array()
			for i in range(1, 11):
				var x := lerpf(from.x, end, i / 10.0)
				var w := half * (1.0 + 0.16 * sin(i * 1.9 - s.t * 1.1)) * minf(0.45 + i * 0.3, 1.0)
				up.append(Vector2(x, from.y - w))
				down.append(Vector2(x, from.y + w))
			down.reverse()
			up.append_array(down)
			c.draw_colored_polygon(up, [_tone(COLD, 0), _tone(HOT, 0), Color.WHITE][pass_n])
		c.draw_circle(from, fat * 0.9, Color.WHITE)
	elif k.name == "sweep" and live:
		for i in 6:
			var u := fposmod(s.t * 0.05 + i * 0.17, 1.0)
			c.draw_circle(Vector2(k.x - signf(k.vx) * (30.0 + 80.0 * u), 368.0 + i * 24.0 - 34.0 * u), 3.5 * (1.0 - u) + 1.0, _tone(HOT, 0))

## The coil closes: fire stands up in the middle.
func _pillar(c: CanvasItem, t: float, _front: bool) -> void:
	if t < 62 or t > 88:
		return
	var up := Kit.ease_out(Kit.span(t, 62, 68)) * (1.0 - Kit.ease_in(Kit.span(t, 74, 88)))
	var mid: Vector2 = s.mid
	for ring in 3:
		var col: Color = [_tone(COLD, 0), _tone(FIRE, 0), _tone(HOT, 0)][ring]
		col.a = 0.8
		for i in 7:
			var x := (i - 3) * 25.0
			var long := (250.0 - absf(x) * 1.5 - ring * 62.0) * up * (0.8 + 0.35 * Kit.noise(i + int(t / 3) * 11 + ring))
			_lick(c, mid + Vector2(x, 24.0 - absf(x) * 0.12), Vector2(-x * 0.002, -1.0).normalized(), maxf(long, 3.0), 21.0 - ring * 5.0, 12.0 * sin(t * 0.5 + i), col)

func _fireflies(c: CanvasItem, b: Dictionary, body: Array) -> void:
	for i in JOINTS:
		var age: float = b.t - (24.0 + (JOINTS - i) * 2.5)
		if age <= 0.0:
			continue
		var j: Vector3 = body[i]
		var r := _radius(i)
		var from := _at(j, r)
		if age < 26.0:
			var u := age / 26.0
			c.draw_circle(from + Vector2(6.0 * u, -34.0 * u), r * (0.9 - 0.5 * u), Color(0.3, 0.26, 0.34, 0.5 * (1.0 - u)))
		for n in 3:
			var id := i * 3 + n
			var a := id * 2.4 + age * (0.028 + 0.012 * Kit.noise(id))
			var wide := 60.0 + 210.0 * Kit.noise(id + 500)
			var goal := Vector2(480.0 + cos(a) * wide * 1.5, 210.0 - 130.0 * Kit.noise(id + 900) + sin(a) * wide * 0.32 - age * 0.25)
			var p := from.lerp(goal, Kit.ease_io(Kit.span(age, 0, 95 + 50 * Kit.noise(id + 77))))
			p += Vector2(sin(age * 0.09 + id), cos(age * 0.12 + id * 2.0)) * 9.0
			var blink := 0.55 + 0.45 * sin(age * 0.21 + id * 1.9)
			c.draw_circle(p, 9.0, Color(1.0, 0.85, 0.3, 0.22 * blink))
			c.draw_circle(p, 3.2, EYE if n > 0 else Color("9dff8a"))
