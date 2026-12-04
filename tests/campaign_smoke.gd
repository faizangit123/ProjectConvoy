extends SceneTree

const CampaignProfile = preload("res://scripts/campaign_profile.gd")
const MAIN_SCENE = "res://scenes/main.tscn"
const STEP := 1.0 / 60.0

var failures: int = 0
var checks: int = 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func press(game: Node, prefix: String) -> bool:
	for control in game.menu_body.get_children():
		if control is Button and control.text.begins_with(prefix) and not control.disabled:
			control.pressed.emit()
			return true
	return false

func open_scene() -> Node:
	change_scene_to_file(MAIN_SCENE)
	await scene_changed
	return current_scene

func run() -> void:
	if FileAccess.file_exists(CampaignProfile.PATH):
		printerr("Campaign smoke test requires a fresh user data directory")
		quit(1)
		return
	check(CampaignProfile.read() == CampaignProfile.DEFAULT, "fresh profile defaults")
	var file := FileAccess.open(CampaignProfile.PATH, FileAccess.WRITE)
	file.store_string('{"salvage":12,"crew":[],"armor":-3,"firepower":20,"selected":3,"mission":2}')
	file.close()
	var recovered := CampaignProfile.read()
	check(recovered == {"salvage": 12, "crew": 0, "armor": 0, "firepower": 5,
			"selected": 0, "mission": 0, "unlocked": 0}, "partial profile preserves valid fields")
	file = FileAccess.open(CampaignProfile.PATH, FileAccess.WRITE)
	file.store_string('{"salvage":')
	file.close()
	check(CampaignProfile.read() == CampaignProfile.DEFAULT, "truncated profile falls back to defaults")
	check(CampaignProfile.write(CampaignProfile.DEFAULT) == OK, "replace damaged save")

	var game = await open_scene()
	check(game.menu.visible and not game.combat_hud.visible, "headquarters view")
	check(press(game, "EXPEDITIONS"), "open expeditions")
	check(not press(game, "LOCKED"), "locked expeditions cannot be selected")
	check(press(game, "BACK") and press(game, "DEPLOY"), "deploy first expedition")
	check(game.started and game.combat_hud.visible and not game.menu.visible, "show combat HUD after deployment")
	for i in range(45):
		await physics_frame
	check(game.distance > 2.0 and not game.enemies.is_empty(), "convoy moves and enemies spawn")

	var touch := InputEventScreenTouch.new()
	touch.index = 1
	touch.pressed = true
	touch.position = Vector2(180, 400)
	game._unhandled_input(touch)
	var drag := InputEventScreenDrag.new()
	drag.index = 1
	drag.position = Vector2(250, 400)
	game._unhandled_input(drag)
	check(game.drag_steer > 0.0, "road drag sets steering")
	touch.pressed = false
	touch.position = Vector2(500, 160)
	game._input(touch)
	check(game.touch_id == -1 and game.drag_steer == 0.0, "release over HUD clears steering")
	var formation: Button = game.combat_hud.find_children("*", "HBoxContainer", true, false)[0].get_child(2)
	formation.pressed.emit()
	check(game.wedge and formation.text == "WEDGE", "formation switches to wedge")
	game.ability_button.pressed.emit()
	check(game.ability_cd > 0.0 and game.ability_time > 0.0, "Mason activates Rally")
	var skeleton: Skeleton3D = game.leader.find_children("*", "Skeleton3D", true, false)[0]
	var arm := skeleton.find_bone("Arm_R")
	if arm == -1:
		arm = skeleton.find_bone("Arm.R")
	check(arm >= 0 and game.rally_animation.current_animation == "Rally", "Rally starts on Mason's rig")
	if arm >= 0:
		var rest := skeleton.get_bone_pose_rotation(arm)
		for tick in range(25):
			await physics_frame
		check(rest.angle_to(skeleton.get_bone_pose_rotation(arm)) > 0.5, "Rally visibly raises Mason's arm")
	check(game.ability_button.text.begins_with("Rally\nActive "), "HUD identifies the active Rally buff")
	game.toggle_pause()
	var paused_pose: float = game.rally_animation.current_animation_position
	var paused_distance: float = game.distance
	await physics_frame
	await physics_frame
	check(game.distance == paused_distance and game.paused_run, "pause stops the convoy")
	check(game.rally_animation.current_animation_position == paused_pose, "Rally pose pauses with the expedition")
	game.toggle_pause()
	game.ability_time = STEP / 2.0
	game._physics_process(STEP)
	check(game.ability_button.disabled and game.ability_button.text.begins_with("Rally\nReady in "),
			"HUD labels Rally's cooldown after the buff ends")
	game.ability_cd = STEP / 2.0
	game._physics_process(STEP)
	check(not game.ability_button.disabled and game.ability_button.text == "Rally",
			"Rally becomes available when the cooldown ends")
	game.toggle_pause()
	check(press(game, "ABANDON"), "abandon returns to headquarters")
	await scene_changed
	game = current_scene
	check(game.profile["salvage"] == 0 and not game.started, "abandon awards no salvage")
	check(press(game, "DEPLOY"), "deploy for defeat check")
	game.set_physics_process(false)
	game.hp = 1.0
	game.spawn_enemy(0)
	game.enemies[0]["unit"].position = game.player.position + Vector3(0, 0, -0.5)
	game.enemies[0]["attack"] = 0.0
	game._physics_process(STEP)
	check(game.ended and game.menu_body.get_child(0).text == "CONVOY LOST", "fatal damage shows defeat")
	check(game.profile["unlocked"] == 0, "defeat leaves next expedition locked")
	check(press(game, "HEADQUARTERS"), "return to headquarters after defeat")
	await scene_changed
	game = current_scene

	for mission in range(3):
		check(game.mission == mission, "mission %d selected" % (mission + 1))
		check(press(game, "DEPLOY"), "mission %d deployed" % (mission + 1))
		if mission == 0:
			check(game.has_node("SafehouseRoute/Safehouse/Gatehouse"), "extraction landmark loads")
			check(game.objective.text.begins_with("Pass the checkpoint"), "first checkpoint objective")
		await play_mission(game)
		if mission == 0:
			check(game.objective.text.begins_with("Reach the safehouse"), "final safehouse objective")
		check(game.ended and game.hp > 0.0, "mission %d completed with hull remaining" % (mission + 1))
		check(game.kills > 0 and game.supplies > 0 and game.rescued > 0,
				"mission %d combat, caches, and rescue" % (mission + 1))
		print("Mission %d: %d m, %d hull, %d kills, %d caches, %d rescued" %
				[mission + 1, game.distance, game.hp, game.kills, game.supplies, game.rescued])
		if not game.ended or game.hp <= 0.0:
			break
		check(CampaignProfile.read() == game.profile, "mission reward survives a save reload")
		if mission == 2:
			check(game.boss_spawned and game.boss_defeated, "Overlord gate cleared")
			break

		if mission == 0:
			check(game.profile["crew"] == 1, "first victory unlocks Elena")
			check(press(game, "HEADQUARTERS"), "return to headquarters")
			await scene_changed
			game = current_scene
			check(press(game, "CREW") and press(game, "Elena"), "select Elena")
			await scene_changed
			game = current_scene
			check(game.hero == 1, "selected crew persists")
			check(press(game, "GARAGE") and press(game, "Armor"), "buy armor upgrade")
			await scene_changed
			game = current_scene
			check(game.max_hp == 120.0, "purchased armor increases starting hull")
			check(press(game, "GARAGE") and press(game, "Firepower"), "buy firepower upgrade")
			await scene_changed
			game = current_scene
			check(game.profile["firepower"] == 1, "firepower upgrade persists")
			check(press(game, "EXPEDITIONS") and press(game, "DEPLOY  /  Industrial"),
					"select unlocked Industrial Crossing")
		else:
			check(press(game, "NEXT EXPEDITION"), "select Last Stand from results")
		await scene_changed
		game = current_scene

	unload_current_scene()
	await create_timer(0.1).timeout
	print("Campaign smoke: %d passed, %d failed" % [checks - failures, failures])
	quit(1 if failures else 0)

func play_mission(game: Node) -> void:
	game.set_physics_process(false)
	var formation: Button = game.combat_hud.find_children("*", "HBoxContainer", true, false)[0].get_child(2)
	formation.pressed.emit()
	for tick in range(10000):
		if game.ended:
			return
		var target_x := 0.0
		var closest: float = INF
		for pickup in game.caches + game.rescue_nodes:
			var ahead: float = game.player.position.z - pickup.position.z
			if ahead >= -0.5 and ahead < closest:
				closest = ahead
				target_x = pickup.position.x
		game.drag_steer = clampf((target_x - game.player.position.x) * 2.0, -1.0, 1.0)
		if game.ability_cd <= 0.0 and (game.hero == 0 or game.hp <= game.max_hp - 25.0):
			game.use_ability()
		game._physics_process(STEP)
		if tick % 30 == 0:
			await process_frame
