extends "res://kit/piece.gd"
## COCONUTS. Two palms of the sea front of Fortaleza, the evening wind, and nobody to pick the fruit but you.
##
## Storyboard (g is the clock of the game: it stands still during a hit-stop)
##  0-7 s    one stem at a time trembles and creaks, lets go, the palm springs back. The shadow grows where the nut will land.
##  7-14 s   the wind wakes up: petals and streaks cross the sky, the palms lean, the nuts drift with it. It turns once.
##  14-18 s  faster, closer together, a golden one now and then.
##  18-22 s  the whole crown shakes and it rains coconuts.
##  22-26 s  the mother coconut: her weight bends the palm almost over, the stem gives, the palm whips back, she lands and
##           the street jumps. Every blow opens a crack that squirts. The last one: a fountain of coconut water, a rainbow, cheer.
##
## A hit: the nut stops for 3 ticks, white and squashed on the fist, then two halves turn away with their white flesh showing and
## the water draws an arc between them, falls and splashes. A miss: a dull thud, dust, the nut hops once, rolls and the chain is lost.
## A nut on the head of somebody who only stands there: bonk.
##
## Fair by construction: start() writes the whole list of nuts, one chain per player, and each nut lands no sooner after the last one
## of its chain than a walk plus a swing needs.
const G1 := 420
const G2 := 840
const G3 := 1070
const RAIN_END := 1330
const BIG_SHOW := 1290
const BIG_SNAP := 1390
const LAST := 1620
const ENDING := 156
const SHRUG := 46           # the mother nut got away: the shrug lasts this long before the cheer
const BASE := [Vector2(142, 326), Vector2(684, 324)]
const TOP := [Vector2(178, 82), Vector2(696, 82)]
const SLOTS := [Vector2(-22, 8), Vector2(4, 16), Vector2(24, 6), Vector2(-9, 25), Vector2(17, 25), Vector2(-31, 20), Vector2(33, 19), Vector2(2, 34)]
const BUNCH := 0.8   # the shared coconut_bunch, a little smaller than the game size
const NUT_W := 35.0   # width of the shared coconut drawing, in game px
const NUT_MID := 17.5   # height of the middle of the nut above the foot of the drawing (the stem is above)
const OPEN_FOR := 5.0   # ticks that the shared coconut_open shows before the two halves fly apart
const OPEN_SIZE := 1.0
const OPEN_MID := 18.0   # height of the middle of the two halves above the foot of coconut_open
const BIG_FLOOR := Vector2(500, 424)

const SHELL := Color("7f9a0c")   # the green of the shared coconut drawings, for the halves made by code
const SHELL_DARK := Color("4f6111")
const PITH := Color("c9a07a")
const HUSK_DARK := Color("6b3a24")
const FLESH := Color("fff6e4")
const WATER := Color("d9fbff")
const GOLD := Color("ffcf3f")
const LEAF_DARK := Color("2c4a34")
const LEAF := Color("6d7f22")
const LEAF_LIT := Color("d0b52c")
const BARK := Color("9a5a34")
# angle, length, droop, how much light: from the back to the front
const BACK := [[112, 98, 0.35, 0.0], [66, 100, 0.35, 0.0], [146, 128, 0.42, 0.5], [33, 130, 0.42, 0.5], [90, 74, 0.2, 0.0]]
const SIDE := [[170, 126, 0.42, 0.7], [8, 128, 0.42, 0.7], [204, 100, 0.42, 0.2], [-24, 104, 0.42, 0.2]]
const FRONT := [[128, 74, 0.95, 1.0], [48, 72, 0.95, 1.0]]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Coconuts", "city": "fortaleza", "seconds": 28}

func start() -> void:
	s.g = 0
	s.hold = 0
	s.chain = 0
	s.wind = 0.0
	s.blow = 0.0
	s.done_at = -1
	s.palms = [{"b": 0.0, "v": 0.0, "l": 0.0}, {"b": 0.0, "v": 0.0, "l": 0.0}]
	s.splits = []
	s.lost = []
	s.pops = []
	s.big = {"st": 0, "x": 0.0, "y": BIG_FLOOR.y, "z": 0.0, "vz": 0.0, "sq": 0.0, "hit": 0, "push": 0.0, "hp": 5 if s.players == 1 else 10, "of": 5 if s.players == 1 else 10}
	var side := 1.0 if rand_int(0, 1) == 0 else -1.0
	s.gusts = [[0, side * 0.3], [G1 - 40, side], [630, -side], [G2, side * 0.8], [G3, 0.0]]
	s.drops = []
	for k in s.players:
		_plan(k)

func _gust(g: int) -> float:
	var out := 0.0
	for one in s.gusts:
		if g >= one[0]:
			out = one[1]
	return out

## The nuts of one player, from the first to the last.
func _plan(k: int) -> void:
	var x: float = s.heroes[k].x
	var land := 150 + k * 34
	var palm := k
	var run := 0
	var n := 0
	var golden := rand_int(4, 6)
	while true:
		var fall := 86
		var warn := 52
		var gap := 66
		if land > G3:
			fall = 60
			warn = 30
			gap = 20
		elif land > G2:
			fall = 66
			warn = 36
			gap = 34
		elif land > G1:
			fall = 76
			warn = 42
			gap = 48
		gap += 12 * (s.players - 1) if land <= G3 else 0
		if land <= G3:
			run += 1
			if s.players == 1 and run > 3:
				run = 0
				palm = 1 - palm
			elif s.players == 2 and run > 4 and land < G3 - 270:   # now and then one crosses over to the other palm, never into the rain
				run = 0
				palm = 1 - k
			elif s.players == 2:
				palm = k
		elif s.players == 2:   # the rain falls on his own palm
			palm = k
		var to: float = clampf(TOP[palm].x + _gust(land + gap - fall) * 112.0 + rand_float(-46, 46), 64, 896)
		if land > G3:
			to = clampf(TOP[palm].x + (40.0 if palm == 0 else -40.0) + rand_float(-62, 62), 64, 896)
		var walk := absf(to - x)   # inside 84 px he only has to turn round
		land += maxi(gap, int(walk / Hero.WALK_X) + 30 if walk > 84.0 else gap)
		if land > RAIN_END:
			break
		n += 1
		s.drops.append({"at": land - fall, "warn": warn, "fall": fall, "palm": palm, "slot": (n * 3 + k) % 8, "x": to, "y": 424.0 + rand_float(-22, 22),
			"sx": 0.0, "sy": 0.0, "gold": n % golden == golden - 1, "who": k, "n": s.drops.size(), "st": 0})
		x = to

# ---------------------------------------------------------------- one tick

func tick(inputs: Array) -> void:
	for list in [s.splits, s.lost, s.pops]:
		for one in list:
			one.t += 1
	s.splits = s.splits.filter(func(p): return p.t < 74)
	s.lost = s.lost.filter(func(p): return p.t < 70)
	s.pops = s.pops.filter(func(p): return p.t < 46)
	if s.hold > 0:
		s.hold -= 1
		return
	s.g += 1
	for i in s.players:
		Hero.step(s.heroes[i], inputs[i] if s.done_at < 0 else 0)
	_air()
	if s.done_at < 0:
		_nuts()
	_mother()
	_music()
	if s.g == LAST and s.done_at < 0:
		_end(SHRUG)   # the mother nut got away: a small shrug first, then the smile
	elif s.done_at >= 0 and s.big.st != 4 and s.g == s.done_at + SHRUG:
		_end(0)

