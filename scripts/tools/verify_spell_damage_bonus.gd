extends SceneTree

func _init() -> void:
	var packed_scene: PackedScene = load("res://scenes/Main.tscn")
	var scene: Node = packed_scene.instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame

	var gm = scene.get_node("GameManager")
	gm._reset_battlefield_state()
	gm.current_turn = "player"
	gm.current_max_mana = 10
	gm.current_mana = 10
	gm._spawn_setup_board_card("player", {"id": "dalaran_mage", "can_attack": false})
	var enemy_hero = scene.get_node("MainLayout/EnemyHeroArea/EnemyHero")
	enemy_hero.hp = 30
	enemy_hero.armor = 0
	enemy_hero.update_ui()
	var card_data: Dictionary = gm._clone_card_data("frostbolt")
	gm._apply_spell_effect(card_data, "player", enemy_hero)
	print("verify_spell_damage_bonus: enemy_hp=", enemy_hero.hp)
	quit(0 if enemy_hero.hp == 26 else 3)
