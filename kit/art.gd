extends SceneTree
## Tools of the drawing tasks. Use:  bash art.sh inspect|start|check|compare ...   (ART.md explains everything)
const EMPTY := 8            # below this opacity a pixel counts as nothing
const SOFT_EDGE := 4        # a half-transparent pixel may be at most this far from the empty outside, as in the originals
const SOLID := 240          # from here up a pixel is solid: the originals have 250 to 254 all over the body
const DEEP_IN_NEW := 44     # see-through pixels deep in the body, in one frame: the worst sound frame of the originals has 44
const MAX_BYTES := 10000000
const KINDS := ["broken outline", "loose pixel", "light edge", "flicker", "sliding foot", "swapped limb", "jumping limb", "changing face", "changing size", "missing part", "other"]
const FONT := ["111101101101111", "010110010010111", "111001111100111", "111001111001111", "101101111001001",
	"111100111001111", "111100111101111", "111001001001001", "111101111101111", "111101111001111"]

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
		"inspect": _inspect(a[1], a[2])
		"start": _start(a[1], a[2])
		"check": _check(a[1])
		"compare": _compare(a[1], a[2])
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

func number(im: Image, n: int, x: int, y: int, size: int, col: Color) -> void:
	for d in str(n):
		var bits: String = FONT[int(d)]
		for i in 15:
			if bits[i] == "1":
				im.fill_rect(Rect2i(x + (i % 3) * size, y + (i / 3) * size, size, size), col)
		x += 4 * size

# ---------------------------------------------------------------- inspect

func _inspect(who: String, move: String) -> void:
	var j := json("res://art/%s/%s.json" % [who, move])
	var im := picture("res://art/%s/%s.png" % [who, move])
	if im == null or j.is_empty():
		say(false, "there is no art/%s/%s" % [who, move])
		return
	var w := int(j.frame[0])
	var h := int(j.frame[1])
	var n := int(j.count)
	var out := "res://build/art_%s" % who
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var across := maxi(1, 1900 / (w * 2))
	var per := across * 2
	for sheet in ceili(float(n) / per):
		var page := Image.create_empty(across * w * 2, 2 * h * 2, false, Image.FORMAT_RGBA8)
		page.fill(Color("70748a"))
		for i in mini(per, n - sheet * per):
			var k := sheet * per + i
			var one := im.get_region(Rect2i(k * w, 0, w, h))
			one.resize(w * 2, h * 2, Image.INTERPOLATE_NEAREST)
			var at := Vector2i((i % across) * w * 2, (i / across) * h * 2)
			page.blend_rect(one, Rect2i(0, 0, w * 2, h * 2), at)
			page.fill_rect(Rect2i(at.x, at.y + int(j.pivot[1]) * 2, w * 2, 1), Color(1, 1, 1, 0.5))
			number(page, k, at.x + 6, at.y + 6, 5, Color("ffe36b"))
		page.save_png("%s/%s_frames_%02d.png" % [out, move, sheet + 1])
		print("  look  build/art_%s/%s_frames_%02d.png" % [who, move, sheet + 1])
	print("\nSuspicions, for your eyes to confirm. x and y are inside the frame, frames count from 0.")
	var data := im.get_data()
	var full := im.get_width()
	var before := {}
	var masks: Array = []
	for k in n:
		var alone := _loose(data, full, k * w, w, h)
		for b in alone.slice(0, 5):
			print("  frame %d: loose pixels, %d of them, box %s" % [k, b[1], _box(b[0])])
		for b in _light(data, full, k * w, w, h).slice(0, 5):
			print("  frame %d: light edge, %d pixels, box %s" % [k, b[1], _box(b[0])])
		for b in _see_through(data, full, k * w, w, h).slice(0, 5):
			print("  frame %d: see-through inside the body, %d pixels, box %s" % [k, b[1], _box(b[0])])
		var m := _mask(data, full, k * w, w, h)
		masks.append(m)
	var area := []
	var tall := []
	for m: PackedByteArray in masks:
		var first := m.find(1)
		var last := m.rfind(1)
		area.append(m.count(1))
		tall.append(float(last / w - first / w + 1))
	for k in range(1, n - 1):
		var more: float = area[k] / maxf((area[k - 1] + area[k + 1]) / 2.0, 1.0) - 1.0
		var higher: float = tall[k] / maxf((tall[k - 1] + tall[k + 1]) / 2.0, 1.0) - 1.0
		if absf(more) > 0.12 and absf(higher) > 0.05 and more * higher > 0.0:
			print("  frame %d: the whole body changes size? %+d %% of area, %+d %% of height against its neighbours" % [k, roundi(more * 100), roundi(higher * 100)])
	for k in n - 1:
		var both := 0
		var any := 0
		for i in range(0, masks[k].size(), 3):
			var p: int = masks[k][i]
			var q: int = masks[k + 1][i]
			both += p & q
			any += p | q
		if any > 0 and float(both) / any < 0.6:
			print("  frames %d to %d: a big jump, only %d %% of the figure stays in place" % [k, k + 1, 100 * both / any])
	complete = true

