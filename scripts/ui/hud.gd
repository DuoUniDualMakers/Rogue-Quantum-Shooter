class_name Hud
extends CanvasLayer

var _powerup_overlay: ColorRect
var _powerup_cards: HBoxContainer
var _pending_powerup_player: Node
var _pending_powerup_choices: int = 0

const URGENT_TIME := 15.0
const STATE_STYLE := {
	QuantumState.State.ALIVE: ["|1>", "ALIVE", Color(0.45, 1.0, 0.6, 1.0)],
	QuantumState.State.MINUS: ["|->", "SAFE", Color(0.5, 0.85, 1.0, 1.0)],
	QuantumState.State.PLUS: ["|+>", "DOOMED", Color(1.0, 0.45, 0.4, 1.0)],
	QuantumState.State.DEAD: ["|0>", "DEAD", Color(0.6, 0.6, 0.6, 1.0)],
}

@onready var _state_panel: Panel = $StateWidget
@onready var _state_symbol: Label = $StateWidget/StateSymbol
@onready var _state_name: Label = $StateWidget/StateName
@onready var _game_over_label: Label = $GameOverLabel
@onready var x_gate_label: Label = $XGateLabel
@onready var entanglement_result_label: Label = $EntanglementResult
@onready var _timer_chip: Panel = $TimerChip
@onready var _timer_value: Label = $TimerChip/TimerValue
@onready var _xp_bar: ProgressBar = $XpBar
@onready var _xp_level_chip: Panel = $XpLevelChip
@onready var _xp_level_label: Label = $XpLevelChip/XpLevelLabel
@onready var _weapon_icon: TextureRect = $InventoryWeapons/WeaponsGrid/WeaponSlot1/PistolIcon
@onready var _weapons_grid: GridContainer = $InventoryWeapons/WeaponsGrid
@onready var _level_up_label: Label = $LevelUpLabel
@onready var _level_up_burst: GPUParticles2D = $LevelUpBurst
var _level_index_label: Label
@onready var _tutorial_prompt: Label = $TutorialPanel/TutorialPrompt
@onready var _tutorial_panel: Panel = $TutorialPanel
@onready var escape_label: Label = $EscapeLabel
@onready var glitch_timer: Timer = $EscapeTimer
@onready var _luck_label: Label = $LuckWidget/LuckLabel
@onready var _luck_bar: ProgressBar = $LuckWidget/LuckBar
@onready var _luck_widget: Control = $LuckWidget
@onready var _luck_glow: TextureRect = $LuckWidget/LuckGlow
@onready var _luck_particles: GPUParticles2D = $LuckWidget/LuckParticles
@onready var _flip_panel: Panel = $LuckFlipPanel
@onready var _flip_symbols: Control = $LuckFlipPanel/FlipSymbols
@onready var _flip_burst: GPUParticles2D = $LuckFlipPanel/FlipBurst

const FLIP_FONT := preload("res://assets/fonts/PressStart2P-Regular.ttf")
const FLIP_TOKENS := [
	["|+>", Color(1.0, 0.45, 0.4, 1.0), 110.0],
	["Z", Color(1.0, 0.9, 0.4, 1.0), 60.0],
	["->", Color(0.9, 0.9, 0.9, 1.0), 90.0],
	["|->", Color(0.45, 1.0, 0.6, 1.0), 110.0],
]
const FLIP_GAP := 24.0
var entanglement_timer: Timer
var luck_flip_timer: Timer
var _current_state: QuantumState.State = QuantumState.State.ALIVE

