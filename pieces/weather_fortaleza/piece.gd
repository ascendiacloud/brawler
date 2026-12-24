extends "res://kit/piece.gd"
## SEA BREEZE (Fortaleza). The breeze never stops; every 5 to 8 seconds a gust comes in from the sea.
##
## Storyboard of one gust, in seconds after it begins:
##   0.0  far: the water gets white caps, the sails of the rafts lean over and the rafts run
##   0.4  the palm crown above the street bends, its tips last
##   0.7  the sand on the pavement rises in ribbons, a low cloud of it crosses from left to right
##   1.0  near: ribbons in front of the feet; what lies on the floor (a dry palm leaf, small leaves, a straw hat) is
##        picked up, hops and slides. The hat stands on its brim and rolls like a wheel.
##   2.5  the wind lets go in the same order; the hat wobbles and lies down, the leaves rock down to the floor
## Between gusts: thin slow ribbons, rafts sailing, the crown breathing.
##
## `way` holds how far the wind has carried things at each depth, so speed can change without any jump.
const SAND := Color("ffdf9e")
const SAND_DARK := Color("c98a62")
const RING := 2500.0     # the loose things live on a ring this long; the screen sees a part of it
# parts of the painting that stand in front of the sea, at the height of the horizon
const HIDES := [[-30.0, 25.0], [140.0, 168.0], [354.0, 453.0], [652.0, 696.0], [811.0, 830.0], [903.0, 960.0]]

func info() -> Dictionary:
	return {"kind": "weather", "title": "Sea breeze", "city": "fortaleza", "seconds": 20}

func start() -> void:
	s.gust = -1000
	s.power = 1.0
	s.next = 130
	s.way = [0.0, 0.0, 0.0]      # sea, pavement, near the camera
	s.things = []
	#            what it is, x, floor y
	for t: Array in [["hat", 330.0, 470.0], ["frond", 90.0, 372.0], ["leaf", 520.0, 366.0], ["leaf", 60.0, 478.0], ["leaf", 1500.0, 474.0],
			["frond", 1650.0, 476.0], ["leaf", 2050.0, 370.0], ["leaf", 2200.0, 480.0], ["leaf", 1130.0, 368.0]]:
		s.things.append({"what": t[0], "x": t[1], "y": t[2], "z": 0.0, "vx": 0.0, "vz": 0.0, "rot": rand_float(0.0, 6.0), "up": 0.0})

## The force of the gust, 0 to 1: far first, then near, and a little later at the right of the screen.
func _wind(depth: float, x: float) -> float:
	var age: float = s.t - s.gust - depth * 48.0 - x * 0.035
	if age <= 0.0 or age > 190.0:
		return 0.0
	var power: float = s.power
	var u := Kit.ease_out(Kit.span(age, 0, 24)) * (1.0 - Kit.ease_io(Kit.span(age, 60, 190)))
	return power * u * (0.88 + 0.12 * sin(age * 0.23 + x * 0.01))

func tick(_inputs: Array) -> void:
	if s.t >= s.next:
		s.gust = s.t
		s.power = rand_float(0.7, 1.0)
		s.next = s.t + rand_int(330, 500)
		play("gust")
	s.way[0] += 0.12 + 0.55 * _wind(0.0, 400.0)
	s.way[1] += 1.7 + 8.0 * _wind(0.8, 400.0)
	s.way[2] += 2.2 + 11.0 * _wind(1.1, 400.0)
	for o: Dictionary in s.things:
		_carry(o)

