## AudioManager.gd
## Singleton (Autoload) — Gestión centralizada de audio.
##
## Responsabilidades:
##   - Reproducir efectos de sonido (SFX) por clave.
##   - Gestionar la música de fondo con fade in/out.
##   - Controlar los volúmenes de SFX y música de forma independiente.
##   - Cargar configuración de volumen desde DataManager.
##
## Buses de audio requeridos en el proyecto Godot:
##   - "Master" (por defecto)
##   - "SFX"   (crear en AudioServer)
##   - "Music" (crear en AudioServer)
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Programación Multimedia (DAM)
extends Node


# ══════════════════════════════════════════════════════════════════
# CONSTANTES — Claves de efectos de sonido
# ══════════════════════════════════════════════════════════════════

const SFX_CARD_PLAY:    String = "card_play"
const SFX_CARD_DEAL:    String = "card_deal"
const SFX_TRICK_WIN:    String = "trick_win"
const SFX_BET_PLACED:   String = "bet_placed"
const SFX_SING:         String = "sing"
const SFX_GAME_WIN:     String = "game_win"
const SFX_GAME_LOSE:    String = "game_lose"
const SFX_UI_CLICK:     String = "ui_click"

## Ruta base de los archivos de audio SFX.
const SFX_BASE_PATH:    String = "res://assets/audio/sfx/"

## Ruta de la música de fondo principal.
const MUSIC_MAIN_PATH:  String = "res://assets/audio/music/main_theme.ogg"

## Duración del fade de música en segundos.
const MUSIC_FADE_TIME:  float  = 1.0


# ══════════════════════════════════════════════════════════════════
# NODOS DE AUDIO
# ══════════════════════════════════════════════════════════════════

var _sfx_players:   Array[AudioStreamPlayer] = []
var _music_player:  AudioStreamPlayer
var _sfx_pool_size: int = 8  ## Pool de reproductores para SFX simultáneos

## Caché de streams de audio ya cargados.
var _sfx_cache: Dictionary = {}


# ══════════════════════════════════════════════════════════════════
# PROPIEDADES DE VOLUMEN
# ══════════════════════════════════════════════════════════════════

var sfx_volume: float = 1.0:
	set(value):
		sfx_volume = clampf(value, 0.0, 1.0)
		_update_bus_volume("SFX", sfx_volume)

var music_volume: float = 0.7:
	set(value):
		music_volume = clampf(value, 0.0, 1.0)
		_update_bus_volume("Music", music_volume)

var sfx_enabled:   bool = true
var music_enabled: bool = true


# ══════════════════════════════════════════════════════════════════
# GODOT CALLBACKS
# ══════════════════════════════════════════════════════════════════

func _ready() -> void:
	_setup_players()
	_preload_sfx()


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA
# ══════════════════════════════════════════════════════════════════

## Reproduce un efecto de sonido por su clave.
## Usa un pool de reproductores para permitir SFX simultáneos.
func play_sfx(key: String) -> void:
	if not sfx_enabled:
		return
	if not _sfx_cache.has(key):
		push_warning("AudioManager.play_sfx: Clave SFX desconocida '%s'." % key)
		return
	var player: AudioStreamPlayer = _get_free_sfx_player()
	if player:
		player.stream = _sfx_cache[key]
		player.play()


## Inicia la reproducción de música de fondo con fade in.
func play_music(path: String = MUSIC_MAIN_PATH) -> void:
	if not music_enabled:
		return
	if not ResourceLoader.exists(path):
		push_warning("AudioManager.play_music: No se encontró '%s'." % path)
		return
	_music_player.stream = load(path)
	_music_player.volume_db = -80.0
	_music_player.play()
	_fade_music_to(linear_to_db(music_volume))


## Detiene la música con fade out.
func stop_music() -> void:
	_fade_music_to(-80.0, true)


## Aplica la configuración de volumen desde el DataManager.
func apply_config(sfx_vol: float, music_vol: float) -> void:
	sfx_volume   = sfx_vol
	music_volume = music_vol


# ══════════════════════════════════════════════════════════════════
# MÉTODOS PRIVADOS
# ══════════════════════════════════════════════════════════════════

func _setup_players() -> void:
	# Pool de reproductores SFX
	for _i: int in range(_sfx_pool_size):
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		_sfx_players.append(player)

	# Reproductor de música
	_music_player      = AudioStreamPlayer.new()
	_music_player.bus  = "Music"
	add_child(_music_player)


func _preload_sfx() -> void:
	var sfx_files: Dictionary = {
		SFX_CARD_PLAY:  "card_play.ogg",
		SFX_CARD_DEAL:  "card_deal.ogg",
		SFX_TRICK_WIN:  "trick_win.ogg",
		SFX_BET_PLACED: "bet_placed.ogg",
		SFX_SING:       "sing.ogg",
		SFX_GAME_WIN:   "game_win.ogg",
		SFX_GAME_LOSE:  "game_lose.ogg",
		SFX_UI_CLICK:   "ui_click.ogg"
	}
	for key: String in sfx_files:
		var path: String = SFX_BASE_PATH + sfx_files[key]
		if ResourceLoader.exists(path):
			_sfx_cache[key] = load(path)


func _get_free_sfx_player() -> AudioStreamPlayer:
	for player: AudioStreamPlayer in _sfx_players:
		if not player.playing:
			return player
	return _sfx_players[0]  ## Reutilizar el primero si todos están ocupados


func _update_bus_volume(bus_name: String, linear_vol: float) -> void:
	var bus_idx: int = AudioServer.get_bus_index(bus_name)
	if bus_idx >= 0:
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(linear_vol))


func _fade_music_to(target_db: float, stop_after: bool = false) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_music_player, "volume_db", target_db, MUSIC_FADE_TIME)
	if stop_after:
		tween.tween_callback(_music_player.stop)
