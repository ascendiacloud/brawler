extends RefCounted
## Reads the source of a piece before anything runs. A piece may only use the names below.
## This stops accidents and lazy tricks; it is not a sandbox. A person still reads the code before running it.
const NAMES := ["Vector2", "Vector2i", "Vector3", "Vector4", "Rect2", "Rect2i", "Transform2D", "Color", "Array", "Dictionary",
	"String", "StringName", "Variant", "RefCounted", "CanvasItem", "PackedByteArray", "PackedInt32Array", "PackedInt64Array",
	"PackedFloat32Array", "PackedFloat64Array", "PackedVector2Array", "PackedColorArray", "PackedStringArray",
	"Kit", "Hero", "Synth", "PI", "TAU", "INF"]
const WORDS := ["get_tree", "get_node", "get_node_or_null", "get_parent", "get_window", "get_viewport", "get_script", "set_script",
	"call", "callv", "call_deferred", "call_group", "set_deferred", "connect", "emit_signal", "instance_from_id", "get_instance_id",
	"str_to_var", "bytes_to_var", "bytes_to_var_with_objects", "randi", "randf", "randf_range", "randi_range", "randfn", "randomize",
	"rand_from_seed", "shuffle", "pick_random", "add_child", "queue_free", "free", "await", "class_name", "static var", "get_canvas",
	"get_world_2d", "get_owner", "owner", "propagate_call", "create_tween", "tree_exiting", "tree_exited", "signal"]

## Returns the problems found, empty when clean.
static func piece(id: String) -> Array:
	var bad := []
	var base := "res://pieces/%s/" % id
	var files := _files(base)
	if not base + "piece.gd" in files:
		return ["there is no %spiece.gd" % base]
	for path: String in files:
		var ext := path.get_extension().to_lower()
		if path.ends_with("/preview.jpg") and FileAccess.get_file_as_bytes(path).size() <= 600000 or ext in ["md", "uid"]:
			continue
		if ext != "gd":
			bad.append("%s: only .gd, .md and one preview.jpg (600 KB at most) may be in the folder" % path)
			continue
		for problem: String in source(FileAccess.get_file_as_string(path), base):
			bad.append("%s: %s" % [path.trim_prefix(base), problem])
	return bad

static func _files(dir: String) -> Array:
	var out := []
	var d := DirAccess.open(dir)
	if d == null:
		return out
	d.include_hidden = true
	for f in d.get_files():
		out.append(dir + f)
	for f in d.get_directories():
		out.append_array(_files(dir + f + "/"))
	return out

static func source(text: String, base: String) -> Array:
	var bad := []
	var strings := []
	var code := _strip(text, strings)
	for c in code:
		if c.unicode_at(0) > 126:
			bad.append("a character outside plain ASCII in the code: " + c)
			break
	if "@tool" in code or "$" in code or "^\"" in code:
		bad.append("@tool, $ and node paths are not allowed")
	var mine := {}
	for m in _all("\\b(?:const|class|enum)\\s+([A-Z]\\w*)", code):
		mine[m.get_string(1)] = true
	for m in _all("\\benum\\s*\\w*\\s*\\{([^}]*)\\}", code):
		for n in _all("[A-Z]\\w*", m.get_string(1)):
			mine[n.get_string()] = true
	var told := {}
	for m in _all("(?<![\\w.])[A-Z]\\w*", code):
		var name: String = m.get_string()
		if name in NAMES or mine.has(name) or name.begins_with("TYPE_") or told.has(name):
			continue
		told[name] = true
		bad.append("%s is not allowed (a piece has no system, file, network, engine or node access)" % name)
	for w: String in WORDS:
		if not _all("\\b" + w.replace(" ", "\\s+") + "\\b", code).is_empty():
			bad.append("%s is not allowed" % w)
	if not _all("\\.\\s*(set|script|bind|bindv)\\b", code).is_empty():
		bad.append(".set, .script and .bind are not allowed")
	if not _all("\\bseed\\s*\\(", code).is_empty():
		bad.append("seed() is not allowed: use rand_int and rand_float")
	var loads := _all("(?<![.\\w])(?:pre)?load\\b", code).size()
	for m in _all("(?<![.\\w])(?:pre)?load\\s*\\(\\s*\"(\\d+)\"\\s*\\)", code):
		loads -= 1
		var path: String = strings[int(m.get_string(1))]
		if not path.begins_with(base) or ".." in path or path.get_extension() != "gd":
			bad.append("load of %s: only scripts of %s" % [path, base])
	if loads > 0:
		bad.append("load must be written load(\"%sname.gd\")" % base)
	for m in _all("\\bextends\\s+\"(\\d+)\"", code):
		var path: String = strings[int(m.get_string(1))]
		if not (path in ["res://kit/piece.gd", "res://kit/boss.gd"] or path.begins_with(base) and not ".." in path):
			bad.append("extends %s is not allowed" % path)
	return bad

static func _all(pattern: String, text: String) -> Array:
	return RegEx.create_from_string(pattern).search_all(text)

## Takes comments out and replaces every string by its number between quotes.
static func _strip(t: String, strings: Array) -> String:
	var out := PackedStringArray()
	var i := 0
	var n := t.length()
	while i < n:
		var c := t[i]
		if c == "#":
			while i < n and t[i] != "\n":
				i += 1
		elif c == "\"" or c == "'":
			var close := c.repeat(3) if t.substr(i, 3) == c.repeat(3) else c
			var raw := i > 0 and t[i - 1] == "r" and (i < 2 or not (t[i - 2].is_valid_identifier() or t[i - 2].is_valid_int()))
			i += close.length()
			var from := i
			while i < n and t.substr(i, close.length()) != close:
				i += 2 if t[i] == "\\" else 1
			var body := t.substr(from, i - from)
			strings.append("(escape)" if "\\" in body and not raw else body)
			out.append("\"%d\"" % (strings.size() - 1))
			i += close.length()
		else:
			out.append(c)
			i += 1
	return "".join(out)
