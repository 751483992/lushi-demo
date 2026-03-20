extends Node
class_name GameManager

@export var max_mana: int = 10
@export var enemy_action_delay: float = 0.5
const MAX_HAND_SIZE := 10
const MAX_BOARD_SIZE := 7

var current_max_mana: int = 1
var current_mana: int = 1
var enemy_max_mana: int = 1
var enemy_mana: int = 1
var current_turn: String = "player"

@onready var mana_label = $"../UI/PlayerUI/ManaTray/ManaVBox/ManaContainer/ManaLabel"
@onready var mana_container = $"../UI/PlayerUI/ManaTray/ManaVBox/ManaContainer"
@onready var mana_spent_label = $"../UI/PlayerUI/ManaTray/ManaVBox/SpentLabel"
@onready var enemy_mana_label = $"../UI/EnemyUI/ManaTray/ManaVBox/ManaContainer/ManaLabel"
@onready var enemy_mana_container = $"../UI/EnemyUI/ManaTray/ManaVBox/ManaContainer"
@onready var enemy_mana_spent_label = $"../UI/EnemyUI/ManaTray/ManaVBox/SpentLabel"
@onready var player_hand = $"../MainLayout/PlayerHand/MarginContainer/HBoxContainer"
@onready var enemy_hand = $"../MainLayout/EnemyHand/MarginContainer/HBoxContainer"
@onready var player_board = $"../MainLayout/PlayerBoard"
@onready var enemy_board = $"../MainLayout/EnemyBoard"
@onready var enemy_hand_label = $"../MainLayout/EnemyHand/EnemyHandLabel"
@onready var deck_label = $"../UI/PlayerUI/Deck/DeckLabel"
@onready var turn_label = $"../UI/PlayerUI/TurnLabel"
@onready var end_turn_btn = $"../UI/PlayerUI/EndTurnButton"
@onready var event_banner = $"../UI/EventBanner"
@onready var event_banner_label = $"../UI/EventBanner/BannerLabel"
@onready var history_log = $"../UI/HistoryPanel/MarginContainer/VBoxContainer/HistoryLog"
@onready var player_graveyard_label = $"../UI/GraveyardPanel/MarginContainer/VBoxContainer/PlayerGraveyardLabel"
@onready var enemy_graveyard_label = $"../UI/GraveyardPanel/MarginContainer/VBoxContainer/EnemyGraveyardLabel"
@onready var history_panel = $"../UI/HistoryPanel"
@onready var graveyard_panel = $"../UI/GraveyardPanel"
@onready var player_identity_label = $"../UI/DeckIdentityPanel/MarginContainer/VBoxContainer/PlayerIdentityLabel"
@onready var enemy_identity_label = $"../UI/DeckIdentityPanel/MarginContainer/VBoxContainer/EnemyIdentityLabel"
@onready var identity_title_label = $"../UI/DeckIdentityPanel/MarginContainer/VBoxContainer/IdentityTitle"
@onready var challenge_selector = $"../UI/DeckIdentityPanel/MarginContainer/VBoxContainer/ChallengeSelector"
@onready var challenge_action_btn = $"../UI/DeckIdentityPanel/MarginContainer/VBoxContainer/ChallengeActionButton"
@onready var overlay_retry_btn = $"../UI/GameOverOverlay/VBoxContainer/ActionRow/RetryButton"
@onready var overlay_next_btn = $"../UI/GameOverOverlay/VBoxContainer/ActionRow/NextButton"
@onready var lethal_label = $"../UI/LethalPanel/LethalLabel"
@onready var lethal_panel = $"../UI/LethalPanel"
@onready var enemy_intent_label = $"../UI/EnemyIntentPanel/EnemyIntentLabel"
@onready var damage_replay_label = $"../UI/DamageReplayPanel/DamageReplayLabel"
@onready var main_layout = $".."
@onready var ui_layer = $"../UI"
@onready var background = $"../Background"
@onready var ui_controller = $"../UI/UIController"

var card_library: Dictionary = {}
var deck: Array = []
var enemy_deck: Array = []
var enemy_hand_data: Array = []
var mana_crystal_texture = preload("res://assets/mana_crystal.jpg")
var fatigue_damage: int = 1
var enemy_fatigue_damage: int = 1
var is_game_over: bool = false

var targeting_mode: bool = false
var targeting_source: Node = null
var targeting_type: String = ""
var targeting_line: Line2D = null
var ignore_next_targeting_click: bool = false
var history_entries: Array[String] = []
var player_graveyard: Array[String] = []
var enemy_graveyard: Array[String] = []
var hit_stop_active: bool = false
var sfx_cache: Dictionary = {}
var ui_pulse_time: float = 0.0
var last_damage_replay_text: String = ""
var board_vignette: ColorRect
var board_glow_top: ColorRect
var board_glow_bottom: ColorRect
var board_motes: CPUParticles2D
var board_center_line: ColorRect
var board_conflict_band: ColorRect
var board_conflict_core: ColorRect
var board_conflict_shadow: ColorRect
var board_conflict_flash: ColorRect
var board_conflict_impact_strength: float = 0.0
var challenge_definitions: Array[Dictionary] = []
var current_challenge_index: int = 0
var last_winner: String = ""
var opening_sequence_serial: int = 0

func _ready():
	var debug_file = FileAccess.open("user://DEBUG_LOG.txt", FileAccess.WRITE)
	if debug_file:
		debug_file.store_string("GameManager started successfully!\n")
		debug_file.close()
	print("对局开始")
	add_to_group("game_manager")
	card_library = _load_card_library()
	challenge_definitions = _build_challenge_definitions()
	
	if player_board:
		player_board.card_played.connect(_on_card_played)
		player_board.add_to_group("player_board")
	if enemy_board:
		enemy_board.add_to_group("enemy_board")
	_apply_board_background_override()
	_setup_battlefield_atmosphere()
	if challenge_selector:
		challenge_selector.item_selected.connect(_on_challenge_selected)
	if challenge_action_btn:
		challenge_action_btn.pressed.connect(_on_challenge_action_pressed)
	if overlay_retry_btn:
		overlay_retry_btn.pressed.connect(_on_overlay_retry_pressed)
	if overlay_next_btn:
		overlay_next_btn.pressed.connect(_on_overlay_next_pressed)
	_start_challenge(0)

func _build_challenge_definitions() -> Array[Dictionary]:
	return [
		{
			"title": "挑战一：寒冰止血",
			"objective": "目标：顶住战斧压力，建立冻结节奏。",
			"hint": "提示：优先处理武器伤害源，别把寒冰箭交得太随便。",
			"start_banner": "挑战一",
			"player_mana": 4,
			"player_max_mana": 4,
			"enemy_mana": 4,
			"enemy_max_mana": 4,
			"current_turn": "player",
			"player_hero": {"hp": 22, "armor": 0, "weapon_attack": 0, "weapon_durability": 0},
			"enemy_hero": {"hp": 26, "armor": 0, "weapon_attack": 3, "weapon_durability": 2},
			"player_hand": ["frostbolt", "water_elemental", "goldshire_footman", "arcane_intellect", "dalaran_mage", "frostwolf_grunt"],
			"enemy_hand": ["shield_block", "senjin_shieldmasta", "wolfrider", "whirlwind"],
			"player_deck": ["fireball", "kobold_geomancer", "chillwind_yeti", "frostbolt", "fireball", "loot_hoarder", "stormwind_knight"],
			"enemy_deck": ["whirlwind", "armorsmith_veteran", "fiery_war_axe", "boulderfist_ogre", "frostwolf_grunt", "arcanite_reaper"],
			"player_board": [
				{"id": "novice_engineer", "health": 1, "can_attack": true}
			],
			"enemy_board": [
				{"id": "bloodfen_raptor", "can_attack": true},
				{"id": "goldshire_footman", "health": 1, "can_attack": false}
			]
		},
		{
			"title": "挑战二：拆墙斩首",
			"objective": "目标：本回合击败敌方英雄。",
			"hint": "提示：先拆嘲讽，再把直伤和场攻伤害算满。",
			"start_banner": "挑战二",
			"player_mana": 8,
			"player_max_mana": 8,
			"enemy_mana": 8,
			"enemy_max_mana": 8,
			"current_turn": "player",
			"player_hero": {"hp": 18, "armor": 0, "weapon_attack": 0, "weapon_durability": 0},
			"enemy_hero": {"hp": 11, "armor": 0, "weapon_attack": 0, "weapon_durability": 0},
			"player_hand": ["fireball", "frostbolt", "arcane_explosion", "fireball", "wolfrider", "arcane_intellect"],
			"enemy_hand": ["shield_block", "senjin_shieldmasta", "armorsmith_veteran"],
			"player_deck": ["water_elemental", "fireball", "kobold_geomancer", "dalaran_mage", "flamestrike"],
			"enemy_deck": ["senjin_shieldmasta", "whirlwind", "boulderfist_ogre", "frostwolf_grunt"],
			"player_board": [
				{"id": "kobold_geomancer", "can_attack": true},
				{"id": "bloodfen_raptor", "can_attack": true}
			],
			"enemy_board": [
				{"id": "ironfur_grizzly", "health": 3, "can_attack": false}
			]
		},
		{
			"title": "挑战三：软泥断斧",
			"objective": "目标：拆掉敌方武器并活过反扑。",
			"hint": "提示：软泥怪和冻结牌要留给真正的压力点。",
			"start_banner": "挑战三",
			"player_mana": 5,
			"player_max_mana": 5,
			"enemy_mana": 5,
			"enemy_max_mana": 5,
			"current_turn": "player",
			"player_hero": {"hp": 12, "armor": 0, "weapon_attack": 0, "weapon_durability": 0},
			"enemy_hero": {"hp": 24, "armor": 5, "weapon_attack": 5, "weapon_durability": 2},
			"player_hand": ["acidic_swamp_ooze", "frostbolt", "water_elemental", "fireball", "frostwolf_grunt", "arcane_intellect"],
			"enemy_hand": ["shield_block", "whirlwind", "armorsmith_veteran", "senjin_shieldmasta"],
			"player_deck": ["chillwind_yeti", "fireball", "arcane_intellect", "dalaran_mage", "stormwind_knight"],
			"enemy_deck": ["boulderfist_ogre", "fiery_war_axe", "senjin_shieldmasta", "bloodfen_raptor", "arcanite_reaper"],
			"player_board": [
				{"id": "goldshire_footman", "health": 1, "can_attack": false}
			],
			"enemy_board": [
				{"id": "armorsmith_veteran", "health": 4, "can_attack": true},
				{"id": "bloodfen_raptor", "can_attack": true}
			]
		},
		{
			"title": "挑战四：冰封反杀",
			"objective": "目标：先保命，再在两回合内完成反杀。",
			"hint": "提示：冻结应该交给最大威胁，火球术是收头资源，不要先手浪费。",
			"start_banner": "挑战四",
			"player_mana": 6,
			"player_max_mana": 6,
			"enemy_mana": 6,
			"enemy_max_mana": 6,
			"current_turn": "player",
			"player_hero": {"hp": 9, "armor": 0, "weapon_attack": 0, "weapon_durability": 0},
			"enemy_hero": {"hp": 14, "armor": 2, "weapon_attack": 3, "weapon_durability": 1},
			"player_hand": ["frostbolt", "water_elemental", "fireball", "goldshire_footman", "dalaran_mage", "frostwolf_grunt"],
			"enemy_hand": ["shield_block", "whirlwind", "wolfrider", "armorsmith_veteran"],
			"player_deck": ["fireball", "arcane_intellect", "kobold_geomancer", "flamestrike", "loot_hoarder"],
			"enemy_deck": ["boulderfist_ogre", "armorsmith_veteran", "bloodfen_raptor", "fiery_war_axe", "oasis_snapjaw"],
			"player_board": [
				{"id": "kobold_geomancer", "health": 1, "can_attack": true}
			],
			"enemy_board": [
				{"id": "chillwind_yeti", "health": 5, "can_attack": true},
				{"id": "goldshire_footman", "health": 2, "can_attack": false}
			]
		}
	]

func _on_challenge_action_pressed() -> void:
	if challenge_definitions.is_empty():
		return
	var next_index := current_challenge_index
	if last_winner == "Player" and current_challenge_index < challenge_definitions.size() - 1:
		next_index += 1
	_start_challenge(next_index)

func _on_challenge_selected(index: int) -> void:
	if challenge_definitions.is_empty():
		return
	if index == current_challenge_index:
		return
	_start_challenge(index)

func _on_overlay_retry_pressed() -> void:
	_start_challenge(current_challenge_index)

func _on_overlay_next_pressed() -> void:
	if current_challenge_index < challenge_definitions.size() - 1:
		_start_challenge(current_challenge_index + 1)

func _start_challenge(index: int) -> void:
	if challenge_definitions.is_empty():
		return
	opening_sequence_serial += 1
	current_challenge_index = clampi(index, 0, challenge_definitions.size() - 1)
	last_winner = ""
	is_game_over = false
	targeting_mode = false
	targeting_source = null
	targeting_type = ""
	if targeting_line:
		targeting_line.visible = false
	_clear_target_highlights()
	_reset_battlefield_state()
	_apply_challenge_state(challenge_definitions[current_challenge_index])
	update_ui()
	_update_turn_ui()
	var overlay = get_node_or_null("../UI/GameOverOverlay")
	if overlay:
		overlay.visible = false
	if overlay_retry_btn:
		overlay_retry_btn.visible = true
		overlay_retry_btn.disabled = false
	if overlay_next_btn:
		overlay_next_btn.visible = false
		overlay_next_btn.disabled = true
	var banner_text := str(challenge_definitions[current_challenge_index].get("start_banner", "挑战"))
	_show_event_banner(banner_text)
	_play_opening_hand_sequence.call_deferred(opening_sequence_serial)

func _reset_battlefield_state() -> void:
	history_entries.clear()
	player_graveyard.clear()
	enemy_graveyard.clear()
	last_damage_replay_text = ""
	fatigue_damage = 1
	enemy_fatigue_damage = 1
	deck.clear()
	enemy_deck.clear()
	enemy_hand_data.clear()
	_clear_zone(player_hand)
	_clear_zone(enemy_hand)
	_clear_zone(_get_board_container("player"))
	_clear_zone(_get_board_container("enemy"))
	_reset_hero_state("player")
	_reset_hero_state("enemy")
	if history_log:
		history_log.text = ""
	if damage_replay_label:
		damage_replay_label.text = "最近伤害：暂无"

func _apply_challenge_state(challenge: Dictionary) -> void:
	current_max_mana = int(challenge.get("player_max_mana", 1))
	current_mana = int(challenge.get("player_mana", current_max_mana))
	enemy_max_mana = int(challenge.get("enemy_max_mana", 1))
	enemy_mana = int(challenge.get("enemy_mana", enemy_max_mana))
	current_turn = str(challenge.get("current_turn", "player"))
	deck = _build_ordered_deck(challenge.get("player_deck", []))
	enemy_deck = _build_ordered_deck(challenge.get("enemy_deck", []))
	for card_id in challenge.get("player_hand", []):
		_add_card_to_player_hand(str(card_id))
	for card_id in challenge.get("enemy_hand", []):
		var card_data := _clone_card_data(str(card_id))
		if not card_data.is_empty():
			enemy_hand_data.append(card_data)
	_configure_hero_for_challenge("player", challenge.get("player_hero", {}))
	_configure_hero_for_challenge("enemy", challenge.get("enemy_hero", {}))
	for card_config in challenge.get("player_board", []):
		_spawn_setup_board_card("player", card_config)
	for card_config in challenge.get("enemy_board", []):
		_spawn_setup_board_card("enemy", card_config)
	_update_challenge_panel()

func _build_ordered_deck(recipe: Array) -> Array:
	var result: Array = []
	for card_id in recipe:
		var card_data := _clone_card_data(str(card_id))
		if not card_data.is_empty():
			result.append(card_data)
	return result

func _add_card_to_player_hand(card_id: String) -> void:
	if card_id == "" or not player_hand or _get_player_hand_size() >= MAX_HAND_SIZE:
		return
	var card_data := _clone_card_data(card_id)
	if card_data.is_empty():
		return
	var card := _create_card(card_data)
	if card:
		player_hand.add_child(card)

func _spawn_setup_board_card(side: String, card_config: Dictionary) -> Card:
	var card_id := str(card_config.get("id", ""))
	if card_id == "":
		return null
	var container = _get_board_container(side)
	if not container or get_board_cards(side).size() >= MAX_BOARD_SIZE:
		return null
	var card_data := _clone_card_data(card_id)
	if card_data.is_empty():
		return null
	var card := _create_card(card_data)
	if not card:
		return null
	container.add_child(card)
	card.set_board_state(side)
	if card_config.has("attack"):
		card.attack = int(card_config.get("attack", card.attack))
	if card_config.has("health"):
		card.health = int(card_config.get("health", card.health))
	card.attacks_performed_this_turn = 0
	card.summoning_sick = not bool(card_config.get("can_attack", false))
	card.can_attack = bool(card_config.get("can_attack", false))
	if bool(card_config.get("frozen", false)):
		card.freeze()
	card.update_ui()
	return card

func _configure_hero_for_challenge(side: String, hero_config: Dictionary) -> void:
	var hero = get_tree().get_first_node_in_group("%s_hero" % side)
	if not hero:
		return
	hero.hp = int(hero_config.get("hp", 30))
	hero.armor = int(hero_config.get("armor", 0))
	hero.weapon_attack = int(hero_config.get("weapon_attack", 0))
	hero.weapon_durability = int(hero_config.get("weapon_durability", 0))
	hero.attacks_performed_this_turn = int(hero_config.get("attacks_performed_this_turn", 0))
	hero.hero_power_used = bool(hero_config.get("hero_power_used", false))
	hero.frozen_for_turns = int(hero_config.get("frozen_for_turns", 0))
	if hero.has_method("update_ui"):
		hero.update_ui()

