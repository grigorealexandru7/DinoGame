extends CharacterBody2D

class_name Player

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

var _current_state: CharacterStates = CharacterStates.RUNNING
var _current_health = MAX_HIT_POINTS
var _game_over: bool = false
var _jump_count = 0

var _was_on_floor: bool


func _ready():
	assert(animation != null, "Animation player is missing!")
	assert(collisionRoll != null, "RollCollision is missing!")
	assert(collisionNormal != null, "CharacterCollision is missing")
	
	assert(jump_sfx != null, "Jump sound is missing")
	assert(land_sfx != null, "Land sound is missing")
	assert(hurt_sfx != null, "Hurt sound is missing")
func _physics_process(delta: float) -> void:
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
	
	if Input.is_action_just_pressed("sym_get_hurt"):
		get_hurt()
	
	if Input.is_action_just_pressed("roll"):
		if 	_current_state != CharacterStates.ROLLING:
			_roll_collision_flip_state()
		_current_state = CharacterStates.ROLLING
		animation.play("roll")
		
		if not is_on_floor():
			velocity.y = FALLING_SPEED
	
	if Input.is_action_just_pressed("jump") and _jump_count < MAX_JUMPS:
		if 	_current_state == CharacterStates.ROLLING:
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
	
	if _current_health <= 0:
		_current_state = CharacterStates.DYING
	else:
		_current_state = CharacterStates.HURTING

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
