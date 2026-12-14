class_name Foley
extends RefCounted
## Geräusche für Physik und Umgebung, selbst erzeugt (kein fremdes Material):
## Schritte je Boden, Gras-Rascheln, Sprung/Landung, Plastiktür (Knarzen, Knall),
## Hochdruckreiniger, Sauger, Wind, Blätter, Reifen, Aufprall von Gegenständen.
## Vorbild sind die Verfahren aus "Designing Sound" (Farnell): Körnchen-Rauschen
## für Kies und Laub, gedämpfte Resonanzen für Holz/Plastik, gefiltertes Rauschen für Wasser.
## Liegt eine echte Aufnahme unter res://assets/sounds/<id>.ogg/.wav, nimmt Audio die.

const RATE := 22050
const VARIANTS := 6

const STEP_KINDS: Array[String] = ["grass", "gravel", "asphalt", "stone", "wood", "mud", "soil",
		"forest", "water", "plastic", "rubber", "metal", "sand"]


## Einmal-Klänge: id -> PackedFloat32Array (Varianten als id_0 … id_5)
static func build_oneshots() -> Dictionary:
	var out := {}
	for kind in STEP_KINDS:
		for v in VARIANTS:
			seed(hash(kind) + v * 7919)
			out["step_%s_%d" % [kind, v]] = _step(kind)
	randomize()
	out["jump_cloth"] = _cloth(0.22, 0.5)
	out["land_thump"] = _thump(70.0, 0.22, 0.9)
	out["breath"] = _breath()
	for v in 3:
		out["door_bang_%d" % v] = _door_bang(1.0 - v * 0.12)
	out["door_rattle"] = _rattle()
	out["door_stop"] = _thump(180.0, 0.12, 0.5)
	out["hit_plastic"] = _plastic_hit(1.0)
	out["hit_bin"] = _plastic_hit(0.6)
	out["hit_wood"] = _knock(220.0, 0.18, 0.7)
	out["hit_metal"] = _metal_hit()
	out["hit_bottle"] = _bottle()
	out["hit_soft"] = _thump(110.0, 0.14, 0.6)
	out["splash_small"] = _water_splash(0.35, 0.8)
	return out


## Schleifen: id -> PackedFloat32Array (nahtlos)
static func build_loops() -> Dictionary:
	return {
		"swish": _loop(_swish_raw(2.4)),
		"creak": _loop(_creak_raw(1.6)),
		"washer_motor": _loop(_washer_motor(2.0)),
		"washer_spray": _loop(_spray_raw(2.0)),
		"vacuum": _loop(_vacuum_raw(2.0)),
		"wind": _loop(_wind_raw(8.0)),
		"leaves": _loop(_leaves_raw(6.0)),
		"skid": _loop(_skid_raw(1.5)),
		"walla": _loop(_walla_raw(9.0)),
	}


# --------------------------------------------------------------------------
# Werkzeuge
# --------------------------------------------------------------------------

