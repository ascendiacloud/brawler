extends "res://kit/piece.gd"
## ARM WRESTLING on a barrel, at the port of Santos, with the storm coming.
## PUNCH = heave (each press one heave), GUARD = hold, no button = breathe. The colour of the arm is the strength left.
## Storyboard
##  0.0 s  the two walk their elbows onto the barrel and clasp. A bell. Each has one arm, so there is nothing to read.
##  0.8 s  heave: the shoulder dips back for 7 ticks (the warning), then the whole body goes in, the barrel creaks and tilts.
##         Against a hold it stops dead, sparks at the fists, and the pusher pays. Against a breath the arm goes over.
##  Empty  the arm is purple, the tongue is out, steam: half a second in which anything moves him.
##  5.0 s  both arms tire: every heave weighs more, the lean pulls by itself, nobody can wait any more.
##  Slam   the fist hits the wood: 6 ticks of stillness, white flash, a new crack, and the loser turns over
##         the barrel, legs in the air, still kicking. Third slam: lightning, and the barrel bursts into staves.
##  End    the winner flexes; the loser sits with the hoop of the barrel round the neck, seeing stars.
## All three rounds are always played: 500, 500, 800, and 300 more for who came back from the edge. Two falls win the match,
## and a last fall that cannot win it pays at most 100 less than the champion has.
const READY := 48
const SLAM := 92
const ENDING := 150
const TIRED := 300
const HEAVE := 27
const MID := Vector2(480, 452)
const ZOOM := 1.32
const TOP := 82.0
const SKIN := Color("d9a074")
const HOT := Color("e2352f")
const SPENT := Color("8a3f86")
const WOOD := Color("a8642f")
const IRON := Color("5c6172")

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Arm wrestling", "city": "santos", "seconds": 28}

func start() -> void:
	s.phase = "ready"
	s.pt = 0
	s.round = 0
	s.lean = 0.0      # +1: the arm of player 1 (right) is on the wood
	s.vel = 0.0
	s.rival = 0       # points of the rival when one plays alone
	s.wins = [0, 0]
	s.edge = [false, false]
	s.loser = -1
	s.hold = 0
	s.shake = 0.0
	s.tilt = 0.0
	s.cracks = 0
	s.flash = 0
	s.sparks = 99
	s.pops = []
	s.bits = []
	s.gull = 999
	s.ai = {"wait": 20, "do": 0}
	s.men = []
	for i in 2:
		s.men.append({"wind": 1.0, "st": "breathe", "t": 0, "power": 0.0, "last": 0, "fwd": 0.0, "drop": 0.0, "flip": 0.0, "sit": 0.0, "flex": 0.0})

func points(i: int) -> int:
	if i == 1 and s.players == 1:
		return s.rival
	return s.score[i]

func tick(inputs: Array) -> void:
	for list in [s.pops, s.bits]:
		for p in list:
			p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 60)
	s.flash = maxi(s.flash - 1, 0)
	s.sparks += 1
	s.gull += 1
	s.shake *= 0.88
	if s.hold > 0:
		s.hold -= 1
		return
	s.pt += 1
	for b in s.bits:
		b.x += b.vx
		b.z += b.vz
		b.vz -= 0.5
		b.a += b.va
		if b.z < 4.0 and b.vz < 0.0:
			b.z = 4.0
			b.vz *= -0.4
			b.vx *= 0.65
			b.va *= 0.5
	var keys := [int(inputs[0]), 0]
	keys[1] = int(inputs[1]) if s.players > 1 else _rival()
	match s.phase:
		"ready":
			s.lean = lerpf(s.lean, 0.0, 0.12)
			if s.pt == READY:
				play("bell")
				_phase("fight")
		"fight":
			_fight(keys)
		"slam":
			if s.pt == 26:
				play("thud")
				s.shake = 5.0
			if s.pt >= SLAM:
				if s.round == 3:
					_phase("end")
					play("cheer")
				else:
					_phase("ready")
		"end":
			if s.pt % 44 == 10:
				play("star")
	for i in 2:
		s.men[i].last = keys[i]
		_body(i)

func _phase(to: String) -> void:
	s.phase = to
	s.pt = 0
	for m in s.men:
		m.t = 0
	if to == "ready":
		s.edge = [false, false]
		s.vel = 0.0
	if to == "ready" or to == "end":
		for m in s.men:
			m.wind = 1.0
			m.st = "breathe"

