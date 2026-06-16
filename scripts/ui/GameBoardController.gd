## GameBoardController.gd
## Controlador principal del tablero de juego.
##
## Actúa como capa de presentación (View) en el patrón MVC:
##   - Escucha las señales del GameManager (Model/Controller).
##   - Crea, mueve y destruye los nodos CardVisualController según el estado.
##   - Enruta el input del jugador humano hacia GameManager.
##
## Posiciones del tablero (resolución base 1280×720):
##   Jugador 0 (humano):  parte inferior central  → y ≈ 620
##   Jugador 1 (IA dcha): lateral derecho         → x ≈ 1180
##   Jugador 2 (IA top):  parte superior central  → y ≈  90
##   Jugador 3 (IA izq.): lateral izquierdo       → x ≈  100
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Desarrollo de Interfaces / Programación Multimedia (DAM)
extends Node2D


# ══════════════════════════════════════════════════════════════════
# CONSTANTES — Layout del tablero
# ══════════════════════════════════════════════════════════════════

## Posiciones base de la mano de cada jugador.
const HAND_POSITIONS: Array[Vector2] = [
	Vector2(640, 630),   ## Jugador 0 — Humano (abajo)
	Vector2(1180, 360),  ## Jugador 1 — IA derecha
	Vector2(640,  80),   ## Jugador 2 — IA arriba (compañero)
	Vector2(100,  360)   ## Jugador 3 — IA izquierda
]

## Posiciones en el tapete donde cada jugador pone su carta de baza.
const TRICK_POSITIONS: Array[Vector2] = [
	Vector2(640, 430),   ## Carta del jugador 0
	Vector2(760, 340),   ## Carta del jugador 1
	Vector2(640, 260),   ## Carta del jugador 2
	Vector2(520, 340)    ## Carta del jugador 3
]

## Separación horizontal entre cartas de una mano.
const CARD_SPACING:    float  = 80.0

## Escala de las cartas en la mano (ajustar según tamaño de los PNG).
const CARD_SCALE_HAND: Vector2 = Vector2(0.7, 0.7)

## Escala de la carta jugada en el tapete.
const CARD_SCALE_PLAY: Vector2 = Vector2(0.8, 0.8)

## Ruta a la escena de la carta visual.
const CARD_VISUAL_SCENE: String = "res://scenes/game/CardVisual.tscn"


# ══════════════════════════════════════════════════════════════════
# NODOS HIJOS (asignar en el editor o crear dinámicamente)
# ══════════════════════════════════════════════════════════════════

@onready var trick_area:    Node2D          = $TrickArea
@onready var hud:           CanvasLayer     = $HUD
@onready var betting_panel: Control         = $HUD/BettingPanel
@onready var anim_player:   AnimationPlayer = $AnimationPlayer


# ══════════════════════════════════════════════════════════════════
# ESTADO INTERNO
# ══════════════════════════════════════════════════════════════════

## Precargar la escena de carta para instanciarla de forma eficiente.
var _card_scene: PackedScene

## Nodos visuales de carta organizados por jugador.
## Clave: player_index → Array[CardVisualController]
var _hand_visuals: Dictionary = {}

## Nodos visuales de las cartas en el tapete (baza actual).
## Clave: player_index → CardVisualController
var _trick_visuals: Dictionary = {}

## Cartas actualmente resaltadas como jugables.
var _highlighted_cards: Array[CardVisualController] = []


# ══════════════════════════════════════════════════════════════════
# GODOT CALLBACKS
# ══════════════════════════════════════════════════════════════════

func _ready() -> void:
	_card_scene = load(CARD_VISUAL_SCENE)
	_connect_game_manager_signals()
	# Arrancar la partida DESPUÉS de conectar las señales para no perder ningún evento
	var target: int = DataManager.get_config("game_target", 21)
	GameManager.start_new_game(target)


# ══════════════════════════════════════════════════════════════════
# CONEXIÓN DE SEÑALES
# ══════════════════════════════════════════════════════════════════