func _carry(o: Dictionary) -> void:
	var what: String = o.what
	var z: float = o.z
	var vx: float = o.vx
	var vz: float = o.vz
	var floor_y: float = o.y
	var w := _wind(0.75 if floor_y < 420.0 else 1.05, 400.0)
	var heavy := 0.55 if what == "hat" else 0.8 if what == "frond" else 1.0
	if z > 0.0 or vz > 0.0:
		vx += (1.0 + 8.5 * w * heavy - vx) * 0.05
		vz -= 0.075 / heavy
		if what != "hat":
			vz = maxf(vz, -1.1 + 0.5 * sin(s.t * 0.13 + floor_y))    # it rocks down, it does not drop
			vz += 0.05 * w
		z += vz
		if z <= 0.0:
			z = 0.0
			if what == "hat" and vz < -1.2:
				vz = -vz * 0.45
				play("tap")
			else:
				vz = 0.0
	elif what == "hat":
		vx += (6.0 * maxf(w - 0.2, 0.0) - vx) * 0.045
		if w > 0.6 and rand_int(0, 34) == 0:
			vz = rand_float(1.6, 2.6)
	else:
		vx *= 0.86
		if w > 0.3:
			vx += 1.2 * w
			if rand_int(0, 9) == 0:
				vz = rand_float(1.0, 2.3) * heavy
	o.rot = o.rot + (vx / 17.0 if what == "hat" else vx * 0.012 + (0.05 * sin(s.t * 0.09 + floor_y) if z > 0.0 else 0.0))
	var up: float = o.up       # the hat: 0 lies flat, 1 rolls on its brim
	o.up = up + (clampf(vx * 0.6, 0.0, 1.0) - up) * 0.07
	o.x = fposmod(o.x + vx, RING)
	o.z = z
	o.vx = vx
	o.vz = vz

# ---------------------------------------------------------------- far: the sea

## A filled shape as triangles around its middle: a thin slice cut by a trunk can never fail.
func _fan(c: CanvasItem, pts: PackedVector2Array, col: Color) -> void:
	var mid := Vector2.ZERO
	for p in pts:
		mid += p / pts.size()
	for i in pts.size():
		c.draw_primitive(PackedVector2Array([mid, pts[i], pts[(i + 1) % pts.size()]]), PackedColorArray([col, col, col]), PackedVector2Array())

## Paints a shape only where the painted trunks and posts do not stand before it.
func _on_sea(c: CanvasItem, pts: PackedVector2Array, col: Color) -> void:
	var lo := INF
	var hi := -INF
	for p in pts:
		lo = minf(lo, p.x)
		hi = maxf(hi, p.x)
	if hi < 0.0 or lo > Kit.W:
		return
	var from := -200.0
	for side in 2:
		for i in HIDES.size():
			var h: Array = HIDES[i if side == 0 else HIDES.size() - 1 - i]
			var a: float = (h[0] if side == 0 else 1920.0 - float(h[1])) - view_x
			var b: float = (h[1] if side == 0 else 1920.0 - float(h[0])) - view_x
			if hi > from and lo < a:
				if lo >= from and hi <= a:
					_fan(c, pts, col)
					return
				var part := _cut(_cut(pts, from, 1.0), a, -1.0)
				if part.size() >= 3 and minf(hi, a) - maxf(lo, from) > 0.8:
					_fan(c, part, col)
			from = maxf(from, b)

