extends "res://kit/piece.gd"
## FROST. The coldest morning of the year in the park by the lake.
## Times of the film (every tick count below is drawn in tick, so the next morning never repeats them):
## 0.0 s   the lawn is white: frost only on the painted grass, deep and thick inside the lawn, thinner at its edges. A pale
##          blue veil over the pink sky. The bench wears a skin of ice, the lamp glass is milky, the puddles on the path are
##          sheets of ice. Tiny points sparkle on the frost, each on its own clock, a few at a time, never all together.
##          Thin threads of vapour rise from the lake, straight up, because there is no wind.
## 0.5 s   the sun comes over the buildings: a line of warm light walks over the lawn, outward from under the sun (the
##          right edge of the painting), slanted because the far grass gets the light first. In front of it all is white.
##          Behind it the frost melts in a second and a half: the deep grass turns green first, the edges last, and for a
##          moment drops shine on the grass. Under the big pine the frost holds three times longer (shade).
## 1.5 s+  now and then the thin ice of a puddle breaks by itself: a star of cracks in six ticks, with a tiny crack sound.
## 5.5 s   a jay flies in and lands on the icy seat of the bench, slips sideways leaning back, then stands puffed up and
##          looks back at the ice, offended, and shakes itself (drops fly). Later it flies away; another one comes after ten
##          to seventeen seconds, on one of the two benches.
## 6.0 s   the line reaches the bench: it drips from the front of the seat while its ice skin melts.
## 7.5 s   a lavender cloud, seen coming since 4 s, slides in front of the sun. The light goes away over a second, and
##          the frost comes back, growing in from the edges of the lawn in small needles, with tiny tinkles.
## 11 s    the cloud leaves the sun and the light comes back as a new line walking out from under the sun.
## then    the next cloud comes thirteen to twenty-five seconds after, and covers the sun for its own time.
## The street where the fighters stand stays clear: only a thin line of frost on the top of the far curb.
## The light version: the frost and the line of light (fewer rows and columns), the cloud, no needles, vapour, bird,
## sparkles, drops or cracks.
const BAND := 32.0          # the frost is kept in bands of the ground, 32 px wide, over the painting and its mirror
const NB := 60
const SUN := 960.0          # the sun stands over the seam of the painting and its mirror
const SKEW := 0.45          # the far grass gets the light first
const MELT := 1.0 / 85.0
const GROW := 1.0 / 120.0
const JAY := 0.6
const LAND := 80
const SEAT_Y := 307.0
const BENCH_X: Array[float] = [512.0, 1408.0]
const GLASS := Rect2(405, 184, 22, 18)
## Puddles on the path: x, y, half width.
const PUDDLES: Array[Vector3] = [Vector3(245, 325, 24), Vector3(352, 329, 17), Vector3(800, 328, 22), Vector3(905, 321, 19)]
## The puddles that the camera can reach (the mirror copies of the two left ones stand beyond x 1440).
const SEEN: Array[int] = [0, 1, 2, 3, 6, 7]
const ICE := Color(0.9, 0.95, 1.0)
const COLD := Color(0.48, 0.64, 1.0)
const WARM := Color(1.0, 0.74, 0.4)
const GOLDEN := Color(1.0, 0.93, 0.78)
## Where the painting shows grass, in rows 2 px high: y, then for each run x from, x to, and how deep inside the lawn it is (0 edge, 4 deep).
const ROWS: Array = [
	[218, 10, 18, 0, 28, 42, 0, 458, 492, 0, 496, 524, 0, 532, 594, 0, 598, 652, 0, 660, 714, 0, 720, 780, 0, 792, 834, 0, 854, 864, 0, 876, 892, 0],
	[220, 34, 42, 0, 278, 288, 0, 336, 352, 0, 378, 402, 0, 428, 526, 0, 530, 652, 0, 660, 716, 0, 720, 778, 0, 782, 864, 0, 868, 960, 0],
	[222, 34, 42, 0, 60, 68, 0, 198, 210, 0, 218, 258, 0, 262, 288, 0, 304, 318, 0, 346, 404, 0, 428, 526, 1, 532, 620, 1, 624, 636, 0, 670, 714, 1, 718, 776, 1, 780, 858, 1, 874, 920, 1, 936, 960, 1],
	[224, 26, 42, 0, 56, 68, 0, 90, 116, 0, 120, 210, 0, 224, 258, 0, 262, 316, 0, 324, 404, 0, 428, 524, 2, 532, 706, 0, 720, 790, 1, 794, 860, 2, 864, 872, 1, 876, 932, 2, 938, 960, 2],
	[226, 64, 76, 0, 90, 116, 0, 120, 142, 0, 146, 256, 1, 264, 296, 1, 300, 404, 1, 428, 512, 2, 540, 834, 2, 838, 874, 0, 878, 934, 3, 938, 960, 3],
	[228, 64, 76, 0, 90, 404, 0, 428, 496, 1, 530, 960, 1],
	[230, 64, 78, 0, 90, 108, 0, 112, 404, 0, 428, 960, 0],
	[232, 40, 48, 0, 56, 66, 0, 228, 276, 0, 282, 290, 0, 364, 388, 0, 392, 402, 0, 458, 532, 0, 540, 960, 0],
	[234, 90, 98, 0],
	[294],
	[296, 896, 904, 0, 922, 960, 0],
	[298, 914, 960, 0],
	[300, 890, 960, 0],
	[302, 144, 162, 0, 854, 960, 1],
	[304, 144, 192, 0, 822, 960, 1],
	[306, 144, 222, 1, 478, 500, 0, 518, 526, 0, 770, 960, 1],
	[308, 144, 254, 1, 546, 560, 0, 758, 960, 1],
	[310, 144, 300, 0, 758, 948, 1],
	[312, 144, 398, 0, 436, 450, 0, 514, 522, 0, 566, 574, 0, 758, 922, 1],
	[314, 164, 404, 1, 428, 466, 0, 482, 574, 0, 758, 888, 1],
	[316, 192, 404, 1, 428, 574, 1, 758, 858, 0],
	[318, 224, 404, 1, 428, 574, 2, 758, 820, 0],
	[320, 268, 404, 0, 428, 544, 2, 558, 574, 0, 758, 772, 0],
	[322, 318, 404, 0, 428, 574, 1],
	[324, 144, 156, 0, 378, 402, 0, 428, 574, 0, 926, 948, 0],
	[326, 144, 184, 0, 550, 574, 0, 616, 772, 0, 886, 960, 0],
	[328, 144, 208, 1, 472, 536, 0, 548, 574, 0, 616, 774, 0, 880, 960, 0],
	[330, 4, 246, 0, 452, 532, 0, 554, 574, 0, 616, 722, 0, 852, 960, 1],
	[332, 4, 294, 1, 444, 456, 0, 468, 520, 0, 616, 658, 0, 820, 960, 2],
	[334, 0, 350, 2, 604, 616, 0, 782, 960, 2],
	[336, 0, 398, 3, 536, 544, 0, 766, 960, 3],
	[338, 0, 398, 4, 434, 442, 0, 728, 960, 3],
	[340, 0, 386, 4, 432, 460, 1, 678, 960, 3],
	[342, 0, 402, 4, 428, 470, 0, 618, 960, 3],
	[344, 0, 960, 4],
	[346, 0, 960, 4],
	[348, 0, 960, 4],
	[350, 0, 960, 3],
	[352, 0, 960, 3],
	[354, 0, 960, 2],
	[356, 0, 960, 1],
	[358, 34, 52, 0, 82, 204, 0, 234, 420, 0, 434, 960, 0],
	[360, 0, 960, 0]]
