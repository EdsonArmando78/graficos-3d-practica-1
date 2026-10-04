extends RigidBody2D

const SHEETS := [
	preload("res://assets/ships/enemies/enemy-small.png"),
	preload("res://assets/ships/enemies/enemy-medium.png"),
	preload("res://assets/ships/enemies/enemy-big.png")
]

func _ready() -> void:
	var kind := randi_range(0, 2)
	var sheet: Texture2D = SHEETS[kind]
	var frame_width := sheet.get_width() / 2
	var frame_height := sheet.get_height()
	var frames := SpriteFrames.new()
	frames.set_animation_speed("default", 6.0)
	for index in range(2):
		var frame := AtlasTexture.new()
		frame.atlas = sheet
		frame.region = Rect2(index * frame_width, 0, frame_width, frame_height)
		frames.add_frame("default", frame)
	$AnimatedSprite2D.sprite_frames = frames
	$AnimatedSprite2D.scale = Vector2.ONE * (2.0 if kind == 0 else 1.5)
	$AnimatedSprite2D.play()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(frame_width, frame_height) * $AnimatedSprite2D.scale * 0.7
	$CollisionShape2D.shape = shape

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
