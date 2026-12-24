extends "res://kit/piece.gd"
## Everything the tram stage paints. Nothing here changes the state.
const RAIL_FAR := 402.0
const RAIL_NEAR := 436.0
const CREAM := Color("ffedc2")
const GREEN := Color("1f7a5c")
const OAK := Color("a8622f")
const IRON := Color("5b5470")
const ORANGE := Color("ff8f1f")
const WHITE_HOT := Color("fff7cf")

static func _at(c: CanvasItem, p: Vector2, a := 0.0, k := Vector2.ONE) -> void:
	c.draw_set_transform(p, a, k)

static func _poly(c: CanvasItem, pts: Array, col: Color, line := 3.0) -> void:
	Kit.shape(c, PackedVector2Array(pts), col, line)

# ---------------------------------------------------------------- the line

static func line(c: CanvasItem, s: Dictionary, k: float, jolt: Vector2) -> void:
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, 392), Vector2(960, 392), Vector2(960, 449), Vector2(0, 449)]), Color("5a4058"))
	for row in 5:   # cobbles
		var y := 393.0 + row * 11.2
		for i in 25:
			var x := i * 40.0 - (row % 2) * 20.0
			var n := Kit.noise(row * 31 + i)
			c.draw_rect(Rect2(x + 1.5, y + 1, 36.5, 9), Color("7d5d72").lerp(Color("9a7480"), n))
			if n > 0.55:
				c.draw_line(Vector2(x + 5, y + 2.5), Vector2(x + 30, y + 2.5), Color("c79a8c"), 1.5)
	c.draw_line(Vector2(0, 392), Vector2(960, 392), Color("35233d"), 2.5)
	c.draw_line(Vector2(0, 449), Vector2(960, 449), Color("35233d"), 3)
	for y: float in [RAIL_FAR, RAIL_NEAR]:
		var a := Vector2(0, y) + jolt * 0.5
		var b := Vector2(960, y) + jolt * 0.5
		c.draw_line(a + Vector2(0, 3), b + Vector2(0, 3), Color("2a1a33"), 7)
		c.draw_line(a, b, Color("8b7f9c"), 4)
		c.draw_line(a + Vector2(0, -1.5), b + Vector2(0, -1.5), Color("d9c4cf"), 1.5)
		# the light runs ahead of the tram on the steel
		var long := 90.0 + 900.0 * k * k
		for i in 6:
			var u := 1.0 - i / 6.0
			c.draw_line(Vector2(960 - long * u, y - 1), Vector2(960, y - 1), Color(1.0, 0.95, 0.65, 0.13 + 0.15 * k), 4.0 + 1.5 * k)
	if s.tram.on:
		return
	for i in 26:   # pebbles jump with the ground
		var beat := absf(sin(s.t * (0.34 + 0.1 * Kit.noise(i)) + i * 1.7))
		var x := 960.0 * Kit.noise(i * 13 + 5)
		var y := lerpf(396, 478, Kit.noise(i * 7 + 2))
		var up := beat * (1.0 + 15.0 * k * k * Kit.noise(i + 90)) * clampf(k * 3.0, 0.0, 1.0)
		c.draw_circle(Vector2(x, y + 1), 2.6, Color(0.1, 0.03, 0.12, 0.4))
		c.draw_circle(Vector2(x, y - up), 3.2, Kit.INK)
		c.draw_circle(Vector2(x - 0.3, y - up - 0.4), 2.1, Color("d8b3a2"))