## 300 points of grass: x, y, depth.
const SPOTS: Array[int] = [
	40, 219, 0, 498, 219, 0, 558, 219, 0, 626, 219, 0, 762, 219, 0, 888, 219, 0, 390, 221, 0, 584, 221, 0, 706, 221, 0, 752, 221, 0,
	916, 221, 0, 36, 223, 0, 304, 223, 0, 362, 223, 0, 438, 223, 1, 482, 223, 1, 494, 223, 1, 514, 223, 1, 732, 223, 1, 912, 223, 1,
	90, 225, 0, 202, 225, 0, 296, 225, 0, 354, 225, 0, 396, 225, 1, 478, 225, 2, 628, 225, 0, 696, 225, 2, 738, 225, 1, 950, 225, 2,
	952, 225, 2, 290, 227, 1, 314, 227, 0, 384, 227, 2, 704, 227, 0, 770, 227, 0, 800, 227, 2, 898, 227, 0, 254, 229, 0, 432, 229, 1,
	478, 229, 1, 602, 229, 2, 660, 229, 1, 680, 229, 1, 742, 229, 1, 872, 229, 1, 242, 231, 0, 370, 231, 0, 448, 231, 0, 466, 231, 0,
	490, 231, 0, 662, 231, 0, 742, 231, 0, 764, 231, 0, 886, 231, 1, 890, 231, 0, 916, 231, 1, 60, 233, 0, 244, 233, 0, 256, 233, 0,
	652, 233, 0, 742, 233, 0, 756, 233, 0, 806, 233, 0, 944, 233, 0, 948, 233, 0, 952, 233, 0, 958, 233, 0, 896, 297, 0, 944, 299, 1,
	890, 301, 0, 158, 303, 0, 870, 303, 0, 174, 305, 0, 848, 305, 0, 886, 305, 0, 912, 305, 2, 936, 305, 2, 948, 305, 2, 956, 305, 2,
	146, 307, 1, 166, 307, 1, 170, 307, 1, 184, 307, 0, 790, 307, 0, 548, 309, 0, 818, 309, 1, 848, 309, 1, 860, 309, 2, 918, 309, 1,
	926, 309, 1, 290, 311, 0, 762, 311, 1, 836, 311, 2, 882, 311, 1, 914, 311, 0, 308, 313, 0, 348, 313, 0, 570, 313, 0, 232, 315, 1,
	820, 315, 1, 836, 315, 0, 434, 317, 1, 450, 317, 1, 532, 317, 1, 542, 317, 1, 570, 317, 1, 770, 317, 1, 776, 317, 1, 292, 319, 1,
	316, 319, 1, 774, 319, 0, 808, 319, 0, 472, 321, 0, 524, 321, 2, 768, 321, 0, 320, 323, 0, 324, 323, 0, 378, 323, 0, 496, 323, 1,
	528, 323, 1, 572, 323, 0, 456, 325, 0, 566, 327, 0, 622, 327, 0, 680, 327, 0, 886, 327, 0, 918, 327, 0, 932, 327, 0, 952, 327, 0,
	496, 329, 0, 634, 329, 0, 676, 329, 0, 882, 329, 0, 894, 329, 0, 898, 329, 0, 44, 331, 0, 66, 331, 0, 148, 331, 2, 186, 331, 1,
	462, 331, 0, 496, 331, 0, 514, 331, 0, 526, 331, 0, 32, 333, 1, 228, 333, 0, 454, 333, 0, 470, 333, 0, 846, 333, 0, 864, 333, 1,
	912, 333, 2, 916, 333, 3, 938, 333, 3, 80, 335, 2, 98, 335, 2, 138, 335, 2, 212, 335, 2, 284, 335, 0, 298, 335, 0, 318, 335, 0,
	858, 335, 1, 878, 335, 2, 888, 335, 3, 918, 335, 4, 952, 335, 4, 22, 337, 3, 108, 337, 3, 112, 337, 3, 136, 337, 3, 156, 337, 4,
	182, 337, 4, 210, 337, 3, 272, 337, 1, 308, 337, 1, 816, 337, 1, 856, 337, 2, 884, 337, 3, 888, 337, 4, 6, 339, 3, 26, 339, 4,
	134, 339, 4, 150, 339, 4, 230, 339, 4, 756, 339, 0, 266, 341, 3, 282, 341, 3, 318, 341, 2, 336, 341, 2, 456, 341, 0, 684, 341, 0,
	736, 341, 0, 860, 341, 4, 894, 341, 4, 914, 341, 4, 952, 341, 4, 64, 343, 4, 122, 343, 4, 128, 343, 4, 160, 343, 4, 700, 343, 0,
	752, 343, 2, 6, 345, 0, 130, 345, 4, 292, 345, 4, 392, 345, 1, 402, 345, 0, 414, 345, 0, 484, 345, 0, 698, 345, 1, 720, 345, 2,
	722, 345, 2, 800, 345, 4, 810, 345, 4, 924, 345, 4, 956, 345, 4, 46, 347, 4, 78, 347, 4, 134, 347, 2, 232, 347, 4, 290, 347, 4,
	346, 347, 4, 362, 347, 4, 408, 347, 0, 446, 347, 3, 508, 347, 0, 588, 347, 1, 710, 347, 3, 766, 347, 4, 954, 347, 4, 28, 349, 1,
	110, 349, 4, 426, 349, 1, 432, 349, 3, 440, 349, 4, 514, 349, 1, 556, 349, 1, 612, 349, 2, 744, 349, 4, 826, 349, 4, 18, 351, 2,
	42, 351, 3, 98, 351, 3, 156, 351, 3, 342, 351, 3, 490, 351, 2, 536, 351, 2, 538, 351, 2, 596, 351, 3, 606, 351, 3, 634, 351, 3,
	640, 351, 3, 664, 351, 4, 694, 351, 4, 800, 351, 4, 40, 353, 2, 196, 353, 2, 520, 353, 3, 670, 353, 3, 740, 353, 3, 746, 353, 3,
	920, 353, 3, 930, 353, 3, 4, 355, 0, 78, 355, 1, 92, 355, 1, 216, 355, 1, 282, 355, 1, 436, 355, 1, 516, 355, 2, 768, 355, 1,
	800, 355, 2, 858, 355, 2, 4, 357, 0, 26, 357, 0, 42, 357, 0, 122, 357, 1, 204, 357, 0, 230, 357, 0, 232, 357, 0, 242, 357, 1,
	296, 357, 1, 332, 357, 0, 338, 357, 0, 450, 357, 0, 466, 357, 1, 662, 357, 1, 710, 357, 1, 898, 357, 1, 112, 359, 0, 162, 359, 0,
	186, 359, 0, 200, 359, 0, 258, 359, 0, 292, 359, 0, 650, 359, 0, 700, 359, 0, 750, 359, 0, 840, 359, 0, 924, 359, 0, 950, 359, 0]
