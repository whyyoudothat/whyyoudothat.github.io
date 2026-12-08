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
		"welcome": _welcome, "whoosh": _whoosh,
	}
	for id: String in defs:
		var fn: Callable = defs[id]
		var buf: PackedFloat32Array = fn.call()
		out[id] = Synth.to_stream(buf)
	return out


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
