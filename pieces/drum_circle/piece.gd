extends "res://kit/piece.gd"
## DRUM CIRCLE. Two drummers face to face, a phrase that grows by one beat at every answer. A party game for two.
## Punch = the hand on the tall drum. Kick = the foot on the fat drum. Jump = both hands, and the drummer flies off the skins.
## A pandeiro (a small tambourine) bounces over whoever must play: each time it touches down, a beat is due.
## It says when, never what: what to play was heard, and seen on the other body, a moment ago.
##
## Storyboard
##  0 s    the pandeiro is thrown to the left drummer. He invents two beats: the drum he strikes flares in its colour.
##  2 s    it flies to the right drummer: the same two beats, and one of his own. Then left again, with four; up to seven.
##         Right beat: the skin sinks and springs back, sparks, a clap from the crowd. Whole phrase right: the crowd leaps
##         and new people walk in. Wrong beat: the drum breaks wind, a green puff; the drummer looks away and whistles,
##         the other one bends over laughing.
##  17 s   two pandeiros: both play the whole phrase together, the crowd in the beat.
##  21 s   the winner dances on his fat drum under streamers; the loser has a foot stuck through his, and hops about.
##         A draw looks like a draw: both dance on their fat drums.
const LEAD := 46
const REST := 36
const GAPS := [33, 22, 22]
const LAST := 6           # the turn in which both play
const ENDING := 170
const KIND := 5           # ticks of tolerance to each side
const FAR := 10           # up to here the press belongs to the beat, but it is a mistake
const FLOOR := 440.0
const HOME := [226.0, 734.0]
const TALL_AT := 66.0     # drums, px in front of the drummer
const FAT_AT := 128.0
const COLOURS := [Color("ffcf3f"), Color("ff5a4f"), Color("5fe0d0")]
const BUTTONS := [16, 32, 64]
const CLOTHES := [Color("fdf3dc"), Color("e8383f"), Color("2f8fd0"), Color("f2a02c"), Color("49a35a"), Color("b557b0")]
const SKINS := [Color("6f4127"), Color("8a5230"), Color("a86b42"), Color("5a3320")]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Drum circle", "city": "salvador", "seconds": 22}

func start() -> void:
	s.turn = 0
	s.tt = 0
	s.phrase = []
	s.rival = 0
	s.over = -1          # ticks since the end began
	s.winner = 0         # -1: a draw, both dance
	s.shake = 0
	s.leap = 99          # ticks since the crowd last leapt
	s.clap = 99
	s.mood = rand_int(0, 9999)
	s.sparks = []        # {x, y, t, c, big}
	s.puffs = []
	s.crowd = []
	for i in 4:
		_join(true)
	s.men = []
	for i in 2:
		s.men.append({"slot": i, "act": -1, "at": 99, "next": 0, "good": 0, "last": 0, "shy": 0, "laugh": 0, "skin": [0.0, 0.0], "lit": [0.0, 0.0]})

func finished() -> bool:
	return s.over >= ENDING

func _join(already: bool) -> void:
	var n: int = s.crowd.size()
	if n >= 14:
		return
	var place := 480.0 + (float((n + 1) / 2) * 62.0 + 8.0) * (1.0 if n % 2 == 0 else -1.0)
	var edge := -50.0 if place < 480.0 else 1010.0
	s.crowd.append({"x": place if already else edge, "to": place, "look": rand_int(0, 999), "back": float(n % 3) * 7.0})

func _notes() -> int:
	return s.turn + 2 if s.turn < LAST else s.phrase.size()

func _when(j: int) -> int:
	var at := LEAD
	for i in j:
		at += int(GAPS[i % 3])
	return at

func _plays(i: int) -> bool:
	return s.over < 0 and (s.turn == LAST or s.turn % 2 == i)

func _open(j: int) -> bool:     # a beat that may be anything
	return j >= s.phrase.size()

func tick(inputs: Array) -> void:
	for list in [s.sparks, s.puffs]:
		for one in list:
			one.t += 1
	s.sparks = s.sparks.filter(func(one): return one.t < 20)
	s.puffs = s.puffs.filter(func(one): return one.t < 60)
	s.shake = maxi(s.shake - 1, 0)
	s.leap += 1
	s.clap += 1
	for p in s.crowd:
		p.x += clampf(p.to - p.x, -4.5, 4.5)
	for m in s.men:
		m.at += 1
		m.shy = maxi(m.shy - 1, 0)
		m.laugh = maxi(m.laugh - 1, 0)
		for k in 2:
			m.skin[k] *= 0.80
			m.lit[k] *= 0.92
	if s.over >= 0:
		_party()
		return
	s.tt += 1
	if s.tt == 4:
		play("toss")
	if s.tt == LEAD - 33 or s.tt == LEAD - 11:
		play("stick")
	for i in 2:
		var b: int = inputs[i] if i < s.players else _brain(i, 9.0, 0.10)
		_hands(i, b)
	if s.tt >= _when(_notes() - 1) + REST:
		s.turn += 1
		s.tt = 0
		for m in s.men:
			m.next = 0
			m.good = 0
		if s.turn > LAST:
			_finish()

