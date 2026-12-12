extends SceneTree
## 화면 한 장 찍기: 손오공을 고르고 커서를 여우 칸에 둔 상태를 그린다.
## godot --path . --script res://tests/capture.gd --write-movie <경로>.png --fixed-fps 10

func _initialize() -> void:
	_run()


func _run() -> void:
	var scene = load("res://scenes/battle.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene._click(Vector2i(3, 3))
	scene.hover = Vector2i(8, 2)
	scene.overlay.queue_redraw()
	for i in 6:
		await process_frame
	quit()
