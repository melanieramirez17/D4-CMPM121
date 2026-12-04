class_name Shield
extends Powerup

var triggered: bool = false


func kind() -> String:
	return "shield"


func duration() -> int:
	return 999


func stop_crash(session: Session) -> bool:
	if session.board.is_solid(session.dragon.body[0]):
		if not triggered:
			triggered = true
			ticks_remaining = 6
		return true
	return false


func apply(session: Session) -> void:
	if triggered and not session.board.is_solid(session.dragon.body[0]):  # if shield took the hit
		ticks_remaining = 0  # so that the shield is now canceled
