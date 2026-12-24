extends "res://kit/piece.gd"
## FOG IN THE HARBOUR. Early morning in Santos, and the harbour is gone: behind the quay there is only a pale grey and gold
## white. The painted storm sky, its bolt, the far shore and the water are all under it (nothing purple is left).
## Always   three curtains of fog at three depths, each drifting at its own speed with its own slow billows. The nearest
##          stands just behind the quay. In thin places, for a few seconds, the cranes of the port show as grey shapes
##          (each crane has its own slow rhythm), and a far chimney with a thread of smoke. The water is milk, almost flat:
##          a few long ripples. The street is wet and pale; its orange lights are veiled. Thin threads of mist lie on the
##          street, never higher than an ankle; a few of them pass at the very front, under the feet.
## 0.8 s    a horn, far away and low (every 12 to 15 s after that, decided in tick).
## 1.3 s    a light in the white, very high up: the masthead. Nothing else yet.
## 2 s      a vast soft shadow condenses under the light and starts to slide: you feel the size before you see a line.
## 4 to 7 s the shadow becomes a bow: a grey wall without detail, its stem raked forward, as high as the cranes, white
##          water at its foot. The fog parts ahead of the stem and closes behind it in slow rolling curls.
## 7 to 9 s the hull passes as a wall; the block of the bridge and the raked funnel come by, high and dim.
## 9 to 13 s the fog swallows it again. Its wave runs over the milk and reaches the quay a few seconds after the stem
##          passed; it slaps the wall (a white lip and a few drops along the stone; one sound at 9.5 s).
## Between  (first at 5 s) a gull comes out of the white, glides down and sits on one of the iron posts (7 s), looks left
##          and right, calls, then drops off the post and flies back into the white. Drops hang from the coiled ropes,
##          swell and fall. Small waves lap against the wall every few seconds.
## Light    one curtain and the pale sky; the ship still comes, without curls and with less blur; fewer threads.
## Nothing flashes: the only light is the masthead, which comes and goes over seconds. The fighters stand in front of
## a pale background, clearer than without the weather; the mist on the street stays at the height of an ankle.
## The bottom of the fog in painting x 0 to 1920 (the painting, then its mirror): the top of the quay wall, the two iron
## posts, the coiled ropes and the containers. Measured once from kit/backgrounds/santos.png outside the game.
const EDGE: Array[Vector2] = [
	Vector2(0, 299), Vector2(5, 301), Vector2(6, 303), Vector2(12, 303), Vector2(13, 307), Vector2(17, 308), Vector2(23, 314), Vector2(39, 314), Vector2(40, 317),
	Vector2(51, 317), Vector2(52, 314), Vector2(55, 314), Vector2(56, 296), Vector2(58, 293), Vector2(104, 293), Vector2(106, 296), Vector2(106, 314), Vector2(111, 314),
	Vector2(112, 317), Vector2(425, 317), Vector2(426, 314), Vector2(431, 313), Vector2(432, 296), Vector2(434, 293), Vector2(479, 293), Vector2(481, 296), Vector2(482, 314),
	Vector2(491, 314), Vector2(492, 317), Vector2(639, 317), Vector2(640, 314), Vector2(685, 314), Vector2(686, 312), Vector2(691, 310), Vector2(697, 310), Vector2(698, 304),
	Vector2(699, 303), Vector2(713, 302), Vector2(717, 300), Vector2(744, 303), Vector2(747, 304), Vector2(749, 307), Vector2(755, 308), Vector2(758, 314), Vector2(766, 314),
	Vector2(767, 317), Vector2(772, 317), Vector2(773, 136), Vector2(776, 135), Vector2(785, 134), Vector2(791, 131), Vector2(798, 131), Vector2(799, 129), Vector2(806, 129),
	Vector2(815, 125), Vector2(838, 123), Vector2(900, 112), Vector2(907, 114), Vector2(908, 117), Vector2(910, 118), Vector2(913, 118), Vector2(942, 132), Vector2(960, 138),
	Vector2(978, 132), Vector2(1007, 118), Vector2(1010, 118), Vector2(1012, 117), Vector2(1013, 114), Vector2(1020, 112), Vector2(1082, 123), Vector2(1105, 125), Vector2(1114, 129),
	Vector2(1121, 129), Vector2(1122, 131), Vector2(1129, 131), Vector2(1135, 134), Vector2(1144, 135), Vector2(1147, 136), Vector2(1148, 317), Vector2(1153, 317), Vector2(1154, 314),
	Vector2(1162, 314), Vector2(1165, 308), Vector2(1171, 307), Vector2(1173, 304), Vector2(1176, 303), Vector2(1203, 300), Vector2(1207, 302), Vector2(1221, 303), Vector2(1222, 304),
	Vector2(1223, 310), Vector2(1229, 310), Vector2(1234, 312), Vector2(1235, 314), Vector2(1280, 314), Vector2(1281, 317), Vector2(1428, 317), Vector2(1429, 314), Vector2(1438, 314),
	Vector2(1439, 296), Vector2(1441, 293), Vector2(1486, 293), Vector2(1488, 296), Vector2(1489, 313), Vector2(1494, 314), Vector2(1495, 317), Vector2(1808, 317), Vector2(1809, 314),
	Vector2(1814, 314), Vector2(1814, 296), Vector2(1816, 293), Vector2(1862, 293), Vector2(1864, 296), Vector2(1865, 314), Vector2(1868, 314), Vector2(1869, 317), Vector2(1880, 317),
	Vector2(1881, 314), Vector2(1897, 314), Vector2(1903, 308), Vector2(1907, 307), Vector2(1908, 303), Vector2(1914, 303), Vector2(1915, 301), Vector2(1920, 299),]