static func wire(c: CanvasItem, s: Dictionary, k: float) -> void:
	for x: float in [96.0, 864.0]:   # posts on the pavement
		Kit.shadow(c, Vector2(x, 360), 34)
		c.draw_line(Vector2(x, 360), Vector2(x, 118), Kit.INK, 13)
		c.draw_line(Vector2(x, 360), Vector2(x, 118), Color("37685e"), 7)
		c.draw_line(Vector2(x - 2, 350), Vector2(x - 2, 122), Color("6fa892"), 2)
		_poly(c, [Vector2(x - 12, 362), Vector2(x - 8, 334), Vector2(x + 8, 334), Vector2(x + 12, 362)], Color("37685e"))
		var way := 1.0 if x < 480.0 else -1.0
		c.draw_polyline(PackedVector2Array([Vector2(x, 128), Vector2(x + 26 * way, 122), Vector2(x + 44 * way, 146)]), Kit.INK, 7)
		c.draw_polyline(PackedVector2Array([Vector2(x, 128), Vector2(x + 26 * way, 122), Vector2(x + 44 * way, 146)]), Color("37685e"), 3)
		c.draw_circle(Vector2(x, 116), 7, Kit.INK)
	var pts := PackedVector2Array()
	for i in 25:
		var x := i * 40.0
		var sag := 11.0 * sin(PI * fposmod(x + 340.0, 680.0) / 680.0)
		pts.append(Vector2(x, 144 + sag + sin(s.t * 0.23 + i * 0.7) * 5.5 * k * k))
	c.draw_polyline(pts, Kit.INK, 3)

static func beam(c: CanvasItem, s: Dictionary, k: float) -> void:
	var m: Dictionary = s.tram
	var from := Vector2(960.0 + 150.0 * (1.0 - k), 372)
	if m.on:
		from = Vector2(m.x + 4.0, 372)
	var long := 160.0 + 900.0 * k * k
	var flick := 1.0 + 0.06 * sin(s.t * 0.9)
	for i in 3:
		var w := (0.5 + 0.28 * i) * flick
		c.draw_colored_polygon(PackedVector2Array([from + Vector2(0, -9), from + Vector2(-long, 26 - 62 * w), from + Vector2(-long, 40 + 52 * w), from + Vector2(0, 16)]), Color(1.0, 0.93, 0.6, (0.05 + 0.13 * k) * (1.0 - 0.2 * i)))
	if not m.on:   # the glare at the edge of the street says from where
		for i in 5:
			c.draw_circle(Vector2(964, 372), (16.0 + 74.0 * k * k) * (0.4 + i * 0.32) * flick, Color(1.0, 0.94, 0.66, 0.1 + 0.16 * k))
		c.draw_circle(Vector2(964, 372), 7.0 + 26.0 * k * k, WHITE_HOT)

# ---------------------------------------------------------------- the junk

static func junk(c: CanvasItem, j: Dictionary, t: int, quake: float) -> void:
	var shiver := 0.0
	if j.st != "safe" and j.z == 0.0:
		shiver = absf(sin(t * 0.8 + j.id * 1.3)) * quake * 0.8
	Kit.shadow(c, Vector2(j.x, j.y + 2), {"barrel": 62.0, "tyre": 58.0, "cart": 126.0, "fridge": 80.0, "sofa": 154.0, "piano": 142.0}[j.kind], j.z)
	var foot := Vector2(j.x, j.y - j.z - shiver)
	var q: float = j.squash
	var tilt: float = clampf(float(j.wob) * 1.1, -0.35, 0.35)
	var k := Vector2(1.0 + q, 1.0 - q)
	var flash: bool = j.hit > 3
	match j.kind:
		"barrel":
			barrel(c, foot, k, float(j.roll), float(j.lie), tilt, flash)
		"tyre":
			tyre(c, foot, k, float(j.roll), flash)
		"cart":
			cart(c, foot, k, tilt, float(j.x) / 20.0, int(j.full), flash)
		"fridge":
			fridge(c, foot, k, tilt, float(j.vw), flash)
		"sofa":
			sofa(c, foot, k, tilt, float(j.wob), flash)
		"piano":
			piano(c, foot, k, tilt, int(j.hit), t, flash)
	c.draw_set_transform(Vector2.ZERO)

