extends "res://kit/piece.gd"
## SUMMER RAIN over the arches. Blue sky, one fat cloud, a golden pour with the sun still out, steam, a rainbow.
## Times of the first cycle in the film (each cycle draws its own times in tick, so the next one never repeats them):
## 0.0 s   sun on the arches, the sky stays blue. A fat white cloud slides in from one side, high, never over the sun.
## 1.2 s   the first fat drops, far apart, each with a thin gold streak; it bursts into a crown on the stone and leaves a
##          dark spot that grows in two ticks and dries slowly. A plip for each one, high or low.
## 3.0 s   the pour comes in over a second (never like a switch): golden streaks at every depth, each lands on its own
##          floor depth with a crown and a ring. Far threads over the hills. Sun beams slant through it. The noise grows.
## 3.6 s   water gathers on the arches: glints run down the curve of each arch to its crown, then hang there as thin
##          threads to the balustrade, with spray at the foot. Pink flowers of the big plant come down with the rain,
##          turning, and lie on the street. The street darkens and holds the white piers as wobbling reflections.
## 9.0 s   it stops within a second: the noise is cut, the drops thin out and get slower, the threads break into beads
##          and then single drips (a drip, drip in the sound). The cloud goes on its way.
## 9.3 s   steam rises from the wet street in the sun and drifts away to the right; a few glints wink on the wet stone.
## 10 s    the prize: a rainbow behind the arches, only where the painting shows sky (above the deck, through the arches
##          and the round holes), sliding slower than the arches when the camera walks. A soft chime. It stays, then fades.
## 13 s+   the next cloud comes sooner or later (the first time sooner, so that the film shows it), and the light
##          version rains with a third of the drops, no steam, and its rainbow.
## The musicians at the left stay dry: under the plant and the bunting no rain is drawn, from y 185 to y 362.
## Nothing flashes. The fighters get only a few short streaks in front and the splash at their feet's depth.
const ROAD := 1500.0
const SIDE := 270.0
const FAT_FALL := 24
const POUR: Array[int] = [330, 360, 390]
const SHELTER := Vector4(105, 440, 185, 362)     # painted x from, x to, y from, y to: the musicians
## The arches of the painting: x of the middle, half width, top of the opening, where a thread stops.
const ARCHES: Array[Vector4] = [Vector4(45, 50, 108, 158), Vector4(220, 45, 115, 185), Vector4(387, 55, 118, 185),
	Vector4(557, 63, 126, 300), Vector4(708, 58, 133, 300), Vector4(829, 44, 146, 300), Vector4(960, 46, 152, 300)]
const PIERS: Array[float] = [298.0, 470.0, 632.0, 780.0, 900.0]
const BOW: Array[Color] = [Color(1.0, 0.36, 0.34), Color(1.0, 0.62, 0.26), Color(1.0, 0.93, 0.4), Color(0.48, 0.9, 0.42),
	Color(0.36, 0.66, 1.0), Color(0.42, 0.42, 0.98), Color(0.72, 0.42, 0.96)]
const GOLD := Color(1.0, 0.8, 0.34)
const PINK: Array[Color] = [Color("e0338f"), Color("c21f7a"), Color("ff6fb6"), Color("b0186b")]
## Where the painting shows sky: one number for each 4 px column, one bit for each 4 px row (y 0 to 216).
const SKY: Array[int] = [
	16106135071, 67645746239, 67645739007, 67645739007, 67645736927, 16106135439, 15032386311, 6442451727, 12884903711, 47244641087, 300647714815, 257698041847,
	103079219175, 2959, 2001, 896, 1985, 3713, 3, 15, 7, 7, 15, 95,
	255, 255, 255, 255, 511, 2047, 1023, 1023, 511, 511, 511, 2047,
	6143, 8191, 3583, 8191, 8191, 8191, 16383, 1202590859263, 68719492159, 2181843435071, 2130303794751, 1924145478783,
	8254927208191, 6579889930239, 8229157470183, 4943507423047, 26933773729607, 9891343367999, 13189844663855, 30782030708291, 30777735675649, 30777735773699, 70360154373635, 35167192448775,
	70334384929807, 140668769369663, 140600049925151, 140462611496479, 139637977742367, 272678884441151, 1047807, 1048191, 1047679, 261375, 1047037, 1047037,
	1048573, 1048573, 1048575, 1074788351, 7516913663, 983038, 1048572, 2031612, 2031612, 720888, 2031612, 545357769474041,
	561850443890683, 1125625031032831, 703550004854751, 598099967803359, 1002737424728031, 598117147738047, 35175784251327, 8791799627775, 290266776338431, 12090335035391, 844970392944639, 133145952255,
	35729834377215, 2190435287039, 561841853825023, 1076413295755263, 916975519662079, 883990170828799, 1125865548021759, 1108239005515775, 1108170286039039, 1090440660910071, 1089616023126019, 1051133116153863,
	844424934195191, 1048575, 4194303, 4194303, 4161535, 3112959, 4161535, 4194303, 262143, 6446383103, 2859007, 3096575,
	4161535, 3899391, 3932159, 1835007, 18010000467165183, 9006099747307519, 9006924380766207, 18014261078917119, 4503530916282367, 2251765456044031, 2251782640107519, 1125882733264895,
	1125882733264895, 2251791227945471, 633310111858943, 633310107668735, 70351564308735, 140720308486271, 35167196414015, 17557826306175, 17557826318463, 17523466567743, 17454747091007, 34909494181951,
	34634616274999, 138538465099827, 61572651155507, 8251, 57, 8253, 61, 8255, 8388671, 63, 8223, 15,
	12893315103, 31, 16447, 127, 16511, 127, 127, 263882790682751, 279275953455359, 280925220946175, 281200098803967, 246153165668607,
	70300024701439, 17557826355711, 35150029128703, 70334401274879, 43946122151935, 114314866976767, 52707872210943, 21921546633215, 21921514127359, 2061617856511, 1924178903039, 4123202158591,
	72018043076607, 2199054712831, 23068671, 25165823, 33554431, 31457023, 23068415, 31, 33554303, 10485631, 65011711, 67108863,
	51589939199, 50323455, 16769023, 67108863, 67108863, 16853314247325695, 12380500991669247, 12101224987878399, 15902786445112319, 14073473991178239, 4855168474546175, 70093899825151,
	2392262428326975, 3377424846814783, 4432956013673535, 439254912072959, 439254903684863, 316109597179903, 984062911053727, 4853244333391367, 4899423817563143, 15516308095368207, 5629499538406927, 8387615,
	8386591, 8384543, 63, 25162239, 25163007, 33553663, 33553919, 25165823, 25165823, 67108863, 33554431, 67108863,
	8444249368414207, 4046202840541183, 1820791507240959, 4079188273254399, 1828488105422847, 6754849702011391, 1688300356092415, 9006649767346687, 18013848989582335, 9006649759220223, 8936280868045311, 8794994045354239,]

