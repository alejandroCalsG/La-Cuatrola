<div align="center">
  <img src="logo_ies.png" alt="Logotipo del IES" width="200"/>
  <br><br>
  <h2>IES GABRIEL GARCÍA MÁRQUEZ</h2>
  <h3>PROYECTO INTERMODULAR</h3>
  <br><br>
  <h1>LA CUATROLA: JUEGO DE CARTAS 2D MULTIPLATAFORMA</h1>
  <br><br>
  <h3>CICLO FORMATIVO DE GRADO SUPERIOR DE DAM</h3>
  <h3>INFORMÁTICA Y COMUNICACIONES</h3>
  <br><br>
  <h4>FECHA: Junio 2026</h4>
  <br><br>
  <p>NOMBRE DEL ALUMNO/A: Alejandro Cals González</p>
  <p>TUTOR/A DEL PROYECTO INTERMODULAR: [Nombre del Tutor]</p>
</div>

<div style="page-break-after: always;"></div>

# ÍNDICE

1. JUSTIFICACIÓN DEL PROYECTO
2. OBJETIVOS
3. INTRODUCCIÓN
4. METODOLOGÍA Y DESARROLLO DEL PROYECTO
5. RESULTADOS Y DISCUSIÓN
6. CONCLUSIONES
7. COSTE DESGLOSADO DEL PROYECTO
8. REFERENCIAS BIBLIOGRÁFICAS
9. ANEXOS

<div style="page-break-after: always;"></div>

# 1. JUSTIFICACIÓN DEL PROYECTO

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

<div style="page-break-after: always;"></div>

# 2. OBJETIVOS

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

<div style="page-break-after: always;"></div>

# 3. INTRODUCCIÓN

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

La Cuatrola se juega con una **baraja española reducida de 20 cartas**, compuesta por cinco rangos (As, Tres, Sota, Caballo y Rey) en cuatro palos (Oros, Copas, Espadas y Bastos). La partida enfrenta a cuatro jugadores organizados en dos parejas, con el objetivo de alcanzar una puntuación objetivo pactada (habitualmente 21 puntos) antes que la pareja rival.

Cada **mano** de juego se desarrolla en tres fases secuenciales: (1) **reparto**, en el que el jugador repartidor distribuye las 20 cartas una a una —revelando la última para establecer el palo de triunfo—; (2) **ronda de apuestas**, en la que los jugadores, comenzando por el jugador *mano*, pueden plantear apuestas de Solo, Cuatrola o Quintola; y (3) **juego de bazas**, en el que se disputan las cinco bazas de la mano conforme a las reglas de asistencia, montaje y fallo.

La **jerarquía de cartas** dentro de un mismo palo, de mayor a menor, es: As, Tres, Rey, Caballo y Sota. La **jerarquía de palos** es dinámica: el palo de triunfo prevalece sobre todos; el palo de salida (el palo de la primera carta jugada en cada baza) prevalece sobre los dos palos restantes; y los dos palos que no son ni triunfo ni palo de salida son equivalentes entre sí en lo que respecta a ganar la baza.

Las **apuestas** modifican la modalidad de cómputo de la mano: en ausencia de apuesta o con apuesta de Solo, la pareja ganadora es aquella que acumule más puntos de carta (considerando los valores numéricos de cada carta) más los puntos de cánticos. Si existe una apuesta de Cuatrola o Quintola, el criterio de victoria es exclusivamente el número de bazas ganadas por el jugador apostante (cuatro o cinco respectivamente), y solo juega con sus propias cartas, con el compañero como mero espectador.

Los **cánticos** permiten obtener puntos adicionales cuando un jugador posee simultáneamente el Rey y el Caballo de un mismo palo: 40 puntos si se trata del palo de triunfo, y 20 puntos si corresponde a cualquier otro palo. Los cánticos deben declararse en el momento de ganar una baza y no son aplicables en manos con apuesta de Cuatrola o Quintola.

