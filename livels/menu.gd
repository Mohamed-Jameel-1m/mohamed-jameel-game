extends Control

const ZOMBIE_SCENE := preload("res://assets/Zombie/zombie.tscn")
const PLAYER_SKIN := preload("res://assets/Player/skin_player.png")
const BOSS_SKIN := preload("res://assets/Zombie/skin_boss.png")

const LEVEL_COLORS := [
	Color(0.14, 0.58, 0.28, 1),
	Color(0.22, 0.55, 0.68, 1),
	Color(0.82, 0.48, 0.12, 1),
	Color(0.75, 0.22, 0.18, 1),
	Color(0.55, 0.10, 0.35, 1),
]

@onready var main_card: PanelContainer = $CenterContainer/MainCard
@onready var settings_card: PanelContainer = $CenterContainer/SettingsCard
@onready var title_label: Label = $CenterContainer/MainCard/VBox/Title
@onready var subtitle_label: Label = $CenterContainer/MainCard/VBox/Subtitle
@onready var levels_vbox: VBoxContainer = $CenterContainer/MainCard/VBox/LevelsVBox
@onready var settings_button: Button = $CenterContainer/MainCard/VBox/BottomRow/SettingsButton
@onready var quit_button: Button = $CenterContainer/MainCard/VBox/BottomRow/QuitButton
@onready var controls_hint: Label = $CenterContainer/MainCard/VBox/ControlsHint

@onready var settings_title: Label = $CenterContainer/SettingsCard/VBox/SettingsTitle
@onready var lang_label: Label = $CenterContainer/SettingsCard/VBox/LangRow/LangLabel
@onready var lang_option: OptionButton = $CenterContainer/SettingsCard/VBox/LangRow/LangOption
@onready var vol_label: Label = $CenterContainer/SettingsCard/VBox/VolRow/VolLabel
@onready var vol_slider: HSlider = $CenterContainer/SettingsCard/VBox/VolRow/VolSlider
@onready var sens_label: Label = $CenterContainer/SettingsCard/VBox/SensRow/SensLabel
@onready var sens_slider: HSlider = $CenterContainer/SettingsCard/VBox/SensRow/SensSlider
@onready var fov_label: Label = $CenterContainer/SettingsCard/VBox/FovRow/FovLabel
@onready var fov_slider: HSlider = $CenterContainer/SettingsCard/VBox/FovRow/FovSlider
@onready var reset_button: Button = $CenterContainer/SettingsCard/VBox/ResetButton
@onready var back_button: Button = $CenterContainer/SettingsCard/VBox/BackButton

@onready var camera_pivot: Node3D = $BgViewportContainer/SubViewport/CameraPivot
@onready var bg_actors: Node3D = $BgViewportContainer/SubViewport/Actors


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_populate_3d_background()
	_populate_languages()
	_sync_sliders()
	_rebuild_level_buttons()
	_apply_translations()
	GameManager.language_changed.connect(_on_language_changed)


func _process(delta: float) -> void:
	if camera_pivot != null:
		camera_pivot.rotate_y(delta * 0.22)


func _populate_3d_background() -> void:
	# Spawn player character + 2 zombies/boss in the 3D menu background
	var actors_data := [
		{"pos": Vector3(-1.8, 0.1, 0.5), "rot": 0.4, "scale": 14.0, "skin": PLAYER_SKIN},
		{"pos": Vector3(2.2, 0.1, -1.2), "rot": -0.8, "scale": 20.0, "skin": BOSS_SKIN},
		{"pos": Vector3(3.8, 0.1, 1.5), "rot": -1.2, "scale": 14.0, "skin": null},
	]
	for d in actors_data:
		var inst := ZOMBIE_SCENE.instantiate()
		var holder := inst.get_node_or_null("holder")
		if holder != null:
			inst.remove_child(holder)
			bg_actors.add_child(holder)
			holder.position = d["pos"]
			holder.rotation.y = d["rot"]
			holder.scale = Vector3.ONE * float(d["scale"])
			if d["skin"] != null:
				var mat := StandardMaterial3D.new()
				mat.albedo_texture = d["skin"]
				for child in holder.get_node("Skeleton3D").get_children():
					if child is MeshInstance3D:
						child.material_override = mat
			var anim := holder.get_node_or_null("AnimationPlayer")
			if anim != null:
				anim.play("mixamo_com")
		inst.queue_free()


