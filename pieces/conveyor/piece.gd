extends "res://kit/piece.gd"
## THE CONVEYOR. Two belts run out of the sheds and meet at a pallet on the quay of Santos.
## 0 s     The belts start with a jolt. The lamp of a shed turns red (marked crate) or green (coffee) before each thing comes out.
## 0-7 s   Slow. Pale crates with a big red cross: one punch. Coffee sacks ride past, tip over the end and pile up on the pallet.
## 7-14 s  Siren, faster. Some crates have steel straps: two punches, or one kick.
## 14-20 s Siren, faster again. Eight whole sacks fill a pallet, and the crane takes it away through the top of the screen.
## 20 s    The belts die down. Beeps: a forklift brings two giant crates, one on the other, and backs out.
## 22-28 s Everybody beats the double load. The top bursts, the bottom bursts, and a huge cup of hot coffee stands there.
## Hit on a crate: 4 ticks of stillness, white flash, it leans away; the last hit throws planks and straw.
## Hit on a sack: it folds round the fist, tears, the beans pour out and bounce; the empty cloth rides on to the end.
## A crate nobody broke falls off the belt on the pallet and crushes a sack that was already safe.
const Look := preload("res://pieces/conveyor/look.gd")

const BELT_Y := 384.0        # where the belts stand on the floor
const HIT_Y := 422.0         # a blow from any row between 404 and 454 reaches the belt
const TOP := 50.0            # height of the belt
const MID := 480.0
const ENDS := 122.0          # the belts stop this far from the middle
const BELTS_OFF := 1130      # last thing comes out
const TRUCK := 1235          # the forklift comes in
const SET := 1330            # the double load touches the floor
const LAST := 28 * 60
const ENDING := 165
const SPEED := [1.6, 2.2, 2.9]
const GAP := [64, 47, 37]
const SLOTS := [[-66, 0], [-22, 0], [22, 0], [66, 0], [-44, 1], [0, 1], [44, 1], [0, 2]]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "The conveyor", "city": "santos", "seconds": 28}

func start() -> void:
	s.things = []     # on the belts
	s.falls = []      # tipping over the end
	s.bits = []       # planks, straw, beans, cloth
	s.pops = []
	s.pile = []       # squash of each sack on the pallet
	s.lift = {"t": 999, "n": 0}
	s.roll = 0.0
	s.speed = 0.0
	s.stage = 0
	s.siren = 0
	s.hold = 0
	s.shake = 0.0
	s.made = 0
	s.streak = 0
	s.ten = 0
	s.lines = []
	for i in s.players:
		s.lines.append({"side": i, "next": 40 + i * 25, "left": 3, "kind": "", "same": 0, "last": ""})
	s.lamp = [{"kind": "", "t": 0}, {"kind": "", "t": 0}]
	s.load = {"on": false, "hp": [5, 7] if s.players == 1 else [8, 11], "hit": 0, "push": 0.0, "z": 0.0, "vz": 0.0, "squash": 0.0}
	s.over = 0        # tick when everything was broken, or the time was up
	s.won = false
	s.worked = [false, false]   # a whole sack pays only the side that broke its last crate (and let none fall since)
	for h in s.heroes:
		h.y = 416.0
		h.x = 400.0 if h.slot == 0 else 560.0
		h.dir = -1 if h.slot == 0 else 1

func fork_x() -> float:
	var t: float = s.t
	if t < SET + 14:
		return lerpf(1240.0, MID + 128.0, Kit.ease_out(Kit.span(t, TRUCK, SET - 14)))
	return lerpf(MID + 128.0, 1300.0, Kit.ease_in(Kit.span(t, SET + 14, SET + 95)))

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 50)
	s.shake *= 0.86
	if s.hold > 0:
		s.hold -= 1
		s.t -= 1      # the clock of the stage waits too: the double load always lands, and the belts empty before they stop
		return
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		Hero.step(h, inputs[i] if s.over == 0 else 0)
		h.y = maxf(h.y, 404.0)
	_belts()
	_things()
	_falls()
	_bits()
	_double()
	_hits()
	if s.over == 0 and s.t >= LAST:
		_end(false)

func _end(won: bool) -> void:
	s.over = s.t
	s.won = won
	play("horn")
	for h in s.heroes:
		Hero.cheer(h)

# ---------------------------------------------------------------- the belts

