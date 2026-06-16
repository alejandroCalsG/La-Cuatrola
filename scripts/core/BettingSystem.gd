## BettingSystem.gd
## Gestiona la ronda de apuestas de una mano de La Cuatrola.
##
## Responsabilidades:
##   - Controlar el turno de apuesta de cada jugador (orden antihorario).
##   - Validar que la apuesta es legal (valor superior a la anterior,
##     restricción de 17+ puntos en partida).
##   - Emitir señales cuando se realiza o cierra la ronda de apuestas.
##
## Flujo: el GameManager instancia BettingSystem al inicio de cada mano
## y escucha sus señales para hacer avanzar la FSM.
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Programación (DAM)
class_name BettingSystem


# ══════════════════════════════════════════════════════════════════
# ENUMERACIONES
# ══════════════════════════════════════════════════════════════════

## Tipos de apuesta disponibles en La Cuatrola.
## El valor entero define el orden de menor a mayor.
enum BetType {
	NONE     = 0,  ## Sin apuesta activa
	PASO     = 1,  ## El jugador pasa (no apuesta)
	SOLO     = 2,  ## +2 pts al ganador de la mano
	CUATROLA = 3,  ## Ganar 4/5 bazas → +4 pts
	QUINTOLA = 4   ## Ganar 5/5 bazas → +5 pts
}


# ══════════════════════════════════════════════════════════════════
# CONSTANTES
# ══════════════════════════════════════════════════════════════════

## Puntos de partida que otorga cada apuesta al ganador.
const BET_POINTS: Dictionary = {
	BetType.NONE:     0,
	BetType.PASO:     0,
	BetType.SOLO:     2,
	BetType.CUATROLA: 4,
	BetType.QUINTOLA: 5
}

## Bazas mínimas requeridas para ganar las apuestas de baza.
const BET_REQUIRED_TRICKS: Dictionary = {
	BetType.CUATROLA: 4,
	BetType.QUINTOLA: 5
}

## Umbral de puntos a partir del cual se activa la restricción de apuesta.
const RESTRICTION_THRESHOLD: int = 17

## Número de jugadores que participan en la ronda de apuestas.
const NUM_PLAYERS: int = 4


# ══════════════════════════════════════════════════════════════════
# SEÑALES
# ══════════════════════════════════════════════════════════════════

## Emitida cuando un jugador realiza o pasa su turno de apuesta.
signal bet_made(player_index: int, bet: BetType)

## Emitida cuando todos los jugadores han apostado y la ronda termina.
## [param final_bet]      La apuesta más alta lanzada (NONE si todos pasaron).
## [param betting_player] El jugador que lanzó la apuesta final (-1 si NONE).
signal betting_phase_ended(final_bet: BetType, betting_player: int)

## Emitida para indicar a la UI qué jugador debe apostar ahora.
signal prompt_player_to_bet(player_index: int, available_bets: Array)


# ══════════════════════════════════════════════════════════════════
# ESTADO INTERNO
# ══════════════════════════════════════════════════════════════════

## Apuesta más alta en vigor durante esta ronda.
var current_bet: BetType = BetType.NONE

## Índice del jugador que realizó la apuesta en vigor (-1 = nadie).
var betting_player: int = -1

## Índice del jugador que debe apostar ahora.
var current_bettor: int

## Índice del jugador "mano" (primero en apostar).
var _mano_index: int

## Puntuaciones actuales de cada equipo [equipo_A, equipo_B].
var _team_scores: Array[int]

## Puntuación objetivo de la partida.
var _game_target: int

## Número de jugadores que ya han completado su turno de apuesta.
var _bets_placed: int = 0


# ══════════════════════════════════════════════════════════════════
# CONSTRUCTOR
# ══════════════════════════════════════════════════════════════════

## [param p_mano]        Índice del jugador mano (primero en apostar).
## [param p_team_scores] Puntuaciones actuales [equipo_A, equipo_B].
## [param p_game_target] Puntuación objetivo de la partida.
func _init(p_mano: int, p_team_scores: Array[int], p_game_target: int) -> void:
	_mano_index    = p_mano
	current_bettor = p_mano
	_team_scores   = p_team_scores
	_game_target   = p_game_target
	current_bet    = BetType.NONE
	betting_player = -1
	_bets_placed   = 0


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA
# ══════════════════════════════════════════════════════════════════

## Registra la apuesta del jugador [param player_index].
## Emite [signal bet_made] y, si es el último, [signal betting_phase_ended].
##
## [param player_index] Índice del jugador que apuesta.
## [param bet]          Tipo de apuesta elegida.
func place_bet(player_index: int, bet: BetType) -> void:
	if player_index != current_bettor:
		push_error(
			"BettingSystem.place_bet: No es el turno de apostar del jugador %d (es el turno de %d)."
			% [player_index, current_bettor]
		)
		return

	if not can_place_bet(player_index, bet):
		push_error(
			"BettingSystem.place_bet: Apuesta inválida '%s' del jugador %d."
			% [BetType.keys()[bet], player_index]
		)
		return

	# Actualizar la apuesta vigente si supera a la actual
	if bet > current_bet and bet != BetType.PASO:
		current_bet    = bet
		betting_player = player_index

	bet_made.emit(player_index, bet)
	_bets_placed += 1

	if _bets_placed == NUM_PLAYERS:
		betting_phase_ended.emit(current_bet, betting_player)
	else:
		# Avanzar al siguiente jugador en sentido antihorario
		current_bettor = (current_bettor + 1) % NUM_PLAYERS
		var available: Array = get_available_bets(current_bettor)
		prompt_player_to_bet.emit(current_bettor, available)


## Determina si el jugador [param player_index] puede realizar la apuesta [param bet].
##
## Reglas de validación:
##   1. PASO siempre es válido.
##   2. La apuesta debe ser de valor superior a la apuesta vigente.
##   3. Si el equipo tiene ≥ 17 puntos, no puede apostar si el premio
##      llevaría su puntuación por encima del objetivo de partida.
##
## [return] true si la apuesta es legal.
func can_place_bet(player_index: int, bet: BetType) -> bool:
	if bet == BetType.PASO:
		return true

	# La apuesta debe superar la vigente
	if bet <= current_bet:
		return false

	# Restricción de puntuación: no puede apostar si supera la meta
	var team_idx: int     = player_index % 2
	var team_score: int   = _team_scores[team_idx]
	if team_score >= RESTRICTION_THRESHOLD:
		var prize: int = BET_POINTS[bet]
		if team_score + prize > _game_target:
			return false

	return true


## Devuelve la lista de apuestas disponibles para [param player_index].
## Útil para la UI (mostrar solo los botones de apuesta válidos).
func get_available_bets(player_index: int) -> Array:
	var available: Array = [BetType.PASO]
	for bet: int in [BetType.SOLO, BetType.CUATROLA, BetType.QUINTOLA]:
		if can_place_bet(player_index, bet as BetType):
			available.append(bet as BetType)
	return available


## ¿La apuesta activa se resuelve por número de bazas (no por puntos)?
func is_trick_based() -> bool:
	return current_bet == BetType.CUATROLA or current_bet == BetType.QUINTOLA


## ¿Existe alguna apuesta activa (distinta de PASO/NONE)?
func has_active_bet() -> bool:
	return current_bet > BetType.PASO


## Bazas necesarias para que el jugador apostante gane.
## Devuelve 0 si no hay apuesta basada en bazas.
func required_tricks() -> int:
	return BET_REQUIRED_TRICKS.get(current_bet, 0)
