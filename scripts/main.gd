extends Node3D
# Campaign prototype: placeholder meshes, not final art.
const PICKUP = preload("res://assets/vehicles/pickup.glb")
const SCOUT = preload("res://assets/vehicles/scout.glb")
const WALKER = preload("res://assets/enemies/walker.glb")
const RUNNER = preload("res://assets/enemies/runner.glb")
const BRUISER = preload("res://assets/enemies/bruiser.glb")
const CACHE = preload("res://assets/environments/supply_cache.glb")
const CampaignProfile = preload("res://scripts/campaign_profile.gd")
const SAFEHOUSE_ROUTE = preload("res://scenes/safehouse_route.tscn")
var safehouse_route: Node3D
var player: Node3D
var escort: Node3D
var camera: Camera3D
var enemies: Array[Dictionary] = []
var caches: Array[Node3D] = []
var terrain: Array[Node3D] = []
var hp: float = 100.0
var supplies: int = 0
var kills: int = 0
var distance: float = 0.0
var spawn_timer: float = 0.0
var shot_timer: float = 0.0
var hold_left: bool = false
var hold_right: bool = false
var wedge: bool = false
var ended: bool = false
var hud: Label
var health: ProgressBar
var objective: Label
var convoy_status: Label
var rng := RandomNumberGenerator.new()
const HERO_NAMES = ["Mason", "Elena", "Rex", "Nova", "Blaze"]
const HERO_SCENES = [preload("res://assets/playable/mason.glb"), preload("res://assets/characters/elena.glb"), preload("res://assets/characters/rex.glb"), preload("res://assets/characters/nova.glb"), preload("res://assets/characters/blaze.glb")]
const HERO_ABILITIES = ["Rally", "Triage", "Repair", "Recon", "Guard"]
const MISSION_NAMES = ["Road to Safehouse", "Industrial Crossing", "Last Stand"]
const MISSION_LENGTHS = [260.0, 340.0, 420.0]
const ENEMY_SCENES = [WALKER, RUNNER, BRUISER, preload("res://assets/enemies/spitter.glb"), preload("res://assets/enemies/crawler.glb"), preload("res://assets/enemies/screamer.glb"), preload("res://assets/enemies/bomber.glb"), preload("res://assets/enemies/stalker.glb"), preload("res://assets/enemies/armored.glb"), preload("res://assets/enemies/leaper.glb"), preload("res://assets/enemies/spore_caster.glb"), preload("res://assets/enemies/overlord.glb")]
const ENEMY_SPEED = [3.2, 5.2, 2.0, 2.5, 4.0, 2.6, 3.3, 4.6, 2.8, 5.6, 2.2, 2.4]
const ENEMY_HP = [2.0, 1.0, 5.0, 3.0, 2.0, 3.0, 3.0, 2.0, 6.0, 3.0, 4.0, 24.0]
var profile: Dictionary
var mission: int = 0
var hero: int = 0
var max_hp: float = 100.0
var mission_length: float = 260.0
var started: bool = false
var paused_run: bool = false
var ability_cd: float = 0.0
var ability_time: float = 0.0
var boss_spawned: bool = false
var boss_defeated: bool = false
var ability_button: Button
var menu: PanelContainer
var menu_body: VBoxContainer
var ui_root: Control
var combat_hud: Control
var rally_animation: AnimationPlayer
var leader: Node3D
var shots: AudioStreamPlayer
var pickup_sound: AudioStreamPlayer
var drag_steer: float = 0.0
var touch_id: int = -1
var touch_origin: float = 0.0
var materials: Dictionary = {}
var rescue_nodes: Array[Node3D] = []
var rescued: int = 0

