class_name DamageNumber
extends Label
## Numerozinho de dano que sobe e some.

static func spawn(parent: Node, at: Vector2, amount: int) -> void:
	var label := DamageNumber.new()
	label.text = str(amount)
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_constant_override("outline_size", 3)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.z_index = 10
	parent.add_child(label)
	# Espalha um pouco pra números seguidos não ficarem um em cima do outro.
	label.global_position = at + Vector2(randf_range(-6.0, 6.0) - 4.0, -24.0)

	var tween := label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 14.0, 0.5) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(label, "modulate:a", 0.0, 0.25).set_delay(0.25)
	tween.chain().tween_callback(label.queue_free)
