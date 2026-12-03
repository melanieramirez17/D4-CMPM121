class_name Shield
extends Powerup


func kind() -> String:
	return "shield"


func duration() -> int:
	return 999


func stop_crash(session: Session) -> bool:
	if session.board.is_solid(session.dragon.body[0]):
		ticks_remaining = 0
		return true
	return false
