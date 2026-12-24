extends Node2D
## Shows one piece on its city. bash kit.sh play <id> [players] / bash kit.sh film <id> [players]
## Keys: player 1 = arrows, Z punch, X kick, C jump, V guard. Player 2 = I J K L, T punch, Y kick, U jump, H guard.
## Player 3 = W A S D, Q punch, E kick, R jump, F guard. Player 4 = number pad 8 4 5 6, 7 punch, 9 kick, + jump, 0 guard.
const Kit := preload("res://kit/kit.gd")
const Hero := preload("res://kit/hero.gd")
const Synth := preload("res://kit/synth.gd")
const Scan := preload("res://kit/scan.gd")

class Layer extends Node2D:
	var paint: Callable
	func _draw() -> void:
		paint.call(self)

const KEYS := [
	{KEY_LEFT: 1, KEY_RIGHT: 2, KEY_UP: 4, KEY_DOWN: 8, KEY_Z: 16, KEY_X: 32, KEY_C: 64, KEY_V: 256},
	{KEY_J: 1, KEY_L: 2, KEY_I: 4, KEY_K: 8, KEY_T: 16, KEY_Y: 32, KEY_U: 64, KEY_H: 256},
	{KEY_A: 1, KEY_D: 2, KEY_W: 4, KEY_S: 8, KEY_Q: 16, KEY_E: 32, KEY_R: 64, KEY_F: 256},
	{KEY_KP_4: 1, KEY_KP_6: 2, KEY_KP_8: 4, KEY_KP_5: 8, KEY_KP_7: 16, KEY_KP_9: 32, KEY_KP_ADD: 64, KEY_KP_0: 256}]

var piece
var kind := ""
var info := {}
var film := false
var players := 1
var back: Texture2D
var waves := {}
var voices: Array = []
var layers: Array = []
var ticks := 0

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	film = args.size() > 0 and args[0] == "film"
	var id := args[1] if args.size() > 1 else "_example_bonus"
	var wanted := int(args[2]) if args.size() > 2 else 2 if film else 1
	var bad: Array = Scan.piece(id)
	if not bad.is_empty():
		printerr("\n".join(bad))
		get_tree().quit(1)
		return
	piece = load("res://pieces/%s/piece.gd" % id).new()
	info = piece.info()
	kind = info.kind
	players = 1 if kind == "weather" else clampi(wanted, 1, clampi(info.get("players", 2), 2, 4) if kind == "bonus" else 2)
	if kind != "weather" and players != wanted:
		print("%s takes at most %d players" % [id, players])
	piece.setup(players, 7)
	back = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://kit/backgrounds/%s.png" % info.city)))
	var sounds: Dictionary = piece.make_sounds()
	for pair in [["kit_hit", Synth.mix([Synth.tone(190, 60, 0.13, 0.6), Synth.hiss(0.07, 0.4, 0.3)])],
			["kit_guard", Synth.mix([Synth.tone(420, 300, 0.08, 0.25, "square"), Synth.hiss(0.05, 0.2, 0.1)])]]:
		sounds.get_or_add(pair[0], pair[1])
	for name in sounds:
		waves[name] = Synth.stream(sounds[name])
	for i in 12:
		var v := AudioStreamPlayer.new()
		v.volume_db = -5
		add_child(v)
		voices.append(v)
	for f in [_paint_back, func(c): piece.draw(c), _paint_people, func(c): piece.draw_front(c), _paint_bars]:
		var l := Layer.new()
		l.paint = f
		add_child(l)
		layers.append(l)

func _physics_process(_delta: float) -> void:
	if piece == null:
		return
	ticks += 1
	var given := []
	for i in players:
		given.append(piece.bot(i) if film else _hands(i))
	if kind == "weather":
		piece.view_x = 480.0 * Kit.ease_io(0.5 - 0.5 * cos(ticks * TAU / 1200.0))
		piece.light = ticks > 780
	piece.step(given)
	for name in piece.sounds:
		if waves.has(name):
			var v: AudioStreamPlayer = voices[0]
			voices.append(voices.pop_front())
			v.stream = waves[name]
			v.play()
		else:
			printerr("no sound called " + name)
	for l in layers:
		l.queue_redraw()
	if film and (piece.finished() or ticks >= (1200 if kind == "weather" else (int(info.seconds) + 12) * 60)):
		get_tree().quit()
	elif not film and piece.finished():
		piece.setup(players, ticks)

func _hands(i: int) -> int:
	var out := 0
	for k in KEYS[i]:
		if Input.is_physical_key_pressed(k):
			out |= KEYS[i][k]
	return out

func _paint_back(c: CanvasItem) -> void:
	var x: float = -piece.view_x if kind == "weather" else 0.0
	c.draw_texture(back, Vector2(x, 0))
	if x < 0.0:
		c.draw_set_transform(Vector2(x + 1920, 0), 0.0, Vector2(-1, 1))
		c.draw_texture(back, Vector2.ZERO)
		c.draw_set_transform(Vector2.ZERO)

## In a weather film two fighters stand and walk, to show what passes behind and in front of them.
func _paint_people(c: CanvasItem) -> void:
	if kind != "weather":
		return
	var a := Hero.make(0, 330, 440, 1)
	a.st = "walk" if ticks % 360 < 180 else "idle"
	a.t = ticks
	Hero.draw(c, a, ticks)
	Hero.draw(c, Hero.make(1, 640, 400, -1), ticks)

func _paint_bars(c: CanvasItem) -> void:
	if kind == "weather":
		if ticks > 780:
			Kit.text(c, "light version", Vector2(480, 30), 18, Color.WHITE)
		return
	if kind == "bonus" and (info.get("versus", false) or piece.s.has("rival")):
		# a party game: one score for each side, the one ahead is bigger
		if players > 2:
			for i in players:
				var first: bool = piece.s.score[i] > 0 and piece.s.score[i] == piece.s.score.max()
				Kit.text(c, "%04d" % piece.s.score[i], Vector2(130.0 + 700.0 * i / (players - 1), 44), 38 if first else 28, Hero.CLOTH[i])
			return
		var points: Array = [piece.s.score[0], piece.s.score[1] if players > 1 else int(piece.s.get("rival", 0))]
		for i in 2:
			var ahead: bool = points[i] > points[1 - i]
			Kit.text(c, "%04d" % points[i], Vector2(130.0 + 700.0 * i, 44), 38 if ahead else 28, Hero.CLOTH[i])
		return
	if kind == "bonus":
		Kit.text(c, "%05d" % piece.score(), Vector2(480, 40), 30, Color("ffe36b"))
		return
	for i in players:
		var h: Dictionary = piece.s.heroes[i]
		var x := 24.0 if i == 0 else 696.0
		Kit.box(c, Rect2(x, 22, 240, 13), Color("4a1f33"))
		Kit.box(c, Rect2(x, 22, 2.4 * h.hp, 13), Hero.CLOTH[i], 0.0)
	var b: Dictionary = piece.s.boss
	Kit.box(c, Rect2(230, 508, 500, 14), Color("4a1f33"))
	Kit.box(c, Rect2(230, 508, 500.0 * b.hp / b.max, 14), Color("ff4d5e"), 0.0)
	for u in [1.0 / 3.0, 2.0 / 3.0]:
		c.draw_line(Vector2(230 + 500 * u, 506), Vector2(230 + 500 * u, 524), Kit.INK, 3)
	Kit.text(c, info.title, Vector2(480, 502), 16, Color.WHITE)
