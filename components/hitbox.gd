class_name Hitbox
extends Area2D
## Área que BATE (lâmina da espada, bala...).
## Não procura ninguém: é a Hurtbox do alvo que detecta a Hitbox
## (por isso aqui monitorable = ligado, monitoring = desligado).

## Avisado quando esta hitbox acerta uma hurtbox (a bala usa pra sumir).
signal hit(hurtbox: Hurtbox)

@export var damage := 1
## Força do empurrão aplicado no alvo, em pixels/s.
@export var knockback := 120.0

@export_group("Impacto")
## Quanto tempo o jogo congela quando este golpe acerta (0 = nada).
@export var hit_stop := 0.0
## Tremida de tela no acerto, de 0 a 1.
@export var shake := 0.0
## Cor da faísca de acerto.
@export var spark_color := Color("#f2d95a")


## Liga/desliga o golpe. Usa set_deferred porque mexer em física
## no meio de um callback de física dá erro na Godot.
func set_active(active: bool) -> void:
	set_deferred("monitorable", active)


## Direção em que o golpe empurra o alvo.
func knockback_direction(target_position: Vector2) -> Vector2:
	var dir := target_position - global_position
	return dir.normalized() if dir != Vector2.ZERO else Vector2.RIGHT
