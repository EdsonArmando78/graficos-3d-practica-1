extends AnimatedSprite2D

const SHEET := preload("res://assets/effects/explosion.png")

func _ready() -> void:
	var frames := SpriteFrames.new()
	frames.set_animation_loop("default", false)
	frames.set_animation_speed("default", 12.0)
	for index in range(5):
		var frame := AtlasTexture.new()
		frame.atlas = SHEET
		frame.region = Rect2(index * 16, 0, 16, 16)
		frames.add_frame("default", frame)
	sprite_frames = frames
	scale = Vector2.ONE * 3.0
	animation_finished.connect(queue_free)
	play()
