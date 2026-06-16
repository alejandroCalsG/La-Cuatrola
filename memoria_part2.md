<div style="page-break-after: always;"></div>

# 4. METODOLOGÍA Y DESARROLLO DEL PROYECTO

## 4.1. Metodología de desarrollo

El presente proyecto ha sido desarrollado siguiendo una **metodología iterativa e incremental** inspirada en los principios ágiles, adaptada a las necesidades y plazos propios de un proyecto académico individual. El ciclo de desarrollo se ha organizado en diez fases secuenciales, cada una de las cuales ha producido entregables técnicos verificables (código funcional) y entregables documentales (secciones de la presente memoria), garantizando así un avance constante y medible a lo largo del proyecto.

La herramienta de control de versiones empleada ha sido **Git**, con repositorio remoto en **GitHub**. Cada fase del proyecto se ha desarrollado en una rama de característica (*feature branch*), que se ha integrado en la rama principal (`main`) mediante *pull requests* tras superar una revisión propia basada en los criterios de calidad establecidos al inicio del proyecto: código limpio, documentado, sin errores de compilación y con la funcionalidad esperada operativa.

## 4.2. Arquitectura del sistema

### 4.2.1. Principios de diseño

La arquitectura del proyecto se ha diseñado aplicando los principios SOLID de la ingeniería de software y los patrones de diseño más adecuados para el contexto de un motor de juego basado en nodos y señales como Godot Engine:

- **Principio de Responsabilidad Única (SRP):** Cada clase o script tiene una única responsabilidad bien definida. La clase `Card` encapsula únicamente los datos y el comportamiento de una carta; `GameRules` valida exclusivamente la legalidad de las jugadas; `ScoringSystem` calcula únicamente la puntuación. Ninguna clase mezcla lógica de dominio con lógica de presentación.
- **Principio Abierto/Cerrado (OCP):** Los sistemas de puntuación, apuestas e inteligencia artificial están diseñados para ser extensibles sin necesidad de modificar el código existente.
- **Separación de responsabilidades (capas):** El proyecto está organizado en tres capas claramente diferenciadas:
  1. **Capa de dominio** (`scripts/core/`): lógica pura del juego.
  2. **Capa de aplicación** (`scripts/managers/`): coordinación entre subsistemas, FSM.
  3. **Capa de presentación** (`scripts/ui/`): representación visual y entrada del usuario.

### 4.2.2. Patrón Singleton (Autoload)

Godot 4 proporciona el mecanismo de **Autoload** para implementar el patrón Singleton de forma nativa. Los gestores globales del proyecto (`GameManager`, `AudioManager`, `DataManager`, `FirebaseManager`) se registran como Autoloads en `project.godot`, lo que los hace accesibles desde cualquier script sin necesidad de referencias directas entre nodos.

### 4.2.3. Máquina de Estados Finitos (FSM)

El flujo de la partida se gestiona mediante una **Máquina de Estados Finitos** implementada en `GameManager.gd`. La FSM cuenta con siete estados bien definidos, y las transiciones entre ellos se producen de forma determinista en respuesta a eventos del juego:
`MENU → SETUP → DEALING → BETTING → PLAYING → TRICK_RESOLUTION → HAND_SCORING`

## 4.3. Implementación del modelo de datos y reglas

### 4.3.1. Clase Card y jerarquías

La clase `Card` constituye la unidad atómica del sistema. Está implementada como una clase de dominio pura con atributos de palo y rango definidos mediante enumeraciones. El método `beats()` calcula el poder efectivo de cada carta en el contexto de la baza (con triunfo y palo de salida dinámicos).
El sistema de potencias garantiza que cualquier triunfo (mínimo 100) supera a cualquier carta del palo de salida (máximo 14), y que cualquier carta del palo de salida supera a cualquier carta de otro palo (máximo 4).

### 4.3.2. Validación de jugadas (GameRules)

