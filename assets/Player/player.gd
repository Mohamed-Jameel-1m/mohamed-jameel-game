extends CharacterBody3D

const BULLET_SCENE := preload("res://assets/Player/bullet.tscn")
const ZOMBIE_SCENE := preload("res://assets/Zombie/zombie.tscn")
const PLAYER_SKIN := preload("res://assets/Player/skin_player.png")
const MENU_SCENE := "res://livels/menu.tscn"

@export var SPEED: float = 7.0
@export var RUN_SPEED: float = 11.0
@export var JUMP_VELOCITY: float = 5.2
@export var gravity: float = -18.0
@export var sensitivity: float = 0.004

@export var max_health: int = 100
@export var mag_size: int = 15
@export var reserve_ammo: int = 90
@export var fire_rate: float = 0.18
@export var reload_duration: float = 1.4

@export var normal_fov: float = 75.0
@export var scope_fov: float = 50.0

var health: int = 100
var ammo: int = 15
var kills: int = 0
var is_reloading: bool = false
var is_game_over: bool = false
var is_paused: bool = false
var is_third_person: bool = false

var _fire_timer: float = 0.0
var _step_timer: float = 0.0
var _damage_flash_alpha: float = 0.0
var _boost_timer: float = 0.0
var _toast_timer: float = 0.0
var _muzzle_timer: float = 0.0
var _gun_default_pos: Vector3
var _initial_zombies_checked: bool = false
var _last_zombie_count: int = -1
var _current_level_num: int = 1
var _next_level_path: String = ""
var _level_title_key: String = "lvl_1"
var _boss_waiting: bool = false
var _boss_spawned: bool = false

var _player_holder: Node3D = null
var _player_anim: AnimationPlayer = null
var _player_meshes: Array[MeshInstance3D] = []
var _muzzle_light: OmniLight3D = null
var _muzzle_mesh: MeshInstance3D = null

@onready var head: Node3D = $head
@onready var camera_3d: Camera3D = $head/Camera3D
@onready var gun: Node3D = $head/gun

@onready var health_bar: ProgressBar = $HUD/MarginBottomLeft/VBox/HealthBar
@onready var health_label: Label = $HUD/MarginBottomLeft/VBox/HealthLabel
@onready var boost_label: Label = $HUD/MarginBottomLeft/VBox/BoostLabel
@onready var ammo_label: Label = $HUD/MarginBottomRight/AmmoLabel
@onready var zombies_label: Label = $HUD/MarginTopRight/VBox/ZombiesLabel
@onready var kills_label: Label = $HUD/MarginTopRight/VBox/KillsLabel
@onready var level_label: Label = $HUD/MarginTopLeft/LevelLabel
@onready var boss_bar_container: VBoxContainer = $HUD/BossBarContainer
@onready var boss_name_label: Label = $HUD/BossBarContainer/BossNameLabel
@onready var boss_health_bar: ProgressBar = $HUD/BossBarContainer/BossHealthBar
@onready var boss_hp_label: Label = $HUD/BossBarContainer/BossHPLabel
@onready var toast_panel: PanelContainer = $HUD/ToastPanel
@onready var toast_label: Label = $HUD/ToastPanel/ToastLabel
@onready var damage_flash: ColorRect = $HUD/DamageFlash
@onready var crosshair: TextureRect = $HUD/Crosshair
@onready var result_panel: PanelContainer = $HUD/ResultPanel
@onready var result_title: Label = $HUD/ResultPanel/VBox/ResultTitle
@onready var result_subtitle: Label = $HUD/ResultPanel/VBox/ResultSubtitle
@onready var next_button: Button = $HUD/ResultPanel/VBox/Buttons/NextButton
@onready var resume_button: Button = $HUD/ResultPanel/VBox/Buttons/ResumeButton
@onready var retry_button: Button = $HUD/ResultPanel/VBox/Buttons/RetryButton
@onready var menu_button: Button = $HUD/ResultPanel/VBox/Buttons/MenuButton


