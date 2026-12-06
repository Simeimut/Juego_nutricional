extends Node
## Música de los niveles (autoload "LevelMusic").
## - Suena en bucle y NO se reinicia al cambiar de un nivel a otro.
## - Llamar a LevelMusic.play() es seguro varias veces: si ya suena, no hace nada.

const MUSIC_PATH := "res://assets/audio/music_levels.mp3"
const VOLUME_DB := -10.0
const FADE_IN_TIME := 1.2
const FADE_OUT_TIME := 0.6

var _player: AudioStreamPlayer
var _tween: Tween


func _ready() -> void:
	# Sigue sonando aunque el juego esté en pausa.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player = AudioStreamPlayer.new()
	_player.name = "MusicPlayer"
	_player.bus = "Music" if AudioServer.get_bus_index("Music") != -1 else "Master"
	_player.volume_db = -80.0
	var stream := load(MUSIC_PATH) as AudioStreamMP3
	if stream == null:
		push_warning("LevelMusic: no se pudo cargar %s" % MUSIC_PATH)
		return
	stream.loop = true
	_player.stream = stream
	add_child(_player)


func play() -> void:
	if _player == null or _player.stream == null:
		return
	if _player.playing:
		return
	_player.volume_db = -80.0
	_player.play()
	_fade_to(VOLUME_DB, FADE_IN_TIME)


func stop() -> void:
	if _player == null or not _player.playing:
		return
	_fade_to(-80.0, FADE_OUT_TIME)
	await _tween.finished
	_player.stop()


func is_playing() -> bool:
	return _player != null and _player.playing


func _fade_to(target_db: float, time: float) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_player, "volume_db", target_db, time)