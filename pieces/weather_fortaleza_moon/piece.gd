extends "res://kit/piece.gd"
## FULL MOON (Fortaleza). A warm night on the beach. A big yellow moon sits on the horizon, exactly where the painting
## has its sun, and lays a road of light on the water up to the sand. The sea does the work.
##
## Storyboard, second by second (the events come at random times, decided in tick):
##   0.0  It is night at once: a blue veil (never black) over the whole picture, stars in the open sky, small warm
##        windows in the far towers, the street lamp lit with a soft pool on the promenade. The moon stands on the
##        sea line, a little cut by it, with a pale halo. Under it the road of light: short strokes that swell and
##        shrink at their own speeds, narrow at the horizon, wide near the sand. It passes behind the boat, the rocks,
##        the sails and the palm trunks.
##   2.5  The first large wave is born at the horizon: a thin bright line where it crosses the road.
##   3.0  It runs toward us, faster as it comes. Where its crest crosses the road the light bends to one side and lifts;
##        behind the crest the road is broken in scattered dim pieces.
##   5.0  It reaches the sand: the foam spreads in a white band, brightest in front of the moon, and the wave sounds.
##        The road closes again from far to near, half a second behind the crest.
##   6.5  The foam thins to lace and draws back. The slow breath of the sea goes on every four or five seconds.
##   Every 5 to 8 s another large wave, each a little different in strength and in the side the road bends to.
##   Now and then a thin cloud slides across the moon: its edge lights up, the road dims, then comes back.
##   Once in a while a fish jumps inside the road and leaves two rings that open and fade.
##   Around the lamp three moths circle on paths that never repeat.
## Light version: the veil, the moon, the road of a few strokes, the waves and the cloud. No fish, no moths, no stars.
##
## A thing drawn at painting x is also at 1920 - x on the turned painting beside it; less view_x on the screen.
const MOON := Vector2(492.0, 167.0)   # the painted sun is here, radius about 22
const MOON_R := 31.0
const SEA_TOP := 191.0                # the line of the sea
const SHORE := 256.0                  # where the water meets the sand
const LAMP := Vector2(877.0, 40.0)    # the glass of the street lamp
const RUN := 150                      # ticks a large wave takes from the horizon to the sand
const HEAL := 230                     # by then the road is whole again
const CLOUD_T := 420
const AIR := 34                       # ticks a fish is out of the water
const LIGHT := Color(1.0, 0.95, 0.74)
# Open water, as pairs of painting x, for each band of 2 px from y 186: palms, boats, sails, rocks, people, umbrellas,
# the tower, the bike, the flowers and the lamp post stand in front of it.
const ROWS := [
	[62, 146, 167, 366, 450, 617, 694, 809, 830, 857, 943, 960], [62, 146, 167, 366, 450, 617, 694, 809, 830, 857, 943, 960],
	[62, 146, 167, 366, 450, 617, 694, 809, 830, 857, 943, 960], [62, 146, 167, 366, 450, 617, 694, 809, 830, 857, 943, 960],
	[62, 146, 167, 366, 450, 617, 694, 809, 830, 857, 943, 960], [62, 146, 167, 366, 450, 617, 694, 809, 830, 857, 943, 960],
	[62, 146, 167, 366, 450, 617, 694, 809, 830, 857, 943, 960], [62, 146, 167, 223, 243, 366, 450, 617, 694, 809, 830, 857, 943, 960],
	[62, 68, 90, 146, 167, 223, 243, 366, 450, 617, 694, 728, 748, 809, 830, 857, 943, 960], [62, 68, 90, 99, 119, 146, 167, 223, 243, 352, 450, 617, 694, 728, 748, 809, 830, 857, 943, 960],
	[62, 68, 90, 99, 119, 146, 167, 168, 189, 223, 243, 352, 439, 617, 694, 728, 748, 809, 830, 857, 943, 960], [62, 68, 90, 99, 119, 146, 167, 168, 189, 223, 243, 352, 439, 617, 694, 728, 748, 809, 830, 857, 943, 960],
	[62, 68, 90, 99, 119, 146, 167, 168, 189, 223, 243, 352, 439, 617, 694, 728, 748, 809, 830, 857, 943, 960], [62, 68, 90, 99, 119, 146, 167, 168, 189, 223, 243, 352, 439, 617, 694, 728, 748, 809, 830, 857, 943, 960],
	[62, 68, 90, 99, 119, 141, 167, 168, 189, 223, 243, 352, 439, 617, 694, 728, 748, 809, 830, 857, 943, 960], [62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 352, 439, 617, 694, 728, 748, 757, 777, 809, 830, 857, 943, 960],
	[62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 352, 439, 617, 694, 728, 748, 757, 777, 809, 830, 857, 943, 960], [62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 352, 439, 617, 694, 728, 748, 757, 777, 809, 830, 857, 943, 960],
	[62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 617, 694, 728, 748, 757, 777, 809, 830, 857, 943, 960], [62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 617, 694, 698, 943, 960],
	[62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 617, 694, 698, 943, 960], [62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 617, 694, 698, 943, 960],
	[62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 617, 694, 698, 943, 960], [62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 422, 443, 617, 694, 698, 943, 960],
	[62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 422, 443, 617, 694, 698, 943, 960], [62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 422, 443, 617, 694, 698, 943, 960],
	[62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 422, 443, 617, 694, 698, 943, 960], [62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 422, 443, 617, 694, 698, 943, 960],
	[62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 422, 443, 553, 694, 698, 943, 960], [62, 68, 90, 99, 119, 135, 162, 168, 189, 198, 322, 422, 443, 553, 694, 698, 958, 960],
	[62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960], [62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960],
	[62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960], [62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960],
	[62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960], [62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960],
	[62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960], [62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960],
	[62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960], [62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960],
]
# open sky without palm leaves or the lamp, for the stars; lower parts of the far towers, for their windows
const SKY := [[300.0, 590.0, 6.0, 118.0], [0.0, 58.0, 4.0, 84.0], [898.0, 960.0, 2.0, 62.0], [455.0, 585.0, 118.0, 140.0]]
const TOWERS := [[562.0, 668.0, 180.0, 187.0], [700.0, 806.0, 173.0, 187.0], [834.0, 856.0, 168.0, 186.0], [856.0, 955.0, 164.0, 175.0]]

