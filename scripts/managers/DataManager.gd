## DataManager.gd
## Singleton (Autoload) — Persistencia local de datos del jugador.
##
## Gestiona dos capas de almacenamiento:
##   1. JSON (config.json):  Configuración del usuario (volumen, nombre, meta).
##   2. JSON (stats.json):   Estadísticas de juego del jugador local.
##   3. JSON (saves/):       Partidas guardadas (estado serializado).
##
## Todos los archivos se almacenan en user:// (carpeta AppData del usuario),
## que en Android equivale a almacenamiento interno de la app.
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Acceso a Datos (DAM)
extends Node


# ══════════════════════════════════════════════════════════════════
# CONSTANTES — Rutas de archivos
# ══════════════════════════════════════════════════════════════════

const CONFIG_FILE: String = "user://config.json"
const STATS_FILE:  String = "user://stats.json"
const SAVES_DIR:   String = "user://saves/"


# ══════════════════════════════════════════════════════════════════
# SEÑALES
# ══════════════════════════════════════════════════════════════════

signal config_loaded
signal stats_updated


# ══════════════════════════════════════════════════════════════════
# DATOS EN MEMORIA
# ══════════════════════════════════════════════════════════════════

## Configuración activa del usuario.
var config: Dictionary = {
	"player_name":   "Jugador",
	"sfx_volume":    1.0,
	"music_volume":  0.7,
	"game_target":   21,
	"fullscreen":    false
}

## Estadísticas acumuladas del jugador.
var stats: Dictionary = {
	"games_played":    0,
	"games_won":       0,
	"hands_played":    0,
	"tricks_won":      0,
	"cuatrolas_won":   0,
	"quintolas_won":   0,
	"singings_made":   0,
	"total_pts_won":   0
}


# ══════════════════════════════════════════════════════════════════
# GODOT CALLBACKS
# ══════════════════════════════════════════════════════════════════

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVES_DIR)
	load_config()
	load_stats()


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA — CONFIGURACIÓN
# ══════════════════════════════════════════════════════════════════

## Guarda la configuración actual en disco.
func save_config() -> void:
	_write_json(CONFIG_FILE, config)


## Carga la configuración desde disco (o usa valores por defecto).
func load_config() -> void:
	var loaded: Variant = _read_json(CONFIG_FILE)
	if loaded is Dictionary:
		config.merge(loaded, true)
	config_loaded.emit()


## Devuelve el valor de una clave de configuración.
func get_config(key: String, default: Variant = null) -> Variant:
	return config.get(key, default)


## Actualiza una clave de configuración y guarda en disco.
func set_config(key: String, value: Variant) -> void:
	config[key] = value
	save_config()


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA — ESTADÍSTICAS
# ══════════════════════════════════════════════════════════════════

## Guarda las estadísticas en disco.
func save_stats() -> void:
	_write_json(STATS_FILE, stats)


## Carga las estadísticas desde disco.
func load_stats() -> void:
	var loaded: Variant = _read_json(STATS_FILE)
	if loaded is Dictionary:
		stats.merge(loaded, true)


## Registra el resultado de una partida completa.
## [param won]        true si el jugador humano ganó.
## [param pts_won]    Puntos obtenidos en la partida por el equipo del jugador.
func record_game_result(won: bool, pts_won: int = 0) -> void:
	stats["games_played"] += 1
	if won:
		stats["games_won"] += 1
	stats["total_pts_won"] += pts_won
	save_stats()
	stats_updated.emit()


## Registra el resultado de una mano.
## [param tricks]     Bazas ganadas por el jugador humano en la mano.
func record_hand_result(tricks: int) -> void:
	stats["hands_played"] += 1
	stats["tricks_won"]   += tricks
	save_stats()


## Registra un cántico realizado por el jugador humano.
func record_singing() -> void:
	stats["singings_made"] += 1
	save_stats()


## Registra que el jugador humano ganó una apuesta de Cuatrola.
func record_cuatrola_win() -> void:
	stats["cuatrolas_won"] += 1
	save_stats()


## Registra que el jugador humano ganó una apuesta de Quintola.
func record_quintola_win() -> void:
	stats["quintolas_won"] += 1
	save_stats()


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA — PARTIDAS GUARDADAS
# ══════════════════════════════════════════════════════════════════

## Guarda el estado serializado de una partida en curso.
## [param slot]  Nombre del slot (ej: "slot_1").
## [param data]  Diccionario con el estado del juego a serializar.
func save_game(slot: String, data: Dictionary) -> bool:
	return _write_json(SAVES_DIR + slot + ".json", data)


## Carga una partida guardada por nombre de slot.
## [return] Diccionario con el estado, o null si no existe.
func load_game(slot: String) -> Variant:
	return _read_json(SAVES_DIR + slot + ".json")


## Devuelve la lista de slots de partidas guardadas disponibles.
func get_save_slots() -> Array[String]:
	var slots: Array[String] = []
	var dir := DirAccess.open(SAVES_DIR)
	if dir:
		dir.list_dir_begin()
		var filename: String = dir.get_next()
		while filename != "":
			if not dir.current_is_dir() and filename.ends_with(".json"):
				slots.append(filename.trim_suffix(".json"))
			filename = dir.get_next()
	return slots


## Elimina un slot de partida guardada.
func delete_save(slot: String) -> void:
	var path: String = SAVES_DIR + slot + ".json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


# ══════════════════════════════════════════════════════════════════
# MÉTODOS PRIVADOS — E/S
# ══════════════════════════════════════════════════════════════════

func _write_json(path: String, data: Dictionary) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not file:
		push_error("DataManager._write_json: No se pudo abrir '%s' para escritura." % path)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true


func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		push_error("DataManager._read_json: No se pudo abrir '%s' para lectura." % path)
		return null
	var text:   String  = file.get_as_text()
	var parsed: Variant = JSON.parse_string(text)
	file.close()
	return parsed
