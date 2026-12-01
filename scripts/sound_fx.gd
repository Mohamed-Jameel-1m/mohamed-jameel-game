extends Node

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next_player: int = 0

const SAMPLE_RATE := 22050


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(12):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_players.append(p)

	_streams["shoot"] = _gen_shoot()
	_streams["reload"] = _gen_reload()
	_streams["hit"] = _gen_hit()
	_streams["zombie_die"] = _gen_zombie_die()
	_streams["player_hurt"] = _gen_player_hurt()
	_streams["pickup"] = _gen_pickup()
	_streams["boss_roar"] = _gen_boss_roar()
	_streams["win"] = _gen_win()
	_streams["lose"] = _gen_lose()
	_streams["step"] = _gen_step()
	_streams["click"] = _gen_click()


func play(sfx_name: String, volume_db: float = 0.0, pitch_jitter: float = 0.06) -> void:
	if not _streams.has(sfx_name):
		return
	var p := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	p.stream = _streams[sfx_name]
	p.volume_db = volume_db
	p.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	p.play()


func _make_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		var v := clampi(int(samples[i] * 32767.0), -32768, 32767)
		bytes[i * 2] = v & 0xFF
		bytes[i * 2 + 1] = (v >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	return wav


func _gen_shoot() -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * 0.16)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		var env := exp(-t * 28.0)
		var punch := sin(TAU * (150.0 * exp(-t * 18.0)) * t) * 0.65
		var noise := (randf() * 2.0 - 1.0) * 0.75
		buf[i] = clampf((punch + noise) * env, -1.0, 1.0)
	return _make_wav(buf)


func _gen_reload() -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * 0.28)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		var click1 := exp(-absf(t - 0.03) * 140.0) * sin(TAU * 900.0 * t)
		var click2 := exp(-absf(t - 0.18) * 120.0) * sin(TAU * 1350.0 * t)
		buf[i] = clampf((click1 + click2) * 0.65, -1.0, 1.0)
	return _make_wav(buf)


func _gen_hit() -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * 0.09)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		var env := exp(-t * 40.0)
		buf[i] = (sin(TAU * 220.0 * t) * 0.5 + (randf() * 2.0 - 1.0) * 0.4) * env
	return _make_wav(buf)


func _gen_zombie_die() -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * 0.35)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		var env := exp(-t * 5.0)
		var freq := lerpf(190.0, 65.0, t / 0.35)
		buf[i] = (sin(TAU * freq * t) * 0.5 + (randf() * 2.0 - 1.0) * 0.2) * env
	return _make_wav(buf)


func _gen_player_hurt() -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * 0.22)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		var env := exp(-t * 14.0)
		buf[i] = (sin(TAU * 110.0 * t) * 0.7 + (randf() * 2.0 - 1.0) * 0.3) * env
	return _make_wav(buf)


func _gen_pickup() -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * 0.28)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		var freq := 523.25 if t < 0.12 else 783.99
		var env := exp(-fmod(t, 0.14) * 12.0)
		buf[i] = sin(TAU * freq * t) * 0.45 * env
	return _make_wav(buf)


func _gen_boss_roar() -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * 0.85)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		var env := sin(PI * clampf(t / 0.85, 0.0, 1.0))
		var freq := lerpf(110.0, 52.0, t / 0.85)
		var growl := sin(TAU * freq * t) * 0.55 + sin(TAU * freq * 1.5 * t) * 0.25
		var grit := (randf() * 2.0 - 1.0) * 0.25
		buf[i] = clampf((growl + grit) * env, -1.0, 1.0)
	return _make_wav(buf)


func _gen_win() -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * 0.55)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		var freq := 523.25
		if t > 0.32:
			freq = 783.99
		elif t > 0.16:
			freq = 659.25
		var env := exp(-fmod(t, 0.16) * 8.0) if t < 0.32 else exp(-(t - 0.32) * 5.0)
		buf[i] = sin(TAU * freq * t) * 0.45 * env
	return _make_wav(buf)


func _gen_lose() -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * 0.60)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		var freq := 330.0
		if t > 0.36:
			freq = 196.0
		elif t > 0.18:
			freq = 261.63
		var env := exp(-t * 3.5)
		buf[i] = sin(TAU * freq * t) * 0.45 * env
	return _make_wav(buf)


func _gen_step() -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * 0.06)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		var env := exp(-t * 60.0)
		buf[i] = ((randf() * 2.0 - 1.0) * 0.28 + sin(TAU * 90.0 * t) * 0.25) * env
	return _make_wav(buf)


func _gen_click() -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * 0.04)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		var env := exp(-t * 90.0)
		buf[i] = sin(TAU * 1100.0 * t) * 0.35 * env
	return _make_wav(buf)
