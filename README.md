# Campo de escombros

Juego 2D en Godot basado en el tutorial oficial [Your first 2D game](https://docs.godotengine.org/en/stable/getting_started/first_2d_game/index.html). Pilota una nave de rescate, esquiva naves enemigas y gana un punto por cada segundo de supervivencia.

## Estado actual

El juego base incluye las escenas `Player`, `Mob`, `HUD` y `Main`, aparición aleatoria de enemigos, colisión que termina la partida, puntaje, reinicio y un pulso de emergencia que elimina enemigos cercanos. El pulso suma dos puntos por enemigo y tarda ocho segundos en recargarse. El fondo tiene estrellas en movimiento y la música se repite.

La barra de vida y la escena `Powerup` están **preparadas pero inactivas**. El siguiente paso es implementar tres puntos de vida, regeneración cada 15 segundos, aparición de la cápsula cada 60 segundos y diez segundos de inmunidad al recogerla. Hasta entonces, un choque termina la partida.

## Controles

- Flechas: mover y orientar la nave.
- Entrar o Espacio: comenzar o reiniciar cuando se muestra **Iniciar**; el botón recibe el foco automáticamente.
- Espacio durante la partida: pulso de emergencia. Soltar Espacio tras iniciar antes de volver a pulsarlo para usar el pulso.

## Abrir el proyecto

Abre `project.godot` con Godot 4 y ejecuta la escena principal. El proyecto usa `scenes/`, `scripts/` y `assets/`; los recursos gráficos pueden incluirse en Git porque la [página del paquete](https://ansimuz.itch.io/spaceship-shooter-environment) los publica bajo CC0. Consulta [CREDITS.md](CREDITS.md) para la atribución.

Para el estado de la entrega y los pasos pendientes, consulta [TODO.md](TODO.md). El proyecto no depende de `asset_archive/`.
