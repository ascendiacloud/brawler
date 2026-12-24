extends "res://kit/piece.gd"
## JACARANDA DUSK by the river.
## 0 s      orange light. Purple flowers come down like little bells, mouth up, turning and swinging. Some are already on the stone.
## 1.5 s    the first lamp tries: a blink, dark, two blinks, and then it holds, a bit too bright before it settles.
##          Its light falls in a pool on the floor. A moment later the first moths come in from the dark and go round it.
## 3 to 9 s the other lamps, one at a time, in no order. The evening goes from orange to violet while they come on.
## 4 s      a gust: the air pushes the falling flowers aside and rolls those on the floor, which lift, tumble and lie down again.
##          More gusts every five to eight seconds. Now and then an old lamp loses its light for a blink.
const ROAD := 1500.0
const SIDE := 270.0
const LAMPS := 5
const TOP := 128.0          # the bulb
const FOOT := 352.0
const MANY := 46
const PETAL: Array[Color] = [Color("a77bf3"), Color("8d5fe0"), Color("c39bff")]

func info() -> Dictionary:
	return {"kind": "weather", "title": "Jacaranda dusk", "city": "porto_alegre", "seconds": 20}

func start() -> void:
	s.lamps = []            # the tick in which each one starts to blink
	for i in LAMPS:
		s.lamps.append(-1)
	s.lamp_next = 80
	s.sick = [0, -1000]     # which lamp fails for a moment, and when
	s.gust = -1000
	s.gust_way = 1
	s.gust_next = 230
	s.flowers = []
	for i in MANY:
		var f := _fresh()
		f.z = rand_float(0.0, 420.0) if i % 3 != 0 else 0.0
		if f.z == 0.0:
			f.lie = rand_int(1, 380)      # those already lying have lain there a while, so they do not all fade together
		s.flowers.append(f)

func _fresh() -> Dictionary:
	return {"x": rand_float(0.0, ROAD), "y": rand_float(358.0, 505.0), "z": rand_float(430.0, 620.0), "vx": 0.0, "vz": -1.0,
		"a": rand_float(0.0, TAU), "spin": rand_float(0.03, 0.075) * (rand_int(0, 1) * 2 - 1), "lie": 0, "tint": rand_int(0, 2), "beat": rand_float(0.0, TAU)}

func _wind(x: float) -> float:
	var age: float = s.t - s.gust - x * 0.03      # it crosses the street
	return Kit.swell(Kit.span(age, 0, 85)) * float(s.gust_way)

func tick(_inputs: Array) -> void:
	var now: int = s.t
	if now == s.lamp_next:
		var dark := []
		for i in LAMPS:
			if s.lamps[i] < 0:
				dark.append(i)
		if dark.is_empty():
			s.sick = [rand_int(0, LAMPS - 1), now]
			s.lamp_next = now + rand_int(260, 520)
		else:
			s.lamps[dark[rand_int(0, dark.size() - 1)]] = now
			s.lamp_next = now + rand_int(75, 150)
		play("spark")
	for i in LAMPS:
		if s.lamps[i] >= 0 and now == s.lamps[i] + 46:
			play("hum")
	if now == s.gust_next:
		s.gust = now
		s.gust_way = 1 if rand_int(0, 2) > 0 else -1
		s.gust_next = now + rand_int(300, 480)
		play("gust")
	for i in MANY:
		var f: Dictionary = s.flowers[i]
		var blow := _wind(f.x)
		if f.z > 0.0 or f.vz > 0.0:
			var beat: float = f.beat + now * 0.055
			f.vx = lerpf(f.vx, sin(beat) * 1.3 + blow * 5.0, 0.07)
			f.vz = lerpf(f.vz, -1.55 + 0.55 * cos(beat * 2.0) + absf(blow) * 1.2, 0.08)
			f.a += f.spin + f.vx * 0.012
			f.z += f.vz
			if f.z <= 0.0:
				f.z = 0.0
				f.vz = 1.1 if f.lie == 0 else 0.0      # one small bounce
				f.lie = maxi(f.lie, 1)
		else:
			f.lie += 1
			f.vz = 0.0
			f.vx *= 0.86
			if absf(blow) > 0.35 + 0.4 * Kit.noise(i):
				f.vx = lerpf(f.vx, blow * 4.2, 0.12)
				f.a += f.vx * 0.05
				if rand_int(0, 40) == 0:
					f.vz = rand_float(1.0, 2.6)
			if f.lie > 420:
				s.flowers[i] = _fresh()
				continue
		f.x = fposmod(f.x + f.vx, ROAD)

