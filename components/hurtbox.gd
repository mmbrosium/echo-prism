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


func set_active(active: bool) -> void:
	set_deferred("monitoring", active)
