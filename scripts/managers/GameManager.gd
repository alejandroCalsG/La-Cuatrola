## GameManager.gd
## Singleton (Autoload) — Coordinador central de La Cuatrola.
##
## Implementa la FSM (Finite State Machine) del juego:
##
##   MENU → SETUP → DEALING → BETTING → PLAYING
##   PLAYING → TRICK_RESOLUTION → PLAYING (si quedan bazas)
##   TRICK_RESOLUTION → HAND_SCORING → DEALING (si la partida continúa)
##   HAND_SCORING → GAME_OVER (si un equipo alcanza la meta)
##
## Principios de diseño:
##   - Coordina los sistemas de dominio (BettingSystem, SingingSystem, etc.)
##     pero NO implementa lógica de negocio directamente.
##   - Toda comunicación con la UI se realiza mediante señales (Observer).
##   - El jugador humano siempre ocupa el índice 0.
##   - Los jugadores 1, 2 y 3 son controlados por AIPlayer.
##   - Equipos: A = jugadores 0 y 2 | B = jugadores 1 y 3.
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Programación / Programación Multimedia (DAM)
extends Node


# ══════════════════════════════════════════════════════════════════
# ENUMERACIONES
# ══════════════════════════════════════════════════════════════════

## Estados de la máquina de estados finitos del juego.
enum GameState {
	MENU,               ## En el menú principal, sin partida activa
	SETUP,              ## Inicializando una partida nueva
	DEALING,            ## Repartiendo cartas y estableciendo triunfo
	BETTING,            ## Ronda de apuestas en curso
	PLAYING,            ## Jugando bazas (espera turno de jugador o IA)
	TRICK_RESOLUTION,   ## Evaluando y registrando el resultado de la baza
	HAND_SCORING,       ## Calculando puntuación de la mano terminada
	GAME_OVER           ## La partida ha terminado
}


# ══════════════════════════════════════════════════════════════════
# CONSTANTES
# ══════════════════════════════════════════════════════════════════

const NUM_PLAYERS:     int = 4
const CARDS_PER_HAND:  int = 5
const HUMAN_INDEX:     int = 0   ## El jugador humano siempre es el índice 0
const TEAM_A_PLAYERS:  Array[int] = [0, 2]
const TEAM_B_PLAYERS:  Array[int] = [1, 3]
const ULTIMAS_BONUS:   int = 10  ## Puntos de "las últimas" (última baza)

## Variantes de puntuación objetivo disponibles.
const GAME_TARGETS: Array[int] = [11, 16, 21]

## Retardo (segundos) antes de que la IA juegue su carta (para visualización).
const AI_PLAY_DELAY: float = 0.8


# ══════════════════════════════════════════════════════════════════
# SEÑALES — UI y subsistemas escuchan estas señales
# ══════════════════════════════════════════════════════════════════

## La FSM ha cambiado de estado.
signal game_state_changed(new_state: GameState)

## Se ha repartido una mano. Incluye carta de triunfo y repartidor.
signal hand_started(trump_card: Card, dealer_index: int)

## La ronda de apuestas ha comenzado. Indica quién debe apostar.
signal betting_phase_started(player_index: int, available_bets: Array)

## Un jugador ha realizado (o pasado) su apuesta.
signal bet_made(player_index: int, bet: BettingSystem.BetType)

## La ronda de apuestas ha terminado.
signal betting_phase_ended(final_bet: BettingSystem.BetType, betting_player: int)

## La fase de juego ha comenzado. Indica quién lidera la primera baza.
signal playing_phase_started(lead_player_index: int)

## Es el turno de un jugador (humano o IA). La UI debe resaltar sus cartas válidas.
signal player_turn_started(player_index: int, legal_cards: Array[Card])

## Un jugador ha echado una carta al tapete.
signal card_played(player_index: int, card: Card)

## Un jugador ha realizado un cántico.
signal singing_performed(player_index: int, suit: Card.Suit, singing_type: SingingSystem.SingingType)

## Una baza ha sido completada y evaluada.
signal trick_completed(winner_index: int, trick: Trick)

## La mano ha sido puntuada.
signal hand_scored(team_a_gain: int, team_b_gain: int, team_a_total: int, team_b_total: int)

## La partida ha terminado.
signal game_over(winning_team: int, final_scores: Array[int])


