## FirebaseManager.gd
## Singleton (Autoload) — Integración con Firebase Firestore via API REST.
##
## Implementa las operaciones necesarias para el ranking online:
##   - Enviar puntuación al ranking global (POST).
##   - Consultar el ranking global (GET con paginación).
##
## La comunicación se realiza mediante el nodo HTTPRequest de Godot,
## que es asíncrono y no bloquea el hilo principal del juego.
##
## Configuración requerida:
##   Sustituir PROJECT_ID y API_KEY con los valores del proyecto Firebase.
##
## Estructura del documento Firestore (colección "rankings"):
##   {
##     "player_name": "Alejandro",
##     "score":       21,
##     "wins":        5,
##     "timestamp":   "2026-06-16T10:00:00"
##   }
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Programación de Servicios y Procesos (DAM)
extends Node


# ══════════════════════════════════════════════════════════════════
# CONSTANTES — Configuración Firebase
# ══════════════════════════════════════════════════════════════════

## ID del proyecto Firebase. Sustituir por el valor real.
const PROJECT_ID:         String = "YOUR_PROJECT_ID"

## Clave de API web de Firebase. Sustituir por el valor real.
const API_KEY:            String = "YOUR_FIREBASE_API_KEY"

## URL base de la API REST de Firestore.
const FIRESTORE_BASE_URL: String = (
	"https://firestore.googleapis.com/v1/projects/%s/databases/(default)/documents"
	% PROJECT_ID
)

## Nombre de la colección del ranking en Firestore.
const RANKING_COLLECTION: String = "/rankings"

## Número máximo de entradas del ranking a recuperar.
const RANKING_PAGE_SIZE:  int    = 20


# ══════════════════════════════════════════════════════════════════
# SEÑALES
# ══════════════════════════════════════════════════════════════════

## Emitida cuando el ranking se ha cargado correctamente.
## [param entries] Array de Dictionaries {player_name, score, timestamp}.
signal ranking_loaded(entries: Array)

## Emitida cuando una puntuación se ha enviado.
## [param success] true si el envío fue exitoso.
signal score_submitted(success: bool)

## Emitida cuando ocurre un error de red.
signal network_error(message: String)


# ══════════════════════════════════════════════════════════════════
# ESTADO INTERNO
# ══════════════════════════════════════════════════════════════════

var _http_request: HTTPRequest

## Tipo de operación en curso (para procesar la respuesta correctamente).
enum _RequestType { NONE, SUBMIT, LOAD }
var _pending_request: _RequestType = _RequestType.NONE


# ══════════════════════════════════════════════════════════════════
# GODOT CALLBACKS
# ══════════════════════════════════════════════════════════════════

func _ready() -> void:
	_http_request = HTTPRequest.new()
	add_child(_http_request)
	_http_request.request_completed.connect(_on_request_completed)


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA
# ══════════════════════════════════════════════════════════════════

## Envía una entrada al ranking global.
## [param player_name] Nombre del jugador.
## [param score]       Puntuación final de la partida.
## [param wins]        Número de partidas ganadas acumuladas.
func submit_score(player_name: String, score: int, wins: int = 0) -> void:
	if _pending_request != _RequestType.NONE:
		push_warning("FirebaseManager: Petición en curso. Reintenta más tarde.")
		return

	var url: String = "%s%s?key=%s" % [FIRESTORE_BASE_URL, RANKING_COLLECTION, API_KEY]

	var body: String = JSON.stringify({
		"fields": {
			"player_name": {"stringValue": player_name},
			"score":       {"integerValue": str(score)},
			"wins":        {"integerValue": str(wins)},
			"timestamp":   {"stringValue": Time.get_datetime_string_from_system()}
		}
	})

	var headers: PackedStringArray = PackedStringArray([
		"Content-Type: application/json"
	])

	var error: int = _http_request.request(url, headers, HTTPClient.METHOD_POST, body)
	if error != OK:
		network_error.emit("Error al iniciar petición HTTP: %d" % error)
		return

	_pending_request = _RequestType.SUBMIT


## Carga el ranking global desde Firestore.
## Los resultados se devuelven mediante la señal [signal ranking_loaded].
func load_ranking() -> void:
	if _pending_request != _RequestType.NONE:
		push_warning("FirebaseManager: Petición en curso. Reintenta más tarde.")
		return

	var url: String = (
		"%s%s?pageSize=%d&key=%s"
		% [FIRESTORE_BASE_URL, RANKING_COLLECTION, RANKING_PAGE_SIZE, API_KEY]
	)

	var headers: PackedStringArray = PackedStringArray([
		"Content-Type: application/json"
	])

	var error: int = _http_request.request(url, headers)
	if error != OK:
		network_error.emit("Error al iniciar petición HTTP: %d" % error)
		return

	_pending_request = _RequestType.LOAD


# ══════════════════════════════════════════════════════════════════
# CALLBACKS DE RED
# ══════════════════════════════════════════════════════════════════

func _on_request_completed(
		result:        int,
		response_code: int,
		_headers:      PackedStringArray,
		body:          PackedByteArray
) -> void:
	var current_op: _RequestType = _pending_request
	_pending_request = _RequestType.NONE

	# Comprobar errores de red
	if result != HTTPRequest.RESULT_SUCCESS:
		var msg: String = "Error de red (result=%d)." % result
		push_error("FirebaseManager: " + msg)
		network_error.emit(msg)
		if current_op == _RequestType.SUBMIT:
			score_submitted.emit(false)
		return

	# Comprobar código HTTP
	if response_code < 200 or response_code >= 300:
		var msg: String = "Error HTTP %d." % response_code
		push_error("FirebaseManager: " + msg)
		network_error.emit(msg)
		if current_op == _RequestType.SUBMIT:
			score_submitted.emit(false)
		return

	# Parsear JSON
	var json_text: String  = body.get_string_from_utf8()
	var parsed:    Variant = JSON.parse_string(json_text)
	if parsed == null:
		network_error.emit("Error al parsear respuesta JSON.")
		return

	# Procesar según tipo de operación
	match current_op:
		_RequestType.SUBMIT:
			score_submitted.emit(true)
		_RequestType.LOAD:
			var entries: Array = _parse_ranking_response(parsed)
			ranking_loaded.emit(entries)


## Convierte la respuesta de Firestore en una lista de entradas del ranking.
func _parse_ranking_response(parsed: Variant) -> Array:
	var entries: Array = []
	if not (parsed is Dictionary) or not parsed.has("documents"):
		return entries

	for doc: Variant in parsed["documents"]:
		if not (doc is Dictionary) or not doc.has("fields"):
			continue
		var fields: Dictionary = doc["fields"]
		entries.append({
			"player_name": _field_value(fields, "player_name", "?"),
			"score":       int(_field_value(fields, "score", "0")),
			"wins":        int(_field_value(fields, "wins", "0")),
			"timestamp":   _field_value(fields, "timestamp", "")
		})

	# Ordenar por puntuación descendente
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a["score"] > b["score"]
	)
	return entries


## Extrae el valor de un campo Firestore de forma segura.
func _field_value(fields: Dictionary, key: String, default: String) -> String:
	if not fields.has(key):
		return default
	var field: Dictionary = fields[key]
	if field.has("stringValue"):
		return field["stringValue"]
	if field.has("integerValue"):
		return field["integerValue"]
	return default