# Store the original position so the glitch can jump back to it
var original_label_pos: Vector2


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	entanglement_timer = Timer.new()
	entanglement_timer.one_shot = true
	entanglement_timer.wait_time = 1.5
	entanglement_timer.timeout.connect(_on_entanglement_timer_timeout)
	add_child(entanglement_timer)
	luck_flip_timer = Timer.new()
	luck_flip_timer.one_shot = true
	luck_flip_timer.wait_time = 1.5
	luck_flip_timer.timeout.connect(_on_luck_flip_timer_timeout)
	add_child(luck_flip_timer)
	# Save the starting position
	original_label_pos = escape_label.position
	# Connect the timer
	glitch_timer.timeout.connect(_on_glitch_timer_timeout)
	_state_panel.pivot_offset = Vector2(120, 44)
	_state_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.45, 1.0, 0.6, 1.0), 0.22))
	_timer_chip.add_theme_stylebox_override("panel", _make_panel_style(Color(0.35, 1.0, 0.62, 1.0), 0.22))
	_xp_level_chip.add_theme_stylebox_override("panel", _make_panel_style(Color(0.35, 0.85, 1.0, 1.0), 0.22))
	_luck_widget.visible = false
	_weapon_icon.texture = Weapons.equipped.texture
	for weapon in Weapons.owned:
		if weapon != Weapons.equipped:
			add_weapon_icon(weapon.texture)
	_tutorial_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.35, 1.0, 0.62, 1.0), 0.22))
	_tutorial_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.35, 1.0, 0.62, 1.0), 0.22))

	_level_index_label = Label.new()
	_level_index_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_level_index_label.add_theme_font_override("font", FLIP_FONT)
	_level_index_label.add_theme_font_size_override("font_size", 18)
	_level_index_label.add_theme_color_override("font_color", Color(0.35, 1.0, 0.62, 1.0))
	_level_index_label.add_theme_color_override("font_outline_color", Color(0.04, 0.08, 0.07, 1.0))
	_level_index_label.add_theme_constant_override("outline_size", 8)
	_level_index_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_level_index_label.offset_left = -240
	_level_index_label.offset_right = -8
	_level_index_label.offset_top = 105
	_level_index_label.offset_bottom = 44
	add_child(_level_index_label)


func _process(_delta: float) -> void:
	var in_superposition := _current_state == QuantumState.State.PLUS \
		or _current_state == QuantumState.State.MINUS
	if in_superposition:
		_state_symbol.modulate.a = 0.8 + 0.2 * (sin(Time.get_ticks_msec() * 0.008) * 0.5 + 0.5)
	else:
		_state_symbol.modulate.a = 1.0

func _on_entanglement_timer_timeout() -> void:
	entanglement_result_label.visible = false

func update_luck(angle: float) -> void:
	var ratio := angle / PI
	_luck_bar.value = ratio * 100.0
	_luck_label.text = "LUCK %.2f / %.2f" % [angle, PI]
	var pulse := 0.0
	if ratio > 0.7:
		pulse = (sin(Time.get_ticks_msec() * 0.012) * 0.5 + 0.5) * ((ratio - 0.7) / 0.3)
		_luck_widget.scale = Vector2.ONE * (1.0 + 0.07 * pulse)
	_luck_glow.modulate.a = 0.15 + 0.3 * ratio + 0.25 * pulse
	_luck_particles.modulate.a = 0.3 + 0.6 * ratio

func show_luck_flip() -> void:
	for child in _flip_symbols.get_children():
		child.queue_free()
	_flip_panel.visible = true
	_flip_panel.modulate.a = 1.0
	_flip_burst.restart()
	var slot_x := 0.0
	for i in FLIP_TOKENS.size():
		var token: String = FLIP_TOKENS[i][0]
		var color: Color = FLIP_TOKENS[i][1]
		var slot_w: float = FLIP_TOKENS[i][2]
		var target := Vector2(slot_x, 0.0)
		var label := Label.new()
		label.text = token
		label.size = Vector2(slot_w, 52.0)
		label.pivot_offset = Vector2(slot_w / 2.0, 26.0)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_override("font", FLIP_FONT)
		label.add_theme_font_size_override("font_size", 30)
		label.add_theme_color_override("font_color", color)
		label.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.0, 1.0))
		label.add_theme_constant_override("outline_size", 8)
		_flip_symbols.add_child(label)
		label.position = target + Vector2(randf_range(-30.0, 30.0), 120.0)
		label.rotation = randf_range(-0.5, 0.5)
		label.scale = Vector2.ZERO
		var tween := create_tween()
		tween.tween_interval(i * 0.07)
		tween.tween_property(label, "position", target, 0.3) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(label, "scale", Vector2.ONE, 0.3) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(label, "rotation", 0.0, 0.3)
		slot_x += slot_w + FLIP_GAP
	luck_flip_timer.start()

