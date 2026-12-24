extends "res://kit/piece.gd"
## DANCE-OFF under the arches of Lapa, in Rio. A party game for two.
## Punch = the point (arm to the sky), Kick = the high kick, Jump = the star jump, Guard = the samba low (hips down, rolling).
## A circle of friends claps the beat, and the clapping is the clock: on every clap all the hands meet, a ring runs
## over the street, and the ring that closes on the tile of the beat lands on it.
##
## Storyboard
##  0.0 s  the circle claps three times, an agogo bell rings the count. The first dancer steps into the light; three
##         tiles appear at the front, an empty ring closing on each one: when it closes, dance.
##  1.5 s  three moves, one on each clap: the hip goes first, the body follows, the pose snaps and holds a moment;
##         each tile shows the little dancer of the move he made, in its colour. Then he points at the other one.
##  3.5 s  her tiles: three blank ones (she must remember) and a star (one of her own). The right move on the clap:
##         the tile turns into the move, a burst, +100. Wrong or late: the step becomes a new dance (the chicken,
##         the sprinkler, jelly knees), and whoever invented the move she missed gets +200.
##  5.5 s  he must give back all four. Her star move, if he misses it, is worth two to her.
##         After a turn with a miss, on the next clap the dancer does the new dance again, winking as if he meant it,
##         and the whole circle copies him. A turn without a miss: the circle jumps.
##  7 s    roles turn. Four rounds, each a little faster; two more friends walk into the circle at every round.
##  28 s   a whistle. The winner leaps into a split, lands in the point, and the whole circle points with him under
##         confetti; the loser sits down on the street and gives a slow clap. A tie: both leap, back to back.
## With one player the other dancer is the piece's own: it slips now and then, and its points go to s.rival.
const COUNT := 3            # claps before the first move
const FIRST := 12
const BEATS := [26, 25, 23, 22]
const ROUNDS := 4
const PASS := 2             # claps between two turns
const KIND := 7             # ticks to each side of the clap that are on the beat
const FAR := 11             # up to here a press belongs to that clap
const ENDING := 156
const GROUND := 440.0
const HOME := [366.0, 594.0]
const FRONT := 36.0         # the dancer on the floor steps in
const MOVES := [16, 32, 64, 256]
const NOISES := ["pa", "dum", "fly", "shaka"]
const COLOURS := [Color("ffd23f"), Color("ff4f5e"), Color("2fd6c4"), Color("b86cff")]
const GOOF := Color("ff9ad5")
const PLACES := 20
const LATE := [10, 7, 13, 4, 16, 1, 19]     # places that fill up as the game goes on
const CLOTHES := [Color("fdf3dc"), Color("e0338f"), Color("2f6fd0"), Color("f39a2c"), Color("f6d23a"), Color("3fae6a"), Color("ffffff")]
const SKINS := [Color("6f4127"), Color("8a5230"), Color("b47a4c"), Color("5a3320"), Color("d9a074")]
const SKIN := [Color("d9a074"), Color("9a5f38")]
const NEUTRAL := {"hip": Vector2(-2, 86), "chest": Vector2(3, 134), "head": Vector2(9, 163), "ha": Vector2(34, 122),
	"hb": Vector2(20, 112), "fa": Vector2(20, 7), "fb": Vector2(-22, 7)}
const DELAY := {"hip": 0, "fa": 0, "fb": 0, "chest": 1, "ha": 2, "hb": 3, "head": 3}   # the hips lead, the head comes last
const STUMBLE := {"hip": Vector2(-10, 80), "chest": Vector2(-18, 128), "head": Vector2(-26, 152), "ha": Vector2(22, 186),
	"hb": Vector2(-46, 176), "fa": Vector2(42, 24), "fb": Vector2(-22, 7)}
const SPLIT := {"hip": Vector2(0, 96), "chest": Vector2(4, 144), "head": Vector2(8, 174), "ha": Vector2(40, 204),
	"hb": Vector2(-34, 204), "fa": Vector2(80, 70), "fb": Vector2(-78, 64)}
const SIT := {"hip": Vector2(-18, 20), "chest": Vector2(-22, 66), "head": Vector2(-14, 96), "ha": Vector2(22, 72),
	"hb": Vector2(16, 68), "fa": Vector2(56, 8), "fb": Vector2(44, 6)}

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Dance-off", "city": "rio", "seconds": 28, "versus": true}

func start() -> void:
	s.luck = rand_int(0, 9999)
	s.rival = 0
	s.over = -1
	s.winner = -1
	s.beats = []        # every clap, in ticks
	s.slots = []        # every move to make: {at, who, kind: lead / add / copy, src, move, maker, res, goof, done}
	s.turns = []
	s.bi = 0            # the next clap
	s.next = 0          # the next slot
	s.show = 0          # the turn whose tiles are on show
	s.pops = []
	s.bursts = []
	s.copy_at = -999    # the circle copies a new dance
	s.copy_act = 4
	s.copy_len = 0
	s.leap_at = -999    # the circle jumps
	s.ai = {"slot": -1, "when": -1, "move": 0}
	var t := FIRST
	for k in COUNT:
		s.beats.append(t)
		t += int(BEATS[0])
	var first: int = s.luck % 2
	for r in ROUNDS:
		var b: int = BEATS[r]
		var lead: int = (first + r) % 2
		for kind in 3:
			var who: int = lead if kind != 1 else 1 - lead
			var n := 3 if kind == 0 else 4
			var a: int = s.slots.size()
			var before: int = a - (3 if kind == 1 else 4)
			s.turns.append({"who": who, "a": a, "n": n, "b": b, "kind": kind, "open": t - b - 3, "miss": 0, "goof": 4})
			for k in n:
				var what := "lead"
				var src := -1
				if kind == 1:
					what = "copy" if k < 3 else "add"
					src = before + k if k < 3 else -1
				elif kind == 2:
					what = "copy"
					src = before + k
				s.slots.append({"at": t, "who": who, "kind": what, "src": src, "move": -1, "maker": who, "res": "", "goof": 4, "done": -1, "off": 0})
				s.beats.append(t)
				t += b
			if r < ROUNDS - 1 or kind < 2:
				for k in PASS:
					s.beats.append(t)
					t += b
	s.end_at = t
	s.men = []
	for i in 2:
		s.men.append({"act": -1, "at": 99, "prev": -1, "prev_at": 0, "last": 0, "proud": false, "oops": false,
			"plan_at": -1, "plan_act": -1, "plan_proud": false, "front": 0.0, "miss_t": 99})
	s.crowd = []
	for k in PLACES:
		if not k in LATE:
			_join(k, true)

func _join(k: int, already: bool) -> void:
	var a := deg_to_rad(140.0 + 260.0 * k / (PLACES - 1))
	var to := Vector2(480.0 + 410.0 * cos(a), 432.0 + 66.0 * sin(a))
	var from_x := to.x if already else (-50.0 if to.x < 480.0 else 1010.0)
	s.crowd.append({"x": from_x, "y": to.y, "to": to.x, "look": rand_int(0, 9999), "place": k})

