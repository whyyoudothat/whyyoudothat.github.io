class_name Synth
extends RefCounted
## Kleiner Software-Synthesizer: erzeugt Klänge als Sample-Arrays.
## Platzhalter, bis echte Sound-Assets da sind (siehe docs/fehlende_assets.md).

const RATE := 22050

enum Wave { SINE, SOFT_SQUARE, SAW, TRIANGLE, NOISE }


static func silence(seconds: float) -> PackedFloat32Array:
	var buf := PackedFloat32Array()
	buf.resize(int(seconds * RATE))
	return buf


## Ton mit Tonhöhen-Rampe (f0 -> f1), Hüllkurve und optionalem Vibrato.
static func tone(f0: float, f1: float, seconds: float, wave: int = Wave.SINE, vol: float = 0.5,
		attack: float = 0.005, vib_hz: float = 0.0, vib_depth: float = 0.0) -> PackedFloat32Array:
	var n := int(seconds * RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / n
		var f := lerpf(f0, f1, t)
		if vib_hz > 0.0:
			f *= 1.0 + vib_depth * sin(TAU * vib_hz * i / RATE)
		phase = fmod(phase + f / RATE, 1.0)
		var v := 0.0
		match wave:
			Wave.SINE:
				v = sin(TAU * phase)
			Wave.SOFT_SQUARE:
				v = sin(TAU * phase) + sin(TAU * phase * 3.0) / 3.0 + sin(TAU * phase * 5.0) / 6.0
			Wave.SAW:
				v = 2.0 * phase - 1.0
				lp += (v - lp) * 0.35
				v = lp
			Wave.TRIANGLE:
				v = 4.0 * absf(phase - 0.5) - 1.0
			Wave.NOISE:
				v = randf() * 2.0 - 1.0
		buf[i] = v * vol * _env(i, n, attack)
	return buf


## Rauschen mit Tiefpass (cutoff 0..1, wandert von c0 nach c1).
static func noise(seconds: float, vol: float = 0.5, c0: float = 0.3, c1: float = 0.3,
		flutter_hz: float = 0.0) -> PackedFloat32Array:
	var n := int(seconds * RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / n
		var c := clampf(lerpf(c0, c1, t), 0.001, 1.0)
		lp += (randf() * 2.0 - 1.0 - lp) * c
		var amp := vol * _env(i, n, 0.01)
		if flutter_hz > 0.0:
			amp *= 0.6 + 0.4 * sin(TAU * flutter_hz * i / RATE)
		buf[i] = lp * amp * (1.0 + (1.0 - c) * 2.0)
	return buf


static func _env(i: int, n: int, attack: float) -> float:
	var t := float(i) / RATE
	var a := minf(1.0, t / maxf(attack, 0.0001))
	var rel := float(n - i) / RATE
	var r := minf(1.0, rel / 0.02)
	return a * r * (1.0 - 0.6 * float(i) / n)


## Mischt src in dst ab Zeitpunkt at (Sekunden). dst wird bei Bedarf verlängert.
static func mix(dst: PackedFloat32Array, src: PackedFloat32Array, at: float = 0.0, gain: float = 1.0) -> PackedFloat32Array:
	var start := int(at * RATE)
	if dst.size() < start + src.size():
		dst.resize(start + src.size())
	for i in src.size():
		dst[start + i] += src[i] * gain
	return dst


static func to_stream(buf: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(buf.size() * 2)
	for i in buf.size():
		bytes.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = bytes
	if loop:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = buf.size()
	return s


static func note_hz(midi: float) -> float:
	return 440.0 * pow(2.0, (midi - 69.0) / 12.0)
