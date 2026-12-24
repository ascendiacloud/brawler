extends RefCounted
## Numbers of the game and drawing helpers. Do not change this file.
## The shared drawings: Kit.Art.put and Kit.Art.boss. See kit/shared_art.gd.
const Art := preload("res://kit/shared_art.gd")
const W := 960.0
const H := 540.0
const Y_BACK := 356.0   # feet of a fighter: the far edge of the floor
const Y_FRONT := 485.0  # and the near edge
const X_EDGE := 28.0    # a body stays this far from the screen sides
const TALL := 182.0     # height of a fighter
const LANE := 32.0      # a blow reaches this far in depth

const LEFT := 1
const RIGHT := 2
const UP := 4           # away from the camera
const DOWN := 8         # toward the camera
const PUNCH := 16
const KICK := 32
const JUMP := 64
const GUARD := 256

const INK := Color("1b1020")

# ---------------------------------------------------------------- motion (all take u from 0 to 1)

static func span(t: float, from: float, to: float) -> float:
	return clampf((t - from) / maxf(to - from, 0.0001), 0.0, 1.0)

static func ease_out(u: float) -> float:
	return 1.0 - (1.0 - u) * (1.0 - u) * (1.0 - u)

static func ease_in(u: float) -> float:
	return u * u * u

static func ease_io(u: float) -> float:
	return u * u * (3.0 - 2.0 * u)

## Goes a little past the end and comes back.
static func overshoot(u: float) -> float:
	var v := u - 1.0
	return 1.0 + 2.7 * v * v * v + 1.7 * v * v

## 0 -> 1 -> 0
static func swell(u: float) -> float:
	return sin(clampf(u, 0.0, 1.0) * PI)

## A fixed number from 0 to 1 for each n: for drawing (grain, sparks), never changes between frames.
static func noise(n: int) -> float:
	var v := (n * 374761393 + 668265263) & 0x7fffffff
	v = ((v ^ (v >> 13)) * 1274126177) & 0x7fffffff
	return float((v ^ (v >> 16)) % 10007) / 10006.0

# ---------------------------------------------------------------- drawing

## Contact shadow: put one under everything that touches or flies over the floor.
static func shadow(c: CanvasItem, pos: Vector2, width: float, height_above := 0.0) -> void:
	var k := clampf(1.0 - height_above / 420.0, 0.25, 1.0)
	c.draw_set_transform(pos, 0.0, Vector2(1.0, 0.24))
	c.draw_circle(Vector2.ZERO, width * 0.5 * k, Color(0.08, 0.03, 0.12, 0.42 * k))
	c.draw_set_transform(Vector2.ZERO)

static func _cone(a: Vector2, b: Vector2, ra: float, rb: float) -> PackedVector2Array:
	var n := (b - a).orthogonal().normalized()
	return PackedVector2Array([a + n * ra, b + n * rb, b - n * rb, a - n * ra])

## A rounded limb, thick at a and at b, with an ink outline and a lit edge.
static func limb(c: CanvasItem, a: Vector2, b: Vector2, ra: float, rb: float, col: Color, outline := 3.0) -> void:
	if a.distance_squared_to(b) < 0.25:
		disc(c, a, ra, col, outline)
		return
	if outline > 0.0:
		c.draw_circle(a, ra + outline, INK)
		c.draw_circle(b, rb + outline, INK)
		c.draw_colored_polygon(_cone(a, b, ra + outline, rb + outline), INK)
	c.draw_circle(a, ra, col)
	c.draw_circle(b, rb, col)
	c.draw_colored_polygon(_cone(a, b, ra, rb), col)
	var up := Vector2(-0.3, -0.4)
	c.draw_line(a + up * ra, b + up * rb, col.lightened(0.28), minf(ra, rb) * 0.5)

static func disc(c: CanvasItem, at: Vector2, r: float, col: Color, outline := 3.0) -> void:
	if outline > 0.0:
		c.draw_circle(at, r + outline, INK)
	c.draw_circle(at, r, col)
	c.draw_circle(at + Vector2(-0.28, -0.32) * r, r * 0.42, col.lightened(0.25))

## A filled shape with an ink outline. Points in order, no crossing lines.
static func shape(c: CanvasItem, points: PackedVector2Array, col: Color, outline := 3.0) -> void:
	c.draw_colored_polygon(points, col)
	if outline > 0.0:
		var line := points.duplicate()
		line.append(points[0])
		line.append(points[1])
		c.draw_polyline(line, INK, outline)

static func box(c: CanvasItem, r: Rect2, col: Color, outline := 3.0) -> void:
	if outline > 0.0:
		c.draw_rect(r.grow(outline), INK)
	c.draw_rect(r, col)

## The middle joint of a two-part limb from a to b. bend 1 or -1 chooses the side.
static func joint(a: Vector2, b: Vector2, len1: float, len2: float, bend: float) -> Vector2:
	var d := b - a
	var dist := clampf(d.length(), absf(len1 - len2) + 0.01, len1 + len2 - 0.01)
	var along := (len1 * len1 - len2 * len2 + dist * dist) / (2.0 * dist)
	var side := sqrt(maxf(len1 * len1 - along * along, 0.0))
	var u := d.normalized()
	return a + u * along + u.orthogonal() * side * bend

## A hit burst: age in ticks since the hit; gone after 18.
static func burst(c: CanvasItem, at: Vector2, age: float, size: float, col: Color, seed_n := 0) -> void:
	if age < 0.0 or age >= 18.0:
		return
	var u := age / 18.0
	if age < 4.0:
		c.draw_circle(at, size * (0.45 + 0.1 * age), Color(1, 1, 0.92, 0.9 - 0.15 * age))
	for i in 9:
		var a := TAU * (i + 0.6 * noise(seed_n + i)) / 9.0
		var dir := Vector2(cos(a), sin(a))
		var far := size * (0.4 + (0.8 + 0.5 * noise(seed_n + i + 40)) * ease_out(u))
		var near := far - size * 0.5 * (1.0 - u)
		c.draw_line(at + dir * near, at + dir * far, INK, 7.0 * (1.0 - u) + 1.0)
		c.draw_line(at + dir * near, at + dir * far, col, 4.0 * (1.0 - u) + 0.5)

static func text(c: CanvasItem, words: String, at: Vector2, size: int, col: Color, centred := true) -> void:
	var font := ThemeDB.fallback_font
	var p := at
	if centred:
		p.x -= font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5
	c.draw_string_outline(font, p, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 6, INK)
	c.draw_string(font, p, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
