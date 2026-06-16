## RulesScreenController.gd
## Pantalla de reglas de La Cuatrola.
##
## Muestra el reglamento completo del juego con navegación
## por secciones mediante botones de tab.
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
extends Control


# ══════════════════════════════════════════════════════════════════
# NODOS HIJOS
# ══════════════════════════════════════════════════════════════════

@onready var rich_text:  RichTextLabel = $Panel/VBox/ScrollContainer/RulesText
@onready var back_btn:   Button        = $Panel/VBox/BackBtn
@onready var tab_bar:    HBoxContainer = $Panel/VBox/TabBar


# ══════════════════════════════════════════════════════════════════
# CONTENIDO DE REGLAS POR SECCIÓN
# ══════════════════════════════════════════════════════════════════

const SECTIONS: Array[Dictionary] = [
	{
		"title": "El Juego",
		"content": """[center][b][color=#F5D020]LA CUATROLA[/color][/b][/center]
[center]Juego de cartas español para 4 jugadores por parejas[/center]

[b][color=#F5D020]La baraja[/color][/b]
Se usan [b]20 cartas[/b] de la baraja española:
• Ases, Treses, Sotas, Caballos y Reyes
• De los cuatro palos: Oros, Copas, Espadas y Bastos

[b][color=#F5D020]Valor de las cartas (puntos)[/color][/b]
[table=2]
[cell][b]Carta[/b][/cell][cell][b]Puntos[/b][/cell]
[cell]As[/cell][cell]11 puntos[/cell]
[cell]Tres[/cell][cell]10 puntos[/cell]
[cell]Rey[/cell][cell]4 puntos[/cell]
[cell]Caballo[/cell][cell]3 puntos[/cell]
[cell]Sota[/cell][cell]2 puntos[/cell]
[/table]
Total por mano: [b]120 puntos de carta + 10 de «las últimas»[/b]

[b][color=#F5D020]Jerarquía dentro del mismo palo[/color][/b]
As > Tres > Rey > Caballo > Sota"""
	},
	{
		"title": "El Triunfo",
		"content": """[b][color=#F5D020]El palo de triunfo[/color][/b]
Al repartir la mano, se voltea la última carta del mazo.
Su palo es el [b]triunfo[/b] de esa mano.

[b][color=#F5D020]Jerarquía entre palos[/color][/b]
1. [b][color=#F5D020]Triunfo[/color][/b] — Palo de mayor rango. Gana a cualquier otro palo.
2. [b]Palo de salida[/b] — El palo con que se abre la baza.
3. [b]Resto de palos[/b] — No cuentan si hay palo de salida.

[b][color=#F5D020]Ejemplo[/color][/b]
Si el triunfo es Oros y se abre con Copas:
• Una carta de Oros gana a cualquier Copas
• Una carta de Copas gana a Espadas o Bastos
• Espadas y Bastos no ganan si hay Copas o Oros"""
	},
	{
		"title": "Las Bazas",
		"content": """[b][color=#F5D020]Desarrollo de la baza[/color][/b]
Cada mano tiene [b]5 bazas[/b]. El jugador «mano» (el del dealer+1) abre la primera baza.

[b][color=#F5D020]Obligaciones al jugar (¡IMPORTANTE!)[/color][/b]

[color=#F5D020]1. ASISTIR[/color] — Si tienes cartas del palo de salida, [b]debes[/b] jugar una.

[color=#F5D020]2. MONTAR[/color] — Si tienes una carta que gana a la mejor del tapete (del mismo palo), [b]debes[/b] jugarla.

[color=#F5D020]3. FALLAR[/color] — Si no tienes el palo de salida pero sí tienes triunfo, [b]debes[/b] fallar (jugar triunfo).
• Si puedes montar con el triunfo, también debes hacerlo.

Si no puedes asistir ni fallar, puedes jugar cualquier carta.

[b][color=#F5D020]En esta app[/color][/b]
Las cartas jugables se [b]resaltan en amarillo[/b].
Si intentas jugar una carta ilegal, [b]se sacudirá[/b] para indicarlo.

[b][color=#F5D020]Las Últimas[/color][/b]
El equipo que gana la [b]última baza[/b] suma [b]+10 puntos de carta[/b] extra."""
	},
	{
		"title": "Apuestas",
		"content": """[b][color=#F5D020]Ronda de apuestas[/color][/b]
Antes de jugar, cada jugador en orden puede realizar una apuesta.
Solo puede haber [b]una apuesta activa[/b] por mano.

[table=3]
[cell][b]Apuesta[/b][/cell][cell][b]Condición para ganar[/b][/cell][cell][b]Premio[/b][/cell]
[cell][color=#AAAAAA]Paso[/color][/cell][cell]—[/cell][cell]—[/cell]
[cell][color=#2AB04A]Solo[/color][/cell][cell]Ganar la mano por puntos[/cell][cell]+2 puntos[/cell]
[cell][color=#E08A1A]Cuatrola[/color][/cell][cell]Ganar [b]4 de 5 bazas[/b][/cell][cell]+4 puntos[/cell]
[cell][color=#CC3333]Quintola[/color][/cell][cell]Ganar [b]las 5 bazas[/b][/cell][cell]+5 puntos[/cell]
[/table]

Si el apostante [b]no cumple[/b] su apuesta, el rival recibe el premio.

[b][color=#F5D020]Restricción de puntuación[/color][/b]
Si tu equipo tiene [b]17 o más puntos[/b] de partida, no puedes realizar una apuesta cuyo premio te lleve por encima de la meta."""
	},
	{
		"title": "Cánticos",
		"content": """[b][color=#F5D020]Los cánticos (20 y 40)[/color][/b]
Si un jugador tiene en su mano el [b]Rey y el Caballo del mismo palo[/b], puede cantar al ganar una baza.

[table=2]
[cell][b]Cántico[/b][/cell][cell][b]Puntos[/b][/cell]
[cell][color=#F5D020]¡40![/color] — Rey + Caballo de [b]triunfo[/b][/cell][cell]+40 puntos de carta[/cell]
[cell][color=#AAAAAA]¡20![/color] — Rey + Caballo de otro palo[/cell][cell]+20 puntos de carta[/cell]
[/table]

[b]Reglas de los cánticos:[/b]
• Solo se puede cantar [b]al ganar una baza[/b]
• Las 40 tienen prioridad sobre las 20
• [b]No se puede cantar[/b] si hay apuesta de Cuatrola o Quintola activa
• Se pueden tener varios cánticos en la misma mano

[b][color=#F5D020]En esta app[/color][/b]
Cuando ganes una baza y tengas cántico disponible, aparecerá el botón [b]«¡Cantar!»[/b] en pantalla."""
	},
	{
		"title": "Puntuación",
		"content": """[b][color=#F5D020]Puntuación de partida[/color][/b]
El objetivo es alcanzar la [b]meta de puntos[/b] antes que el equipo rival.
Modos disponibles: [b]11, 16 o 21 puntos[/b]

[b][color=#F5D020]Ganar una mano sin apuesta[/color][/b]
• El equipo con más puntos de carta (+ cánticos) gana [b]+1 punto[/b]
• Si la suma total de carta supera 100 puntos → el ganador obtiene [b]+2 puntos[/b]
• En caso de empate, gana el equipo que hizo «las últimas»

[b][color=#F5D020]Ganar una mano con apuesta[/color][/b]
• [color=#2AB04A]Solo[/color]: +2 puntos al ganador por puntos de carta
• [color=#E08A1A]Cuatrola[/color]: +4 puntos al que gana 4 de 5 bazas
• [color=#CC3333]Quintola[/color]: +5 puntos al que gana las 5 bazas
• Si el apostante [b]no cumple[/b], el rival recibe el premio

[b][color=#F5D020]Consejo[/color][/b]
¡Presta atención al contador de bazas en la parte inferior! 
Las bazas son cruciales para Cuatrola y Quintola."""
	}
]