func finished() -> bool:
	return s.over >= ENDING

func _pts(i: int) -> int:
	return int(s.score[i]) if i < s.players else int(s.rival)

# ---------------------------------------------------------------- the game

func tick(inputs: Array) -> void:
	for list in [s.pops, s.bursts]:
		for one in list:
			one.t += 1
	s.pops = s.pops.filter(func(one): return one.t < 50)
	s.bursts = s.bursts.filter(func(one): return one.t < 20)
	for p in s.crowd:
		p.x += clampf(p.to - p.x, -3.2, 3.2)
	for m in s.men:
		m.at += 1
		m.miss_t += 1
	if s.bi < s.beats.size() and s.t == int(s.beats[s.bi]):
		s.bi += 1
		play("clap")
		if s.bi <= COUNT:
			play("bell")
	if s.over >= 0:
		_party()
		return
	while s.show + 1 < s.turns.size() and s.t >= int(s.turns[s.show + 1].open):
		s.show += 1
		if s.show % 3 == 0:       # a new round: two more friends walk in
			for k in 2:
				_join(LATE[(s.show / 3 - 1) * 2 + k], false)
		play("bell_low")
	var on_floor: int = s.turns[s.show].who
	for i in 2:
		var m: Dictionary = s.men[i]
		m.front += ((1.0 if i == on_floor else 0.0) - m.front) * 0.14
		if s.t == int(m.plan_at):
			_act(i, m.plan_act, m.plan_proud)
			m.plan_at = -1
	var keys := [int(inputs[0]), int(inputs[1]) if s.players > 1 else _rival()]
	for i in 2:
		_hands(i, keys[i])
	if s.next < s.slots.size() and s.t > int(s.slots[s.next].at) + FAR:     # the clap went by with nothing
		_resolve(s.next, -1, 0)
	if s.t >= int(s.end_at):
		_finish()

func _hands(i: int, b: int) -> void:
	var m: Dictionary = s.men[i]
	var pressed: int = b & ~int(m.last)
	m.last = b
	var what := -1
	for k in 4:
		if pressed & int(MOVES[k]):
			what = k
			break
	if what < 0:
		return
	if s.next < s.slots.size():
		var sl: Dictionary = s.slots[s.next]
		var off: int = s.t - int(sl.at)
		if int(sl.who) == i and absi(off) <= FAR:
			_resolve(s.next, what, off)
			return
	if int(m.act) < 4 or int(m.at) > 18:      # a step for the fun of it, out of turn: no points
		_act(i, what)

func _act(i: int, a: int, proud := false, oops := false) -> void:
	var m: Dictionary = s.men[i]
	m.prev = m.act
	m.prev_at = m.at
	m.act = a
	m.at = 0
	m.proud = proud
	m.oops = oops

func _resolve(j: int, what: int, off: int) -> void:
	var sl: Dictionary = s.slots[j]
	var i: int = sl.who
	var turn: Dictionary = s.turns[s.show]
	s.next = j + 1
	sl.off = off
	sl.done = s.t
	if sl.kind != "copy":
		if what < 0:          # nothing on his own clap: he stumbles into some move, late
			what = rand_int(0, 3)
			sl.res = "oops"
			sl.maker = -1
			_act(i, what, false, true)
			s.men[i].miss_t = 0
			play("oops")
		else:
			sl.res = "ok"
			_act(i, what)
			play(NOISES[what])
			_burst(i, what, false)
		sl.move = what
	else:
		var src: Dictionary = s.slots[sl.src]
		var want: int = src.move
		sl.move = want
		sl.maker = src.maker
		if what == want and absi(off) <= KIND:
			sl.res = "ok"
			_act(i, want)
			play(NOISES[want])
			_burst(i, want, true)
			_points(i, 100)
		else:                  # the missed step becomes a new dance
			var g := 4 + rand_int(0, 2)
			sl.res = "miss"
			sl.goof = g
			turn.miss += 1
			turn.goof = g
			_act(i, g)
			s.men[i].miss_t = 0
			play("goof")
			if int(sl.maker) >= 0 and int(sl.maker) != i:
				_points(int(sl.maker), 200)
	if j + 1 == int(turn.a) + int(turn.n) and j + 1 < s.slots.size():     # the last move of a turn: the next clap
		var m: Dictionary = s.men[i]
		m.plan_at = int(sl.at) + int(turn.b)
		if int(turn.miss) > 0:            # he meant it, of course, and the circle copies him
			m.plan_act = turn.goof
			m.plan_proud = true
			s.copy_at = int(m.plan_at) + 2
			s.copy_act = turn.goof
			s.copy_len = int(turn.b) * 2 - 2
		else:
			m.plan_act = 7                # your turn
			m.plan_proud = false
			if int(turn.kind) > 0:
				s.leap_at = m.plan_at
				play("ole")

func _points(i: int, n: int) -> void:
	if i < s.players:
		s.score[i] += n
	else:
		s.rival += n
	var above := 0
	for one in s.pops:
		if int(one.who) == i and int(one.t) < 24:
			above += 1
	s.pops.append({"x": _x(i), "y": GROUND - 205.0 - 26.0 * above, "t": 0, "n": n, "who": i})

func _x(i: int) -> float:
	return float(HOME[i]) + (1.0 if i == 0 else -1.0) * FRONT * float(s.men[i].front)

func _burst(i: int, what: int, big: bool) -> void:
	var way := 1.0 if i == 0 else -1.0
	var at: Vector2 = [Vector2(46, -206), Vector2(100, -132), Vector2(0, -250), Vector2(-14, -60)][what]
	s.bursts.append({"x": _x(i) + at.x * way, "y": GROUND + at.y, "t": 0, "c": what, "big": big})

func _finish() -> void:
	s.over = 0
	var a: int = _pts(0)
	var b: int = _pts(1)
	s.winner = 0 if a > b else (1 if b > a else -1)
	play("whistle")
	play("ole")
	s.leap_at = s.t
	for k in LATE:
		var have := false
		for p in s.crowd:
			if int(p.place) == k:
				have = true
		if not have:
			_join(k, false)
	for m in s.men:
		m.plan_at = -1

func _party() -> void:
	s.over += 1
	var o: int = s.over
	if o < 132 and o % 12 == 0:
		play("clap")
	if o == 40:
		play("pa")
		play("ole")
	if o == 30 and s.winner >= 0:
		play("flop")
	if o == 96:
		play("ole")

# ---------------------------------------------------------------- players

## The piece's own dancer, when one plays alone: it decides each move when it becomes its turn, with a slip now and then.
func _rival() -> int:
	if s.next >= s.slots.size():
		return 0
	var sl: Dictionary = s.slots[s.next]
	if int(sl.who) != 1:
		return 0
	if int(s.ai.slot) != s.next:
		s.ai.slot = s.next
		var off := rand_int(-6, 6)
		if rand_int(0, 99) < 9:
			off = rand_int(12, 15) * (1 if rand_int(0, 2) > 0 else -1)
		var m := rand_int(0, 3)
		if sl.kind == "copy":
			var want: int = s.slots[sl.src].move
			m = want if rand_int(0, 99) >= 13 + 2 * s.show / 3 else (want + rand_int(1, 3)) % 4
		s.ai.when = int(sl.at) + off
		s.ai.move = m
	return int(MOVES[s.ai.move]) if s.t == int(s.ai.when) else 0

