## SingingSystem.gd
## Detecta y gestiona los cánticos (20 y 40) de La Cuatrola.
##
## Reglas implementadas:
##   - "Las 40": Rey + Caballo del palo de triunfo → 40 puntos.
##   - "Las 20": Rey + Caballo de cualquier otro palo → 20 puntos.
##   - Solo se puede cantar al ganar una baza.
##   - Las 40 se deben cantar antes que las 20.
##   - Máximo dos cánticos simultáneos por pareja.
##   - No se puede cantar si hay apuesta de Cuatrola o Quintola activa.
##
## Uso: instanciado por GameManager al inicio de cada mano.
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Programación (DAM)
class_name SingingSystem


# ══════════════════════════════════════════════════════════════════
# ENUMERACIONES
# ══════════════════════════════════════════════════════════════════

## Tipos de cántico disponibles.
## El valor entero corresponde a los puntos que otorga.
enum SingingType {
	VEINTE   = 20,  ## Rey + Caballo de palo no-triunfo
	CUARENTA = 40   ## Rey + Caballo del palo de triunfo
}


# ══════════════════════════════════════════════════════════════════
# SEÑALES
# ══════════════════════════════════════════════════════════════════

## Emitida cuando un jugador realiza un cántico.
## [param player_index]  Jugador que canta.
## [param suit]          Palo del cántico.
## [param singing_type]  SingingType.VEINTE o SingingType.CUARENTA.
## [param points]        Puntos añadidos al equipo.
signal singing_performed(player_index: int, suit: Card.Suit, singing_type: SingingType, points: int)


# ══════════════════════════════════════════════════════════════════
# ESTADO INTERNO
# ══════════════════════════════════════════════════════════════════

## Palo de triunfo de la mano actual.
var _trump_suit: Card.Suit

## Indica si la modalidad de apuesta activa bloquea los cánticos.
var _singing_blocked: bool = false

## Registro de cánticos realizados. Clave: player_index → Array[Card.Suit]
var _sung: Dictionary = {}


# ══════════════════════════════════════════════════════════════════
# CONSTRUCTOR
# ══════════════════════════════════════════════════════════════════

## [param trump_suit]        Palo de triunfo de la mano.
## [param is_trick_bet_active] true si hay apuesta de Cuatrola/Quintola.
func _init(trump_suit: Card.Suit, is_trick_bet_active: bool) -> void:
	_trump_suit      = trump_suit
	_singing_blocked = is_trick_bet_active


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA — CONSULTAS
# ══════════════════════════════════════════════════════════════════

## Detecta todos los cánticos disponibles en la mano de un jugador.
## Devuelve un diccionario ordenado (40 primero, luego 20s).
##
## [param hand] La mano del jugador a analizar.
## [return] Dictionary { Card.Suit → SingingType }
static func detect_available_singings(hand: Hand, trump_suit: Card.Suit) -> Dictionary:
	var available: Dictionary = {}
	# Primero las 40 (triunfo), luego las 20 (resto de palos)
	if hand.has_singing_pair(trump_suit):
		available[trump_suit] = SingingType.CUARENTA
	for suit: int in Card.Suit.values():
		var s: Card.Suit = suit as Card.Suit
		if s != trump_suit and hand.has_singing_pair(s):
			available[s] = SingingType.VEINTE
	return available


## ¿Puede el jugador [param player_index] cantar ahora?
## (debe haber ganado al menos una baza y los cánticos no estar bloqueados)
##
## [param player_index]     Jugador que quiere cantar.
## [param tricks_won_by_player] Número de bazas ganadas por este jugador.
## [param available]        Cánticos disponibles del jugador (de [method detect_available_singings]).
## [return] true si puede realizar al menos un cántico.
func can_sing(player_index: int, tricks_won_by_player: int, available: Dictionary) -> bool:
	if _singing_blocked:
		return false
	if tricks_won_by_player == 0:
		return false
	if available.is_empty():
		return false
	# ¿Quedan cánticos no cantados?
	var already_sung: Array = _sung.get(player_index, [])
	for suit: Card.Suit in available.keys():
		if suit not in already_sung:
			return true
	return false


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA — ACCIONES
# ══════════════════════════════════════════════════════════════════

## Registra un cántico del jugador y aplica sus puntos a la mano.
## Emite [signal singing_performed].
##
## [param player_index] Jugador que canta.
## [param suit]         Palo del cántico.
## [param hand]         Mano del jugador (para añadir puntos de cántico).
## [return] Puntos añadidos, o 0 si el cántico no era válido.
func perform_singing(player_index: int, suit: Card.Suit, hand: Hand) -> int:
	if _singing_blocked:
		push_warning("SingingSystem: Cántico bloqueado por apuesta activa.")
		return 0

	if not hand.has_singing_pair(suit):
		push_error(
			"SingingSystem: El jugador %d no tiene el par de Rey+Caballo de %s."
			% [player_index, Card.SUIT_NAMES[suit]]
		)
		return 0

	var already_sung: Array = _sung.get(player_index, [])
	if suit in already_sung:
		push_warning("SingingSystem: El jugador %d ya cantó en %s." % [player_index, Card.SUIT_NAMES[suit]])
		return 0

	# Determinar tipo y puntos
	var singing_type: SingingType = SingingType.CUARENTA if suit == _trump_suit else SingingType.VEINTE
	var points: int               = singing_type as int

	# Registrar cántico y añadir puntos a la mano
	if not _sung.has(player_index):
		_sung[player_index] = []
	_sung[player_index].append(suit)
	hand.add_singing_points(points)

	singing_performed.emit(player_index, suit, singing_type, points)
	return points


## Devuelve los puntos totales de cánticos de un jugador en esta mano.
func get_total_singing_points(hand: Hand) -> int:
	return hand.singing_points


## Devuelve el nombre legible del tipo de cántico para la UI.
static func get_singing_label(singing_type: SingingType, suit: Card.Suit) -> String:
	if singing_type == SingingType.CUARENTA:
		return "¡40!"
	return "¡20 en %s!" % Card.SUIT_NAMES.get(suit, "?")
