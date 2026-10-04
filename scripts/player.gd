extends Area2D

signal hit

@export var speed: float = 280.0

const SHIP_SHEET := preload("res://assets/ships/player/ship.png")
var active := false
var immune := false
var grace := false
var blink_elapsed := 0.0

func _ready() -> void:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for name in ["left", "center", "right"]:
		frames.add_animation(name)
		frames.set_animation_speed(name, 8.0)
	var columns := {"left": 0, "center": 2, "right": 4}
	for name in columns:
		for row in range(2):
			var frame := AtlasTexture.new()
			frame.atlas = SHIP_SHEET
			frame.region = Rect2(columns[name] * 16, row * 24, 16, 24)
			frames.add_frame(name, frame)
	$AnimatedSprite2D.sprite_frames = frames
	$AnimatedSprite2D.animation = "center"
	$AnimatedSprite2D.play()
	hide()
	$CollisionShape2D.set_deferred("disabled", true)

func _process(delta: float) -> void:
	if not active:
		return
	blink_elapsed += delta
	if immune:
		$AnimatedSprite2D.modulate = Color(0.45, 1.0, 1.0, 0.8)
	elif grace:
		$AnimatedSprite2D.modulate = Color(1.0, 1.0, 1.0, 0.35 if fmod(blink_elapsed, 0.18) < 0.09 else 1.0)
	else:
		$AnimatedSprite2D.modulate = Color.WHITE
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	position += direction * speed * delta
	position = position.clamp(Vector2(18, 24), get_viewport_rect().size - Vector2(18, 24))
	if direction.x < -0.1:
		$AnimatedSprite2D.animation = "left"
	elif direction.x > 0.1:
		$AnimatedSprite2D.animation = "right"
	else:
		$AnimatedSprite2D.animation = "center"
	if direction != Vector2.ZERO:
		var target_angle := direction.angle() + PI / 2.0
		$AnimatedSprite2D.rotation = lerp_angle($AnimatedSprite2D.rotation, target_angle, minf(1.0, delta * 12.0))
	$AnimatedSprite2D.play()

func start(at_position: Vector2) -> void:
	position = at_position
	$AnimatedSprite2D.rotation = 0.0
	$AnimatedSprite2D.animation = "center"
	active = true
	set_protection(false, false)
	show()
	$CollisionShape2D.set_deferred("disabled", false)

func stop() -> void:
	active = false
	set_protection(false, false)
	$CollisionShape2D.set_deferred("disabled", true)
	hide()

func set_protection(immunity_active: bool, grace_active: bool) -> void:
	immune = immunity_active
	grace = grace_active
	blink_elapsed = 0.0
	if not immune and not grace:
		$AnimatedSprite2D.modulate = Color.WHITE

func _on_body_entered(body: Node2D) -> void:
	if active:
		hit.emit(body)
