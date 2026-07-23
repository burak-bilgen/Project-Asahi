class_name Interactable
extends Area2D

## Shared interaction pattern: show a prompt when the player is near, fire on
## the interact action. Leaf classes override can_interact() and interact();
## the owner of a leaf decides what the interaction means.
@export var prompt_text := "[E] Interact"
var _player_nearby := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_update_prompt()

func can_interact() -> bool:
	return true

func interact() -> void:
	pass

func _on_body_entered(body: Node2D) -> void:
	if body is PlayerController:
		_player_nearby = true
		_update_prompt()

func _on_body_exited(body: Node2D) -> void:
	if body is PlayerController:
		_player_nearby = false
		_update_prompt()

func _update_prompt() -> void:
	var prompt := get_node_or_null("Prompt") as Label
	if prompt == null:
		return
	prompt.text = prompt_text
	prompt.visible = _player_nearby and can_interact()

func _unhandled_input(event: InputEvent) -> void:
	if _player_nearby and can_interact() and event.is_action_pressed("interact"):
		interact()
		get_viewport().set_input_as_handled()
