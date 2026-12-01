extends Node3D

const ZOMBIE_SCENE := preload("res://assets/Zombie/zombie.tscn")
const PICKUP_SCRIPT := preload("res://scripts/pickup.gd")

@export var zombie_speed: float = 3.8
@export var zombie_health: int = 75
@export var zombie_damage: int = 10
@export var player_reserve_ammo: int = 105
@export var flashlight_energy: float = 0.6
@export var arena_half_size: float = 25.0
@export var pickup_count: int = 4
@export var has_boss: bool = false
@export var boss_health: int = 1200
@export var boss_speed: float = 5.4
@export var boss_damage: int = 32


func _ready() -> void:
	_setup_arena_size()
	_create_arena_walls()
	_spawn_pickups()

	var player := get_tree().get_first_node_in_group("player")
	if player != null:
		player.reserve_ammo = player_reserve_ammo
		if player.has_node("head/Camera3D/Flashlight"):
			player.get_node("head/Camera3D/Flashlight").light_energy = flashlight_energy
		if player.has_method("set_boss_waiting"):
			player.set_boss_waiting(has_boss)
		if player.has_method("_update_hud"):
			player._update_hud()

	for z in get_tree().get_nodes_in_group("zombies"):
		z.speed = zombie_speed
		z.max_health = zombie_health
		z.health = zombie_health
		z.damage = zombie_damage


func _setup_arena_size() -> void:
	if arena_half_size <= 25.0:
		return
	var full_size := arena_half_size * 2.0
	var nav_region := get_node_or_null("NavigationRegion3D") as NavigationRegion3D
	if nav_region != null:
		var floor_mesh := nav_region.get_node_or_null("floor/MeshInstance3D") as MeshInstance3D
		if floor_mesh != null and floor_mesh.mesh is BoxMesh:
			var bm := floor_mesh.mesh.duplicate() as BoxMesh
			bm.size = Vector3(full_size, 0.1, full_size)
			floor_mesh.mesh = bm
		var floor_col := nav_region.get_node_or_null("floor/CollisionShape3D") as CollisionShape3D
		if floor_col != null and floor_col.shape is BoxShape3D:
			var bs := floor_col.shape.duplicate() as BoxShape3D
			bs.size = Vector3(full_size, 0.1, full_size)
			floor_col.shape = bs
		# Expand navigation mesh to cover larger arena
		var nm := NavigationMesh.new()
		var h := arena_half_size - 1.0
		nm.vertices = PackedVector3Array([
			Vector3(-h, 0.45, -h),
			Vector3(h, 0.45, -h),
			Vector3(h, 0.45, h),
			Vector3(-h, 0.45, h),
		])
		nm.polygons = [
			PackedInt32Array([0, 1, 2]),
			PackedInt32Array([0, 2, 3]),
		]
		nm.agent_radius = 0.75
		nav_region.navigation_mesh = nm


func _create_arena_walls() -> void:
	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.2, 0.22, 0.27, 1.0)

	var h := arena_half_size + 0.25
	var span := arena_half_size * 2.0 + 1.0
	var walls_data := [
		[Vector3(0, 2.5, -h), Vector3(span, 5, 0.5)],
		[Vector3(0, 2.5, h), Vector3(span, 5, 0.5)],
		[Vector3(-h, 2.5, 0), Vector3(0.5, 5, span)],
		[Vector3(h, 2.5, 0), Vector3(0.5, 5, span)],
	]

	for data in walls_data:
		var body := StaticBody3D.new()
		body.position = data[0]
		var mesh_inst := MeshInstance3D.new()
		var box_mesh := BoxMesh.new()
		box_mesh.size = data[1]
		mesh_inst.mesh = box_mesh
		mesh_inst.material_override = wall_mat
		var col := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = data[1]
		col.shape = box_shape
		body.add_child(mesh_inst)
		body.add_child(col)
		add_child(body)


func _spawn_pickups() -> void:
	var spread := arena_half_size - 5.0
	for i in range(pickup_count):
		var p := Area3D.new()
		p.set_script(PICKUP_SCRIPT)
		var kind := i % 3
		p.pickup_type = kind
		if kind == 0:
			p.amount = 35
		elif kind == 1:
			p.amount = 45
		else:
			p.amount = 10
		var angle := (TAU / maxf(1.0, float(pickup_count))) * float(i)
		var dist := randf_range(8.0, spread)
		p.position = Vector3(cos(angle) * dist, 1.0, sin(angle) * dist)
		add_child(p)


func spawn_boss() -> void:
	var boss := ZOMBIE_SCENE.instantiate()
	boss.is_boss = true
	boss.speed = boss_speed
	boss.max_health = boss_health
	boss.health = boss_health
	boss.damage = boss_damage
	boss.attack_range = 3.8
	boss.attack_cooldown = 1.25
	boss.scale = Vector3(32, 32, 32)
	boss.position = Vector3(0.0, 1.2, -arena_half_size + 7.0)
	add_child(boss)