La **puntuación de mano** se determina sumando los puntos de cartas de las bazas ganadas más los puntos de cánticos de cada pareja, añadiendo 10 puntos adicionales a la pareja que gane la última baza. La pareja con mayor puntuación gana la mano y suma un punto de partida (o dos si el total supera los 100 puntos en la mano, o dos si existe apuesta de Solo ganada). La **partida finaliza** cuando una pareja alcanza o supera la puntuación objetivo.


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


<div style="page-break-after: always;"></div>

# 5. RESULTADOS Y DISCUSIÓN

## 5.1. Resultados del desarrollo

El resultado final del proyecto es un videojuego multiplataforma funcional, estable y que implementa íntegramente las reglas tradicionales de La Cuatrola. La separación de responsabilidades a través del sistema MVC (Modelo-Vista-Controlador) y la máquina de estados finitos (FSM) han garantizado que el flujo del juego se ejecute sin bloqueos ni inconsistencias de estado.

La interfaz de usuario ha logrado el objetivo de ser inmersiva y pulida, respondiendo eficientemente tanto a eventos táctiles en móviles como a interacción con ratón en PC. La retroalimentación visual mediante `Tween` (las sacudidas de error y elevaciones de cartas) ha mejorado notablemente la "sensación de juego" (Game Feel), haciendo que la experiencia sea intuitiva para el usuario final.

## 5.2. Pruebas y Validación

### 5.2.1. Pruebas del motor de reglas
Dada la complejidad del árbol de decisión para validar jugadas, el componente `GameRules` fue sometido a pruebas exhaustivas para cubrir los casos límite:
- **Asistencia forzada:** Se verificó que el sistema rechaza jugar triunfo u otro palo si el jugador dispone del palo de salida en su mano.
- **Montaje forzado:** Se comprobó que, si el usuario tiene una carta del mismo palo superior a la de la mesa, el sistema le obliga a jugarla.
- **Fallo forzado:** Se validó que, careciendo del palo de salida pero teniendo triunfo, el usuario está obligado a fallar.

### 5.2.2. Pruebas de integración UI-Lógica
Se validó la sincronización de la limpieza de la baza: se reemplazaron pausas bloqueantes por callbacks encadenados con `Tween`, asegurando que la máquina de estados avanzara a la siguiente baza inmediatamente sin crear cuellos de botella gráficos en el tapete.

### 5.2.3. Validación en plataformas destino
Se realizaron exportaciones a binario `.exe` para Windows y a paquete `.apk` para Android. Las pruebas confirmaron que la lógica de reescalado del `CanvasLayer` adapta correctamente la vista a resoluciones panorámicas de monitores de PC y pantallas de dispositivos móviles.

## 5.3. Problemas encontrados y resolución

| Problema | Causa | Solución adoptada |
|---|---|---|
| Incompatibilidad de addons antiguos con Godot 4.x | Plugins diseñados para Godot 3 | Se optó por implementar la capa visual con nodos nativos de Godot 4 (Sprite2D, Area2D, Tween) desde cero. |
| Ambigüedad en la regla de "montar" ante empates | La regla oficial indica montar "si se puede", pero es vaga ante rangos iguales | Se programó que la obligación de montar aplica solo si hay carta del palo de salida que supere *estrictamente* a la mejor. |
| Gestión asíncrona de HTTP en Firebase | Godot no bloquea en peticiones HTTP | Se implementó un enum de estados en `FirebaseManager` para diferenciar operaciones pendientes al recibir callbacks. |
| Retardo de la IA para no parecer instantánea | La IA jugaba en el mismo frame | Se añadió un `SceneTreeTimer` de 0.8s antes de la jugada de la IA para dar una sensación natural. |

<div style="page-break-after: always;"></div>

# 6. CONCLUSIONES

## 6.1. Cumplimiento de objetivos

El desarrollo de "La Cuatrola" ha demostrado ser un proyecto óptimo para la consolidación de los conocimientos adquiridos durante el Ciclo Formativo de Grado Superior en Desarrollo de Aplicaciones Multiplataforma. Todos los objetivos planteados inicialmente se han cumplido con éxito:

