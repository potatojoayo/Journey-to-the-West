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
	# 기본은 평평한 판: 판 안은 모두 0층, 둘레는 층층 벼랑
	var flat = load("res://scenes/battle3d.tscn").instantiate()
	root.add_child(flat)
	await process_frame
	var hs := {}
	for z in flat.board.rows:
		for x in flat.board.cols:
			hs[flat.wh(Vector2i(x, z) + flat.OFF)] = true
	check("기본 판은 평평(판 둘레만 벼랑)", [hs.keys(), flat.board.heights.values().max(), flat.wh(flat.OFF + Vector2i(-2, 3))], [[0], 0, 1])
	flat.queue_free()
	await process_frame
	# 아래는 판 안 높낮이를 켠 시안으로 높이 규칙을 본다
	var scene = load("res://scenes/battle3d.tscn").instantiate()
	scene.board_heights = true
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
	scene.accept()
	var wk = b.units[Vector2i(3, 3)]
	check("Enter로 손오공 고름", scene.selected, wk)
	# 바닥 표시는 판 전체를 덮는 데칼 하나(그림은 칸마다 32픽셀, 판 둘레 한 칸 여백): 캐릭터(PROP_LAYER)는 칠하지 않는다.
	# 고른 칸 (3,3) 왼쪽 경계는 노랑(커서 끊은 선 사이), 칸 안은 파랑, 범위 안 (4,3)|(5,3) 사이는 점선, 범위 밖 칸은 비움
	var dc: Decal = scene._mark_decal
	var img: Image = scene._mark_img
	var o3: Vector2i = scene._mark_px(Vector2i(3, 3))
	var edge: Color = img.get_pixel(o3.x, o3.y + 18)
	var inner: Color = img.get_pixel(o3.x + 16, o3.y + 16)
	var o4: Vector2i = scene._mark_px(Vector2i(4, 3))
	var dot: Color = img.get_pixel(o4.x + 32, o4.y + 9)
	var gap: Color = img.get_pixel(o4.x + 32, o4.y + 10)
	var outside: Vector2i = scene._mark_px(Vector2i(11, 6)) + Vector2i(16, 16)
	check("바닥 표시는 지형에만 칠하는 데칼", [dc.cull_mask & wk.get_node("Body").layers, edge.r > 0.9 and edge.b < 0.5, inner.b > inner.r and inner.a < 1.0, dot.r > gap.r, img.get_pixelv(outside).a], [0, true, true, true, 0.0])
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
