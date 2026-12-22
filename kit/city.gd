extends SceneTree
## Tools of the city tasks. Use:  bash city.sh inspect|start|check|compare ...   (CITY.md explains everything)
const W := 2172
const H := 724
const SHOWN := 2156        # the game covers the last 16 px of a panel with the next one: column 2155 touches column 0
const BORDER := 6.0        # a seam may be at most this much rougher than today, mean of the channels of 256
const MAX_BYTES := 8000000
const KINDS := ["seam", "faded double", "mirrored copy", "crooked line", "repeated thing", "fake letters", "floating thing", "broken outline", "wrong light", "loose pixel", "other"]
const CITIES := ["fortaleza", "salvador", "rio", "santos", "porto_alegre", "curitiba"]

class Errors extends Logger:
	var list: Array = []
	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _notify: bool, type: int, _traces: Array) -> void:
		if type != ERROR_TYPE_WARNING:
			list.append("%s:%d %s" % [file, line, rationale if rationale != "" else code])

var errors := Errors.new()
var problems := 0
var complete := false

func _initialize() -> void:
	OS.add_logger(errors)
	var a := OS.get_cmdline_user_args()
	match a[0] if a.size() > 0 else "":
		"inspect": _inspect(a[1])
		"start": _start(a[1], int(a[2]))
		"check": _check(a[1])
		"compare": _compare(a[1])
	for e in errors.list.slice(0, 6):
		say(false, e)
	if not complete and problems == 0:
		say(false, "it stopped before the end")
	if a.size() > 0 and a[0] == "check":
		print("\n%s: %s" % [a[1], "GREEN" if problems == 0 else "RED, %d to fix" % problems])
	OS.remove_logger(errors)
	quit(0 if problems == 0 else 1)

func say(ok: bool, words: String) -> bool:
	print(("  ok    " if ok else "  FAIL  ") + words)
	if not ok:
		problems += 1
	return ok

func json(path: String) -> Dictionary:
	var v = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	return v if v is Dictionary else {}

func picture(path: String) -> Image:
	if not FileAccess.file_exists(path):
		return null
	var im := Image.new()
	if im.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
		return null
	im.convert(Image.FORMAT_RGBA8)
	return im

func out_dir(name: String) -> String:
	var d := "res://build/" + name
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))
	return d

func frame(im: Image, b: Array, col: Color) -> void:
	var r := Rect2i(b[0], b[1], b[2], b[3])
	for e in [Rect2i(r.position, Vector2i(r.size.x, 3)), Rect2i(r.position.x, r.end.y - 3, r.size.x, 3), Rect2i(r.position, Vector2i(3, r.size.y)), Rect2i(r.end.x - 3, r.position.y, 3, r.size.y)]:
		im.fill_rect(e, col)

func _inspect(city: String) -> void:
	var j := json("res://cities/%s.json" % city)
	if j.is_empty():
		say(false, "no such city: " + city)
		return
	var d := out_dir("city_" + city)
	var p := []
	for n in [1, 2, 3]:
		p.append(picture("res://cities/%s_%d.png" % [city, n]))
	for n in 3:
		for part in 3:   # three pieces that overlap, big enough to see single pixels
			var one: Image = p[n].get_region(Rect2i(part * 686, 0, 800, H))
			one.resize(1600, H * 2, Image.INTERPOLATE_NEAREST)
			one.save_png("%s/%d_%s.png" % [d, n + 1, "abc"[part]])
		var map: Image = p[n].duplicate()
		for b in j.keep[str(n + 1)]:
			frame(map, b, Color.RED)
		map.save_png("%s/%d_keep.png" % [d, n + 1])
	for n in 2:
		_seam(p[n], p[n + 1]).save_png("%s/seam_%d_%d.png" % [d, n + 1, n + 2])
		print("  seam %d-%d: %.1f of 256 between the two sides; %.1f is usual between neighbours in these panels" % [n + 1, n + 2, _jump(p[n], p[n + 1]), _usual(p[n])])
	print("  build/city_%s/: 1_a, 1_b, 1_c ... each panel in three pieces, twice the size; seam_1_2 and seam_2_3 as the game joins them; 1_keep ... the animated places in red" % city)
	complete = true

