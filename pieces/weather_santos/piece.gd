extends "res://kit/piece.gd"
## STORM over the port.
## Always   three depths of rain. Far: grey threads over the harbour. Middle: every drop has its own place on the floor and
##          breaks there, a crown on the stone, a wide ring in a puddle. Near: a few long streaks close to the eye.
## Breath   the rain grows and rests every few seconds (decided in tick); the drops lean more when it grows.
## 2.7 s    a cloud glows from inside; a quarter of a second later the bolt grows down with its branches. Six ticks after it
##          ONE soft light covers the port and dies slowly, the puddles shine last. The thunder comes a second later.
## Safety   one flash for each bolt, at most a third of white, never two bolts in less than four seconds.
const ROAD := 1560.0
const SIDE := 300.0
const GLOW := 16        # ticks of glow in the cloud before the bolt
const FLOOR := 356.0
## Wet street, not obstacles: wide puddles only along the far edge, under the quay; where people fight only small thin films.
const PUDDLES: Array[Vector3] = [Vector3(150, 362, 92), Vector3(700, 360, 80), Vector3(1230, 363, 100),
	Vector3(330, 404, 30), Vector3(560, 452, 24), Vector3(890, 418, 28), Vector3(1040, 474, 22), Vector3(1380, 430, 30),
	Vector3(40, 466, 22), Vector3(1500, 392, 26)]
const WIDE := 60.0      # a puddle this wide or wider lies at the far edge; smaller ones are thin films

## How flat a puddle lies: the small ones are thinner.
func _flat(r: float) -> float:
	return 0.2 if r >= WIDE else 0.13

func info() -> Dictionary:
	return {"kind": "weather", "title": "Storm", "city": "santos", "seconds": 20}

func start() -> void:
	s.power = 0.45      # how hard it rains, 0 to 1
	s.goal = 0.8
	s.turn = 130        # when the goal changes
	s.bolt = -1000      # the tick of the last bolt
	s.next = 165
	s.shape = 1
	s.where = 400.0
	s.late = 60

func tick(_inputs: Array) -> void:
	var now: int = s.t
	s.power = lerpf(s.power, s.goal, 0.018)
	if now == s.turn:
		var strong: bool = s.goal < 0.55
		s.goal = rand_float(0.75, 1.0) if strong else rand_float(0.2, 0.42)
		s.turn = now + rand_int(130, 260)
		if strong:
			play("pour")
	if now == s.next - GLOW:
		s.shape = rand_int(0, 99999)
		s.where = rand_float(130.0, 830.0)
		s.late = rand_int(45, 80)
	if now == s.next:
		s.bolt = now
		s.next = now + rand_int(270, 420)
		play("crack")
	if now == s.bolt + s.late:
		play("thunder")

func _place(x: float, depth := 1.0) -> float:
	return fposmod(x - view_x * depth + SIDE, ROAD) - SIDE

## The one light of a bolt: up in 5 ticks, down in 45.
func _flash(delay := 0.0) -> float:
	var age: float = s.t - s.bolt - 6 - delay
	return Kit.span(age, 0, 5) * pow(1.0 - Kit.span(age, 5, 50), 2.0)

func _ellipse(c: CanvasItem, at: Vector2, r: float, col: Color, width: float) -> void:
	c.draw_set_transform(at, 0.0, Vector2(1.0, 0.27))
	c.draw_arc(Vector2.ZERO, r, 0.0, TAU, 9 if light else 18, col, width)
	c.draw_set_transform(Vector2.ZERO)

func _puddle(c: CanvasItem, k: int, grow: float, far: Color, near: Color) -> void:
	var p := PUDDLES[k]
	var x := _place(p.x)
	if x < -150.0 or x > 1110.0:
		return
	var edge := PackedVector2Array()
	var tones := PackedColorArray()
	for i in 22:
		var a := TAU * i / 22.0
		var r := p.z * grow * (1.0 + 0.13 * sin(a * 2.0 + k) + 0.09 * sin(a * 3.0 + k * 2.1) + 0.04 * sin(a * 5.0 + k))
		edge.append(Vector2(x, p.y) + Vector2(cos(a) * r, sin(a) * r * _flat(p.z)))
		tones.append(far.lerp(near, 0.5 + 0.5 * sin(a)))     # the far side holds the sky, the near side the dark street
	c.draw_polygon(edge, tones)

## Is this place of the street under water? The width of that puddle, or 0.
func _wet(x: float, y: float) -> float:
	for p in PUDDLES:
		var dx := (fposmod(x, ROAD) - p.x) / p.z
		var dy := (y - p.y) / (p.z * _flat(p.z))
		if dx * dx + dy * dy < 0.72:
			return p.z
	return 0.0

