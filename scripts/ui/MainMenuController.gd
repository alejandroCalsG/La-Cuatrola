## MainMenuController.gd
## Controlador del menú principal.
##
## Gestiona los botones de inicio de partida, ranking y salida.
## Al pulsar un botón de partida, inicia el GameManager con la
## meta de puntos correspondiente y cambia a la escena de tablero.
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
## Módulo: Desarrollo de Interfaces (DAM)
extends Control


# ══════════════════════════════════════════════════════════════════
# NODOS HIJOS
# ══════════════════════════════════════════════════════════════════

@onready var btn_21:      Button = $CenterContainer/Btn21
@onready var btn_16:      Button = $CenterContainer/Btn16
@onready var btn_11:      Button = $CenterContainer/Btn11
@onready var btn_ranking: Button = $CenterContainer/BtnRanking
@onready var btn_settings:Button = $CenterContainer/BtnSettings
@onready var btn_exit:    Button = $CenterContainer/BtnExit


# ══════════════════════════════════════════════════════════════════
# GODOT CALLBACKS
# ══════════════════════════════════════════════════════════════════

func _ready() -> void:
	btn_21.pressed.connect(_on_start_pressed.bind(21))
	btn_16.pressed.connect(_on_start_pressed.bind(16))
	btn_11.pressed.connect(_on_start_pressed.bind(11))
	btn_ranking.pressed.connect(_on_ranking_pressed)
	btn_settings.pressed.connect(_on_settings_pressed)
	btn_exit.pressed.connect(_on_exit_pressed)
	AudioManager.play_music()


# ══════════════════════════════════════════════════════════════════
# HANDLERS DE BOTONES
# ══════════════════════════════════════════════════════════════════

func _on_start_pressed(target_score: int) -> void:
	AudioManager.play_sfx(AudioManager.SFX_UI_CLICK)
	DataManager.set_config("game_target", target_score)
	get_tree().change_scene_to_file("res://scenes/ui/GameBoard.tscn")


func _on_ranking_pressed() -> void:
	AudioManager.play_sfx(AudioManager.SFX_UI_CLICK)
	# TODO: Fase 9 — mostrar pantalla de ranking online

func _on_settings_pressed() -> void:
	AudioManager.play_sfx(AudioManager.SFX_UI_CLICK)
	get_tree().change_scene_to_file("res://scenes/ui/SettingsScreen.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()
