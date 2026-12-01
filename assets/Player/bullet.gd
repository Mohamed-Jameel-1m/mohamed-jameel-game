extends Area3D

@export var speed: float = 55.0
@export var damage: int = 25
@export var lifetime: float = 2.5

var _time_alive: float = 0.0


func _physics_process(delta: float) -> void:
	global_position += -global_transform.basis.z * speed * delta
	_time_alive += delta
	if _time_alive >= lifetime:
		queue_free()


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		return
	if body.has_method("take_damage"):
		body.take_damage(damage)
		SoundFX.play("hit", -4.0)
	queue_free()
