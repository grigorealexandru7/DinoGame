extends Area2D

@export var offset_y: float
@export var velocity_x: float

func _ready() -> void:
	assert(velocity_x != null, "Velocity is missing")
	self.position.y = offset_y

func _process(delta: float) -> void:
	self.position.x += velocity_x * delta
	

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.get_hurt()