func _fight(keys: Array) -> void:
	var tired: float = maxf(s.pt - TIRED, 0.0)
	for i in 2:
		var m: Dictionary = s.men[i]
		m.t += 1
		var pressed: int = int(keys[i]) & ~int(m.last)
		match m.st:
			"heave":
				if m.t >= HEAVE:
					_to(m, "breathe" if m.wind > 0.04 else "gasp")
					if m.st == "gasp":
						play("gasp")
			"gasp":
				m.wind = minf(m.wind + 0.008, 1.0)
				if m.t >= 52:
					_to(m, "breathe")
			_:
				if pressed & Kit.PUNCH:
					m.power = 0.3 + 0.7 * m.wind
					m.wind = maxf(m.wind - 0.2, 0.0)
					_to(m, "heave")
					play("heave%d" % i)
				elif int(keys[i]) & Kit.GUARD:
					if m.st != "brace":
						_to(m, "brace")
					m.wind = maxf(m.wind - 0.0032, 0.0)
					if m.wind <= 0.0:
						_to(m, "gasp")
						play("gasp")
				else:
					if m.st != "breathe":
						_to(m, "breathe")
					if m.t == 14:
						play("breath")
					if m.t > 10:
						m.wind = minf(m.wind + (0.011 if tired == 0.0 else 0.006), 1.0)
	for i in 2:
		var m: Dictionary = s.men[i]
		var o: Dictionary = s.men[1 - i]
		if m.st != "heave" or m.t < 8 or m.t > 20:
			continue
		var side := 1.0 if i == 0 else -1.0
		var give := 1.0
		if o.st == "brace":
			give = 0.1
		elif o.st == "heave":
			give = 0.6
		elif o.st == "gasp":
			give = 1.35
		if m.t == 8:
			play("creak")
			s.shake = maxf(s.shake, 2.5)
			if o.st == "brace":
				s.sparks = 0
				s.hold = 3
				m.wind = maxf(m.wind - 0.13, 0.0)
				play("stop")
		if s.lean * side < -0.6:   # with the wood at the knuckles everybody finds strength
			give *= 1.5
		s.vel += side * 0.0027 * float(m.power) * give * (1.0 + tired / 70.0)
	s.vel *= 0.87
	s.lean += s.vel
	if tired > 60.0:
		if absf(s.lean) < 0.02:
			s.lean += 0.02 if s.men[0].wind >= s.men[1].wind else -0.02
		s.lean += signf(s.lean) * (tired - 60.0) * 0.0005
	s.tilt = lerpf(s.tilt, s.vel * 2.2 + s.lean * 0.035, 0.25)
	if s.lean > 0.62:
		s.edge[1] = true
	if s.lean < -0.62:
		s.edge[0] = true
	if absf(s.lean) >= 1.0:
		_slam(0 if s.lean > 0.0 else 1)

func _to(m: Dictionary, state: String) -> void:
	m.st = state
	m.t = 0

func _slam(winner: int) -> void:
	s.lean = 1.0 if winner == 0 else -1.0
	s.vel = 0.0
	s.loser = 1 - winner
	s.round += 1
	s.wins[winner] += 1
	s.cracks += 1
	var prize: int = 800 if s.round == 3 else 500
	if s.edge[winner]:
		prize += 300
		play("coin")
	if s.wins[winner] == 1 and s.wins[1 - winner] == 2:   # the match is already lost: he stays 100 behind the champion
		prize = mini(prize, points(1 - winner) - points(winner) - 100)
	if winner == 1 and s.players == 1:
		s.rival += prize
	else:
		s.score[winner] += prize
	s.hold = 6 if s.round < 3 else 10
	s.shake = 12.0 if s.round < 3 else 20.0
	s.flash = 9 if s.round < 3 else 22
	s.gull = 0
	s.pops.append({"x": s.lean * 78.0, "t": 0, "points": prize, "back": s.edge[winner]})
	play("slam")
	_phase("slam")
	if s.round == 3:
		play("crash")
		for i in 11:
			s.bits.append({"x": -44.0 + i * 8.8, "z": rand_float(24, 60), "vx": (i - 5) * 1.1 + rand_float(-1, 1), "vz": rand_float(5, 11),
				"a": rand_float(-0.4, 0.4), "va": rand_float(-0.25, 0.25), "t": 0})

## Two falls out of three win the match; the points agree, because the last prize never passes the champion.
func champion() -> int:
	return 0 if s.wins[0] > s.wins[1] else 1