func _connect_game_manager_signals() -> void:
	GameManager.hand_started.connect(_on_hand_started)
	GameManager.betting_phase_started.connect(_on_betting_phase_started)
	GameManager.betting_phase_ended.connect(_on_betting_phase_ended)
	GameManager.player_turn_started.connect(_on_player_turn_started)
	GameManager.card_played.connect(_on_card_played)
	GameManager.trick_completed.connect(_on_trick_completed)
	GameManager.hand_scored.connect(_on_hand_scored)
	GameManager.game_over.connect(_on_game_over)
	GameManager.singing_performed.connect(_on_singing_performed)


# ══════════════════════════════════════════════════════════════════
# HANDLERS DE SEÑALES DE GameManager
# ══════════════════════════════════════════════════════════════════

## Se ha repartido la mano: crear los nodos visuales de todas las cartas.
func _on_hand_started(trump_card: Card, _dealer_index: int) -> void:
	_clear_board()
	_spawn_all_hands()


## La ronda de apuestas ha empezado: mostrar el panel si es turno del humano.
func _on_betting_phase_started(player_index: int, available_bets: Array) -> void:
	if player_index == GameManager.HUMAN_INDEX:
		if betting_panel:
			betting_panel.show_bets(available_bets)


## La ronda de apuestas ha terminado: ocultar el panel.
func _on_betting_phase_ended(_final_bet: BettingSystem.BetType, _betting_player: int) -> void:
	if betting_panel:
		betting_panel.hide()


## Es el turno de un jugador: resaltar sus cartas válidas (solo para el humano).
func _on_player_turn_started(player_index: int, legal_cards: Array[Card]) -> void:
	_clear_highlights()
	if player_index != GameManager.HUMAN_INDEX:
		return
	# Resaltar solo las cartas legales del jugador humano
	var visuals: Array = _hand_visuals.get(player_index, [])
	for cv: CardVisualController in visuals:
		var is_legal: bool = legal_cards.has(cv.card_data)
		cv.set_highlighted(is_legal)
		cv.set_locked(not is_legal)
		if is_legal:
			_highlighted_cards.append(cv)


## Un jugador ha jugado una carta: moverla al tapete.
func _on_card_played(player_index: int, card: Card) -> void:
	var cv: CardVisualController = _find_card_visual(player_index, card)
	if not cv:
		return

	# Retirar de la mano y añadir al tapete
	_hand_visuals[player_index].erase(cv)
	_trick_visuals[player_index] = cv
	_reorder_hand(player_index)

	# Animar hacia la posición del tapete
	cv.is_face_down = false
	cv.scale        = CARD_SCALE_PLAY
	cv.animate_to(TRICK_POSITIONS[player_index], 0.35)


## La baza se ha completado: limpiar tapete con animación (sin await).
func _on_trick_completed(winner_index: int, _trick: Trick) -> void:
	_clear_highlights()
	_clear_trick_area(winner_index)


## La mano ha sido puntuada: actualizar el HUD.
func _on_hand_scored(team_a_gain: int, team_b_gain: int, team_a_total: int, team_b_total: int) -> void:
	if hud:
		hud.update_scores(team_a_total, team_b_total)
		hud.show_hand_result(team_a_gain, team_b_gain)


## Un jugador ha cantado: mostrar indicador de cántico en pantalla.
func _on_singing_performed(
		player_index: int,
		suit:         Card.Suit,
		singing_type: SingingSystem.SingingType
) -> void:
	var label: String = SingingSystem.get_singing_label(singing_type, suit)
	_show_singing_popup(player_index, label)


## La partida ha terminado: ir a la pantalla de resultados.
func _on_game_over(_winning_team: int, _final_scores: Array[int]) -> void:
	_clear_board()
	get_tree().change_scene_to_file("res://scenes/ui/ResultsScreen.tscn")


# ══════════════════════════════════════════════════════════════════
# GESTIÓN DE NODOS VISUALES
# ══════════════════════════════════════════════════════════════════

## Instancia todos los nodos visuales de cartas para los 4 jugadores.
func _spawn_all_hands() -> void:
	_hand_visuals.clear()
	for player_idx: int in range(GameManager.NUM_PLAYERS):
		_hand_visuals[player_idx] = []
		var player_hand: Hand = GameManager.hands[player_idx]
		var is_ai:        bool = player_idx != GameManager.HUMAN_INDEX

		for card: Card in player_hand.cards:
			var cv: CardVisualController = _spawn_card(card, player_idx, is_ai)
			_hand_visuals[player_idx].append(cv)

		_reorder_hand(player_idx)


