## TrickEvaluator.gd
## Clase estática que determina el ganador de una baza completa.
##
## Aplica la jerarquía de La Cuatrola:
##   1. Triunfo > Palo de salida > Resto.
##   2. Dentro del mismo palo: As > Tres > Rey > Caballo > Sota.
##
## Uso:
##   var winner_idx: int = TrickEvaluator.evaluate(trick, trump_suit)
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Programación (DAM)
class_name TrickEvaluator


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA
# ══════════════════════════════════════════════════════════════════

## Evalúa una baza completa y devuelve el índice del jugador ganador.
##
## Itera sobre las cartas en el orden en que fueron jugadas y determina
## cuál es la carta de mayor poder efectivo según las reglas de La Cuatrola.
##
## [param trick]      La baza a evaluar. Debe estar completa.
## [param trump_suit] El palo de triunfo de la mano actual.
## [return] Índice del jugador ganador (0-3), o -1 si la baza no es válida.
static func evaluate(trick: Trick, trump_suit: Card.Suit) -> int:
	if not trick.is_complete():
		push_error(
			"TrickEvaluator.evaluate: La baza %d no está completa (%d/4 cartas)."
			% [trick.trick_number, trick.cards_played_count()]
		)
		return -1

	var best_player: int  = -1
	var best_card:   Card = null

	for player_index: int in trick.play_order:
		var card: Card = trick.played_cards[player_index]
		if best_card == null or card.beats(best_card, trump_suit, trick.lead_suit):
			best_card   = card
			best_player = player_index

	return best_player


## Devuelve un resumen legible de la baza para depuración.
##
## [param trick]      La baza a describir.
## [param trump_suit] El palo de triunfo.
## [return] String con las cartas jugadas y el ganador.
static func describe(trick: Trick, trump_suit: Card.Suit) -> String:
	var lines: Array[String] = []
	lines.append("=== Baza %d ===" % trick.trick_number)
	lines.append("Palo de salida: %s | Triunfo: %s" % [
		Card.SUIT_NAMES.get(trick.lead_suit, "?"),
		Card.SUIT_NAMES.get(trump_suit, "?")
	])
	for player_index: int in trick.play_order:
		var card: Card = trick.played_cards[player_index]
		lines.append("  Jugador %d: %s" % [player_index, card.get_full_name()])
	if trick.winner_index >= 0:
		lines.append("→ Ganador: Jugador %d" % trick.winner_index)
	return "\n".join(lines)
