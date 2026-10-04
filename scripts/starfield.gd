extends Node2D

const STAR_COUNT := 85

var stars: Array[Vector2] = []
var speeds: Array[float] = []
var radii: Array[float] = []

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 24713
	var size := get_viewport_rect().size
	for index in range(STAR_COUNT):
		stars.append(Vector2(rng.randf_range(0.0, size.x), rng.randf_range(0.0, size.y)))
		speeds.append(rng.randf_range(8.0, 25.0))
		radii.append(rng.randf_range(0.7, 1.6))
	queue_redraw()

func _process(delta: float) -> void:
	var height := get_viewport_rect().size.y
	for index in range(stars.size()):
		var point := stars[index]
		point.y += speeds[index] * delta
		if point.y > height:
			point.y -= height
		stars[index] = point
	queue_redraw()

func _draw() -> void:
	for index in range(stars.size()):
		var alpha := 0.35 + radii[index] * 0.25
		draw_circle(stars[index], radii[index], Color(0.75, 0.88, 1.0, alpha))