func _body(i: int) -> void:
	var m: Dictionary = s.men[i]
	var side := 1.0 if i == 0 else -1.0
	var ahead: float = s.lean * side
	var fwd := ahead * 14.0
	var drop := absf(ahead) * 8.0
	if s.phase == "fight":
		if m.st == "heave":
			fwd += -13.0 if m.t < 8 else 22.0 if m.t < 21 else 6.0
			drop += 2.0 if m.t < 8 else 13.0 if m.t < 21 else 5.0
		elif m.st == "brace":
			fwd -= 5.0
			drop += 15.0
		elif m.st == "gasp":
			fwd -= 4.0
			drop += 17.0
		else:
			fwd -= 5.0
			drop -= 5.0 * sin(m.t * 0.16)
	m.fwd = lerpf(m.fwd, fwd, 0.24)
	m.drop = lerpf(m.drop, drop, 0.24)
	var flip := 0.0
	var sit := 0.0
	var flex := 0.0
	if s.phase == "slam":
		flip = 1.0 if i == s.loser else 0.0
		flex = 1.0 if i != s.loser and s.pt > 16 else 0.0
		if flip > 0.0:
			m.flip = Kit.overshoot(Kit.span(s.pt, 0, 34))
	elif s.phase == "end":
		sit = 1.0 if i != champion() else 0.0
		flex = 1.0 - sit
	if flip == 0.0:
		m.flip = maxf(m.flip - 0.032, 0.0)
	m.sit = move_toward(m.sit, sit, 0.05)
	m.flex = move_toward(m.flex, flex, 0.06)

func finished() -> bool:
	return s.phase == "end" and s.pt >= ENDING and (s.t >= 1210 or s.pt >= 176)

# ---------------------------------------------------------------- players without hands

func _choose(i: int, luck: float) -> int:
	var m: Dictionary = s.men[i]
	var o: Dictionary = s.men[1 - i]
	if o.st == "heave" and o.t > 5 and o.t < 21 and luck > 0.28:
		return Kit.GUARD
	if m.wind < 0.3 and o.st != "gasp":
		return Kit.PUNCH if luck > 0.93 else 0
	if o.st == "gasp" or (o.st == "breathe" and o.t > 9 and luck > 0.4):
		return Kit.PUNCH
	if m.wind > 0.75 and luck > 0.6:
		return Kit.PUNCH
	return 0

func _rival() -> int:
	if s.phase != "fight":
		return 0
	s.ai.wait -= 1
	if s.ai.wait <= 0:
		s.ai.wait = rand_int(9, 17)
		s.ai.do = _choose(1, rand_float(0.0, 0.93))
		return 0
	return s.ai.do

func bot(p: int) -> int:
	if s.phase != "fight" or s.t % 9 == 0:
		return 0
	return _choose(p, Kit.noise(int(s.t / 9) * 2 + p * 531 + s.round * 77))

# ---------------------------------------------------------------- drawing: everything is in px around the foot of the barrel

func draw(c: CanvasItem) -> void:
	if s.flash > 0 and s.round == 3:
		c.draw_rect(Rect2(0, 0, 960, 540), Color(0.9, 0.88, 1.0, 0.035 * s.flash))
	_gull(c)
	var jolt: Vector2 = Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * s.shake * 0.6
	var base := MID + jolt
	c.draw_set_transform(base, 0.0, Vector2(ZOOM, ZOOM * 0.22))
	for i in 2:
		var d := 1.0 if i == 0 else -1.0
		c.draw_circle(Vector2(-d * 92, 0), 58, Color(0.08, 0.03, 0.12, 0.42))
	c.draw_circle(Vector2(0, 0), 62, Color(0.08, 0.03, 0.12, 0.5))
	var broken: bool = s.round == 3
	if not broken or s.hold > 0:
		c.draw_set_transform(base, s.tilt, Vector2(ZOOM, ZOOM))
		_barrel(c)
	c.draw_set_transform(base, 0.0, Vector2(ZOOM, ZOOM))
	var men := [_pose(0), _pose(1)]
	var order := [0, 1]
	if s.men[0].flip > 0.05 or s.men[0].sit > 0.0:
		order = [1, 0]
	for i in order:
		_legs_and_trunk(c, i, men[i])
	for i in order:
		_face(c, i, men[i])
	for i in order:
		_arm(c, i, men[i])
	var fist := _fist()
	if s.phase == "fight" and s.sparks < 18:
		Kit.burst(c, fist, s.sparks, 24, Color("ffe36b"), 3)
	for b in s.bits:
		_stave(c, b)
	for p in s.pops:
		Kit.burst(c, Vector2(p.x, -TOP), p.t, 66, Color("ffcf3f"), 11)
		var up := Kit.ease_out(Kit.span(p.t, 0, 16))
		Kit.text(c, str(p.points), Vector2(p.x * 0.4, -TOP - 96 - 26 * up), 34 if p.back else 24, Color("ffcf3f") if p.back else Color.WHITE)
	c.draw_set_transform(Vector2.ZERO)
	if s.flash > 5 and s.hold > 0:
		c.draw_circle(base + Vector2(s.lean * 78, -TOP) * ZOOM, 46, Color(1, 1, 0.94, 0.75))