func info() -> Dictionary:
	return {"kind": "weather", "title": "Full moon", "city": "fortaleza", "seconds": 20}

func start() -> void:
	s.wave = -1000          # the tick a large wave was born at the horizon
	s.wave_power = 1.0
	s.wave_dir = 1.0        # the side the road bends to
	s.wave_next = 120
	s.cloud = -2000
	s.cloud_y = 0.0
	s.cloud_len = 120.0
	s.cloud_dir = 1.0
	s.cloud_next = 300
	s.fish = -2000
	s.fish_u = 0.0          # across the road, -1 to 1
	s.fish_d = 0.5          # depth, 0 at the horizon, 1 at the sand
	s.fish_dir = 1.0
	s.fish_next = 400
	s.breath_next = 30

func tick(_inputs: Array) -> void:
	if s.t >= s.wave_next:
		s.wave = s.t
		s.wave_power = rand_float(0.7, 1.0)
		s.wave_dir = -1.0 if rand_int(0, 1) == 0 else 1.0
		s.wave_next = s.t + rand_int(300, 480)
	if s.t == s.wave + RUN - 8:
		play("wave")
	if s.t >= s.cloud_next:
		s.cloud = s.t
		s.cloud_y = rand_float(-12.0, 6.0)
		s.cloud_len = rand_float(100.0, 150.0)
		s.cloud_dir = -1.0 if rand_int(0, 2) == 0 else 1.0
		s.cloud_next = s.t + rand_int(660, 1020)
	if s.t >= s.fish_next:
		s.fish = s.t
		s.fish_u = rand_float(-0.5, 0.5)
		s.fish_d = rand_float(0.3, 0.72)
		s.fish_dir = -1.0 if rand_int(0, 1) == 0 else 1.0
		s.fish_next = s.t + rand_int(540, 900)
	if s.t == s.fish + AIR and not light:
		play("plop")
	if s.t >= s.breath_next:
		play("breath")
		s.breath_next = s.t + rand_int(230, 320)

# ---------------------------------------------------------------- helpers

## Painting x to screen x, on the painting (m false) or on its turned copy (m true).
func _sx(p: float, m: bool) -> float:
	return (1920.0 - p if m else p) - view_x

func _pt(p: Vector2, m: bool) -> Vector2:
	return Vector2(_sx(p.x, m), p.y)

## A thin band of light on the water from painting x a to b at height y, only where the water is open.
## shape true: thin at both ends, a glint; false: a flat band.
func _band(c: CanvasItem, y: float, a: float, b: float, h: float, col: Color, m: bool, shape := false) -> void:
	var r := int(floorf((y - 186.0) * 0.5))
	if r < 0 or r >= ROWS.size():
		return
	var row: Array = ROWS[r]
	for i in range(0, row.size(), 2):
		var lo := maxf(a, float(row[i]))
		var hi := minf(b, float(row[i + 1]))
		if hi - lo < 0.6:
			continue
		var x0 := _sx(hi if m else lo, m)
		var x1 := x0 + hi - lo
		if x1 < 0.0 or x0 > Kit.W:
			continue
		if shape and h >= 1.8:
			var mid := (x0 + x1) * 0.5
			c.draw_colored_polygon(PackedVector2Array([Vector2(x0, y), Vector2(mid, y - h * 0.5), Vector2(x1, y), Vector2(mid, y + h * 0.5)]), col)
		else:
			c.draw_rect(Rect2(x0, y - h * 0.5, x1 - x0, h), col)

