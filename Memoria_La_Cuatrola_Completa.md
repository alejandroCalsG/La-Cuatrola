# MEMORIA DEL PROYECTO INTERMODULAR
## Ciclo Formativo de Grado Superior en Desarrollo de Aplicaciones Multiplataforma

---

**Alumno:** Alejandro Cals González  
**Centro educativo:** IES Gabriel García Márquez  
**Tutor del proyecto:** [Nombre del tutor]  
**Título del proyecto:** Juego de cartas 2D multiplataforma desarrollado con Godot Engine: La Cuatrola  
**Curso académico:** 2025–2026  
**Fecha de presentación:** [Fecha]

---

*[Nota al alumno: Este documento contiene los Capítulos 1, 2 y 3 en su versión académica. Revisa, personaliza y añade los datos que se indican entre corchetes antes de la entrega.]*

---

---

# CAPÍTULO 1. JUSTIFICACIÓN DEL PROYECTO

## 1.1. Contexto y motivación

El presente Proyecto de Fin de Ciclo surge en el marco del módulo de Proyecto Intermodular del Ciclo Formativo de Grado Superior en Desarrollo de Aplicaciones Multiplataforma (DAM), con el propósito de integrar y demostrar las competencias técnicas, metodológicas y transversales adquiridas a lo largo de la formación. La elección del proyecto no responde únicamente a criterios académicos, sino también a una motivación personal y profesional fundamentada en la convergencia de dos ámbitos de gran proyección en la industria tecnológica actual: el desarrollo de videojuegos y la ingeniería de software multiplataforma.

La industria global del videojuego ha experimentado un crecimiento sostenido en la última década, consolidándose como uno de los sectores de entretenimiento con mayor facturación a nivel mundial. Según el informe *Global Games Market Report 2024* de Newzoo, el mercado global de videojuegos superó los 184.000 millones de dólares en 2023, con una participación cada vez mayor de los juegos para dispositivos móviles y los títulos desarrollados por estudios independientes (*indie*). Este contexto profesional hace que la formación en herramientas de desarrollo de videojuegos de código abierto, como Godot Engine, sea especialmente relevante y pertinente para un técnico superior en DAM.

Por otra parte, los juegos de cartas de origen tradicional representan un subgénero de videojuego con una demanda consolidada y una audiencia fiel. La digitalización de juegos de mesa y cartas ha propiciado la aparición de numerosas plataformas exitosas (Hearthstone, Clash Royale, Solitaire Grand Harvest) que demuestran la viabilidad comercial y el interés sostenido del público en este tipo de propuestas. En el caso concreto de la **Cuatrola**, se trata de un juego de cartas español de notable complejidad estratégica —con su sistema de apuestas, jerarquías de palos dinámicas y mecánica de cánticos— que carece de una adaptación digital de calidad técnica y visual comparable a las producciones internacionales más reconocidas. Esta brecha constituye la oportunidad que justifica el presente proyecto.

## 1.2. Justificación tecnológica

La selección de las tecnologías que articulan el desarrollo de este proyecto no es arbitraria, sino que obedece a criterios técnicos, económicos y educativos bien fundamentados:

**Godot Engine 4.6** ha sido elegido como motor de desarrollo por ser una solución de código abierto (licencia MIT), multiplataforma, con un lenguaje de scripting nativo propio (GDScript) de sintaxis similar a Python, especialmente diseñado para el desarrollo ágil de juegos 2D. Su arquitectura basada en nodos y escenas facilita la aplicación de principios de Programación Orientada a Objetos (POO) y la separación de responsabilidades, competencias directamente vinculadas al módulo de *Programación* del ciclo DAM. A diferencia de motores como Unity o Unreal Engine, Godot no impone restricciones de licencia por ingresos generados, lo que lo convierte en una herramienta idónea tanto para proyectos formativos como para desarrollos comerciales de pequeña y mediana escala.

**Firebase Firestore** (mediante su API REST) ha sido seleccionado como solución de backend en la nube para gestionar el sistema de clasificación global (ranking online). Firebase es un Backend-as-a-Service (BaaS) de Google que permite implementar funcionalidades de base de datos en tiempo real, autenticación de usuarios y almacenamiento sin necesidad de gestionar infraestructura de servidor. Su integración mediante la API REST HTTP de Firestore es especialmente adecuada para motores de juego como Godot, que disponen de un módulo nativo de peticiones HTTP (`HTTPRequest`), evitando la dependencia de SDKs externos.

**SQLite y JSON** han sido adoptados como soluciones de persistencia local. SQLite permite almacenar el historial de partidas, estadísticas del jugador y configuraciones en una base de datos relacional embebida, sin requerir un servidor de base de datos independiente. JSON complementa esta solución para la exportación e importación de configuraciones y estados de partida guardados, dado que es un formato ampliamente compatible y de fácil serialización en GDScript.

**Git y GitHub** constituyen el sistema de control de versiones del proyecto, siguiendo la metodología de desarrollo basada en ramas (*feature branching*). Esta decisión es coherente con las prácticas profesionales del sector y con los contenidos del módulo de *Entornos de Desarrollo* del ciclo.

## 1.3. Relevancia formativa e interdisciplinariedad

El proyecto integra de manera transversal la práctica totalidad de los módulos del ciclo DAM, constituyendo así el demostrador idóneo de la formación recibida. La arquitectura modular del software, la implementación de patrones de diseño, la gestión de bases de datos locales y remotas, el diseño de interfaces de usuario y la metodología de desarrollo iterativa son todos ellos competencias adquiridas a lo largo del ciclo que encuentran su aplicación práctica directa en este proyecto.

Adicionalmente, el desarrollo de un videojuego de cartas con reglas complejas —como las de la Cuatrola— implica un desafío de modelado lógico de notable dificultad, ya que requiere la implementación de un motor de reglas capaz de gestionar jerarquías dinámicas de palos, validación de jugadas legales en tiempo real, sistemas de puntuación compuestos y una inteligencia artificial básica para los jugadores controlados por la máquina. Estos desafíos técnicos sitúan el proyecto en un nivel de complejidad apropiado para un trabajo de fin de ciclo de grado superior.

