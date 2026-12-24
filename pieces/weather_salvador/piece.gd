extends "res://kit/piece.gd"
## SUN AND RIBBONS (Salvador). Noon at the market, below the hill with the church.
##
## Storyboard:
##   0.0  a cloud stands before the sun. The street is cool and blue. Two lines of wish ribbons hang from the pole to
##        the tree, almost still; smoke climbs straight from the pans of hot oil.
##   2.0  the edge of the shadow slides away to the right. Behind it comes the gold: shafts of light between the
##        awnings, the shadows of the ribbons jump onto the stones, the stones start to glint and to tremble.
##        With the light comes a warm breath: it runs along the line, each ribbon answers from the knot to the tip,
##        the smoke bends and curls after it, birds leave the church towers.
##   8.0  another cloud, not the same length as the last; everything cools down and calms again. And so on.
## Nothing in front of the fighters but two loose ribbon ends high above them: the light is only behind.
const COLOURS := [Color("e8343f"), Color("ffd23c"), Color("1fa35b"), Color("2f6fe0"), Color("ff7ab8"), Color("fff6e6"), Color("ff8a2b"), Color("7a4bd0"), Color("35c4d6")]
const LINES := [[88.0, 40.0, 795.0, 52.0], [1125.0, 52.0, 1832.0, 40.0]]   # pole to tree, and the same on the turned painting
const PANS := [[683.0, 351.0], [1237.0, 351.0]]
const STEP := 16.0

func info() -> Dictionary:
	return {"kind": "weather", "title": "Sun and ribbons", "city": "salvador", "seconds": 20}

func start() -> void:
	s.shade_in = -200        # the tick when the shadow began to arrive
	s.shade_out = 110        # the tick when it begins to leave
	s.birds = -2000
	s.sizzle = 60

func tick(_inputs: Array) -> void:
	if s.t == s.shade_out:
		s.birds = s.t + 25
		play("sun")
	if s.t == s.shade_out + 330 and s.shade_in < s.shade_out:
		s.shade_in = s.t + rand_int(20, 130)
	if s.t == s.shade_in:
		s.shade_out = s.t + rand_int(190, 270)
	if s.t == s.sizzle:
		s.sizzle = s.t + rand_int(170, 330)
		play("sizzle")

# ---------------------------------------------------------------- light and air

## How much of the cloud's shadow lies at x of the screen, 0 to 1. Its edge is soft and moves to the right.
func _shade(x: float) -> float:
	var reach := x * 0.075
	var on := Kit.ease_io(Kit.span(s.t - s.shade_in - reach, 0, 45))
	var off := Kit.ease_io(Kit.span(s.t - s.shade_out - reach, 0, 45))
	return clampf(on - off, 0.0, 1.0) if s.shade_out > s.shade_in else clampf(1.0 - off, 0.0, 1.0) * on

## The breath of warm air that follows the light along the street, and the small air that never sleeps.
func _air(x: float, late: float) -> float:
	var age: float = s.t - s.shade_out - 20.0 - x * 0.07 - late
	var puff := Kit.ease_out(Kit.span(age, 0, 20)) * (1.0 - Kit.ease_io(Kit.span(age, 30, 170)))
	var clock: float = s.t - late - x * 0.05
	return 0.22 + 0.16 * sin(clock * 0.021) + 0.12 * sin(clock * 0.0337 + 1.3) + 1.0 * puff

func _light_and_shade(c: CanvasItem) -> void:
	var cool := Color(0.10, 0.12, 0.42)
	var gold := Color(1.0, 0.70, 0.18)
	var n := 6 if light else 10
	for i in n:
		var xa := Kit.W * i / n
		var xb := Kit.W * (i + 1.0) / n
		for part in 2:
			var ya: float = [60.0, 210.0][part]
			var yb: float = [210.0, 540.0][part]
			var colours := PackedColorArray()
			for corner: Array in [[xa, ya, part], [xb, ya, part], [xb, yb, 1], [xa, yb, 1]]:
				var at: float = corner[0] - corner[1] * 0.35 + 110.0        # the edge leans: the sun is high on the left
				var sh := _shade(at)
				var strong := 1.0 if corner[2] == 1 else 0.0
				var age: float = s.t - s.shade_out - at * 0.075
				var fresh := Kit.swell(Kit.span(age, 5, 150))
				var col := cool if sh > 0.45 else gold
				var a := (sh - 0.45) / 0.55 * 0.36 if sh > 0.45 else (0.45 - sh) / 0.45 * (0.10 + 0.13 * fresh)
				colours.append(Color(col, a * strong))
			c.draw_primitive(PackedVector2Array([Vector2(xa, ya), Vector2(xb, ya), Vector2(xb, yb), Vector2(xa, yb)]), colours, PackedVector2Array())

