## ResultsScreenController.gd
## Controlador de la pantalla de resultados al finalizar una partida.
##
## Lee el resultado del GameManager y actualiza los labels de
## ganador y puntuación. Ofrece reiniciar con los mismos ajustes
## o volver al menú principal.
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Desarrollo de Interfaces (DAM)
extends Control


# ══════════════════════════════════════════════════════════════════
# NODOS HIJOS
# ══════════════════════════════════════════════════════════════════

@onready var result_title:  Label  = $CenterPanel/VBox/ResultTitle
@onready var winner_label:  Label  = $CenterPanel/VBox/WinnerLabel
@onready var score_label:   Label  = $CenterPanel/VBox/ScoreLabel
@onready var btn_play_again: Button = $CenterPanel/VBox/BtnPlayAgain
@onready var btn_main_menu: Button = $CenterPanel/VBox/BtnMainMenu


# ══════════════════════════════════════════════════════════════════
# GODOT CALLBACKS
# ══════════════════════════════════════════════════════════════════

func _ready() -> void:
	_populate_results()
	btn_play_again.pressed.connect(_on_play_again)
	btn_main_menu.pressed.connect(_on_main_menu)
	_animate_entrance()


# ══════════════════════════════════════════════════════════════════
# MÉTODOS PRIVADOS
# ══════════════════════════════════════════════════════════════════

func _populate_results() -> void:
	var scores:       Array[int] = GameManager.team_scores
	var human_team:   int        = 0  ## El jugador humano siempre está en equipo A
	var human_won:    bool       = scores[human_team] >= GameManager.game_target

	if human_won:
		result_title.text   = "🏆 ¡VICTORIA!"
		winner_label.text   = "¡Habéis ganado la partida!"
		winner_label.modulate = Color(0.2, 0.9, 0.3, 1.0)
		AudioManager.play_sfx(AudioManager.SFX_GAME_WIN)
		DataManager.record_game_result(true, scores[human_team])
	else:
		result_title.text   = "💀 DERROTA"
		winner_label.text   = "El equipo rival ha ganado."
		winner_label.modulate = Color(0.9, 0.3, 0.3, 1.0)
		AudioManager.play_sfx(AudioManager.SFX_GAME_LOSE)
		DataManager.record_game_result(false, scores[human_team])

	score_label.text = "Tú: %d  |  Rival: %d" % [scores[0], scores[1]]

	# Enviar puntuación al ranking online
	var player_name: String = DataManager.get_config("player_name", "Jugador")
	FirebaseManager.submit_score(player_name, scores[human_team], DataManager.stats["games_won"])


func _animate_entrance() -> void:
	modulate.a = 0.0
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.6)


func _on_play_again() -> void:
	AudioManager.play_sfx(AudioManager.SFX_UI_CLICK)
	DataManager.set_config("game_target", GameManager.game_target)
	get_tree().change_scene_to_file("res://scenes/ui/GameBoard.tscn")


func _on_main_menu() -> void:
	AudioManager.play_sfx(AudioManager.SFX_UI_CLICK)
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