func _belts() -> void:
	s.siren = maxi(s.siren - 1, 0)
	s.ten = maxi(s.ten - 1, 0)
	s.lift.t += 1
	var want: int = 0 if s.t < 420 else 1 if s.t < 840 else 2
	if want != s.stage:
		s.stage = want
		s.siren = 60
		play("siren")
	var goal: float = SPEED[s.stage] if s.t < TRUCK else 0.0
	s.speed = lerpf(s.speed, goal, 0.04)
	var before: float = s.roll
	s.roll += s.speed
	if int(before / 52.0) != int(s.roll / 52.0):
		play("clack")
	for l in s.lamp:
		l.t = maxi(l.t - 1, 0)
	if s.t >= BELTS_OFF:
		return
	for l in s.lines:
		if l.kind == "" and s.t >= l.next - 34:   # the lamp tells first
			l.kind = _choose(l)
			s.lamp[l.side] = {"kind": l.kind, "t": 62}
			play("ping" if l.kind == "sack" else "warn")
		if s.t >= l.next:
			s.made += 1
			s.things.append({"id": s.made, "kind": l.kind, "side": l.side, "x": 34.0 if l.side == 0 else 926.0, "hp": 2 if l.kind == "strap" else 1,
				"hit": 0, "push": 0.0, "wob": 0.0, "vw": 0.0, "torn": 0, "grain": rand_int(0, 999)})
			l.kind = ""
			l.next = s.t + GAP[s.stage] + (6 if s.players == 2 else 0)
			if s.players == 1:   # alone, the work changes side every few things
				l.left -= 1
				if l.left <= 0:
					l.side = 1 - l.side
					l.left = rand_int(2, 3)
					l.next += 26 - 8 * int(s.stage)

func _choose(l: Dictionary) -> String:
	var crate := rand_int(1, 100) <= 56
	if s.made == 0 or s.made == 1 and s.players == 2:
		crate = true
	if l.same >= 2:
		crate = l.last == "sack"
	var kind := "sack" if not crate else "strap" if s.stage > 0 and rand_int(1, 100) <= 25 + 15 * int(s.stage) else "crate"
	var family := "sack" if kind == "sack" else "crate"
	l.same = l.same + 1 if family == l.last else 1
	l.last = family
	return kind

func _things() -> void:
	for k in s.things:
		var way: float = 1.0 if k.side == 0 else -1.0
		k.x += way * s.speed
		k.hit = maxi(k.hit - 1, 0)
		k.push *= 0.82
		# loose cloth: a spring that every roller kicks a little
		k.vw += -k.wob * 0.09 - k.vw * 0.12
		if int(k.x / 38.0) != int((k.x - way * s.speed) / 38.0):
			k.vw += 0.035
		k.wob += k.vw
		if k.torn > 0:
			k.torn += 1
			if k.torn < 70 and k.torn % 3 == 0:
				_bean(k.x + rand_float(-14, 14), BELT_Y + 14.0, TOP + 12.0, way * s.speed + rand_float(-1.2, 1.2), rand_float(0.5, 3.5))
	for k in s.things:
		if (k.side == 0 and k.x > MID - ENDS + 8.0) or (k.side == 1 and k.x < MID + ENDS - 8.0):
			var slot: Array = SLOTS[mini(s.pile.size() + _coming(), 7)]
			var to_x: float = MID + slot[0] if k.kind == "sack" else MID + (-34.0 if k.side == 0 else 34.0)
			var to_z: float = 26.0 + slot[1] * 30.0 if k.kind == "sack" else 26.0 + 30.0 * ceilf(s.pile.size() / 4.0)
			s.falls.append({"k": k, "t": 0, "from": k.x, "to": to_x, "to_z": to_z})
	s.things = s.things.filter(func(k): return k.x <= MID - ENDS + 8.0 if k.side == 0 else k.x >= MID + ENDS - 8.0)

func _coming() -> int:
	var n := 0
	for f in s.falls:
		n += int(f.k.kind == "sack" and f.k.torn == 0)
	return n