func _hands(i: int, b: int) -> void:
	var m: Dictionary = s.men[i]
	var pressed: int = b & ~int(m.last)
	m.last = b
	var what := -1
	for k in 3:
		if pressed & int(BUTTONS[k]):
			what = k
			break
	var mine := _plays(i)
	var j: int = m.next
	if mine and j < _notes() and s.tt > _when(j) + (KIND if what < 0 else FAR):    # the beat went by
		if s.tt > _when(j) + FAR:
			if _open(j):
				s.phrase.append(rand_int(0, 2))
			m.next = j + 1
			_shame(i, 0)
			return
	if what < 0:
		return
	# the drum answers on this very tick, whoever strikes it
	m.act = what
	m.at = 0
	m.shy = 0
	if what != 1:
		m.skin[0] = 1.0
	if what != 0:
		m.skin[1] = 1.0
	if not mine or j >= _notes() or absi(int(s.tt) - _when(j)) > FAR:
		play("tap")
		return
	var off := absi(int(s.tt) - _when(j))
	m.next = j + 1
	var opened := _open(j)
	if opened:
		s.phrase.append(what)
	if off > KIND or not opened and s.phrase[j] != what:
		_shame(i, 1 if what == 1 else 0)
		return
	play(["tek", "dum", "bam"][what])
	m.good += 1
	if what != 1:
		m.lit[0] = 1.0
		_spark(i, 0, what, off <= 2)
	if what != 0:
		m.lit[1] = 1.0
		_spark(i, 1, what, off <= 2)
	s.clap = 0
	_points(i, (180 if off <= 2 else 120) / _notes())
	if what == 2:
		s.shake = 4
	if m.good == _notes():
		_points(i, 60)
		play("ole")
		s.leap = 0
		_join(false)
		_join(false)

func _points(i: int, n: int) -> void:
	if i < s.players:
		s.score[i] += n
	else:
		s.rival += n

func _drum_x(i: int, k: int) -> float:
	return HOME[i] + (1.0 if i == 0 else -1.0) * (TALL_AT if k == 0 else FAT_AT)

func _spark(i: int, k: int, c: int, exact: bool) -> void:
	s.sparks.append({"x": _drum_x(i, k), "y": FLOOR - (100.0 if k == 0 else 68.0), "t": 0, "c": c, "big": exact})

func _shame(i: int, k: int) -> void:
	var m: Dictionary = s.men[i]
	play("rude")
	m.shy = 62
	s.men[1 - i].laugh = 54
	for n in 5:
		s.puffs.append({"x": _drum_x(i, k) + rand_float(-10, 10), "y": FLOOR - 70.0, "t": -n * 3, "vx": rand_float(-0.7, 0.7), "r": rand_float(9, 17)})

func _finish() -> void:
	s.over = 0
	var a: int = s.score[0]
	var b: int = s.score[1] if s.players > 1 else s.rival
	s.winner = 0 if a > b else 1 if b > a else -1
	play("crack")
	play("ole")
	s.leap = 0
	for i in 5:
		_join(false)
	if s.winner >= 0:
		s.men[1 - s.winner].skin[1] = 1.0
	for m in s.men:
		m.shy = 0
		m.laugh = 0

func _party() -> void:
	s.over += 1
	var o: int = s.over
	if o < 140 and o % 22 == 0:
		play("dum" if o % 44 == 0 else "tek")
		s.clap = 0
	if o < 140 and o % 44 == 0:
		s.leap = 0
		for i in 2:
			if _dances(i):
				s.men[i].skin[1] = 1.0
	if o == 66 or o == 132:
		play("ole")

func _dances(i: int) -> bool:    # up on the fat drum at the end: the winner, or both after a draw
	return s.over >= 0 and (s.winner < 0 or i == s.winner)

# ---------------------------------------------------------------- the simple player