func _place(x: float) -> float:
	return fposmod(x - view_x + SIDE, ROAD) - SIDE

func _lit(i: int) -> float:
	var began: int = s.lamps[i]
	if began < 0:
		return 0.0
	var age: float = s.t - began
	if age < 46.0:          # blink, dark, blink blink, dark
		for b: Vector3 in [Vector3(0, 4, 0.45), Vector3(17, 21, 0.7), Vector3(25, 34, 0.55)]:
			if age >= b.x and age < b.y:
				return b.z
		return 0.06
	var out := 1.0 + 0.35 * exp(-(age - 46.0) * 0.09) + 0.025 * sin(age * 0.21)
	if s.sick[0] == i:
		var bad: float = s.t - s.sick[1]
		if bad >= 0.0 and bad < 26.0:
			out *= 0.35 if int(bad / 5.0) % 2 == 0 else 0.9
	return out

## A pool of warm light on the stone: one fan of triangles, bright in the middle and gone at the rim, so it has no bands.
func _pool(c: CanvasItem, x: float, k: float) -> void:
	var sides := 14 if light else 28
	var mid := Vector2(x, 414.0)
	var warm := Color(1.0, 0.82, 0.5, minf(0.58 * k, 0.66))
	var rim := Color(1.0, 0.7, 0.32, 0.0)
	var pts := PackedVector2Array([mid])
	var cols := PackedColorArray([warm])
	for j in sides + 1:
		var a := TAU * j / sides
		pts.append(mid + Vector2(cos(a) * 128.0, sin(a) * 40.0))
		cols.append(rim)
	for j in sides:
		c.draw_polygon(PackedVector2Array([pts[0], pts[j + 1], pts[j + 2]]), PackedColorArray([cols[0], cols[j + 1], cols[j + 2]]))
	c.draw_polygon(PackedVector2Array([Vector2(x - 14, TOP + 12), Vector2(x + 14, TOP + 12), Vector2(x + 135, 414), Vector2(x - 135, 414)]),
		PackedColorArray([Color(1, 0.85, 0.5, 0.26 * k), Color(1, 0.85, 0.5, 0.26 * k), Color(1, 0.75, 0.4, 0.0), Color(1, 0.75, 0.4, 0.0)]))