El motor de reglas de La Cuatrola es la pieza más crítica. La clase estática `GameRules` implementa el árbol de decisión de las tres obligaciones del juego (Asistir, Montar y Fallar). La implementación en GDScript refleja fielmente este árbol, validando si el jugador posee cartas del palo de salida o de triunfo, y comprobando recursivamente si puede superar la carta más alta jugada en la mesa.

### 4.3.3. Sistemas de Apuestas, Cánticos y Puntuación

- **BettingSystem:** Valida que cada apuesta supere a la anterior y respete la restricción de 17 puntos (un equipo a punto de ganar no puede apostar si excede la meta).
- **SingingSystem:** Analiza la mano en busca de pares Rey+Caballo al ganar una baza, asignando 40 puntos si es del palo triunfo y 20 si es de otro palo. Bloquea los cánticos durante apuestas mayores (Cuatrolas y Quintolas).
- **ScoringSystem:** Centraliza el cómputo final, sumando los puntos de carta, cánticos, premio de la apuesta y el "bonus de últimas" (10 puntos).

## 4.4. Diseño de Interfaz y Experiencia de Usuario (UI/UX)

### 4.4.1. Paradigma visual y temática

El diseño visual de "La Cuatrola" se ha concebido bajo la premisa de ofrecer una experiencia inmersiva, elegante y moderna. Se ha optado por una **paleta de colores oscura** (tonos azul noche y grises carbón) contrastada fuertemente con **acentos dorados** (`#F5D020`) y colores primarios saturados para la información de estado.
Esta estética se gestiona de forma centralizada mediante el **`ThemeManager`** de Godot, garantizando la coherencia visual.

### 4.4.2. Estructura de pantallas

- **Menú Principal (`MainMenu`):** Opciones jerarquizadas para seleccionar metas de puntos (11, 16, 21), ranking y ajustes.
- **Ajustes y Reglas (`SettingsScreen`):** Unificada bajo un `TabContainer`, permite al usuario modificar su nombre, volúmenes, y consultar un manual interactivo del juego.
- **Tablero de Juego (`GameBoard`):** Área distribuida en cruz, emulando la disposición física de los jugadores en una mesa real.
- **HUD:** Paneles semitransparentes en los bordes que muestran el triunfo vigente, las bazas acumuladas, el marcador global y la apuesta activa sin tapar el tapete.

### 4.4.3. Feedback visual y animaciones (Tweening)

Se hace un uso intensivo del sistema **`Tween`** de Godot 4:
1. **Efectos de *Hover*:** Al pasar el cursor, la carta se eleva suavemente y aumenta su escala un 8%, usando una variable de escala base (`_base_scale`) para evitar acumulaciones de error.
2. **Sacudida de error (*Shake*):** Si el jugador intenta jugar una carta ilegal, la carta ejecuta una rápida sacudida lateral y regresa a su posición, proporcionando un *feedback* negativo inmediato.
3. **Flujo de cartas:** La recolección de bazas se realiza mediante animaciones parabólicas e interpolación de opacidad (*fade-out*).

## 4.5. Inteligencia Artificial

El agente de IA (`AIPlayer`) expone dos métodos principales: `choose_card()` y `choose_bet()`. 
Aplica heurísticas de juego priorizando salidas fuertes (As o Tres), descartes de poco valor si el compañero está ganando la baza, y estrategias de "mínima ganadora" si el equipo rival va ganando. Para las apuestas, cuenta las "cartas fuertes" en su mano y evalúa el riesgo antes de declarar Solo o Cuatrola.

## 4.6. Persistencia de Datos y Backend

### 4.6.1. Almacenamiento local (DataManager)

Se implementó el gestor `DataManager` para serializar la configuración a disco usando `ConfigFile` (`user://`). Expone una API transparente (`get_config()` y `set_config()`) que asegura la lectura y escritura eficiente del perfil del jugador y sus preferencias.

### 4.6.2. Integración con la nube (Firebase Firestore)

Para el sistema de ranking online, se configuró la comunicación exclusiva a través de la API REST oficial de Firebase mediante el nodo `HTTPRequest`. El `FirebaseManager` ensambla documentos JSON con puntuaciones, gestiona cabeceras y emite señales sin bloquear los FPS del juego.