## Plays either side: on the clap more or less, the right move most of the time. Each side has its own sloppiness.
func bot(p: int) -> int:
	if s.over >= 0 or s.next >= s.slots.size():
		return 0
	var j: int = s.next
	var sl: Dictionary = s.slots[j]
	if int(sl.who) != p:
		return 0
	var key: int = s.luck + j * 131 + p * 977
	var sloppy := 0.07 + 0.09 * Kit.noise(s.luck + p * 7)
	var off := int(round((Kit.noise(key) - 0.5) * 11.0))
	if Kit.noise(key + 5) < sloppy:
		off = 13
	if s.t + 1 != int(sl.at) + off:
		return 0
	var m := int(Kit.noise(key + 9) * 3.99)
	if sl.kind == "copy":
		var want: int = s.slots[sl.src].move
		m = want if Kit.noise(key + 17) > sloppy * 1.2 else (want + 1 + int(Kit.noise(key + 23) * 2.99)) % 4
	return MOVES[m]

# ---------------------------------------------------------------- poses (x forward, y up, feet at 0)

func _hold(a: int) -> int:
	return 22 if a >= 4 and a <= 6 else 13

func _weight(at: float, d: int, hold: int) -> float:
	return Kit.overshoot(Kit.span(at - d, 0, 5)) * (1.0 - Kit.ease_io(Kit.span(at, hold, hold + 10)))

func _key(a: int, at: float) -> Dictionary:
	match a:
		0:    # the point
			return {"hip": Vector2(-13, 84), "chest": Vector2(8, 136), "head": Vector2(15, 165), "ha": Vector2(44, 200),
				"hb": Vector2(-22, 96), "fa": Vector2(38, 7), "fb": Vector2(-20, 7)}
		1:    # the high kick
			return {"hip": Vector2(8, 92), "chest": Vector2(-14, 136), "head": Vector2(-22, 161), "ha": Vector2(30, 172),
				"hb": Vector2(-54, 146), "fa": Vector2(102, 128), "fb": Vector2(-12, 7)}
		2:    # the star jump
			return {"hip": Vector2(-2, 92), "chest": Vector2(2, 140), "head": Vector2(4, 170), "ha": Vector2(40, 204),
				"hb": Vector2(-36, 202), "fa": Vector2(42, 30), "fb": Vector2(-40, 28)}
		3:    # the samba low, hips rolling
			var roll := sin(at * 0.55) * 9.0
			return {"hip": Vector2(-16 + roll, 56), "chest": Vector2(14 + roll * 0.3, 104), "head": Vector2(26, 132),
				"ha": Vector2(34, 72), "hb": Vector2(8, 64), "fa": Vector2(42, 7), "fb": Vector2(-40, 7)}
		4:    # the chicken: elbows flapping, the head pecking, the bottom out
			var flap := sin(at * 0.9)
			var peck := maxf(sin(at * 0.45), 0.0)
			return {"hip": Vector2(-20, 78), "chest": Vector2(10, 122), "head": Vector2(30 + 18 * peck, 146 - 10 * peck),
				"ha": Vector2(14, 124 + 16 * flap), "hb": Vector2(2, 122 + 16 * flap), "fa": Vector2(26, 40 + 10 * maxf(flap, 0.0)), "fb": Vector2(-20, 7)}
		5:    # the windmill: leaning back on one leg, both arms turning round
			var spin := at * 0.42
			return {"hip": Vector2(-8, 84), "chest": Vector2(-12, 132), "head": Vector2(-14, 160),
				"ha": Vector2(-4, 137) + Vector2(cos(spin), sin(spin)) * 64.0, "hb": Vector2(-14, 137) - Vector2(cos(spin), sin(spin)) * 64.0,
				"fa": Vector2(44, 34), "fb": Vector2(-14, 7)}
		6:    # jelly knees, arms everywhere
			var wob := sin(at * 1.2)
			return {"hip": Vector2(-2 + 16 * wob, 66), "chest": Vector2(4 - 10 * wob, 118), "head": Vector2(8 + 12 * wob, 148),
				"ha": Vector2(50, 150 - 34 * wob), "hb": Vector2(-40, 150 + 34 * wob), "fa": Vector2(30 + 8 * wob, 7), "fb": Vector2(-28 + 8 * wob, 7)}
		7:    # your turn
			return {"hip": Vector2(-8, 86), "chest": Vector2(10, 136), "head": Vector2(16, 164), "ha": Vector2(82, 146),
				"hb": Vector2(-18, 96), "fa": Vector2(30, 7), "fb": Vector2(-22, 7)}
	return NEUTRAL.duplicate()

func _blend(a: Dictionary, b: Dictionary, w: float) -> Dictionary:
	var out := {}
	for k in a:
		out[k] = (a[k] as Vector2).lerp(b[k], w)
	return out

func _staggered(a: Dictionary, b: Dictionary, at: float, hold: int) -> Dictionary:
	var out := {}
	for k in a:
		out[k] = (a[k] as Vector2).lerp(b[k], _weight(at, int(DELAY[k]), hold))
	return out

## Since the last clap, ticks between claps, and how many claps, at tick t.
func _beat_at(t: int) -> Vector3:
	var n: int = s.bi
	while n > 0 and int(s.beats[n - 1]) > t:
		n -= 1
	var last: int = s.beats[n - 1] if n > 0 else -60
	var nxt: int = s.beats[n] if n < s.beats.size() else last + 22
	return Vector3(t - last, maxf(nxt - last, 1.0), n)

## The groove between moves: the hip pumps on every clap, the chest and head follow; a foot taps on the off beat.
func _groove(since: float, gap: float, n: int, clapping: bool) -> Dictionary:
	var p := NEUTRAL.duplicate()
	var side := 1.0 if n % 2 == 0 else -1.0
	var pump := lerpf(-side, side, Kit.ease_io(Kit.span(since, 0, gap * 0.7)))
	var pump_c := lerpf(-side, side, Kit.ease_io(Kit.span(since - 3, 0, gap * 0.7)))
	p.hip += Vector2(6 * pump, -7 * (1.0 - Kit.ease_out(Kit.span(since, 0, 10))))
	p.chest += Vector2(-2.5 * pump_c, -5 * (1.0 - Kit.ease_out(Kit.span(since - 2, 0, 10))))
	p.head += Vector2(-1.5 * pump_c, -4 * (1.0 - Kit.ease_out(Kit.span(since - 4, 0, 10))))
	var lift := 9.0 * Kit.swell(Kit.span(since, gap * 0.25, gap * 0.85))
	if side > 0:
		p.fb.y += lift
	else:
		p.fa.y += lift
	if clapping:
		var close := maxf(Kit.ease_in(Kit.span(since, gap - 7, gap)), 1.0 - Kit.ease_out(Kit.span(since, 0, 7)))
		p.ha = Vector2(44, 112).lerp(Vector2(30, 128), close)
		p.hb = Vector2(-6, 110).lerp(Vector2(26, 126), close)
	else:
		p.ha.y += 5 * pump
		p.hb.y -= 5 * pump
	return p

