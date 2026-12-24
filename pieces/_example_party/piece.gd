extends "res://kit/piece.gd"
## WORKED EXAMPLE of a party game for 2, 3 or 4: the spotlight. Stand in the light, push the others out of it.
## Storyboard: 0-1 s the light is in the middle, everybody runs. Who stands in it alone earns; with company nobody does.
## Every five seconds the light trembles, goes out and opens somewhere else, smaller each time. 21 s, then the best one cheers.
## What it shows: s.players from 1 to 4, places and colours by slot, a rival when somebody plays alone, one winner or a tie.
const PLAY := 21 * 60
const ENDING := 120
const STAY := 300          # ticks the light stays in one place
const WARN := 45           # and how long it trembles before it goes
const STARTS := {2: [220.0, 740.0], 3: [200.0, 480.0, 760.0], 4: [140.0, 360.0, 600.0, 820.0]}

func info() -> Dictionary:
	return {"kind": "bonus", "title": "The spotlight", "city": "rio", "seconds": 21, "versus": true, "players": 4}

func start() -> void:
	s.light = {"x": 480.0, "y": 420.0, "wide": 105.0, "from_x": 480.0, "from_y": 420.0, "t": 0}
	s.holder = -1             # who earns now
	s.points = []
	s.best = []              # who won, when it is over
	s.luck = rand_int(0, 9999)   # who starts where: one place may be better than another, so they turn with each game
	if s.players == 1:       # alone: the second fighter belongs to the piece
		s.rival = 0
		s.heroes.append(Hero.make(1, 740.0, 420.0, -1))   # in s.heroes too: the same fighter in two lists would split in two after restore
	for i in s.heroes.size():
		var place: int = (i + s.luck) % s.heroes.size()
		s.heroes[i].x = STARTS[s.heroes.size()][place]
		s.heroes[i].y = 380.0 + 70.0 * (place % 2)
		s.heroes[i].dir = 1 if s.heroes[i].x < 480.0 else -1
		s.points.append(0)

func tick(inputs: Array) -> void:
	for i in s.heroes.size():
		var hand: int = inputs[i] if i < s.players else _think(i)
		Hero.step(s.heroes[i], hand if s.t < PLAY else 0)
	_part()
	if s.t < PLAY:
		_shove()
		_move_light()
		_earn()
	elif s.t == PLAY:
		var top: int = s.points.max()
		for i in s.heroes.size():
			if s.points[i] == top:
				s.best.append(i)
				Hero.cheer(s.heroes[i])
		play("bell")

## Nobody may hide behind another one: two who share a place slide apart, both by the same.
func _part() -> void:
	for i in s.heroes.size():
		for j in i:
			var a: Dictionary = s.heroes[j]
			var b: Dictionary = s.heroes[i]
			if absf(a.x - b.x) < 44.0 and absf(a.y - b.y) < 18.0:
				var way := 1.0 if b.x > a.x or b.x == a.x and s.luck % 2 == 0 else -1.0
				a.x = clampf(a.x - way * 1.6, Kit.X_EDGE, Kit.W - Kit.X_EDGE)
				b.x = clampf(b.x + way * 1.6, Kit.X_EDGE, Kit.W - Kit.X_EDGE)

func _shove() -> void:
	var blows := []
	for n in s.heroes.size():           # first every blow is seen, from another fighter on each tick, and only then they land
		var a: Dictionary = s.heroes[(n + s.t) % s.heroes.size()]
		for b in s.heroes:
			if a.slot != b.slot and Hero.touches(a, b, b.x, b.y, 22.0, b.z, b.z + 160.0) != "":
				blows.append([a, b])
	for one in blows:
		if Hero.hurt(one[1], 0, one[0].x) == "hit":
			one[1].vx *= 2.6
			one[1].blink = 26
			play("shove")

func _move_light() -> void:
	s.light.t += 1
	if s.light.t < STAY or PLAY - s.t < 120:
		return
	s.light.from_x = s.light.x
	s.light.from_y = s.light.y
	s.light.x = clampf(s.light.x + (1.0 if rand_int(0, 1) == 0 else -1.0) * rand_float(260, 420), 140.0, 820.0)
	if absf(s.light.x - s.light.from_x) < 120.0:
		s.light.x = 960.0 - s.light.x
	s.light.y = rand_float(385, 460)
	s.light.wide = maxf(s.light.wide - 12.0, 66.0)
	s.light.t = 0
	play("click")

