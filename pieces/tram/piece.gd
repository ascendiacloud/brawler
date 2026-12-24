extends "res://kit/piece.gd"
## THE TRAM IS COMING. An old tram line crosses the street by the lake of Porto Alegre, and the rails are full of junk.
## 0 s      Junk on the rails, a faint light at the right edge, a far bell. The rest of the junk waits on the pavement.
## 0-8 s    Light things: a barrel or a tyre needs one good kick. It rolls away and bowls over what it meets.
## 4-8 s    The first tremor (as soon as the line is clear, from 4 s). Things on the pavement rattle for a second, then hop on the rails: the sofa, the fridge.
## 10-16 s  The second tremor (as soon as the line is clear, from 10 s): the piano. It takes shoulders: walk against it. Two push four times as well as one.
## all along  The beam on the rails gets longer and whiter, the pebbles jump higher, the wire swings, the bell comes closer.
## 21-25 s  The heroes leap aside by themselves. Clear line: the tram goes by at full speed and its wind bends everybody.
##          Something left: it brakes with sparks and stops a hand away from it. Nobody is ever run over.
## A blow: 3 ticks of stillness, white flash, the thing jumps, lands, squashes. Cloth, lid, oranges and keys arrive late.
const Paint := preload("res://pieces/tram/paint.gd")

const RAIL_FAR := 402.0
const RAIL_NEAR := 436.0
const OUT_FAR := 382.0      # a thing beyond these rows is off the line
const OUT_NEAR := 460.0
const TREMORS := [470, 950, 960]   # latest tick of each tremor
const EARLIEST := [240, 620, 0]  # a tremor comes 45 ticks after the rails are clear, but not before these
const EXTRA_BEFORE := 960   # a line cleared before 16 s brings one more, light, wave for the fast ones
const LATEST := 25 * 60
const GONE := 165           # from the arrival of the tram to the end
const TRAM_LONG := 640.0
const TRAM_SPEED := 17.0
const THINGS := {   # m: weight, half: half width, high: height
	"barrel": {"m": 1.0, "half": 24.0, "high": 62.0, "points": 100},
	"tyre": {"m": 0.9, "half": 27.0, "high": 54.0, "points": 100},
	"cart": {"m": 1.7, "half": 54.0, "high": 92.0, "points": 200},
	"fridge": {"m": 2.4, "half": 31.0, "high": 116.0, "points": 200},
	"sofa": {"m": 3.0, "half": 66.0, "high": 72.0, "points": 300},
	"piano": {"m": 5.0, "half": 62.0, "high": 104.0, "points": 500},
}

func info() -> Dictionary:
	return {"kind": "bonus", "title": "The tram is coming", "city": "porto_alegre", "seconds": 27}

func start() -> void:
	s.junk = []
	s.pops = []
	s.bits = []       # oranges, sparks, dust, leaves
	s.hold = 0
	s.shake = 0.0
	s.arrive = LATEST # tick when the nose of the tram enters the screen
	s.sure = false    # the arrival is decided
	s.tram = {"x": 1100.0, "v": 0.0, "stop": -1.0, "on": false}
	s.clear = false
	s.bell = 0
	s.ends = 0
	s.next = TREMORS.duplicate()   # tick of each tremor, brought forward when the line is clear
	s.extra = false   # the light wave of the fast ones has been called
	var first := [["barrel", 610.0], ["tyre", 200.0], ["cart", 400.0], ["barrel", 790.0]]
	var second := [["sofa", 560.0], ["barrel", 250.0], ["fridge", 760.0]]
	var third := [["piano", 470.0], ["tyre", 700.0], ["barrel", 190.0]]
	var fourth := [["barrel", 345.0], ["tyre", 640.0]]   # waits on the pavement; it only comes for the fast ones
	if s.players == 2:
		first.append_array([["tyre", 505.0], ["barrel", 90.0]])
		second.append_array([["tyre", 880.0], ["sofa", 130.0]])
		third.append_array([["fridge", 860.0], ["barrel", 325.0]])
		fourth.append_array([["tyre", 915.0], ["barrel", 55.0]])
	var n := 0
	for wave in [first, second, third, fourth]:
		for q in wave:
			n += 1
			var w: int = [first, second, third, fourth].find(wave)
			s.junk.append({"id": n, "kind": q[0], "x": q[1] + rand_float(-14, 14), "y": 419.0 + rand_float(-7, 7) if w == 0 else 366.0 + rand_float(-3, 3), "z": 0.0,
				"vx": 0.0, "vy": 0.0, "vz": 0.0, "roll": 0.0, "wob": 0.0, "vw": 0.0, "squash": 0.0, "hit": 0, "wave": w, "st": "rail" if w == 0 else "wait",
				"by": -1, "full": 9, "t": 0, "bowled": false, "lie": 0.0, "note": 0})
	for h in s.heroes:
		h.y = 470.0
		h.x = 300.0 if h.slot == 0 else 690.0