var _current_section: int = 0
var _tab_buttons: Array[Button] = []


# ══════════════════════════════════════════════════════════════════
# GODOT CALLBACKS
# ══════════════════════════════════════════════════════════════════

func _ready() -> void:
	back_btn.pressed.connect(_on_back)
	rich_text.bbcode_enabled = true
	_build_tabs()
	_show_section(0)


# ══════════════════════════════════════════════════════════════════
# MÉTODOS PRIVADOS
# ══════════════════════════════════════════════════════════════════

func _build_tabs() -> void:
	for i: int in range(SECTIONS.size()):
		var btn := Button.new()
		btn.text = SECTIONS[i]["title"]
		btn.custom_minimum_size = Vector2(120, 40)
		btn.pressed.connect(_show_section.bind(i))
		tab_bar.add_child(btn)
		_tab_buttons.append(btn)


func _show_section(index: int) -> void:
	_current_section = index
	rich_text.text = SECTIONS[index]["content"]
	rich_text.scroll_to_line(0)

	for i: int in range(_tab_buttons.size()):
		_tab_buttons[i].modulate = Color(0.96, 0.82, 0.12, 1.0) if i == index else Color.WHITE


func _on_back() -> void:
	AudioManager.play_sfx(AudioManager.SFX_UI_CLICK)
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
