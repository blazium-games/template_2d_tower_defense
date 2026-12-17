extends Node

# Scripted demo for the preview video. It is not part of the game.
# Run: blazium --path . res://tools/capture/capture.tscn
# It plays the opener with real key and mouse events, checks the rules,
# prints CHECK lines, and quits. Opening it in the editor does nothing.
# DEMO_NO_CAPTIONS=1 hides the captions and the game HUD for clean stills.

const OPENER := "res://scenes/opener.tscn"
const SLOT_CENTER := Vector2(104, 212)

var opener: Node
var top_line: Label
var state_line: Label
var passed := 0
var failed := 0
var clean := OS.get_environment("DEMO_NO_CAPTIONS") == "1"

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_captions()
	_play.call_deferred()

func _process(_delta: float) -> void:
	var rules = _rules()
	if rules == null:
		var shown := get_tree().current_scene
		state_line.text = "scene: %s" % (shown.name if shown != null else "loading")
		return
	state_line.text = "purse %d   cost %d   placed %s   leaked %s   paused %s" % [
		rules.purse, rules.COST, rules.placed, rules.leaked, get_tree().paused
	]

func _play() -> void:
	_open_fresh()
	await _wait(1.2)
	_say("One lane, one pad. Purse 10, a defender costs 4.")
	await _wait(1.5)

	_say("Left click the pad: place (purse 10 -> 6)")
	_click_slot()
	await _wait(1.0)
	_check("click places", _rules().placed and _rules().purse == 6)

	_say("F on a placed pad sells for half (6 -> 8)")
	_tap(KEY_F)
	await _wait(1.0)
	_check("F sells", not _rules().placed and _rules().purse == 8)

	_say("Place and sell until the purse runs low")
	for i in 6:
		_tap(KEY_F)
		await _wait(0.45)
	_check("cycled to purse 2", not _rules().placed and _rules().purse == 2)

	_say("Purse 2 < cost 4: the place is rejected (pad turns red)")
	_tap(KEY_F)
	await _wait(1.6)
	_check("broke rejected", not _rules().placed and _rules().purse == 2
		and opener.defender_slot.color.r > 0.6)

	_say("Space marches the wave. No defender: it leaks and breaks the tower")
	_tap(KEY_SPACE)
	await _wait(2.8)
	_check("unguarded wave leaks", _rules().leaked and get_tree().current_scene == opener
		and opener.lane_end.color.r > 0.6)

	_say("Restart. Escape pauses: input is ignored while paused")
	_open_fresh()
	await _wait(0.8)
	_tap(KEY_ESCAPE)
	await _wait(0.5)
	_tap(KEY_F)
	await _wait(0.8)
	_check("pause blocks primary", get_tree().paused and not _rules().placed)
	_tap(KEY_ESCAPE)
	await _wait(0.6)
	_check("escape resumes", not get_tree().paused)

	_say("Place a defender with F, then Space to march")
	_tap(KEY_F)
	await _wait(1.0)
	_check("placed after resume", _rules().placed)
	_tap(KEY_SPACE)
	await _wait(0.6)
	_say("The defender holds the wave: on to scenes/bend.tscn")
	await _wait(2.2)
	_check("advanced to bend", get_tree().current_scene.name == "Follow")
	await _wait(1.0)
	print("DEMO RESULT pass=%d fail=%d" % [passed, failed])
	get_tree().quit()

func _open_fresh() -> void:
	if opener != null and is_instance_valid(opener):
		opener.queue_free()
	opener = load(OPENER).instantiate()
	get_tree().root.add_child(opener)
	# The opener becomes the current scene so its own change_scene_to_file
	# replaces it and leaves this driver running.
	get_tree().current_scene = opener
	opener.get_node("Hud").visible = not clean

func _rules():
	if opener == null or not is_instance_valid(opener) or not opener.is_inside_tree():
		return null
	return opener.rules

func _tap(code: Key) -> void:
	for down in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = code
		ev.keycode = code
		ev.pressed = down
		Input.parse_input_event(ev)

func _click_slot() -> void:
	var at: Vector2 = opener.get_viewport().get_canvas_transform() * SLOT_CENTER
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.position = at
		ev.global_position = at
		ev.pressed = down
		Input.parse_input_event(ev)

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true).timeout

func _say(text: String) -> void:
	top_line.text = text
	print("STEP ", text)

func _check(label: String, ok: bool) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
	print("CHECK %s %s" % [label, "ok" if ok else "FAIL"])

func _build_captions() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	layer.visible = not clean
	add_child(layer)
	var font: Font = load("res://assets/font_m5x7/m5x7.ttf")
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.position = Vector2(24, 16)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.137, 0.11, 0.216, 0.85)
	style.border_width_left = 6
	style.border_color = Color(0.678, 0.255, 0.871)
	style.content_margin_left = 18
	style.content_margin_right = 14
	style.content_margin_top = 4
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)
	top_line = Label.new()
	top_line.add_theme_font_override("font", font)
	top_line.add_theme_font_size_override("font_size", 32)
	top_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(top_line)
	state_line = Label.new()
	state_line.add_theme_font_override("font", font)
	state_line.add_theme_font_size_override("font_size", 16)
	state_line.modulate = Color(0.8, 0.75, 0.9)
	state_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(state_line)