func _post(c: CanvasItem, x: float, k: float) -> void:
	var iron := Color("3b3350")
	var edge := Color("7d6c93").lerp(Color("ffcf8a"), clampf(k, 0.0, 1.0) * 0.6)
	Kit.shadow(c, Vector2(x, FOOT + 2), 58.0)
	Kit.shape(c, PackedVector2Array([Vector2(x - 17, FOOT), Vector2(x - 13, FOOT - 14), Vector2(x - 7, FOOT - 34), Vector2(x + 7, FOOT - 34), Vector2(x + 13, FOOT - 14), Vector2(x + 17, FOOT)]), iron, 2.5)
	Kit.box(c, Rect2(x - 4, TOP + 20, 8, FOOT - 54 - TOP), iron, 2.5)
	c.draw_line(Vector2(x - 2, TOP + 22), Vector2(x - 2, FOOT - 36), edge, 2.0)
	for y: float in [FOOT - 40.0, TOP + 72.0, TOP + 26.0]:
		Kit.box(c, Rect2(x - 8, y, 16, 5), iron.lightened(0.12), 2.0)
	for side: float in [-1.0, 1.0]:         # two scrolls of iron under the lantern
		c.draw_arc(Vector2(x + side * 15, TOP + 40), 10.0, 0.0, TAU * 0.8, 12, Kit.INK, 5.0)
		c.draw_arc(Vector2(x + side * 15, TOP + 40), 10.0, 0.0, TAU * 0.8, 12, edge, 2.0)
	var glass := Color("6a5a78").lerp(Color("ffe39a"), clampf(k, 0.0, 1.0))
	Kit.shape(c, PackedVector2Array([Vector2(x - 11, TOP + 18), Vector2(x - 19, TOP - 16), Vector2(x + 19, TOP - 16), Vector2(x + 11, TOP + 18)]), glass, 3.0)
	c.draw_line(Vector2(x - 5, TOP + 17), Vector2(x - 8, TOP - 15), Kit.INK, 1.8)
	c.draw_line(Vector2(x + 5, TOP + 17), Vector2(x + 8, TOP - 15), Kit.INK, 1.8)
	Kit.shape(c, PackedVector2Array([Vector2(x - 24, TOP - 17), Vector2(x - 9, TOP - 32), Vector2(x, TOP - 42), Vector2(x + 9, TOP - 32), Vector2(x + 24, TOP - 17)]), iron, 2.5)
	if k > 0.1:
		c.draw_circle(Vector2(x, TOP + 1), 7.0 * minf(k, 1.2), Color(1, 1, 0.9, minf(k, 1.0)))
		for j in (2 if light else 5):
			c.draw_circle(Vector2(x, TOP), 26.0 + 17.0 * j, Color(1.0, 0.78, 0.38, 0.1 * k))

func _moths(c: CanvasItem, i: int, x: float) -> void:
	var began: int = s.lamps[i]
	if began < 0:
		return
	for m in (2 if light else 5):
		var n := i * 50 + m * 7
		var age: float = s.t - began - 85 - m * 38
		if age < 0.0:
			continue
		var come := Kit.ease_out(Kit.span(age, 0, 110))
		var clock := age * (0.055 + 0.035 * Kit.noise(n)) + n
		var wide := 26.0 + 26.0 * Kit.noise(n + 1) + 9.0 * sin(age * 0.031 + n)
		var ring := Vector2(cos(clock) * wide, sin(clock * 1.27) * wide * 0.62) + Vector2(sin(age * 0.33 + n), cos(age * 0.27)) * 4.0
		var away := Vector2((Kit.noise(n + 2) - 0.5) * 900.0, -190.0 - 90.0 * Kit.noise(n + 3))
		var p := Vector2(x, TOP) + away.lerp(ring, come)
		var flap := absf(sin(age * 0.75 + n))
		var up := 7.0 * flap + 1.5
		var col := Color("ffeec2") if ring.y > 0.0 else Color("c9a27c")
		c.draw_primitive(PackedVector2Array([p, p + Vector2(-7, -up), p + Vector2(-6, 3)]), PackedColorArray([col, col, col]), PackedVector2Array())
		c.draw_primitive(PackedVector2Array([p, p + Vector2(7, -up), p + Vector2(6, 3)]), PackedColorArray([col, col, col]), PackedVector2Array())
		c.draw_line(p + Vector2(0, -3), p + Vector2(0, 4), Color("4b3550"), 2.2)

