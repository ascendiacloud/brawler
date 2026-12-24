extends "res://kit/piece.gd"
## CONFETTI over the arches.
## Always   paper falls, each piece turning on its own: bright side, thin edge, dark side. It lands, lies a while, fades.
## 0.8 s    the first streamer is thrown from above: the roll flies ahead, the ribbon opens behind it, sinks and stays.
## 2.5 s    a fuse spits at the bottom of the screen, half a second later two cannons fire from below the edge: a fan of
##          paper goes up fast, stops in the air and comes down slowly for six seconds.
## then     streamers every one or two seconds, a cannon every seven to ten. The paper already in the air jumps with the shot.
## Pieces have places in the street, so they stay where they fell when the camera walks. The street repeats every ROAD px,
## always outside the picture.
const ROAD := 1500.0
const SIDE := 470.0      # longer than the longest flight of a streamer (430 px) with its curl, roll and shadow
const FUSE := 32
const DRAG := 0.055
const PAPER: Array[Color] = [Color("ffd42e"), Color("ff4f8b"), Color("28c4e8"), Color("7ddc3c"), Color("ff7a2b"), Color("fff4dc"), Color("a95cf0")]

func info() -> Dictionary:
	return {"kind": "weather", "title": "Confetti", "city": "rio", "seconds": 20}

func start() -> void:
	s.shots = []        # {t: tick of the bang, x: place, n: number for the shapes}
	s.next_shot = 150
	s.ribbons = []      # {t, x, y, dir, tint, far}
	s.next_ribbon = 48

func tick(_inputs: Array) -> void:
	var now: int = s.t
	if now == s.next_shot:
		s.shots.append({"t": now + FUSE, "x": rand_float(0.0, ROAD), "n": rand_int(0, 9999)})
		s.next_shot = now + rand_int(430, 600)
		play("fuse")
	for shot: Dictionary in s.shots:
		if now == shot.t:
			play("bang")
	if now == s.next_ribbon:
		s.ribbons.append({"t": now, "x": rand_float(0.0, ROAD), "y": rand_float(362.0, 500.0), "dir": rand_int(0, 1) * 2 - 1,
			"tint": rand_int(0, 6), "far": rand_float(280.0, 430.0)})
		s.next_ribbon = now + rand_int(45, 110)
		play("whirr")
	if not s.shots.is_empty() and now - s.shots[0].t > 700:
		s.shots.pop_front()
	if not s.ribbons.is_empty() and now - s.ribbons[0].t > 520:
		s.ribbons.pop_front()

## Where a place of the street is on the screen. The street wraps around outside the picture. Something that reaches
## to the right (way > 0) wraps SIDE px out on the left, something that reaches to the left SIDE px out on the right,
## so it never wraps in sight; what stays in place wraps half way out on each side, as before.
func _place(x: float, way := 0.0) -> float:
	var low := -0.5 * (ROAD - Kit.W)
	if way > 0.0:
		low = -SIDE
	elif way < 0.0:
		low = Kit.W + SIDE - ROAD
	return fposmod(x - view_x - low, ROAD) + low

## One paper. turn: how it stands to the light. The two sides have different tones; edge on, it is a thin line.
func _paper(c: CanvasItem, at: Vector2, size: float, angle: float, turn: float, tint: int, alpha: float) -> void:
	var face := cos(turn)
	var col := PAPER[tint % 7]
	if face < 0.0:
		col = col.darkened(0.48)
	elif face > 0.86:
		col = col.lightened(0.55)     # the flash of the sun
	col.a = alpha
	var across := Vector2.from_angle(angle) * size * maxf(absf(face), 0.14)
	var along := Vector2.from_angle(angle + 1.35) * size * (0.62 if tint % 2 == 0 else 1.05)
	c.draw_set_transform_matrix(Transform2D(across, along, at))
	c.draw_rect(Rect2(-0.5, -0.5, 1, 1), col)

func _lying(c: CanvasItem, at: Vector2, size: float, n: int, alpha: float) -> void:
	var col := PAPER[n % 7].darkened(0.48 if n % 3 == 0 else 0.1)
	col.a = alpha
	c.draw_set_transform_matrix(Transform2D(Vector2(size, size * 0.12), Vector2(size * 0.4 * (Kit.noise(n) - 0.5), size * 0.34), at))
	c.draw_rect(Rect2(-0.5, -0.5, 1, 1), col)

## How much the paper in the air is thrown up by the last bang.
func _jolt(k: int) -> float:
	var out := 0.0
	for shot: Dictionary in s.shots:
		var age: float = s.t - shot.t - k % 9
		if age > 0.0 and age < 150.0:
			out += Kit.ease_out(Kit.span(age, 0, 26)) * (1.0 - Kit.ease_io(Kit.span(age, 26, 150)))
	return out

