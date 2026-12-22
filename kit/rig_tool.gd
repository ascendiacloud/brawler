extends SceneTree
## Tools of the animation tasks. Use:  bash rig.sh inspect|start|check|compare ...   (RIG.md explains everything)
## Units of the rig: 4 are 1 px of the game. The limits below were measured on the nine originals.
const Rig := preload("res://kit/rig.gd")
const CONTACT := 4.0     # the point that hits: at most 1 px of the game away, the width of the ink line round the figure
const EDGE := 4.0        # first and last pose: the same 1 px
const SEAM := 0.05       # a loop closes; the originals are within 0.003
const LOW := 2.0         # a toe this close to its floor height is on the floor
const SLIDE := 1.0       # a toe on the floor moves at most this much per frame; the sound frames of the originals stay under 0.1
const MAX_BYTES := 2000000
const JOINTS := ["hip", "chest", "head", "upperarm_l", "forearm_l", "hand_l", "fist_l", "upperarm_r", "forearm_r", "hand_r", "fist_r",
	"thigh_l", "shin_l", "foot_l", "toe_l", "thigh_r", "shin_r", "foot_r", "toe_r"]
const ENDS := ["head", "accessory", "tail"]   # these turn with nothing after them, so the far end is watched too
const TURNS := ["hip", "chest", "head", "upperarm_r", "forearm_r", "upperarm_l", "forearm_l"]
const CAST := ["valet", "courier", "ice_cream", "bouncer", "grill", "bodybuilder", "granny", "docker", "skater"]

class Errors extends Logger:
	var list: Array = []
	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _notify: bool, type: int, _traces: Array) -> void:
		if type != ERROR_TYPE_WARNING:
			list.append("%s:%d %s" % [file, line, rationale if rationale != "" else code])

class Page extends Node2D:
	var jobs := []       # [rig, move, frame, Transform2D, label]
	var floors := []     # [y, x0, x1, first mark, distance between marks]
	var trails := []     # [points, colour]
	var bones := false
	func _draw() -> void:
		draw_rect(Rect2(0, 0, 8000, 8000), Color("70748a"))
		for f in floors:
			draw_line(Vector2(f[1], f[0]), Vector2(f[2], f[0]), Color("1b1020"), 2.0)
			var x: float = f[1] + fposmod(f[3], f[4])
			while x < f[2]:
				draw_line(Vector2(x, f[0]), Vector2(x - 6, f[0] + 14), Color("1b1020"), 2.0)
				x += f[4]
		for j in jobs:
			j[0].draw(get_canvas_item(), j[1], j[2], j[3])
			draw_string(ThemeDB.fallback_font, j[5] + Vector2(8, 24), j[4], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("ffe36b"))
		for t in trails:
			for i in t[0].size():
				if i > 0:
					draw_line(t[0][i - 1], t[0][i], t[1], 1.5)
				draw_circle(t[0][i], 3.0, t[1])

var errors := Errors.new()
var problems := 0
var complete := false

func _initialize() -> void:
	OS.add_logger(errors)
	var a := OS.get_cmdline_user_args()
	match a[0] if a.size() > 0 else "":
		"inspect": await _inspect(a[1], a[2])
		"start": _start(a[1], a[2])
		"check": _check(a[1])
		"compare": await _compare(a[1], a[2])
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

func rig(who: String, drawn := false):
	var r = Rig.open("res://rig/%s.json" % who, "res://rig/%s.png" % who if drawn else "")
	if r.error != "":
		say(false, r.error)
		return null
	return r

## The delivery as a rig: the original with the bones of one move exchanged.
func mine(id: String, move: String, drawn := false):
	var j := json("res://pieces/%s/%s.json" % [id, move])
	var r = rig(str(j.get("character", "")), drawn) if str(j.get("character", "")) in CAST else null
	if r != null and r.data.moves.has(move):
		r.data.moves[move].bones = j.bones
	return r

# ---------------------------------------------------------------- measuring

