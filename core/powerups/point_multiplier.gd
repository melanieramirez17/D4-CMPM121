class_name PointMultiplier
extends Powerup


func kind() -> String:
	return "point_multiplier"


func duration() -> int:
	return 50


func apply(session: Session) -> void:
	if session.ate_this_tick:
		session.score += 1