func _box(r: Rect2i) -> Array:
	return [r.position.x, r.position.y, r.size.x, r.size.y]

func _mask(d: PackedByteArray, full: int, x0: int, w: int, h: int) -> PackedByteArray:
	var m := PackedByteArray()
	m.resize(w * h)
	for y in h:
		var p := (y * full + x0) * 4 + 3
		for x in w:
			if d[p] > 127:
				m[y * w + x] = 1
			p += 4
	return m

## Groups touching pixels (8 neighbours). Returns [[box, size], ...] in reading order.
func _groups(m: PackedByteArray, w: int, h: int) -> Array:
	var seen := PackedByteArray()
	seen.resize(m.size())
	var out := []
	for start in m.size():
		if m[start] == 0 or seen[start] == 1:
			continue
		var stack := PackedInt32Array([start])
		seen[start] = 1
		var size := 0
		var lo := Vector2i(w, h)
		var hi := Vector2i.ZERO
		while not stack.is_empty():
			var i := stack[stack.size() - 1]
			stack.remove_at(stack.size() - 1)
			size += 1
			var x := i % w
			var y := i / w
			lo = lo.min(Vector2i(x, y))
			hi = hi.max(Vector2i(x, y))
			for yy in range(maxi(y - 1, 0), mini(y + 2, h)):
				for xx in range(maxi(x - 1, 0), mini(x + 2, w)):
					var q := yy * w + xx
					if m[q] == 1 and seen[q] == 0:
						seen[q] = 1
						stack.append(q)
		out.append([Rect2i(lo, hi - lo + Vector2i.ONE), size])
	return out

func _loose(d: PackedByteArray, full: int, x0: int, w: int, h: int) -> Array:
	var g := _groups(_mask(d, full, x0, w, h), w, h)
	return g.filter(func(b): return b[1] < 60) if g.size() > 1 else []

## Bright pixels that touch the outside: what is left of a cut-out background.
func _light(d: PackedByteArray, full: int, x0: int, w: int, h: int) -> Array:
	var m := PackedByteArray()
	m.resize(w * h)
	for y in range(1, h - 1):
		for x in range(1, w - 1):
			var p := (y * full + x0 + x) * 4
			if d[p + 3] < 100 or d[p] * 3 + d[p + 1] * 6 + d[p + 2] < 1500:
				continue
			if d[p - 1] < 100 or d[p + 7] < 100 or d[p - full * 4 + 3] < 100 or d[p + full * 4 + 3] < 100:
				m[y * w + x] = 1
	return _groups(m, w, h).filter(func(b): return b[1] >= 2)

## Half-transparent pixels deep in the body: something was erased there.
func _see_through(d: PackedByteArray, full: int, x0: int, w: int, h: int) -> Array:
	var m := PackedByteArray()
	m.resize(w * h)
	for y in h:
		for x in w:
			var v := d[(y * full + x0 + x) * 4 + 3]
			if v >= EMPTY and v < SOLID and not _near_empty(d, full, h, x0, w, x, y):
				m[y * w + x] = 1
	return _groups(m, w, h).filter(func(b): return b[1] >= 6)

# ---------------------------------------------------------------- start