const WATER := 290.0          # the waterline of the ship; the milk runs from here to the wall
const WALL := 317.0           # the top of the quay wall
const CONT_A := 772.0         # the containers, in painting x (the mirror ends at 1148): fog and ship stay behind them
const CONT_B := 1148.0
const SPEED := 1.8            # px per tick of the ship
const DEPTH := 0.85           # how much the ship and the curls follow the camera
const PASS := 760             # ticks from the horn until the fog has closed over the ship
const SLAP := 520             # ticks from the horn until its wave slaps the wall in the middle of the picture
const FLY := 130              # ticks of a gull's flight in or out
const SKY_Y: Array[float] = [0.0, 110.0, 200.0, 262.0, 290.0, 317.0]
const SKY_C: Array[Color] = [Color(0.76, 0.77, 0.8), Color(0.82, 0.82, 0.84), Color(0.9, 0.87, 0.78), Color(0.93, 0.91, 0.86),
	Color(0.84, 0.85, 0.85), Color(0.77, 0.78, 0.8)]
## Where the water shows between the posts and the ropes (painting x, from - to): ripples and the wave stop at the rest.
const OPEN_WATER: Array[Vector2] = [Vector2(40, 52), Vector2(112, 426), Vector2(492, 640), Vector2(1280, 1428), Vector2(1494, 1808),
	Vector2(1868, 1880)]
## The tops of the two iron posts, where the gull sits.
const POSTS: Array[Vector2] = [Vector2(81, 294), Vector2(457, 294)]
## Drops on the lower rim of the coiled ropes.
const DROPS: Array[Vector3] = [Vector3(664, 327, 343), Vector3(683, 333, 345), Vector3(709, 337, 346), Vector3(738, 335, 346),
	Vector3(757, 327, 343), Vector3(9, 327, 344), Vector3(27, 321, 343)]
## The orange lights on the wet street (x, y, half width, half height), veiled one by one.
const SPOTS: Array[Vector4] = [Vector4(216, 408, 34, 11), Vector4(294, 410, 40, 12), Vector4(300, 428, 22, 11), Vector4(588, 420, 46, 24),
	Vector4(594, 393, 40, 9), Vector4(594, 456, 28, 17), Vector4(600, 483, 22, 9), Vector4(684, 426, 34, 11), Vector4(804, 459, 34, 15),
	Vector4(804, 486, 34, 17), Vector4(810, 417, 40, 32), Vector4(948, 411, 22, 14), Vector4(948, 462, 22, 12)]
## The cranes of the painting, traced as lines: x0, y0, x1, y1, width, which crane.
const CRANES: Array = [
	[350, 153, 578, 153, 7, 0], [444, 158, 444, 258, 6, 0], [516, 158, 516, 258, 6, 0], [444, 202, 516, 202, 3, 0],
	[444, 160, 516, 236, 2, 0], [480, 90, 462, 150, 4, 0], [480, 90, 500, 150, 4, 0], [480, 90, 356, 150, 2, 0],
	[480, 90, 574, 150, 2, 0], [512, 140, 560, 140, 13, 0], [536, 157, 536, 176, 1, 0],
	[214, 193, 355, 193, 6, 1], [270, 196, 270, 262, 5, 1], [327, 196, 327, 262, 5, 1], [270, 226, 327, 226, 3, 1],
	[300, 147, 286, 190, 3, 1], [300, 147, 314, 190, 3, 1], [300, 147, 218, 190, 2, 1], [300, 147, 352, 190, 2, 1],
	[160, 223, 225, 223, 5, 2], [187, 226, 187, 270, 4, 2], [207, 226, 207, 270, 4, 2], [200, 197, 163, 221, 2, 2],
	[200, 197, 223, 221, 2, 2], [200, 197, 194, 221, 3, 2],
	[97, 229, 150, 229, 4, 3], [127, 232, 127, 270, 4, 3], [142, 232, 142, 270, 4, 3], [140, 206, 100, 227, 2, 3],
	[140, 206, 134, 227, 3, 3],
	[685, 185, 766, 185, 5, 4], [747, 188, 747, 256, 5, 4], [765, 188, 765, 256, 5, 4], [762, 145, 690, 183, 2, 4],
	[762, 145, 754, 183, 3, 4]]
const CURTAIN_Y: Array[float] = [150.0, 206.0, 250.0]
const CURTAIN_AMP: Array[float] = [30.0, 22.0, 14.0]
const CURTAIN_PAR: Array[float] = [0.55, 0.75, 0.95]
const CURTAIN_DRIFT: Array[float] = [0.11, -0.2, 0.32]
const CURTAIN_WAVE: Array[float] = [0.0105, 0.016, 0.021]
const LAMP_R: Array[float] = [7.0, 18.0, 34.0, 60.0]
const LAMP_A: Array[float] = [0.8, 0.3, 0.13, 0.06]
const THREAD_A: Array[float] = [0.05, 0.07, 0.1]
const THREAD_W: Array[float] = [7.0, 4.5, 2.2]
const WIDTHS: Array[int] = [1, 2, 3, 4, 5, 6, 7, 13]
## Samples along the hull, in px behind the stem; the steps of the bridge and the funnel are sampled on both sides.
const HULL_U: Array[float] = [0.0, 3.0, 7.0, 12.0, 18.0, 26.0, 35.0, 46.0, 90.0, 170.0, 300.0, 470.0, 639.0, 640.0, 659.0, 660.0,
	780.0, 781.0, 800.0, 801.0, 819.0, 820.0, 870.0, 871.0, 1100.0, 1500.0, 1900.0]
const MAST_U := 118.0

func info() -> Dictionary:
	return {"kind": "weather", "title": "Fog in the harbour", "city": "santos", "seconds": 20}

