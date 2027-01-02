extends RefCounted
## Short original mono effects. Each waveform is made once on first use.
## Keep this generator independent of the physics and gameplay random stream.
const Pistol := preload("res://player/water_pistol.gd")
const DROP := -1
const FILL := 0
const RATE := 22050
# Duration, bubble frequency, strength of the pressure hiss.
const PATCH := {
	DROP: Vector3(0.13, 660, 0.06),
	FILL: Vector3(0.34, 340, 0.20),
	Pistol.STARTER: Vector3(0.14, 540, 0.48),
	Pistol.BLASTER: Vector3(0.21, 290, 0.78),
	Pistol.TWIN: Vector3(0.23, 235, 0.68),
	Pistol.LAUNCHER: Vector3(0.25, 168, 0.42),
	Pistol.ROTARY: Vector3(0.10, 410, 0.50),
	Pistol.ROCKET: Vector3(0.37, 145, 0.89),
}
static var _cache: Dictionary[int, AudioStreamWAV] = {}


static func clip(id: int) -> AudioStreamWAV:
	if not _cache.has(id):
		_cache[id] = _render(id)
	return _cache[id]


# A short rising chirp gives each bubble a rounded attack.
static func _bubble(t: float, hz: float) -> float:
	if t < 0:
		return 0.0
	return sin(TAU * hz * t * (1.0 + 2.8 * t)) * exp(-34.0 * t) * minf(1, t * 560)


static func _render(id: int) -> AudioStreamWAV:
	var patch: Vector3 = PATCH[id]
	var samples := roundi(RATE * patch.x)
	var data := PackedByteArray()
	data.resize(samples * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 923 + id
	var low := 0.0
	var high := 0.0
	for i in samples:
		var t := float(i) / RATE
		var distance := t / patch.x
		var noise := rng.randf_range(-1, 1)
		low = lerpf(low, noise, 0.075)
		high = lerpf(high, noise, 0.57)
		var pulse := _bubble(t, patch.y)
		if id == FILL:
			# A rising series of bubbles as water reaches the top.
			pulse += _bubble(t - 0.104, 495) + _bubble(t - 0.188, 740) + _bubble(t - 0.252, 1090)
		elif id == Pistol.TWIN:
			pulse += 0.8 * _bubble(t - 0.038, 330)
		elif id > 0:
			pulse += 0.4 * _bubble(t - patch.x * 0.46, patch.y * 1.77)
		var spray := (high - low) * patch.z * minf(1.0, t * 300) * (1.0 - distance)
		var sample := (0.36 * pulse + spray) * minf(1.0, (1.0 - distance) * 9.0)
		data.encode_s16(i * 2, roundi(24000 * clampf(sample, -1.0, 1.0)))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	return wav