func _ready() -> void:
	profile = CampaignProfile.read()
	mission = int(profile["mission"])
	hero = int(profile["selected"])
	mission_length = MISSION_LENGTHS[mission]
	max_hp = 100.0 + 20.0 * int(profile["armor"])
	hp = max_hp
	rng.seed = 42 + mission
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("a2b5bb")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d9e1d5")
	env.ambient_light_energy = 0.35
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 0.7
	sun.shadow_enabled = true
	add_child(sun)
	player = make_actor(PICKUP, Vector3.ZERO)
	escort = make_actor(SCOUT, Vector3(0, 0, 5))
	leader = HERO_SCENES[hero].instantiate() as Node3D
	leader.scale = Vector3.ONE * 0.75
	leader.position = Vector3(0, 1.35, 0.75)
	player.add_child(leader)
	if hero == 0:
		rally_animation = leader.find_children("*", "AnimationPlayer", true, false)[0]
		rally_animation.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 24.0
	add_child(camera)
	camera.current = true
	for i in range(8):
		make_segment(-float(i) * 24.0 + 24.0)
	for i in range(4):
		spawn_cache(-18.0 - i * 23.0)
	for i in range(3):
		var survivor := make_actor(HERO_SCENES[(i+1)%5], Vector3(rng.randf_range(-2.5,2.5),0,-55.0-i*65.0))
		rescue_nodes.append(survivor)
	if mission == 0:
		safehouse_route = SAFEHOUSE_ROUTE.instantiate()
		add_child(safehouse_route)
	build_hud()
	setup_audio()
	update_hud()
	follow_camera()
	show_menu()

func make_actor(scene: PackedScene, pos: Vector3) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.position = pos
	root.add_child(scene.instantiate())
	return root

func box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	if not materials.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.95
		materials[color] = mat
	instance.material_override = materials[color]
	parent.add_child(instance)
	instance.position = pos
	return instance

func make_segment(z: float) -> void:
	var segment := Node3D.new()
	add_child(segment)
	segment.position.z = z
	terrain.append(segment)
	box(segment, Vector3(0,-0.17,0), Vector3(40,0.2,24), [Color("737b55"), Color("77716a"), Color("706257")][mission])
	box(segment, Vector3(0,-0.05,0), Vector3(8,0.1,24), Color("555b5e"))
	for j in range(6):
		box(segment, Vector3(0,0.012,j*4-10), Vector3(0.12,0.024,2), Color("d1a65b"))
	for side in [-1,1]:
		box(segment, Vector3(side*4.1,0.02,0), Vector3(0.16,0.04,24), Color("c5bca8"))
		for i in range(3):
			var x: float = side * rng.randf_range(6.5,10.5)
			var p := Vector3(x,0.45,rng.randf_range(-10,10))
			box(segment,p,Vector3(1.4,0.9,0.65),Color("9b8d78"))
		box(segment,Vector3(side*11,1.3,0),Vector3(4,2.6,5),Color("8e806e"))
		box(segment,Vector3(side*11,2.7,0),Vector3(4.4,0.2,5.4),Color("4c5657"))
		box(segment,Vector3(side*9.0,1.15,0),Vector3(0.08,1.5,1.1),Color("343c40"))
		for j in range(2):
			var tree_x: float = side * rng.randf_range(7.0,12.0)
			var tree_z: float = rng.randf_range(-11.0,11.0)
			if mission == 0:
				box(segment, Vector3(tree_x,0.8,tree_z),Vector3(0.35,1.6,0.35),Color("65503b"))
				box(segment, Vector3(tree_x,2.0,tree_z),Vector3(1.6,1.5,1.6),Color("526642"))
			else:
				box(segment, Vector3(tree_x,0.65,tree_z),Vector3(1.4,1.3,1.1),Color("766b53"))
				box(segment, Vector3(tree_x,1.36,tree_z),Vector3(1.5,0.12,1.2),Color("a68e64"))

func spawn_cache(z: float) -> void:
	var item := make_actor(CACHE, Vector3(rng.randf_range(-2.7,2.7),0,z))
	caches.append(item)

func safehouse_stage() -> int:
	if distance < -safehouse_route.get_node("Checkpoint").position.z:
		return 0
	if distance < -safehouse_route.get_node("FreightYard").position.z:
		return 1
	return 2

func spawn_enemy(force_kind: int = -1) -> void:
	var cap: int = safehouse_stage() if mission == 0 else (8 if mission == 1 else 10)
	var kind := rng.randi_range(0,cap)
	if rng.randf() < 0.4:
		kind = 0
	if force_kind >= 0:
		kind = force_kind
	var unit := make_actor(ENEMY_SCENES[kind],Vector3(rng.randf_range(-3.6,3.6),0,player.position.z-rng.randf_range(13,18)))
	enemies.append({"unit":unit,"speed":ENEMY_SPEED[kind],"life":ENEMY_HP[kind],"kind":kind,"attack":1.8})

