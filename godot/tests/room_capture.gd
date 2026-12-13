extends SceneTree
## 2D 방 화면 찍기. SHOT=<경로>.png: 게임 화면(640×360) 한 장. FULL=<경로>.png: 방 전체(둘레 2칸 포함)를 한 장에
## SHOT=... [FULL=...] [SEED=n] godot --path . --script res://tests/room_capture.gd

func _initialize() -> void:
	_run()


func _run() -> void:
	var seed_s := OS.get_environment("SEED")
	var full := OS.get_environment("FULL")
	if full != "":
		var sv := SubViewport.new()
		sv.size = Vector2i((32 + 4) * 32, (20 + 4) * 32)
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(sv)
		var r = load("res://scenes/room.tscn").instantiate()
		if seed_s != "":
			r.room_seed = int(seed_s)
		sv.add_child(r)
		await process_frame
		r.camera.enabled = false
		var cam := Camera2D.new()
		cam.position = Vector2(16 * 32, 10 * 32)
		sv.add_child(cam)
		cam.make_current()
		for i in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		sv.get_texture().get_image().save_png(full)
		sv.queue_free()
		await process_frame
	var shot := OS.get_environment("SHOT")
	if shot != "":
		var room = load("res://scenes/room.tscn").instantiate()
		if seed_s != "":
			room.room_seed = int(seed_s)
		root.add_child(room)
		await process_frame
		for i in 3:
			room.step(Vector2i.RIGHT)
			await create_timer(0.16).timeout
		for i in 40:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(shot)
	quit()
