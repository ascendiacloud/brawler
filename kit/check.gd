extends SceneTree
## godot --headless --path . --script kit/check.gd -- <id>      (use: bash kit.sh check <id>)
const Scan := preload("res://kit/scan.gd")
const Kit := preload("res://kit/kit.gd")
const Hero := preload("res://kit/hero.gd")

const FRAME_MS := 4.0       # step + draw, 95 of 100 frames: a quarter of a 60 fps frame, the game needs the rest
const STATE_KB := 64
const FIGHTS := 24
const WALL_MS := 120000   # usually 15 to 40 s; a busy machine gets more

class Errors extends Logger:
	var list: Array = []
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _notify: bool, type: int, _traces: Array) -> void:
		if type != ERROR_TYPE_WARNING:
			list.append("%s:%d in %s: %s" % [file, line, function, rationale if rationale != "" else code])

class Canvas extends Node2D:
	var piece
	var usec := 0
	func _draw() -> void:
		if piece == null:
			return
		var t0 := Time.get_ticks_usec()
		piece.draw(self)
		piece.draw_front(self)
		usec = Time.get_ticks_usec() - t0

var errors := Errors.new()
var canvas := Canvas.new()
var id := ""
var script_of_piece: GDScript
var problems := 0
var began := 0
var complete := false   # green only when the whole check really ran

func _initialize() -> void:
	began = Time.get_ticks_msec()
	OS.add_logger(errors)
	OS.low_processor_usage_mode_sleep_usec = 1   # a run without a window would sleep 7 ms per frame
	var args := OS.get_cmdline_user_args()
	id = args[0] if args.size() > 0 else ""
	if not id.is_valid_identifier():
		say(false, "usage: check <id>")
	else:
		root.add_child(canvas)
		await _run()
		no_errors("in the check")
		if not complete and problems == 0:
			say(false, "the check stopped before its end")
	print("\n%s: %s (%.1f s)" % [id, "GREEN" if problems == 0 else "RED, %d to fix" % problems, (Time.get_ticks_msec() - began) / 1000.0])
	OS.remove_logger(errors)
	canvas.piece = null
	quit(0 if problems == 0 else 1)

func say(ok: bool, words: String) -> bool:
	print(("  ok    " if ok else "  FAIL  ") + words)
	if not ok:
		problems += 1
	return ok

func no_errors(when: String) -> bool:
	if errors.list.is_empty():
		return true
	say(false, "script errors %s:" % when)
	for e in errors.list.slice(0, 6):
		print("          " + e)
	errors.list.clear()
	return false

func fresh(players: int, seed_value: int):
	var p = script_of_piece.new()
	p.setup(players, seed_value)
	return p

func mark(p) -> int:
	return hash(var_to_bytes(p.save()))

func late() -> bool:
	return Time.get_ticks_msec() - began > WALL_MS

## Plays with the bot (or with the inputs given), returns the inputs, the state marks and the times.
func play(p, players: int, limit: int, inputs: Array, painted: bool) -> Dictionary:
	var out := {"inputs": [], "marks": [], "ms": [], "wrote": false}
	canvas.piece = p if painted else null
	while out.marks.size() < limit and not p.finished() and not late():
		var n: int = out.marks.size()
		var given := []
		if inputs.is_empty():
			for i in players:
				given.append(p.bot(i))
		else:
			if n >= inputs.size():
				break
			given = inputs[n]
		var t0 := Time.get_ticks_usec()
		p.step(given)
		var spent := Time.get_ticks_usec() - t0
		var now := mark(p)
		if painted:
			canvas.queue_redraw()
			await process_frame
			spent += canvas.usec
			if mark(p) != now:
				out.wrote = true
		out.inputs.append(given)
		out.marks.append(now)
		out.ms.append(spent / 1000.0)
		if not errors.list.is_empty():
			break
	return out

func p95(list: Array) -> float:
	var a := list.duplicate()
	a.sort()
	return a[int(a.size() * 0.95)] if a.size() > 0 else 0.0