func _inside(h: Dictionary) -> bool:
	return Vector2((h.x - s.light.x) / s.light.wide, (h.y - s.light.y) / (s.light.wide * 0.42)).length() < 1.0

func _earn() -> void:
	var inside := []
	for i in s.heroes.size():
		if _inside(s.heroes[i]) and s.heroes[i].st != "hurt":
			inside.append(i)
	var before: int = s.holder
	s.holder = inside[0] if inside.size() == 1 else -1
	if s.holder >= 0:
		if s.holder != before:
			play("mine")
		s.points[s.holder] += 1
	for i in s.players:          # the kit shows s.score, one place for each player
		s.score[i] = s.points[i]
	if s.players == 1:
		s.rival = s.points[1]

func finished() -> bool:
	return s.t >= PLAY + ENDING

func bot(p: int) -> int:
	return _think(p)

## Plays any slot: walks to the light, a little beside it, and shoves whoever stands in front of him. Slower at times.
func _think(i: int) -> int:
	var h: Dictionary = s.heroes[i]
	var own: int = i * 131 + s.luck                      # his character: from the luck of this game, never from his number
	var mood := Kit.noise(int(s.t / 40) * 7 + own)
	if s.t < 20 + int(18.0 * Kit.noise(own)) or mood < 0.16:
		return 0
	for b in s.heroes:
		var ahead: float = (b.x - h.x) * h.dir
		if b.slot != h.slot and ahead > 10.0 and ahead < 105.0 and absf(b.y - h.y) < 28.0 and b.blink == 0 and s.t % 11 == int(11.0 * Kit.noise(own + int(s.t / 60) * 13)):
			return Kit.PUNCH if mood > 0.4 else Kit.KICK
	var to := Vector2(s.light.x + 60.0 * (mood - 0.5), s.light.y + 20.0 * (Kit.noise(own + int(s.t / 90)) - 0.5))
	var out := 0
	if absf(to.x - h.x) > 9.0:
		out |= Kit.RIGHT if to.x > h.x else Kit.LEFT
	if absf(to.y - h.y) > 7.0:
		out |= Kit.DOWN if to.y > h.y else Kit.UP
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, Kit.W, Kit.H), Color(0.05, 0.02, 0.2, 0.42))
	var open := Kit.overshoot(Kit.span(s.light.t, 0, 14))
	var shake := sin(s.t * 1.9) * 5.0 if s.light.t > STAY - WARN and PLAY - s.t > 120 else 0.0
	var at := Vector2(s.light.x + shake, s.light.y)
	var wide: float = s.light.wide * open
	var tint: Color = Color("fff3c4") if s.holder < 0 else Hero.CLOTH[s.heroes[s.holder].slot].lightened(0.35)
	c.draw_colored_polygon(PackedVector2Array([Vector2(at.x - 14, -5), Vector2(at.x + 14, -5), Vector2(at.x + wide, at.y), Vector2(at.x - wide, at.y)]), Color(tint, 0.2))
	c.draw_set_transform(at, 0.0, Vector2(1.0, 0.42))
	c.draw_circle(Vector2.ZERO, wide, Color(tint, 0.5))
	c.draw_arc(Vector2.ZERO, wide, 0, TAU, 48, tint, 5)
	c.draw_set_transform(Vector2.ZERO)
	var order: Array = s.heroes.duplicate()
	order.sort_custom(func(a, b): return a.y < b.y)
	for h in order:
		Hero.draw(c, h, s.t)
	if s.t < 90:                 # everybody finds his own fighter first
		for h in s.heroes:
			var hop := 6.0 * absf(sin(s.t * 0.12))
			var tip := Vector2(h.x, h.y - h.z - 206.0 - hop)
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[h.slot])
	if s.t >= PLAY:
		for i in s.best:
			var h: Dictionary = s.heroes[i]
			Kit.burst(c, Vector2(h.x, h.y - 230.0), (s.t + i * 5) % 26, 46.0, Hero.CLOTH[h.slot], i)

func make_sounds() -> Dictionary:
	return {
		"shove": Synth.mix([Synth.tone(210, 80, 0.12, 0.5), Synth.hiss(0.06, 0.4, 0.3)]),
		"click": Synth.after(Synth.tone(300, 260, 0.05, 0.3, "square"), Synth.tone(520, 520, 0.12, 0.25), 0.1),
		"mine": Synth.tone(660, 880, 0.12, 0.25, "triangle"),
		"bell": Synth.mix([Synth.tone(880, 878, 1.2, 0.35), Synth.tone(2217, 2210, 0.7, 0.2)]),
	}