## The same sky above y 104 as runs, from y to y, for the cloud.
const RUNS: Array = [
	[0, 20, 36, 52], [0, 24, 40, 48, 52, 56], [0, 48], [0, 48], [0, 20, 24, 44], [0, 16, 28, 52], [0, 12, 32, 40], [0, 16, 32, 40], [0, 20, 32, 44], [0, 24, 32, 40],
	[0, 48], [0, 12, 16, 48], [0, 12, 20, 48], [0, 16, 28, 40, 44, 48], [0, 4, 16, 20, 24, 44], [28, 40], [0, 4, 24, 44], [0, 4, 28, 32, 36, 48], [0, 8], [0, 16],
	[0, 12], [0, 12], [0, 16], [0, 20, 24, 28], [0, 32], [0, 32], [0, 32], [0, 32], [0, 36], [0, 44],
	[0, 40], [0, 40], [0, 36], [0, 36], [0, 36], [0, 44], [0, 44, 48, 52], [0, 52], [0, 36, 40, 48], [0, 52],
	[0, 52], [0, 52], [0, 56], [0, 56], [0, 24, 40, 56], [0, 24, 36, 56, 60, 64], [0, 24, 36, 56], [0, 28, 40, 68], [0, 32, 36, 64], [0, 60],
	[0, 12, 20, 68], [0, 12, 24, 28, 32, 64], [0, 12, 24, 28, 32, 72, 100, 104], [0, 24, 32, 68, 100, 104], [0, 16, 20, 24, 36, 60, 64, 68], [0, 8, 24, 28, 36, 60, 64, 68], [0, 4, 32, 60], [0, 8, 36, 68], [0, 8, 36, 68], [0, 12, 32, 60, 64, 72],
	[0, 16, 40, 60, 64, 76], [0, 24, 36, 60, 64, 76], [0, 20, 40, 76], [0, 20, 36, 80], [0, 20, 40, 60, 64, 80], [0, 24, 40, 60, 64, 72, 76, 80], [0, 32, 40, 80], [0, 28, 36, 80], [0, 28, 40, 80], [0, 32, 40, 72],
	[0, 4, 8, 36, 44, 80], [0, 4, 8, 36, 44, 80], [0, 4, 8, 80], [0, 4, 8, 80], [0, 80], [0, 44, 48, 80], [0, 64, 68, 72, 76, 80], [4, 64, 68, 80], [8, 80], [8, 64, 68, 84],
	[8, 64, 68, 84], [12, 64, 68, 72, 76, 80], [8, 64, 68, 84], [0, 4, 12, 84], [0, 8, 12, 84], [0, 84], [0, 20, 24, 64, 68, 84], [0, 20, 24, 64, 68, 84], [0, 20, 24, 64], [0, 24, 28, 84],
	[0, 24, 28, 84], [0, 76, 80, 84], [0, 76, 80, 84], [0, 84], [0, 68, 72, 84], [0, 68, 72, 84], [0, 68, 72, 76, 80, 84], [0, 68, 72, 84], [0, 68, 72, 84], [0, 84],
	[0, 68, 72, 84], [0, 68, 72, 84], [0, 68, 72, 80], [0, 88], [0, 88], [0, 12, 16, 68, 72, 88], [0, 8], [0, 12], [0, 12, 16, 68, 72, 88], [0, 80],
	[0, 88], [0, 88], [0, 60, 64, 88], [0, 60, 64, 80, 84, 88], [0, 60, 64, 88], [0, 88], [0, 72], [0, 72, 76, 88], [0, 52, 60, 72, 76, 80, 84, 88], [0, 56, 64, 80, 84, 88],
	[0, 60, 64, 88], [0, 60, 64, 72, 76, 88], [0, 72, 76, 88], [0, 72, 76, 84], [0, 88], [0, 88], [0, 72, 76, 88], [0, 92], [0, 92], [0, 84],
	[0, 84, 88, 92], [0, 84, 88, 92], [0, 84, 88, 92], [0, 36, 88, 92], [0, 32, 88, 92], [0, 32, 48, 52], [0, 32], [0, 28], [0, 24, 88, 92], [0, 28],
	[0, 28, 48, 56], [0, 24], [0, 24], [0, 24], [0, 12, 16, 24], [0, 8, 16, 24], [0, 8, 16, 24], [0, 8, 12, 24, 52, 56], [0, 4, 12, 24], [0, 4, 8, 24, 52, 56],
	[0, 4, 8, 24], [0, 24, 52, 56], [0, 24, 92, 96], [0, 24], [0, 20, 52, 56], [0, 16], [0, 20, 52, 60, 92, 96], [0, 20], [0, 24, 56, 60], [0, 28],
	[0, 28, 56, 60], [0, 28], [0, 28], [0, 28, 56, 60], [0, 32], [0, 32, 56, 64], [0, 32], [0, 32], [0, 36], [0, 36, 56, 64],
	[0, 40, 96, 100], [0, 40, 52, 64, 96, 100], [0, 44, 96, 100], [0, 44, 52, 68, 76, 80, 96, 100], [0, 100], [0, 100], [0, 80], [0, 100], [0, 100], [0, 100],
	[0, 84, 88, 100], [0, 84, 88, 100], [0, 84, 88, 92, 96, 100], [0, 92, 96, 100], [0, 100], [0, 32, 36, 84, 88, 100], [0, 32, 36, 84, 88, 92, 96, 100], [0, 20], [0, 28, 32, 100], [0, 28, 32, 84, 92, 96],
	[0, 84, 88, 104], [0, 104], [0, 96, 100, 104], [0, 52, 56, 96, 100, 104], [0, 52, 56, 96], [0, 104], [0, 104], [0, 44, 48, 96], [0, 40, 48, 88, 92, 104], [0, 40, 52, 88, 92, 96],
	[0, 40, 48, 96], [0, 44, 48, 100], [0, 88], [0, 100], [0, 24, 40, 88], [0, 24, 36, 88], [0, 24, 40, 92], [0, 32, 40, 96], [0, 32, 36, 92], [0, 88],
	[0, 20, 28, 88], [0, 12, 36, 92], [0, 12, 40, 88], [0, 16, 40, 88], [0, 16, 36, 88], [0, 20, 40, 92], [0, 20, 44, 92], [0, 20, 48, 92], [0, 24], [0, 36, 48, 92, 96, 100],
	[0, 32, 40, 44, 48, 92, 96, 100], [0, 32, 40, 100], [0, 36, 40, 100], [0, 92, 96, 100], [0, 92, 96, 100], [0, 104], [0, 100], [0, 104], [0, 44, 56, 104], [0, 44, 52, 96, 100, 104],
	[0, 44, 56, 96, 100, 104], [0, 48, 56, 104], [0, 48, 52, 104], [0, 36, 52, 96], [0, 36, 56, 96, 100, 104], [0, 36, 56, 104], [0, 40, 56, 80, 100, 104], [0, 36, 56, 72, 92, 104], [0, 36, 56, 64, 88, 96, 100, 104], [0, 32, 84, 104],
]

