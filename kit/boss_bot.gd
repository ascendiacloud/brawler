extends RefCounted
## The simple player of every boss fight: walks up, hits, sees a warning late and answers it, and sometimes fails.
## It is the ruler of the 40 % to 80 % of victories, so it is the same for every boss. Do not change it.
const Kit := preload("res://kit/kit.gd")
const SEES_AFTER := 14    # ticks before it notices a warning
const FAILS := 22         # out of 100 warnings, how many it does not answer

var me := 0
var rng := 1
var answers := {}         # strike id -> true (answers) or false (fails)

func _init(player: int) -> void:
	me = player
	rng = 977 + player * 131

func _rand(n: int) -> int:
	rng = (rng * 1103515245 + 12345) & 0x7fffffff
	return (rng >> 8) % n

func think(boss) -> int:
	var h: Dictionary = boss.s.heroes[me]
	if h.st in ["down", "cheer"]:
		return 0
	if boss.s.t == 1:
		rng = (boss.s.rng ^ (977 + me * 131)) & 0x7fffffff
		answers.clear()
	for k in boss.s.strikes:
		var m: Dictionary = boss.table()[k.name]
		if k.t < SEES_AFTER:
			continue
		if not answers.has(k.id):
			answers[k.id] = _rand(100) >= FAILS
		if not answers[k.id]:
			continue
		var out := _answer(h, k, m)
		if out >= 0:
			return out
	return _approach(boss, h)

func _answer(h: Dictionary, k: Dictionary, m: Dictionary) -> int:
	var wait := maxi(m.warn - k.t, 0)
	var near_x: float = m.wide * 0.5 + 26.0
	var near_y: float = m.deep * 0.5 + 8.0
	if absf(h.y - k.y) > near_y:
		return -1
	# how many ticks until it is on top of the hero
	var gap := absf(h.x - k.x) - near_x
	var eta := float(wait)
	if gap > 0.0:
		if k.vx == 0.0 or signf(h.x - k.x) != signf(k.vx):
			return -1
		eta += gap / absf(k.vx)
		if eta > wait + m.live:
			return -1
	if m.guard:
		return Kit.GUARD if eta <= 14.0 else -1
	if m.jump and eta < 30.0:
		return Kit.JUMP if eta <= 9.0 and h.st != "jump" else 0
	# step out: by depth when the area is moving or wide, else sideways
	var up_free: bool = k.y - near_y > Kit.Y_BACK
	var down_free: bool = k.y + near_y < Kit.Y_FRONT
	var by_y := (near_y - absf(h.y - k.y)) / 2.6
	var by_x := -gap / 3.5
	if (up_free or down_free) and (by_y <= by_x or k.vx != 0.0):
		if up_free and (h.y < k.y or not down_free):
			return Kit.UP
		return Kit.DOWN
	if h.x < k.x:
		return Kit.LEFT if k.x - near_x > Kit.X_EDGE else Kit.RIGHT
	return Kit.RIGHT if k.x + near_x < Kit.W - Kit.X_EDGE else Kit.LEFT

func _approach(boss, h: Dictionary) -> int:
	var goal: Dictionary = boss.bot_goal(me)
	var side := -1.0 if h.x < goal.x else 1.0
	var stop: float = boss.s.boss.half + 62.0 if goal.attack else 0.0
	var dx: float = goal.x + side * stop - h.x
	var dy: float = goal.y + (8.0 if me == 0 else -8.0) - h.y
	var out := 0
	if absf(dx) > 10.0:
		out |= Kit.RIGHT if dx > 0.0 else Kit.LEFT
	if absf(dy) > 10.0:
		out |= Kit.DOWN if dy > 0.0 else Kit.UP
	if out == 0 and goal.attack:
		var facing: bool = (goal.x - h.x) * h.dir > 0.0
		if not facing:
			return Kit.RIGHT if goal.x > h.x else Kit.LEFT
		if boss.s.t % 20 == 0:
			return Kit.KICK if _rand(4) == 0 else Kit.PUNCH
	return out