func _threads(c: CanvasItem) -> void:
	var lean := 0.10 + 0.16 * float(s.power)
	var lines := PackedVector2Array()
	for i in (34 if light else 150):
		if Kit.noise(i + 50) > 0.35 + 0.65 * float(s.power):
			continue
		var speed := 11.0 + 5.0 * Kit.noise(i)
		var run: float = Kit.noise(i + 9) * 7000.0 + s.t * speed
		var turn := int(run / 400.0)
		var y := fposmod(run, 400.0) - 40.0
		var x := fposmod(Kit.noise(i * 17 + turn * 71) * 1100.0 - view_x * 0.35 - y * lean, 1100.0) - 70.0
		var long := 13.0 + 12.0 * Kit.noise(i + 4)
		lines.append(Vector2(x, y))
		lines.append(Vector2(x - long * lean, y + long))
	if lines.size() > 1:
		c.draw_multiline(lines, Color(0.72, 0.74, 0.95, 0.38), 1.2)

func _drops(c: CanvasItem) -> void:
	var lean := 0.10 + 0.16 * float(s.power)
	var streaks := PackedVector2Array()
	var beads := PackedVector2Array()
	for i in (44 if light else 190):
		var fall := 24.0
		var whole := fall + 26.0 + 22.0 * Kit.noise(i + 1)
		var clock: float = s.t + Kit.noise(i + 2) * 900.0
		var n := i * 37 + int(clock / whole) * 911
		if Kit.noise(n + 3) > 0.25 + 0.75 * float(s.power):
			continue
		var age := fposmod(clock, whole)
		var road := Kit.noise(n + 4) * ROAD
		var ground := FLOOR - 6.0 + 180.0 * Kit.noise(n + 5)
		if i % 4 == 0:      # these find a puddle
			var p := PUDDLES[n % PUDDLES.size()]
			road = p.x + (Kit.noise(n + 6) - 0.5) * p.z * 1.2
			ground = p.y + (Kit.noise(n + 7) - 0.5) * p.z * _flat(p.z)
		var x := _place(road)
		if x < -20.0 or x > 980.0:
			continue
		var near := (ground - FLOOR) / 180.0
		if age < fall:
			var up := (fall - age) * 24.0
			var long := 24.0 + 16.0 * near
			streaks.append(Vector2(x + (up + long) * lean, ground - up - long))
			streaks.append(Vector2(x + up * lean, ground - up))
			continue
		var u := (age - fall) / (whole - fall)
		var pool := _wet(road, ground)
		if pool > 0.0:      # rings, a little smaller in a small puddle
			var ring := minf(1.0, pool / 40.0)
			_ellipse(c, Vector2(x, ground), 3.0 + (15.0 + 17.0 * near) * ring * Kit.ease_out(u), Color(0.86, 0.9, 1.0, 0.75 * (1.0 - u)), 2.6)
			if u > 0.18 and not light:
				_ellipse(c, Vector2(x, ground), 1.0 + (9.0 + 9.0 * near) * ring * Kit.ease_out(u - 0.18), Color(0.86, 0.9, 1.0, 0.5 * (1.0 - u)), 2.2)
		if u < 0.5:         # the crown: beads jump out and fall back
			var v := u * 2.0
			for k in (2 if light else 4):
				var way := (k - 1.5) * (4.0 + 5.0 * near)
				if light:
					way = (k * 2 - 1) * (5.0 + 5.0 * near)
				var bead := Vector2(x + way * (0.4 + v), ground - (9.0 + 11.0 * near) * 4.0 * v * (1.0 - v) * (0.7 + 0.5 * Kit.noise(n + k)))
				beads.append(bead)
				beads.append(bead + Vector2(way * 0.12, 2.6))
	if streaks.size() > 1:
		c.draw_multiline(streaks, Color(0.8, 0.84, 1.0, 0.5), 1.8)
	if beads.size() > 1:
		c.draw_multiline(beads, Color(0.92, 0.95, 1.0, 0.85), 2.4)

## A broken line from a to b, grown to `u` of its length, thick at the root.
func _crooked(c: CanvasItem, a: Vector2, b: Vector2, n: int, u: float, wide: float, alpha: float, deep: int) -> void:
	var steps := 11 if deep == 0 else 6
	var side := (b - a).orthogonal().normalized()
	var line := PackedVector2Array([a])
	for i in range(1, steps + 1):
		var v := float(i) / steps
		if v > u:
			break
		var p := a.lerp(b, v) + side * (Kit.noise(n + i * 7) - 0.5) * (a.distance_to(b) * (0.24 if deep == 0 else 0.3))
		line.append(p)
		if deep < 2 and Kit.noise(n + i * 13) > (0.45 if deep == 0 else 0.7) and i < steps - 1 and not (light and deep > 0):
			var way := (b - a).rotated((0.55 + 0.4 * Kit.noise(n + i)) * (1.0 if Kit.noise(n + i * 3) > 0.5 else -1.0)) * (0.3 + 0.25 * Kit.noise(n + i * 5))
			_crooked(c, p, p + way, n + i * 101, Kit.span(u, v, minf(v + 0.4, 1.0)), wide * 0.5, alpha * 0.85, deep + 1)
	if line.size() < 2:
		return
	if not light:
		c.draw_polyline(line, Color(0.62, 0.5, 1.0, 0.22 * alpha), wide * 4.5)
	c.draw_polyline(line, Color(0.8, 0.74, 1.0, 0.65 * alpha), wide * 1.9)
	c.draw_polyline(line, Color(1.0, 0.98, 1.0, alpha), wide)

