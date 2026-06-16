## AIPlayer.gd
## Agente de inteligencia artificial para jugadores controlados por la máquina.
##
## Implementa una estrategia de nivel básico-medio con las siguientes heurísticas:
##
##   SALIDA (primera carta de la baza):
##     1. Si tiene As o Tres de un palo no-triunfo, juégalo (carta de alta puntuación).
##     2. Si no, juega la carta de mayor jerarquía de un palo no-triunfo.
##     3. Como último recurso, juega triunfo.
##
##   SEGUIMIENTO (no es el primero en la baza):
##     A. Si la baza la va ganando su compañero:
##        → Descartar la carta de MENOR valor para no desperdiciar puntos.
##     B. Si la baza la va ganando el rival:
##        → Intentar ganar con la carta de MENOR poder que supere la mejor del tapete.
##        → Si no puede ganar, descartar la de MENOR valor.
##
## Las reglas de legalidad siempre se respetan delegando en GameRules.
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Programación (DAM)
class_name AIPlayer


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA
# ══════════════════════════════════════════════════════════════════

## Devuelve la carta que el agente IA elige jugar.
##
## [param hand]        Mano del jugador IA.
## [param trick]       Estado actual de la baza.
## [param trump_suit]  Palo de triunfo de la mano.
## [param ai_team]     Equipo de la IA (0 = A, 1 = B).
## [return] Carta elegida por la IA.
static func choose_card(
		hand:       Hand,
		trick:      Trick,
		trump_suit: Card.Suit,
		ai_team:    int
) -> Card:
	var legal: Array[Card] = GameRules.get_legal_cards(hand, trick, trump_suit)

	if legal.is_empty():
		push_error("AIPlayer.choose_card: No hay cartas legales. Jugando la primera carta disponible.")
		return hand.cards[0]

	# ── Caso: primera carta de la baza (salida) ─────────────────────
	if trick.played_cards.is_empty():
		return _choose_lead_card(legal, trump_suit)

	# ── Caso: seguimiento ────────────────────────────────────────────
	var current_winner: int = trick.get_current_winner(trump_suit)
	var my_partner_winning:  bool = (current_winner % 2 == ai_team)

	if my_partner_winning:
		# El compañero va ganando: descartar la de menor valor
		return _pick_lowest_value(legal)
	else:
		# El rival va ganando: intentar ganar con la mínima carta posible
		var best_on_table: Card     = trick.get_best_card(trump_suit)
		var winning_cards: Array[Card] = []
		for card: Card in legal:
			if card.beats(best_on_table, trump_suit, trick.lead_suit):
				winning_cards.append(card)

		if not winning_cards.is_empty():
			return _pick_lowest_power(winning_cards, trump_suit, trick.lead_suit)
		else:
			# No puede ganar: descartar la de menor valor
			return _pick_lowest_value(legal)


## Elige una apuesta para la IA según la calidad de su mano.
##
## Heurísticas de apuesta:
##   - Contar cuántas cartas de alta jerarquía (As, Tres) tiene.
##   - Si tiene 4+ bazas seguras estimadas → plantear Cuatrola.
##   - Si tiene 2+ cartas altas → plantear Solo.
##   - En otro caso → Paso.
##
## [param hand]          Mano del agente IA.
## [param trump_suit]    Palo de triunfo.
## [param betting]       Sistema de apuestas de la mano (para restricciones).
## [param player_index]  Índice del jugador IA.
## [return] BetType elegida.
static func choose_bet(
		hand:          Hand,
		trump_suit:    Card.Suit,
		betting:       BettingSystem,
		player_index:  int
) -> BettingSystem.BetType:
	var strong_cards: int = _count_strong_cards(hand, trump_suit)

	# Evaluar opciones de mayor a menor
	if strong_cards >= 4 and betting.can_place_bet(player_index, BettingSystem.BetType.QUINTOLA):
		return BettingSystem.BetType.QUINTOLA
	if strong_cards >= 3 and betting.can_place_bet(player_index, BettingSystem.BetType.CUATROLA):
		return BettingSystem.BetType.CUATROLA
	if strong_cards >= 2 and betting.can_place_bet(player_index, BettingSystem.BetType.SOLO):
		return BettingSystem.BetType.SOLO

	return BettingSystem.BetType.PASO


# ══════════════════════════════════════════════════════════════════
# HEURÍSTICAS PRIVADAS — SELECCIÓN DE CARTA
# ══════════════════════════════════════════════════════════════════

## Elige la carta de salida: preferir altas de palo no-triunfo.
static func _choose_lead_card(legal: Array[Card], trump_suit: Card.Suit) -> Card:
	# Separar triunfos del resto
	var non_trump: Array[Card] = legal.filter(func(c: Card) -> bool: return c.suit != trump_suit)
	var pool:      Array[Card] = non_trump if not non_trump.is_empty() else legal

	# Preferir As o Tres (las de mayor valor de puntos)
	var high_value: Array[Card] = pool.filter(
		func(c: Card) -> bool:
			return c.rank == Card.Rank.AS or c.rank == Card.Rank.TRES
	)
	if not high_value.is_empty():
		return _pick_highest_power(high_value, trump_suit, trump_suit)

	return _pick_highest_power(pool, trump_suit, trump_suit)


## Selecciona la carta con el MENOR valor de puntos (descarte).
static func _pick_lowest_value(cards: Array[Card]) -> Card:
	var best: Card = cards[0]
	for card: Card in cards:
		if card.points < best.points:
			best = card
	return best


## Selecciona la carta con el MENOR poder efectivo entre las ganadoras.
static func _pick_lowest_power(
		cards:      Array[Card],
		trump_suit: Card.Suit,
		lead_suit:  Card.Suit
) -> Card:
	var best: Card = cards[0]
	for card: Card in cards:
		if best.beats(card, trump_suit, lead_suit):
			best = card
	return best


## Selecciona la carta con el MAYOR poder efectivo.
static func _pick_highest_power(
		cards:      Array[Card],
		trump_suit: Card.Suit,
		lead_suit:  Card.Suit
) -> Card:
	var best: Card = cards[0]
	for card: Card in cards:
		if card.beats(best, trump_suit, lead_suit):
			best = card
	return best


# ══════════════════════════════════════════════════════════════════
# HEURÍSTICAS PRIVADAS — EVALUACIÓN DE MANO
# ══════════════════════════════════════════════════════════════════

## Cuenta las cartas "fuertes" de la mano (As, Tres, o triunfo de alto rango).
static func _count_strong_cards(hand: Hand, trump_suit: Card.Suit) -> int:
	var count: int = 0
	for card: Card in hand.cards:
		if card.rank == Card.Rank.AS or card.rank == Card.Rank.TRES:
			count += 1
		elif card.suit == trump_suit and card.rank >= Card.Rank.REY:
			count += 1
	return count