func _populate_languages() -> void:
	lang_option.clear()
	var selected_idx := 0
	for i in range(GameManager.LANGUAGES.size()):
		var lang: Dictionary = GameManager.LANGUAGES[i]
		lang_option.add_item(lang["name"], i)
		if lang["code"] == GameManager.language:
			selected_idx = i
	lang_option.select(selected_idx)


func _sync_sliders() -> void:
	vol_slider.set_value_no_signal(GameManager.master_volume)
	sens_slider.set_value_no_signal(GameManager.mouse_sensitivity)
	fov_slider.set_value_no_signal(GameManager.fov)


func _rebuild_level_buttons() -> void:
	for child in levels_vbox.get_children():
		child.queue_free()

	for i in range(GameManager.LEVELS.size()):
		var lvl: Dictionary = GameManager.LEVELS[i]
		var lvl_num: int = lvl["num"]
		var is_unlocked := lvl_num <= GameManager.unlocked_level

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 50)
		btn.add_theme_font_size_override("font_size", 20)

		var style := StyleBoxFlat.new()
		style.corner_radius_top_left = 10
		style.corner_radius_top_right = 10
		style.corner_radius_bottom_right = 10
		style.corner_radius_bottom_left = 10

		if is_unlocked:
			style.bg_color = LEVEL_COLORS[i]
			btn.text = GameManager.tr_text(lvl["key"])
			btn.disabled = false
			btn.pressed.connect(_on_level_pressed.bind(lvl["path"]))
		else:
			style.bg_color = Color(0.16, 0.17, 0.21, 0.85)
			btn.text = "🔒 %s (%s)" % [GameManager.tr_text(lvl["key"]), GameManager.tr_text("locked")]
			btn.disabled = true

		btn.add_theme_stylebox_override("normal", style)
		btn.add_theme_stylebox_override("disabled", style)
		levels_vbox.add_child(btn)


func _apply_translations() -> void:
	title_label.text = GameManager.tr_text("game_title")
	subtitle_label.text = GameManager.tr_text("menu_subtitle")
	settings_button.text = GameManager.tr_text("settings")
	quit_button.text = GameManager.tr_text("quit")
	controls_hint.text = GameManager.tr_text("controls_hint")

	settings_title.text = GameManager.tr_text("settings")
	lang_label.text = GameManager.tr_text("language")
	vol_label.text = "%s: %d%%" % [GameManager.tr_text("volume"), int(round(GameManager.master_volume * 100.0))]
	sens_label.text = "%s: %.4f" % [GameManager.tr_text("sensitivity"), GameManager.mouse_sensitivity]
	fov_label.text = "%s: %d" % [GameManager.tr_text("fov"), int(GameManager.fov)]
	reset_button.text = GameManager.tr_text("reset_progress")
	back_button.text = GameManager.tr_text("back")


func _on_language_changed(_lang_code: String) -> void:
	_rebuild_level_buttons()
	_apply_translations()


func _on_level_pressed(path: String) -> void:
	SoundFX.play("click")
	get_tree().change_scene_to_file(path)


func _on_settings_button_pressed() -> void:
	SoundFX.play("click")
	main_card.visible = false
	settings_card.visible = true


func _on_back_pressed() -> void:
	SoundFX.play("click")
	settings_card.visible = false
	main_card.visible = true


func _on_quit_button_pressed() -> void:
	SoundFX.play("click")
	get_tree().quit()


func _on_lang_selected(index: int) -> void:
	SoundFX.play("click")
	var code: String = GameManager.LANGUAGES[index]["code"]
	GameManager.set_language(code)


func _on_vol_changed(val: float) -> void:
	GameManager.master_volume = val
	GameManager.apply_audio_volume()
	GameManager.save_data()
	_apply_translations()


func _on_sens_changed(val: float) -> void:
	GameManager.mouse_sensitivity = val
	GameManager.save_data()
	_apply_translations()


func _on_fov_changed(val: float) -> void:
	GameManager.fov = val
	GameManager.save_data()
	_apply_translations()


func _on_reset_pressed() -> void:
	SoundFX.play("click")
	GameManager.reset_progress()
	_rebuild_level_buttons()
	reset_button.text = GameManager.tr_text("progress_reset_done")