func start() -> void:
	s.horn = -100000     # the tick of the last horn: the ship's clock
	s.next = 48          # the next horn
	s.dir = 1            # the ship goes right (1) or left (-1)
	s.lap = 200          # the next small wave against the wall
	s.g0 = 300           # the next gull leaves the white at this tick
	s.post = 1           # on which post it will sit
	s.from = -1          # it comes from the left (-1) or the right (1)
	s.stay = 300         # ticks on the post
	s.face = 1           # where it looks while it sits: 1 right, -1 left
	s.look = 0           # the tick of its next look round

func tick(_inputs: Array) -> void:
	var now: int = s.t
	if now == s.next:
		s.horn = now
		s.dir = rand_int(0, 1) * 2 - 1
		s.next = now + rand_int(720, 900)
		play("horn")
	if now == s.horn + SLAP:
		play("slap")
	if now == s.lap:
		s.lap = now + rand_int(160, 340)
		play("lap")
	# the gull: out of the white, on the post, back into the white
	var g0: int = s.g0
	var stay: int = s.stay
	if now == g0:
		s.post = 1 if rand_int(0, 9) < 7 else 0
		s.from = rand_int(0, 1) * 2 - 1
		s.stay = rand_int(240, 380)
		s.face = -s.from
	elif now == g0 + FLY:
		s.look = now + rand_int(40, 80)
		play("gull")
	elif now == s.look and now < g0 + FLY + stay - 30:
		s.face = -int(s.face)
		s.look = now + rand_int(45, 95)
		if rand_int(0, 2) == 0:
			play("gull")
	elif now == g0 + FLY + stay:
		play("gull")
	elif now == g0 + 2 * FLY + stay:
		s.g0 = now + rand_int(200, 420)

# ---------------------------------------------------------------- places

## A screen x for a painting x of the original (0 to 960) or of its mirror (960 to 1920).
func _sx(px: float) -> float:
	return px - view_x

## The bottom of the fog along the screen: the top of the quay, the posts, the ropes and the containers.
func _profile() -> PackedVector2Array:
	var out := PackedVector2Array()
	var last := EDGE[0]
	for i in range(1, EDGE.size()):
		var p := EDGE[i]
		var a := Vector2(last.x - view_x, last.y)
		var b := Vector2(p.x - view_x, p.y)
		last = p
		if b.x < 0.0 or a.x > Kit.W:
			continue
		if a.x < 0.0:
			a = Vector2(0.0, lerpf(a.y, b.y, (0.0 - a.x) / maxf(b.x - a.x, 0.001)))
		if b.x > Kit.W:
			b = Vector2(Kit.W, lerpf(a.y, b.y, (Kit.W - a.x) / maxf(b.x - a.x, 0.001)))
		if out.is_empty():
			out.append(a)
		out.append(b)
	return out

func _bottom(sp: PackedVector2Array, x: float) -> float:
	for i in range(1, sp.size()):
		if sp[i].x >= x:
			var a := sp[i - 1]
			var b := sp[i]
			return lerpf(a.y, b.y, clampf((x - a.x) / maxf(b.x - a.x, 0.001), 0.0, 1.0))
	return sp[sp.size() - 1].y

## The parts of the screen not hidden by the containers.
func _free() -> Array[Vector2]:
	var a := CONT_A - view_x
	var b := CONT_B - view_x
	var out: Array[Vector2] = []
	if a > 0.0:
		out.append(Vector2(0.0, minf(a, Kit.W)))
	if b < Kit.W:
		out.append(Vector2(maxf(b, 0.0), Kit.W))
	return out

func _behind_boxes(x0: float, x1: float) -> bool:
	return x1 > CONT_A - view_x and x0 < CONT_B - view_x

## A smooth wandering number from 0 to 1.
func _wander(x: float, n: int) -> float:
	var i := int(floor(x))
	var f := x - i
	return lerpf(Kit.noise(n + i), Kit.noise(n + i + 1), f * f * (3.0 - 2.0 * f))

# ---------------------------------------------------------------- the white

func _quad(c: CanvasItem, x0: float, x1: float, top: float, b0: float, b1: float, ct: Color, c0: Color, c1: Color) -> void:
	if x1 - x0 < 0.01:
		return
	c.draw_primitive(PackedVector2Array([Vector2(x0, top), Vector2(x1, top), Vector2(x1, b1), Vector2(x0, b0)]),
		PackedColorArray([ct, ct, c1, c0]), PackedVector2Array())

## The pale sky, opaque down to the top of the quay: no purple and no bolt is left anywhere.
func _sky(c: CanvasItem, sp: PackedVector2Array) -> void:
	for b in SKY_Y.size() - 1:
		var ya := SKY_Y[b]
		var yb := SKY_Y[b + 1]
		var ca := SKY_C[b]
		var cb := SKY_C[b + 1]
		var run := -1.0e9
		for i in range(1, sp.size()):
			var p := sp[i - 1]
			var q := sp[i]
			if p.y >= yb and q.y >= yb:
				if run < -1.0e8:
					run = p.x
				continue
			if run > -1.0e8:
				_quad(c, run, p.x, ya, yb, yb, ca, cb, cb)
				run = -1.0e9
			if p.y <= ya and q.y <= ya:
				continue
			var pb := clampf(p.y, ya, yb)
			var qb := clampf(q.y, ya, yb)
			_quad(c, p.x, q.x, ya, pb, qb, ca, ca.lerp(cb, (pb - ya) / (yb - ya)), ca.lerp(cb, (qb - ya) / (yb - ya)))
		if run > -1.0e8:
			_quad(c, run, sp[sp.size() - 1].x, ya, yb, yb, ca, cb, cb)
	# the sun, low and lost in the white: a warm place that drifts slowly with the camera
	var sun := Vector2(300.0 - view_x * 0.45, 205.0)
	for k in (2 if light else 4):
		c.draw_set_transform(sun, 0.0, Vector2(1.0, 0.55))
		c.draw_circle(Vector2.ZERO, 70.0 + k * 45.0, Color(1.0, 0.9, 0.62, 0.07))
	# long thin wisps high up, drifting
	var t: float = s.t
	for i in (2 if light else 6):
		var rx := 130.0 + 150.0 * Kit.noise(i + 520)
		var ry := 6.0 + 5.0 * Kit.noise(i + 530)
		var x := fposmod(Kit.noise(i + 500) * 1500.0 + t * (0.06 + 0.1 * Kit.noise(i + 510)) - view_x * 0.4, 1500.0) - 270.0
		var y := 24.0 + 58.0 * Kit.noise(i + 540) + sin(t * 0.004 + i) * 4.0
		c.draw_set_transform(Vector2(x, y + ry * 1.3), 0.0, Vector2(1.0, ry / rx))
		c.draw_circle(Vector2.ZERO, rx * 0.9, Color(0.6, 0.6, 0.64, 0.05))
		c.draw_set_transform(Vector2(x, y), 0.0, Vector2(1.0, ry / rx))
		c.draw_circle(Vector2.ZERO, rx, Color(1.0, 1.0, 0.98, 0.12))
	c.draw_set_transform(Vector2.ZERO)

