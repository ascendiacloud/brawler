extends RefCounted
## The contract. A bonus stage or a weather extends this file; a boss extends kit/boss.gd.
## Everything that can change during play lives in `s`, as plain data (numbers, strings, vectors, arrays, dictionaries).
## Then save() and restore() work by themselves.
const Kit := preload("res://kit/kit.gd")
const Hero := preload("res://kit/hero.gd")
const Synth := preload("res://kit/synth.gd")

var s := {}            # the whole state
var sounds: Array = [] # names played by the last step
var light := false     # weather only: draw the cheap version
var view_x := 0.0      # weather only: how far the camera has scrolled, in px

# ---------------------------------------------------------------- you write these

## {"kind": "bonus" | "boss" | "weather", "title": "...", "city": one of kit/backgrounds, "seconds": n}
## A party game for more than two adds "players": 3 or 4, the largest number it takes. Without it: one or two.
func info() -> Dictionary:
	return {}

## Fill `s`. s.t, s.rng, s.players, s.heroes and s.score are already there.
func start() -> void:
	pass

## One tick, 1/60 s. inputs[i] is the bit mask of player i (Kit.LEFT, Kit.PUNCH, ...).
func tick(_inputs: Array) -> void:
	pass

## Draw the current state. Never change `s` here.
func draw(_canvas: CanvasItem) -> void:
	pass

## Weather only: what passes in front of the fighters.
func draw_front(_canvas: CanvasItem) -> void:
	pass

func finished() -> bool:
	return false

func score() -> int:
	var sum := 0
	for n in s.score:
		sum += n
	return sum

## The simple automatic player that check and film use: the input mask of player p now.
func bot(_p: int) -> int:
	return 0

## name -> PackedFloat32Array, made with Synth.
func make_sounds() -> Dictionary:
	return {}

# ---------------------------------------------------------------- the kit wrote these

func setup(players: int, seed_value: int) -> void:
	s = {"t": 0, "rng": (seed_value * 7919 + 12345) & 0x7fffffff, "players": players, "heroes": [], "score": [0, 0]}
	if players > 2:        # three or four stand in a row and look at the middle
		s.score.resize(players)
		s.score.fill(0)
		for i in players:
			var x := 150.0 + 660.0 * i / (players - 1)
			s.heroes.append(Hero.make(i, x, 420.0, 1 if x <= 480.0 else -1))
	else:
		for i in players:
			s.heroes.append(Hero.make(i, 300.0 if i == 0 else 660.0, 420.0, 1 if i == 0 else -1))
	start()

func step(inputs: Array) -> void:
	sounds.clear()
	s.t += 1
	tick(inputs)

func save() -> Dictionary:
	return s.duplicate(true)

func restore(saved: Dictionary) -> void:
	s = saved.duplicate(true)

## The only random numbers allowed in step: they are part of the state.
func rand_int(from: int, to: int) -> int:
	s.rng = (s.rng * 1103515245 + 12345) & 0x7fffffff
	return from + (s.rng >> 8) % (to - from + 1)

func rand_float(from: float, to: float) -> float:
	return from + (to - from) * rand_int(0, 10000) / 10000.0

func play(sound: String) -> void:
	sounds.append(sound)