func _rain(c: CanvasItem, from: int, many: int, big: float, near: bool) -> void:
	for i in range(from, from + many):
		var fall := 260.0 + 190.0 * Kit.noise(i)
		var rest := 150.0
		var clock: float = s.t + Kit.noise(i + 700) * 5000.0
		var turn := int(clock / (fall + rest))
		var age := fposmod(clock, fall + rest)
		var n := i * 31 + turn * 977
		var ground := 358.0 + 150.0 * Kit.noise(n + 1)
		if near:
			ground = 575.0
		var x := _place(Kit.noise(n + 2) * ROAD)
		if x < -30.0 or x > 990.0:
			continue
		var size := big * (0.75 + 0.5 * Kit.noise(n + 3)) * (0.7 + 0.5 * (ground - 358.0) / 150.0)
		if age < fall:
			var u := age / fall
			var loose := minf(1.0, (1.0 - u) * 5.0)
			var speed := 0.05 + 0.05 * Kit.noise(n + 4)
			# it slides sideways while flat and drops while edge on
			var sway := sin(age * speed + n) * (16.0 + 22.0 * Kit.noise(n + 5)) * loose
			var y := lerpf(-30.0, ground, u) + cos((age * speed + n) * 2.0) * 7.0 * loose - 60.0 * _jolt(i) * loose
			_paper(c, Vector2(x + sway, y), size, sin(age * speed + n) * 0.9 + n, age * speed * 2.6 + n, n, 1.0)
		elif not near:
			_lying(c, Vector2(x, ground), size, n, 0.85 * (1.0 - Kit.span(age - fall, 90, rest)))

func _shot(c: CanvasItem, shot: Dictionary) -> void:
	var age: float = s.t - shot.t
	var first: int = shot.n
	for side in 2:
		var x0: float = shot.x + side * ROAD * 0.5
		var mouth := Vector2(_place(x0), 552.0)
		if age < 0.0:       # the fuse
			for k in 7:
				var a := -PI * (0.15 + 0.7 * Kit.noise(k * 7 + int(s.t / 2)))
				var tip := mouth + Vector2.from_angle(a) * (22.0 + 40.0 * Kit.noise(k + int(s.t / 2) * 11))
				c.draw_line(mouth, tip, Color(1.0, 0.85, 0.35, 0.8), 2.5)
			continue
		if age < 10.0:      # tongue of light
			var k := 1.0 - age / 10.0
			c.draw_colored_polygon(PackedVector2Array([mouth + Vector2(-26, 0), mouth + Vector2(-70 * k - 8, -170 * k - 20),
				mouth + Vector2(0, -250 * k - 30), mouth + Vector2(70 * k + 8, -170 * k - 20), mouth + Vector2(26, 0)]), Color(1.0, 0.93, 0.6, 0.75 * k))
		if age < 80.0:      # smoke rolls out and thins
			var u := age / 80.0
			for k in (3 if light else 8):
				var a := -PI * (0.2 + 0.6 * k / 7.0)
				var p := mouth + Vector2.from_angle(a) * Kit.ease_out(u) * (70.0 + 60.0 * Kit.noise(first + k)) + Vector2(0, -20.0 * u)
				c.draw_circle(p, (10.0 + 30.0 * Kit.ease_out(u)) * (0.7 + 0.5 * Kit.noise(first + k + 40)), Color(0.98, 0.86, 0.95, 0.17 * (1.0 - u)))
		for i in (24 if light else 74):
			var n := first + i * 13 + side * 5003
			var ground := 358.0 + 145.0 * Kit.noise(n + 1)
			var aim := -PI * 0.5 + (Kit.noise(n + 2) - 0.5) * 1.05
			var push := Vector2.from_angle(aim) * (13.0 + 18.0 * Kit.noise(n + 3))
			var sink := 1.0 + 0.8 * Kit.noise(n + 4)
			var landing := (ground - 552.0 - push.y / DRAG) / sink + 1.0 / DRAG
			var t := minf(age, landing)
			var gone := (1.0 - exp(-DRAG * t)) / DRAG
			var speed := 0.05 + 0.06 * Kit.noise(n + 5)
			var loose := Kit.span(t, 20, 70) * minf(1.0, (landing - t) / 40.0)
			var x := _place(x0) + push.x * gone + sin(t * speed + n) * 26.0 * loose
			var y := 552.0 + push.y * gone + sink * (t - gone)
			if x < -30.0 or x > 990.0:
				continue
			var size := 8.0 + 6.0 * Kit.noise(n + 6)
			if age < landing:
				_paper(c, Vector2(x, y), size, n + t * 0.03, n + t * speed * 2.8 + 9.0 * exp(-t * 0.05), n, 1.0)
			else:
				_lying(c, Vector2(x, ground), size, n, 0.85 * (1.0 - Kit.span(age - landing, 110, 190)))
	c.draw_set_transform(Vector2.ZERO)

