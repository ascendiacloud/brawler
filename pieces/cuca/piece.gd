extends "res://kit/boss.gd"
## CUCA, on the quay of Santos. STORYBOARD
## Her look comes from the lullaby alone: a stooped old caiman grandmother in a striped nightcap with a moon on its end,
## a cradle quilt for a shawl, and a wooden ladle. Her iron pot has three short legs and waddles after her like a dog.
## 0.0-2.4 s  Four heavy steps from behind the containers, the tail swinging against each step, the pot trotting behind; the jaws snap shut.
## Fight      Every attack is told by the body first:
##   claw     far paw goes back and she leans away, two swipes, one step forward on the second (guard)
##   tail     she folds down, the tail stands up behind her, then she turns round once with the tail on the floor (jump)
##   potion   the ladle dips in the pot behind her, swings over her head, a blob flies and becomes a sticky puddle (step away)
##   lullaby  she rocks the ladle like a baby, eyes shut; moonlight rolls along the street and makes you heavy (guard, or lane)
##   spit     from phase 2: she raps the pot, it swells, jumps and coughs three drops (step away)
##   boil     phase 3: the pot runs over, two of the three lanes fill and spout, one stays dry (go to the dry lane)
## The floor  Puddles hold the feet. Leave her in peace and there are more and more of them.
## Weakness   After each brew she turns HER BACK and stirs; the pot glows hotter with each turn. Hit her or the pot: it blows up in
##            her face, all puddles dry, and she sits black with soot, taking double. If she finishes, the next brew is stronger.
## Defeat     The pot tips over, she shrinks in the steam, and a small lizard in a very big nightcap looks round and runs away.
const HIDE := Color("3f8063")
const BELLY := Color("ecd58c")
const GOO := Color("b6f23c")
const GOO_DARK := Color("4c9a2a")
const IRON := Color("4b4a63")
const HOT := Color("ffb02e")
const MOON := Color("ffe9a0")
const CAP := Color("3f63b8")
const CREAM := Color("f7ecd0")
const WOOD := Color("b0713c")
const PATCH := [Color("e2574c"), Color("f2b84b"), Color("f7ecd0"), Color("3f8fb0"), Color("ef8f5a")]
const LANES := [377.0, 420.0, 463.0]

func info() -> Dictionary:
	return {"kind": "boss", "title": "Cuca", "city": "santos", "seconds": 99, "intro": 144, "outro": 220}

func start() -> void:
	s.boss = {"x": 700.0, "y": 420.0, "half": 50.0, "tall": 195.0, "hp": 560 if s.players == 1 else 1200, "z": 0.0}
	s.pot = {"x": 822.0, "y": 430.0, "walk": 0.0, "kick": 99}
	s.rest = 34
	s.turn = 0
	s.face = -1.0
	s.pace = 0.0       # 0 standing, 1 walking
	s.foot = 0.0       # phase of the step
	s.strong = false
	s.roar = false     # a third lost while she sits in soot: she roars when the soot is paid
	s.stop = 0         # hit stop, in ticks
	s.stop_by = 0
	s.goo = []         # puddles
	s.fx = []
	s.was_at = []      # where the heroes were one tick ago
	s.sleepy = []
	for h in s.heroes:
		s.was_at.append(Vector2(h.x, h.y))
		s.sleepy.append(0)
	s.last = {}        # the pose of the last tick, and the pose the present state began from
	s.from = {}

func moves() -> Dictionary:
	return {
		"claw": {"warn": 30, "live": 6, "wide": 180, "deep": 66, "damage": 13, "guard": true, "jump": false},
		"tail": {"warn": 42, "live": 12, "wide": 420, "deep": 92, "damage": 16, "guard": false, "jump": true},
		"potion": {"warn": 52, "live": 8, "wide": 132, "deep": 54, "damage": 14, "guard": false, "jump": false},
		"lullaby": {"warn": 52, "live": 64, "wide": 104, "deep": 108, "damage": 9, "guard": true, "jump": false},
		"spit": {"warn": 54, "live": 8, "wide": 104, "deep": 46, "damage": 12, "guard": false, "jump": false},
		"boil": {"warn": 82, "live": 16, "wide": 190, "deep": 44, "damage": 20, "guard": false, "jump": false},
	}

func poses() -> Array:
	return [["intro", "four heavy steps in from the right, the pot trots behind, jaws snap, 144 ticks"], ["idle", "stooped, breathing, the ladle on the shoulder, loop"],
		["walk", "heavy: the tail swings against each step, 26 ticks a step"], ["claw", "far paw back 24 ticks, swipe; near paw 16 ticks later, one step in"],
		["tail", "folds down 36 ticks with the tail upright, turns round once in 22"], ["potion", "ladle dips behind her 16 ticks, over the head, lets go on 26"],
		["lullaby", "rocks the ladle like a baby, eyes shut, 52 ticks, then sings 64"], ["spit", "raps the pot three times; the pot swells, jumps, coughs"],
		["stir", "back to the player, both paws on the ladle, round and round, 90 to 125 ticks"], ["done", "tastes the brew and licks her lips, 24 ticks"],
		["singed", "blown on her tail, black with soot, only the eyes blink, 125 ticks"], ["boil", "both arms high, stamps, 82 ticks, then throws them down"],
		["phase", "roars with the jaws wide open, cap standing up, 64 ticks"], ["pot", "waddles; swells; jumps; tips over"],
		["defeat", "shrinks in steam, a small lizard in the big cap looks round and runs, 220 ticks"]]

# ---------------------------------------------------------------- behaviour

func boss_tick() -> void:
	var b: Dictionary = s.boss
	_floor()
	if s.stop > 0:
		_hold()
		return
	_landings()
	s.face = move_toward(s.face, float(b.dir), 0.15)
	var h := nearest_hero()
	var walking := false
	match b.st:
		"idle":
			b.dir = 1 if h.x > b.x else -1
			var gap: float = absf(h.x - b.x)
			var speed: float = [1.5, 1.9, 2.3][s.phase - 1]
			if gap > 135.0 or absf(h.y - b.y) > 12.0:
				walking = true
				var push: float = 0.35 + 1.1 * absf(sin(s.foot))      # each step pushes, then the weight settles
				if gap > 135.0:
					b.x = clampf(b.x + b.dir * speed * push, 130.0, 830.0)
				b.y = move_toward(b.y, h.y, 0.9 * push)
				var before: int = int(s.foot / PI)
				s.foot += 0.105 + 0.02 * s.phase
				if int(s.foot / PI) != before:
					play("step")
					_puff("dust", b.x + b.dir * 20.0, b.y)
			var ready: bool = absf(_pot_home() - s.pot.x) < 34.0 or b.t > s.rest + 50
			if b.t >= s.rest and ready:
				_choose(h)
		"claw":
			if b.t == 16:
				strike("claw", b.x + b.dir * 128.0, b.y)
			if b.t == 30 or b.t == 46:
				play("claw")
			if b.t > 38 and b.t <= 46:
				b.x = clampf(b.x + b.dir * 4.0, 130.0, 830.0)
			if b.t >= 72:
				_rest()
		"tail":
			if b.t == 40:
				play("sweep")
			if b.t >= 84:
				_rest()
		"potion":
			if b.t == 12:
				play("glug")
			if b.t == 26:
				play("throw")
			if b.t >= 62:
				_stir()
		"spit":
			if b.t in [8, 17, 26]:
				play("clang")
			if b.t == 31:
				play("cough")
			if b.t >= 66:
				_stir()
		"lullaby":
			if b.t == 2 or b.t == 56:
				play("song")
			if b.t >= 118:
				_rest()
		"stir":
			if b.t % 24 == 4:
				play("glug")
			if b.t >= [125, 108, 92][s.phase - 1]:
				_to("done")
				play("done")
				s.strong = true
		"done":
			if b.t >= 26:
				if s.phase == 3:
					_boil()
				else:
					_rest()
		"boil":
			if b.t in [18, 36, 54]:
				play("step")
				_puff("dust", b.x, b.y)
			if b.t == 60:
				play("bubble")
			if b.t >= 112:
				_rest()
		"singed":
			if b.t >= 125:
				_puff("soot", b.x, b.y - 110.0)
				if s.roar:          # the third she lost in the soot: first the dazed time in full, now the roar
					s.roar = false
					_to("phase")
					play("roar")
				else:
					_rest()
		"phase":
			if b.t >= 64:
				if s.phase == 3:
					_boil()
				else:
					_rest()
	s.pace = move_toward(s.pace, 1.0 if walking else 0.0, 0.09)
	_pot_tick()
	s.last = _pose(b)

## A state change that remembers the pose it starts from, so no pose changes in one frame.
func _to(state: String) -> void:
	s.from = s.last
	go(state)

func _rest() -> void:
	_to("idle")
	s.rest = [40, 30, 18][s.phase - 1]

func _stir() -> void:
	_to("stir")
	s.boss.dir = 1 if s.pot.x > s.boss.x else -1

