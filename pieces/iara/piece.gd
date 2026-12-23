extends "res://kit/boss.gd"
## IARA, on the beach of Fortaleza. STORYBOARD
## 0.0-2.5 s  A still pool spreads on the sand. Bubbles, hair on the surface, then she shoots up, lands to the waist and flicks her tail.
## Fight      She drifts in her pool. Every attack shows in her body first:
##   tail     the fish tail stands high behind her, then slaps down beside the pool (jump it, or step away)
##   needles  one hand up, three blades of water grow over it, then fly in a fan (guard, or step between)
##   wave     she scoops with both arms and the water stands up at one end of the street (another lane, or jump)
##   song     she rises out to the waist, head back, arms open; rings roll over the sand and pull you in (jump the rings)
##   whirl    she stirs a finger; a spiral opens under each hero (walk out)
##   tide     phase 3: both arms high, two waves in different lanes, one from each end
## Weakness   Hit her WHILE SHE SINGS: the song cracks, the pool splashes away and she sits stranded, taking double.
## Defeat     The pool dries, she turns to foam that floats off, and one shell is left, which shines.
const WATER := Color("1fa7b8")
const DEEP := Color("0d5f86")
const FOAM := Color("e9fbf4")
const SKIN := Color("b9744f")
const HAIR := Color("173b45")
const SCALE := Color("2fbf8f")
const FIN := Color("ff8f6b")
const GOLD := Color("ffd25e")

func info() -> Dictionary:
	return {"kind": "boss", "title": "Iara", "city": "fortaleza", "seconds": 99, "intro": 150, "outro": 200}

func start() -> void:
	s.boss = {"x": 700.0, "y": 420.0, "half": 46.0, "tall": 170.0, "hp": 520 if s.players == 1 else 1100, "z": 0.0}
	s.rest = 46
	s.turn = 0
	s.since = 0
	s.to_x = 700.0
	s.to_y = 420.0
	s.hit_at = -100

func moves() -> Dictionary:
	return {
		"tail": {"warn": 34, "live": 8, "wide": 250, "deep": 76, "damage": 20, "guard": false, "jump": true},
		"needles": {"warn": 34, "live": 70, "wide": 54, "deep": 28, "damage": 14, "guard": true, "jump": false},
		"wave": {"warn": 46, "live": 112, "wide": 84, "deep": 46, "damage": 22, "guard": false, "jump": true},
		"song": {"warn": 54, "live": 80, "wide": 56, "deep": 130, "damage": 18, "guard": true, "jump": true},
		"whirl": {"warn": 46, "live": 30, "wide": 170, "deep": 68, "damage": 18, "guard": false, "jump": false},
	}

func poses() -> Array:
	return [["intro", "bubbles and hair on a still pool, she shoots up and flicks her tail, 150 ticks"], ["idle", "waist deep, hair floating, tail tip curling behind, loop"],
		["dive", "arches over and goes under head first, tail last, 24 ticks"], ["rise", "bursts up, water falls from her, hair arrives late, 24 ticks"],
		["tail", "tail stands high for 34 ticks, slaps flat, recoils"], ["needles", "one hand up, three blades grow, arm snaps forward"],
		["wave", "both arms scoop low then throw forward"], ["song", "rises to the waist, head back, arms open, mouth open, sways"],
		["whirl", "leans out and stirs the air with one finger"], ["tide", "both arms high, then down hard"],
		["stranded", "sits on the wet sand, tail flopping, dazed, 150 ticks"], ["hurt", "leans away for 7 ticks"], ["phase", "hair flares, she shouts"],
		["defeat", "pool shrinks, she breaks into foam from the tail up, a shell remains"]]

# ---------------------------------------------------------------- behaviour

func boss_tick() -> void:
	var b: Dictionary = s.boss
	var h := nearest_hero()
	match b.st:
		"idle":
			b.dir = 1 if h.x > b.x else -1
			b.x = move_toward(b.x, clampf(h.x - b.dir * 130.0, 110.0, 850.0), 0.9)
			b.y = move_toward(b.y, h.y, 0.8)
			if b.t >= s.rest:
				_choose(h)
		"tail":
			if b.t == 34:
				play("slap")
			if b.t >= 74:
				_rest()
		"needles":
			if b.t == 34:
				play("needle")
			if b.t >= 70:
				_rest()
		"wave", "tide":
			if b.t == 46:
				play("wave")
			if b.t >= 96:
				_rest()
		"whirl":
			if b.t == 46:
				play("splash")
			if b.t >= 92:
				_rest()
		"song":
			if b.t == 1 or b.t == 40 or b.t == 80:
				play("song")
			if b.t == 76:
				strike("song", b.x + b.dir * 70.0, b.y, b.dir * 6.5)
			if b.t > 24:
				for one in s.heroes:
					if one.st != "down" and one.st != "hurt":
						one.x = move_toward(one.x, b.x, 0.8)
			if b.t >= 170:
				_rest()
		"stranded":
			if b.t >= 150:
				_dive()
		"dive":
			if b.t == 16:
				play("splash")
			if b.t >= 30:
				b.x = s.to_x
				b.y = s.to_y
				go("rise")
		"rise":
			if b.t == 4:
				play("splash")
			if b.t >= 26:
				b.dir = 1 if h.x > b.x else -1
				_rest()
		"phase":
			if b.t >= 66:
				_rest()