func _ready() -> void:
	add_to_group("player")
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	sensitivity = GameManager.mouse_sensitivity
	normal_fov = GameManager.fov
	camera_3d.fov = normal_fov
	health = max_health
	ammo = mag_size
	_gun_default_pos = gun.position
	result_panel.visible = false
	toast_panel.visible = false
	boss_bar_container.visible = false

	_setup_player_character_model()
	_setup_muzzle_flash()
	_detect_level_info()
	_apply_translations()
	_update_hud()


func _setup_player_character_model() -> void:
	var temp_z := ZOMBIE_SCENE.instantiate()
	var holder := temp_z.get_node_or_null("holder")
	if holder != null:
		temp_z.remove_child(holder)
		add_child(holder)
		holder.position = Vector3(0, -1.0, 0)
		holder.rotation = Vector3(0, PI, 0)
		holder.scale = Vector3(11.5, 11.5, 11.5)
		_player_holder = holder
		_player_anim = holder.get_node_or_null("AnimationPlayer")
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = PLAYER_SKIN
		for child in holder.get_node("Skeleton3D").get_children():
			if child is MeshInstance3D:
				child.material_override = mat
				child.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				_player_meshes.append(child)
	temp_z.queue_free()


func _setup_muzzle_flash() -> void:
	_muzzle_light = OmniLight3D.new()
	_muzzle_light.light_color = Color(1.0, 0.78, 0.25)
	_muzzle_light.light_energy = 4.5
	_muzzle_light.omni_range = 7.0
	_muzzle_light.position = Vector3(0.0, 0.08, -0.55)
	_muzzle_light.visible = false
	gun.add_child(_muzzle_light)

	_muzzle_mesh = MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.08
	sph.height = 0.16
	_muzzle_mesh.mesh = sph
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.85, 0.3)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.65, 0.1)
	mat.emission_energy_multiplier = 6.0
	_muzzle_mesh.material_override = mat
	_muzzle_mesh.position = Vector3(0.0, 0.08, -0.55)
	_muzzle_mesh.visible = false
	gun.add_child(_muzzle_mesh)


func _detect_level_info() -> void:
	var scene_path := ""
	if get_tree().current_scene != null:
		scene_path = get_tree().current_scene.scene_file_path
	_current_level_num = 1
	_level_title_key = "lvl_1"
	_next_level_path = "res://livels/level_2.tscn"
	for i in range(GameManager.LEVELS.size()):
		var lvl: Dictionary = GameManager.LEVELS[i]
		if scene_path.ends_with(lvl["path"].get_file()):
			_current_level_num = lvl["num"]
			_level_title_key = lvl["key"]
			if i + 1 < GameManager.LEVELS.size():
				_next_level_path = GameManager.LEVELS[i + 1]["path"]
			else:
				_next_level_path = ""
			break


func _apply_translations() -> void:
	level_label.text = GameManager.tr_text(_level_title_key)
	boss_name_label.text = GameManager.tr_text("boss_name")
	resume_button.text = GameManager.tr_text("resume")
	next_button.text = GameManager.tr_text("next_level")
	retry_button.text = GameManager.tr_text("retry")
	menu_button.text = GameManager.tr_text("main_menu")


func set_boss_waiting(waiting: bool) -> void:
	_boss_waiting = waiting


func show_toast(msg: String, duration: float = 3.0) -> void:
	toast_label.text = msg
	toast_panel.visible = true
	_toast_timer = duration


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not is_game_over:
		_toggle_pause()
		return

	if is_game_over or is_paused:
		return

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_V:
		_toggle_camera_mode()
		return

	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		head.rotate_y(-event.relative.x * sensitivity)
		camera_3d.rotate_x(-event.relative.y * sensitivity)
		camera_3d.rotation.x = clamp(camera_3d.rotation.x, deg_to_rad(-65), deg_to_rad(65))
		if _player_holder != null:
			_player_holder.rotation.y = head.rotation.y + PI


func _toggle_camera_mode() -> void:
	is_third_person = not is_third_person
	for m in _player_meshes:
		if is_third_person:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		else:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	gun.visible = not is_third_person