---

---

# CAPÍTULO 2. OBJETIVOS

## 2.1. Objetivo general

El objetivo general del presente proyecto es **diseñar, implementar y desplegar un videojuego de cartas 2D multiplataforma basado en el juego tradicional español "La Cuatrola"**, utilizando Godot Engine 4.6 con GDScript como tecnología principal de desarrollo, integrando sistemas de persistencia de datos tanto locales (SQLite/JSON) como remotos (Firebase Firestore mediante API REST), y aplicando principios de Programación Orientada a Objetos, patrones de diseño de software y metodologías de desarrollo propias de la ingeniería de software profesional.

## 2.2. Objetivos específicos

Con el fin de articular y desglosar el objetivo general en metas concretas, verificables y medibles, se establecen los siguientes objetivos específicos:

**OE-01 — Modelado del dominio del juego:**  
Diseñar e implementar un modelo de datos en GDScript que represente con fidelidad todos los elementos del juego de la Cuatrola: baraja española de 20 cartas, jerarquías de rango y de palo, manos de jugadores, estado de la baza en curso y configuración de partida.

**OE-02 — Motor de reglas:**  
Desarrollar un motor de reglas que valide las jugadas de los cuatro jugadores en tiempo real, aplicando correctamente las obligaciones de asistir, montar y fallar definidas en las reglas oficiales del juego.

**OE-03 — Sistema de apuestas y cánticos:**  
Implementar el sistema de apuestas (Paso, Solo, Cuatrola y Quintola) con sus restricciones de validación, y el sistema de cánticos (cantadas 20 y 40), incluyendo la detección automática de condiciones y la aplicación de puntos correspondientes.

**OE-04 — Sistema de puntuación completo:**  
Implementar el sistema de puntuación de mano (suma de puntos por cartas, cánticos y bonus de últimas) y de partida (acumulación de puntos, condición de fin de partida a 11, 16 o 21 puntos), incluyendo las variantes de puntuación en apuestas de Cuatrola y Quintola.

**OE-05 — Inteligencia Artificial:**  
Implementar un agente de inteligencia artificial básico que permita al jugador humano enfrentarse a oponentes controlados por la máquina, capaz de seleccionar jugadas legales y tomar decisiones de apuesta de acuerdo con una estrategia simple pero funcional.

**OE-06 — Interfaz de usuario 2D:**  
Diseñar e implementar una interfaz de usuario intuitiva, visualmente atractiva y adaptada a múltiples resoluciones de pantalla, que permita al jugador interactuar con el juego de forma fluida en plataformas de escritorio (PC/Mac/Linux) y dispositivos Android.

**OE-07 — Persistencia local:**  
Implementar un sistema de almacenamiento local de datos de partida, historial de resultados y configuraciones de usuario mediante SQLite y/o JSON, garantizando la integridad y la recuperabilidad de los datos entre sesiones de juego.

**OE-08 — Integración con Firebase:**  
Integrar la aplicación con Firebase Firestore mediante su API REST para la gestión de un sistema de clasificación global (ranking online), implementando las operaciones de lectura y escritura necesarias a través del nodo `HTTPRequest` de Godot.

**OE-09 — Exportación multiplataforma:**  
Exportar el proyecto para las plataformas objetivo (Windows PC y Android) utilizando las plantillas de exportación de Godot 4.6, verificando el correcto funcionamiento en ambas plataformas y documentando el proceso de despliegue.

**OE-10 — Documentación técnica:**  
Elaborar la presente memoria técnica del proyecto conforme a los requisitos académicos establecidos, documentando la arquitectura del sistema, las decisiones de diseño adoptadas, los problemas encontrados y las soluciones implementadas, así como los resultados de las pruebas realizadas.

---

---

# CAPÍTULO 3. INTRODUCCIÓN

## 3.1. Descripción del proyecto

El presente proyecto consiste en el desarrollo completo de un videojuego de cartas 2D basado en el juego tradicional español **La Cuatrola**. Se trata de un juego para cuatro jugadores divididos en dos parejas, que utiliza una baraja española reducida de veinte cartas (ases, treses, sotas, caballos y reyes de los cuatro palos: oros, copas, espadas y bastos). La complejidad del juego reside en su sistema de jerarquías dinámicas de palos —el palo de triunfo se establece en cada mano mediante la última carta repartida—, en su mecánica de apuestas con tres niveles de compromiso (Solo, Cuatrola y Quintola), y en el sistema de cánticos que otorga puntos adicionales al jugador que posea el rey y el caballo de un mismo palo.

El juego ha sido desarrollado íntegramente con **Godot Engine 4.6 Stable** y su lenguaje de scripting nativo **GDScript**, adoptando una arquitectura modular que separa la lógica de negocio del juego de la capa de presentación visual, siguiendo los principios de la Programación Orientada a Objetos y los patrones de diseño del desarrollo de software profesional.

## 3.2. Tecnologías utilizadas

### 3.2.1. Godot Engine 4.6 y GDScript

**Godot Engine** es un motor de desarrollo de videojuegos de código abierto, publicado bajo la licencia MIT, que proporciona un entorno de desarrollo integrado (IDE) completo con soporte para renderizado 2D y 3D, sistema de física, audio, animaciones, interfaz de usuario y exportación a múltiples plataformas. En su versión 4.x, Godot incorpora el nuevo motor de renderizado **Vulkan**, mejoras sustanciales en el sistema de animaciones y un compilador GDScript refactorizado con tipado estático opcional, lo que lo sitúa como una alternativa competitiva frente a motores de mayor trayectoria comercial.

El paradigma de programación de Godot se basa en la **arquitectura de escenas y nodos**: cada elemento del juego (personaje, pantalla, objeto, componente de interfaz) se representa como un nodo, y los nodos se agrupan en escenas jerárquicas reutilizables. Esta arquitectura facilita la aplicación de principios como la composición sobre la herencia, la reutilización de componentes y la separación de responsabilidades.