func _fist() -> Vector2:
	var a: float = s.lean * 1.36
	var shiver: float = 0.0
	if s.phase == "fight":
		shiver = sin(s.t * 1.9) * (1.7 if s.men[0].st == "heave" or s.men[1].st == "heave" else 0.6)
	return Vector2(sin(a) * 76 + shiver, -TOP - 9 - cos(a) * 52)

## The points of one body, already in place: hip chest head shoulder elbow hand (the arm that fights), hand2, feet.
func _pose(i: int) -> Dictionary:
	var m: Dictionary = s.men[i]
	var d := 1.0 if i == 0 else -1.0
	var fwd: float = m.fwd
	var drop: float = m.drop
	var work: float = 1.0 if s.phase == "fight" and m.st == "heave" and m.t >= 7 else 0.35 if s.phase == "fight" and m.st == "brace" else 0.0
	var shake := Vector2(sin(s.t * 2.1 + i), cos(s.t * 2.7)) * 1.6 * work
	var fist := _fist()
	var p := {
		"hip": Vector2(-96 + fwd * 0.3, -80 + drop * 0.4), "chest": Vector2(-70 + fwd, -124 + drop) + shake,
		"head": Vector2(-56 + fwd * 1.25, -157 + drop * 1.35) + shake * 1.5,
		"foot_a": Vector2(-62, -6), "foot_b": Vector2(-134 - fwd * 0.3, -6), "hand2": Vector2(-51, -TOP + 8)}
	for key in p:
		p[key].x *= d
	p.hand = fist - Vector2(d * 6, 0)
	p.elbow = Vector2(-d * 27, -TOP - 7)
	if s.lean * d > 0.0:
		p.elbow += Vector2(d * 34, -13) * absf(s.lean)
	var loose := maxf(m.flex, maxf(m.sit, Kit.span(m.flip, 0.25, 0.6)))
	if s.phase == "ready":
		loose = maxf(loose, 1.0 - Kit.ease_io(Kit.span(s.pt, 12, 40)))
	if m.flex > 0.0:
		var hop: float = absf(sin(s.pt * 0.12)) * 9.0 * m.flex if s.phase == "end" else 0.0
		for key in ["hip", "chest", "head"]:
			p[key] += Vector2(-d * 8 * m.flex, -hop - 4 * m.flex)
	var shoulder: Vector2 = p.chest + Vector2(d * 11, 0)
	var pump: float = sin(s.pt * 0.2) * 5.0
	var rest_elbow: Vector2 = shoulder + Vector2(d * 18, 28).lerp(Vector2(d * 32, -5), m.flex)
	var rest_hand: Vector2 = shoulder + Vector2(d * 36, 4).lerp(Vector2(d * 22, -40 + pump), m.flex)
	p.elbow = p.elbow.lerp(rest_elbow, loose)
	p.hand = p.hand.lerp(rest_hand, loose)
	p.hand2 = p.hand2.lerp(p.chest + Vector2(-d * 32, -42 - pump), m.flex)
	if m.flip > 0.0:   # the body wheels round the hip and hangs over the barrel, legs in the air
		var hip: Vector2 = p.hip
		var u: float = m.flip
		var to: Vector2 = hip.lerp(Vector2(-d * 66, -TOP - 38), clampf(u, 0.0, 1.1)) + Vector2(0, -34 * Kit.swell(u))
		if s.round == 3:
			to.y += 48.0 * Kit.ease_in(Kit.span(s.pt, 14, 40)) if s.phase == "slam" else 48.0
		for key in p:
			if key in ["elbow", "hand"] and loose < 1.0:
				continue
			p[key] = to + (p[key] - hip).rotated(-d * 3.05 * u)
		var kick := sin(s.pt * 0.42) * 17.0 * Kit.span(s.pt, 26, 34) * (1.0 - 0.6 * Kit.span(s.pt, 60, 92))
		p.foot_a += Vector2(kick, absf(kick) * 0.4)
		p.foot_b += Vector2(-kick, absf(kick) * 0.3)
	if m.sit > 0.0:
		var k := Kit.ease_io(m.sit)
		var sway := sin(s.pt * 0.07) * 5.0
		var seat := {"hip": Vector2(-98, -17), "chest": Vector2(-104 + sway * 0.5, -62), "head": Vector2(-98 + sway, -94), "foot_a": Vector2(-28, -8),
			"foot_b": Vector2(-42, -4), "hand2": Vector2(-136, -8), "elbow": Vector2(-88, -36), "hand": Vector2(-70, -14)}
		for key in seat:
			var q: Vector2 = seat[key]
			p[key] = p[key].lerp(Vector2(q.x * d, q.y), k)
	return p