## The top line of a curtain at screen x: slow billows that drift and change shape.
func _top(k: int, x: float) -> float:
	var t: float = s.t
	var base: float = CURTAIN_Y[k]
	var amp: float = CURTAIN_AMP[k]
	var par: float = CURTAIN_PAR[k]
	var drift: float = CURTAIN_DRIFT[k]
	var wave: float = CURTAIN_WAVE[k]
	var w := x + view_x * par + t * drift
	var bumps := pow(absf(sin(w * wave + t * 0.0021 * (k + 1))), 0.6)
	var slow := _wander(w * 0.004 + t * 0.0013, 900 + k * 50) - 0.5
	return base - amp * bumps - amp * 1.6 * slow + amp * 0.35 * sin(w * 0.041 - t * 0.006)

## How far the fog has parted ahead of the stem (px down), for the middle and near curtains.
func _part(x: float) -> float:
	var a: float = s.t - s.horn
	if a < 0.0 or a > PASS:
		return 0.0
	var d: float = s.dir
	var ahead := (x - _bow_x()) * d
	var open := Kit.span(a, 140, 300) * (1.0 - Kit.span(a, 520, PASS))
	return open * 70.0 * exp(-pow((ahead - 90.0) / 150.0, 2.0)) + open * 35.0 * Kit.span(-ahead, 0, 60) * (1.0 - Kit.span(-ahead, 60, 400))

func _curtain(c: CanvasItem, k: int, steps: Array, col: Color) -> void:
	var step := 32.0 if light else 16.0
	for run in _free():
		if run.y - run.x < 6.0:
			continue
		var tops := PackedFloat32Array()
		var xs := PackedFloat32Array()
		var x := run.x
		while true:
			xs.append(x)
			var y := _top(k, x)
			if k > 0:
				y += _part(x)
			tops.append(y)
			if x >= run.y:
				break
			x = minf(x + step, run.y)
		var low := PackedVector2Array([Vector2(run.y, WATER + 1.0), Vector2(run.x, WATER + 1.0)])   # it lies on the water
		for off: float in steps:
			var poly := PackedVector2Array()
			for i in xs.size():
				poly.append(Vector2(xs[i], minf(tops[i] + off, WATER - 3.0)))
			poly.append_array(low)
			c.draw_colored_polygon(poly, col)

## The cranes and the chimney of the port, grey in the white. Each crane shows for a few seconds now and then.
func _shapes(c: CanvasItem) -> void:
	var t: float = s.t
	var seen := PackedFloat32Array()
	for k in 6:
		var v := Kit.ease_io(Kit.span(_wander(t * 0.0045 + k * 7.3, 400 + k * 31), 0.45, 0.85))
		seen.append(0.03 + 0.36 * v)
	for wi in WIDTHS:
		var lines := PackedVector2Array()
		var tones := PackedColorArray()
		for e: Array in CRANES:
			if int(e[4]) != wi:
				continue
			var a: float = seen[int(e[5])]
			var col := Color(0.47, 0.46, 0.49, a)
			for m in 2:
				var x0: float = e[0]
				var x1: float = e[2]
				if m == 1:
					x0 = 1920.0 - x0
					x1 = 1920.0 - x1
				x0 -= view_x
				x1 -= view_x
				if maxf(x0, x1) < -10.0 or minf(x0, x1) > 970.0:
					continue
				lines.append(Vector2(x0, float(e[1])))
				lines.append(Vector2(x1, float(e[3])))
				tones.append(col)
		if lines.size() > 1:
			c.draw_multiline_colors(lines, tones, wi * 1.5 + 1.5)
	# a far chimney with a thread of smoke
	var a5: float = seen[5]
	for m in 2:
		var x := (640.0 if m == 0 else 1280.0) - view_x
		if x < -30.0 or x > 990.0 or _behind_boxes(x - 10.0, x + 10.0):
			continue
		var col := Color(0.44, 0.42, 0.43, a5 * 0.9)
		c.draw_colored_polygon(PackedVector2Array([Vector2(x - 9, 272), Vector2(x - 5, 132), Vector2(x + 5, 132), Vector2(x + 9, 272)]), col)
		c.draw_line(Vector2(x - 6, 146), Vector2(x + 6, 146), Color(0.5, 0.45, 0.42, a5 * 0.8), 4.0)
		if not light:
			for j in 6:
				var u := fposmod(t * 0.0025 + j / 6.0, 1.0)
				var p := Vector2(x + 70.0 * u + 10.0 * sin(t * 0.01 + j), 128.0 - 60.0 * u)
				c.draw_circle(p, 5.0 + 16.0 * u, Color(0.6, 0.58, 0.58, a5 * 0.35 * (1.0 - u)))