func _process(delta: float) -> void:
	if _damage_flash_alpha > 0.0:
		_damage_flash_alpha = maxf(0.0, _damage_flash_alpha - delta * 2.5)
		damage_flash.color.a = _damage_flash_alpha

	if _muzzle_timer > 0.0:
		_muzzle_timer -= delta
		if _muzzle_timer <= 0.0:
			_muzzle_light.visible = false
			_muzzle_mesh.visible = false

	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			toast_panel.visible = false

	if is_game_over or is_paused:
		return

	if _boost_timer > 0.0:
		_boost_timer -= delta
		boost_label.visible = true
		boost_label.text = "⚡ x2 (%ds)" % ceili(_boost_timer)
		if _boost_timer <= 0.0:
			boost_label.visible = false

	if _fire_timer > 0.0:
		_fire_timer -= delta

	# Camera position & FOV (1st/3rd person + ADS)
	var is_scoping := Input.is_action_pressed("scop") and not is_third_person
	var target_fov := scope_fov if is_scoping else normal_fov
	camera_3d.fov = lerpf(camera_3d.fov, target_fov, delta * 12.0)

	var target_cam_pos := Vector3(0.45, 0.45, 3.0) if is_third_person else Vector3.ZERO
	camera_3d.position = camera_3d.position.lerp(target_cam_pos, delta * 10.0)

	var target_gun_pos := Vector3(0.0, -0.35, -0.5) if is_scoping else _gun_default_pos
	gun.position = gun.position.lerp(target_gun_pos, delta * 12.0)

	# Shoot
	if Input.is_action_pressed("shoot") and _fire_timer <= 0.0 and not is_reloading:
		_shoot()

	# Reload
	if Input.is_action_just_pressed("reload") and not is_reloading and ammo < mag_size and reserve_ammo > 0:
		_start_reload()

	# Update zombies count, kills & check Boss / victory
	var zombies := get_tree().get_nodes_in_group("zombies")
	var zombies_count := zombies.size()
	if _last_zombie_count >= 0 and zombies_count < _last_zombie_count:
		kills += (_last_zombie_count - zombies_count)
	_last_zombie_count = zombies_count

	zombies_label.text = "%s: %d" % [GameManager.tr_text("zombies_left"), zombies_count]
	kills_label.text = "%s: %d" % [GameManager.tr_text("kills"), kills]

	# Update Boss Bar if a boss exists
	var boss := get_tree().get_first_node_in_group("boss")
	if boss != null and is_instance_valid(boss):
		boss_bar_container.visible = true
		boss_health_bar.max_value = boss.max_health
		boss_health_bar.value = boss.health
		boss_hp_label.text = "%d / %d" % [maxi(0, boss.health), boss.max_health]
	else:
		boss_bar_container.visible = false

	if zombies_count > 0:
		_initial_zombies_checked = true
	elif _initial_zombies_checked and not is_game_over:
		if _boss_waiting and not _boss_spawned:
			_boss_waiting = false
			_boss_spawned = true
			var ctrl := get_tree().current_scene
			if ctrl != null and ctrl.has_method("spawn_boss"):
				ctrl.spawn_boss()
				show_toast(GameManager.tr_text("boss_incoming"), 4.5)
				SoundFX.play("boss_roar", 2.0, 0.02)
		else:
			_win_game()


func _physics_process(delta: float) -> void:
	if is_game_over or is_paused:
		return

	if not is_on_floor():
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var boost_mult := 1.45 if _boost_timer > 0.0 else 1.0
	var current_speed := (RUN_SPEED if Input.is_action_pressed("run") else SPEED) * boost_mult
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
		if is_on_floor():
			_step_timer -= delta
			if _step_timer <= 0.0:
				SoundFX.play("step", -10.0, 0.12)
				_step_timer = 0.28 if Input.is_action_pressed("run") else 0.42
		if _player_anim != null and not _player_anim.is_playing():
			_player_anim.play("mixamo_com")
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)
		if _player_anim != null and _player_anim.is_playing():
			_player_anim.pause()

	move_and_slide()


