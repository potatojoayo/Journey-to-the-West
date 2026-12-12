extends SceneTree
## 화면 없이 전투 화면을 띄워 고르기·이동을 확인한다.
## godot --headless --path . --script res://tests/smoke_test.gd

var fails := 0


func check(name: String, got, want) -> void:
	var ok: bool = got == want
	if not ok:
		fails += 1
	print("%s %s  got=%s want=%s" % ["OK " if ok else "FAIL", name, str(got), str(want)])


func _initialize() -> void:
	_run()


func _run() -> void:
	var scene = load("res://scenes/battle.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	var b = scene.board
	check("유닛 넷", b.units.size(), 4)
	scene._click(Vector2i(3, 3))
	check("손오공 고름", scene.selected != null, true)
	check("이동 범위 칸 수", scene.reach_cells.size(), 24)
	check("요괴 칸은 범위 밖", scene.reach_cells.has(Vector2i(6, 1)), false)
	scene._click(Vector2i(5, 4))
	check("걷는 중", scene.busy, true)
	await create_timer(1.0).timeout
	check("도착(판)", b.units.has(Vector2i(5, 4)), true)
	check("옛 칸 비움", b.units.has(Vector2i(3, 3)), false)
	check("도착(화면)", scene.units_root.get_child(0).position, scene.cell_pos(Vector2i(5, 4)))
	scene._click(Vector2i(11, 6))
	check("범위 밖 누르면 취소", scene.selected, null)
	var path: Array = b.path_to(Vector2i(0, 0), Vector2i(2, 1), {Vector2i(1, 0): 1, Vector2i(0, 1): 1, Vector2i(2, 0): 2, Vector2i(1, 1): 2, Vector2i(2, 1): 3})
	check("길 길이", path.size(), 3)
	print("FAILS %d" % fails)
	quit(1 if fails else 0)
