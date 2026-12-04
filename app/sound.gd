class_name Sound
extends Node3D

static var sound_bus: Sound

var bonk_player: AudioStreamPlayer
var eat_player: AudioStreamPlayer
var powerup_player: AudioStreamPlayer
var background_player: AudioStreamPlayer


func _ready() -> void:
	sound_bus = self
	bonk_player = AudioStreamPlayer.new()
	eat_player = AudioStreamPlayer.new()
	powerup_player = AudioStreamPlayer.new()
	background_player = AudioStreamPlayer.new()

	add_child(bonk_player)
	add_child(eat_player)
	add_child(powerup_player)
	add_child(background_player)

	bonk_player.stream = preload("res://sounds/bonk.mp3")
	eat_player.stream = preload("res://sounds/pop.mp3")
	powerup_player.stream = preload("res://sounds/powerup.mp3")
	background_player.stream = preload("res://sounds/background.wav")


func play_bonk() -> void:
	bonk_player.play()


func play_eat() -> void:
	eat_player.play()


func play_powerup() -> void:
	powerup_player.play()


func play_background() -> void:
	background_player.finished.connect((_on_bg_music_finished))
	background_player.play()

func _on_bg_music_finished() -> void:
	background_player.play()