func info() -> Dictionary:
	return {"kind": "weather", "title": "Summer rain", "city": "rio", "seconds": 20}

func start() -> void:
	s.c0 = 0            # this cycle: the cloud comes (c0), fat drops (f0), the pour (p0 to p1)
	s.f0 = 0
	s.p0 = 0
	s.p1 = 0
	s.kind = 0          # which of the three pour lengths
	s.side = 1          # the cloud comes from the right (1) or the left (-1)
	s.cx = 480.0
	s.cn = 0
	s.next_fat = 0
	s.next_petal = 0
	_plan(rand_int(14, 30))
	s.first = true
	s.next_c0 = -1
	s.r0 = -100000      # the rainbow of the last cycle begins
	s.rhold = 200
	s.steam0 = -100000
	s.clock = 0.0       # the clock of the falling drops: it slows down when the rain stops
	var ring := []
	ring.resize(64)
	ring.fill(0.0)
	s.ph = ring         # how hard it rained at each step of that clock, for the drops born then
	s.wet = 0.0
	s.fat = []          # {x, g, t, n}: the first big drops
	s.spots = []        # {x, g, t, n}: their dark spots on the stone
	s.petals = []       # {x, y, g, t, n}: flowers of the big plant

func _plan(c0: int) -> void:
	s.c0 = c0
	s.f0 = c0 + rand_int(50, 85)
	s.p0 = s.f0 + rand_int(105, 145)
	s.kind = rand_int(0, 2)
	s.p1 = s.p0 + POUR[s.kind]
	s.side = rand_int(0, 1) * 2 - 1
	s.cx = rand_float(330.0, 630.0)
	s.cn = rand_int(0, 9999)
	s.next_fat = s.f0
	s.next_petal = s.p0 + 30

## How hard it rains at tick t: up in a second, down in a second.
func _power(t: float) -> float:
	var up := Kit.ease_io(Kit.span(t, s.p0 - 25, s.p0 + 45))
	var down := 1.0 - Kit.span(t, s.p1, s.p1 + 55)
	return up * down * down

## How much water hangs from the arches: threads above 0.7, beads below, single drips near 0.
func _flow(t: float) -> float:
	var g := Kit.span(t, s.p0 + 35, s.p0 + 140) * (1.0 - Kit.span(t, s.p1, s.p1 + 85))
	if t > s.p1 and t < s.p1 + 260:
		g = maxf(g, 0.03 * (1.0 - Kit.span(t, s.p1 + 150, s.p1 + 260)))     # the last drips
	return g

func _steam(t: float) -> float:
	return Kit.span(t, s.steam0, s.steam0 + 40) * (1.0 - Kit.span(t, s.steam0 + 110, s.steam0 + 400))

func _bow() -> float:
	var t: float = s.t
	var gone: float = s.r0 + 80 + s.rhold
	return Kit.ease_io(Kit.span(t, s.r0, s.r0 + 80)) * (1.0 - Kit.ease_io(Kit.span(t, gone, gone + 130)))