func _brain(p: int, spread: float, slips: float) -> int:
	if not _plays(p):
		return 0
	var j: int = s.men[p].next
	if j >= _notes():
		return 0
	var key: int = s.mood + s.turn * 97 + j * 13 + p * 1511
	var late := int(round((Kit.noise(key) - 0.5) * spread))
	if s.tt != _when(j) + late:
		return 0
	var what := int(Kit.noise(key + 77) * 2.99)
	if not _open(j) and Kit.noise(key + 300) > slips:
		what = s.phrase[j]
	return BUTTONS[what]

func bot(p: int) -> int:
	return _brain(p, 8.0, 0.07)

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	for back in 3:
		for p in s.crowd:
			if int(p.back / 7.0) == back:
				_person(c, p)
	for i in 2:
		_spot(c, i)
	for i in 2:
		_man(c, i)
	for i in 2:
		_pandeiro(c, i)
	for one in s.sparks:
		Kit.burst(c, Vector2(one.x, one.y), one.t, 52.0 if one.big else 34.0, COLOURS[one.c], int(one.x))
	for one in s.puffs:
		if one.t > 0:
			var u: float = one.t / 60.0
			var at := Vector2(one.x + one.vx * one.t, one.y - 70.0 * Kit.ease_out(u))
			c.draw_circle(at, one.r * (0.7 + u), Color(0.45, 0.62, 0.16, 0.65 * (1.0 - u)))
			c.draw_circle(at + Vector2(-3, -4), one.r * (0.4 + 0.6 * u), Color(0.72, 0.85, 0.35, 0.6 * (1.0 - u)))
	if s.over >= 0:
		_streamers(c)

func _spot(c: CanvasItem, i: int) -> void:   # warm light on the stones under whoever plays
	if not _plays(i):
		return
	var way := 1.0 if i == 0 else -1.0
	var a: float = 0.34 * Kit.ease_io(Kit.span(s.tt, 0, 20))
	c.draw_set_transform(Vector2(HOME[i] + 50 * way, FLOOR + 6), 0.0, Vector2(1, 0.24))
	c.draw_circle(Vector2.ZERO, 172, Color(1, 0.88, 0.45, a * 0.6))
	c.draw_circle(Vector2.ZERO, 140, Color(1, 0.93, 0.6, a))
	c.draw_set_transform(Vector2.ZERO)

func _person(c: CanvasItem, p: Dictionary) -> void:
	var look: int = p.look
	var walking: bool = absf(p.to - p.x) > 5.0
	var late := Kit.noise(look + 5) * 6.0
	var hop := 30.0 * Kit.swell(Kit.span(s.leap - late, 0, 24)) + (6.0 * absf(sin(s.t * 0.3)) if walking else 0.0)
	var clap := 1.0 - Kit.ease_out(Kit.span(s.clap - late * 0.5, 0, 14))
	var bob := 3.0 * sin(s.t * TAU / 44.0 + look)
	var feet := Vector2(p.x, 366.0 + p.back)
	Kit.shadow(c, feet, 46, hop)
	var size := 0.86 + 0.16 * Kit.noise(look)
	c.draw_set_transform(feet + Vector2(0, -hop), 0.02 * bob, Vector2(size, size))
	var cloth: Color = CLOTHES[look % 6]
	var skin: Color = SKINS[(look / 6) % 4]
	var kind := look % 3
	if kind == 0:     # a wide white skirt
		Kit.shape(c, PackedVector2Array([Vector2(-12, -72), Vector2(12, -72), Vector2(30 + bob, -6), Vector2(12, 0), Vector2(-12, 0), Vector2(-30 + bob, -6)]), Color("fdf3dc"), 2.0)
		c.draw_line(Vector2(-26 + bob, -14), Vector2(26 + bob, -14), cloth, 4)
	else:
		Kit.limb(c, Vector2(-7, -66), Vector2(-10, -4), 8, 6, Color("3c4470"), 2.0)
		Kit.limb(c, Vector2(7, -66), Vector2(10, -4), 8, 6, Color("4b5588"), 2.0)
	Kit.limb(c, Vector2(0, -72), Vector2(0, -104 - bob * 0.5), 13, 16, cloth, 2.0)
	var head := Vector2(bob * 0.6, -138 - bob)
	var up := Kit.swell(Kit.span(s.leap - late, 0, 40))
	for side in [-1.0, 1.0]:
		var rest := Vector2(side * 21, -66 + bob * 0.5)      # hands loose at the hips, so a clap is a real movement
		var hand := rest.lerp(Vector2(side * 6, -94), clap).lerp(Vector2(side * 25, -168), up)
		var elbow := Kit.joint(Vector2(side * 14, -108), hand, 24, 24, side)
		Kit.limb(c, Vector2(side * 14, -108), elbow, 6, 5, skin, 2.0)
		Kit.limb(c, elbow, hand, 5, 5, skin, 2.0)
	Kit.disc(c, head, 14, skin, 2.0)
	if kind == 0:     # head wrap
		Kit.shape(c, PackedVector2Array([head + Vector2(-16, -3), head + Vector2(-13, -18), head + Vector2(2, -24), head + Vector2(15, -16), head + Vector2(16, -3), head + Vector2(0, -8)]), cloth, 2.0)
	elif kind == 1:   # straw hat
		Kit.limb(c, head + Vector2(-19, -8), head + Vector2(19, -8), 3, 3, Color("e9c777"), 2.0)
		Kit.shape(c, PackedVector2Array([head + Vector2(-11, -10), head + Vector2(-8, -21), head + Vector2(8, -21), head + Vector2(11, -10)]), Color("e9c777"), 2.0)
	else:             # big round hair
		for a in 5:
			c.draw_circle(head + Vector2(cos(PI + a * PI / 4.0) * 13, sin(PI + a * PI / 4.0) * 11 - 3), 8, Color("2a1720"))
	c.draw_circle(head + Vector2(-4, 1), 1.8, Kit.INK)
	c.draw_circle(head + Vector2(5, 1), 1.8, Kit.INK)
	c.draw_arc(head + Vector2(0, 4), 5, 0.2, PI - 0.2, 7, Color.WHITE, 2.5)
	c.draw_set_transform(Vector2.ZERO)