**GDScript** es un lenguaje de programación de alto nivel, dinámicamente tipado (con soporte opcional de tipado estático desde Godot 4), con una sintaxis similar a Python. Su integración nativa con el motor lo hace especialmente eficiente para el desarrollo de lógica de juego, al tiempo que reduce la curva de aprendizaje respecto a lenguajes como C++.

### 3.2.2. Firebase Firestore (API REST)

**Firebase** es una plataforma de desarrollo de aplicaciones de Google que proporciona un conjunto de servicios en la nube bajo el paradigma Backend-as-a-Service (BaaS). En el contexto de este proyecto, se ha utilizado específicamente **Cloud Firestore**, la base de datos NoSQL de Firebase orientada a documentos, para implementar el sistema de clasificación global del juego.

La integración con Godot se ha realizado mediante la **API REST de Firestore**, que expone los datos mediante el protocolo HTTP/HTTPS y utiliza JSON como formato de intercambio. Este enfoque, en lugar de emplear un SDK nativo de Firebase, ha sido deliberadamente elegido por su independencia respecto a plataformas y su compatibilidad directa con el nodo `HTTPRequest` de Godot, que gestiona las peticiones HTTP de forma asíncrona sin bloquear el hilo principal del juego.

### 3.2.3. SQLite y JSON (Persistencia local)

Para la persistencia de datos en el dispositivo del usuario, se ha adoptado una estrategia de doble capa:

**SQLite** es un motor de base de datos relacional embebido, de dominio público, que almacena la base de datos completa en un único archivo binario. Su integración en Godot se realiza mediante el plugin `godot-sqlite` (GDExtension), que proporciona un API de acceso a SQLite desde GDScript. SQLite se emplea para almacenar el historial de partidas, las estadísticas del jugador local y los registros de puntuaciones.

**JSON** (JavaScript Object Notation) es un formato de intercambio de datos ligero y legible por humanos, ampliamente utilizado en el desarrollo de software moderno. En este proyecto, JSON se utiliza para la serialización de configuraciones de usuario y para el sistema de guardado rápido del estado de una partida en curso, aprovechando las funciones nativas de serialización/deserialización que proporciona GDScript (`JSON.stringify()` y `JSON.parse()`).

### 3.2.4. Git y GitHub

**Git** es el sistema de control de versiones distribuido estándar de facto en la industria del desarrollo de software. Su uso en el proyecto permite el seguimiento histórico de todos los cambios realizados en el código fuente, la posibilidad de revertir a estados anteriores del proyecto en caso de error, y la gestión estructurada del desarrollo mediante la estrategia de ramas por característica (*feature branching*).

**GitHub** actúa como repositorio remoto centralizado, proporcionando además funcionalidades de gestión del proyecto como el seguimiento de incidencias (*issues*), la documentación mediante el archivo README y, potencialmente, la integración continua mediante GitHub Actions para la automatización de compilaciones de exportación.

## 3.3. Relación con los módulos del ciclo DAM

El proyecto integra competencias de los siguientes módulos del Ciclo Formativo de Grado Superior en Desarrollo de Aplicaciones Multiplataforma:

| Módulo del Ciclo | Aplicación en el Proyecto |
|---|---|
| **Programación** | GDScript con POO: clases, herencia, encapsulamiento, interfaces |
| **Acceso a Datos** | SQLite (local), Firebase Firestore REST API (remoto), JSON |
| **Desarrollo de Interfaces** | Diseño de UI 2D en Godot: Control nodes, temas, animaciones |
| **Programación Multimedia** | Integración de sprites, audio, animaciones y efectos visuales |
| **Entornos de Desarrollo** | Git/GitHub, estructura de proyecto, depuración en Godot IDE |
| **Sistemas de Gestión Empresarial** | Análisis de costes, planificación de fases, documentación técnica |
| **Programación de Servicios y Procesos** | Peticiones HTTP asíncronas a Firebase REST API |
| **Desarrollo de Aplicaciones Multiplataforma** | Exportación a PC (Windows) y Android desde Godot 4.6 |

## 3.4. Descripción de las reglas del juego

*[Esta sección describe las reglas de La Cuatrola tal como han sido implementadas, constituyendo el documento de referencia funcional del sistema.]*

La Cuatrola se juega con una **baraja española reducida de 20 cartas**, compuesta por cinco rangos (As, Tres, Sota, Caballo y Rey) en cuatro palos (Oros, Copas, Espadas y Bastos). La partida enfrenta a cuatro jugadores organizados en dos parejas, con el objetivo de alcanzar una puntuación objetivo pactada (habitualmente 21 puntos) antes que la pareja rival.

Cada **mano** de juego se desarrolla en tres fases secuenciales: (1) **reparto**, en el que el jugador repartidor distribuye las 20 cartas una a una —revelando la última para establecer el palo de triunfo—; (2) **ronda de apuestas**, en la que los jugadores, comenzando por el jugador *mano*, pueden plantear apuestas de Solo, Cuatrola o Quintola; y (3) **juego de bazas**, en el que se disputan las cinco bazas de la mano conforme a las reglas de asistencia, montaje y fallo.

La **jerarquía de cartas** dentro de un mismo palo, de mayor a menor, es: As, Tres, Rey, Caballo y Sota. La **jerarquía de palos** es dinámica: el palo de triunfo prevalece sobre todos; el palo de salida (el palo de la primera carta jugada en cada baza) prevalece sobre los dos palos restantes; y los dos palos que no son ni triunfo ni palo de salida son equivalentes entre sí en lo que respecta a ganar la baza.

