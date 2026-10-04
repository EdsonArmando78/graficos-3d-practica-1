# Campo de escombros 2.0

Juego 2D en Godot basado en el tutorial oficial [Your first 2D game](https://docs.godotengine.org/en/stable/getting_started/first_2d_game/index.html). Pilota una nave de rescate, esquiva naves enemigas y gana un punto por cada segundo de supervivencia.

## Estado actual

El juego incluye las escenas `Player`, `Mob`, `HUD` y `Main`, aparición aleatoria de enemigos, puntaje y reinicio. La nave tiene **3 puntos de vida**: cada choque quita uno y concede un segundo de gracia; al llegar a cero termina la partida. Mientras falte vida, se recupera un punto cada 15 segundos. Una cápsula aparece cada 60 segundos de juego activo, solo una a la vez: recogerla restaura toda la vida y concede 10 segundos de inmunidad. La barra y la cuenta regresiva muestran ambos estados.

El pulso elimina enemigos a 120 px, suma dos puntos por enemigo y tarda ocho segundos en recargarse. La dificultad aumenta con el puntaje: hasta los 100 puntos, el intervalo entre enemigos baja de 0,8 a 0,38 segundos y su velocidad aumenta hasta un 60 %. El fondo tiene estrellas en movimiento y la música se repite.

## Controles

- Flechas: mover y orientar la nave.
- Entrar o Espacio: comenzar o reiniciar cuando se muestra **Iniciar**; el botón recibe el foco automáticamente.
- Espacio durante la partida: pulso de emergencia. Soltar Espacio tras iniciar antes de volver a pulsarlo para usar el pulso.
- Esc o Entrar durante la partida: pausar y reanudar. La pausa detiene enemigos, temporizadores y música.

## Abrir el proyecto

Abre `project.godot` con Godot 4 y ejecuta la escena principal. El proyecto usa `scenes/`, `scripts/` y `assets/`; los recursos gráficos pueden incluirse en Git porque la [página del paquete](https://ansimuz.itch.io/spaceship-shooter-environment) los publica bajo CC0. Consulta [CREDITS.md](CREDITS.md) para la atribución.

Para el estado de la entrega y los pasos pendientes, consulta [TODO.md](TODO.md). El proyecto no depende de `asset_archive/`.
