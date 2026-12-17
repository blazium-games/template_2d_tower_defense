extends Node2D

const Rules = preload("res://scripts/rules.gd")
var rules = Rules.new()

const ART := "res://assets/pixelboy_ninja_adventure/"
const ACCENT := Color(0.678, 0.255, 0.871)
const GOLD := Color(1.0, 0.85, 0.3)
const BAD := Color(1.0, 0.45, 0.45)
const PAD_IDLE := Color(0.2, 0.25, 0.2, 0.45)
const PAD_PLACED := Color(0.2, 0.7, 0.3, 0.55)
const PAD_BROKE := Color(0.7, 0.2, 0.2, 0.6)
const PAD_SOLD := Color(0.4, 0.4, 0.45, 0.5)
const LANE_END_LEAKED := Color(0.8, 0.2, 0.2, 0.6)
# Sprite sheet frames: columns are facing (down, up, left, right).
const FACE_LEFT_IDLE := 2
const FACE_LEFT_STRIKE := 18
const WALK_RIGHT_COL := 3
# The wave walks in from the grass left of the lane, toward the pad.
const WAVE_START_X := -30.0
const WAVE_Y := 206.0
const WAVE_SPEED := 240.0
const STOP_AT_PAD := 62.0
const STOP_AT_END := 468.0

const SOUNDS := {
	"place": preload("res://assets/obsydianx_interface_sfx/confirm_style_1_001.ogg"),
	"broke": preload("res://assets/obsydianx_interface_sfx/error_style_1_001.ogg"),
	"sell": preload("res://assets/pixelboy_ninja_adventure/coin.wav"),
	"march": preload("res://assets/pixelboy_ninja_adventure/whoosh.wav"),
	"hit": preload("res://assets/pixelboy_ninja_adventure/hit.wav"),
	"leak": preload("res://assets/pixelboy_ninja_adventure/explosion.wav"),
	"held": preload("res://assets/pixelboy_ninja_adventure/success.wav"),
}
# Quiet by default; BootGuard.loudness scales the master bus on top of this.
const SOUND_DB := {"place": -14.0, "broke": -12.0, "sell": -12.0, "march": -16.0, "hit": -14.0, "leak": -14.0, "held": -12.0}

@onready var defender_slot: ColorRect = $DefenderSlot
@onready var lane_end: ColorRect = $LaneEnd
@onready var defender: Sprite2D = $Defender
@onready var tower: Sprite2D = $Tower
@onready var wave: Node2D = $Wave
@onready var lens: Camera2D = $SheetLens

var marching := false
var _players: Dictionary = {}
var _note_tween: Tween = null
var _shown_purse := -1

func _ready() -> void:
	lens.make_current()
	_load_sounds()
	_sync_hud()

func _process(_delta: float) -> void:
	# The defender, purse and wave line follow the rules every frame, so a rule
	# called from the game MCP also shows up on screen.
	defender.visible = rules.placed
	$DefenderShadow.visible = rules.placed
	defender.offset.y = -1.0 + sin(Time.get_ticks_msec() * 0.005)
	_walk_frames()
	_sync_hud()

func _unhandled_input(event: InputEvent) -> void:
	if marching:
		return
	if event.is_action_pressed("primary"):
		if rules.placed:
			if rules.sell(true) == "sold":
				_on_sold()
		else:
			var outcome := rules.try_place(true)
			if outcome == "placed":
				_on_placed()
			elif outcome == "broke":
				_on_broke()
	if event.is_action_pressed("leap"):
		var was_leaked: bool = rules.leaked
		rules.march()
		if was_leaked:
			_note("The lane already leaked. Restart the scene to try again", BAD)
		elif rules.leaked:
			_march_leak()
		elif rules.may_bend():
			_march_held()

func _go(next_path: String) -> void:
	get_tree().change_scene_to_file(next_path)