Las **apuestas** modifican la modalidad de cómputo de la mano: en ausencia de apuesta o con apuesta de Solo, la pareja ganadora es aquella que acumule más puntos de carta (considerando los valores numéricos de cada carta) más los puntos de cánticos. Si existe una apuesta de Cuatrola o Quintola, el criterio de victoria es exclusivamente el número de bazas ganadas por el jugador apostante (cuatro o cinco respectivamente), y solo juega con sus propias cartas, con el compañero como mero espectador.

Los **cánticos** permiten obtener puntos adicionales cuando un jugador posee simultáneamente el Rey y el Caballo de un mismo palo: 40 puntos si se trata del palo de triunfo, y 20 puntos si corresponde a cualquier otro palo. Los cánticos deben declararse en el momento de ganar una baza y no son aplicables en manos con apuesta de Cuatrola o Quintola.

La **puntuación de mano** se determina sumando los puntos de cartas de las bazas ganadas más los puntos de cánticos de cada pareja, añadiendo 10 puntos adicionales a la pareja que gane la última baza. La pareja con mayor puntuación gana la mano y suma un punto de partida (o dos si el total supera los 100 puntos en la mano, o dos si existe apuesta de Solo ganada). La **partida finaliza** cuando una pareja alcanza o supera la puntuación objetivo.

---

*[Fin del Capítulo 3 — Los capítulos 4, 5, 6, 7, 8 y 9 se redactarán progresivamente en las siguientes fases.]*


# CAPÍTULO 4. METODOLOGÍA Y DESARROLLO DEL PROYECTO

---

## 4.1. Metodología de desarrollo

El presente proyecto ha sido desarrollado siguiendo una **metodología iterativa e incremental** inspirada en los principios ágiles, adaptada a las necesidades y plazos propios de un proyecto académico individual. El ciclo de desarrollo se ha organizado en diez fases secuenciales, cada una de las cuales ha producido entregables técnicos verificables (código funcional) y entregables documentales (secciones de la presente memoria), garantizando así un avance constante y medible a lo largo del proyecto.

La herramienta de control de versiones empleada ha sido **Git**, con repositorio remoto en **GitHub**. Cada fase del proyecto se ha desarrollado en una rama de característica (*feature branch*), que se ha integrado en la rama principal (`main`) mediante *pull requests* tras superar una revisión propia basada en los criterios de calidad establecidos al inicio del proyecto: código limpio, documentado, sin errores de compilación y con la funcionalidad esperada operativa.

---

## 4.2. Arquitectura del sistema

### 4.2.1. Principios de diseño

La arquitectura del proyecto se ha diseñado aplicando los principios SOLID de la ingeniería de software y los patrones de diseño más adecuados para el contexto de un motor de juego basado en nodos y señales como Godot Engine:

- **Principio de Responsabilidad Única (SRP):** Cada clase o script tiene una única responsabilidad bien definida. La clase `Card` encapsula únicamente los datos y el comportamiento de una carta; `GameRules` valida exclusivamente la legalidad de las jugadas; `ScoringSystem` calcula únicamente la puntuación. Ninguna clase mezcla lógica de dominio con lógica de presentación.

- **Principio Abierto/Cerrado (OCP):** Los sistemas de puntuación, apuestas e inteligencia artificial están diseñados para ser extensibles (añadir nuevas modalidades de juego o estrategias de IA) sin necesidad de modificar el código existente.

- **Separación de responsabilidades (capas):** El proyecto está organizado en tres capas claramente diferenciadas:
  1. **Capa de dominio** (`scripts/core/`): lógica pura del juego, sin referencias a la UI.
  2. **Capa de aplicación** (`scripts/managers/`): coordinación entre subsistemas, FSM.
  3. **Capa de presentación** (`scripts/ui/`): representación visual y entrada del usuario.

### 4.2.2. Patrón Singleton (Autoload)

Godot 4 proporciona el mecanismo de **Autoload** para implementar el patrón Singleton de forma nativa. Los gestores globales del proyecto (`GameManager`, `AudioManager`, `DataManager`, `FirebaseManager`) se registran como Autoloads en `project.godot`, lo que los hace accesibles desde cualquier script sin necesidad de referencias directas entre nodos:

```gdscript
[autoload]
GameManager="*res://scripts/managers/GameManager.gd"
AudioManager="*res://scripts/managers/AudioManager.gd"
DataManager="*res://scripts/managers/DataManager.gd"
FirebaseManager="*res://scripts/managers/FirebaseManager.gd"
```

### 4.2.3. Patrón Observer mediante Señales de Godot

La comunicación entre la lógica de juego y la capa de presentación se realiza íntegramente mediante el sistema de **Señales** de Godot, que implementa el patrón Observer de forma desacoplada. El `GameManager` emite señales ante cada evento relevante del juego; los controladores de UI (`GameBoardController`, `HUDController`) se suscriben a estas señales y reaccionan actualizando la interfaz. Este diseño garantiza que la lógica de dominio nunca tiene dependencias directas de la UI:

```gdscript
# En GameManager.gd — definición de señales
signal hand_started(trump_card: Card, dealer_index: int)
signal card_played(player_index: int, card: Card)
signal trick_completed(winner_index: int, trick: Trick)
signal hand_scored(team_a_gain: int, team_b_gain: int, team_a_total: int, team_b_total: int)

# En GameBoardController.gd — suscripción a señales
func _connect_game_manager_signals() -> void:
    GameManager.hand_started.connect(_on_hand_started)
    GameManager.card_played.connect(_on_card_played)
    GameManager.trick_completed.connect(_on_trick_completed)
```

### 4.2.4. Máquina de Estados Finitos (FSM)

El flujo de la partida se gestiona mediante una **Máquina de Estados Finitos** implementada en `GameManager.gd`. La FSM cuenta con siete estados bien definidos, y las transiciones entre ellos se producen de forma determinista en respuesta a eventos del juego:

```
MENU → SETUP → DEALING → BETTING → PLAYING → TRICK_RESOLUTION
TRICK_RESOLUTION → PLAYING       (si quedan bazas en la mano)
TRICK_RESOLUTION → HAND_SCORING  (si la mano ha terminado)
HAND_SCORING → DEALING           (si la partida continúa)
HAND_SCORING → GAME_OVER         (si un equipo alcanza la meta)
```

