extends Node

@export var mob_scene: PackedScene
@export var minimum_speed: float = 150.0 # Lower bound of the mob speed range at score 0 (pixels/sec).
@export var speed_range: float = 100.0 # Spread between slowest and fastest mob (pixels/sec).
@export var speed_increment: float = 2.0 # Mob speed gained per point (pixels/sec).
@export var start_interval: float = 0.5 # Seconds between mob spawns at score 0.
@export var min_interval: float = 0.2 # Spawn interval the game approaches but never goes below.
@export var interval_half_life: float = 15.0 # Points until the interval is halfway to min_interval.

var score: int
var highscores: Array[int]


func game_over() -> void:
	$ScoreTimer.stop()
	$MobTimer.stop()
	$HUD.show_game_over()
	$Music.stop()
	$DeathSound.play()
	# add to highscore list
	highscores.append(score)
	highscores.sort()
	highscores.reverse()
	highscores = highscores.slice(0, 3)
	$HUD.update_highscores(highscores)


func new_game() -> void:
	score = 0
	$Player.start($StartPosition.position)
	$StartTimer.start()
	$HUD.update_score(score)
	$HUD.show_message("Get Ready")
	get_tree().call_group("mobs", "queue_free")
	$Music.play()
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
	$HUD.update_score(score)
	_update_mob_interval()


func _on_start_timer_timeout() -> void:
	$MobTimer.start()
	$ScoreTimer.start()


# Exponential decay: every interval_half_life points, the remaining distance
# to min_interval halves. The interval shrinks fast at first, then levels off.
func _update_mob_interval() -> void:
	var decay: float = pow(0.5, score / interval_half_life)
	$MobTimer.wait_time = min_interval + (start_interval - min_interval) * decay
