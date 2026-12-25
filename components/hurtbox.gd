class_name Hurtbox
extends Area2D
## Área que APANHA. Fica de olho em Hitboxes (pela collision_mask)
## e avisa o dono pelo signal `hurt`. O dono decide o que fazer
## (tirar vida, piscar, ser empurrado...).

signal hurt(hitbox: Hitbox)


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	var hitbox := area as Hitbox
	if hitbox == null:
		return
	hitbox.hit.emit(self)
	hurt.emit(hitbox)
	_play_impact(hitbox)


## Todo acerto tem impacto; a força vem da hitbox (espada pesa mais que bala).
func _play_impact(hitbox: Hitbox) -> void:
	GameFeel.hit_stop(hitbox.hit_stop)
	GameFeel.shake(hitbox.shake)
	# Faísca na borda do alvo, do lado de onde veio o golpe.
	var from_hit := (hitbox.global_position - global_position).normalized()
	HitSpark.spawn(get_tree().current_scene if get_tree().current_scene else get_parent(),
			global_position + from_hit * 8.0, -from_hit, hitbox.spark_color)


func set_active(active: bool) -> void:
	set_deferred("monitoring", active)