## Everything the tools want to know about a move. `last` = also the frame that closes a loop.
func measure(r, move: String) -> Dictionary:
	var n: int = r.count(move)
	var loop: bool = move in r.data.loops
	var travel := 0.0
	if move in ["walk", "walk_back"]:
		travel = r.data.walk_px / r.data.scale / n * (1.0 if move == "walk" else -1.0)
	var guard: Array = r.pose("guard", 0)
	var out := {"far": [], "poses": [], "at": [], "turn": {}, "step": 0.0, "step_at": "", "snap": 0.0, "snap_at": "", "slides": 0, "worst_slide": 0.0, "low": 0.0, "on_floor": {"l": 0, "r": 0}, "travel": travel}
	for k in n + (1 if loop else 0):
		var p: Array = r.pose(move, k)
		out.poses.append(p)
		var row := {}
		for b in JOINTS:
			row[b] = r.point(p, b)
		for b in ENDS:
			if r.names.has(b):
				row["end of " + b] = p[r.names[b]] * Vector2(60, 0)
		if r.data.hits.heavy.point == "tip" and move in ["heavy", "guard", "punch", "rush"]:
			out.far.append(r.point(p, "tip"))
		out.at.append(row)
	for b in TURNS:
		var list := []
		for p in out.poses:
			var d: float = r.world(p, b)
			list.append(d if list.is_empty() else list[-1] + wrapf(d - list[-1], -180.0, 180.0))
		out.turn[b] = list
	for k in range(1, out.at.size()):
		for b in out.at[k]:
			var v: Vector2 = out.at[k][b] - out.at[k - 1][b]
			if v.length() > out.step:
				out.step = v.length()
				out.step_at = "%s, frame %d to %d" % [b, k - 1, k]
			if k > 1 or loop:
				var before: Vector2 = (out.at[k - 1][b] - out.at[k - 2][b]) if k > 1 else (out.at[n][b] - out.at[n - 1][b])
				if (v - before).length() > out.snap:
					out.snap = (v - before).length()
					out.snap_at = "%s, frame %d" % [b, k - 1]
	for side in ["l", "r"]:
		var home: float = r.point(guard, "toe_" + side).y
		for k in out.at.size():
			var toe: Vector2 = out.at[k]["toe_" + side]
			out.low = minf(out.low, minf(toe.y - home, out.at[k]["foot_" + side].y - r.point(guard, "foot_" + side).y))
			if toe.y > home + LOW:
				continue
			if k < n:
				out.on_floor[side] += 1
			if k > 0 and out.at[k - 1]["toe_" + side].y <= home + LOW:
				var moved: float = absf(toe.x - out.at[k - 1]["toe_" + side].x + travel)
				out.worst_slide = maxf(out.worst_slide, moved)
				if moved > SLIDE:
					out.slides += 1
	return out

## The frame of the fastest turn of a part, and how much it turns in all.
func swing(list: Array) -> Array:
	var best := 0
	var most := 0.0
	for k in range(1, list.size()):
		if absf(list[k] - list[k - 1]) > most:
			most = absf(list[k] - list[k - 1])
			best = k
	return [best, list.max() - list.min(), most]

## The point that hits, at a frame of contact: a fist is the one more to the front.
func tip(r, move: String, p: Array) -> Vector2:
	var bone: String = r.data.hits[move].point
	if bone != "fist":
		return r.point(p, bone)
	var a: Vector2 = r.point(p, "fist_l")
	var b: Vector2 = r.point(p, "fist_r")
	return a if a.x > b.x else b

func likeness(a: Dictionary, b: Dictionary) -> float:   # mean difference of the turns of two walks, in degrees, each round its own middle
	var sum := 0.0
	var n := 0
	for part in TURNS:
		var ma := 0.0
		var mb := 0.0
		for k in 40:
			ma += a.turn[part][k] / 40.0
			mb += b.turn[part][k] / 40.0
		for k in 40:
			sum += absf(a.turn[part][k] - ma - b.turn[part][k] + mb)
			n += 1
	return sum / n