func _falls() -> void:
	for i in s.pile.size():
		s.pile[i] *= 0.86
	for f in s.falls:
		f.t += 1
		if f.t < 24:
			continue
		var k: Dictionary = f.k
		if k.kind != "sack":
			_crush(k, f)
		elif k.torn > 0:
			play("flop")
			s.bits.append(_bit("cloth", f.to, BELT_Y + 22, f.to_z, 0.0, 1.0, 40.0))
		else:
			play("thump")
			s.pile.append(0.4)
			for j in s.pile.size() - 1:
				s.pile[j] = maxf(s.pile[j], 0.12)
			if s.worked[k.side if s.players == 2 else 0]:
				_give(k.side, 50, f.to, BELT_Y - f.to_z - 40.0)
			_clean(f.to)
			if s.pile.size() >= 8:
				s.pile.clear()
				s.lift = {"t": 0, "n": 8}
				play("chain")
				_give(k.side, 200, MID, 230.0)
	s.falls = s.falls.filter(func(f): return f.t < 24)

func _crush(k: Dictionary, f: Dictionary) -> void:
	s.worked[k.side if s.players == 2 else 0] = false
	play("miss")
	s.shake = 7.0
	s.streak = 0
	_planks(f.to, BELT_Y + 4, f.to_z, 0.0, 6, 0.8)
	if not s.pile.is_empty():
		s.pile.pop_back()
		for i in 14:
			_bean(f.to + rand_float(-24, 24), BELT_Y + 12, f.to_z, rand_float(-3, 3), rand_float(2, 7))
	s.pops.append({"x": f.to, "y": BELT_Y - f.to_z - 10.0, "t": 0, "n": 0, "bad": true, "size": 40.0})

func _give(side: int, points: int, x: float, y: float) -> void:
	s.score[side if s.players == 2 else 0] += points
	s.pops.append({"x": x, "y": y, "t": 0, "n": points, "bad": false, "size": 0.0})

func _clean(_x: float) -> void:
	s.streak += 1
	if s.streak >= 10:
		s.streak = 0
		s.ten = 70
		play("ten")
		for i in s.players:
			s.score[i] += 500 / int(s.players)
		s.pops.append({"x": MID, "y": 168.0, "t": 0, "n": 500, "bad": false, "size": 0.0})

# ---------------------------------------------------------------- blows

func _hits() -> void:
	for h in s.heroes:
		if Hero.blow(h).is_empty() or h.get("spent", -1) == h.swing:
			continue
		var best := {}   # one swing, one thing: the nearest one ahead
		for k in s.things:
			if k.torn > 0 or k.x < 80.0 or k.x > 880.0:
				continue
			if Hero.touches(h, {}, k.x, HIT_Y, 32.0, TOP, TOP + 64.0) != "" and (best.is_empty() or absf(k.x - h.x) < absf(best.x - h.x)):
				best = k
		var l: Dictionary = s.load
		if l.on and not l.hp.is_empty() and Hero.touches(h, {}, MID, 430.0, 56.0, 0.0, 210.0) != "":
			h.spent = h.swing
			_hit_load(h)
			continue
		if best.is_empty():
			continue
		h.spent = h.swing
		var strong: bool = Hero.blow(h).kind != "punch"
		best.hit = 7
		best.push = h.dir * 15.0
		if best.kind == "sack":
			best.torn = 1
			best.vw = 0.16
			s.hold = 4
			s.shake = 3.0
			s.streak = 0
			play("rip")
			s.score[h.slot] = maxi(s.score[h.slot] - 50, 0)
			for i in 22:
				_bean(best.x + rand_float(-12, 12), BELT_Y + 16, TOP + rand_float(20, 50), h.dir * rand_float(-1, 5) + rand_float(-2, 2), rand_float(2, 8))
			s.pops.append({"x": best.x, "y": BELT_Y - TOP - 34.0, "t": 0, "n": 0, "bad": true, "size": 34.0})
			continue
		best.hp -= 2 if strong else 1
		s.hold = 4
		s.shake = 4.0
		if best.hp > 0:
			play("knock")
			s.pops.append({"x": best.x - h.dir * 24.0, "y": BELT_Y - TOP - 40.0, "t": 0, "n": 0, "bad": false, "size": 26.0})
			continue
		play("crash")
		s.shake = 8.0
		s.things.erase(best)
		_planks(best.x, BELT_Y + 8, TOP + 8.0, h.dir * 3.4, 8, 1.0)
		s.pops.append({"x": best.x, "y": BELT_Y - TOP - 32.0, "t": 0, "n": 100, "bad": false, "size": 58.0})
		s.score[h.slot] += 100
		s.worked[best.side if s.players == 2 else 0] = true
		_clean(best.x)