func _seam(a: Image, b: Image) -> Image:
	var s := Image.create_empty(800, H, false, Image.FORMAT_RGBA8)
	s.blit_rect(a, Rect2i(SHOWN - 400, 0, 400, H), Vector2i.ZERO)
	s.blit_rect(b, Rect2i(0, 0, 400, H), Vector2i(400, 0))
	s.resize(1600, H * 2, Image.INTERPOLATE_NEAREST)
	return s

func _between(a: Image, xa: int, b: Image, xb: int) -> float:
	var sum := 0.0
	for y in H:
		var p := a.get_pixel(xa, y)
		var q := b.get_pixel(xb, y)
		sum += absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b)
	return sum * 255.0 / 3.0 / H

func _jump(a: Image, b: Image) -> float:
	return _between(a, SHOWN - 1, b, 0)

func _usual(a: Image) -> float:
	var sum := 0.0
	for x in range(100, 2100, 50):
		sum += _between(a, x, a, x + 1)
	return sum / 40.0

func _start(city: String, n: int) -> void:
	var from := "res://cities/%s_%d.png" % [city, n]
	var to := "res://pieces/city_%s/%d" % [city, n]
	if not FileAccess.file_exists(from) or FileAccess.file_exists(to + ".png"):
		say(false, "no such panel, or you already started it: %s %d" % [city, n])
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(to.get_base_dir()))
	DirAccess.copy_absolute(from, to + ".png")
	var f := FileAccess.open(to + ".json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"city": city, "panel": n, "defects": []}) + "\n")
	f.close()
	print("  pieces/city_%s/%d.png and .json: repair the picture and list each repair" % [city, n])
	complete = true

func _check(id: String) -> void:
	var dir := "res://pieces/" + id
	var sums := json("res://cities/manifest.json")
	var files := DirAccess.get_files_at(dir)
	if files.is_empty() or DirAccess.get_directories_at(dir).size() > 0:
		say(false, "pieces/%s: put 1.png, 1.json and so on there, and no folders" % id)
		return
	for path in sums:
		if FileAccess.get_sha256("res://cities/" + path) != sums[path]:
			say(false, "cities/%s was changed: put the original back" % path)
	var city := ""
	for f in files:
		if not f.get_basename() in ["1", "2", "3"] or not f.get_extension() in ["png", "json"]:
			say(false, f + ": only 1, 2, 3 with .png and .json go here")
		elif FileAccess.get_file_as_bytes(dir + "/" + f).size() > MAX_BYTES:
			say(false, f + ": over 8 MB")
		elif not FileAccess.file_exists("%s/%s.json" % [dir, f.get_basename()]) or not FileAccess.file_exists("%s/%s.png" % [dir, f.get_basename()]):
			say(false, f + ": the .png and the .json go together")
		elif f.get_extension() == "json":
			var c := str(json(dir + "/" + f).get("city", ""))
			if not c in CITIES or (city != "" and c != city) or not id in ["_example_city", "city_" + c]:
				say(false, f + ": \"city\" does not match the folder")
			city = c
	if problems > 0:
		return
	var keep: Dictionary = json("res://cities/%s.json" % city).keep
	var old := []
	var new := []
	for n in [1, 2, 3]:
		old.append(picture("res://cities/%s_%d.png" % [city, n]))
		var mine := "%s/%d.png" % [dir, n]
		new.append(picture(mine) if FileAccess.file_exists(mine) else old[-1])
		if FileAccess.file_exists(mine):
			print("\npanel %d" % n)
			_check_panel(json("%s/%d.json" % [dir, n]), n, old[-1], new[-1], keep[str(n)])
	if problems == 0:
		print("\nseams")
		for n in 2:
			var was := _jump(old[n], old[n + 1])
			var now := _jump(new[n], new[n + 1])
			say(now <= maxf(was, _usual(old[n])) + BORDER, "%d-%d: %.1f of 256 between the two sides (today %.1f)" % [n + 1, n + 2, now, was])
	complete = true

func _check_panel(j: Dictionary, n: int, old: Image, new: Image, keep: Array) -> void:
	if j.get("panel") != n:
		say(false, "\"panel\" must be %d" % n)
		return
	if not say(new != null and new.get_size() == Vector2i(W, H), "the picture is %d x %d" % [W, H]):
		return
	var boxes := []
	for d in j.get("defects", []):
		var good: bool = d is Dictionary and d.get("kind") in KINDS and str(d.get("what", "")).length() >= 10 and d.get("box") is Array and d.box.size() == 4
		if not say(good, "%s, %s: %s" % [d.get("kind", "?"), str(d.get("box", "no box")), d.get("what", "")] if d is Dictionary else "a defect is {kind, box, what}"):
			return
		boxes.append(Rect2i(d.box[0], d.box[1], d.box[2], d.box[3]))
	if boxes.is_empty():
		say(false, "\"defects\" is empty: list what you repaired")
		return
	var a := old.get_data()
	var b := new.get_data()
	var allowed := PackedByteArray()
	allowed.resize(W * H)
	for r in boxes:
		r = r.intersection(Rect2i(0, 0, W, H))
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				allowed[y * W + x] = 1
	for k in keep:
		for y in range(maxi(k[1], 0), mini(k[1] + k[3], H)):
			for x in range(maxi(k[0], 0), mini(k[0] + k[2], W)):
				allowed[y * W + x] = 2
	var changed := 0
	var outside := 0
	var animated := 0
	var holes := 0
	var first := ""
	for i in W * H:
		if b[i * 4 + 3] != 255:
			holes += 1
		if a[i * 4] == b[i * 4] and a[i * 4 + 1] == b[i * 4 + 1] and a[i * 4 + 2] == b[i * 4 + 2]:
			continue
		changed += 1
		if allowed[i] != 1:
			if allowed[i] == 2:
				animated += 1
			else:
				outside += 1
			if first == "":
				first = ", first at [%d, %d]" % [i % W, i / W]
	say(changed > 0, "%.2f %% of the picture changed" % (100.0 * changed / (W * H)))
	say(outside == 0, "nothing changed outside the boxes" if outside == 0 else "%d px changed outside the boxes%s" % [outside, first])
	say(animated == 0, "the animated places are as they were" if animated == 0 else "%d px changed inside an animated place%s: see the red boxes of inspect" % [animated, first])
	say(holes == 0, "no transparent pixel")

func _compare(id: String) -> void:
	var d := out_dir(id)
	var city := ""
	var new := []
	var old := []
	for n in [1, 2, 3]:
		city = str(json("res://pieces/%s/%d.json" % [id, n]).get("city", city))
	for n in [1, 2, 3]:
		old.append(picture("res://cities/%s_%d.png" % [city, n]))
		var mine := picture("res://pieces/%s/%d.png" % [id, n])
		new.append(mine if mine != null else old[-1])
		if mine == null or old[-1] == null:
			continue
		var k := 0
		for f in json("res://pieces/%s/%d.json" % [id, n]).defects:
			var r := Rect2i(f.box[0], f.box[1], f.box[2], f.box[3]).grow(40).intersection(Rect2i(0, 0, W, H))
			var page := Image.create_empty(r.size.x, r.size.y * 2 + 8, false, Image.FORMAT_RGBA8)
			page.blit_rect(old[-1], r, Vector2i.ZERO)
			page.blit_rect(mine, r, Vector2i(0, r.size.y + 8))
			if r.size.x <= 700:
				page.resize(page.get_width() * 2, page.get_height() * 2, Image.INTERPOLATE_NEAREST)
			k += 1
			page.save_png("%s/%d_repair_%d.png" % [d, n, k])
	if old[0] == null:
		say(false, "nothing to compare in pieces/" + id)
		return
	for n in 2:
		var s := Image.create_empty(1600, H * 4 + 8, false, Image.FORMAT_RGBA8)
		s.blit_rect(_seam(old[n], old[n + 1]), Rect2i(0, 0, 1600, H * 2), Vector2i.ZERO)
		s.blit_rect(_seam(new[n], new[n + 1]), Rect2i(0, 0, 1600, H * 2), Vector2i(0, H * 2 + 8))
		s.save_png("%s/seam_%d_%d.png" % [d, n + 1, n + 2])
	var street := Image.create_empty(SHOWN * 2 + W, H * 2 + 8, false, Image.FORMAT_RGBA8)
	for n in 3:
		street.blit_rect(old[n], Rect2i(0, 0, W, H), Vector2i(n * SHOWN, 0))
		street.blit_rect(new[n], Rect2i(0, 0, W, H), Vector2i(n * SHOWN, H + 8))
	street.resize(street.get_width() / 2, street.get_height() / 2, Image.INTERPOLATE_BILINEAR)
	street.save_png(d + "/street.png")
	print("  build/%s/: each repair, the seams and the whole street, before above and after below" % id)
	complete = true
