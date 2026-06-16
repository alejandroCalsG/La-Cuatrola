## Deck.gd
## Gestiona la baraja de 20 cartas de La Cuatrola.
##
## Responsabilidades:
##   - Construir el mazo completo de 20 cartas.
##   - Mezclar las cartas (algoritmo Fisher-Yates).
##   - Repartir cartas entre jugadores, revelando la última
##     como carta de triunfo de la mano.
##
## Esta clase NO extiende Node: es una clase de dominio puro (PODO).
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Programación (DAM)
class_name Deck


# ══════════════════════════════════════════════════════════════════
# CONSTANTES
# ══════════════════════════════════════════════════════════════════

## Número total de cartas en la baraja de La Cuatrola.
const TOTAL_CARDS: int = 20

## Número de jugadores en una partida estándar.
const NUM_PLAYERS: int = 4


# ══════════════════════════════════════════════════════════════════
# PROPIEDADES
# ══════════════════════════════════════════════════════════════════

## Pila de cartas del mazo. Índice 0 = parte superior.
var _cards: Array[Card] = []

## Carta que establece el triunfo de la mano actual.
## Se determina al final del reparto (última carta distribuida).
var trump_card: Card = null:
	get:
		return trump_card


# ══════════════════════════════════════════════════════════════════
# CONSTRUCTOR
# ══════════════════════════════════════════════════════════════════

## Crea un mazo nuevo con las 20 cartas ordenadas.
## Llamar a [method shuffle] antes de repartir.
func _init() -> void:
	_build()


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA
# ══════════════════════════════════════════════════════════════════

## Baraja las cartas del mazo usando el algoritmo Fisher-Yates.
## Garantiza una distribución aleatoria uniforme.
func shuffle() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i: int in range(_cards.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var temp: Card = _cards[i]
		_cards[i] = _cards[j]
		_cards[j] = temp


## Reparte todas las cartas entre [param n_players] jugadores (una a una,
## de izquierda a derecha). La ÚLTIMA carta repartida establece el triunfo.
##
## [param n_players] Número de jugadores (normalmente 4).
## [return] Array de Arrays de Card. Índice i → mano del jugador i.
func deal_to_players(n_players: int) -> Array:
	assert(n_players > 0, "Deck.deal_to_players: n_players debe ser > 0")
	assert(_cards.size() == TOTAL_CARDS, "Deck.deal_to_players: El mazo no está completo.")

	trump_card = null
	var hands: Array = []
	for _i: int in range(n_players):
		hands.append([])

	var card_index: int = 0
	while not _cards.is_empty():
		var player_idx: int = card_index % n_players
		var card: Card      = _deal_one()
		# La última carta del reparto establece el palo de triunfo
		if _cards.is_empty():
			trump_card = card
		hands[player_idx].append(card)
		card_index += 1

	return hands


## Devuelve cuántas cartas quedan en el mazo.
func remaining() -> int:
	return _cards.size()


## Reinicia el mazo a su estado inicial (20 cartas, sin triunfo).
## Llamar a [method shuffle] después de [method reset].
func reset() -> void:
	_build()
	trump_card = null


# ══════════════════════════════════════════════════════════════════
# MÉTODOS PRIVADOS
# ══════════════════════════════════════════════════════════════════

## Construye internamente las 20 cartas de la baraja.
func _build() -> void:
	_cards.clear()
	for suit: int in Card.Suit.values():
		for rank: int in Card.Rank.values():
			_cards.append(Card.new(suit as Card.Suit, rank as Card.Rank))


## Saca y devuelve la carta de la cima del mazo.
func _deal_one() -> Card:
	if _cards.is_empty():
		push_error("Deck._deal_one: Intento de sacar carta de mazo vacío.")
		return null
	return _cards.pop_front()
