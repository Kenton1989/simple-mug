extends Area2D
class_name FallingNote

@export var id: int = 0
@export var final_y: int = 200
@export_range(0.1, 1000, 0.1, "or_greater") var speed: float = 250

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position += Vector2.DOWN * speed * delta
	if position.y > final_y:
		queue_free()

func _physics_process(delta: float) -> void:
	pass