func _rest() -> void:
	go("idle")
	s.rest = [44, 34, 24][s.phase - 1]

func _dive() -> void:
	var h := nearest_hero()
	s.to_x = float(rand_int(590, 830)) if h.x < 480.0 else float(rand_int(130, 370))
	s.to_y = float(rand_int(382, 462))
	s.since = 0
	go("dive")

func _choose(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	s.turn += 1
	s.since += 1
	if s.since > 3:
		_dive()
		return
	var list := ["tail", "needles", "song", "wave"]
	if s.phase == 2:
		list = ["whirl", "song", "needles", "wave", "tail"]
	if s.phase == 3:
		list = ["tide", "needles", "song", "whirl", "tail"]
	var pick: String = list[(s.turn + rand_int(0, 1)) % list.size()]
	if pick == "tail" and absf(h.x - b.x) > 200.0:
		pick = "needles"
	go(pick)
	b.dir = 1 if h.x > b.x else -1
	match pick:
		"tail":
			strike("tail", b.x + b.dir * 90.0, b.y)
		"needles":
			for i in [-1, 0, 1]:
				strike("needles", b.x + b.dir * 66.0, b.y + i * 26.0, b.dir * 9.0, i * 1.1)
		"wave":
			var from_left: bool = h.x > 480.0
			strike("wave", 44.0 if from_left else 916.0, h.y, 8.6 if from_left else -8.6)
		"tide":
			var far: float = 382.0 if h.y > 420.0 else 462.0
			strike("wave", 44.0, h.y, 8.2)
			strike("wave", 916.0, far, -8.2)
		"song":
			strike("song", b.x + b.dir * 70.0, b.y, b.dir * 6.5)
		"whirl":
			for one in s.heroes:
				if one.st != "down":
					strike("whirl", one.x, one.y)

func boss_hurt(_kind: String, damage: int, _hero: Dictionary) -> int:
	var b: Dictionary = s.boss
	if b.st in ["dive", "rise", "phase"]:
		return 0
	s.hit_at = s.t
	if b.st == "song":
		s.strikes = s.strikes.filter(func(k): return k.name != "song")
		go("stranded")
		play("crack")
		return damage * 2
	return damage * 2 if b.st == "stranded" else damage

func phase_changed(_phase: int) -> void:
	s.strikes.clear()
	go("phase")
	play("roar")

func bot_goal(_p: int) -> Dictionary:
	return {"x": s.boss.x, "y": s.boss.y, "attack": not s.boss.st in ["dive", "rise", "phase"]}

func make_sounds() -> Dictionary:
	return {
		"splash": Synth.mix([Synth.hiss(0.45, 0.45, 0.6), Synth.tone(300, 80, 0.25, 0.3)]),
		"slap": Synth.mix([Synth.tone(130, 45, 0.3, 0.7), Synth.hiss(0.25, 0.6, 0.4)]),
		"needle": Synth.mix([Synth.tone(1400, 500, 0.18, 0.25), Synth.hiss(0.15, 0.3, 0.2)]),
		"wave": Synth.hiss(0.9, 0.4, 0.9),
		"song": Synth.after(Synth.tone(523, 530, 0.3, 0.25, "sine", 0.06), Synth.after(Synth.tone(659, 665, 0.3, 0.25, "sine", 0.06), Synth.tone(587, 575, 0.45, 0.22, "sine", 0.08), 0.24), 0.24),
		"crack": Synth.mix([Synth.tone(900, 120, 0.35, 0.4, "saw"), Synth.hiss(0.4, 0.5, 0.5)]),
		"roar": Synth.mix([Synth.tone(500, 900, 0.7, 0.3, "saw", 0.1), Synth.hiss(0.8, 0.35, 0.8)]),
	}

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	draw_warnings(c)
	var b: Dictionary = s.boss
	_pool(c, b)
	var order := []
	for h in s.heroes:
		order.append([h.y, 0, h])
	order.append([b.y, 1, b])
	for k in s.strikes:
		order.append([k.y + 1.0, 2, k])
	order.sort_custom(func(p, q): return p[0] < q[0])
	for one in order:
		if one[1] == 0:
			Hero.draw(c, one[2], s.t)
		elif one[1] == 1:
			_iara(c, b)
		else:
			_strike(c, one[2])
	var age: int = s.t - s.hit_at
	Kit.burst(c, Vector2(b.x - b.dir * -26.0, b.y - 120.0), age, 40.0, GOLD if b.st == "stranded" else FOAM, s.hit_at)

func _oval(at: Vector2, rx: float, ry: float, wob := 0.0) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 36:
		var a := TAU * i / 36.0
		var r := 1.0 + wob * sin(a * 5.0 + s.t * 0.09) + wob * 0.6 * sin(a * 3.0 - s.t * 0.13)
		p.append(at + Vector2(cos(a) * rx * r, sin(a) * ry * r))
	return p

func _pool_size(b: Dictionary) -> float:
	var t: float = b.t
	if b.st == "intro":
		return Kit.overshoot(Kit.span(s.t, 4, 56))
	if b.st == "defeat":
		return 1.0 - Kit.ease_io(Kit.span(t, 20, 130))
	if b.st == "stranded":
		return 1.0 + 0.35 * Kit.ease_out(Kit.span(t, 0, 14)) - 0.55 * Kit.ease_io(Kit.span(t, 14, 60))
	return 1.0

func _pool(c: CanvasItem, b: Dictionary) -> void:
	var k := _pool_size(b)
	if k <= 0.03:
		return
	var at := Vector2(b.x, b.y)
	c.draw_colored_polygon(_oval(at + Vector2(0, 7), 112 * k, 33 * k, 0.04), Color(0.45, 0.28, 0.2, 0.55))   # wet sand
	Kit.shape(c, _oval(at, 100 * k, 27 * k, 0.035), DEEP, 3)
	c.draw_colored_polygon(_oval(at + Vector2(0, -3), 86 * k, 20 * k, 0.04), WATER)
	for i in 3:
		var u := fmod(s.t * 0.012 + i / 3.0, 1.0)
		var ring := _oval(at + Vector2(0, -3), (24 + 66 * u) * k, (6 + 15 * u) * k, 0.02)
		ring.append(ring[0])
		c.draw_polyline(ring, Color(FOAM, 0.6 * (1.0 - u)), 2)
	for i in 14:
		var a := TAU * i / 14.0 + sin(s.t * 0.02 + i) * 0.1
		c.draw_circle(at + Vector2(cos(a) * 98 * k, sin(a) * 26 * k), (2.5 + 3.0 * Kit.noise(i)) * k, FOAM)

func _drops(c: CanvasItem, at: Vector2, age: float, size: float, n: int) -> void:
	if age < 0.0 or age > 34.0:
		return
	for i in n:
		var vx := (Kit.noise(i + 3) - 0.5) * size * 0.16
		var vy := -(0.35 + Kit.noise(i + 61)) * size * 0.11
		var p := at + Vector2(vx * age, vy * age + 0.26 * age * age)
		if p.y < at.y + 8.0:
			var r := (6.0 - 4.0 * age / 34.0) * (0.6 + Kit.noise(i))
			Kit.disc(c, p, r, FOAM if i % 3 == 0 else WATER.lightened(0.2), 1.5)

func _iara(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	var bob := sin(s.t * 0.055) * 4.0
	var rise := 0.0                # px out of the water above the waist
	var sink := 0.0                # 0 out, 1 fully under
	var lean := sin(s.t * 0.04) * 4.0
	var head_up := 0.0
	var mouth := 0.0
	var hand_a := Vector2(46, -58 + bob)
	var hand_b := Vector2(-40, -52 - bob)
	var tail := Vector2(-112, -54 + sin(s.t * 0.07) * 12)
	var flare := 0.0
	match b.st:
		"intro":
			var up := Kit.overshoot(Kit.span(s.t, 62, 92))
			sink = 1.0 - up
			rise = 40.0 * Kit.swell(Kit.span(s.t, 66, 112))
			tail = tail.lerp(Vector2(-60, -196), Kit.swell(Kit.span(s.t, 104, 140)))
			head_up = 8.0 * Kit.swell(Kit.span(s.t, 70, 130))
		"tail":
			var back := Kit.ease_io(Kit.span(t, 0, 28))
			var hit := Kit.ease_in(Kit.span(t, 30, 36))
			var home := Kit.ease_io(Kit.span(t, 46, 72))
			tail = tail.lerp(Vector2(-48, -228 + sin(t * 0.8) * 4), back).lerp(Vector2(152, -8), hit).lerp(Vector2(-112, -54), home)
			lean += -16.0 * back + 34.0 * hit * (1.0 - home)
		"needles":
			var up := Kit.ease_out(Kit.span(t, 0, 20))
			var go_ := Kit.ease_out(Kit.span(t, 32, 38)) * (1.0 - Kit.ease_io(Kit.span(t, 48, 70)))
			hand_a = hand_a.lerp(Vector2(-12, -184), up).lerp(Vector2(88, -96), go_)
			lean += -12.0 * up + 30.0 * go_
		"wave", "tide":
			var low := Kit.ease_io(Kit.span(t, 0, 24))
			var high := Kit.ease_out(Kit.span(t, 34, 48)) * (1.0 - Kit.ease_io(Kit.span(t, 70, 96)))
			var top := -196.0 if b.st == "tide" else -130.0
			hand_a = hand_a.lerp(Vector2(34, -12), low).lerp(Vector2(76, top), high)
			hand_b = hand_b.lerp(Vector2(-30, -10), low).lerp(Vector2(-64 if b.st == "tide" else 40, top), high)
			lean += 20.0 * low * (1.0 - high) - 14.0 * high
		"song":
			var up := Kit.overshoot(Kit.span(t, 0, 36)) * (1.0 - Kit.ease_io(Kit.span(t, 146, 170)))
			rise = 56.0 * up
			head_up = 10.0 * up
			mouth = up * (0.75 + 0.25 * sin(t * 0.35))
			hand_a = hand_a.lerp(Vector2(84, -118 + sin(t * 0.09) * 14), up)
			hand_b = hand_b.lerp(Vector2(-78, -112 - sin(t * 0.09) * 14), up)
			lean += sin(t * 0.08) * 12.0 * up
			tail = tail.lerp(Vector2(-126, -96), up)
		"whirl":
			var out := Kit.ease_io(Kit.span(t, 0, 20)) * (1.0 - Kit.ease_io(Kit.span(t, 70, 92)))
			hand_a = hand_a.lerp(Vector2(86, -92) + Vector2(cos(t * 0.4), sin(t * 0.4)) * 20, out)
			lean += 20.0 * out
		"stranded":
			var fall := Kit.overshoot(Kit.span(t, 0, 18))
			rise = 14.0 * Kit.swell(Kit.span(t, 0, 16))
			lean = lerpf(lean, -22.0 + sin(t * 0.11) * 8.0, fall)
			head_up = -12.0 * fall
			mouth = 0.35
			hand_a = hand_a.lerp(Vector2(34, -14), fall)
			hand_b = hand_b.lerp(Vector2(-62, -10), fall)
			tail = tail.lerp(Vector2(-134, -10 - absf(sin(t * 0.16)) * 46 * (1.0 - Kit.span(t, 20, 150) * 0.6)), fall)
		"dive":
			var bend := Kit.ease_io(Kit.span(t, 0, 14))
			sink = Kit.ease_in(Kit.span(t, 8, 26))
			lean += 46.0 * bend
			hand_a = hand_a.lerp(Vector2(92, -30), bend)
			hand_b = hand_b.lerp(Vector2(66, -20), bend)
			tail = tail.lerp(Vector2(10, -214), Kit.swell(Kit.span(t, 4, 30)))
		"rise":
			sink = 1.0 - Kit.overshoot(Kit.span(t, 0, 18))
			rise = 34.0 * Kit.swell(Kit.span(t, 4, 26))
			hand_a = Vector2(30, -176).lerp(hand_a, Kit.ease_io(Kit.span(t, 10, 26)))
			hand_b = Vector2(-30, -170).lerp(hand_b, Kit.ease_io(Kit.span(t, 12, 26)))
		"phase":
			flare = Kit.swell(Kit.span(t, 6, 62))
			rise = 40.0 * flare
			head_up = 12.0 * flare
			mouth = flare
			hand_a = hand_a.lerp(Vector2(96, -186), flare)
			hand_b = hand_b.lerp(Vector2(-96, -186), flare)
		"defeat":
			head_up = -10.0 * Kit.span(t, 0, 30)
			sink = Kit.ease_in(Kit.span(t, 40, 130)) * 0.9
			hand_a = hand_a.lerp(Vector2(20, -40), Kit.ease_io(Kit.span(t, 0, 30)))
			hand_b = hand_b.lerp(Vector2(-18, -40), Kit.ease_io(Kit.span(t, 6, 36)))
			tail = tail.lerp(Vector2(-116, -4), Kit.ease_io(Kit.span(t, 10, 40)))
	var recoil: float = maxf(b.flash - 2, 0.0) * 3.0
	lean -= recoil
	var base := Vector2(b.x, b.y - 4.0)
	var show := clampf(1.0 - sink, 0.0, 1.0)
	if b.st == "defeat":
		_foam_and_shell(c, b)
		if t > 130:
			return
	if show > 0.04:
		var fade := 1.0 if b.st != "defeat" else 1.0 - Kit.span(t, 100, 130)
		c.draw_set_transform(base, 0.0, Vector2(b.dir * (1.0 + sink * 0.25), show))
		_body(c, b, lean, rise + bob * 0.6, head_up, mouth, hand_a, hand_b, tail, flare, fade)
		c.draw_set_transform(Vector2.ZERO)
		# the water closes in front of her waist
		if b.st != "stranded" and _pool_size(b) > 0.5:
			var lip := PackedVector2Array()
			for i in 19:
				var a := PI * i / 18.0
				lip.append(Vector2(b.x + cos(a) * 58, b.y - 8 + sin(a) * 19 + sin(s.t * 0.12 + i) * 2.0))
			c.draw_colored_polygon(lip, Color(WATER, 0.94))
			c.draw_polyline(lip, FOAM, 4)
	match b.st:
		"intro":
			for i in 9:
				var u := fmod(s.t * 0.03 + Kit.noise(i), 1.0)
				if s.t > 20 and s.t < 66:
					Kit.disc(c, Vector2(b.x + (Kit.noise(i + 9) - 0.5) * 130, b.y - u * 40), 3 + 4 * Kit.noise(i), FOAM, 1.5)
			_drops(c, Vector2(b.x, b.y), s.t - 62, 90, 26)
		"dive":
			_drops(c, Vector2(b.x, b.y), t - 14, 80, 22)
		"rise":
			_drops(c, Vector2(b.x, b.y), t - 2, 80, 22)
		"stranded":
			_drops(c, Vector2(b.x, b.y), t, 100, 28)
			for i in 4:
				var a: float = t * 0.12 + i * TAU / 4
				Kit.disc(c, Vector2(b.x + cos(a) * 46, b.y - 186 + sin(a) * 12), 6, GOLD, 2)
		"tail":
			_drops(c, Vector2(b.x + b.dir * 140, b.y), t - 35, 110, 34)
			var age := t - 35.0
			if age >= 0.0 and age < 22.0:
				for i in 9:
					var x: float = b.x + b.dir * 110.0 + (i - 4) * (18.0 + age * 2.2)
					c.draw_circle(Vector2(x, b.y - 6 - age * Kit.noise(i)), 13.0 * (1.0 - age / 22.0) + 3, Color(0.95, 0.82, 0.6, 1.0 - age / 22.0))
		"needles":
			if t < 34:
				var g := Kit.ease_out(Kit.span(t, 6, 30))
				var at: Vector2 = base + Vector2((hand_a.x) * b.dir, hand_a.y)
				for i in [-1, 0, 1]:
					_blade(c, at + Vector2(i * 30, -40 - (12 if i == 0 else 0)), Vector2(b.dir, i * 0.25).normalized(), g * 1.6)
		"song":
			if t > 24 and t < 150:
				var beat := fmod(t, 24.0) / 24.0
				var heart := Vector2(b.x, b.y - 138)
				c.draw_arc(heart, 16 + 40 * beat, 0, TAU, 32, Color(GOLD, 1.0 - beat), 6)
				for i in 6:
					var d := Vector2.from_angle(i * TAU / 6 + t * 0.04)
					c.draw_line(heart + d * 52, heart + d * 66, Color(GOLD, 0.9), 4)
			for i in 7:
				var u := fmod(t * 0.014 + i / 7.0, 1.0)
				if t > 14 and t < 160:
					var p := Vector2(b.x + b.dir * (20 + u * 150), b.y - 190 - rise * 0.3 - sin(u * 7 + i) * 24 - u * 40)
					var col := Color(GOLD if i % 2 == 0 else FIN, 1.0 - u)
					c.draw_circle(p, 7, col)
					c.draw_line(p + Vector2(6, 0), p + Vector2(6, -24), col, 4)
					c.draw_line(p + Vector2(6, -24), p + Vector2(16, -18), col, 4)

func _strand(c: CanvasItem, root: Vector2, dir: Vector2, long: float, phase: float, width: float, col: Color) -> void:
	var p := PackedVector2Array([root])
	var at := root
	var d := dir.normalized()
	for i in 8:
		var w := sin(s.t * 0.085 - i * 0.7 + phase) * (0.1 + i * 0.045)
		at += d.rotated(w) * long / 8.0
		p.append(at)
		d = d.slerp(Vector2(-0.5, 0.87), 0.09).normalized()
	for i in 8:
		var k := 1.0 - i / 9.0
		c.draw_line(p[i], p[i + 1], col, width * k)
		c.draw_circle(p[i + 1], width * k * 0.5, col)

func _body(c: CanvasItem, b: Dictionary, lean: float, rise: float, head_up: float, mouth: float, hand_a: Vector2, hand_b: Vector2, tail: Vector2, flare: float, fade: float) -> void:
	var white: bool = b.flash > 4
	var ink := Color(Kit.INK, fade)
	var hip := Vector2(lean * 0.2, -6 - rise * 0.75)
	var chest := Vector2(lean * 0.75, -70 - rise)
	var head := Vector2(lean + 4, -118 - rise - head_up * 0.5)
	# tail first: it is behind her. A curve from the hip, up and over to the tip.
	var mid := Vector2(minf(tail.x, -20) * 0.75 - 14, (tail.y - 6) * 0.3 + 16)
	var pts := []
	for i in 13:
		var u := i / 12.0
		var q := Vector2(-18, -4).lerp(mid, u).lerp(mid.lerp(tail, u), u)
		pts.append(q + Vector2(0, sin(s.t * 0.11 - u * 4.0) * 5.0 * u))
	for i in 12:
		var r0 := lerpf(27, 8, i / 12.0)
		var r1 := lerpf(27, 8, (i + 1) / 12.0)
		Kit.limb(c, pts[i], pts[i + 1], r0, r1, _tint(SCALE.darkened(0.12), white, fade), 3)
	for i in range(1, 12):
		var r := lerpf(27, 8, i / 12.0)
		c.draw_arc(pts[i], r * 0.62, -0.4, 2.0, 8, _tint(SCALE.lightened(0.3), white, fade), 2)
	var end: Vector2 = pts[12]
	var dir: Vector2 = (end - pts[10]).normalized()
	var side := dir.orthogonal()
	var flick := sin(s.t * 0.14) * 7.0
	var fin := PackedVector2Array([end, end + dir * 24 + side * (34 + flick), end + dir * 52 + side * (24 + flick), end + dir * 26 + side * 4,
		end + dir * 50 - side * (28 - flick), end + dir * 22 - side * (34 - flick)])
	c.draw_colored_polygon(fin, _tint(FIN, white, fade))
	fin.append(end)
	c.draw_polyline(fin, ink, 3)
	for i in [-1, 0, 1]:
		c.draw_line(end, end + dir * 36 + side * i * 20, _tint(GOLD, white, fade), 2)
	# back hair
	for i in 11:
		var a := lerpf(2.2, 4.3, i / 10.0) - flare * (i - 5) * 0.09
		_strand(c, head + Vector2(-6, -8), Vector2(cos(a), sin(a) * (0.6 + flare)), 86 + 30 * Kit.noise(i) + 30 * flare, i * 0.9, 15, _tint(HAIR if i % 3 else HAIR.lightened(0.12), white, fade))
	_arm(c, chest + Vector2(-17, -6), hand_b - Vector2(0, rise), _tint(SKIN.darkened(0.2), white, fade), _tint(GOLD, white, fade), ink)
	# hips in scales, waist, chest
	Kit.limb(c, Vector2(-14, 4), hip, 27, 21, _tint(SCALE, white, fade), 3)
	for i in 5:
		c.draw_arc(hip + Vector2(-16 + i * 8, 2 + (i % 2) * 6), 7, 0.1, 3.0, 8, _tint(SCALE.lightened(0.3), white, fade), 2)
	Kit.limb(c, hip, chest + Vector2(0, 8), 15, 19, _tint(SKIN, white, fade), 3)
	Kit.limb(c, chest + Vector2(-9, 4), chest + Vector2(10, 4), 13, 14, _tint(FIN.darkened(0.1), white, fade), 3)    # shell top
	for x in [-10, 10]:
		for i in 3:
			c.draw_line(chest + Vector2(x, 14), chest + Vector2(x + (i - 1) * 8, -5), _tint(GOLD, white, fade), 2)
	c.draw_line(hip + Vector2(-17, -3), hip + Vector2(17, -5), _tint(GOLD, white, fade), 4)
	Kit.limb(c, chest + Vector2(3, -8), head + Vector2(-1, 8), 8, 7, _tint(SKIN, white, fade), 3)
	# head, three quarters to the front
	Kit.disc(c, head, 22, _tint(SKIN, white, fade), 3)
	var f := head + Vector2(7, 1 - head_up * 0.5)
	for x in [-7, 8]:
		if b.st in ["stranded", "defeat"]:
			c.draw_line(f + Vector2(x - 4, -3), f + Vector2(x + 4, -1), ink, 3)
		else:
			c.draw_line(f + Vector2(x - 5, -6), f + Vector2(x + 4, -5 if s.phase < 3 else -2), ink, 3)
			c.draw_circle(f + Vector2(x, -1), 2.6, ink if s.phase < 3 else Color("ff4a3d", fade))
	if mouth > 0.1:
		c.draw_colored_polygon(_oval(f + Vector2(1, 10), 4 + mouth * 2, 1 + mouth * 6), ink)
	else:
		c.draw_arc(f + Vector2(1, 6), 6, 0.4, 2.7, 8, ink, 2.5)
	# fringe, the flower and the near hair
	var cap := PackedVector2Array([head + Vector2(-24, 6), head + Vector2(-22, -15), head + Vector2(-6, -28), head + Vector2(14, -25), head + Vector2(24, -10), head + Vector2(10, -15), head + Vector2(-2, -11), head + Vector2(-13, -6)])
	Kit.shape(c, cap, _tint(HAIR, white, fade), 3)
	for i in 4:
		_strand(c, head + Vector2(-14 + i * 2, -14), Vector2(-0.5 + i * 0.1, 1.0), 74 + i * 9 + flare * 40, 2.0 + i, 10, _tint(HAIR.lightened(0.07), white, fade))
	for i in 5:
		var a := TAU * i / 5.0 + 0.3
		Kit.disc(c, head + Vector2(-14, -20) + Vector2(cos(a), sin(a)) * 7, 5, _tint(FOAM, white, fade), 1.5)
	Kit.disc(c, head + Vector2(-14, -20), 4, _tint(GOLD, white, fade), 1.5)
	_arm(c, chest + Vector2(19, -6), hand_a - Vector2(0, rise), _tint(SKIN, white, fade), _tint(GOLD, white, fade), ink)

func _tint(col: Color, white: bool, fade: float) -> Color:
	return Color(Color.WHITE if white else col, fade)

func _arm(c: CanvasItem, from: Vector2, hand: Vector2, skin: Color, band: Color, ink: Color) -> void:
	var elbow := Kit.joint(from, hand, 42, 42, -1)
	var reach := from + (hand - from).limit_length(83.0)
	Kit.limb(c, from, elbow, 9, 7, skin, 3)
	Kit.limb(c, elbow, reach, 7, 5, skin, 3)
	Kit.disc(c, reach, 7, skin, 2.5)
	c.draw_line(elbow.lerp(reach, 0.72) + Vector2(-6, -2), elbow.lerp(reach, 0.72) + Vector2(6, 2), ink, 6)
	c.draw_line(elbow.lerp(reach, 0.72) + Vector2(-5, -2), elbow.lerp(reach, 0.72) + Vector2(5, 2), band, 3)

func _blade(c: CanvasItem, at: Vector2, dir: Vector2, size: float) -> void:
	if size <= 0.05:
		return
	var side := dir.orthogonal()
	Kit.shape(c, PackedVector2Array([at + dir * 30 * size, at + side * 8 * size, at - dir * 22 * size, at - side * 8 * size]), WATER.lightened(0.3), 2.5)
	c.draw_line(at - dir * 16 * size, at + dir * 24 * size, FOAM, 3)

func _foam_and_shell(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	for i in 60:
		var from := 40.0 + Kit.noise(i + 5) * 90.0
		var u := Kit.span(t, from, from + 60.0)
		if u > 0.0 and u < 1.0:
			var p := Vector2(b.x + (Kit.noise(i) - 0.5) * 150 + sin(t * 0.05 + i) * 10, b.y - Kit.noise(i + 70) * 130 * (1.0 - Kit.span(t, 40, 130)) - u * 110)
			var r := (6 + 10 * Kit.noise(i + 2)) * (1.0 - u * 0.6)
			c.draw_circle(p, r + 2.0, Color(DEEP, 0.8 * (1.0 - u)))
			c.draw_circle(p, r, Color(FOAM, 1.0 - u * u))
	var k := Kit.overshoot(Kit.span(t, 126, 146))
	if k > 0.2:
		var at := Vector2(b.x, b.y - 4 - Kit.swell(Kit.span(t, 146, 162)) * 26)
		k *= 1.5
		Kit.shadow(c, Vector2(b.x, b.y), 90, b.y - at.y)
		var p := PackedVector2Array([at + Vector2(-8, 4) * k])
		for i in 9:
			var a := PI + PI * i / 8.0
			p.append(at + Vector2(cos(a) * 30, sin(a) * (30 + (i % 2) * 4)) * k)
		p.append(at + Vector2(8, 4) * k)
		Kit.shape(c, p, FIN.lightened(0.25), 3)
		for i in range(1, 8):
			c.draw_line(at + Vector2(0, 2), at + (p[i + 1] - at) * 0.85, FIN.darkened(0.15), 2)
		var glint := Kit.swell(Kit.span(fmod(t, 40.0), 0, 20))
		for d in [Vector2(1, 0), Vector2(0, 1)]:
			c.draw_line(at + Vector2(12, -22) - d * 14 * glint, at + Vector2(12, -22) + d * 14 * glint, Color.WHITE, 3)

func _strike(c: CanvasItem, k: Dictionary) -> void:
	var m: Dictionary = table()[k.name]
	var live: bool = k.t > m.warn
	var u: float = 1.0 if live else float(k.t) / m.warn
	var at := Vector2(k.x, k.y)
	var way := 1.0 if k.vx >= 0 else -1.0
	match k.name:
		"needles":
			if live:
				Kit.shadow(c, at, 40, 90)
				_blade(c, at - Vector2(0, 100), Vector2(k.vx, k.vy).normalized(), 1.7)
				for i in 3:
					c.draw_circle(at - Vector2(way * (30 + i * 16), 100), 4.0 - i, Color(FOAM, 0.8 - i * 0.2))
		"wave", "song":
			var song: bool = k.name == "song"
			if not live and song:
				return
			var high: float = (30.0 if song else 118.0) * (1.0 if live else Kit.ease_in(u))
			if song:
				for i in 3:
					var p := PackedVector2Array()
					for j in 13:
						var a := -PI * 0.5 + PI * j / 12.0
						p.append(at + Vector2(way * (cos(a) * 30 - i * 22), sin(a) * 66 - 12 - sin(a * 6 + s.t * 0.3) * 3))
					c.draw_polyline(p, Color(Kit.INK, 0.8 - i * 0.22), 9 - i * 2)
					c.draw_polyline(p, Color(GOLD if i != 1 else FIN, 1.0 - i * 0.25), 5 - i)
			else:
				var p := PackedVector2Array([at + Vector2(-way * 100, 16)])
				for j in 9:
					var x := j / 8.0
					p.append(at + Vector2(way * (-52 + x * 104), minf(12.0, 12.0 - high * sin(x * PI * 0.62) - sin(x * 9 + s.t * 0.4) * 3)))
				var tip := p[p.size() - 1]
				p.append(tip + Vector2(way * 10, high * 0.35))
				p.append(at + Vector2(way * 24, 16 - high * 0.3))
				p.append(at + Vector2(way * 40, 17))
				if high > 16.0:
					Kit.shape(c, p, WATER, 3)
					c.draw_polyline(p.slice(1, 11), FOAM, 8)
					c.draw_line(at + Vector2(-way * 40, 6), at + Vector2(way * 10, 10 - high * 0.45), DEEP, 7)
					for i in 7:
						c.draw_circle(tip + Vector2(way * (Kit.noise(i) * 26 - 8), Kit.noise(i + 7) * 30 - 16 + sin(s.t * 0.5 + i) * 3), 3 + 3 * Kit.noise(i + 1), FOAM)
		"whirl":
			var r := Kit.ease_out(u)
			for arm in 4:
				var p := PackedVector2Array()
				for j in 14:
					var x := j / 13.0
					var a: float = arm * TAU / 4 + x * 3.6 + k.t * 0.2
					p.append(at + Vector2(cos(a) * 82 * x, sin(a) * 32 * x) * r)
				c.draw_polyline(p, DEEP, 9)
				c.draw_polyline(p, FOAM if live else WATER, 4)
			if live:
				var h := Kit.swell(Kit.span(k.t - m.warn, 0, m.live))
				for i in 3:
					var p := PackedVector2Array()
					for j in 22:
						var a: float = j * 0.42 + i * 2.1 + k.t * 0.34
						p.append(at + Vector2(cos(a) * (20 + j * 2.4), sin(a) * (7 + j * 0.6) - j * 5.6 * h))
					c.draw_polyline(p, Kit.INK, 9)
					c.draw_polyline(p, FOAM if i == 0 else WATER, 5)
