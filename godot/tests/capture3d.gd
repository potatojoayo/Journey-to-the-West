extends SceneTree
## HD-2D 시안 화면 한 장 찍기: 손오공을 고르고 커서를 곰 칸에 둔다.
## SHOT=<경로>.png godot --path . --script res://tests/capture3d.gd

func _initialize() -> void:
	_run()


func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.size = Vector2i(1920, 1080)   # 실제 창처럼 1080p로 그린다
	await process_frame
	var scene = load("res://scenes/battle3d.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	var turns := int(OS.get_environment("TURNS")) if OS.get_environment("TURNS") != "" else 0
	for i in absi(turns):
		scene.turn(signi(turns))
	await create_timer(0.6).timeout
	scene.accept()
	scene.hover = Vector2i(6, 1)
	scene._redraw_marks()
	for i in 12:
		await process_frame
	var shot := OS.get_environment("SHOT")
	if shot != "":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(shot)   # 창 해상도 그대로 한 장
	quit()