static func barrel(c: CanvasItem, foot: Vector2, k: Vector2, roll: float, lie: float, tilt: float, flash: bool) -> void:
	if lie > 0.5:   # on its side: we see the round lid turn
		_at(c, foot + Vector2(0, -26), 0.0, k)
		var white := Color.WHITE if flash else OAK
		_poly(c, [Vector2(-22, -25), Vector2(26, -31), Vector2(36, -26), Vector2(40, -6), Vector2(38, 14), Vector2(28, 22), Vector2(-18, 25)], white.darkened(0.2))
		c.draw_polyline(PackedVector2Array([Vector2(20, -30), Vector2(28, -4), Vector2(21, 23)]), IRON, 6)
		c.draw_set_transform(foot + Vector2(0, -26), roll, k)
		c.draw_circle(Vector2.ZERO, 27, Kit.INK)
		c.draw_circle(Vector2.ZERO, 24, IRON.lightened(0.25))
		c.draw_circle(Vector2.ZERO, 20, white.lightened(0.15))
		for x: float in [-10.0, 0.0, 10.0]:
			c.draw_line(Vector2(x, -17 + absf(x) * 0.4), Vector2(x, 17 - absf(x) * 0.4), OAK.darkened(0.35), 2)
		c.draw_circle(Vector2(8, 8), 4, Kit.INK)
		return
	_at(c, foot, tilt, k)
	var col := Color.WHITE if flash else OAK
	_poly(c, [Vector2(-18, -61), Vector2(18, -61), Vector2(24, -44), Vector2(26, -30), Vector2(24, -15), Vector2(18, 0), Vector2(-18, 0), Vector2(-24, -15), Vector2(-26, -30), Vector2(-24, -44)], col)
	for i in 4:
		var x := -12.0 + i * 8.0
		c.draw_polyline(PackedVector2Array([Vector2(x, -58), Vector2(x * 1.4, -30), Vector2(x, -2)]), col.darkened(0.3), 2)
	c.draw_colored_polygon(PackedVector2Array([Vector2(10, -58), Vector2(17, -58), Vector2(24, -30), Vector2(17, -2), Vector2(9, -2), Vector2(15, -30)]), Color(0.2, 0.05, 0.15, 0.3))
	for y: float in [-48.0, -15.0]:
		c.draw_polyline(PackedVector2Array([Vector2(-24, y), Vector2(0, y + 5), Vector2(24, y)]), Kit.INK, 9)
		c.draw_polyline(PackedVector2Array([Vector2(-24, y), Vector2(0, y + 5), Vector2(24, y)]), IRON.lightened(0.3), 5)
	c.draw_set_transform(foot + Vector2(sin(tilt) * 60, -61 * k.y), tilt, Vector2(1, 0.3))
	c.draw_circle(Vector2.ZERO, 21, Kit.INK)
	c.draw_circle(Vector2.ZERO, 17, col.lightened(0.3))

static func tyre(c: CanvasItem, foot: Vector2, k: Vector2, roll: float, flash: bool) -> void:
	_at(c, foot + Vector2(0, -27 * k.y), roll, k)
	var col := Color.WHITE if flash else Color("4d4460")
	c.draw_circle(Vector2(0, 0), 29, Kit.INK)
	for i in 12:
		var a := TAU * i / 12.0
		c.draw_circle(Vector2(cos(a), sin(a)) * 26.5, 4.5, Kit.INK)
	c.draw_arc(Vector2.ZERO, 20, 0, TAU, 24, col, 14)
	c.draw_arc(Vector2.ZERO, 20, PI * 1.05 - roll, PI * 1.6 - roll, 10, col.lightened(0.35), 4)
	c.draw_circle(Vector2.ZERO, 12, Color("2a1c30"))
	c.draw_arc(Vector2.ZERO, 14, 0, TAU, 18, Color("e9ddc9"), 2.5)
	c.draw_line(Vector2(-6, -24), Vector2(7, -24), Color("f2c14e"), 4)

