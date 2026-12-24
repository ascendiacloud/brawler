extends RefCounted
## The shared drawings of the kit. A piece reaches them through Kit.Art and in no other way:
##   Kit.Art.put(canvas, "harbour", "crate", Vector2(480, 420))                       one still thing, standing on that point
##   Kit.Art.boss(canvas, "cuca", "swipe", ticks, Vector2(b.x, b.y), b.dir)           one frame of a move, the feet on that point
## Call them only from draw. They return nothing, so the rules of a piece can never depend on a picture.
## They obey draw_set_transform: to turn or squash a thing, set the transform first and give a point near zero.
## A name that does not exist paints a grey box, and check is RED with the name.
const INK := Color("1b1020")

static var _shelves := {}
static var _told := {}

## theme: harbour, beach, south, party. at: the middle of the bottom of the thing. size 1 is the size of the game.
## A tint above 1, such as Color(3, 3, 3), makes the flash of a hit.
static func put(c: CanvasItem, theme: String, name: String, at: Vector2, tint := Color.WHITE, size := 1.0) -> void:
	var p: Variant = _shelf("res://art/props", theme).get(name) if _good(name) else null
	var sheet: Texture2D = null if p == null else _picture("res://art/props", theme, p.file)
	if sheet == null:
		_missing(c, "Kit.Art.put: there is no \"%s\" in \"%s\"" % [name, theme], at)
		return
	var full := Vector2(p.size[0], p.size[1]) * size
	c.draw_texture_rect(sheet, Rect2(at - Vector2(full.x * 0.5, full.y), full), false, tint)

## tick: how long the move has been going on. A move that loops begins again, any other one keeps its last frame.
## at: the point of the floor under the body. side: 1 looks to the right, -1 to the left.
static func boss(c: CanvasItem, id: String, move: String, tick: int, at: Vector2, side := 1, tint := Color.WHITE) -> void:
	var m: Variant = _shelf("res://art/bosses", id).get(move) if _good(move) else null
	var sheet: Texture2D = null if m == null else _picture("res://art/bosses", id, m.file)
	if sheet == null:
		_missing(c, "Kit.Art.boss: there is no \"%s\" in \"%s\"" % [move, id], at)
		return
	var left := maxi(tick, 0)
	if m.loop:
		left %= int(m.ticks)
	var f: Array = m.frames[-1]
	for one: Array in m.frames:
		if left < int(one[6]):
			f = one
			break
		left -= int(one[6])
	# f: x, y, width, height in the sheet; x and y of the floor point inside the frame; ticks. Two pixels of a sheet are one of the game.
	var w: float = f[2] * 0.5
	var h: float = f[3] * 0.5
	var x: float = f[4] * 0.5 if side >= 0 else w - f[4] * 0.5
	c.draw_texture_rect_region(sheet, Rect2(at.x - x, at.y - f[5] * 0.5, w if side >= 0 else -w, h), Rect2(f[0], f[1], f[2], f[3]), tint)

# ---------------------------------------------------------------- only for this file

## Small letters, digits and _ only: a name can never become a path.
static func _good(name: String) -> bool:
	for i in name.length():
		if not name[i] in "abcdefghijklmnopqrstuvwxyz0123456789_":
			return false
	return name != ""

static func _shelf(home: String, group: String) -> Dictionary:
	if not _good(group):
		return {}
	var path := "%s/%s/list.json" % [home, group]
	if not _shelves.has(path):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
		_shelves[path] = data if data is Dictionary else {}
	return _shelves[path]

static func _picture(home: String, group: String, file: String) -> Texture2D:
	var path := "%s/%s/%s.png" % [home, group, file]
	if not _shelves.has(path):
		var im := Image.new()
		_shelves[path] = ImageTexture.create_from_image(im) if _good(file) and im.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) == OK else null
	return _shelves[path]

static func _missing(c: CanvasItem, words: String, at: Vector2) -> void:
	c.draw_rect(Rect2(at.x - 30, at.y - 60, 60, 60), INK)
	c.draw_rect(Rect2(at.x - 27, at.y - 57, 54, 54), Color(0.55, 0.55, 0.6))
	if not _told.has(words):
		_told[words] = true
		push_error(words)