# ---------------------------------------------------------------- the ship

## The screen x of the stem at deck height.
func _bow_x() -> float:
	var a: float = s.t - s.horn
	var d: float = s.dir
	return 684.0 - d * 600.0 + d * SPEED * a - view_x * DEPTH

## Deck (x) and keel line (y) at u px behind the stem: a raked, flared stem, a sheer, the bridge and the funnel.
func _hull(u: float) -> Vector2:
	var top := 150.0 - 16.0 * pow(1.0 - Kit.span(u, 0.0, 300.0), 2.0)
	if u >= 660.0 and u <= 780.0:
		top = 46.0
	elif u >= 640.0 and u <= 800.0:
		top = 78.0
	elif u >= 820.0 and u <= 870.0:
		top = 14.0 + (u - 820.0) * 0.2
	var low := WATER
	if u < 46.0:
		low = WATER - (WATER - top) * pow(1.0 - u / 46.0, 1.7) + 2.0
	return Vector2(top, low)

## The hull as filled shapes, grown by `grow` px for the soft edge, cut where the containers stand.
func _ship_shape(c: CanvasItem, grow: float, col: Color, cut := -1000.0) -> void:
	var d: float = s.dir
	var bow := _bow_x() + d * grow
	var xs := PackedFloat32Array()
	var tops := PackedFloat32Array()
	var lows := PackedFloat32Array()
	for u in HULL_U:
		var h := _hull(u)
		xs.append(bow - d * u)
		tops.append(maxf(h.x - grow, cut))
		lows.append(maxf(h.y, cut + 0.5))
	if d > 0.0:
		xs.reverse()
		tops.reverse()
		lows.reverse()
	for run in _free():
		var a := maxf(run.x, xs[0])
		var b := minf(run.y, xs[xs.size() - 1])
		if b - a < 2.0:
			continue
		var up := PackedVector2Array()
		var down := PackedVector2Array()
		up.append(Vector2(a, _along(xs, tops, a)))
		down.append(Vector2(a, _along(xs, lows, a)))
		for i in xs.size():
			if xs[i] > a + 0.01 and xs[i] < b - 0.01:
				up.append(Vector2(xs[i], tops[i]))
				down.append(Vector2(xs[i], lows[i]))
		up.append(Vector2(b, _along(xs, tops, b)))
		down.append(Vector2(b, _along(xs, lows, b)))
		down.reverse()
		up.append_array(down)
		c.draw_colored_polygon(up, col)

func _along(xs: PackedFloat32Array, ys: PackedFloat32Array, x: float) -> float:
	for i in range(1, xs.size()):
		if xs[i] >= x:
			return lerpf(ys[i - 1], ys[i], clampf((x - xs[i - 1]) / maxf(xs[i] - xs[i - 1], 0.001), 0.0, 1.0))
	return ys[ys.size() - 1]

## 0 to 1: the soft shadow, the hard wall, the light at the mast.
func _shade() -> Vector3:
	var a: float = s.t - s.horn
	var gone := 1.0 - Kit.ease_io(Kit.span(a, 520, PASS))
	var soft := Kit.ease_io(Kit.span(a, 60, 260)) * gone
	var hard := Kit.ease_io(Kit.span(a, 200, 400)) * gone
	var lamp := Kit.ease_io(Kit.span(a, 28, 110)) * (1.0 - Kit.span(a, 560, PASS - 40))
	return Vector3(soft, hard, lamp)

func _ship(c: CanvasItem) -> void:
	var a: float = s.t - s.horn
	if a < 0.0 or a > PASS:
		return
	var sh := _shade()
	var body := Color(0.37, 0.39, 0.45)
	if sh.x > 0.0:
		for g: float in ([24.0, 10.0] if light else [44.0, 34.0, 25.0, 17.0, 9.0]):
			_ship_shape(c, g, Color(body, (0.08 if light else 0.055) * sh.x))
	if sh.y > 0.0:
		_ship_shape(c, 0.0, Color(body, 0.56 * sh.y))
		_ship_shape(c, 0.0, Color(body.darkened(0.2), 0.14 * sh.y), 190.0)
		_ship_shape(c, 0.0, Color(body.darkened(0.2), 0.16 * sh.y), 236.0)
		# a faint reflection of the hull in the milk, broken by the ripples
		var d: float = s.dir
		var bow := _bow_x()
		var lines := PackedVector2Array()
		for j in 4:
			var y := WATER + 3.0 + j * 5.0
			var wob := sin(s.t * 0.05 + j * 1.7) * 6.0
			var x0 := bow - d * 40.0 + wob
			var x1 := x0 - d * 2000.0
			_water_line(lines, minf(x0, x1), maxf(x0, x1), y)
		if lines.size() > 1:
			c.draw_multiline(lines, Color(body, 0.16 * sh.y), 3.0)
		# white water at the stem
		var foot := bow - d * 46.0
		var foam := PackedVector2Array()
		var sway := sin(s.t * 0.11) * 3.0
		for j in 3:
			var near := foot + d * (3.0 - j)
			var far := foot - d * (40.0 + 35.0 * j + sway)
			_water_line(foam, minf(near, far), maxf(near, far), WATER + 1.5 + j * 3.5)
		if foam.size() > 1:
			c.draw_multiline(foam, Color(1.0, 1.0, 1.0, 0.6 * sh.y), 2.0)
	# the mast and its light: the first thing you see
	var d2: float = s.dir
	var mx := _bow_x() - d2 * MAST_U
	if sh.y > 0.0 and not _behind_boxes(mx - 2.0, mx + 2.0):
		c.draw_line(Vector2(mx, _hull(MAST_U).x), Vector2(mx, 54.0), Color(body, 0.5 * sh.y), 3.0)
	if sh.z > 0.0:
		var lamp := Vector2(mx, 50.0)
		var rings := 2 if light else 4
		for k in rings:
			c.draw_circle(lamp, LAMP_R[k], Color(1.0, 0.95, 0.78, LAMP_A[k] * sh.z))
		var side := Vector2(_bow_x() - d2 * 28.0, 160.0)
		if not _behind_boxes(side.x - 8.0, side.x + 8.0):
			var green := Color(0.55, 1.0, 0.7) if d2 > 0.0 else Color(1.0, 0.5, 0.45)
			c.draw_circle(side, 11.0, Color(green, 0.12 * sh.z))
			c.draw_circle(side, 3.0, Color(green, 0.55 * sh.z))

