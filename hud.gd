class_name Hud
extends CanvasLayer

signal start_game

@export var full_heart: Texture2D
@export var empty_heart: Texture2D

var is_playing: bool = false

@onready var score_label: Label = $ScoreLabel
@onready var message: Label = $Message
@onready var message_timer: Timer = $MessageTimer
@onready var start_button: Button = $StartButton
@onready var highscore_label: Label = $HighscoreLabel
@onready var lives_container: HBoxContainer = $Lives


func show_message(text: String) -> void:
	message.text = text
	message.show()
	message_timer.start()


func show_game_over() -> void:
	is_playing = false
	show_message("Game Over")
	# Wait until the MessageTimer has counted down.
	await message_timer.timeout

	message.text = "Dodge the Creeps!!"
	message.show()
	# Make a one-shot timer and wait for it to finish.
	await get_tree().create_timer(1.0).timeout
	start_button.show()


func update_score(score: int) -> void:
	score_label.text = str(score)


func _on_message_timer_timeout() -> void:
	message.hide()


func _on_start_button_pressed() -> void:
	start_button.hide()
	start_game.emit()
	is_playing = true


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if not is_playing:
			return

		get_tree().paused = not get_tree().paused
		if get_tree().paused:
			message_timer.stop()
			message.text = "Pause - Esc to continue"
			message.show()
		else:
			message.hide()


func update_highscores(scores: Array[int]) -> void:
	highscore_label.text = "" # empty the label first

	for i: int in range(scores.size()):
		var padded_score: String = "%03d" % scores[i] # pad to 3 digits
		highscore_label.text += padded_score
		if i != (scores.size() - 1):
			highscore_label.text += "\n"


func update_lives(lives: int) -> void:
	var hearts: Array[Node] = lives_container.get_children()

	for i: int in range(hearts.size()):
		var heart: TextureRect = hearts[i] as TextureRect
		if i < lives:
			heart.texture = full_heart
		else:
			heart.texture = empty_heart