## A drum: mouth at the top. sink 0..1 presses the skin down, then it springs over the rim.
func _drum(c: CanvasItem, at: Vector2, high: float, top: float, foot: float, col: Color, sink: float, lit: float, glow: Color, t: float, hole := false) -> void:
	var squash := 1.0 - 0.07 * sink
	var h := high * squash
	var belly := top * 1.08
	var body := PackedVector2Array([at + Vector2(-top, -h), at + Vector2(-belly, -h * 0.68), at + Vector2(-foot, -3), at + Vector2(-foot * 0.5, 5), at + Vector2(foot * 0.5, 5),
		at + Vector2(foot, -3), at + Vector2(belly, -h * 0.68), at + Vector2(top, -h)])
	Kit.shape(c, body, col.lerp(glow, lit * 0.35))
	c.draw_colored_polygon(PackedVector2Array([at + Vector2(top * 0.35, -h + 6), at + Vector2(top - 1, -h + 2), at + Vector2(belly - 1, -h * 0.68), at + Vector2(foot - 1, -4), at + Vector2(foot * 0.35, 2)]), col.darkened(0.28))
	c.draw_line(at + Vector2(-belly + 7, -h * 0.7), at + Vector2(-foot + 6, -10), col.lightened(0.35), 4)
	var zig := PackedVector2Array()     # the cord that holds the skin
	for i in 9:
		var u := i / 8.0
		zig.append(at + Vector2(lerpf(-top + 2, top - 2, u), -h + 12 if i % 2 == 0 else -h * 0.45))
	c.draw_polyline(zig, Color("fbe9cf"), 2.5)
	c.draw_line(at + Vector2(-foot * 1.02, -h * 0.3), at + Vector2(foot * 1.02, -h * 0.3), Color("ffe36b"), 4)
	c.draw_set_transform(at + Vector2(0, -h), 0.0, Vector2(1, 0.3))
	c.draw_circle(Vector2.ZERO, top + 5, Kit.INK)
	c.draw_circle(Vector2.ZERO, top + 2, Color("c98442"))
	c.draw_circle(Vector2.ZERO, top - 3, Color("f3e3c0").lerp(glow, lit))
	if hole:
		c.draw_circle(Vector2.ZERO, top * 0.68, Kit.INK)
	c.draw_set_transform(Vector2.ZERO)
	if sink > 0.04 and not hole:   # rings run over the skin
		var wave := sin(t * 1.5) * sink
		c.draw_set_transform(at + Vector2(0, -h + 6.0 * sink), 0.0, Vector2(1, 0.3 + 0.12 * wave))
		c.draw_circle(Vector2.ZERO, top * 0.72, Color("c9a877").lerp(glow, 0.5 * lit))
		c.draw_arc(Vector2.ZERO, top * (0.9 - 0.55 * sink), 0, TAU, 20, Color(1, 1, 1, 0.8 * sink), 4)
		c.draw_set_transform(Vector2.ZERO)

