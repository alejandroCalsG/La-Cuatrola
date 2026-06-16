## HUDController.gd
## Controlador del HUD (Heads-Up Display) durante la partida.
##
## Muestra en pantalla:
##   - Puntuaciones de ambos equipos.
##   - Palo de triunfo de la mano actual.
##   - Apuesta activa (si hay).
##   - Número de bazas ganadas por cada equipo.
##   - Panel de resultado de mano (al finalizar cada mano).
##   - Botón de cántico para el jugador humano (cuando disponible).
##
## Estructura de nodos hijos esperada:
##   HUD (CanvasLayer)
##   ├── ScorePanel (Panel)
##   │   ├── TeamAScore (Label)   → "Equipo A: 0"
##   │   └── TeamBScore (Label)   → "Equipo B: 0"
##   ├── TrumpPanel (Panel)
##   │   ├── TrumpLabel (Label)   → "Triunfo:"
##   │   └── TrumpSuitIcon (TextureRect)
##   ├── BetLabel (Label)         → "Apuesta: Cuatrola"
##   ├── TricksLabel (Label)      → "Bazas: A=2 B=1"
##   ├── HandResultPanel (Panel)  → Visible al fin de mano
##   │   ├── ResultLabel (Label)
##   │   └── ContinueBtn (Button)
##   └── SingBtn (Button)         → Botón para cantar
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Desarrollo de Interfaces (DAM)
extends CanvasLayer


# ══════════════════════════════════════════════════════════════════
# NODOS HIJOS
# ══════════════════════════════════════════════════════════════════

@onready var team_a_score_label:  Label       = $ScorePanel/TeamAScore
@onready var team_b_score_label:  Label       = $ScorePanel/TeamBScore
@onready var trump_suit_icon:     TextureRect = $TrumpPanel/TrumpSuitIcon
@onready var trump_label:         Label       = $TrumpPanel/TrumpLabel
@onready var bet_label:           Label       = $BetLabel
@onready var tricks_label:        Label       = $TricksLabel
@onready var hand_result_panel:   Panel       = $HandResultPanel
@onready var result_label:        Label       = $HandResultPanel/ResultLabel
@onready var continue_btn:        Button      = $HandResultPanel/ContinueBtn
@onready var sing_btn:            Button      = $SingBtn


# ══════════════════════════════════════════════════════════════════
# CONSTANTES
# ══════════════════════════════════════════════════════════════════

## Colores de cada palo para el indicador de triunfo.
const SUIT_COLORS: Dictionary = {
	Card.Suit.OROS:    Color(0.96, 0.82, 0.12, 1.0),  ## Dorado
	Card.Suit.COPAS:   Color(0.85, 0.20, 0.20, 1.0),  ## Rojo
	Card.Suit.ESPADAS: Color(0.35, 0.60, 0.95, 1.0),  ## Azul
	Card.Suit.BASTOS:  Color(0.30, 0.75, 0.35, 1.0),  ## Verde
}
const TEAM_A_COLOR:    Color  = Color(0.2, 0.6, 1.0)   ## Azul
const TEAM_B_COLOR:    Color  = Color(1.0, 0.35, 0.25)  ## Rojo

## Nombres de los tipos de apuesta para mostrar en UI.
const BET_LABELS: Dictionary = {
	BettingSystem.BetType.NONE:     "",
	BettingSystem.BetType.PASO:     "",
	BettingSystem.BetType.SOLO:     "Solo",
	BettingSystem.BetType.CUATROLA: "Cuatrola",
	BettingSystem.BetType.QUINTOLA: "Quintola"
}


# ══════════════════════════════════════════════════════════════════
# ESTADO INTERNO
# ══════════════════════════════════════════════════════════════════

## Cánticos disponibles para el jugador humano en la mano actual.
var _available_singings: Dictionary = {}


# ══════════════════════════════════════════════════════════════════
# GODOT CALLBACKS
# ══════════════════════════════════════════════════════════════════

func _ready() -> void:
	_connect_signals()
	hand_result_panel.hide()
	sing_btn.hide()
	_reset_display()


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA
# ══════════════════════════════════════════════════════════════════

## Actualiza los marcadores de puntuación en el HUD.
func update_scores(team_a: int, team_b: int) -> void:
	team_a_score_label.text = "Tú: %d" % team_a
	team_b_score_label.text = "Rival: %d" % team_b
	_flash_label(team_a_score_label if team_a > 0 else team_b_score_label)


## Actualiza el contador de bazas de la mano actual.
func update_tricks(team_a_tricks: int, team_b_tricks: int) -> void:
	tricks_label.text = "Bazas  Tú: %d  |  Rival: %d" % [team_a_tricks, team_b_tricks]


## Muestra el panel de resultado al terminar una mano.
func show_hand_result(team_a_gain: int, team_b_gain: int) -> void:
	if team_a_gain > 0:
		result_label.text = "¡Habéis ganado la mano! +%d pto%s" % [
			team_a_gain, "s" if team_a_gain > 1 else ""
		]
		result_label.modulate = TEAM_A_COLOR
	elif team_b_gain > 0:
		result_label.text = "El rival ganó la mano. +%d pto%s" % [
			team_b_gain, "s" if team_b_gain > 1 else ""
		]
		result_label.modulate = TEAM_B_COLOR
	else:
		result_label.text    = "Mano empatada."
		result_label.modulate = Color.WHITE

	hand_result_panel.show()
	_animate_panel_in(hand_result_panel)