func tick(_inputs: Array) -> void:
	var now: int = s.t
	var pw := _power(now)
	var old: float = s.clock
	s.clock = old + 1.0 - 0.45 * Kit.span(now, s.p1, s.p1 + 60)
	for k in range(int(old) + 1, int(s.clock) + 1):
		s.ph[k % 64] = pw
	# the first fat drops: far apart, then closer
	if now == s.next_fat and now < s.p0 + 30:
		s.fat.append({"x": rand_float(0.0, ROAD), "g": rand_float(364.0, 488.0), "t": now, "n": rand_int(0, 9999)})
		s.next_fat = now + int(lerpf(30.0, 7.0, Kit.span(now, s.f0, s.p0)) * rand_float(0.6, 1.35)) + 1
	for d: Dictionary in s.fat:
		if now - int(d.t) == FAT_FALL:
			s.spots.append({"x": d.x, "g": d.g, "t": now, "n": d.n})
			if now < s.p0:
				play("plip" if int(d.n) % 2 == 0 else "plop")
	while not s.fat.is_empty() and now - int(s.fat[0].t) > FAT_FALL + 24:
		s.fat.pop_front()
	while not s.spots.is_empty() and now - int(s.spots[0].t) > 560:
		s.spots.pop_front()
	# flowers come down with the pour
	if pw > 0.35 and now >= s.next_petal:
		var left := rand_int(0, 9) < 6
		var x := rand_float(20.0, 255.0) if left else rand_float(775.0, 945.0)
		var y := rand_float(70.0, 190.0) if left else rand_float(105.0, 195.0)
		s.petals.append({"x": x, "y": y, "g": rand_float(364.0, 478.0), "t": now, "n": rand_int(0, 9999)})
		s.next_petal = now + rand_int(2, 6)
	while not s.petals.is_empty() and now - int(s.petals[0].t) > 900:
		s.petals.pop_front()
	if pw > 0.0:
		s.wet = minf(1.0, s.wet + 0.006 * pw)
	else:
		s.wet = maxf(0.0, s.wet - 0.0021)
	if now == s.p0 - 20:
		play("pour%d" % s.kind)
	if now == s.p1:
		s.r0 = now + 45
		s.rhold = rand_int(170, 240)
		s.steam0 = now + 15
		s.next_c0 = s.r0 + (rand_int(140, 220) if s.first else rand_int(170, 470))
		s.first = false
	if now == s.p1 + 12:
		play("drip")
	if now == s.steam0:
		play("steam")
	if now == s.r0:
		play("shine")
	if now == s.next_c0:
		_plan(now)

# ---------------------------------------------------------------- places

func _place(x: float) -> float:
	return fposmod(x - view_x + SIDE, ROAD) - SIDE

## The x of the painting under a screen x (the painting is followed by its mirror).
func _painted(sx: float) -> float:
	var p := sx + view_x
	return 1919.0 - p if p >= 960.0 else p

func _sheltered(sx: float) -> bool:
	var p := _painted(sx)
	return p > SHELTER.x and p < SHELTER.y

func _sky(sx: float, y: float) -> bool:
	if y < 0.0 or y >= 216.0 or sx < 0.0 or sx >= Kit.W:
		return false
	var col := clampi(int(_painted(sx)) >> 2, 0, 239)
	return (SKY[col] >> (int(y) >> 2)) & 1 == 1

## A falling streak from a (top) to b, cut where the musicians sit.
func _streak(out: PackedVector2Array, a: Vector2, b: Vector2) -> void:
	if b.y > SHELTER.z and a.y < SHELTER.w and _sheltered(b.x):
		if a.y < SHELTER.z:
			out.append(a)
			out.append(a.lerp(b, (SHELTER.z - a.y) / (b.y - a.y)))
		if b.y > SHELTER.w:
			out.append(a.lerp(b, (SHELTER.w - a.y) / (b.y - a.y)))
			out.append(b)
		return
	out.append(a)
	out.append(b)

## An ellipse on the floor, as eight short lines.
func _ring(out: PackedVector2Array, tones: PackedColorArray, at: Vector2, r: float, col: Color) -> void:
	var last := at + Vector2(r, 0)
	for k in range(1, 9):
		var a := TAU * k / 8.0
		var p := at + Vector2(cos(a) * r, sin(a) * r * 0.26)
		out.append(last)
		out.append(p)
		tones.append(col)
		last = p

# ---------------------------------------------------------------- the sky

func _rainbow(c: CanvasItem, a: float) -> void:
	if a <= 0.0:
		return
	var cx := 520.0 - view_x * 0.3      # far away: it slides slower than the arches
	var cy := 660.0
	var outer := 620.0
	var wide := 6.0
	var step := 8.0 if light else 4.0
	var reach := sqrt(outer * outer - (cy - 216.0) * (cy - 216.0))
	var bands: Array = []
	var last: Array = []
	for k in 7:
		bands.append(PackedVector2Array())
		last.append(Vector2(-1, -1))
	var x := maxf(0.0, cx - reach)
	var end := minf(Kit.W - 1.0, cx + reach)
	while x <= end:
		var bits: int = SKY[clampi(int(_painted(x)) >> 2, 0, 239)]
		var dx := x - cx
		for k in 7:
			var r := outer - k * wide
			var y := cy - sqrt(maxf(r * r - dx * dx, 0.0))
			var p := Vector2(x, y)
			if y >= 0.0 and y < 216.0 and (bits >> (int(y) >> 2)) & 1 == 1:
				var prev: Vector2 = last[k]
				if prev.x >= 0.0:
					bands[k].append(prev)
					bands[k].append(p)
				last[k] = p
			else:
				last[k] = Vector2(-1, -1)
		x += step
	for k in 7:
		if bands[k].size() > 1:
			var edge := 0.65 if k == 0 or k == 6 else 1.0
			c.draw_multiline(bands[k], Color(BOW[k], 0.6 * a * edge), wide + 0.8)

