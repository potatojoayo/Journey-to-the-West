extends SceneTree

const Board = preload("res://scripts/board.gd")
## 화면 없이 전투 화면을 띄워 고르기·이동을 확인한다.
## godot --headless --path . --script res://tests/smoke_test.gd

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
	# ---------- 키보드 ----------
	var wk = b.units[Vector2i(5, 4)]
	scene.hover = Vector2i(0, 0)
	scene.press_dir(Vector2i.RIGHT)
	scene.press_dir(Vector2i.RIGHT)
	check("커서 오른쪽 2칸", scene.hover, Vector2i(2, 0))
	scene.press_dir(Vector2i.UP)
	check("커서는 판 밖으로 안 나감", scene.hover, Vector2i(2, 0))
	scene.accept()
	check("빈 칸 Enter는 아무것도 안 고름", scene.selected, null)
	for i in 3:
		scene.press_dir(Vector2i.RIGHT)
	for i in 4:
		scene.press_dir(Vector2i.DOWN)
	check("커서가 손오공 위", scene.hover, Vector2i(5, 4))
	scene.accept()
	check("Enter로 고름", scene.selected, wk)
	for i in 4:
		scene.press_dir(Vector2i.RIGHT)
		await create_timer(0.2).timeout
	check("방향키로 걸어감(범위·요괴에 막혀 8,4까지)", wk.cell, Vector2i(8, 4))
	check("걸은 뒤에도 고른 채", scene.selected, wk)
	scene.cancel()
	await create_timer(0.8).timeout
	check("Esc면 처음 칸으로", wk.cell, Vector2i(5, 4))
	check("Esc면 고르기 끝", scene.selected, null)
	check("판도 처음 칸", b.units.get(Vector2i(5, 4)), wk)
	scene.accept()
	scene.press_dir(Vector2i.UP)
	await create_timer(0.2).timeout
	scene.accept()
	check("Enter로 확정", [wk.cell, scene.selected], [Vector2i(5, 3), null])
	# ---------- 마우스: 고른 채 여러 번 옮기고, 다시 누르면 확정 ----------
	scene._click(Vector2i(5, 3))
	scene._click(Vector2i(5, 5))
	await create_timer(0.5).timeout
	check("클릭으로 걸어감", wk.cell, Vector2i(5, 5))
	scene._click(Vector2i(4, 5))
	await create_timer(0.3).timeout
	check("한 번 더 옮김", wk.cell, Vector2i(4, 5))
	scene._click(Vector2i(4, 5))
	check("다시 누르면 확정", scene.selected, null)
	# ---------- 길 찾기: 유닛을 돌아간다 ----------
	var bb = Board.new(3, 2)
	bb.units[Vector2i(1, 0)] = "막는 유닛"
	var area := {Vector2i(0, 0): 0, Vector2i(1, 0): 1, Vector2i(2, 0): 2, Vector2i(0, 1): 1, Vector2i(1, 1): 2, Vector2i(2, 1): 3}
	check("돌아가는 길", bb.path_within(Vector2i(0, 0), Vector2i(2, 0), area).size(), 4)
	# ---------- 진짜 키 입력(방향키·Enter·Esc가 ui 동작으로 이어지는지) ----------
	scene.hover = Vector2i(0, 0)
	await _key(KEY_RIGHT)
	check("→ 키로 커서", scene.hover, Vector2i(1, 0))
	scene.hover = wk.cell
	await _key(KEY_ENTER)
	check("Enter 키로 고름", scene.selected, wk)
	await _key(KEY_ESCAPE)
	await create_timer(0.3).timeout
	check("Esc 키로 끝", scene.selected, null)
	print("FAILS %d" % fails)
	quit(1 if fails else 0)


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		Input.parse_input_event(ev)
		await process_frame
		await process_frame
