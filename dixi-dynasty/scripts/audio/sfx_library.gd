class_name SfxLibrary
extends RefCounted
## Alle Soundeffekte des Spiels (synthetisch erzeugt).

const W := Synth.Wave


static func build_all() -> Dictionary:
	var out := {}
	var defs := {
		"click": _click, "hover": _hover, "scrub": _scrub, "coin": _coin, "cash": _cash,
		"puke": _puke, "slip": _slip, "lighter": _lighter, "pee": _pee, "fart": _fart,
		"door": _door, "level_up": _level_up, "goal": _goal, "achievement": _achievement,
		"deny": _deny, "pop": _pop, "gag": _gag, "tick": _tick, "sparkle": _sparkle,
		"welcome": _welcome, "whoosh": _whoosh, "horn": _horn, "thud": _thud,
		"latch": _latch, "slam": _slam, "plop": _plop, "grunt": _grunt, "flush": _flush,
		"splash": _splash, "foam": _foam, "stretch": _stretch, "paper": _paper, "burp": _burp, "bell": _bell, "bird": _bird, "bird2": _bird, "bird3": _bird,
	}
	for id: String in defs:
		var fn: Callable = defs[id]
		var buf: PackedFloat32Array = fn.call()
		out[id] = Synth.to_stream(buf)
	return out


## Endlos-Schleifen (Motor, Fliegen, Festlärm).
static func build_loops() -> Dictionary:
	return {
		"engine": Synth.to_stream(_engine(), true),
		"flies": Synth.to_stream(_flies(), true),
		"crowd": Synth.to_stream(_crowd(), true),
		"concert": Synth.to_stream(_concert(), true),
	}


static func _click() -> PackedFloat32Array:
	return Synth.tone(820, 560, 0.06, W.SINE, 0.55, 0.001)


static func _hover() -> PackedFloat32Array:
	return Synth.tone(1500, 1700, 0.035, W.SINE, 0.18, 0.002)


static func _scrub() -> PackedFloat32Array:
	return Synth.noise(0.13, 0.55, 0.45, 0.18, 34.0)


static func _coin() -> PackedFloat32Array:
	var b := Synth.tone(1318.5, 1318.5, 0.07, W.SOFT_SQUARE, 0.22, 0.002)
	return Synth.mix(b, Synth.tone(1975.5, 1975.5, 0.2, W.SOFT_SQUARE, 0.2, 0.002), 0.06)


static func _cash() -> PackedFloat32Array:
	var b := Synth.noise(0.06, 0.35, 0.9, 0.5)
	Synth.mix(b, Synth.tone(1046.5, 1046.5, 0.08, W.SOFT_SQUARE, 0.2), 0.03)
	Synth.mix(b, Synth.tone(1568.0, 1568.0, 0.08, W.SOFT_SQUARE, 0.2), 0.1)
	return Synth.mix(b, Synth.tone(2093.0, 2093.0, 0.3, W.SOFT_SQUARE, 0.2), 0.17)


static func _puke() -> PackedFloat32Array:
	var b := Synth.tone(240, 70, 1.1, W.SAW, 0.5, 0.05, 9.0, 0.18)
	Synth.mix(b, Synth.noise(1.1, 0.35, 0.12, 0.03), 0.05)
	return Synth.mix(b, Synth.noise(0.3, 0.5, 0.25, 0.02), 0.95)


static func _slip() -> PackedFloat32Array:
	var b := Synth.tone(700, 1700, 0.18, W.SINE, 0.3, 0.01)
	Synth.mix(b, Synth.tone(1700, 300, 0.25, W.SINE, 0.3, 0.005), 0.18)
	Synth.mix(b, Synth.tone(140, 40, 0.2, W.SINE, 0.8, 0.002), 0.44)
	return Synth.mix(b, Synth.noise(0.12, 0.4, 0.2, 0.05), 0.44)