func tell(r, move: String, m: Dictionary) -> void:
	print("  fastest joint: %.0f units in one frame (%s). Sharpest change of speed: %.0f (%s)" % [m.step, m.step_at, m.snap, m.snap_at])
	print("  part          turns in all    fastest at frame   degrees in that frame")
	for b in TURNS:
		var s := swing(m.turn[b])
		print("  %-12s %8.1f %16d %18.1f" % [b, s[1], s[0], s[2]])
	print("  toes on the floor: left %d, right %d of %d frames; frames that slide: %d (worst %.1f units)" % [m.on_floor.l, m.on_floor.r, r.count(move), m.slides, m.worst_slide])
	if r.data.hits.has(move):
		var h: Dictionary = r.data.hits[move]
		var before := INF
		for k in int(h.frames[0]):
			before = minf(before, tip(r, move, m.poses[k]).x)
		print("  hits in frames %d to %d with: %s. It goes back to x %.0f before, and reaches x %.0f" % [h.frames[0], h.frames[1], h.point, before, tip(r, move, m.poses[int(h.frames[0]) + 2]).x])
	if move == "walk":
		var like := ""
		for other in CAST:
			if other != r.data.character:
				like += "%s %.1f  " % [other, likeness(m, measure(rig(other), "walk"))]
		print("  distance to the walks of the others, in degrees (small = the same walk): " + like)

# ---------------------------------------------------------------- inspect, start

func _start(who: String, move: String) -> void:
	var r = rig(who)
	if r == null or not r.data.moves.has(move):
		say(false, "no such move: %s %s" % [who, move])
		return
	var to := "res://pieces/rig_%s/%s.json" % [who, move]
	if FileAccess.file_exists(to):
		say(false, "already there: " + to.trim_prefix("res://"))
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(to.get_base_dir()))
	var f := FileAccess.open(to, FileAccess.WRITE)
	f.store_string(JSON.stringify({"character": who, "move": move, "why": "", "bones": r.data.moves[move].bones}, "", false).replace("]},\"", "]},\n\"") + "\n")
	f.close()
	print("  " + to.trim_prefix("res://") + ": the original. Change the keys, fill \"why\".")
	complete = true

func _inspect(who: String, move: String) -> void:
	var r = mine(who, move, true) if DirAccess.dir_exists_absolute("res://pieces/" + who) else rig(who, true)
	if r == null or not r.data.moves.has(move):
		say(false, "no such move: %s %s" % [who, move])
		return
	var n: int = r.count(move)
	var m := measure(r, move)
	print("%s %s: %d frames, %.2f s%s" % [who, move, n, n / 60.0, ", a loop" if move in r.data.loops else ""])
	tell(r, move, m)
	var out := "res://build/" + (who if who.begins_with("_") or who.begins_with("rig_") else "rig_" + who)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var box := _bounds([m])
	var k: float = minf(300.0 / box.size.x, 300.0 / box.size.y)
	var cell := Vector2(ceilf(box.size.x * k), ceilf(box.size.y * k)) + Vector2(10, 34)
	var gap := 4 if move == "guard" else 1
	var page := Page.new()
	var shown := 0
	for i in range(0, n, gap):
		var at := Vector2(shown % 6, shown / 6) * cell
		var feet := at + Vector2(-box.position.x * k + 5, -box.position.y * k + 30)
		page.jobs.append([r, move, float(i), Transform2D(Vector2(k, 0), Vector2(0, -k), feet), str(i), at])
		page.floors.append([feet.y, at.x, at.x + cell.x - 6, feet.x - at.x - i * m.travel * k, 80.0 * k])
		shown += 1
	await _picture(page, Vector2i(cell * Vector2(6, (shown + 5) / 6)), out + "/%s_frames.png" % move)
	# The paths: one dot per frame. Even curves are good; a corner or a big gap is a snap.
	var big: float = minf(860.0 / box.size.x, 860.0 / box.size.y)
	var root := Vector2(-box.position.x * big + 20, -box.position.y * big + 30)
	var to := Transform2D(Vector2(big, 0), Vector2(0, -big), root)
	page = Page.new()
	page.jobs.append([r, move, float(n / 2), to, "paths: head white, near fist red, far fist orange, near toe blue, far toe green, hip yellow", Vector2.ZERO])
	page.floors.append([root.y, 0.0, 2000.0, root.x, 80.0 * big])
	for t in [["head", "ffffff"], ["fist_r", "ff3b30"], ["fist_l", "ff9f1c"], ["toe_r", "4cc9ff"], ["toe_l", "7ee081"], ["hip", "ffe36b"]]:
		var line := PackedVector2Array()
		for row in m.at:
			line.append(to * row[t[0]])
		page.trails.append([line, Color(t[1])])
	await _picture(page, Vector2i(int(box.size.x * big) + 40, int(box.size.y * big) + 50), out + "/%s_paths.png" % move)
	print("  %s/%s_frames.png: %s. %s_paths.png: the path of head, hands and feet" % [out.trim_prefix("res://"), move, "every frame" if gap == 1 else "one frame in %d" % gap, move])
	complete = true