func _double() -> void:
	var l: Dictionary = s.load
	l.hit = maxi(l.hit - 1, 0)
	l.push *= 0.8
	l.squash *= 0.86
	if s.t > TRUCK - 30 and s.t < SET + 80 and s.t % 20 == 0:
		play("beep")
	if s.t == TRUCK:
		play("motor")
	if s.t == SET:
		l.on = true
		l.squash = 0.12
		s.shake = 9.0
		play("drop")
		for i in 10:
			s.bits.append(_bit("dust", MID + rand_float(-60, 60), 434.0, 4.0, rand_float(-2.5, 2.5), rand_float(0.2, 1.4), rand_float(8, 16)))
	if l.z > 0.0:
		l.vz -= 0.9
		l.z += l.vz
		if l.z <= 0.0:
			l.z = 0.0
			l.squash = 0.2
			play("drop")
	# nobody stands inside the forklift's way or inside the load
	for h in s.heroes:
		if absf(h.y - 430.0) > 34.0 or h.st == "cheer":
			continue
		if s.t > TRUCK and s.t < SET:
			var edge := fork_x() - 205.0
			if h.x > edge and edge < 900.0 and h.x < MID + 200.0 or h.x > edge and h.x > MID + 200.0 and edge < 900.0:
				h.x = maxf(h.x - 14.0, maxf(edge, 340.0))
		elif l.on and not l.hp.is_empty() and absf(h.x - MID) < 78.0:
			h.x += 5.0 if h.x >= MID else -5.0

func _hit_load(h: Dictionary) -> void:
	var l: Dictionary = s.load
	var top: bool = l.hp.size() == 2
	l.hp[0] -= 2 if Hero.blow(h).kind != "punch" else 1
	l.hit = 7
	l.push = h.dir * 13.0
	s.hold = 3
	s.shake = 6.0
	s.score[h.slot] += 20
	var z := 150.0 if top else 60.0
	s.pops.append({"x": MID - h.dir * 46.0, "y": 430.0 - z, "t": 0, "n": 0, "bad": false, "size": 34.0})
	if l.hp[0] > 0:
		play("knock")
		_planks(MID - h.dir * 40.0, 436.0, z, -h.dir * 2.0, 2, 0.6)
		return
	l.hp.pop_front()
	s.hold = 7
	s.shake = 14.0
	play("crash")
	play("drop")
	_planks(MID, 436.0, z - 20.0, h.dir * 1.5, 14, 1.5)
	s.score[h.slot] += 300
	s.pops.append({"x": MID, "y": 430.0 - z, "t": 0, "n": 300, "bad": false, "size": 105.0})
	if l.hp.is_empty():
		s.hold = 9
		play("fanfare")
		var early: int = (LAST - int(s.t)) / 60 * 50
		s.score[h.slot] += early
		for i in 60:
			_bean(MID + rand_float(-30, 30), 440.0, rand_float(20, 90), rand_float(-7, 7), rand_float(6, 16))
		_end(true)

# ---------------------------------------------------------------- loose things

func _bit(kind: String, x: float, y: float, z: float, vx: float, vz: float, size: float) -> Dictionary:
	return {"kind": kind, "x": x, "y": y, "z": z, "vx": vx, "vz": vz, "size": size, "a": rand_float(0, 6), "va": rand_float(-0.3, 0.3), "t": 0, "red": false}

func _bean(x: float, y: float, z: float, vx: float, vz: float) -> void:
	if s.bits.size() < 130:
		s.bits.append(_bit("bean", x, y + rand_float(0, 14), z, vx, vz, rand_float(3.4, 5.0)))

func _planks(x: float, y: float, z: float, push: float, n: int, big: float) -> void:
	for i in n:
		var b := _bit("plank", x + rand_float(-20, 20) * big, y + rand_float(0, 10), z + rand_float(0, 50) * big, push * rand_float(0.3, 1.8) + rand_float(-2.4, 2.4), rand_float(3, 9.5), rand_float(16, 36) * big)
		b.red = i % 3 == 0
		s.bits.append(b)
	for i in n:
		s.bits.append(_bit("straw", x + rand_float(-24, 24) * big, y + 8.0, z + rand_float(10, 50) * big, push * 0.5 + rand_float(-3, 3), rand_float(2, 6), rand_float(8, 15)))