## A disc that the sea line cuts: nothing of it goes below SEA_TOP.
func _disc_cut(c: CanvasItem, at: Vector2, r: float, col: Color, n := 28) -> void:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		pts.append(Vector2(at.x + cos(a) * r, minf(at.y + sin(a) * r, SEA_TOP)))
	c.draw_colored_polygon(pts, col)

func _ellipse(c: CanvasItem, at: Vector2, r: float, flat: float, col: Color) -> void:
	c.draw_set_transform(at, 0.0, Vector2(1.0, flat))
	c.draw_circle(Vector2.ZERO, r, col)
	c.draw_set_transform(Vector2.ZERO)

## A flat ring on the water, as a line of points.
func _ring(c: CanvasItem, at: Vector2, r: float, flat: float, col: Color, width: float) -> void:
	var pts := PackedVector2Array()
	for i in 25:
		var a := TAU * i / 24.0
		pts.append(at + Vector2(cos(a) * r, sin(a) * r * flat))
	c.draw_polyline(pts, col, width)

## How deep (0 far to 1 near) the crest of the large wave is, and how far the road has closed behind it.
func _crest() -> float:
	var age := float(s.t - s.wave)
	return pow(clampf(age / RUN, 0.0, 1.0), 1.5)

func _healed() -> float:
	var age := float(s.t - s.wave)
	return pow(clampf((age - 55.0) / (HEAL - 55.0), 0.0, 1.0), 1.5)

func _cloud_x() -> float:
	var u := float(s.t - s.cloud) / CLOUD_T
	var dir: float = s.cloud_dir
	return MOON.x + dir * lerpf(-190.0, 190.0, u)

func _cloud_fade() -> float:
	var age := float(s.t - s.cloud)
	if age < 0.0 or age > CLOUD_T:
		return 0.0
	return Kit.ease_io(minf(minf(age / 70.0, (CLOUD_T - age) / 70.0), 1.0))

## The strength of the moonlight, 1 clear, lower while the cloud is in front of the moon.
func _moonlight() -> float:
	var fade := _cloud_fade()
	if fade <= 0.0:
		return 1.0
	var long: float = s.cloud_len
	var cover := clampf(1.0 - absf(_cloud_x() - MOON.x) / (long * 0.5 + MOON_R * 0.6), 0.0, 1.0)
	return 1.0 - 0.62 * Kit.ease_io(cover) * fade

# ---------------------------------------------------------------- the night

func _veil(c: CanvasItem) -> void:
	var stops := [[0.0, Color(0.02, 0.06, 0.34, 0.86)], [120.0, Color(0.02, 0.09, 0.42, 0.8)], [SEA_TOP, Color(0.05, 0.13, 0.48, 0.7)],
		[SEA_TOP + 1.0, Color(0.0, 0.06, 0.32, 0.62)], [266.0, Color(0.02, 0.06, 0.32, 0.6)], [390.0, Color(0.03, 0.06, 0.32, 0.56)],
		[Kit.H, Color(0.02, 0.04, 0.22, 0.66)]]
	for i in stops.size() - 1:
		var y0: float = stops[i][0]
		var y1: float = stops[i + 1][0]
		var c0: Color = stops[i][1]
		var c1: Color = stops[i + 1][1]
		c.draw_polygon(PackedVector2Array([Vector2(0, y0), Vector2(Kit.W, y0), Vector2(Kit.W, y1), Vector2(0, y1)]), PackedColorArray([c0, c0, c1, c1]))

func _stars(c: CanvasItem, glow: float) -> void:
	var clock: float = s.t
	for i in 34:
		var box: Array = SKY[i % SKY.size()]
		var p := Vector2(lerpf(box[0], box[1], Kit.noise(i * 3 + 1)), lerpf(box[2], box[3], Kit.noise(i * 3 + 2)))
		var m := i % 2 == 1
		var x := _sx(p.x, m)
		if x < -4.0 or x > Kit.W + 4.0:
			continue
		var near := clampf(p.distance_to(MOON) / 180.0, 0.0, 1.0)     # the moon outshines the stars close to it
		var tw := 0.6 + 0.4 * sin(clock * (0.02 + 0.03 * Kit.noise(i + 90)) + i * 2.3)
		var a := tw * near * (0.35 + 0.65 * Kit.noise(i + 40)) * (1.15 - 0.15 * glow)
		var big := Kit.noise(i + 60) > 0.86
		var size := 2.2 if big else 1.4
		c.draw_rect(Rect2(x - 0.7, p.y - 0.7, size, size), Color(0.92, 0.94, 1.0, a))
		if big:
			c.draw_line(Vector2(x - 3.0, p.y + 0.4), Vector2(x + 3.8, p.y + 0.4), Color(0.85, 0.9, 1.0, a * 0.4), 1.0)
			c.draw_line(Vector2(x + 0.4, p.y - 3.0), Vector2(x + 0.4, p.y + 3.8), Color(0.85, 0.9, 1.0, a * 0.4), 1.0)