## Shafts of sun between the awnings, strongest just after the cloud has gone.
func _shafts(c: CanvasItem) -> void:
	for i in 5:
		var x: float = [178.0, 452.0, 676.0, 1244.0, 1468.0][i] - view_x
		if x < -160.0 or x > Kit.W + 60.0:
			continue
		var sun := 1.0 - _shade(clampf(x, 0.0, Kit.W))
		var age: float = s.t - s.shade_out - x * 0.075
		var a := sun * (0.12 + 0.20 * Kit.swell(Kit.span(age, 0, 170))) * (0.85 + 0.15 * sin(s.t * 0.027 + i * 2.0))
		var top := Color(1.0, 0.93, 0.6, a)
		var none := Color(1.0, 0.85, 0.4, 0.0)
		var p := Vector2(x, 176)
		var q := Vector2(x + 105, 398)
		for half: float in [-1.0, 1.0]:       # soft on both sides
			c.draw_primitive(PackedVector2Array([p, p + Vector2(half * 13, 0), q + Vector2(half * 58, 0), q]), PackedColorArray([top, none, none, Color(1.0, 0.85, 0.4, a * 0.35)]), PackedVector2Array())

# ---------------------------------------------------------------- the ribbons

func _on_line(l: Array, u: float, x0: float) -> Vector2:
	var air := _air(x0 + (l[2] - l[0]) * u, 6.0)
	return Vector2(x0 + (l[2] - l[0]) * u, lerpf(l[1], l[3], u) + (36.0 + 3.0 * air * sin(s.t * 0.11)) * 4.0 * u * (1.0 - u))

## One ribbon: a strip of cloth. The angle of each piece is the wind of a moment ago, so a wave runs from the knot to
## the tip; where the wave turns the cloth, we see its other, darker side.
func _ribbon(c: CanvasItem, knot: Vector2, id: int) -> void:
	var col: Color = COLOURS[int(Kit.noise(id * 3) * 8.99)]
	var parts := 4 if light else 5
	var long := (40.0 + 22.0 * Kit.noise(id + 11)) / parts
	var wide := 3.7 + 0.9 * Kit.noise(id + 23)
	var p := knot
	var spine := PackedVector2Array([p])
	var angles := []
	for j in parts:
		var u := (j + 1.0) / parts
		var late := u * 26.0
		var air := _air(knot.x, late + 7.0 * Kit.noise(id + 5))
		var flap := sin(s.t * (0.10 + 0.03 * Kit.noise(id)) - u * 4.6 + id * 1.9) * (0.10 + 0.75 * air) * (0.35 + 0.75 * u)
		var a := PI * 0.5 - clampf(air * 0.85, 0.0, 1.15) - flap * 0.75
		p += Vector2(cos(a), sin(a)) * long
		spine.append(p)
		angles.append(flap)
	if not light:
		c.draw_polyline(spine, Kit.INK, wide * 2.0 + 2.6)
	for j in parts:
		var way := (spine[j + 1] - spine[j]).normalized().orthogonal()
		var w0 := wide * (1.0 - 0.35 * absf(angles[maxi(j - 1, 0)]))
		var w1 := wide * (1.0 - 0.35 * absf(angles[j]))
		var shine := col.lightened(0.32 * clampf(angles[j], 0.0, 1.0)).darkened(0.42 * clampf(-angles[j], 0.0, 1.0))
		var next: float = angles[mini(j + 1, parts - 1)]
		var shine_b := col.lightened(0.32 * clampf(next, 0.0, 1.0)).darkened(0.42 * clampf(-next, 0.0, 1.0))
		c.draw_primitive(PackedVector2Array([spine[j] - way * w0, spine[j] + way * w0, spine[j + 1] + way * w1, spine[j + 1] - way * w1]),
			PackedColorArray([shine, shine, shine_b, shine_b]), PackedVector2Array())
	if not light:                       # the knot, with its short end
		var end := knot + Vector2(-4.0 - 2.0 * sin(s.t * 0.09 + id), 7.0)
		c.draw_line(knot, end, Kit.INK, 5.0)
		c.draw_line(knot, end, col.darkened(0.15), 2.8)
		c.draw_circle(knot, 4.2, Kit.INK)
		c.draw_circle(knot, 2.8, col.lightened(0.15))

