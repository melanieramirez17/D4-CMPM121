class_name Powerup
extends RefCounted

var position: Vector2i
var ticks_remaining := 0


func kind() -> String:
	return "powerup"


func duration() -> int:
	return 0


func can_spawn(_session: Session) -> bool:
	return true


func apply(_session: Session) -> void:
	pass


func stop_crash(_session: Session) -> bool:
	return false


func scale_tick() -> float:
	return 1.0