func _man(c: CanvasItem, i: int) -> void:
	var m: Dictionary = s.men[i]
	var way := 1.0 if i == 0 else -1.0
	var x: float = HOME[i]
	var at: float = m.at
	var act: int = m.act if at < 24 else -1
	var z := 0.0
	var ready := 0.0
	if _plays(i) and m.next < _notes():       # the arm goes up with the pandeiro and waits at the top
		var due: float = _when(m.next) - s.tt
		ready = Kit.ease_io(Kit.span(18.0 - due, 0, 13))
	var breath := sin(s.t * TAU / 44.0 + i) * 2.0
	var hip := Vector2(-4, 84 + breath * 0.5)
	var chest := Vector2(4 - 8 * ready, 130 + breath + 3 * ready)
	var head := Vector2(10 - 9 * ready, 160 + breath + 3 * ready)
	var ha := Vector2(40, 116 + breath).lerp(Vector2(22, 176), ready)
	var hb := Vector2(30, 104 - breath).lerp(Vector2(44, 158), ready * 0.8)
	var fa := Vector2(18, 7)
	var fb := Vector2(-22, 7)
	var back := 1.0 - Kit.ease_io(Kit.span(at, 5, 20))       # strikes at once, comes back slowly
	if act == 0:
		var k := Kit.ease_out(Kit.span(at, -1, 2)) * back
		ha = ha.lerp(Vector2(64, 104), k)
		chest = chest.lerp(Vector2(20, 124), k)
		head = head.lerp(Vector2(30, 149), k)
		hb = hb.lerp(Vector2(-22, 128), k)
	elif act == 1:
		var k := Kit.ease_out(Kit.span(at, -1, 2)) * back
		fa = fa.lerp(Vector2(116, 78), k)
		hip = hip.lerp(Vector2(22, 90), k)
		chest = chest.lerp(Vector2(-10, 126), k)
		head = head.lerp(Vector2(-18, 154), k)
		ha = ha.lerp(Vector2(24, 160), k)
		hb = hb.lerp(Vector2(-58, 134), k)
	elif act == 2:
		var k := Kit.ease_out(Kit.span(at, -1, 2)) * (1.0 - Kit.ease_io(Kit.span(at, 4, 11)))
		var fly := Kit.swell(Kit.span(at, 2, 24))
		z = 58.0 * fly
		ha = ha.lerp(Vector2(92, 82), k).lerp(Vector2(40, 200), fly * (1.0 - k))
		hb = hb.lerp(Vector2(62, 104), k).lerp(Vector2(-40, 196), fly * (1.0 - k))
		chest = chest.lerp(Vector2(34, 116), k)
		head = head.lerp(Vector2(50, 140), k)
		fa = Vector2(18, 7).lerp(Vector2(46, 36), fly)
		fb = Vector2(-22, 7).lerp(Vector2(-50, 34), fly)
	var turned := false
	if m.shy > 0 and act < 0 or m.shy > 0 and at > 10:         # who, me?
		var k := Kit.ease_io(Kit.span(62 - m.shy, 4, 14)) * Kit.span(m.shy, 0, 8)
		turned = k > 0.5
		ha = ha.lerp(Vector2(-22, 88), k)
		hb = hb.lerp(Vector2(-26, 82), k)
		chest = chest.lerp(Vector2(-7, 131), k)
		head = head.lerp(Vector2(-12, 162 + 2 * sin(s.t * 0.3)), k)
	elif m.laugh > 0 and act < 0:
		var k := Kit.ease_io(Kit.span(54 - m.laugh, 0, 10)) * Kit.span(m.laugh, 0, 8)
		var ha_ha := 4.0 * sin(s.t * 0.75)
		chest = chest.lerp(Vector2(26, 118 + ha_ha), k)
		head = head.lerp(Vector2(46, 138 + ha_ha * 1.6), k)
		ha = ha.lerp(Vector2(86, 122 + ha_ha), k)      # points at him
		hb = hb.lerp(Vector2(16, 88), k)
	var stuck := false
	var move_x := 0.0
	if s.over >= 0:
		var u := Kit.ease_io(Kit.span(s.over, 0, 22))
		var hop := absf(sin(s.over * PI / 22.0))
		if _dances(i):         # up on the fat drum
			move_x = FAT_AT * way * u
			z = 66.0 * u + 60.0 * Kit.swell(u) + 26.0 * hop * u
			var sway := sin(s.over * PI / 22.0) * 14.0
			hip.x += sway
			chest.x -= sway * 0.4
			ha = Vector2(38 + sway * 0.5, 196)
			hb = Vector2(-36 + sway * 0.5, 192)
			fa = Vector2(16, 7)
			fb = Vector2(-16, 7 + 22 * maxf(sin(s.over * PI / 22.0), 0.0))
		else:                  # a foot through the skin
			stuck = s.over > 8
			fa = Vector2(18, 7).lerp(Vector2(44, 34), u)
			z = 20.0 * hop * u
			move_x = way * (sin(s.over * 0.045) * 34.0) * u
			var flap := sin(s.over * 0.5) * 24.0 * u
			hip = hip.lerp(Vector2(-8, 82), u)
			chest = chest.lerp(Vector2(-18, 126), u)
			head = head.lerp(Vector2(-18, 156), u)
			ha = ha.lerp(Vector2(40, 140 + flap), u)
			hb = hb.lerp(Vector2(-66, 140 - flap), u)
	var foot := Vector2(x + move_x, FLOOR)
	var tall := Vector2(x + TALL_AT * way, FLOOR + 2)
	var fat := Vector2(x + FAT_AT * way, FLOOR + 8)
	Kit.shadow(c, foot, 84, z)
	Kit.shadow(c, tall, 74)
	var wood: Color = Color("1f9c8d") if i == 0 else Color("d9692a")
	var on_top: bool = _dances(i)
	if on_top:
		Kit.shadow(c, fat, 116)
		_drum(c, tall, 98, 25, 17, wood, m.skin[0], m.lit[0], COLOURS[0], at)
		_drum(c, fat, 66, 44, 36, wood.darkened(0.12), m.skin[1], m.lit[1], COLOURS[1], s.over)
	_body(c, m, foot + Vector2(0, -z), way, [hip, chest, head, ha, hb, fa, fb], turned, act)
	if on_top:
		return
	var glow: Color = COLOURS[act] if act >= 0 else COLOURS[0]
	if stuck:
		var held := foot + Vector2(fa.x * way, -z - fa.y + 46)
		Kit.shadow(c, Vector2(held.x, FLOOR + 8), 110, z + 10)
		_drum(c, tall + Vector2(26 * way, 0), 98, 25, 17, wood, 0.0, 0.0, glow, at)
		_drum(c, held, 66, 44, 36, wood.darkened(0.12), 0.0, 0.0, glow, at, true)
		Kit.limb(c, foot + Vector2(fa.x * 0.8 * way, -z - fa.y - 40), held + Vector2(0, -62), 13, 12, Hero.CLOTH[i].darkened(0.35), 0.0)
		for k in 5:       # torn skin
			var a := PI * (0.1 + 0.2 * k)
			var edge := held + Vector2(cos(a) * 31, -64 + sin(a) * 9)
			Kit.shape(c, PackedVector2Array([edge + Vector2(-7, 0), edge + Vector2(7, 0), edge + Vector2(cos(a) * 10, -15)]), Color("f3e3c0"), 2.0)
		return
	Kit.shadow(c, fat, 116)
	_drum(c, tall, 98, 25, 17, wood, m.skin[0], m.lit[0], glow, at)
	_drum(c, fat, 66, 44, 36, wood.darkened(0.12), m.skin[1], m.lit[1], glow, at)
	if act >= 0 and at < 12:   # the hand or the shoe lies on top of the skin
		var o := foot + Vector2(0, -z)
		if act != 1:
			Kit.disc(c, o + Vector2(ha.x * way, -ha.y), 11, Hero.TRIM[i])
		if act == 2:
			Kit.disc(c, o + Vector2(hb.x * way, -hb.y), 11, Hero.TRIM[i].darkened(0.15))
		if act == 1:
			Kit.limb(c, o + Vector2(fa.x * way, -fa.y), o + Vector2((fa.x + 14) * way, -fa.y + 1), 9, 7, Hero.TRIM[i])