func _line(c: CanvasItem, l: Array, first: int) -> void:
	var x0: float = l[0] - view_x
	var x1: float = l[2] - view_x
	if x1 < -60.0 or x0 > Kit.W + 60.0:
		return
	var rope := PackedVector2Array()
	for i in 17:
		rope.append(_on_line(l, i / 16.0, x0))
	c.draw_polyline(rope, Kit.INK, 4.0)
	c.draw_polyline(rope, Color("d9b27a"), 1.8)
	var n := int((l[2] - l[0]) / STEP)
	for i in range(1, n):
		if light and i % 3 != 0:
			continue
		if Kit.noise(first + i * 7) < 0.13:        # a few gaps: people tied them by hand
			continue
		var u := (i + 0.5 * Kit.noise(first + i)) / n
		var knot := _on_line(l, u, x0)
		if knot.x > -60.0 and knot.x < Kit.W + 60.0:
			_ribbon(c, knot, first + i)

## The same line as a shadow on the stones; it is there only while the sun is.
func _line_shadow(c: CanvasItem, l: Array, first: int) -> void:
	var n := int((l[2] - l[0]) / STEP)
	for i in range(1, n):
		if light and i % 3 != 0 or Kit.noise(first + i * 7) < 0.13:
			continue
		var u := (i + 0.5 * Kit.noise(first + i)) / n
		var x: float = l[0] + (l[2] - l[0]) * u - view_x + 46.0
		if x < -30.0 or x > Kit.W + 30.0:
			continue
		var sun := 1.0 - _shade(clampf(x, 0.0, Kit.W))
		if sun < 0.05:
			continue
		var y := 384.0 + 26.0 * 4.0 * u * (1.0 - u)
		var air := _air(x - 46.0, 20.0)
		var tip := Vector2(x + 7.0 + 15.0 * air + 5.0 * sin(s.t * 0.10 + (first + i) * 1.9), y + 11.0 + 7.0 * Kit.noise(first + i + 11))
		var dark := Color(0.25, 0.05, 0.22, 0.30 * sun)
		c.draw_primitive(PackedVector2Array([Vector2(x - 3, y), Vector2(x + 3, y), tip + Vector2(3, 0), tip - Vector2(4, 0)]), PackedColorArray([dark, dark, Color(dark, 0.04), Color(dark, 0.04)]), PackedVector2Array())

# ---------------------------------------------------------------- the pans and their smoke

## A clay stove with glowing coals and a black pan: bean fritters turning in orange oil.
func _pan(c: CanvasItem, x: float, y: float, i: int) -> void:
	Kit.shadow(c, Vector2(x, y), 62.0)
	Kit.shape(c, PackedVector2Array([Vector2(x - 19, y - 27), Vector2(x + 19, y - 27), Vector2(x + 14, y), Vector2(x - 14, y)]), Color("b4552f"), 3.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(x - 17, y - 25), Vector2(x - 7, y - 25), Vector2(x - 6, y - 2), Vector2(x - 12, y - 2)]), Color("dd8048"))
	var glow := 0.6 + 0.25 * sin(s.t * 0.19 + i) + 0.15 * sin(s.t * 0.43)
	c.draw_circle(Vector2(x + 1, y - 9), 7.5, Kit.INK)
	c.draw_circle(Vector2(x + 1, y - 8), 5.6, Color("8a1f14").lerp(Color("ffb02e"), glow))
	c.draw_set_transform(Vector2(x, y - 32), 0.0, Vector2(1.0, 0.36))
	c.draw_circle(Vector2(0, 9), 27.0, Kit.INK)
	c.draw_circle(Vector2.ZERO, 27.0, Kit.INK)
	c.draw_circle(Vector2.ZERO, 24.0, Color("6a6070"))
	c.draw_circle(Vector2(0, 2), 21.0, Color("e8761c"))
	c.draw_circle(Vector2(-5, -3), 11.0, Color("ffb042"))
	c.draw_set_transform(Vector2.ZERO)
	for k in 4:
		var bob := sin(s.t * 0.12 + k * 1.7 + i) * 1.0
		var at := Vector2(x + [-11.0, -1.0, 10.0, 3.0][k], y + [-33.0, -36.0, -34.0, -30.0][k] + bob)
		c.draw_circle(at, 5.8, Kit.INK)
		c.draw_circle(at, 4.4, Color("a8521d"))
		c.draw_circle(at + Vector2(-1.2, -1.4), 2.0, Color("f0a04a"))
	if not light:
		for k in 3:                             # bubbles that open and spit
			var life := fposmod(s.t * 0.035 + k * 0.37 + i * 0.2, 1.0)
			var spot := Vector2(x - 14 + 14 * k, y - 31 - 9.0 * Kit.swell(life))
			c.draw_circle(spot, 1.6 * (1.0 - life) + 0.4, Color("ffd060"))