# ══════════════════════════════════════════════════════════════════
# ESTADO DE PARTIDA
# ══════════════════════════════════════════════════════════════════

## Estado actual de la FSM.
var current_state: GameState = GameState.MENU:
	set(value):
		current_state = value
		game_state_changed.emit(value)

## Puntuaciones de partida acumuladas: índice 0 = equipo A, 1 = equipo B.
var team_scores: Array[int] = [0, 0]

## Puntuación objetivo de la partida (11, 16 o 21).
var game_target: int = 21

## Índice del jugador que reparte en la mano actual (rota cada mano).
var dealer_index: int = 0

## Índice del jugador "mano" (el que juega primero: dealer + 1).
var mano_index: int:
	get:
		return (dealer_index + 1) % NUM_PLAYERS

## Número de mano actual dentro de la partida (empieza en 1).
var hand_number: int = 0

## La baraja de la mano actual.
var deck: Deck

## Manos de los 4 jugadores [Hand, Hand, Hand, Hand].
var hands: Array[Hand] = []

## Baza en curso.
var current_trick: Trick

## Bazas ganadas por cada equipo en la mano actual [equipo_A, equipo_B].
var tricks_won: Array[int] = [0, 0]

## Puntos de carta + cánticos acumulados por equipo en la mano actual.
var hand_card_points: Array[int] = [0, 0]

## Sistema de apuestas de la mano en curso.
var betting: BettingSystem

## Sistema de cánticos de la mano en curso.
var singing: SingingSystem

## Número de bazas ya jugadas en la mano actual.
var tricks_played: int = 0

## Índice del jugador que lidera la baza actual.
var current_lead_player: int = 0

## Temporizador para el retardo de la IA.
var _ai_timer: SceneTreeTimer = null


# ══════════════════════════════════════════════════════════════════
# GODOT CALLBACKS
# ══════════════════════════════════════════════════════════════════

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA — CONTROL DE PARTIDA
# ══════════════════════════════════════════════════════════════════

## Inicia una nueva partida con la puntuación objetivo indicada.
## [param target] Puntuación objetivo: 11, 16 o 21.
func start_new_game(target: int = 21) -> void:
	assert(target in GAME_TARGETS, "GameManager: Meta de puntos inválida: %d" % target)
	game_target  = target
	team_scores  = [0, 0]
	dealer_index = 0
	hand_number  = 0
	_transition_to(GameState.SETUP)


## El jugador humano juega la carta indicada en su turno.
## Llamado por la UI cuando el jugador toca/clica una carta.
## [param card] Carta seleccionada por el jugador.
func human_play_card(card: Card) -> void:
	if current_state != GameState.PLAYING:
		push_warning("GameManager.human_play_card: Estado incorrecto '%s'." % GameState.keys()[current_state])
		return
	if current_lead_player != HUMAN_INDEX and _get_current_turn_player() != HUMAN_INDEX:
		push_warning("GameManager.human_play_card: No es el turno del jugador humano.")
		return
	_execute_play(HUMAN_INDEX, card)


## El jugador humano realiza una apuesta en su turno.
## Llamado por la UI del panel de apuestas.
## [param bet] Tipo de apuesta seleccionada.
func human_place_bet(bet: BettingSystem.BetType) -> void:
	if current_state != GameState.BETTING:
		push_warning("GameManager.human_place_bet: Estado incorrecto.")
		return
	betting.place_bet(HUMAN_INDEX, bet)


## El jugador humano realiza un cántico.
## [param suit] El palo del cántico.
func human_sing(suit: Card.Suit) -> void:
	var pts: int = singing.perform_singing(HUMAN_INDEX, suit, hands[HUMAN_INDEX])
	if pts > 0:
		var team_idx: int = _get_team(HUMAN_INDEX)
		hand_card_points[team_idx] += pts
		singing_performed.emit(HUMAN_INDEX, suit, SingingSystem.SingingType.CUARENTA if suit == deck.trump_card.suit else SingingSystem.SingingType.VEINTE)


## Avanza a la siguiente mano. Llamado por la UI tras mostrar el resultado.
func proceed_to_next_hand() -> void:
	if current_state != GameState.HAND_SCORING:
		push_warning("GameManager.proceed_to_next_hand: Estado incorrecto.")
		return
	_start_next_hand()


