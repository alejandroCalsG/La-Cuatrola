## Card.gd
## Representa una carta de la baraja española de La Cuatrola.
##
## Encapsula el palo, el rango, el valor de puntuación y la jerarquía
## de la carta en el contexto de una baza (triunfo + palo de salida).
##
## Esta clase NO extiende Node: es una clase de dominio puro (PODO).
## Se instancia como objeto con Card.new(suit, rank).
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Programación (DAM)
class_name Card


# ══════════════════════════════════════════════════════════════════
# ENUMERACIONES
# ══════════════════════════════════════════════════════════════════

## Palos de la baraja española utilizados en La Cuatrola.
enum Suit {
	OROS    = 0,
	COPAS   = 1,
	ESPADAS = 2,
	BASTOS  = 3
}

## Rangos de las cartas usadas en La Cuatrola.
## El valor entero del enum equivale a la JERARQUÍA de la carta
## dentro de su palo: mayor valor → carta más fuerte.
enum Rank {
	SOTA    = 0,  ## Sota   — jerarquía 0 (más débil)
	CABALLO = 1,  ## Caballo — jerarquía 1
	REY     = 2,  ## Rey    — jerarquía 2
	TRES    = 3,  ## Tres   — jerarquía 3
	AS      = 4   ## As     — jerarquía 4 (más fuerte)
}


# ══════════════════════════════════════════════════════════════════
# CONSTANTES
# ══════════════════════════════════════════════════════════════════

## Puntos que aporta cada rango al recuento de cartas de la mano.
const POINT_VALUES: Dictionary = {
	Rank.SOTA:    2,
	Rank.CABALLO: 3,
	Rank.REY:     4,
	Rank.TRES:    10,
	Rank.AS:      11
}

## Suma total de puntos de todas las cartas en juego (4 palos × 30 pts).
const TOTAL_HAND_POINTS: int = 120

## Nombre en texto de cada palo (para UI y debug).
const SUIT_NAMES: Dictionary = {
	Suit.OROS:    "Oros",
	Suit.COPAS:   "Copas",
	Suit.ESPADAS: "Espadas",
	Suit.BASTOS:  "Bastos"
}

## Nombre en texto de cada rango (para UI y debug).
const RANK_NAMES: Dictionary = {
	Rank.SOTA:    "Sota",
	Rank.CABALLO: "Caballo",
	Rank.REY:     "Rey",
	Rank.TRES:    "Tres",
	Rank.AS:      "As"
}

## Número de carta en la baraja española (para construir el nombre del archivo PNG).
## Formato de los sprites: "{numero}_{palo}.png"
## Ejemplo: As de Oros → "1_oros.png", Sota de Copas → "10_copas.png"
const RANK_NUMBERS: Dictionary = {
	Rank.AS:      1,
	Rank.TRES:    3,
	Rank.SOTA:    10,
	Rank.CABALLO: 11,
	Rank.REY:     12
}

## Factor de poder base para cartas de triunfo.
## Garantiza que cualquier triunfo supera a cualquier carta de otro palo.
const TRUMP_POWER_BASE: int  = 100

## Factor de poder base para cartas del palo de salida.
const LEAD_POWER_BASE: int   = 10


# ══════════════════════════════════════════════════════════════════
# PROPIEDADES
# ══════════════════════════════════════════════════════════════════

## Palo de la carta.
var suit: Suit

## Rango de la carta.
var rank: Rank

## Identificador único numérico de la carta (0-19).
## Calculado como: suit * 5 + rank
var id: int:
	get:
		return suit * 5 + rank

## Puntos que aporta esta carta al recuento de mano.
var points: int:
	get:
		return POINT_VALUES[rank]


# ══════════════════════════════════════════════════════════════════
# CONSTRUCTOR
# ══════════════════════════════════════════════════════════════════

## Crea una carta con el palo y rango especificados.
## [param p_suit] Palo de la carta (Card.Suit).
## [param p_rank] Rango de la carta (Card.Rank).
func _init(p_suit: Suit, p_rank: Rank) -> void:
	suit = p_suit
	rank = p_rank


# ══════════════════════════════════════════════════════════════════
# API PÚBLICA
# ══════════════════════════════════════════════════════════════════

## Devuelve el nombre completo de la carta. Ejemplo: "As de Oros".
func get_full_name() -> String:
	return "%s de %s" % [RANK_NAMES[rank], SUIT_NAMES[suit]]


## Devuelve la clave del sprite asociado a esta carta.
## Formato: "{numero}_{palo}" — coincide con los archivos PNG del proyecto.
## Ejemplos: "1_oros", "3_copas", "10_espadas", "11_bastos", "12_oros".
## La extensión (.png) se añade en el script que carga la textura.
func get_sprite_key() -> String:
	return "%d_%s" % [RANK_NUMBERS[rank], SUIT_NAMES[suit].to_lower()]


## Determina si esta carta vence a [param other] en el contexto de una baza.
##
## La jerarquía efectiva se calcula así:
##   - Carta de triunfo:      poder = TRUMP_POWER_BASE + rank  (100-104)
##   - Carta del palo salida: poder = LEAD_POWER_BASE  + rank  (10-14)
##   - Cualquier otro palo:   poder = rank                      (0-4)
##
## [param other]      La otra carta con la que se compara.
## [param trump_suit] El palo de triunfo de la mano actual.
## [param lead_suit]  El palo de salida de la baza actual.
## [return]           true si esta carta vence a [param other].
func beats(other: Card, trump_suit: Suit, lead_suit: Suit) -> bool:
	return _effective_power(trump_suit, lead_suit) > other._effective_power(trump_suit, lead_suit)


## Representación textual para depuración.
func _to_string() -> String:
	return get_full_name()


# ══════════════════════════════════════════════════════════════════
# MÉTODOS PRIVADOS
# ══════════════════════════════════════════════════════════════════

## Calcula el poder efectivo de la carta en el contexto de la baza.
## [param trump_suit] Palo de triunfo.
## [param lead_suit]  Palo de salida.
## [return] Valor entero de poder: mayor → carta más fuerte.
func _effective_power(trump_suit: Suit, lead_suit: Suit) -> int:
	if suit == trump_suit:
		return TRUMP_POWER_BASE + rank
	elif suit == lead_suit:
		return LEAD_POWER_BASE + rank
	else:
		return rank