## Everything about one dancer, `back` ticks ago: {"p", "z", "x", "mood"}. Drawn twice: now, and a little before, for the loose ends.
func _dancer_pose(i: int, back: int) -> Dictionary:
	var m: Dictionary = s.men[i]
	var way := 1.0 if i == 0 else -1.0
	var x: float = _x(i)
	var b := _beat_at(s.t - back)
	var on_floor: bool = int(s.turns[s.show].who) == i
	var p := _groove(b.x, b.y, int(b.z), not on_floor and s.over < 0)
	var z := 0.0
	var mood := 0
	if s.over >= 0:
		return _end_pose(i, back, p, x, way)
	var a: int = m.act
	var at := maxf(float(m.at) - back, 0.0)
	if a >= 0 and at < _hold(a) + 12:
		var from := p
		var pa: int = m.prev
		if pa >= 0:
			var pw := clampf(_weight(float(m.prev_at), 0, _hold(pa)), 0.0, 1.0) * (1.0 - Kit.ease_io(Kit.span(at, 0, 6)))
			if pw > 0.0:
				from = _blend(p, _key(pa, float(m.prev_at)), pw)
		var go := at
		if m.oops:            # late, and nearly falls over first
			from = _blend(from, STUMBLE, Kit.swell(Kit.span(at, 0, 14)))
			go = at - 6.0
		p = _staggered(from, _key(a, go), go, _hold(a))
		if a == 2:
			z = 56.0 * Kit.swell(Kit.span(go, 2, 22))
			p.hip.y -= 12.0 * Kit.swell(Kit.span(go, 21, 28))
		if a >= 4 and a <= 6:
			mood = 2 if int(m.miss_t) - back < 7 and not m.proud else (3 if m.proud else 1)
		elif a != 7:
			mood = 1
	return {"p": p, "z": z, "x": x, "mood": mood}

func _end_pose(i: int, back: int, groove: Dictionary, x: float, way: float) -> Dictionary:
	var o := float(s.over - back)
	var p := groove
	var z := 0.0
	var mood := 1
	var wins: bool = s.winner == i or s.winner < 0
	if wins:
		var to := 480.0 if s.winner >= 0 else 480.0 - way * 62.0
		x = lerpf(x, to, Kit.ease_io(Kit.span(o, 0, 22)))
		var air := Kit.span(o, 10, 40)
		z = 96.0 * Kit.swell(air)
		p = _blend(p, STUMBLE if o < 10 else SPLIT, Kit.ease_out(Kit.span(o, 4, 14)) * (1.0 - Kit.ease_io(Kit.span(o, 36, 42))))
		if o >= 38.0:
			var point := _key(0, o)
			point.hip.x += sin(o * 0.21) * 7.0
			point.chest.x -= sin(o * 0.21 - 0.5) * 3.0
			p = _staggered(p, point, o - 38.0, 999)
			p.hip.y -= 16.0 * Kit.swell(Kit.span(o, 40, 50))
			p.chest.y -= 10.0 * Kit.swell(Kit.span(o, 41, 51))
		if s.winner < 0 and o >= 38.0:
			way = -way
		mood = 1
	else:
		var sit := Kit.ease_in(Kit.span(o, 16, 30))
		x -= way * 46.0 * Kit.ease_io(Kit.span(o, 0, 26))
		p = _blend(p, SIT, sit)
		p.hip.y += 6.0 * Kit.swell(Kit.span(o, 30, 38))
		if o > 44.0:
			var c := Kit.swell(Kit.span(fmod(o - 44.0, 34.0), 0, 10))
			p.ha = Vector2(36, 84).lerp(Vector2(22, 76), c)
			p.hb = Vector2(4, 78).lerp(Vector2(20, 74), c)
			p.head.x += sin(o * 0.09) * 3.0
		mood = 2 if o < 30.0 else 4
	return {"p": p, "z": z, "x": x, "mood": mood, "way": way}

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var b := _beat_at(s.t)
	_floor(c, b)
	var order: Array = s.crowd.duplicate()
	order.sort_custom(func(p, q): return p.y < q.y)
	for p in order:
		if p.y < GROUND:
			_person(c, p, b)
	for i in 2:
		_dancer(c, i)
	for p in order:
		if p.y >= GROUND:
			_person(c, p, b)
	for one in s.bursts:
		Kit.burst(c, Vector2(one.x, one.y), one.t, 58.0 if one.big else 40.0, COLOURS[one.c], int(one.x))
	_tiles(c)
	for one in s.pops:
		var u: float = one.t / 50.0
		var col: Color = Hero.CLOTH[one.who]
		Kit.text(c, "+%d" % one.n, Vector2(one.x, one.y - 46.0 * Kit.ease_out(u)), 30 if one.n > 100 else 24, Color(col.lightened(0.25), 1.0 - Kit.ease_in(u)))
	if s.over >= 0:
		_confetti(c)

## The chalk ring of the circle on the street, the light on whoever dances, and a ring that runs out on every clap.
func _floor(c: CanvasItem, b: Vector3) -> void:
	var mid := Vector2(480, 452)
	c.draw_set_transform(mid, 0.0, Vector2(1, 0.22))
	c.draw_circle(Vector2.ZERO, 300, Color(1, 0.85, 0.95, 0.08))
	for k in 36:
		var a := TAU * k / 36.0
		c.draw_arc(Vector2.ZERO, 300, a, a + 0.1, 3, Color(1, 0.95, 0.9, 0.35), 5)
	var since: int = int(b.x) if s.over < 0 else s.over % 12
	if s.bi > 0 or s.over >= 0:
		var u := Kit.span(since, 0, 16)
		c.draw_arc(Vector2.ZERO, lerpf(150, 320, Kit.ease_out(u)), 0, TAU, 48, Color(1, 0.93, 0.7, 0.55 * (1.0 - u)), 10.0 * (1.0 - u) + 2.0)
	c.draw_set_transform(Vector2.ZERO)
	if s.over < 0:
		for i in 2:
			var lit: float = s.men[i].front
			if lit > 0.02:
				c.draw_set_transform(Vector2(_x(i), GROUND + 4), 0.0, Vector2(1, 0.26))
				c.draw_circle(Vector2.ZERO, 112, Color(1, 0.86, 0.45, 0.2 * lit))
				c.draw_circle(Vector2.ZERO, 84, Color(1, 0.93, 0.62, 0.3 * lit))
				c.draw_set_transform(Vector2.ZERO)

