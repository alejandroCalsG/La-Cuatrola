## CardVisualController.gd
## Controlador de la representación visual de una carta en el tablero.
##
## PUENTE entre la lógica de dominio (Card.gd) y el addon "Card Framework".
##
## Responsabilidades:
##   - Asociar un objeto Card lógico con su nodo visual.
##   - Cargar el sprite PNG correcto desde assets/sprites/cards/.
##   - Exponer señales que el GameBoardController escucha para registrar jugadas.
##   - Gestionar estados visuales: en mano, jugada, seleccionada, bloqueada.
##
## Convención de nombres de archivos PNG:
##   Format: "{palo}_{rango}.png"  (todo en minúsculas)
##   Ejemplos: "oros_as.png", "copas_tres.png", "espadas_rey.png"
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Desarrollo de Interfaces / Programación Multimedia (DAM)
class_name CardVisualController
extends Node2D


# ══════════════════════════════════════════════════════════════════
# SEÑALES
# ══════════════════════════════════════════════════════════════════

## Emitida cuando el jugador hace clic/toca esta carta.
signal card_clicked(card: Card, controller: Node)


# ══════════════════════════════════════════════════════════════════
# NODOS HIJOS (asignar en el editor)
# ══════════════════════════════════════════════════════════════════

@onready var sprite:        Sprite2D     = $Sprite2D
@onready var back_sprite:   Sprite2D     = $BackSprite2D
@onready var area:          Area2D       = $Area2D
@onready var highlight:     Sprite2D     = $Highlight
@onready var anim_player:   AnimationPlayer = $AnimationPlayer


# ══════════════════════════════════════════════════════════════════
# PROPIEDADES
# ══════════════════════════════════════════════════════════════════

## La carta lógica que representa este nodo visual.
var card_data: Card = null

## ¿La carta es interactuable por el jugador humano?
var is_interactable: bool = false:
	set(value):
		is_interactable = value
		_update_highlight()

## ¿La carta está mostrando el reverso (boca abajo)?
var is_face_down: bool = false:
	set(value):
		is_face_down = value
		sprite.visible      = not value
		back_sprite.visible = value

## ¿La carta está en estado hover (elevada)?
var _is_hovered: bool = false
## Posición de reposo antes del hover.
var _rest_position: Vector2 = Vector2.ZERO
## Escala base de la carta (fijada en setup, nunca cambia durante el hover).
var _base_scale: Vector2 = Vector2.ONE

## Ruta base de los sprites de cartas.
const CARDS_SPRITE_PATH: String = "res://assets/sprites/cards/"
## El reverso de la carta se llama parte_atras.PNG
const BACK_SPRITE_PATH:  String = "res://assets/sprites/cards/parte_atras.PNG"


# ══════════════════════════════════════════════════════════════════
# GODOT CALLBACKS
# ══════════════════════════════════════════════════════════════════

func _ready() -> void:
	area.input_event.connect(_on_area_input_event)
	area.mouse_entered.connect(_on_hover_enter)
	area.mouse_exited.connect(_on_hover_exit)
	highlight.visible = false


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA
# ══════════════════════════════════════════════════════════════════

## Inicializa el controlador con la carta lógica correspondiente.
## Carga automáticamente el sprite PNG según el nombre de la carta.
##
## [param card]      La carta de dominio a representar.
## [param face_down] Si es true, muestra el reverso de la carta.
func setup(card: Card, face_down: bool = false) -> void:
	card_data   = card
	_base_scale = scale   ## Guardar la escala que puso el padre (CARD_SCALE_HAND)
	_load_sprite(card)
	is_face_down = face_down


## Anima la carta moviéndola hacia una posición de destino.
## Usado para la animación de jugar una carta al tapete.
##
## [param target_pos] Posición global de destino.
## [param duration]   Duración de la animación en segundos.
func animate_to(target_pos: Vector2, duration: float = 0.3) -> void:
	var tween: Tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_QUAD)
	tween.tween_property(self, "global_position", target_pos, duration)


## Anima la carta con un efecto de volteo (boca arriba / boca abajo).
## [param face_down_target] Estado final del volteo.
func animate_flip(face_down_target: bool = false) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale:x", 0.0, 0.15)
	tween.tween_callback(func() -> void:
		is_face_down = face_down_target
	)
	tween.tween_property(self, "scale:x", 1.0, 0.15)


## Resalta la carta (indica que es una jugada válida).
func set_highlighted(value: bool) -> void:
	highlight.visible = value


## Bloquea o desbloquea la interacción con la carta.
func set_locked(value: bool) -> void:
	is_interactable = not value
	# Si se bloquea mientras estaba en hover, bajarla
	if value and _is_hovered:
		_on_hover_exit()


# ══════════════════════════════════════════════════════════════════
# MÉTODOS PRIVADOS
# ══════════════════════════════════════════════════════════════════

## Carga el sprite PNG correspondiente a la carta.
## Los archivos siguen el formato "{numero}_{palo}.PNG" (extensión en mayúsculas).
func _load_sprite(card: Card) -> void:
	var path: String = CARDS_SPRITE_PATH + card.get_sprite_key() + ".PNG"
	if ResourceLoader.exists(path):
		sprite.texture = load(path)
	else:
		push_warning(
			"CardVisualController: No se encontró el sprite '%s'." % path
		)

	# Cargar el reverso
	if ResourceLoader.exists(BACK_SPRITE_PATH):
		back_sprite.texture = load(BACK_SPRITE_PATH)


## Actualiza el resaltado según el estado de interactividad.
func _update_highlight() -> void:
	if highlight:
		highlight.visible = is_interactable


## Detecta la entrada del jugador sobre la carta.
func _on_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
			if is_interactable:
				card_clicked.emit(card_data, self)
			else:
				_shake()  ## Feedback visual de carta ilegal
	elif event is InputEventScreenTouch:
		var touch_event: InputEventScreenTouch = event as InputEventScreenTouch
		if touch_event.pressed:
			if is_interactable:
				card_clicked.emit(card_data, self)
			else:
				_shake()


## Anima un efecto de elevación al pasar el cursor (solo cartas interactuables).
func _on_hover_enter() -> void:
	if not is_interactable or _is_hovered:
		return
	_is_hovered    = true
	_rest_position = position
	var tw := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.set_parallel(true)
	tw.tween_property(self, "position", _rest_position + Vector2(0, -22), 0.15)
	tw.tween_property(self, "scale",    _base_scale * 1.08, 0.15)


## Devuelve la carta a su posición de reposo al salir el cursor.
func _on_hover_exit() -> void:
	if not _is_hovered:
		return
	_is_hovered = false
	var tw := create_tween().set_ease(Tween.EASE_OUT)
	tw.set_parallel(true)
	tw.tween_property(self, "position", _rest_position, 0.12)
	tw.tween_property(self, "scale",    _base_scale, 0.12)  ## Siempre vuelve a la escala original


## Sacudida rápida para indicar que la carta no es jugable.
func _shake() -> void:
	var origin: Vector2 = position
	var tw := create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "position", origin + Vector2(8, 0),  0.05)
	tw.tween_property(self, "position", origin + Vector2(-8, 0), 0.05)
	tw.tween_property(self, "position", origin + Vector2(5, 0),  0.04)
	tw.tween_property(self, "position", origin,                  0.04)
