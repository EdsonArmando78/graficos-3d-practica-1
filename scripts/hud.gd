extends CanvasLayer

signal start_game
signal toggle_pause

var game_active := false

func _ready() -> void:
	$StartButton.grab_focus.call_deferred()

func show_message(message: String) -> void:
	$Message.text = message
	$Message.show()
	$MessageTimer.start()

func show_game_over() -> void:
	show_message("Fin de la misión")
	await $MessageTimer.timeout
	$Message.text = "Campo de escombros"
	$Message.show()
	await get_tree().create_timer(1.0).timeout
	$StartButton.show()
	$StartButton.grab_focus.call_deferred()

func update_score(score: int) -> void:
	$ScoreLabel.text = "Puntos: %d" % score

func update_pulse(remaining: float) -> void:
	$PulseLabel.text = "PULSO LISTO [ESPACIO]" if remaining <= 0.0 else "Pulso: %.1f s" % remaining

func update_health(current: int, maximum: int) -> void:
	$HealthBar.max_value = maximum
	$HealthBar.value = current
	$HealthLabel.text = "Vida: %d/%d" % [current, maximum]

func update_immunity(remaining: float) -> void:
	$ImmunityLabel.visible = remaining > 0.0
	$ImmunityLabel.text = "Inmunidad: %.1f s" % remaining

func set_game_active(active: bool) -> void:
	game_active = active
	if not active:
		set_paused(false)

func set_paused(paused: bool) -> void:
	$PauseOverlay.visible = paused

func _input(event: InputEvent) -> void:
	if not game_active or not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	if key_event.keycode in [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER]:
		toggle_pause.emit()
		get_viewport().set_input_as_handled()

func _on_start_button_pressed() -> void:
	if not $StartButton.visible:
		return
	$StartButton.hide()
	start_game.emit()

func _on_message_timer_timeout() -> void:
	$Message.hide()
