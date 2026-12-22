extends SceneTree
## The solved example: writes pieces/_example_rig/walk.json, a new walk for the valet. Run:  bash rig.sh make kit/rig_example.gd
## The old walk was a shuffle shared by the whole cast: the front foot always in front, the soles flat, the head stiff, every part
## turning together. This one is a cheeky stroll: the legs pass each other, the heel lands and the toe pushes, one step is
## deeper than the other, and the chest, the head, the forearms and the cloth arrive late, one after the other.
const N := 40                       # frames of the cycle; fixed
const STANCE := 24                  # frames each foot stays on the floor
const MIDDLE := {"l": 40.0, "r": 2.0}   # each foot works around the x of its own hip joint
const HEEL := Vector2(-32, -40)     # the back of the sole, seen from the ankle, with the foot flat
const TOE := Vector2(70.588, -20.8) # the toe bone, seen from the ankle

var r
var speed := 0.0                    # units the floor goes back per frame, from the game's own walk

func _initialize() -> void:
	r = load("res://kit/rig.gd").open("res://rig/valet.json")
	speed = r.data.walk_px / r.data.scale / N
	var keys := {}
	for b in ["hip", "chest", "head", "thigh_l", "shin_l", "foot_l", "thigh_r", "shin_r", "foot_r", "upperarm_l", "forearm_l", "upperarm_r", "forearm_r", "accessory"]:
		keys[b] = {"rotate": []}
	keys.hip.translate = []
	for k in N + 1:
		_frame(k, keys)
	var out := {"character": "valet", "move": "walk",
		"why": "a stroll of his own: legs that pass, heel and toe, one deeper step, head and arms late", "bones": keys}
	var f := FileAccess.open("res://pieces/_example_rig/walk.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(out, "", false).replace("\"},\"", "\"},\n\"").replace("]},\"", "]},\n\"") + "\n")
	f.close()
	print("pieces/_example_rig/walk.json")
	quit()

func wave(k: float, late := 0.0) -> float:   # one swing per cycle, 1 when the left foot lands
	return cos(TAU * (k - late) / N)

func _frame(k: int, keys: Dictionary) -> void:
	# 1. The body. It is lowest just after each landing and highest when the legs pass; the left step sinks deeper.
	var hip := Vector2(16.0 + 3.0 * sin(TAU * 2.0 * k / N), 321.0 - 7.0 * cos(TAU * 2.0 * (k - 3) / N) - 4.0 * wave(k, 3))
	var hip_turn := 86.0 + 2.5 * wave(k, 2)
	var chest := 79.0 + 5.0 * wave(k, 6)       # later than the hip
	var head := -4.0 - 3.0 * wave(k, 10)       # later than the chest, and against it: the eyes stay level
	_turn(keys, k, "hip", hip_turn, 0.0)
	_turn(keys, k, "chest", chest, hip_turn)
	_turn(keys, k, "head", head, chest)
	keys.hip.translate.append(_key(k, {"x": snappedf(hip.x - r.data.bones[1].get("x", 0.0), 0.001), "y": snappedf(hip.y - r.data.bones[1].y, 0.001)}))
	# 2. The legs. First where the foot is, then the knee that lets it be there.
	for side in ["l", "r"]:
		var foot := _foot(fposmod(k + (0 if side == "l" else N / 2), N), MIDDLE[side])
		var rest: Dictionary = r.data.bones[r.names["thigh_" + side]]
		var from: Vector2 = hip + Vector2(rest.get("x", 0.0), rest.get("y", 0.0)).rotated(deg_to_rad(hip_turn))
		var leg: Vector2 = r.reach(from, Vector2(foot.x, foot.y), rest.length, r.length("shin_" + side), 1.0)
		_turn(keys, k, "thigh_" + side, leg.x, hip_turn)
		_turn(keys, k, "shin_" + side, leg.y, leg.x)
		_turn(keys, k, "foot_" + side, foot.z, leg.y)
	# 3. The arms go against the legs. The forearm arrives after the upper arm, and the cloth after everything.
	var near := -100.0 + 24.0 * wave(k, 2)
	var far := -66.0 - 17.0 * wave(k, 2)
	_turn(keys, k, "upperarm_r", near, chest)
	_turn(keys, k, "forearm_r", -24.0 + 22.0 * wave(k, 7), near)
	_turn(keys, k, "upperarm_l", far, chest)
	_turn(keys, k, "forearm_l", 34.0 - 14.0 * wave(k, 7), far)
	_turn(keys, k, "accessory", -8.0 + 11.0 * wave(k, 13), chest)

func _turn(keys: Dictionary, k: int, bone: String, degrees: float, parent: float) -> void:
	keys[bone].rotate.append(_key(k, {"value": snappedf(r.turn(bone, degrees, parent), 0.001)}))

func _key(k: int, value: Dictionary) -> Dictionary:
	var out := {"time": snappedf(k / 60.0, 0.00001)}
	out.merge(value)
	return out

## Ankle place (x, y) and direction of the foot (z) at a moment of its own cycle. 0 = the heel lands.
func _foot(t: float, middle: float) -> Vector3:
	if t <= STANCE:
		return _stance(t, middle)
	# In the air: a curve that leaves and lands with the speed the foot has on the floor, so nothing snaps.
	var n := float(N - STANCE)
	var u := (t - STANCE) / n
	var a := _stance(STANCE, middle)
	var b := _stance(0, middle)
	var va := (a - _stance(STANCE - 0.5, middle)) * 2.0 * n
	var vb := (_stance(0.5, middle) - b) * 2.0 * n
	var p := a * (2 * u * u * u - 3 * u * u + 1) + va * (u * u * u - 2 * u * u + u) + b * (3 * u * u - 2 * u * u * u) + vb * (u * u * u - u * u)
	p.y += 12.0 * pow(sin(PI * u), 2)
	return p

func _stance(t: float, middle: float) -> Vector3:
	var flat := Vector2(middle + speed * (STANCE * 0.5 - t), 40.0)   # the ankle, if the foot were flat
	if t < 4.0:                                # the heel is the pivot, the toe comes down
		var turn := 13.0 * pow(1.0 - t / 4.0, 2)
		var p := flat + HEEL - HEEL.rotated(deg_to_rad(turn))
		return Vector3(p.x, p.y, turn)
	if t > 15.0:                               # the toe is the pivot, the heel goes up
		var turn := -30.0 * pow((t - 15.0) / (STANCE - 15.0), 2)
		var p := flat + TOE - TOE.rotated(deg_to_rad(turn))
		return Vector3(p.x, p.y, turn)
	return Vector3(flat.x, flat.y, 0.0)