static func _orange(c: CanvasItem, at: Vector2, r: float, turn: float) -> void:
	c.draw_circle(at, r + 2, Kit.INK)
	c.draw_circle(at, r, ORANGE)
	c.draw_circle(at + Vector2(-0.3, -0.35) * r, r * 0.35, Color("ffd08a"))
	var d := Vector2(cos(turn), sin(turn)) * r * 0.75
	c.draw_line(at + d, at + d * 1.5 + d.orthogonal() * 0.4, Color("3f9b3f"), 3)

static func cart(c: CanvasItem, foot: Vector2, k: Vector2, tilt: float, roll: float, full: int, flash: bool) -> void:
	var col := Color.WHITE if flash else Color("d8453a")
	_at(c, foot, tilt * 0.5, k)
	c.draw_line(Vector2(44, -48), Vector2(80, -62), Kit.INK, 10)
	c.draw_line(Vector2(44, -48), Vector2(80, -62), OAK.lightened(0.2), 5)
	# the awning: stripes and a hem that moves late
	for x: float in [-46.0, 46.0]:
		c.draw_line(Vector2(x, -50), Vector2(x, -104), Kit.INK, 7)
		c.draw_line(Vector2(x, -50), Vector2(x, -104), OAK, 3)
	for i in 9:   # oranges heaped up
		if i < full:
			var row := 0 if i < 5 else 1
			var n := i if row == 0 else i - 5
			_orange(c, Vector2(-34 + n * 17 + row * 8, -58 - row * 13), 9, i)
	_poly(c, [Vector2(-54, -54), Vector2(54, -54), Vector2(46, -22), Vector2(-46, -22)], col)
	c.draw_line(Vector2(-50, -49), Vector2(50, -49), col.lightened(0.45), 4)
	c.draw_line(Vector2(-44, -28), Vector2(44, -28), col.darkened(0.35), 6)
	_orange(c, Vector2(0, -38), 8, 5.2)
	for i in 6:
		var x := -54.0 + i * 18.0
		var tone := Color("fff1d6") if i % 2 == 0 else col
		var hem := sin(tilt * 9.0 + i) * 2.0 + tilt * 16.0
		_poly(c, [Vector2(x * 0.84, -116), Vector2((x + 18) * 0.84, -116), Vector2(x + 18, -98), Vector2(x + 9 + hem, -89), Vector2(x, -98)], tone, 2)
	for x: float in [-28.0, 28.0]:
		var hub := Vector2(x, -14)
		c.draw_circle(hub, 17, Kit.INK)
		c.draw_circle(hub, 14, OAK.lightened(0.15))
		c.draw_circle(hub, 9, Color("3a2438"))
		for i in 3:
			var a := roll + PI * i / 3.0
			c.draw_line(hub + Vector2(cos(a), sin(a)) * 13, hub - Vector2(cos(a), sin(a)) * 13, OAK.lightened(0.35), 3)
		c.draw_circle(hub, 4, Color("f2c14e"))

static func fridge(c: CanvasItem, foot: Vector2, k: Vector2, tilt: float, late: float, flash: bool) -> void:
	_at(c, foot, tilt, k)
	var col := Color.WHITE if flash else Color("8fd6cf")
	c.draw_rect(Rect2(-26, -5, 10, 6), Kit.INK)
	c.draw_rect(Rect2(16, -5, 10, 6), Kit.INK)
	_poly(c, [Vector2(-30, -4), Vector2(-31, -100), Vector2(-26, -112), Vector2(-14, -116), Vector2(14, -116), Vector2(26, -112), Vector2(31, -100), Vector2(30, -4)], col)
	c.draw_colored_polygon(PackedVector2Array([Vector2(14, -114), Vector2(25, -111), Vector2(29, -99), Vector2(28, -6), Vector2(14, -6)]), col.darkened(0.22))
	c.draw_line(Vector2(-22, -106), Vector2(-24, -12), col.lightened(0.6), 5)
	# the door hangs a little open and swings
	var open := clampf(absf(late) * 60.0, 0.0, 14.0)
	c.draw_line(Vector2(-30, -76), Vector2(30, -76), Kit.INK, 3)
	if open > 1.0:
		_poly(c, [Vector2(-30, -73), Vector2(24 - open, -70 + open * 0.3), Vector2(24 - open, -4 + open * 0.3), Vector2(-30, -8)], col.lightened(0.2))
	for r in [Rect2(17, -96, 6, 15), Rect2(17 - open, -68, 6, 24)]:
		Kit.box(c, r, Color("f3ecff"), 2)
	for p in [Vector2(-8, -20), Vector2(4, -12), Vector2(-18, -34)]:
		c.draw_circle(p, 4.5, Color("b0562e"))
	c.draw_line(Vector2(-6, -98), Vector2(6, -94), Color("e8455a"), 6)