func _heat(m: Dictionary) -> Color:
	if s.phase != "fight" and s.phase != "slam":
		return SKIN
	var col := SKIN.lerp(HOT, Kit.ease_io(clampf(1.05 - float(m.wind), 0.0, 1.0)))
	return SPENT if m.st == "gasp" else col

func _legs_and_trunk(c: CanvasItem, i: int, p: Dictionary) -> void:
	var m: Dictionary = s.men[i]
	var d := 1.0 if i == 0 else -1.0
	var up := -1.0 if m.flip > 0.5 else 1.0
	var cloth: Color = Hero.CLOTH[i]
	var trim: Color = Hero.TRIM[i]
	var dark := cloth.darkened(0.4)
	var hip: Vector2 = p.hip
	var chest: Vector2 = p.chest
	var back: Vector2 = chest + Vector2(-d * 12, 2)
	var hand2: Vector2 = p.hand2
	var bend := Kit.joint(back, hand2, 34, 34, d if m.flex < 0.5 else -d)
	Kit.limb(c, back, bend, 11, 9, SKIN.darkened(0.2))
	Kit.limb(c, bend, hand2, 9, 7, SKIN.darkened(0.2))
	Kit.disc(c, hand2, 9, trim.darkened(0.15))
	for leg in [["foot_b", -7.0, 0.2], ["foot_a", 7.0, 0.0]]:
		var foot: Vector2 = p[leg[0]]
		var root := hip + Vector2(d * leg[1], 0)
		var knee := Kit.joint(root, foot, 43, 43, d)
		var col := dark.darkened(leg[2])
		Kit.limb(c, root, knee, 15, 12, col)
		Kit.limb(c, knee, foot, 12, 9, col)
		Kit.limb(c, foot, foot + Vector2(d * 15, 1) * up, 8, 6, trim.darkened(leg[2]))
	Kit.limb(c, hip, chest, 17, 24, cloth)
	var across: Vector2 = (chest - hip).normalized().orthogonal()   # stripes of a dock worker's shirt
	for k in 3:
		var at: Vector2 = hip.lerp(chest, 0.35 + 0.27 * k)
		var half := 17.0 + 2.2 * k
		c.draw_line(at - across * half, at + across * half, trim, 4)
	c.draw_line(hip - across * 16, hip + across * 16, Kit.INK, 7)

