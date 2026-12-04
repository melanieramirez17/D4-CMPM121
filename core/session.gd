## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted

signal bonk
signal eat
signal get_powerup
signal background
var board: Board
var dragon: Dragon

var food: Vector2i = Vector2i(-1, -1)
var score := 0
var random := RandomNumberGenerator.new()
var started := false
var game_over := false
var powerup: Powerup = null
var ate_this_tick := false
var powerup_types: Array = [Shield, PointMultiplier, Speed]
var active_powerup: Array[Powerup] = []


func _init(grid_size: Vector2i) -> void:
	board = Board.bordered(grid_size)
	dragon = Dragon.new(grid_size)
	random.seed = 121
	food_spawn()
	background.emit()


func food_spawn() -> void:
	var cells_free: Array[Vector2i] = []
	for cell in board.tiles:
		if (
			not board.is_solid(cell)
			and cell not in dragon.body
			and (powerup == null or cell != powerup.position)
		):
			cells_free.append(cell)

	if cells_free.is_empty():
		food = Vector2i(-1, -1)
		return
	food = cells_free[random.randi_range(0, cells_free.size() - 1)]


func powerup_spawn() -> void:
	var cells_free: Array[Vector2i] = []
	for cell in board.tiles:
		if not board.is_solid(cell) and cell not in dragon.body and cell != food:
			cells_free.append(cell)

	if cells_free.is_empty() or powerup_types.is_empty():
		powerup = null
		return
	var candidate: Powerup = powerup_types[random.randi_range(0, powerup_types.size() - 1)].new()
	if not candidate.can_spawn(self):
		return
	candidate.position = cells_free[random.randi_range(0, cells_free.size() - 1)]
	powerup = candidate


func turn(direction: Vector2i) -> void:
	if game_over:
		return
	started = true
	dragon.turn(direction)


func register_powerup(type) -> void:
	powerup_types.append(type)


func tick_scale() -> float:
	var scale := 1.0
	for p in active_powerup:
		scale *= p.scale_tick()
	return scale


## One step of the rules. TODO for D4: food, growth, and collisions with the dragon's
## own body and with solid tiles (board.is_solid). Each needs the dragon and something
## else, which is why they go here rather than in Dragon.tick.
func tick() -> void:
	if not started or game_over:
		return

	var prev_body := dragon.body.duplicate()
	var last_tail: Vector2i = dragon.body.back()
	ate_this_tick = false
	dragon.tick()
	var head: Vector2i = dragon.body[0]
	if board.is_solid(head) or head in dragon.body.slice(1):
		var saved := false
		for p in active_powerup:
			if p.stop_crash(self) == true:
				saved = true
				break
		if saved:
			dragon.body = prev_body
		else:
			bonk.emit()
			game_over = true
			dragon.body = prev_body
			return

	if dragon.body[0] == food:
		dragon.body.append(last_tail)
		score += 1
		ate_this_tick = true
		eat.emit()
		food_spawn()
		if powerup == null and random.randf() < 0.3:
			powerup_spawn()

	if powerup != null and head == powerup.position:
		get_powerup.emit()
		powerup.ticks_remaining = powerup.duration()
		active_powerup.append(powerup)
		powerup = null

	var remaining: Array[Powerup] = []
	for p in active_powerup:
		p.apply(self)
		p.ticks_remaining -= 1
		if p.ticks_remaining > 0:
			remaining.append(p)
	active_powerup = remaining