## Lit windows in the far towers; one now and then goes out or comes on, slowly.
func _windows(c: CanvasItem) -> void:
	var clock: float = s.t
	for i in 46:
		var box: Array = TOWERS[i % TOWERS.size()]
		var p := Vector2(lerpf(box[0], box[1], Kit.noise(i * 5 + 300)), lerpf(box[2], box[3], Kit.noise(i * 5 + 301)))
		var on := Kit.noise(i * 7 + int(clock / 420.0 + Kit.noise(i + 330) * 9.0)) > 0.18
		if not on:
			continue
		var col := Color(1.0, 0.78 + 0.15 * Kit.noise(i + 340), 0.45, 0.45 + 0.4 * Kit.noise(i + 350))
		for m: bool in [false, true]:
			var x := _sx(p.x, m)
			if x > -2.0 and x < Kit.W + 2.0:
				c.draw_rect(Rect2(floorf(x), floorf(p.y), 1.0 + float(i % 3 == 0), 1.0), col)

func _moon(c: CanvasItem, m: bool, glow: float) -> void:
	var at := Vector2(_sx(MOON.x, m), MOON.y)
	if at.x < -140.0 or at.x > Kit.W + 140.0:
		return
	var side := -1.0 if m else 1.0
	var rings := 4 if light else 9
	for k in rings:
		_disc_cut(c, at, MOON_R * (1.2 + 2.3 * k / (rings - 1.0)), Color(1.0, 0.9, 0.62, (0.075 - 0.006 * k) * glow * (0.55 if light else 0.5)), 22 if light else 32)
	_disc_cut(c, at, MOON_R + 2.0, Color(0.86, 0.6, 0.3), 32)
	_disc_cut(c, at, MOON_R, Color(1.0, 0.86, 0.47), 32)
	_disc_cut(c, at + Vector2(-2.5 * side, -2.5), MOON_R * 0.84, Color(1.0, 0.92, 0.62), 28)
	if light:
		_ellipse(c, at + Vector2(-9.0 * side, -8.0), 7.0, 0.62, Color(0.92, 0.72, 0.4, 0.3))
		_ellipse(c, at + Vector2(10.0 * side, 2.0), 7.5, 0.55, Color(0.92, 0.72, 0.4, 0.3))
	else:                    # the seas of the moon, soft and darker, and one bright young crater
		for blob: Array in [[-10.0, -8.0, 7.0, 0.62], [-4.0, -14.0, 4.5, 0.7], [7.0, -9.0, 5.0, 0.9], [11.0, 2.0, 7.5, 0.55], [3.0, 3.0, 4.0, 0.8],
				[-12.0, 5.0, 3.5, 1.0], [-2.0, 10.0, 5.5, 0.45]]:
			_ellipse(c, at + Vector2(blob[0] * side, blob[1]), blob[2], blob[3], Color(0.92, 0.72, 0.4, 0.3))
		c.draw_circle(at + Vector2(-7.0 * side, 15.0), 1.6, Color(1.0, 0.98, 0.86, 0.75))
	c.draw_arc(at, MOON_R - 2.5, PI * 1.05 if not m else PI * 1.4, PI * 1.6 if not m else PI * 1.95, 12, Color(1.0, 0.98, 0.88, 0.7), 2.0)
	# where the moon meets the sea the water shines
	_ellipse(c, Vector2(at.x, SEA_TOP + 1.0), MOON_R * 1.15, 0.09, Color(LIGHT, 0.75 * glow))

