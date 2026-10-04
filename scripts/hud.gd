extends CanvasLayer

signal start_game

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

func _on_start_button_pressed() -> void:
	if not $StartButton.visible:
		return
	$StartButton.hide()
	start_game.emit()

func _on_message_timer_timeout() -> void:
	$Message.hide()