func _end(wait := 0) -> void:
	if s.done_at < 0:
		s.done_at = s.g
	if wait > 0:
		return
	play("cheer")
	for h in s.heroes:
		Hero.cheer(h)

func _shrugs() -> bool:
	return s.done_at >= 0 and s.big.st != 4 and s.g < s.done_at + SHRUG

func finished() -> bool:
	return s.done_at >= 0 and s.g >= s.done_at + ENDING

func _air() -> void:
	var want := _gust(s.g)
	for one in s.gusts:
		if s.g == one[0] and absf(one[1]) > 0.5:
			play("wind")
	s.wind += (want - s.wind) * 0.03
	s.blow += s.wind * 5.0
	for i in 2:
		var p: Dictionary = s.palms[i]
		var to: float = s.wind * (17.0 + 5.0 * sin(s.g * 0.06 + i * 2.0))
		if s.g > G3 - 50 and s.g < RAIN_END - 40 and _rains(i):
			to += sin(s.g * 0.42) * 26.0
			if s.g % 22 == 0:
				play("rustle")
		if i == 1 and s.g >= BIG_SHOW and s.g < BIG_SNAP:
			to = -112.0 * Kit.ease_io(Kit.span(s.g, BIG_SHOW, BIG_SNAP - 20)) + sin(s.g * 0.9) * 5.0 * Kit.span(s.g, BIG_SNAP - 60, BIG_SNAP)
		p.v += (to - p.b) * 0.026
		p.v *= 0.93
		p.b += p.v
		p.l += (p.v - p.l) * 0.16   # the leaves feel the speed of the trunk a little later

func _rains(palm: int) -> bool:
	for d in s.drops:
		if d.palm == palm and d.at > G3 - 40:
			return true
	return false

static func _drop_u(d: Dictionary, g: float) -> float:
	return (g - d.at) / float(d.fall)

static func _drop_x(d: Dictionary, g: float) -> float:
	return lerpf(d.sx, d.x, pow(clampf(_drop_u(d, g), 0.0, 1.0), 1.5))

static func _drop_z(d: Dictionary, g: float) -> float:
	var u := maxf(_drop_u(d, g), 0.0)
	return (d.y - d.sy) * (1.0 - u * u)

func _nuts() -> void:
	for d in s.drops:
		if d.st == 2:
			continue
		if s.g == d.at - d.warn:
			play("creak")
		if s.g == d.at:
			var from: Vector2 = _crown(d.palm) + SLOTS[d.slot]
			d.sx = from.x
			d.sy = from.y
			d.st = 1
			var p: Dictionary = s.palms[d.palm]
			p.v += -2.2 if d.x > from.x else 2.2
			play("snap")
		if d.st != 1:
			continue
		var x := _drop_x(d, s.g)
		var z := _drop_z(d, s.g)
		if z <= 12.0:
			_lose(d, x)
			continue
		for h in s.heroes:
			var kind: String = Hero.touches(h, d, x, d.y, 20.0, z - 18.0, z + 18.0)
			if kind != "":
				_open(d, h, x, z, kind)
				break
			if z < 192.0 and z > 176.0 and absf(h.x - x) < 17.0 and absf(h.y - d.y) < 18.0 and h.z == 0.0 and h.st in ["idle", "walk", "guard"]:
				if Hero.hurt(h, 0, x - h.dir, false) != "":
					play("bonk")
					_lose(d, x, z)
					s.hold = 3
					break

func _open(d: Dictionary, h: Dictionary, x: float, z: float, kind: String) -> void:
	d.st = 2
	s.chain += 1
	var times := 1 + mini(int(s.chain) / 4, 4)
	var points := (100 if kind != "air" else 200) * (5 if d.gold else 1) * times
	s.score[h.slot] += points
	s.hold = 5 if d.gold else 3
	s.splits.append({"x": x, "y": d.y, "z": z, "t": -s.hold, "dir": h.dir, "gold": d.gold, "n": d.n, "up": 1.5 if kind == "air" else 1.0})
	s.pops.append({"x": x, "y": d.y - z - 26.0, "t": 0, "word": str(points), "size": 38 if d.gold else 24})
	if s.chain % 4 == 0 and s.chain <= 16:
		s.pops.append({"x": h.x, "y": h.y - 214.0, "t": -6, "word": "x%d" % times, "size": 46})
		play("chain")
	play("clop")
	if d.gold:
		play("gold")

func _lose(d: Dictionary, x: float, z := 0.0) -> void:
	d.st = 2
	s.chain = 0
	s.lost.append({"x": x, "y": d.y, "z": z, "t": 0, "dir": 1 if d.x >= d.sx else -1, "gold": d.gold, "n": d.n})
	play("thud")

func _mother() -> void:
	var b: Dictionary = s.big
	b.hit = maxi(b.hit - 1, 0)
	b.push *= 0.82
	b.sq *= 0.86
	if s.g == BIG_SHOW:
		b.st = 1
		play("strain")
	if s.g == BIG_SNAP:
		var from := _crown(1) + Vector2(0, 62)
		b.st = 2
		b.x = from.x
		b.z = b.y - from.y
		s.palms[1].v = 13.0
		play("crack")
	if b.st == 2 or b.st == 3:
		if b.z > 0.0 or b.vz > 0.0:
			b.vz -= 0.24
			b.z += b.vz
			b.x += (BIG_FLOOR.x - b.x) * 0.03
			if b.z <= 0.0:
				b.z = 0.0
				if b.st == 2:
					b.st = 3
					b.vz = 3.0
					b.sq = 0.34
					s.pops.append({"x": b.x, "y": b.y, "t": 0, "word": "", "size": 0})
					s.palms[0].v -= 5.0
					s.palms[1].v += 5.0
					play("boom")
				else:
					b.vz = 0.0
					b.sq = 0.14
					play("thud")
		if s.done_at >= 0:
			return
		for h in s.heroes:
			var kind: String = Hero.touches(h, b, b.x, b.y, 58.0, b.z, b.z + 120.0)
			if kind == "":
				continue
			b.hp -= 1 if kind == "punch" else 2
			b.hit = 8
			b.push = h.dir * 13.0
			b.sq = 0.12
			s.hold = 4
			s.score[h.slot] += 200
			s.pops.append({"x": b.x - h.dir * 50.0, "y": b.y - Hero.blow(h).z, "t": 0, "word": "200", "size": 24})
			play("clop")
			play("squirt")
			if b.hp <= 0:
				b.st = 4
				s.hold = 9
				for one in s.heroes:
					s.score[one.slot] += 1000
					s.pops.append({"x": one.x, "y": one.y - 220.0, "t": 0, "word": "1000", "size": 44})
				play("burst")
				_end()
				return

## A baiao played softly: the triangle all the time, the big drum on its limping beat.
func _music() -> void:
	var beat := 8 if s.g < G2 else 7 if s.g < G3 else 6
	if s.g % beat != 0 or s.g >= BIG_SHOW and s.done_at < 0 and s.g < BIG_SNAP:
		return
	var step := (int(s.g) / beat) % 8
	play("ting" if step % 4 != 2 else "tingo")
	if step == 0 or step == 3:
		play("zabumba")
	elif step == 6:
		play("stick")