1. Se ha modelado fielmente el dominio complejo del juego.
2. El motor de reglas responde al 100% de la casuística de asistencias, fallos y montajes.
3. Se han implementado con éxito los sistemas de puntuaciones, apuestas (Solo, Cuatrola, Quintola) y cánticos.
4. Se ha logrado exportar un binario funcional tanto para Android (.apk) como para Windows Desktop (.exe).

El uso de **Godot Engine** junto con **GDScript** ha validado su capacidad para desarrollar aplicaciones robustas aplicando la programación orientada a objetos y patrones como el *Singleton* y el modelo observador mediante señales.

## 6.2. Posibles ampliaciones futuras

La arquitectura del sistema, gracias a sus principios SOLID, permite escalar y añadir nuevas funcionalidades con facilidad. Se proponen las siguientes ampliaciones:
1. **Multijugador Online (Real-Time):** Sustituir la IA por conexiones entre jugadores utilizando WebSockets o la API RPC propia de Godot.
2. **IA Avanzada:** Implementar algoritmos probabilísticos (como el método de Montecarlo) que permitan a la máquina deducir la distribución de las cartas y optimizar sus apuestas.
3. **Internacionalización:** Añadir soporte integrado en Godot (archivos `.po`) para permitir la distribución del juego en otros idiomas, acompañando explicaciones de la baraja española.

<div style="page-break-after: always;"></div>

# 7. COSTE DESGLOSADO DEL PROYECTO

El proyecto se ha desarrollado íntegramente utilizando herramientas gratuitas y/o de código abierto, reduciendo a cero los costes directos por licencias de software:
- **Motor de juego:** Godot Engine 4.6 (Licencia MIT).
- **Backend:** Firebase (Nivel gratuito *Spark*).
- **Control de Versiones y Repositorio:** Git y GitHub.

Para evaluar el coste del proyecto, se ha realizado una estimación basada en el volumen de horas de un perfil técnico Junior de desarrollo de software multiplataforma.

| Concepto | Horas estimadas | Coste hora (€) | Total (€) |
|:---|:---:|:---:|:---:|
| Análisis y Diseño del Modelo | 40 | 25 | 1.000 € |
| Implementación Core y Lógica | 80 | 25 | 2.000 € |
| Desarrollo UI/UX y Arte | 50 | 25 | 1.250 € |
| Integración Backend (Firebase) | 20 | 25 | 500 € |
| Pruebas, Debugging y Exportación | 30 | 25 | 750 € |
| Hardware (Amortización equipo) | - | - | 150 € |
| Licencias de Software | - | - | 0 € |
| **Total Estimado** | **220** | | **5.650 €** |

El proyecto es altamente viable desde un punto de vista comercial. Al no incurrir en costes mensuales de mantenimiento propios, el retorno de inversión puede plantearse a través de sistemas de monetización in-app en dispositivos móviles.

<div style="page-break-after: always;"></div>

# 8. REFERENCIAS BIBLIOGRÁFICAS

1. **Godot Engine Documentation.** (2025). Documentación oficial y manual de buenas prácticas de Godot Engine 4.x. Disponible en: https://docs.godotengine.org/
2. **Newzoo.** (2024). *Global Games Market Report*. Informe analítico sobre la evolución de los mercados de videojuegos móviles y PC.
3. **Firebase Firestore REST API.** Documentación técnica oficial de Google Firebase. Disponible en: https://firebase.google.com/docs/firestore/use-rest-api
4. **Nystrom, R.** (2014). *Game Programming Patterns*. Genever Benning.
5. **Reglamento Oficial de La Cuatrola.** Recopilación de tradiciones de naipes españoles y reglas del mus, tute y cuatrola.

<div style="page-break-after: always;"></div>

# 9. ANEXOS

*(Nota: En esta sección se incluirán capturas de pantalla del repositorio GitHub, enlaces de descarga directa al archivo APK y al repositorio del código fuente, o diagramas de clases extendidos si fuesen requeridos por el tribunal evaluador).*
