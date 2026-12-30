extends StaticBody3D
## Reusable interactable object for the unlock button and locked exit door.

signal interacted(interactable: Node)

@export var prompt_text: String = "[E] Interact"
@export var interact_id: String = "generic"
@export var is_enabled: bool = true


func get_prompt() -> String:
	return prompt_text if is_enabled else ""


func interact() -> void:
	if not is_enabled:
		return
	interacted.emit(self)
