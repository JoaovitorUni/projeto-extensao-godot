extends Node

const BACKGROUND_MUSIC_PATH: String = "res://assets/sounds/background.mp3"
const DEFAULT_MUSIC_VOLUME_DB: float = -8.0

var _music_player: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_music_player()
	play_background_music()


func _setup_music_player() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "BackgroundMusicPlayer"
	_music_player.volume_db = DEFAULT_MUSIC_VOLUME_DB
	_music_player.finished.connect(_on_music_finished)
	add_child(_music_player)


func play_background_music(stream: AudioStream = null) -> void:
	var music_stream: AudioStream = stream if stream else load(BACKGROUND_MUSIC_PATH) as AudioStream
	assert(music_stream != null, "AudioManager: Não foi possível carregar a música de background em %s" % BACKGROUND_MUSIC_PATH)
	if music_stream is AudioStreamMP3 or music_stream is AudioStreamOggVorbis:
		music_stream.loop = true
	_music_player.stream = music_stream
	if not _music_player.playing:
		_music_player.play()


func stop_background_music() -> void:
	if _music_player:
		_music_player.stop()


func set_music_volume_db(volume_db: float) -> void:
	if _music_player:
		_music_player.volume_db = volume_db


func _on_music_finished() -> void:
	if _music_player and _music_player.stream:
		_music_player.play()