func _physics_process(delta: float) -> void:
	if ended or not started or paused_run:
		return
	if rally_animation and rally_animation.is_playing():
		rally_animation.advance(delta)
	ability_cd = maxf(0,ability_cd-delta)
	var rally_was_active := hero == 0 and ability_time > 0.0
	ability_time = maxf(0,ability_time-delta)
	if rally_was_active and ability_time == 0.0:
		ability_button.remove_theme_color_override("font_disabled_color")
	var steer := Input.get_axis("ui_left","ui_right") + drag_steer
	if hold_left or Input.is_physical_key_pressed(KEY_A): steer -= 1.0
	if hold_right or Input.is_physical_key_pressed(KEY_D): steer += 1.0
	player.position.x = clampf(player.position.x + clampf(steer,-1,1)*4.5*delta,-3.0,3.0)
	var drive_speed: float = 4.2
	if mission == 2 and distance >= mission_length and not boss_defeated:
		drive_speed = 0.0
	player.position.z -= drive_speed*delta
	distance += drive_speed*delta
	player.rotation.y = lerpf(player.rotation.y,-clampf(steer,-1,1)*0.13,minf(delta*5,1))
	if mission == 2 and distance > mission_length-65 and not boss_spawned:
		boss_spawned = true
		spawn_enemy(11)
	var target := player.position + Vector3(1.8 if wedge else 0.0,0,3.6 if wedge else 5.0)
	escort.position = escort.position.lerp(target, minf(delta*3,1))
	for segment in terrain:
		if segment.position.z > player.position.z + 40: segment.position.z -= 192
	spawn_timer -= delta
	if spawn_timer <= 0 and enemies.size() < 18 and distance < mission_length and not boss_spawned:
		spawn_enemy()
		spawn_timer = maxf(0.45,1.35-distance/450.0)
	var closest := -1
	var nearest := 13.0 if hero == 3 and ability_time > 0 else 9.0
	for i in range(enemies.size()-1,-1,-1):
		var enemy: Dictionary = enemies[i]
		var unit: Node3D = enemy["unit"]
		var diff := player.position - unit.position
		var d := diff.length()
		var kind: int = int(enemy["kind"])
		if d > 40.0 and kind != 11:
			unit.queue_free()
			enemies.remove_at(i)
			continue
		var ranged: bool = kind == 3 or kind == 10
		var reach: float = 5.5 if ranged else (2.0 if kind == 11 else 1.1)
		var reduction: float = 0.5 if hero == 4 and ability_time > 0 else 1.0
		if wedge:
			reduction *= 0.85
		if d > reach:
			unit.position += diff.normalized()*float(enemy["speed"])*delta
			if d > 0.01:
				unit.look_at(Vector3(player.position.x,unit.position.y,player.position.z),Vector3.UP)
		else:
			enemy["attack"] = float(enemy["attack"]) - delta
			if float(enemy["attack"]) <= 0:
				var damage: float = 18.0 if kind == 11 else (9.0 if kind == 2 or kind == 8 else 5.0)
				hp -= damage * reduction
				enemy["attack"] = 1.25 if kind != 11 else 2.0
				if ranged:
					flash_shot(unit.position+Vector3.UP,player.position+Vector3.UP,Color("a6d85b"))
				if kind == 5 and enemies.size() < 15:
					spawn_enemy(0)
		unit.position.y = absf(sin(distance*2.0+i))*0.07 if d > reach else 0.0
	for i in range(enemies.size()):
		var unit: Node3D = enemies[i]["unit"]
		var d := player.position.distance_to(unit.position)
		if d < nearest:
			nearest = d
			closest = i
	shot_timer -= delta
	if closest >= 0 and shot_timer <= 0:
		var enemy: Dictionary = enemies[closest]
		var victim: Node3D = enemy["unit"]
		var hit: float = 1.0 + 0.35*int(profile["firepower"])
		if int(enemy["kind"]) == 8 and not wedge:
			hit *= 0.65
		enemy["life"] = float(enemy["life"]) - hit
		shots.play()
		flash_shot(player.position + Vector3(0,1.7,0),victim.position+Vector3(0,0.8,0))
		shot_timer = 0.25 if hero == 0 and ability_time > 0 else 0.48
		if float(enemy["life"]) <= 0:
			if int(enemy["kind"]) == 6 and nearest < 3.0:
				hp -= 8.0
			if int(enemy["kind"]) == 11:
				boss_defeated = true
			victim.queue_free()
			enemies.remove_at(closest)
			kills += 1
	for item in caches:
		if item.position.distance_to(player.position) < 1.5:
			supplies += 1
			hp = minf(max_hp,hp+12)
			pickup_sound.play()
			item.position = Vector3(rng.randf_range(-2.7,2.7),0,player.position.z-90-rng.randf_range(0,25))
		elif item.position.z > player.position.z+12:
			item.position.z -= 100
	for i in range(rescue_nodes.size()-1,-1,-1):
		var survivor: Node3D = rescue_nodes[i]
		if survivor.position.distance_to(player.position) < 2.0:
			rescued += 1
			pickup_sound.play()
			survivor.queue_free()
			rescue_nodes.remove_at(i)
	follow_camera()
	update_hud()
	if hp <= 0 or (distance >= mission_length and (mission != 2 or boss_defeated)):
		finish_run(hp > 0)

