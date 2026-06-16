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