# ---------------------------------------------------------------- the simple player

func bot(p: int) -> int:
	var h: Dictionary = s.heroes[p]
	if s.done_at >= 0:
		return 0
	if h.st == "jump":
		return Kit.KICK if h.t >= 7 and h.air < 0 and s.t % 2 == 0 else 0
	var best := {}
	for d in s.drops:
		if d.who == p and d.st != 2 and s.g > d.at - d.warn and _drop_z(d, s.g + 6) > 60.0 and (best.is_empty() or d.at + d.fall < best.at + best.fall):
			best = d
	var b: Dictionary = s.big
	var x := 480.0
	var y := 424.0
	var gap := 70.0
	if not best.is_empty():
		x = best.x
		y = best.y
	elif b.st > 0:
		x = BIG_FLOOR.x
		y = b.y + 5.0
		gap = 112.0
	else:
		return 0
	var side := -1.0 if h.x < x else 1.0
	if s.players == 2 and best.is_empty():
		side = -1.0 if p == 0 else 1.0
	if x + side * gap < 40.0 or x + side * gap > 920.0:
		side = -side
	var dx := x + side * gap - float(h.x)
	var dy := y - float(h.y)
	var out := 0
	if absf(dx) > (26.0 if h.dir == -int(side) else 12.0):   # once he faces it he does not fidget
		out |= Kit.RIGHT if dx > 0.0 else Kit.LEFT
	elif h.dir != -int(side):
		out |= Kit.RIGHT if side < 0.0 else Kit.LEFT
	if absf(dy) > 20.0:
		out |= Kit.DOWN if dy > 0.0 else Kit.UP
	if best.is_empty():
		if out == 0 and (b.st == 2 and b.z < 40.0 or b.st == 3):
			out = [Kit.PUNCH, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][(int(s.g) + p * 5) % 12]
		return out
	if best.st != 1 or absf(x - h.x) > 118.0 or (x - h.x) * h.dir < 0.0:
		return out
	var slow := 8 if Kit.noise(int(best.n) * 7 + p) < 0.12 else 0   # a human hand is late now and then
	if int(best.n) % 4 == 2 and s.g < G3:
		return Kit.JUMP if _drop_z(best, s.g + 14 - slow) < 172.0 else out
	if _drop_z(best, s.g + 6 - slow) < 156.0:
		return Kit.PUNCH if s.t % 2 == 0 else 0
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	_sky(c)
	for i in 2:
		_palm(c, i)
	_petals(c)
	_shadows(c)
	var order := []
	for d in s.drops:
		if d.st == 1:
			order.append([d.y, 0, d])
	for h in s.heroes:
		order.append([h.y, 1, h])
	for p in s.splits:
		order.append([p.y + 1.0, 2, p])
	for p in s.lost:
		order.append([p.y - 1.0, 3, p])
	if s.big.st >= 2:
		order.append([s.big.y, 4, s.big])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for one in order:
		match one[1]:
			0: _falling(c, one[2])
			1:
				var h: Dictionary = one[2]
				if _shrugs() and h.z == 0.0 and h.st != "down":
					_shrug(c, h, s.t, Kit.swell(float(s.g - s.done_at) / SHRUG))
				else:
					Hero.draw(c, h, s.t)
			2: _split(c, one[2])
			3: _fallen(c, one[2])
			4: _mother_nut(c)
	if s.big.st == 4:
		_fountain(c)
	for p in s.pops:
		if p.t < 0:
			continue
		if p.size == 0:
			_dust(c, Vector2(p.x, p.y), p.t, 130.0, 11)
			continue
		var up := Kit.ease_out(Kit.span(p.t, 0, 14))
		var grow := maxf(Kit.overshoot(Kit.span(p.t, 0, 10)), 0.05)
		var at := Vector2(clampf(p.x, 50, 910), maxf(p.y - 30.0 * up, 74.0))
		c.draw_set_transform(at, 0.0, Vector2(grow, grow))
		Kit.text(c, p.word, Vector2.ZERO, p.size, Color(GOLD if p.size > 30 else Color.WHITE, 1.0 - Kit.span(p.t, 34, 46)))
		c.draw_set_transform(Vector2.ZERO)
	if s.done_at >= 0:
		for h in s.heroes:
			_drink(c, h)

## The street has two painted palms that cannot move. This lays evening sky and sea over them, soft at the edges.
func _sky(c: CanvasItem) -> void:
	var air := [[0, Color("f165b0")], [22, Color("fb6aa9")], [50, Color("fd6fa1")], [84, Color("fd739a")], [112, Color("fd7e94")], [142, Color("fd8a8b")], [152, Color("fd8f88")]]
	var low := [[136, Color("fd888c")], [166, Color("fd957f")], [189, Color("fd9191")], [191, Color("6a71b8")], [206, Color("2c78b0")], [219, Color("2586a8")], [232, Color("239a9c")], [246, Color("38a89c")]]
	for i in 2:
		var x: float = [66.0, 592.0][i]
		_patch(c, x, x + [226.0, 194.0][i], air, 16.0)
		_patch(c, [138.0, 676.0][i], [196.0, 714.0][i], low, 8.0)
		for k in 9:
			var y := 18.0 + k * 15.0 + 6.0 * Kit.noise(k + i * 20)
			var from := x + 14.0 + 90.0 * Kit.noise(k * 3 + i)
			var long := 70.0 + 70.0 * Kit.noise(k * 5 + i)
			var line := PackedVector2Array()
			for j in 7:
				line.append(Vector2(minf(from + long * j / 6.0, x + 208.0 - i * 28.0), y - j * 1.6 + 3.0 * sin(j * 1.7 + k)))
			c.draw_polyline(line, Color(0.995, 0.66, 0.46, 0.75), 3.0 + 4.0 * Kit.noise(k + 9))

func _patch(c: CanvasItem, x0: float, x1: float, rows: Array, soft: float) -> void:
	for r in rows.size() - 1:
		var a: Color = rows[r][1]
		var b: Color = rows[r + 1][1]
		var y0: float = rows[r][0]
		var y1: float = rows[r + 1][0]
		var a1 := 1.0 if r > 0 or y0 == 0.0 else 0.0
		var b1 := 1.0 if r < rows.size() - 2 else 0.0
		var xs := [x0, x0 + soft, x1 - soft, x1]
		var see := [0.0, 1.0, 1.0, 0.0]
		for k in 3:
			c.draw_polygon(PackedVector2Array([Vector2(xs[k], y0), Vector2(xs[k + 1], y0), Vector2(xs[k + 1], y1), Vector2(xs[k], y1)]),
				PackedColorArray([Color(a, see[k] * a1), Color(a, see[k + 1] * a1), Color(b, see[k + 1] * b1), Color(b, see[k] * b1)]))

func _crown(i: int) -> Vector2:
	return _trunk(i, 1.0)

func _trunk(i: int, h: float) -> Vector2:
	var b: float = s.palms[i].b
	var p: Vector2 = BASE[i].lerp(TOP[i], h)
	p.x += -7.0 * sin(h * PI) + b * h * h
	p.y += b * b * 0.0021 * h * h
	return p