func flash_shot(a: Vector3,b: Vector3, tint: Color = Color("ffd56b")) -> void:
	var line := box(self,(a+b)/2,Vector3(0.06,0.06,a.distance_to(b)),tint)
	line.look_at(b,Vector3.UP)
	get_tree().create_timer(0.07).timeout.connect(line.queue_free)

func follow_camera() -> void:
	camera.position = player.position + Vector3(4,14,12)
	camera.look_at(player.position + Vector3(0,0,-3),Vector3.UP)

func build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	ui_root = root
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	combat_hud = Control.new()
	root.add_child(combat_hud)
	combat_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	combat_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	combat_hud.hide()
	var panel := ColorRect.new()
	panel.color = Color("151c20eb")
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	combat_hud.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	panel.offset_bottom = 133
	hud = Label.new()
	hud.position = Vector2(18,10)
	hud.add_theme_font_size_override("font_size",20)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	combat_hud.add_child(hud)
	objective = Label.new()
	objective.position = Vector2(18,42)
	objective.add_theme_font_size_override("font_size",18)
	objective.add_theme_color_override("font_color",Color("efb35b"))
	objective.mouse_filter = Control.MOUSE_FILTER_IGNORE
	combat_hud.add_child(objective)
	convoy_status = Label.new()
	convoy_status.position = Vector2(18,73)
	convoy_status.add_theme_font_size_override("font_size",18)
	convoy_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	combat_hud.add_child(convoy_status)
	health = ProgressBar.new()
	health.show_percentage = false
	health.max_value = max_hp
	health.mouse_filter = Control.MOUSE_FILTER_IGNORE
	combat_hud.add_child(health)
	health.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	health.offset_left = 18
	health.offset_right = -18
	health.offset_top = 106
	health.offset_bottom = 120
	var bottom := HBoxContainer.new()
	combat_hud.add_child(bottom)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top = -90
	bottom.offset_bottom = -14
	bottom.offset_left = 12
	bottom.offset_right = -12
	bottom.add_theme_constant_override("separation",8)
	var left := make_button(bottom,"LEFT")
	left.button_down.connect(func(): hold_left = true)
	left.button_up.connect(func(): hold_left = false)
	var right := make_button(bottom,"RIGHT")
	right.button_down.connect(func(): hold_right = true)
	right.button_up.connect(func(): hold_right = false)
	var form := make_button(bottom,"COLUMN")
	form.pressed.connect(func():
		if not started or paused_run or ended:
			return
		wedge = not wedge
		form.text = "WEDGE" if wedge else "COLUMN")
	ability_button = make_button(bottom,HERO_ABILITIES[hero])
	ability_button.pressed.connect(use_ability)
	var pause := Button.new()
	pause.text = "II"
	pause.tooltip_text = "Pause expedition"
	combat_hud.add_child(pause)
	pause.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pause.offset_left = -70
	pause.offset_right = -12
	pause.offset_top = 141
	pause.offset_bottom = 189
	pause.pressed.connect(toggle_pause)