## x, y range (y turned over) of the joints, with room for the drawing around them.
func _bounds(list: Array) -> Rect2:
	var a := Vector2(INF, INF)
	var b := Vector2(-INF, -INF)
	for m in list:
		for row in m.at:
			for j in row:
				var v := Vector2(row[j].x, -row[j].y)
				a = a.min(v)
				b = b.max(v)
			var top := Vector2(row.head.x, -row.head.y)
			a = a.min(top - Vector2(190, 230))
			b = b.max(top + Vector2(190, 60))
		for v in m.far:   # the pan or the skewer
			a = a.min(Vector2(v.x - 100, -v.y - 100))
			b = b.max(Vector2(v.x + 60, -v.y))
	return Rect2(a - Vector2(80, 0), Vector2.ZERO).expand(Vector2(b.x + 90, maxf(b.y + 40, 40)))

func _picture(page: Page, size: Vector2i, to: String) -> void:
	var v := SubViewport.new()
	v.size = size
	v.disable_3d = true
	v.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	v.add_child(page)
	root.add_child(v)
	await RenderingServer.frame_post_draw
	v.get_texture().get_image().save_png(to)
	v.queue_free()

# ---------------------------------------------------------------- compare

func _compare(id: String, move: String) -> void:
	var new = mine(id, move, true)
	if new == null or not new.data.moves.has(move):
		say(false, "no such move: %s %s" % [id, move])
		return
	var old = rig(new.data.character, true)
	var ms := [measure(old, move), measure(new, move)]
	print("before")
	tell(old, move, ms[0])
	print("after")
	tell(new, move, ms[1])
	var out := "res://build/%s/%s_steps" % [id, move]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	for f in DirAccess.get_files_at(out):
		DirAccess.remove_absolute(out + "/" + f)
	var box := _bounds(ms)
	var k: float = minf(0.75, minf(700.0 / box.size.x, 640.0 / box.size.y))
	var half := Vector2(ceilf(box.size.x * k), ceilf(box.size.y * k)) + Vector2(16, 50)
	var size := Vector2i(half * Vector2(2, 1)) / 2 * 2
	var n: int = old.count(move)
	var marks: float = absf(ms[0].travel) * n * k / 4.0 if ms[0].travel != 0.0 else 80.0 * k   # the floor of a walk repeats with it
	for i in n:
		var page := Page.new()
		for side in 2:
			var at := Vector2(side * half.x, 0)
			var feet := at + Vector2(-box.position.x * k + 8, -box.position.y * k + 36)
			page.jobs.append([[old, new][side], move, float(i), Transform2D(Vector2(k, 0), Vector2(0, -k), feet), "%s %d" % [["before", "after"][side], i], at])
			page.floors.append([feet.y, at.x, at.x + half.x - 8, feet.x - at.x - i * ms[0].travel * k, marks])
		await _picture(page, size, out + "/%03d.png" % i)
	var list := ""
	var loop: bool = move in old.data.loops
	for slow in ([1, 1, 1, 1, 6] if loop else [1, 1, 1, 6, 6]):   # at the speed of the game, then six times slower
		for i in n:
			list += "file '%s_steps/%03d.png'\nduration %.5f\n" % [move, i, slow / 60.0 + (0.0 if loop or i < n - 1 else 0.3)]
	list += "file '%s_steps/%03d.png'\n" % [move, n - 1]
	var f := FileAccess.open("res://build/%s/%s.txt" % [id, move], FileAccess.WRITE)
	f.store_string(list)
	f.close()
	complete = true

# ---------------------------------------------------------------- check

func _check(id: String) -> void:
	var dir := "res://pieces/" + id
	var sums := json("res://rig/manifest.json")
	var files := DirAccess.get_files_at(dir)
	if files.is_empty():
		say(false, "nothing in pieces/" + id)
		return
	if DirAccess.get_directories_at(dir).size() > 0:
		say(false, "no folders inside pieces/" + id)
	for path in sums:
		if FileAccess.get_sha256("res://" + path) != sums[path]:
			say(false, path + " was changed: put the original back")
	for f in files:
		if f.get_extension() != "json" or not FileAccess.file_exists(dir + "/" + f):
			say(false, f + ": only one .json per move goes here")
			continue
		if FileAccess.get_file_as_bytes(dir + "/" + f).size() > MAX_BYTES:
			say(false, f + ": over 2 MB")
			continue
		print("\n" + f.get_basename())
		_check_move(id, f.get_basename())
	complete = true