## The fat cloud stands far behind the tram, the railing and the flowers: it is painted only where the painting shows sky.
func _cloud(c: CanvasItem) -> void:
	var t: float = s.t
	if t < s.c0 or t > s.p1 + 200:
		return
	var side: float = s.side
	var rest: float = s.cx
	var come := Kit.ease_out(Kit.span(t, s.c0, s.c0 + 170))
	var go := Kit.ease_in(Kit.span(t, s.p1 - 30, s.p1 + 190))
	var x := lerpf(rest + side * 800.0, rest - side * 0.06 * (t - s.c0), come)
	x = lerpf(x, rest - side * 1050.0, go) - view_x * 0.2
	if x < -340.0 or x > 1300.0:
		return
	var n: int = s.cn
	var many := 9 if light else 15
	var blobs: Array[Vector3] = []
	for k in many:
		var u := (k + 0.5) / many - 0.5
		var bulge := 1.0 - 4.0 * u * u
		var r := (34.0 + 46.0 * bulge) * (0.75 + 0.45 * Kit.noise(n + k + 20))
		blobs.append(Vector3(x + u * 500.0 + (Kit.noise(n + k) - 0.5) * 40.0, -18.0 - 10.0 * Kit.noise(n + k + 40) + sin(t * 0.012 + k) * 1.5, r))
	var step := 8 if light else 4
	var first := maxi(0, int(x - 330.0)) >> 2 << 2
	var cols := (mini(960, int(x + 330.0)) - first) / step + 1
	if cols <= 0:
		return
	var tops := PackedFloat32Array()
	var bottoms := PackedFloat32Array()
	tops.resize(cols)
	tops.fill(999.0)
	bottoms.resize(cols)
	bottoms.fill(-999.0)
	for b in blobs:
		for k in range(maxi(0, int((b.x - b.z - first) / step)), mini(cols, int((b.x + b.z - first) / step) + 1)):
			var dx := first + (k + 0.5) * step - b.x
			if absf(dx) < b.z:
				var h := sqrt(b.z * b.z - dx * dx)
				tops[k] = minf(tops[k], b.y - h)
				bottoms[k] = maxf(bottoms[k], b.y + h)
	var body := Color(0.97, 0.97, 1.0)
	var belly := Color(0.8, 0.8, 0.92)
	var under := Color(0.68, 0.68, 0.85)
	var rim := Color(1.0, 0.97, 0.86)
	for k in cols:
		var bottom := minf(bottoms[k] + sin((first + k * step) * 0.09 + n) * 3.0, 104.0)
		var top := tops[k]
		if bottom < 2.0:
			continue
		var sx := first + k * step
		if sx >= 960:
			break
		var runs: Array = RUNS[clampi(int(_painted(sx + 1.0)) >> 2, 0, 239)]
		for j in range(0, runs.size(), 2):
			var ya := maxf(float(runs[j]), top)
			var yb := minf(float(runs[j + 1]), bottom)
			if yb <= ya:
				continue
			var lap := maxf(ya, bottom - 18.0)
			if lap > ya:
				c.draw_rect(Rect2(sx, ya, step, lap - ya), body)
				if ya == top and top > -4.0:            # the sun on its top
					c.draw_rect(Rect2(sx, ya, step, 3.0), rim)
			if yb > lap:
				c.draw_rect(Rect2(sx, lap, step, yb - lap), belly)
				if yb == bottom:
					c.draw_rect(Rect2(sx, yb - 3.0, step, 3.0), under)

## Slanting sun through the falling water.
func _beams(c: CanvasItem, a: float) -> void:
	if a <= 0.01:
		return
	var none := PackedVector2Array()
	for k in 3:
		var x0 := -160.0 + k * 230.0 - view_x * 0.15
		var w := 70.0 + 30.0 * k
		var top := Color(1.0, 0.88, 0.5, 0.13 * a)
		var low := Color(1.0, 0.9, 0.55, 0.0)
		c.draw_primitive(PackedVector2Array([Vector2(x0, -10), Vector2(x0 + w, -10), Vector2(x0 + w + 330, 470), Vector2(x0 + 330, 470)]),
			PackedColorArray([top, top, low, low]), none)

# ---------------------------------------------------------------- the rain

func _far(c: CanvasItem, pw: float) -> void:
	if pw < 0.02:
		return
	var lines := PackedVector2Array()
	for i in (60 if light else 190):
		if Kit.noise(i + 50) > pw:
			continue
		var run: float = Kit.noise(i + 9) * 7000.0 + s.t * (9.0 + 4.0 * Kit.noise(i))
		var turn := int(run / 420.0)
		var y := fposmod(run, 420.0) - 50.0
		var x := fposmod(Kit.noise(i * 17 + turn * 71) * 1100.0 - view_x * 0.4 - y * 0.06, 1100.0) - 70.0
		var long := 22.0 + 14.0 * Kit.noise(i + 4)
		_streak(lines, Vector2(x, y), Vector2(x - long * 0.06, y + long))
	if lines.size() > 1:
		c.draw_multiline(lines, Color(1.0, 0.86, 0.5, 0.55 * pw), 1.3)

func _drops(c: CanvasItem) -> void:
	var lean := 0.07
	var streaks := PackedVector2Array()
	var beads := PackedVector2Array()
	var rings := PackedVector2Array()
	var tones := PackedColorArray()
	var wet: float = s.wet
	for i in (100 if light else 300):
		var whole := 36.0 + 18.0 * Kit.noise(i + 1)
		var cl: float = s.clock + Kit.noise(i + 2) * 900.0
		var cyc := int(cl / whole)
		var age := cl - cyc * whole
		var n := i * 37 + cyc * 911
		var born := int(floor(float(s.clock) - age))
		if Kit.noise(n + 3) > float(s.ph[posmod(born, 64)]):
			continue
		var x := _place(Kit.noise(n + 4) * ROAD)
		if x < -20.0 or x > 980.0:
			continue
		var fall := 22.0
		var ground := 358.0 + 128.0 * Kit.noise(n + 5)
		var near := (ground - 356.0) / 130.0
		if age < fall:
			var up := (fall - age) * 26.0
			var long := 30.0 + 22.0 * near
			_streak(streaks, Vector2(x + (up + long) * lean, ground - up - long), Vector2(x + up * lean, ground - up))
			continue
		var u := (age - fall) / (whole - fall)
		if u < 0.45:            # the crown: beads jump out and fall back
			var v := u / 0.45
			for k in (2 if light else 3):
				var way := (k - 1.0 if not light else k * 2.0 - 1.0) * (4.0 + 5.0 * near)
				var bead := Vector2(x + way * (0.35 + v), ground - (6.0 + 9.0 * near) * 4.0 * v * (1.0 - v) * (0.7 + 0.5 * Kit.noise(n + k)))
				beads.append(bead)
				beads.append(bead + Vector2(way * 0.1, 2.2))
		if not light and wet > 0.15 and i % 2 == 0:
			_ring(rings, tones, Vector2(x, ground), 2.0 + (9.0 + 12.0 * near) * Kit.ease_out(u), Color(1.0, 0.95, 0.82, 0.5 * (1.0 - u) * wet))
	if rings.size() > 1:
		c.draw_multiline_colors(rings, tones, 1.4)
	if streaks.size() > 1:
		c.draw_multiline(streaks, Color(GOLD, 0.85), 2.0)
	if beads.size() > 1:
		c.draw_multiline(beads, Color(1.0, 0.97, 0.86, 0.85), 2.2)