func _reset_hero_state(side: String) -> void:
	var hero = get_tree().get_first_node_in_group("%s_hero" % side)
	if not hero:
		return
	hero.hp = 30
	hero.armor = 0
	hero.weapon_attack = 0
	hero.weapon_durability = 0
	hero.attacks_performed_this_turn = 0
	hero.hero_power_used = false
	hero.frozen_for_turns = 0
	if hero.has_method("update_ui"):
		hero.update_ui()

func _update_challenge_panel() -> void:
	var challenge: Dictionary = {}
	if not challenge_definitions.is_empty() and current_challenge_index < challenge_definitions.size():
		challenge = challenge_definitions[current_challenge_index]
	if identity_title_label:
		identity_title_label.text = "挑战关卡 %d/%d" % [current_challenge_index + 1, challenge_definitions.size()]
	if challenge_selector:
		if challenge_selector.item_count != challenge_definitions.size():
			challenge_selector.clear()
			for i in range(challenge_definitions.size()):
				var title := str(challenge_definitions[i].get("title", "挑战 %d" % [i + 1]))
				challenge_selector.add_item(title, i)
		if current_challenge_index >= 0 and current_challenge_index < challenge_selector.item_count:
			challenge_selector.select(current_challenge_index)
	if player_identity_label:
		player_identity_label.text = str(challenge.get("title", "挑战"))
	if enemy_identity_label:
		var objective := str(challenge.get("objective", ""))
		var hint := str(challenge.get("hint", ""))
		enemy_identity_label.text = objective if hint == "" else "%s\n%s" % [objective, hint]
	if challenge_action_btn:
		if last_winner == "Player" and current_challenge_index < challenge_definitions.size() - 1:
			challenge_action_btn.text = "下一关"
		else:
			challenge_action_btn.text = "重新挑战"
	if get_node_or_null("../UI/DeckIdentityPanel"):
		get_node("../UI/DeckIdentityPanel").visible = true

func _clear_zone(container: Node) -> void:
	if not container:
		return
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()

func _clone_card_data(card_id: String) -> Dictionary:
	if card_id == "" or not card_library.has(card_id):
		return {}
	return card_library[card_id].duplicate(true)

func _apply_board_background_override() -> void:
	if not background:
		return
	var board_override := "res://assets/board_soft.png"
	var fs_path: String = ProjectSettings.globalize_path(board_override)
	if not FileAccess.file_exists(fs_path):
		return
	var bytes := FileAccess.get_file_as_bytes(fs_path)
	if bytes.is_empty():
		return
	var image := Image.new()
	if image.load_png_from_buffer(bytes) != OK or image.is_empty():
		return
	background.texture = ImageTexture.create_from_image(image)

func start_targeting(source: Node, type: String):
	if current_turn != "player" or is_game_over:
		return
	targeting_mode = true
	targeting_source = source
	targeting_type = type
	ignore_next_targeting_click = true
	
	if not targeting_line:
		targeting_line = Line2D.new()
		targeting_line.width = 10
		targeting_line.default_color = Color(1.0, 0.2, 0.2, 0.6)
		targeting_line.z_index = 100
		var ui = get_node_or_null("../UI")
		if ui:
			ui.add_child(targeting_line)
	
	targeting_line.visible = true
	_update_target_highlights()

func cancel_targeting():
	targeting_mode = false
	targeting_source = null
	if targeting_line:
		targeting_line.visible = false
	ignore_next_targeting_click = false
	_clear_target_highlights()

func resolve_targeting(target: Node):
	if not targeting_mode or not targeting_source:
		return
	target = _resolve_target_node(target)
	if target == null:
		cancel_targeting()
		return
	
	if targeting_type == "fireblast" and target.has_method("take_damage"):
		if current_turn == "player" and current_mana >= 2:
			current_mana -= 2
			_spawn_mana_burst()
			_trigger_feedback_cue("hero_power")
			_camera_bump(Vector2(0.0, -1.0), 14.0, 0.16)
			update_ui()
			if targeting_source.has_method("fireblast_visuals"):
				targeting_source.fireblast_visuals(target)
	elif targeting_type == "spell_card" and targeting_source is Card:
		_cast_spell_from_hand(targeting_source, target)
	
	cancel_targeting()

func _process(_delta):
	ui_pulse_time += _delta
	_update_turn_button_fx()
	_update_panel_fx()
	_update_battlefield_atmosphere()
	if targeting_mode and targeting_line and targeting_source:
		targeting_line.clear_points()
		targeting_line.add_point(targeting_source.global_position + targeting_source.size / 2.0)
		targeting_line.add_point(get_viewport().get_mouse_position())

func _input(event):
	if targeting_mode and event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			cancel_targeting()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if ignore_next_targeting_click:
				ignore_next_targeting_click = false
				return
			await get_tree().process_frame
			if targeting_mode:
				cancel_targeting()

func draw_cards(amount: int):
	if is_game_over:
		return
	
	for i in range(amount):
		if deck.size() > 0:
			var card_data = deck.pop_front()
			if _get_player_hand_size() >= MAX_HAND_SIZE:
				_append_history("Player burns %s" % str(card_data.get("name", "a card")))
				_show_event_text("Hand full: burned %s" % str(card_data.get("name", "card")))
				_register_burn(card_data, "player")
				_spawn_burn_effect(Vector2(1220, 650))
				continue
			var card = _create_card(card_data)
			if player_hand and card:
				player_hand.add_child(card)
				await _animate_player_draw(card)
				print("玩家抽到：", card_data["name"])
				await _wait_seconds(0.12)
		else:
			var player = get_tree().get_first_node_in_group("player_hero")
			if player and player.has_method("take_damage"):
				player.take_damage(fatigue_damage)
			fatigue_damage += 1
	
	update_ui()

func draw_enemy_cards(amount: int):
	if is_game_over:
		return
	
	for i in range(amount):
		if enemy_deck.size() > 0:
			var card_data = enemy_deck.pop_front()
			if enemy_hand_data.size() >= MAX_HAND_SIZE:
				_append_history("敌方烧掉了%s" % str(card_data.get("name", "一张牌")))
				_register_burn(card_data, "enemy")
				_spawn_burn_effect(Vector2(1220, 170))
				continue
			enemy_hand_data.append(card_data)
			await _animate_enemy_draw_back()
		else:
			var enemy = get_tree().get_first_node_in_group("enemy_hero")
			if enemy and enemy.has_method("take_damage"):
				enemy.take_damage(enemy_fatigue_damage)
			enemy_fatigue_damage += 1
	
	update_ui()

func game_over(winner: String):
	if is_game_over:
		return
	is_game_over = true
	last_winner = winner
	print("对局结束，胜者：", winner)
	_append_history("对局结束：%s获胜" % ("玩家" if winner == "Player" else "敌方" if winner == "Enemy" else "平局"))
	_update_challenge_panel()
	
	var overlay = get_node_or_null("../UI/GameOverOverlay")
	if overlay:
		overlay.visible = true
		var veil = overlay.get_node_or_null("ColorRect")
		var title_label = overlay.get_node_or_null("VBoxContainer/GameOverLabel")
		var msg_label = overlay.get_node("VBoxContainer/MessageLabel")
		if veil:
			veil.color = Color(0.02, 0.02, 0.03, 0.0)
		if title_label:
			title_label.modulate.a = 0.0
			title_label.scale = Vector2(0.84, 0.84)
		if msg_label:
			msg_label.modulate.a = 0.0
			msg_label.scale = Vector2(0.9, 0.9)
			if msg_label:
				if winner == "Player":
					msg_label.text = "胜利！"
					msg_label.add_theme_color_override("font_color", Color(0.2, 0.9, 0.34))
				elif winner == "Enemy":
					msg_label.text = "失败！"
					msg_label.add_theme_color_override("font_color", Color(0.92, 0.24, 0.24))
				else:
					msg_label.text = "平局！"
					msg_label.add_theme_color_override("font_color", Color(0.88, 0.88, 0.88))
		if overlay_retry_btn:
			overlay_retry_btn.visible = true
			overlay_retry_btn.disabled = false
			overlay_retry_btn.modulate.a = 0.0
			overlay_retry_btn.scale = Vector2(0.92, 0.92)
		if overlay_next_btn:
			var can_advance := winner == "Player" and current_challenge_index < challenge_definitions.size() - 1
			overlay_next_btn.visible = can_advance
			overlay_next_btn.disabled = not can_advance
			overlay_next_btn.modulate.a = 0.0
			overlay_next_btn.scale = Vector2(0.92, 0.92)
		_animate_game_over_overlay(overlay, winner)

func _on_end_turn_pressed():
	if is_game_over or current_turn != "player":
		return
	
	current_turn = "enemy"
	_update_turn_ui()
	if end_turn_btn:
		end_turn_btn.disabled = true
	await _wait_seconds(enemy_action_delay)
	await start_enemy_turn()

func start_player_turn():
	current_turn = "player"
	if current_max_mana < max_mana:
		current_max_mana += 1
	current_mana = current_max_mana
	
	var player = get_tree().get_first_node_in_group("player_hero")
	if player and player.has_method("reset_hero_power"):
		player.reset_hero_power()
	if player and player.has_method("begin_turn"):
		player.begin_turn()
	
	_refresh_board_for_turn("player")
	await draw_cards(1)
	update_ui()
	_update_turn_ui()
	_show_event_banner("你的回合")
	if end_turn_btn:
		end_turn_btn.disabled = false

func start_enemy_turn():
	if is_game_over:
		return
	
	if enemy_max_mana < max_mana:
		enemy_max_mana += 1
	enemy_mana = enemy_max_mana
	
	var enemy = get_tree().get_first_node_in_group("enemy_hero")
	if enemy and enemy.has_method("reset_hero_power"):
		enemy.reset_hero_power()
	if enemy and enemy.has_method("begin_turn"):
		enemy.begin_turn()
	
	_refresh_board_for_turn("enemy")
	await draw_enemy_cards(1)
	update_ui()
	_update_turn_ui()
	_show_event_banner("敌方回合")
	await _run_enemy_turn()
	if not is_game_over:
		await start_player_turn()

func _on_card_played(card: Card):
	current_mana -= card.cost
	_spawn_mana_burst()
	_trigger_feedback_cue("minion_play")
	_resolve_minion_play(card, "player")
	update_ui()

func _get_hand_minion_play_block_reason(card: Card) -> String:
	if is_game_over:
		return "game_over"
	if current_turn != "player":
		return "not_player_turn"
	if card == null:
		return "null_card"
	if card.card_type != "minion":
		return "not_minion"
	if current_mana < card.cost:
		return "not_enough_mana"
	var container = _get_board_container("player")
	if not container:
		return "missing_player_board_container"
	if get_board_cards("player").size() >= MAX_BOARD_SIZE:
		return "board_full"
	return ""

func play_hand_minion(card: Card) -> bool:
	var block_reason := _get_hand_minion_play_block_reason(card)
	if block_reason != "":
		print("手牌随从上场失败: ", block_reason)
		if card:
			print("卡牌=", card.card_name, " 费用=", card.cost, " 当前法力=", current_mana, "/", current_max_mana)
		else:
			print("卡牌为空")
		print("当前回合=", current_turn, " 战场数量=", get_board_cards("player").size())
		var container = _get_board_container("player")
		print("玩家战场容器=", container)
		match block_reason:
			"not_enough_mana":
				_show_event_text("法力值不足")
				if card:
					_append_history("玩家法力值不足，无法使用%s" % card.card_name)
			"board_full":
				_show_event_text("战场已满")
				if card:
					_append_history("玩家战场已满，无法打出%s" % card.card_name)
		return false
	var container = _get_board_container("player")
	print("手牌随从上场开始: ", card.card_name, " -> ", container)
	var parent = card.get_parent()
	if parent:
		parent.remove_child(card)
	container.add_child(card)
	card.top_level = false
	card.position = Vector2.ZERO
	card.scale = Vector2.ONE
	card.rotation_degrees = 0.0
	card.z_index = 0
	card.modulate.a = 1.0
	card.set_board_state("player")
	container.queue_sort()
	_play_minion_summon_landing(card, "player", true)
	_on_card_played(card)
	print("手牌随从上场成功: ", card.card_name, " 当前战场数量=", get_board_cards("player").size())
	return true

func play_hand_spell(card: Card):
	if is_game_over or current_turn != "player" or card.card_type != "spell":
		return
	if current_mana < card.cost:
		_show_event_text("法力值不足")
		_append_history("玩家法力值不足，无法使用%s" % card.card_name)
		return
	if card.target_required:
		_show_event_text("请选择目标")
		start_targeting(card, "spell_card")
	else:
		_cast_spell_from_hand(card, null)

func has_taunt_minions(side: String) -> bool:
	var container = _get_board_container(side)
	if not container:
		return false
	for child in container.get_children():
		if child is Card and child.is_taunt:
			return true
	return false

func get_board_cards(side: String) -> Array:
	var cards: Array = []
	var container = _get_board_container(side)
	if not container:
		return cards
	for child in container.get_children():
		if child is Card:
			cards.append(child)
	return cards

func update_ui():
	if mana_label:
		mana_label.text = "%d/%d" % [current_mana, current_max_mana]
	if mana_spent_label:
		mana_spent_label.text = "已用：%d" % max(current_max_mana - current_mana, 0)
	if enemy_mana_label:
		enemy_mana_label.text = "%d/%d" % [enemy_mana, enemy_max_mana]
	if enemy_mana_spent_label:
		enemy_mana_spent_label.text = "已用：%d" % max(enemy_max_mana - enemy_mana, 0)
	if deck_label:
		deck_label.text = "牌库：%d" % deck.size()
	if enemy_hand_label:
		enemy_hand_label.text = "敌方手牌：%d" % enemy_hand_data.size()
	if player_graveyard_label:
		player_graveyard_label.text = "我方：%d" % player_graveyard.size()
	if enemy_graveyard_label:
		enemy_graveyard_label.text = "敌方：%d" % enemy_graveyard.size()
	_update_challenge_panel()
	if history_panel:
		history_panel.visible = true
	if graveyard_panel:
		graveyard_panel.visible = true
	if lethal_panel:
		lethal_panel.visible = false
	var enemy_intent_panel = enemy_intent_label.get_parent() if enemy_intent_label else null
	if enemy_intent_panel:
		enemy_intent_panel.visible = false
	if damage_replay_label and damage_replay_label.get_parent():
		damage_replay_label.get_parent().visible = true
	_update_enemy_threat_highlight()
	
	_refresh_mana_crystals(mana_container, mana_label, current_mana, current_max_mana)
	_refresh_mana_crystals(enemy_mana_container, enemy_mana_label, enemy_mana, enemy_max_mana)
	_refresh_enemy_hand_visuals()
	if ui_controller and ui_controller.has_method("sync_player_mana_rack"):
		ui_controller.sync_player_mana_rack(current_mana, current_max_mana)
	if ui_controller and ui_controller.has_method("sync_left_status_rail"):
		ui_controller.sync_left_status_rail(
			last_damage_replay_text,
			history_entries.size(),
			player_graveyard.size(),
			enemy_graveyard.size()
		)

func _refresh_mana_crystals(container: HBoxContainer, label: Label, available_mana: int, max_available_mana: int):
	if not container:
		return
	for child in container.get_children():
		if child is TextureRect:
			child.queue_free()
	if label:
		container.move_child(label, 0)
	for i in range(max_available_mana):
		var crystal = TextureRect.new()
		crystal.texture = mana_crystal_texture
		crystal.custom_minimum_size = Vector2(24, 24)
		crystal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		crystal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		
		var mat = CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		crystal.material = mat
		crystal.modulate = Color(0.4, 0.8, 1.0, 1) if i < available_mana else Color(0.1, 0.1, 0.1, 0.5)
		container.add_child(crystal)

func _refresh_enemy_hand_visuals():
	if not enemy_hand:
		return
	for child in enemy_hand.get_children():
		child.queue_free()
	for _i in range(enemy_hand_data.size()):
		var card_back := PanelContainer.new()
		card_back.custom_minimum_size = Vector2(96, 68)
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.16, 0.12, 0.2, 0.96)
		style.border_color = Color(0.86, 0.74, 0.44, 0.92)
		style.border_width_left = 3
		style.border_width_right = 3
		style.border_width_top = 3
		style.border_width_bottom = 3
		style.corner_radius_top_left = 16
		style.corner_radius_top_right = 16
		style.corner_radius_bottom_left = 16
		style.corner_radius_bottom_right = 16
		card_back.add_theme_stylebox_override("panel", style)
		enemy_hand.add_child(card_back)

		var inner := Panel.new()
		inner.set_anchors_preset(Control.PRESET_FULL_RECT)
		inner.offset_left = 6
		inner.offset_top = 6
		inner.offset_right = -6
		inner.offset_bottom = -6
		var inner_style := StyleBoxFlat.new()
		inner_style.bg_color = Color(0.2, 0.16, 0.28, 0.96)
		inner_style.border_color = Color(0.34, 0.58, 0.9, 0.9)
		inner_style.border_width_left = 2
		inner_style.border_width_right = 2
		inner_style.border_width_top = 2
		inner_style.border_width_bottom = 2
		inner_style.corner_radius_top_left = 12
		inner_style.corner_radius_top_right = 12
		inner_style.corner_radius_bottom_left = 12
		inner_style.corner_radius_bottom_right = 12
		inner.add_theme_stylebox_override("panel", inner_style)
		card_back.add_child(inner)

		var sigil := Label.new()
		sigil.set_anchors_preset(Control.PRESET_FULL_RECT)
		sigil.text = "✦"
		sigil.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sigil.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sigil.add_theme_font_size_override("font_size", 28)
		sigil.add_theme_color_override("font_color", Color(0.92, 0.88, 1.0, 0.95))
		sigil.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
		sigil.add_theme_constant_override("outline_size", 4)
		card_back.add_child(sigil)
	if enemy_hand.has_method("queue_sort"):
		enemy_hand.queue_sort()