static func sofa(c: CanvasItem, foot: Vector2, k: Vector2, tilt: float, wob: float, flash: bool) -> void:
	_at(c, foot, tilt * 0.45, k)
	var col := Color.WHITE if flash else Color("8e3f9e")
	for x: float in [-52.0, 52.0]:
		c.draw_line(Vector2(x, -12), Vector2(x * 1.03, 0), Kit.INK, 9)
		c.draw_line(Vector2(x, -12), Vector2(x * 1.03, -1), OAK, 4)
	var top := -74.0 + wob * 26.0
	_poly(c, [Vector2(-54, -22), Vector2(-56, top + 12), Vector2(-44, top), Vector2(-4, top + 5), Vector2(4, top + 5), Vector2(44, top), Vector2(56, top + 12), Vector2(54, -22)], col.darkened(0.18))
	for x: float in [-34.0, -14.0, 14.0, 34.0]:
		c.draw_circle(Vector2(x, top + 24), 3, Color("f2c14e"))
		c.draw_line(Vector2(x, top + 24), Vector2(x * 1.1, top + 11), col.darkened(0.4), 2)
	for x: float in [-49.0, 2.0]:   # two cushions, one with its stuffing out
		var up := -44.0 - wob * 18.0 * (1.0 if x < 0.0 else -1.0)
		_poly(c, [Vector2(x, -22), Vector2(x - 1, up + 4), Vector2(x + 6, up), Vector2(x + 41, up), Vector2(x + 48, up + 4), Vector2(x + 47, -22)], col.lightened(0.12))
		c.draw_line(Vector2(x + 6, up + 4), Vector2(x + 41, up + 4), col.lightened(0.4), 3)
	for i in 4:
		c.draw_circle(Vector2(20 + i * 6, -31 + (i % 2) * 4), 5, Color("fff1dc"))
	_poly(c, [Vector2(-50, -8), Vector2(-50, -24), Vector2(50, -24), Vector2(50, -8)], col.darkened(0.08))
	for f: float in [-1.0, 1.0]:
		_poly(c, [Vector2(66 * f, -8), Vector2(68 * f, -44), Vector2(63 * f, -53), Vector2(52 * f, -53), Vector2(47 * f, -44), Vector2(48 * f, -8)], col)
		c.draw_circle(Vector2(57.5 * f, -43), 6, col.darkened(0.35))
		c.draw_circle(Vector2(57.5 * f, -43), 3, Color("f2c14e"))