## Smoke: two strands that twist around each other. Low, it is thin and quick; high, it opens, bends with the air of a
## moment ago and rolls up.
func _smoke(c: CanvasItem, x: float, y: float, id: int) -> void:
	var steps := 10 if light else 17
	for strand in (1 if light else 2):
		var was := Vector2(x, y)
		var was_w := 2.0
		var was_a := 0.0
		for j in range(1, steps + 1):
			var u := float(j) / steps
			var clock: float = s.t * 0.034 + id * 3.1
			var roll := u * (7.5 - 1.6 * u) - clock + strand * 2.2
			var push := _air(x, u * 55.0) * 105.0 * pow(u, 1.7)
			var side := (3.0 + 24.0 * u) * sin(roll) + 7.0 * u * sin(roll * 2.3 + strand)
			var at := Vector2(x + side + push, y - 178.0 * u + (13.0 * u) * cos(roll))
			var w := (4.5 + 21.0 * u) * (0.75 + 0.35 * sin(roll * 1.0 + 1.0))
			var a := 0.78 * pow(1.0 - u, 0.75) * minf(u * 9.0, 1.0) * (0.72 + 0.28 * sin(roll * 1.7 - 1.0))
			var way := (at - was).orthogonal().normalized()
			var lit := Color(1.0, 0.97, 0.90, a)
			var lit_was := Color(1.0, 0.97, 0.90, was_a)
			var dim := Color(0.42, 0.38, 0.52, 0.0)
			var grey := Color(0.56, 0.52, 0.64, a * 0.75)          # the shaded underside, so it reads on bright awnings
			var grey_was := Color(0.56, 0.52, 0.64, was_a * 0.75)
			c.draw_primitive(PackedVector2Array([was, at, at + way * w, was + way * was_w]), PackedColorArray([lit_was, lit, dim, dim]), PackedVector2Array())
			c.draw_primitive(PackedVector2Array([was, at, at - way * w * 0.6, was - way * was_w * 0.6]), PackedColorArray([grey_was, grey, dim, dim]), PackedVector2Array())
			was = at
			was_w = w
			was_a = a

# ---------------------------------------------------------------- the hot stones

## Light that trembles low above the stones: short wavering lines that rise a little and go out.
func _tremble(c: CanvasItem) -> void:
	for i in (5 if light else 13):
		var life: float = s.t * 0.013 + Kit.noise(i) * 5.0
		var n := i * 17 + int(life) * 101
		var u := fposmod(life, 1.0)
		var x := fposmod(Kit.noise(n) * 1200.0 - view_x, 1200.0) - 130.0
		var y := 352.0 + 118.0 * pow(Kit.noise(n + 1), 1.4)
		var sun := 1.0 - _shade(clampf(x, 0.0, Kit.W))
		var long := (46.0 + 70.0 * Kit.noise(n + 2)) * (0.5 + (y - 340.0) / 160.0)
		var a := 0.42 * Kit.swell(u) * sun
		if a < 0.02:
			continue
		var was := Vector2.ZERO
		var was_a := 0.0
		for j in 7:
			var v := j / 6.0
			var at := Vector2(x + long * v, y - 13.0 * u + 2.4 * sin(v * 11.0 + s.t * 0.21 + n))
			var now := a * sin(PI * v)
			if j > 0:
				c.draw_primitive(PackedVector2Array([was, at, at + Vector2(0, 2.6), was + Vector2(0, 2.6)]), PackedColorArray([Color(1, 0.96, 0.72, was_a), Color(1, 0.96, 0.72, now), Color(1, 0.8, 0.5, 0), Color(1, 0.8, 0.5, 0)]), PackedVector2Array())
			was = at
			was_a = now
	for i in (4 if light else 13):              # a stone catches the sun
		var life: float = s.t * 0.019 + Kit.noise(i + 70) * 7.0
		var n := i * 29 + int(life) * 53
		var x := fposmod(Kit.noise(n) * 1100.0 - view_x, 1100.0) - 60.0
		var size := 7.0 * Kit.swell(clampf(fposmod(life, 1.0) * 2.6, 0.0, 1.0)) * (1.0 - _shade(clampf(x, 0.0, Kit.W)))
		if size > 0.6:
			var at := Vector2(x, 396.0 + 124.0 * Kit.noise(n + 4))
			for arm: Vector2 in [Vector2(1, 0), Vector2(0, 0.62)]:
				var side := arm.orthogonal().normalized() * 1.1
				c.draw_primitive(PackedVector2Array([at - arm * size, at + side, at + arm * size, at - side]), PackedColorArray([Color(1, 0.95, 0.7, 0), Color.WHITE, Color(1, 0.95, 0.7, 0), Color.WHITE]), PackedVector2Array())