func _bits() -> void:
	for b in s.bits:
		b.t += 1
		b.x += b.vx
		b.z += b.vz
		b.a += b.va
		match b.kind:
			"straw", "cloth":
				b.vx *= 0.95
				b.vz = maxf(b.vz - 0.3, -1.6)
			"dust":
				b.vx *= 0.93
				b.vz *= 0.95
			_:
				b.vz -= 0.55
		if b.z < 3.0 and b.vz < 0.0:
			b.z = 3.0
			b.vz *= -0.38 if b.kind in ["plank", "bean"] else 0.0
			b.vx *= 0.55
			b.va *= 0.4
	s.bits = s.bits.filter(func(b): return b.t < (30 if b.kind == "dust" else 95))

func finished() -> bool:
	return s.over > 0 and s.t >= s.over + ENDING

# ---------------------------------------------------------------- the automatic player

func bot(p: int) -> int:
	var h: Dictionary = s.heroes[p]
	if s.t > TRUCK - 20:
		var side := -1.0 if h.x < MID else 1.0
		if s.load.on and p == 1 and h.x < MID + 80.0:   # one on each side: round the front of the load
			return Kit.DOWN if h.y < 470.0 else Kit.RIGHT
		if s.load.on and h.y > 446.0:
			return Kit.UP
		return _go_hit(h, MID + side * (112.0 if s.load.on else 190.0), -int(side), s.load.on and s.t % 13 == p * 5, Kit.KICK if s.t % 5 == 0 else Kit.PUNCH)
	var best := {}
	var left := 9999.0
	for k in s.things:
		if s.players == 2 and k.side != p:
			continue
		if k.kind == "sack" and k.id % 13 != 6:   # a human mistake now and then
			continue
		if k.torn > 0 or k.kind != "sack" and k.id % 23 == 16:   # and one crate that slips by
			continue
		var way: float = absf(MID - k.x)
		if way < left and way > ENDS + 12.0:
			left = way
			best = k
	if best.is_empty():
		var home := 300.0 if p == 0 else 660.0
		if s.players == 1:
			home = 340.0 if s.lines[0].side == 0 else 620.0
		return _go_hit(h, home, -1 if home < MID else 1, false, 0)
	var out := 1.0 if best.side == 0 else -1.0
	var far: float = (best.x - h.x) * -out
	var stand: float = clampf(best.x + out * 96.0, 150.0, 810.0)
	var strong: bool = best.hp > 1
	var lead: float = s.speed * (10.0 if strong else 5.0)
	var clear := true
	for k in s.things:
		if k != best and k.side == best.side and k.torn == 0 and k.kind == "sack" and (k.x - h.x) * -out > -40.0 and absf(k.x - h.x) < far:
			clear = false
	return _go_hit(h, stand, -int(out), clear and far - lead > 20.0 and far - lead < 112.0, Kit.KICK if strong else Kit.PUNCH)

func _go_hit(h: Dictionary, x: float, face: int, hit: bool, button: int) -> int:
	if hit and h.dir == face and h.last & button == 0:
		return button
	if absf(h.x - x) > 9.0 and not hit:
		return Kit.RIGHT if h.x < x else Kit.LEFT
	if h.dir != face:
		return Kit.RIGHT if face > 0 else Kit.LEFT
	return 0

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var jolt := Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * float(s.shake) * 0.6
	Look.wet_light(c, s)
	for side in 2:
		Look.belt(c, s, side, jolt)
	Look.pallet(c, s, jolt)
	for f in s.falls:
		var u := Kit.span(f.t, 0, 24)
		var x := lerpf(f.from, f.to, Kit.ease_out(u))
		var z: float = TOP + 26.0 * Kit.swell(u * 0.62) - (TOP + 24.0 - float(f.to_z)) * Kit.ease_in(u)
		var turn := (0.75 if f.k.side == 0 else -0.75) * Kit.swell(u)
		Look.thing(c, f.k, Vector2(x, BELT_Y - z) + jolt, turn, s.t)
	for k in s.things:
		var rattle := absf(sin(float(k.x) * 0.165)) * 1.6
		Look.thing(c, k, Vector2(k.x + k.push, BELT_Y - TOP - rattle) + jolt, float(k.push) * 0.012, s.t)
	for side in 2:
		Look.shed(c, s, side, jolt)
	Look.streak(c, s)
	var order := []
	for h in s.heroes:
		order.append([h.y, 0, h])
	if s.load.on:
		order.append([430.0, 1, s.load])
	if s.t >= TRUCK and s.t < SET + 96:
		order.append([431.0, 2, s])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for o in order:
		if o[1] == 0:
			Hero.draw(c, o[2], s.t)
		elif o[1] == 1:
			Look.double(c, s, Vector2(MID, 430.0), jolt)
		else:
			var x := fork_x()
			var up: float = 34.0 * (1.0 - Kit.ease_io(Kit.span(s.t, SET - 16, SET))) + 2.0
			Look.forklift(c, Vector2(x, 431.0), up, s.t)
			if s.t < SET:
				Look.double(c, s, Vector2(x - 128.0, 430.0 - up), Vector2(sin(s.t * 0.7) * 1.5, 0))
	for b in s.bits:
		Look.bit(c, b)
	for p in s.pops:
		Look.pop(c, p)

