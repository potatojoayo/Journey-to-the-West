extends SceneTree
## HD-2D 시안을 화면 없이 띄워 지형·높이·조작을 확인한다.
## godot --headless --path . --script res://tests/hd2d_test.gd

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
	var scene = load("res://scenes/battle3d.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	var b = scene.board
	check("유닛 넷", b.units.size(), 4)
	check("곰은 한 층 위", b.h(Vector2i(6, 1)), 1)
	check("곰 발 높이(한 층)", scene.board.units[Vector2i(6, 1)].position.y, scene.LEVEL)
	# 가려지면 비치는 그림: 흐린 그림은 깊이를 보지 않고, 본 그림은 깊이를 봐서 가린 부분만 사라진다. 본 그림이 나중에 그려진다
	var looks := []
	for p in b.units:
		var u = b.units[p]
		var g: Sprite3D = u.get_node("Ghost")
		var body: Sprite3D = u.get_node("Body")
		looks.append([g.no_depth_test, g.modulate.a < 1.0, body.no_depth_test, body.render_priority > g.render_priority])
	check("가려지면 흐리게 비침(유닛마다)", looks, [[true, true, false, true], [true, true, false, true], [true, true, false, true], [true, true, false, true]])
	# 바닥 표시: 두 층 언덕 (2,1)은 잘린 모서리(오른쪽 아래)가 있어도 칸 네 귀퉁이까지 칠한다(깎인 변 쪽은 날 아래 높이로)
	var o := Vector2(scene.OFF)
	var xs := {}
	for tri in scene._mark_tris(Vector2i(2, 1) + scene.OFF):
		for v in tri:
			xs[Vector2(v.x, v.z) - o] = true
	check("잘린 모서리 칸도 표시는 네모(귀퉁이 넷)", [xs.has(Vector2(2, 1)), xs.has(Vector2(3, 1)), xs.has(Vector2(3, 2)), xs.has(Vector2(2, 2))], [true, true, true, true])
	scene.accept()
	var wk = b.units[Vector2i(3, 3)]
	check("Enter로 손오공 고름", scene.selected, wk)
	check("두 층 언덕(2,1)도 한 층씩 돌아가면 범위 안", scene.reach_cells.has(Vector2i(2, 1)), true)
	check("한 층(3,1)은 범위 안", scene.reach_cells.has(Vector2i(3, 1)), true)
	check("바위 칸은 범위 밖", scene.reach_cells.has(Vector2i(1, 5)), false)
	scene.press_dir(Vector2i.UP)
	await create_timer(0.25).timeout
	scene.press_dir(Vector2i.UP)
	await create_timer(0.25).timeout
	check("한 층 올라감", [wk.cell, wk.position.y], [Vector2i(3, 1), scene.LEVEL])
	scene.press_dir(Vector2i.LEFT)
	await create_timer(0.25).timeout
	check("한 층 더(1층→2층)", wk.cell, Vector2i(2, 1))
	scene.cancel()
	await create_timer(0.8).timeout
	scene.accept()
	scene.press_dir(Vector2i.LEFT)
	await create_timer(0.25).timeout
	scene.press_dir(Vector2i.UP)
	await create_timer(0.25).timeout
	scene.press_dir(Vector2i.UP)
	await create_timer(0.25).timeout
	check("0층에서 2층으로 바로는 못 올라감", wk.cell, Vector2i(2, 2))
	scene.cancel()
	await create_timer(0.8).timeout
	check("Esc로 처음 칸", [wk.cell, scene.selected], [Vector2i(3, 3), null])
	# 화면 좌표로 칸 고르기: 칸 윗면 가운데를 화면에 투영했다가 되돌린다
	var cells := [Vector2i(0, 0), Vector2i(6, 1), Vector2i(3, 3), Vector2i(11, 6), Vector2i(10, 5)]
	var picked := []
	for p in cells:
		var w: Vector2i = p + scene.OFF
		var sp: Vector2 = scene.camera.unproject_position(Vector3(w.x + 0.5, scene.wh(w) * scene.LEVEL, w.y + 0.5))
		picked.append(scene.pick(sp))
	check("화면 좌표로 칸 고르기", picked, cells)
	# ---------- 카메라 돌리기(Q·E) ----------
	scene.turn(1)
	await create_timer(0.6).timeout
	check("Q로 90도", [scene.yaw_k, snappedf(scene.pivot.rotation.y, 0.001)], [1, snappedf(PI / 2.0, 0.001)])
	check("돌린 뒤 ↑는 화면 위쪽(판의 ←)", scene.view_dir(Vector2i.UP), Vector2i(-1, 0))
	check("돌린 뒤 →는 판의 ↑", scene.view_dir(Vector2i.RIGHT), Vector2i(0, -1))
	var picked2 := []
	for p in cells:
		var w: Vector2i = p + scene.OFF
		var sp: Vector2 = scene.camera.unproject_position(Vector3(w.x + 0.5, scene.wh(w) * scene.LEVEL, w.y + 0.5))
		picked2.append(scene.pick(sp))
	check("돌린 뒤에도 화면 좌표로 칸 고르기", picked2, cells)
	scene.hover = Vector2i(5, 3)
	scene.press_dir(Vector2i.UP)
	check("돌린 뒤 커서 ↑", scene.hover, Vector2i(4, 3))
	# 화면에서 위로 가는지: 투영한 y가 줄어야 한다
	var y0: float = scene.camera.unproject_position(Vector3(5 + scene.OFF.x + 0.5, 0, 3 + scene.OFF.y + 0.5)).y
	var y1: float = scene.camera.unproject_position(Vector3(4 + scene.OFF.x + 0.5, 0, 3 + scene.OFF.y + 0.5)).y
	check("↑로 간 칸이 화면에서 위", y1 < y0, true)
	scene.turn(-1)
	scene.turn(-1)
	await create_timer(0.8).timeout
	check("E 두 번이면 반대로 90도", scene.yaw_k, 3)
	var x0: float = scene.camera.unproject_position(Vector3(5 + scene.OFF.x + 0.5, 0, 3 + scene.OFF.y + 0.5)).x
	var x1: float = scene.camera.unproject_position(Vector3(5 + scene.OFF.x + 0.5 + scene.view_dir(Vector2i.RIGHT).x, 0, 3 + scene.OFF.y + 0.5 + scene.view_dir(Vector2i.RIGHT).y)).x
	check("→로 간 칸이 화면에서 오른쪽", x1 > x0, true)
	print("FAILS %d" % fails)
	quit(1 if fails else 0)