## A thin cloud that slides across the moon; its edge lights up near the moon.
func _cloud(c: CanvasItem, m: bool) -> void:
	var fade := _cloud_fade()
	if fade <= 0.0:
		return
	var mid := _cloud_x()
	if absf(_sx(mid, m) - Kit.W * 0.5) > Kit.W * 0.5 + 220.0:
		return
	var long: float = s.cloud_len
	var y: float = MOON.y + s.cloud_y
	var n := 6 if light else 15
	var seed_n: int = s.cloud
	var drift: float = (s.t - s.cloud) * 0.02
	var parts := []
	for j in n:
		var u := float(j) / (n - 1) - 0.5
		var top := j % 2 == 1                              # small puffs ride on the long low body
		var r := long * (0.09 if top else 0.15) * (0.6 + 0.6 * Kit.noise(seed_n + j)) * (1.0 - absf(u) * 1.2)
		var p := Vector2(mid + u * long + sin(drift + j) * 2.0, y + (Kit.noise(seed_n + j + 20) - 0.5) * 4.0 - (r * 0.55 if top else 0.0))
		parts.append([p, r, 0.42 if top else 0.3])
	for q: Array in parts:                 # the lit edge first, the body over it
		var p: Vector2 = q[0]
		var r: float = q[1]
		var lit := clampf(1.0 - p.distance_to(MOON) / (MOON_R * 2.6), 0.0, 1.0)
		_ellipse(c, _pt(p, m) + Vector2(0, -1.0), r + 1.8, q[2] + 0.03, Color(1.0, 0.94, 0.72, (0.1 + 0.85 * lit) * fade))
	for q: Array in parts:
		var p: Vector2 = q[0]
		var r: float = q[1]
		_ellipse(c, _pt(p, m), r, q[2], Color(0.24, 0.26, 0.48, 0.72 * fade))
	for q: Array in parts:                 # a darker belly, the light is above
		var p: Vector2 = q[0]
		var r: float = q[1]
		_ellipse(c, _pt(p, m) + Vector2(0, r * q[2] * 0.4), r * 0.75, q[2] * 0.6, Color(0.14, 0.15, 0.32, 0.45 * fade))

# ---------------------------------------------------------------- the road of light

## How much the road is broken at depth d: 0 whole, 1 in pieces (between the healed front and the crest).
func _broken(d: float, dw: float, dh: float) -> float:
	return clampf((dw - d) / 0.07, 0.0, 1.0) * clampf((d - dh) / 0.07, 0.0, 1.0)

func _road(c: CanvasItem, m: bool, glow: float) -> void:
	if absf(_sx(MOON.x, m) - Kit.W * 0.5) > Kit.W * 0.5 + 110.0:
		return
	var age := float(s.t - s.wave)
	var waving := age >= 0.0 and age < HEAL
	var dw := _crest()
	var dh := _healed()
	var pw: float = s.wave_power
	var turn: float = s.wave_dir
	var clock: float = s.t
	# the soft column under the strokes
	var step := 4.0 if light else 2.0
	var y := SEA_TOP + 1.0
	while y < SHORE:
		var d := (y - SEA_TOP) / (SHORE - SEA_TOP)
		var w := 13.0 + 84.0 * d
		var dx := 0.0
		var a := (0.09 + 0.05 * (1.0 - d)) * glow
		if waving:
			var g := exp(-pow((d - dw) * 11.0, 2.0))
			dx = turn * 9.0 * pw * g * (0.6 + d)
			a *= 1.0 - 0.85 * _broken(d, dw, dh)
		_band(c, y, MOON.x - w * 0.85 + dx, MOON.x + w * 0.85 + dx, step, Color(1.0, 0.86, 0.55, a), m)
		_band(c, y, MOON.x - w * 0.32 + dx, MOON.x + w * 0.32 + dx, step, Color(1.0, 0.92, 0.66, a * 1.1), m)
		y += step
	# the strokes: each lives in its own band of depth, swells and shrinks, then comes back somewhere else
	var n := 16 if light else 72
	for i in n:
		var speed := 0.007 + 0.024 * Kit.noise(i + 700)
		var life := clock * speed + Kit.noise(i + 800) * 7.0
		var k := floori(life)
		var f := life - k
		var id := i * 53 + k * 11
		var d := pow((i + Kit.noise(id)) / n, 1.25)
		var sy := SEA_TOP + 1.5 + (SHORE - SEA_TOP - 3.0) * d
		var w := 13.0 + 84.0 * d
		var off := Kit.noise(id + 1) + Kit.noise(id + 2) - 1.0
		var x := MOON.x + off * w + (f - 0.5) * (2.0 + 5.0 * d)
		var long := (3.0 + 17.0 * d) * (0.55 + Kit.noise(id + 3)) * (1.0 - 0.45 * absf(off)) * (1.6 if light else 1.0)
		var a := pow(Kit.swell(f), 0.8) * (1.0 - 0.55 * off * off) * glow
		var h := 1.0 + 2.0 * d
		if waving:
			var g := exp(-pow((d - dw) * 11.0, 2.0))
			x += turn * 9.0 * pw * g * (0.6 + d)
			sy -= 2.5 * pw * g * d
			var b := _broken(d, dw, dh)
			x += b * (Kit.noise(id + 4) - 0.5) * 70.0 * (0.4 + d) * pw
			long *= 1.0 - 0.6 * b
			a *= 1.0 - (0.85 if Kit.noise(id + 5) < 0.6 else 0.3) * b
			a = minf(a + 0.4 * g * pw * glow, 1.0)
		if a < 0.04:
			continue
		_band(c, sy, x - long * 0.5, x + long * 0.5, h, Color(LIGHT, a), m, true)
		if not light and d > 0.45 and a > 0.5:       # a near stroke has a small bright core
			_band(c, sy, x - long * 0.2, x + long * 0.2, 1.0, Color(1.0, 1.0, 0.95, a * 0.8), m)