## Where the roll of a streamer is, u from 0 (thrown) to 1 (on the floor).
func _path(r: Dictionary, u: float) -> Vector2:
	var way: float = r.dir * r.far
	return Vector2(way * Kit.ease_out(u) * 0.75 + way * 0.25 * u, lerpf(-70.0, r.y, u * u * 0.7 + u * 0.3))

func _ribbon(c: CanvasItem, r: Dictionary) -> void:
	var age: float = s.t - r.t
	var alpha := 1.0 - Kit.span(age, 420, 515)
	var x0 := _place(r.x, r.dir)
	var reach: float = r.dir * (r.far + 30.0)          # the roll flies this far; 30 for its curl, its size and its shadow
	if minf(x0, x0 + reach) > Kit.W + 30.0 or maxf(x0, x0 + reach) < -30.0:
		return
	var u := minf(age / 105.0, 1.0)
	var line := PackedVector2Array()
	var tones := PackedColorArray()
	var tint: int = r.tint
	var many := 18 if light else 40
	for j in many:
		var back := float(j) / (many - 1)
		var v := u - back * 0.85
		if v < 0.0:
			break
		var p := _path(r, v)
		var bend := minf(1.0, back * 5.0)
		var curl := back * 34.0 - age * 0.07 * (1.0 - Kit.span(age, 110, 190))
		p += Vector2(cos(curl) * 13.0, sin(curl) * 8.0) * bend
		var down := Kit.ease_in(Kit.span(age, 100 + back * 20, 135 + back * 75))
		var bed := Vector2(p.x, r.y + sin(back * 34.0) * 7.0 * bend - 2.0)
		line.append(Vector2(x0, 0) + p.lerp(bed, down))
		var col := PAPER[tint].lightened(0.3) if sin(curl) > 0.0 else PAPER[tint].darkened(0.38)
		tones.append(Color(col, alpha))
	if line.size() > 1:
		if not light:
			c.draw_polyline(line, Color(Kit.INK, 0.75 * alpha), 8.5)
		c.draw_polyline_colors(line, tones, 5.0)
	var head := Vector2(x0, 0) + _path(r, u)
	var roll := 11.0 - 6.0 * u
	if age > 40.0 and age < 420.0:
		Kit.shadow(c, Vector2(head.x, r.y + 3.0), 30.0, maxf(r.y - head.y, 0.0))
	if alpha > 0.9:
		Kit.disc(c, head + Vector2(0, -roll), roll, PAPER[tint], 2.0)
		c.draw_arc(head + Vector2(0, -roll), roll * 0.55, age * 0.4 * (1.0 - u), age * 0.4 * (1.0 - u) + 4.5, 9, PAPER[tint].darkened(0.5), 1.8)

func draw(c: CanvasItem) -> void:
	var veil := Color(0.35, 0.12, 0.35, 0.16)           # the wall steps back so that the paper shines, softly down to the street
	c.draw_rect(Rect2(0, 0, Kit.W, 250), veil)
	c.draw_primitive(PackedVector2Array([Vector2(0, 250), Vector2(Kit.W, 250), Vector2(Kit.W, 340), Vector2(0, 340)]),
		PackedColorArray([veil, veil, Color(veil, 0.0), Color(veil, 0.0)]), PackedVector2Array())
	for r: Dictionary in s.ribbons:
		_ribbon(c, r)
	_rain(c, 0, 34 if light else 130, 11.0, false)
	c.draw_set_transform(Vector2.ZERO)
	for shot: Dictionary in s.shots:
		_shot(c, shot)

func draw_front(c: CanvasItem) -> void:
	_rain(c, 4000, 5 if light else 14, 11.0, true)
	c.draw_set_transform(Vector2.ZERO)

func make_sounds() -> Dictionary:
	return {
		"fuse": Synth.hiss(0.55, 0.16, 0.1),
		"bang": Synth.mix([Synth.tone(170, 42, 0.4, 0.6), Synth.hiss(0.3, 0.4, 0.5), Synth.after(Synth.hiss(0.05, 0.0), Synth.hiss(1.5, 0.08, 0.2), 0.15)]),
		"whirr": Synth.mix([Synth.tone(520, 1100, 0.35, 0.05, "triangle", 0.1), Synth.hiss(0.5, 0.06, 0.4)])}
