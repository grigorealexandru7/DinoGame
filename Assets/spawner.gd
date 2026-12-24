extends Marker2D

@export var timer: Timer
@export var obstacles: Array[PackedScene]
@export var container: Node2D

func _ready() -> void:
	assert(timer != null, "Timer is not provided")
	assert(container != null, "NO CONTAINER")


func _on_spawn_timer_timeout() -> void:
	var obstacle = obstacles.pick_random()
	var obstacle_instance = obstacle.instantiate()
	
	container.add_child(obstacle_instance)
	timer.start(randf_range(1.5, 3))
	