## Faint moonlit ripples over the whole sea, so the water outside the road is alive too.
func _ripples(c: CanvasItem, m: bool, glow: float) -> void:
	var clock: float = s.t
	for i in 26:
		var life := clock * (0.008 + 0.006 * Kit.noise(i + 1200)) + Kit.noise(i + 1210) * 5.0
		var k := floori(life)
		var id := i * 41 + k * 17
		var d := Kit.noise(id + 1)
		var y := SEA_TOP + 2.0 + (SHORE - SEA_TOP - 6.0) * d
		var x := Kit.noise(id) * 960.0
		var long := 4.0 + 12.0 * d
		_band(c, y, x - long, x + long, 1.0, Color(0.78, 0.86, 1.0, 0.3 * Kit.swell(life - k) * glow), m)

## The crest of the large wave: dark face, thin pale line, bright where it crosses the road.
func _wave(c: CanvasItem, m: bool, glow: float) -> void:
	var age := float(s.t - s.wave)
	if age < 4.0 or age > RUN + 4:
		return
	var dw := _crest()
	var pw: float = s.wave_power * (1.0 - Kit.span(age, RUN - 14, RUN + 4))   # it sinks into the foam
	var yw := SEA_TOP + (SHORE - SEA_TOP) * dw
	var thick := 1.0 + 4.5 * dw
	var w := 13.0 + 84.0 * dw
	var chunk := 120.0 if light else 40.0
	var born: float = s.wave
	var x := 0.0
	var j := 0
	while x < 960.0:
		var y := yw + 1.6 * dw * sin(x * 0.021 + born * 0.37) + (Kit.noise(j + s.wave) - 0.5) * 1.5 * dw
		var crest := 0.25 + 0.75 * Kit.noise(j * 3 + s.wave + 7)
		_band(c, y + thick * 0.5 + 0.8, x, x + chunk, thick, Color(0.01, 0.03, 0.16, 0.55 * pw), m)
		_band(c, y - 1.0, x + chunk * 0.1, x + chunk * 0.9, 1.0 + 1.2 * dw, Color(0.72, 0.84, 1.0, (0.25 + 0.4 * dw) * pw * crest), m, true)
		x += chunk
		j += 1
	var y0 := yw + 1.6 * dw * sin(MOON.x * 0.021 + born * 0.37)
	var turn: float = s.wave_dir
	var dx := turn * 9.0 * pw * (0.6 + dw)
	for q in 5:                            # the lit crest arches a little where it lifts the road
		var u := q / 5.0 - 0.5
		var lift := (0.25 - u * u - 0.04) * 6.0 * dw * pw
		var a := MOON.x + dx + w * 2.2 * u
		_band(c, y0 - 1.0 - lift, a - 1.0, a + w * 0.44 + 1.0, 2.0 + 2.2 * dw * (1.0 - absf(u)), Color(LIGHT, 0.9 * pw * glow * (1.0 - 0.6 * absf(u))), m, true)
	_band(c, y0 - 1.0 - 1.2 * dw * pw, MOON.x - w * 0.4 + dx, MOON.x + w * 0.4 + dx, 1.0, Color(1.0, 1.0, 0.95, pw * glow), m)