func _fat(c: CanvasItem) -> void:
	var lines := PackedVector2Array()
	var heads := PackedVector2Array()
	var beads := PackedVector2Array()
	var rings := PackedVector2Array()
	var tones := PackedColorArray()
	for d: Dictionary in s.fat:
		var age: float = s.t - int(d.t)
		var x := _place(d.x)
		if x < -30.0 or x > 990.0:
			continue
		var g: float = d.g
		var near := (g - 356.0) / 130.0
		if age < FAT_FALL:
			var up := (FAT_FALL - age) * 22.0
			var head := Vector2(x + up * 0.07, g - up)
			_streak(lines, head + Vector2(52.0 * 0.07, -52.0), head)
			if not (_sheltered(head.x) and head.y > SHELTER.z and head.y < SHELTER.w):
				heads.append(head + Vector2(0.4, -5.0))
				heads.append(head)
			continue
		var u := (age - FAT_FALL) / 24.0
		var v := minf(u / 0.6, 1.0)
		if u < 0.6:
			for k in 5:
				var way := (k - 2.0) * (5.0 + 6.0 * near)
				var bead := Vector2(x + way * (0.3 + v), g - (10.0 + 12.0 * near) * 4.0 * v * (1.0 - v) * (0.7 + 0.5 * Kit.noise(int(d.n) + k)))
				beads.append(bead)
				beads.append(bead + Vector2(way * 0.08, 3.0))
		_ring(rings, tones, Vector2(x, g), 3.0 + (14.0 + 14.0 * near) * Kit.ease_out(u), Color(1.0, 0.95, 0.84, 0.6 * (1.0 - u)))
	if rings.size() > 1:
		c.draw_multiline_colors(rings, tones, 1.6)
	if lines.size() > 1:
		c.draw_multiline(lines, Color(1.0, 0.82, 0.4, 0.9), 3.4)
	if heads.size() > 1:
		c.draw_multiline(heads, Color(1.0, 1.0, 0.92), 5.5)
	if beads.size() > 1:
		c.draw_multiline(beads, Color(1.0, 0.98, 0.9, 0.95), 2.6)

func _spots(c: CanvasItem) -> void:
	var wet: float = s.wet
	for sp: Dictionary in s.spots:
		var age: float = s.t - int(sp.t)
		var x := _place(sp.x)
		if x < -30.0 or x > 990.0:
			continue
		var g: float = sp.g
		var n: int = sp.n
		var r := (10.0 + 6.0 * Kit.noise(n)) * (0.65 + 0.45 * (g - 356.0) / 130.0) * Kit.ease_out(Kit.span(age, 0, 5))
		var alpha := 0.42 * (1.0 - Kit.span(age, 180, 540)) * (1.0 - 0.8 * wet)
		if alpha <= 0.01:
			continue
		var col := Color(0.2, 0.07, 0.22, alpha)
		c.draw_set_transform(Vector2(x, g), 0.0, Vector2(1.0, 0.32))
		c.draw_circle(Vector2.ZERO, r, col)
		c.draw_circle(Vector2(r * (Kit.noise(n + 1) - 0.5), r * 0.4), r * 0.6, col)
	c.draw_set_transform(Vector2.ZERO)

## The arches gather the water: glints run down each curve to the crown, the crown hangs threads, the threads break into beads.
func _arches(c: CanvasItem) -> void:
	var t: float = s.t
	if t < s.p0 + 35 or t > s.p1 + 300:
		return
	var g := _flow(t)
	var v := 7.0
	var lines := PackedVector2Array()
	var beads := PackedVector2Array()
	var glints := PackedVector2Array()
	var shine := PackedColorArray()
	var offs := [-0.34, 0.04, 0.36]
	for ai in ARCHES.size():
		var a := ARCHES[ai]
		for m in 2:
			if m == 1 and a.x >= 960.0:
				continue
			var cx := (a.x if m == 0 else 1920.0 - a.x) - view_x
			if cx < -a.y - 10.0 or cx > 970.0 + a.y:
				continue
			var centre := Vector2(cx, a.z + a.y)
			if g > 0.02:
				for k in (1 if light else 3):
					for side in 2:
						var u := fposmod(t * 0.011 + k * 0.33 + side * 0.17 + ai * 0.21, 1.0)
						var ang := -PI + u * PI * 0.5 if side == 0 else -u * PI * 0.5
						glints.append(centre + Vector2.from_angle(ang - 0.09) * (a.y + 1.0))
						glints.append(centre + Vector2.from_angle(ang + 0.09) * (a.y + 1.0))
						shine.append(Color(1.0, 1.0, 0.92, 0.85 * minf(g * 2.0, 1.0) * Kit.swell(u)))
			for j in 3:
				if light and j == 1:
					continue
				var off: float = offs[j] * a.y * (1.0 if m == 0 else -1.0)
				var x0 := cx + off
				if x0 < -4.0 or x0 > 964.0:
					continue
				var top := a.z + a.y - sqrt(a.y * a.y - off * off)
				var length := a.w - top
				var id := ai * 7 + j + m * 50
				var phase := Kit.noise(id) * 10.0
				var q0 := int(ceil((t - length / v + phase) * v / 10.0))
				var q1 := int(floor((t + phase) * v / 10.0))
				for q in range(q0, q1 + 1):
					var tb := q * 10.0 / v - phase
					var gq := _flow(tb)
					if gq <= 0.0:
						continue
					var y := top + (t - tb) * v
					var x := x0 + sin(y * 0.06 + t * 0.25 + id) * 0.9
					if gq >= 0.7:
						lines.append(Vector2(x, maxf(y - 10.5, top)))
						lines.append(Vector2(x, minf(y, a.w)))
					elif Kit.noise(q * 13 + id) < pow(gq / 0.7, 1.6) * 0.9 + 0.05:
						beads.append(Vector2(x, y - 2.0 - 4.0 * gq))
						beads.append(Vector2(x, y))
				if a.w >= 290.0 and g > 0.2 and not light:     # spray where the thread meets the stone
					for k in 3:
						var u := fposmod(t * 0.07 + k * 0.33 + id * 0.1, 1.0)
						var way := (k - 1.0) * 6.0
						var bead := Vector2(x0 + way * u, a.w - 9.0 * 4.0 * u * (1.0 - u))
						beads.append(bead)
						beads.append(bead + Vector2(0, 1.8))
	if glints.size() > 1:
		c.draw_multiline_colors(glints, shine, 2.2)
	if lines.size() > 1:
		c.draw_multiline(lines, Color(0.96, 0.95, 0.86, 0.72), 1.7)
	if beads.size() > 1:
		c.draw_multiline(beads, Color(1.0, 0.98, 0.9, 0.9), 2.0)