func _check_move(id: String, move: String) -> void:
	var j := json("res://pieces/%s/%s.json" % [id, move])
	var who := str(j.get("character", ""))
	if not (who in CAST and (id == "rig_" + who or id == "_example_rig")):
		say(false, "\"character\" does not match the folder")
		return
	var old = rig(who)
	if not old.data.moves.has(move) or j.get("move") != move:
		say(false, "\"move\" and the name of the file must be one of: " + ", ".join(old.data.moves.keys()))
		return
	for key in j:
		if not key in ["character", "move", "why", "bones"]:
			say(false, "\"%s\" is not part of a delivery: pieces, meshes and lengths stay as they are" % key)
	say(str(j.get("why", "")).length() >= 10, "\"why\" says what got better")
	if not _keys_are_sound(j.get("bones"), old, move):
		return
	var new = mine(id, move)
	var a := measure(old, move)
	var b := measure(new, move)
	var n: int = old.count(move)
	var loop: bool = move in old.data.loops
	var changed := 0.0
	for k in a.at.size():
		for part in a.at[k]:
			changed = maxf(changed, a.at[k][part].distance_to(b.at[k][part]))
	say(changed > CONTACT, "it changed: some joint is %.0f units from where it was" % changed)
	# Same blow.
	if old.data.hits.has(move):
		var worst := 0.0
		var when := 0
		for k in range(int(old.data.hits[move].frames[0]), int(old.data.hits[move].frames[1]) + 1):
			var d: float = tip(old, move, a.poses[k]).distance_to(tip(new, move, b.poses[k]))
			if d > worst:
				worst = d
				when = k
		say(worst <= CONTACT, "the blow lands in the same frames at the same point: %.2f units away at worst (limit %.0f)%s" % [worst, CONTACT, ", frame %d" % when if worst > CONTACT else ""])
	# Edges: other moves start and end there.
	if loop:
		say(_apart(b.at[0], b.at[n])[0] <= SEAM, "the loop closes: %.3f units (limit %.2f)" % [_apart(b.at[0], b.at[n])[0], SEAM])
	if not move in ["walk", "walk_back"]:
		var guard: Dictionary = measure(old, "guard").at[0]
		for k in ([0] if loop else [0, n - 1]):
			var d := _apart(a.at[k], b.at[k])
			var g := _apart(guard, b.at[k])
			var free: bool = move != "guard" and (k > 0 or old.data.hits.has(move))
			say(d[0] <= EDGE or (free and g[0] <= EDGE), "frame %d is the original pose%s: %.1f units (%s, limit %.0f)" % [k, " or the guard" if free else "", minf(d[0], g[0]) if free else d[0], d[1], EDGE])
	# Joints.
	var lim := _limits(move)
	for part in ["shin_l", "shin_r", "forearm_l", "forearm_r"]:
		var bad := ""
		for k in n:
			var bend := wrapf(new.world(b.poses[k], part) - new.world(b.poses[k], "thigh" + part.right(2) if part.begins_with("shin") else "upperarm" + part.right(2)), -120.0 if part.begins_with("forearm") else -180.0, 240.0 if part.begins_with("forearm") else 180.0)
			if bend < lim[part][0] - 0.5 or bend > lim[part][1] + 0.5:
				bad = "%.0f degrees in frame %d" % [bend, k]
				break
		say(bad == "", "%s bends like the originals, %.0f to %.0f degrees%s" % [part.replace("shin", "knee").replace("forearm", "elbow"), lim[part][0], lim[part][1], ": " + bad if bad != "" else ""])
	say(b.step <= lim.step + 0.5, "nothing teleports: %.0f units in a frame at most, %s (the cast reaches %.0f in this move)" % [b.step, b.step_at, lim.step])
	say(b.snap <= lim.snap + 0.5, "no snap: the speed changes %.0f at most, %s (the cast reaches %.0f)" % [b.snap, b.snap_at, lim.snap])
	# Floor.
	say(b.slides <= a.slides, "the foot on the floor stays: %d frames slide more than %.0f unit (the original: %d)" % [b.slides, SLIDE, a.slides])
	say(b.low >= minf(a.low, 0.0) - LOW, "no foot under the floor: %.1f units (the original: %.1f)" % [b.low, a.low])
	if a.on_floor.l + a.on_floor.r >= n:
		var floating := 0
		for k in n:
			var home: Array = old.pose("guard", 0)
			floating += int(b.at[k].toe_l.y > old.point(home, "toe_l").y + 12.0 and b.at[k].toe_r.y > old.point(home, "toe_r").y + 12.0)
		say(floating == 0, "never both feet in the air in this move")

