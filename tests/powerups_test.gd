extends "res://tests/test_case.gd"


func test_powerup_spawns_on_empty_tile() -> void:
	var session = Session.new(Vector2i(10, 10))  # new session
	session.powerup_spawn()  # spawns a random powerup
	assert_true(session.powerup != null)  # there is a powerup
	# VVV makes sure that the powerup isnt on the wall
	assert_true(not session.board.is_solid(session.powerup.position))
	assert_true(  # isnt on the shark body or food
		(
			session.powerup.position not in session.dragon.body
			and session.powerup.position != session.food
		)
	)


func test_point_multiplier_doubles_score() -> void:
	var session = Session.new(Vector2i(10, 10))  # new session
	var shark_head = session.dragon.body[0]
	var mult_powerup = PointMultiplier.new()
	mult_powerup.position = shark_head + Vector2i.RIGHT  # put powerup a cell to the right of shark
	session.food = shark_head + Vector2i(2, 0)  # puts food to the right of power up
	session.powerup = mult_powerup  # set powerup to the point mult
	session.turn(Vector2i.RIGHT)  # go to the right
	session.tick()  # twice
	session.tick()
	assert_eq(session.score, 2)  # shark shouldve gotten powerup and then food so 2 pts


func test_speed_slows() -> void:
	var session = Session.new(Vector2i(120, 10))  # new session
	var shark_head = session.dragon.body[0]
	var speed_powerup = Speed.new()
	session.powerup = speed_powerup
	speed_powerup.position = shark_head + Vector2i.RIGHT
	assert_almost_eq(session.tick_scale(), 1.0)  # b4 pwrup scale normal
	session.turn(Vector2i.RIGHT)
	session.tick()
	assert_almost_eq(session.tick_scale(), 1.5)  # during scale increased
	for i in 51:
		session.tick()
	assert_almost_eq(session.tick_scale(), 1.0)  #after scale back


func test_shield_saves_shark() -> void:
	var session := Session.new(Vector2i(10, 10))  # new session
	var shark_head = session.dragon.body[0]
	var shield_powerup = Shield.new()
	session.powerup = shield_powerup
	var dir = Vector2i.RIGHT
	shield_powerup.position = shark_head + dir
	session.turn(dir)
	for i in 20:  # until wall hit
		session.tick()
		if shield_powerup.triggered:
			break
	assert_true(not session.game_over)
	assert_true(shield_powerup.triggered)
	session.turn(Vector2i(dir.y, dir.x))
	session.tick()
	assert_true(session.active_powerup.is_empty())  # once on safe spot ticks remaining 0
	assert_true(not session.game_over)


func test_fourth_powerup() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.powerup_types.clear()
	session.register_powerup(BonusPowerup)
	session.powerup_spawn()
	assert_true(session.powerup != null)
	assert_true(session.powerup.kind() == "bonus")
	session.powerup.position = session.dragon.body[0] + Vector2i.RIGHT
	session.turn(Vector2i.RIGHT)
	session.tick()
	assert_true(session.score == 10)


class BonusPowerup:
	extends Powerup

	func kind() -> String:
		return "bonus"

	func duration() -> int:
		return 10

	func apply(session: Session) -> void:
		session.score += 10
