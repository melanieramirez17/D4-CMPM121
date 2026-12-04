## Engine adapter: keeps the clock, passes keys to the Session, and draws what it holds.
## It never decides rules: those live in core/session.gd.
extends Node3D

const GRID := Vector2i(30, 30)  # your call: bigger grids make the dragon feel finer
const TICK_SECONDS := 0.1
const CAMERA_OFFSET := Vector3(0, 11, 7.5)  # above and behind the head
const SOUND := preload("res://app/sound.gd")
const DIRECTIONS := {
	"ui_up": Vector2i.UP,
	"ui_down": Vector2i.DOWN,
	"ui_left": Vector2i.LEFT,
	"ui_right": Vector2i.RIGHT,
}

var session := Session.new(GRID)
var meshes := {}  # kit piece name -> Mesh, shared by everything that shows it (Flyweight)
var segments: Array[MeshInstance3D] = []
var food := MeshInstance3D.new()
var powerup := MeshInstance3D.new()
var score := Label.new()
var camera := Camera3D.new()
var sound_bus = SOUND.new()
var _clock := 0.0


func _ready() -> void:
	add_child(sound_bus)
	_new_session()

	meshes = Stage.load_kit()
	_build_stage()

	food.mesh = meshes["food"]
	add_child(food)
	add_child(powerup)
	powerup.visible = false

	var hud := CanvasLayer.new()
	add_child(hud)
	hud.add_child(score)
	score.position = Vector2(20, 20)
	score.add_theme_font_size_override("font_size", 28)
	_draw_dragon()
	_draw_food()
	_draw_powerup()


## Input arrives as events, so even a tap shorter than one frame is never missed.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R and session.game_over:
			_new_session()
			_draw_dragon()
			_draw_food()
			_draw_powerup()
			return

	if session.game_over:
		return

	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			session.dragon.turn(DIRECTIONS[action])
			session.started = true


func _process(delta: float) -> void:
	var interval := TICK_SECONDS * session.tick_scale()
	_clock += delta
	while _clock >= interval:
		_clock -= interval
		session.tick()
		_draw_dragon()
		_draw_food()
		_draw_powerup()
	_follow(delta)


## Sky, light, and tiles live in app/stage.gd; the camera follows the head.
func _build_stage() -> void:
	add_child(Stage.new(session.board.tiles, meshes))
	add_child(camera)
	camera.position = _center(session.dragon.body[0]) + CAMERA_OFFSET


## Ease toward the head each frame, so the camera glides while the dragon steps.
func _follow(delta: float) -> void:
	var target := _center(session.dragon.body[0]) + CAMERA_OFFSET
	camera.position = camera.position.lerp(target, 1 - exp(-3 * delta))
	camera.look_at(camera.position - CAMERA_OFFSET)


func _draw_dragon() -> void:
	var body := session.dragon.body
	while segments.size() < body.size():
		var segment := MeshInstance3D.new()
		add_child(segment)
		segments.append(segment)
	var placed := Kit.layout(body)
	for i in segments.size():
		var segment := segments[i]
		segment.visible = i < body.size()
		if not segment.visible:
			continue
		var cell := body[i]
		segment.mesh = meshes[Kit.Piece.keys()[placed[i][0]].to_lower()]
		segment.position = _center(cell)
		segment.rotation.y = placed[i][1] * PI / 2


func _draw_food() -> void:
	food.visible = session.food != Vector2i(-1, -1)
	if food.visible:
		food.position = _center(session.food)

	if session.game_over:
		score.text = "You lost! Score: %d Press R to restart" % session.score
	elif not session.started:
		score.text = "Use the arrow keys to start"
	else:
		var powerup_names: Array[String] = []
		for p in session.active_powerup:
			powerup_names.append(p.kind().capitalize())  #active powerups
		var text := "Score: %d" % session.score  # regular score
		if not powerup_names.is_empty():  # if there are powerups active
			text += " | Active: " + ", ".join(powerup_names)
		score.text = text


func _draw_powerup() -> void:
	powerup.visible = session.powerup != null
	if session.powerup != null:
		if powerup.visible == true:
			powerup.mesh = meshes[session.powerup.kind()]
			powerup.position = _center(session.powerup.position)


func _center(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, 0, cell.y + 0.5)


func _new_session() -> void:
	session = Session.new(GRID)
	session.bonk.connect(sound_bus.play_bonk)
	session.eat.connect(sound_bus.play_eat)
	session.get_powerup.connect(sound_bus.play_powerup)
	session.background.connect(sound_bus.play_background)
	sound_bus.play_background()
