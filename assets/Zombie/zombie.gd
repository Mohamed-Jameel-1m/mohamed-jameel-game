extends CharacterBody3D

signal died

const ZOMBIE_SKINS := [
	preload("res://assets/Zombie/skin_orc.png"),
	preload("res://assets/Zombie/skin_crimson.png"),
	preload("res://assets/Zombie/skin_toxic.png"),
	preload("res://assets/Zombie/skin_frost.png"),
]
const BOSS_SKIN := preload("res://assets/Zombie/skin_boss.png")

@export var speed: float = 4.5
@export var gravity: float = -18.0
@export var max_health: int = 100
@export var damage: int = 15
@export var attack_range: float = 2.2
@export var attack_cooldown: float = 1.1
@export var is_boss: bool = false

var health: int = 100
var _attack_timer: float = 0.0
var _is_dead: bool = false
var _hit_flash_timer: float = 0.0
var _skin_mat: StandardMaterial3D = null
var player: CharacterBody3D = null

@onready var navigation_agent_3d: NavigationAgent3D = $NavigationAgent3D


func _ready() -> void:
	add_to_group("zombies")
	if is_boss:
		add_to_group("boss")
	health = max_health
	player = get_node_or_null("%player")
	if player == null:
		player = get_tree().get_first_node_in_group("player") as CharacterBody3D

	_apply_skin()

	if has_node("holder/AnimationPlayer"):
		$holder/AnimationPlayer.play("mixamo_com")


func _apply_skin() -> void:
	var skel := get_node_or_null("holder/Skeleton3D")
	if skel == null:
		return
	_skin_mat = StandardMaterial3D.new()
	if is_boss:
		_skin_mat.albedo_texture = BOSS_SKIN
		_skin_mat.emission_enabled = true
		_skin_mat.emission = Color(0.35, 0.04, 0.12)
		_skin_mat.emission_energy_multiplier = 0.45
		var aura := OmniLight3D.new()
		aura.light_color = Color(1.0, 0.15, 0.25)
		aura.light_energy = 3.0
		aura.omni_range = 10.0
		aura.position = Vector3(0, 0.12, 0)
		add_child(aura)
	else:
		_skin_mat.albedo_texture = ZOMBIE_SKINS[randi() % ZOMBIE_SKINS.size()]

	for child in skel.get_children():
		if child is MeshInstance3D:
			child.material_override = _skin_mat


func _physics_process(delta: float) -> void:
	if _is_dead:
		return

	if _hit_flash_timer > 0.0:
		_hit_flash_timer -= delta
		if _hit_flash_timer <= 0.0 and _skin_mat != null:
			_skin_mat.albedo_color = Color.WHITE

	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as CharacterBody3D
		return

	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0

	var dist := global_position.distance_to(player.global_position)
	if dist > attack_range * 0.85:
		var next_pos := navigation_agent_3d.get_next_path_position()
		var dir := next_pos - global_position
		dir.y = 0.0
		if dir.length_squared() > 0.001:
			dir = dir.normalized()
			velocity.x = dir.x * speed
			velocity.z = dir.z * speed
		else:
			velocity.x = 0.0
			velocity.z = 0.0
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	var look_target := Vector3(player.global_position.x, global_position.y, player.global_position.z)
	if look_target.distance_to(global_position) > 0.1 and has_node("holder"):
		$holder.look_at(look_target, Vector3.UP)

	if _attack_timer > 0.0:
		_attack_timer -= delta

	if dist <= attack_range and _attack_timer <= 0.0:
		if player.has_method("take_damage"):
			player.take_damage(damage)
			_attack_timer = attack_cooldown

	move_and_slide()


func take_damage(amount: int) -> void:
	if _is_dead:
		return
	health -= amount
	if _skin_mat != null:
		_skin_mat.albedo_color = Color(1.0, 0.35, 0.35)
		_hit_flash_timer = 0.12
	if health <= 0:
		_die()


func _die() -> void:
	_is_dead = true
	remove_from_group("zombies")
	if is_boss:
		remove_from_group("boss")
	emit_signal("died")
	SoundFX.play("zombie_die", -1.0 if not is_boss else 2.0)

	if has_node("CollisionShape3D"):
		$CollisionShape3D.set_deferred("disabled", true)
	if has_node("holder/AnimationPlayer"):
		$holder/AnimationPlayer.stop()

	var tween := create_tween()
	tween.set_parallel(true)
	if has_node("holder"):
		tween.tween_property($holder, "rotation:x", deg_to_rad(85.0), 0.32)
		tween.tween_property($holder, "scale", Vector3.ZERO, 0.38)
	tween.chain().tween_callback(queue_free)


func make_path() -> void:
	if _is_dead:
		return
	if player != null and is_instance_valid(player):
		navigation_agent_3d.target_position = player.global_position


func _on_timer_timeout() -> void:
	make_path()