## Slow curls where the fog closes behind the ship.
func _curls(c: CanvasItem) -> void:
	var a: float = s.t - s.horn
	if light or a < 0.0 or a > PASS + 340:
		return
	var d: float = s.dir
	var t: float = s.t
	for k in 12:
		var start := (60.0 + k * 105.0 + 170.0) / SPEED
		var age := a - start
		if age < 0.0 or age > 330.0:
			continue
		var u := age / 330.0
		var low := k % 3 == 2
		var r := (14.0 + 16.0 * Kit.ease_out(u)) if low else (18.0 + 38.0 * Kit.ease_out(u))
		var x := 684.0 - d * 600.0 + d * (60.0 + k * 105.0) - view_x * DEPTH + d * 0.12 * age
		var y := (262.0 - 8.0 * u) if low else (132.0 + 30.0 * Kit.noise(k + 70) - 22.0 * u)
		if x < -r or x > Kit.W + r or (_behind_boxes(x - r, x + r) and y + r > 105.0):
			continue
		var al := Kit.swell(u) * (1.0 - Kit.span(a, PASS - 60, PASS + 340))
		var spin := d * (age * 0.018 + k)
		var white := Color(0.99, 0.98, 0.95)
		var mid := Vector2(x, y)
		c.draw_circle(mid, r * 0.55, Color(white, 0.12 * al))
		for j in 3:
			var p := mid + Vector2(r * 0.48, 0).rotated(spin + j * TAU / 3.0)
			c.draw_circle(p, r * (0.42 + 0.1 * j), Color(white, 0.1 * al))

# ---------------------------------------------------------------- the water

## Adds a line on the milk from x0 to x1 (screen), only where the water shows between the posts and ropes.
func _water_line(out: PackedVector2Array, x0: float, x1: float, y: float) -> void:
	for w in OPEN_WATER:
		var a := maxf(x0, maxf(w.x - view_x, 0.0))
		var b := minf(x1, minf(w.y - view_x, Kit.W))
		if b - a > 1.0:
			out.append(Vector2(a, y))
			out.append(Vector2(b, y))

func _water(c: CanvasItem) -> void:
	var t: float = s.t
	var light_lines := PackedVector2Array()
	var dark_lines := PackedVector2Array()
	for j in (4 if light else 7):
		var y := 294.0 + j * 3.3
		for k in 5:
			var n := j * 13 + k
			var x := fposmod(Kit.noise(n) * 1400.0 + t * (0.05 + 0.04 * Kit.noise(n + 7)) * (1.0 if j % 2 == 0 else -1.0) - view_x, 1400.0) - 220.0
			var long := 60.0 + 120.0 * Kit.noise(n + 3)
			if k % 2 == 0:
				_water_line(light_lines, x, x + long, y)
			else:
				_water_line(dark_lines, x, x + long, y)
	if light_lines.size() > 1:
		c.draw_multiline(light_lines, Color(1.0, 1.0, 0.98, 0.5), 1.0)
	if dark_lines.size() > 1:
		c.draw_multiline(dark_lines, Color(0.55, 0.57, 0.62, 0.3), 1.0)
	# the wave of the ship: it leaves the hull when the stem passes, and slaps the wall a few seconds later
	var a: float = s.t - s.horn
	if a < 0.0 or a > PASS + 400:
		return
	var d: float = s.dir
	var bow := _bow_x()
	var crest := PackedVector2Array()
	var trough := PackedVector2Array()
	var spray := PackedVector2Array()
	var step := 24.0 if light else 12.0
	var x := 0.0
	while x < Kit.W:
		var since := (bow - x) * d / SPEED - 40.0        # ticks since the stem passed this x
		var mid := x + step * 0.5
		if since > 0.0 and since < 170.0:
			var y := WATER + 3.0 + (WALL - WATER - 5.0) * Kit.ease_io(since / 170.0)
			var lift := sin(mid * 0.05) * 0.8
			_water_line(crest, x, x + step, y + lift)
			_water_line(trough, x, x + step, y - 2.5 + lift)
		elif since >= 170.0 and since < 230.0 and not light:
			var u := (since - 170.0) / 60.0
			for k in 2:
				var n := int(x) * 7 + k
				var bx := x + step * Kit.noise(n)
				var by := WALL - 2.0 - 16.0 * (0.6 + 0.6 * Kit.noise(n + 1)) * 4.0 * u * (1.0 - u)
				if _water_free(bx):
					spray.append(Vector2(bx, by))
					spray.append(Vector2(bx, by + 2.2))
		x += step
	if trough.size() > 1:
		c.draw_multiline(trough, Color(0.5, 0.52, 0.58, 0.45), 2.0)
	if crest.size() > 1:
		c.draw_multiline(crest, Color(1.0, 1.0, 1.0, 0.85), 2.0)
	if spray.size() > 1:
		c.draw_multiline(spray, Color(1.0, 1.0, 1.0, 0.9), 2.2)

