## Trick.gd
## Representa el estado de una baza (trick) en curso.
##
## Responsabilidades:
##   - Registrar las cartas jugadas por cada jugador y el orden de juego.
##   - Establecer y exponer el palo de salida de la baza.
##   - Calcular los puntos de carta totales de la baza.
##   - Determinar la carta más fuerte sobre el tapete.
##
## Esta clase NO extiende Node: es una clase de dominio puro (PODO).
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Programación (DAM)
class_name Trick


# ══════════════════════════════════════════════════════════════════
# CONSTANTES
# ══════════════════════════════════════════════════════════════════

## Número de jugadores que participan en cada baza.
const PLAYERS_PER_TRICK: int = 4


# ══════════════════════════════════════════════════════════════════
# PROPIEDADES
# ══════════════════════════════════════════════════════════════════

## Cartas jugadas en esta baza.
## Clave: player_index (int) → Valor: Card.
var played_cards: Dictionary = {}

## Orden en que los jugadores han echado sus cartas (lista de índices).
var play_order: Array[int] = []

## Palo de salida de la baza (definido por la primera carta jugada).
## Valor -1 indica que la baza aún no ha empezado.
var lead_suit: Card.Suit = -1 as Card.Suit

## Índice del jugador que ganó la baza (-1 si aún no se ha resuelto).
var winner_index: int = -1

## Número de baza dentro de la mano actual (0 = primera, 4 = última).
var trick_number: int


# ══════════════════════════════════════════════════════════════════
# CONSTRUCTOR
# ══════════════════════════════════════════════════════════════════

## [param p_trick_number] Índice de esta baza en la mano (0-4).
func _init(p_trick_number: int) -> void:
	trick_number = p_trick_number


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA — GESTIÓN DE JUGADAS
# ══════════════════════════════════════════════════════════════════

## Registra la carta jugada por un jugador.
## La primera carta determina el [member lead_suit].
##
## [param player_index] Índice del jugador que juega (0-3).
## [param card]         Carta jugada.
func play(player_index: int, card: Card) -> void:
	if played_cards.has(player_index):
		push_error(
			"Trick.play: El jugador %d ya ha jugado en la baza %d."
			% [player_index, trick_number]
		)
		return

	played_cards[player_index] = card
	play_order.append(player_index)

	# El palo de salida lo determina la primera carta de la baza
	if play_order.size() == 1:
		lead_suit = card.suit


## Devuelve la carta jugada por [param player_index], o null si aún no jugó.
func get_card(player_index: int) -> Card:
	return played_cards.get(player_index, null)


## ¿La baza está completa (los 4 jugadores han echado su carta)?
func is_complete() -> bool:
	return played_cards.size() == PLAYERS_PER_TRICK


## ¿Es la última baza de la mano?
func is_last_trick() -> bool:
	return trick_number == 4


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA — CONSULTAS DE ESTADO
# ══════════════════════════════════════════════════════════════════

## Suma total de puntos de carta de la baza.
## Solo tiene sentido cuando [method is_complete] es true.
func get_total_points() -> int:
	var total: int = 0
	for card: Card in played_cards.values():
		total += card.points
	return total


## Devuelve la carta más fuerte actualmente sobre el tapete,
## considerando el triunfo y el palo de salida.
##
## [param trump_suit] El palo de triunfo de la mano actual.
## [return] La carta dominante, o null si la baza está vacía.
func get_best_card(trump_suit: Card.Suit) -> Card:
	if played_cards.is_empty():
		return null
	var best: Card = null
	for player_idx: int in play_order:
		var card: Card = played_cards[player_idx]
		if best == null or card.beats(best, trump_suit, lead_suit):
			best = card
	return best


## Devuelve el índice del jugador que tiene actualmente la mejor carta.
## Útil para la IA al evaluar si su equipo va ganando la baza.
##
## [param trump_suit] El palo de triunfo de la mano actual.
## [return] player_index del jugador con la mejor carta, o -1 si vacía.
func get_current_winner(trump_suit: Card.Suit) -> int:
	if played_cards.is_empty():
		return -1
	var best: Card   = null
	var winner: int  = -1
	for player_idx: int in play_order:
		var card: Card = played_cards[player_idx]
		if best == null or card.beats(best, trump_suit, lead_suit):
			best   = card
			winner = player_idx
	return winner


## Número de cartas actualmente sobre el tapete.
func cards_played_count() -> int:
	return played_cards.size()