## The wood of the bench, 1 px rows: y, then x from, x to.
const BENCH: Array = [
	[280, 498, 501, 504, 540],
	[281, 455, 458, 459, 540],
	[282, 459, 541, 543, 546],
	[283, 459, 541],
	[284, 460, 541],
	[285, 460, 519],
	[286, 464, 474],
	[287, 537, 542],
	[288, 461, 542],
	[289, 461, 542],
	[290, 461, 502, 503, 542],
	[291, 461, 542],
	[292, 461, 543],
	[293, 462, 533],
	[294, 474, 478],
	[296, 498, 506, 507, 543],
	[297, 477, 544],
	[298, 469, 474, 477, 544],
	[299, 467, 475, 478, 544],
	[300, 464, 472, 478, 544],
	[301, 463, 472, 478, 540],
	[302, 463, 472, 473, 476, 478, 507],
	[306, 525, 543, 544, 550],
	[307, 490, 554],
	[308, 477, 535, 539, 552, 559, 569],
	[309, 457, 463, 477, 504, 528, 565],
	[310, 459, 472, 475, 480, 483, 486, 494, 563],
	[311, 467, 472, 482, 540],
	[312, 481, 496]]
## The skyline near the sun: for each 4 px column from x 780, where the sky ends.
const SKYLINE: Array[int] = [106, 100, 98, 92, 97, 104, 109, 110, 111, 138, 100, 100, 99, 97, 91, 90, 99, 98, 101, 96, 99, 99, 103, 103, 145, 155, 153, 135, 134, 134, 128, 128, 164, 136, 134, 135, 138, 151, 152, 160, 159, 155, 152, 149, 152]

func info() -> Dictionary:
	return {"kind": "weather", "title": "Frost", "city": "curitiba", "seconds": 20}

func start() -> void:
	var f := []
	f.resize(NB)
	f.fill(1.0)
	s.f = f                 # frost of each band, 1 white, 0 green
	var w := []
	w.resize(NB)
	w.fill(0.0)
	s.w = w                 # how wet each band is: drops shine while it melts and a little after
	s.sun0 = rand_int(22, 48)
	s.sun_v = rand_float(1.35, 1.6)
	s.cin = rand_int(420, 490)       # the cloud covers the sun (cin) and leaves it (cout)
	s.cout = s.cin + rand_int(150, 210)
	s.back_v = rand_float(1.7, 2.3)
	s.cdir = rand_int(0, 1) * 2 - 1
	s.cw = rand_float(180.0, 240.0)
	s.cn = rand_int(0, 999)
	var cr := []
	cr.resize(8)
	cr.fill(-100000)
	s.cracks = cr
	var cs := []
	cs.resize(8)
	cs.fill(0)
	s.cseed = cs
	s.next_crack = rand_int(85, 140)
	s.next_tink = 0
	s.next_drip = 0
	s.jay = {}
	s.jays = 0
	s.next_jay = rand_int(250, 300)

# ---------------------------------------------------------------- the light, the frost

## Where the light of the sun reaches: 1 lit, 0 in the cold. A pure formula of the state.
func _lit(xw: float, y: float) -> float:
	var t: float = s.t
	var d := absf(xw - SUN) - (340.0 - y) * SKEW
	var sun0: float = s.sun0
	var sv: float = s.sun_v
	var sun := clampf(((t - sun0) * sv - d) / 24.0 + 0.5, 0.0, 1.0)
	var cin: float = s.cin
	if t < cin:
		return sun
	var cl := 1.0 - Kit.ease_io(Kit.span(t, cin, cin + 55))
	var cout: float = s.cout
	if t >= cout:
		var bv: float = s.back_v
		cl = maxf(cl, clampf(((t - cout) * bv - d) / 24.0 + 0.5, 0.0, 1.0))
	return sun * cl

func _band(list: Array, g: float) -> float:
	var u := g / BAND - 0.5
	var i := clampi(int(floor(u)), 0, NB - 1)
	var j := mini(i + 1, NB - 1)
	var a: float = list[i]
	var b: float = list[j]
	return lerpf(a, b, clampf(u - i, 0.0, 1.0))

func _pud_x(k: int) -> float:
	var p: Vector3 = PUDDLES[k % 4]
	return p.x if k < 4 else 1920.0 - p.x

# ---------------------------------------------------------------- tick