func _face(c: CanvasItem, i: int, p: Dictionary) -> void:
	var m: Dictionary = s.men[i]
	var d := 1.0 if i == 0 else -1.0
	var head: Vector2 = p.head
	var chest: Vector2 = p.chest
	var trim: Color = Hero.TRIM[i]
	var skin := SKIN.lerp(_heat(m), 0.6)
	var tilt: float = -d * 3.05 * m.flip * (1.0 - m.sit)
	Kit.limb(c, chest.lerp(head, 0.35), head, 9, 9, skin.darkened(0.12))
	Kit.disc(c, head, 21, skin)
	var x := Vector2(d, 0).rotated(tilt)
	var y := Vector2(0, 1).rotated(tilt)
	# head cloth, knotted behind; the ends come late
	var wave: float = sin(s.t * 0.19 + i) * 4.0 - m.fwd * 0.5
	for k in 2:
		var tail := PackedVector2Array([head - x * 18 - y * 7, head - x * 32 + y * (k * 7 - 6 + wave * 0.4), head - x * 45 + y * (k * 10 - 2 + wave)])
		c.draw_polyline(tail, Kit.INK, 9)
		c.draw_polyline(tail, trim, 5)
	var cap := PackedVector2Array()
	for k in 9:
		var a := PI + PI * k / 8.0
		cap.append(head + x * cos(a) * 22 + y * (sin(a) * 22 - 5))
	Kit.shape(c, cap, trim, 2.5)
	var st: String = m.st if s.phase == "fight" else "breathe"
	if s.phase == "slam" and i == s.loser or m.sit > 0.0:
		st = "dizzy"
	elif m.flex > 0.0:
		st = "proud"
	var eye_a := head + x * 4 + y * 1
	var eye_b := head + x * 15 + y * 1
	var mouth := head + x * 10 + y * 12
	for e: Vector2 in [eye_a, eye_b]:
		if st == "dizzy":
			c.draw_line(e - x * 4 - y * 4, e + x * 4 + y * 4, Kit.INK, 2.5)
			c.draw_line(e - x * 4 + y * 4, e + x * 4 - y * 4, Kit.INK, 2.5)
		elif st == "heave":
			c.draw_line(e - x * 4 - y * 2, e + x * 3, Kit.INK, 3)
			c.draw_line(e - x * 4 + y * 3, e + x * 3, Kit.INK, 3)
		elif st == "proud":
			c.draw_arc(e + y * 2, 4, PI, TAU, 8, Kit.INK, 3)
		else:
			var wide := 5.5 if st == "gasp" else 4.5
			c.draw_circle(e, wide + 1.2, Kit.INK)
			c.draw_circle(e, wide, Color.WHITE)
			c.draw_circle(e + x * 1.5, 2.3, Kit.INK)
	if st in ["heave", "brace"]:
		c.draw_line(eye_a - x * 6 - y * 9, eye_a + x * 5 - y * 4, Kit.INK, 4)
		c.draw_line(eye_b + x * 6 - y * 9, eye_b - x * 3 - y * 4, Kit.INK, 4)
	match st:
		"heave":   # all the teeth
			c.draw_line(mouth - x * 10, mouth + x * 8, Kit.INK, 11)
			c.draw_line(mouth - x * 8, mouth + x * 6, Color.WHITE, 7)
			for k in 3:
				c.draw_line(mouth + x * (k * 4 - 5) - y * 4, mouth + x * (k * 4 - 5) + y * 4, Kit.INK, 1.2)
		"brace":
			c.draw_line(mouth - x * 5, mouth + x * 5, Kit.INK, 3)
			Kit.disc(c, head - x * 3 + y * 10, 6, skin.lerp(HOT, 0.35), 0.0)
		"proud":
			c.draw_circle(mouth, 7, Kit.INK)
			c.draw_circle(mouth + y, 5, Color("d9485a"))
			c.draw_line(mouth - x * 6 - y * 4, mouth + x * 6 - y * 4, Color.WHITE, 4)
		_:
			var open: float = 4.0 + 2.5 * maxf(sin(m.t * 0.16), 0.0) if st == "breathe" else 7.0
			c.draw_circle(mouth, open + 1.0, Kit.INK)
			c.draw_circle(mouth, open - 1.0, Color("8c2438"))
			if st != "breathe":
				Kit.limb(c, mouth + y * 3, mouth + y * 13 + x * 3, 4, 5, Color("ff7f92"), 2.0)
	if st == "breathe" and s.phase == "fight" and m.t > 8:   # the breath can be seen: this is the moment to push
		for k in 2:
			var u := fposmod(m.t * 0.028 + k * 0.5, 1.0)
			c.draw_circle(mouth + x * (12 + 26 * u) - y * 7 * u, 3 + 7 * u, Color(1, 1, 1, 0.6 * (1.0 - u)))
	if st == "gasp":
		for k in 4:
			var u := fposmod(m.t * 0.03 + k * 0.25, 1.0)
			c.draw_circle(head + Vector2(-15 + k * 10 + sin(u * 6 + k) * 4, -22 - 36 * u), 4 + 6 * u, Color(1, 1, 1, 0.7 * (1.0 - u)))
	if s.phase == "fight" and m.wind < 0.65:
		for k in 3:
			var u := fposmod(s.t * 0.03 + k * 0.37, 1.0)
			var drop := head + Vector2(-d * (14 + 24 * u), -16 - 22 * u + 50 * u * u)
			c.draw_circle(drop, 4.2, Kit.INK)
			c.draw_circle(drop, 2.8, Color("8fe3ff"))
	if m.sit > 0.7:   # the hoop of the barrel and the stars
		c.draw_polyline(_ring(chest + Vector2(0, -6), 39, 12), Kit.INK, 11)
		c.draw_polyline(_ring(chest + Vector2(0, -6), 39, 12), IRON.lightened(0.25), 6)
		for k in 4:
			var a: float = s.t * 0.09 + TAU * k / 4.0
			_star(c, head + Vector2(cos(a) * 36, -30 + sin(a) * 9), 8.0 + 2.0 * sin(a))