static func _buf(seconds: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(int(seconds * RATE))
	return b


## Zustandsvariablen-Filter (Chamberlin), Grenzfrequenz wandert von f0 nach f1.
## mode: 0 Tiefpass, 1 Bandpass, 2 Hochpass
static func _svf(src: PackedFloat32Array, f0: float, f1: float, q: float, mode: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(src.size())
	var low := 0.0
	var band := 0.0
	var damp := 1.0 / maxf(q, 0.5)
	var n := src.size()
	for i in n:
		var fc := lerpf(f0, f1, float(i) / n)
		var f := 2.0 * sin(PI * minf(fc, RATE * 0.2) / RATE)
		low += f * band
		var high := src[i] - low - damp * band
		band += f * high
		match mode:
			0:
				out[i] = low
			1:
				out[i] = band
			_:
				out[i] = high
	return out


static func _noise_buf(seconds: float) -> PackedFloat32Array:
	var b := _buf(seconds)
	for i in b.size():
		b[i] = randf() * 2.0 - 1.0
	return b


## Hüllkurve: schneller Anstieg, exponentielles Abklingen (tau in s)
static func _env_exp(b: PackedFloat32Array, attack: float, tau: float, offset: float = 0.0) -> PackedFloat32Array:
	for i in b.size():
		var t := float(i) / RATE - offset
		if t < 0.0:
			b[i] = 0.0
			continue
		var a := minf(1.0, t / maxf(attack, 0.0005))
		b[i] *= a * exp(-t / tau)
	return b


static func _add(dst: PackedFloat32Array, src: PackedFloat32Array, at: float, gain: float) -> void:
	var start := int(at * RATE)
	if dst.size() < start + src.size():
		dst.resize(start + src.size())
	for i in src.size():
		dst[start + i] += src[i] * gain


static func _scale(b: PackedFloat32Array, g: float) -> PackedFloat32Array:
	for i in b.size():
		b[i] *= g
	return b


## Auf Spitzenwert `peak` bringen.
static func _norm(b: PackedFloat32Array, peak: float) -> PackedFloat32Array:
	var m := 0.0001
	for v in b:
		m = maxf(m, absf(v))
	return _scale(b, peak / m)


## Gedämpfte Schwingung (Mode eines Körpers)
static func _mode(freq: float, tau: float, seconds: float, amp: float = 1.0) -> PackedFloat32Array:
	var b := _buf(seconds)
	var ph := randf() * TAU
	for i in b.size():
		var t := float(i) / RATE
		b[i] = sin(ph + TAU * freq * t) * exp(-t / tau) * amp
	return b


## Viele kleine Knackser (Kies, Laub, Gras): Dichte pro Sekunde, Länge, Filter
static func _grains(seconds: float, density: float, grain_ms: float, f_lo: float, f_hi: float, shape: float = 1.0) -> PackedFloat32Array:
	var b := _buf(seconds)
	var count := int(density * seconds)
	var gl := int(grain_ms / 1000.0 * RATE)
	for g in count:
		# Körnchen häufen sich am Anfang (Fuß setzt auf), dann abnehmend
		var pos := int(pow(randf(), shape) * maxf(0.0, b.size() - gl - 1))
		var amp := randf_range(0.3, 1.0)
		var f := randf_range(f_lo, f_hi)
		var tau := gl * randf_range(0.2, 0.5)
		var ph := randf() * TAU
		for k in gl:
			var e := exp(-k / maxf(tau, 1.0))
			b[pos + k] += (sin(ph + TAU * f * k / RATE) * 0.6 + (randf() * 2.0 - 1.0) * 0.4) * e * amp
	return b


## Nahtlose Schleife: Ende in den Anfang überblenden.
static func _loop(b: PackedFloat32Array) -> PackedFloat32Array:
	var fade := int(0.25 * RATE)
	var n := b.size() - fade
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		out[i] = b[i]
	for i in fade:
		var t := float(i) / fade
		out[i] = b[i] * t + b[n + i] * (1.0 - t)
	return out


# --------------------------------------------------------------------------
# Schritte
# --------------------------------------------------------------------------

static func _step(kind: String) -> PackedFloat32Array:
	var heel := randf_range(0.9, 1.1)
	var b := _buf(0.42)
	match kind:
		"grass":
			# weiches Knistern der Halme + dumpfer Erdkontakt
			var cr := _svf(_grains(0.26, 900.0, 3.0, 1800.0, 5200.0, 1.8), 1400.0, 900.0, 0.8, 2)
			_add(b, _env_exp(cr, 0.01, 0.09), 0.0, 0.5)
			_add(b, _env_exp(_svf(_noise_buf(0.12), 260.0, 120.0, 1.0, 0), 0.006, 0.03), 0.0, 1.3 * heel)
			_add(b, _env_exp(_svf(_noise_buf(0.2), 3500.0, 2200.0, 0.7, 1), 0.03, 0.06), 0.06, 0.25)
		"gravel":
			var cr := _grains(0.3, 2200.0, 2.2, 1200.0, 6000.0, 1.5)
			_add(b, _env_exp(_svf(cr, 900.0, 700.0, 0.7, 2), 0.004, 0.08), 0.0, 0.8)
			var cr2 := _grains(0.25, 1300.0, 2.0, 1500.0, 5000.0, 1.2)
			_add(b, _env_exp(_svf(cr2, 900.0, 700.0, 0.7, 2), 0.01, 0.06), 0.09, 0.5)
			_add(b, _env_exp(_svf(_noise_buf(0.1), 200.0, 100.0, 1.0, 0), 0.004, 0.025), 0.0, 1.0)
		"asphalt", "stone":
			var hi := 2600.0 if kind == "stone" else 1900.0
			_add(b, _env_exp(_svf(_noise_buf(0.05), hi, hi * 0.8, 1.4, 1), 0.0008, 0.012), 0.0, 1.4 * heel)
			_add(b, _env_exp(_svf(_noise_buf(0.1), 180.0, 90.0, 1.2, 0), 0.002, 0.02), 0.0, 1.6)
			# Sohle rollt ab, kurzes Schaben
			_add(b, _env_exp(_svf(_noise_buf(0.14), 3200.0, 2400.0, 0.8, 1), 0.02, 0.035), 0.07, 0.35)
			_add(b, _env_exp(_svf(_noise_buf(0.04), hi * 1.1, hi, 1.4, 1), 0.0008, 0.01), 0.085, 0.7)
		"wood":
			var f := randf_range(165.0, 205.0)
			_add(b, _mode(f, 0.06, 0.3, 1.0), 0.0, 0.9)
			_add(b, _mode(f * 2.71, 0.03, 0.2, 1.0), 0.0, 0.4)
			_add(b, _mode(f * 4.3, 0.015, 0.1, 1.0), 0.0, 0.25)
			_add(b, _env_exp(_svf(_noise_buf(0.05), 2200.0, 1500.0, 1.0, 1), 0.0008, 0.01), 0.0, 0.8)
			_add(b, _mode(f * 1.07, 0.04, 0.2, 1.0), 0.085, 0.45)
		"mud":
			var sq := _svf(_noise_buf(0.3), 300.0, 1400.0, 5.0, 1)
			_add(b, _env_exp(sq, 0.02, 0.07), 0.0, 1.1)
			var pop := _svf(_noise_buf(0.15), 1600.0, 500.0, 6.0, 1)
			_add(b, _env_exp(pop, 0.005, 0.03), 0.12, 0.7)
			_add(b, _env_exp(_svf(_noise_buf(0.1), 150.0, 80.0, 1.0, 0), 0.006, 0.03), 0.0, 1.2)
		"soil":
			_add(b, _env_exp(_svf(_noise_buf(0.15), 240.0, 110.0, 1.0, 0), 0.005, 0.035), 0.0, 1.5)
			var cr := _svf(_grains(0.2, 600.0, 3.0, 900.0, 3000.0, 1.6), 700.0, 500.0, 0.7, 2)
			_add(b, _env_exp(cr, 0.006, 0.06), 0.01, 0.45)
		"forest":
			var cr := _svf(_grains(0.3, 1400.0, 4.0, 1200.0, 4800.0, 1.4), 800.0, 600.0, 0.7, 2)
			_add(b, _env_exp(cr, 0.008, 0.1), 0.0, 0.75)
			_add(b, _env_exp(_svf(_noise_buf(0.12), 220.0, 110.0, 1.0, 0), 0.006, 0.03), 0.0, 1.1)
			if randf() < 0.35:
				# kleiner Zweig knackt
				_add(b, _env_exp(_svf(_noise_buf(0.03), 3000.0, 2500.0, 3.0, 1), 0.0005, 0.006), randf_range(0.03, 0.1), 1.6)
		"water":
			var sp := _svf(_noise_buf(0.35), 2400.0, 700.0, 1.5, 1)
			_add(b, _env_exp(sp, 0.01, 0.09), 0.0, 1.0)
			for k in 4:
				var bub := _buf(0.06)
				var f0 := randf_range(500.0, 1100.0)
				for i in bub.size():
					var t := float(i) / RATE
					bub[i] = sin(TAU * (f0 * t + 900.0 * t * t)) * exp(-t / 0.015)
				_add(b, bub, randf_range(0.02, 0.18), 0.35)
		"plastic":
			var f := randf_range(260.0, 320.0)
			_add(b, _mode(f, 0.035, 0.2, 1.0), 0.0, 1.0)
			_add(b, _mode(f * 2.3, 0.02, 0.12, 1.0), 0.0, 0.5)
			_add(b, _env_exp(_svf(_noise_buf(0.06), 1500.0, 900.0, 1.2, 1), 0.001, 0.012), 0.0, 0.9)
			_add(b, _mode(f * 1.05, 0.025, 0.15, 1.0), 0.08, 0.4)
		"rubber":
			_add(b, _env_exp(_svf(_noise_buf(0.15), 320.0, 140.0, 1.3, 0), 0.004, 0.03), 0.0, 1.6)
			_add(b, _mode(95.0, 0.04, 0.15, 1.0), 0.0, 0.5)
		"metal":
			_add(b, _mode(randf_range(420.0, 520.0), 0.09, 0.4, 1.0), 0.0, 0.5)
			_add(b, _mode(randf_range(1300.0, 1500.0), 0.05, 0.3, 1.0), 0.0, 0.3)
			_add(b, _env_exp(_svf(_noise_buf(0.05), 2500.0, 2000.0, 1.0, 1), 0.0008, 0.01), 0.0, 1.0)
			_add(b, _env_exp(_svf(_noise_buf(0.12), 150.0, 90.0, 1.0, 0), 0.003, 0.03), 0.0, 1.0)
		"sand":
			var cr := _svf(_grains(0.3, 2600.0, 1.4, 2500.0, 7000.0, 1.3), 1800.0, 1500.0, 0.7, 2)
			_add(b, _env_exp(cr, 0.015, 0.1), 0.0, 0.55)
			_add(b, _env_exp(_svf(_noise_buf(0.12), 200.0, 100.0, 1.0, 0), 0.008, 0.035), 0.0, 1.0)
	return _norm(b, 0.62)


static func _swish_raw(seconds: float) -> PackedFloat32Array:
	# Hosenbeine streifen durch Halme: Bandrauschen mit wechselnder Stärke
	var n := _svf(_noise_buf(seconds), 2400.0, 2400.0, 0.9, 1)
	var g := _grains(seconds, 1800.0, 2.0, 2500.0, 6000.0, 1.0)
	for i in n.size():
		var t := float(i) / RATE
		var e := 0.55 + 0.45 * sin(TAU * 1.7 * t + sin(TAU * 0.6 * t) * 2.0)
		n[i] = (n[i] * 0.9 + g[i] * 0.25) * e
	return _norm(n, 0.45)


static func _cloth(seconds: float, vol: float) -> PackedFloat32Array:
	var b := _svf(_noise_buf(seconds), 1200.0, 3000.0, 0.8, 1)
	return _norm(_env_exp(b, 0.03, 0.06), vol)


static func _thump(freq: float, seconds: float, vol: float) -> PackedFloat32Array:
	var b := _mode(freq, seconds * 0.25, seconds, 1.0)
	_add(b, _env_exp(_svf(_noise_buf(seconds), freq * 3.0, freq, 1.0, 0), 0.002, seconds * 0.15), 0.0, 1.2)
	return _norm(b, vol)


static func _knock(freq: float, seconds: float, vol: float) -> PackedFloat32Array:
	var b := _mode(freq, 0.05, seconds, 1.0)
	_add(b, _mode(freq * 2.6, 0.025, seconds, 1.0), 0.0, 0.5)
	_add(b, _env_exp(_svf(_noise_buf(0.04), 2500.0, 1600.0, 1.0, 1), 0.0005, 0.008), 0.0, 0.8)
	return _norm(b, vol)


static func _breath() -> PackedFloat32Array:
	var b := _buf(1.6)
	for k in 2:
		var x := _svf(_noise_buf(0.55), 700.0, 1400.0, 1.6, 1)
		for i in x.size():
			var t := float(i) / x.size()
			x[i] *= sin(PI * t) * (0.8 if k == 0 else 0.6)
		_add(b, x, k * 0.75, 1.0)
	return _norm(b, 0.4)


# --------------------------------------------------------------------------
# Dixi-Tür: hohles Plastik, Federscharnier, Riegel
# --------------------------------------------------------------------------

static func _door_bang(strength: float) -> PackedFloat32Array:
	var b := _buf(0.9)
	# Türblatt schlägt gegen Rahmen: hohle Kabine dröhnt (tiefe Modes), Plastik klappert
	_add(b, _mode(78.0, 0.12, 0.8, 1.0), 0.0, 1.0)
	_add(b, _mode(132.0, 0.09, 0.6, 1.0), 0.0, 0.7)
	_add(b, _mode(241.0, 0.05, 0.4, 1.0), 0.0, 0.5)
	_add(b, _mode(523.0, 0.03, 0.3, 1.0), 0.0, 0.3)
	_add(b, _env_exp(_svf(_noise_buf(0.15), 2600.0, 900.0, 0.8, 1), 0.0005, 0.02), 0.0, 1.4)
	# Nachklappern: Riegel und Tür federn zwei, drei Mal
	for k in 3:
		var at := 0.07 + k * randf_range(0.05, 0.08)
		_add(b, _env_exp(_svf(_noise_buf(0.04), 3200.0, 2600.0, 2.0, 1), 0.0005, 0.006), at, 0.5 / (k + 1))
		_add(b, _mode(300.0 + randf() * 60.0, 0.02, 0.1, 1.0), at, 0.3 / (k + 1))
	return _norm(b, 0.95 * strength)


static func _rattle() -> PackedFloat32Array:
	var b := _buf(0.5)
	for k in 5:
		var at := k * 0.085 + randf() * 0.02
		_add(b, _env_exp(_svf(_noise_buf(0.05), 2200.0, 1800.0, 2.5, 1), 0.0005, 0.008), at, 0.8)
		_add(b, _mode(190.0 + randf() * 40.0, 0.03, 0.12, 1.0), at, 0.6)
	return _norm(b, 0.7)


static func _creak_raw(seconds: float) -> PackedFloat32Array:
	# Quietschendes Scharnier: Reibung -> Impulse mit leicht schwankender Rate (Stick-Slip)
	var b := _buf(seconds)
	var ph := 0.0
	var res := 0.0
	var res_v := 0.0
	for i in b.size():
		var t := float(i) / RATE
		var rate := 95.0 + 35.0 * sin(TAU * 0.9 * t) + 15.0 * sin(TAU * 2.3 * t)
		ph += rate / RATE
		var pulse := 0.0
		if ph >= 1.0:
			ph -= 1.0
			pulse = 1.0
		# zwei Resonanzen (Plastik + Metallstift)
		res_v += (pulse - res * 0.004 - res_v * 0.02) * 0.9
		res += res_v * 0.08
		b[i] = res
	var hi := _svf(b, 1700.0, 1900.0, 8.0, 1)
	var lo := _svf(b, 620.0, 700.0, 6.0, 1)
	for i in b.size():
		b[i] = hi[i] * 0.7 + lo[i] * 0.5
	return _norm(b, 0.5)


# --------------------------------------------------------------------------
# Werkzeuge: Hochdruckreiniger, Sauger
# --------------------------------------------------------------------------

static func _washer_motor(seconds: float) -> PackedFloat32Array:
	# Kolbenpumpe: brummiger Motor (~50 Hz) mit Pumpentakt, leicht rau
	var b := _buf(seconds)
	var ph := 0.0
	for i in b.size():
		var t := float(i) / RATE
		var f := 49.0 + 0.6 * sin(TAU * 0.7 * t)
		ph += f / RATE
		var p := fposmod(ph, 1.0)
		var v := (2.0 * p - 1.0) * 0.5 + sin(TAU * ph * 2.0) * 0.35 + sin(TAU * ph * 3.0) * 0.2
		v *= 0.75 + 0.25 * sin(TAU * ph * 0.5)
		b[i] = v
	var body := _svf(b, 900.0, 900.0, 0.8, 0)
	var rasp := _svf(_noise_buf(seconds), 1800.0, 1800.0, 1.2, 1)
	for i in body.size():
		var t := float(i) / RATE
		body[i] = body[i] + rasp[i] * 0.12 * (0.6 + 0.4 * sin(TAU * 49.0 * t))
	return _norm(body, 0.5)


static func _spray_raw(seconds: float) -> PackedFloat32Array:
	# Wasserstrahl: lautes helles Zischen + Prasseln auf Plastik
	var hiss := _svf(_noise_buf(seconds), 4200.0, 4200.0, 0.7, 2)
	var mid := _svf(_noise_buf(seconds), 1500.0, 1500.0, 1.0, 1)
	var drops := _grains(seconds, 2500.0, 1.5, 1500.0, 4500.0, 1.0)
	for i in hiss.size():
		var t := float(i) / RATE
		var w := 0.85 + 0.15 * sin(TAU * 3.1 * t) * sin(TAU * 0.8 * t)
		hiss[i] = (hiss[i] * 0.8 + mid[i] * 0.45 + drops[i] * 0.18) * w
	return _norm(hiss, 0.55)


static func _vacuum_raw(seconds: float) -> PackedFloat32Array:
	# Saugschlauch: Turbinen-Heulen + Luftrauschen + gurgelnde Brocken
	var b := _buf(seconds)
	var ph := 0.0
	for i in b.size():
		var t := float(i) / RATE
		var f := 410.0 + 8.0 * sin(TAU * 0.5 * t)
		ph += f / RATE
		b[i] = sin(TAU * ph) * 0.25 + sin(TAU * ph * 2.02) * 0.12
	var air := _svf(_noise_buf(seconds), 1100.0, 1100.0, 0.9, 1)
	var gurgle := _svf(_noise_buf(seconds), 260.0, 260.0, 5.0, 1)
	for i in b.size():
		var t := float(i) / RATE
		var g := maxf(0.0, sin(TAU * 1.3 * t) * sin(TAU * 0.37 * t))
		b[i] += air[i] * 0.7 + gurgle[i] * 0.9 * g
	return _norm(b, 0.5)


# --------------------------------------------------------------------------
# Umgebung
# --------------------------------------------------------------------------

static func _wind_raw(seconds: float) -> PackedFloat32Array:
	# Tiefes Rauschen mit langsamen Böen
	var n := _noise_buf(seconds)
	var out := _buf(seconds)
	var low := 0.0
	var band := 0.0
	for i in n.size():
		var t := float(i) / RATE
		var gust := 0.5 + 0.3 * sin(TAU * 0.11 * t) + 0.2 * sin(TAU * 0.27 * t + 1.3)
		var fc := 250.0 + 500.0 * gust
		var f := 2.0 * sin(PI * fc / RATE)
		low += f * band
		var high := n[i] - low - 0.7 * band
		band += f * high
		out[i] = (low * 0.8 + band * 0.4) * (0.35 + gust)
	return _norm(out, 0.5)


static func _leaves_raw(seconds: float) -> PackedFloat32Array:
	# Blätter im Wind: helles Rauschen, in Wellen, mit Knistern
	var n := _svf(_noise_buf(seconds), 3800.0, 3800.0, 0.6, 1)
	var g := _grains(seconds, 1500.0, 2.0, 3000.0, 7000.0, 1.0)
	for i in n.size():
		var t := float(i) / RATE
		var w := maxf(0.05, 0.5 + 0.35 * sin(TAU * 0.23 * t) + 0.25 * sin(TAU * 0.61 * t + 2.0))
		n[i] = (n[i] + g[i] * 0.3) * w
	return _norm(n, 0.45)


static func _skid_raw(seconds: float) -> PackedFloat32Array:
	var b := _buf(seconds)
	var ph := 0.0
	for i in b.size():
		var t := float(i) / RATE
		ph += (720.0 + 40.0 * sin(TAU * 7.0 * t)) / RATE
		b[i] = sin(TAU * ph) * 0.4 + sin(TAU * ph * 1.5) * 0.15
	var n := _svf(_noise_buf(seconds), 1400.0, 1400.0, 2.0, 1)
	for i in b.size():
		b[i] += n[i] * 0.6
	return _norm(b, 0.5)


static func _walla_raw(seconds: float) -> PackedFloat32Array:
	# Gemurmel vieler Leute in der Ferne: Silben aus Formant-gefiltertem Rauschen.
	# Keine Wörter, nur der Eindruck "da reden Menschen".
	var b := _buf(seconds)
	var voices := 9
	for v in voices:
		var base := randf_range(110.0, 230.0)
		var t := randf() * 0.4
		while t < seconds - 0.4:
			var syl := randf_range(0.09, 0.22)
			var f1 := randf_range(350.0, 800.0)
			var f2 := randf_range(900.0, 2200.0)
			var s := _buf(syl)
			var ph := 0.0
			for i in s.size():
				var k := float(i) / s.size()
				ph += base * (1.0 + 0.08 * sin(PI * k)) / RATE
				var src := (2.0 * fposmod(ph, 1.0) - 1.0) + (randf() * 2.0 - 1.0) * 0.3
				s[i] = src * sin(PI * k)
			var a := _svf(s, f1, f1 * 1.1, 4.0, 1)
			var c := _svf(s, f2, f2 * 0.95, 5.0, 1)
			for i in a.size():
				a[i] = a[i] + c[i] * 0.6
			_add(b, a, t, randf_range(0.4, 1.0))
			t += syl + (randf_range(0.02, 0.08) if randf() < 0.8 else randf_range(0.3, 0.9))
	# Ferne: Höhen weg, etwas Raum
	var lp := _svf(b, 1300.0, 1300.0, 0.7, 0)
	return _norm(lp, 0.5)


# --------------------------------------------------------------------------
# Aufprall von Gegenständen
# --------------------------------------------------------------------------

static func _plastic_hit(size: float) -> PackedFloat32Array:
	var b := _buf(0.5)
	var f := 180.0 / size
	_add(b, _mode(f, 0.06, 0.4, 1.0), 0.0, 1.0)
	_add(b, _mode(f * 2.2, 0.04, 0.3, 1.0), 0.0, 0.6)
	_add(b, _mode(f * 3.9, 0.02, 0.2, 1.0), 0.0, 0.4)
	_add(b, _env_exp(_svf(_noise_buf(0.08), 1800.0, 900.0, 1.0, 1), 0.0006, 0.015), 0.0, 1.2)
	return _norm(b, 0.8)


static func _metal_hit() -> PackedFloat32Array:
	var b := _buf(1.0)
	for f: float in [310.0, 742.0, 1210.0, 1960.0]:
		_add(b, _mode(f * randf_range(0.97, 1.03), 0.25 * 400.0 / f, 1.0, 1.0), 0.0, 0.5)
	_add(b, _env_exp(_svf(_noise_buf(0.05), 3000.0, 2000.0, 1.0, 1), 0.0005, 0.01), 0.0, 1.0)
	return _norm(b, 0.7)


static func _bottle() -> PackedFloat32Array:
	var b := _buf(0.6)
	for f: float in [1650.0, 2380.0, 3900.0]:
		_add(b, _mode(f, 0.12, 0.6, 1.0), 0.0, 0.5)
	_add(b, _mode(1720.0, 0.1, 0.5, 1.0), 0.11, 0.3)
	_add(b, _env_exp(_svf(_noise_buf(0.04), 4000.0, 3000.0, 1.0, 1), 0.0005, 0.006), 0.0, 0.8)
	return _norm(b, 0.55)


static func _water_splash(seconds: float, vol: float) -> PackedFloat32Array:
	var b := _env_exp(_svf(_noise_buf(seconds), 3000.0, 600.0, 1.2, 1), 0.005, seconds * 0.3)
	return _norm(b, vol)