func _palm(c: CanvasItem, i: int) -> void:
	var top := _crown(i)
	var tilt: float = s.palms[i].b * 0.006
	for f in BACK:
		_frond(c, i, top, f, tilt)
	# trunk: a strip that narrows, rings of old leaves, light on the left where the sun is
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var rings := PackedVector2Array()
	var lights := PackedVector2Array()
	for k in 19:
		var h := k / 18.0
		var p := _trunk(i, h)
		var w := lerpf(15.0, 8.5, h) + (7.0 * (1.0 - h * 9.0) if h < 0.11 else 0.0) + (1.6 if k % 2 == 0 else 0.0)
		left.append(p + Vector2(-w, 0))
		right.append(p + Vector2(w, 0))
		if k > 0:
			rings.append_array([p + Vector2(-w, -2), p + Vector2(0, 3), p + Vector2(0, 3), p + Vector2(w, -2)])
			lights.append_array([p + Vector2(-w + 3, 5), p + Vector2(-1, 9)])
	var back := right.duplicate()
	back.reverse()
	var all := left.duplicate()
	all.append_array(back)
	Kit.shape(c, all, BARK, 4.0)
	var mid := PackedVector2Array()
	for k in 19:
		mid.append(right[k] + Vector2(-5.0, 0))
	c.draw_polyline(mid, BARK.darkened(0.38), 8.0)
	c.draw_multiline(rings, HUSK_DARK.darkened(0.25), 3.0)
	c.draw_multiline(lights, Color("dd9350"), 3.0)
	for k in 7:   # grass at the foot
		var a := Vector2(BASE[i].x - 27 + k * 9, BASE[i].y + 1)
		c.draw_line(a, a + Vector2((k - 3) * 2.5, -9 - 7 * Kit.noise(k)), LEAF_DARK, 5.0)
		c.draw_line(a, a + Vector2((k - 3) * 2.5, -7 - 6 * Kit.noise(k)), LEAF, 2.5)
	for f in SIDE:
		_frond(c, i, top, f, tilt)
	_bunch(c, i, top)
	for f in FRONT:
		_frond(c, i, top, f, tilt)
	Kit.disc(c, top + Vector2(0, -7), 9, LEAF.darkened(0.1), 2.0)

func _frond(c: CanvasItem, i: int, root: Vector2, f: Array, tilt: float) -> void:
	var late: float = s.palms[i].l
	var wave: float = s.t * 0.055 + f[0] * 0.05 + i * 2.0
	var a: float = deg_to_rad(f[0]) - tilt + 0.035 * sin(wave)
	var dir := Vector2(cos(a), -sin(a))
	var long: float = f[1]
	var spine := PackedVector2Array()
	var drag := Vector2(-late * 7.0 + s.wind * 20.0 + 3.0 * sin(wave * 1.3), absf(late) * 1.6)
	for k in 13:
		var u := k / 12.0
		spine.append(root + dir * long * u + Vector2(0, long * f[2] * u * u) + drag * u * u)
	var ink := PackedVector2Array()
	var low := PackedVector2Array()
	var mid := PackedVector2Array()
	var high := PackedVector2Array()
	for k in range(1, 13):
		var u := k / 12.0
		var p: Vector2 = spine[k]
		var along: Vector2 = (p - spine[k - 1]).normalized()
		var size := long * (0.36 * sin(PI * (0.18 + 0.7 * u)) + 0.03 * (k % 2))
		var hang := (along * 0.8 + Vector2(-late * 0.05, 1.0)).normalized() * size
		var up := (along * 1.3 + Vector2(0, -0.6)).normalized() * size * 0.42
		ink.append_array([p, p + hang, p, p + up])
		low.append_array([p, p + hang * 0.95])
		mid.append_array([p, p + hang * 0.6])
		high.append_array([p, p + up * 0.88, p, p + hang * 0.28])
	var lit: float = f[3]
	c.draw_multiline(ink, Color("1d2430"), 8.0)
	c.draw_multiline(low, LEAF_DARK.lerp(LEAF, 0.25 + 0.3 * lit), 4.5)
	c.draw_multiline(mid, LEAF.lerp(LEAF_LIT, 0.25 * lit), 4.0)
	c.draw_multiline(high, LEAF.lerp(LEAF_LIT, 0.45 + 0.55 * lit), 3.5)
	c.draw_polyline(spine, Color("1d2430"), 6.0)
	c.draw_polyline(spine, LEAF_LIT.lerp(LEAF, 0.4 - 0.4 * lit), 2.5)