func plain(v: Variant) -> bool:
	match typeof(v):
		TYPE_OBJECT, TYPE_CALLABLE, TYPE_SIGNAL, TYPE_RID:
			return false
		TYPE_ARRAY:
			return v.all(plain)
		TYPE_DICTIONARY:
			return v.keys().all(plain) and v.values().all(plain)
	return true

func _run() -> void:
	print("check %s" % id)
	var found: Array = Scan.piece(id)
	say(found.is_empty(), "source uses only what a piece may use")
	for f in found.slice(0, 12):
		print("          " + f)
	if not found.is_empty():
		return
	script_of_piece = load("res://pieces/%s/piece.gd" % id)
	if script_of_piece == null or not script_of_piece.can_instantiate():
		no_errors("while loading")
		say(false, "piece.gd does not compile")
		return
	var info: Dictionary = script_of_piece.new().info()
	var kind: String = info.get("kind", "")
	var seconds: int = info.get("seconds", 0)
	var city: String = info.get("city", "")
	say(kind in ["bonus", "boss", "weather"] and seconds > 0 and FileAccess.file_exists("res://kit/backgrounds/%s.png" % city) and info.get("title", "") != "",
		"info(): %s, %s, \"%s\", %d s" % [kind, city, info.get("title", ""), seconds])
	if problems > 0:
		return
	var limit := (seconds + 12) * 60 if kind != "weather" else 20 * 60
	var most: int = info.get("players", 2)
	if most != 2 and not say(kind == "bonus" and most in [3, 4], "info(): \"players\" is 3 or 4, and only for a bonus or party game"):
		return
	for players in (range(1, most + 1) if kind != "weather" else [1]):
		if not await _same(players, limit, kind):
			return
	var samples: Dictionary = fresh(1, 1).make_sounds()
	var sound_ok := not samples.is_empty() or kind == "weather"
	for name in samples:
		sound_ok = sound_ok and samples[name] is PackedFloat32Array and samples[name].size() > 0
	say(sound_ok and no_errors("in make_sounds"), "sounds: %s" % ", ".join(samples.keys()))
	if kind == "bonus":
		_bonus(limit)
	elif kind == "boss":
		_boss(limit, info)
	else:
		await _weather()
	no_errors("at the end")
	complete = true
	if late():
		say(false, "the check took more than %d s: the piece is too slow" % (WALL_MS / 1000))

func _same(players: int, limit: int, kind: String) -> bool:
	var tag := "%d player%s: " % [players, "s" if players > 1 else ""]
	var a := await play(fresh(players, 7), players, limit, [], true)
	if not no_errors("while playing, %d players" % players):
		return false
	var n: int = a.marks.size()
	say(not a.wrote, tag + "draw does not change the state")
	var b := await play(fresh(players, 7), players, limit, a.inputs, true)
	var differ := -1
	for i in n:
		if i >= b.marks.size() or a.marks[i] != b.marks[i]:
			differ = i
			break
	say(differ < 0, tag + ("the same inputs give the same game, %d ticks" % n if differ < 0 else "played twice with the same inputs, it differs at tick %d" % differ))
	# the same tick was played twice: the smaller time is the piece, the rest is the machine being busy
	var ms := []
	for i in mini(n, b.ms.size()):
		ms.append(minf(a.ms[i], b.ms[i]))
	var fast := say(p95(ms) <= FRAME_MS, tag + "frame time %.2f ms in 95 of 100 frames (limit %.1f)" % [p95(ms), FRAME_MS])
	if differ >= 0 or not fast or late():
		return false
	var half := n / 2
	var c = fresh(players, 7)
	await play(c, players, half, a.inputs, false)
	var saved: Dictionary = c.save()
	var kb := var_to_bytes(saved).size() / 1024.0
	say(plain(saved) and kb <= STATE_KB, tag + "the saved state is plain data, %.1f KB (limit %d)" % [kb, STATE_KB])
	for i in 30:
		c.step(a.inputs[mini(half + i, n - 1)]) # playing on must not touch what was saved
	var d = fresh(players, 99)
	d.restore(saved)
	var rest := await play(d, players, limit, a.inputs.slice(half), false)
	c.restore(saved)
	var again := await play(c, players, limit, a.inputs.slice(half), false)
	say(n > 1 and rest.marks == a.marks.slice(half) and again.marks == rest.marks, tag + "saved at tick %d and restored, it continues the same" % half)
	if kind == "bonus":
		var secs := n / 60.0
		say(secs >= 20.0 and secs <= 33.0, tag + "lasts %.1f s (20 to 30, plus up to 3 of ending)" % secs)
	return no_errors("after restore")

