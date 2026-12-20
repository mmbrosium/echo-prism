extends CharacterBody2D
## Saco de pancada: apanha, pisca, é empurrado e volta pro lugar.
## Quando a vida acaba, some e renasce depois de `respawn_time`.

## Avisado quando o boneco "morre" (útil pra contar abates depois).
signal defeated

@export var respawn_time := 2.0
## Quão rápido o empurrão perde força.
@export var friction := 900.0
## Velocidade com que ele volta pro lugar depois do empurrão.
@export var return_speed := 40.0

var _home := Vector2.ZERO
var _base_color := Color.WHITE
var _flash_tween: Tween

@onready var _body: Polygon2D = $Body
@onready var _collision: CollisionShape2D = $CollisionShape2D
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _health: Health = $Health
@onready var _bar: Node2D = $HealthBar
@onready var _bar_fill: ColorRect = $HealthBar/Fill


func _ready() -> void:
	_home = global_position
	_base_color = _body.color
	_hurtbox.hurt.connect(_on_hurt)
	_health.changed.connect(_on_health_changed)
	_health.died.connect(_on_died)
	_on_health_changed(_health.current, _health.max_health)


func _physics_process(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	if velocity.length() < 5.0:
		global_position = global_position.move_toward(_home, return_speed * delta)
	move_and_slide()


func _on_hurt(hitbox: Hitbox) -> void:
	if _health.is_dead():
		return
	velocity += hitbox.knockback_direction(global_position) * hitbox.knockback
	_flash()
	DamageNumber.spawn(get_parent(), global_position, hitbox.damage)
	_health.take_damage(hitbox.damage)


func _flash() -> void:
	if _flash_tween:
		_flash_tween.kill()
	_body.color = Color.WHITE
	_flash_tween = create_tween()
	_flash_tween.tween_property(_body, "color", _base_color, 0.12)


func _on_health_changed(current: int, maximum: int) -> void:
	var ratio := float(current) / float(maximum)
	_bar_fill.size.x = 24.0 * ratio
	_bar.visible = ratio < 1.0


func _on_died() -> void:
	defeated.emit()
	visible = false
	_hurtbox.set_active(false)
	_collision.set_deferred("disabled", true)
	await get_tree().create_timer(respawn_time).timeout
	_respawn()


func _respawn() -> void:
	global_position = _home
	velocity = Vector2.ZERO
	_health.reset()
	_collision.set_deferred("disabled", false)
	_hurtbox.set_active(true)
	visible = true
	_flash()