func _estimate_side_pressure(side: String) -> int:
	var total := 0
	for minion in get_board_cards(side):
		if is_instance_valid(minion) and minion.can_attack:
			total += minion.attack
	var hero = get_tree().get_first_node_in_group("%s_hero" % side)
	if hero and hero.has_method("can_make_weapon_attack") and hero.can_make_weapon_attack():
		total += hero.weapon_attack
	if side == "player" and current_turn == "player" and current_mana >= 2:
		var player_hero = get_tree().get_first_node_in_group("player_hero")
		if player_hero and not player_hero.hero_power_used:
			total += 1
	return total

func _update_enemy_threat_highlight():
	if targeting_mode or current_turn != "player":
		return
	_clear_target_highlights()
	var threat_target = _predict_enemy_threat_target()
	if not threat_target:
		return
	if threat_target.has_method("set_target_highlight"):
		threat_target.set_target_highlight("threat")

func _predict_enemy_threat_target() -> Node:
	var next_index = _find_enemy_play_index()
	if next_index != -1 and next_index < enemy_hand_data.size():
		var card_data = enemy_hand_data[next_index]
		if int(card_data.get("spell_aoe_damage", 0)) > 0:
			return null
		if String(card_data.get("type", "minion")) == "spell" and bool(card_data.get("target_required", false)):
			return _choose_enemy_spell_target(card_data)
	var enemy_hero = get_tree().get_first_node_in_group("enemy_hero")
	if enemy_hero and enemy_hero.has_method("can_make_weapon_attack") and enemy_hero.can_make_weapon_attack():
		var hero_target = _choose_enemy_hero_attack_target(enemy_hero)
		if hero_target:
			return hero_target
	for attacker in get_board_cards("enemy"):
		if is_instance_valid(attacker) and attacker.can_attack:
			var target = _choose_enemy_attack_target(attacker)
			if target:
				return target
	return null

func _predict_enemy_attack_target_name() -> String:
	var enemy_hero = get_tree().get_first_node_in_group("enemy_hero")
	if enemy_hero and enemy_hero.has_method("can_make_weapon_attack") and enemy_hero.can_make_weapon_attack():
		var hero_target = _choose_enemy_hero_attack_target(enemy_hero)
		if hero_target:
			return hero_target.name
	for attacker in get_board_cards("enemy"):
		if is_instance_valid(attacker) and attacker.can_attack:
			var target = _choose_enemy_attack_target(attacker)
			if target:
				return target.name
	return "face"

func spawn_damage_text(target: Node, amount: int):
	var label = Label.new()
	label.text = "-%d" % amount
	label.add_theme_color_override("font_color", Color(1.0, 0.2, 0.2))
	label.add_theme_font_size_override("font_size", 54)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	label.add_theme_constant_override("outline_size", 8)
	
	var ui = get_node_or_null("../UI")
	if ui:
		ui.add_child(label)
		var start_pos = target.global_position
		if "size" in target:
			start_pos += target.size / 2.0
		label.global_position = start_pos - Vector2(25, 25)
		
		var tween = get_tree().create_tween()
		var end_pos = label.global_position + Vector2(randf_range(-40, 40), -100)
		tween.tween_property(label, "global_position", end_pos, 0.8).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(label, "modulate:a", 0.0, 0.5).set_delay(0.3)
		tween.tween_callback(label.queue_free)

func shake_screen(intensity: float = 15.0):
	if not main_layout:
		return
	var orig_pos = main_layout.position
	var tween = get_tree().create_tween()
	for i in range(5):
		tween.tween_property(main_layout, "position", orig_pos + Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity)), 0.04)
	tween.tween_property(main_layout, "position", orig_pos, 0.04)

func _load_card_library() -> Dictionary:
	var result: Dictionary = {}
	var file = FileAccess.open("res://data/cards.json", FileAccess.READ)
	if not file:
		push_error("Failed to load data/cards.json")
		return result
	
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("cards"):
		push_error("Invalid cards.json format")
		return result
	
	for card_data in parsed["cards"]:
		if typeof(card_data) == TYPE_DICTIONARY and card_data.has("id"):
			result[String(card_data["id"])] = card_data
	return result

func _build_deck(recipe: Array) -> Array:
	var result: Array = []
	for card_id in recipe:
		if card_library.has(card_id):
			result.append(card_library[card_id].duplicate(true))
	result.shuffle()
	return result

func _create_card(card_data: Dictionary) -> Card:
	var card_scene = load("res://scenes/Card.tscn")
	if not card_scene:
		return null
	var card = card_scene.instantiate() as Card
	card.setup_from_data(card_data)
	return card

func _animate_player_draw(card: Card):
	var deck_node = get_node_or_null("../UI/PlayerUI/Deck")
	_pulse_hand_fan("player")
	player_hand.queue_sort()
	await get_tree().process_frame
	var target_global := card.global_position
	var target_rotation := card.rotation_degrees
	var card_size := card.size if card.size != Vector2.ZERO else Vector2(136, 190)
	var start_pos: Vector2 = deck_node.global_position + deck_node.size * 0.5 - card_size * 0.5 if deck_node else Vector2(1000, 600)
	var control_a: Vector2 = start_pos.lerp(target_global, 0.34) + Vector2(-90.0, -150.0)
	var control_b: Vector2 = start_pos.lerp(target_global, 0.72) + Vector2(-10.0, -68.0)
	var card_proxy := _create_card({
		"id": card.card_id,
		"name": card.card_name,
		"type": card.card_type,
		"cost": card.cost,
		"attack": card.attack,
		"health": card.health,
		"is_taunt": card.is_taunt,
		"has_charge": card.has_charge,
		"has_divine_shield": card.has_divine_shield,
		"has_windfury": card.has_windfury,
		"freeze_on_damage": card.freeze_on_damage,
		"battlecry_draw": card.battlecry_draw,
		"battlecry_damage": card.battlecry_damage,
		"battlecry_armor": card.battlecry_armor,
		"battlecry_destroy_weapon": card.battlecry_destroy_weapon,
		"deathrattle_draw": card.deathrattle_draw,
		"spell_damage": card.spell_damage,
		"spell_aoe_damage": card.spell_aoe_damage,
		"armor_gain": card.armor_gain,
		"weapon_attack": card.weapon_attack,
		"weapon_durability": card.weapon_durability,
		"card_class": card.card_class,
		"rarity": card.rarity,
		"draw_cards": card.draw_cards_count,
		"target_required": card.target_required,
		"aoe_hits_both_sides": card.aoe_hits_both_sides,
		"freeze_target": card.freeze_target,
		"spell_school": card.spell_school,
		"summon_cards": card.summon_cards.duplicate(),
		"description": card.description
	})
	if card_proxy == null:
		return
	card.modulate.a = 0.0
	card_proxy.top_level = true
	card_proxy.z_index = 100
	card_proxy.global_position = start_pos
	card_proxy.scale = Vector2(0.22, 0.22)
	card_proxy.rotation_degrees = -18.0
	card_proxy.modulate = card.modulate
	card_proxy.modulate.a = 0.0
	ui_layer.add_child(card_proxy)
	_spawn_draw_effect(start_pos + card_size * 0.5)

	var tween = get_tree().create_tween()
	tween.tween_property(card_proxy, "modulate:a", 1.0, 0.08)
	tween.parallel().tween_method(func(progress: float):
		if not is_instance_valid(card_proxy):
			return
		card_proxy.global_position = _cubic_bezier(start_pos, control_a, control_b, target_global, progress)
		card_proxy.scale = Vector2.ONE * lerpf(0.22, 1.06, progress)
		card_proxy.rotation_degrees = lerpf(-18.0, target_rotation, progress)
	, 0.0, 1.0, 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.08)
	tween.tween_property(card_proxy, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func():
		if is_instance_valid(card_proxy):
			card_proxy.queue_free()
		if not is_instance_valid(card):
			return
		card.modulate.a = 1.0
		if card.get_parent() == player_hand:
			player_hand.queue_sort()
	)

func _cubic_bezier(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, t: float) -> Vector2:
	var omt := 1.0 - t
	return (
		pow(omt, 3.0) * p0
		+ 3.0 * pow(omt, 2.0) * t * p1
		+ 3.0 * omt * pow(t, 2.0) * p2
		+ pow(t, 3.0) * p3
	)