## How near the tram is, from 0 to 1.
func near() -> float:
	return clampf(1.0 - float(int(s.arrive) - int(s.t)) / float(LATEST), 0.0, 1.0)

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 50)
	s.shake *= 0.88
	if s.hold > 0:
		s.hold -= 1
		s.t -= 1   # the clock waits too: stillness never costs time, and no tremor is skipped
		return
	_noise()
	var togo: int = int(s.arrive) - int(s.t)
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		if togo <= 48:
			_aside(h, togo)
			continue
		Hero.step(h, inputs[i])
		_blow(h)
	if togo > 48:
		_shoulders(inputs)
	_junk()
	_waves()
	_bits()
	_tram()

func _noise() -> void:
	var k := near()
	if s.tram.on:
		return
	s.bell -= 1
	if s.bell <= 0:
		s.bell = int(lerpf(150.0, 34.0, k * k))
		play("bell1" if k < 0.45 else "bell2" if k < 0.8 else "bell3")
	if s.t % 45 == 0:
		play("rumble1" if k < 0.5 else "rumble2" if k < 0.85 else "rumble3")

# ---------------------------------------------------------------- things

func _waves() -> void:
	for w in 3:
		if s.t < int(s.next[w]):
			var done := true
			for j in s.junk:
				if j.wave <= w and j.st != "safe":
					done = false
			if done:
				s.next[w] = clampi(s.t + 45, EARLIEST[w], int(s.next[w]))
				if w == 2 and s.t < EXTRA_BEFORE:
					s.extra = true
		if w == 2 and not s.extra:
			continue
		var from: int = s.next[w]
		if s.t == from:
			play("tremor")
			s.shake = 9.0
		for j in s.junk:
			if j.wave != w + 1 or j.st != "wait" or s.t < from:
				continue
			j.vw += sin(s.t * 1.1 + j.id) * 0.02
			if s.t >= from + 48 + int(j.id) % 4 * 11:   # hop on the rails
				j.st = "hop"
				j.vz = 7.6
				j.vy = 3.4
				play("creak")
	if not s.sure:
		var left := 0
		for j in s.junk:
			left += int(j.st != "safe" and (j.wave < 3 or s.extra))
		if left == 0:
			s.sure = true
			var spare: int = maxi(int(s.arrive) - int(s.t) - 100, 0)
			s.arrive = mini(s.arrive, maxi(s.t + 100, 1130))
			for i in s.players:
				s.score[i] += spare / 60 * 100 / int(s.players)
			play("all")
			s.pops.append({"x": 480.0, "y": 190.0, "t": 0, "n": spare / 60 * 100, "size": 0.0})