func _apart(a: Dictionary, b: Dictionary) -> Array:
	var most := [0.0, "all"]
	for part in a:
		if a[part].distance_to(b[part]) > most[0]:
			most = [a[part].distance_to(b[part]), part]
	return most

func _keys_are_sound(bones, old, move: String) -> bool:
	if not bones is Dictionary:
		return say(false, "\"bones\" is missing")
	var before: Dictionary = old.data.moves[move].bones
	var last: float = (old.count(move) - (0 if move in old.data.loops else 1)) / 60.0
	for b in bones:
		if not old.names.has(b) or not bones[b] is Dictionary:
			return say(false, "there is no bone called \"%s\"" % b)
		for kind in bones[b]:
			if not (kind == "rotate" or (kind == "translate" and (b == "hip" or before.get(b, {}).has("translate")))):
				return say(false, "%s: \"%s\" is not allowed. Bones turn; only the hip, and what already moved, may move. Lengths and scale stay." % [b, kind])
			var keys = bones[b][kind]
			if not keys is Array or keys.is_empty():
				return say(false, "%s %s: a list of keys" % [b, kind])
			var t := -1.0
			for k in keys:
				if not k is Dictionary:
					return say(false, "%s %s: a key is {\"time\": seconds, ...}" % [b, kind])
				for field in k:
					if not field in (["time", "value"] if kind == "rotate" else ["time", "x", "y"]) or not k[field] is float or not is_finite(k[field]):
						return say(false, "%s %s: \"%s\" does not belong in a key" % [b, kind, field])
				if k.get("time", 0.0) <= t:
					return say(false, "%s %s: the times must go up" % [b, kind])
				t = k.get("time", 0.0)
				if absf(t * 60.0 - roundf(t * 60.0)) > 0.01:
					return say(false, "%s %s: %.5f s is between two frames; use whole frames (n / 60)" % [b, kind, t])
			if keys[0].get("time", 0.0) != 0.0:
				return say(false, "%s %s: the first key is at time 0" % [b, kind])
			if t > last + 1.0 / 60.0 + 0.0001:
				return say(false, "%s %s: a key at %.3f s, after the end of the move (%.3f s)" % [b, kind, t, last])
	for b in before:
		if not bones.has(b):
			return say(false, "the bone \"%s\" lost its keys" % b)
		for kind in before[b]:
			if not bones[b].has(kind):
				return say(false, "the bone \"%s\" lost its \"%s\"" % [b, kind])
	return say(true, "same length (%d frames), same bones, same pieces" % old.count(move))

## What the nine originals do in this move (steps) and in all their moves (knees and elbows).
func _limits(move: String) -> Dictionary:
	var out := {"step": 0.0, "snap": 0.0}
	for who in CAST:
		var r = rig(who)
		var m := measure(r, move)
		out.step = maxf(out.step, m.step)
		out.snap = maxf(out.snap, m.snap)
		for any in r.data.moves:
			for k in range(0, r.count(any), 1):
				var p: Array = r.pose(any, k)
				for part in ["shin_l", "shin_r", "forearm_l", "forearm_r"]:
					var arm: bool = part.begins_with("forearm")
					var bend := wrapf(r.world(p, part) - r.world(p, ("upperarm" if arm else "thigh") + part.right(2)), -120.0 if arm else -180.0, 240.0 if arm else 180.0)
					if not out.has(part):
						out[part] = [bend, bend]
					out[part] = [minf(out[part][0], bend), maxf(out[part][1], bend)]
	return out
