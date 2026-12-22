extends RefCounted
## Reads and draws a rigged character (rig/<name>.json + .png) in plain GDScript.
## Rig space: x forward, y UP, floor at y = 0, 4 units are 1 px of the game. A move is a list of keys per bone:
## "rotate" (degrees added to the rest pose) and "translate" (added to the rest place), linear between keys.
const FPS := 60.0

var data := {}
var names := {}          # bone name -> index
var parents := PackedInt32Array()
var texture: Texture2D
var page := Vector2.ONE
var _ready_pieces := {}  # "slot/piece" -> prepared geometry
var error := ""

static func open(path: String, picture := ""):
	var r = load("res://kit/rig.gd").new()
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if not parsed is Dictionary or not parsed.has("bones"):
		r.error = "cannot read " + path
		return r
	r.data = parsed
	for b in parsed.bones:
		r.parents.append(r.names[b.parent] if b.has("parent") else -1)
		r.names[b.name] = r.names.size()
	if picture != "":
		var im := Image.new()
		if im.load_png_from_buffer(FileAccess.get_file_as_bytes(picture)) != OK:
			r.error = "cannot read " + picture
			return r
		r.page = Vector2(im.get_size())
		r.texture = ImageTexture.create_from_image(im)
	return r

func count(move: String) -> int:
	return int(data.moves[move].frames)

## The value of a list of keys at a moment. field: "value", "x" or "y".
static func at(keys: Array, t: float, field: String) -> float:
	if keys.is_empty() or t < keys[0].get("time", 0.0):
		return 0.0
	for i in range(keys.size() - 1, -1, -1):
		var k: Dictionary = keys[i]
		var from: float = k.get("time", 0.0)
		if t < from:
			continue
		var v: float = k.get(field, 0.0)
		if i == keys.size() - 1:
			return v
		var n: Dictionary = keys[i + 1]
		return v + (n.get(field, 0.0) - v) * (t - from) / (n.time - from)
	return 0.0

## The place of every bone at a frame (frames may have a fraction): one Transform2D each, y up.
func pose(move: String, frame: float) -> Array:
	var bones: Dictionary = data.moves[move].bones
	var t := frame / FPS
	var out := []
	for i in data.bones.size():
		var b: Dictionary = data.bones[i]
		var turn: float = b.get("rotation", 0.0)
		var place := Vector2(b.get("x", 0.0), b.get("y", 0.0))
		var line: Dictionary = bones.get(b.name, {})
		if line.has("rotate"):
			turn += at(line.rotate, t, "value")
		if line.has("translate"):
			place += Vector2(at(line.translate, t, "x"), at(line.translate, t, "y"))
		var local := Transform2D(deg_to_rad(turn), place)
		out.append(local if parents[i] < 0 else out[parents[i]] * local)
	return out

func point(p: Array, bone: String) -> Vector2:
	return p[names[bone]].origin

## The direction of a bone in degrees, 0 = forward, 90 = up.
func world(p: Array, bone: String) -> float:
	return rad_to_deg(p[names[bone]].x.angle())

## The "rotate" value that makes a bone point to `degrees` when its parent points to `parent_degrees`.
func turn(bone: String, degrees: float, parent_degrees: float) -> float:
	return wrapf(degrees - parent_degrees - data.bones[names[bone]].get("rotation", 0.0), -180.0, 180.0)

func length(bone: String) -> float:   # from this bone to the next one: how long the thigh, the shin or the arm is
	return data.bones[names[bone]].length

## Two bones that reach a place: the directions of the first and the second, in degrees. bend 1 = a knee, -1 = an elbow.
static func reach(from: Vector2, to: Vector2, first: float, second: float, bend: float) -> Vector2:
	var d := to - from
	var far := clampf(d.length(), absf(first - second) + 0.01, first + second - 0.01)
	var a := acos(clampf((first * first + far * far - second * second) / (2.0 * first * far), -1.0, 1.0))
	var b := acos(clampf((second * second + far * far - first * first) / (2.0 * second * far), -1.0, 1.0))
	return Vector2(rad_to_deg(d.angle() + a * bend), rad_to_deg(d.angle() - b * bend))