# ---------------------------------------------------------------- the street

func _street(c: CanvasItem, pw: float) -> void:
	var w: float = s.wet
	if w <= 0.01:
		return
	c.draw_rect(Rect2(0, 358, Kit.W, Kit.H - 358), Color(0.17, 0.05, 0.22, 0.3 * w))
	var sky := Color(0.6, 0.74, 1.0, 0.24 * w)
	c.draw_primitive(PackedVector2Array([Vector2(0, 359), Vector2(Kit.W, 359), Vector2(Kit.W, 420), Vector2(0, 420)]),
		PackedColorArray([sky, sky, Color(sky, 0.0), Color(sky, 0.0)]), PackedVector2Array())
	# the white piers lie in the water, broken by ripples
	var marks := PackedVector2Array()
	var tones := PackedColorArray()
	for p in PIERS:
		for m in 2:
			var sx: float = (p if m == 0 else 1920.0 - p) - view_x
			if sx < -40.0 or sx > 1000.0:
				continue
			for k in (3 if light else 6):
				var y := 372.0 + k * 15.0
				var wob := sin(s.t * 0.07 + k * 1.3 + p) * (2.0 + 4.0 * pw)
				var half := 17.0 - k * 1.6
				marks.append(Vector2(sx - half + wob, y))
				marks.append(Vector2(sx + half + wob, y))
				tones.append(Color(1.0, 0.93, 0.92, 0.26 * w * (1.0 - k / 7.0)))
	if marks.size() > 1:
		c.draw_multiline_colors(marks, tones, 5.0)
	# when the sun has the street again, a few glints wink on the wet stone
	if pw < 0.3 and w > 0.2:
		var stars := PackedVector2Array()
		var lit := PackedColorArray()
		for k in (3 if light else 9):
			var clock: float = s.t + Kit.noise(k + 900) * 600.0
			var cyc := int(clock / 80.0)
			var age := clock - cyc * 80.0
			var n := k * 13 + cyc * 77
			var x := _place(Kit.noise(n + 901) * ROAD)
			var y := 366.0 + Kit.noise(n + 902) * 115.0
			var b := Kit.swell(age / 80.0) * (w - 0.2) * (1.0 - pw / 0.3)
			var r := 2.0 + 4.0 * b
			var col := Color(1.0, 0.96, 0.75, 0.9 * b)
			stars.append(Vector2(x - r, y))
			stars.append(Vector2(x + r, y))
			stars.append(Vector2(x, y - r * 0.8))
			stars.append(Vector2(x, y + r * 0.8))
			lit.append(col)
			lit.append(col)
		c.draw_multiline_colors(stars, lit, 1.5)

## One flower of the big plant: three papery petals seen as one turning leaf, bright face, dark back, thin when edge on.
func _petal(c: CanvasItem, at: Vector2, size: float, angle: float, turn: float, n: int, alpha: float) -> void:
	var face := cos(turn)
	var col: Color = PINK[n % 4]
	if face < 0.0:
		col = col.darkened(0.4)
	elif face > 0.85:
		col = col.lightened(0.35)
	col.a = alpha
	var across := Vector2.from_angle(angle) * size * maxf(absf(face), 0.16)
	var along := Vector2.from_angle(angle + PI * 0.5) * size
	c.draw_set_transform_matrix(Transform2D(across, along, at))
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, -0.6), Vector2(0.45, -0.2), Vector2(0.4, 0.3), Vector2(0, 0.55),
		Vector2(-0.4, 0.3), Vector2(-0.45, -0.2)]), col)

func _petals(c: CanvasItem) -> void:
	for p: Dictionary in s.petals:
		var n: int = p.n
		if light and n % 3 != 0:
			continue
		var age: float = s.t - int(p.t)
		var y0: float = p.y
		var g: float = p.g
		var fall := (g - y0) / 2.3
		var size := 11.0 + 4.0 * Kit.noise(n + 1)
		for m in 2:
			var wx: float = p.x if m == 0 else 1920.0 - float(p.x)
			var sx := wx - view_x + minf(age, fall) * 0.22
			if sx < -20.0 or sx > 980.0:
				continue
			if age < fall:
				var u := age / fall
				var loose := minf(1.0, (1.0 - u) * 6.0)
				var speed := 0.07 + 0.05 * Kit.noise(n + 2)
				var at := Vector2(sx + sin(age * speed + n) * 14.0 * loose, y0 + age * 2.3 + cos((age * speed + n) * 2.0) * 4.0 * loose)
				_petal(c, at, size, sin(age * speed + n) * 0.8 + n, age * speed * 2.4 + n, n, 1.0)
			else:
				var alpha := 1.0 - Kit.span(age - fall, 600, 760)
				var col: Color = PINK[n % 4].darkened(0.05 + 0.18 * Kit.noise(n + 3))
				col.a = alpha
				c.draw_set_transform_matrix(Transform2D(Vector2(size * 0.6, size * 0.08), Vector2(size * 0.3 * (Kit.noise(n) - 0.5), size * 0.22), Vector2(sx, g)))
				c.draw_circle(Vector2.ZERO, 1.0, col)
	c.draw_set_transform(Vector2.ZERO)