# ══════════════════════════════════════════════════════════════════
# FSM — TRANSICIONES
# ══════════════════════════════════════════════════════════════════

func _transition_to(new_state: GameState) -> void:
	current_state = new_state
	match new_state:
		GameState.SETUP:             _on_enter_setup()
		GameState.DEALING:           _on_enter_dealing()
		GameState.BETTING:           _on_enter_betting()
		GameState.PLAYING:           _on_enter_playing()
		GameState.TRICK_RESOLUTION:  _on_enter_trick_resolution()
		GameState.HAND_SCORING:      _on_enter_hand_scoring()
		GameState.GAME_OVER:         _on_enter_game_over()


func _on_enter_setup() -> void:
	_reset_hand_state()
	_transition_to(GameState.DEALING)


func _on_enter_dealing() -> void:
	hand_number += 1
	_reset_hand_state()

	# Construir y barajar el mazo
	deck = Deck.new()
	deck.shuffle()

	# Repartir cartas
	var dealt: Array = deck.deal_to_players(NUM_PLAYERS)
	hands.clear()
	for i: int in range(NUM_PLAYERS):
		var h := Hand.new(i)
		for card: Card in dealt[i]:
			h.add_card(card)
		hands.append(h)

	# Inicializar sistemas de la mano
	betting = BettingSystem.new(mano_index, team_scores, game_target)
	_connect_betting_signals()

	hand_started.emit(deck.trump_card, dealer_index)
	_transition_to(GameState.BETTING)


func _on_enter_betting() -> void:
	var available: Array = betting.get_available_bets(betting.current_bettor)
	betting_phase_started.emit(betting.current_bettor, available)

	# Si el primero en apostar es IA, procesar automáticamente
	if betting.current_bettor != HUMAN_INDEX:
		_process_ai_bet(betting.current_bettor)


func _on_enter_playing() -> void:
	if tricks_played == 0:
		# Primera baza de la mano: inicializar sistema de cánticos, baza y líder
		singing             = SingingSystem.new(deck.trump_card.suit, betting.is_trick_based())
		current_trick       = Trick.new(0)
		current_lead_player = mano_index
	# Para las bazas 2ª-5ª, current_trick y current_lead_player
	# ya fueron establecidos en _on_enter_trick_resolution()
	playing_phase_started.emit(current_lead_player)
	_start_turn(current_lead_player)


func _on_enter_trick_resolution() -> void:
	# Evaluar ganador
	var winner: int = TrickEvaluator.evaluate(current_trick, deck.trump_card.suit)
	current_trick.winner_index = winner

	# Actualizar estadísticas de la mano
	var winning_team: int = _get_team(winner)
	tricks_won[winning_team]      += 1
	hand_card_points[winning_team] += current_trick.get_total_points()

	# Bonus "10 de últimas" en la quinta baza
	if current_trick.is_last_trick():
		hand_card_points[winning_team] += ULTIMAS_BONUS

	trick_completed.emit(winner, current_trick)
	tricks_played += 1

	# ¿Quedan bazas?
	if tricks_played < CARDS_PER_HAND:
		# Preparar la siguiente baza ANTES de transicionar (evita que _on_enter_playing la sobreescriba)
		current_lead_player = winner
		current_trick       = Trick.new(tricks_played)
		_transition_to(GameState.PLAYING)
	else:
		_transition_to(GameState.HAND_SCORING)


func _on_enter_hand_scoring() -> void:
	# Añadir puntos de cánticos a los puntos de carta de cada equipo
	for i: int in range(NUM_PLAYERS):
		hand_card_points[_get_team(i)] += hands[i].singing_points

	var result: Dictionary = ScoringSystem.score_hand(
		hand_card_points, tricks_won, betting, team_scores, game_target
	)
	team_scores = result["new_scores"]

	hand_scored.emit(
		result["team_a_gain"], result["team_b_gain"],
		team_scores[0],        team_scores[1]
	)

	# ¿Fin de partida?
	if team_scores[0] >= game_target or team_scores[1] >= game_target:
		_transition_to(GameState.GAME_OVER)
	# Si no, la UI llama a proceed_to_next_hand() tras mostrar resultados