func _ring(at: Vector2, rx: float, ry: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in 21:
		out.append(at + Vector2(cos(TAU * k / 20.0) * rx, sin(TAU * k / 20.0) * ry))
	return out

func _star(c: CanvasItem, at: Vector2, r: float) -> void:
	var pts := PackedVector2Array()
	for k in 10:
		var a := TAU * k / 10.0 - PI / 2
		pts.append(at + Vector2(cos(a), sin(a)) * (r if k % 2 == 0 else r * 0.45))
	Kit.shape(c, pts, Color("ffe36b"), 2.0)

func _arm(c: CanvasItem, i: int, p: Dictionary) -> void:
	var m: Dictionary = s.men[i]
	var d := 1.0 if i == 0 else -1.0
	var up := -1.0 if m.flip > 0.5 and m.sit < 0.5 else 1.0
	var col := _heat(m)
	var shoulder: Vector2 = p.chest + Vector2(d * 11 * up, 0)
	var elbow: Vector2 = p.elbow
	var hand: Vector2 = p.hand
	var tense: float = 4.0 if s.phase == "fight" and m.st == "heave" and m.t > 6 else 5.0 * m.flex
	Kit.limb(c, shoulder, elbow, 14 + tense * 0.5, 11, col)
	var bulge := shoulder.lerp(elbow, 0.5) + Vector2(0, -3 - tense)
	c.draw_circle(bulge, 9 + tense, col)
	c.draw_arc(bulge, 9 + tense, -PI * 0.9, -PI * 0.1, 10, Kit.INK, 2.5)
	Kit.limb(c, elbow, hand, 12 + tense * 0.4, 9, col)
	if tense > 2.0 and m.flex == 0.0:   # veins
		c.draw_polyline(PackedVector2Array([elbow.lerp(hand, 0.15), elbow.lerp(hand, 0.4) + Vector2(4, 0), elbow.lerp(hand, 0.6) + Vector2(-3, 0), elbow.lerp(hand, 0.8)]), col.darkened(0.4), 2)
	var trim: Color = Hero.TRIM[i]
	Kit.limb(c, elbow.lerp(hand, 0.7), elbow.lerp(hand, 0.78), 11, 11, trim, 2.0)
	Kit.disc(c, hand, 12, col)
	for k in 3:
		var knuckle := hand + Vector2(d * (3 + k * 2), -6 + k * 5)
		c.draw_line(knuckle, knuckle + Vector2(d * 6, 1), Kit.INK, 1.8)

func _barrel(c: CanvasItem) -> void:
	var pts := PackedVector2Array()
	for k in 9:
		var u := k / 8.0
		pts.append(Vector2(-(44 + 11 * sin(u * PI)), -TOP + TOP * u))
	for k in 9:
		var u := 1.0 - k / 8.0
		pts.append(Vector2(44 + 11 * sin(u * PI), -TOP + TOP * u))
	Kit.shape(c, pts, WOOD, 4)
	for k in 7:   # staves, dark to the right
		var a := -0.86 + k * 0.29
		var line := PackedVector2Array()
		for j in 7:
			var u := j / 6.0
			line.append(Vector2(a * (44 + 11 * sin(u * PI)), -TOP + 4 + (TOP - 6) * u))
		c.draw_polyline(line, WOOD.lightened(0.16) if k < 3 else WOOD.darkened(0.25), 8 if k < 2 else 5)
		c.draw_polyline(line, WOOD.darkened(0.5), 1.6)
	for h: float in [0.16, 0.8]:
		var wide := 45 + 11 * sin(h * PI)
		var y := -TOP + TOP * h
		c.draw_polyline(PackedVector2Array([Vector2(-wide, y), Vector2(-wide * 0.5, y + 5), Vector2(0, y + 7), Vector2(wide * 0.5, y + 5), Vector2(wide, y)]), Kit.INK, 12)
		c.draw_polyline(PackedVector2Array([Vector2(-wide, y), Vector2(-wide * 0.5, y + 5), Vector2(0, y + 7), Vector2(wide * 0.5, y + 5), Vector2(wide, y)]), IRON, 7)
		c.draw_line(Vector2(-wide * 0.7, y + 1), Vector2(-wide * 0.3, y + 4), IRON.lightened(0.4), 2.5)
	c.draw_colored_polygon(_ring(Vector2(0, -TOP), 49, 11).slice(0, 20), Kit.INK)
	c.draw_colored_polygon(_ring(Vector2(0, -TOP - 1), 45, 8).slice(0, 20), WOOD.lightened(0.3))
	c.draw_line(Vector2(-34, -TOP - 1), Vector2(34, -TOP - 1), WOOD.darkened(0.1), 1.6)
	var hurt: int = s.cracks * 3 + (int(clampf(s.pt / 110.0, 0.0, 3.0)) if s.phase == "fight" else 0)
	for k in mini(hurt, 9):   # it opens a little more with the fight
		var a := Vector2(-34 + 68 * Kit.noise(k * 7 + 2), -TOP + 6 + 30 * Kit.noise(k * 5 + 1))
		c.draw_polyline(PackedVector2Array([a, a + Vector2(-5, 9), a + Vector2(3, 17), a + Vector2(-3, 29)]), Kit.INK, 3.5)
	for i in 2:   # chalk marks: the rounds won
		for k in int(s.wins[i]):
			var x := (-30.0 + k * 9.0) if i == 0 else (30.0 - k * 9.0)
			c.draw_line(Vector2(x, -44), Vector2(x + 3, -26), Kit.INK, 7)
			c.draw_line(Vector2(x, -44), Vector2(x + 3, -26), Hero.CLOTH[i].lightened(0.35), 4)

func _stave(c: CanvasItem, b: Dictionary) -> void:
	var at := Vector2(b.x, -b.z)
	var dir: Vector2 = Vector2(0, 34).rotated(float(b.a) + 1.4 * Kit.span(b.t, 30, 60))
	Kit.limb(c, at - dir, at + dir, 4, 5, WOOD.lightened(0.1), 2.5)

func _gull(c: CanvasItem) -> void:   # it watches from the iron bollard, and leaves at each slam
	var u: float = Kit.span(s.gull, 0, 70)
	var home := Vector2(700, 310)
	var at := home
	var flying: bool = s.gull < 150 and s.t > 1 and s.round > 0
	if flying:
		var back: float = Kit.ease_io(Kit.span(s.gull, 90, 150))
		at = home + Vector2(150, -170) * Kit.ease_out(u) * (1.0 - back)
	c.draw_set_transform(at, 0.0, Vector2(-1, 1))
	var white := Color("f4f1ea")
	c.draw_line(Vector2(-2, 0), Vector2(-3, 12), Color("ff9a3c"), 2.5)
	c.draw_line(Vector2(4, 0), Vector2(5, 12), Color("ff9a3c"), 2.5)
	Kit.limb(c, Vector2(-15, -5), Vector2(6, -8), 4, 9, white, 2.0)
	var peck: float = 3.0 * maxf(sin(s.t * 0.08), 0.0)
	Kit.disc(c, Vector2(14, -20 + peck), 7, white, 2.0)
	Kit.shape(c, PackedVector2Array([Vector2(20, -22 + peck), Vector2(31, -18 + peck), Vector2(20, -16 + peck)]), Color("ffb13c"), 1.5)
	c.draw_circle(Vector2(16, -22 + peck), 1.8, Kit.INK)
	if flying:
		var flap := sin(s.gull * 0.5) * 24.0
		Kit.shape(c, PackedVector2Array([Vector2(-8, -10), Vector2(6, -11), Vector2(-8, -20 - flap), Vector2(-30, -16 - flap)]), Color("b9bfcc"), 2.0)
	else:
		Kit.limb(c, Vector2(-16, -7), Vector2(2, -9), 2.5, 5, Color("b9bfcc"), 1.5)
	c.draw_set_transform(Vector2.ZERO)

func make_sounds() -> Dictionary:
	return {
		"bell": Synth.mix([Synth.tone(622, 620, 0.9, 0.3), Synth.tone(1567, 1560, 0.5, 0.18)]),
		"heave0": Synth.mix([Synth.tone(118, 165, 0.32, 0.4, "saw", 0.05), Synth.hiss(0.2, 0.12, 0.6)]),
		"heave1": Synth.mix([Synth.tone(92, 128, 0.34, 0.42, "saw", 0.05), Synth.hiss(0.2, 0.12, 0.6)]),
		"creak": Synth.mix([Synth.tone(310, 420, 0.16, 0.12, "square", 0.02), Synth.after(Synth.hiss(0.02, 0.2, 0.1), Synth.tone(460, 350, 0.14, 0.1, "square"), 0.1)]),
		"stop": Synth.mix([Synth.tone(240, 150, 0.09, 0.5, "triangle"), Synth.hiss(0.05, 0.4, 0.3)]),
		"breath": Synth.hiss(0.34, 0.16, 0.35),
		"gasp": Synth.mix([Synth.tone(520, 210, 0.45, 0.2, "triangle", 0.03), Synth.hiss(0.5, 0.22, 0.2)]),
		"slam": Synth.mix([Synth.tone(150, 38, 0.4, 0.8), Synth.hiss(0.1, 0.6, 0.3), Synth.after(Synth.hiss(0.02, 0.1, 0.1), Synth.hiss(0.12, 0.35, 0.05), 0.07)]),
		"thud": Synth.mix([Synth.tone(95, 42, 0.22, 0.6), Synth.tone(300, 620, 0.25, 0.12)]),
		"crash": Synth.after(Synth.mix([Synth.hiss(0.6, 0.6, 0.4), Synth.tone(70, 30, 0.9, 0.6)]), Synth.hiss(1.2, 0.4, 0.94), 0.2),
		"coin": Synth.after(Synth.tone(784, 784, 0.12, 0.22, "square"), Synth.tone(1175, 1175, 0.4, 0.22, "square"), 0.09),
		"star": Synth.tone(1480, 1870, 0.18, 0.1, "triangle"),
		"cheer": Synth.mix([Synth.hiss(1.5, 0.22, 0.6), Synth.tone(392, 392, 0.3, 0.2, "square"), Synth.after(Synth.tone(494, 494, 0.25, 0.2, "square"), Synth.tone(784, 784, 0.7, 0.22, "square"), 0.2)]),
	}
