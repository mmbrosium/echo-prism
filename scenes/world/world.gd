extends Node2D
## Cena principal: a arena com o player e os inimigos.


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
