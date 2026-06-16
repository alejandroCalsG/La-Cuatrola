## GameRules.gd
## Clase estática que valida si una carta puede jugarse legalmente.
##
## Implementa las tres obligaciones de La Cuatrola:
##   1. ASISTIR:  si tienes palo de salida, debes jugarlo.
##   2. MONTAR:   si asistes, debes superar la mejor carta si puedes.
##   3. FALLAR:   si no asistes, debes jugar triunfo si supera la mejor carta.
##
## Al ser estática (no instanciable), sus métodos se llaman directamente:
##   GameRules.is_legal_play(card, hand, trick, trump_suit)
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Programación (DAM)
class_name GameRules


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA
# ══════════════════════════════════════════════════════════════════

## Determina si [param card] es una jugada legal para [param hand]
## en el contexto de la baza [param trick].
##
## [param card]       Carta que el jugador pretende jugar.
## [param hand]       Mano del jugador.
## [param trick]      Estado actual de la baza.
## [param trump_suit] Palo de triunfo de la mano.
## [return] true si la jugada es válida según las reglas.
static func is_legal_play(
		card:       Card,
		hand:       Hand,
		trick:      Trick,
		trump_suit: Card.Suit
) -> bool:
	# Regla 0: Si es la primera carta de la baza, cualquier carta es legal.
	if trick.played_cards.is_empty():
		return true

	var lead_suit:  Card.Suit = trick.lead_suit
	var best_card:  Card      = trick.get_best_card(trump_suit)

	# ── CASO 1: El jugador TIENE cartas del palo de salida ──────────
	if hand.has_suit(lead_suit):
		# Debe ASISTIR: la carta debe ser del palo de salida.
		if card.suit != lead_suit:
			return false

		# Debe MONTAR: si tiene cartas del palo de salida que superan
		# la mejor carta del tapete, debe jugar una de ellas.
		var mountable: Array[Card] = hand.get_mounting_cards_of_suit(
			lead_suit, best_card, trump_suit, lead_suit
		)
		if not mountable.is_empty():
			# La carta elegida debe estar entre las que montan.
			return card in mountable

		# No puede montar con el palo de salida: asiste libremente.
		return true

	# ── CASO 2: Sin palo de salida → OBLIGACIÓN DE FALLAR ───────────
	if hand.has_suit(trump_suit) and lead_suit != trump_suit:
		# Debe FALLAR: la carta debe ser de triunfo.
		if card.suit != trump_suit:
			return false

		# Debe fallar superando si tiene triunfo que supere la mejor carta.
		var trump_mountable: Array[Card] = hand.get_mounting_cards_of_suit(
			trump_suit, best_card, trump_suit, lead_suit
		)
		if not trump_mountable.is_empty():
			return card in trump_mountable

		# Tiene triunfo pero ninguno supera: falla libremente.
		return card.suit == trump_suit

	# ── CASO 3: Sin palo de salida NI triunfo útil ──────────────────
	# Puede jugar cualquier carta.
	return true


## Devuelve todas las cartas legales que el jugador puede jugar ahora.
## Útil para la IA y para resaltar cartas válidas en la UI.
##
## [param hand]       Mano del jugador.
## [param trick]      Estado actual de la baza.
## [param trump_suit] Palo de triunfo de la mano.
## [return] Array de cartas que el jugador puede jugar legalmente.
static func get_legal_cards(
		hand:       Hand,
		trick:      Trick,
		trump_suit: Card.Suit
) -> Array[Card]:
	var legal: Array[Card] = []
	for card: Card in hand.cards:
		if is_legal_play(card, hand, trick, trump_suit):
			legal.append(card)
	return legal