func tick(_inputs: Array) -> void:
	var now: int = s.t
	var f: Array = s.f
	var w: Array = s.w
	for b in NB:
		var x := (b + 0.5) * BAND
		var l := _lit(x, 340.0)
		var fv: float = f[b]
		var wv: float = w[b]
		if l > 0.5:
			if fv > 0.0:
				wv = 1.0
			var k := 0.3 if x < 150.0 or x > 1770.0 else 1.0     # the shade of the big pine
			fv = maxf(fv - MELT * k * l, 0.0)
			wv = maxf(wv - 1.0 / 160.0, 0.0)
		else:
			fv = minf(fv + GROW, 1.0)
			wv = maxf(wv - 1.0 / 45.0, 0.0)
		f[b] = fv
		w[b] = wv
	# the bench drips while it melts
	if now >= s.next_drip:
		for bx: float in BENCH_X:
			if _lit(bx, 320.0) > 0.5 and _band(w, bx) > 0.3:
				play("drip")
				break
		s.next_drip = now + rand_int(16, 44)
	# the frost grows back with tiny tinkles
	var cin: int = s.cin
	if now >= s.next_tink and now > cin + 30 and now < cin + 230 and now < int(s.cout):
		play("tink")
		s.next_tink = now + rand_int(22, 60)
	# a puddle breaks
	if now >= s.next_crack:
		s.next_crack = now + rand_int(140, 320)
		for tries in 3:
			var k: int = SEEN[rand_int(0, SEEN.size() - 1)]
			if _band(f, _pud_x(k)) > 0.6 and now - int(s.cracks[k]) > 400:
				s.cracks[k] = now
				s.cseed[k] = rand_int(0, 9999)
				play("crack")
				break
	for k in 8:
		if _band(f, _pud_x(k)) < 0.08:
			s.cracks[k] = -100000          # melted: the next ice is whole again
	# the next cloud, once the light is back everywhere
	var cout: int = s.cout
	var bv: float = s.back_v
	if now > cout and (now - cout) * bv > 1150.0:
		s.cin = now + rand_int(300, 720)
		s.cout = int(s.cin) + rand_int(140, 380)
		s.back_v = rand_float(1.5, 2.4)
		s.cdir = rand_int(0, 1) * 2 - 1
		s.cw = rand_float(170.0, 250.0)
		s.cn = rand_int(0, 999)
	_jay_tick(now)

func _jay_tick(now: int) -> void:
	if s.jay.is_empty():
		if now < s.next_jay:
			return
		var bench := 0 if int(s.jays) == 0 else rand_int(0, 1)
		var dir := rand_int(0, 1) * 2 - 1
		var bx: float = BENCH_X[bench] + rand_float(-30.0, 8.0) * dir
		var icy := _band(s.f, BENCH_X[bench]) > 0.45
		s.jay = {"t0": now, "bx": bx, "dir": dir, "slip": rand_float(16.0, 26.0) if icy else 0.0, "stay": rand_int(250, 380),
			"leave": rand_int(0, 1) * 2 - 1}
		s.jays = int(s.jays) + 1
		play("wings")
		return
	var a: int = now - int(s.jay.t0)
	var stay: int = s.jay.stay
	var slip: float = s.jay.slip
	if a == LAND:
		play("slip" if slip > 0.0 else "hop")
	elif a == LAND + 64:
		play("shake")
	elif a == stay:
		play("wings")
	elif a > stay + 75:
		s.jay = {}
		s.next_jay = now + rand_int(600, 1000)

# ---------------------------------------------------------------- drawing

## In draw the frost (fb), the light (lb) and the wet (wb) are read from the bands, once per frame.
func _at(list: PackedFloat32Array, xw: float, y: float) -> float:
	var d := absf(xw - SUN) - (340.0 - y) * SKEW
	var u := (SUN + signf(xw - SUN) * maxf(d, 0.0)) / BAND - 0.5
	var i := clampi(int(u), 0, NB - 1)
	var j := mini(i + 1, NB - 1)
	return lerpf(list[i], list[j], clampf(u - i, 0.0, 1.0))

## How white the grass is at (xw, y), deep inside the lawn (e 1) or at its edge (e 0): the edges freeze first and melt last.
func _wh(fb: PackedFloat32Array, xw: float, y: float, e: float) -> float:
	return clampf((_at(fb, xw, y) - 0.55 * e) / 0.45, 0.0, 1.0)

## The frost on the grass: one strip for each row of grass, its whiteness from band to band (the lookups are written out
## here, not called, because this is the busiest loop of the piece).
func _frost(c: CanvasItem, fb: PackedFloat32Array, lb: PackedFloat32Array, _wb: PackedFloat32Array) -> void:
	var vx := view_x
	var step := 80.0 if light else 30.0
	var rstep := 2 if light else 1
	var mottle := PackedFloat32Array()
	mottle.resize(64)
	for i in 64:
		mottle[i] = 1.0 if light else 0.84 + 0.16 * Kit.noise(i * 13 + 5)
	for r in range(0, ROWS.size(), rstep):
		var row: Array = ROWS[r]
		var y: float = row[0]
		var h := 3.0 if y >= 360.0 else 2.0 * rstep
		var tone := 0.88 * (0.88 + 0.12 * Kit.noise(int(y) * 7))
		var lean := (340.0 - y) * SKEW
		for q in range(1, row.size(), 3):
			var x0: float = row[q]
			var x1: float = row[q + 1]
			var e: float = row[q + 2]
			e *= 0.25 * 0.55
			for copy in 2:
				var a0 := x0 - vx if copy == 0 else 1920.0 - x1 - vx
				var a1 := x1 - vx if copy == 0 else 1920.0 - x0 - vx
				if a1 < 0.0 or a0 > 960.0:
					continue
				a0 = maxf(a0, -2.0)
				a1 = minf(a1, 962.0)
				if a1 - a0 < 1.0:
					continue
				var top := PackedVector2Array()
				var cols := PackedColorArray()
				var x := a0
				var any := false
				while true:
					var xw := x + vx
					var d := maxf(absf(xw - SUN) - lean, 0.0)
					var u := (SUN + d if xw > SUN else SUN - d) / BAND - 0.5
					var i := clampi(int(u), 0, NB - 1)
					var j := mini(i + 1, NB - 1)
					var k := clampf(u - i, 0.0, 1.0)
					var wh := clampf((lerpf(fb[i], fb[j], k) - e) / 0.45, 0.0, 1.0)
					var l := lerpf(lb[i], lb[j], k)
					any = any or wh > 0.01
					top.append(Vector2(x, y + h * 0.5))
					cols.append(Color(lerpf(ICE.r, GOLDEN.r, l), lerpf(ICE.g, GOLDEN.g, l), lerpf(ICE.b, GOLDEN.b, l), wh * tone * mottle[int(xw / 30.0) & 63]))
					if x >= a1:
						break
					x = minf(x + step, a1)
				if any:
					c.draw_polyline_colors(top, cols, h)