func make_button(parent: Control, text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0,64)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_NONE
	parent.add_child(button)
	return button

func update_hud() -> void:
	hud.text = "%s  |  %s" % [MISSION_NAMES[mission], HERO_NAMES[hero]]
	var task := "Reach the extraction point"
	if mission == 0:
		task = ["Pass the checkpoint", "Cross the freight yard", "Reach the safehouse"][safehouse_stage()]
	elif mission == 2 and boss_spawned and not boss_defeated:
		task = "Defeat the Overlord"
	objective.text = "%s   %d / %d m" % [task, int(minf(distance, mission_length)), int(mission_length)]
	convoy_status.text = "Hull %d/%d   Caches %d   Rescued %d" % [ceili(maxf(0.0, hp)), int(max_hp), supplies, rescued]
	ability_button.text = "%ds" % ceili(ability_cd) if ability_cd > 0 else HERO_ABILITIES[hero]
	if hero == 0 and ability_cd > 0.0:
		ability_button.text = "Rally\nActive %ds" % ceili(ability_time) if ability_time > 0.0 else "Rally\nReady in %ds" % ceili(ability_cd)
	ability_button.disabled = ability_cd > 0
	health.value = maxf(0,hp)

func save_profile() -> void:
	var status := CampaignProfile.write(profile)
	if status != OK:
		push_warning("Campaign save failed: " + error_string(status))

func menu_label(value: String, size_px: int = 20) -> Label:
	var lbl := Label.new()
	lbl.text = value
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_size_override("font_size",size_px)
	menu_body.add_child(lbl)
	return lbl

func menu_button(value: String, action: Callable, locked: bool = false) -> Button:
	var btn := make_button(menu_body,value)
	btn.custom_minimum_size.y = 46
	btn.disabled = locked
	btn.pressed.connect(action)
	return btn