static func _lighter() -> PackedFloat32Array:
	var b := Synth.noise(0.03, 0.6, 1.0, 0.8)
	Synth.mix(b, Synth.noise(0.35, 0.22, 0.5, 0.2), 0.07)
	return Synth.mix(b, Synth.noise(0.7, 0.16, 0.05, 0.1), 0.5)


static func _pee() -> PackedFloat32Array:
	return Synth.noise(2.2, 0.22, 0.32, 0.25, 11.0)


static func _fart() -> PackedFloat32Array:
	var b := Synth.tone(105, 62, 0.75, W.SAW, 0.65, 0.01, 17.0, 0.22)
	Synth.mix(b, Synth.tone(560, 140, 0.13, W.SINE, 0.6, 0.002), 1.0)
	return Synth.mix(b, Synth.noise(0.18, 0.3, 0.3, 0.05), 1.02)


static func _door() -> PackedFloat32Array:
	var b := Synth.tone(170, 85, 0.12, W.SOFT_SQUARE, 0.35, 0.002)
	return Synth.mix(b, Synth.noise(0.07, 0.3, 0.3, 0.1))


static func _arp(notes: Array, step: float, length: float, wave: int, vol: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	for i in notes.size():
		Synth.mix(b, Synth.tone(Synth.note_hz(float(notes[i])), Synth.note_hz(float(notes[i])), length, wave, vol, 0.004), i * step)
	return b


static func _level_up() -> PackedFloat32Array:
	return _arp([72, 76, 79, 84], 0.07, 0.22, W.TRIANGLE, 0.35)


static func _goal() -> PackedFloat32Array:
	var b := _arp([67, 72, 76, 79], 0.08, 0.3, W.SOFT_SQUARE, 0.16)
	return Synth.mix(b, _sparkle(), 0.3, 0.7)


static func _achievement() -> PackedFloat32Array:
	var b := _arp([72, 76, 79], 0.1, 0.18, W.SOFT_SQUARE, 0.17)
	Synth.mix(b, Synth.tone(Synth.note_hz(84), Synth.note_hz(84), 0.6, W.SOFT_SQUARE, 0.17, 0.01, 6.0, 0.01), 0.3)
	Synth.mix(b, Synth.tone(Synth.note_hz(60), Synth.note_hz(60), 0.7, W.TRIANGLE, 0.3, 0.01), 0.3)
	return b


static func _deny() -> PackedFloat32Array:
	var b := Synth.tone(190, 170, 0.09, W.SOFT_SQUARE, 0.3, 0.002)
	return Synth.mix(b, Synth.tone(160, 140, 0.12, W.SOFT_SQUARE, 0.3, 0.002), 0.11)


static func _pop() -> PackedFloat32Array:
	return Synth.tone(380, 950, 0.08, W.SINE, 0.4, 0.002)


static func _gag() -> PackedFloat32Array:
	return Synth.tone(320, 190, 0.22, W.SAW, 0.4, 0.01, 14.0, 0.12)


static func _tick() -> PackedFloat32Array:
	return Synth.tone(2200, 2400, 0.035, W.SINE, 0.16, 0.001)


static func _sparkle() -> PackedFloat32Array:
	return _arp([88, 91, 96, 100], 0.045, 0.12, W.SINE, 0.12)


static func _welcome() -> PackedFloat32Array:
	var b := PackedFloat32Array()
	for m: int in [60, 64, 67, 72]:
		Synth.mix(b, Synth.tone(Synth.note_hz(m), Synth.note_hz(m), 1.0, W.TRIANGLE, 0.14, 0.15))
	return Synth.mix(b, _sparkle(), 0.4)


static func _whoosh() -> PackedFloat32Array:
	return Synth.noise(0.22, 0.18, 0.05, 0.4)


# --------------------------------------------------------------------------
# Klo, Transporter, Finale
# --------------------------------------------------------------------------

## Zweiklang-Hupe eines Kastenwagens.
static func _horn() -> PackedFloat32Array:
	var b := Synth.tone(392, 392, 0.55, W.SAW, 0.32, 0.01)
	Synth.mix(b, Synth.tone(494, 494, 0.55, W.SAW, 0.28, 0.01))
	return Synth.mix(b, Synth.tone(330, 330, 0.55, W.SOFT_SQUARE, 0.12, 0.01))


## Kirchenglocke: unharmonische Teiltöne (Unterton, Prim, kleine Terz, Quinte,
## Oktave) mit langem, unterschiedlich schnellem Ausklingen.
static func _bell() -> PackedFloat32Array:
	var seconds := 3.4
	var n := int(seconds * Synth.RATE)
	var b := PackedFloat32Array()
	b.resize(n)
	var f := 196.0
	var partials: Array = [[0.5, 0.35, 0.9], [1.0, 0.5, 1.3], [1.19, 0.3, 1.8], [1.5, 0.18, 2.4], [2.0, 0.28, 2.0], [2.61, 0.12, 3.5]]
	for pr: Array in partials:
		var ratio: float = pr[0]
		var amp: float = pr[1]
		var decay: float = pr[2]
		var w := TAU * f * ratio / Synth.RATE
		for i in n:
			b[i] += sin(w * i) * amp * exp(-decay * float(i) / Synth.RATE)
	# Anschlag des Klöppels
	Synth.mix(b, Synth.noise(0.04, 0.25, 0.7, 0.3))
	for i in n:
		b[i] *= 0.55 * minf(1.0, float(n - i) / (0.05 * Synth.RATE))
	return b


## Vogelgezwitscher: ein paar schnelle, hohe Pfeiftöne mit Triller.
static func _bird() -> PackedFloat32Array:
	var b := Synth.silence(0.05)
	var at := 0.0
	var notes := randi_range(3, 6)
	for i in notes:
		var f0 := randf_range(2600.0, 3600.0)
		var f1 := f0 * randf_range(1.15, 1.5) if i % 2 == 0 else f0 * randf_range(0.7, 0.9)
		var dur := randf_range(0.05, 0.11)
		Synth.mix(b, Synth.tone(f0, f1, dur, W.SINE, 0.22, 0.008, 38.0, 0.03), at)
		at += dur + randf_range(0.03, 0.09)
	return b


static func _thud() -> PackedFloat32Array:
	var b := Synth.tone(90, 40, 0.3, W.SINE, 0.9, 0.002)
	Synth.mix(b, Synth.noise(0.18, 0.5, 0.25, 0.05))
	return Synth.mix(b, Synth.noise(0.4, 0.15, 0.6, 0.2), 0.05)


## Riegel vom Dixi: „klack".
static func _latch() -> PackedFloat32Array:
	var b := Synth.noise(0.03, 0.7, 0.9, 0.6)
	Synth.mix(b, Synth.tone(1800, 1200, 0.04, W.SINE, 0.25, 0.001), 0.0)
	return Synth.mix(b, Synth.noise(0.04, 0.5, 0.7, 0.4), 0.06)


## Plastiktür knallt zu (hohl, mit Nachschwingen der Kabine).
static func _slam() -> PackedFloat32Array:
	var b := Synth.noise(0.05, 0.9, 0.8, 0.3)
	Synth.mix(b, Synth.tone(140, 95, 0.35, W.SOFT_SQUARE, 0.55, 0.002, 22.0, 0.05))
	Synth.mix(b, Synth.tone(310, 260, 0.25, W.SINE, 0.25, 0.002), 0.01)
	return Synth.mix(b, Synth.noise(0.3, 0.12, 0.2, 0.05), 0.04)


## Etwas fällt in den Tank. Blubb.
static func _plop() -> PackedFloat32Array:
	var b := Synth.tone(520, 160, 0.09, W.SINE, 0.7, 0.002)
	Synth.mix(b, Synth.tone(260, 520, 0.12, W.SINE, 0.25, 0.005), 0.07)
	return Synth.mix(b, Synth.noise(0.12, 0.18, 0.3, 0.05), 0.02)


## Angestrengtes Stöhnen (gefilterter Sägezahn mit Zittern).
static func _grunt() -> PackedFloat32Array:
	var b := Synth.tone(130, 105, 0.9, W.SAW, 0.42, 0.08, 7.0, 0.06)
	Synth.mix(b, Synth.noise(0.9, 0.08, 0.08, 0.05), 0.0)
	return Synth.mix(b, Synth.tone(118, 90, 0.5, W.SAW, 0.3, 0.05, 5.0, 0.04), 1.0)


## Fußpumpe vom Dixi: pumpen, dann Wasser-Rauschen und Gurgeln.
static func _flush() -> PackedFloat32Array:
	var b := PackedFloat32Array()
	for i in 3:
		Synth.mix(b, Synth.tone(90, 60, 0.12, W.SOFT_SQUARE, 0.25, 0.005), i * 0.28)
		Synth.mix(b, Synth.noise(0.22, 0.3, 0.35, 0.15), i * 0.28 + 0.05)
	Synth.mix(b, Synth.noise(1.3, 0.35, 0.25, 0.06, 6.0), 0.85)
	for i in 6:
		Synth.mix(b, Synth.tone(300 + i * 40, 140, 0.08, W.SINE, 0.2, 0.003), 1.2 + i * 0.13)
	return b


static func _splash() -> PackedFloat32Array:
	var b := Synth.noise(0.5, 0.6, 0.6, 0.08)
	return Synth.mix(b, Synth.tone(200, 80, 0.2, W.SINE, 0.4, 0.002))


## Bierschaum-Explosion (Finale).
static func _foam() -> PackedFloat32Array:
	var b := Synth.tone(70, 30, 1.2, W.SINE, 0.9, 0.002)
	Synth.mix(b, Synth.noise(2.5, 0.7, 0.9, 0.05))
	for i in 30:
		Synth.mix(b, Synth.tone(randf_range(600, 1600), randf_range(300, 900), 0.06, W.SINE, 0.08, 0.002), 0.3 + randf() * 2.0)
	return b


## Aufblasen (Finale): Ballon-Quietschen nach oben.
static func _stretch() -> PackedFloat32Array:
	var b := Synth.tone(180, 900, 2.6, W.SOFT_SQUARE, 0.22, 0.1, 9.0, 0.03)
	return Synth.mix(b, Synth.noise(2.6, 0.15, 0.2, 0.6))


static func _paper() -> PackedFloat32Array:
	var b := PackedFloat32Array()
	for i in 5:
		Synth.mix(b, Synth.noise(0.06, 0.25, 0.9, 0.7), i * 0.09)
	return b


static func _burp() -> PackedFloat32Array:
	return Synth.tone(95, 70, 0.6, W.SAW, 0.6, 0.02, 24.0, 0.25)


## Dieselmotor im Leerlauf (Schleife: ganze Perioden, damit es nicht knackt).
static func _engine() -> PackedFloat32Array:
	var n := Synth.RATE  # 1 s
	var buf := PackedFloat32Array()
	buf.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / Synth.RATE
		var firing := 30.0  # Zündungen pro Sekunde
		var ph := fmod(t * firing, 1.0)
		var pulse := exp(-ph * 9.0)
		lp += (randf() * 2.0 - 1.0 - lp) * 0.08
		var v := pulse * 0.6 + sin(TAU * 60.0 * t) * 0.25 + sin(TAU * 120.0 * t) * 0.1 + lp * 0.6
		buf[i] = v * 0.45
	return buf


## Fliegenschwarm: mehrere surrende Fliegen, die hin und her schwirren.
static func _flies() -> PackedFloat32Array:
	var n := Synth.RATE * 3
	var buf := PackedFloat32Array()
	buf.resize(n)
	for f in 4:
		var base := 180.0 + f * 37.0
		var phase := 0.0
		var wob := randf() * TAU
		var amp_ph := randf() * TAU
		for i in n:
			var t := float(i) / Synth.RATE
			# ganze Zahl Schwingungen pro 3 s, damit die Schleife sauber ist
			var fr := base * (1.0 + 0.08 * sin(TAU * t / 3.0 * (f + 1) + wob))
			phase = fmod(phase + fr / Synth.RATE, 1.0)
			var v := (2.0 * phase - 1.0) * 0.5 + sin(TAU * phase * 2.0) * 0.3
			var amp := 0.5 + 0.5 * sin(TAU * t / 3.0 * (f + 2) + amp_ph)
			buf[i] += v * amp * 0.09
	return buf


## Festlärm: Stimmengewirr (gefiltertes Rauschen mit Silben-Rhythmus).
## Konzert von der Matschrock-Bühne: Bassdrum, Snare, Bass und verzerrte Gitarre,
## dumpf gefiltert – so klingt eine Band über die Wiese hinweg. Zwei Takte, 126 bpm.
static func _concert() -> PackedFloat32Array:
	var beat := 60.0 / 126.0
	var n := int(beat * 8.0 * Synth.RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	# Grundtöne je halber Takt (MIDI): E, E, G, D
	var roots: Array[float] = [40.0, 40.0, 43.0, 38.0]
	var ph_b := 0.0
	var ph_g1 := 0.0
	var ph_g2 := 0.0
	var lp := 0.0
	var lp2 := 0.0
	var hp := 0.0
	for i in n:
		var t := float(i) / Synth.RATE
		var bt := fmod(t, beat)
		var beat_i := int(t / beat)
		var half := int(floorf(float(beat_i) / 2.0)) % 4
		var eighth := fmod(t, beat * 0.5)
		var root := roots[half]
		# Bassdrum auf jedem Schlag (Tonhöhe fällt von ~110 auf 50 Hz)
		var kick := sin(TAU * (50.0 * bt + 2.0 * (1.0 - exp(-bt * 30.0)))) * exp(-bt * 8.0)
		# Snare auf 2 und 4
		var snare := 0.0
		if beat_i % 2 == 1:
			snare = ((randf() * 2.0 - 1.0) * 0.8 + sin(TAU * 190.0 * bt) * 0.5) * exp(-bt * 13.0)
		# Bass: Achtel auf dem Grundton
		ph_b = fmod(ph_b + Synth.note_hz(root - 12.0) / Synth.RATE, 1.0)
		var bass := (ph_b * 2.0 - 1.0) * (0.35 + 0.65 * exp(-eighth * 7.0))
		# Gitarre: Powerchord (Grundton + Quinte), verzerrt, gedämpftes Achtel-Schrubben
		ph_g1 = fmod(ph_g1 + Synth.note_hz(root) / Synth.RATE, 1.0)
		ph_g2 = fmod(ph_g2 + Synth.note_hz(root + 7.0) / Synth.RATE, 1.0)
		var gtr := tanh(((ph_g1 * 2.0 - 1.0) + (ph_g2 * 2.0 - 1.0)) * 3.0) * (0.3 + 0.7 * exp(-eighth * 6.0))
		var s := kick * 0.95 + snare * 0.35 + bass * 0.4 + gtr * 0.22
		# Tiefpass (Entfernung) + leichter Hochpass gegen Wummern
		lp += (s - lp) * 0.16
		lp2 += (lp - lp2) * 0.22
		hp += (lp2 - hp) * 0.004
		buf[i] = (lp2 - hp) * 0.62
	return buf


static func _crowd() -> PackedFloat32Array:
	var n := Synth.RATE * 4
	var buf := PackedFloat32Array()
	buf.resize(n)
	var lp := 0.0
	var lp2 := 0.0
	for i in n:
		var t := float(i) / Synth.RATE
		lp += (randf() * 2.0 - 1.0 - lp) * 0.12
		lp2 += (lp - lp2) * 0.3
		var syl := 0.6 + 0.4 * sin(TAU * t * 3.0 / 4.0 * 4.0) * sin(TAU * t * 5.0 / 4.0 * 4.0)
		buf[i] = lp2 * syl * 0.9
	return buf
