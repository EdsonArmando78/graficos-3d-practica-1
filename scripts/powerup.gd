extends Area2D

signal collected
var collected_once := false

func _on_area_entered(area: Area2D) -> void:
	if not collected_once and area.is_in_group("player"):
		collected_once = true
		set_deferred("monitoring", false)
		collected.emit()
		queue_free()