func _junk() -> void:
	for j in s.junk:
		var d: Dictionary = THINGS[j.kind]
		j.t += 1
		j.hit = maxi(j.hit - 1, 0)
		j.squash *= 0.84
		j.vw += -j.wob * 0.12 - j.vw * 0.1
		j.wob += j.vw
		if j.z > 0.0 or j.vz > 0.0:
			j.vz -= 0.62
			j.z += j.vz
			if j.z <= 0.0:
				j.z = 0.0
				j.squash = clampf(-j.vz * 0.03, 0.05, 0.28)
				j.vw += 0.03 * signf(j.vx + 0.01)
				if j.vz < -3.0:
					_dust(j.x, j.y, d.half, 5)
					play("thud" if d.m > 1.5 else "bonk")
					if d.m > 1.5:
						s.shake = maxf(s.shake, 1.6 * d.m)
				j.vz = 0.0
		if j.st == "hop":
			j.y += j.vy
			if j.y >= 414.0 + int(j.id) % 3 * 4:
				j.vy = 0.0
				if j.z == 0.0:
					j.st = "rail"
			continue
		if j.st == "wait":
			continue
		j.x += j.vx
		j.y += j.vy
		var round_one: bool = j.kind in ["barrel", "tyre"]
		j.roll += j.vx / (27.0 if j.kind == "tyre" else 23.0)
		if round_one and absf(j.vx) > 1.0:
			j.lie = lerpf(j.lie, 1.0, 0.25)
		var grip := 0.965 if round_one else 0.955 if j.kind == "cart" else 0.86
		if j.z > 0.0:
			grip = 0.99
		j.vx *= grip
		j.vy *= 0.91 if j.z == 0.0 else 0.97
		if j.x < d.half + 6.0 or j.x > 954.0 - d.half:
			j.x = clampf(j.x, d.half + 6.0, 954.0 - d.half)
			j.vx *= -0.5
		j.y = clampf(j.y, 364.0, 481.0)
		if j.st == "rail" and (j.y < OUT_FAR or j.y > OUT_NEAR):
			_out(j)
		if j.st == "safe":   # settles well away from the line
			j.y = lerpf(j.y, 366.0 if j.y < 420.0 else 478.0, 0.06)
			j.vx *= 0.94
		elif round_one and absf(j.vx) > 2.2:
			_bowl(j)

func _bowl(j: Dictionary) -> void:
	var a: Dictionary = THINGS[j.kind]
	for o in s.junk:
		if o == j or o.st != "rail" or o.z > 30.0:
			continue
		var b: Dictionary = THINGS[o.kind]
		if absf(o.x - j.x) < a.half + b.half and absf(o.y - j.y) < 24.0 and (o.x - j.x) * j.vx > 0.0:
			o.vx += j.vx * 0.9 / b.m
			o.vy += (3.9 if o.y >= j.y else -3.9) / b.m
			o.vz = 4.0 / b.m
			o.vw += signf(j.vx) * 0.1 / b.m
			o.hit = 6
			o.by = j.by
			o.bowled = true
			j.vx *= -0.35
			s.hold = 2
			_voice(o)
			s.pops.append({"x": (o.x + j.x) * 0.5, "y": o.y - 34.0, "t": 0, "n": 0, "size": 30.0})

func _out(j: Dictionary) -> void:
	j.st = "safe"
	var points: int = THINGS[j.kind].points * (2 if j.bowled else 1)
	if j.kind == "cart" and j.full >= 5:
		points += 100
	var who: int = clampi(j.by, 0, int(s.players) - 1)
	s.score[who] += points
	play("out")
	s.pops.append({"x": j.x, "y": j.y - THINGS[j.kind].high - 6.0, "t": 0, "n": points, "size": 0.0})

func _voice(j: Dictionary) -> void:
	match j.kind:
		"barrel":
			play("barrel")
		"tyre":
			play("boing")
		"cart":
			play("cart")
			var lost: int = mini(j.full, 3)
			j.full -= lost
			for i in lost:
				s.bits.append(_bit("orange", j.x + rand_float(-30, 30), j.y + 6.0, 74.0, rand_float(-3.5, 3.5) + j.vx, rand_float(4, 8), 8.0))
		"fridge":
			play("clank")
		"sofa":
			play("puff")
			_dust(j.x, j.y, 40.0, 4)
		"piano":
			j.note = (int(j.note) + 1) % 4
			play("piano%d" % j.note)
			for i in 2:
				s.bits.append(_bit("note", j.x + rand_float(-30, 30), j.y + 4.0, 100.0, rand_float(-1.5, 1.5), rand_float(2, 3.5), 9.0))

# ---------------------------------------------------------------- heroes

func _side(j: Dictionary, h: Dictionary) -> float:   # to which side of the line a blow sends it
	if absf(j.y - h.y) < 5.0:
		return -1.0 if j.y < 420.0 else 1.0
	return signf(j.y - h.y)

