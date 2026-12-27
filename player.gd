class_name Player
extends Area2D

signal hit

@export var speed: float = 400.0 # How fast the player will move (pixels/sec).

var screen_size: Vector2 # Size of the game window.
var blink_tween: Tween
var is_invulnerable: bool = false # Ignores further hits until the invulnerability ends.

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var invulnerability_timer: Timer = $InvulnerabilityTimer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size
	hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var velocity: Vector2 = Vector2.ZERO # The player's movement vector.
	if Input.is_action_pressed("move_right"):
		velocity.x += 1
	if Input.is_action_pressed("move_left"):
		velocity.x -= 1
	if Input.is_action_pressed("move_down"):
		velocity.y += 1
	if Input.is_action_pressed("move_up"):
		velocity.y -= 1

	if velocity.length() > 0:
		velocity = velocity.normalized() * speed
		animated_sprite_2d.play()
	else:
		animated_sprite_2d.stop()

	position += velocity * delta
	position = position.clamp(Vector2.ZERO, screen_size)

	if velocity.x != 0:
		animated_sprite_2d.animation = "walk"
		animated_sprite_2d.flip_v = false
		# See the note below about the following boolean assignment.
		animated_sprite_2d.flip_h = velocity.x < 0
	elif velocity.y != 0:
		animated_sprite_2d.animation = "up"
		animated_sprite_2d.flip_v = velocity.y > 0


func _on_body_entered(_body: Node2D) -> void:
	# Several mobs can enter in the same physics frame, before the deferred
	# disable below takes effect. Only the first one counts.
	if is_invulnerable:
		return
	is_invulnerable = true

	# Must be deferred as we can't change physics properties on a physics callback.
	collision_shape_2d.set_deferred("disabled", true)
	invulnerability_timer.start()

	blink_tween = create_tween()
	blink_tween.tween_property(self, "modulate:a", 0.2, 0.1)
	blink_tween.tween_property(self, "modulate:a", 1.0, 0.1)
	blink_tween.set_loops(6)

	# Emit last: on the final hit, Main calls die() synchronously, which must be
	# able to stop the timer and tween started above.
	hit.emit()


func start(pos: Vector2) -> void:
	position = pos
	show()
	collision_shape_2d.disabled = false
	is_invulnerable = false
	_reset()


func _on_invulnerability_timer_timeout() -> void:
	collision_shape_2d.set_deferred("disabled", false)
	is_invulnerable = false
	_reset()


func die() -> void:
	hide()
	_reset()


func _reset() -> void:
	invulnerability_timer.stop()
	if blink_tween != null:
		blink_tween.kill()
	modulate.a = 1.0
