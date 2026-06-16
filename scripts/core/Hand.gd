## Hand.gd
## Representa la mano de cartas de un jugador en La Cuatrola.
##
## Responsabilidades:
##   - Almacenar las cartas del jugador.
##   - Proveer métodos de consulta para validación de jugadas
##     (asistir, montar, fallar) y detección de cánticos.
##
## Esta clase NO extiende Node: es una clase de dominio puro (PODO).
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Programación (DAM)
class_name Hand


# ══════════════════════════════════════════════════════════════════
# PROPIEDADES
# ══════════════════════════════════════════════════════════════════

## Cartas actualmente en la mano del jugador.
var cards: Array[Card] = []

## Índice del jugador propietario de esta mano (0-3).
var player_index: int

## Puntos de cánticos acumulados durante la mano.
var singing_points: int = 0


# ══════════════════════════════════════════════════════════════════
# CONSTRUCTOR
# ══════════════════════════════════════════════════════════════════

## [param p_player_index] Índice del jugador dueño de esta mano (0-3).
func _init(p_player_index: int) -> void:
	player_index   = p_player_index
	singing_points = 0


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA — GESTIÓN DE CARTAS
# ══════════════════════════════════════════════════════════════════

## Añade una carta a la mano.
func add_card(card: Card) -> void:
	cards.append(card)


## Elimina la carta especificada de la mano y la devuelve.
## [return] La carta jugada, o null si no estaba en la mano.
func play_card(card: Card) -> Card:
	var index: int = cards.find(card)
	if index == -1:
		push_error(
			"Hand.play_card: La carta '%s' no está en la mano del jugador %d."
			% [card.get_full_name(), player_index]
		)
		return null
	cards.remove_at(index)
	return card


## Vacía la mano y resetea los puntos de cánticos.
func clear() -> void:
	cards.clear()
	singing_points = 0


## Número de cartas actualmente en la mano.
func size() -> int:
	return cards.size()


## ¿La mano está vacía?
func is_empty() -> bool:
	return cards.is_empty()


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA — CONSULTAS DE JUEGO
# ══════════════════════════════════════════════════════════════════

## Devuelve todas las cartas de la mano que pertenecen al palo indicado.
func get_cards_of_suit(suit: Card.Suit) -> Array[Card]:
	var result: Array[Card] = []
	for card: Card in cards:
		if card.suit == suit:
			result.append(card)
	return result


## ¿El jugador tiene al menos una carta del palo indicado?
func has_suit(suit: Card.Suit) -> bool:
	return not get_cards_of_suit(suit).is_empty()


## Devuelve las cartas de la mano que podrían vencer a [param best_card]
## en el contexto de la baza actual.
##
## [param best_card]  La carta más fuerte sobre el tapete.
## [param trump_suit] El palo de triunfo de la mano.
## [param lead_suit]  El palo de salida de la baza.
func get_cards_that_beat(
		best_card:  Card,
		trump_suit: Card.Suit,
		lead_suit:  Card.Suit
) -> Array[Card]:
	var result: Array[Card] = []
	for card: Card in cards:
		if card.beats(best_card, trump_suit, lead_suit):
			result.append(card)
	return result


## Devuelve las cartas del palo indicado que superan a [param best_card].
## Útil para determinar la obligación de montar dentro de un palo.
##
## [param suit]       El palo a filtrar.
## [param best_card]  La carta más fuerte sobre el tapete.
## [param trump_suit] El palo de triunfo.
## [param lead_suit]  El palo de salida.
func get_mounting_cards_of_suit(
		suit:       Card.Suit,
		best_card:  Card,
		trump_suit: Card.Suit,
		lead_suit:  Card.Suit
) -> Array[Card]:
	var result: Array[Card] = []
	for card: Card in get_cards_of_suit(suit):
		if card.beats(best_card, trump_suit, lead_suit):
			result.append(card)
	return result


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA — CÁNTICOS
# ══════════════════════════════════════════════════════════════════

## ¿El jugador tiene el Rey Y el Caballo del palo indicado?
## Esta es la condición necesaria para poder realizar un cántico.
##
## [param suit] El palo a comprobar.
## [return] true si tiene el par Rey+Caballo del palo.
func has_singing_pair(suit: Card.Suit) -> bool:
	var has_rey:     bool = false
	var has_caballo: bool = false
	for card: Card in cards:
		if card.suit == suit:
			if card.rank == Card.Rank.REY:
				has_rey     = true
			elif card.rank == Card.Rank.CABALLO:
				has_caballo = true
	return has_rey and has_caballo


## Añade puntos de cántico a la mano (20 o 40 puntos).
func add_singing_points(pts: int) -> void:
	singing_points += pts