func _on_luck_flip_timer_timeout() -> void:
	var tween := create_tween()
	tween.tween_property(_flip_panel, "modulate:a", 0.0, 0.3)
	tween.tween_callback(_flip_panel.hide)

func show_state(state: QuantumState.State) -> void:
	_current_state = state
	var style_data: Array = STATE_STYLE.get(state, STATE_STYLE[QuantumState.State.DEAD])
	_state_symbol.text = style_data[0]
	_state_name.text = style_data[1]
	var color: Color = style_data[2]
	_state_symbol.add_theme_color_override("font_color", color)
	_state_panel.add_theme_stylebox_override("panel", _make_panel_style(color, 0.35))
	var was_visible := _luck_widget.visible
	_luck_widget.visible = state == QuantumState.State.PLUS
	if _luck_widget.visible and not was_visible:
		var luck_tween := create_tween()
		_luck_widget.scale = Vector2(0.85, 0.85)
		luck_tween.tween_property(_luck_widget, "scale", Vector2.ONE, 0.25) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var tween := create_tween()
	_state_panel.scale = Vector2(1.08, 1.08)
	tween.tween_property(_state_panel, "scale", Vector2.ONE, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func update_x_gate_charges(amount: int) -> void:
	x_gate_label.text = "X Gate: " + str(amount)

func show_game_over() -> void:
	_game_over_label.visible = true
	_game_over_label.text = "GAME OVER\nPress R to restart"

func update_xp(xp: float, xp_needed: float, level: int) -> void:
	_xp_bar.value = xp / xp_needed * 100.0
	_xp_level_label.text = "LV %d" % level

func add_weapon_icon(texture: Texture2D) -> void:
	for slot in _weapons_grid.get_children():
		if slot.get_child_count() == 0:
			var icon := TextureRect.new()
			icon.texture = texture
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			icon.offset_left = 3.0
			icon.offset_top = 3.0
			icon.offset_right = 39.0
			icon.offset_bottom = 39.0
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			slot.add_child(icon)
			return

func show_level_up() -> void:
	_flash_center_label("LEVEL UP!")

func show_tutorial_complete() -> void:
	_flash_center_label("TUTORIAL COMPLETE!")

func show_level_complete() -> void:
	_flash_center_label("LEVEL COMPLETE!")

func set_tutorial_prompt(text: String) -> void:
	_tutorial_prompt.text = text
	_tutorial_panel.visible = text != ""

func hide_timer() -> void:
	_timer_chip.visible = false

func hide_inventory() -> void:
	_weapons_grid.get_parent().visible = false
	var items_grid := get_node("InventoryItems") as Control
	if items_grid:
		items_grid.visible = false

func _flash_center_label(text: String) -> void:
	_level_up_label.text = text
	_level_up_label.visible = true
	_level_up_label.modulate.a = 1.0
	_level_up_label.scale = Vector2(1.6, 1.6)
	_level_up_burst.restart()
	var tween := create_tween()
	tween.tween_property(_level_up_label, "scale", Vector2.ONE, 0.35) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.9)
	tween.tween_property(_level_up_label, "modulate:a", 0.0, 0.35)
	tween.tween_callback(_level_up_label.hide)

func _make_panel_style(color: Color, glow_alpha: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.08, 0.07, 0.92)
	style.border_color = color
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.shadow_size = 14
	style.shadow_color = Color(color, glow_alpha)
	return style

func hide_game_over() -> void:
	_game_over_label.visible = false
	
func show_entanglement_result(message: String) -> void:
	entanglement_result_label.text = message
	entanglement_result_label.visible = true
	entanglement_timer.start()
	