func _bunch(c: CanvasItem, i: int, top: Vector2) -> void:
	var sizes := [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
	var worries := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	var golds := [false, false, false, false, false, false, false, false]
	var shake := 0.0
	for d in s.drops:
		var since: int = s.g - d.at
		if since > 44 or since < -52 or d.palm != i:
			continue
		if since >= 0:   # a new one grows where one has gone
			sizes[d.slot] = Kit.overshoot(Kit.span(since, 14, 44))
		elif since > -d.warn:
			worries[d.slot] = Kit.span(since, -d.warn, 0)
			golds[d.slot] = d.gold
			shake = maxf(shake, minf(worries[d.slot] * 2.5, 1.0))
	# the shared bunch hangs from the crown and shakes while one of its nuts works loose
	var sway: float = sin(s.g * 1.15) * 0.16 * shake - s.palms[i].l * 0.05
	c.draw_set_transform(top + Vector2(0, -8), sway, Vector2(BUNCH, BUNCH))
	Kit.Art.put(c, "beach", "coconut_bunch", Vector2(-4, 70))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for k in 8:
		var size: float = sizes[k]
		var worry: float = worries[k]
		var gold: bool = golds[k]
		if worry <= 0.0 or size <= 0.05:
			continue
		# the one that will drop: it hangs out of the bunch on a stem that stretches
		var stem: Vector2 = top + SLOTS[k] * Vector2(0.45, 0.2) + Vector2(0, -6)
		var swing: float = sin(s.g * 1.15) * 0.42 * minf(worry * 2.5, 1.0) - s.palms[i].l * 0.05
		var arm: Vector2 = (top + SLOTS[k] - stem).rotated(swing) * (1.0 + 0.45 * worry)
		c.draw_line(stem, stem + arm, Kit.INK, 5.0)
		c.draw_line(stem, stem + arm, LEAF_LIT, 2.5)
		for side: float in [-1.0, 1.0]:   # little marks of trembling
			var m := stem + arm + Vector2(side * (19.0 + 3.0 * sin(s.g * 1.15)), 0)
			c.draw_arc(m - Vector2(side * 9.0, 0), 11.0, -0.6 if side > 0.0 else PI - 0.6, 0.6 if side > 0.0 else PI + 0.6, 5, Color.WHITE, 2.5)
		_nut(c, stem + arm, (9.5 + 4.0 * minf(worry * 3.0, 1.0)) * size, swing, gold, 0.25 + 0.25 * sin(s.g * 0.6), k)
	if i == 1 and s.big.st == 1:
		var u := Kit.ease_out(Kit.span(s.g, BIG_SHOW, BIG_SHOW + 50))
		var r := 8.0 + 34.0 * u
		var shiver := sin(s.g * 1.3) * 5.0 * Kit.span(s.g, BIG_SNAP - 50, BIG_SNAP)
		var at := top + Vector2(shiver, 20.0 + 42.0 * u)
		for k: float in [-6.0, 0.0, 6.0]:
			c.draw_line(top + Vector2(k, 0), at + Vector2(k * 0.5, -r), Kit.INK, 6.0)
			c.draw_line(top + Vector2(k, 0), at + Vector2(k * 0.5, -r), LEAF_LIT, 3.0)
		_nut(c, at, r, shiver * 0.02, true, 0.1 * sin(s.g * 0.5), 3)

## One coconut, the shared drawing (`coconut`, `coconut_cracked` or `coconut_gold`), as wide as a round nut of radius `r`
## with its ink. It turns by `turn` around the middle of the nut; the squash stays on the axes of the screen.
func _nut(c: CanvasItem, at: Vector2, r: float, turn: float, gold: bool, glow := 0.0, _n := 0, squash := 0.0, cracked := false) -> void:
	var size := (2.0 * r + 2.0 * clampf(r * 0.16, 2.0, 5.0)) / NUT_W
	var glow1 := clampf(glow, 0.0, 1.0)
	c.draw_set_transform_matrix(Transform2D(0.0, Vector2(1.0 + squash, 1.0 - squash), 0.0, at) * Transform2D(turn, Vector2.ZERO))
	Kit.Art.put(c, "beach", "coconut_gold" if gold else ("coconut_cracked" if cracked else "coconut"), Vector2(0, NUT_MID * size), Color.WHITE.lerp(Color(1.5, 1.5, 1.5), glow1), size)
	if glow1 > 0.0:   # the light of a hit or of a nut that works loose: white over the nut, as the round nut had
		c.draw_circle(Vector2.ZERO, r, Color(1.0, 1.0, 0.94, 0.62 * glow1))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _petals(c: CanvasItem) -> void:
	var power := absf(s.wind)
	for k in 12:
		var far := 0.6 + 0.8 * Kit.noise(k + 60)
		var x := fposmod(960.0 * Kit.noise(k) + s.blow * far + s.t * 0.4, 1000.0) - 20.0
		var y := 60.0 + 280.0 * Kit.noise(k + 30) + 16.0 * sin(s.t * 0.05 * far + k)
		c.draw_set_transform(Vector2(x, y), s.t * 0.07 * far + k, Vector2(1.0, 0.35 + 0.65 * absf(sin(s.t * 0.06 + k))))
		c.draw_circle(Vector2.ZERO, 5.5, Kit.INK)
		c.draw_circle(Vector2.ZERO, 4.0, Color("ff5ea8") if k % 3 > 0 else LEAF_LIT)
	c.draw_set_transform(Vector2.ZERO)
	if power < 0.45:
		return
	var way := signf(s.wind)
	for k in 5:
		var x := fposmod(1300.0 * Kit.noise(k + 80) + s.blow * 2.6, 1300.0) - 170.0
		var y := 50.0 + 52.0 * k + 20.0 * Kit.noise(k + 90)
		var line := PackedVector2Array()
		var tint := PackedColorArray()
		for j in 16:
			var u := j / 15.0
			var p := Vector2(x + way * 170.0 * u, y + 9.0 * sin(u * 4.4 + s.t * 0.04 + k))
			line.append(p)
			tint.append(Color(1, 0.97, 0.9, 0.85 * sin(PI * u * 0.94) * Kit.span(power, 0.45, 0.8)))
		c.draw_polyline_colors(line, tint, 3.0)

func _shadows(c: CanvasItem) -> void:
	for d in s.drops:
		if d.st != 1:
			continue
		var u := clampf(_drop_u(d, s.g), 0.0, 1.0)
		var at := Vector2(d.x, d.y)
		c.draw_set_transform(at, 0.0, Vector2(1.0, 0.27))
		c.draw_circle(Vector2.ZERO, 14.0 + 24.0 * u, Color(0.08, 0.03, 0.12, 0.2 + 0.4 * u))
		var ring := 38.0 + 66.0 * (1.0 - u)   # closes on the place, the moment it shuts is the moment it lands
		c.draw_arc(Vector2.ZERO, ring, 0, TAU, 28, Color(GOLD if d.gold else Color.WHITE, 0.25 + 0.55 * u), 4.0)
	c.draw_set_transform(Vector2.ZERO)
	var b: Dictionary = s.big
	if b.st == 2 or b.st == 3:
		Kit.shadow(c, Vector2(BIG_FLOOR.x if b.st == 2 else float(b.x), b.y + 4.0), 190.0 * clampf(1.2 - b.z / 380.0, 0.3, 1.0))

func _falling(c: CanvasItem, d: Dictionary) -> void:
	var u := _drop_u(d, s.g)
	var way := 1.0 if d.x >= d.sx else -1.0
	var r := lerpf(14.0, 21.0, minf(u * 1.4, 1.0))
	if u > 0.35:   # speed lines behind it
		for k: float in [-1.0, 0.0, 1.0]:
			var q: float = s.g - 2.0
			var head := Vector2(_drop_x(d, q) + k * r * 0.6, d.y - _drop_z(d, q) - r * 0.6)
			var tail := Vector2(_drop_x(d, q - 4.0) + k * r * 0.5, d.y - _drop_z(d, q - 4.0) - r * 0.6 - 10.0 * (1.0 - absf(k)))
			c.draw_line(head, tail, Color(1, 0.96, 0.85, 0.7 * u), 3.0)
	var at := Vector2(_drop_x(d, s.g), d.y - _drop_z(d, s.g))
	_nut(c, at, r, way * u * 4.2, d.gold, 0.0, d.n, -0.09 * u)
	if d.gold:
		for k in 4:
			var a: float = s.g * 0.08 + k * TAU / 4.0
			_glint(c, at + Vector2(cos(a), sin(a)) * (r + 12.0), 5.0 + 2.0 * sin(s.g * 0.3 + k))

func _glint(c: CanvasItem, at: Vector2, r: float) -> void:
	c.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -r), at + Vector2(r * 0.25, -r * 0.25), at + Vector2(r, 0), at + Vector2(r * 0.25, r * 0.25),
		at + Vector2(0, r), at + Vector2(-r * 0.25, r * 0.25), at + Vector2(-r, 0), at + Vector2(-r * 0.25, -r * 0.25)]), Color("fffbe0"))

## Height of something thrown from z with speed v, that hops once. Returns [height, on the floor since].
static func _throw(z: float, v: float, pull: float, t: float) -> Array:
	var land := (v + sqrt(v * v + 2.0 * pull * z)) / pull
	if t < land:
		return [z + v * t - 0.5 * pull * t * t, -1.0]
	var v2 := (pull * land - v) * 0.34
	var hop := 2.0 * v2 / pull
	if t < land + hop:
		var w := t - land
		return [v2 * w - 0.5 * pull * w * w, t - land]
	return [0.0, t - land]

