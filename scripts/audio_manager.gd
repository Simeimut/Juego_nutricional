extends Node

const SAMPLE_RATE := 22050

var _sfx: AudioStreamPlayer
var _music: AudioStreamPlayer
var _ambience: AudioStreamPlayer
var _click: AudioStreamWAV
var _correct: AudioStreamWAV
var _wrong: AudioStreamWAV
var _success: AudioStreamWAV
var _pop: AudioStreamWAV
var _chop: AudioStreamWAV
var _sizzle: AudioStreamWAV
var _ding: AudioStreamWAV
var _whoosh: AudioStreamWAV
var _bubble: AudioStreamWAV
var _music_stream: AudioStreamWAV
var _market_stream: AudioStreamWAV
var _ambience_kind: String = ""
var _audio_unlocked: bool = false


func unlock_audio() -> void:
	if _audio_unlocked:
		return
	_audio_unlocked = true
	_apply_settings()


func _ready() -> void:
	_sfx = AudioStreamPlayer.new()
	_sfx.name = "SFX"
	add_child(_sfx)

	_music = AudioStreamPlayer.new()
	_music.name = "Music"
	_music.volume_db = -20.0
	add_child(_music)

	_ambience = AudioStreamPlayer.new()
	_ambience.name = "Ambience"
	_ambience.volume_db = -24.0
	add_child(_ambience)

	_click = _tone(720.0, 0.05, 0.18)
	_pop = _sweep(420.0, 820.0, 0.12, 0.22)
	_correct = _melody([659.25, 783.99, 987.77], 0.09, 0.20)
	_wrong = _melody([392.0, 311.13], 0.16, 0.20)
	_success = _melody([523.25, 659.25, 783.99, 1046.50], 0.12, 0.22)
	_chop = _build_chop()
	_sizzle = _build_sizzle()
	_ding = _melody([1318.51, 1760.0], 0.16, 0.16)
	_whoosh = _sweep(960.0, 210.0, 0.24, 0.16)
	_bubble = _tone(260.0, 0.09, 0.12)
	_music_stream = _build_music()
	_market_stream = _build_market_ambience()

	GameState.settings_changed.connect(_apply_settings)
	_apply_settings()


func play_click() -> void:
	_play_sfx(_click)


func play_pop() -> void:
	_play_sfx(_pop)


func play_correct() -> void:
	_play_sfx(_correct)


func play_wrong() -> void:
	_play_sfx(_wrong)


func play_error() -> void:
	_play_sfx(_wrong)


func play_success() -> void:
	_play_sfx(_success)


func play_chop() -> void:
	_play_sfx(_chop)


func play_sizzle() -> void:
	_play_sfx(_sizzle)


func play_ding() -> void:
	_play_sfx(_ding)


func play_whoosh() -> void:
	_play_sfx(_whoosh)


func play_bubble() -> void:
	_play_sfx(_bubble)


func start_ambience(kind: String) -> void:
	_ambience_kind = kind
	_apply_settings()


func stop_ambience() -> void:
	_ambience_kind = ""
	if _ambience != null:
		_ambience.stop()


func _play_sfx(stream: AudioStreamWAV) -> void:
	if not GameState.sfx_enabled():
		return
	if stream == null or _sfx == null:
		return
	_sfx.stream = stream
	_sfx.play()


func _apply_settings() -> void:
	if _music == null:
		return
	if GameState.music_enabled() and _audio_unlocked:
		if _music.stream != _music_stream:
			_music.stream = _music_stream
		if not _music.playing:
			_music.play()
	else:
		_music.stop()

	if _ambience == null:
		return
	if GameState.music_enabled() and _audio_unlocked and _ambience_kind != "":
		if _ambience.stream != _market_stream:
			_ambience.stream = _market_stream
		if not _ambience.playing:
			_ambience.play()
	else:
		_ambience.stop()


func _wav_from_bytes(bytes: PackedByteArray) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	return stream


func _tone(freq: float, duration: float, volume: float) -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * duration)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in count:
		var t := float(i) / float(SAMPLE_RATE)
		var progress := float(i) / float(maxi(count, 1))
		var env := minf(progress * 20.0, 1.0) * (1.0 - progress)
		var sample := (sin(TAU * freq * t) + 0.25 * sin(TAU * freq * 2.0 * t)) * volume * env
		bytes.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	return _wav_from_bytes(bytes)