func _dancer(c: CanvasItem, i: int) -> void:
	var now := _dancer_pose(i, 0)
	var then := _dancer_pose(i, 5)
	var way: float = now.get("way", 1.0 if i == 0 else -1.0)
	var p: Dictionary = now.p
	var then_p: Dictionary = then.p
	var z: float = now.z
	var x: float = now.x
	var drift: Vector2 = (then_p.head - p.head) - Vector2(0, z - float(then.z))
	var m: Dictionary = s.men[i]
	var glow := -1
	if s.over < 0 and int(m.act) >= 0 and int(m.act) < 4 and float(m.at) < 16.0:
		glow = m.act
	var down: bool = s.over >= 20 and s.winner >= 0 and s.winner != i
	Kit.shadow(c, Vector2(x, GROUND), 140 if down else 88, z)
	_figure(c, Vector2(x, GROUND - z), way, 1.0, p, Hero.CLOTH[i], Hero.TRIM[i], SKIN[i], Hero.CLOTH[i].darkened(0.4), 3.0, -1 - i, now.mood, drift, glow)
	var act: int = m.act
	if s.over < 0 and act >= 4 and act <= 6 and int(m.at) < 30:     # a new dance: swirls around the body, drops at the first moment
		var mid := Vector2(x + p.chest.x * way, GROUND - z - 110.0)
		var fade := 1.0 - Kit.span(m.at, 22, 30)
		for k in 3:
			var a: float = s.t * 0.16 + TAU * k / 3.0
			c.draw_set_transform(mid, 0.0, Vector2(1, 0.55))
			c.draw_arc(Vector2.ZERO, 92, a, a + 0.9, 8, Color(Kit.INK, 0.6 * fade), 9)
			c.draw_arc(Vector2.ZERO, 92, a, a + 0.9, 8, Color(GOOF.lightened(0.3), fade), 5)
			c.draw_set_transform(Vector2.ZERO)
		if int(m.miss_t) < 16 and not m.proud:
			var u := Kit.span(m.miss_t, 0, 16)
			for k in 4:
				var d := Vector2(cos(-0.4 - 0.75 * k), sin(-0.4 - 0.75 * k))
				var at := Vector2(x + p.head.x * way, GROUND - z - p.head.y) + d * (20.0 + 34.0 * Kit.ease_out(u)) + Vector2(0, 30.0 * u * u)
				Kit.disc(c, at, 5.0 * (1.0 - u * 0.5), Color("9df0ff"), 2.0)
	if s.over < 0 and act == 2 and int(m.at) > 22 and int(m.at) < 40:    # dust where the star jump lands
		var u := Kit.span(m.at, 22, 40)
		for k in 2:
			var side := -1.0 if k == 0 else 1.0
			var puff := Vector2(x + side * (30.0 + 28.0 * Kit.ease_out(u)), GROUND - 6.0 - 10.0 * u)
			c.draw_circle(puff, 11.0 * (0.6 + u), Color(0.93, 0.84, 0.9, 0.55 * (1.0 - u)))
	if m.proud and int(m.at) < 30 and s.over < 0:    # a sparkle on the grin
		var head := Vector2(x + (p.head.x + 12) * way, GROUND - z - p.head.y + 6)
		var u := Kit.span(m.at, 4, 24)
		if u > 0.0 and u < 1.0:
			var r := 12.0 * Kit.swell(u)
			c.draw_line(head + Vector2(-r, 0), head + Vector2(r, 0), Color.WHITE, 3)
			c.draw_line(head + Vector2(0, -r), head + Vector2(0, r), Color.WHITE, 3)

## One body. style < 0: dancer (-1 or -2); style >= 0: someone of the circle, by look.
func _figure(c: CanvasItem, foot: Vector2, way: float, sc: float, p: Dictionary, cloth: Color, trim: Color, skin: Color, legs: Color,
		ol: float, style: int, mood: int, drift: Vector2, glow: int) -> void:
	c.draw_set_transform(foot, 0.0, Vector2(way * sc, sc))
	var hip := _v(p.hip)
	var chest := _v(p.chest)
	var head := _v(p.head)
	var ha := _v(p.ha)
	var hb := _v(p.hb)
	var fa := _v(p.fa)
	var fb := _v(p.fb)
	var dancer := style < 0
	var back_skin := skin.darkened(0.18)
	# back arm and back leg
	var sb := chest + Vector2(-9, 3)
	var eb := Kit.joint(sb, hb, 35, 35, -1)
	Kit.limb(c, sb, eb, 9, 8, back_skin, ol)
	Kit.limb(c, eb, hb, 8, 7, back_skin, ol)
	Kit.disc(c, hb, 9, trim.darkened(0.2) if dancer else back_skin, ol)
	var kb := Kit.joint(hip + Vector2(-7, 0), fb, 43, 43, 1)
	Kit.limb(c, hip + Vector2(-7, 0), kb, 14, 11, legs.darkened(0.2), ol)
	Kit.limb(c, kb, fb, 11, 8, legs.darkened(0.2), ol)
	Kit.limb(c, fb, fb + Vector2(13, 1), 8, 6, trim.darkened(0.3) if dancer else Color("3a2a2a"), ol)
	# front leg
	var ka := Kit.joint(hip + Vector2(6, 0), fa, 43, 43, 1)
	var leg_col := legs
	if glow == 1:
		leg_col = legs.lerp(COLOURS[1], 0.55)
	Kit.limb(c, hip + Vector2(6, 0), ka, 15, 12, leg_col, ol)
	Kit.limb(c, ka, fa, 12, 8, leg_col, ol)
	Kit.limb(c, fa, fa + Vector2(14, 1), 8, 6, trim if dancer else Color("4a3530"), ol)
	if glow == 1:
		c.draw_arc(hip, 104, -1.35, -0.15, 12, Color(COLOURS[1], 0.7), 6)
	# a skirt for some of the circle
	if not dancer and style % 5 == 0:
		Kit.shape(c, PackedVector2Array([hip + Vector2(-14, -10), hip + Vector2(14, -10), hip + Vector2(30, 38), hip + Vector2(-30, 38)]), cloth.lightened(0.15), ol)
	# body
	var body_col := cloth
	if glow == 3:
		body_col = cloth.lerp(COLOURS[3], 0.45)
	Kit.limb(c, hip, chest, 16, 20, body_col, ol)
	if dancer:
		c.draw_line(hip + Vector2(-15, -5), hip + Vector2(15, -5), trim, 6)
		if style == -2:      # flowers on the shirt
			for k in 3:
				c.draw_circle(chest.lerp(hip, 0.25 + 0.25 * k) + Vector2(5 - 6 * k, 0), 3.5, trim)
	if glow == 3:
		for k in 2:
			c.draw_arc(hip, 26 + 10 * k, PI * 0.15, PI * 0.85, 8, Color(COLOURS[3], 0.8), 4)
			c.draw_arc(hip, 26 + 10 * k, PI * 1.15, PI * 1.85, 8, Color(COLOURS[3], 0.8), 4)
	# the loose ends follow late: head band for the first dancer, a pony tail for the second
	if dancer:
		var lag := Vector2(drift.x, -drift.y) * 1.4
		if style == -1:
			for k in 2:
				var tail := PackedVector2Array([head + Vector2(-15, -5), head + Vector2(-29, 1 + k * 7) + lag * 0.5, head + Vector2(-43, 7 + k * 9) + lag])
				c.draw_polyline(tail, Kit.INK, 8)
				c.draw_polyline(tail, trim, 4)
		else:
			var tail := PackedVector2Array([head + Vector2(-12, -14), head + Vector2(-26, -6) + lag * 0.5, head + Vector2(-30, 12) + lag])
			c.draw_polyline(tail, Kit.INK, 15)
			c.draw_polyline(tail, Color("2a1720"), 9)
	Kit.limb(c, chest + (head - chest) * 0.45, head, 7, 7, skin, ol)
	Kit.disc(c, head, 17, skin, ol)
	if dancer:
		if style == -1:
			c.draw_line(head + Vector2(-17, -5), head + Vector2(17, -7), trim, 7)
		else:
			Kit.shape(c, PackedVector2Array([head + Vector2(-18, -2), head + Vector2(-14, -17), head + Vector2(0, -22), head + Vector2(14, -16), head + Vector2(17, -8), head + Vector2(2, -9)]), Color("2a1720"), ol)
			Kit.disc(c, head + Vector2(-10, -16), 5, trim, 2.0)
	else:
		_hat(c, head, style, cloth, ol)
	_face(c, head, mood, dancer)
	# front arm
	var sa := chest + Vector2(7, 3)
	var ea := Kit.joint(sa, ha, 35, 35, -1)
	Kit.limb(c, sa, ea, 10, 9, skin, ol)
	Kit.limb(c, ea, ha, 9, 8, skin, ol)
	Kit.disc(c, ha, 10, trim if dancer else skin, ol)
	if glow == 0:
		var dir := (ha - sa).normalized()
		c.draw_line(ha + dir * 16, ha + dir * 40, COLOURS[0], 5)
		Kit.disc(c, ha, 11, COLOURS[0], ol)
	c.draw_set_transform(Vector2.ZERO)