func _split(c: CanvasItem, p: Dictionary) -> void:
	var at := Vector2(p.x, p.y - p.z)
	var n: int = p.n * 31
	if p.t < 0:   # held on the fist
		_nut(c, at + Vector2(p.dir * 5.0, 0), 21.0, p.dir * 0.4, p.gold, 0.9 if p.t < -1 else 0.35, p.n, -0.24)
		return
	var t: float = p.t
	var fade := 1.0 - Kit.span(t, 58, 73)
	if t < 16.0:
		Kit.burst(c, at, t + 1.0, 58.0 if p.gold else 44.0, GOLD if p.gold else Color("fffbe8"), n)
	var opened: bool = p.gold or t >= OPEN_FOR   # the shared drawing has no golden one: a golden nut opens straight into halves
	# the water: a sheet that tears into drops
	if t < 13.0:
		var u := (t + 1.0) / 14.0
		var sheet := PackedVector2Array()
		var under := PackedVector2Array()
		for k in 9:
			var q := k / 8.0
			var reach := 104.0 * Kit.ease_out(u) * q
			var bow: float = 50.0 * p.up * sin(q * 2.6) * Kit.ease_out(u) - 40.0 * q * u * u
			var thick := 11.0 * (1.0 - u) * sin(PI * (0.12 + 0.86 * q)) + 0.8
			sheet.append(at + Vector2(p.dir * reach, -bow - thick))
			under.append(at + Vector2(p.dir * reach, -bow + thick))
		under.reverse()
		sheet.append_array(under)
		Kit.shape(c, sheet, WATER, 2.5)
	for k in 13:
		var v := Vector2(p.dir * (0.6 + 6.6 * Kit.noise(n + k)), 1.5 + 6.5 * Kit.noise(n + k + 50)) * Vector2(1, p.up)
		if k > 9:
			v.x *= -0.5
		var fly := _throw(p.z, v.y, 0.4, t)
		if fly[1] < 0.0:
			var here := at + Vector2(v.x * t, p.z - fly[0])
			var speed := Vector2(v.x, -(v.y - 0.4 * t))
			var tail := here - speed * 1.6
			var fat := 2.2 + 3.0 * Kit.noise(n + k + 90)
			c.draw_line(here, tail, Kit.INK, fat + 3.0)
			c.draw_circle(here, fat + 1.6, Kit.INK)
			c.draw_line(here, tail, WATER, fat)
			c.draw_circle(here, fat, Color("ffffff"))
		else:
			var since: float = fly[1]
			if since < 12.0:
				var spot := Vector2(p.x + v.x * (t - since), p.y + 14.0 * (Kit.noise(n + k + 7) - 0.5))
				c.draw_set_transform(spot, 0.0, Vector2(1.0, 0.3))
				c.draw_arc(Vector2.ZERO, 3.0 + since * 1.1, 0, TAU, 12, Color(WATER, 0.9 - since / 13.0), 3.0)
				c.draw_set_transform(Vector2.ZERO)
				c.draw_line(spot, spot + Vector2(-3, -9.0 * Kit.swell(since / 12.0)), Color(WATER, 0.9 - since / 13.0), 2.5)
				c.draw_line(spot, spot + Vector2(4, -7.0 * Kit.swell(since / 12.0)), Color(WATER, 0.9 - since / 13.0), 2.5)
	var mid := Vector2.ZERO
	for k in 2:
		var v := Vector2(p.dir * (5.2 - 6.8 * k), (6.0 - 1.5 * k) * p.up)
		var fly := _throw(p.z, v.y, 0.46, t)
		var ran: float = t if fly[1] < 0.0 else t - fly[1] * 0.62
		var here := Vector2(p.x + v.x * ran, p.y + k * 5.0 - fly[0] - 7.0)
		Kit.shadow(c, Vector2(here.x, p.y + k * 5.0), 34.0 * fade, fly[0])
		var spin := (k * 2.6 - 0.5) + v.x * 0.055 * minf(ran, 46.0)
		if fly[1] > 14.0:
			spin = lerp_angle(spin, 0.12 * (1 - 2 * k), Kit.span(fly[1], 14, 24))
		mid += here * 0.5
		if opened:
			_half(c, here, 21.0, spin, p.gold, fade)
	if not opened:   # the two halves still side by side, standing where the pair of halves is
		var grow := OPEN_SIZE + 0.16 * t / OPEN_FOR   # it widens to meet the halves
		c.draw_set_transform(mid, 0.0, Vector2(p.dir * grow, grow))
		Kit.Art.put(c, "beach", "coconut_open", Vector2(0, OPEN_MID))
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## Half a coconut: the husk below, the white flesh and the hollow with its water on top.
func _half(c: CanvasItem, at: Vector2, r: float, turn: float, gold: bool, see: float) -> void:
	c.draw_set_transform(at, turn, Vector2.ONE)
	var bowl := PackedVector2Array()
	for k in 11:
		var a := PI * k / 10.0
		bowl.append(Vector2(cos(a) * r, sin(a) * r * 0.95))
	var col := Color("f2b72c") if gold else SHELL
	var fibre := HUSK_DARK if gold else SHELL_DARK
	c.draw_colored_polygon(bowl, Color(col, see))
	c.draw_polyline(bowl, Color(Kit.INK, see), 3.5)
	c.draw_multiline(PackedVector2Array([Vector2(-r * 0.6, r * 0.42), Vector2(-r * 0.3, r * 0.78), Vector2(-r * 0.1, r * 0.4), Vector2(0, r * 0.84), Vector2(r * 0.42, r * 0.38), Vector2(r * 0.3, r * 0.76)]), Color(fibre, see), 2.0)
	c.draw_set_transform_matrix(Transform2D(turn, at) * Transform2D(0.0, Vector2(1.0, 0.4), 0.0, Vector2.ZERO))
	c.draw_circle(Vector2.ZERO, r + 3.0, Color(Kit.INK, see))
	c.draw_circle(Vector2.ZERO, r, Color(HUSK_DARK if gold else PITH, see))
	c.draw_circle(Vector2.ZERO, r * 0.88, Color(FLESH, see))
	c.draw_circle(Vector2(0, r * 0.06), r * 0.56, Color(Color("d8c7b4"), see))
	c.draw_circle(Vector2(0, r * 0.2), r * 0.42, Color(WATER, see))
	c.draw_set_transform(Vector2.ZERO)

func _dust(c: CanvasItem, at: Vector2, t: float, wide: float, n: int) -> void:
	if t >= 26.0:
		return
	var u := t / 26.0
	for k in 9:
		var side := -1.0 if k % 2 == 0 else 1.0
		var far := side * wide * (0.35 + 0.65 * Kit.noise(n + k)) * Kit.ease_out(u)
		var p := at + Vector2(far, -wide * 0.24 * Kit.noise(n + k + 20) * Kit.ease_out(u) + 5.0 * (Kit.noise(k) - 0.5))
		var r := wide * (0.07 + 0.08 * Kit.noise(n + k + 40)) * (1.0 - u * 0.75)
		c.draw_circle(p, r + 1.5, Color(0.35, 0.16, 0.25, 0.5 * (1.0 - u)))
		c.draw_circle(p, r, Color(0.96, 0.8, 0.66, 0.95 * (1.0 - u)))