func _through(p, players: int, limit: int, hands: Callable) -> void:
	for i in limit:
		if p.finished() or late():
			return
		var given := []
		for k in players:
			given.append(hands.call(p, k))
		p.step(given)

func _bonus(limit: int) -> void:
	var idle = fresh(1, 3)
	_through(idle, 1, limit, func(_p, _k): return 0)
	var good = fresh(1, 3)
	_through(good, 1, limit, func(p, k): return p.bot(k))
	say(good.score() > idle.score(), "the bot scores %d, standing still scores %d" % [good.score(), idle.score()])
	say(idle.finished() and good.finished(), "it ends by itself")
	var box := [1]
	var wild = fresh(2, 5)
	_through(wild, 2, limit, func(_p, _k):
		box[0] = (box[0] * 1103515245 + 12345) & 0x7fffffff
		return (box[0] >> 9) & 511)
	say(no_errors("with random buttons") and wild.finished(), "random buttons do not break it")
	var most: int = idle.info().get("players", 2)
	for players in range(3, most + 1):
		_crowd(players, limit, idle.info().get("versus", false) or idle.s.has("rival"))

## Three or four at once: random buttons from everybody, and one game after another with the bot on every place.
func _crowd(players: int, limit: int, versus: bool) -> void:
	var tag := "%d players: " % players
	var box := [players]
	var wild = fresh(players, 5)
	_through(wild, players, limit, func(_p, _k):
		box[0] = (box[0] * 1103515245 + 12345) & 0x7fffffff
		return (box[0] >> 9) & 511)
	say(no_errors("with random buttons, %d players" % players) and wild.finished(), tag + "random buttons do not break it")
	if not versus:
		return
	var wins := []
	wins.resize(players)
	wins.fill(0)
	for f in FIGHTS:
		var p = fresh(players, 100 + f)
		_through(p, players, limit, func(q, k): return q.bot(k))
		if p.s.score.size() != players:
			say(false, tag + "s.score needs one place for each player")
			return
		for i in players:
			wins[i] += int(p.s.score[i] == p.s.score.max())
	say(wins.min() > 0, tag + "in %d games of the bot, first place by seat: %s (nobody may have 0; a tie counts for all)" % [FIGHTS, ", ".join(wins)])

func _weather() -> void:
	var full := await play(fresh(1, 7), 1, 300, [], true)
	var p = fresh(1, 7)
	p.light = true
	var cheap := await play(p, 1, 300, [], true)
	full.ms.sort()
	cheap.ms.sort()
	say(cheap.ms[150] < full.ms[150], "the light version costs less: %.3f ms against %.3f" % [cheap.ms[150], full.ms[150]])

# ---------------------------------------------------------------- boss