## The foam on the sand after the wave breaks: it runs up, shines in front of the moon, thins to lace and draws back.
func _foam(c: CanvasItem, m: bool, glow: float) -> void:
	var age := float(s.t - s.wave) - RUN + 10.0
	if age < 0.0 or age > 190.0:
		return
	var pw: float = s.wave_power
	var up := Kit.ease_out(Kit.span(age, 0, 34))
	var back := Kit.ease_io(Kit.span(age, 70, 190))
	var fade := 1.0 - Kit.ease_in(Kit.span(age, 40, 190))
	var seed_n: int = s.wave
	var w := 13.0 + 84.0
	var wash := SHORE - 2.0 + 5.0 * up - 3.0 * back
	var pitch := 60.0 if light else 18.0
	var x0 := 0.0
	var i := 0
	while x0 < 960.0:                      # the edge of the water: scallops that overlap
		var lit := exp(-pow((x0 - MOON.x) / (w * 1.3), 2.0)) * glow
		var long := pitch * (1.3 + 0.9 * Kit.noise(seed_n + i * 3 + 500))
		var yy := wash + (Kit.noise(seed_n + i * 3 + 501) - 0.5) * 3.0
		_band(c, minf(yy, 261.0), x0, x0 + long, 2.5 + 3.0 * up * (1.0 - back), Color(Color(0.75, 0.85, 1.0).lerp(LIGHT, lit), (0.4 + 0.55 * lit) * fade * pw), m, true)
		x0 += pitch
		i += 1
	for j in (12 if light else 54):
		var x := Kit.noise(seed_n + j * 7) * 960.0
		var y := SHORE - 3.0 + (6.0 * Kit.noise(seed_n + j * 7 + 1)) * up - 3.5 * back
		var long := (8.0 + 26.0 * Kit.noise(seed_n + j * 7 + 2)) * (1.0 - 0.4 * back)
		var lit := exp(-pow((x - MOON.x) / (w * 1.3), 2.0)) * glow
		var col := Color(0.78, 0.87, 1.0).lerp(LIGHT, lit)
		var a := fade * pw * (0.4 + 0.4 * Kit.noise(seed_n + j * 7 + 3)) * (0.55 + 0.45 * lit) + 0.3 * lit * fade
		var h := 3.4 - 2.0 * back
		_band(c, minf(y, 261.0), x - long * 0.5, x + long * 0.5, h, Color(col, minf(a, 1.0)), m, true)

## Once in a while a fish jumps inside the road: a dark shape with a lit back, a splash, and two rings.
func _fish(c: CanvasItem, m: bool, glow: float) -> void:
	var age := float(s.t - s.fish)
	if age < 0.0 or age > AIR + 170.0:
		return
	var d: float = s.fish_d
	var u_road: float = s.fish_u
	var dir: float = s.fish_dir
	var w := 13.0 + 84.0 * d
	var y0 := SEA_TOP + (SHORE - SEA_TOP) * d
	var k := 0.7 + 0.9 * d
	var from := Vector2(MOON.x + u_road * w, y0)
	var land := from + Vector2(dir * 15.0 * k, 0)
	if _sx(from.x, m) < -40.0 or _sx(from.x, m) > Kit.W + 40.0:
		return
	var ink := Color(0.06, 0.06, 0.18)
	if age < AIR:
		var u := age / AIR
		var at := from.lerp(land, u) + Vector2(0, -sin(u * PI) * 15.0 * k)
		var ang := (u - 0.5) * 2.4 * dir
		var fwd := Vector2(cos(ang) * dir, sin(ang))
		var nrm := Vector2(-fwd.y, fwd.x) * (-dir)
		var bend := sin(u * PI * 3.0) * 0.25
		var head := at + fwd * 6.0 * k
		var tail := at - fwd * 6.0 * k
		var body := PackedVector2Array([head, at + nrm * 2.4 * k, tail + nrm * 0.6 * k, tail - nrm * 0.6 * k, at - nrm * 2.0 * k])
		var fin := PackedVector2Array([tail, tail - fwd * 3.5 * k + nrm * (3.0 + bend * 4.0) * k, tail - fwd * 3.5 * k - nrm * (3.0 - bend * 4.0) * k])
		var pts := PackedVector2Array()
		for p in body:
			pts.append(_pt(p, m))
		var fpts := PackedVector2Array()
		for p in fin:
			fpts.append(_pt(p, m))
		c.draw_colored_polygon(fpts, ink)
		c.draw_colored_polygon(pts, ink)
		c.draw_line(_pt(head, m), _pt(at + nrm * 2.4 * k, m), Color(LIGHT, 0.9 * glow), 1.0)
		c.draw_line(_pt(at + nrm * 2.4 * k, m), _pt(tail + nrm * 0.6 * k, m), Color(LIGHT, 0.7 * glow), 1.0)
		if u < 0.35:                                 # water thrown up as it leaves
			for j in 4:
				var q := from + Vector2((j - 1.5) * 2.2 * k, -sin(minf(u / 0.35, 1.0) * PI) * (3.0 + 2.0 * float(j % 3)) * k)
				c.draw_rect(Rect2(_pt(q, m), Vector2(1.4, 1.4)), Color(LIGHT, 0.8 * glow))
	var after := age - AIR
	if after >= 0.0:
		if after < 16.0:                             # the splash where it falls back
			for j in 5:
				var a := PI + PI * (j + 0.5) / 5.0
				var q := land + Vector2(cos(a) * after * 0.5 * k, sin(a) * after * 0.6 * k + after * after * 0.02 * k)
				c.draw_rect(Rect2(_pt(q, m), Vector2(1.6, 1.6)), Color(LIGHT, (1.0 - after / 16.0) * glow))
		for ring in 2:
			var ra := after - ring * 22.0
			if ra < 0.0 or ra > 150.0:
				continue
			var r := 2.0 + 20.0 * k * Kit.ease_out(ra / 150.0)
			_ring(c, _pt(land, m), r, 0.26, Color(LIGHT, (1.0 - ra / 150.0) * (0.95 - 0.35 * ring) * glow), 1.5)