## Which picture each slot shows at a frame ("" = none).
func pieces(move: String, frame: float) -> Dictionary:
	var out := {}
	for s in data.slots:
		out[s.name] = s.get("attachment", "")
	var lines: Dictionary = data.moves[move].get("pieces", {})
	for s in lines:
		for k in lines[s]:
			if frame / FPS >= k.get("time", 0.0) - 0.00001:
				out[s] = k.name if k.name is String else ""
	return out

func _prepare(slot: String, piece: String, bone: int) -> Dictionary:
	var key := slot + "/" + piece
	if _ready_pieces.has(key):
		return _ready_pieces[key]
	var a: Dictionary = data.pieces[slot][piece]
	var r := Rect2(a.region[0], a.region[1], a.region[2], a.region[3])
	var g := {"uv": PackedVector2Array(), "tri": PackedInt32Array(), "bones": [], "at": [], "weight": []}
	if a.get("type", "region") == "mesh":
		for i in range(0, a.uvs.size(), 2):
			g.uv.append((r.position + Vector2(a.uvs[i], a.uvs[i + 1]) * r.size) / page)
		for i in a.triangles:
			g.tri.append(int(i))
		var v: Array = a.vertices
		var i := 0
		if v.size() == a.uvs.size():   # no weights: the slot's bone carries it all
			while i < v.size():
				g.bones.append([bone])
				g.at.append([Vector2(v[i], v[i + 1])])
				g.weight.append([1.0])
				i += 2
		while i < v.size() and v.size() != a.uvs.size():
			var n := int(v[i])
			i += 1
			var bs := []
			var ps := []
			var ws := []
			for k in n:
				bs.append(int(v[i]))
				ps.append(Vector2(v[i + 1], v[i + 2]))
				ws.append(float(v[i + 3]))
				i += 4
			g.bones.append(bs)
			g.at.append(ps)
			g.weight.append(ws)
	else:
		var m := Transform2D(deg_to_rad(a.get("rotation", 0.0)), Vector2(a.get("x", 0.0), a.get("y", 0.0)))
		var half := Vector2(a.width * a.get("scaleX", 1.0), a.height * a.get("scaleY", 1.0)) * 0.5
		for c in [[-1, 1, 0, 0], [1, 1, 1, 0], [1, -1, 1, 1], [-1, -1, 0, 1]]:
			g.uv.append((r.position + Vector2(c[2], c[3]) * r.size) / page)
			g.bones.append([bone])
			g.at.append([m * Vector2(half.x * c[0], half.y * c[1])])
			g.weight.append([1.0])
		g.tri = PackedInt32Array([0, 1, 2, 0, 2, 3])
	_ready_pieces[key] = g
	return g

## The corners of one slot in rig space.
func shape(slot: Dictionary, piece: String, p: Array) -> PackedVector2Array:
	var g := _prepare(slot.name, piece, names[slot.bone])
	var out := PackedVector2Array()
	for i in g.at.size():
		var v := Vector2.ZERO
		for k in g.at[i].size():
			v += p[g.bones[i][k]] * g.at[i][k] * g.weight[i][k]
		out.append(v)
	return out

## Draws a frame on a canvas item. `to` places the rig on the screen; it must turn y over: Transform2D(Vector2(k, 0), Vector2(0, -k), feet).
func draw(item: RID, move: String, frame: float, to: Transform2D, tint := Color.WHITE) -> void:
	var p := pose(move, frame)
	var shown := pieces(move, frame)
	for s in data.slots:
		var piece: String = shown[s.name]
		if piece == "" or not data.pieces.get(s.name, {}).has(piece):
			continue
		var g := _prepare(s.name, piece, names[s.bone])
		var points := to * shape(s, piece, p)
		var colour := Color(s.get("color", "ffffffff")) * tint
		RenderingServer.canvas_item_add_triangle_array(item, g.tri, points, PackedColorArray([colour]), g.uv, PackedInt32Array(), PackedFloat32Array(), texture.get_rid())