func make_sounds() -> Dictionary:
	var ding := Synth.mix([Synth.tone(1180, 1178, 0.35, 0.22), Synth.tone(2950, 2940, 0.15, 0.08)])
	var notes := Synth.tone(523, 523, 0.18, 0.3, "triangle")
	for i in 4:
		notes = Synth.after(notes, Synth.tone([659, 784, 1047, 1319][i], [659, 784, 1047, 1319][i], 0.22 if i < 3 else 0.9, 0.3, "triangle"), 0.11 * (i + 1))
	return {
		"clack": Synth.mix([Synth.tone(95, 70, 0.05, 0.2, "triangle"), Synth.hiss(0.025, 0.12, 0.3)]),
		"ping": Synth.tone(620, 620, 0.09, 0.1),
		"warn": Synth.after(Synth.tone(990, 990, 0.06, 0.14, "square"), Synth.tone(990, 990, 0.08, 0.14, "square"), 0.09),
		"siren": Synth.after(Synth.tone(420, 860, 0.45, 0.22, "saw", 0.05), Synth.tone(420, 940, 0.5, 0.22, "saw", 0.05), 0.4),
		"knock": Synth.mix([Synth.tone(310, 120, 0.09, 0.55, "triangle"), Synth.hiss(0.04, 0.4, 0.1), Synth.tone(1850, 1700, 0.12, 0.1)]),
		"crash": Synth.mix([Synth.hiss(0.34, 0.65, 0.35), Synth.tone(170, 55, 0.2, 0.6, "triangle"), Synth.after(Synth.hiss(0.08, 0.35, 0.05), Synth.tone(520, 380, 0.06, 0.2, "triangle"), 0.17)]),
		"rip": Synth.mix([Synth.hiss(0.12, 0.6, 0.0), Synth.after(Synth.hiss(0.05, 0.1, 0.0), Synth.hiss(0.75, 0.28, 0.1), 0.1), Synth.tone(240, 130, 0.35, 0.2, "saw")]),
		"thump": Synth.mix([Synth.tone(105, 48, 0.17, 0.6), Synth.hiss(0.14, 0.2, 0.6)]),
		"flop": Synth.hiss(0.16, 0.25, 0.7),
		"miss": Synth.mix([Synth.hiss(0.3, 0.5, 0.4), Synth.after(Synth.tone(196, 190, 0.16, 0.25, "square"), Synth.tone(139, 131, 0.35, 0.25, "square"), 0.15)]),
		"ten": Synth.after(Synth.after(ding, Synth.tone(1480, 1480, 0.3, 0.22), 0.09), Synth.tone(1980, 1980, 0.6, 0.22), 0.18),
		"chain": Synth.after(Synth.after(Synth.hiss(0.06, 0.35, 0.0), Synth.hiss(0.06, 0.35, 0.0), 0.1), Synth.mix([Synth.tone(130, 300, 0.9, 0.18, "saw", 0.1), ding]), 0.2),
		"beep": Synth.tone(1320, 1320, 0.15, 0.16, "square"),
		"motor": Synth.mix([Synth.tone(48, 74, 1.7, 0.4, "saw", 0.2), Synth.hiss(1.6, 0.12, 0.8)]),
		"drop": Synth.mix([Synth.tone(75, 30, 0.45, 0.85), Synth.hiss(0.22, 0.4, 0.75)]),
		"fanfare": notes,
		"horn": Synth.mix([Synth.tone(147, 146, 1.5, 0.28, "saw", 0.08), Synth.tone(220, 219, 1.5, 0.22, "saw", 0.08), Synth.tone(110, 110, 1.6, 0.3, "triangle", 0.08)]),
	}
