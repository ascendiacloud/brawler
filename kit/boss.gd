extends "res://kit/piece.gd"
## The contract of a boss. The kit moves the heroes, counts every warning, lands every blow and keeps the life bars,
## so that `check` can prove the fight is fair. You write the behaviour (boss_tick) and the drawing (draw).
const BossBot := preload("res://kit/boss_bot.gd")

var hit_log: Array = []   # [strike id, player] of the last step (for check)
var _bots := {}
var _table := {}

# ---------------------------------------------------------------- you write these

## The 5 to 7 attacks. Everything a strike needs, by name:
## warn: ticks of warning, 24 or more. live: ticks in which it hurts. wide, deep: size of the danger on the floor, px.
## damage. guard: true if guarding stops it. jump: true if it stays low, so a jump clears it.
## {"stomp": {"warn": 34, "live": 8, "wide": 220, "deep": 70, "damage": 14, "guard": false, "jump": true}, ...}
func moves() -> Dictionary:
	return {}

## One tick of the boss. Move s.boss, choose attacks, call strike(...). Not called during the intro or after the defeat.
func boss_tick() -> void:
	pass

## A blow landed on the boss: return the damage it really does (0 = no effect). This is where the weakness lives.
func boss_hurt(_kind: String, damage: int, _hero: Dictionary) -> int:
	return damage

## Called once when phase 2 and phase 3 begin.
func phase_changed(_phase: int) -> void:
	pass

## Where the simple bot should stand and whether hitting makes sense now. Change it if walking up and punching is
## not how your boss is beaten. Do not make the bot smarter than a casual player.
func bot_goal(_p: int) -> Dictionary:
	return {"x": s.boss.x, "y": s.boss.y, "attack": true}

## The poses and moments an artist has to draw: [["idle", "sways, tail flicking"], ...]
func poses() -> Array:
	return []

# ---------------------------------------------------------------- the kit wrote these

## moves(), made only once.
func table() -> Dictionary:
	if _table.is_empty():
		_table = moves()
	return _table

## Starts an attack centred on (x, y) of the floor: `warn` ticks standing still, then it moves (vx, vy) per tick and hurts.
func strike(attack: String, x: float, y: float, vx := 0.0, vy := 0.0) -> void:
	s.strikes.append({"id": s.next_id, "name": attack, "x": x, "y": y, "vx": vx, "vy": vy, "t": 0})
	s.next_id += 1
	s.used[attack] = s.used.get(attack, 0) + 1

## Is one of these attacks warning or hurting now? attack "" = any.
func striking(attack := "") -> bool:
	for k in s.strikes:
		if attack == "" or k.name == attack:
			return true
	return false

func go(state: String) -> void:
	s.boss.st = state
	s.boss.t = 0

func nearest_hero() -> Dictionary:
	var best: Dictionary = s.heroes[0]
	for h in s.heroes:
		if h.st != "down" and (best.st == "down" or absf(h.x - s.boss.x) < absf(best.x - s.boss.x)):
			best = h
	return best

func setup(players: int, seed_value: int) -> void:
	# boss: half = half width of the body, tall = height. st and t are yours, change st with go().
	super(players, seed_value)
	var b := {"x": 720.0, "y": 420.0, "z": 0.0, "dir": -1, "half": 44.0, "tall": 200.0, "hp": 300, "st": "intro", "t": 0, "flash": 0}
	b.merge(s.get("boss", {}), true)
	b["max"] = b.hp
	s.merge({"boss": b, "strikes": [], "next_id": 0, "used": {}, "phase": 1, "over": "", "over_t": 0, "taken": 0}, true)

func intro_ticks() -> int:
	return info().get("intro", 120)

func step(inputs: Array) -> void:
	sounds.clear()
	hit_log.clear()
	s.t += 1
	s.boss.t += 1
	s.boss.flash = maxi(s.boss.flash - 1, 0)
	for i in s.players:
		Hero.step(s.heroes[i], inputs[i] if s.t > 20 else 0)
	if s.over != "":
		s.over_t += 1
		return
	if s.t < intro_ticks():
		return
	if s.t == intro_ticks():
		go("idle")
	boss_tick()
	s.boss.x = clampf(s.boss.x, -200.0, Kit.W + 200.0)
	_strikes()
	_blows()
	_end()

func _strikes() -> void:
	for k in s.strikes:
		var m: Dictionary = table()[k.name]
		k.t += 1
		if k.t <= m.warn:
			continue
		k.x += k.vx
		k.y += k.vy
		for h in s.heroes:
			if absf(h.x - k.x) > m.wide * 0.5 + 14.0 or absf(h.y - k.y) > m.deep * 0.5 or (m.jump and h.z > 38.0):
				continue
			var before: int = h.hp
			var result: String = Hero.hurt(h, m.damage, k.x - k.vx * 4.0, m.guard)
			if result != "":
				sounds.append("kit_" + result)
			if result == "hit":
				s.taken += before - h.hp
				hit_log.append([k.id, h.slot])
	s.strikes = s.strikes.filter(func(k): return k.t < table()[k.name].warn + table()[k.name].live)

func _blows() -> void:
	var b: Dictionary = s.boss
	for h in s.heroes:
		var kind := Hero.touches(h, b, b.x, b.y, b.half, b.z, b.z + b.tall)
		if kind == "":
			continue
		var damage := boss_hurt(kind, Hero.blow(h).damage, h)
		sounds.append("kit_hit" if damage > 0 else "kit_guard")
		if damage <= 0:
			continue
		b.hp = maxi(b.hp - damage, 0)
		b.flash = 7
		s.score[h.slot] += damage * 10
	var now := 1 + int(b.hp * 3 <= b.max * 2) + int(b.hp * 3 <= b.max)
	if now > s.phase and b.hp > 0:
		s.phase = now
		phase_changed(now)

func _end() -> void:
	if s.boss.hp <= 0:
		s.over = "win"
		go("defeat")
		for h in s.heroes:
			Hero.cheer(h)
	elif s.heroes.all(func(h): return h.st == "down"):
		s.over = "lose"
	elif s.t >= info().seconds * 60:
		s.over = "time"
	if s.over != "":
		s.strikes.clear()

func finished() -> bool:
	return s.over_t >= info().get("outro", 180)

func bot(p: int) -> int:
	if not _bots.has(p):
		_bots[p] = BossBot.new(p)
	return _bots[p].think(self)

## Optional help for drawing: the danger on the floor, filling up while it warns. Your boss must warn with its body too.
func draw_warnings(c: CanvasItem) -> void:
	for k in s.strikes:
		var m: Dictionary = table()[k.name]
		var live: bool = k.t > m.warn
		var u: float = 1.0 if live else float(k.t) / m.warn
		c.draw_set_transform(Vector2(k.x, k.y), 0.0, Vector2(m.wide * 0.5, m.deep * 0.5))
		var col := Color(1.0, 0.25, 0.2, 0.4 if live else 0.16)
		c.draw_circle(Vector2.ZERO, 1.0, col)
		c.draw_circle(Vector2.ZERO, u, col)
		c.draw_set_transform(Vector2.ZERO)