func _boss(limit: int, _info: Dictionary) -> void:
	var one = fresh(1, 1)
	var moves: Dictionary = one.moves()
	say(moves.size() >= 5 and moves.size() <= 7, "%d attacks (5 to 7)" % moves.size())
	var short := []
	for name in moves:
		if moves[name].warn < 24:
			short.append(name)
	say(short.is_empty(), "every attack warns for 24 ticks or more" + ("" if short.is_empty() else ": not " + ", ".join(short)))
	say(one.poses().size() >= 5, "%d poses and moments listed for the artist" % one.poses().size())
	var used := {}
	var scenes := {}
	for players: int in [1, 2]:
		var wins := 0
		var phases := 0
		var total := 0
		var honest := true
		for f in FIGHTS:
			var p = fresh(players, 100 + f)
			var last_id := 0
			for i in limit:
				if p.s.over != "" or late():
					break
				var given := []
				for k in players:
					given.append(p.bot(k))
				p.step(given)
				if players == 1 and p.s.next_id > last_id:
					for k in p.s.strikes:
						if k.id >= last_id and scenes.get(k.name, []).size() < 3 and f % 5 == scenes.get(k.name, []).size():
							scenes.get_or_add(k.name, []).append([p.save(), k.id])
					last_id = p.s.next_id
			wins += int(p.s.over == "win")
			phases = maxi(phases, p.s.phase)
			total += p.s.t
			var lost := 0
			for h in p.s.heroes:
				lost += 100 - h.hp
			honest = honest and lost == p.s.taken
			used.merge(p.s.used)
			if not no_errors("in fight %d with %d players" % [f, players]):
				return
		if late():
			return
		var rate := 100.0 * wins / FIGHTS
		say(rate >= 40.0 and rate <= 80.0, "%d player%s: the simple bot wins %d of %d fights, %.0f %% (40 to 80), %.0f s on average" % [players, "s" if players > 1 else "", wins, FIGHTS, rate, total / 60.0 / FIGHTS])
		say(phases == 3, "phase 3 was reached")
		say(honest, "heroes lose life only to strikes")
	var unused := moves.keys().filter(func(k): return not used.has(k))
	say(unused.is_empty(), "every attack appears" + ("" if unused.is_empty() else ": not " + ", ".join(unused)))
	_escapes(moves, scenes)

## For each attack: put a hero where he was and in the four corners when the warning starts, and look for one answer that works.
func _escapes(moves: Dictionary, scenes: Dictionary) -> void:
	var plans := [[0, 0, 0]]
	for pad in [Kit.UP, Kit.DOWN, Kit.LEFT, Kit.RIGHT, Kit.UP | Kit.LEFT, Kit.UP | Kit.RIGHT, Kit.DOWN | Kit.LEFT, Kit.DOWN | Kit.RIGHT]:
		plans.append([pad, 0, 0])
	plans.append([0, Kit.GUARD, 0])
	for early in [20, 12, 5, -4, -14]:
		for pad in [0, Kit.LEFT, Kit.RIGHT]:
			plans.append([pad, 0, early])
	var tests := 0
	var stuck := []
	for name in scenes:
		var m: Dictionary = moves[name]
		for scene in scenes[name]:
			for place in [Vector2.ZERO, Vector2(40, 362), Vector2(920, 362), Vector2(40, 480), Vector2(920, 480)]:
				tests += 1
				var free := false
				for plan in plans:
					if _escapes_with(scene, place, plan, m):
						free = true
						break
				if not free:
					stuck.append("%s%s" % [name, "" if place == Vector2.ZERO else " in the corner (%d, %d)" % [place.x, place.y]])
				if late():
					return
	say(tests > 0 and stuck.is_empty(), "every attack has an answer, in the corners too (%d situations, 12 ticks to react)" % tests)
	for w in stuck.slice(0, 8):
		print("          no answer to " + w)

func _escapes_with(scene: Array, place: Vector2, plan: Array, m: Dictionary) -> bool:
	var p = script_of_piece.new()
	p.restore(scene[0])
	var h: Dictionary = p.s.heroes[0]
	if place != Vector2.ZERO:
		h.x = place.x
		h.y = place.y
	h.st = "idle"
	h.t = 0
	h.z = 0.0
	h.air = -1
	h.buf = 0
	h.last = 0
	h.blink = 0
	h.hp = 100
	for i in int(m.warn + m.live) + 1:
		var input := 0
		if i >= 12:
			input = plan[0] | plan[1]
			var jump_at: int = m.warn - plan[2]
			if plan[2] != 0 and i >= jump_at and i < jump_at + 3:
				input |= Kit.JUMP
		p.step([input])
		for hit in p.hit_log:
			if hit[0] <= scene[1] and hit[1] == 0:
				return false
	return true