## A jacaranda flower: a curved tube that opens in five uneven petals. On the floor it lies flat.
func _flower(c: CanvasItem, at: Vector2, angle: float, size: float, tint: int, flat: float, alpha: float, glow: float) -> void:
	var col := PETAL[tint].lerp(Color("ffd0c0"), glow * 0.4)
	col.a = alpha
	var dark := Color(col.darkened(0.42), alpha)
	c.draw_set_transform_matrix(Transform2D(Vector2(cos(angle), sin(angle) * flat) * size, Vector2(-sin(angle), cos(angle) * flat) * size, at))
	var ink := Color(Kit.INK, 0.8 * alpha)
	if light:
		c.draw_colored_polygon(PackedVector2Array([Vector2(-0.9, -1.0), Vector2(0, -0.6), Vector2(0.9, -1.0), Vector2(0.45, 0.1), Vector2(0.15, 1.3), Vector2(-0.25, 1.2), Vector2(-0.45, 0.1)]), col)
		return
	c.draw_colored_polygon(PackedVector2Array([Vector2(-0.62, -0.5), Vector2(0.62, -0.5), Vector2(0.52, 0.35), Vector2(0.3, 1.5), Vector2(-0.35, 1.45), Vector2(-0.55, 0.35)]), ink)
	for k in 5:
		c.draw_circle(Vector2((k - 2) * 0.46, -0.62 - 0.2 * float(k % 2) + 0.1 * absf(k - 2.0)), 0.5, ink)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-0.48, -0.5), Vector2(0.48, -0.5), Vector2(0.38, 0.35), Vector2(0.16, 1.32), Vector2(-0.2, 1.3), Vector2(-0.42, 0.35)]), dark)
	c.draw_line(Vector2(-0.2, -0.3), Vector2(-0.08, 1.1), col, 0.26)
	for k in 5:
		c.draw_circle(Vector2((k - 2) * 0.46, -0.62 - 0.2 * float(k % 2) + 0.1 * absf(k - 2.0)), 0.36, col.lightened(0.22 if k < 3 else 0.0))
	c.draw_circle(Vector2(0, -0.5), 0.2, Color(1.0, 0.95, 0.85, alpha))

func _one(c: CanvasItem, f: Dictionary, pools: Array) -> void:
	var x := _place(f.x)
	if x < -20.0 or x > 980.0:
		return
	var y: float = f.y
	var z: float = f.z
	var glow := 0.0
	for p: Vector2 in pools:
		glow = maxf(glow, p.y * (1.0 - Kit.span(absf(p.x - x), 40, 130)))
	var size := 7.0 + 3.6 * (y - 358.0) / 147.0
	var alpha := 1.0 - Kit.span(f.lie, 340, 420)
	if z < 260.0 and alpha > 0.5:
		Kit.shadow(c, Vector2(x, y + 2), size * 2.6, z)
	var angle: float = f.a
	var flat := lerpf(0.5, 1.0, Kit.span(z, 0, 14))
	_flower(c, Vector2(x, y - z - 2.0), angle, size, f.tint, flat, alpha, glow)
	c.draw_set_transform(Vector2.ZERO)

func draw(c: CanvasItem) -> void:
	var late := Kit.ease_io(Kit.span(s.t, 0, 620))
	var up := Color(0.17, 0.08, 0.36, 0.16 + 0.42 * late)
	var low := Color(0.22, 0.06, 0.3, 0.1 + 0.34 * late)
	c.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(Kit.W, 0), Vector2(Kit.W, Kit.H), Vector2(0, Kit.H)]), PackedColorArray([up, up, low, low]))
	var pools := []
	for i in LAMPS:
		var x := _place(110.0 + i * ROAD / LAMPS)
		var k := _lit(i)
		pools.append(Vector2(x, k))
		if x > -200.0 and x < 1160.0:
			if k > 0.0:
				_pool(c, x, k)
			_post(c, x, k)
			_moths(c, i, x)
	for i in (14 if light else MANY):
		if s.flowers[i].y < 478.0:
			_one(c, s.flowers[i], pools)

func draw_front(c: CanvasItem) -> void:
	for i in (14 if light else MANY):
		if s.flowers[i].y >= 478.0:
			_one(c, s.flowers[i], [])

func make_sounds() -> Dictionary:
	var tick_tick := Synth.after(Synth.tone(2400, 1700, 0.03, 0.12, "square"), Synth.tone(2600, 1900, 0.03, 0.1, "square"), 0.28)
	return {
		"spark": Synth.after(tick_tick, Synth.hiss(0.09, 0.08, 0.1), 0.42),
		"hum": Synth.mix([Synth.tone(120, 120, 0.9, 0.09, "triangle", 0.02), Synth.tone(1320, 1320, 0.35, 0.05)]),
		"gust": Synth.mix([Synth.hiss(1.7, 0.2, 0.94), Synth.hiss(0.9, 0.04, 0.3)])}
