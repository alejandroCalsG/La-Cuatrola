## ScoringSystem.gd
## Clase estática que calcula la puntuación al cierre de cada mano.
##
## Implementa todas las variantes de puntuación de La Cuatrola:
##   - Mano sin apuesta:   pareja con más puntos de carta gana +1 (o +2 si >100 pts).
##   - Apuesta Solo:       ganador suma +2 puntos de partida.
##   - Apuesta Cuatrola:   apostante gana 4/5 bazas → +4 pts; si no → rival +4.
##   - Apuesta Quintola:   apostante gana 5/5 bazas → +5 pts; si no → rival +5.
##   - Empate a puntos:    gana quien hizo "las últimas" (última baza).
##
## Los puntos de carta totales por mano = 120 + 10 (últimas) = 130.
## Si la suma de ambos equipos supera 100 puntos de carta (sin últimas),
## el ganador obtiene +2 en vez de +1.
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Programación (DAM)
class_name ScoringSystem


# ══════════════════════════════════════════════════════════════════
# CONSTANTES
# ══════════════════════════════════════════════════════════════════

## Puntos de carta totales de la baraja (sin contar bonus de últimas).
const TOTAL_CARD_POINTS: int = 120

## Umbral para otorgar 2 puntos de partida al ganador de la mano.
const DOUBLE_POINT_THRESHOLD: int = 100


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA
# ══════════════════════════════════════════════════════════════════

## Calcula el resultado de la mano y devuelve un diccionario con:
##   "new_scores"   → Array[int]: puntuaciones actualizadas de cada equipo.
##   "team_a_gain"  → int: puntos ganados por el equipo A en esta mano.
##   "team_b_gain"  → int: puntos ganados por el equipo B en esta mano.
##   "winner_team"  → int: equipo ganador de la mano (0 = A, 1 = B, -1 = sin ganador).
##
## [param hand_card_points]  Puntos de carta + cánticos de cada equipo [A, B].
##                            (Incluye ya el bonus de +10 de últimas si aplica).
## [param tricks_won]         Bazas ganadas por cada equipo en la mano [A, B].
## [param betting]            El sistema de apuestas de la mano finalizada.
## [param current_scores]     Puntuaciones de partida actuales [A, B].
## [param game_target]        Puntuación objetivo de la partida.
## [return] Diccionario con los resultados descritos arriba.
static func score_hand(
		hand_card_points: Array[int],
		tricks_won:       Array[int],
		betting:          BettingSystem,
		current_scores:   Array[int],
		game_target:      int
) -> Dictionary:
	var gain: Array[int]  = [0, 0]
	var winner_team: int  = -1

	if betting.is_trick_based():
		# ── CUATROLA / QUINTOLA ─────────────────────────────────────────
		winner_team = _resolve_trick_bet(betting, tricks_won, gain)
	else:
		# ── MANO NORMAL o SOLO ──────────────────────────────────────────
		winner_team = _resolve_normal_hand(hand_card_points, tricks_won, betting, gain)

	# Calcular nuevas puntuaciones
	var new_scores: Array[int] = [
		current_scores[0] + gain[0],
		current_scores[1] + gain[1]
	]

	return {
		"new_scores":  new_scores,
		"team_a_gain": gain[0],
		"team_b_gain": gain[1],
		"winner_team": winner_team
	}


## Genera un resumen textual de la mano para logs o debug.
static func describe_result(result: Dictionary) -> String:
	return (
		"Mano resuelta → Equipo A: +%d (%d total) | Equipo B: +%d (%d total)"
		% [
			result["team_a_gain"], result["new_scores"][0],
			result["team_b_gain"], result["new_scores"][1]
		]
	)


# ══════════════════════════════════════════════════════════════════
# MÉTODOS PRIVADOS
# ══════════════════════════════════════════════════════════════════

## Resuelve una mano con apuesta de Cuatrola o Quintola.
## Solo importa el número de bazas ganadas.
## [return] Equipo ganador de la apuesta (0 o 1).
static func _resolve_trick_bet(
		betting:     BettingSystem,
		tricks_won:  Array[int],
		gain:        Array[int]
) -> int:
	var bet_team:   int = betting.betting_player % 2
	var rival_team: int = 1 - bet_team
	var required:   int = betting.required_tricks()
	var prize:      int = BettingSystem.BET_POINTS[betting.current_bet]

	if tricks_won[bet_team] >= required:
		gain[bet_team] = prize
		return bet_team
	else:
		gain[rival_team] = prize
		return rival_team


## Resuelve una mano normal (sin apuesta o con Solo).
## Cuenta puntos de carta + cánticos. El equipo con más puntos gana.
## [return] Equipo ganador de la mano (0 o 1).
static func _resolve_normal_hand(
		hand_card_points: Array[int],
		tricks_won:       Array[int],
		betting:          BettingSystem,
		gain:             Array[int]
) -> int:
	var winner_team: int = _get_winning_team_by_points(hand_card_points, tricks_won)

	# ¿Cuántos puntos de partida gana?
	var pts: int = 1

	# Bonus por superación del umbral de puntos de carta
	var total_card_pts: int = hand_card_points[0] + hand_card_points[1]
	# Los 10 de últimas están incluidos en hand_card_points, descontarlos para comparar
	if (total_card_pts - 10) > DOUBLE_POINT_THRESHOLD:
		pts = 2

	# Apuesta Solo: siempre otorga 2 puntos al ganador
	if betting.current_bet == BettingSystem.BetType.SOLO:
		pts = 2

	gain[winner_team] = pts
	return winner_team


## Determina el equipo ganador comparando puntos de carta y cánticos.
## En caso de empate, gana el equipo que hizo "las últimas".
## (El bonus de +10 ya está incluido en hand_card_points para el equipo que ganó la última baza.)
static func _get_winning_team_by_points(
		hand_points: Array[int],
		tricks_won:  Array[int]
) -> int:
	if hand_points[0] > hand_points[1]:
		return 0
	elif hand_points[1] > hand_points[0]:
		return 1
	else:
		# Empate exacto: gana quien ganó más bazas
		# (El equipo con más bazas es el que ganó la última → tiene el bonus de 10)
		return 0 if tricks_won[0] >= tricks_won[1] else 1