func _sweep(from_freq: float, to_freq: float, duration: float, volume: float) -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * duration)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var phase := 0.0
	for i in count:
		var progress := float(i) / float(maxi(count, 1))
		var freq := lerpf(from_freq, to_freq, progress)
		phase += TAU * freq / float(SAMPLE_RATE)
		var sample := sin(phase) * volume * (1.0 - progress)
		bytes.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	return _wav_from_bytes(bytes)


func _melody(notes: Array, note_duration: float, volume: float) -> AudioStreamWAV:
	var note_count := int(SAMPLE_RATE * note_duration)
	var total := note_count * notes.size()
	var bytes := PackedByteArray()
	bytes.resize(total * 2)
	for n in notes.size():
		var freq: float = notes[n]
		for i in note_count:
			var t := float(i) / float(SAMPLE_RATE)
			var progress := float(i) / float(maxi(note_count, 1))
			var env := minf(progress * 18.0, 1.0) * (1.0 - progress)
			var sample := sin(TAU * freq * t) * volume * env
			bytes.encode_s16((n * note_count + i) * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	return _wav_from_bytes(bytes)


func _build_music() -> AudioStreamWAV:
	var notes := [
		523.25, 659.25, 783.99, 659.25,
		587.33, 698.46, 880.00, 698.46,
		523.25, 659.25, 783.99, 1046.50,
		880.00, 783.99, 659.25, 587.33
	]
	var note_duration := 0.42
	var note_count := int(SAMPLE_RATE * note_duration)
	var total := note_count * notes.size()
	var bytes := PackedByteArray()
	bytes.resize(total * 2)
	for n in notes.size():
		var freq: float = notes[n]
		for i in note_count:
			var t := float(i) / float(SAMPLE_RATE)
			var progress := float(i) / float(maxi(note_count, 1))
			var env := minf(progress * 20.0, 1.0) * (1.0 - progress)
			var sample := (sin(TAU * freq * t) * 0.55 + sin(TAU * freq * 0.5 * t) * 0.25) * 0.11 * env
			bytes.encode_s16((n * note_count + i) * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream := _wav_from_bytes(bytes)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = total
	return stream


func _build_chop() -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * 0.10)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var previous := 0.0
	for i in count:
		var progress := float(i) / float(maxi(count, 1))
		var t := float(i) / float(SAMPLE_RATE)
		var env := minf(progress * 40.0, 1.0) * pow(1.0 - progress, 2.2)
		var noise := randf_range(-1.0, 1.0)
		previous = lerpf(previous, noise, 0.55)
		var tone := sin(TAU * lerpf(185.0, 68.0, progress) * t)
		var sample := (previous * 0.45 + tone * 0.55) * 0.34 * env
		bytes.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	return _wav_from_bytes(bytes)


func _build_sizzle() -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * 0.55)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var previous := 0.0
	for i in count:
		var progress := float(i) / float(maxi(count, 1))
		var env := minf(progress * 8.0, 1.0) * (1.0 - progress)
		var noise := randf_range(-1.0, 1.0)
		previous = previous * 0.6 + noise * 0.4
		var sample := previous * 0.16 * env
		bytes.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	return _wav_from_bytes(bytes)


func _build_market_ambience() -> AudioStreamWAV:
	var duration := 4.0
	var count := int(SAMPLE_RATE * duration)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var previous := 0.0
	for i in count:
		var t := float(i) / float(SAMPLE_RATE)
		var noise := randf_range(-1.0, 1.0)
		previous = previous * 0.93 + noise * 0.07
		var gust := 0.65 + 0.35 * sin(TAU * 0.21 * t)
		var sample := previous * 0.05 * gust
		sample += _chirp(t, 1.15, 0.24, 2050.0, 2950.0, 0.055)
		sample += _chirp(t, 2.65, 0.19, 2400.0, 3300.0, 0.045)
		sample += _chirp(t, 3.35, 0.16, 1800.0, 2600.0, 0.035)
		bytes.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream := _wav_from_bytes(bytes)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = count
	return stream


func _chirp(t: float, start: float, length: float, from_freq: float, to_freq: float, volume: float) -> float:
	var local := t - start
	if local < 0.0 or local > length:
		return 0.0
	var progress := local / length
	var frequency := lerpf(from_freq, to_freq, progress) + sin(local * 70.0) * 140.0
	return sin(TAU * frequency * t) * volume * sin(progress * PI)