func update_timer_display(time_left: float) -> void:
	var total := ceili(maxf(time_left, 0.0))
	_timer_value.text = "%d:%02d" % [floori(total / 60.0), total % 60]
	var urgent := time_left < URGENT_TIME
	_timer_value.add_theme_color_override(
		"font_color",
		Color(1.0, 0.4, 0.4, 1.0) if urgent else Color(0.85, 1.0, 0.9, 1.0)
	)
	if urgent:
		var pulse := 1.0 + 0.05 * (sin(Time.get_ticks_msec() * 0.012) * 0.5 + 0.5)
		_timer_chip.scale = Vector2.ONE * pulse
	else:
		_timer_chip.scale = Vector2.ONE
		
func show_escape_label() -> void:
	escape_label.visible = true
	glitch_timer.start() # Start the 1-second glitch loop

# --- The Glitch Effect ---
func _on_glitch_timer_timeout() -> void:
	if not escape_label.visible:
		return
		
	# Create a quick tween for a "stutter" effect
	var tween = create_tween()
	
	# Flicker the color and jitter the position rapidly (3 times)
	for i in range(3):
		tween.tween_property(escape_label, "modulate", Color(1, 0, 0, 0.5), 0.05) # Red transparent
		tween.tween_property(escape_label, "position", original_label_pos + Vector2(randf_range(-5, 5), randf_range(-5, 5)), 0.05)
		
		tween.tween_property(escape_label, "modulate", Color(0, 1, 1, 1), 0.05) # Cyan
		tween.tween_property(escape_label, "position", original_label_pos + Vector2(randf_range(-5, 5), randf_range(-5, 5)), 0.05)
		
		tween.tween_property(escape_label, "modulate", Color(1, 1, 1, 1), 0.05) # Back to normal
		tween.tween_property(escape_label, "position", original_label_pos, 0.05)
		


func show_hadamard_apply() -> void:
	_level_up_label.visible = true
	_level_up_label.modulate.a = 1.0
	_level_up_label.scale = Vector2(0.5, 0.5)
	_level_up_label.text = "HADAMARD GATE"
	_level_up_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4, 1.0))
	_level_up_burst.restart()
	var tween := create_tween()
	tween.tween_property(_level_up_label, "scale", Vector2.ONE, 0.35) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func show_hadamard_result(before: QuantumState.State, after: QuantumState.State) -> void:
	var before_sym: String = STATE_STYLE.get(before, STATE_STYLE[QuantumState.State.DEAD])[0]
	var after_sym: String = STATE_STYLE.get(after, STATE_STYLE[QuantumState.State.DEAD])[0]
	var is_dead := after == QuantumState.State.DEAD

	_level_up_burst.restart()
	_level_up_label.visible = true
	_level_up_label.modulate.a = 1.0
	_level_up_label.scale = Vector2(1.8, 1.8)

	if is_dead:
		_level_up_label.text = "QUANTUM COLLAPSE!\n%s  ->  %s" % [before_sym, after_sym]
		_level_up_label.add_theme_color_override("font_color", Color(1.0, 0.15, 0.15, 1.0))
	else:
		_level_up_label.text = "COLLAPSE AVERTED!\n%s  ->  %s" % [before_sym, after_sym]
		_level_up_label.add_theme_color_override("font_color", Color(0.45, 1.0, 0.6, 1.0))

	var tween := create_tween()
	tween.tween_property(_level_up_label, "scale", Vector2.ONE, 0.4) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	if is_dead:
		var flash := create_tween().set_loops(4)
		flash.tween_property(_level_up_label, "modulate:a", 0.35, 0.08)
		flash.tween_property(_level_up_label, "modulate:a", 1.0, 0.08)
	else:
		tween.tween_interval(1.0)
		tween.tween_property(_level_up_label, "modulate:a", 0.0, 0.35)
		tween.tween_callback(_level_up_label.hide)


func hide_escape_label() -> void:
	escape_label.visible = false
	glitch_timer.stop()
	escape_label.modulate = Color(1, 1, 1, 1)
	escape_label.position = original_label_pos

func show_level_index(index: int) -> void:
	_level_index_label.text = "LEVEL %d" % (index + 1)


# --- Roguelike level-up cards ---

func queue_powerup_choice(player: Node) -> void:
	_pending_powerup_player = player
	_pending_powerup_choices += 1
	if _powerup_overlay == null or not _powerup_overlay.visible:
		_show_powerup_cards()


