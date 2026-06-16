## BettingPanelController.gd
## Controlador del panel de apuestas.
##
## Responsabilidades:
##   - Mostrar u ocultar el panel según el turno.
##   - Activar/desactivar botones de apuesta según disponibilidad.
##   - Enviar la apuesta elegida al GameManager.
##
## Estructura de nodos hijos esperada en la escena BettingPanel.tscn:
##   BettingPanel (Control)
##   ├── Background (Panel)
##   ├── TitleLabel (Label)          → "¿Qué apuesta?"
##   ├── BtnPaso    (Button)
##   ├── BtnSolo    (Button)
##   ├── BtnCuatrola (Button)
##   └── BtnQuintola (Button)
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Desarrollo de Interfaces (DAM)
extends Control


# ══════════════════════════════════════════════════════════════════
# CONSTANTES
# ══════════════════════════════════════════════════════════════════

## Colores de cada tipo de apuesta para feedback visual.
const BET_COLORS: Dictionary = {
	BettingSystem.BetType.PASO:     Color(0.6, 0.6, 0.6),
	BettingSystem.BetType.SOLO:     Color(0.2, 0.7, 0.3),
	BettingSystem.BetType.CUATROLA: Color(0.9, 0.6, 0.1),
	BettingSystem.BetType.QUINTOLA: Color(0.85, 0.15, 0.15)
}

## Textos descriptivos de cada apuesta (mostrados en tooltip o subtítulo).
const BET_DESCRIPTIONS: Dictionary = {
	BettingSystem.BetType.PASO:     "Pasar el turno",
	BettingSystem.BetType.SOLO:     "Ganar la mano → +2 pts",
	BettingSystem.BetType.CUATROLA: "Ganar 4 bazas → +4 pts",
	BettingSystem.BetType.QUINTOLA: "Ganar las 5 bazas → +5 pts"
}


# ══════════════════════════════════════════════════════════════════
# NODOS HIJOS
# ══════════════════════════════════════════════════════════════════

@onready var btn_paso:     Button = $Background/BtnPaso
@onready var btn_solo:     Button = $Background/BtnSolo
@onready var btn_cuatrola: Button = $Background/BtnCuatrola
@onready var btn_quintola: Button = $Background/BtnQuintola
@onready var title_label:  Label  = $Background/TitleLabel


# ══════════════════════════════════════════════════════════════════
# GODOT CALLBACKS
# ══════════════════════════════════════════════════════════════════

func _ready() -> void:
	_connect_buttons()
	hide()


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA
# ══════════════════════════════════════════════════════════════════

## Muestra el panel y activa solo las apuestas disponibles.
## [param available_bets] Lista de BetType disponibles para el jugador.
func show_bets(available_bets: Array) -> void:
	title_label.text = "¿Qué apuesta realizas?"

	_configure_button(btn_paso,     BettingSystem.BetType.PASO,     available_bets)
	_configure_button(btn_solo,     BettingSystem.BetType.SOLO,     available_bets)
	_configure_button(btn_cuatrola, BettingSystem.BetType.CUATROLA, available_bets)
	_configure_button(btn_quintola, BettingSystem.BetType.QUINTOLA, available_bets)

	show()
	# Animación de entrada
	modulate.a = 0.0
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.25)


# ══════════════════════════════════════════════════════════════════
# MÉTODOS PRIVADOS
# ══════════════════════════════════════════════════════════════════

func _connect_buttons() -> void:
	btn_paso.pressed.connect(_on_bet_pressed.bind(BettingSystem.BetType.PASO))
	btn_solo.pressed.connect(_on_bet_pressed.bind(BettingSystem.BetType.SOLO))
	btn_cuatrola.pressed.connect(_on_bet_pressed.bind(BettingSystem.BetType.CUATROLA))
	btn_quintola.pressed.connect(_on_bet_pressed.bind(BettingSystem.BetType.QUINTOLA))


## Configura un botón de apuesta: activo/inactivo + color según disponibilidad.
func _configure_button(
		btn:            Button,
		bet_type:       BettingSystem.BetType,
		available_bets: Array
) -> void:
	var is_available: bool = bet_type in available_bets
	btn.disabled         = not is_available
	btn.tooltip_text     = BET_DESCRIPTIONS[bet_type]

	# Feedback visual: color diferenciado por tipo y disponibilidad
	var color: Color = BET_COLORS[bet_type]
	if not is_available:
		color = color.darkened(0.5)
	btn.modulate = color


## El jugador ha pulsado un botón de apuesta.
func _on_bet_pressed(bet_type: BettingSystem.BetType) -> void:
	GameManager.human_place_bet(bet_type)
	# Animación de salida
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.tween_callback(hide)