func _shoot() -> void:
	if ammo <= 0:
		if reserve_ammo > 0:
			_start_reload()
		return

	ammo -= 1
	_fire_timer = fire_rate
	_update_hud()
	SoundFX.play("shoot", -2.0)

	_muzzle_light.visible = true
	_muzzle_mesh.visible = true
	_muzzle_timer = 0.07

	var bullet := BULLET_SCENE.instantiate() as Area3D
	if _boost_timer > 0.0:
		bullet.damage = 50
	get_tree().current_scene.add_child(bullet)
	var cam_transform := camera_3d.global_transform
	bullet.global_transform = cam_transform
	bullet.global_position = cam_transform.origin + (-cam_transform.basis.z * 0.9)

	gun.position.z += 0.07

	if ammo == 0 and reserve_ammo > 0:
		_start_reload()


func _start_reload() -> void:
	is_reloading = true
	SoundFX.play("reload", -2.0, 0.03)
	_update_hud()
	await get_tree().create_timer(reload_duration).timeout
	if not is_instance_valid(self) or is_game_over:
		return
	var needed := mag_size - ammo
	var to_load := mini(needed, reserve_ammo)
	ammo += to_load
	reserve_ammo -= to_load
	is_reloading = false
	_update_hud()


func take_damage(amount: int) -> void:
	if is_game_over:
		return
	health = maxi(0, health - amount)
	_damage_flash_alpha = 0.45
	SoundFX.play("player_hurt", 0.0)
	_update_hud()
	if health <= 0:
		_lose_game()


func heal(amount: int) -> void:
	health = mini(max_health, health + amount)
	_update_hud()
	show_toast(GameManager.tr_text("pickup_health"), 2.2)


func add_ammo(amount: int) -> void:
	reserve_ammo += amount
	_update_hud()
	show_toast(GameManager.tr_text("pickup_ammo"), 2.2)


func activate_boost(duration: float = 10.0) -> void:
	_boost_timer = duration
	show_toast(GameManager.tr_text("pickup_boost"), 2.8)


func _update_hud() -> void:
	health_bar.max_value = max_health
	health_bar.value = health
	health_label.text = "%s: %d / %d" % [GameManager.tr_text("health"), health, max_health]
	if is_reloading:
		ammo_label.text = GameManager.tr_text("reloading")
	else:
		ammo_label.text = "%s: %d / %d" % [GameManager.tr_text("ammo"), ammo, reserve_ammo]


func _toggle_pause() -> void:
	is_paused = not is_paused
	get_tree().paused = is_paused
	if is_paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		result_title.text = GameManager.tr_text("pause_title")
		result_subtitle.text = GameManager.tr_text("pause_sub")
		resume_button.visible = true
		next_button.visible = false
		result_panel.visible = true
		crosshair.visible = false
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		result_panel.visible = false
		crosshair.visible = true


func _win_game() -> void:
	is_game_over = true
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	crosshair.visible = false
	resume_button.visible = false
	SoundFX.play("win", 0.0, 0.0)
	GameManager.unlock_next_level(_current_level_num)
	if _next_level_path != "":
		result_title.text = GameManager.tr_text("win_title")
		result_subtitle.text = "%s\n%s: %d" % [GameManager.tr_text("win_sub"), GameManager.tr_text("kills"), kills]
		next_button.visible = true
	else:
		result_title.text = GameManager.tr_text("win_all_title")
		result_subtitle.text = "%s\n%s: %d" % [GameManager.tr_text("win_all_sub"), GameManager.tr_text("kills"), kills]
		next_button.visible = false
	result_panel.visible = true


func _lose_game() -> void:
	is_game_over = true
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	crosshair.visible = false
	resume_button.visible = false
	next_button.visible = false
	SoundFX.play("lose", 0.0, 0.0)
	result_title.text = GameManager.tr_text("lose_title")
	result_subtitle.text = "%s\n%s: %d" % [GameManager.tr_text("lose_sub"), GameManager.tr_text("kills"), kills]
	result_panel.visible = true


func _on_resume_button_pressed() -> void:
	SoundFX.play("click")
	if is_paused:
		_toggle_pause()


func _on_retry_button_pressed() -> void:
	SoundFX.play("click")
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_next_button_pressed() -> void:
	SoundFX.play("click")
	if _next_level_path != "":
		get_tree().paused = false
		get_tree().change_scene_to_file(_next_level_path)


func _on_menu_button_pressed() -> void:
	SoundFX.play("click")
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_SCENE)