func _v(p: Vector2) -> Vector2:
	return Vector2(p.x, -p.y)

## mood 0 smile, 1 grin, 2 "oh!", 3 wink and grin, 4 sulking
func _face(c: CanvasItem, head: Vector2, mood: int, big: bool) -> void:
	for k in 2:
		var e := head + Vector2(3.0 + 9.0 * k, -2)
		if mood == 3 and k == 0:
			c.draw_line(e + Vector2(-3, 0), e + Vector2(3, 1), Kit.INK, 2.5)
		elif mood == 4:
			c.draw_line(e + Vector2(-3, 0), e + Vector2(3, 0), Kit.INK, 2.5)
		else:
			c.draw_circle(e, 3.6 if big else 3.0, Color.WHITE)
			c.draw_circle(e + Vector2(1, 0), 1.8, Kit.INK)
	var mouth := head + Vector2(8, 7)
	match mood:
		1, 3:
			c.draw_colored_polygon(PackedVector2Array([mouth + Vector2(-6, -2), mouth + Vector2(7, -3), mouth + Vector2(4, 5), mouth + Vector2(-3, 5)]), Kit.INK)
			c.draw_line(mouth + Vector2(-5, -1), mouth + Vector2(6, -2), Color.WHITE, 2)
		2:
			c.draw_circle(mouth + Vector2(0, 1), 4.5, Kit.INK)
		4:
			c.draw_line(mouth + Vector2(-4, 1), mouth + Vector2(5, 0), Kit.INK, 2.5)
			c.draw_circle(head + Vector2(-12, -10), 3.0, Color("9df0ff"))
		_:
			c.draw_arc(mouth + Vector2(0, -3), 5, 0.3, PI - 0.3, 7, Kit.INK, 2.5)

func _hat(c: CanvasItem, head: Vector2, look: int, cloth: Color, ol: float) -> void:
	match (look / 7) % 4:
		0:    # straw hat
			Kit.limb(c, head + Vector2(-24, -9), head + Vector2(24, -9), 3, 3, Color("e9c777"), ol)
			Kit.shape(c, PackedVector2Array([head + Vector2(-13, -11), head + Vector2(-10, -26), head + Vector2(10, -26), head + Vector2(13, -11)]), Color("e9c777"), ol)
			c.draw_line(head + Vector2(-12, -14), head + Vector2(12, -14), Color("2a1720"), 4)
		1:    # hair up with a hibiscus
			Kit.disc(c, head + Vector2(-8, -16), 12, Color("2a1720"), ol)
			for k in 5:
				var a := TAU * k / 5.0
				c.draw_circle(head + Vector2(6, -14) + Vector2(cos(a), sin(a)) * 5.0, 4.5, Color("ff3f7f"))
			c.draw_circle(head + Vector2(6, -14), 2.5, Color("ffe36b"))
		2:    # cap
			Kit.shape(c, PackedVector2Array([head + Vector2(-17, -6), head + Vector2(-13, -19), head + Vector2(6, -21), head + Vector2(16, -9), head + Vector2(30, -8), head + Vector2(17, -4)]), cloth.darkened(0.2), ol)
		_:    # big round hair
			for a in 6:
				c.draw_circle(head + Vector2(cos(PI + a * PI / 5.0) * 15, sin(PI + a * PI / 5.0) * 13 - 3), 9, Color("2a1720"))

