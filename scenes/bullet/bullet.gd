extends Hitbox
## A bala é uma Hitbox que anda. Some quando acerta alguém,
## quando bate na parede ou depois de `lifetime` segundos.

@export var lifetime := 2.0

var direction := Vector2.RIGHT
var speed := 360.0


func _ready() -> void:
	rotation = direction.angle()
	hit.connect(_on_hit)
	body_entered.connect(_on_body_entered)  # paredes (layer "mundo")
	get_tree().create_timer(lifetime).timeout.connect(queue_free)


func _physics_process(delta: float) -> void:
	position += direction * speed * delta


func _on_hit(_hurtbox: Hurtbox) -> void:
	queue_free()


func _on_body_entered(_body: Node2D) -> void:
	queue_free()


## A bala empurra na direção em que estava voando.
func knockback_direction(_target_position: Vector2) -> Vector2:
	return direction