## The air: a cold blue veil, warm where the sun reaches. The sky warms with the whole sun, the ground where the light is.
func _air(c: CanvasItem, fb: PackedFloat32Array, lb: PackedFloat32Array, wb: PackedFloat32Array) -> void:
	var step := 64.0 if light else 32.0
	var ys: Array[float] = [0.0, 200.0, 300.0, 364.0, 540.0]
	var cold_a: Array[float] = [0.26, 0.24, 0.22, 0.17, 0.13]
	var warm_a: Array[float] = [0.07, 0.08, 0.11, 0.09, 0.05]
	var whole := _whole()
	var prev := PackedColorArray()
	var x := 0.0
	var px := 0.0
	while true:
		var now := PackedColorArray()
		var wx := x + view_x
		var here := (_at(lb, wx - 40.0, 330.0) + _at(lb, wx, 330.0) + _at(lb, wx + 40.0, 330.0)) / 3.0
		var wide := (_at(lb, wx - 160.0, 300.0) + _at(lb, wx + 160.0, 300.0) + here) / 3.0
		for k in ys.size():
			var l := whole if k == 0 else lerpf(whole, wide, 0.6) if k == 1 else here if k < 4 else lerpf(here, whole, 0.5)
			now.append(Color(COLD.lerp(WARM, l), lerpf(cold_a[k], warm_a[k], l)))
		if not prev.is_empty():
			for k in ys.size() - 1:
				c.draw_polygon(PackedVector2Array([Vector2(px, ys[k]), Vector2(x, ys[k]), Vector2(x, ys[k + 1]), Vector2(px, ys[k + 1])]),
					PackedColorArray([prev[k], now[k], now[k + 1], prev[k + 1]]))
		prev = now
		px = x
		if x >= 960.0:
			break
		x = minf(x + step, 960.0)

## How much of the sun is out, for the sky: it rises, a cloud hides it.
func _whole() -> float:
	var t: float = s.t
	var sun0: float = s.sun0
	var g := Kit.span(t, sun0, sun0 + 300.0)
	var cin: float = s.cin
	var cout: float = s.cout
	if t >= cin:
		g *= maxf(1.0 - Kit.ease_io(Kit.span(t, cin, cin + 55)), Kit.ease_io(Kit.span(t, cout, cout + 90)))
	return g

## The edge of the light, where it walks: a warm seam on the lawn, slanted.
func _seam(c: CanvasItem) -> void:
	var t: float = s.t
	var cin: float = s.cin
	var cout: float = s.cout
	var fronts: Array[Vector2] = []     # radius, strength
	var sun0: float = s.sun0
	var sv: float = s.sun_v
	var r := (t - sun0) * sv
	var shade := 1.0 if t < cin else 1.0 - Kit.span(t, cin, cin + 40)
	if r > -40.0 and r < 1200.0 and shade > 0.0:
		fronts.append(Vector2(r, shade * Kit.span(r, -40.0, 10.0)))
	if t >= cout and t < cout + 900:
		var bv: float = s.back_v
		var rb := (t - cout) * bv
		if rb < 1200.0:
			fronts.append(Vector2(rb, Kit.span(rb, -10.0, 30.0)))
	for fr in fronts:
		for side: float in [-1.0, 1.0]:
			var far := SUN + side * (fr.x + (340.0 - 214.0) * SKEW) - view_x
			var near := SUN + side * (fr.x + (340.0 - 366.0) * SKEW) - view_x
			if maxf(far, near) < -60.0 or minf(far, near) > 1020.0:
				continue
			var hot := Color(1.0, 0.88, 0.58, 0.45 * fr.y)
			var none := Color(1.0, 0.86, 0.55, 0.0)
			var out := side * 5.0
			var inner := -side * 70.0
			for span: Vector2 in [Vector2(214, 240), Vector2(298, 366)]:     # on the grass, not in the air over the lake
				var f0 := lerpf(far, near, (span.x - 214.0) / 152.0)
				var f1 := lerpf(far, near, (span.y - 214.0) / 152.0)
				c.draw_line(Vector2(f0, span.x), Vector2(f1, span.y), Color(1.0, 0.95, 0.75, 0.5 * fr.y), 2.0)
				c.draw_polygon(PackedVector2Array([Vector2(f0 + out, span.x), Vector2(f0, span.x), Vector2(f1, span.y), Vector2(f1 + out, span.y)]),
					PackedColorArray([none, hot, hot, none]))
				c.draw_polygon(PackedVector2Array([Vector2(f0, span.x), Vector2(f0 + inner, span.x), Vector2(f1 + inner, span.y), Vector2(f1, span.y)]),
					PackedColorArray([hot, none, none, hot]))

## The cloud that covers the sun: drawn in 4 px columns, only where the painting shows sky. Round puffs on top, a flat
## belly that curls up at the ends, a gold rim where the sun is behind it.
func _cloud(c: CanvasItem) -> void:
	var t: float = s.t
	var cin: float = s.cin
	var cout: float = s.cout
	if t < cin - 220.0 or t > cout + 240.0:
		return
	var cw: float = s.cw
	var dir: float = s.cdir
	var cn: int = s.cn
	var half := cw * 0.5
	var u := (t - cin) / maxf(cout - cin, 1.0)
	var cx := lerpf(SUN - dir * (half - 30.0), SUN + dir * (half - 30.0), u)
	var seen := Kit.span(t, cin - 220.0, cin - 140.0) * (1.0 - Kit.span(t, cout + 160.0, cout + 240.0))
	var step := 8.0 if light else 4.0
	var x := floorf((cx - half) / step) * step
	while x < cx + half:
		var sx := x - view_x
		if sx > -step and sx < 960.0:
			var q := (x + step * 0.5 - cx) / half
			var top := 200.0
			for k in 5:                       # five round puffs, the middle ones bigger
				var ox := (-0.72 + 0.36 * k + 0.12 * (Kit.noise(cn + k) - 0.5)) * half
				var pr := (18.0 + 10.0 * Kit.noise(cn + 10 + k)) * (1.3 - 0.35 * absf(k - 2.0))
				var dx := x + step * 0.5 - cx - ox
				if absf(dx) < pr:
					top = minf(top, 100.0 - pr * 0.45 - sqrt(pr * pr - dx * dx))
			var bottom := 104.0 - pow(absf(q), 5.0) * 18.0
			var p := x if x < 960.0 else 1920.0 - x - step
			var i := int((p - 780.0) / 4.0)
			if i >= 0 and i < SKYLINE.size():
				bottom = minf(bottom, SKYLINE[i])
			if bottom > top + 1.0:
				var near_sun := 1.0 - minf(absf(x + step * 0.5 - SUN) / 150.0, 1.0)
				var tall := bottom - top
				c.draw_rect(Rect2(sx, top, step, tall), Color(0.6, 0.5, 0.7, 0.95 * seen))
				c.draw_rect(Rect2(sx, top + 2.0, step, tall * 0.45), Color(0.76, 0.64, 0.8, 0.95 * seen))
				c.draw_rect(Rect2(sx, bottom - 4.0, step, 4.0), Color(0.48, 0.4, 0.6, 0.95 * seen))
				c.draw_rect(Rect2(sx, top, step, 2.0 + 2.0 * near_sun), Color(1.0, 0.85 + 0.12 * near_sun, 0.6 + 0.3 * near_sun, (0.6 + 0.4 * near_sun) * seen))
		x += step