La implementación utiliza una propiedad con setter que emite automáticamente la señal de cambio de estado, y un método `_transition_to()` con un bloque `match` que invoca el método de entrada del nuevo estado:

```gdscript
var current_state: GameState = GameState.MENU:
    set(value):
        current_state = value
        game_state_changed.emit(value)

func _transition_to(new_state: GameState) -> void:
    current_state = new_state
    match new_state:
        GameState.DEALING:          _on_enter_dealing()
        GameState.BETTING:          _on_enter_betting()
        GameState.PLAYING:          _on_enter_playing()
        GameState.TRICK_RESOLUTION: _on_enter_trick_resolution()
        GameState.HAND_SCORING:     _on_enter_hand_scoring()
        GameState.GAME_OVER:        _on_enter_game_over()
```

---

## 4.3. Implementación del modelo de datos

### 4.3.1. Clase Card

La clase `Card` constituye la unidad atómica del sistema. Está implementada como una clase de dominio pura (no hereda de `Node`) con dos atributos principales: `suit` (palo) y `rank` (rango), ambos definidos mediante enumeraciones de GDScript para garantizar la seguridad de tipos:

```gdscript
enum Suit { OROS = 0, COPAS = 1, ESPADAS = 2, BASTOS = 3 }

enum Rank {
    SOTA = 0,    ## Jerarquía más baja
    CABALLO = 1,
    REY = 2,
    TRES = 3,
    AS = 4       ## Jerarquía más alta
}
```

El valor entero del enum `Rank` se aprovecha directamente como valor de jerarquía, simplificando la lógica de comparación. El método `beats()` calcula el poder efectivo de cada carta en el contexto de la baza (con triunfo y palo de salida dinámicos) y devuelve un resultado booleano:

```gdscript
func beats(other: Card, trump_suit: Suit, lead_suit: Suit) -> bool:
    return _effective_power(trump_suit, lead_suit) > other._effective_power(trump_suit, lead_suit)

func _effective_power(trump_suit: Suit, lead_suit: Suit) -> int:
    if suit == trump_suit:   return 100 + rank  ## Triunfo: poder 100-104
    elif suit == lead_suit:  return  10 + rank  ## Palo salida: poder 10-14
    else:                    return       rank   ## Otro palo: poder 0-4
```

El sistema de potencias garantiza que cualquier triunfo (mínimo 100) supera a cualquier carta del palo de salida (máximo 14), y que cualquier carta del palo de salida supera a cualquier carta de otro palo (máximo 4). Esta solución evita la necesidad de comparaciones condicionales anidadas.

### 4.3.2. Carga de sprites por clave

Los archivos PNG de las cartas siguen la convención de nombres `{numero}_{palo}.png`, donde el número corresponde a la numeración de la baraja española estándar (As=1, Tres=3, Sota=10, Caballo=11, Rey=12). El método `get_sprite_key()` de `Card` genera automáticamente la clave correcta:

```gdscript
const RANK_NUMBERS: Dictionary = {
    Rank.AS: 1, Rank.TRES: 3, Rank.SOTA: 10, Rank.CABALLO: 11, Rank.REY: 12
}

func get_sprite_key() -> String:
    return "%d_%s" % [RANK_NUMBERS[rank], SUIT_NAMES[suit].to_lower()]
    ## Ejemplos: "1_oros", "10_copas", "12_espadas"
```

---

## 4.4. Implementación del motor de reglas

### 4.4.1. Validación de jugadas (GameRules)

El motor de reglas de La Cuatrola es la pieza más crítica del sistema desde el punto de vista de la corrección funcional. La clase estática `GameRules` implementa el árbol de decisión de las tres obligaciones del juego:

**Árbol de decisión:**

```
¿Es la primera carta de la baza?
├── SÍ → Cualquier carta es válida
└── NO → ¿Tiene carta del palo de salida?
         ├── SÍ (ASISTIR) → La carta debe ser del palo de salida
         │                   ¿Tiene cartas del palo que monten?
         │                   ├── SÍ (MONTAR) → Debe jugar una que monte
         │                   └── NO          → Asiste libremente
         └── NO → ¿Tiene triunfo Y el palo de salida no es triunfo?
                  ├── SÍ (FALLAR) → Debe jugar triunfo
                  │                  ¿Tiene triunfo que monte?
                  │                  ├── SÍ → Debe fallar montando
                  │                  └── NO → Falla libremente
                  └── NO → Puede jugar cualquier carta
```

La implementación en GDScript refleja fielmente este árbol:

```gdscript
static func is_legal_play(card: Card, hand: Hand, trick: Trick, trump_suit: Card.Suit) -> bool:
    if trick.played_cards.is_empty():
        return true  # Primera carta: libre

    var lead_suit: Card.Suit = trick.lead_suit
    var best_card: Card = trick.get_best_card(trump_suit)

    if hand.has_suit(lead_suit):
        if card.suit != lead_suit:
            return false  # Debe asistir
        var mountable := hand.get_mounting_cards_of_suit(lead_suit, best_card, trump_suit, lead_suit)
        if not mountable.is_empty():
            return card in mountable  # Debe montar
        return true

    if hand.has_suit(trump_suit) and lead_suit != trump_suit:
        if card.suit != trump_suit:
            return false  # Debe fallar
        var trump_mountable := hand.get_mounting_cards_of_suit(trump_suit, best_card, trump_suit, lead_suit)
        if not trump_mountable.is_empty():
            return card in trump_mountable  # Debe fallar montando
        return card.suit == trump_suit

    return true  # Sin palo de salida ni triunfo útil
```

### 4.4.2. Evaluación de bazas (TrickEvaluator)

La determinación del ganador de cada baza se delega en la clase estática `TrickEvaluator`, que itera sobre las cartas en el orden en que fueron jugadas y aplica el método `beats()` de la clase `Card`:

```gdscript
static func evaluate(trick: Trick, trump_suit: Card.Suit) -> int:
    var best_player: int  = -1
    var best_card:   Card = null
    for player_index: int in trick.play_order:
        var card: Card = trick.played_cards[player_index]
        if best_card == null or card.beats(best_card, trump_suit, trick.lead_suit):
            best_card   = card
            best_player = player_index
    return best_player
```

---

## 4.5. Sistema de apuestas

El sistema de apuestas se implementa en la clase `BettingSystem`, instanciada por el `GameManager` al inicio de cada mano. La clase gestiona el turno de apuesta (orden antihorario comenzando por el jugador *mano*) y valida cada apuesta contra dos restricciones:

1. **Restricción de valor:** la apuesta debe superar a la apuesta vigente.
2. **Restricción de puntuación:** si el equipo tiene 17 o más puntos, no puede realizar una apuesta que, sumando el premio, lleve su puntuación por encima de la meta.

```gdscript
func can_place_bet(player_index: int, bet: BetType) -> bool:
    if bet == BetType.PASO:
        return true
    if bet <= current_bet:
        return false
    var team_score: int = _team_scores[player_index % 2]
    if team_score >= RESTRICTION_THRESHOLD:  # 17
        if team_score + BET_POINTS[bet] > _game_target:
            return false
    return true
```

Cuando existe una apuesta de Cuatrola o Quintola, el `ScoringSystem` ignora los puntos de carta y resuelve la mano exclusivamente por el número de bazas ganadas por el apostante.

---

## 4.6. Sistema de cánticos

Los cánticos se detectan al inicio de cada mano mediante la clase `SingingSystem`, que analiza la mano del jugador en busca de pares Rey+Caballo. El orden de prioridad (las 40 antes que las 20) y la restricción de que solo pueden realizarse al ganar una baza están implementadas en la lógica de `HUDController` y `GameManager` de forma coordinada.

Un detalle de implementación importante: los cánticos no están disponibles cuando hay una apuesta de Cuatrola o Quintola activa, condición que se evalúa en el constructor de `SingingSystem`:

```gdscript
func _init(trump_suit: Card.Suit, is_trick_bet_active: bool) -> void:
    _trump_suit      = trump_suit
    _singing_blocked = is_trick_bet_active
```

---

## 4.7. Sistema de puntuación

La clase estática `ScoringSystem` centraliza toda la lógica de puntuación, diferenciando los tres escenarios posibles al cierre de cada mano:

| Escenario | Criterio de victoria | Premio al ganador |
|---|---|---|
| Sin apuesta | Más puntos de carta + cánticos | +1 pt (o +2 si total > 100 pts) |
| Apuesta Solo | Más puntos de carta + cánticos | +2 pts |
| Cuatrola | Ganar 4 de las 5 bazas | +4 pts |
| Quintola | Ganar las 5 bazas | +5 pts |

El bonus de "las últimas" (+10 puntos de carta a quien gana la última baza) se aplica en `GameManager._on_enter_trick_resolution()` y queda incluido en `hand_card_points` antes de llamar a `ScoringSystem.score_hand()`. En caso de empate exacto a puntos de carta, gana la pareja que tiene el bonus de últimas, dado que su suma total será 10 puntos superior.

---

## 4.8. Inteligencia Artificial

El agente de inteligencia artificial está implementado como una clase estática (`AIPlayer`) que expone dos métodos principales: `choose_card()` para seleccionar qué carta jugar y `choose_bet()` para decidir la apuesta.

### 4.8.1. Estrategia de juego de carta

La IA aplica las siguientes heurísticas, en orden de prioridad:

1. **Primera carta de la baza (salida):** preferir As o Tres de un palo no-triunfo para capturar puntos. Solo sale de triunfo si no hay otra opción.
2. **Seguimiento con compañero ganando:** descartar la carta de menor valor de puntos para preservar las cartas fuertes.
3. **Seguimiento con rival ganando:** ganar la baza con la carta de menor poder que supere la mejor del tapete (estrategia mínima ganadora). Si no puede ganar, descarta la de menor valor.

### 4.8.2. Estrategia de apuesta

La IA evalúa la calidad de su mano contando las "cartas fuertes" (Ases, Treses y triunfos de rango alto) y decide la apuesta en función de ese recuento, respetando siempre las restricciones de validación del `BettingSystem`.

---

## 4.9. Capa de presentación visual

### 4.9.1. Integración de assets gráficos

Las cartas del juego están representadas mediante sprites PNG con la convención de nombres `{numero}_{palo}.png`. El `CardVisualController` carga la textura correspondiente a cada carta en tiempo de ejecución usando `load()`, aprovechando la clave generada por `Card.get_sprite_key()`. Las animaciones de movimiento de cartas (jugar al tapete, recoger bazas) se implementan con el sistema `Tween` de Godot 4, que permite interpolaciones suaves sin bloquear el hilo principal.

### 4.9.2. Compatibilidad táctil y PC

El `CardVisualController` detecta tanto eventos de ratón (`InputEventMouseButton`) como eventos de pantalla táctil (`InputEventScreenTouch`), garantizando una experiencia de uso equivalente en PC (Windows) y Android sin necesidad de código diferenciado por plataforma.

---

## 4.10. Problemas encontrados y soluciones adoptadas

| Problema | Causa | Solución adoptada |
|---|---|---|
| Incompatibilidad del addon CGF de db0 con Godot 4.x | El addon fue desarrollado para Godot 3 y no tiene port oficial a Godot 4 | Se optó por implementar la capa visual con nodos nativos de Godot 4 (Sprite2D, Area2D, Tween) y el "Card Framework" del AssetLib compatible con Godot 4 |
| Ambigüedad en la regla de "montar" cuando hay empate de poder | La regla indica montar "si se puede", pero no especifica qué hacer con cartas del mismo rango | Se implementó que la obligación de montar aplica solo si hay carta del mismo palo de salida que supere estrictamente la mejor del tapete |
| Gestión asíncrona de peticiones HTTP en Firebase | Godot 4 no bloquea en peticiones HTTP; la respuesta llega en un callback | Se implementó un enum `_RequestType` en `FirebaseManager` para distinguir el tipo de operación pendiente al procesar la respuesta |
| Retardo de IA para no parecer instantánea | La IA calculaba y jugaba en el mismo frame, dando sensación de juego no natural | Se añadió un `SceneTreeTimer` de 0.8 segundos configurable antes de cada jugada de la IA |

