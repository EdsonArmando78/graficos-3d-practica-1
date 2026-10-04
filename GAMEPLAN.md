# Campo de escombros

## Idea

Juego arcade 2D de supervivencia espacial para una sola persona. Pilotamos una nave de rescate por un campo de escombros. Tres clases de naves hostiles entran desde los bordes; el objetivo es sobrevivir y acumular puntos. La nave tiene tres puntos de vida; la partida termina cuando pierde el último. La partida dura lo que el jugador consiga resistir.

La idea conserva el flujo del tutorial oficial [Your first 2D game (stable)](https://docs.godotengine.org/en/stable/getting_started/first_2d_game/index.html): mover al jugador, instanciar enemigos, detectar colisiones, contar tiempo y mostrar inicio y fin en el HUD.

## Mecánica extra: pulso de emergencia

Al pulsar **Espacio**, la nave emite un pulso circular que destruye los mobs cercanos. Tiene **8 segundos de recarga**; el HUD muestra `PULSO LISTO` o el tiempo restante. Cada enemigo destruido por el pulso da **2 puntos**; el puntaje de supervivencia continúa sumando **1 punto por segundo**.

Para mantener el alcance pequeño, el pulso es instantáneo: consultar los mobs del grupo `mobs` a una distancia máxima de **120 px**, mostrar un anillo breve y llamar `queue_free()` en los alcanzados. No hace falta construir disparos ni oleadas.

## Vida y cápsula de reparación

- La nave inicia con **3/3 de vida**. Cada choque con un mob quita **1 punto**. Al llegar a **0/3**, `Main` detiene los temporizadores y muestra el fin de partida.
- Después de recibir daño, hay **1 segundo de gracia** para que el mismo contacto no quite varias vidas seguidas. La nave parpadea y el mob que impactó se elimina. Esta gracia es independiente de la inmunidad del powerup.
- Mientras la partida está activa y la vida no está llena, se recupera **1 punto cada 15 segundos**. El contador de regeneración se reinicia tras cada curación o nuevo golpe para que el intervalo sea legible y predecible. Con vida llena no se acumulan curaciones.
- Cada **60 segundos de partida activa** aparece una **cápsula de reparación** en una posición aleatoria visible, separada del jugador y de los bordes. Solo habrá una cápsula simultánea; si nadie la recoge, permanece hasta que se recoja o termine la partida. El siguiente intervalo de 60 segundos empieza al aparecer, pero se omite la creación mientras la anterior siga en pantalla.
- Al tocar la cápsula, la vida vuelve inmediatamente a **3/3** y la nave obtiene **10 segundos de inmunidad**. Durante ese tiempo, los choques no quitan vida; el HUD muestra la cuenta regresiva. Al terminar, vuelven a aplicar los golpes normales.
- `HUD` muestra una barra de tres segmentos o un `ProgressBar` con valor 0–3, además de la recarga del pulso y el tiempo de inmunidad. La cápsula usa `assets/powerups/power-up.png`.
- Al reiniciar, vida = 3, regeneración = 0, inmunidad = 0; se elimina cualquier cápsula anterior y se reinicia su temporizador de aparición.

## Assets previstos

| Función | Archivo existente | Uso propuesto |
| --- | --- | --- |
| Jugador | `assets/ships/player/ship.png` | Hoja de sprites de la nave jugable |
| Mobs | `assets/ships/enemies/enemy-small.png`, `enemy-medium.png`, `enemy-big.png` | Tres clases de naves enemigas |
| Efecto | `assets/effects/explosion.png` | Explosión al chocar o usar el pulso |
| Cápsula | `assets/powerups/power-up.png` | Powerup de reparación |
| Música | `assets/audio/spaceship-shooter.ogg` | Fondo musical |
| Fondo | Color oscuro y estrellas dibujadas en Godot | Evita usar el fondo desértico del proyecto de ejemplo |

Los recursos seleccionados proceden de [Spaceship Shooter Environment, de Ansimuz](https://ansimuz.itch.io/spaceship-shooter-environment), cuya página indica licencia CC0 1.0. [CREDITS.md](CREDITS.md) acredita voluntariamente a su autor. Los siete archivos se pueden incluir como fuente en el repositorio público.

## Estructura y flujo

```text
Main (Node)
├── Fondo
├── Player (Area2D, escena instanciada)
├── MobPath / MobSpawnLocation
├── MobTimer / ScoreTimer / StartTimer
├── RegenTimer / PowerupTimer / ImmunityTimer
├── PulseVisual (Node2D o dibujo del Player)
├── Powerup (Area2D, escena instanciada cuando corresponde)
└── HUD (CanvasLayer, escena instanciada)

Mob (RigidBody2D, escena instanciada por Main)
├── AnimatedSprite2D
├── CollisionShape2D
└── VisibleOnScreenNotifier2D
```

- `Player` procesa las cuatro direcciones y emite `hit` con el mob que lo tocó; durante la gracia o la inmunidad ignora daño.
- `Main` inicia/reinicia la partida, crea mobs desde el borde, lleva vida y puntaje, coordina pulso, regeneración y cápsula.
- `Mob` elige una de tres clases visuales al aparecer y se elimina al salir de pantalla.
- `Powerup` detecta cuando entra el jugador y emite `collected` antes de eliminarse.
- `HUD` emite `start_game` y muestra puntaje, vida, mensaje final, recarga del pulso e inmunidad.
- Señales principales: `Player.hit → Main.take_damage`, `HUD.start_game → Main.new_game`, `MobTimer.timeout → Main.spawn_mob`, `ScoreTimer.timeout → Main.add_score`, `Powerup.collected → Main.restore_health_and_grant_immunity`. `Main.take_damage` llama `game_over` solo al llegar a cero.

## Alcance de entrega

El proyecto activo ya tiene `project.godot`, las escenas `Player`, `Mob`, `HUD` y `Main` en `scenes/`, scripts en `scripts/` y recursos de Ansimuz en `assets/`. Están implementados el movimiento, la aparición de mobs, el puntaje y el pulso; falta verificarlos ejecutando Godot. La escena `Powerup`, los temporizadores de regeneración, aparición e inmunidad, y los controles visuales de vida están preparados pero inactivos. El trabajo pendiente es implementar esas reglas, validar en el editor de Godot y exportar. Las carpetas `build/`, el video y la publicación de GamePlay son entregables posteriores.

Video sugerido de **hasta 60 segundos**: pantalla inicial, movimiento, aparición de mobs, score, uso del pulso y al menos un golpe que reduzca la barra. La regeneración de 15 segundos puede mostrarse en la misma toma. Como la cápsula aparece a los 60 segundos, grabar una partida más larga y editar un clip final de menos de un minuto que incluya su aparición, recogida e inmunidad. Mostrar el ejecutable exportado, no solo el editor.