func _body(c: CanvasItem, m: Dictionary, foot: Vector2, way: float, points: Array, turned: bool, act: int) -> void:
	var q := []
	for p: Vector2 in points:
		q.append(Vector2(p.x, -p.y))
	var hip: Vector2 = q[0]
	var chest: Vector2 = q[1]
	var head: Vector2 = q[2]
	var i: int = m.slot
	var cloth: Color = Hero.CLOTH[i]
	var trim: Color = Hero.TRIM[i]
	var skin := Color("d9a074")
	var white := Color("f7f0e2")
	c.draw_set_transform(foot, 0.0, Vector2(way, 1))
	var parts := [[chest + Vector2(-9, 4), q[4], 35.0, -1.0, 9.0, skin.darkened(0.18)], [hip + Vector2(-7, 0), q[6], 43.0, 1.0, 13.0, white.darkened(0.25)],
		[hip + Vector2(6, 0), q[5], 43.0, 1.0, 14.0, white]]
	for part in parts:
		_two(c, part)
	Kit.limb(c, q[6], q[6] + Vector2(13, 1), 8, 6, trim.darkened(0.25))
	Kit.limb(c, q[5], q[5] + Vector2(14, 1), 8, 6, trim)
	Kit.disc(c, q[4], 10, trim.darkened(0.2))
	Kit.limb(c, hip, chest, 16, 21, cloth)
	c.draw_line(chest + Vector2(-16, 6), hip + Vector2(13, -2), trim, 5)     # the sash of the band
	c.draw_line(hip + Vector2(-15, -4), hip + Vector2(15, -4), Color("e8383f"), 6)
	Kit.limb(c, chest + (head - chest) * 0.45, head, 7, 7, skin)
	Kit.disc(c, head, 17, skin)
	var side := -1.0 if turned else 1.0
	# a small round cap, and its tassel, always a little late
	Kit.shape(c, PackedVector2Array([head + Vector2(-18, -6), head + Vector2(-15, -19), head + Vector2(-5, -24), head + Vector2(7, -24), head + Vector2(16, -18), head + Vector2(18, -7)]), trim)
	c.draw_line(head + Vector2(-17, -8), head + Vector2(17, -9), Color("e8383f"), 4)
	var swing := sin(s.t * TAU / 44.0 - 0.9) * 6.0 + (10.0 * Kit.swell(Kit.span(m.at, 3, 22)) if act >= 0 else 0.0)
	c.draw_line(head + Vector2(0, -24), head + Vector2(-12 * side, -27 - swing), Kit.INK, 4)
	Kit.disc(c, head + Vector2(-14 * side, -26 - swing), 4, Color("e8383f"), 2.0)
	for x in [3.0, 12.0]:
		c.draw_circle(head + Vector2(x * side, 0), 4.0, Color.WHITE)
		c.draw_circle(head + Vector2((x + 1.0) * side, -2.0 if turned else 1.0), 2.0, Kit.INK)
	if turned:       # whistles, looking at the sky
		c.draw_circle(head + Vector2(-13, 9), 4, Kit.INK)
		var u := fposmod(s.t / 30.0, 1.0)
		var note := head + Vector2(-24 - 20 * u, -4 - 32 * u)
		c.draw_line(note, note + Vector2(0, -13), Color(1, 1, 1, 1.0 - u), 3)
		c.draw_circle(note + Vector2(-3, 0), 4, Color(1, 1, 1, 1.0 - u))
	elif m.laugh > 8 or _dances(i):
		c.draw_colored_polygon(PackedVector2Array([head + Vector2(1, 5), head + Vector2(15, 4), head + Vector2(12, 13), head + Vector2(5, 14)]), Kit.INK)
	elif s.over >= 0:
		c.draw_circle(head + Vector2(8, 10), 4.5, Kit.INK)
	else:
		c.draw_arc(head + Vector2(8, 5), 5, 0.2, PI - 0.2, 7, Kit.INK, 2.5)
	_two(c, [chest + Vector2(7, 4), q[3], 35.0, -1.0, 10.0, skin])
	Kit.disc(c, q[3], 11, trim)
	c.draw_set_transform(Vector2.ZERO)