---

*[Fin del Capítulo 4 — Los capítulos 5, 6, 7, 8 y 9 se redactarán en las fases siguientes.]*


# CAPÍTULO 5. DISEÑO DE INTERFAZ Y EXPERIENCIA DE USUARIO (UI/UX)

---

## 5.1. Paradigma visual y temática

El diseño visual de "La Cuatrola" se ha concebido bajo la premisa de ofrecer una experiencia inmersiva, elegante y moderna, alejándose de los prototipos genéricos de los juegos de mesa de interfaz plana. Se ha optado por una **paleta de colores oscura** (tonos azul noche y grises carbón) contrastada fuertemente con **acentos dorados** (`#F5D020`) y colores primarios saturados para la información de estado (el palo de triunfo y las puntuaciones).

Esta estética se gestiona de forma centralizada mediante el **`ThemeManager`** de Godot, que inyecta dinámicamente propiedades de estilo (fuentes, colores, márgenes y texturas de paneles) a través del árbol principal de la escena (`get_tree().root.theme`). Este enfoque evita la duplicación de configuraciones manuales en los nodos de la interfaz y garantiza la coherencia visual a lo largo de todas las pantallas del juego.

## 5.2. Estructura de pantallas e interacción

La navegación de la aplicación se articula en torno a escenas independientes que representan los estados principales de la experiencia de usuario:

- **Menú Principal (`MainMenu`):** Punto de entrada de la aplicación. Presenta opciones claras y jerarquizadas mediante botones de gran tamaño para seleccionar la meta de puntos de la partida (11, 16 o 21 puntos), acceder al ranking, leer las reglas y configurar los ajustes.
- **Ajustes y Reglas (`SettingsScreen`):** Unificada bajo un sistema de pestañas (`TabContainer`), esta pantalla permite al usuario modificar su nombre, ajustar volúmenes y cambiar a pantalla completa, a la vez que le permite consultar en detalle un manual interactivo del juego con textos formateados mediante `RichTextLabel` (BBCode).
- **Tablero de Juego (`GameBoard`):** La pantalla principal de interacción. El diseño distribuye el área de juego en cruz, con el jugador local en la parte inferior, el compañero en la superior, y los rivales en los laterales, emulando la disposición física de los jugadores en una mesa real.
- **HUD y Paneles Informativos:** La información crítica —como el triunfo vigente, las bazas acumuladas, el marcador global y la apuesta activa— se mantiene permanentemente visible en paneles semitransparentes en los bordes de la pantalla, evitando interferir con el área de juego de cartas.

## 5.3. Feedback visual y animaciones (Tweening)

La retroalimentación visual es esencial para comunicar el estado del juego y la validez de las acciones del usuario. Para ello, se ha hecho un uso intensivo del sistema **`Tween`** de Godot 4, evitando cambios de estado abruptos:

1. **Efectos de *Hover*:** Al pasar el cursor o mantener pulsada una carta jugable, esta se eleva suavemente (desplazamiento en el eje Y) y aumenta su escala un 8%, indicando que está lista para ser jugada. Se utiliza una variable de escala base (`_base_scale`) para evitar acumulaciones de error en transiciones interrumpidas.
2. **Sacudida de error (*Shake*):** Si el jugador intenta jugar una carta ilegal (por ejemplo, no asistiendo cuando tiene obligación de hacerlo), la carta ejecuta una rápida sacudida lateral (4 *frames* alternados) y regresa a su posición, proporcionando un *feedback* negativo inmediato sin interrumpir el flujo de juego.
3. **Flujo de cartas:** La recolección de bazas ganadas y el reparto de cartas se realizan mediante animaciones parabólicas e interpolación de opacidad (*fade-out*), limpiando el tapete de forma fluida.

---

# CAPÍTULO 6. PERSISTENCIA DE DATOS Y BACKEND

---

## 6.1. Almacenamiento local (DataManager)

Para el guardado de ajustes de usuario (volumen, nombre de perfil, preferencias de pantalla), se ha optado por implementar un gestor de persistencia propio llamado **`DataManager`**. Este sistema serializa la configuración a disco en formato JSON o directamente empleando la clase `ConfigFile` nativa de Godot, escribiendo en la ruta del usuario (`user://`).

El acceso a estos datos es transparente para el resto de la aplicación, exponiendo una API simple (`DataManager.get_config()` y `DataManager.set_config()`). Al instanciarse como un Autoload, asegura que la lectura del disco se realice únicamente al inicio, manteniendo una caché en memoria durante la ejecución.

## 6.2. Integración con la nube (Firebase Firestore)

La competitividad es un factor clave en los juegos de cartas. Por ello, el proyecto contempla la integración con **Firebase Firestore** para mantener un *ranking* online global. La comunicación se realiza exclusivamente a través de la API REST oficial de Firebase, utilizando el nodo `HTTPRequest` de Godot de manera asíncrona.

El **`FirebaseManager`** se encarga de:
- Ensamblar los documentos JSON con las puntuaciones y nombres de usuario.
- Gestionar las cabeceras HTTP y resolver las URIs del proyecto de Firebase.
- Emitir señales (`ranking_loaded`, `score_submitted`) una vez finalizada la comunicación con el servidor, para que la interfaz de usuario actualice las tablas de líderes sin bloquear el rendimiento general (FPS) del juego.

---

# CAPÍTULO 7. PRUEBAS Y VALIDACIÓN

---

