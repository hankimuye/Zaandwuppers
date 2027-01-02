extends RefCounted
## Short original mono effects. Each waveform is made once on first use.
## Keep this generator independent of the physics and gameplay random stream.
const Pistol := preload("res://player/water_pistol.gd")
const IMPACT := -4
const PEAL := -3
const CHIME := -2
const DROP := -1
const FILL := 0
const RATE := 22050
# Duration, bubble frequency, strength of the pressure hiss.
const PATCH := {
	IMPACT: Vector3(0.69, 54, 0.39),
	PEAL: Vector3(2.95, 231, 0.025),
	CHIME: Vector3(0.82, 765, 0),
	DROP: Vector3(0.13, 660, 0.06),
	FILL: Vector3(0.34, 340, 0.20),
	Pistol.STARTER: Vector3(0.14, 540, 0.48),
	Pistol.BLASTER: Vector3(0.21, 290, 0.78),
	Pistol.TWIN: Vector3(0.23, 235, 0.68),
	Pistol.LAUNCHER: Vector3(0.25, 168, 0.42),
	Pistol.ROTARY: Vector3(0.10, 410, 0.50),
	Pistol.ROCKET: Vector3(0.37, 145, 0.89),
	Pistol.RIFLE: Vector3(0.28, 198, 0.95),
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
		if id == IMPACT:
			# A low descending thud with a short spray of dry grains.
			var phase := TAU * (patch.y * t + 0.78 * (1.0 - exp(-90.0*t)))
			pulse = (sin(phase) + 0.47 * sin(phase * 2.03) + 2.5 * low) * exp(-8*t) * minf(1, t*600)
		elif id == PEAL:
			# Bronze bell. The slower hum and the slightly detuned prime
			# outlast the bright, inharmonic impact of the clapper.
			var phase := TAU * patch.y * t
			pulse = (0.44 * sin(phase * 0.5) * exp(-1.3 * t)
					+ (sin(phase) + 0.4 * sin(phase * 1.006)) * exp(-1.8 * t)
					+ 0.52 * sin(phase * 1.19) * exp(-2.6 * t)
					+ 0.38 * sin(phase * 2.03) * exp(-3.8 * t)
					+ 0.39 * sin(phase * 3.77) * exp(-13 * t)) * minf(1, t * 560)
		elif id == CHIME:
			# Glass struck once. High partials decay before the bell does.
			var phase := TAU * patch.y * t
			pulse = (sin(phase) * exp(-4.3*t) + 0.58*sin(2.71*phase)*exp(-9*t)
					+ 0.34*sin(4.16*phase)*exp(-26*t)) * minf(1, t*760)
		elif id == FILL:
			# A rising series of bubbles as water reaches the top.
			pulse += _bubble(t - 0.104, 495) + _bubble(t - 0.188, 740) + _bubble(t - 0.252, 1090)
		elif id == Pistol.TWIN:
			pulse += 0.8 * _bubble(t - 0.038, 330)
		elif id == Pistol.RIFLE:
			# Short, high whistle of the pressure valve over the water jet.
			pulse += 0.72 * sin(TAU * t * (1720 - t * 2800)) * exp(-16*t)
		elif id > 0:
			pulse += 0.4 * _bubble(t - patch.x * 0.46, patch.y * 1.77)
		var spray := (high - low) * patch.z * minf(1.0, t * 300) * (1.0 - distance)
		if id == IMPACT:
			spray *= exp(-4.6*t)
		elif id == PEAL:
			spray *= exp(-32 * t)
		var sample := (0.36 * pulse + spray) * minf(1.0, (1.0 - distance) * 9.0)
		data.encode_s16(i * 2, roundi(24000 * clampf(sample, -1.0, 1.0)))
	if id == Pistol.RIFLE:
		_pump_cycle(data, rng)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	return wav


# Synchronise the pump handle, piston stops and final latch to the reload.
# Leave silence between strokes and synthesise only their brief transients.
static func _pump_cycle(data: PackedByteArray, rng: RandomNumberGenerator) -> void:
	var samples := roundi(RATE * Pistol.RIFLE_INTERVAL)
	data.resize(samples * 2)
	# Phase of the stroke, body resonance and impact level.
	for cue: Vector3 in [Vector3(0.20,420,0.42), Vector3(0.42,185,0.67),
			Vector3(0.78,230,0.66), Vector3(0.95,710,0.51)]:
		var start := roundi(samples * cue.x)
		var count := mini(roundi(RATE * 0.10), samples - start)
		for i in count:
			var t := float(i) / RATE
			var metal := sin(TAU*t*cue.y) + 0.43*sin(TAU*t*cue.y*3.47)
			var click := metal * 0.44 + rng.randf_range(-0.88,0.88)
			var sample := click * exp(-62*t) * cue.z
			data.encode_s16((start+i)*2, roundi(24000*sample))