func new_menu() -> void:
	combat_hud.hide()
	if is_instance_valid(menu):
		ui_root.remove_child(menu)
		menu.queue_free()
	menu = PanelContainer.new()
	ui_root.add_child(menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu.offset_left = 18
	menu.offset_right = -18
	menu.offset_top = 120
	menu.offset_bottom = -100
	var style := StyleBoxFlat.new()
	style.bg_color = Color("1d282e")
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	menu.add_theme_stylebox_override("panel",style)
	var scroll := ScrollContainer.new()
	menu.add_child(scroll)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	menu_body = VBoxContainer.new()
	menu_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu_body.add_theme_constant_override("separation",9)
	scroll.add_child(menu_body)

func show_menu() -> void:
	new_menu()
	menu_label("PROJECT CONVOY",32).add_theme_color_override("font_color",Color("efb35b"))
	menu_label("HEADQUARTERS  /  OFFLINE CAMPAIGN",18)
	menu_label("Salvage: %d  |  Armor: %d  |  Firepower: %d" % [profile["salvage"],profile["armor"],profile["firepower"]])
	menu_button("DEPLOY  /  " + MISSION_NAMES[mission],start_run)
	menu_button("EXPEDITIONS  /  SELECT",show_missions)
	menu_button("CREW  /  " + HERO_NAMES[hero],show_crew)
	menu_button("GARAGE  /  UPGRADES",show_garage)
	menu_label("Steer with A/D, arrows, or drag on the road. Combat is automatic. Collect orange crates and rescue survivors. Use crew abilities and change formation.",18)

func show_missions() -> void:
	new_menu()
	menu_label("EXPEDITIONS",30)
	for i in range(3):
		var index := i
		menu_button(("LOCKED  /  " if i > int(profile["unlocked"]) else "DEPLOY  /  ")+MISSION_NAMES[i],func(): choose_mission(index),i > int(profile["unlocked"]))
	menu_button("BACK",show_menu)

func choose_mission(index: int) -> void:
	profile["mission"] = index
	save_profile()
	get_tree().reload_current_scene()

func show_crew() -> void:
	new_menu()
	menu_label("SURVIVOR CREW",30)
	for i in range(5):
		var index := i
		var locked: bool = i > int(profile["crew"])
		menu_button(HERO_NAMES[i] + "  /  " + HERO_ABILITIES[i] + ("  [LOCKED]" if locked else ""),func(): select_hero(index),locked)
	if int(profile["crew"]) < 4:
		menu_button("RECRUIT NEXT SURVIVOR  /  12 salvage",func(): buy_upgrade("crew",12,4),int(profile["salvage"]) < 12)
	menu_button("BACK",show_menu)

func select_hero(index: int) -> void:
	profile["selected"] = index
	save_profile()
	get_tree().reload_current_scene()

func show_garage() -> void:
	new_menu()
	menu_label("CONVOY GARAGE",30)
	menu_label("Salvage: %d" % profile["salvage"])
	for key in ["armor","firepower"]:
		var upgrade_key: String = key
		var level: int = int(profile[key])
		var cost: int = 6 + 4*level
		menu_button("%s Lv.%d  /  %d salvage" % [key.capitalize(),level,cost],func(): buy_upgrade(upgrade_key,cost,5),level >= 5 or int(profile["salvage"]) < cost)
	menu_button("BACK",show_menu)

func buy_upgrade(key: String, cost: int, cap: int) -> void:
	if int(profile[key]) >= cap or int(profile["salvage"]) < cost:
		return
	profile[key] = int(profile[key])+1
	profile["salvage"] = int(profile["salvage"])-cost
	save_profile()
	get_tree().reload_current_scene()

func start_run() -> void:
	reset_steering()
	started = true
	menu.hide()
	combat_hud.show()

func toggle_pause() -> void:
	if not started or ended:
		return
	paused_run = not paused_run
	reset_steering()
	if paused_run:
		new_menu()
		menu_label("EXPEDITION PAUSED",30)
		menu_button("RESUME",toggle_pause)
		menu_button("ABANDON / HEADQUARTERS",func(): get_tree().reload_current_scene())
	else:
		menu.hide()
		combat_hud.show()

func use_ability() -> void:
	if not started or ended or paused_run or ability_cd > 0:
		return
	ability_cd = 20.0
	ability_time = 6.0
	if hero == 0:
		rally_animation.play("Rally")
		ability_button.add_theme_color_override("font_disabled_color", Color("ffd586"))
	elif hero == 1:
		hp = minf(max_hp,hp+25.0)
	elif hero == 2:
		hp = minf(max_hp,hp+40.0)
	pickup_sound.play()

func finish_run(won: bool) -> void:
	ended = true
	reset_steering()
	var reward: int = supplies + rescued*3 + int(kills/4.0) + (8 if won else 0)
	profile["salvage"] = int(profile["salvage"]) + reward
	if won:
		profile["unlocked"] = maxi(int(profile["unlocked"]),mini(2,mission+1))
		if mission == 0:
			profile["crew"] = maxi(1,int(profile["crew"]))
	save_profile()
	new_menu()
	menu_label("MISSION COMPLETE" if won else "CONVOY LOST",30)
	menu_label("Distance: %d m\nInfected defeated: %d\nRescued: %d\nSalvage earned: %d" % [int(distance),kills,rescued,reward])
	menu_button("HEADQUARTERS",func(): get_tree().reload_current_scene())
	if won and mission < 2:
		menu_button("NEXT EXPEDITION",func(): choose_mission(mission+1))

func setup_audio() -> void:
	shots = AudioStreamPlayer.new()
	shots.stream = preload("res://assets/audio/shot.wav")
	shots.volume_db = -18
	add_child(shots)
	pickup_sound = AudioStreamPlayer.new()
	pickup_sound.stream = preload("res://assets/audio/pickup.wav")
	pickup_sound.volume_db = -12
	add_child(pickup_sound)

func reset_steering() -> void:
	hold_left = false
	hold_right = false
	drag_steer = 0.0
	touch_id = -1

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		reset_steering()

func _input(event: InputEvent) -> void:
	# The release may land over a button that consumes GUI events.
	if event is InputEventScreenTouch and not event.pressed and event.index == touch_id:
		touch_id = -1
		drag_steer = 0.0

func _unhandled_input(event: InputEvent) -> void:
	if not started or paused_run or ended:
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and touch_id == -1:
			touch_id = touch.index
			touch_origin = touch.position.x
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == touch_id:
			drag_steer = clampf((drag.position.x-touch_origin)/55.0,-1,1)
