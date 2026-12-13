extends SceneTree
## 2D 높이 시안(판은 평평, 둘레만 높낮이)을 화면 없이 띄워 지형·조작·칸 고르기를 확인한다.
## godot --headless --path . --script res://tests/h2d_test.gd

var fails := 0


func check(name: String, got, want) -> void:
	var ok: bool = got == want
	if not ok:
		fails += 1
	print("%s %s  got=%s want=%s" % ["OK " if ok else "FAIL", name, str(got), str(want)])


func _initialize() -> void:
	create_timer(30.0).timeout.connect(func(): print("TIMEOUT"); quit(2))   # 스크립트 오류로 멈추면 끝낸다
	_run()


func _run() -> void:
	var scene = load("res://scenes/battle2h.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	var b = scene.board
	check("유닛 넷", b.units.size(), 4)
	check("판은 평평", [b.h(Vector2i(6, 1)), b.h(Vector2i(2, 1)), b.heights.is_empty()], [0, 0, true])
	check("판 바로 뒤는 한 층 벽, 앞은 낭떠러지", [scene.wh(Vector2i(3, -1) + scene.OFF), scene.wh(Vector2i(3, 7) + scene.OFF)], [1, -1])
	check("옆은 한 칸 평지 뒤에 언덕", [scene.wh(Vector2i(-1, 3) + scene.OFF), scene.wh(Vector2i(-2, 3) + scene.OFF)], [0, 1])
	scene.accept()
	var wk = b.units[Vector2i(3, 3)]
	check("Enter로 손오공 고름", scene.selected, wk)
	check("이동 범위 3칸(바위 칸 빼고)", [scene.reach_cells.has(Vector2i(3, 0)), scene.reach_cells.has(Vector2i(1, 5))], [true, false])
	scene.press_dir(Vector2i.UP)
	await create_timer(0.25).timeout
	check("방향키로 걸음, 그림 높이 0", [wk.cell, wk.lift], [Vector2i(3, 2), 0.0])
	scene.cancel()
	await create_timer(0.6).timeout
	check("Esc로 처음 칸", [wk.cell, scene.selected], [Vector2i(3, 3), null])
	# 화면 좌표로 칸 고르기: 높이만큼 올라간 윗면 가운데를 누르면 그 칸
	var cells := [Vector2i(0, 0), Vector2i(6, 1), Vector2i(3, 3), Vector2i(11, 6), Vector2i(10, 5), Vector2i(2, 1)]
	var picked := []
	for p in cells:
		var w: Vector2i = p + scene.OFF
		var sp: Vector2 = scene.world.position + Vector2(w.x * scene.CS + 16, w.y * scene.CS - scene.wh(w) * scene.LV + 16)
		picked.append(scene.pick(sp))
	check("화면 좌표로 칸 고르기", picked, cells)
	print("FAILS %d" % fails)
	quit(1 if fails else 0)