## Muestra el botón de cántico cuando el humano tiene uno disponible.
func show_sing_button(available: Dictionary) -> void:
	_available_singings = available
	if available.is_empty():
		sing_btn.hide()
		return
	# Mostrar el cántico más valioso primero (40 antes que 20)
	var has_40: bool = false
	for suit: Card.Suit in available.keys():
		if available[suit] == SingingSystem.SingingType.CUARENTA:
			has_40 = true
	sing_btn.text = "¡Cantar %s!" % ("40" if has_40 else "20")
	sing_btn.show()


## Oculta el botón de cántico.
func hide_sing_button() -> void:
	sing_btn.hide()
	_available_singings.clear()


# ══════════════════════════════════════════════════════════════════
# MÉTODOS PRIVADOS
# ══════════════════════════════════════════════════════════════════

func _connect_signals() -> void:
	GameManager.hand_started.connect(_on_hand_started)
	GameManager.bet_made.connect(_on_bet_made)
	GameManager.trick_completed.connect(_on_trick_completed)
	GameManager.hand_scored.connect(_on_hand_scored)
	continue_btn.pressed.connect(_on_continue_pressed)
	sing_btn.pressed.connect(_on_sing_pressed)


func _on_hand_started(trump_card: Card, _dealer: int) -> void:
	_reset_display()
	_show_trump(trump_card)
	# Detectar cánticos disponibles para el jugador humano
	var hand: Hand = GameManager.hands[GameManager.HUMAN_INDEX]
	_available_singings = SingingSystem.detect_available_singings(hand, trump_card.suit)


func _on_bet_made(_player: int, _bet: BettingSystem.BetType) -> void:
	var active_bet: BettingSystem.BetType = GameManager.betting.current_bet
	bet_label.text = BET_LABELS.get(active_bet, "")
	bet_label.visible = GameManager.betting.has_active_bet()


func _on_trick_completed(winner: int, _trick: Trick) -> void:
	update_tricks(GameManager.tricks_won[0], GameManager.tricks_won[1])
	# Si el jugador humano ganó la baza y tiene cánticos → mostrar botón
	if winner == GameManager.HUMAN_INDEX and not _available_singings.is_empty():
		if not GameManager.betting.is_trick_based():
			show_sing_button(_available_singings)


func _on_hand_scored(a_gain: int, b_gain: int, a_total: int, b_total: int) -> void:
	update_scores(a_total, b_total)
	show_hand_result(a_gain, b_gain)


func _on_continue_pressed() -> void:
	hand_result_panel.hide()
	GameManager.proceed_to_next_hand()


func _on_sing_pressed() -> void:
	if _available_singings.is_empty():
		return
	# Cantar siempre el de mayor valor (40 > 20)
	var best_suit: Card.Suit   = _available_singings.keys()[0]
	var best_type: SingingSystem.SingingType = _available_singings[best_suit]
	for suit: Card.Suit in _available_singings.keys():
		if _available_singings[suit] > best_type:
			best_suit = suit
			best_type = _available_singings[suit]
	GameManager.human_sing(best_suit)
	_available_singings.erase(best_suit)
	if _available_singings.is_empty():
		hide_sing_button()
	else:
		show_sing_button(_available_singings)


## Muestra la carta de triunfo real y el nombre del palo con color.
func _show_trump(trump_card: Card) -> void:
	# Cargar la textura de la carta de triunfo
	var path: String = "res://assets/sprites/cards/%s.PNG" % trump_card.get_sprite_key()
	if ResourceLoader.exists(path):
		trump_suit_icon.texture = load(path)
	# Mostrar el nombre del palo con color
	var suit_name: String = Card.SUIT_NAMES[trump_card.suit]
	trump_label.text     = "Triunfo: %s" % suit_name
	trump_label.modulate = SUIT_COLORS[trump_card.suit]


func _reset_display() -> void:
	update_scores(GameManager.team_scores[0], GameManager.team_scores[1])
	update_tricks(0, 0)
	bet_label.text    = ""
	bet_label.visible = false
	hand_result_panel.hide()
	sing_btn.hide()


## Hace parpadear un Label brevemente para feedback visual.
func _flash_label(label: Label) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(label, "modulate:a", 0.2, 0.15)
	tween.tween_property(label, "modulate:a", 1.0, 0.15)


## Anima un panel con deslizamiento desde abajo.
func _animate_panel_in(panel: Control) -> void:
	var target_pos: Vector2 = panel.position
	panel.position = target_pos + Vector2(0, 40)
	panel.modulate.a = 0.0
	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(panel, "position", target_pos, 0.3).set_ease(Tween.EASE_OUT)
	tween.tween_property(panel, "modulate:a", 1.0, 0.3)