func _steam_up(c: CanvasItem) -> void:
	var t: float = s.t
	if light or t < s.steam0 or t > s.steam0 + 620:
		return
	for i in 44:
		var period := 150.0 + 60.0 * Kit.noise(i + 1)
		var since: float = t - s.steam0 - Kit.noise(i) * 110.0
		if since < 0.0:
			continue
		var cyc := int(since / period)
		var age := since - cyc * period
		var k := _steam(t - age)
		if k <= 0.01:
			continue
		var n := i * 53 + cyc * 197
		var x := _place(Kit.noise(n + 300) * ROAD)
		if x < -80.0 or x > 1000.0:
			continue
		var y := 370.0 + Kit.noise(n + 301) * 110.0
		var alpha := 0.2 * k * Kit.swell(age / period)
		for j in 4:         # a wisp: thin at the street, wider and fainter as it climbs and leans with the breeze
			var climb := age * 0.6 + j * 16.0
			var at := Vector2(x + climb * 0.55 + sin(climb * 0.05 + n + j) * 7.0, y - climb)
			var r := 7.0 + climb * 0.16
			c.draw_set_transform(at, 0.0, Vector2(1.5, 0.8))
			c.draw_circle(Vector2.ZERO, r, Color(1.0, 0.97, 0.93, alpha * (1.0 - j * 0.18)))
	c.draw_set_transform(Vector2.ZERO)

# ---------------------------------------------------------------- painting

func draw(c: CanvasItem) -> void:
	var pw := _power(s.t)
	_rainbow(c, _bow())
	_cloud(c)
	if pw > 0.01:
		c.draw_rect(Rect2(0, 0, Kit.W, Kit.H), Color(1.0, 0.74, 0.3, 0.1 * pw))   # sun through the water: gold, not grey
	_beams(c, pw + 0.5 * _steam(s.t))
	_far(c, pw)
	_arches(c)
	_street(c, pw)
	_spots(c)
	_drops(c)
	_fat(c)
	_petals(c)
	_steam_up(c)

func draw_front(c: CanvasItem) -> void:
	var streaks := PackedVector2Array()
	var beads := PackedVector2Array()
	for i in (4 if light else 12):
		var whole := 46.0 + 14.0 * Kit.noise(i + 601)
		var cl: float = s.clock + Kit.noise(i + 602) * 900.0
		var cyc := int(cl / whole)
		var age := cl - cyc * whole
		var n := i * 41 + cyc * 733 + 5000
		var born := int(floor(float(s.clock) - age))
		if Kit.noise(n + 3) > float(s.ph[posmod(born, 64)]):
			continue
		var x := _place(Kit.noise(n + 4) * ROAD)
		if x < -20.0 or x > 980.0:
			continue
		var fall := 16.0
		var ground := 492.0 + 42.0 * Kit.noise(n + 5)
		if age < fall:
			var up := (fall - age) * 36.0
			_streak(streaks, Vector2(x + (up + 16.0) * 0.07, ground - up - 16.0), Vector2(x + up * 0.07, ground - up))
			continue
		var u := (age - fall) / (whole - fall)
		if u < 0.4:
			var v := u / 0.4
			for k in 3:
				var way := (k - 1.0) * 9.0
				var bead := Vector2(x + way * (0.35 + v), ground - 16.0 * 4.0 * v * (1.0 - v))
				beads.append(bead)
				beads.append(bead + Vector2(way * 0.1, 2.6))
	if streaks.size() > 1:
		c.draw_multiline(streaks, Color(GOLD, 0.55), 1.3)
	if beads.size() > 1:
		c.draw_multiline(beads, Color(1.0, 0.97, 0.86, 0.8), 2.4)

# ---------------------------------------------------------------- sounds (made of numbers)

## Rain on stone: soft noise that grows, holds and is cut short, with single drops ticking inside it.
func _pour_sound(seconds: float, cut: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var n := int(seconds * Synth.RATE)
	out.resize(n)
	var state := 2024
	var low := 0.0
	var high := 0.0
	var pat := 0.0
	for i in n:
		state = (state * 1103515245 + 12345) & 0x7fffffff
		var v := float((state >> 8) % 2001) / 1000.0 - 1.0
		low = lerpf(v, low, 0.82)
		high = lerpf(v, high, 0.25)
		if (state >> 5) % 1400 == 0:
			pat = 0.6
		pat *= 0.9
		var at := float(i) / Synth.RATE
		var grow := minf(1.0, at / 1.4)
		var env := grow * grow * (1.0 - clampf((at - cut) / 0.14, 0.0, 1.0))
		out[i] = (low * 0.5 + high * 0.13 + pat * v) * 0.32 * env
	return out

func make_sounds() -> Dictionary:
	var drip := Synth.tone(2100, 900, 0.07, 0.12)
	var times := [0.0, 0.3, 0.55, 0.95, 1.4, 2.0, 2.7]
	var pitch := [2100.0, 1700.0, 2400.0, 1500.0, 1900.0, 1300.0, 1700.0]
	for k in range(1, times.size()):
		drip = Synth.after(drip, Synth.tone(pitch[k], pitch[k] * 0.45, 0.08, 0.12 * (1.0 - k * 0.1)), times[k])
	var out := {
		"plip": Synth.mix([Synth.tone(1350, 420, 0.07, 0.17), Synth.hiss(0.05, 0.07, 0.1)]),
		"plop": Synth.mix([Synth.tone(820, 250, 0.1, 0.2), Synth.hiss(0.05, 0.06, 0.3)]),
		"drip": drip,
		"steam": Synth.hiss(2.4, 0.05, 0.55),
		"shine": Synth.after(Synth.after(Synth.tone(784, 784, 1.1, 0.06, "triangle", 0.06), Synth.tone(988, 988, 1.1, 0.05, "triangle", 0.06), 0.16),
			Synth.tone(1175, 1175, 1.3, 0.05, "triangle", 0.06), 0.32)}
	for k in POUR.size():
		var cut := (POUR[k] + 20 + 6) / 60.0
		out["pour%d" % k] = _pour_sound(cut + 0.2, cut)
	return out
