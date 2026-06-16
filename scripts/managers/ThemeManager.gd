## ThemeManager.gd
## Autoload — Aplica el tema visual de La Cuatrola en tiempo de ejecución.
##
## Se ejecuta antes que cualquier otra escena (primer Autoload del proyecto).
## Crea el tema programáticamente y lo asigna globalmente con ThemeDB.
##
## Paleta de colores del proyecto:
##   Fondo:     #0F0F23  (azul marino muy oscuro)
##   Tabla:     #1A6020  (verde oscuro de tapete)
##   Acento:    #F5D020  (dorado)
##   Primario:  #2A6EBB  (azul medio)
##   Peligro:   #CC3333  (rojo)
##   Texto:     #F0EDE0  (crema)
##
## Autor:  Alejandro Cals González — IES Gabriel García Márquez
extends Node


# ══════════════════════════════════════════════════════════════════
# CONSTANTES — Paleta de color
# ══════════════════════════════════════════════════════════════════

const C_BG         := Color(0.059, 0.059, 0.137, 1.0)  ## Fondo oscuro
const C_SURFACE    := Color(0.13,  0.18,  0.25,  0.92) ## Superficie de panel
const C_SURFACE2   := Color(0.10,  0.14,  0.20,  0.98) ## Panel más oscuro
const C_GOLD       := Color(0.961, 0.816, 0.125, 1.0)  ## Acento dorado
const C_BLUE       := Color(0.165, 0.431, 0.733, 1.0)  ## Primario azul
const C_BLUE_DARK  := Color(0.110, 0.290, 0.510, 1.0)  ## Azul pulsado
const C_GREEN_DARK := Color(0.10,  0.38,  0.12,  1.0)  ## Verde mesa
const C_RED        := Color(0.80,  0.20,  0.20,  1.0)  ## Peligro/Quintola
const C_ORANGE     := Color(0.88,  0.55,  0.10,  1.0)  ## Cuatrola
const C_TEXT       := Color(0.941, 0.929, 0.878, 1.0)  ## Texto crema
const C_TEXT_DIM   := Color(0.65,  0.63,  0.58,  1.0)  ## Texto atenuado
const C_BORDER     := Color(0.961, 0.816, 0.125, 0.40) ## Borde dorado semitransparente
const C_SHADOW     := Color(0.0,   0.0,   0.0,   0.50) ## Sombra

## Radio de esquinas para todos los controles.
const CORNER: int = 10


# ══════════════════════════════════════════════════════════════════
# GODOT CALLBACKS
# ══════════════════════════════════════════════════════════════════

func _ready() -> void:
	get_tree().root.theme = _build_theme()


# ══════════════════════════════════════════════════════════════════
# CONSTRUCCIÓN DEL TEMA
# ══════════════════════════════════════════════════════════════════

func _build_theme() -> Theme:
	var theme := Theme.new()

	# ── Fuente base ────────────────────────────────────────────────
	# Se usa la fuente del sistema por defecto; se puede sustituir por
	# una fuente .ttf personalizada en assets/fonts/
	theme.default_font_size = 18

	# ── Botón — Normal ─────────────────────────────────────────────
	var btn_normal := _make_stylebox(C_SURFACE, C_BORDER, 1.5, CORNER, C_SHADOW, 4)
	# ── Botón — Hover ──────────────────────────────────────────────
	var btn_hover  := _make_stylebox(C_BLUE, C_GOLD, 2.0, CORNER, C_SHADOW, 5)
	# ── Botón — Pressed ────────────────────────────────────────────
	var btn_press  := _make_stylebox(C_BLUE_DARK, C_GOLD, 2.0, CORNER - 2, C_SHADOW, 2)
	# ── Botón — Disabled ───────────────────────────────────────────
	var btn_dis    := _make_stylebox(
		Color(C_SURFACE.r, C_SURFACE.g, C_SURFACE.b, 0.45),
		Color(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.25), 1.0, CORNER,
		Color(0, 0, 0, 0), 0
	)

	theme.set_stylebox("normal",   "Button", btn_normal)
	theme.set_stylebox("hover",    "Button", btn_hover)
	theme.set_stylebox("pressed",  "Button", btn_press)
	theme.set_stylebox("disabled", "Button", btn_dis)
	theme.set_color("font_color",          "Button", C_TEXT)
	theme.set_color("font_hover_color",    "Button", Color.WHITE)
	theme.set_color("font_pressed_color",  "Button", C_GOLD)
	theme.set_color("font_disabled_color", "Button", C_TEXT_DIM)
	theme.set_font_size("font_size", "Button", 18)

	# ── Panel ──────────────────────────────────────────────────────
	var panel_style := _make_stylebox(C_SURFACE2, C_BORDER, 1.0, CORNER - 2, C_SHADOW, 6)
	theme.set_stylebox("panel", "Panel", panel_style)

	# ── Label ──────────────────────────────────────────────────────
	theme.set_color("font_color",         "Label", C_TEXT)
	theme.set_color("font_shadow_color",  "Label", Color(0, 0, 0, 0.6))
	theme.set_constant("shadow_offset_x", "Label", 1)
	theme.set_constant("shadow_offset_y", "Label", 1)
	theme.set_font_size("font_size",      "Label", 18)

	return theme


## Crea un StyleBoxFlat con los parámetros dados.
func _make_stylebox(
		bg:          Color,
		border_col:  Color,
		border_w:    float,
		corner:      int,
		shadow_col:  Color,
		shadow_size: int
) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color                  = bg
	s.border_color              = border_col
	s.border_width_top          = border_w
	s.border_width_right        = border_w
	s.border_width_bottom       = border_w
	s.border_width_left         = border_w
	s.corner_radius_top_left    = corner
	s.corner_radius_top_right   = corner
	s.corner_radius_bottom_left = corner
	s.corner_radius_bottom_right = corner
	s.shadow_color              = shadow_col
	s.shadow_size               = shadow_size
	s.content_margin_left       = 12.0
	s.content_margin_right      = 12.0
	s.content_margin_top        = 8.0
	s.content_margin_bottom     = 8.0
	return s
