extends SceneTree
## HD-2D 시안 화면 한 장 찍기: 손오공을 고르고 커서를 곰 칸에 둔다.
## SHOT=<경로>.png [SCENE=res://scenes/battle2h.tscn] [TURNS=n] [WK=x,y] godot --path . --script res://tests/capture3d.gd

func _initialize() -> void:
	_run()


func _run() -> void:
	var path := OS.get_environment("SCENE") if OS.get_environment("SCENE") != "" else "res://scenes/battle3d.tscn"
	if path.ends_with("battle3d.tscn"):
		root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
		root.size = Vector2i(1920, 1080)   # HD-2D는 실제 창처럼 1080p로 그린다(2D는 640×360 그대로)
	await process_frame
	var scene = load(path).instantiate()
	root.add_child(scene)
	await process_frame
	var turns := int(OS.get_environment("TURNS")) if OS.get_environment("TURNS") != "" else 0
	for i in absi(turns):
		if scene.has_method("turn"):
			scene.turn(signi(turns))
	var wk := OS.get_environment("WK")   # 손오공을 다른 판 칸("x,y")에 두고 찍는다(HD-2D)
	if wk != "" and scene.has_method("foot"):
		var xy := wk.split(",")
		var to := Vector2i(int(xy[0]), int(xy[1]))
		var u = scene.board.units[Vector2i(3, 3)]
		scene.board.units.erase(Vector2i(3, 3))
		scene.board.units[to] = u
		u.cell = to
		u.position = scene.foot(to + scene.OFF)
		scene.hover = to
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