func _blow(h: Dictionary) -> void:
	if Hero.blow(h).is_empty() or h.get("spent", -1) == h.swing:
		return
	var best := {}
	for j in s.junk:
		if j.st != "rail":
			continue
		var d: Dictionary = THINGS[j.kind]
		if Hero.touches(h, {}, j.x, j.y, d.half, j.z, j.z + maxf(d.high, 66.0)) != "" and (best.is_empty() or absf(j.x - h.x) < absf(best.x - h.x)):
			best = j
	if best.is_empty():
		return
	h.spent = h.swing
	var d: Dictionary = THINGS[best.kind]
	var power := 2.4 if Hero.blow(h).kind == "punch" else 4.1
	best.vx += h.dir * power * 1.7 / d.m
	best.vy += _side(best, h) * power / d.m
	best.vz = power * 1.25 / sqrt(d.m)
	best.vw += h.dir * 0.05 * power / d.m
	best.hit = 6
	best.by = h.slot
	s.hold = 3
	s.shake = maxf(s.shake, 4.0)
	_voice(best)
	s.pops.append({"x": best.x - h.dir * d.half * 0.8, "y": best.y - minf(d.high * 0.6, 70.0), "t": 0, "n": 0, "size": 26.0 + 3.0 * power})

## Walking against a thing pushes it. Weight tells; two pairs of shoulders are worth four.
func _shoulders(inputs: Array) -> void:
	for j in s.junk:
		if j.st != "rail" or j.z > 20.0:
			continue
		var d: Dictionary = THINGS[j.kind]
		var push := Vector2.ZERO
		var n := 0
		for i in s.players:
			var h: Dictionary = s.heroes[i]
			if h.z > 34.0:
				continue
			var gx: float = d.half + 16.0 - absf(h.x - j.x)
			var gy: float = 21.0 - absf(h.y - j.y)
			if gx <= 0.0 or gy <= 0.0:
				continue
			var want: int = inputs[i]
			if gy < gx * 0.6 or gy < 8.0:
				var way := signf(j.y - h.y) if h.y != j.y else 1.0
				h.y = j.y - way * 21.0
				if want & (Kit.DOWN if way > 0.0 else Kit.UP) and h.st == "walk":
					push.y += way
					n += 1
					j.by = i
			else:
				var way := signf(j.x - h.x) if h.x != j.x else 1.0
				h.x = j.x - way * (d.half + 16.0)
				if want & (Kit.RIGHT if way > 0.0 else Kit.LEFT) and h.st == "walk":
					push.x += way
					n += 1
					j.by = i
			h.x = clampf(h.x, Kit.X_EDGE, Kit.W - Kit.X_EDGE)
			h.y = clampf(h.y, Kit.Y_BACK, Kit.Y_FRONT)
		if n > 0:
			var force: float = 1.35 / d.m * (2.0 if n > 1 else 1.0)
			j.x += push.x * force * (1.5 if j.kind == "cart" else 1.0)
			j.y += push.y * force * 0.9
			j.vw += sin(s.t * 0.5) * 0.004
			if s.t % 16 == 0:
				play("scrape")
				_dust(j.x - push.x * d.half, j.y + 2.0, d.half * 0.5, 2)

## The last second: they jump clear without being asked, then the wind takes them.
func _aside(h: Dictionary, togo: int) -> void:
	h.t += 1
	if togo == 48:
		h.st = "jump"
		h.air = -1
		h.t = 0
		h.jx = h.y      # where the leap begins
		if h.slot == 0:
			play("hop")
	var t := 48 - togo
	if t <= Hero.JUMP_TICKS:
		h.y = lerpf(h.jx, 476.0 + h.slot * 6.0, Kit.span(t, 0, 38))
		h.z = 74.0 * Kit.swell(t / 38.0)
		return
	h.z = 0.0
	var tail: float = s.tram.x + TRAM_LONG
	if s.ends > 0:
		if h.st != "cheer":
			Hero.cheer(h)
	elif s.tram.on and s.clear and s.tram.x < h.x + 60.0 and tail > h.x - 260.0:
		if h.st != "hurt":   # bent by the wind
			h.st = "hurt"
			h.dir = 1
			h.t = 0
		h.t = mini(h.t, 7) if s.t % 5 != 0 else 5
		h.x = maxf(h.x - 1.1, Kit.X_EDGE + h.slot * 60.0)
	elif h.st != "guard":
		h.st = "guard"
		h.t = 0
		h.dir = 1