func _cut(pts: PackedVector2Array, x: float, side: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in pts.size():
		var a := pts[i]
		var b := pts[(i + 1) % pts.size()]
		var ina := (a.x - x) * side >= 0.0
		var inb := (b.x - x) * side >= 0.0
		if ina:
			out.append(a)
		if ina != inb:
			out.append(a.lerp(b, (x - a.x) / (b.x - a.x)))
	return out

## A sailing raft: a flat trunk hull, a leaning mast and one curved triangular sail.
func _raft(c: CanvasItem, x: float, y: float, k: float, i: int) -> void:
	var w := _wind(0.0, x)
	var clock: float = s.t
	var bob := sin(clock * 0.045 + i * 2.0)
	var late := _wind(0.12, x)                       # the sail fills a little after the hull heels
	var lean := 0.05 + 0.04 * bob + 0.34 * w
	var at := Vector2(x, y + bob * 0.8)
	var up := Vector2(sin(lean), -cos(lean))
	var foot := at + Vector2(5, -2) * k
	var top := foot + up * 34.0 * k
	var clew := foot + Vector2(-23.0 + 5.0 * late, -4.0 - 5.0 * w) * k
	var belly := (3.0 + 6.0 * late) * k
	var back := PackedVector2Array()
	var sail := PackedVector2Array()
	for j in 5:                                      # the free edge, blown out
		var u := j / 4.0
		back.append(top.lerp(clew, u) + Vector2(belly * sin(u * PI), -belly * 0.35 * sin(u * PI)))
	sail.append_array(back)
	sail.append(foot)
	var ink := PackedVector2Array([top + Vector2(1.5, -3) * k])
	for p in back.slice(1):
		ink.append(p + Vector2(-1.3, 0.2))
	ink.append(foot + Vector2(1.6, 1.4))
	_on_sea(c, ink, Color("4a2438"))
	_on_sea(c, sail, Color("fff0c8") if i != 1 else Color("ffb45e"))
	_on_sea(c, PackedVector2Array([top, top.lerp(clew, 0.5) + Vector2(belly, 0), clew, clew.lerp(foot, 0.45)]), Color("e8b98c") if i != 1 else Color("e0703f"))
	var tilt := Vector2(1, 0.12 * w + 0.03 * bob)
	_on_sea(c, PackedVector2Array([at - tilt * 17 * k + Vector2(0, -2.4) * k, at + tilt * 18 * k + Vector2(0, -3.6) * k, at + tilt * 13 * k + Vector2(0, 1.6) * k, at - tilt * 14 * k + Vector2(0, 1.6) * k]), Color("5b2f2c"))
	_on_sea(c, PackedVector2Array([at - tilt * 15 * k + Vector2(0, -1.9) * k, at + tilt * 16 * k + Vector2(0, -2.9) * k, at + tilt * 13 * k + Vector2(0, -0.8) * k, at - tilt * 14 * k + Vector2(0, -0.4) * k]), Color("c98246"))
	var foam := (9.0 + 26.0 * w) * k                 # the wake grows with the speed
	_on_sea(c, PackedVector2Array([at + Vector2(12 * k, 0.6), at + Vector2(14 * k, 2.4), at + Vector2(-14 * k - foam, 2.6), at + Vector2(-14 * k, 1.2)]), Color(1, 1, 0.95, 0.5 + 0.4 * w))

func _sea(c: CanvasItem) -> void:
	for i in (7 if light else 22):
		var life: float = s.t * 0.011 + Kit.noise(i) * 9.0
		var n := i * 31 + int(life) * 7
		var x := fposmod(Kit.noise(n) * 1300.0 + fposmod(life, 1.0) * 14.0 - view_x, 1300.0) - 100.0
		var w := _wind(0.0, x)
		var y := 193.0 + 13.0 * Kit.noise(n + 1)
		var a := Kit.swell(fposmod(life, 1.0)) * (0.25 + 0.75 * w)
		var l := (3.0 + 9.0 * w) * (0.6 + (y - 192.0) * 0.08)
		_on_sea(c, PackedVector2Array([Vector2(x - l, y + 1), Vector2(x, y - 1.2), Vector2(x + l, y + 1)]), Color(1, 0.98, 0.92, a))
	var way: float = s.way[0]
	for i in (2 if light else 3):
		var k: float = [1.15, 0.72, 0.9][i]
		_raft(c, fposmod([250.0, 610.0, 1090.0][i] + way * k - view_x, 1500.0) - 120.0, [201.0, 193.0, 196.0][i], k, i)

# ---------------------------------------------------------------- the palm

## How much a leaf is bent at u of its length. which 0 to 2: the crown, k is its x; -1: the loose leaf, k is its flap.
func _bend(which: int, k: float, u: float) -> float:
	if which < 0:
		return k * (1.0 + u)
	var w := _wind(0.35 + 0.3 * u + 0.04 * which, k)
	return 0.16 * sin(s.t * 0.034 + which * 1.9 - u * 2.2) - w * (0.95 - 0.35 * which) - w * 0.22 * sin(s.t * 0.42 - u * 5.0 + which)

## One palm leaf. The bend travels along the spine, so the tip answers last.
func _frond(c: CanvasItem, base: Vector2, angle: float, long: float, droop: float, which: int, k: float, cols: Array) -> void:
	var n := 9 if light else 14
	var p := base
	var a := angle
	var spine := PackedVector2Array([p])
	var turn := []
	for i in n:
		var u := (i + 1.0) / n
		a += droop / n + _bend(which, k, u) / n
		p += Vector2(cos(a), sin(a)) * long / n
		spine.append(p)
		turn.append(a)
	for layer in 2:
		for i in n:
			var u := (i + 0.5) / n
			var l := long * 0.36 * (0.55 + 0.9 * sin(PI * minf(u * 0.86 + 0.12, 1.0)))
			var dir: float = turn[i]
			for side: float in [-1.0, 1.0]:
				var d := dir + side * (1.05 - 0.55 * u) + _bend(which, k, u) * 0.12
				var tip := spine[i] + Vector2(cos(d), sin(d)) * l + Vector2(0, l * 0.24)
				var root_a := spine[i]
				var root_b := spine[i + 1].lerp(spine[i], -0.25)
				if layer == 0:
					var o := (tip - root_a).normalized() * 2.5
					var q := o.orthogonal()
					c.draw_primitive(PackedVector2Array([root_a - q - o, root_b + q - o, tip + o]), PackedColorArray([Kit.INK, Kit.INK, Kit.INK]), PackedVector2Array())
				else:
					var col: Color = cols[0 if side < 0.0 else 1]
					c.draw_primitive(PackedVector2Array([root_a, root_b, tip]), PackedColorArray([col, col, col.lightened(0.18)]), PackedVector2Array())
	c.draw_polyline(spine, Kit.INK, 5.0)
	c.draw_polyline(spine, cols[2], 2.6)

## The crown of a palm that grows above the picture: only its lowest leaves hang in.
func _crown(c: CanvasItem, x: float) -> void:
	if x < -260.0 or x > Kit.W + 260.0:
		return
	for i in 3:
		_frond(c, Vector2(x + (i - 1) * 9, -22), [2.75, 1.75, 0.45][i], [165.0, 118.0, 170.0][i], [-1.25, -0.2, 1.05][i], i, x,
			[Color("7d8f2a"), Color("4f6a2a"), Color("e0b84c")])

# ---------------------------------------------------------------- the sand

## Ribbons: long, flat, thin at both ends, sliding like snakes close to the floor. First y and last y of the floor they use.
func _sand(c: CanvasItem, first: int, count: int, y0: float, y1: float, depth: float, way: float, thick: float) -> void:
	var clock: float = s.t
	for i in range(first, first + count):
		var pace := 0.75 + 0.5 * Kit.noise(i)
		var place := Kit.noise(i + 50) * 1900.0 + way * pace - view_x
		var turn := floori(place / 1900.0)
		var id := i * 97 + turn * 13                 # a new ribbon every time it comes round
		var head := place - turn * 1900.0
		var y := y0 + (y1 - y0) * Kit.noise(id + 1)
		var w := _wind(depth, clampf(head, 0.0, Kit.W))
		var long := (170.0 + 230.0 * Kit.noise(id + 2)) * (0.75 + 0.5 * w)
		if head - long > Kit.W:
			continue
		var a := minf((0.40 + 0.25 * Kit.noise(id + 3)) * (0.75 + 1.0 * w), 0.85)
		var steps := 8 if light else 14
		var was_top := Vector2.ZERO
		var was_low := Vector2.ZERO
		var was := Color(SAND, 0.0)
		for j in steps + 1:
			var u := float(j) / steps
			var x := head - u * long
			var mid := y + (2.0 + 5.0 * u) * sin(u * 6.5 + clock * 0.05 + id) * (0.7 + 0.5 * w)
			var h := thick * (0.45 + 0.95 * w) * pow(sin(PI * u), 0.7) * (0.75 + 0.35 * sin(u * 15.0 + clock * 0.16 + id))
			var now := Color(SAND, a * pow(sin(PI * u), 0.8) * (0.7 + 0.3 * sin(u * 9.0 - clock * 0.09 + id * 2.0)))
			var top := Vector2(x, mid - h)
			var low := Vector2(x, mid + h * 0.35)
			if j > 0:
				var under := Color(SAND_DARK, now.a * 0.35)
				var under_was := Color(SAND_DARK, was.a * 0.35)
				c.draw_primitive(PackedVector2Array([was_top, top, low, was_low]), PackedColorArray([was, now, under, under_was]), PackedVector2Array())
			was_top = top
			was_low = low
			was = now
		if light:
			continue
		for g in 3 + int(8.0 * w):                   # grains that hop out of the ribbon
			var life := fposmod(clock * 0.028 + Kit.noise(id + g * 5), 1.0)
			var from := head - long * (0.12 + 0.6 * Kit.noise(id + g * 7 + 1))
			var hop := Kit.swell(life) * (4.0 + 15.0 * w * Kit.noise(id + g))
			c.draw_rect(Rect2(from + life * 26.0, y - hop - thick * 0.3, 2.4, 1.8), Color(1.0, 0.93, 0.75, 0.75 * Kit.swell(life)))

## The low cloud that the gust pushes across the pavement: curls that open and thin out as they roll.
func _cloud(c: CanvasItem) -> void:
	var age: float = s.t - s.gust - 34.0
	if age < 0.0 or age > 150.0:
		return
	for i in (6 if light else 16):
		var n: int = i * 11 + s.gust
		var from := -90.0 + 330.0 * Kit.noise(n) - i * 26.0
		var x: float = from + age * (8.0 + 2.6 * Kit.noise(n + 1))
		var y := 372.0 + 64.0 * Kit.noise(n + 2)
		var grow := Kit.span(age, 0, 90)
		var r := 8.0 + 24.0 * Kit.ease_out(grow) * (0.6 + 0.6 * Kit.noise(n + 3))
		var a := 0.52 * (1.0 - Kit.span(age, 45, 140)) * minf(age / 14.0, 1.0)
		if x < -80.0 or x > Kit.W + 80.0:
			continue
		c.draw_set_transform(Vector2(x, y - r * 0.32), 0.0, Vector2(1.7, 0.55))
		c.draw_circle(Vector2.ZERO, r, Color(SAND_DARK, a * 0.35))
		c.draw_circle(Vector2(-r * 0.12, -r * 0.2), r * 0.72, Color(SAND, a * 0.55))
		if not light:
			for k in 3:                          # lumps that roll over the front of it
				var turn := age * 0.11 + n + k * 2.1
				c.draw_circle(Vector2(cos(turn), sin(turn) * 0.7) * r * 0.62, r * (0.5 - 0.09 * k), Color(1.0, 0.92, 0.72, a * 0.42))
		c.draw_set_transform(Vector2.ZERO)

# ---------------------------------------------------------------- the loose things

func _thing(c: CanvasItem, o: Dictionary) -> void:
	var x: float = fposmod(o.x - view_x, RING) - 120.0
	if x > Kit.W + 120.0:
		return
	var y: float = o.y
	var z: float = o.z
	var rot: float = o.rot
	var at := Vector2(x, y - z)
	var what: String = o.what
	if what == "hat":
		Kit.shadow(c, Vector2(x, y), 46.0, z * 2.0)
		_hat(c, at, rot, o.up)
	elif what == "frond":
		Kit.shadow(c, Vector2(x, y), 84.0, z * 2.0)
		var flap := 0.5 * sin(s.t * 0.17) * minf(z / 12.0, 1.0)
		var squash := 0.34 + 0.4 * minf(z / 40.0, 1.0)
		c.draw_set_transform(at + Vector2(0, -3), 0.0, Vector2(1.0, squash))
		_frond(c, Vector2(cos(rot), sin(rot)) * -36.0, rot, 74.0, 0.7, -1, flap, [Color("c99a4b"), Color("9d6d38"), Color("f0d28a")])
		c.draw_set_transform(Vector2.ZERO)
	else:
		Kit.shadow(c, Vector2(x, y), 15.0, z * 2.0)
		var turn := cos(rot * 3.0 + s.t * 0.11 * minf(z, 1.0))        # it turns over in the air
		var d := Vector2(cos(rot), sin(rot) * 0.6) * 9.0
		var side := d.orthogonal() * (0.15 + 0.36 * absf(turn)) + Vector2(0, 0.8)
		var pts := PackedVector2Array([at - d, at - d * 0.2 + side, at + d, at - d * 0.2 - side])
		Kit.shape(c, pts, Color("e2a63c") if turn > 0.0 else Color("94602c"), 2.0)
		c.draw_line(at - d, at + d, Color("fbe08e"), 1.0)

## A straw hat: flat on the floor it is an ellipse with a crown; rolling, it is a wheel seen from the side of its brim.
func _hat(c: CanvasItem, floor_at: Vector2, rot: float, up: float) -> void:
	var r := 19.0
	var tall := lerpf(0.3, 0.92, up)
	var at := floor_at + Vector2(0, -r * tall * up - 3.0 * (1.0 - up))
	var tilt := sin(rot) * 0.22 * up * (1.3 - up)
	c.draw_set_transform(at, tilt, Vector2(lerpf(1.0, 0.86, up), tall))
	c.draw_circle(Vector2.ZERO, r + 2.8, Kit.INK)
	c.draw_circle(Vector2.ZERO, r, Color("f2c66b"))
	for i in 12:                                     # the weave turns with the wheel
		var a := rot + TAU * i / 12.0
		c.draw_line(Vector2(cos(a), sin(a)) * r * 0.5, Vector2(cos(a), sin(a)) * r * 0.96, Color("c48a3c"), 1.6)
	c.draw_arc(Vector2.ZERO, r * 0.8, 0, TAU, 22, Color("ffe5a0"), 1.6)
	c.draw_set_transform(at + Vector2(3.0 * up, -7.0 * (1.0 - up)), tilt, Vector2(1.0, lerpf(0.72, 0.95, up)))
	c.draw_circle(Vector2.ZERO, r * 0.56 + 2.2, Kit.INK)
	c.draw_circle(Vector2.ZERO, r * 0.56, Color("d8443c"))        # the band
	c.draw_circle(Vector2(0.5, -2.4), r * 0.47, Color("f6d080"))
	c.draw_circle(Vector2(-2, -4.5), r * 0.22, Color("fff0bd"))
	c.draw_set_transform(Vector2.ZERO)

# ---------------------------------------------------------------- the two layers

func draw(c: CanvasItem) -> void:
	_sea(c)
	_crown(c, 512.0 - view_x)
	if not light:
		_crown(c, 1330.0 - view_x)
	_sand(c, 0, 5 if light else 15, 352.0, 442.0, 0.8, s.way[1], 8.0)
	_cloud(c)
	for o: Dictionary in s.things:
		if o.y < 420.0:
			_thing(c, o)

func draw_front(c: CanvasItem) -> void:
	for o: Dictionary in s.things:
		if o.y >= 420.0:
			_thing(c, o)
	_sand(c, 40, 2 if light else 6, 480.0, 530.0, 1.1, s.way[2], 13.0)

# ---------------------------------------------------------------- sounds

## Wind that rises and falls: noise through a filter that opens in the middle, with a faint whistle.
func _blow(seconds: float, volume: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var n := int(seconds * 22050)
	out.resize(n)
	var state := 977
	var low := 0.0
	var phase := 0.0
	for i in n:
		var u := float(i) / n
		var open := pow(sin(PI * pow(u, 0.6)), 1.6)
		state = (state * 1103515245 + 12345) & 0x7fffffff
		low += (float((state >> 8) % 2001) / 1000.0 - 1.0 - low) * (0.03 + 0.13 * open)
		phase += (380.0 + 240.0 * open) / 22050.0
		out[i] = (low * 1.5 + 0.05 * sin(phase * TAU) * open) * open * volume
	return out

func make_sounds() -> Dictionary:
	return {"gust": _blow(3.2, 0.5), "tap": Synth.mix([Synth.hiss(0.07, 0.22, 0.6), Synth.tone(240, 150, 0.06, 0.12, "triangle")])}
