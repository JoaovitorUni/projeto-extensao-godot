extends Node

const BACKGROUND_MUSIC_PATH: String = "res://assets/sounds/background.mp3"
const CURRENCY_COLLECT_SFX: AudioStream = preload("res://assets/sounds/currency-collect.wav")
const SHOOT_SFX: AudioStream = preload("res://assets/sounds/fire-shooter-tower.wav")
const ENEMY_HIT_SFX: AudioStream = preload("res://assets/sounds/enemy-hit.wav")
const DEFAULT_MUSIC_VOLUME_DB: float = 0.0
const DEFAULT_SFX_VOLUME_DB: float = 0.0

const CURRENCY_COLLECT_VOLUME_DB: float = -2.0
const SHOOT_VOLUME_DB: float = 0.0
const ENEMY_HIT_VOLUME_DB: float = 2.0

var _music_player: AudioStreamPlayer
var _sfx_volume_db: float = DEFAULT_SFX_VOLUME_DB


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_music_player()
	GameEvents.currency_collected.connect(_on_currency_collected)
	GameEvents.projectile_launched.connect(_on_projectile_launched)
	GameEvents.enemy_hit.connect(_on_enemy_hit)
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


func set_sfx_volume_db(volume_db: float) -> void:
	_sfx_volume_db = volume_db


func play_sfx(stream: AudioStream, volume_offset_db: float = 0.0) -> void:
	assert(stream != null, "AudioManager: Stream de SFX inválido.")
	var sfx_player := AudioStreamPlayer.new()
	sfx_player.stream = stream
	sfx_player.volume_db = _sfx_volume_db + volume_offset_db
	sfx_player.finished.connect(sfx_player.queue_free)
	add_child(sfx_player)
	sfx_player.play()


func _on_currency_collected(_value: int) -> void:
	play_sfx(CURRENCY_COLLECT_SFX, CURRENCY_COLLECT_VOLUME_DB)


func _on_projectile_launched() -> void:
	play_sfx(SHOOT_SFX, SHOOT_VOLUME_DB)


func _on_enemy_hit() -> void:
	play_sfx(ENEMY_HIT_SFX, ENEMY_HIT_VOLUME_DB)


func _on_music_finished() -> void:
	if _music_player and _music_player.stream:
		_music_player.play()