# ---------------------------------------------------------------- the tram

func _tram() -> void:
	var m: Dictionary = s.tram
	if s.t == int(s.arrive):
		m.on = true
		m.x = 980.0
		m.v = TRAM_SPEED
		s.sure = true
		var first := -1.0
		for j in s.junk:
			if j.st in ["rail", "hop"]:
				first = maxf(first, j.x + THINGS[j.kind].half)
		s.clear = first < 0.0
		m.stop = first + 13.0
		play("whoosh" if s.clear else "brake")
		if s.clear:
			play("bell3")
			for i in 40:
				var b := _bit("leaf", rand_float(200, 1500), rand_float(440, 500), rand_float(4, 90), rand_float(-15, -7), rand_float(-0.5, 2.0), rand_float(4, 8))
				s.bits.append(b)
	if not m.on:
		return
	if s.clear:
		m.x -= m.v
		s.shake = maxf(s.shake, 7.0)
		if s.t == int(s.arrive) + 30:
			play("bell3")
		if s.ends == 0 and m.x + TRAM_LONG < 300.0:
			s.ends = s.t
			play("cheer")
			for i in s.players:
				s.score[i] += 1000 / int(s.players)
			s.pops.append({"x": 480.0, "y": 200.0, "t": 0, "n": 1000, "size": 0.0})
		return
	var left: float = m.x - m.stop
	if left > 0.0:
		m.v = clampf(sqrt(left) * 0.66, 0.25, TRAM_SPEED)
		m.x -= minf(m.v, left)
		s.shake = maxf(s.shake, m.v * 0.5)
		if m.v > 1.5:
			for i in 3:
				var b := _bit("spark", m.x + [96.0, 170.0, 470.0][i], RAIL_NEAR + 2.0, 5.0, rand_float(-12, -3), rand_float(1, 7), rand_float(6, 14))
				s.bits.append(b)
	elif s.ends == 0:
		s.ends = s.t
		play("angry")
		s.shake = 4.0
		for j in s.junk:
			if j.st == "rail" and j.x + THINGS[j.kind].half > m.x - 40.0:
				j.vw -= 0.05

# ---------------------------------------------------------------- loose things

func _bit(kind: String, x: float, y: float, z: float, vx: float, vz: float, size: float) -> Dictionary:
	return {"kind": kind, "x": x, "y": y, "z": z, "vx": vx, "vz": vz, "size": size, "t": 0, "a": rand_float(0, 6), "va": rand_float(-0.3, 0.3)}

func _dust(x: float, y: float, half: float, n: int) -> void:
	for i in n:
		s.bits.append(_bit("dust", x + rand_float(-half, half), y + 3.0, 4.0, rand_float(-1.6, 1.6), rand_float(0.3, 1.2), rand_float(6, 13)))

func _bits() -> void:
	for b in s.bits:
		b.t += 1
		b.x += b.vx
		b.z += b.vz
		b.a += b.va
		match b.kind:
			"orange", "spark":
				b.vz -= 0.5
				if b.z < 7.0 and b.vz < 0.0 and b.kind == "orange":
					b.z = 7.0
					b.vz *= -0.5
					b.vx *= 0.93
					b.va = b.vx * 0.12
			"dust":
				b.vx *= 0.93
				b.vz *= 0.94
			"note":
				b.vz *= 0.98
			"leaf":
				b.vz += sin(b.a) * 0.2
				b.z = maxf(b.z, 2.0)
	s.bits = s.bits.filter(func(b): return b.t < {"orange": 150, "spark": 26, "dust": 30, "note": 48, "leaf": 110}[b.kind])

func finished() -> bool:
	return s.t >= int(s.arrive) + GONE

# ---------------------------------------------------------------- the automatic player

