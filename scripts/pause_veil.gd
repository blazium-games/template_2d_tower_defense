extends Control

# Shows the pause veil while BootGuard has the tree paused.
# It runs even while paused so it can show itself.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

func _process(_delta: float) -> void:
	visible = get_tree().paused