func _water_free(x: float) -> bool:
	for w in OPEN_WATER:
		if x > w.x - view_x and x < w.y - view_x:
			return true
	return false

# ---------------------------------------------------------------- the quay and the street

func _veil(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, Kit.W, Kit.H), Color(0.84, 0.84, 0.86, 0.2))
	c.draw_rect(Rect2(0, 336, Kit.W, 38), Color(0.82, 0.82, 0.86, 0.22))          # the wet quay, full of orange light
	var box := Vector2(maxf(CONT_A - view_x, 0.0), minf(CONT_B - view_x, Kit.W))      # haze on the containers, so the fighters stand out
	if box.y > box.x:
		c.draw_rect(Rect2(box.x, 100, box.y - box.x, 252), Color(0.86, 0.86, 0.88, 0.2))
	var pale := Color(0.8, 0.8, 0.85, 0.22)
	for p in SPOTS:
		for m in 2:
			var x := (p.x if m == 0 else 1920.0 - p.x) - view_x
			if x < -p.z or x > Kit.W + p.z:
				continue
			c.draw_set_transform(Vector2(x, p.y), 0.0, Vector2(1.0, minf(p.w / p.z, 0.32)))
			c.draw_circle(Vector2.ZERO, p.z, pale)
			if not light:
				c.draw_circle(Vector2.ZERO, p.z * 0.6, pale)
	c.draw_set_transform(Vector2.ZERO)

func _drops(c: CanvasItem) -> void:
	var t: float = s.t
	for i in DROPS.size():
		var p := DROPS[i]
		for m in 2:
			var x := (p.x if m == 0 else 1920.0 - p.x) - view_x
			if x < -5.0 or x > Kit.W + 5.0:
				continue
			var whole := 110.0 + 70.0 * Kit.noise(i + 30)
			var age := fposmod(t + Kit.noise(i + 40) * 300.0, whole)
			var grow := 70.0
			var col := Color(0.95, 0.97, 1.0, 0.9)
			if age < grow:
				c.draw_circle(Vector2(x, p.y + 1.0 + age / grow * 1.5), 0.8 + 1.4 * age / grow, col)
			elif age < grow + 7.0:
				var u := (age - grow) / 7.0
				c.draw_circle(Vector2(x, lerpf(p.y + 2.5, p.z, u * u)), 1.8, col)
			elif age < grow + 20.0 and not light:
				var u := (age - grow - 7.0) / 13.0
				c.draw_set_transform(Vector2(x, p.z), 0.0, Vector2(1.0, 0.3))
				c.draw_arc(Vector2.ZERO, 2.0 + 6.0 * u, 0.0, TAU, 10, Color(0.95, 0.97, 1.0, 0.6 * (1.0 - u)), 1.4)
				c.draw_set_transform(Vector2.ZERO)

## Thin threads of mist that lie on the street.
func _threads(c: CanvasItem, from: int, many: int, y0: float, y1: float) -> void:
	var t: float = s.t
	for j in 3:
		var lines := PackedVector2Array()
		for i in range(from, from + many):
			var y := y0 + (y1 - y0) * Kit.noise(i + 600) + sin(t * 0.008 + i) * 2.0
			var near := (y - 356.0) / 180.0
			var x := fposmod(Kit.noise(i + 610) * 1500.0 + t * (0.12 + 0.18 * Kit.noise(i + 620)) - view_x * (0.9 + 0.3 * near), 1500.0) - 270.0
			var long := (90.0 + 140.0 * Kit.noise(i + 630)) * (1.0 - 0.3 * j)
			lines.append(Vector2(x - long, y))
			lines.append(Vector2(x + long, y + sin(t * 0.01 + i * 2.0) * 1.5))
		if lines.size() > 1:
			c.draw_multiline(lines, Color(0.96, 0.96, 0.97, THREAD_A[j]), THREAD_W[j])

# ---------------------------------------------------------------- the gull

func _gull(c: CanvasItem) -> void:
	var t: float = s.t
	var g0: float = s.g0
	var stay: float = s.stay
	var age := t - g0
	if age < 0.0 or age > 2.0 * FLY + stay:
		return
	var post := POSTS[int(s.post)]
	var at := Vector2(post.x - view_x, post.y)
	var from: float = s.from
	var face: float = s.face
	if age < FLY:            # out of the white, gliding down to the post
		var u := age / FLY
		var v := Kit.ease_out(u)
		var start := at + Vector2(from * 430.0, -190.0)
		var bend := at + Vector2(from * 150.0, -150.0)
		var p := start.lerp(bend, v).lerp(bend.lerp(at, v), v)
		var flap := sin(age * 0.45) * (1.0 - Kit.span(u, 0.55, 0.8)) + Kit.span(u, 0.8, 1.0) * -0.9
		_flier(c, p, -from, flap, Kit.span(u, 0.0, 0.55), 1.3)
		return
	var off := age - FLY - stay
	if off < 0.0:            # on the post: lands with a small squash, turns to look, bobs
		var land := age - FLY
		var squash := 1.0 - 0.12 * Kit.swell(Kit.span(land, 0, 10))
		var bob := 1.0 - 0.04 * maxf(0.0, sin(t * 0.09)) * Kit.span(land, 20, 40)
		_perch(c, at, face, squash * bob)
		return
	if off < 8.0:            # crouches before it jumps
		_perch(c, at, face, 1.0 - 0.1 * Kit.swell(off / 8.0))
		return
	var u2 := (off - 8.0) / (FLY - 8.0)
	var v2 := Kit.ease_in(u2)
	var away := at + Vector2(face * (60.0 * u2 + 380.0 * v2), -40.0 * u2 - 170.0 * v2)
	_flier(c, away, face, sin(off * 0.5), 1.0 - Kit.span(u2, 0.45, 1.0), 1.3)