func _start(who: String, move: String) -> void:
	var from := "res://art/%s/%s" % [who, move]
	var to := "res://pieces/art_%s/%s" % [who, move]
	var j := json(from + ".json")
	if j.is_empty() or FileAccess.file_exists(to + ".png"):
		say(false, "%s %s" % [to if not j.is_empty() else from, "is already there" if not j.is_empty() else "does not exist"])
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(to.get_base_dir()))
	DirAccess.copy_absolute(from + ".png", to + ".png")
	var f := FileAccess.open(to + ".json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"character": who, "move": move, "defects": [], "added": [], "play": j.play}, "", false) + "\n")
	f.close()
	print("  work on pieces/art_%s/%s.png and list what you fix in %s.json" % [who, move, move])
	complete = true

# ---------------------------------------------------------------- check

func _check(id: String) -> void:
	print("check %s" % id)
	var dir := "res://pieces/%s/" % id
	var files := DirAccess.get_files_at(dir)
	var strange := []
	for f in files:
		if not f.get_extension() in ["png", "json"]:
			strange.append(f)
		elif FileAccess.get_file_as_bytes(dir + f).size() > MAX_BYTES:
			strange.append(f + " (over 10 MB)")
	say(files.size() > 0 and strange.is_empty() and DirAccess.get_directories_at(dir).is_empty(), "only .png and .json, none over 10 MB%s" % ("" if strange.is_empty() else ": not " + ", ".join(strange)))
	var sums := json("res://art/manifest.json")
	var moves := 0
	for f in files:
		if f.get_extension() == "json":
			moves += 1
			_check_move(dir, f.get_basename(), sums)
		elif f.get_extension() == "png" and not files.has(f.get_basename() + ".json"):
			say(false, f + " has no .json")
	say(moves > 0, "%d moves delivered" % moves)
	complete = true

func _original_is_whole(path: String, sums: Dictionary) -> bool:
	return sums.get(path, "") == FileAccess.get_sha256("res://art/" + path)

func _check_move(dir: String, move: String, sums: Dictionary) -> void:
	var mine := json(dir + move + ".json")
	var who: String = mine.get("character", "")
	if not who.is_valid_identifier() or mine.get("move", "") != move:
		say(false, "%s.json: \"character\" and \"move\" must name the original" % move)
		return
	var base := "%s/%s" % [who, move]
	var j := json("res://art/" + base + ".json")
	if j.is_empty() or not (_original_is_whole(base + ".png", sums) and _original_is_whole(base + ".json", sums) and _original_is_whole(who + "/palette.json", sums)):
		say(false, "%s: the original in art/ is missing or was changed; it must never be touched" % move)
		return
	var old := picture("res://art/" + base + ".png")
	var new := picture(dir + move + ".png")
	var w := int(j.frame[0])
	var h := int(j.frame[1])
	var n := int(j.count)
	var added: Array = mine.get("added", [])
	var total := n + added.size()
	if new == null or new.get_width() != w * total or new.get_height() != h:
		say(false, "%s: the strip must be %d x %d: %d frames of %d x %d, new ones at the end" % [move, w * total, h, total, w, h])
		return
	# the boxes where change is allowed
	var boxes := {}
	var kinds := {}
	for d in mine.get("defects", []):
		var ok: bool = d is Dictionary and d.get("kind", "") in KINDS and d.get("box") is Array and d.box.size() == 4 and d.get("what", "") != "" and int(d.get("frame", -1)) in range(n)
		if not ok:
			say(false, "%s: a defect needs frame (0 to %d), kind (one of: %s), box [x, y, w, h] and what: %s" % [move, n - 1, ", ".join(KINDS), d])
			return
		boxes.get_or_add(int(d.frame), []).append(Rect2i(int(d.box[0]), int(d.box[1]), int(d.box[2]), int(d.box[3])))
		kinds[d.kind] = kinds.get(d.kind, 0) + 1
	for a in added:
		if not (a is Dictionary and a.get("between") is Array and a.between.size() == 2 and a.get("why", "") != ""):
			say(false, "%s: each entry of \"added\" needs between [a, b] and why" % move)
			return
	var a := old.get_data()
	var b := new.get_data()
	var colours := {}
	var palette := json("res://art/%s/palette.json" % who)
	var near: bool = palette.tolerance > 0   # painted in thousands of colours: a colour may be one step of 8 away from an original
	for c in palette.colors:
		colours[c.hex_to_int()] = true
	if near:
		_steps(a, colours)
	elif j.colors == "own":   # this strip never was reduced to the palette
		for p in range(0, a.size(), 4):
			if a[p + 3] > 0:
				colours[a[p] << 16 | a[p + 1] << 8 | a[p + 2]] = true
	var outside := 0
	var wrong_colour := 0
	var odd := ""
	var half := 0
	var deep := {}
	var changed := 0
	var body := 0
	var first := ""
	var touched := {}
	for k in total:
		for y in h:
			var pa := (y * w * n + k * w) * 4
			var pb := (y * w * total + k * w) * 4
			if k < n and a.slice(pa, pa + w * 4) == b.slice(pb, pb + w * 4):
				continue
			for x in w:
				var q := pb + x * 4
				var o := pa + x * 4
				if k < n:
					if a[o + 3] < EMPTY and b[q + 3] < EMPTY or b.decode_u32(q) == a.decode_u32(o):
						continue
					changed += 1
					touched[k] = true
					var inside := false
					for box: Rect2i in boxes.get(k, []):
						inside = inside or box.has_point(Vector2i(x, y))
					if not inside:
						outside += 1
						if first == "":
							first = ", first at frame %d (%d, %d)" % [k, x, y]
				if b[q + 3] == 0:
					continue
				if (not near or b[q + 3] > 127) and not colours.has((b[q] >> 3) << 10 | (b[q + 1] >> 3) << 5 | b[q + 2] >> 3 if near else b[q] << 16 | b[q + 1] << 8 | b[q + 2]):
					wrong_colour += 1
					if odd == "":
						odd = ", first at frame %d (%d, %d)" % [k, x, y]
				if b[q + 3] < SOLID and not _near_empty(b, w * total, h, k * w, w, x, y):
					if k < n:
						half += 1
					else:
						deep[k] = deep.get(k, 0) + 1
	for p in range(3, a.size(), 4):
		body += int(a[p] > 127)
	say(outside == 0, "%s: nothing changed outside the listed defects%s" % [move, "" if outside == 0 else " (%d pixels%s)" % [outside, first]])
	say(wrong_colour == 0, "%s: only colours of the original%s" % [move, "" if wrong_colour == 0 else " (%d pixels are not%s)" % [wrong_colour, odd]])
	for k in deep:
		if deep[k] > DEEP_IN_NEW:
			half += deep[k]
	say(half == 0, "%s: half-transparent pixels only on the edge, %d px deep at most%s" % [move, SOFT_EDGE, "" if half == 0 else " (%d are not)" % half])
	# the feet stay on the ground line of the original strip
	var low := 0
	var high := h
	for k in n:
		var r := _lowest(a, w * n, k * w, w, h)
		low = maxi(low, r)
		high = mini(high, r)
	var floating := []
	for k in total:
		if k >= n or touched.has(k):
			var r := _lowest(b, w * total, k * w, w, h)
			if r > low + 1 or r < high - 1:
				floating.append(k)
	say(floating.is_empty(), "%s: the feet end where the original feet end%s" % [move, "" if floating.is_empty() else ": not in frames %s" % [floating]])
	_check_play(move, mine.get("play", []), j, total)
	print("          %d defects %s, %d new frames, %.2f %% of the drawing changed in %d frames" % [mine.get("defects", []).size(), kinds, added.size(), 100.0 * changed / maxi(body, 1), touched.size()])
	if changed == 0 and added.is_empty():
		say(false, "%s: nothing was changed; take it out of the folder" % move)

## The colours of a strip in steps of 8, each with its neighbours one step away.
func _steps(d: PackedByteArray, into: Dictionary) -> void:
	var own := {}
	for p in range(0, d.size(), 4):
		if d[p + 3] >= SOLID:   # the faint edge still has the green of the old background
			own[(d[p] >> 3) << 10 | (d[p + 1] >> 3) << 5 | d[p + 2] >> 3] = true
	for c: int in own:
		for r in range(maxi((c >> 10) - 1, 0), mini((c >> 10) + 2, 32)):
			for g in range(maxi((c >> 5 & 31) - 1, 0), mini((c >> 5 & 31) + 2, 32)):
				for bl in range(maxi((c & 31) - 1, 0), mini((c & 31) + 2, 32)):
					into[r << 10 | g << 5 | bl] = true

func _near_empty(d: PackedByteArray, full: int, h: int, x0: int, w: int, x: int, y: int) -> bool:
	if x < SOFT_EDGE or y < SOFT_EDGE or x >= w - SOFT_EDGE or y >= h - SOFT_EDGE:
		return true
	for yy in range(y - SOFT_EDGE, y + SOFT_EDGE + 1):
		var p := (yy * full + x0 + x - SOFT_EDGE) * 4 + 3
		for i in SOFT_EDGE * 2 + 1:
			if d[p] < EMPTY:
				return true
			p += 4
	return false

func _lowest(d: PackedByteArray, full: int, x0: int, w: int, h: int) -> int:
	for y in range(h - 1, -1, -1):
		var p := (y * full + x0) * 4 + 3
		for x in w:
			if d[p] > 127:
				return y
			p += 4
	return 0

## The order and the times are a suggestion, but the blow must land on the same tick and the move must last the same.
func _check_play(move: String, play: Array, j: Dictionary, total: int) -> void:
	var sum := 0
	var contact := -1
	for p in play:
		if not (p is Array and p.size() == 2 and p[0] >= 0 and p[0] < total and p[1] >= 0):
			say(false, "%s: play is a list of [frame, ticks]" % move)
			return
		if contact < 0 and j.has("contact_frames") and p[0] in j.contact_frames:
			contact = sum
		sum += int(p[1])
	var was := 0
	var was_contact := -1
	for p in j.play:
		if was_contact < 0 and j.has("contact_frames") and p[0] in j.contact_frames:
			was_contact = was
		was += int(p[1])
	say(not play.is_empty() and (j.ticks_are != "game" or sum == was and contact == was_contact), "%s: %d ticks%s" % [move, sum, ", the blow lands on tick %d" % contact if contact >= 0 else ""] + ("" if j.ticks_are != "game" or sum == was and contact == was_contact else " (the original: %d, %d)" % [was, was_contact]))

# ---------------------------------------------------------------- compare: before on the left, after on the right

func _compare(id: String, move: String) -> void:
	var mine := json("res://pieces/%s/%s.json" % [id, move])
	var who: String = mine.get("character", "")
	var j := json("res://art/%s/%s.json" % [who, move])
	var old := picture("res://art/%s/%s.png" % [who, move])
	var new := picture("res://pieces/%s/%s.png" % [id, move])
	if old == null or new == null:
		say(false, "no such move: %s %s" % [id, move])
		return
	var w := int(j.frame[0])
	var h := int(j.frame[1])
	var out := "res://build/%s/%s_steps" % [id, move]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	for f in DirAccess.get_files_at(out):
		DirAccess.remove_absolute(out + "/" + f)
	var a := _timeline(j.play)
	var b := _timeline(mine.play)
	var list := ""
	var ticks := maxi(a.size(), b.size())
	var last := ""
	var run := 0
	var steps := []
	for t in ticks:
		var pair := "%03d_%03d.png" % [a[mini(t, a.size() - 1)], b[mini(t, b.size() - 1)]]
		if not FileAccess.file_exists(out + "/" + pair):
			var page := Image.create_empty((w * 4 + 20) / 2 * 2, h * 2 / 2 * 2, false, Image.FORMAT_RGBA8)
			page.fill(Color("70748a"))
			for side in 2:
				var k: int = a[mini(t, a.size() - 1)] if side == 0 else b[mini(t, b.size() - 1)]
				var one := (old if side == 0 else new).get_region(Rect2i(k * w, 0, w, h))
				one.resize(w * 2, h * 2, Image.INTERPOLATE_NEAREST)
				page.blend_rect(one, Rect2i(0, 0, w * 2, h * 2), Vector2i(side * (w * 2 + 20), 0))
				number(page, k, side * (w * 2 + 20) + 8, 8, 4, Color("ffe36b"))
			page.fill_rect(Rect2i(w * 2, 0, 20, h * 2), Color("1b1020"))
			page.save_png(out + "/" + pair)
		if pair == last:
			run += 1
		else:
			if last != "":
				steps.append([last, run])
			last = pair
			run = 1
	steps.append([last, run])
	for slow in [1, 1, 1, 6, 6]:   # three times at the speed of the game, twice six times slower
		for s in steps:
			list += "file '%s_steps/%s'\nduration %.5f\n" % [move, s[0], s[1] * slow / 60.0]
	list += "file '%s_steps/%s'\n" % [move, last]
	var f := FileAccess.open("res://build/%s/%s.txt" % [id, move], FileAccess.WRITE)
	f.store_string(list)
	f.close()
	complete = true

func _timeline(play: Array) -> Array:
	var out := []
	for p in play:
		for i in int(p[1]):
			out.append(int(p[0]))
	return out