## The ice on the bench, and its drips.
func _bench(c: CanvasItem, fb: PackedFloat32Array, lb: PackedFloat32Array, wb: PackedFloat32Array) -> void:
	for copy in 2:
		var bx: float = BENCH_X[copy]
		var sx := bx - view_x
		if sx < -90.0 or sx > 1050.0:
			continue
		var wh := _wh(fb, bx, 320.0, 0.2)
		if wh > 0.02:
			var last := -10
			for row: Array in BENCH:
				var y: int = row[0]
				var lip := y != last + 1
				last = y
				for q in range(1, row.size(), 2):
					var x0: float = row[q]
					var x1: float = row[q + 1]
					var a0 := x0 if copy == 0 else 1920.0 - x1
					c.draw_rect(Rect2(a0 - view_x, y, x1 - x0, 1), Color(ICE, (0.75 if lip else 0.42) * wh))
		if light:
			continue
		var l := _at(lb, bx, 320.0)
		var wet := _at(wb, bx, 340.0) * l
		if wet < 0.05:
			continue
		for i in 6:
			var x := sx - 50.0 + i * 20.0 + 6.0 * Kit.noise(i + copy * 9)
			var period := 46 + int(Kit.noise(i * 3 + 1) * 40.0)
			var age := (int(s.t) + int(Kit.noise(i * 5 + 2) * 300.0)) % period
			var u := float(age) / period
			var col := Color(0.85, 0.95, 1.0, 0.9 * wet)
			if u < 0.55:
				c.draw_circle(Vector2(x, 313.5), 0.6 + 1.2 * u / 0.55, col)
			else:
				var v := (u - 0.55) / 0.45
				var y := 314.0 + 19.0 * v * v
				if v < 0.85:
					c.draw_rect(Rect2(x - 1.0, y, 2.0, 3.0), col)
					c.draw_rect(Rect2(x - 1.0, y, 1.0, 1.0), Color(1, 1, 1, wet))
				else:
					c.draw_line(Vector2(x - 4.0, 333.0), Vector2(x + 4.0, 333.0), Color(1, 1, 1, 0.7 * wet), 1.0)

func _lamp(c: CanvasItem, fb: PackedFloat32Array, lb: PackedFloat32Array, wb: PackedFloat32Array) -> void:
	for copy in 2:
		var x0 := GLASS.position.x if copy == 0 else 1920.0 - GLASS.end.x
		var sx := x0 - view_x
		if sx < -30.0 or sx > 990.0:
			continue
		var wh := _wh(fb, x0 + 11.0, 330.0, 0.0)
		if wh < 0.02:
			continue
		c.draw_rect(Rect2(sx, GLASS.position.y, GLASS.size.x, GLASS.size.y), Color(0.95, 0.97, 1.0, 0.45 * wh))
		if light:
			continue
		var b := GLASS.position.y + GLASS.size.y
		for k in 5:      # frost ferns from the bottom corners of the glass
			var a := -PI * 0.5 + (k - 2) * 0.32
			var from := Vector2(sx + 2.0 + 4.0 * k, b)
			c.draw_line(from, from + Vector2(cos(a), sin(a)) * (6.0 + 4.0 * Kit.noise(k)) * wh, Color(1, 1, 1, 0.8 * wh), 1.0)

func _puddles(c: CanvasItem, fb: PackedFloat32Array, lb: PackedFloat32Array, wb: PackedFloat32Array) -> void:
	for k in 8:
		var p: Vector3 = PUDDLES[k % 4]
		var wx := _pud_x(k)
		var sx := wx - view_x
		if sx < -40.0 or sx > 1000.0:
			continue
		var rw := p.z
		var wh := _wh(fb, wx, p.y, 0.0)
		var l := _at(lb, wx, p.y)
		var rim := PackedVector2Array()
		var ice := PackedVector2Array()
		for i in 12:          # a puddle is never round
			var a := TAU * i / 12.0
			var r := rw * (0.78 + 0.22 * Kit.noise(k % 4 * 20 + i))
			rim.append(Vector2(sx + cos(a) * r, p.y + sin(a) * r * 0.3))
			ice.append(Vector2(sx + cos(a) * (r - 2.0), p.y + sin(a) * (r - 2.0) * 0.3))
		c.draw_colored_polygon(rim, Color(0.3, 0.27, 0.42, 0.8))
		c.draw_colored_polygon(ice, Color(0.42, 0.42, 0.6, 0.8).lerp(Color(0.95, 0.62, 0.62, 0.8), l * (1.0 - wh)))
		c.draw_colored_polygon(ice, Color(0.84, 0.9, 1.0, 0.7 * wh))
		c.draw_line(ice[7], ice[10], Color(1, 1, 1, 0.55 * wh + 0.3 * l * (1.0 - wh)), 1.0)
		if light or wh < 0.1:
			continue
		var age: float = s.t - int(s.cracks[k])
		if age < 0.0 or age > 100000.0:
			continue
		var sd: int = s.cseed[k]
		var grow := Kit.ease_out(Kit.span(age, 0.0, 6.0))
		var mid := Vector2(sx + (Kit.noise(sd) - 0.5) * rw * 0.6, p.y + (Kit.noise(sd + 1) - 0.5) * rw * 0.12)
		var ring := PackedVector2Array()
		for i in 7:
			var a := TAU * (i + 0.7 * Kit.noise(sd + 2 + i)) / 7.0
			var reach := rw * (0.5 + 0.4 * Kit.noise(sd + 20 + i)) * grow
			var end := mid + Vector2(cos(a), sin(a) * 0.3) * reach
			c.draw_line(mid, end, Color(0.2, 0.22, 0.38, 0.9 * wh), 1.0)
			c.draw_line(mid + Vector2(0, -1), end + Vector2(0, -1), Color(1, 1, 1, 0.8 * wh), 1.0)
			ring.append(mid + Vector2(cos(a), sin(a) * 0.3) * reach * 0.5)
		ring.append(ring[0])
		c.draw_polyline(ring, Color(0.2, 0.22, 0.38, 0.7 * wh), 1.0)
		if age < 4.0:
			c.draw_circle(mid, 2.0 + age, Color(1, 1, 1, 0.7 - 0.15 * age))

