extends "res://tests/test_case.gd"

var ate_count := 0
var bonk_count := 0
var powerup_count := 0


func test_sound_plays() -> void:
	var session = Session.new(Vector2i(10, 10))
	ate_count = 0
	session.eat.connect(func(): ate_count += 1)
	var shark_head = session.dragon.body[0]
	session.food = shark_head + Vector2i.RIGHT
	session.turn(Vector2i.RIGHT)
	session.tick()
	assert_eq(ate_count, 1)


func test_bonk_sound_plays() -> void:
	var session = Session.new(Vector2i(10, 10))
	bonk_count = 0
	session.bonk.connect(func(): bonk_count += 1)
	session.turn(Vector2i.RIGHT)
	for i in 20:
		session.tick()
		if session.game_over == true:
			break
	assert_eq(bonk_count, 1)


func test_powerup_sound_plays() -> void:
	var session = Session.new(Vector2i(10, 10))
	powerup_count = 0
	session.get_powerup.connect(func(): powerup_count += 1)
	var shark_head = session.dragon.body[0]
	var mult_powerup = PointMultiplier.new()
	mult_powerup.position = shark_head + Vector2i.RIGHT
	session.powerup = mult_powerup
	session.turn(Vector2i.RIGHT)
	session.tick()
	assert_eq(powerup_count, 1)