func _choose(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	s.turn += 1
	var near: bool = absf(h.x - b.x) < 215.0
	var melee: String = "tail" if rand_int(0, 2) == 0 else "claw"
	if not near:
		melee = "potion" if s.phase == 1 else "lullaby"
	var list := [melee, "potion"]
	if s.phase == 2:
		list = ["lullaby", melee, "spit", melee, "potion"]
	elif s.phase == 3:
		list = [melee, "spit", "lullaby", "potion", melee]
	var pick: String = list[s.turn % list.size()]
	_to(pick)
	match pick:
		"claw":
			strike("claw", b.x + b.dir * 100.0, b.y)
		"tail":
			strike("tail", b.x, b.y)
		"potion":
			var n := 0
			for one in s.heroes:
				if one.st != "down":
					_lob("potion", one.x, one.y, n)
					n += 1
			if s.strong:
				_lob("potion", clampf(h.x + 170.0, 80.0, 880.0), rand_float(380, 460), n)
				_lob("potion", clampf(h.x - 170.0, 80.0, 880.0), rand_float(380, 460), n + 1)
			s.strong = false
		"lullaby":
			strike("lullaby", b.x + b.dir * 112.0, b.y, b.dir * 5.6)
		"spit":
			_lob("spit", h.x, h.y, 0)
			_lob("spit", clampf(h.x + rand_int(150, 230), 80.0, 880.0), rand_float(376, 464), 1)
			_lob("spit", clampf(h.x - rand_int(150, 230), 80.0, 880.0), rand_float(376, 464), 2)

func _lob(attack: String, x: float, y: float, _n: int) -> void:
	strike(attack, x, y)
	var b: Dictionary = s.boss
	var k: Dictionary = s.strikes[-1]
	k["src"] = Vector2(b.x + b.dir * 50.0, b.y - 205.0) if attack == "potion" else Vector2(s.pot.x, s.pot.y - 120.0)

func _boil() -> void:
	_to("boil")
	s.strong = false
	var dry := rand_int(0, 2)
	for lane in 3:
		if lane != dry:
			for i in 5:
				strike("boil", 120.0 + i * 180.0, LANES[lane])

func _pot_home() -> float:
	return clampf(s.boss.x - s.boss.dir * 122.0, 46.0, 914.0)

func _pot_tick() -> void:
	var p: Dictionary = s.pot
	p.kick += 1
	if s.boss.st == "idle":
		var far: float = _pot_home() - p.x
		if absf(far) > 3.0:
			p.x += clampf(far, -3.4, 3.4) * (0.5 + 0.8 * absf(sin(p.walk)))
			p.walk += 0.3
		p.y = move_toward(p.y, minf(s.boss.y + 10.0, Kit.Y_FRONT), 1.6)
	for h in s.heroes:
		if Hero.touches(h, p, p.x, p.y, 36.0, 0.0, 96.0) == "":
			continue
		p.kick = 0
		if s.boss.st == "stir":
			s.boss.hp = maxi(s.boss.hp - 24, 1)
			s.score[h.slot] += 240
			_blow_up(h.slot)
		else:
			play("clang")
			_puff("star", p.x, p.y - 62.0)

func _blow_up(slot: int) -> void:
	s.strikes.clear()
	s.strong = false
	_to("singed")
	play("boom")
	_puff("boom", s.pot.x, s.pot.y - 74.0)
	s.pot.kick = 0
	s.stop = 5
	s.stop_by = slot
	for g in s.goo:
		g.t = maxi(g.t, g.life - 40)

func boss_hurt(_kind: String, damage: int, h: Dictionary) -> int:
	var b: Dictionary = s.boss
	if b.st == "phase":
		return 0
	_puff("hit" if b.st != "singed" else "gold", b.x - signf(b.x - h.x) * 34.0, b.y - 118.0)
	if b.st == "stir":
		_blow_up(h.slot)
		return damage * 2
	if s.stop == 0:
		s.stop = 3
		s.stop_by = h.slot
	return damage * 2 if b.st == "singed" else damage

func phase_changed(_phase: int) -> void:
	s.strikes.clear()
	if s.boss.st == "singed":     # the pot blew up in her face: the 125 dazed ticks are paid before the roar
		s.roar = true
		return
	_to("phase")
	play("roar")

func _puff(kind: String, x: float, y: float) -> void:
	s.fx.append({"kind": kind, "x": x, "y": y, "t0": s.t})

## Hit stop: her body, her warnings and the fist that hit her all wait together.
func _hold() -> void:
	s.stop -= 1
	s.boss.t -= 1
	for k in s.strikes:
		if k.t > 0 and k.t < table()[k.name].warn - 1:
			k.t -= 1
	var h: Dictionary = s.heroes[s.stop_by]
	if h.st in ["punch", "kick"]:
		h.t -= 1

## What the floor does: puddles and the lullaby make the steps short.
func _floor() -> void:
	for g in s.goo:
		g.t += 1
	s.goo = s.goo.filter(func(g): return g.t < g.life)
	s.fx = s.fx.filter(func(f): return s.t - f.t0 < 70)
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		var was: Vector2 = s.was_at[i]
		s.sleepy[i] = maxi(s.sleepy[i] - 1, 0)
		if h.st == "hurt" and h.t == 1:
			_puff("hit", h.x, h.y - 110.0 - h.z)
			for k in s.strikes:
				if k.name == "lullaby" and k.t > table().lullaby.warn and absf(k.x - h.x) < 90.0:
					s.sleepy[i] = 200
		if h.st == "walk" and (s.sleepy[i] > 0 or _stuck(h)):
			h.x = lerpf(was.x, h.x, 0.58)
			h.y = lerpf(was.y, h.y, 0.58)
		s.was_at[i] = Vector2(h.x, h.y)

func _stuck(h: Dictionary) -> bool:
	if h.z > 0.0:
		return false
	for g in s.goo:
		var d := Vector2((h.x - g.x) / g.r, (h.y - g.y) / (g.r * 0.36))
		if g.t < g.life - 30 and d.length_squared() < 1.0:
			return true
	return false

func _landings() -> void:
	var splash := false
	for k in s.strikes:
		var m: Dictionary = table()[k.name]
		if k.t < m.warn or k.get("landed", false) or not k.name in ["potion", "spit", "boil"]:
			continue          # a freeze can carry a strike past its warning: it still lands, once
		k["landed"] = true
		splash = true
		_puff("splash" if k.name != "boil" else "spout", k.x, k.y)
		var r: float = {"potion": 82.0, "spit": 58.0, "boil": 92.0}[k.name]
		s.goo.append({"x": k.x, "y": k.y, "r": r, "t": 0, "life": {"potion": 480, "spit": 300, "boil": 190}[k.name], "n": k.id})
	if splash:
		play("splash" if s.boss.st != "boil" else "spout")
	while s.goo.size() > 14:
		s.goo.pop_front()

func bot_goal(_p: int) -> Dictionary:
	return {"x": s.boss.x, "y": s.boss.y, "attack": s.boss.st != "phase"}

func make_sounds() -> Dictionary:
	return {
		"step": Synth.mix([Synth.tone(74, 34, 0.24, 0.65), Synth.hiss(0.12, 0.25, 0.85)]),
		"claw": Synth.mix([Synth.hiss(0.16, 0.45, 0.35), Synth.tone(520, 180, 0.12, 0.2, "saw")]),
		"sweep": Synth.mix([Synth.hiss(0.5, 0.5, 0.88), Synth.tone(110, 60, 0.4, 0.4)]),
		"glug": Synth.after(Synth.tone(150, 290, 0.09, 0.35), Synth.tone(190, 360, 0.1, 0.3), 0.1),
		"throw": Synth.mix([Synth.hiss(0.22, 0.25, 0.6), Synth.tone(260, 620, 0.2, 0.2)]),
		"splash": Synth.mix([Synth.hiss(0.32, 0.5, 0.62), Synth.tone(260, 70, 0.2, 0.4), Synth.after(Synth.tone(0, 0, 0.1, 0.0), Synth.tone(330, 560, 0.08, 0.2), 0.14)]),
		"spout": Synth.mix([Synth.hiss(0.8, 0.6, 0.7), Synth.tone(120, 300, 0.5, 0.45), Synth.tone(60, 40, 0.6, 0.6)]),
		"bubble": Synth.after(Synth.tone(120, 260, 0.12, 0.35), Synth.after(Synth.tone(150, 330, 0.12, 0.35), Synth.tone(190, 460, 0.16, 0.35), 0.11), 0.11),
		"clang": Synth.mix([Synth.tone(410, 396, 0.4, 0.3), Synth.tone(1090, 1070, 0.25, 0.16), Synth.hiss(0.03, 0.4, 0.1)]),
		"cough": Synth.mix([Synth.hiss(0.18, 0.6, 0.75), Synth.tone(130, 330, 0.18, 0.45, "triangle")]),
		"song": Synth.after(Synth.tone(392, 392, 0.42, 0.24, "triangle", 0.05), Synth.after(Synth.tone(330, 330, 0.42, 0.24, "triangle", 0.05), Synth.tone(294, 262, 0.6, 0.24, "triangle", 0.05), 0.3), 0.3),
		"done": Synth.after(Synth.tone(300, 420, 0.1, 0.3, "triangle"), Synth.tone(500, 760, 0.2, 0.28, "triangle"), 0.1),
		"boom": Synth.mix([Synth.tone(110, 28, 0.8, 0.85), Synth.hiss(0.7, 0.8, 0.72), Synth.tone(620, 300, 0.5, 0.2)]),
		"roar": Synth.mix([Synth.tone(96, 62, 0.9, 0.5, "saw", 0.1), Synth.hiss(0.9, 0.35, 0.86)]),
	}

# ---------------------------------------------------------------- the poses. x forward, y up is negative, feet at 0

func _pose(b: Dictionary) -> Dictionary:
	var t: float = b.t
	var st: String = b.st
	var w: float = s.foot
	var pace: float = s.pace
	if st == "intro":
		w = t * 0.11
		pace = 1.0 - Kit.span(t, 104, 116)
	var br := sin(s.t * 0.05)
	var p := {"lean": 0.0, "low": 0.0, "nod": Vector2(0, br * 2.0), "ha": 0.02 * br, "jaw": 0.0,
		"a": Vector2(52, -98 + br * 2), "b": Vector2(44, -84 - br * 2), "lad": -1.9, "tail": Vector2(-158 + 6 * br, -16 + 5 * br),
		"arch": -30.0, "fa": Vector2(24, 0), "fb": Vector2(-28, 0), "spin": 1.0, "cap": 0.0}
	var step := sin(w)
	p.fa += Vector2(cos(w) * 24, minf(step, 0.0) * 20) * pace
	p.fb += Vector2(-cos(w) * 24, minf(-step, 0.0) * 20) * pace
	p.low += (0.1 - 0.12 * absf(step)) * pace
	p.lean += (6.0 + 9.0 * cos(w)) * pace
	p.nod += Vector2(0, 5.0 * absf(sin(w - 0.5))) * pace
	p.tail += Vector2(26 * cos(w + 2.6), -26 * cos(w - 0.9)) * pace      # against the step, and late
	p.arch -= 22.0 * cos(w - 0.4) * pace
	p.a.y += 5.0 * step * pace
	match st:
		"intro":
			p.jaw = Kit.ease_io(Kit.span(t, 112, 126)) * (1.0 - Kit.ease_in(Kit.span(t, 129, 133)))
			p.ha -= 0.3 * Kit.swell(Kit.span(t, 112, 134))
			p.nod.x += 14 * Kit.swell(Kit.span(t, 128, 144))
		"claw":
			var back := Kit.ease_io(Kit.span(t, 0, 22))
			var one := Kit.ease_out(Kit.span(t, 27, 32))
			var two := Kit.ease_out(Kit.span(t, 43, 48))
			var home := Kit.ease_io(Kit.span(t, 52, 72))
			p.b = p.b.lerp(Vector2(-46, -196), back).lerp(Vector2(142, -86), one).lerp(Vector2(36, -80), Kit.ease_io(Kit.span(t, 34, 48)))
			p.a = p.a.lerp(Vector2(-20, -120), back * (1.0 - one)).lerp(Vector2(-34, -204), Kit.ease_io(Kit.span(t, 28, 40)) * (1.0 - two)).lerp(Vector2(138, -76), two * (1.0 - home))
			p.lad = lerpf(-1.9, 0.7, two * (1.0 - home))
			p.lean += -24.0 * back + 46.0 * one - 24.0 * Kit.swell(Kit.span(t, 32, 45)) + 10.0 * two - 32.0 * home
			p.jaw = 0.55 * back * (1.0 - home)
			p.tail += Vector2(30, 6).lerp(Vector2(-14, -70), one) * back * (1.0 - home)
			p.fa.x += 22.0 * two * (1.0 - home)
		"tail":
			var fold := Kit.ease_io(Kit.span(t, 0, 28))
			var go_ := Kit.span(t, 38, 60)
			var home := Kit.ease_io(Kit.span(t, 62, 84))
			p.low += 0.3 * fold * (1.0 - home)
			p.tail = p.tail.lerp(Vector2(-88, -226 + sin(t * 0.9) * 4), fold).lerp(Vector2(-216, -10), Kit.ease_in(Kit.span(t, 33, 40))).lerp(Vector2(-158, -16), home)
			p.arch = lerpf(lerpf(lerpf(p.arch, -30, fold), 4.0, Kit.span(t, 33, 40)), -30, home)
			p.lean += (20.0 * fold - 8.0 * go_) * (1.0 - home)
			p.nod += Vector2(12, 12) * fold * (1.0 - home)
			p.spin = cos(TAU * Kit.ease_io(go_))
			p.a = p.a.lerp(Vector2(70, -60), fold * (1.0 - home))
			p.b = p.b.lerp(Vector2(66, -40), fold * (1.0 - home))
			p.cap = -14.0 * Kit.swell(go_)
		"potion":
			var dip := Kit.ease_io(Kit.span(t, 0, 11))
			var over := Kit.ease_in(Kit.span(t, 15, 27))
			var home := Kit.ease_io(Kit.span(t, 40, 62))
			p.a = p.a.lerp(Vector2(-58, -124), dip).lerp(Vector2(4, -214), Kit.swell(Kit.span(t, 15, 28))).lerp(Vector2(104, -122), over).lerp(Vector2(52, -98), home)
			p.lad = lerpf(lerpf(lerpf(-1.9, -3.7, dip), 0.35, over), -1.9, home)
			p.lean += -22.0 * dip * (1.0 - over) + 28.0 * over * (1.0 - home)
			p.ha += -0.16 * dip + 0.26 * over * (1.0 - home)
			p.tail += Vector2(-6, -60) * over * (1.0 - home)
			p.jaw = 0.4 * over * (1.0 - home)
		"spit":
			var on := Kit.ease_io(Kit.span(t, 0, 7)) * (1.0 - Kit.ease_io(Kit.span(t, 34, 56)))
			var rap := Kit.swell(fposmod(t - 3.5, 9.0) / 9.0) if t < 31.0 else 0.0
			p.a = p.a.lerp(Vector2(-54, -112 - 34 * rap), on)
			p.lad = lerpf(-1.9, -3.3 + 0.7 * rap, on)
			p.lean -= 14.0 * on
			p.ha -= 0.12 * on
			p.nod += Vector2(-8, 8 - rap * 6) * on
			p.b = p.b.lerp(Vector2(62, -120), on)
		"lullaby":
			var on := Kit.ease_io(Kit.span(t, 0, 16)) * (1.0 - Kit.ease_io(Kit.span(t, 100, 118)))
			var rock := sin(t * 0.17)
			var sing := Kit.ease_io(Kit.span(t, 46, 56)) * on
			p.a = p.a.lerp(Vector2(62 + rock * 14, -88 + absf(rock) * 5), on)
			p.b = p.b.lerp(Vector2(24 + rock * 14, -78 + absf(rock) * 5), on)
			p.lad = lerpf(-1.9, -0.35 + rock * 0.16, on)
			p.lean += (-6.0 + rock * 13.0) * on
			p.ha += (0.2 - 0.62 * sing) * on
			p.jaw = sing * (0.55 + 0.2 * sin(t * 0.3))
			p.tail += Vector2(0, -20 - 18 * rock) * on
		"stir":
			var on := Kit.ease_io(Kit.span(t, 4, 18))
			var a: float = t * (0.16 + 0.0011 * t)
			p.a = p.a.lerp(Vector2(76 + cos(a) * 17, -138 + sin(a) * 7), on)
			p.b = p.b.lerp(Vector2(70 + cos(a) * 17, -120 + sin(a) * 7), on)
			p.lad = lerpf(-1.9, 1.15 - cos(a) * 0.16, on)
			p.lean += (17.0 + cos(a) * 9.0) * on
			p.low += 0.05 * on
			p.nod += Vector2(-8 + cos(a - 0.6) * 5, 8 + sin(a - 0.6) * 3) * on
			p.ha += 0.14 * on
			p.tail += Vector2(14 * cos(a + 2.0), -34 - 24 * sin(a - 0.8)) * on
		"done":
			var on := Kit.swell(Kit.span(t, 0, 26))
			p.a = Vector2(76, -138).lerp(Vector2(84, -160), Kit.ease_out(Kit.span(t, 0, 10))).lerp(Vector2(52, -98), Kit.ease_io(Kit.span(t, 16, 26)))
			p.lad = lerpf(1.1, -0.5, Kit.ease_out(Kit.span(t, 0, 10)))
			p.jaw = 0.5 * on
			p.ha -= 0.16 * on
		"singed":
			var fall := Kit.overshoot(Kit.span(t, 0, 20))
			var up := Kit.ease_io(Kit.span(t, 104, 125))
			var on := fall * (1.0 - up)
			var shake := sin(t * 1.3) * 6.0 * Kit.swell(Kit.span(t, 96, 122))
			p.low += 0.36 * on
			p.lean += -36.0 * on + sin(t * 0.1) * 6.0 * on + shake
			p.nod += Vector2(-6 + sin(t * 0.1 - 0.7) * 9, 14 + cos(t * 0.2) * 3) * on
			p.ha += (-0.2 + sin(t * 0.1 - 1.0) * 0.14) * on
			p.jaw = 0.4 * on
			p.a = p.a.lerp(Vector2(44, -22), on)
			p.b = p.b.lerp(Vector2(-30, -18), on)
			p.lad = lerpf(-1.9, 0.2, on)
			p.fa += Vector2(40, -8 - 6 * sin(t * 0.2)) * on
			p.fb += Vector2(66, -4) * on
			p.tail += Vector2(-6, 6 - 22 * absf(sin(t * 0.13))) * on
			p.cap = -30.0 * Kit.swell(Kit.span(t, 0, 30))
		"boil":
			var up := Kit.ease_out(Kit.span(t, 0, 16))
			var hit := Kit.ease_in(Kit.span(t, 74, 83))
			var home := Kit.ease_io(Kit.span(t, 94, 112))
			var stamp := absf(sin(Kit.span(t, 0, 72) * 4.0 * PI))
			p.a = p.a.lerp(Vector2(58, -224 + 12 * stamp), up).lerp(Vector2(96, -40), hit).lerp(Vector2(52, -98), home)
			p.b = p.b.lerp(Vector2(-22, -222 + 12 * stamp), up).lerp(Vector2(74, -34), hit).lerp(Vector2(44, -84), home)
			p.lad = lerpf(lerpf(lerpf(-1.9, -1.2, up), 0.8, hit), -1.9, home)
			p.low += (0.1 - 0.1 * stamp) * up + 0.22 * hit * (1.0 - home)
			p.fa.y -= 24.0 * stamp * up * (1.0 - hit)
			p.ha -= 0.34 * up * (1.0 - hit)
			p.jaw = 0.75 * up * (1.0 - home)
			p.lean += -14.0 * up + 38.0 * hit - 24.0 * home
			p.tail += Vector2(10, -70) * up * (1.0 - hit)
			p.cap = -12.0 * stamp * up
		"phase":
			var on := Kit.overshoot(Kit.span(t, 8, 24)) * (1.0 - Kit.ease_io(Kit.span(t, 48, 64)))
			var suck := Kit.swell(Kit.span(t, 0, 16))
			var shake := sin(t * 2.1) * 2.5 * on
			p.low += 0.2 * suck
			p.lean += -10.0 * on + shake
			p.ha -= 0.5 * on
			p.jaw = clampf(on, 0.0, 1.1)
			p.a = p.a.lerp(Vector2(98, -176), on)
			p.b = p.b.lerp(Vector2(-64, -168), on)
			p.lad = lerpf(-1.9, -0.9, on)
			p.tail += Vector2(-20, -90 + shake * 3) * on
			p.cap = -44.0 * on
		"defeat":
			var on := Kit.ease_out(Kit.span(t, 0, 14))
			var shake := sin(t * 1.1) * 7.0 * Kit.span(t, 10, 60)
			p.a = p.a.lerp(Vector2(60, -214), on)
			p.b = p.b.lerp(Vector2(-40, -206), on)
			p.lad = lerpf(-1.9, -1.0 + shake * 0.05, on)
			p.lean += shake
			p.jaw = 0.9 * on
			p.ha -= 0.4 * on
			p.tail += Vector2(30, -80) * on
	return p

func _now(b: Dictionary) -> Dictionary:
	var p := _pose(b)
	var old: Dictionary = s.last if b.st == "defeat" else s.from
	var u := Kit.ease_io(Kit.span(b.t, 0, 9))
	if u < 1.0 and not old.is_empty():
		for key in p:
			p[key] = lerp(old[key], p[key], u)
	return p

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var b: Dictionary = s.boss
	for g in s.goo:
		_puddle(c, g)
	draw_warnings(c)
	if b.st == "boil":
		_streams(c, b)
	var order := []
	for h in s.heroes:
		order.append([h.y, 0, h])
	order.append([b.y, 1, b])
	order.append([s.pot.y, 2, s.pot])
	for k in s.strikes:
		order.append([k.y + 2.0, 3, k])
	for f in s.fx:
		if f.kind == "spout":
			order.append([f.y + 1.0, 4, f])
	order.sort_custom(func(p, q): return p[0] < q[0])
	for one in order:
		match one[1]:
			0: _hero(c, one[2])
			1: _boss(c, b)
			2: _pot(c)
			3: _strike(c, one[2])
			4: _spout(c, one[2])
	for f in s.fx:
		_effect(c, f)

func _hero(c: CanvasItem, h: Dictionary) -> void:
	Hero.draw(c, h, s.t)
	if h.st == "down":
		return
	if _stuck(h):
		for i in 4:
			var x: float = h.x + (i - 1.5) * 15.0
			var up := 9.0 + 7.0 * absf(sin(s.t * 0.2 + i))
			c.draw_line(Vector2(x - 3, h.y + 4), Vector2(x, h.y - up), GOO_DARK, 7)
			c.draw_line(Vector2(x - 3, h.y + 4), Vector2(x, h.y - up), GOO, 4)
	if s.sleepy[h.slot] > 0:
		for i in 3:
			var u := fposmod(s.t * 0.013 + i / 3.0, 1.0)
			_moon(c, Vector2(h.x + 24 + sin(u * 6 + i) * 9, h.y - h.z - 176 - u * 40), 4.0 + 6.0 * Kit.swell(u), 0.95 * Kit.swell(u))

func _moon(c: CanvasItem, at: Vector2, r: float, alpha := 1.0) -> void:
	var out := PackedVector2Array()
	for i in 9:
		out.append(at + Vector2.from_angle(-1.9 + 3.8 * i / 8.0) * r)
	for i in 7:
		out.append(at + Vector2(-r * 0.42, 0) + Vector2.from_angle(1.45 - 2.9 * i / 6.0) * r * Vector2(0.75, 0.86))
	c.draw_colored_polygon(out, Color(MOON, alpha))
	out.append(out[0])
	c.draw_polyline(out, Color(Kit.INK, alpha), 2)

func _blob(at: Vector2, rx: float, ry: float, n: int, wob: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 22:
		var a := TAU * i / 22.0
		var r := 1.0 + wob * (sin(a * 3.0 + n) + 0.7 * sin(a * 5.0 + n * 2.0 + s.t * 0.05))
		p.append(at + Vector2(cos(a) * rx, sin(a) * ry) * r)
	return p

func _puddle(c: CanvasItem, g: Dictionary) -> void:
	var t: float = g.t
	var k: float = Kit.overshoot(Kit.span(t, 0, 16)) * (1.0 - Kit.ease_in(Kit.span(t, g.life - 40, g.life)))
	if k < 0.06:
		return
	var at := Vector2(g.x, g.y)
	var r: float = g.r * k
	var wob := 0.05 + 0.08 * (1.0 - Kit.span(t, 0, 40))
	c.draw_colored_polygon(_blob(at + Vector2(0, 4), r + 4, r * 0.36 + 4, g.n, wob), Kit.INK)
	c.draw_colored_polygon(_blob(at + Vector2(0, 2), r, r * 0.36, g.n, wob), GOO_DARK)
	c.draw_colored_polygon(_blob(at - Vector2(0, 2), r * 0.92, r * 0.3, g.n, wob), GOO)
	c.draw_colored_polygon(_blob(at + Vector2(-r * 0.3, -r * 0.13), r * 0.32, r * 0.06, g.n, wob), GOO.lightened(0.6))
	for i in 3:
		var u := fposmod(s.t * 0.016 + Kit.noise(g.n + i), 1.0)
		var q := at + Vector2((Kit.noise(g.n * 3 + i) - 0.5) * r * 1.3, (Kit.noise(g.n + i * 7) - 0.5) * r * 0.36)
		if u < 0.8:
			Kit.disc(c, q - Vector2(0, u * 7), 2.0 + 7.0 * u * k, GOO.lightened(0.2), 2)
		else:
			c.draw_arc(q - Vector2(0, 6), 7.0 + 26.0 * (u - 0.8), 0, TAU, 12, Color(GOO.lightened(0.5), (1.0 - u) * 5.0), 2)

## Boil: the brew runs out of the pot along the two bad lanes, so the dry one is seen long before the spouts.
func _streams(c: CanvasItem, b: Dictionary) -> void:
	var run := Kit.ease_io(Kit.span(b.t, 14, 66))
	if run <= 0.02 or s.strikes.is_empty():
		return
	var lanes := {}
	for k in s.strikes:
		if k.name == "boil":
			lanes[k.y] = true
	for y: float in lanes:
		var left: float = lerpf(s.pot.x, 10.0, run)
		var right: float = lerpf(s.pot.x, 950.0, run)
		if right - left < 50.0:
			continue
		var top := PackedVector2Array()
		var low := PackedVector2Array()
		for i in 21:
			var u := i / 20.0
			var fat := 17.0 * sqrt(maxf(sin(u * PI), 0.02)) + 2.0 * sin(i * 1.7 + s.t * 0.12)
			var x := lerpf(left, right, u)
			top.append(Vector2(x, y - fat))
			low.append(Vector2(x, y + fat))
		low.reverse()
		var all := top + low
		c.draw_colored_polygon(all, GOO_DARK.lerp(GOO, 0.35 + 0.25 * sin(b.t * 0.4)))
		all.append(all[0])
		c.draw_polyline(all, Kit.INK, 3)
		for i in 16:
			var u := fposmod(b.t * 0.035 + Kit.noise(i), 1.0)
			var q := Vector2(lerpf(left, right, 0.06 + 0.88 * Kit.noise(i + 40)), y + (Kit.noise(i + 80) - 0.5) * 18)
			var big := 3.0 + 9.0 * Kit.span(b.t, 30, 82)
			c.draw_circle(q, big * u, GOO)

func _boss(c: CanvasItem, b: Dictionary) -> void:
	var p := _now(b)
	var t: float = b.t
	var at := Vector2(b.x, b.y)
	var face: float = b.dir if s.over != "" else s.face
	var size := 1.0
	if b.st == "intro":
		at.x += 350.0 * (1.0 - (Kit.span(t, 0, 116) + 0.022 * sin(t * 0.22)) if t < 116 else 0.0)
	if b.st == "defeat":
		if t >= 74:
			_lizard(c, b)
			return
		size = 1.0 - 0.8 * Kit.ease_in(Kit.span(t, 34, 74))
	var recoil: float = maxf(b.flash - 1, 0.0) * 2.2
	p.lean -= recoil if b.st != "stir" else -recoil
	face *= p.spin
	if absf(face) < 0.22:
		face = 0.22 if face >= 0.0 else -0.22
	Kit.shadow(c, at, 190 * size)
	c.draw_set_transform(at, 0.0, Vector2(face * size, size))
	_body(c, b, p)
	c.draw_set_transform(Vector2.ZERO)
	if b.st == "tail" and t > 37 and t < 66:
		_sweep(c, at, t)
	if b.st == "claw":
		for one in [[28.0, -112.0], [44.0, -100.0]]:
			var u := Kit.span(t, one[0], one[0] + 13)
			if u > 0.0 and u < 1.0:
				_scratch(c, at + Vector2(b.dir * 84, one[1]), b.dir, u)
	if b.st == "singed":
		for i in 6:
			var u := fposmod(t * 0.017 + i / 6.0, 1.0)
			c.draw_circle(at + Vector2(sin(i * 2.0 + u * 3.0) * 30, -120 - u * 110), 5 + 13 * u, Color(0.16, 0.13, 0.2, 0.62 * (1.0 - u) * Kit.span(t, 6, 20)))
		for i in 4:
			var a: float = t * 0.11 + i * TAU / 4
			_moon(c, at + Vector2(-b.dir * 14 + cos(a) * 50, -196 + sin(a) * 13), 9)
	if b.st == "lullaby" and t > 16 and t < 112:
		for i in 6:
			var u := fposmod(t * 0.016 + i / 6.0, 1.0)
			_moon(c, at + Vector2(b.dir * (60 + u * 90) + sin(u * 7 + i) * 14, -168 - u * 58), 5 + 7 * Kit.swell(u), Kit.swell(u))

func _sweep(c: CanvasItem, at: Vector2, t: float) -> void:
	var u := Kit.span(t, 37, 66)
	for ring in 3:
		var p := PackedVector2Array()
		var from := TAU * Kit.ease_io(Kit.span(t, 38, 60)) + PI
		for i in 15:
			var a := from - i * 0.13 - ring * 0.05
			p.append(at + Vector2(cos(a) * (214 - ring * 16), sin(a) * (45 - ring * 5) - 9))
		c.draw_polyline(p, Color(CREAM, (0.8 - ring * 0.22) * (1.0 - u)), 13.0 - ring * 3.0)
	for i in 16:
		var a := TAU * i / 16.0
		c.draw_circle(at + Vector2(cos(a) * (150 + 90 * u), sin(a) * (30 + 22 * u) - 12 * u), (13.0 - 8.0 * u) * (0.6 + Kit.noise(i)), Color(0.78, 0.72, 0.84, 0.55 * (1.0 - u)))

func _scratch(c: CanvasItem, at: Vector2, dir: float, u: float) -> void:
	for i in 4:
		var p := PackedVector2Array()
		for j in 9:
			var a := lerpf(-1.7, 1.1, j / 8.0 * minf(u * 2.6, 1.0))
			p.append(at + Vector2(dir * (cos(a) * (72 - i * 13)), sin(a) * (66 - i * 9) + i * 4))
		c.draw_polyline(p, Color(Kit.INK, 1.0 - u), 8.0 * (1.0 - u) + 1.0)
		c.draw_polyline(p, Color(CREAM, 1.0 - u), 5.0 * (1.0 - u) + 0.5)

func _col(col: Color) -> Color:
	var b: Dictionary = s.boss
	if b.flash > 3:
		return Color.WHITE
	if b.st == "singed":
		return col.lerp(Color("2c2733"), 0.84 * (1.0 - Kit.span(b.t, 100, 122)))
	return col

func _body(c: CanvasItem, b: Dictionary, p: Dictionary) -> void:
	var hide := _col(HIDE)
	var far := _col(HIDE.darkened(0.3))
	var tan := _col(BELLY)
	var low: float = p.low
	var lean: float = p.lean
	var hip := Vector2(-14 + lean * 0.15, -72 + low * 90)
	var chest := Vector2(10 + lean * 0.75, -124 + low * 118)
	var nod: Vector2 = p.nod
	var head := chest + Vector2(26 + lean * 0.25, -48) + nod
	var foot_a: Vector2 = p.fa
	var foot_b: Vector2 = p.fb
	_tail(c, hip + Vector2(-20, 14), p.tail, p.arch, hide, tan)
	_arm(c, chest + Vector2(12, 4), p.b, far, 15)
	_leg(c, hip + Vector2(-10, 16), foot_b + Vector2(0, -9), far)
	Kit.limb(c, hip, chest, 43, 34, hide, 4)
	c.draw_circle(hip + Vector2(17, 3), 26, tan)                       # the pale belly, in folds
	c.draw_circle(chest + Vector2(12, 5), 21, tan)
	c.draw_colored_polygon(PackedVector2Array([hip + Vector2(-8, 6), hip + Vector2(43, 5), chest + Vector2(33, 5), chest + Vector2(-8, 4)]), tan)
	for i in 5:
		var m := (hip + Vector2(20, 18)).lerp(chest + Vector2(14, -6), i / 4.0)
		c.draw_arc(m + Vector2(0, -16), 24 - i * 1.5, 0.75, 2.3, 7, tan.darkened(0.22), 2.5)
	_leg(c, hip + Vector2(14, 20), foot_a + Vector2(0, -9), hide)
	Kit.limb(c, chest + Vector2(2, -14), head + Vector2(-8, 8), 24, 20, hide, 4)
	c.draw_colored_polygon(PackedVector2Array([chest + Vector2(12, -4), chest + Vector2(31, -2), head + Vector2(12, 18), head + Vector2(-2, 20)]), tan)
	_quilt(c, chest, hip, lean)
	_head(c, b, head, p)
	var hand: Vector2 = p.a
	var ang: float = p.lad
	_ladle(c, hand, ang, b)
	_arm(c, chest + Vector2(-2, 2), hand, hide, 18)

func _leg(c: CanvasItem, from: Vector2, foot: Vector2, col: Color) -> void:
	var knee := (from + foot) * 0.5 + Vector2(12, 0)
	Kit.limb(c, from, knee, 21, 17, col, 4)
	Kit.limb(c, knee, foot, 16, 11, col, 4)
	Kit.limb(c, foot, foot + Vector2(18, 2), 10, 8, col, 3)
	for i in 3:
		var q := foot + Vector2(13 + i * 7, 6 - i)
		Kit.shape(c, PackedVector2Array([q + Vector2(-3, -4), q + Vector2(11, 3), q + Vector2(-3, 4)]), _col(CREAM), 2)

func _arm(c: CanvasItem, from: Vector2, hand: Vector2, col: Color, thick: float) -> void:
	var reach := from + (hand - from).limit_length(122.0)
	var elbow := Kit.joint(from, reach, 60, 64, -1)
	Kit.limb(c, from, elbow, thick, thick * 0.8, col, 3.5)
	Kit.limb(c, elbow, reach, thick * 0.8, thick * 0.55, col, 3.5)
	var d := (reach - elbow).normalized()
	for i in [-1, 0, 1]:
		var a := reach + d.rotated(i * 0.6) * 8
		var tip := reach + d.rotated(i * 0.42) * 25
		var side := d.orthogonal() * 4.5
		Kit.shape(c, PackedVector2Array([a + side, tip, a - side]), _col(CREAM), 2)
	Kit.disc(c, reach, thick * 0.62, col, 3)

func _tail(c: CanvasItem, root: Vector2, tip: Vector2, arch: float, hide: Color, tan: Color) -> void:
	var a := root.lerp(tip, 0.4) + Vector2(-18, -arch * 0.9)
	var z := root.lerp(tip, 0.78) + Vector2(-20, arch * 0.7)
	a.y = minf(a.y, -14.0)
	var n := 11
	var pts := PackedVector2Array()
	for i in n + 1:
		var u := float(i) / n
		var q := root * pow(1 - u, 3) + a * 3 * u * pow(1 - u, 2) + z * 3 * u * u * (1 - u) + tip * u * u * u
		q.y = minf(q.y + sin(s.t * 0.09 - u * 3.5) * 5.0 * u, -lerpf(26, 6, u))
		pts.append(q)
	for i in n:
		var r := lerpf(30, 6, float(i) / n)
		c.draw_circle(pts[i], r + 4, Kit.INK)
		c.draw_line(pts[i], pts[i + 1], Kit.INK, r * 2 + 4)
	for i in range(1, n):                                               # the saw of scales on the back
		var d := (pts[i + 1] - pts[i - 1]).normalized()
		var up := d.orthogonal()
		if up.y > 0.0 and absf(d.x) > 0.4 or absf(d.x) <= 0.4 and up.x > 0.0:
			up = -up
		var r := lerpf(30, 6, float(i) / n)
		Kit.shape(c, PackedVector2Array([pts[i] + up * (r - 4) - d * 9, pts[i] + up * (r + 13), pts[i] + up * (r - 4) + d * 9]), hide.darkened(0.35), 3)
	for i in n:
		var r := lerpf(30, 6, float(i) / n)
		c.draw_circle(pts[i], r, hide)
		c.draw_line(pts[i], pts[i + 1], hide, r * 1.86)
	c.draw_circle(pts[n], 6, hide)
	for i in range(1, n):
		var r := lerpf(30, 6, float(i) / n)
		c.draw_line(pts[i] + Vector2(r * 0.1, r * 0.62), pts[i] + Vector2(-r * 0.7, r * 0.5), tan.darkened(0.1), r * 0.32)
		c.draw_circle(pts[i] + Vector2(-r * 0.2, -r * 0.36), r * 0.26, hide.lightened(0.2))

## The cradle quilt: patches between four corners, the hem swinging after the body.
func _quilt(c: CanvasItem, chest: Vector2, hip: Vector2, lean: float) -> void:
	var swing := sin(s.t * 0.07 - 0.8) * 4.0 - lean * 0.4
	var a := chest + Vector2(18, -31)
	var z := chest + Vector2(-34, -20)
	var a2 := chest + Vector2(16 + swing * 0.3, 34)
	var z2 := hip + Vector2(-58 + swing, 12)
	var edge := PackedVector2Array([a, chest + Vector2(-12, -38), z, (z + z2) * 0.5 + Vector2(-9, 0), z2, (z2 + a2) * 0.5 + Vector2(0, 16), a2])
	Kit.shape(c, edge, _col(PATCH[0]).darkened(0.2), 7)
	for j in 3:
		for i in 4:
			var q := PackedVector2Array()
			for corner in [[0, 0], [1, 0], [1, 1], [0, 1]]:
				var u: float = (i + corner[0]) / 4.0
				var v: float = (j + corner[1]) / 3.0
				q.append(a.lerp(z, u).lerp(a2.lerp(z2, u), v) + Vector2(-9 * sin(v * PI) * u, 12 * sin(u * PI) * v - 7 * sin(u * PI) * (1 - v)))
			var col := _col(PATCH[(i * 2 + j * 3 + i / 2) % 5])
			c.draw_colored_polygon(q, col)
			c.draw_line(q[0], q[1], Color(Kit.INK, 0.55), 2)
			c.draw_line(q[0], q[3], Color(Kit.INK, 0.55), 2)
			if (i + j) % 3 == 0:
				c.draw_circle((q[0] + q[2]) * 0.5, 3.5, col.darkened(0.3))
	Kit.disc(c, a + Vector2(3, 6), 7, _col(MOON), 3)                    # the button at the throat

func _ladle(c: CanvasItem, hand: Vector2, ang: float, b: Dictionary) -> void:
	var d := Vector2.from_angle(ang)
	var tip := hand + d * 62
	Kit.limb(c, hand - d * 26, tip, 4, 4, _col(WOOD), 3)
	var side := d.orthogonal()
	if side.y < 0.0:
		side = -side
	if b.st == "stir" and b.t > 12:
		return                                                              # its bowl is in the brew
	var bowl := PackedVector2Array()
	for i in 9:
		var a := PI * i / 8.0
		bowl.append(tip + d * (12 + cos(a) * 17) + side * (sin(a) * 15 - 3))
	Kit.shape(c, bowl, _col(WOOD.darkened(0.15)), 3)
	if b.st == "potion" and b.t > 9 and b.t < 27:
		Kit.disc(c, tip + d * 12 - side * 6, 13, GOO, 3)

func _head(c: CanvasItem, b: Dictionary, at: Vector2, p: Dictionary) -> void:
	var a: float = p.ha
	var jaw: float = p.jaw
	var hide := _col(HIDE)
	var t: float = b.t
	c.draw_circle(at, 29, Kit.INK)
	var low := PackedVector2Array()
	for q in [Vector2(-8, 2), Vector2(34, 2), Vector2(84, -3), Vector2(90, 3), Vector2(62, 10), Vector2(22, 17), Vector2(-8, 16)]:
		low.append(at + (Vector2(2, 6) + q.rotated(jaw * 0.62)).rotated(a))
	if jaw > 0.08:
		c.draw_colored_polygon(PackedVector2Array([at + Vector2(6, 4).rotated(a), at + Vector2(72, 1).rotated(a), at + (Vector2(2, 6) + Vector2(64, 2).rotated(jaw * 0.62)).rotated(a)]), Color("8c2f3f"))
	Kit.shape(c, low, _col(BELLY.darkened(0.08)), 4)
	for x in [40, 56, 72]:
		if jaw > 0.05:
			var q := Vector2(x, 0)
			var tooth := PackedVector2Array()
			for o in [Vector2(-4, 2), Vector2(0, -8), Vector2(4, 2)]:
				tooth.append(at + (Vector2(2, 6) + (q + o).rotated(jaw * 0.62)).rotated(a))
			Kit.shape(c, tooth, Color.WHITE, 2)
	for x in [34, 47, 60, 73, 84]:
		var tooth := PackedVector2Array()
		for o in [Vector2(-5, 0), Vector2(5, 0), Vector2(0, 11)]:
			tooth.append(at + (Vector2(x, 2) + o).rotated(a))
		Kit.shape(c, tooth, Color.WHITE, 2)
	var top := PackedVector2Array()
	for q in [Vector2(-20, -16), Vector2(2, -26), Vector2(26, -20), Vector2(42, -11), Vector2(68, -11), Vector2(78, -18), Vector2(90, -17), Vector2(96, -8), Vector2(93, 3), Vector2(66, 5), Vector2(44, 2), Vector2(24, 9), Vector2(-14, 18)]:
		top.append(at + q.rotated(a))
	Kit.shape(c, top, hide, 4)
	c.draw_circle(at + Vector2(-4, 0).rotated(a), 23, hide)
	c.draw_line(at + Vector2(30, -13).rotated(a), at + Vector2(68, -7).rotated(a), hide.lightened(0.25), 5)
	c.draw_circle(at + Vector2(86, -11).rotated(a), 3, Kit.INK)
	for i in 5:
		c.draw_circle(at + Vector2(2 + (i % 3) * 13, 1 + (i / 3) * 7 - i).rotated(a), 2.5, hide.darkened(0.3))
	# the eye under its heavy lid, and a small gold spectacle on the snout
	var e := at + Vector2(25, -21).rotated(a)
	Kit.disc(c, e, 13, hide, 3.5)
	var shut: bool = b.st == "lullaby" or b.st == "singed" and fposmod(t, 34.0) < 7.0 or b.st == "idle" and s.t % 170 < 7
	if shut:
		c.draw_arc(e + Vector2(2, -2), 8, 0.3, 2.8, 8, Kit.INK, 3.5)
	else:
		var glow: Color = Color.WHITE if b.st == "singed" else [Color("ffe36b"), Color("ffb13d"), Color("ff5a3d")][s.phase - 1]
		c.draw_circle(e + Vector2(2, 0), 8.5, Kit.INK)
		c.draw_circle(e + Vector2(2, 0), 7, glow)
		c.draw_line(e + Vector2(4, -5), e + Vector2(4, 5), Kit.INK, 3)
		if b.st != "singed":
			c.draw_line(e + Vector2(-9, -8), e + Vector2(12, -4), hide.darkened(0.35), 6)
	c.draw_arc(at + Vector2(54, -17).rotated(a), 9, 0, TAU, 16, Kit.INK, 5)
	c.draw_arc(at + Vector2(54, -17).rotated(a), 9, 0, TAU, 16, _col(Color("ffcf4a")), 2.5)
	c.draw_line(at + Vector2(45, -18).rotated(a), e + Vector2(9, 2), _col(Color("ffcf4a")), 3)
	var lift: float = p.cap
	var lean: float = p.lean
	_cap(c, at + Vector2(-13, -24).rotated(a), lift, lean, 1.0)

## The nightcap: a chain that falls backward and arrives late.
func _cap(c: CanvasItem, at: Vector2, lift: float, lean: float, size: float) -> void:
	var pts := [at]
	for i in range(1, 7):
		var late := sin(s.t * 0.07 - i * 0.55) * i * 0.9 + lean * 0.05 * i
		pts.append(at + Vector2(-9.5 * i - late, -30 * sin(i / 6.0 * PI * 0.62) + i * i * 1.35 + lift * i * 0.32) * size)
	for i in 6:
		c.draw_line(pts[i], pts[i + 1], Kit.INK, (lerpf(21, 7, i / 6.0) * 2 + 7) * size)
		c.draw_circle(pts[i + 1], (lerpf(21, 7, (i + 1) / 6.0) + 3) * size, Kit.INK)
	for i in 6:
		var col := _col(CAP if i % 2 == 0 else CREAM)
		c.draw_line(pts[i], pts[i + 1], col, lerpf(21, 7, i / 6.0) * 2 * size)
		c.draw_circle(pts[i + 1], lerpf(21, 7, (i + 1) / 6.0) * size, col)
	Kit.limb(c, at + Vector2(-20, 4) * size, at + Vector2(16, -2) * size, 8 * size, 7 * size, _col(CREAM), 3)
	_moon(c, pts[6] + Vector2(-3, 11) * size, 13 * size)

func _pot(c: CanvasItem) -> void:
	var b: Dictionary = s.boss
	var pot: Dictionary = s.pot
	var t: float = b.t
	var at := Vector2(pot.x, pot.y)
	var w: float = pot.walk
	var walking: float = s.pace if b.st == "idle" else 0.0
	var heat := 0.0
	var fat := 0.02 * sin(s.t * 0.12)
	var z := 0.0
	var tip := 0.0
	if b.st == "intro":
		at.x += 400.0 * (1.0 - Kit.ease_io(Kit.span(t, 6, 126)))
		w = t * 0.3
		walking = 1.0 - Kit.span(t, 112, 126)
	match b.st:
		"stir", "done":
			heat = Kit.span(t, 6, 80) if b.st == "stir" else 1.0
			fat += (0.05 + 0.08 * heat) * absf(sin(t * (0.1 + 0.1 * heat)))
		"spit":
			fat += 0.24 * Kit.ease_io(Kit.span(t, 4, 28)) * (1.0 - Kit.ease_out(Kit.span(t, 28, 33))) - 0.2 * Kit.swell(Kit.span(t, 29, 46))
			z = 34.0 * Kit.swell(Kit.span(t, 28, 46))
			heat = 0.5 * Kit.swell(Kit.span(t, 0, 50))
		"boil":
			fat += (0.1 + 0.1 * absf(sin(t * 0.4))) * Kit.span(t, 6, 30) * (1.0 - Kit.span(t, 90, 110))
			heat = Kit.swell(Kit.span(t, 0, 110))
		"defeat":
			tip = 1.75 * Kit.overshoot(Kit.span(t, 10, 40)) + 0.06 * sin(t * 0.3) * (1.0 - Kit.span(t, 40, 80))
	var kick := 1.0 - Kit.ease_out(Kit.span(pot.kick, 0, 20))
	var rock := sin(w) * 0.13 * walking + sin(pot.kick * 0.9) * 0.2 * kick
	z += absf(sin(w)) * 7.0 * walking
	if tip > 0.0:
		var away := signf(at.x - b.x) if absf(at.x + signf(at.x - b.x) * 170.0 - 480.0) < 470.0 else -signf(at.x - b.x)
		_spill(c, at, away, t)
		rock = tip * away
	Kit.shadow(c, at, 104, z)
	var glow := GOO.lerp(HOT, heat)
	c.draw_set_transform(at + Vector2(0, -z), rock, Vector2(1.0 + fat, 1.0 - fat * 0.7))
	for i in [-1, 1, 0]:                                                    # three stout legs
		var lift := maxf(sin(w + i * 2.1), 0.0) * 9.0 * walking
		Kit.limb(c, Vector2(i * 25, -20), Vector2(i * 30, -6 - lift), 9, 7, IRON.darkened(0.25 if i != 0 else 0.1), 3)
	var side := PackedVector2Array()
	for i in 17:
		var a := lerpf(-0.42, PI + 0.42, i / 16.0)
		side.append(Vector2(cos(a) * 46, -48 + sin(a) * 38))
	Kit.shape(c, side, IRON if pot.kick > 4 else Color.WHITE, 4)
	c.draw_arc(Vector2(0, -48), 37, 0.5, 1.5, 9, IRON.darkened(0.3), 9)
	c.draw_arc(Vector2(0, -48), 35, 2.5, 3.4, 7, IRON.lightened(0.35), 6)
	if heat > 0.05:
		c.draw_arc(Vector2(0, -48), 40, 0.35, PI - 0.35, 14, Color(HOT, 0.75 * heat), 7)      # the iron itself gets hot from below
	for x in [-14, 14]:
		c.draw_circle(Vector2(x, -44), 6, Kit.INK)
		c.draw_circle(Vector2(x, -44), 3.5, glow)
	var mood := 1.0 if heat > 0.3 else 0.0
	c.draw_arc(Vector2(0, -28 - mood * 4), 8 + 2 * mood, PI + 0.4 - PI * mood, TAU - 0.4 - PI * mood, 8, Kit.INK, 3.5)
	for q in [[52.0, 15.0, IRON.lightened(0.1), true], [42.0, 9.0, GOO_DARK.lerp(Color("c4501e"), heat), false], [38.0, 6.5, glow, false]]:
		var ring := PackedVector2Array()
		for i in 20:
			var a := TAU * i / 20.0
			ring.append(Vector2(cos(a) * q[0], -72 + sin(a) * q[1]))
		if q[3]:
			Kit.shape(c, ring, q[2], 4)
		else:
			c.draw_colored_polygon(ring, q[2])
	if tip < 0.3:
		for i in 5:
			var u := fposmod(s.t * (0.02 + 0.025 * heat) + Kit.noise(i + 3), 1.0)
			Kit.disc(c, Vector2((Kit.noise(i) - 0.5) * 62, -73 - 5 * u), (3.0 + 6.0 * u) * (1.0 + 0.6 * heat), glow.lightened(0.25), 2)
	c.draw_set_transform(Vector2.ZERO)
	if tip > 0.3:
		return
	for i in 6:                                                             # steam: more and warmer as it heats
		var u := fposmod(s.t * (0.008 + 0.008 * heat) + i / 6.0, 1.0)
		var q := at + Vector2(sin(u * 5.0 + i * 1.7) * (8 + 20 * u), -84 - z - u * (80 + 60 * heat))
		c.draw_circle(q, 5 + 15 * u, Color(glow.lightened(0.65), (0.34 + 0.2 * heat) * (1.0 - u) * minf(u * 6.0, 1.0)))
	if b.st == "stir":                                                      # rays: hit me now
		for i in 8:
			var d := Vector2.from_angle(PI + PI * i / 7.0)
			var beat := fposmod(t * (0.03 + 0.03 * heat), 1.0)
			c.draw_line(at + Vector2(0, -74) + d * (56 + 16 * beat), at + Vector2(0, -74) + d * (66 + 30 * beat), Color(HOT, heat * (1.0 - beat)), 5)

func _spill(c: CanvasItem, at: Vector2, away: float, t: float) -> void:
	var u := Kit.ease_out(Kit.span(t, 22, 84))
	if u <= 0.02:
		return
	var q := at + Vector2(away * (52 + 60 * u), 6)
	c.draw_colored_polygon(_blob(q + Vector2(0, 3), 104 * u + 4, 27 * u + 4, 5, 0.06), Kit.INK)
	c.draw_colored_polygon(_blob(q, 104 * u, 27 * u, 5, 0.06), GOO_DARK)
	c.draw_colored_polygon(_blob(q - Vector2(0, 3), 96 * u, 22 * u, 5, 0.06), GOO)

## The end: steam, and a very small lizard in a very big cap.
func _lizard(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	var pot_x: float = s.pot.x
	var way := 1.0 if pot_x < b.x else -1.0                               # runs away from the tipped pot, never behind it
	var run := Kit.span(t, 138, 200)
	var x: float = b.x + way * run * run * 700.0
	var hop := 20.0 * Kit.swell(Kit.span(t, 122, 138)) + absf(sin(t * 0.7)) * 7.0 * minf(run * 8.0, 1.0)
	var look := -way if t > 94 and t < 118 else way                       # looks round once before running
	var turn := look
	for one in [94.0, 118.0]:
		if absf(t - one) < 4.0:
			turn = look * maxf(absf(t - one) / 4.0, 0.25)
	Kit.shadow(c, Vector2(x, b.y), 74, hop)
	c.draw_set_transform(Vector2(x, b.y - hop), 0.0, Vector2(turn, 1.0))
	var wig := sin(t * 0.5) * 7.0
	var tail := PackedVector2Array([Vector2(-14, -14), Vector2(-32, -9 + wig * 0.3), Vector2(-48, -13 - wig * 0.6), Vector2(-64, -20 + wig)])
	for i in 3:
		Kit.limb(c, tail[i], tail[i + 1], 8 - i * 2.2, 5.8 - i * 2.0, HIDE, 2.5)
	for i in 2:
		for side in [0.0, PI]:
			var a: float = t * 0.75 * minf(run * 30.0, 1.0) + side
			Kit.limb(c, Vector2(-10 + i * 22, -10), Vector2(-10 + i * 22 + cos(a + i) * 9, -2 - maxf(sin(a + i), 0) * 5), 4, 3, HIDE.darkened(0.2), 2)
	Kit.limb(c, Vector2(-12, -15), Vector2(12, -17), 10, 9, HIDE, 3)
	c.draw_line(Vector2(-10, -8), Vector2(12, -10), BELLY, 5)
	Kit.limb(c, Vector2(18, -26), Vector2(36, -23), 10, 6, HIDE, 3)
	c.draw_circle(Vector2(24, -30), 5.5, Kit.INK)
	c.draw_circle(Vector2(24, -30), 4.5, Color("ffe36b"))
	c.draw_line(Vector2(25, -33), Vector2(25, -27), Kit.INK, 2)
	var drop := -70.0 * (1.0 - Kit.ease_in(Kit.span(t, 76, 90))) + 9.0 * Kit.swell(Kit.span(t, 90, 100))
	_cap(c, Vector2(14, -38 + drop), -14.0 * run - drop * 0.3, 60.0 * run, 0.72)
	c.draw_set_transform(Vector2.ZERO)
	for i in 14:
		var u := Kit.span(t, 70 + i * 0.8, 112 + i * 1.5)
		if u < 1.0:
			var d := Vector2.from_angle(TAU * i / 14.0) * Vector2(1.0, 0.7) * (20 + 76 * Kit.ease_out(u))
			c.draw_circle(Vector2(b.x, b.y - 52) + d - Vector2(0, 40 * u), 30.0 * (1.0 - u) + 4, Color(CREAM if i % 2 == 0 else GOO.lightened(0.5), 0.85 * (1.0 - u)))
	if run > 0.02 and run < 1.0:
		for i in 5:
			var u := fposmod(t * 0.06 + i / 5.0, 1.0)
			c.draw_circle(Vector2(x - way * (30 + u * 60), b.y - u * 12), 7 * (1.0 - u) + 2, Color(0.8, 0.74, 0.86, 0.6 * (1.0 - u)))

func _strike(c: CanvasItem, k: Dictionary) -> void:
	var m: Dictionary = table()[k.name]
	var at := Vector2(k.x, k.y)
	var live: bool = k.t > m.warn
	if k.name in ["potion", "spit"] and not live:
		var u := Kit.span(k.t, 27 if k.name == "potion" else 31, m.warn)
		if u <= 0.0:
			return
		var src: Vector2 = k.src
		var pos := src.lerp(at, u) - Vector2(0, 150.0 * Kit.swell(u) * (1.0 - 0.25 * u))
		var next := src.lerp(at, u + 0.04) - Vector2(0, 150.0 * Kit.swell(minf(u + 0.04, 1.0)) * (1.0 - 0.25 * u))
		var d := (next - pos).normalized()
		var r := 19.0 if k.name == "potion" else 13.0
		Kit.shadow(c, at, 30 + 50 * u, 90 * (1.0 - u))
		for i in 4:
			Kit.disc(c, pos - d * (r + 9 + i * 13) + d.orthogonal() * sin(k.t * 0.5 + i * 2) * 5, r * (0.52 - i * 0.1), GOO, 2.5)
		var side := d.orthogonal()
		Kit.shape(c, PackedVector2Array([pos + d * r * 1.3, pos + d * r * 0.7 + side * r * 0.85, pos - d * r * 0.5 + side * r * 0.8, pos - d * r * 1.7, pos - d * r * 0.5 - side * r * 0.8, pos + d * r * 0.7 - side * r * 0.85]), GOO, 4)
		c.draw_circle(pos + Vector2(-r * 0.2, -r * 0.3), r * 0.36, GOO.lightened(0.6))
	elif k.name == "lullaby" and live:
		var way := signf(k.vx)
		var u := Kit.span(k.t, m.warn, m.warn + m.live)
		var a := 1.0 - Kit.ease_in(u)
		for i in 4:
			var p := PackedVector2Array()
			for j in 13:
				var v := lerpf(-1.0, 1.0, j / 12.0)
				p.append(at + Vector2(way * ((1.0 - v * v) * 34 - i * 25 + 6) - v * 10, v * (52 - i * 5) - 46 + 4 * sin(k.t * 0.3 + i)))
			c.draw_polyline(p, Color(Kit.INK, a * (0.8 - i * 0.18)), 12 - i * 2)
			c.draw_polyline(p, Color(MOON if i % 2 == 0 else Color("c9b6ff"), a), 7 - i)
		for i in 3:
			_moon(c, at + Vector2(-way * i * 26, -104 - 12 * sin(k.t * 0.2 + i)), 10 - i * 2, a)

func _spout(c: CanvasItem, f: Dictionary) -> void:
	var age: float = s.t - f.t0
	if age > 30.0:
		return
	var h := 128.0 * Kit.ease_out(Kit.span(age, 0, 9)) * (1.0 - Kit.ease_in(Kit.span(age, 14, 30)))
	var w := 30.0 + 10.0 * Kit.span(age, 6, 30)
	if h < 8.0:
		return
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in 8:
		var u := i / 7.0
		var y: float = f.y + 6.0 - u * h
		var fat := w * (0.62 + 1.0 * pow(1.0 - u, 4) + 0.35 * u * u)
		left.append(Vector2(f.x - fat + 4.0 * sin(u * 9.0 - age * 0.6), y))
		right.append(Vector2(f.x + fat + 4.0 * sin(u * 8.0 - age * 0.6 + 2.0), y))
	right.reverse()
	Kit.shape(c, left + right, GOO, 4)
	for i in 3:
		var x: float = f.x + (i - 1) * w * 0.42
		c.draw_line(Vector2(x, f.y - 6), Vector2(x + 4 * sin(age * 0.4 + i), f.y - h * (0.6 + 0.12 * i)), GOO.lightened(0.55) if i == 0 else GOO_DARK, 8 - i * 2)
	for side in [-1.0, 1.0]:                                                # the crest breaks and falls to both sides
		var top := Vector2(f.x + side * w * 0.5, f.y - h)
		var out := top + Vector2(side * (14 + age * 1.3), -10 + age * 0.9)
		var end := out + Vector2(side * 13, 14 + age * 1.5)
		Kit.limb(c, top, out, 13, 10, GOO, 3)
		Kit.limb(c, out, end, 10, 5, GOO, 3)
	for i in 3:
		Kit.disc(c, Vector2(f.x + (i - 1) * w * 0.6, f.y - h - 7 + sin(i * 2.0 + age * 0.5) * 6), 15 - absf(i - 1) * 3, GOO.lightened(0.3), 3)

func _drops(c: CanvasItem, at: Vector2, age: float, n: int, power: float, seed_n: int) -> void:
	for i in n:
		var v := Vector2((Kit.noise(seed_n + i) - 0.5) * 11.0, -3.0 - 7.5 * Kit.noise(seed_n + i + 50)) * power
		var pos := at + v * age + Vector2(0, 0.3 * age * age)
		if pos.y < at.y + 12.0 + 90.0 * maxf(power - 1.0, 0.0):
			Kit.disc(c, pos, (7.0 - age * 0.13) * (0.5 + 0.7 * Kit.noise(i + 9)), GOO.lightened(0.2 * (i % 2)), 2.5)

func _effect(c: CanvasItem, f: Dictionary) -> void:
	var age: float = s.t - f.t0
	var at := Vector2(f.x, f.y)
	var n: int = f.t0
	match f.kind:
		"hit":
			Kit.burst(c, at, age, 38, Color("fff1b8"), n)
		"gold":
			Kit.burst(c, at, age, 54, HOT, n)
		"star":
			Kit.burst(c, at, age, 24, Color("cfd3ea"), n)
		"dust":
			if age < 22.0:
				var u := age / 22.0
				for i in 6:
					c.draw_circle(at + Vector2((i - 2.5) * (9 + 17 * u), 2 - 10 * u * Kit.noise(i)), (9 - 6 * u) * (0.6 + 0.6 * Kit.noise(i + n)), Color(0.78, 0.72, 0.85, 0.6 * (1.0 - u)))
		"soot":
			if age < 30.0:
				var u := age / 30.0
				for i in 14:
					c.draw_circle(at + Vector2.from_angle(i * TAU / 14) * (30 + 70 * Kit.ease_out(u)), 12 * (1.0 - u) + 2, Color(0.17, 0.14, 0.2, 0.8 * (1.0 - u)))
		"splash":
			if age < 34.0:
				if age < 14.0:                                              # the crown: one ragged ring that opens and falls
					var u := age / 14.0
					var high := 46.0 * Kit.swell(0.12 + u * 0.88)
					var ring := PackedVector2Array()
					for i in 13:
						var a := i / 12.0 * 2.0 - 1.0
						ring.append(at + Vector2(a * (40 + 34 * u), -(high if i % 2 == 1 else high * 0.42) * (1.0 - 0.45 * a * a)))
					ring.append(at + Vector2(30 + 22 * u, 9))
					ring.append(at + Vector2(-30 - 22 * u, 9))
					Kit.shape(c, ring, GOO, 4)
				_drops(c, at, age, 12, 0.8, n)
		"boom":
			_boom(c, at, age, n)

func _boom(c: CanvasItem, at: Vector2, age: float, n: int) -> void:
	if age < 7.0:
		c.draw_circle(at, 70 + age * 14, Color(1, 1, 0.9, 0.95 - age * 0.12))
	if age < 40.0:
		var u := Kit.ease_out(age / 40.0)
		for i in 15:
			var a := TAU * i / 15.0 + Kit.noise(i) * 0.4
			var q := at + Vector2(cos(a), sin(a) * 0.85) * (30 + 112 * u * (0.6 + 0.5 * Kit.noise(i + 7))) - Vector2(0, 46 * u)
			var r := 44.0 * (1.0 - u) * (0.6 + 0.5 * Kit.noise(i + 3)) + 5
			c.draw_circle(q, r + 4, Color(Kit.INK, 1.0 - u * u))
			c.draw_circle(q, r, Color((HOT if i % 3 == 0 else GOO if i % 3 == 1 else Color("5a4a66")).lerp(Color("3a3142"), u * 0.8), 1.0 - u * u))
	if age > 2.0 and age < 26.0:
		var ring := PackedVector2Array()
		for i in 29:
			var a := TAU * i / 28.0
			ring.append(at + Vector2(cos(a), sin(a) * 0.5) * (40 + age * 11.0) + Vector2(0, 40))
		c.draw_polyline(ring, Color(CREAM, 1.0 - age / 26.0), 12.0 * (1.0 - age / 26.0) + 1)
	if age < 60.0:
		_drops(c, at, age, 24, 1.5, n)