func _sky(c: CanvasItem) -> void:
	var to: float = s.next - s.t
	var age: float = s.t - s.bolt
	var glow := 0.0
	if to <= GLOW and to >= 0.0:
		glow = Kit.ease_in(1.0 - to / GLOW)
	elif age < 40.0:
		glow = 1.0 - age / 40.0
	var x: float = s.where - view_x * 0.12
	if glow > 0.0:
		for k in 6:
			c.draw_set_transform(Vector2(x + (Kit.noise(s.shape + k) - 0.5) * 60.0, 22.0), 0.0, Vector2(1.0, 0.36))
			c.draw_circle(Vector2.ZERO, 50.0 + k * 34.0, Color(0.85, 0.74, 1.0, 0.085 * glow))
		c.draw_set_transform(Vector2.ZERO)
	if age < 34.0:
		var n: int = s.shape
		var foot := Vector2(x + (Kit.noise(n + 1) - 0.5) * 190.0, 205.0 + 45.0 * Kit.noise(n + 2))
		_crooked(c, Vector2(x, 6.0), foot, n, Kit.span(age, -1, 5), 3.4 * (1.0 - 0.6 * Kit.span(age, 8, 34)), 1.0 - Kit.span(age, 12, 34), 0)

func draw(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, Kit.W, Kit.H), Color(0.05, 0.05, 0.2, 0.2 + 0.12 * float(s.power)))
	_sky(c)
	_threads(c)
	var lit := _flash()
	if lit > 0.0:
		c.draw_rect(Rect2(0, 0, Kit.W, Kit.H), Color(0.82, 0.8, 1.0, 0.27 * lit))
	var shine := maxf(lit, _flash(9.0))
	for k in PUDDLES.size():
		var p := PUDDLES[k]
		var film := 1.0 if p.z >= WIDE else 0.7      # a small one is only a sheen on the stone, with no dark rim
		var dark := Color(0.09, 0.07, 0.18, 0.55)
		if p.z >= WIDE:
			_puddle(c, k, 1.05, dark, dark)
		var sky := Color(0.42, 0.33, 0.62, 0.78 * film).lerp(Color(0.86, 0.84, 1.0, 0.85 * film), shine * 0.55)
		var deep := Color(0.13, 0.11, 0.26, 0.72 * film).lerp(Color(0.55, 0.52, 0.78, 0.8 * film), shine * 0.4)
		_puddle(c, k, 0.97, sky, deep)
		var x := _place(p.x)
		if x > -150.0 and x < 1110.0 and not light:      # the orange of the horizon lies in the water
			for j in (3 if p.z >= WIDE else 1):
				var wide := p.z * (0.52 - 0.13 * j)
				var off := sin(s.t * 0.06 + j * 1.9 + k) * 5.0 + p.z * 0.12
				var y := p.y - p.z * _flat(p.z) * 0.375 + j * p.z * 0.06
				var glow := Color(1.0, 0.66, 0.36, (0.42 + 0.35 * shine) * film)
				for d in 3:             # broken by the rings: three dashes that drift apart and close again
					var a := -1.0 + d * 0.6 + 0.07 * sin(s.t * 0.09 + d * 2.3 + j + k)
					var b := a + 0.42 - 0.12 * Kit.noise(k * 9 + j * 3 + d)
					c.draw_line(Vector2(x + off + wide * a, y), Vector2(x + off + wide * b, y), glow, 2.0 - 0.4 * j)
	_drops(c)

func draw_front(c: CanvasItem) -> void:
	var lean := 0.12 + 0.18 * float(s.power)
	for i in (4 if light else 13):
		if Kit.noise(i + 850) > 0.3 + 0.7 * float(s.power):
			continue
		var run: float = Kit.noise(i + 800) * 9000.0 + s.t * (31.0 + 8.0 * Kit.noise(i + 810))
		var turn := int(run / 900.0)
		var y := fposmod(run, 900.0) - 150.0
		var x := fposmod(Kit.noise(i * 19 + turn * 83 + 820) * 1300.0 - view_x * 1.3 - y * lean, 1300.0) - 100.0
		c.draw_line(Vector2(x, y), Vector2(x - 85.0 * lean, y + 85.0), Color(0.86, 0.9, 1.0, 0.24), 2.6)

func make_sounds() -> Dictionary:
	var roll := Synth.hiss(2.6, 0.55, 0.97)
	roll = Synth.after(roll, Synth.hiss(1.9, 0.4, 0.96), 0.45)
	return {
		"pour": Synth.hiss(2.8, 0.13, 0.35),
		"crack": Synth.mix([Synth.hiss(0.16, 0.22, 0.05), Synth.tone(1900, 200, 0.09, 0.08, "saw")]),
		"thunder": Synth.mix([roll, Synth.tone(62, 30, 1.8, 0.4, "sine", 0.08)])}
