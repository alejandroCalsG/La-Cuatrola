# La Cuatrola 🃏

Juego de cartas 2D multiplataforma desarrollado con **Godot 4.6** y **GDScript**.

**Proyecto Intermodular de Fin de Grado — DAM**
Alumno: Alejandro Cals González | IES Gabriel García Márquez

---

## Descripción

*La Cuatrola* es un juego de baraja española de 20 cartas (ases, treses, sotas, caballos y reyes) jugado entre cuatro jugadores por parejas. Esta versión implementa la modalidad **1 jugador humano vs 3 inteligencias artificiales**.

### Características
- ✅ Reglas completas: asistir, montar y fallar
- ✅ Sistema de apuestas: Paso, Solo, Cuatrola, Quintola
- ✅ Cánticos: 20 y 40 con detección automática
- ✅ IA con heurísticas de compañero y apuesta
- ✅ Persistencia local (JSON)
- ✅ Ranking online (Firebase Firestore REST)
- ✅ Multiplataforma: Windows + Android

---

## Stack Tecnológico

| Tecnología | Uso |
|---|---|
| Godot 4.6 (GDScript) | Motor de juego y lógica |
| Firebase Firestore REST | Ranking online |
| JSON (user://) | Persistencia local: config y estadísticas |
| Git / GitHub | Control de versiones |

---

## Arquitectura

```
la_cuatrola/
├── scripts/
│   ├── core/          # Lógica de dominio pura (Card, Deck, Hand, Trick…)
│   ├── managers/      # Autoloads: GameManager (FSM), Audio, Data, Firebase
│   └── ui/            # Controladores de interfaz: tablero, HUD, apuestas
├── scenes/
│   ├── game/          # CardVisual.tscn
│   └── ui/            # MainMenu, GameBoard, ResultsScreen
└── assets/
    └── sprites/cards/ # 21 PNG: {numero}_{palo}.PNG + parte_atras.PNG
```

**Patrón FSM (7 estados):** `MENU → SETUP → DEALING → BETTING → PLAYING → TRICK_RESOLUTION → HAND_SCORING → GAME_OVER`

---

## Instalación y ejecución

### Requisitos
- Godot 4.6 Stable ([descarga](https://godotengine.org/download))

### Clonar y abrir
```bash
git clone https://github.com/TU_USUARIO/la_cuatrola.git
```
1. Abrir Godot Engine
2. `Import` → navegar a la carpeta clonada → seleccionar `project.godot`
3. Pulsar **F5** para ejecutar

### Exportar a Android
1. Instalar el export template de Android en Godot
2. `Project → Export → Android`
3. Configurar keystore y `gradlew`

---

## Estructura de reglas implementadas

```
GameRules.is_legal_play():

¿Primera carta de la baza?
├── SÍ  → Cualquier carta es válida
└── NO  → ¿Tiene palo de salida?
           ├── SÍ (ASISTIR) → ¿Tiene carta que monte?
           │                   ├── SÍ (MONTAR) → Obligatorio montar
           │                   └── NO          → Asiste libremente
           └── NO → ¿Tiene triunfo?
                    ├── SÍ (FALLAR) → Obligatorio fallar
                    └── NO          → Carta libre
```

---

## Licencia

Proyecto académico — uso educativo. Las imágenes de las cartas son propiedad de sus respectivos autores.