# ---------------------------------------------------------------- the street lamp

func _lamp(c: CanvasItem, m: bool) -> void:
	var x := _sx(LAMP.x, m)
	if x < -160.0 or x > Kit.W + 160.0:
		return
	var warm := Color(1.0, 0.8, 0.48)
	if not light:            # a faint cone down to a soft pool on the promenade
		var top := Color(warm, 0.07)
		var low := Color(warm, 0.0)
		c.draw_polygon(PackedVector2Array([Vector2(x - 9, LAMP.y + 4), Vector2(x + 9, LAMP.y + 4), Vector2(x + 95, 336), Vector2(x - 95, 336)]),
			PackedColorArray([top, top, low, low]))
	for k in (2 if light else 4):
		_ellipse(c, Vector2(x, 344.0), 140.0 - 28.0 * k, 0.21, Color(1.0, 0.76, 0.42, 0.07 if light else 0.1))
	for k in (1 if light else 6):
		c.draw_circle(Vector2(x, LAMP.y + 1.0), 8.0 + 6.0 * k, Color(warm, 0.12 if light else 0.065 - 0.006 * k))
	c.draw_circle(Vector2(x, LAMP.y + 1.0), 5.5, Color(1.0, 0.95, 0.75, 0.85))
	if light:
		return
	var clock: float = s.t
	for i in 3:                                      # moths on paths that do not repeat
		var n := i + (3 if m else 0)
		var f1 := 0.031 + 0.013 * i + 0.007 * Kit.noise(i + 900)
		var f2 := 0.083 + 0.021 * Kit.noise(i + 910)
		var f3 := 0.027 + 0.011 * Kit.noise(i + 920)
		var p := Vector2(x + sin(clock * f1 + n * 2.1) * (14.0 + 9.0 * i) + sin(clock * f2 + n) * 6.0,
			LAMP.y + 8.0 + cos(clock * f3 + n * 1.3) * (9.0 + 5.0 * i) + sin(clock * f2 * 1.7 + n) * 3.0)
		var flap := sin(clock * (0.85 + 0.12 * i) + n)
		var col := Color(1.0, 0.94, 0.8)
		var span := 4.0
		c.draw_colored_polygon(PackedVector2Array([p, p + Vector2(-span, -1.6 * flap - 0.6), p + Vector2(-span * 0.6, 1.0)]), col)
		c.draw_colored_polygon(PackedVector2Array([p, p + Vector2(span, -1.6 * flap - 0.6), p + Vector2(span * 0.6, 1.0)]), col)
		c.draw_rect(Rect2(p.x - 0.6, p.y - 0.6, 1.2, 2.2), Color(0.45, 0.35, 0.3))

# ---------------------------------------------------------------- the two layers

func draw(c: CanvasItem) -> void:
	var glow := _moonlight()
	_veil(c)
	if not light:
		_stars(c, glow)
		_windows(c)
	for m: bool in [false, true]:
		_moon(c, m, glow)
		_cloud(c, m)
		if not light:
			_ripples(c, m, glow)
		_road(c, m, glow)
		_wave(c, m, glow)
		_foam(c, m, glow)
		if not light:
			_fish(c, m, glow)
		_lamp(c, m)

func draw_front(_c: CanvasItem) -> void:
	pass

# ---------------------------------------------------------------- sounds

## Noise through a filter that opens and closes: the sea breathing. rise is the part of the time it takes to open.
func _sea_sound(seconds: float, volume: float, rise: float, low_open: float, seed_n: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var n := int(seconds * 22050)
	out.resize(n)
	var state := seed_n
	var low := 0.0
	var lower := 0.0
	for i in n:
		var u := float(i) / n
		var open := Kit.ease_io(u / rise) if u < rise else 1.0 - Kit.ease_io((u - rise) / (1.0 - rise))
		state = (state * 1103515245 + 12345) & 0x7fffffff
		low += (float((state >> 8) % 2001) / 1000.0 - 1.0 - low) * (low_open + 0.12 * open)
		lower += (low - lower) * 0.08
		out[i] = (low * 0.8 + lower * 1.6) * open * volume
	return out

func make_sounds() -> Dictionary:
	var crash := Synth.after(_sea_sound(1.2, 0.3, 0.35, 0.01, 4321), _sea_sound(2.6, 0.55, 0.08, 0.06, 977), 0.5)
	return {"breath": _sea_sound(4.2, 0.32, 0.42, 0.015, 2468), "wave": crash,
		"plop": Synth.mix([Synth.tone(520, 170, 0.09, 0.12), Synth.hiss(0.12, 0.08, 0.5)])}