## Threads of vapour from the lake, straight up.
func _vapour(c: CanvasItem, fb: PackedFloat32Array, lb: PackedFloat32Array, wb: PackedFloat32Array) -> void:
	var t: float = s.t
	for j in 18:
		var p := 120.0 + Kit.noise(j * 5) * 840.0
		if p > 396.0 and p < 436.0:
			p += 44.0
		var y0 := 239.0 + (Kit.noise(j * 5 + 1) * 22.0 if p > 372.0 else 0.0)
		var period := 260.0 + Kit.noise(j * 5 + 2) * 260.0
		var age := fposmod(t + Kit.noise(j * 5 + 3) * 1000.0, period) / period
		var tall := 44.0 + 62.0 * Kit.noise(j * 5 + 4)
		for copy in 2:
			var wx := p if copy == 0 else 1920.0 - p
			var sx := wx - view_x
			if sx < -20.0 or sx > 980.0:
				continue
			var l := _at(lb, wx, 300.0)
			var a := 0.55 * Kit.swell(age) * (1.0 - 0.45 * l)
			var col := Color(0.93, 0.96, 1.0).lerp(Color(1.0, 0.88, 0.72), l)
			var pts := PackedVector2Array()
			var cols := PackedColorArray()
			for k in 8:
				var v := k / 7.0
				pts.append(Vector2(sx + sin(t * 0.016 + j * 1.3 + k * 0.7) * k * 0.9, y0 - tall * v * (0.3 + 0.7 * Kit.ease_out(age))))
				cols.append(Color(col, a * (1.0 - v) * minf(1.0, k * 0.6)))
			c.draw_polyline_colors(pts, cols, 3.0)

## Sparkles on the frost, drops where it melts, needles where it grows back, and the grain of the frost.
func _points(c: CanvasItem, fb: PackedFloat32Array, lb: PackedFloat32Array, wb: PackedFloat32Array) -> void:
	var t: int = s.t
	var vx := view_x
	for i in range(0, SPOTS.size(), 3):
		var px: float = SPOTS[i]
		var y: float = SPOTS[i + 1]
		var e: float = SPOTS[i + 2]
		e *= 0.25 * 0.55
		var lean := (340.0 - y) * SKEW
		var n := i / 3
		for copy in 2:
			var wx := px if copy == 0 else 1920.0 - px
			var sx := wx - vx
			if sx < -6.0 or sx > 966.0:
				continue
			var d := maxf(absf(wx - SUN) - lean, 0.0)
			var u := (SUN + d if wx > SUN else SUN - d) / BAND - 0.5
			var bi := clampi(int(u), 0, NB - 1)
			var bj := mini(bi + 1, NB - 1)
			var k := clampf(u - bi, 0.0, 1.0)
			var fv := lerpf(fb[bi], fb[bj], k)
			var wh := clampf((fv - e) / 0.45, 0.0, 1.0)
			var l := lerpf(lb[bi], lb[bj], k)
			if wh > 0.3:
				c.draw_rect(Rect2(sx, y, 2.0, 1.0), Color(1, 1, 1, 0.8 * wh))
			if l < 0.5:
				if wh > 0.88:
					if (n * 7 + copy * 3) % 5 < 2:
						var period := 150 + (n * 37 + copy * 11) % 230
						var ph := (t + n * 131 + copy * 557) % period
						if ph < 10:
							var r := 1.0 + 2.6 * sin(ph * PI / 10.0)
							var col := Color(1, 1, 1, 0.9 * wh)
							c.draw_line(Vector2(sx - r, y), Vector2(sx + r, y), col, 1.0)
							c.draw_line(Vector2(sx, y - r), Vector2(sx, y + r), col, 1.0)
				elif wh > 0.12 and fv < 0.999:
					var col := Color(1, 1, 1, 0.85)
					var len := 2.0 + 4.0 * wh
					var base := Vector2(sx, y + 1.0)
					var tilt := ((n * 13) % 7 - 3) * 0.08
					c.draw_line(base, base + Vector2(sin(tilt), -cos(tilt)) * len, col, 1.0)
					c.draw_line(base, base + Vector2(sin(tilt - 0.6), -cos(tilt - 0.6)) * len * 0.8, col, 1.0)
					c.draw_line(base, base + Vector2(sin(tilt + 0.6), -cos(tilt + 0.6)) * len * 0.8, col, 1.0)
			else:
				var wet := lerpf(wb[bi], wb[bj], k) * l * (1.0 - 0.6 * wh)
				if wet > 0.08:
					var tw := 0.5 + 0.5 * sin(t * 0.21 + n * 2.3)
					c.draw_rect(Rect2(sx - 1.0, y - 1.0, 2.0, 2.0), Color(0.8, 0.95, 1.0, wet))
					c.draw_rect(Rect2(sx - 1.0, y - 1.0, 1.0, 1.0), Color(1, 1, 0.9, wet * tw))
					if n % 3 == 0 and tw > 0.85:
						c.draw_line(Vector2(sx - 3.0, y - 0.5), Vector2(sx + 3.0, y - 0.5), Color(1, 0.97, 0.85, 0.7 * wet), 1.0)