func _on_enter_game_over() -> void:
	var winner: int = 0 if team_scores[0] >= game_target else 1
	game_over.emit(winner, team_scores)


# ══════════════════════════════════════════════════════════════════
# LÓGICA DE TURNO
# ══════════════════════════════════════════════════════════════════

## Inicia el turno del jugador indicado.
func _start_turn(player_index: int) -> void:
	var legal: Array[Card] = GameRules.get_legal_cards(
		hands[player_index], current_trick, deck.trump_card.suit
	)
	player_turn_started.emit(player_index, legal)

	if player_index == HUMAN_INDEX:
		# La UI esperará que el jugador toque una carta (input externo)
		pass
	else:
		# La IA jugará tras un breve retardo
		_ai_timer = get_tree().create_timer(AI_PLAY_DELAY)
		_ai_timer.timeout.connect(_process_ai_turn.bind(player_index), CONNECT_ONE_SHOT)


## Ejecuta la jugada de una carta por el jugador indicado.
func _execute_play(player_index: int, card: Card) -> void:
	# Validar legalidad
	if not GameRules.is_legal_play(card, hands[player_index], current_trick, deck.trump_card.suit):
		push_warning(
			"GameManager._execute_play: Jugada ilegal — Jugador %d intenta jugar %s."
			% [player_index, card.get_full_name()]
		)
		return

	hands[player_index].play_card(card)
	current_trick.play(player_index, card)
	card_played.emit(player_index, card)

	if current_trick.is_complete():
		_transition_to(GameState.TRICK_RESOLUTION)
	else:
		# Siguiente turno (sentido horario)
		var next_player: int = (player_index + 1) % NUM_PLAYERS
		_start_turn(next_player)


## Procesa el turno de un jugador IA.
func _process_ai_turn(player_index: int) -> void:
	var card: Card = AIPlayer.choose_card(
		hands[player_index],
		current_trick,
		deck.trump_card.suit,
		_get_team(player_index)
	)
	_execute_play(player_index, card)


## Procesa la apuesta de un jugador IA.
func _process_ai_bet(player_index: int) -> void:
	var bet: BettingSystem.BetType = AIPlayer.choose_bet(
		hands[player_index],
		deck.trump_card.suit,
		betting,
		player_index
	)
	betting.place_bet(player_index, bet)


# ══════════════════════════════════════════════════════════════════
# SEÑALES DE SUBSISTEMAS
# ══════════════════════════════════════════════════════════════════

func _connect_betting_signals() -> void:
	betting.bet_made.connect(_on_bet_made)
	betting.betting_phase_ended.connect(_on_betting_phase_ended)
	betting.prompt_player_to_bet.connect(_on_prompt_player_to_bet)


func _on_bet_made(player_index: int, bet: BettingSystem.BetType) -> void:
	bet_made.emit(player_index, bet)


func _on_betting_phase_ended(final_bet: BettingSystem.BetType, bp: int) -> void:
	betting_phase_ended.emit(final_bet, bp)
	_transition_to(GameState.PLAYING)


func _on_prompt_player_to_bet(player_index: int, available: Array) -> void:
	betting_phase_started.emit(player_index, available)
	if player_index != HUMAN_INDEX:
		_process_ai_bet(player_index)


# ══════════════════════════════════════════════════════════════════
# UTILIDADES PRIVADAS
# ══════════════════════════════════════════════════════════════════

## Devuelve el equipo (0=A, 1=B) del jugador indicado.
func _get_team(player_index: int) -> int:
	return player_index % 2  # 0,2 → equipo A; 1,3 → equipo B


## Devuelve el jugador cuyo turno es ahora dentro de la baza.
func _get_current_turn_player() -> int:
	if current_trick == null:
		return current_lead_player
	var played: int = current_trick.cards_played_count()
	return (current_lead_player + played) % NUM_PLAYERS


## Avanza al siguiente reparto.
func _start_next_hand() -> void:
	dealer_index = (dealer_index + 1) % NUM_PLAYERS
	_transition_to(GameState.DEALING)


## Resetea el estado de la mano.
func _reset_hand_state() -> void:
	hands          = []
	tricks_won     = [0, 0]
	hand_card_points = [0, 0]
	tricks_played  = 0
	current_trick  = null
	betting        = null
	singing        = null