## Crea un nodo visual de carta y lo añade al tablero.
func _spawn_card(card: Card, player_index: int, face_down: bool) -> CardVisualController:
	var cv: CardVisualController = _card_scene.instantiate() as CardVisualController
	cv.scale = CARD_SCALE_HAND
	cv.card_clicked.connect(_on_card_clicked)
	add_child(cv)      ## ← Primero al árbol (resuelve @onready)
	cv.setup(card, face_down)  ## ← Después setup (ya puede acceder a $Sprite2D, etc.)
	return cv


## Reordena visualmente las cartas de la mano de un jugador en abanico horizontal.
func _reorder_hand(player_index: int) -> void:
	var visuals: Array = _hand_visuals.get(player_index, [])
	var count:   int   = visuals.size()
	if count == 0:
		return

	var base_pos: Vector2  = HAND_POSITIONS[player_index]
	var total_w:  float    = CARD_SPACING * (count - 1)
	var start_x:  float    = base_pos.x - total_w / 2.0

	for i: int in range(count):
		var cv:  CardVisualController = visuals[i]
		var pos: Vector2 = Vector2(start_x + i * CARD_SPACING, base_pos.y)
		cv.animate_to(pos, 0.2)


## Encuentra el CardVisualController de una carta concreta en la mano de un jugador.
func _find_card_visual(player_index: int, card: Card) -> CardVisualController:
	var visuals: Array = _hand_visuals.get(player_index, [])
	for cv: CardVisualController in visuals:
		if cv.card_data == card:
			return cv
	return null


## Limpia el tapete animando las cartas hacia el ganador (sin await).
## El diccionario se vacía inmediatamente para no bloquear la siguiente baza.
func _clear_trick_area(winner_index: int) -> void:
	var cards_to_clear: Array = _trick_visuals.values().duplicate()
	_trick_visuals.clear()  ## Liberar el dict YA para que nuevas cartas puedan entrar
	for cv: CardVisualController in cards_to_clear:
		if not is_instance_valid(cv):
			continue
		var tw := cv.create_tween()
		tw.tween_property(cv, "global_position", HAND_POSITIONS[winner_index], 0.45)
		tw.tween_property(cv, "modulate:a", 0.0, 0.15)
		tw.tween_callback(cv.queue_free)


## Elimina todos los nodos visuales del tablero.
func _clear_board() -> void:
	for player_idx: int in _hand_visuals.keys():
		for cv: CardVisualController in _hand_visuals[player_idx]:
			if is_instance_valid(cv):
				cv.queue_free()
	_hand_visuals.clear()
	for cv: CardVisualController in _trick_visuals.values():
		if is_instance_valid(cv):
			cv.queue_free()
	_trick_visuals.clear()


## Elimina el resaltado de todas las cartas.
func _clear_highlights() -> void:
	for cv: CardVisualController in _highlighted_cards:
		if is_instance_valid(cv):
			cv.set_highlighted(false)
			cv.set_locked(true)
	_highlighted_cards.clear()


## Muestra un popup de cántico sobre la posición del jugador.
func _show_singing_popup(player_index: int, label: String) -> void:
	# Crear Label temporal en pantalla
	var lbl := Label.new()
	lbl.text             = label
	lbl.position        = HAND_POSITIONS[player_index] + Vector2(-40, -60)
	lbl.add_theme_font_size_override("font_size", 28)
	add_child(lbl)
	var tween: Tween = create_tween()
	tween.tween_property(lbl, "position:y", lbl.position.y - 60, 1.5)
	tween.parallel().tween_property(lbl, "modulate:a", 0.0, 1.5)
	tween.tween_callback(lbl.queue_free)


# ══════════════════════════════════════════════════════════════════
# INPUT DEL JUGADOR HUMANO
# ══════════════════════════════════════════════════════════════════

## El jugador humano ha clicado/tocado una carta.
func _on_card_clicked(card: Card, _cv: CardVisualController) -> void:
	GameManager.human_play_card(card)