func bot(p: int) -> int:
	var h: Dictionary = s.heroes[p]
	var best := {}
	var cost := 99999.0
	for j in s.junk:
		if j.st != "rail" or absf(j.vy) > 1.2 or absf(j.vx) > 2.5:
			continue
		var far: float = absf(j.x - h.x)
		if s.players == 2:
			var mate: Dictionary = s.heroes[1 - p]
			if absf(j.x - mate.x) + 40.0 < far and THINGS[j.kind].m < 2.9:
				far += 300.0
		if THINGS[j.kind].m > 2.9:
			far += 160.0
		if far < cost:
			cost = far
			best = j
	if best.is_empty():
		return _walk(h, 330.0 + p * 300.0, 468.0)
	var d: Dictionary = THINGS[best.kind]
	if d.m > 2.0:   # shoulders: from below, straight up
		var x: float = best.x + (-26.0 if p == 0 else 26.0)
		if absf(h.x - x) > 14.0:
			return _walk(h, x, 478.0 if absf(h.y - best.y) < 30.0 else h.y)
		if s.t % 160 > 128 + p * 6 and absf(h.y - best.y) < 26.0 and (h.st == "walk" or h.st == "idle") and h.last & Kit.KICK == 0 and (best.x - h.x) * h.dir > 0.0:
			return Kit.KICK
		return Kit.UP
	var side := -1.0 if h.x < best.x else 1.0
	var x: float = clampf(best.x + side * (d.half + 42.0), 30.0, 930.0)
	if absf(x - best.x) < d.half + 10.0:
		side = -side
		x = best.x + side * (d.half + 42.0)
	var y: float = minf(best.y + 20.0, 484.0)
	if absf(h.x - x) > 16.0 or absf(h.y - y) > 9.0:
		return _walk(h, x, y)
	if h.dir != -int(side):
		return Kit.RIGHT if side < 0.0 else Kit.LEFT
	return Kit.KICK if s.t % 9 == p * 4 else 0

func _walk(h: Dictionary, x: float, y: float) -> int:
	var out := 0
	if absf(h.x - x) > 7.0:
		out |= Kit.RIGHT if h.x < x else Kit.LEFT
	if absf(h.y - y) > 5.0:
		out |= Kit.DOWN if h.y < y else Kit.UP
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var k := near()
	var quake: float = 3.2 * k * k + float(s.shake) * 0.45 if s.ends == 0 or s.clear and s.tram.x > -700.0 else float(s.shake) * 0.4
	var jolt := Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * quake * 0.5
	var m: Dictionary = s.tram
	Paint.line(c, s, k, jolt)
	Paint.wire(c, s, k)
	var order := []
	for j in s.junk:
		order.append([j.y, 0, j])
	for h in s.heroes:
		order.append([h.y, 1, h])
	if m.on:
		order.append([RAIL_NEAR + 1.0, 2, m])
	order.sort_custom(func(a, b): return a[0] < b[0])
	if not m.on or not s.clear and s.ends == 0 or s.clear and m.x > 0.0:
		Paint.beam(c, s, k)
	for o in order:
		if o[1] == 0:
			Paint.junk(c, o[2], s.t, quake)
		elif o[1] == 1:
			Hero.draw(c, o[2], s.t)
		else:
			Paint.tram(c, Vector2(m.x, RAIL_NEAR + 2.0) + jolt * 0.6, s)
	for b in s.bits:
		Paint.bit(c, b)
	for p in s.pops:
		var at := Vector2(p.x, p.y)
		if p.size > 0.0:
			Kit.burst(c, at, p.t, p.size, Color("ffd257"), int(p.x))
		if p.n > 0:
			var up := Kit.ease_out(Kit.span(p.t, 0, 14))
			Kit.text(c, str(p.n), at + Vector2(0, -4 - 28 * up), 24 if p.n < 300 else 34 if p.n < 1000 else 54, Color(1, 1, 1, 1.0 - Kit.span(p.t, 38, 50)))

func _ding(v: float) -> PackedFloat32Array:
	var one := Synth.mix([Synth.tone(1245, 1243, 0.5, 0.34 * v), Synth.tone(3110, 3100, 0.25, 0.16 * v), Synth.tone(1870, 1868, 0.35, 0.12 * v)])
	return Synth.after(one, one, 0.17)

func _chord(notes: Array) -> PackedFloat32Array:
	var parts := [Synth.hiss(0.05, 0.3, 0.6)]
	for i in notes.size():
		parts.append(Synth.after(Synth.tone(notes[i], notes[i], 0.7, 0.2, "triangle"), Synth.tone(notes[i] * 2.0, notes[i] * 2.0, 0.3, 0.06), 0.0))
	return Synth.mix(parts)