func _two(c: CanvasItem, part: Array) -> void:
	var a: Vector2 = part[0]
	var b: Vector2 = part[1]
	var thick: float = part[4]
	var mid := Kit.joint(a, b, part[2], part[2], part[3])
	Kit.limb(c, a, mid, thick, thick - 2.0, part[5])
	Kit.limb(c, mid, b, thick - 2.0, thick - 4.0, part[5])

## The pandeiro: thrown over at the start of a turn, then one bounce for each beat.
func _pandeiro(c: CanvasItem, i: int) -> void:
	if not _plays(i):
		return
	var low := 292.0
	var x := (_drum_x(i, 0) + _drum_x(i, 1)) * 0.5
	var n := _notes()
	var at := Vector2(x, low)
	var spin: float = s.tt * 0.22
	var touch := 0.0
	if s.tt <= LEAD:
		var u: float = s.tt / float(LEAD)
		var from := Vector2((_drum_x(1 - i, 0) + _drum_x(1 - i, 1)) * 0.5, low) if s.turn > 0 and s.turn < LAST else Vector2(480, 150)
		at = from.lerp(Vector2(x, low), u) + Vector2(0, -150.0 * 4.0 * u * (1.0 - u))
	else:
		for j in n:
			var t0 := _when(j)
			var gap: float = GAPS[j % 3]
			if s.tt >= t0 and (j == n - 1 or s.tt < _when(j + 1)):
				var u: float = (s.tt - t0) / gap
				if j == n - 1:
					at.y = low - 120.0 * Kit.ease_out(Kit.span(u, 0.0, 1.0))
				else:
					at.y = low - (34.0 + gap * 1.5) * 4.0 * u * (1.0 - u)
				touch = 1.0 - Kit.span(s.tt - t0, 0, 7)
	c.draw_line(Vector2(x - 26, low + 19), Vector2(x + 26, low + 19), Color(1, 0.95, 0.6, 0.35 + 0.65 * touch), 4 + 3 * touch)
	var flat := 0.62 + 0.2 * sin(spin)
	c.draw_set_transform(at, 0.25 * sin(spin * 0.7), Vector2(1.0 + 0.25 * touch, flat * (1.0 - 0.3 * touch)))
	c.draw_circle(Vector2.ZERO, 23, Kit.INK)
	c.draw_circle(Vector2.ZERO, 20, Color("e8383f"))
	c.draw_circle(Vector2.ZERO, 15, Color("fff3cf").lerp(Color("ffcf3f"), touch))
	for k in 6:
		var a := TAU * k / 6.0 + spin
		c.draw_circle(Vector2(cos(a), sin(a)) * 19, 4.5, Color("ffe36b"))
	c.draw_set_transform(Vector2.ZERO)