func _pulse_hand_fan(side: String):
	var hand = player_hand if side == "player" else enemy_hand
	if hand == null:
		return
	for child in hand.get_children():
		if not (child is Control):
			continue
		var control := child as Control
		if not control.visible:
			continue
		var tween = get_tree().create_tween()
		tween.tween_property(control, "scale", Vector2(0.96, 0.96), 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_property(control, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _animate_enemy_draw_back():
	if enemy_hand == null:
		return
	_refresh_enemy_hand_visuals()
	_pulse_hand_fan("enemy")
	await get_tree().process_frame
	if enemy_hand.get_child_count() == 0:
		return
	var target_back := enemy_hand.get_child(enemy_hand.get_child_count() - 1) as Control
	if target_back == null:
		return
	var deck_node = get_node_or_null("../UI/EnemyUI/Deck")
	var target_global := target_back.global_position
	var target_rotation := target_back.rotation_degrees
	var back_size := target_back.size if target_back.size != Vector2.ZERO else Vector2(96, 68)
	var start_pos: Vector2 = deck_node.global_position + deck_node.size * 0.5 - back_size * 0.5 if deck_node else Vector2(1080, 110)
	var control_a: Vector2 = start_pos.lerp(target_global, 0.28) + Vector2(84.0, 116.0)
	var control_b: Vector2 = start_pos.lerp(target_global, 0.72) + Vector2(22.0, 48.0)
	var card_back := target_back.duplicate() as Control
	if card_back == null:
		return
	card_back.top_level = true
	card_back.z_index = 90
	card_back.global_position = start_pos
	card_back.scale = Vector2(0.2, 0.2)
	card_back.rotation_degrees = 18.0
	card_back.modulate.a = 0.0
	ui_layer.add_child(card_back)
	target_back.modulate.a = 0.0
	_spawn_draw_effect(start_pos + back_size * 0.5)
	var tween = get_tree().create_tween()
	tween.tween_property(card_back, "modulate:a", 1.0, 0.08)
	tween.parallel().tween_method(func(progress: float):
		if not is_instance_valid(card_back):
			return
		card_back.global_position = _cubic_bezier(start_pos, control_a, control_b, target_global, progress)
		card_back.scale = Vector2.ONE * lerpf(0.2, 1.04, progress)
		card_back.rotation_degrees = lerpf(18.0, target_rotation, progress)
	, 0.0, 1.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.06)
	tween.tween_property(card_back, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func():
		if is_instance_valid(card_back):
			card_back.queue_free()
		if is_instance_valid(target_back):
			target_back.modulate.a = 1.0
		enemy_hand.queue_sort()
	)

func _play_opening_hand_sequence(sequence_serial: int):
	if sequence_serial != opening_sequence_serial:
		return
	if player_hand == null or enemy_hand == null:
		return
	player_hand.queue_sort()
	_refresh_enemy_hand_visuals()
	await get_tree().process_frame
	var player_cards: Array[Control] = []
	for child in player_hand.get_children():
		if child is Control:
			var control := child as Control
			control.modulate.a = 0.0
			player_cards.append(control)
	var enemy_cards: Array[Control] = []
	for child in enemy_hand.get_children():
		if child is Control:
			var control := child as Control
			control.modulate.a = 0.0
			enemy_cards.append(control)
	await _wait_seconds(0.18)
	var total := maxi(player_cards.size(), enemy_cards.size())
	for index in range(total):
		if sequence_serial != opening_sequence_serial:
			return
		if index < player_cards.size():
			await _animate_player_opening_card(player_cards[index])
		if sequence_serial != opening_sequence_serial:
			return
		if index < enemy_cards.size():
			await _animate_enemy_opening_card(enemy_cards[index])
		await _wait_seconds(0.04)

func _animate_player_opening_card(card: Control):
	if not is_instance_valid(card):
		return
	await _animate_player_draw(card)

func _animate_enemy_opening_card(target_back):
	if not is_instance_valid(target_back) or not (target_back is Control) or enemy_hand == null:
		return
	var target_control := target_back as Control
	_pulse_hand_fan("enemy")
	await get_tree().process_frame
	if not is_instance_valid(target_control):
		return
	var deck_node = get_node_or_null("../UI/EnemyUI/Deck")
	var target_global := target_control.global_position
	var target_rotation := target_control.rotation_degrees
	var back_size := target_control.size if target_control.size != Vector2.ZERO else Vector2(96, 68)
	var start_pos: Vector2 = deck_node.global_position + deck_node.size * 0.5 - back_size * 0.5 if deck_node else Vector2(1080, 110)
	var control_a: Vector2 = start_pos.lerp(target_global, 0.28) + Vector2(72.0, 104.0)
	var control_b: Vector2 = start_pos.lerp(target_global, 0.72) + Vector2(18.0, 44.0)
	var card_back := target_control.duplicate() as Control
	if card_back == null:
		return
	card_back.top_level = true
	card_back.z_index = 90
	card_back.global_position = start_pos
	card_back.scale = Vector2(0.18, 0.18)
	card_back.rotation_degrees = 16.0
	card_back.modulate.a = 0.0
	ui_layer.add_child(card_back)
	target_control.modulate.a = 0.0
	_spawn_draw_effect(start_pos + back_size * 0.5)
	var tween = get_tree().create_tween()
	tween.tween_property(card_back, "modulate:a", 1.0, 0.08)
	tween.parallel().tween_method(func(progress: float):
		if not is_instance_valid(card_back):
			return
		card_back.global_position = _cubic_bezier(start_pos, control_a, control_b, target_global, progress)
		card_back.scale = Vector2.ONE * lerpf(0.18, 1.04, progress)
		card_back.rotation_degrees = lerpf(16.0, target_rotation, progress)
	, 0.0, 1.0, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.04)
	tween.tween_property(card_back, "scale", Vector2.ONE, 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tween.finished
	if is_instance_valid(card_back):
		card_back.queue_free()
	if is_instance_valid(target_control):
		target_control.modulate.a = 1.0
	enemy_hand.queue_sort()

func _get_board_container(side: String):
	var live_path := NodePath("../MainLayout/PlayerBoard/MarginContainer/HBoxContainer") if side == "player" else NodePath("../MainLayout/EnemyBoard/MarginContainer/HBoxContainer")
	var live_direct = get_node_or_null(live_path)
	if live_direct:
		return live_direct
	var board = player_board if side == "player" else enemy_board
	if not board:
		return null
	return _find_first_hbox_container(board)

func _find_first_hbox_container(node: Node) -> HBoxContainer:
	if node is HBoxContainer:
		return node
	for child in node.get_children():
		var found := _find_first_hbox_container(child)
		if found:
			return found
	return null

func _refresh_board_for_turn(side: String):
	for card in get_board_cards(side):
		if is_instance_valid(card):
			card.begin_turn()

func _update_turn_ui():
	if turn_label:
		turn_label.text = "你的回合" if current_turn == "player" else "敌方回合"
	if end_turn_btn:
		end_turn_btn.text = "结束回合" if current_turn == "player" else "敌方思考中"

func _wait_seconds(duration: float) -> void:
	if duration <= 0.0 or not is_inside_tree():
		return
	var tween = create_tween()
	tween.tween_interval(duration)
	await tween.finished

func _run_enemy_turn():
	await _wait_seconds(enemy_action_delay)
	await _enemy_play_cards()
	await _enemy_use_hero_power()
	await _enemy_attack_phase()
	await _wait_seconds(enemy_action_delay)

func _enemy_play_cards():
	while not is_game_over:
		var index = _find_enemy_play_index()
		if index == -1:
			return
		
		var card_data = enemy_hand_data.pop_at(index)
		if String(card_data.get("type", "minion")) == "spell":
			_cast_enemy_spell(card_data)
		else:
			if get_board_cards("enemy").size() >= MAX_BOARD_SIZE:
				_append_history("敌方战场已满")
				return
			var card = _create_card(card_data)
			var container = _get_board_container("enemy")
			if container and card:
				container.add_child(card)
				card.set_board_state("enemy")
				card.pivot_offset = card.size / 2.0
				card.scale = Vector2(1.35, 1.35)
				var tween = get_tree().create_tween()
				tween.set_trans(Tween.TRANS_SPRING)
				tween.set_ease(Tween.EASE_OUT)
				tween.tween_property(card, "scale", Vector2(1.0, 1.0), 0.35)
				_resolve_minion_play(card, "enemy")
		
			enemy_mana -= int(card_data.get("cost", 0))
			update_ui()
			await _wait_seconds(enemy_action_delay)

func _find_enemy_play_index() -> int:
	var best_index := -1
	var best_cost := -1
	for i in range(enemy_hand_data.size()):
		var card_data = enemy_hand_data[i]
		var card_cost = int(card_data.get("cost", 0))
		if card_cost <= enemy_mana and _enemy_can_play_card(card_data) and _enemy_has_space_for_card(card_data) and card_cost > best_cost:
			best_cost = card_cost
			best_index = i
	return best_index

func _enemy_use_hero_power():
	var enemy = get_tree().get_first_node_in_group("enemy_hero")
	if enemy and not enemy.hero_power_used and enemy_mana >= 2:
		enemy_mana -= 2
		enemy._on_hero_power_pressed()
		update_ui()
		await _wait_seconds(enemy_action_delay)

func _enemy_attack_phase():
	var attackers = get_board_cards("enemy").duplicate()
	for attacker in attackers:
		while is_instance_valid(attacker) and attacker.can_attack:
				var target = _choose_enemy_attack_target(attacker)
				if target == null:
					break
				attacker.execute_attack(target)
				await _wait_seconds(0.7)
				if is_game_over:
					return
	var enemy_hero = get_tree().get_first_node_in_group("enemy_hero")
	while enemy_hero and enemy_hero.has_method("can_make_weapon_attack") and enemy_hero.can_make_weapon_attack():
			var hero_target = _choose_enemy_hero_attack_target(enemy_hero)
			if hero_target == null:
				break
			enemy_hero.execute_attack(hero_target)
			await _wait_seconds(0.7)
			if is_game_over:
				return

func _choose_enemy_attack_target(attacker: Card) -> Node:
	var taunts = []
	for minion in get_board_cards("player"):
		if is_instance_valid(minion) and minion.is_taunt:
			taunts.append(minion)
	if taunts.size() > 0:
		return _choose_lowest_health_target(taunts)
	
	var player_minions = get_board_cards("player")
	var kill_target: Card = null
	for minion in player_minions:
		if is_instance_valid(minion) and minion.health <= attacker.attack:
			if kill_target == null or minion.attack > kill_target.attack:
				kill_target = minion
	if kill_target:
		return kill_target
	if player_minions.size() > 0 and attacker.attack < 5:
		return _choose_lowest_health_target(player_minions)
	return get_tree().get_first_node_in_group("player_hero")

func _choose_lowest_health_target(targets: Array) -> Node:
	var best_target = null
	for target in targets:
		if not is_instance_valid(target):
			continue
		if best_target == null or target.health < best_target.health:
			best_target = target
	return best_target

func _choose_enemy_hero_attack_target(enemy_hero: Node) -> Node:
	var taunts = []
	for minion in get_board_cards("player"):
		if is_instance_valid(minion) and minion.is_taunt:
			taunts.append(minion)
	if taunts.size() > 0:
		return _choose_lowest_health_target(taunts)
	for minion in get_board_cards("player"):
		if is_instance_valid(minion) and minion.health <= enemy_hero.weapon_attack and minion.attack >= 4:
			return minion
	if get_board_cards("player").size() > 0 and enemy_hero.hp + enemy_hero.armor > 12:
		return _choose_lowest_health_target(get_board_cards("player"))
	return get_tree().get_first_node_in_group("player_hero")

func _cast_spell_from_hand(card: Card, target: Node):
	if not is_instance_valid(card) or current_mana < card.cost:
		return
	target = _resolve_target_node(target)
	if card.target_required and target == null:
		return
	current_mana -= card.cost
	_spawn_mana_burst()
	_trigger_feedback_cue("spell_cast")
	_play_spell_cast_visual(card, target)
	_apply_spell_effect({
		"name": card.card_name,
		"spell_damage": card.spell_damage,
		"spell_aoe_damage": card.spell_aoe_damage,
		"armor_gain": card.armor_gain,
		"weapon_attack": card.weapon_attack,
		"weapon_durability": card.weapon_durability,
		"draw_cards": card.draw_cards_count,
		"aoe_hits_both_sides": card.aoe_hits_both_sides,
		"freeze_target": card.freeze_target,
		"summon_cards": card.summon_cards,
		"spell_school": card.spell_school,
		"cast_start_pos": card.global_position + card.size / 2.0
	}, "player", target)
	card.queue_free()
	update_ui()

func _cast_enemy_spell(card_data: Dictionary):
	card_data = card_data.duplicate(true)
	var target = null
	if bool(card_data.get("target_required", false)):
		target = _choose_enemy_spell_target(card_data)
		if target == null:
			return
	var enemy = get_tree().get_first_node_in_group("enemy_hero")
	card_data["cast_start_pos"] = enemy.global_position + enemy.size / 2.0 if enemy else Vector2(800, 150)
	_play_enemy_spell_visual(card_data, target)
	_apply_spell_effect(card_data, "enemy", target)

func _apply_spell_effect(card_data: Dictionary, caster_side: String, target: Node):
	var spell_name := str(card_data.get("name", "a spell"))
	_show_event_text("%s casts %s" % [_capitalize_side(caster_side), spell_name])
	_append_history("%s casts %s" % [_capitalize_side(caster_side), spell_name])
	target = _resolve_target_node(target)
	var spell_bonus = _get_spell_damage_bonus(caster_side)
	var damage = int(card_data.get("spell_damage", 0))
	var aoe_damage = int(card_data.get("spell_aoe_damage", 0))
	if damage > 0:
		damage += spell_bonus
	if aoe_damage > 0:
		aoe_damage += spell_bonus
	if spell_bonus > 0 and (damage > 0 or aoe_damage > 0):
		_show_event_text("%s 获得法强+%d" % [spell_name, spell_bonus])
		_append_history("%s gains spell damage +%d" % [spell_name, spell_bonus])
	var armor_gain = int(card_data.get("armor_gain", 0))
	var granted_weapon_attack = int(card_data.get("weapon_attack", 0))
	var granted_weapon_durability = int(card_data.get("weapon_durability", 0))
	var draw_amount = int(card_data.get("draw_cards", 0))
	var freeze_target = bool(card_data.get("freeze_target", false))
	var summons: Array = card_data.get("summon_cards", [])
	var cast_start_pos: Vector2 = card_data.get("cast_start_pos", Vector2.ZERO)
	
	if damage > 0 and target and target.has_method("take_damage"):
		update_damage_replay(str(card_data.get("name", "Spell")), _get_target_display_name(target), damage)
		target.take_damage(damage)
	if freeze_target and target and target.has_method("freeze"):
		target.freeze()
	if aoe_damage > 0:
		_apply_aoe_spell(card_data, caster_side, aoe_damage)
	if armor_gain > 0:
		_grant_hero_armor(caster_side, armor_gain)
	if granted_weapon_attack > 0 and granted_weapon_durability > 0:
		_equip_weapon(caster_side, granted_weapon_attack, granted_weapon_durability)
	if summons.size() > 0:
		for summon_id in summons:
			summon_to_board(caster_side, str(summon_id))
	if draw_amount > 0:
		if caster_side == "player":
			draw_cards(draw_amount)
		else:
			draw_enemy_cards(draw_amount)

func _resolve_minion_play(card: Card, side: String):
	_show_event_text("%s plays %s" % [_capitalize_side(side), card.card_name])
	_append_history("%s plays %s" % [_capitalize_side(side), card.card_name])
	_spawn_summon_ring(card.global_position + card.size / 2.0, side)
	if card.battlecry_armor > 0:
		_grant_hero_armor(side, card.battlecry_armor)
	if card.battlecry_destroy_weapon:
		_destroy_weapon("enemy" if side == "player" else "player")
	if card.battlecry_damage > 0:
		var battlecry_target = _choose_battlecry_damage_target(side, card.battlecry_damage)
		if battlecry_target and battlecry_target.has_method("take_damage"):
			_show_event_text("%s battlecry hits for %d" % [card.card_name, card.battlecry_damage])
			_append_history("%s battlecry deals %d" % [card.card_name, card.battlecry_damage])
			_play_battlecry_bolt(card, battlecry_target, side)
			update_damage_replay("%s battlecry" % card.card_name, _get_target_display_name(battlecry_target), card.battlecry_damage)
			battlecry_target.take_damage(card.battlecry_damage)
	if card.battlecry_draw > 0:
		_show_event_text("%s draws %d" % [card.card_name, card.battlecry_draw])
		_append_history("%s battlecry: draw %d" % [card.card_name, card.battlecry_draw])
		if side == "player":
			draw_cards(card.battlecry_draw)
		else:
			draw_enemy_cards(card.battlecry_draw)

func register_minion_death(card: Card):
	if not card:
		return
	var graveyard = player_graveyard if card.owner_side == "player" else enemy_graveyard
	graveyard.append(card.card_name)
	_append_history("%s dies" % card.card_name)
	update_ui()

func resolve_deathrattle(card: Card):
	if not card or card.deathrattle_draw <= 0:
		return
	_show_event_text("%s deathrattle: draw %d" % [card.card_name, card.deathrattle_draw])
	_append_history("%s deathrattle: draw %d" % [card.card_name, card.deathrattle_draw])
	if card.owner_side == "player":
		draw_cards(card.deathrattle_draw)
	else:
		draw_enemy_cards(card.deathrattle_draw)

func _enemy_can_play_card(card_data: Dictionary) -> bool:
	if String(card_data.get("type", "minion")) != "spell":
		return true
	if int(card_data.get("armor_gain", 0)) > 0:
		return _enemy_should_cast_armor_spell(card_data)
	if int(card_data.get("weapon_attack", 0)) > 0:
		return true
	if card_data.get("summon_cards", []).size() > 0:
		return get_board_cards("enemy").size() < MAX_BOARD_SIZE
	if int(card_data.get("spell_aoe_damage", 0)) > 0:
		return _enemy_aoe_has_value(card_data)
	if bool(card_data.get("target_required", false)):
		return _choose_enemy_spell_target(card_data) != null
	return true

func _choose_enemy_spell_target(card_data: Dictionary) -> Node:
	var damage = int(card_data.get("spell_damage", 0))
	if damage > 0:
		damage += _get_spell_damage_bonus("enemy")
	if damage <= 0:
		return null
	
	var taunts = []
	for minion in get_board_cards("player"):
		if is_instance_valid(minion) and minion.is_taunt:
			taunts.append(minion)
	if taunts.size() > 0:
		return _choose_lowest_health_target(taunts)
	
	var kill_target = null
	for minion in get_board_cards("player"):
		if is_instance_valid(minion) and minion.health <= damage:
			if kill_target == null or minion.attack > kill_target.attack:
				kill_target = minion
	if kill_target:
		return kill_target
	return get_tree().get_first_node_in_group("player_hero")

func _enemy_aoe_has_value(card_data: Dictionary) -> bool:
	var aoe_damage = int(card_data.get("spell_aoe_damage", 0))
	if aoe_damage > 0:
		aoe_damage += _get_spell_damage_bonus("enemy")
	if aoe_damage <= 0:
		return false
	var both_sides = bool(card_data.get("aoe_hits_both_sides", false))
	var player_hits = _count_killable_minions("player", aoe_damage)
	var enemy_hits = _count_killable_minions("enemy", aoe_damage) if both_sides else 0
	return player_hits > enemy_hits or (player_hits > 0 and get_board_cards("player").size() >= 2)

func _get_spell_damage_bonus(side: String) -> int:
	var bonus := 0
	for minion in get_board_cards(side):
		if is_instance_valid(minion):
			bonus += int(minion.spell_damage)
	return bonus

func _enemy_should_cast_armor_spell(card_data: Dictionary) -> bool:
	var armor_gain = int(card_data.get("armor_gain", 0))
	if armor_gain <= 0:
		return false
	var enemy_hero = get_tree().get_first_node_in_group("enemy_hero")
	if enemy_hero == null:
		return false
	return enemy_hero.hp <= 18 or get_board_cards("player").size() >= 2 or enemy_mana >= int(card_data.get("cost", 0)) + 2

func _play_spell_cast_visual(card: Card, target: Node):
	var start_pos = card.global_position + card.size / 2.0
	var school = card.spell_school if card.spell_school != "" else "fire"
	if school == "arcane":
		_spawn_arcane_cast_burst(start_pos)
		if target:
			_spawn_spell_bolt(start_pos, target, Color(0.72, 0.45, 1.0, 1.0), "arcane")
		else:
			_spawn_arcane_draw_wave(start_pos, "player")
		return
	if school == "frost":
		if target:
			_spawn_spell_bolt(start_pos, target, Color(0.62, 0.9, 1.0, 1.0), "frost")
		else:
			_spawn_frost_burst(start_pos)
		return
	if school == "warrior" and not target:
		_spawn_warrior_spell_burst(start_pos)
		_spawn_armor_gain_wave("player", start_pos)
		return
	if target:
		_spawn_spell_bolt(start_pos, target, Color(1.0, 0.45, 0.12, 1.0), "mage")
	else:
		_spawn_mage_spell_burst(start_pos)

func _play_enemy_spell_visual(card_data: Dictionary, target: Node):
	var enemy = get_tree().get_first_node_in_group("enemy_hero")
	var start_pos = Vector2(800, 150)
	if enemy:
		start_pos = enemy.global_position + enemy.size / 2.0
	var school = str(card_data.get("spell_school", "warrior"))
	if school == "arcane":
		_spawn_warrior_spell_burst(start_pos)
		if target:
			_spawn_spell_bolt(start_pos, target, Color(0.72, 0.84, 1.0, 1.0), "warrior")
		else:
			_spawn_arcane_draw_wave(start_pos, "enemy")
		return
	if school == "frost":
		if target:
			_spawn_spell_bolt(start_pos, target, Color(0.72, 0.92, 1.0, 1.0), "frost")
		else:
			_spawn_frost_burst(start_pos)
		return
	if target:
		_spawn_spell_bolt(start_pos, target, Color(0.72, 0.84, 1.0, 1.0), "warrior")
	else:
		_spawn_warrior_spell_burst(start_pos)
		_spawn_armor_gain_wave("enemy", start_pos)

func _apply_aoe_spell(card_data: Dictionary, caster_side: String, aoe_damage: int):
	var both_sides = bool(card_data.get("aoe_hits_both_sides", false))
	var enemy_side = "enemy" if caster_side == "player" else "player"
	_spawn_aoe_wave(caster_side, str(card_data.get("spell_school", "")))
	for minion in get_board_cards(enemy_side):
		if is_instance_valid(minion):
			update_damage_replay(str(card_data.get("name", "Spell")), minion.card_name, aoe_damage)
			minion.take_damage(aoe_damage)
	if both_sides:
		for minion in get_board_cards(caster_side):
			if is_instance_valid(minion):
				update_damage_replay(str(card_data.get("name", "Spell")), minion.card_name, aoe_damage)
				minion.take_damage(aoe_damage)
	_show_event_text("%s AOE for %d" % [str(card_data.get("name", "Spell")), aoe_damage])
	_append_history("%s hits the board for %d" % [str(card_data.get("name", "Spell")), aoe_damage])
	_spawn_aoe_ring(caster_side, str(card_data.get("spell_school", "")))

func _is_valid_spell_target(target: Node) -> bool:
	if target == null or not is_instance_valid(target) or target.is_queued_for_deletion():
		return false
	if target is Card:
		return target.health > 0
	if "hp" in target:
		return int(target.hp) > 0
	return true

func _choose_battlecry_damage_target(side: String, damage: int) -> Node:
	var defending_side = "enemy" if side == "player" else "player"
	var taunts: Array = []
	for minion in get_board_cards(defending_side):
		if is_instance_valid(minion) and minion.is_taunt:
			taunts.append(minion)
	if taunts.size() > 0:
		return _choose_lowest_health_target(taunts)
	var best_target = null
	for minion in get_board_cards(defending_side):
		if is_instance_valid(minion) and minion.health <= damage:
			if best_target == null or minion.attack > best_target.attack:
				best_target = minion
	if best_target:
		return best_target
	return get_tree().get_first_node_in_group("%s_hero" % defending_side)

func _count_killable_minions(side: String, damage: int) -> int:
	var count := 0
	for minion in get_board_cards(side):
		if is_instance_valid(minion) and minion.health <= damage:
			count += 1
	return count

func _play_battlecry_bolt(card: Card, target: Node, side: String):
	var start_pos = card.global_position + card.size / 2.0
	var color = Color(1.0, 0.6, 0.18, 1.0) if side == "player" else Color(0.78, 0.82, 0.9, 1.0)
	var style = "mage" if side == "player" else "warrior"
	_spawn_spell_bolt(start_pos, target, color, style)

func summon_to_board(side: String, card_id: String) -> Card:
	if card_id == "" or get_board_cards(side).size() >= MAX_BOARD_SIZE:
		return null
	if not card_library.has(card_id):
		return null
	var container = _get_board_container(side)
	if not container:
		return null
	var card = _create_card(card_library[card_id].duplicate(true))
	if not card:
		return null
	container.add_child(card)
	card.set_board_state(side)
	container.queue_sort()
	_play_minion_summon_landing(card, side, false)
	_spawn_summon_ring(card.global_position + card.size / 2.0, side)
	_append_history("%s summons %s" % [_capitalize_side(side), card.card_name])
	return card

func _play_minion_summon_landing(card: Card, side: String, from_hand: bool):
	if not is_instance_valid(card):
		return
	card.pivot_offset = card.size / 2.0
	card.scale = Vector2(0.82, 1.18) if from_hand else Vector2(0.76, 1.24)
	card.modulate.a = 0.0
	var landing_tween = get_tree().create_tween()
	landing_tween.set_trans(Tween.TRANS_BACK)
	landing_tween.set_ease(Tween.EASE_OUT)
	landing_tween.tween_property(card, "scale", Vector2(1.06, 0.94), 0.16)
	landing_tween.parallel().tween_property(card, "modulate:a", 1.0, 0.12)
	landing_tween.tween_property(card, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)
	var center = card.global_position + card.size / 2.0
	_spawn_summon_landing_flash(center, side)
	_trigger_conflict_clash(center, "arcane" if side == "player" else "spell")

func _spawn_summon_landing_flash(world_pos: Vector2, side: String):
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var flash = ColorRect.new()
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.custom_minimum_size = Vector2(118, 42)
	flash.pivot_offset = flash.custom_minimum_size / 2.0
	flash.global_position = world_pos - flash.pivot_offset + Vector2(0, 38 if side == "player" else -38)
	flash.color = Color(0.56, 0.9, 1.0, 0.22) if side == "player" else Color(1.0, 0.78, 0.42, 0.22)
	ui.add_child(flash)
	var tween = get_tree().create_tween()
	tween.tween_property(flash, "scale", Vector2(1.2, 1.0), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(flash, "modulate:a", 0.0, 0.16)
	tween.tween_callback(flash.queue_free)

func _spawn_aoe_wave(caster_side: String, school: String):
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var center_y = 260.0 if caster_side == "enemy" else 470.0
	if school == "fire":
		var band_y: float = center_y
		var darken = ColorRect.new()
		darken.mouse_filter = Control.MOUSE_FILTER_IGNORE
		darken.custom_minimum_size = Vector2(1080, 176)
		darken.pivot_offset = darken.custom_minimum_size / 2.0
		darken.global_position = Vector2(640, band_y) - darken.pivot_offset
		darken.color = Color(0.16, 0.04, 0.02, 0.0)
		ui.add_child(darken)
		var core = ColorRect.new()
		core.mouse_filter = Control.MOUSE_FILTER_IGNORE
		core.custom_minimum_size = Vector2(1000, 70)
		core.pivot_offset = core.custom_minimum_size / 2.0
		core.global_position = Vector2(640, band_y) - core.pivot_offset
		core.color = Color(1.0, 0.46, 0.12, 0.0)
		ui.add_child(core)
		var meteor_origins := [220.0, 400.0, 640.0, 880.0, 1060.0]
		for i in range(meteor_origins.size()):
			var x: float = meteor_origins[i]
			var streak = ColorRect.new()
			streak.mouse_filter = Control.MOUSE_FILTER_IGNORE
			streak.custom_minimum_size = Vector2(22, 118)
			streak.pivot_offset = Vector2(11, 59)
			streak.global_position = Vector2(x, band_y - 132) - streak.pivot_offset
			streak.rotation_degrees = -10.0 + i * 5.0
			streak.color = Color(1.0, 0.7, 0.24, 0.0)
			ui.add_child(streak)
			var meteor_pos := Vector2(x, band_y - 8.0)
			var fire_shards := _spawn_gpu_magic_particles(meteor_pos, {
				"amount": 18,
				"lifetime": 0.28,
				"radius": 10.0,
				"spread": 54.0,
				"direction": Vector2(0.0, 1.0),
				"gravity": Vector2(0.0, 24.0),
				"velocity_range": Vector2(42.0, 110.0),
				"scale_range": Vector2(0.12, 0.32),
				"damping_range": Vector2(10.0, 18.0),
				"texture_size": 28,
				"colors": [
					Color(1.0, 0.96, 0.84, 0.94),
					Color(1.0, 0.66, 0.18, 0.74),
					Color(0.86, 0.24, 0.08, 0.0)
				],
				"cleanup_delay": 0.6
			})
			if is_instance_valid(fire_shards):
				fire_shards.emitting = false
			var streak_tween = get_tree().create_tween()
			streak_tween.tween_interval(0.03 * i)
			streak_tween.tween_property(darken, "modulate:a", 0.42, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			streak_tween.parallel().tween_property(core, "modulate:a", 0.26, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			streak_tween.parallel().tween_property(streak, "modulate:a", 0.95, 0.04)
			streak_tween.parallel().tween_property(streak, "position:y", band_y - 12.0 - streak.pivot_offset.y, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			streak_tween.tween_callback(func():
				if is_instance_valid(streak):
					streak.queue_free()
				if is_instance_valid(fire_shards):
					fire_shards.emitting = true
				_spawn_mage_spell_burst(meteor_pos)
			)
		var finish = get_tree().create_tween()
		finish.tween_interval(0.26)
		finish.tween_property(darken, "modulate:a", 0.0, 0.18)
		finish.parallel().tween_property(core, "modulate:a", 0.0, 0.18)
		finish.tween_callback(func():
			if is_instance_valid(darken):
				darken.queue_free()
			if is_instance_valid(core):
				core.queue_free()
		)
		return
	var wave_color := Color(1.0, 0.56, 0.2, 0.2)
	match school:
		"frost":
			wave_color = Color(0.74, 0.94, 1.0, 0.18)
		"arcane":
			wave_color = Color(0.82, 0.62, 1.0, 0.18)
		"warrior":
			wave_color = Color(0.9, 0.84, 0.7, 0.16)
	var wave = ColorRect.new()
	wave.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wave.custom_minimum_size = Vector2(1040, 128)
	wave.pivot_offset = wave.custom_minimum_size / 2.0
	wave.global_position = Vector2(640, center_y) - wave.pivot_offset
	wave.color = wave_color
	ui.add_child(wave)
	var core = ColorRect.new()
	core.mouse_filter = Control.MOUSE_FILTER_IGNORE
	core.custom_minimum_size = Vector2(980, 46)
	core.pivot_offset = core.custom_minimum_size / 2.0
	core.global_position = Vector2(640, center_y) - core.pivot_offset
	core.color = Color(wave_color.r, wave_color.g, wave_color.b, wave_color.a * 1.25)
	ui.add_child(core)
	var tween = get_tree().create_tween()
	tween.tween_property(wave, "scale", Vector2(1.04, 1.18), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(wave, "modulate:a", 0.0, 0.2)
	tween.parallel().tween_property(core, "scale", Vector2(1.02, 1.36), 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(core, "modulate:a", 0.0, 0.18)
	tween.tween_callback(func():
		wave.queue_free()
		core.queue_free()
	)

func _grant_hero_armor(side: String, amount: int):
	if amount <= 0:
		return
	var hero = get_tree().get_first_node_in_group("%s_hero" % side)
	if not hero:
		return
	hero.armor += amount
	if hero.has_method("update_ui"):
		hero.update_ui()
	_show_event_text("%s gains %d Armor" % [_capitalize_side(side), amount])
	_append_history("%s gains %d Armor" % [_capitalize_side(side), amount])
	var hero_center = hero.global_position + hero.size / 2.0
	_spawn_armor_gain_wave(side, hero_center)
	_spawn_warrior_spell_burst(hero_center)

func _equip_weapon(side: String, attack: int, durability: int):
	if attack <= 0 or durability <= 0:
		return
	var hero = get_tree().get_first_node_in_group("%s_hero" % side)
	if not hero:
		return
	hero.weapon_attack = attack
	hero.weapon_durability = durability
	hero.attacks_performed_this_turn = 0
	if hero.has_method("update_ui"):
		hero.update_ui()
	_show_event_text("%s equips %d/%d weapon" % [_capitalize_side(side), attack, durability])
	_append_history("%s equips %d/%d weapon" % [_capitalize_side(side), attack, durability])
	_spawn_weapon_equip_flash(hero.global_position + hero.size / 2.0)

func _destroy_weapon(side: String):
	var hero = get_tree().get_first_node_in_group("%s_hero" % side)
	if not hero:
		return
	if hero.weapon_attack <= 0 or hero.weapon_durability <= 0:
		return
	_append_history("%s weapon destroyed" % _capitalize_side(side))
	_show_event_text("%s weapon destroyed" % _capitalize_side(side))
	hero.weapon_attack = 0
	hero.weapon_durability = 0
	if hero.has_method("update_ui"):
		hero.update_ui()
	_spawn_weapon_equip_flash(hero.global_position + hero.size / 2.0)

func _spawn_weapon_equip_flash(world_pos: Vector2):
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var slash = ColorRect.new()
	slash.custom_minimum_size = Vector2(92, 14)
	slash.pivot_offset = Vector2(46, 7)
	slash.global_position = world_pos - Vector2(46, 7)
	slash.rotation_degrees = -32
	slash.color = Color(1.0, 0.92, 0.8, 0.9)
	ui.add_child(slash)
	var tween = get_tree().create_tween()
	tween.tween_property(slash, "scale", Vector2(1.3, 1.0), 0.12)
	tween.parallel().tween_property(slash, "modulate:a", 0.0, 0.16)
	tween.tween_callback(slash.queue_free)

func _spawn_armor_gain_wave(side: String, world_pos: Vector2):
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var ring = ColorRect.new()
	ring.custom_minimum_size = Vector2(96, 96)
	ring.pivot_offset = Vector2(48, 48)
	ring.global_position = world_pos - Vector2(48, 48)
	var style = StyleBoxFlat.new()
	style.draw_center = false
	style.border_width_left = 10
	style.border_width_right = 10
	style.border_width_top = 10
	style.border_width_bottom = 10
	style.border_color = Color(0.78, 0.9, 1.0, 0.82) if side == "enemy" else Color(0.68, 0.86, 1.0, 0.82)
	style.corner_radius_top_left = 48
	style.corner_radius_top_right = 48
	style.corner_radius_bottom_left = 48
	style.corner_radius_bottom_right = 48
	ring.add_theme_stylebox_override("panel", style)
	ui.add_child(ring)
	var tween = get_tree().create_tween()
	tween.tween_property(ring, "scale", Vector2(1.35, 1.35), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.22)
	tween.tween_callback(ring.queue_free)

func _spawn_aoe_ring(caster_side: String, school: String):
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var center_y = 230.0 if caster_side == "enemy" else 500.0
	if school == "fire":
		var ring = ColorRect.new()
		ring.custom_minimum_size = Vector2(1000, 148)
		ring.pivot_offset = ring.custom_minimum_size / 2.0
		ring.global_position = Vector2(640, center_y) - ring.pivot_offset
		var style = StyleBoxFlat.new()
		style.draw_center = true
		style.bg_color = Color(1.0, 0.4, 0.08, 0.1)
		style.border_width_left = 8
		style.border_width_right = 8
		style.border_width_top = 8
		style.border_width_bottom = 8
		style.border_color = Color(1.0, 0.78, 0.32, 0.78)
		style.corner_radius_top_left = 44
		style.corner_radius_top_right = 44
		style.corner_radius_bottom_left = 44
		style.corner_radius_bottom_right = 44
		ring.add_theme_stylebox_override("panel", style)
		ui.add_child(ring)
		var flare = ColorRect.new()
		flare.mouse_filter = Control.MOUSE_FILTER_IGNORE
		flare.custom_minimum_size = Vector2(960, 56)
		flare.pivot_offset = flare.custom_minimum_size / 2.0
		flare.global_position = Vector2(640, center_y) - flare.pivot_offset
		flare.color = Color(1.0, 0.68, 0.22, 0.22)
		ui.add_child(flare)
		_spawn_gpu_magic_particles(Vector2(640, center_y), {
			"amount": 54,
			"lifetime": 0.34,
			"radius": 420.0,
			"spread": 180.0,
			"direction": Vector2.UP,
			"gravity": Vector2(0.0, -18.0),
			"velocity_range": Vector2(28.0, 74.0),
			"scale_range": Vector2(0.12, 0.34),
			"damping_range": Vector2(12.0, 20.0),
			"texture_size": 28,
			"colors": [
				Color(1.0, 0.94, 0.82, 0.9),
				Color(1.0, 0.62, 0.18, 0.66),
				Color(0.84, 0.2, 0.08, 0.0)
			],
			"cleanup_delay": 0.72
		})
		var tween = get_tree().create_tween()
		tween.tween_property(ring, "scale", Vector2(1.03, 1.18), 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.2)
		tween.parallel().tween_property(flare, "scale", Vector2(1.02, 1.42), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(flare, "modulate:a", 0.0, 0.18)
		tween.tween_callback(func():
			if is_instance_valid(ring):
				ring.queue_free()
			if is_instance_valid(flare):
				flare.queue_free()
		)
		return
	var ring = ColorRect.new()
	ring.custom_minimum_size = Vector2(980, 140)
	ring.pivot_offset = ring.custom_minimum_size / 2.0
	ring.global_position = Vector2(640, center_y) - ring.pivot_offset
	var style = StyleBoxFlat.new()
	style.draw_center = true
	style.bg_color = Color(0.72, 0.45, 1.0, 0.12) if school == "arcane" else Color(0.75, 0.8, 0.9, 0.12)
	style.border_width_left = 6
	style.border_width_right = 6
	style.border_width_top = 6
	style.border_width_bottom = 6
	style.border_color = Color(0.72, 0.45, 1.0, 0.7) if school == "arcane" else Color(0.82, 0.88, 1.0, 0.7)
	style.corner_radius_top_left = 42
	style.corner_radius_top_right = 42
	style.corner_radius_bottom_left = 42
	style.corner_radius_bottom_right = 42
	ring.add_theme_stylebox_override("panel", style)
	ui.add_child(ring)
	var tween = get_tree().create_tween()
	tween.tween_property(ring, "scale", Vector2(1.05, 1.2), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.22)
	tween.tween_callback(ring.queue_free)

func _build_soft_particle_texture(size: int = 48) -> Texture2D:
	var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2(size * 0.5, size * 0.5)
	var radius := size * 0.5
	for y in range(size):
		for x in range(size):
			var dist := Vector2(float(x) + 0.5, float(y) + 0.5).distance_to(center) / radius
			var alpha: float = clampf(1.0 - dist, 0.0, 1.0)
			alpha = alpha * alpha * (3.0 - 2.0 * alpha)
			image.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))
	return ImageTexture.create_from_image(image)

func _build_particle_gradient(colors: Array) -> Gradient:
	var gradient := Gradient.new()
	if colors.is_empty():
		gradient.add_point(0.0, Color(1, 1, 1, 1))
		gradient.add_point(1.0, Color(1, 1, 1, 0))
		return gradient
	var steps: int = maxi(colors.size() - 1, 1)
	for i in range(colors.size()):
		var point_color = colors[i]
		if point_color is Color:
			gradient.add_point(float(i) / float(steps), point_color)
	return gradient

func _spawn_gpu_magic_particles(world_pos: Vector2, config: Dictionary) -> GPUParticles2D:
	var ui = get_node_or_null("../UI")
	if not ui:
		return null
	var particles := GPUParticles2D.new()
	particles.top_level = true
	particles.global_position = world_pos
	particles.amount = int(config.get("amount", 20))
	particles.lifetime = float(config.get("lifetime", 0.35))
	particles.one_shot = bool(config.get("one_shot", true))
	particles.explosiveness = float(config.get("explosiveness", 1.0))
	particles.texture = _build_soft_particle_texture(int(config.get("texture_size", 32)))
	particles.local_coords = bool(config.get("local_coords", false))
	particles.draw_order = GPUParticles2D.DRAW_ORDER_LIFETIME
	var material := ParticleProcessMaterial.new()
	material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	material.emission_sphere_radius = float(config.get("radius", 6.0))
	var direction_value = config.get("direction", Vector2.UP)
	var direction2: Vector2 = direction_value if direction_value is Vector2 else Vector2.UP
	if direction2 is Vector2:
		material.direction = Vector3(direction2.x, direction2.y, 0.0)
	material.spread = float(config.get("spread", 180.0))
	var gravity_value = config.get("gravity", Vector2.ZERO)
	var gravity2: Vector2 = gravity_value if gravity_value is Vector2 else Vector2.ZERO
	if gravity2 is Vector2:
		material.gravity = Vector3(gravity2.x, gravity2.y, 0.0)
	var velocity_range: Vector2 = config.get("velocity_range", Vector2(40.0, 120.0))
	material.initial_velocity_min = velocity_range.x
	material.initial_velocity_max = velocity_range.y
	var scale_range: Vector2 = config.get("scale_range", Vector2(0.18, 0.52))
	material.scale_min = scale_range.x
	material.scale_max = scale_range.y
	var damping_range: Vector2 = config.get("damping_range", Vector2(8.0, 18.0))
	material.damping_min = damping_range.x
	material.damping_max = damping_range.y
	var color_values = config.get("colors", [Color.WHITE, Color(1, 1, 1, 0)])
	var color_gradient: Gradient = _build_particle_gradient(color_values)
	var color_texture := GradientTexture1D.new()
	color_texture.gradient = color_gradient
	material.color_ramp = color_texture
	particles.process_material = material
	ui.add_child(particles)
	particles.emitting = true
	var cleanup: float = float(config.get("cleanup_delay", particles.lifetime + 0.25))
	get_tree().create_timer(cleanup).timeout.connect(func():
		if is_instance_valid(particles):
			particles.queue_free()
	)
	return particles

func _spawn_spell_bolt(start_pos: Vector2, target: Node, color: Color, spell_style: String = "mage"):
	var ui = get_node_or_null("../UI")
	if not ui or not target:
		return

	var impact_pos = target.global_position + target.size / 2.0
	var target_on_board := target is Card
	var bolt = ColorRect.new()
	bolt.custom_minimum_size = Vector2(18, 18) if spell_style in ["mage", "arcane", "frost"] else Vector2(22, 22)
	bolt.color = color
	bolt.pivot_offset = bolt.custom_minimum_size / 2.0
	bolt.global_position = start_pos - bolt.pivot_offset
	ui.add_child(bolt)

	var line = Line2D.new()
	line.width = 6 if spell_style in ["mage", "arcane", "frost"] else 9
	line.default_color = color
	line.add_point(start_pos)
	line.add_point(start_pos)
	ui.add_child(line)

	if spell_style == "mage":
		bolt.custom_minimum_size = Vector2(20, 20)
		bolt.pivot_offset = Vector2(10, 10)
		bolt.color = Color(1.0, 0.8, 0.34, 0.98)
		var core = ColorRect.new()
		core.custom_minimum_size = Vector2(12, 12)
		core.color = Color(1.0, 0.98, 0.82, 0.95)
		core.pivot_offset = Vector2(6, 6)
		core.global_position = start_pos - core.pivot_offset
		ui.add_child(core)
		var glow = ColorRect.new()
		glow.custom_minimum_size = Vector2(42, 42)
		glow.color = Color(1.0, 0.52, 0.12, 0.22)
		glow.pivot_offset = Vector2(21, 21)
		glow.global_position = start_pos - glow.pivot_offset
		ui.add_child(glow)
		var trail_particles := _spawn_gpu_magic_particles(start_pos, {
			"amount": 24,
			"lifetime": 0.18,
			"one_shot": false,
			"explosiveness": 0.0,
			"radius": 2.0,
			"spread": 42.0,
			"direction": (impact_pos - start_pos).normalized() * -1.0,
			"gravity": Vector2(0.0, -16.0),
			"velocity_range": Vector2(10.0, 36.0),
			"scale_range": Vector2(0.16, 0.34),
			"damping_range": Vector2(12.0, 24.0),
			"texture_size": 28,
			"colors": [
				Color(1.0, 0.98, 0.86, 0.92),
				Color(1.0, 0.7, 0.24, 0.72),
				Color(0.92, 0.26, 0.08, 0.18),
				Color(0.12, 0.08, 0.08, 0.0)
			],
			"cleanup_delay": 0.7
		})
		
		var tween = get_tree().create_tween()
		tween.tween_method(func(progress: float):
			var pos = start_pos.lerp(impact_pos, progress)
			bolt.global_position = pos - bolt.pivot_offset
			core.global_position = pos - core.pivot_offset
			glow.global_position = pos - glow.pivot_offset
			if is_instance_valid(trail_particles):
				trail_particles.global_position = pos
			bolt.scale = Vector2.ONE * (1.0 + sin(progress * PI) * 0.08)
			core.scale = Vector2.ONE * (1.0 + sin(progress * PI) * 0.12)
			line.clear_points()
			line.add_point(start_pos)
			line.add_point(pos)
		, 0.0, 1.0, 0.2)
		tween.tween_callback(func():
			bolt.queue_free()
			core.queue_free()
			glow.queue_free()
			line.queue_free()
			if is_instance_valid(trail_particles):
				trail_particles.emitting = false
			_trigger_conflict_clash(impact_pos, "fire")
			_hit_stop(0.04, 0.14)
			_camera_bump((impact_pos - start_pos).normalized(), 16.0, 0.18)
			_screen_flash(Color(1.0, 0.52, 0.16, 1.0), 0.12, 0.12)
			_trigger_feedback_cue("spell_impact")
			_spawn_impact_flash(impact_pos, color)
			_spawn_mage_spell_burst(impact_pos)
		)
		return

	if spell_style == "arcane":
		var orbiter_a = ColorRect.new()
		orbiter_a.custom_minimum_size = Vector2(10, 10)
		orbiter_a.color = Color(0.86, 0.7, 1.0, 0.9)
		orbiter_a.pivot_offset = Vector2(5, 5)
		ui.add_child(orbiter_a)
		var orbiter_b = ColorRect.new()
		orbiter_b.custom_minimum_size = Vector2(8, 8)
		orbiter_b.color = Color(0.45, 0.8, 1.0, 0.85)
		orbiter_b.pivot_offset = Vector2(4, 4)
		ui.add_child(orbiter_b)

		var tween = get_tree().create_tween()
		tween.tween_method(func(progress: float):
			var pos = start_pos.lerp(impact_pos, progress)
			var offset = Vector2.RIGHT.rotated(progress * TAU * 3.0) * 14.0
			bolt.global_position = pos - bolt.pivot_offset
			orbiter_a.global_position = pos + offset - orbiter_a.pivot_offset
			orbiter_b.global_position = pos - offset * 0.7 - orbiter_b.pivot_offset
			line.clear_points()
			line.add_point(start_pos)
			line.add_point(pos)
		, 0.0, 1.0, 0.22)
		tween.tween_callback(func():
			bolt.queue_free()
			orbiter_a.queue_free()
			orbiter_b.queue_free()
			line.queue_free()
			_trigger_conflict_clash(impact_pos, "arcane")
			_hit_stop(0.035, 0.18)
			_camera_bump((impact_pos - start_pos).normalized(), 13.0, 0.16)
			_screen_flash(Color(0.72, 0.45, 1.0, 1.0), 0.1, 0.12)
			_trigger_feedback_cue("spell_impact")
			_spawn_impact_flash(impact_pos, color)
			_spawn_arcane_impact_burst(impact_pos)
		)
		return

	if spell_style == "frost":
		bolt.custom_minimum_size = Vector2(10, 68)
		bolt.pivot_offset = Vector2(5, 34)
		bolt.color = Color(0.96, 1.0, 1.0, 0.98)
		bolt.rotation = (impact_pos - start_pos).angle() + PI * 0.5
		line.width = 3
		line.default_color = Color(0.8, 0.95, 1.0, 0.6)

		var lance_glow = ColorRect.new()
		lance_glow.custom_minimum_size = Vector2(18, 84)
		lance_glow.color = Color(0.78, 0.96, 1.0, 0.12)
		lance_glow.pivot_offset = Vector2(9, 42)
		lance_glow.rotation = bolt.rotation
		ui.add_child(lance_glow)
		var trail_particles := _spawn_gpu_magic_particles(start_pos, {
			"amount": 18,
			"lifetime": 0.22,
			"one_shot": false,
			"explosiveness": 0.0,
			"radius": 2.0,
			"spread": 30.0,
			"direction": (impact_pos - start_pos).normalized() * -1.0,
			"gravity": Vector2.ZERO,
			"velocity_range": Vector2(8.0, 28.0),
			"scale_range": Vector2(0.14, 0.3),
			"damping_range": Vector2(16.0, 26.0),
			"texture_size": 28,
			"colors": [
				Color(0.96, 1.0, 1.0, 0.9),
				Color(0.72, 0.92, 1.0, 0.55),
				Color(0.54, 0.78, 1.0, 0.0)
			],
			"cleanup_delay": 0.7
		})

		var lock_ring = Panel.new()
		lock_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lock_ring.custom_minimum_size = Vector2(72, 72)
		lock_ring.pivot_offset = Vector2(36, 36)
		lock_ring.global_position = impact_pos - Vector2(36, 36)
		var lock_style = StyleBoxFlat.new()
		lock_style.bg_color = Color(0.7, 0.92, 1.0, 0.04)
		lock_style.draw_center = false
		lock_style.border_width_left = 4
		lock_style.border_width_right = 4
		lock_style.border_width_top = 4
		lock_style.border_width_bottom = 4
		lock_style.border_color = Color(0.88, 0.98, 1.0, 0.58)
		lock_style.corner_radius_top_left = 36
		lock_style.corner_radius_top_right = 36
		lock_style.corner_radius_bottom_left = 36
		lock_style.corner_radius_bottom_right = 36
		lock_ring.add_theme_stylebox_override("panel", lock_style)
		lock_ring.modulate.a = 0.0
		ui.add_child(lock_ring)

		var windup = get_tree().create_tween()
		windup.tween_property(lock_ring, "modulate:a", 0.95, 0.06)
		windup.parallel().tween_property(lock_ring, "scale", Vector2(1.06, 1.06), 0.06).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		windup.tween_property(lock_ring, "modulate:a", 0.0, 0.06)

		var tween = get_tree().create_tween()
		tween.tween_interval(0.06)
		tween.tween_method(func(progress: float):
			var pos = start_pos.lerp(impact_pos, progress)
			var normal = (impact_pos - start_pos).normalized().orthogonal()
			bolt.global_position = pos - bolt.pivot_offset
			lance_glow.global_position = pos - lance_glow.pivot_offset
			if is_instance_valid(trail_particles):
				trail_particles.global_position = pos
			lance_glow.scale = Vector2.ONE * (1.0 + (1.0 - progress) * 0.12)
			line.clear_points()
			line.add_point(start_pos)
			line.add_point(pos - normal * 4.0)
			line.add_point(pos)
		, 0.0, 1.0, 0.18)
		tween.tween_callback(func():
			bolt.queue_free()
			lance_glow.queue_free()
			lock_ring.queue_free()
			line.queue_free()
			if is_instance_valid(trail_particles):
				trail_particles.emitting = false
			_trigger_conflict_clash(impact_pos, "frost")
			_hit_stop(0.04, 0.16)
			_camera_bump((impact_pos - start_pos).normalized(), 12.0, 0.16)
			_screen_flash(Color(0.84, 0.98, 1.0, 1.0), 0.07, 0.09)
			_trigger_feedback_cue("spell_impact")
			_spawn_impact_flash(impact_pos, Color(0.9, 0.98, 1.0, 1.0))
			play_freeze_feedback(impact_pos, target_on_board)
		)
		return

	var tween = get_tree().create_tween()
	tween.tween_method(func(progress: float):
		var pos = start_pos.lerp(impact_pos, progress)
		bolt.global_position = pos - bolt.pivot_offset
		line.clear_points()
		line.add_point(start_pos)
		line.add_point(pos)
	, 0.0, 1.0, 0.2)
	tween.tween_callback(func():
		bolt.queue_free()
		line.queue_free()
		_trigger_conflict_clash(impact_pos, "spell")
		_hit_stop(0.04, 0.14)
		_camera_bump((impact_pos - start_pos).normalized(), 10.0, 0.14)
		_screen_flash(Color(0.7, 0.84, 1.0, 1.0), 0.08, 0.1)
		_trigger_feedback_cue("spell_impact")
		_spawn_impact_flash(impact_pos, color)
		_spawn_warrior_spell_burst(impact_pos)
	)

func _spawn_impact_flash(world_pos: Vector2, color: Color):
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var flash = ColorRect.new()
	flash.custom_minimum_size = Vector2(42, 42)
	flash.color = color
	flash.pivot_offset = Vector2(21, 21)
	flash.global_position = world_pos - Vector2(21, 21)
	ui.add_child(flash)
	var tween = get_tree().create_tween()
	tween.tween_property(flash, "scale", Vector2(2.2, 2.2), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(flash, "modulate:a", 0.0, 0.18)
	tween.tween_callback(flash.queue_free)

func spawn_attack_impact(target: Node):
	if not target:
		return
	_hit_stop(0.045, 0.08)
	_camera_bump(Vector2(randf_range(-1.0, 1.0), -0.15).normalized(), 11.0, 0.14)
	_trigger_feedback_cue("attack_hit")
	var world_pos = target.global_position + target.size / 2.0
	_trigger_conflict_clash(world_pos)
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	
	var slash_a = ColorRect.new()
	slash_a.custom_minimum_size = Vector2(80, 10)
	slash_a.color = Color(1.0, 0.95, 0.85, 0.9)
	slash_a.pivot_offset = Vector2(40, 5)
	slash_a.rotation_degrees = 32
	slash_a.global_position = world_pos - Vector2(40, 5)
	ui.add_child(slash_a)
	
	var slash_b = ColorRect.new()
	slash_b.custom_minimum_size = Vector2(70, 8)
	slash_b.color = Color(1.0, 0.45, 0.2, 0.8)
	slash_b.pivot_offset = Vector2(35, 4)
	slash_b.rotation_degrees = -24
	slash_b.global_position = world_pos - Vector2(35, 4)
	ui.add_child(slash_b)
	
	var tween = get_tree().create_tween()
	tween.tween_property(slash_a, "scale", Vector2(1.25, 1.0), 0.08)
	tween.parallel().tween_property(slash_a, "modulate:a", 0.0, 0.12)
	tween.parallel().tween_property(slash_b, "scale", Vector2(1.15, 1.0), 0.08)
	tween.parallel().tween_property(slash_b, "modulate:a", 0.0, 0.12)
	tween.tween_callback(func():
		slash_a.queue_free()
		slash_b.queue_free()
	)
	_spawn_weapon_sparks(world_pos)

func spawn_armor_spark(world_pos: Vector2):
	_hit_stop(0.03, 0.12)
	_camera_bump(Vector2(0.0, -1.0), 7.0, 0.12)
	_screen_flash(Color(0.65, 0.85, 1.0, 1.0), 0.08, 0.1)
	_trigger_feedback_cue("armor_block")
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var particles = CPUParticles2D.new()
	particles.global_position = world_pos
	particles.amount = 26
	particles.lifetime = 0.45
	particles.explosiveness = 1.0
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 10.0
	particles.initial_velocity_min = 40.0
	particles.initial_velocity_max = 120.0
	particles.gravity = Vector2(0, 40)
	var grad = Gradient.new()
	grad.add_point(0.0, Color(0.95, 0.98, 1.0, 1.0))
	grad.add_point(0.4, Color(0.6, 0.85, 1.0, 0.8))
	grad.add_point(1.0, Color(0.2, 0.25, 0.35, 0.0))
	particles.color_ramp = grad
	ui.add_child(particles)
	particles.emitting = true
	get_tree().create_timer(0.8).timeout.connect(particles.queue_free)

func _spawn_weapon_sparks(world_pos: Vector2):
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var sparks = CPUParticles2D.new()
	sparks.global_position = world_pos
	sparks.amount = 18
	sparks.lifetime = 0.28
	sparks.explosiveness = 1.0
	sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	sparks.emission_sphere_radius = 8.0
	sparks.initial_velocity_min = 55.0
	sparks.initial_velocity_max = 140.0
	sparks.gravity = Vector2(0, 120)
	var grad = Gradient.new()
	grad.add_point(0.0, Color(1.0, 0.96, 0.88, 1.0))
	grad.add_point(0.45, Color(1.0, 0.6, 0.25, 0.9))
	grad.add_point(1.0, Color(0.25, 0.25, 0.25, 0.0))
	sparks.color_ramp = grad
	ui.add_child(sparks)
	sparks.emitting = true
	get_tree().create_timer(0.55).timeout.connect(sparks.queue_free)

func _spawn_mage_spell_burst(world_pos: Vector2):
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	_spawn_gpu_magic_particles(world_pos, {
		"amount": 44,
		"lifetime": 0.36,
		"radius": 12.0,
		"spread": 180.0,
		"direction": Vector2.UP,
		"gravity": Vector2(0.0, -22.0),
		"velocity_range": Vector2(62.0, 170.0),
		"scale_range": Vector2(0.14, 0.42),
		"damping_range": Vector2(10.0, 18.0),
		"texture_size": 28,
		"colors": [
			Color(1.0, 0.98, 0.9, 1.0),
			Color(1.0, 0.74, 0.22, 0.96),
			Color(0.94, 0.28, 0.08, 0.66),
			Color(0.12, 0.08, 0.08, 0.0)
		],
		"cleanup_delay": 0.72
	})
	_spawn_gpu_magic_particles(world_pos, {
		"amount": 18,
		"lifetime": 0.5,
		"radius": 8.0,
		"spread": 180.0,
		"direction": Vector2.UP,
		"gravity": Vector2(0.0, -10.0),
		"velocity_range": Vector2(14.0, 40.0),
		"scale_range": Vector2(0.34, 0.76),
		"damping_range": Vector2(20.0, 30.0),
		"texture_size": 48,
		"colors": [
			Color(1.0, 0.74, 0.22, 0.16),
			Color(0.88, 0.28, 0.1, 0.12),
			Color(0.14, 0.08, 0.08, 0.0)
		],
		"cleanup_delay": 0.82
	})

func _spawn_arcane_cast_burst(world_pos: Vector2):
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var ring = ColorRect.new()
	ring.custom_minimum_size = Vector2(72, 72)
	ring.pivot_offset = Vector2(36, 36)
	ring.global_position = world_pos - Vector2(36, 36)
	var style = StyleBoxFlat.new()
	style.draw_center = false
	style.border_width_left = 6
	style.border_width_right = 6
	style.border_width_top = 6
	style.border_width_bottom = 6
	style.border_color = Color(0.7, 0.45, 1.0, 0.85)
	style.corner_radius_top_left = 36
	style.corner_radius_top_right = 36
	style.corner_radius_bottom_left = 36
	style.corner_radius_bottom_right = 36
	ring.add_theme_stylebox_override("panel", style)
	ui.add_child(ring)

	var sparks = CPUParticles2D.new()
	sparks.global_position = world_pos
	sparks.amount = 28
	sparks.lifetime = 0.35
	sparks.explosiveness = 1.0
	sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	sparks.emission_sphere_radius = 10.0
	sparks.initial_velocity_min = 35.0
	sparks.initial_velocity_max = 95.0
	sparks.gravity = Vector2.ZERO
	var grad = Gradient.new()
	grad.add_point(0.0, Color(0.92, 0.84, 1.0, 1.0))
	grad.add_point(0.55, Color(0.55, 0.45, 1.0, 0.85))
	grad.add_point(1.0, Color(0.1, 0.2, 0.45, 0.0))
	sparks.color_ramp = grad
	ui.add_child(sparks)
	sparks.emitting = true

	var tween = get_tree().create_tween()
	tween.tween_property(ring, "rotation_degrees", 120.0, 0.24)
	tween.parallel().tween_property(ring, "scale", Vector2(1.35, 1.35), 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.24)
	tween.tween_callback(ring.queue_free)
	get_tree().create_timer(0.6).timeout.connect(sparks.queue_free)

func _spawn_arcane_impact_burst(world_pos: Vector2):
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var ring = ColorRect.new()
	ring.custom_minimum_size = Vector2(86, 86)
	ring.pivot_offset = Vector2(43, 43)
	ring.global_position = world_pos - Vector2(43, 43)
	var style = StyleBoxFlat.new()
	style.draw_center = false
	style.border_width_left = 8
	style.border_width_right = 8
	style.border_width_top = 8
	style.border_width_bottom = 8
	style.border_color = Color(0.72, 0.5, 1.0, 0.8)
	style.corner_radius_top_left = 43
	style.corner_radius_top_right = 43
	style.corner_radius_bottom_left = 43
	style.corner_radius_bottom_right = 43
	ring.add_theme_stylebox_override("panel", style)
	ui.add_child(ring)

	var burst = CPUParticles2D.new()
	burst.global_position = world_pos
	burst.amount = 34
	burst.lifetime = 0.4
	burst.explosiveness = 1.0
	burst.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	burst.emission_sphere_radius = 12.0
	burst.initial_velocity_min = 55.0
	burst.initial_velocity_max = 150.0
	burst.gravity = Vector2.ZERO
	var grad = Gradient.new()
	grad.add_point(0.0, Color(0.94, 0.88, 1.0, 1.0))
	grad.add_point(0.45, Color(0.6, 0.42, 1.0, 0.9))
	grad.add_point(1.0, Color(0.0, 0.15, 0.3, 0.0))
	burst.color_ramp = grad
	ui.add_child(burst)
	burst.emitting = true

	var tween = get_tree().create_tween()
	tween.tween_property(ring, "scale", Vector2(1.55, 1.55), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ring, "rotation_degrees", -90.0, 0.2)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.2)
	tween.tween_callback(ring.queue_free)
	get_tree().create_timer(0.7).timeout.connect(burst.queue_free)

func _spawn_arcane_draw_wave(world_pos: Vector2, side: String):
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var deck_node = get_node_or_null("../UI/PlayerUI/Deck")
	var wave_target = deck_node.global_position + deck_node.size / 2.0 if deck_node and side == "player" else world_pos + Vector2(0, 120)
	var wave = Line2D.new()
	wave.width = 5
	wave.default_color = Color(0.7, 0.45, 1.0, 0.9)
	wave.add_point(world_pos)
	wave.add_point(world_pos)
	ui.add_child(wave)

	var rune = ColorRect.new()
	rune.custom_minimum_size = Vector2(24, 24)
	rune.color = Color(0.88, 0.82, 1.0, 0.85)
	rune.pivot_offset = Vector2(12, 12)
	rune.global_position = world_pos - Vector2(12, 12)
	ui.add_child(rune)

	var tween = get_tree().create_tween()
	tween.tween_method(func(progress: float):
		var pos = world_pos.lerp(wave_target, progress)
		wave.clear_points()
		wave.add_point(world_pos)
		wave.add_point(pos + Vector2(0, sin(progress * PI) * -30.0))
		wave.add_point(pos)
		rune.global_position = pos - rune.pivot_offset
		rune.rotation_degrees = progress * 360.0
	, 0.0, 1.0, 0.35)
	tween.tween_callback(func():
		wave.queue_free()
		rune.queue_free()
		_screen_flash(Color(0.68, 0.45, 1.0, 1.0), 0.08, 0.12)
		if side == "player":
			_camera_bump(Vector2(0.0, -1.0), 8.0, 0.18)
		else:
			_camera_bump(Vector2(0.0, 1.0), 7.0, 0.18)
			_spawn_warrior_spell_burst(wave_target)
	)

func _spawn_frost_burst(world_pos: Vector2):
	_spawn_gpu_magic_particles(world_pos, {
		"amount": 34,
		"lifetime": 0.38,
		"radius": 10.0,
		"spread": 180.0,
		"direction": Vector2.UP,
		"gravity": Vector2(0.0, 28.0),
		"velocity_range": Vector2(36.0, 118.0),
		"scale_range": Vector2(0.12, 0.38),
		"damping_range": Vector2(10.0, 20.0),
		"texture_size": 28,
		"colors": [
			Color(0.98, 1.0, 1.0, 1.0),
			Color(0.76, 0.94, 1.0, 0.92),
			Color(0.54, 0.8, 1.0, 0.48),
			Color(0.28, 0.46, 0.72, 0.0)
		],
		"cleanup_delay": 0.75
	})
	_spawn_gpu_magic_particles(world_pos, {
		"amount": 18,
		"lifetime": 0.52,
		"radius": 6.0,
		"spread": 180.0,
		"direction": Vector2.UP,
		"gravity": Vector2(0.0, -10.0),
		"velocity_range": Vector2(12.0, 34.0),
		"scale_range": Vector2(0.3, 0.72),
		"damping_range": Vector2(18.0, 28.0),
		"texture_size": 48,
		"colors": [
			Color(0.88, 0.98, 1.0, 0.18),
			Color(0.7, 0.9, 1.0, 0.12),
			Color(0.58, 0.82, 1.0, 0.0)
		],
		"cleanup_delay": 0.85
	})

func play_freeze_feedback(world_pos: Vector2, on_board: bool = true):
	_spawn_frost_burst(world_pos)
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var shell = ColorRect.new()
	shell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shell.custom_minimum_size = Vector2(74, 74) if on_board else Vector2(92, 92)
	shell.pivot_offset = shell.custom_minimum_size * 0.5
	shell.global_position = world_pos - shell.pivot_offset
	shell.color = Color(0.84, 0.97, 1.0, 0.22)
	ui.add_child(shell)

	var ring = Panel.new()
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.custom_minimum_size = Vector2(88, 88) if on_board else Vector2(104, 104)
	var ring_size = ring.custom_minimum_size
	ring.pivot_offset = ring_size * 0.5
	ring.global_position = world_pos - ring_size * 0.5
	var ring_style = StyleBoxFlat.new()
	ring_style.bg_color = Color(0.72, 0.94, 1.0, 0.08)
	ring_style.draw_center = false
	ring_style.border_width_left = 8
	ring_style.border_width_right = 8
	ring_style.border_width_top = 8
	ring_style.border_width_bottom = 8
	ring_style.border_color = Color(0.84, 0.98, 1.0, 0.92)
	ring_style.corner_radius_top_left = int(ring_size.x * 0.5)
	ring_style.corner_radius_top_right = int(ring_size.x * 0.5)
	ring_style.corner_radius_bottom_left = int(ring_size.x * 0.5)
	ring_style.corner_radius_bottom_right = int(ring_size.x * 0.5)
	ring_style.shadow_color = Color(0.44, 0.76, 1.0, 0.35)
	ring_style.shadow_size = 12
	ring.add_theme_stylebox_override("panel", ring_style)
	ui.add_child(ring)

	var crack_a = ColorRect.new()
	crack_a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crack_a.custom_minimum_size = Vector2(52, 4)
	crack_a.pivot_offset = Vector2(26, 2)
	crack_a.global_position = world_pos - crack_a.pivot_offset
	crack_a.color = Color(0.96, 1.0, 1.0, 0.88)
	crack_a.rotation_degrees = -28
	ui.add_child(crack_a)

	var crack_b = ColorRect.new()
	crack_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crack_b.custom_minimum_size = Vector2(44, 4)
	crack_b.pivot_offset = Vector2(22, 2)
	crack_b.global_position = world_pos - crack_b.pivot_offset
	crack_b.color = Color(0.88, 0.98, 1.0, 0.82)
	crack_b.rotation_degrees = 34
	ui.add_child(crack_b)

	var tween = get_tree().create_tween()
	tween.tween_property(shell, "scale", Vector2(1.08, 1.08), 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(shell, "modulate:a", 0.0, 0.14)
	tween.tween_property(ring, "scale", Vector2(1.28, 1.28), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.22)
	tween.parallel().tween_property(crack_a, "scale", Vector2(1.18, 1.0), 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(crack_a, "modulate:a", 0.0, 0.12)
	tween.parallel().tween_property(crack_b, "scale", Vector2(1.12, 1.0), 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(crack_b, "modulate:a", 0.0, 0.12)
	tween.tween_callback(func():
		shell.queue_free()
		ring.queue_free()
		crack_a.queue_free()
		crack_b.queue_free()
	)
	_screen_flash(Color(0.78, 0.96, 1.0, 1.0), 0.03, 0.06)
	_camera_bump(Vector2(0.0, -0.6 if on_board else 0.0), 5.0 if on_board else 7.0, 0.12)

func play_thaw_feedback(world_pos: Vector2):
	_spawn_frost_burst(world_pos)
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var flash = ColorRect.new()
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.custom_minimum_size = Vector2(70, 70)
	flash.pivot_offset = flash.custom_minimum_size * 0.5
	flash.global_position = world_pos - flash.custom_minimum_size * 0.5
	flash.color = Color(1.0, 1.0, 1.0, 0.44)
	ui.add_child(flash)
	var tween = get_tree().create_tween()
	tween.tween_property(flash, "scale", Vector2(1.18, 1.18), 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(flash, "modulate:a", 0.0, 0.14)
	tween.tween_callback(flash.queue_free)

func spawn_divine_shield_break(world_pos: Vector2):
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var ring = ColorRect.new()
	ring.custom_minimum_size = Vector2(70, 70)
	ring.pivot_offset = Vector2(35, 35)
	ring.global_position = world_pos - Vector2(35, 35)
	var style = StyleBoxFlat.new()
	style.draw_center = false
	style.border_width_left = 7
	style.border_width_right = 7
	style.border_width_top = 7
	style.border_width_bottom = 7
	style.border_color = Color(1.0, 0.95, 0.6, 0.9)
	style.corner_radius_top_left = 35
	style.corner_radius_top_right = 35
	style.corner_radius_bottom_left = 35
	style.corner_radius_bottom_right = 35
	ring.add_theme_stylebox_override("panel", style)
	ui.add_child(ring)
	var tween = get_tree().create_tween()
	tween.tween_property(ring, "scale", Vector2(1.4, 1.4), 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.18)
	tween.tween_callback(ring.queue_free)

func _spawn_warrior_spell_burst(world_pos: Vector2):
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var ring = ColorRect.new()
	ring.custom_minimum_size = Vector2(80, 80)
	ring.pivot_offset = Vector2(40, 40)
	ring.global_position = world_pos - Vector2(40, 40)
	var style = StyleBoxFlat.new()
	style.draw_center = false
	style.border_width_left = 10
	style.border_width_right = 10
	style.border_width_top = 10
	style.border_width_bottom = 10
	style.border_color = Color(0.72, 0.86, 1.0, 0.85)
	style.corner_radius_top_left = 40
	style.corner_radius_top_right = 40
	style.corner_radius_bottom_left = 40
	style.corner_radius_bottom_right = 40
	ring.add_theme_stylebox_override("panel", style)
	ui.add_child(ring)
	
	var shards = CPUParticles2D.new()
	shards.global_position = world_pos
	shards.amount = 20
	shards.lifetime = 0.35
	shards.explosiveness = 1.0
	shards.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	shards.emission_sphere_radius = 10.0
	shards.initial_velocity_min = 50.0
	shards.initial_velocity_max = 130.0
	shards.gravity = Vector2(0, 160)
	var grad = Gradient.new()
	grad.add_point(0.0, Color(0.9, 0.96, 1.0, 1.0))
	grad.add_point(0.5, Color(0.55, 0.72, 0.88, 0.85))
	grad.add_point(1.0, Color(0.15, 0.18, 0.24, 0.0))
	shards.color_ramp = grad
	ui.add_child(shards)
	shards.emitting = true
	
	var tween = get_tree().create_tween()
	tween.tween_property(ring, "scale", Vector2(1.45, 1.45), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.18)
	tween.tween_callback(ring.queue_free)
	get_tree().create_timer(0.6).timeout.connect(shards.queue_free)

func _spawn_mana_burst():
	var ui = get_node_or_null("../UI")
	var mana_tray = get_node_or_null("../UI/PlayerUI/ManaTray")
	if not ui or not mana_tray:
		return
	var center = mana_tray.global_position + mana_tray.size / 2.0
	var particles = CPUParticles2D.new()
	particles.global_position = center
	particles.amount = 18
	particles.lifetime = 0.35
	particles.explosiveness = 1.0
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 8.0
	particles.initial_velocity_min = 25.0
	particles.initial_velocity_max = 90.0
	particles.gravity = Vector2(0, -30)
	var grad = Gradient.new()
	grad.add_point(0.0, Color(0.7, 0.9, 1.0, 1.0))
	grad.add_point(1.0, Color(0.2, 0.55, 1.0, 0.0))
	particles.color_ramp = grad
	ui.add_child(particles)
	particles.emitting = true
	var tween = get_tree().create_tween()
	tween.tween_property(mana_tray, "scale", Vector2(1.06, 1.06), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(mana_tray, "scale", Vector2(1.0, 1.0), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	get_tree().create_timer(0.6).timeout.connect(particles.queue_free)

func _spawn_draw_effect(world_pos: Vector2):
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var particles = CPUParticles2D.new()
	particles.global_position = world_pos
	particles.amount = 24
	particles.lifetime = 0.4
	particles.explosiveness = 1.0
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 10.0
	particles.initial_velocity_min = 45.0
	particles.initial_velocity_max = 110.0
	particles.gravity = Vector2(0, -50)
	var grad = Gradient.new()
	grad.add_point(0.0, Color(0.8, 0.9, 1.0, 1.0))
	grad.add_point(1.0, Color(0.2, 0.5, 1.0, 0.0))
	particles.color_ramp = grad
	ui.add_child(particles)
	particles.emitting = true
	get_tree().create_timer(0.7).timeout.connect(particles.queue_free)

func _spawn_burn_effect(world_pos: Vector2):
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var particles = CPUParticles2D.new()
	particles.global_position = world_pos
	particles.amount = 42
	particles.lifetime = 0.7
	particles.explosiveness = 1.0
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 14.0
	particles.initial_velocity_min = 55.0
	particles.initial_velocity_max = 160.0
	particles.gravity = Vector2(0, -130)
	var grad = Gradient.new()
	grad.add_point(0.0, Color(1.0, 0.9, 0.5, 1.0))
	grad.add_point(0.35, Color(1.0, 0.45, 0.05, 0.9))
	grad.add_point(1.0, Color(0.1, 0.1, 0.1, 0.0))
	particles.color_ramp = grad
	ui.add_child(particles)
	particles.emitting = true
	shake_screen(10.0)
	_pulse_aux_panels()
	get_tree().create_timer(1.0).timeout.connect(particles.queue_free)

func _spawn_summon_ring(world_pos: Vector2, side: String):
	var ui = get_node_or_null("../UI")
	if not ui:
		return
	var ring = ColorRect.new()
	ring.custom_minimum_size = Vector2(70, 70)
	ring.pivot_offset = Vector2(35, 35)
	ring.global_position = world_pos - Vector2(35, 35)
	var color = Color(0.25, 0.9, 1.0, 0.55) if side == "player" else Color(1.0, 0.72, 0.3, 0.55)
	var style = StyleBoxFlat.new()
	style.draw_center = false
	style.border_width_left = 8
	style.border_width_right = 8
	style.border_width_top = 8
	style.border_width_bottom = 8
	style.border_color = color
	style.corner_radius_top_left = 35
	style.corner_radius_top_right = 35
	style.corner_radius_bottom_left = 35
	style.corner_radius_bottom_right = 35
	ring.add_theme_stylebox_override("panel", style)
	ui.add_child(ring)
	var tween = get_tree().create_tween()
	tween.tween_property(ring, "scale", Vector2(1.8, 1.8), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.28)
	tween.tween_callback(ring.queue_free)

func _show_event_banner(text: String):
	if not event_banner or not event_banner_label:
		return
	_configure_event_banner_theme(text)
	event_banner_label.text = text
	event_banner.visible = true
	event_banner.modulate.a = 0.0
	event_banner.scale = Vector2(0.78, 0.78)
	event_banner.rotation_degrees = 0.0
	var tween = get_tree().create_tween()
	tween.tween_property(event_banner, "modulate:a", 1.0, 0.14)
	tween.parallel().tween_property(event_banner, "scale", Vector2(1.04, 1.04), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(event_banner, "rotation_degrees", randf_range(-1.2, 1.2), 0.12)
	tween.tween_property(event_banner, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.72)
	tween.tween_property(event_banner, "modulate:a", 0.0, 0.24)
	tween.tween_callback(func(): event_banner.visible = false)
	if text == "你的回合":
		_screen_flash(Color(0.34, 0.68, 1.0, 1.0), 0.05, 0.12)
		_camera_bump(Vector2(0.0, -1.0), 8.0, 0.22)
	elif text == "敌方回合":
		_screen_flash(Color(0.95, 0.34, 0.16, 1.0), 0.05, 0.12)
		_camera_bump(Vector2(0.0, 1.0), 8.0, 0.22)
	else:
		_camera_bump(Vector2(0.0, -1.0), 6.0, 0.2)
	_pulse_aux_panels()
	_append_history(text)

func _show_event_text(text: String):
	if not event_banner or not event_banner_label:
		return
	_configure_event_banner_theme(text)
	event_banner_label.text = text
	event_banner.visible = true
	event_banner.modulate.a = 0.0
	event_banner.scale = Vector2(0.85, 0.85)
	var tween = get_tree().create_tween()
	tween.tween_property(event_banner, "modulate:a", 1.0, 0.18)
	tween.parallel().tween_property(event_banner, "scale", Vector2(1.0, 1.0), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.6)
	tween.tween_property(event_banner, "modulate:a", 0.0, 0.2)
	tween.tween_callback(func(): event_banner.visible = false)

func _configure_event_banner_theme(text: String):
	if not event_banner or not event_banner_label:
		return
	var style = StyleBoxFlat.new()
	style.corner_radius_top_left = 18
	style.corner_radius_top_right = 18
	style.corner_radius_bottom_left = 18
	style.corner_radius_bottom_right = 18
	style.border_width_left = 4
	style.border_width_right = 4
	style.border_width_top = 4
	style.border_width_bottom = 4
	style.shadow_color = Color(0, 0, 0, 0.55)
	style.shadow_size = 12
	var font_color := Color(1.0, 0.95, 0.85, 1.0)
	if text == "你的回合":
		style.bg_color = Color(0.05, 0.14, 0.22, 0.92)
		style.border_color = Color(0.42, 0.8, 1.0, 1.0)
		font_color = Color(0.92, 0.98, 1.0, 1.0)
	elif text == "敌方回合":
		style.bg_color = Color(0.22, 0.08, 0.04, 0.92)
		style.border_color = Color(1.0, 0.5, 0.28, 1.0)
		font_color = Color(1.0, 0.94, 0.9, 1.0)
	elif text == "战斗开始":
		style.bg_color = Color(0.12, 0.08, 0.02, 0.92)
		style.border_color = Color(1.0, 0.82, 0.34, 1.0)
	else:
		style.bg_color = Color(0.08, 0.06, 0.02, 0.88)
		style.border_color = Color(0.86, 0.72, 0.34, 1.0)
	event_banner.add_theme_stylebox_override("panel", style)
	event_banner_label.add_theme_color_override("font_color", font_color)

func _animate_game_over_overlay(overlay: CanvasLayer, winner: String):
	if overlay == null:
		return
	var veil: ColorRect = overlay.get_node_or_null("ColorRect")
	var title_label: Label = overlay.get_node_or_null("VBoxContainer/GameOverLabel")
	var msg_label: Label = overlay.get_node_or_null("VBoxContainer/MessageLabel")
	var retry_btn: Button = overlay.get_node_or_null("VBoxContainer/ActionRow/RetryButton")
	var next_btn: Button = overlay.get_node_or_null("VBoxContainer/ActionRow/NextButton")
	var tint := Color(0.88, 0.22, 0.2, 1.0)
	if winner == "Player":
		tint = Color(0.24, 0.92, 0.42, 1.0)
	elif winner == "Draw":
		tint = Color(0.85, 0.85, 0.9, 1.0)
	_screen_flash(tint, 0.12, 0.18)
	_camera_bump(Vector2(0.0, -1.0), 16.0, 0.36)
	_trigger_feedback_cue("spell_impact")
	var tween = get_tree().create_tween()
	if veil:
		tween.tween_property(veil, "color:a", 0.84, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if title_label:
		tween.parallel().tween_property(title_label, "modulate:a", 1.0, 0.24).set_delay(0.06)
		tween.parallel().tween_property(title_label, "scale", Vector2.ONE, 0.3).set_delay(0.06).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if msg_label:
		tween.parallel().tween_property(msg_label, "modulate:a", 1.0, 0.28).set_delay(0.18)
		tween.parallel().tween_property(msg_label, "scale", Vector2.ONE * 1.06, 0.18).set_delay(0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(msg_label, "scale", Vector2.ONE, 0.16).set_delay(0.36).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if retry_btn:
		tween.parallel().tween_property(retry_btn, "modulate:a", 1.0, 0.22).set_delay(0.3)
		tween.parallel().tween_property(retry_btn, "scale", Vector2.ONE, 0.24).set_delay(0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if next_btn and next_btn.visible:
		tween.parallel().tween_property(next_btn, "modulate:a", 1.0, 0.22).set_delay(0.38)
		tween.parallel().tween_property(next_btn, "scale", Vector2.ONE, 0.24).set_delay(0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func update_damage_replay(source: String, target_name: String, amount: int):
	if not damage_replay_label:
		return
	last_damage_replay_text = "最近伤害：%s -> %s（%d）" % [source, target_name, amount]
	damage_replay_label.text = last_damage_replay_text
	var panel = damage_replay_label.get_parent()
	if panel:
		panel.visible = true
		panel.modulate = Color(1.18, 1.08, 1.0, 1.0)
		panel.scale = Vector2(1.03, 1.03)
		var tween = get_tree().create_tween()
		tween.tween_property(panel, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.18)
		tween.parallel().tween_property(panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _update_turn_button_fx():
	if not end_turn_btn:
		return
	if current_turn == "player" and not is_game_over:
		var pulse = 0.5 + 0.5 * sin(ui_pulse_time * 4.0)
		end_turn_btn.scale = end_turn_btn.scale.lerp(Vector2.ONE * (1.0 + pulse * 0.035), 10.0 * get_process_delta_time())
		end_turn_btn.modulate = Color(1.0, 0.97 + pulse * 0.08, 0.92 + pulse * 0.05, 1.0)
	else:
		end_turn_btn.scale = end_turn_btn.scale.lerp(Vector2.ONE, 10.0 * get_process_delta_time())
		end_turn_btn.modulate = end_turn_btn.modulate.lerp(Color(0.86, 0.9, 0.96, 1.0), 8.0 * get_process_delta_time())

func _update_panel_fx():
	if lethal_panel and lethal_panel.visible:
		var pulse = 0.5 + 0.5 * sin(ui_pulse_time * 3.1)
		var lethal_text = lethal_label.text if lethal_label else ""
		var peak_scale = 1.035 if lethal_text.begins_with("可斩杀") or lethal_text.begins_with("危险") else 1.015
		lethal_panel.scale = lethal_panel.scale.lerp(Vector2.ONE * lerpf(1.0, peak_scale, pulse), 8.0 * get_process_delta_time())
	if damage_replay_label and damage_replay_label.get_parent() and damage_replay_label.get_parent().visible:
		var panel = damage_replay_label.get_parent()
		var pulse = 0.5 + 0.5 * sin(ui_pulse_time * 2.4)
		panel.modulate.a = 0.82 + pulse * 0.12
	if history_panel and history_panel.visible:
		history_panel.modulate.a = 0.58 + (0.5 + 0.5 * sin(ui_pulse_time * 1.4)) * 0.08
	if graveyard_panel and graveyard_panel.visible:
		graveyard_panel.modulate.a = 0.54 + (0.5 + 0.5 * sin(ui_pulse_time * 1.1 + 0.7)) * 0.07

func _setup_battlefield_atmosphere():
	if not background:
		return
	board_vignette = ColorRect.new()
	board_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	board_vignette.color = Color(0.02, 0.02, 0.04, 0.28)
	background.add_child(board_vignette)

	board_glow_top = ColorRect.new()
	board_glow_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_glow_top.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	board_glow_top.offset_bottom = -background.size.y * 0.52
	board_glow_top.color = Color(0.92, 0.38, 0.14, 0.09)
	background.add_child(board_glow_top)

	board_glow_bottom = ColorRect.new()
	board_glow_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_glow_bottom.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	board_glow_bottom.offset_top = background.size.y * 0.52
	board_glow_bottom.color = Color(0.18, 0.44, 0.84, 0.09)
	background.add_child(board_glow_bottom)

	board_center_line = ColorRect.new()
	board_center_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_center_line.anchor_left = 0.13
	board_center_line.anchor_right = 0.87
	board_center_line.anchor_top = 0.5
	board_center_line.anchor_bottom = 0.5
	board_center_line.offset_top = -2.0
	board_center_line.offset_bottom = 2.0
	board_center_line.color = Color(1.0, 0.88, 0.62, 0.0)
	background.add_child(board_center_line)

	board_conflict_band = ColorRect.new()
	board_conflict_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_conflict_band.anchor_left = 0.08
	board_conflict_band.anchor_right = 0.92
	board_conflict_band.anchor_top = 0.5
	board_conflict_band.anchor_bottom = 0.5
	board_conflict_band.offset_top = -64.0
	board_conflict_band.offset_bottom = 64.0
	board_conflict_band.color = Color(0.16, 0.1, 0.05, 0.12)
	background.add_child(board_conflict_band)

	board_conflict_core = ColorRect.new()
	board_conflict_core.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_conflict_core.anchor_left = 0.18
	board_conflict_core.anchor_right = 0.82
	board_conflict_core.anchor_top = 0.5
	board_conflict_core.anchor_bottom = 0.5
	board_conflict_core.offset_top = -18.0
	board_conflict_core.offset_bottom = 18.0
	board_conflict_core.color = Color(1.0, 0.82, 0.42, 0.08)
	background.add_child(board_conflict_core)

	board_conflict_shadow = ColorRect.new()
	board_conflict_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_conflict_shadow.anchor_left = 0.04
	board_conflict_shadow.anchor_right = 0.96
	board_conflict_shadow.anchor_top = 0.5
	board_conflict_shadow.anchor_bottom = 0.5
	board_conflict_shadow.offset_top = -92.0
	board_conflict_shadow.offset_bottom = 92.0
	board_conflict_shadow.color = Color(0.02, 0.02, 0.03, 0.0)
	background.add_child(board_conflict_shadow)

	board_conflict_flash = ColorRect.new()
	board_conflict_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_conflict_flash.anchor_left = 0.22
	board_conflict_flash.anchor_right = 0.78
	board_conflict_flash.anchor_top = 0.5
	board_conflict_flash.anchor_bottom = 0.5
	board_conflict_flash.offset_top = -36.0
	board_conflict_flash.offset_bottom = 36.0
	board_conflict_flash.color = Color(1.0, 0.88, 0.58, 0.0)
	background.add_child(board_conflict_flash)

	board_motes = CPUParticles2D.new()
	board_motes.top_level = false
	board_motes.position = Vector2(background.size.x * 0.5, background.size.y * 0.5)
	board_motes.amount = 52
	board_motes.lifetime = 8.0
	board_motes.preprocess = 8.0
	board_motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	board_motes.emission_rect_extents = Vector2(700, 340)
	board_motes.direction = Vector2(0.18, -1.0)
	board_motes.spread = 20.0
	board_motes.initial_velocity_min = 8.0
	board_motes.initial_velocity_max = 18.0
	board_motes.gravity = Vector2(-6.0, -10.0)
	board_motes.scale_amount_min = 1.6
	board_motes.scale_amount_max = 3.8
	var mote_gradient = Gradient.new()
	mote_gradient.add_point(0.0, Color(1.0, 0.92, 0.78, 0.0))
	mote_gradient.add_point(0.18, Color(1.0, 0.92, 0.78, 0.5))
	mote_gradient.add_point(0.78, Color(0.76, 0.84, 1.0, 0.34))
	mote_gradient.add_point(1.0, Color(0.7, 0.78, 0.96, 0.0))
	board_motes.color_ramp = mote_gradient
	background.add_child(board_motes)
	board_motes.emitting = true

func _update_battlefield_atmosphere():
	if background:
		background.scale = background.scale.lerp(Vector2.ONE * (1.0 + sin(ui_pulse_time * 0.35) * 0.004), 2.0 * get_process_delta_time())
	if board_glow_top:
		board_glow_top.color.a = 0.07 + (0.5 + 0.5 * sin(ui_pulse_time * 0.9)) * 0.05
	if board_glow_bottom:
		board_glow_bottom.color.a = 0.06 + (0.5 + 0.5 * sin(ui_pulse_time * 1.1 + 1.4)) * 0.05
	if board_center_line:
		board_center_line.color.a = 0.0
	if board_conflict_band:
		board_conflict_band.color.a = 0.1 + (0.5 + 0.5 * sin(ui_pulse_time * 0.8 + 0.6)) * 0.05 + board_conflict_impact_strength * 0.14
	if board_conflict_core:
		board_conflict_core.color.a = 0.06 + (0.5 + 0.5 * sin(ui_pulse_time * 1.6)) * 0.06 + board_conflict_impact_strength * 0.12
	if board_conflict_shadow:
		board_conflict_shadow.color.a = board_conflict_impact_strength * 0.18
	if board_conflict_flash:
		board_conflict_flash.color.a = board_conflict_impact_strength * 0.16
		board_conflict_flash.scale = board_conflict_flash.scale.lerp(Vector2.ONE * (1.0 + board_conflict_impact_strength * 0.22), 10.0 * get_process_delta_time())
	board_conflict_impact_strength = move_toward(board_conflict_impact_strength, 0.0, 3.6 * get_process_delta_time())
	if board_motes:
		board_motes.modulate = Color(1.0, 1.0, 1.0, 0.72 + sin(ui_pulse_time * 0.7) * 0.08)

func _trigger_conflict_clash(world_pos: Vector2, style: String = "melee"):
	var clash_color := Color(1.0, 0.88, 0.58, 0.22)
	var clash_size := Vector2(150, 78)
	var impact_strength := 1.0
	match style:
		"fire":
			clash_color = Color(1.0, 0.58, 0.24, 0.24)
			clash_size = Vector2(170, 88)
			impact_strength = 0.9
		"arcane":
			clash_color = Color(0.82, 0.62, 1.0, 0.24)
			clash_size = Vector2(176, 92)
			impact_strength = 0.92
		"frost":
			clash_color = Color(0.78, 0.94, 1.0, 0.22)
			clash_size = Vector2(168, 86)
			impact_strength = 0.88
		"spell":
			clash_color = Color(0.82, 0.9, 1.0, 0.2)
			clash_size = Vector2(162, 82)
			impact_strength = 0.84
	board_conflict_impact_strength = max(board_conflict_impact_strength, impact_strength)
	var ui = get_node_or_null("../UI")
	if not ui or not background:
		return
	var clash = ColorRect.new()
	clash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clash.custom_minimum_size = clash_size
	clash.color = clash_color
	clash.pivot_offset = clash.custom_minimum_size / 2.0
	var clash_y = background.global_position.y + background.size.y * 0.5
	clash.global_position = Vector2(world_pos.x, clash_y) - clash.pivot_offset
	ui.add_child(clash)
	var tween = get_tree().create_tween()
	tween.tween_property(clash, "scale", Vector2(1.28, 1.12), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(clash, "modulate:a", 0.0, 0.15)
	tween.tween_callback(clash.queue_free)

func _resolve_target_node(target: Node) -> Node:
	var current := target
	while current and not (current is Card) and not current.is_in_group("player_hero") and not current.is_in_group("enemy_hero"):
		current = current.get_parent()
	return current

func _get_target_display_name(target: Node) -> String:
	var resolved = _resolve_target_node(target)
	if resolved == null:
		return "目标"
	if resolved is Card:
		return resolved.card_name
	return resolved.name

func _capitalize_side(side: String) -> String:
	return "玩家" if side == "player" else "敌方"

func _append_history(text: String):
	if text == "":
		return
	history_entries.append(text)
	if history_entries.size() > 12:
		history_entries.pop_front()
	if history_log:
		history_log.clear()
		for entry in history_entries:
			history_log.append_text("%s\n" % entry)

func _register_burn(card_data: Dictionary, side: String):
	var name = str(card_data.get("name", "Unknown"))
	if side == "player":
		player_graveyard.append("%s（被烧毁）" % name)
	else:
		enemy_graveyard.append("%s（被烧毁）" % name)
	update_ui()

func _clear_target_highlights():
	for card in get_board_cards("player"):
		if is_instance_valid(card):
			card.set_target_highlight("")
	for card in get_board_cards("enemy"):
		if is_instance_valid(card):
			card.set_target_highlight("")
	var player_hero = get_tree().get_first_node_in_group("player_hero")
	if player_hero and player_hero.has_method("set_target_highlight"):
		player_hero.set_target_highlight("")
	var enemy_hero = get_tree().get_first_node_in_group("enemy_hero")
	if enemy_hero and enemy_hero.has_method("set_target_highlight"):
		enemy_hero.set_target_highlight("")

func clear_target_highlights():
	_clear_target_highlights()

func _update_target_highlights():
	_clear_target_highlights()
	if not targeting_mode:
		return
	
	if targeting_type == "fireblast":
		for card in get_board_cards("player"):
			if is_instance_valid(card):
				card.set_target_highlight("valid")
		for card in get_board_cards("enemy"):
			if is_instance_valid(card):
				card.set_target_highlight("valid")
		var player_hero = get_tree().get_first_node_in_group("player_hero")
		if player_hero and player_hero.has_method("set_target_highlight"):
			player_hero.set_target_highlight("valid")
		var enemy_hero = get_tree().get_first_node_in_group("enemy_hero")
		if enemy_hero and enemy_hero.has_method("set_target_highlight"):
			enemy_hero.set_target_highlight("valid")
		return
	
	if targeting_type == "spell_card" and targeting_source is Card:
		var spell_card: Card = targeting_source
		if spell_card.target_required:
			for card in get_board_cards("player"):
				if is_instance_valid(card):
					card.set_target_highlight("valid")
			for card in get_board_cards("enemy"):
				if is_instance_valid(card):
					card.set_target_highlight("valid")
			var player_hero = get_tree().get_first_node_in_group("player_hero")
			if player_hero and player_hero.has_method("set_target_highlight"):
				player_hero.set_target_highlight("valid")
			var enemy_hero = get_tree().get_first_node_in_group("enemy_hero")
			if enemy_hero and enemy_hero.has_method("set_target_highlight"):
				enemy_hero.set_target_highlight("valid")

func show_attack_target_highlights(attacker):
	_clear_target_highlights()
	if not attacker:
		return
	
	var attacking_side = "player"
	if "owner_side" in attacker:
		attacking_side = attacker.owner_side
	elif attacker.is_in_group("enemy_hero"):
		attacking_side = "enemy"
	var defending_side = "enemy" if attacking_side == "player" else "player"
	var taunt_targets: Array = []
	for card in get_board_cards(defending_side):
		if is_instance_valid(card) and card.is_taunt:
			taunt_targets.append(card)
	
	for card in get_board_cards(defending_side):
		if not is_instance_valid(card):
			continue
		if taunt_targets.size() > 0:
			card.set_target_highlight("taunt" if card.is_taunt else "invalid")
		else:
			card.set_target_highlight("valid")
	
	var hero = get_tree().get_first_node_in_group("%s_hero" % defending_side)
	if hero and hero.has_method("set_target_highlight"):
		hero.set_target_highlight("invalid" if taunt_targets.size() > 0 else "valid")

func _get_player_hand_size() -> int:
	return player_hand.get_child_count() if is_instance_valid(player_hand) else 0

func _enemy_has_space_for_card(card_data: Dictionary) -> bool:
	if String(card_data.get("type", "minion")) == "spell":
		return true
	return get_board_cards("enemy").size() < MAX_BOARD_SIZE

func _hit_stop(duration: float, time_scale: float):
	if hit_stop_active:
		return
	hit_stop_active = true
	Engine.time_scale = time_scale
	get_tree().create_timer(duration, true, true).timeout.connect(func():
		Engine.time_scale = 1.0
		hit_stop_active = false
	)

func _pulse_aux_panels():
	for panel in [history_panel, graveyard_panel]:
		if not panel:
			continue
		panel.scale = Vector2(1.0, 1.0)
		var tween = get_tree().create_tween()
		tween.tween_property(panel, "scale", Vector2(1.03, 1.03), 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(panel, "scale", Vector2(1.0, 1.0), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _camera_bump(direction: Vector2, intensity: float, duration: float):
	if not main_layout:
		return
	var dir = direction.normalized() if direction.length() > 0.001 else Vector2(1.0, 0.0)
	var main_origin = Vector2.ZERO
	var ui_origin = Vector2.ZERO
	var tween = get_tree().create_tween()
	tween.tween_property(main_layout, "position", main_origin + dir * intensity, duration * 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ui_layer, "offset", ui_origin - dir * intensity * 0.35, duration * 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(main_layout, "position", main_origin, duration * 0.65).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ui_layer, "offset", ui_origin, duration * 0.65).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func camera_bump(direction: Vector2, intensity: float, duration: float):
	_camera_bump(direction, intensity, duration)

func _screen_flash(color: Color, alpha: float, duration: float):
	if not ui_layer:
		return
	var flash = ColorRect.new()
	flash.color = Color(color.r, color.g, color.b, alpha)
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(flash)
	var tween = get_tree().create_tween()
	tween.tween_property(flash, "modulate:a", 0.0, duration)
	tween.tween_callback(flash.queue_free)

func screen_flash(color: Color, alpha: float, duration: float):
	_screen_flash(color, alpha, duration)

func _trigger_feedback_cue(cue_id: String):
	if cue_id == "":
		return
	var stream = _load_optional_sfx(cue_id)
	if not stream:
		return
	var player = AudioStreamPlayer.new()
	player.stream = stream
	player.bus = "Master"
	ui_layer.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func trigger_feedback_cue(cue_id: String):
	_trigger_feedback_cue(cue_id)

func _load_optional_sfx(cue_id: String):
	if sfx_cache.has(cue_id):
		return sfx_cache[cue_id]
	for ext in ["ogg", "wav", "mp3"]:
		var path = "res://assets/sfx/%s.%s" % [cue_id, ext]
		if ResourceLoader.exists(path):
			var stream = load(path)
			sfx_cache[cue_id] = stream
			return stream
	sfx_cache[cue_id] = null
	return null
