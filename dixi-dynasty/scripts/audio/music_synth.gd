class_name MusicSynth
extends RefCounted
## Erzeugt eine gemütliche "Dorffest"-Walzer-Schleife (Tuba-Bass, Begleitung,
## Glockenspiel-Melodie). Platzhalter bis zur echten Musik.

const BPM := 104.0
const BARS := 16
## Akkorde pro Takt (MIDI-Grundton, Dur/Dom7)
const PROGRESSION: Array[Array] = [
	[53, "maj"], [48, "dom"], [53, "maj"], [58, "maj"],
	[53, "maj"], [48, "dom"], [53, "maj"], [48, "dom"],
	[58, "maj"], [53, "maj"], [48, "dom"], [53, "maj"],
	[58, "maj"], [53, "maj"], [48, "dom"], [53, "maj"],
]


static func generate(seed_value: int = 7) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var beat := 60.0 / BPM
	var total := BARS * 3 * beat
	var buf := Synth.silence(total)
	var melody_note := 77
	for bar in BARS:
		var root: int = PROGRESSION[bar][0]
		var kind: String = PROGRESSION[bar][1]
		var chord: Array[int] = []
		if kind == "maj":
			chord.assign([root, root + 4, root + 7])
		else:
			chord.assign([root + 4, root + 7, root + 10])
		var t0 := bar * 3 * beat
		# Tuba auf Schlag 1, Quinte bei jedem zweiten Takt
		var bass := root - 12 if bar % 2 == 0 else root - 5
		_add_bass(buf, Synth.note_hz(bass), t0, beat * 0.9)
		# "Um-pa-pa": Begleitakkord auf 2 und 3
		for b in [1, 2]:
			_add_chord(buf, chord, t0 + b * beat, beat * 0.45)
		# Melodie: kleine Schritte durch die Tonleiter, landet oft auf Akkordtönen
		var steps: int = 3 if rng.randf() < 0.6 else 2
		for s in steps:
			var at := t0 + s * (3.0 / steps) * beat
			melody_note = _next_melody(rng, melody_note, chord)
			_add_bell(buf, Synth.note_hz(melody_note), at, beat * 1.4)
	# Weiche Kanten für eine nahtlose Schleife
	for i in 200:
		buf[i] *= float(i) / 200.0
		buf[buf.size() - 1 - i] *= float(i) / 200.0
	return Synth.to_stream(buf, true)


static func _next_melody(rng: RandomNumberGenerator, current: int, chord: Array[int]) -> int:
	var scale: Array[int] = [0, 2, 4, 5, 7, 9, 11]
	var pitch_classes: Array[int] = []
	for m in chord:
		pitch_classes.append(m % 12)
	var candidates: Array[int] = []
	for octave: int in [4, 5, 6]:
		for degree in scale:
			var n: int = 12 * (octave + 1) + 5 + degree
			if n >= 72 and n <= 89 and absi(n - current) <= 5 and n != current:
				candidates.append(n)
				if pitch_classes.has(n % 12):
					candidates.append(n)
					candidates.append(n)
	if candidates.is_empty():
		return 77
	return candidates[rng.randi() % candidates.size()]


static func _add_bass(buf: PackedFloat32Array, hz: float, at: float, length: float) -> void:
	var start := int(at * Synth.RATE)
	var n := int(length * Synth.RATE)
	for i in n:
		if start + i >= buf.size():
			return
		var t := float(i) / Synth.RATE
		var env := minf(1.0, t / 0.02) * exp(-t * 3.0)
		buf[start + i] += (sin(TAU * hz * t) + 0.35 * sin(TAU * hz * 2.0 * t)) * 0.28 * env


static func _add_chord(buf: PackedFloat32Array, chord: Array[int], at: float, length: float) -> void:
	var start := int(at * Synth.RATE)
	var n := int(length * Synth.RATE)
	var hz: Array[float] = []
	for m in chord:
		hz.append(Synth.note_hz(m + 12))
	for i in n:
		if start + i >= buf.size():
			return
		var t := float(i) / Synth.RATE
		var env := minf(1.0, t / 0.01) * exp(-t * 9.0)
		var v := 0.0
		for f in hz:
			var ph := fmod(f * t, 1.0)
			v += 4.0 * absf(ph - 0.5) - 1.0
		buf[start + i] += v * 0.045 * env


static func _add_bell(buf: PackedFloat32Array, hz: float, at: float, length: float) -> void:
	var start := int(at * Synth.RATE)
	var n := int(length * Synth.RATE)
	for i in n:
		if start + i >= buf.size():
			return
		var t := float(i) / Synth.RATE
		var env := minf(1.0, t / 0.004) * exp(-t * 4.5)
		buf[start + i] += (sin(TAU * hz * t) + 0.25 * sin(TAU * hz * 4.0 * t) * exp(-t * 12.0)) * 0.12 * env