func _fallen(c: CanvasItem, p: Dictionary) -> void:
	var t: float = p.t
	var fly := _throw(p.z, 5.0 if p.z > 0.0 else 3.6, 0.42, t)
	var roll := 52.0 * Kit.ease_out(Kit.span(t, 0, 58))
	var at := Vector2(p.x + p.dir * roll, p.y)
	Kit.shadow(c, at, 44.0, fly[0])
	if p.z == 0.0:
		_dust(c, Vector2(p.x, p.y), t, 46.0, p.n)
	if t > 52.0 and int(t) % 6 < 3:
		return
	# it cracked, but nobody drinks this one: the shared coconut_cracked; there is no cracked golden one, so that crack stays by code
	_nut(c, at - Vector2(0, fly[0] + 17.0), 20.0, p.dir * (4.2 + roll / 20.0), p.gold, 0.0, p.n, 0.26 * (1.0 - Kit.span(t, 0, 7)), true)
	if p.gold:
		var a: Vector2 = at - Vector2(0, fly[0] + 17.0)
		c.draw_polyline(PackedVector2Array([a + Vector2(-13, -4), a + Vector2(-5, 1), a + Vector2(1, -6), a + Vector2(9, 2)]), Kit.INK, 3.0)

func _mother_nut(c: CanvasItem) -> void:
	var b: Dictionary = s.big
	if b.st == 4:
		_big_halves(c)
		return
	var r := 60.0
	if b.st == 2:
		r = lerpf(42.0, 60.0, Kit.ease_io(Kit.span(s.g, BIG_SNAP, BIG_SNAP + 40)))
	var jolt := sin(s.t * 2.4) * 3.0 if b.hit > 3 else 0.0
	var at := Vector2(b.x + b.push + jolt, b.y - b.z - r * (1.0 - b.sq) + 4.0)
	_nut(c, at, r, b.push * 0.012 + (0.0 if b.st == 3 else sin(s.g * 0.1) * 0.12), true, 0.85 if b.hit > 5 else 0.0, 3, b.sq)
	var open: float = 1.0 - float(b.hp) / b.of
	if open <= 0.0:
		return
	# the crack grows from the top, and water spits from it
	var line := PackedVector2Array()
	var steps := 2 + int(open * 7.0)
	for k in steps:
		line.append(at + Vector2((-1.0 if k % 2 == 0 else 1.0) * (5.0 + 7.0 * Kit.noise(k + 5)), -r * 0.92 + k * r * 0.2))
	c.draw_polyline(line, Kit.INK, 5.0 + 6.0 * open)
	c.draw_polyline(line, WATER, 1.5 + 4.0 * open)
	for k in int(open * 6.0) + 1:
		var a := -PI * 0.5 + (k - open * 3.0) * 0.36
		var long: float = (12.0 + 46.0 * open) * (0.6 + 0.4 * sin(s.t * 0.7 + k * 2.0)) + b.hit * 5.0
		var from := at + Vector2(0, -r * 0.8)
		var bend: Vector2 = from + Vector2(cos(a), sin(a)) * long * 0.7
		var tip: Vector2 = from + Vector2(cos(a) * 1.3, sin(a) * 0.72) * long
		c.draw_polyline(PackedVector2Array([from, bend, tip]), Kit.INK, 7.0)
		c.draw_polyline(PackedVector2Array([from, bend, tip]), WATER, 4.0)

func _big_halves(c: CanvasItem) -> void:
	var t := float(s.g - s.done_at)
	var b: Dictionary = s.big
	if s.hold > 0 and t == 0.0:
		_nut(c, Vector2(b.x + sin(s.t * 2.2) * 5.0, b.y - 58.0), 64.0, 0.0, true, 0.8, 3, -0.1)
		return
	for k in 2:
		var side := -1.0 + 2.0 * k
		var fly := _throw(30.0, 5.0, 0.42, t)
		var x: float = b.x + side * 78.0 * Kit.ease_out(Kit.span(t, 0, 34))
		Kit.shadow(c, Vector2(x, b.y), 112.0, fly[0])
		_half(c, Vector2(x, b.y - 48.0 - fly[0]), 56.0, side * (0.5 * (1.0 - Kit.span(t, 20, 44)) + 0.12 * exp(-t * 0.03) * sin(t * 0.22)), true, 1.0)

## The end: the water goes up as one trunk, opens like a palm and comes down over the whole street.
func _fountain(c: CanvasItem) -> void:
	var t := float(s.g - s.done_at)
	var root := Vector2(s.big.x, s.big.y - 46.0)
	var fall := Kit.span(t, 26, 60)
	if t > 30.0:   # the evening sun makes a rainbow in the mist
		var see := 0.55 * Kit.span(t, 30, 66) * (1.0 - 0.5 * Kit.span(t, 120, 156))
		var tint := [Color("ff5a5f"), Color("ff9f43"), Color("ffe66d"), Color("5fe08a"), Color("4cc9f0"), Color("9b6bff")]
		for k in 6:
			c.draw_arc(Vector2(root.x, 372), 330.0 - k * 11.0, PI, PI + PI * Kit.ease_io(Kit.span(t, 30, 74)), 40, Color(tint[k], see), 11.5)
	if t >= 1.0 and t < 66.0:
		var high := 330.0 * Kit.ease_out(Kit.span(t, 0, 16))
		var wide := 30.0 * (1.0 - fall) + 3.0
		var body := PackedVector2Array()
		var other := PackedVector2Array()
		for k in 11:
			var u := k / 10.0
			var y := root.y - high * lerpf(u, u * 0.5 + 0.5 * u * u, fall) * (1.0 - 0.75 * fall)
			var w := wide * (0.75 + 0.5 * u + 0.16 * sin(u * 14.0 - t * 0.9))
			body.append(Vector2(root.x - w, y))
			other.append(Vector2(root.x + w, y))
		var glare := body.duplicate()
		other.reverse()
		body.append_array(other)
		var top := root.y - high * (1.0 - 0.75 * fall)
		for k in 5:
			Kit.disc(c, Vector2(root.x + (k - 2) * wide * 0.7, top - wide * (0.35 if k % 2 == 1 else 0.05) + 4.0 * sin(t * 0.7 + k * 2.0)), wide * 0.55, WATER, 5.0)
		Kit.shape(c, body, WATER, 5.0)
		for k in 5:
			c.draw_circle(Vector2(root.x + (k - 2) * wide * 0.6, top + wide * 0.1), wide * 0.5, WATER)
		for k in glare.size():
			glare[k].x = lerpf(glare[k].x, root.x, 0.55)
		c.draw_polyline(glare, Color.WHITE, 8.0 * (1.0 - fall) + 1.0)
	for k in 70:   # drops, wave after wave
		var age := t - 4.0 - 40.0 * Kit.noise(k + 400)
		if age < 0.0:
			continue
		age = fposmod(age, 92.0) if t < 118.0 else age if age < 92.0 else -1.0
		if age < 0.0:
			continue
		var vx := (Kit.noise(k + 100) - 0.5) * 13.0
		var vy := 12.5 + 4.0 * Kit.noise(k + 200)
		var y := root.y - vy * age + 0.19 * age * age
		var floor_y := 372.0 + 120.0 * Kit.noise(k + 300)
		var x: float = root.x + vx * age
		if y > floor_y and age > 30.0:
			continue
		var speed := Vector2(vx, 0.38 * age - vy) * 1.5
		var fat := 3.0 + 4.0 * Kit.noise(k + 500)
		c.draw_line(Vector2(x, y), Vector2(x, y) - speed, Kit.INK, fat + 3.0)
		c.draw_line(Vector2(x, y), Vector2(x, y) - speed, WATER if k % 3 > 0 else Color.WHITE, fat)
	for k in 18:   # rings where they land
		var age := fposmod(t * 1.0 + 40.0 * Kit.noise(k), 26.0)
		if t < 56.0:
			continue
		c.draw_set_transform(Vector2(40.0 + 880.0 * Kit.noise(k + 11 + int((t + 40.0 * Kit.noise(k)) / 26.0) * 7), 372.0 + 120.0 * Kit.noise(k + 23)), 0.0, Vector2(1, 0.3))
		c.draw_arc(Vector2.ZERO, 3.0 + age, 0, TAU, 14, Color(WATER, 0.8 * (1.0 - age / 26.0)), 3.0)
	c.draw_set_transform(Vector2.ZERO)