func _streamers(c: CanvasItem) -> void:
	for i in 34:
		var t: float = s.over - 3.0 - 20.0 * Kit.noise(i)
		if t < 0.0:
			continue
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := 480.0 + side * (470.0 - (3.0 + 8.0 * Kit.noise(i + 50)) * 34.0 * (1.0 - exp(-t * 0.04)))
		var y := 330.0 - 290.0 * (1.0 - exp(-t * 0.07)) * (0.6 + 0.4 * Kit.noise(i + 90)) + 0.011 * t * t
		var curl := PackedVector2Array()
		for k in 6:
			curl.append(Vector2(x + 7.0 * sin(k * 1.4 + t * 0.16 + i), y + k * 7.0))
		c.draw_polyline(curl, COLOURS[i % 3] if i % 4 != 3 else Color("b557b0"), 5)

func make_sounds() -> Dictionary:
	var rude := Synth.tone(118, 104, 0.05, 0.6, "square")
	for i in 7:
		rude = Synth.after(rude, Synth.tone(112.0 - i * 7.0 + (i % 2) * 16.0, 92.0 - i * 6.0, 0.065, 0.62, "saw"), 0.045 * (i + 1))
	var voices := Synth.mix([Synth.tone(330, 440, 0.3, 0.16, "saw", 0.04), Synth.tone(415, 554, 0.3, 0.14, "saw", 0.04), Synth.tone(262, 349, 0.3, 0.14, "triangle", 0.04), Synth.hiss(0.35, 0.2, 0.3)])
	return {
		"tek": Synth.mix([Synth.tone(520, 390, 0.13, 0.5, "triangle"), Synth.tone(1250, 900, 0.03, 0.3), Synth.hiss(0.03, 0.45, 0.1)]),
		"dum": Synth.mix([Synth.tone(125, 62, 0.42, 0.85), Synth.tone(250, 120, 0.06, 0.35, "triangle"), Synth.hiss(0.03, 0.25, 0.5)]),
		"bam": Synth.mix([Synth.tone(125, 58, 0.45, 0.7), Synth.tone(500, 330, 0.16, 0.4, "triangle"), Synth.hiss(0.16, 0.45, 0.2)]),
		"tap": Synth.mix([Synth.tone(240, 170, 0.07, 0.25, "triangle"), Synth.hiss(0.02, 0.15, 0.5)]),
		"stick": Synth.mix([Synth.tone(1800, 1750, 0.04, 0.22, "triangle"), Synth.hiss(0.02, 0.15, 0.1)]),
		"toss": Synth.mix([Synth.hiss(0.3, 0.13, 0.02), Synth.after(Synth.tone(3300, 3200, 0.1, 0.07), Synth.tone(3900, 3800, 0.12, 0.07), 0.08)]),
		"rude": rude,
		"ole": Synth.after(voices, Synth.mix([Synth.tone(440, 392, 0.55, 0.18, "saw", 0.03), Synth.tone(554, 494, 0.55, 0.16, "saw", 0.03), Synth.hiss(0.7, 0.3, 0.25)]), 0.2),
		"crack": Synth.mix([Synth.hiss(0.12, 0.7, 0.05), Synth.after(Synth.tone(180, 70, 0.2, 0.6), Synth.hiss(0.2, 0.35, 0.2), 0.05)]),
	}
