class_name HitSpark
extends Node2D
## Faísca de acerto: alguns riscos que saem do ponto do golpe e somem.

const LIFETIME := 0.18

var color := Color("#f2d95a")
var direction := Vector2.RIGHT
var _rays: Array[Vector2] = []
var _age := 0.0


static func spawn(parent: Node, at: Vector2, dir: Vector2, tint: Color = Color("#f2d95a")) -> void:
	var spark := HitSpark.new()
	spark.color = tint
	spark.direction = dir.normalized() if dir != Vector2.ZERO else Vector2.RIGHT
	spark.z_index = 9
	parent.add_child(spark)
	spark.global_position = at


func _ready() -> void:
	# Riscos espalhados num leque virado pra direção do golpe.
	for i in 6:
		var angle := direction.angle() + randf_range(-1.1, 1.1)
		_rays.append(Vector2.from_angle(angle) * randf_range(0.7, 1.0))


func _process(delta: float) -> void:
	_age += delta
	if _age >= LIFETIME:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var t := _age / LIFETIME
	var c := color
	c.a = 1.0 - t
	for ray in _rays:
		var start := ray * lerpf(3.0, 14.0, t)
		var end := ray * lerpf(9.0, 18.0, t)
		draw_line(start, end, c, 1.5 if t < 0.5 else 1.0)
