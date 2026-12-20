@tool
extends StaticBody2D
## Arena retangular: desenha o chão quadriculado e as paredes,
## e cria as colisões das paredes quando o jogo roda.
## (@tool = o desenho aparece também no editor.)

@export var size := Vector2(800, 480):
	set(value):
		size = value
		queue_redraw()
@export var wall_thickness := 16.0:
	set(value):
		wall_thickness = value
		queue_redraw()
@export var tile_size := 32.0:
	set(value):
		tile_size = value
		queue_redraw()

@export var floor_color := Color(0.09, 0.08, 0.13)
@export var grid_color := Color(1, 1, 1, 0.04)
@export var wall_color := Color(0.2, 0.18, 0.29)


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	for rect in _wall_rects():
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		var collision := CollisionShape2D.new()
		collision.shape = shape
		collision.position = rect.get_center()
		add_child(collision)


func _draw() -> void:
	var floor_rect := Rect2(-size / 2.0, size)
	draw_rect(floor_rect, floor_color)
	var x := floor_rect.position.x
	while x <= floor_rect.end.x:
		draw_line(Vector2(x, floor_rect.position.y), Vector2(x, floor_rect.end.y), grid_color)
		x += tile_size
	var y := floor_rect.position.y
	while y <= floor_rect.end.y:
		draw_line(Vector2(floor_rect.position.x, y), Vector2(floor_rect.end.x, y), grid_color)
		y += tile_size
	for rect in _wall_rects():
		draw_rect(rect, wall_color)


## As 4 paredes, por fora do chão.
func _wall_rects() -> Array[Rect2]:
	var half := size / 2.0
	var t := wall_thickness
	return [
		Rect2(-half.x - t, -half.y - t, size.x + t * 2.0, t),  # cima
		Rect2(-half.x - t, half.y, size.x + t * 2.0, t),  # baixo
		Rect2(-half.x - t, -half.y, t, size.y),  # esquerda
		Rect2(half.x, -half.y, t, size.y),  # direita
	]