## Someone of the circle: claps on the clap, copies a new dance, jumps for a clean turn, points with the winner.
func _person(c: CanvasItem, p: Dictionary, b: Vector3) -> void:
	var look: int = p.look
	var size := 0.6 + 0.14 * Kit.span(p.y, 366, 474) + 0.05 * Kit.noise(look)
	var way := 1.0 if p.x < 480.0 else -1.0
	var lag := int(Kit.noise(look + 3) * 3.0)
	var since := float(b.x - lag)
	var q := _groove(since, b.y, int(b.z), true)
	var z := 0.0
	var walking: bool = absf(p.to - p.x) > 2.0
	if walking:
		var a: float = s.t * 0.3 + look
		q.fa = Vector2(cos(a) * 22, 7 + maxf(-sin(a), 0) * 12)
		q.fb = Vector2(-cos(a) * 22, 7 + maxf(sin(a), 0) * 12)
		q.ha = Vector2(14 - cos(a) * 18, 104)
		q.hb = Vector2(8 + cos(a) * 18, 104)
		way = 1.0 if p.to > p.x else -1.0
	var ct: int = s.t - int(s.copy_at) - lag * 2
	var copying: bool = ct >= 0 and ct < int(s.copy_len) + 12 and s.over < 0
	if copying:
		q = _staggered(q, _key(s.copy_act, ct), ct, int(s.copy_len) - 8)
	var lt: int = s.t - int(s.leap_at) - lag
	if lt >= 0 and lt < 30:
		var k := Kit.swell(Kit.span(lt, 0, 24))
		z = 30.0 * k
		q.ha = q.ha.lerp(Vector2(26, 196), k)
		q.hb = q.hb.lerp(Vector2(-22, 192), k)
	if s.over >= 0:
		var o: int = s.over - lag * 2
		var hop := absf(sin(o * PI / 12.0))
		if o < 46:
			q.ha = q.ha.lerp(Vector2(28, 196), Kit.ease_out(Kit.span(o, 0, 8)))
			q.hb = q.hb.lerp(Vector2(-24, 190), Kit.ease_out(Kit.span(o, 0, 8)))
			z = 18.0 * hop
		else:
			var star: float = 480.0 if s.winner >= 0 else p.x + 1.0
			way = 1.0 if p.x < star else -1.0
			q = _staggered(q, _key(7 if s.winner >= 0 else 0, o), o - 46, 999)
			z = 6.0 * hop
	var far := 0.22 * (1.0 - Kit.span(p.y, 380, 420))     # the far side of the circle is a little in the shade, the dancers stand out
	var cloth: Color = CLOTHES[look % 7].darkened(far)
	var skin: Color = SKINS[(look / 7) % 5].darkened(far)
	var legs: Color = [Color("3c4470"), Color("fdf3dc"), Color("2b2a3a"), Color("6a4a8a")][(look / 3) % 4].darkened(far)
	Kit.shadow(c, Vector2(p.x, p.y), 60 * size, z)
	var mood := 1 if s.over >= 0 or (lt >= 0 and lt < 30) or copying else 0
	var flash := 0.0
	if not copying and s.over < 0 and s.bi > 0 and since >= 0.0 and since < 5.0 and (lt < 0 or lt >= 30) and not walking:
		flash = 1.0 - since / 5.0
	_little(c, Vector2(p.x, p.y - z), way, size, q, cloth, skin, legs, look, mood, flash)

## A body of the circle, cheaper than a dancer: each limb is one line with round ends, ink first, then colour.
func _little(c: CanvasItem, foot: Vector2, way: float, sc: float, p: Dictionary, cloth: Color, skin: Color, legs: Color, look: int, mood: int, flash: float) -> void:
	c.draw_set_transform(foot, 0.0, Vector2(way * sc, sc))
	var hip := _v(p.hip)
	var chest := _v(p.chest)
	var head := _v(p.head)
	var sb := chest + Vector2(-8, 4)
	var sa := chest + Vector2(6, 4)
	var hb := _v(p.hb)
	var ha := _v(p.ha)
	var fb := _v(p.fb)
	var fa := _v(p.fa)
	var arm_b := PackedVector2Array([sb, Kit.joint(sb, hb, 35, 35, -1), hb])
	var leg_b := PackedVector2Array([hip + Vector2(-6, 0), Kit.joint(hip + Vector2(-6, 0), fb, 43, 43, 1), fb, fb + Vector2(12, 0)])
	var leg_a := PackedVector2Array([hip + Vector2(6, 0), Kit.joint(hip + Vector2(6, 0), fa, 43, 43, 1), fa, fa + Vector2(13, 0)])
	var arm_a := PackedVector2Array([sa, Kit.joint(sa, ha, 35, 35, -1), ha])
	_chain(c, arm_b, 10.0, skin.darkened(0.2))
	_chain(c, leg_b, 14.0, legs.darkened(0.2))
	_chain(c, leg_a, 15.0, legs)
	if look % 5 == 0:     # a wide skirt
		Kit.shape(c, PackedVector2Array([hip + Vector2(-14, -10), hip + Vector2(14, -10), hip + Vector2(30, 38), hip + Vector2(-30, 38)]), cloth.lightened(0.15), 3.0)
	_chain(c, PackedVector2Array([hip, chest]), 32.0, cloth)
	c.draw_line(chest + Vector2(-6, -9), hip + Vector2(-6, 2), cloth.lightened(0.25), 6)
	c.draw_line(chest.lerp(head, 0.4), head, skin, 12)
	c.draw_circle(head, 20, Kit.INK)
	c.draw_circle(head, 17, skin)
	_hat(c, head, look, cloth, 3.0)
	for k in 2:
		c.draw_circle(head + Vector2(3.0 + 9.0 * k, -2), 2.4, Kit.INK)
	if mood == 1:
		c.draw_colored_polygon(PackedVector2Array([head + Vector2(2, 5), head + Vector2(15, 4), head + Vector2(12, 12), head + Vector2(5, 12)]), Kit.INK)
	else:
		c.draw_arc(head + Vector2(8, 4), 5, 0.3, PI - 0.3, 6, Kit.INK, 2.5)
	_chain(c, arm_a, 11.0, skin)
	if flash > 0.0:     # the clap itself, seen
		var mid := (ha + hb) * 0.5
		var r := 16.0 * flash
		c.draw_line(mid + Vector2(-r, 0), mid + Vector2(r, 0), Color(1, 1, 0.85), 4)
		c.draw_line(mid + Vector2(0, -r), mid + Vector2(0, r), Color(1, 1, 0.85), 4)
	c.draw_set_transform(Vector2.ZERO)

func _chain(c: CanvasItem, pts: PackedVector2Array, w: float, col: Color) -> void:
	for k in pts.size():
		c.draw_circle(pts[k], w * 0.5 + 3.0, Kit.INK)
		if k > 0:
			c.draw_line(pts[k - 1], pts[k], Kit.INK, w + 6.0)
	for k in pts.size():
		c.draw_circle(pts[k], w * 0.5, col)
		if k > 0:
			c.draw_line(pts[k - 1], pts[k], col, w)

