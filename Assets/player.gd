extends CharacterBody2D

class_name Player

signal died
signal paused(is_paused: bool)

const JUMP_VELOCITY = -400.0
const FALLING_SPEED = 800.0
const MAX_HIT_POINTS = 3
const MAX_JUMPS = 2

enum CharacterStates {
	RUNNING,
	FALLING,
	ROLLING,
	JUMPING,
	HURTING,
	DYING
}

@export var animation: AnimatedSprite2D

@export var collisionRoll: CollisionShape2D
@export var collisionNormal: CollisionShape2D

@export var jump_sfx: AudioStreamPlayer2D
@export var hurt_sfx: AudioStreamPlayer2D
@export var land_sfx: AudioStreamPlayer2D

@export var parallaxes: Array[Parallax2D] = []
@export var spawner: Marker2D

var _current_state: CharacterStates = CharacterStates.RUNNING
var _current_health = MAX_HIT_POINTS
var _game_over: bool = false
var _jump_count = 0

var _was_on_floor: bool

var _saved_autoscrolls: Dictionary = {}
var _saved_scroll_scales: Dictionary = {}
var _saved_spawner_process_mode: Node.ProcessMode
var _world_stopped: bool = false


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	assert(animation != null, "Animation player is missing!")
	assert(collisionRoll != null, "RollCollision is missing!")
	assert(collisionNormal != null, "CharacterCollision is missing")

	assert(jump_sfx != null, "Jump sound is missing")
	assert(land_sfx != null, "Land sound is missing")
	assert(hurt_sfx != null, "Hurt sound is missing")
	assert(parallaxes.size() == 10, "Expected 10 Parallax2D nodes!")
	assert(spawner != null, "Spawner Marker2D is missing")

	for layer in parallaxes:
		assert(layer != null, "One of the Parallax2D slots is empty!")
		_saved_autoscrolls[layer] = layer.autoscroll
		_saved_scroll_scales[layer] = layer.scroll_scale

	_saved_spawner_process_mode = spawner.process_mode

	died.connect(_stop_world)
	paused.connect(_on_paused)


func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return

	_was_on_floor = is_on_floor()
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		_jump_count = 0

	if _game_over == false:
		if _current_state != CharacterStates.DYING:
			if not is_on_floor():
				if (_current_state != CharacterStates.ROLLING &&
					_current_state != CharacterStates.HURTING):
					if velocity.y < 0:
						_current_state = CharacterStates.JUMPING
					else:
						_current_state = CharacterStates.FALLING
			else:
				if (_current_state != CharacterStates.ROLLING &&
					_current_state != CharacterStates.HURTING):
					_current_state = CharacterStates.RUNNING



	if Input.is_action_just_pressed("roll"):
		if _current_state != CharacterStates.ROLLING:
			_roll_collision_flip_state()
		_current_state = CharacterStates.ROLLING
		animation.play("roll")

		if not is_on_floor():
			velocity.y = FALLING_SPEED

	if Input.is_action_just_pressed("jump") and _jump_count < MAX_JUMPS:
		if _current_state == CharacterStates.ROLLING:
			_roll_collision_flip_state()
		_current_state = CharacterStates.JUMPING
		velocity.y = JUMP_VELOCITY
		add_juice_on_jump()

		_jump_count += 1

	var has_landed = move_and_slide()

	if _was_on_floor == false && has_landed == true:
		add_juice_on_landing()

	if _game_over == false:
		_update_animation()


func _update_animation():
	match _current_state:
		CharacterStates.RUNNING:
			animation.play("run")
		CharacterStates.FALLING:
			animation.play("fall")
		CharacterStates.ROLLING:
			animation.play("roll")
		CharacterStates.JUMPING:
			animation.play("jump")
		CharacterStates.HURTING:
			animation.play("hurt")
		CharacterStates.DYING:
			animation.play("die")


func get_hurt():
	add_juice_on_hit()
	_current_health -= 1

	if _current_health == 0:
		if _current_state != CharacterStates.DYING:
			_current_state = CharacterStates.DYING
			died.emit()
			
	else:
		_current_state = CharacterStates.HURTING


func set_paused(is_paused: bool) -> void:
	paused.emit(is_paused)


func _on_paused(is_paused: bool) -> void:
	if is_paused:
		_stop_world()
	else:
		_resume_world()


func _stop_world() -> void:
	if _world_stopped:
		return
	_world_stopped = true
	for layer in parallaxes:
		if layer == null:
			continue
		_saved_autoscrolls[layer] = layer.autoscroll
		_saved_scroll_scales[layer] = layer.scroll_scale
		layer.autoscroll = Vector2.ZERO
		layer.scroll_scale = Vector2.ZERO
		layer.ignore_camera_scroll = true

	if spawner != null:
		_saved_spawner_process_mode = spawner.process_mode
		spawner.process_mode = Node.PROCESS_MODE_DISABLED


func _resume_world() -> void:
	if not _world_stopped:
		return
	_world_stopped = false
	for layer in parallaxes:
		if layer == null:
			continue
		layer.ignore_camera_scroll = false
		layer.scroll_scale = _saved_scroll_scales[layer]
		layer.autoscroll = _saved_autoscrolls[layer]

	if spawner != null:
		spawner.process_mode = _saved_spawner_process_mode


func on_animation_finished() -> void:
	if animation.animation == "roll":
		_current_state = CharacterStates.RUNNING
		_roll_collision_flip_state()
	if animation.animation == "hurt":
		_current_state = CharacterStates.RUNNING
	if animation.animation == "die":
		_game_over = true


func _roll_collision_flip_state():
	collisionRoll.disabled = !collisionRoll.disabled
	collisionNormal.disabled = !collisionNormal.disabled


func add_juice_on_landing():
	land_sfx.play()
func add_juice_on_jump():
	jump_sfx.play()
func add_juice_on_hit():
	hurt_sfx.play()
