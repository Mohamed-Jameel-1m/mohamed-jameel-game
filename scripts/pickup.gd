extends Area3D

enum PickupType { HEALTH, AMMO, BOOST }

@export var pickup_type: PickupType = PickupType.HEALTH
@export var amount: int = 35

var _visual: MeshInstance3D = null
var _base_y: float = 0.0
var _time: float = 0.0


func _ready() -> void:
	_base_y = position.y
	body_entered.connect(_on_body_entered)

	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 1.15
	col.shape = sph
	add_child(col)

	_visual = MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.65, 0.65, 0.65)
	_visual.mesh = box

	var mat := StandardMaterial3D.new()
	var light := OmniLight3D.new()
	light.omni_range = 4.5
	light.light_energy = 1.8

	match pickup_type:
		PickupType.HEALTH:
			mat.albedo_color = Color(0.15, 0.9, 0.35)
			mat.emission = Color(0.1, 0.85, 0.3)
			light.light_color = Color(0.2, 1.0, 0.4)
		PickupType.AMMO:
			mat.albedo_color = Color(0.95, 0.72, 0.15)
			mat.emission = Color(0.95, 0.65, 0.1)
			light.light_color = Color(1.0, 0.78, 0.2)
		PickupType.BOOST:
			mat.albedo_color = Color(0.2, 0.85, 1.0)
			mat.emission = Color(0.15, 0.8, 1.0)
			light.light_color = Color(0.25, 0.9, 1.0)

	mat.emission_enabled = true
	mat.emission_energy_multiplier = 2.0
	_visual.material_override = mat
	add_child(_visual)
	add_child(light)


func _process(delta: float) -> void:
	_time += delta
	if _visual != null:
		_visual.rotation.y += delta * 2.2
		_visual.position.y = sin(_time * 3.0) * 0.18


func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	match pickup_type:
		PickupType.HEALTH:
			if body.has_method("heal"):
				body.heal(amount)
		PickupType.AMMO:
			if body.has_method("add_ammo"):
				body.add_ammo(amount)
		PickupType.BOOST:
			if body.has_method("activate_boost"):
				body.activate_boost(10.0)
	SoundFX.play("pickup", 0.0)
	queue_free()