func _perch(c: CanvasItem, at: Vector2, face: float, squash: float) -> void:
	Kit.shadow(c, at + Vector2(0, 1), 34.0)
	c.draw_set_transform(at, 0.0, Vector2(-face * 0.72, 0.72 * squash))     # the drawing looks to the left
	Kit.Art.put(c, "beach", "gull", Vector2.ZERO)
	c.draw_set_transform(Vector2.ZERO)

## A gull in flight, seen from the side: white body, grey wings that beat; `seen` 0 is lost in the fog.
func _flier(c: CanvasItem, at: Vector2, face: float, flap: float, seen: float, size: float) -> void:
	if seen <= 0.01:
		return
	var fog := Color(0.92, 0.91, 0.87)
	var alpha := clampf(seen * 1.6, 0.0, 1.0)
	var ink := Color(Color(0.22, 0.2, 0.26).lerp(fog, 1.0 - seen), alpha)
	var white := Color(Color(0.99, 0.99, 0.98).lerp(fog, 1.0 - seen), alpha)
	var grey := Color(Color(0.55, 0.57, 0.66).lerp(fog, 1.0 - seen), alpha)
	var none := PackedVector2Array()
	c.draw_set_transform(at, 0.0, Vector2(face * size, size))
	# the far wing, behind the body: only its upper part shows
	var ff := flap * 0.8
	c.draw_primitive(PackedVector2Array([Vector2(5, -3), Vector2(-5, -3), Vector2(-7, -3.0 - 18.0 * ff)]),
		PackedColorArray([grey.darkened(0.12), grey.darkened(0.12), grey.darkened(0.3)]), none)
	c.draw_set_transform(at, 0.0, Vector2(face * size, size * 0.42))
	c.draw_circle(Vector2.ZERO, 14.5, ink)
	c.draw_circle(Vector2.ZERO, 12.5, white)
	c.draw_set_transform(at, 0.0, Vector2(face * size, size))
	c.draw_circle(Vector2(13, -4), 6.2, ink)
	c.draw_circle(Vector2(13, -4), 4.8, white)
	c.draw_primitive(PackedVector2Array([Vector2(17, -5.5), Vector2(25, -3.5), Vector2(17, -2.5)]),
		PackedColorArray([Color(1.0, 0.72, 0.2, alpha), Color(1.0, 0.72, 0.2, alpha), Color(1.0, 0.72, 0.2, alpha)]), none)
	c.draw_primitive(PackedVector2Array([Vector2(-10, -3), Vector2(-21, -5), Vector2(-20, 2), Vector2(-10, 2)]),
		PackedColorArray([white, white, white, white]), none)
	# the near wing, in front: bent at the elbow, grey with a dark tip
	var wa := Vector2(7, -2)
	var wb := Vector2(-7, -2)
	var wc := Vector2(4, -2.0 - 14.0 * flap)
	var wd := Vector2(-8, -2.0 - 12.0 * flap)
	var we := Vector2(-15, -2.0 - 25.0 * flap)
	c.draw_primitive(PackedVector2Array([wa, wb, wd]), PackedColorArray([grey, grey, grey]), none)
	c.draw_primitive(PackedVector2Array([wa, wd, wc]), PackedColorArray([grey, grey, grey]), none)
	c.draw_primitive(PackedVector2Array([wc, wd, we]), PackedColorArray([grey, grey, ink]), none)
	c.draw_polyline(PackedVector2Array([wa, wc, we, wd, wb]), Color(ink, alpha * 0.7), 1.3)
	c.draw_set_transform(Vector2.ZERO)

# ---------------------------------------------------------------- draw

func draw(c: CanvasItem) -> void:
	var sp := _profile()
	_veil(c)
	_sky(c, sp)
	var white := Color(0.99, 0.98, 0.95)
	if not light:
		_curtain(c, 0, [0.0, 12.0, 26.0], Color(white, 0.18))
	_shapes(c)
	if not light:
		_curtain(c, 1, [0.0, 12.0, 26.0], Color(white, 0.2))
		_ship(c)
		_curls(c)
		_curtain(c, 2, [0.0, 8.0, 17.0, 28.0], Color(white, 0.18))
	else:
		_ship(c)
		_curtain(c, 1, [0.0, 18.0], Color(white, 0.3))
	_water(c)
	_drops(c)
	_threads(c, 0, 4 if light else 11, 362.0, 480.0)
	_gull(c)

func draw_front(c: CanvasItem) -> void:
	_threads(c, 40, 2 if light else 4, 494.0, 530.0)

func make_sounds() -> Dictionary:
	# the horn: two low notes a fifth apart, swelling and long, made of many soft overlapping tones; then its echo
	var horn := PackedFloat32Array()
	for k in 12:
		var part := Synth.mix([Synth.tone(110, 109, 0.75, 0.055, "triangle", 0.3), Synth.tone(165, 164, 0.75, 0.03, "sine", 0.3)])
		horn = Synth.after(horn, part, k * 0.19)
	var echo := PackedFloat32Array()
	for k in 7:
		echo = Synth.after(echo, Synth.tone(110, 108, 0.7, 0.018, "triangle", 0.3), k * 0.19)
	horn = Synth.after(horn, echo, 1.9)
	return {
		"horn": horn,
		"slap": Synth.mix([Synth.hiss(0.55, 0.22, 0.75), Synth.tone(150, 70, 0.3, 0.12)]),
		"lap": Synth.hiss(0.9, 0.07, 0.85),
		"gull": Synth.after(Synth.tone(1500, 1080, 0.2, 0.07, "triangle", 0.02), Synth.tone(1380, 880, 0.3, 0.06, "triangle", 0.02), 0.24)}