static func piano(c: CanvasItem, foot: Vector2, k: Vector2, tilt: float, hit: int, t: int, flash: bool) -> void:
	_at(c, foot, tilt * 0.5, k)
	var col := Color.WHITE if flash else Color("7a3126")
	for x: float in [-50.0, 50.0]:
		c.draw_circle(Vector2(x, -5), 7, Kit.INK)
		c.draw_circle(Vector2(x, -5), 4, Color("f2c14e"))
	_poly(c, [Vector2(-58, -9), Vector2(-58, -100), Vector2(58, -100), Vector2(58, -9)], col.darkened(0.12))
	var lid := 11.0 * Kit.swell(hit / 6.0) if hit > 0 else 0.0
	_poly(c, [Vector2(-64, -100), Vector2(-62, -109), Vector2(62, -109 - lid), Vector2(64, -100 - lid)], col.lightened(0.18))
	for x: float in [-29.0, 29.0]:   # carved panels
		Kit.box(c, Rect2(x - 21, -92, 42, 26), col.darkened(0.35), 2)
		c.draw_line(Vector2(x - 17, -88), Vector2(x + 17, -88), col.lightened(0.25), 2)
		c.draw_arc(Vector2(x, -76), 7, PI, TAU, 8, Color("f2c14e"), 2.5)
	Kit.box(c, Rect2(-50, -44, 100, 30), col.darkened(0.3), 2)
	_poly(c, [Vector2(-60, -46), Vector2(-66, -58), Vector2(66, -58), Vector2(60, -46)], col.lightened(0.08))
	for i in 14:   # keys jump one after the other
		var down := 3.0 * absf(sin(t * 0.9 + i * 0.8)) if hit > 0 else 0.0
		c.draw_rect(Rect2(-56 + i * 8, -61 + down, 7, 11), Color("fff8e6"))
		if i % 7 not in [2, 6]:
			c.draw_rect(Rect2(-50.5 + i * 8, -61 + down, 4, 6), Kit.INK)
	c.draw_line(Vector2(-60, -50), Vector2(60, -50), Kit.INK, 2.5)
	for x: float in [-50.0, 50.0]:
		c.draw_line(Vector2(x, -46), Vector2(x, -12), Kit.INK, 11)
		c.draw_line(Vector2(x, -46), Vector2(x, -12), col.lightened(0.2), 6)

# ---------------------------------------------------------------- the tram, nose to the left

