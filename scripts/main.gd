extends Node2D

@export var mob_scene: PackedScene
@export var powerup_scene: PackedScene

const MAX_HEALTH := 3
const PULSE_RADIUS := 120.0
const PULSE_COOLDOWN := 8.0
const EXPLOSION_SCENE := preload("res://scenes/explosion.tscn")

var score := 0
var health := MAX_HEALTH
var playing := false
var pulse_remaining := 0.0
var pulse_armed := true
var active_powerup: Area2D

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
	$HUD.update_health(health, MAX_HEALTH)
	$HUD.update_immunity(0.0)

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
	if not $ImmunityTimer.is_stopped():
		$HUD.update_immunity($ImmunityTimer.time_left)

func new_game() -> void:
	get_tree().paused = false
	$Music.stream_paused = false
	for timer in [$MobTimer, $ScoreTimer, $StartTimer, $RegenTimer, $PowerupTimer, $ImmunityTimer, $HitGraceTimer]:
		timer.stop()
	for mob in get_tree().get_nodes_in_group("mobs"):
		mob.set_deferred("collision_layer", 0)
		mob.queue_free()
	if is_instance_valid(active_powerup):
		active_powerup.set_deferred("monitoring", false)
		active_powerup.queue_free()
	active_powerup = null
	_hide_pulse()
	score = 0
	health = MAX_HEALTH
	pulse_remaining = 0.0
	pulse_armed = not Input.is_action_pressed("pulse")
	playing = true
	$HUD.set_game_active(true)
	$MobTimer.wait_time = 0.8
	$Player.start($StartPosition.position)
	$HUD.update_score(score)
	$HUD.update_pulse(0.0)
	$HUD.update_health(health, MAX_HEALTH)
	$HUD.update_immunity(0.0)
	$HUD.show_message("Esquiva las naves enemigas")
	$StartTimer.start()

func game_over() -> void:
	if not playing:
		return
	playing = false
	$HUD.set_game_active(false)
	spawn_explosion($Player.global_position)
	$Player.stop()
	for timer in [$ScoreTimer, $MobTimer, $StartTimer, $RegenTimer, $PowerupTimer, $ImmunityTimer, $HitGraceTimer]:
		timer.stop()
	if is_instance_valid(active_powerup):
		active_powerup.queue_free()
	active_powerup = null
	$HUD.update_immunity(0.0)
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
			mob.set_deferred("collision_layer", 0)
			mob.queue_free()
			score += 2
	$HUD.update_score(score)
	update_difficulty()

func _hide_pulse() -> void:
	$PulseRing.visible = false

func spawn_explosion(at_position: Vector2) -> void:
	var explosion := EXPLOSION_SCENE.instantiate() as Node2D
	add_child(explosion)
	explosion.global_position = at_position

func update_difficulty() -> void:
	var progress := clampf(float(score) / 100.0, 0.0, 1.0)
	$MobTimer.wait_time = lerpf(0.8, 0.38, progress)

func _on_mob_timer_timeout() -> void:
	if not playing:
		return
	var mob := mob_scene.instantiate() as RigidBody2D
	var spawn := $MobPath/MobSpawnLocation as PathFollow2D
	spawn.progress_ratio = randf()
	var direction := spawn.rotation + PI / 2 + randf_range(-PI / 4, PI / 4)
	var progress := clampf(float(score) / 100.0, 0.0, 1.0)
	mob.position = spawn.position
	mob.rotation = direction
	mob.linear_velocity = Vector2(randf_range(120.0, 210.0) * lerpf(1.0, 1.6, progress), 0.0).rotated(direction)
	add_child(mob)

func _on_score_timer_timeout() -> void:
	if not playing:
		return
	score += 1
	$HUD.update_score(score)
	update_difficulty()

func _on_start_timer_timeout() -> void:
	$MobTimer.start()
	$ScoreTimer.start()
	$PowerupTimer.start()

func _on_player_hit(body: Node2D) -> void:
	if not playing or not is_instance_valid(body) or not body.is_in_group("mobs"):
		return
	spawn_explosion(body.global_position)
	body.set_deferred("collision_layer", 0)
	body.queue_free()
	if not $ImmunityTimer.is_stopped() or not $HitGraceTimer.is_stopped():
		return
	health -= 1
	$HUD.update_health(health, MAX_HEALTH)
	if health <= 0:
		game_over()
		return
	$RegenTimer.start()
	$HitGraceTimer.start()
	$Player.set_protection(false, true)

func _on_regen_timer_timeout() -> void:
	if not playing or health >= MAX_HEALTH:
		return
	health += 1
	$HUD.update_health(health, MAX_HEALTH)
	if health < MAX_HEALTH:
		$RegenTimer.start()

func _on_powerup_timer_timeout() -> void:
	if not playing or is_instance_valid(active_powerup):
		return
	var pickup := powerup_scene.instantiate() as Area2D
	pickup.connect("collected", _on_powerup_collected)
	active_powerup = pickup
	var size := get_viewport_rect().size
	var best_position := Vector2(size.x / 2.0, size.y / 2.0)
	var best_distance := -1.0
	for _attempt in range(30):
		var candidate := Vector2(randf_range(36.0, size.x - 36.0), randf_range(145.0, size.y - 36.0))
		var distance := candidate.distance_to($Player.global_position)
		var clear_of_mobs := true
		for mob in get_tree().get_nodes_in_group("mobs"):
			if candidate.distance_to(mob.global_position) < 48.0:
				clear_of_mobs = false
				break
		if clear_of_mobs and distance > best_distance:
			best_position = candidate
			best_distance = distance
		if clear_of_mobs and distance >= 120.0:
			break
	add_child(pickup)
	pickup.position = best_position

func _on_powerup_collected() -> void:
	active_powerup = null
	if not playing:
		return
	health = MAX_HEALTH
	$RegenTimer.stop()
	$HUD.update_health(health, MAX_HEALTH)
	$ImmunityTimer.start()
	$HUD.update_immunity($ImmunityTimer.time_left)
	$Player.set_protection(true, false)

func _on_immunity_timer_timeout() -> void:
	$HUD.update_immunity(0.0)
	$Player.set_protection(false, not $HitGraceTimer.is_stopped())

func _on_hit_grace_timer_timeout() -> void:
	$Player.set_protection(not $ImmunityTimer.is_stopped(), false)

func _on_hud_start_game() -> void:
	new_game()

func _on_hud_toggle_pause() -> void:
	if not playing:
		return
	var paused := not get_tree().paused
	$HUD.set_paused(paused)
	$Music.stream_paused = paused
	get_tree().paused = paused