func _on_placed() -> void:
	defender_slot.color = PAD_PLACED
	defender.visible = true
	defender.frame = FACE_LEFT_IDLE
	defender.scale = Vector2(0.4, 0.4)
	create_tween().tween_property(defender, "scale", Vector2(2, 2), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_play("place")
	_float_text("-%d" % rules.COST, defender_slot.get_rect().get_center() + Vector2(0, -30), GOLD)
	_note("Defender placed on the pad", Color(0.6, 1.0, 0.6))

func _on_sold() -> void:
	defender_slot.color = PAD_SOLD
	_play("sell")
	_float_text("+%d" % int(rules.COST / 2), defender_slot.get_rect().get_center() + Vector2(0, -30), GOLD)
	_poof(defender.position)
	_note("Sold for half the cost", GOLD)

func _on_broke() -> void:
	defender_slot.color = PAD_BROKE
	_play("broke")
	_shake(3.0)
	var pad_home: Vector2 = defender_slot.position
	var tween := create_tween()
	for push in [4.0, -4.0, 2.0, 0.0]:
		tween.tween_property(defender_slot, "position:x", pad_home.x + push, 0.04)
	_note("Purse %d is below the cost %d: place rejected" % [rules.purse, rules.COST], BAD)

# No defender: the wave walks the whole lane and breaks the tower.
func _march_leak() -> void:
	marching = true
	_play("march")
	_note("The wave marches. Nobody guards the pad", BAD)
	var lead: Tween = _send_walker(0, STOP_AT_END)
	for i in range(1, 3):
		_send_walker(i, STOP_AT_END)
	lead.tween_callback(_on_leaked)

func _on_leaked() -> void:
	lane_end.color = LANE_END_LEAKED
	tower.texture = load(ART + "tower_broken.png")
	_play("leak")
	_shake(6.0)
	_burst(tower.position, "explosion.png", 9, 0.7, 1.5)
	_sync_hud()
	_note("Leaked! The lane end is lost until you restart the scene", BAD)
	for walker in wave.get_children():
		_poof(walker.position)
		walker.queue_free()
	marching = false

# A defender on the pad: each walker is cut down as it reaches the pad.
func _march_held() -> void:
	marching = true
	_play("march")
	_note("The wave marches into the defender", Color.WHITE)
	for i in 3:
		var tween := _send_walker(i, STOP_AT_PAD)
		tween.tween_callback(_strike.bind(wave.get_child(i)))
	var finish := create_tween()
	finish.tween_interval(_travel_time(STOP_AT_PAD) + 2 * 0.22 + 0.25)
	finish.tween_callback(_on_held)

func _on_held() -> void:
	_play("held")
	_note("The lane holds. On to the bend", Color(0.6, 1.0, 0.6))
	var fade: ColorRect = $Hud/Fade
	var tween := create_tween()
	tween.tween_interval(0.35)
	tween.tween_property(fade, "color:a", 1.0, 0.3)
	tween.tween_callback(_go.bind("res://scenes/bend.tscn"))

func _strike(walker: Node2D) -> void:
	defender.frame = FACE_LEFT_STRIKE
	var back := create_tween()
	back.tween_interval(0.12)
	back.tween_callback(func(): defender.frame = FACE_LEFT_IDLE)
	_play("hit")
	_shake(2.0)
	if is_instance_valid(walker):
		_burst(walker.position, "cut.png", 4, 0.2)
		_poof(walker.position)
		walker.queue_free()

# Spawns one walker and tweens it along the lane. Walkers start a little apart.
func _send_walker(index: int, stop_x: float) -> Tween:
	var walker := Sprite2D.new()
	walker.name = "Walker%d" % index
	walker.texture = load(ART + ("skull.png" if index == 1 else "slime.png"))
	walker.hframes = 4
	walker.vframes = 4
	walker.frame = WALK_RIGHT_COL
	walker.scale = Vector2(1.5, 1.5)
	walker.position = Vector2(WAVE_START_X - index * 26.0, WAVE_Y + (index % 2) * 8.0)
	wave.add_child(walker)
	var tween := create_tween()
	tween.tween_interval(index * 0.22)
	tween.tween_property(walker, "position:x", stop_x, _travel_time(stop_x))
	return tween

func _travel_time(stop_x: float) -> float:
	return (stop_x - WAVE_START_X) / WAVE_SPEED

func _walk_frames() -> void:
	var step: int = int(Time.get_ticks_msec() / 120) % 4
	for walker in wave.get_children():
		walker.frame = step * 4 + WALK_RIGHT_COL

func _sync_hud() -> void:
	var purse: Label = $Hud/Panel/Purse
	purse.text = "Purse %d" % rules.purse
	if _shown_purse != rules.purse:
		if _shown_purse >= 0:
			purse.scale = Vector2(1.25, 1.25)
			create_tween().tween_property(purse, "scale", Vector2.ONE, 0.2)
		_shown_purse = rules.purse
	var state: Label = $Hud/Panel/WaveState
	if marching:
		state.text = "Wave: marching"
		state.modulate = Color.WHITE
	elif rules.leaked:
		state.text = "Wave: leaked"
		state.modulate = BAD
	elif rules.placed:
		state.text = "Wave: pad guarded"
		state.modulate = Color(0.6, 1.0, 0.6)
	else:
		state.text = "Wave: pad empty"
		state.modulate = Color(0.85, 0.8, 0.95)

# Plays a sprite sheet once by tweening its frame, then frees it.
func _burst(at: Vector2, sheet: String, frames: int, seconds: float, size: float = 1.0) -> void:
	var fx := Sprite2D.new()
	fx.texture = load(ART + sheet)
	fx.hframes = frames
	fx.position = at
	fx.scale = Vector2(size, size)
	fx.z_index = 5
	add_child(fx)
	var tween := fx.create_tween()
	tween.tween_property(fx, "frame", frames - 1, seconds)
	tween.tween_callback(fx.queue_free)

func _poof(at: Vector2) -> void:
	_burst(at, "smoke.png", 6, 0.35)

func _float_text(text: String, at: Vector2, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", preload("res://assets/font_m5x7/m5x7.ttf"))
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_outline_color", Color(0.137, 0.11, 0.216))
	label.add_theme_constant_override("outline_size", 4)
	label.modulate = color
	label.position = at - Vector2(8, 8)
	label.z_index = 6
	add_child(label)
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", at.y - 24, 0.6).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.6).set_delay(0.25)
	tween.tween_callback(label.queue_free)

func _shake(strength: float) -> void:
	var tween := create_tween()
	for i in 4:
		var push := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength
		tween.tween_property(lens, "offset", push, 0.03)
	tween.tween_property(lens, "offset", Vector2.ZERO, 0.04)

func _note(text: String, color: Color) -> void:
	var label: Label = $Hud/Note
	label.text = text
	label.modulate = color
	if _note_tween != null:
		_note_tween.kill()
	_note_tween = create_tween()
	_note_tween.tween_interval(1.8)
	_note_tween.tween_property(label, "modulate:a", 0.0, 0.4)

func _load_sounds() -> void:
	for key in SOUNDS:
		var player := AudioStreamPlayer.new()
		player.stream = SOUNDS[key]
		player.volume_db = SOUND_DB[key]
		add_child(player)
		_players[key] = player

func _play(key: String) -> void:
	if _players.has(key):
		_players[key].play()