func _show_powerup_cards() -> void:
	if _pending_powerup_choices <= 0 or _pending_powerup_player == null:
		return

	if _powerup_overlay == null:
		_create_powerup_overlay()

	for child in _powerup_cards.get_children():
		child.queue_free()

	var cards: Array = PowerUps.roll(3)
	if cards.is_empty():
		_finish_powerup_choice()
		return

	for card in cards:
		var button := Button.new()
		button.custom_minimum_size = Vector2(220.0, 250.0)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		button.text = "%s\n\n%s\n\n%s" % [
			str(card.get("tag", "UPGRADE")),
			str(card.get("title", "UNKNOWN")),
			str(card.get("desc", ""))
		]
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.add_theme_font_override("font", FLIP_FONT)
		button.add_theme_font_size_override("font_size", 13)
		button.add_theme_color_override("font_color", Color(0.94, 0.97, 0.92, 1.0))
		button.add_theme_color_override("font_hover_color", Color.WHITE)
		button.add_theme_color_override("font_pressed_color", Color.WHITE)
		button.add_theme_color_override("font_focus_color", Color.WHITE)

		var card_color: Color = card.get("color", Color.WHITE)
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color(0.035, 0.065, 0.06, 0.98)
		normal.border_color = card_color
		normal.set_border_width_all(3)
		normal.set_corner_radius_all(12)
		normal.shadow_size = 14
		normal.shadow_color = Color(card_color, 0.35)
		var hover := normal.duplicate() as StyleBoxFlat
		hover.bg_color = Color(0.08, 0.13, 0.11, 1.0)
		hover.shadow_size = 22
		var pressed := normal.duplicate() as StyleBoxFlat
		pressed.bg_color = Color(0.12, 0.18, 0.15, 1.0)
		button.add_theme_stylebox_override("normal", normal)
		button.add_theme_stylebox_override("hover", hover)
		button.add_theme_stylebox_override("pressed", pressed)
		button.add_theme_stylebox_override("focus", normal)
		button.pressed.connect(_on_powerup_selected.bind(str(card.id)))
		_powerup_cards.add_child(button)

	_powerup_overlay.visible = true
	get_tree().paused = true


func _create_powerup_overlay() -> void:
	_powerup_overlay = ColorRect.new()
	_powerup_overlay.name = "PowerUpOverlay"
	_powerup_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_powerup_overlay.color = Color(0.005, 0.015, 0.02, 0.88)
	_powerup_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_powerup_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_powerup_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_powerup_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(760.0, 340.0)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.025, 0.055, 0.05, 0.98)
	panel_style.border_color = Color(0.35, 1.0, 0.62, 0.8)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(16)
	panel_style.shadow_size = 24
	panel_style.shadow_color = Color(0.2, 1.0, 0.55, 0.2)
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	panel.add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 20)
	margin.add_child(layout)

	var heading := Label.new()
	heading.text = "LEVEL UP  //  CHOOSE ONE"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_override("font", FLIP_FONT)
	heading.add_theme_font_size_override("font_size", 18)
	heading.add_theme_color_override("font_color", Color(0.35, 1.0, 0.62, 1.0))
	layout.add_child(heading)

	_powerup_cards = HBoxContainer.new()
	_powerup_cards.add_theme_constant_override("separation", 14)
	_powerup_cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(_powerup_cards)


func _on_powerup_selected(id: String) -> void:
	if _pending_powerup_player == null:
		return

	PowerUps.take(id, _pending_powerup_player)
	_pending_powerup_choices -= 1
	_powerup_overlay.visible = false

	if _pending_powerup_choices > 0:
		_show_powerup_cards()
	else:
		_pending_powerup_player = null
		get_tree().paused = false


func _finish_powerup_choice() -> void:
	_pending_powerup_choices = maxi(0, _pending_powerup_choices - 1)
	_powerup_overlay.visible = false
	if _pending_powerup_choices > 0:
		_show_powerup_cards()
	else:
		_pending_powerup_player = null
		get_tree().paused = false