func make_sounds() -> Dictionary:
	return {
		"bell1": _ding(0.22), "bell2": _ding(0.5), "bell3": _ding(1.0),
		"rumble1": Synth.hiss(0.8, 0.1, 0.94), "rumble2": Synth.hiss(0.85, 0.24, 0.94),
		"rumble3": Synth.mix([Synth.hiss(0.9, 0.42, 0.93), Synth.tone(44, 40, 0.8, 0.3)]),
		"tremor": Synth.mix([Synth.hiss(1.1, 0.6, 0.95), Synth.tone(52, 34, 1.1, 0.55)]),
		"creak": Synth.tone(330, 510, 0.22, 0.12, "saw", 0.05),
		"thud": Synth.mix([Synth.tone(82, 36, 0.26, 0.75), Synth.hiss(0.12, 0.3, 0.7)]),
		"bonk": Synth.mix([Synth.tone(200, 110, 0.1, 0.35), Synth.hiss(0.05, 0.2, 0.5)]),
		"barrel": Synth.mix([Synth.tone(165, 88, 0.26, 0.6, "triangle"), Synth.tone(412, 396, 0.3, 0.18), Synth.hiss(0.04, 0.4, 0.2)]),
		"boing": Synth.after(Synth.tone(120, 270, 0.12, 0.5), Synth.tone(250, 150, 0.22, 0.35), 0.1),
		"cart": Synth.mix([Synth.hiss(0.08, 0.45, 0.2), Synth.after(Synth.tone(240, 120, 0.1, 0.4, "triangle"), Synth.tone(900, 1300, 0.16, 0.08, "saw", 0.04), 0.06)]),
		"clank": Synth.mix([Synth.tone(287, 280, 0.45, 0.3, "square"), Synth.tone(743, 735, 0.3, 0.18), Synth.hiss(0.06, 0.4, 0.1)]),
		"puff": Synth.mix([Synth.hiss(0.2, 0.5, 0.75), Synth.after(Synth.tone(95, 60, 0.12, 0.5), Synth.tone(420, 380, 0.25, 0.07, "triangle"), 0.07)]),
		"piano0": _chord([131, 165, 185, 262]), "piano1": _chord([110, 156, 208, 311]),
		"piano2": _chord([147, 196, 233, 370]), "piano3": _chord([98, 123, 262, 277]),
		"scrape": Synth.hiss(0.24, 0.17, 0.55),
		"out": Synth.after(Synth.tone(587, 587, 0.08, 0.25, "triangle"), Synth.tone(880, 880, 0.2, 0.25, "triangle"), 0.07),
		"all": Synth.after(Synth.after(Synth.tone(587, 587, 0.12, 0.3, "triangle"), Synth.tone(740, 740, 0.12, 0.3, "triangle"), 0.1), Synth.tone(1175, 1175, 0.6, 0.3, "triangle"), 0.2),
		"hop": Synth.tone(260, 620, 0.2, 0.25),
		"whoosh": Synth.mix([Synth.after(Synth.hiss(0.3, 0.15, 0.6), Synth.hiss(1.7, 0.75, 0.86), 0.12), Synth.tone(66, 40, 1.9, 0.7, "triangle", 0.1), Synth.tone(620, 380, 1.4, 0.1, "saw", 0.2)]),
		"brake": Synth.mix([Synth.tone(2350, 1500, 1.5, 0.16, "saw", 0.05), Synth.tone(1720, 1130, 1.6, 0.14, "square", 0.05), Synth.hiss(1.5, 0.3, 0.3)]),
		"angry": Synth.after(_ding(0.9), _ding(0.9), 0.42),
		"cheer": Synth.after(Synth.after(Synth.mix([Synth.tone(392, 392, 0.2, 0.25, "square"), Synth.hiss(1.6, 0.16, 0.45)]), Synth.tone(523, 523, 0.2, 0.25, "square"), 0.15), Synth.mix([Synth.tone(659, 659, 0.9, 0.22, "square"), Synth.tone(784, 784, 0.9, 0.18, "square")]), 0.3),
	}
