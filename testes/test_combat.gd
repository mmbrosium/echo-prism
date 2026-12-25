extends SceneTree
## Teste de combate sem abrir janela. Roda com:
##   godot --headless --path . -s res://testes/test_combat.gd
## Sai com código 0 se tudo passou, 1 se algo falhou.

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var world: Node2D = load("res://scenes/world/world.tscn").instantiate()
	root.add_child(world)
	await _frames(2)

	var player: CharacterBody2D = world.get_node("Player")
	var dummy1: CharacterBody2D = world.get_node("Enemies/Dummy1")
	var dummy2: CharacterBody2D = world.get_node("Enemies/Dummy2")
	var dummy3: CharacterBody2D = world.get_node("Enemies/Dummy3")

	# 1) Bala acerta e some
	player.global_position = dummy1.global_position + Vector2(-80, 0)
	await _frames(2)
	player.shoot(dummy1.global_position)
	for i in 30:  # espera o acerto
		await _frames(1)
		if _hp(dummy1) < 20:
			break
	await _frames(3)
	_check(dummy1.global_position.x > -140.5, "bala empurra o boneco")
	await _frames(10)
	_check(_hp(dummy1) == 20 - player.bullet_damage, "bala tira vida (%d)" % _hp(dummy1))
	_check(_count_bullets(world) == 0, "bala some depois de acertar")
	await create_timer(1.0).timeout
	_check(dummy1.global_position.distance_to(Vector2(-140, -60)) < 0.5, "boneco volta pro lugar")

	_check(Engine.time_scale == 1.0, "bala não congela o jogo")

	# 2) Espada acerta uma vez por golpe, com hit-stop, tremida e rastro
	player.global_position = dummy2.global_position + Vector2(-24, 0)
	await _frames(2)
	var camera: Camera2D = player.get_node("Camera2D")
	camera._trauma = 0.0
	player.swing(dummy2.global_position)
	var froze := false
	var trail_seen := false
	var shook := false
	for i in 20:
		await _frames(1)
		froze = froze or Engine.time_scale < 1.0
		shook = shook or camera._trauma > 0.0
		trail_seen = trail_seen or player.get_node("Shoulder/SlashTrail").visible
	_check(froze, "espada congela o jogo (hit-stop)")
	_check(shook, "espada treme a câmera")
	_check(trail_seen, "rastro aparece no golpe")
	await create_timer(0.3, true, false, true).timeout
	_check(Engine.time_scale == 1.0, "hit-stop termina e o jogo volta ao normal")
	_check(_hp(dummy2) == 20 - player.sword_damage, "espada tira vida (%d)" % _hp(dummy2))
	await _frames(20)
	player.swing(dummy2.global_position)
	await _frames(20)
	_check(_hp(dummy2) == 20 - 2 * player.sword_damage, "segundo golpe acerta de novo (%d)" % _hp(dummy2))

	# 3) Bala que erra some na parede
	player.global_position = Vector2(0, 100)
	await _frames(2)
	player.shoot(Vector2(0, 1000))
	await _frames(2)
	_check(_count_bullets(world) == 1, "bala criada")
	await _frames(40)
	_check(_count_bullets(world) == 0, "bala some na parede")

	# 4) Morre e renasce
	var health = dummy3.get_node("Health")
	health.take_damage(999)
	await _frames(2)
	_check(not dummy3.visible, "boneco some ao morrer")
	await create_timer(dummy3.respawn_time + 0.2).timeout
	await _frames(2)
	_check(dummy3.visible and health.current == health.max_health, "boneco renasce com vida cheia")

	# 5) Dash anda mais rápido que andar
	player.global_position = Vector2(0, 100)
	await _frames(2)
	var start := player.global_position
	player._last_move_direction = Vector2.LEFT
	player.dash()
	await _frames(int(player.dash_duration * 60.0))
	_check(start.x - player.global_position.x > 40.0, "dash desloca (%.1f px)" % (start.x - player.global_position.x))

	print("\n%s" % ("TUDO OK" if _failures == 0 else "%d FALHA(S)" % _failures))
	quit(1 if _failures > 0 else 0)


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _hp(dummy: Node) -> int:
	return dummy.get_node("Health").current


func _count_bullets(world: Node) -> int:
	var n := 0
	for child in world.get_children():
		if child.has_signal("hit") and child is Area2D:
			n += 1
	return n


func _check(ok: bool, what: String) -> void:
	print(("  ok   " if ok else "  FALHA ") + what)
	if not ok:
		_failures += 1