## In the cheer everybody holds up a green one with a straw.
func _drink(c: CanvasItem, h: Dictionary) -> void:
	if h.st != "cheer" or h.t < 14:
		return
	var grow := Kit.overshoot(Kit.span(h.t, 14, 26))
	var hop := absf(sin(h.t * 0.13))
	var at := Vector2(h.x + h.dir * (30.0 + 5.0 * sin(h.t * 0.26)), h.y - 214.0 - 12.0 * hop)
	c.draw_set_transform(at, 0.1 * sin(h.t * 0.26), Vector2(grow, grow))
	c.draw_line(Vector2(3, -10), Vector2(13, -36), Kit.INK, 8.0)
	c.draw_line(Vector2(3, -10), Vector2(13, -36), Color("ff4f7b"), 4.5)
	Kit.shape(c, PackedVector2Array([Vector2(-11, -15), Vector2(11, -15), Vector2(20, -2), Vector2(17, 12), Vector2(6, 20), Vector2(-6, 20), Vector2(-17, 12), Vector2(-20, -2)]), Color("7fae3a"), 3.5)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-9, -12), Vector2(-1, -12), Vector2(-8, 12), Vector2(-15, 4), Vector2(-16, -3)]), Color("b9d85a"))
	c.draw_line(Vector2(-10, -14), Vector2(10, -14), FLESH, 5.0)
	c.draw_set_transform(Vector2.ZERO)

## A small shrug, for the ending when the big last thing got away: the kit's fighter, drawn as Hero.draw draws it,
## with the shoulders up, the head a little sunk and both hands out, palms up. k goes 0 -> 1 -> 0.
func _shrug(c: CanvasItem, h: Dictionary, clock: int, k: float) -> void:
	Kit.shadow(c, Vector2(h.x, h.y), 78, h.z)
	var breath := sin(clock * 0.09 + h.slot) * 1.5
	var hip := Vector2(-2, 86)
	var chest := Vector2(3, 134 + breath + 4.0 * k)
	var head := Vector2(9 + 3.0 * k, 163 + breath - 3.0 * k)
	var hand_a := Vector2(34, 128).lerp(Vector2(52, 146), k)
	var hand_b := Vector2(24, 116).lerp(Vector2(-34, 144), k)
	var foot_a := Vector2(20, 7)
	var foot_b := Vector2(-22, 7)
	var cloth: Color = Hero.CLOTH[h.slot]
	var trim: Color = Hero.TRIM[h.slot]
	var skin := Color("d9a074")
	var dark := cloth.darkened(0.35)
	c.draw_set_transform(Vector2(h.x, h.y - h.z), 0.0, Vector2(h.dir, 1))
	hip = Vector2(hip.x, -hip.y)
	chest = Vector2(chest.x, -chest.y)
	head = Vector2(head.x, -head.y)
	hand_a = Vector2(hand_a.x, -hand_a.y)
	hand_b = Vector2(hand_b.x, -hand_b.y)
	foot_a = Vector2(foot_a.x, -foot_a.y)
	foot_b = Vector2(foot_b.x, -foot_b.y)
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
	var wave := sin(clock * 0.17) * 6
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

# ---------------------------------------------------------------- sound

func make_sounds() -> Dictionary:
	var creak := PackedFloat32Array()
	for i in 7:
		creak = Synth.after(creak, Synth.tone(300 + 34 * i, 260 + 34 * i, 0.03, 0.16, "saw"), i * 0.055)
	var strain := PackedFloat32Array()
	for i in 24:
		strain = Synth.after(strain, Synth.tone(96 + i * 7, 84 + i * 7, 0.07, 0.3, "saw"), i * 0.068 - i * i * 0.0004)
	var cheer := PackedFloat32Array()
	var tune := [523, 659, 784, 698, 784, 1047]   # a little phrase of accordion
	for i in 6:
		var f: float = tune[i]
		var long := 0.8 if i == 5 else 0.2
		cheer = Synth.after(cheer, Synth.mix([Synth.tone(f, f, long, 0.17, "square", 0.02), Synth.tone(f * 1.006, f * 1.006, long, 0.17, "saw", 0.02)]), i * 0.15)
	return {
		"creak": creak,
		"snap": Synth.mix([Synth.tone(900, 420, 0.04, 0.35, "square"), Synth.hiss(0.16, 0.16, 0.2)]),
		"clop": Synth.mix([Synth.tone(620, 470, 0.09, 0.6, "triangle"), Synth.after(Synth.hiss(0.03, 0.5, 0.1), Synth.hiss(0.3, 0.3, 0.35), 0.05), Synth.tone(160, 80, 0.1, 0.45)]),
		"thud": Synth.mix([Synth.tone(130, 58, 0.16, 0.6), Synth.hiss(0.12, 0.25, 0.8)]),
		"bonk": Synth.mix([Synth.tone(360, 250, 0.18, 0.6, "triangle"), Synth.tone(720, 500, 0.08, 0.3)]),
		"gold": Synth.after(Synth.tone(1047, 1047, 0.12, 0.25, "triangle"), Synth.after(Synth.tone(1319, 1319, 0.12, 0.25, "triangle"), Synth.tone(1976, 1976, 0.5, 0.25, "triangle"), 0.07), 0.07),
		"chain": Synth.after(Synth.tone(587, 587, 0.09, 0.22, "square"), Synth.tone(880, 880, 0.22, 0.22, "square"), 0.07),
		"wind": Synth.mix([Synth.tone(240, 420, 1.3, 0.07, "sine", 0.5), Synth.hiss(1.4, 0.24, 0.93)]),
		"rustle": Synth.after(Synth.hiss(0.14, 0.2, 0.3), Synth.hiss(0.2, 0.22, 0.2), 0.11),
		"strain": strain,
		"crack": Synth.mix([Synth.tone(240, 60, 0.2, 0.7, "square"), Synth.hiss(0.3, 0.6, 0.15)]),
		"boom": Synth.mix([Synth.tone(82, 30, 0.6, 0.9), Synth.hiss(0.45, 0.4, 0.9)]),
		"squirt": Synth.mix([Synth.hiss(0.22, 0.25, 0.05), Synth.tone(500, 1200, 0.14, 0.12)]),
		"burst": Synth.mix([Synth.tone(110, 32, 0.7, 0.8), Synth.hiss(1.5, 0.5, 0.3), Synth.tone(300, 1500, 0.5, 0.16)]),
		"cheer": cheer,
		"ting": Synth.tone(4200, 4180, 0.05, 0.05),
		"tingo": Synth.mix([Synth.tone(4200, 4180, 0.22, 0.08), Synth.tone(6100, 6080, 0.14, 0.04)]),
		"zabumba": Synth.tone(105, 62, 0.22, 0.34),
		"stick": Synth.hiss(0.04, 0.16, 0.2),
	}