## The jay: flies in, lands on the icy seat, slips, stands offended, shakes, flies off.
func _jay(c: CanvasItem) -> void:
	var j: Dictionary = s.jay
	if j.is_empty():
		return
	var a: float = s.t - int(j.t0)
	var dir: float = j.dir
	var bx: float = j.bx
	var slip: float = j.slip
	var stay: float = j.stay
	var land := Vector2(bx - view_x, SEAT_Y)
	var p := land
	var turn := 0.0
	var sc := Vector2.ONE
	var look := dir
	var flying := false
	var ground := -1.0            # where its shadow falls, when it flies
	if a < LAND:
		var u := a / float(LAND)
		var from := Vector2(land.x - dir * 470.0, 120.0)
		p = Vector2(lerpf(from.x, land.x, Kit.ease_out(u)), lerpf(from.y, land.y, u * u) - sin(u * PI) * 26.0)
		flying = u < 0.93
		sc = Vector2(1.0, 1.0 + 0.14 * sin(a * 0.85)) if flying else Vector2(1.12, 0.86)
		turn = dir * 0.12 * (1.0 - u)
		ground = 334.0
	elif a < stay:
		var sl := slip * Kit.ease_out(Kit.span(a, LAND, LAND + 34))
		p = land + Vector2(dir * sl, 0.0)
		if slip > 0.0 and a < LAND + 34:          # the feet run on the ice, the body leans back and wobbles
			var v := Kit.span(a, LAND, LAND + 34)
			turn = -dir * (0.45 * Kit.swell(v) + 0.12 * sin(v * 18.0) * (1.0 - v))
			p.x += sin(a * 1.7) * 1.5 * (1.0 - v)
			sc = Vector2(1.04, 0.96)
			if not light:
				c.draw_line(land + Vector2(0, 1), p + Vector2(0, 1), Color(1, 1, 1, 0.7), 1.0)
		elif slip > 0.0 and a < LAND + 64:        # offended: puffed up, it looks back at the ice
			var v := Kit.overshoot(Kit.span(a, LAND + 34, LAND + 42))
			sc = Vector2.ONE.lerp(Vector2(1.1, 1.12), v)
			turn = dir * 0.08 * v
			look = -dir
		elif a < LAND + 64:
			sc = Vector2(1.08, 0.92).lerp(Vector2.ONE, Kit.span(a, LAND, LAND + 10))
		elif a < LAND + 92:                       # it shakes itself
			var v := Kit.span(a, LAND + 64, LAND + 92)
			sc = Vector2(1.0 + 0.16 * sin((a - LAND - 64) * 1.9) * (1.0 - v), 1.0 - 0.05 * (1.0 - v))
			for k in 6:
				var ang := -PI * 0.5 + (k - 2.5) * 0.5
				var fly := Kit.ease_out(v) * (12.0 + 6.0 * Kit.noise(k))
				var spark := p + Vector2(0, -12) + Vector2(cos(ang), sin(ang)) * fly + Vector2(0, 30.0 * v * v)
				c.draw_rect(Rect2(spark.x - 1.0, spark.y - 1.0, 2.0, 2.0), Color(0.9, 0.96, 1.0, 0.9 * (1.0 - v)))
		else:
			sc = Vector2(1.0, 1.0 + 0.025 * maxf(sin(a * 0.07), 0.0))
		if int(a / 90.0) % 3 == 2 and a > LAND + 120:
			look = -dir                           # it looks round
	else:
		var u := Kit.span(a, stay, stay + 70.0)
		var go: float = j.leave
		look = go
		var hop := Kit.ease_in(u)
		p = land + Vector2(dir * slip + go * 430.0 * hop, -200.0 * hop - 14.0 * sin(u * PI))
		flying = u > 0.06
		sc = Vector2(1.0, 1.0 + 0.14 * sin(a * 0.9)) if flying else Vector2(1.1, 0.88)
		ground = 334.0
	if p.x < -60.0 or p.x > 1020.0:
		return
	if ground > 0.0:
		Kit.shadow(c, Vector2(p.x, ground), 26.0, ground - p.y)
	else:
		Kit.shadow(c, p + Vector2(0, 1), 22.0)
	c.draw_set_transform(p, turn, Vector2(look * sc.x, sc.y) * JAY)
	Kit.Art.put(c, "south", "jay_flying" if flying else "jay", Vector2.ZERO)
	c.draw_set_transform(Vector2.ZERO)

func draw(c: CanvasItem) -> void:
	var fb := PackedFloat32Array(s.f)
	var wb := PackedFloat32Array(s.w)
	var lb := PackedFloat32Array()
	lb.resize(NB)
	for b in NB:
		lb[b] = _lit((b + 0.5) * BAND, 340.0)
	_frost(c, fb, lb, wb)
	_puddles(c, fb, lb, wb)
	_bench(c, fb, lb, wb)
	_lamp(c, fb, lb, wb)
	_air(c, fb, lb, wb)
	if not light:
		_vapour(c, fb, lb, wb)
		_points(c, fb, lb, wb)
	_seam(c)
	_cloud(c)
	if not light:
		_jay(c)

func draw_front(_c: CanvasItem) -> void:
	pass                 # nothing passes in front of the fighters: they stay as easy to read as without the weather

func make_sounds() -> Dictionary:
	var wing := Synth.hiss(0.07, 0.22, 0.55)
	var flap := Synth.after(Synth.after(wing, wing, 0.1), wing, 0.2)
	return {
		"crack": Synth.mix([Synth.tone(2600, 1700, 0.05, 0.22, "triangle"), Synth.hiss(0.09, 0.22, 0.05),
			Synth.after(Synth.hiss(0.03, 0.0), Synth.tone(3400, 2800, 0.04, 0.1), 0.05)]),
		"tink": Synth.tone(3100, 2900, 0.07, 0.06),
		"drip": Synth.tone(700, 1500, 0.06, 0.16),
		"wings": Synth.after(flap, flap, 0.3),
		"slip": Synth.mix([Synth.hiss(0.22, 0.14, 0.15), Synth.tone(1500, 900, 0.18, 0.05, "saw")]),
		"hop": Synth.hiss(0.05, 0.15, 0.5),
		"shake": Synth.after(Synth.after(Synth.hiss(0.05, 0.12, 0.3), Synth.hiss(0.05, 0.12, 0.3), 0.07), Synth.hiss(0.06, 0.1, 0.3), 0.14)}