## Birds that the light wakes: they leave the towers of the church, each one a little after the other.
func _birds(c: CanvasItem) -> void:
	for i in (3 if light else 7):
		var age: float = s.t - s.birds - i * 7.0
		if age < 0.0 or age > 260.0:
			continue
		var u := age / 260.0
		var speed := 1.3 + 0.35 * Kit.noise(i)
		var at := Vector2(705.0 - view_x - age * speed - 40.0 * u * sin(i), 44.0 - 26.0 * Kit.ease_out(minf(u * 2.0, 1.0)) + 12.0 * sin(age * 0.03 + i * 1.3) + i * 3.0)
		var glide := 0.25 + 0.75 * absf(sin(age * 0.021 + i))
		var beat := sin(age * 0.42 + i * 2.0) * glide
		var size := 7.5 * minf(age / 12.0, 1.0)
		for wing: float in [-1.0, 1.0]:
			var elbow := at + Vector2(wing * size * 0.55, -size * 0.55 * beat - 1.0)
			var tip := at + Vector2(wing * size * 1.25, -size * 0.85 * beat + size * 0.15)
			c.draw_primitive(PackedVector2Array([at + Vector2(-1.5, 1.6), elbow - Vector2(0, 1.5), tip, elbow + Vector2(0, 2.0)]), PackedColorArray([Kit.INK, Color("3b2a52"), Kit.INK, Kit.INK]), PackedVector2Array())
		c.draw_line(at + Vector2(-5, 0.3), at + Vector2(5.5, 0.8), Kit.INK, 2.8)

func draw(c: CanvasItem) -> void:
	_birds(c)
	_shafts(c)
	_light_and_shade(c)
	for i in LINES.size():
		_line_shadow(c, LINES[i], 100 + i * 200)
	_tremble(c)
	for i in PANS.size():
		var x: float = PANS[i][0] - view_x
		if x > -160.0 and x < Kit.W + 60.0:
			_pan(c, x, PANS[i][1], i)
			_smoke(c, x, PANS[i][1] - 36.0, i)
	for i in LINES.size():
		_line(c, LINES[i], 100 + i * 200)

func draw_front(_c: CanvasItem) -> void:
	pass      # on purpose: hard light must not wash out the fighters

# ---------------------------------------------------------------- sounds

## The insects of noon: a dry buzz that swells and trembles.
func _insects(seconds: float, volume: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var n := int(seconds * 22050)
	out.resize(n)
	for i in n:
		var u := float(i) / n
		var time := i / 22050.0
		var pulse := pow(0.5 + 0.5 * sin(time * TAU * 27.0), 2.0)
		out[i] = (sin(time * TAU * 4300.0) + 0.6 * sin(time * TAU * 4720.0)) * pulse * pow(sin(PI * u), 1.5) * volume
	return out

func make_sounds() -> Dictionary:
	var warm := Synth.mix([Synth.tone(392, 392, 1.6, 0.10, "sine", 0.3), Synth.tone(494, 494, 1.6, 0.08, "sine", 0.4), Synth.tone(587, 587, 1.8, 0.08, "sine", 0.5)])
	return {"sun": Synth.mix([warm, _insects(2.8, 0.07)]), "sizzle": Synth.hiss(0.9, 0.10, 0.05)}