static func tram(c: CanvasItem, nose: Vector2, s: Dictionary) -> void:
	var t: int = s.t
	var fast: float = clampf(float(s.tram.v) / 17.0, 0.0, 1.0) if s.ends == 0 or s.clear else 0.0
	var sway := sin(t * 0.55) * 2.6 * fast
	var dive := 0.02 * Kit.span(s.tram.v, 1, 10) if not s.clear else 0.0   # braking: the nose goes down
	c.draw_colored_polygon(PackedVector2Array([nose + Vector2(10, -6), nose + Vector2(640, -6), nose + Vector2(660, 14), nose + Vector2(-8, 14)]), Color(0.08, 0.03, 0.12, 0.45))
	# trucks and wheels stay on the rails
	for x: float in [120.0, 500.0]:
		Kit.box(c, Rect2(nose.x + x - 62, nose.y - 34, 124, 16), Color("3a3048"))
		for w: float in [-38.0, 38.0]:
			var hub := nose + Vector2(x + w, -18)
			c.draw_circle(hub, 21, Kit.INK)
			c.draw_circle(hub, 17, IRON.lightened(0.15))
			c.draw_circle(hub, 11, IRON.darkened(0.3))
			for i in 3:
				var a := float(s.tram.x) / 18.0 + PI * i / 3.0
				c.draw_line(hub + Vector2(cos(a), sin(a)) * 14, hub - Vector2(cos(a), sin(a)) * 14, Color("cdbfd6"), 3)
	_at(c, nose + Vector2(320, -30 + sway * 0.6), -dive + sway * 0.0012)
	var x0 := -320.0
	# the body: sill, green side, cream band, windows, roof
	_poly(c, [Vector2(x0 + 2, -2), Vector2(x0 - 8, -40), Vector2(x0 + 2, -78), Vector2(316, -78), Vector2(326, -40), Vector2(316, -2)], GREEN, 4)
	c.draw_rect(Rect2(x0 + 3, -14, 634, 11), GREEN.darkened(0.35))
	c.draw_line(Vector2(x0 + 6, -72), Vector2(314, -72), GREEN.lightened(0.35), 4)
	c.draw_line(Vector2(x0, -52), Vector2(320, -52), Color("f2c14e"), 4)
	c.draw_line(Vector2(x0, -24), Vector2(320, -24), Color("f2c14e"), 2)
	c.draw_rect(Rect2(x0 + 6, -174, 626, 97), Color("6b3a4a"))
	c.draw_rect(Rect2(x0 + 12, -170, 614, 40), Color("ffb95e"))
	c.draw_rect(Rect2(x0 + 12, -130, 614, 50), Color("e07d4e"))
	for i in 7:   # people at the windows, all of them waving
		var x := x0 + 104 + i * 76
		var bob := sin(t * 0.5 + i * 1.9) * 2.5
		var skin: Color = [Color("8a5236"), Color("d89c72"), Color("b5744c"), Color("6d3f2b")][i % 4]
		var shirt: Color = [Color("e8455a"), Color("3f7fd0"), Color("fff1d6"), Color("8e3f9e"), Color("35a56b")][i % 5]
		Kit.limb(c, Vector2(x, -78), Vector2(x, -96 + bob), 17, 13, shirt, 2.5)
		Kit.disc(c, Vector2(x, -120 + bob), 13, skin, 2.5)
		var hair: Color = [Kit.INK, Color("5a2d1c"), Color("f1e6dc")][i % 3]
		c.draw_arc(Vector2(x, -121 + bob), 11, PI, TAU, 10, hair, 8)
		c.draw_line(Vector2(x - 7, -114 + bob), Vector2(x - 1, -113 + bob), Kit.INK, 2)
		var hand := Vector2(x - 22 + 7 * sin(t * 0.35 + i), -140 + bob)
		Kit.limb(c, Vector2(x - 9, -96 + bob), hand, 5, 5, skin, 2.5)
	for i in 9:   # posts between the windows
		var x := x0 + 66 + i * 76
		c.draw_rect(Rect2(x - 8, -176, 16, 100), Kit.INK)
		c.draw_rect(Rect2(x - 5, -176, 10, 100), CREAM)
	c.draw_rect(Rect2(x0 + 2, -92, 634, 16), Kit.INK)
	c.draw_rect(Rect2(x0 + 4, -90, 630, 12), CREAM)
	# the driver leans out at the front
	var lean := 0.0 if s.clear or s.ends == 0 else Kit.overshoot(Kit.span(t, int(s.ends) + 4, int(s.ends) + 20))
	var face := Vector2(x0 + 32 - 42 * lean, -124 - 4 * lean)
	Kit.limb(c, Vector2(x0 + 34, -80), Vector2(x0 + 32 - 26 * lean, -100), 18, 14, Color("35477d"), 2.5)
	Kit.disc(c, face, 14, Color("c98a5e"), 2.5)
	_poly(c, [face + Vector2(-19, -5), face + Vector2(-12, -10), face + Vector2(-12, -20), face + Vector2(12, -20), face + Vector2(13, -5)], Color("35477d"), 2.5)
	c.draw_line(face + Vector2(-13, 5), face + Vector2(-3, 5), Kit.INK, 4)
	c.draw_line(face + Vector2(-12, 5), face + Vector2(-3, 5), Color("6b3320"), 2)
	if lean > 0.0:   # a fist for whoever left it there
		Kit.limb(c, Vector2(x0 + 14, -92), Vector2(x0 - 34, -116 + 9 * sin(t * 0.5)), 6, 7, Color("35477d"), 2.5)
	_poly(c, [Vector2(x0 - 14, -170), Vector2(x0 + 6, -184), Vector2(314, -184), Vector2(334, -170)], CREAM, 4)
	_poly(c, [Vector2(x0 + 44, -184), Vector2(x0 + 60, -200), Vector2(260, -200), Vector2(276, -184)], GREEN.lightened(0.08), 4)
	for i in 10:
		c.draw_rect(Rect2(x0 + 76 + i * 50, -196, 30, 8), Color("ffcf7a"))
	# number, nose, headlight, bumper
	Kit.box(c, Rect2(x0 + 12, -167, 42, 24), Color("2a1c30"))
	Kit.text(c, "12", Vector2(x0 + 33, -147), 21, Color("ffe08a"))
	for i in 3:
		c.draw_circle(Vector2(x0 - 2, -42), 46.0 - i * 13.0, Color(1.0, 0.95, 0.7, 0.24))
	Kit.disc(c, Vector2(x0 - 2, -42), 17, Color("f2c14e"))
	c.draw_circle(Vector2(x0 - 4, -42), 13, WHITE_HOT)
	_poly(c, [Vector2(x0 - 20, -8), Vector2(x0 - 20, 6), Vector2(x0 + 34, 14), Vector2(x0 + 34, -8)], Color("e8455a"))
	# the pole on the wire
	var tip := Vector2(120, -262)
	c.draw_line(Vector2(20, -200), tip, Kit.INK, 8)
	c.draw_line(Vector2(20, -200), tip, IRON.lightened(0.3), 3)
	if (t / 3) % 3 != 0 and fast > 0.05:
		for i in 5:
			var a := t * 1.7 + i * 1.3
			c.draw_line(tip, tip + Vector2(cos(a), sin(a)) * (12 + 12 * Kit.noise(t + i)), Color("d5f3ff"), 3)
	c.draw_set_transform(Vector2.ZERO)
	if fast > 0.5:   # the air it drags
		for i in 9:
			var y := nose.y - 10 - 215 * Kit.noise(i * 11 + 3)
			var x := nose.x + 660 + 90 * Kit.noise(i + t / 4)
			c.draw_line(Vector2(x, y), Vector2(x + 130 + 170 * Kit.noise(i * 5), y), Color(1.0, 0.95, 0.85, 0.42), 3)
		for i in 6:
			var y := nose.y - 180 * Kit.noise(i * 7 + 1)
			c.draw_line(Vector2(nose.x - 70 - 60 * Kit.noise(i + t / 3), y), Vector2(nose.x - 24, y), Color(1, 1, 1, 0.3), 2.5)

