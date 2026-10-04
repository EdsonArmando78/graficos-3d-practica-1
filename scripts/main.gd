extends Node2D

@export var mob_scene: PackedScene
@export var powerup_scene: PackedScene # Preparada para la siguiente etapa; aún no se instancia.

const PULSE_RADIUS := 120.0
const PULSE_COOLDOWN := 8.0
const EXPLOSION_SCENE := preload("res://scenes/explosion.tscn")

var score := 0
var playing := false
var pulse_remaining := 0.0
var pulse_armed := true

func _ready() -> void:
	var curve := Curve2D.new()
	for point in [Vector2(-24, -24), Vector2(504, -24), Vector2(504, 744), Vector2(-24, 744), Vector2(-24, -24)]:
		curve.add_point(point)
	$MobPath.curve = curve
	var ring_points := PackedVector2Array()
	for step in range(49):
		var angle := TAU * step / 48.0
		ring_points.append(Vector2(cos(angle), sin(angle)) * 50.0)
	$PulseRing.points = ring_points
	var music_stream := $Music.stream as AudioStreamOggVorbis
	if music_stream:
		music_stream.loop = true
	$Music.play()
	$HUD.update_score(0)
	$HUD.update_pulse(0.0)

func _process(delta: float) -> void:
	if not playing:
		return
	if not pulse_armed:
		pulse_armed = not Input.is_action_pressed("pulse")
	if pulse_remaining > 0.0:
		pulse_remaining = maxf(0.0, pulse_remaining - delta)
		$HUD.update_pulse(pulse_remaining)
	if pulse_armed and Input.is_action_just_pressed("pulse") and pulse_remaining <= 0.0:
		use_pulse()

func new_game() -> void:
	get_tree().call_group("mobs", "queue_free")
	score = 0
	pulse_remaining = 0.0
	pulse_armed = not Input.is_action_pressed("pulse")
	playing = true
	$Player.start($StartPosition.position)
	$HUD.update_score(score)
	$HUD.update_pulse(0.0)
	$HUD.show_message("Esquiva las naves enemigas")
	$StartTimer.start()

func game_over() -> void:
	if not playing:
		return
	playing = false
	spawn_explosion($Player.global_position)
	$Player.stop()
	$ScoreTimer.stop()
	$MobTimer.stop()
	$StartTimer.stop()
	$HUD.show_game_over()

func use_pulse() -> void:
	pulse_remaining = PULSE_COOLDOWN
	$HUD.update_pulse(pulse_remaining)
	$PulseRing.global_position = $Player.global_position
	$PulseRing.visible = true
	$PulseRing.scale = Vector2.ZERO
	var tween := create_tween()
	tween.tween_property($PulseRing, "scale", Vector2.ONE * 2.4, 0.25)
	tween.tween_callback(_hide_pulse)
	for mob in get_tree().get_nodes_in_group("mobs"):
		if mob.global_position.distance_to($Player.global_position) <= PULSE_RADIUS:
			spawn_explosion(mob.global_position)
			mob.queue_free()
			score += 2
	$HUD.update_score(score)

func _hide_pulse() -> void:
	$PulseRing.visible = false

func spawn_explosion(at_position: Vector2) -> void:
	var explosion := EXPLOSION_SCENE.instantiate() as Node2D
	add_child(explosion)
	explosion.global_position = at_position

func _on_mob_timer_timeout() -> void:
	var mob := mob_scene.instantiate() as RigidBody2D
	var spawn := $MobPath/MobSpawnLocation as PathFollow2D
	spawn.progress_ratio = randf()
	var direction := spawn.rotation + PI / 2 + randf_range(-PI / 4, PI / 4)
	mob.position = spawn.position
	mob.rotation = direction
	mob.linear_velocity = Vector2(randf_range(120.0, 210.0), 0.0).rotated(direction)
	add_child(mob)

func _on_score_timer_timeout() -> void:
	score += 1
	$HUD.update_score(score)

func _on_start_timer_timeout() -> void:
	$MobTimer.start()
	$ScoreTimer.start()

func _on_hud_start_game() -> void:
	new_game()