## The tiles of the turn on show, at the front: what was danced, what must be remembered, the star of one's own.
func _tiles(c: CanvasItem) -> void:
	if s.over >= 0:
		return
	var turn: Dictionary = s.turns[s.show]
	var n: int = turn.n
	var who: int = turn.who
	var gap: int = turn.b
	var appear := Kit.overshoot(Kit.span(s.t, int(turn.open), int(turn.open) + 9))
	if appear <= 0.0:
		return
	var way := 1.0 if who == 0 else -1.0
	for k in n:
		var sl: Dictionary = s.slots[int(turn.a) + k]
		var at := Vector2(480.0 + (k - (n - 1) * 0.5) * 72.0, 506.0)
		var pop := Kit.swell(Kit.span(s.t - int(sl.done), 0, 10)) if int(sl.done) >= 0 else 0.0
		var r := 27.0 * appear * (1.0 + 0.28 * pop)
		var ring := PackedVector2Array()
		for e in 12:
			var a := TAU * (e + 0.5) / 12.0
			ring.append(at + Vector2(cos(a), sin(a) * 0.82) * r)
		var closed := ring.duplicate()
		closed.append(ring[0])
		var base := Color("3a1d48")
		if sl.res == "ok" and sl.kind == "copy":
			base = Color("6b4a18")
		elif sl.res == "miss":
			base = Color("5a2340")
		Kit.shape(c, ring, base, 3.0)
		c.draw_polyline(closed, Hero.CLOTH[who], 3.0)
		if sl.res == "":
			if sl.kind == "add":
				var star := PackedVector2Array()
				var spin: float = s.t * 0.03
				for e in 10:
					var a := spin + TAU * e / 10.0 - PI / 2.0
					star.append(at + Vector2(cos(a), sin(a)) * r * (0.62 if e % 2 == 0 else 0.28))
				Kit.shape(c, star, Color("ffe36b"), 2.0)
			elif sl.kind == "copy":
				c.draw_circle(at, 4.0, Color(1, 1, 1, 0.35))
			else:
				c.draw_circle(at, 6.0, Color(Hero.CLOTH[who], 0.7))
			var due := float(int(sl.at) - s.t)
			if due <= gap and due >= -FAR:
				var u := clampf(due / gap, 0.0, 1.0)
				var rr := r * (1.0 + 1.5 * u)
				c.draw_set_transform(at, 0.0, Vector2(1, 0.82))
				c.draw_arc(Vector2.ZERO, rr, 0, TAU, 28, Kit.INK, 8)
				c.draw_arc(Vector2.ZERO, rr, 0, TAU, 28, Color(1, 1, 1, 0.5 + 0.5 * (1.0 - u)), 4)
				c.draw_set_transform(Vector2.ZERO)
		elif sl.res == "miss":
			_mini(c, at + Vector2(0, r * 0.62), sl.goof, GOOF, 0.24 * appear, way)
		else:
			var tilt: float = 0.3 if sl.res == "oops" else 0.0
			c.draw_set_transform(at, tilt, Vector2.ONE)
			_mini(c, Vector2(0, r * 0.62), sl.move, COLOURS[sl.move], 0.24 * appear, way)
			c.draw_set_transform(Vector2.ZERO)
			if sl.res == "ok" and sl.kind == "copy":
				c.draw_polyline(closed, Color("ffe36b"), 3.0)

## A little dancer in the pose of a move, for a tile.
func _mini(c: CanvasItem, foot: Vector2, a: int, col: Color, sc: float, way: float) -> void:
	var p := _key(a, 8.0)
	var q := {}
	for k in p:
		var v: Vector2 = p[k]
		q[k] = foot + Vector2(v.x * way, -v.y) * sc
	var hip: Vector2 = q.hip
	var chest: Vector2 = q.chest
	var sa: Vector2 = chest + Vector2(0, 3 * sc)
	var bones := [[hip, Kit.joint(hip, q.fa, 43 * sc, 43 * sc, way), q.fa], [hip, Kit.joint(hip, q.fb, 43 * sc, 43 * sc, way), q.fb],
		[sa, Kit.joint(sa, q.ha, 35 * sc, 35 * sc, -way), q.ha], [sa, Kit.joint(sa, q.hb, 35 * sc, 35 * sc, -way), q.hb]]
	for pass_n in 2:
		var w := 9.0 if pass_n == 0 else 4.5
		var colour: Color = Kit.INK if pass_n == 0 else col
		for bone in bones:
			c.draw_polyline(PackedVector2Array(bone), colour, w)
		c.draw_line(hip, chest, colour, w + 4.0)
		c.draw_circle(q.head, 7.0 if pass_n == 0 else 5.0, colour)

func _confetti(c: CanvasItem) -> void:
	for i in 60:
		var t: float = s.over - 6.0 - 24.0 * Kit.noise(i)
		if t < 0.0:
			continue
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := 480.0 + side * (440.0 - (2.0 + 9.0 * Kit.noise(i + 50)) * 30.0 * (1.0 - exp(-t * 0.05)))
		var y := 420.0 - 380.0 * (1.0 - exp(-t * 0.08)) * (0.55 + 0.45 * Kit.noise(i + 90)) + 0.012 * t * t
		var flip := sin(t * 0.3 + i)
		var col: Color = COLOURS[i % 4] if i % 5 != 4 else Color("ff3f7f")
		c.draw_set_transform(Vector2(x + 6.0 * sin(t * 0.12 + i), y), t * 0.1 + i, Vector2(1, flip))
		c.draw_rect(Rect2(-5, -3, 10, 6), col)
		c.draw_set_transform(Vector2.ZERO)

func make_sounds() -> Dictionary:
	var goof := Synth.after(Synth.tone(420, 1250, 0.18, 0.3, "triangle"), Synth.tone(1250, 330, 0.3, 0.3, "triangle"), 0.17)
	var whistle := Synth.tone(2500, 2500, 0.06, 0.25)
	for k in 6:
		whistle = Synth.after(whistle, Synth.tone(2900.0 if k % 2 == 0 else 2500.0, 2700.0, 0.07, 0.25), 0.06 * (k + 1))
	whistle = Synth.after(whistle, Synth.tone(2700, 2650, 0.4, 0.3), 0.46)
	var voices := Synth.mix([Synth.tone(330, 440, 0.32, 0.15, "saw", 0.04), Synth.tone(415, 554, 0.32, 0.13, "saw", 0.04),
		Synth.tone(262, 349, 0.32, 0.13, "triangle", 0.04), Synth.hiss(0.4, 0.22, 0.3)])
	var shaka := Synth.after(Synth.hiss(0.07, 0.4, 0.0), Synth.hiss(0.09, 0.45, 0.0), 0.1)
	return {
		"clap": Synth.mix([Synth.hiss(0.05, 0.55, 0.05), Synth.tone(1400, 900, 0.02, 0.12)]),
		"bell": Synth.mix([Synth.tone(1320, 1318, 0.25, 0.22), Synth.tone(3300, 3290, 0.1, 0.08)]),
		"bell_low": Synth.mix([Synth.tone(880, 878, 0.25, 0.22), Synth.tone(2200, 2190, 0.1, 0.08)]),
		"pa": Synth.mix([Synth.tone(900, 600, 0.07, 0.4, "triangle"), Synth.hiss(0.03, 0.4, 0.1)]),
		"dum": Synth.mix([Synth.tone(120, 55, 0.3, 0.8), Synth.hiss(0.03, 0.25, 0.5)]),
		"fly": Synth.mix([Synth.tone(380, 980, 0.18, 0.3, "triangle"), Synth.hiss(0.18, 0.2, 0.6)]),
		"shaka": shaka,
		"goof": goof,
		"oops": Synth.mix([Synth.tone(320, 150, 0.16, 0.35, "square"), Synth.hiss(0.05, 0.2, 0.4)]),
		"flop": Synth.mix([Synth.tone(140, 60, 0.2, 0.6), Synth.hiss(0.12, 0.3, 0.6)]),
		"ole": Synth.after(voices, Synth.mix([Synth.tone(440, 392, 0.55, 0.17, "saw", 0.03), Synth.tone(554, 494, 0.55, 0.15, "saw", 0.03), Synth.hiss(0.7, 0.3, 0.25)]), 0.22),
		"whistle": whistle,
	}