static func bit(c: CanvasItem, b: Dictionary) -> void:
	var at := Vector2(b.x, b.y - b.z)
	match b.kind:
		"orange":
			if b.t > 128 and (b.t / 3) % 2 == 0:
				return
			Kit.shadow(c, Vector2(b.x, b.y), 18, b.z)
			_orange(c, at, b.size, b.a)
		"spark":
			var v := Vector2(b.vx, -b.vz) * 1.6
			c.draw_line(at, at + v, Color("ff9a2e"), 5)
			c.draw_line(at, at + v * 0.7, WHITE_HOT, 2.5)
		"dust":
			var u := Kit.span(b.t, 0, 30)
			c.draw_circle(at, b.size * (0.6 + 0.9 * u), Color(0.95, 0.78, 0.72, 0.5 * (1.0 - u)))
		"note":
			var q := at + Vector2(sin(b.t * 0.16 + b.a) * 7, 0)
			var fade := 1.0 - Kit.span(b.t, 32, 48)
			for w: float in [8.0, 3.5]:
				var col := Color(Kit.INK, fade) if w > 5.0 else Color(Color("ffe08a"), fade)
				c.draw_line(q + Vector2(5, 0), q + Vector2(5, -21), col, w)
				c.draw_line(q + Vector2(5, -21), q + Vector2(14, -15), col, w)
				c.draw_circle(q, 6.0 if w < 5.0 else 8.5, col)
		"leaf":
			_at(c, at, b.a)
			c.draw_colored_polygon(PackedVector2Array([Vector2(-b.size, 0), Vector2(0, -b.size * 0.5), Vector2(b.size, 0), Vector2(0, b.size * 0.5)]), [Color("ffdf9a"), Color("e8806a"), Color("8fbf6a")][int(b.size * 10.0) % 3])
			c.draw_set_transform(Vector2.ZERO)