## 7.1. Batería de pruebas del motor de reglas

Dada la complejidad del árbol de decisión para validar jugadas en la Cuatrola, el componente `GameRules` fue sometido a pruebas exhaustivas para cubrir los casos límite:
- **Asistencia forzada:** Verificar que el sistema rechaza jugar triunfo u otro palo si el jugador dispone del palo de salida en su mano.
- **Montaje forzado:** Asegurar que, si el usuario tiene una carta del mismo palo superior a la de la mesa, el sistema le obliga a jugarla, impidiéndole jugar una carta menor de ese mismo palo.
- **Fallo forzado:** Comprobar que, careciendo del palo de salida pero teniendo triunfo, el usuario está obligado a fallar.

Se generaron situaciones simuladas en código donde el método estático `is_legal_play()` demostró devolver el booleano esperado en el 100% de los casos analizados.

## 7.2. Pruebas de integración UI-Lógica

Se validó el correcto funcionamiento de las señales entre `GameManager` y los controladores de UI (`GameBoardController` y `HUDController`). Especial atención requirió la sincronización de la limpieza de la baza: se reemplazaron las pausas bloqueantes (`await`) por callbacks encadenados con `Tween`, asegurando que la máquina de estados pudiera avanzar a la siguiente baza inmediatamente, sin conflictos gráficos en el tapete.

## 7.3. Validación en plataformas destino (Android y Windows)

El sistema de interacción (`_on_area_input_event`) fue validado exitosamente tanto con eventos de ratón (`InputEventMouseButton`) como táctiles (`InputEventScreenTouch`). Se realizaron exportaciones a binario `.exe` para Windows y a paquete `.apk` para Android, confirmando que la lógica de reescalado del `CanvasLayer` adapta correctamente la vista a resoluciones panorámicas de monitores de PC y pantallas de teléfonos móviles.

---

# CAPÍTULO 8. PRESUPUESTO Y VIABILIDAD

---

## 8.1. Recursos de hardware y software

El proyecto se ha desarrollado íntegramente utilizando herramientas gratuitas y/o de código abierto, reduciendo a cero los costes directos por licencias de software:
- **Motor de juego:** Godot Engine 4.6 (Licencia MIT).
- **Backend:** Firebase (Nivel gratuito *Spark*, ampliamente suficiente para el tráfico estimado del ranking).
- **Control de Versiones y Repositorio:** Git y GitHub.

## 8.2. Estimación de costes laborales

Para evaluar el coste del proyecto, se ha realizado una estimación basada en el volumen de horas de un perfil técnico Junior de desarrollo de software multiplataforma.

| Fase / Concepto | Horas estimadas | Coste hora (€) | Total (€) |
|---|:---:|:---:|:---:|
| Análisis y Diseño del Modelo | 40 | 25 | 1.000 |
| Implementación Core y Lógica | 80 | 25 | 2.000 |
| Desarrollo UI/UX y Arte | 50 | 25 | 1.250 |
| Integración Backend (Firebase) | 20 | 25 | 500 |
| Pruebas, Debugging y Exportación| 30 | 25 | 750 |
| **Total Estimado** | **220** | | **5.500 €** |

## 8.3. Viabilidad comercial

El proyecto es altamente viable desde un punto de vista económico. Al no incurrir en costes mensuales de mantenimiento de infraestructura propios (el nivel gratuito de Firebase soporta hasta 50.000 lecturas diarias), el retorno de inversión puede plantearse a través de sistemas de monetización en la aplicación móvil (como anuncios intersticiales o una pequeña tarifa de descarga *Premium* sin publicidad).

---

# CAPÍTULO 9. CONCLUSIONES Y TRABAJO FUTURO

---

## 9.1. Conclusiones

El desarrollo de "La Cuatrola" ha demostrado ser un proyecto óptimo para la consolidación de los conocimientos adquiridos durante el Ciclo Formativo de Grado Superior en Desarrollo de Aplicaciones Multiplataforma. El objetivo principal de desarrollar un videojuego completo, desde su arquitectura base hasta la exportación a dispositivo móvil, se ha cumplido con éxito.

El uso de **Godot Engine** junto con **GDScript** ha probado ser una combinación altamente productiva, validando su capacidad para desarrollar aplicaciones complejas con una separación limpia de componentes mediante la programación orientada a objetos y patrones como el *Singleton* y el modelo observador mediante señales. Asimismo, el rigor requerido para programar un motor de reglas tan estricto como el de este juego de cartas ha reforzado sustancialmente las competencias lógicas y de modelado de datos.

## 9.2. Líneas de trabajo futuro

La arquitectura del sistema, gracias a sus principios SOLID, permite escalar y añadir nuevas funcionalidades con facilidad. Se proponen las siguientes ampliaciones para el ciclo de vida del producto:
1. **Multijugador Online (Real-Time):** Sustituir la IA actual por conexiones entre jugadores utilizando WebSockets o la API RPC de alto nivel propia de Godot.
2. **IA Avanzada:** Implementar algoritmos probabilísticos (como el método de Montecarlo) que permitan a la máquina deducir la distribución de las cartas no jugadas y optimizar sus estrategias de cántico y apuesta.
3. **Internacionalización:** Añadir soporte integrado en Godot (archivos `.csv` o `.po`) para permitir la distribución del juego en otros idiomas, acompañando gráficos explicativos de los naipes españoles para audiencias internacionales.

---

# BIBLIOGRAFÍA Y WEBGRAFÍA

- Documentación oficial de Godot Engine 4.x. (2025). Disponible en: https://docs.godotengine.org/
- Newzoo. (2024). *Global Games Market Report*. Resumen ejecutivo.
- Documentación oficial de Firebase Firestore REST API. Disponible en: https://firebase.google.com/docs/firestore/use-rest-api
- Nystrom, R. (2014). *Game Programming Patterns*. Genever Benning.
- Reglas oficiales e historia de La Cuatrola. Recopilación de tradiciones de naipes españoles.
