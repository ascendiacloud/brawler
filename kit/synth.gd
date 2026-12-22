extends RefCounted
## Sounds made of numbers. Every function returns samples at 22050 per second.
const RATE := 22050

## A note that slides from one frequency to another. wave: "sine", "square", "saw", "triangle".
static func tone(from_hz: float, to_hz: float, seconds: float, volume := 0.5, wave := "sine", attack := 0.004) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var n := int(seconds * RATE)
	out.resize(n)
	var phase := 0.0
	for i in n:
		var u := float(i) / n
		phase += lerpf(from_hz, to_hz, u) / RATE
		var p := fposmod(phase, 1.0)
		var v := sin(p * TAU)
		if wave == "square":
			v = 0.6 if p < 0.5 else -0.6
		elif wave == "saw":
			v = (p * 2.0 - 1.0) * 0.7
		elif wave == "triangle":
			v = 4.0 * absf(p - 0.5) - 1.0
		out[i] = v * volume * (1.0 - u) * (1.0 - u) * minf(1.0, i / maxf(attack * RATE, 1.0))
	return out

## A burst of noise. smooth 0 = hiss, 0.95 = rumble.
static func hiss(seconds: float, volume := 0.5, smooth := 0.5) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var n := int(seconds * RATE)
	out.resize(n)
	var state := 12345
	var last := 0.0
	for i in n:
		state = (state * 1103515245 + 12345) & 0x7fffffff
		last = lerpf(float((state >> 8) % 2001) / 1000.0 - 1.0, last, smooth)
		var u := float(i) / n
		out[i] = last * volume * (1.0 - u) * (1.0 - u) * (1.0 + 2.0 * smooth)
	return out

## Plays several at once.
static func mix(parts: Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for p: PackedFloat32Array in parts:
		if p.size() > out.size():
			out.resize(p.size())
		for i in p.size():
			out[i] += p[i]
	return out

## Plays b after a, starting `seconds` from the beginning of a.
static func after(a: PackedFloat32Array, b: PackedFloat32Array, seconds: float) -> PackedFloat32Array:
	var out := a.duplicate()
	var skip := int(seconds * RATE)
	if skip + b.size() > out.size():
		out.resize(skip + b.size())
	for i in b.size():
		out[skip + i] += b[i]
	return out

static func stream(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = bytes
	return w
