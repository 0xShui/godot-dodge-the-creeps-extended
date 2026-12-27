extends Node

const HIGHSCORE_FILE: String = "user://highscores.cfg"
const HIGHSCORE_SECTION: String = "scores"
const HIGHSCORE_KEY: String = "top"

@export var mob_scene: PackedScene
@export var minimum_speed: float = 150.0 # Lower bound of the mob speed range at score 0 (pixels/sec).
@export var speed_range: float = 100.0 # Spread between slowest and fastest mob (pixels/sec).
@export var speed_increment: float = 2.0 # Mob speed gained per point (pixels/sec).
@export var start_interval: float = 0.5 # Seconds between mob spawns at score 0.
@export var min_interval: float = 0.2 # Spawn interval the game approaches but never goes below.
@export var interval_half_life: float = 15.0 # Points until the interval is halfway to min_interval.
@export var start_lives: int = 3 # Start lives for the player.

var score: int
var lives: int
var highscores: Array[int]
var highscore_file: ConfigFile = ConfigFile.new()

@onready var hud: Hud = $HUD
@onready var mob_timer: Timer = $MobTimer
@onready var score_timer: Timer = $ScoreTimer
@onready var start_timer: Timer = $StartTimer
@onready var music: AudioStreamPlayer = $Music
@onready var death_sound: AudioStreamPlayer = $DeathSound
@onready var player: Player = $Player
@onready var start_position: Marker2D = $StartPosition


func _ready() -> void:
	var file_error: Error = highscore_file.load(HIGHSCORE_FILE)

	if file_error == OK:
		highscores.assign(highscore_file.get_value(
			HIGHSCORE_SECTION, HIGHSCORE_KEY, []))

	hud.update_highscores(highscores)


func game_over() -> void:
	score_timer.stop()
	mob_timer.stop()
	hud.show_game_over()
	music.stop()
	death_sound.play()
	# add to highscore list
	highscores.append(score)
	highscores.sort()
	highscores.reverse()
	highscores = highscores.slice(0, 3)
	hud.update_highscores(highscores)
	highscore_file.set_value(HIGHSCORE_SECTION, HIGHSCORE_KEY, highscores)
	var save_error: Error = highscore_file.save(HIGHSCORE_FILE)
	if save_error != OK:
		push_error("Could not save highscores to %s: %s" % [HIGHSCORE_FILE, error_string(save_error)])
	player.die()


func new_game() -> void:
	lives = start_lives
	hud.update_lives(lives)
	score = 0
	player.start(start_position.position)
	start_timer.start()
	hud.update_score(score)
	hud.show_message("Get Ready")
	get_tree().call_group("mobs", "queue_free")
	music.play()
	_update_mob_interval()


func _on_mob_timer_timeout() -> void:
	# Create a new instance of the Mob scene.
	var mob: Mob = mob_scene.instantiate() as Mob

	# Choose a random location on Path2D.
	var mob_spawn_location: PathFollow2D = $MobPath/MobSpawnLocation
	mob_spawn_location.progress_ratio = randf()

	# Set the mob's position to the random location.
	mob.position = mob_spawn_location.position

	# Set the mob's direction perpendicular to the path direction.
	var direction: float = mob_spawn_location.rotation + PI / 2

	# Add some randomness to the direction.
	direction += randf_range(-PI / 4, PI / 4)
	mob.rotation = direction

	# Choose the velocity for the mob. Mobs get faster as the score rises.
	var speed: float = minimum_speed + score * speed_increment
	var velocity: Vector2 = Vector2(randf_range(speed, speed + speed_range), 0.0)
	mob.linear_velocity = velocity.rotated(direction)

	# Spawn the mob by adding it to the Main scene.
	add_child(mob)


func _on_score_timer_timeout() -> void:
	score += 1
	hud.update_score(score)
	_update_mob_interval()


func _on_start_timer_timeout() -> void:
	mob_timer.start()
	score_timer.start()


# Exponential decay: every interval_half_life points, the remaining distance
# to min_interval halves. The interval shrinks fast at first, then levels off.
func _update_mob_interval() -> void:
	var decay: float = pow(0.5, score / interval_half_life)
	mob_timer.wait_time = min_interval + (start_interval - min_interval) * decay


func _on_player_hit() -> void:
	lives -= 1
	hud.update_lives(lives)
	if lives == 0:
		game_over()
