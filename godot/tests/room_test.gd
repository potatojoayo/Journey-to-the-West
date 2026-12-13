extends SceneTree
## 2D 방(산기슭 숲)을 화면 없이 띄워 방 짓기·걷기·자동 타일을 확인한다.
## godot --headless --path . --script res://tests/room_test.gd

var fails := 0


func check(name: String, got, want) -> void:
	var ok: bool = got == want
	if not ok:
		fails += 1
	print("%s %s  got=%s want=%s" % ["OK " if ok else "FAIL", name, str(got), str(want)])


func _initialize() -> void:
	create_timer(30.0).timeout.connect(func(): print("TIMEOUT"); quit(2))
	_run()


func _run() -> void:
	var room = load("res://scenes/room.tscn").instantiate()
	root.add_child(room)
	await process_frame
	check("방 크기 32×20", room.t.size(), 32 * 20)
	check("문끼리 이어진다", room._doors_connected(), true)
	var open := true
	for d in room.doors:
		var p: Vector2i = room.door_in(d)
		for i in 3:
			if room.at(p - room.D4[d] * i) != room.FLOOR:
				open = false
	check("문 안쪽 3칸은 빈 땅", open, true)
	var trees := 0
	var rocks := 0
	for v in room.t:
		trees += 1 if v == room.TREE else 0
		rocks += 1 if v == room.ROCK else 0
	check("나무·바위가 넉넉하다(산기슭)", [trees > 60, rocks > 25], [true, true])
	check("손오공은 왼쪽 문 안쪽에서", room.player_cell, room.door_in(1))
	# 걷기: 빈 땅·물은 들어가고, 나무·바위·방 밖은 막힌다
	var c: Vector2i = room.player_cell
	check("문 밖(방 밖)으로는 못 나간다", room.walkable(c + Vector2i.LEFT * 2), false)
	room.step(Vector2i.RIGHT)
	await create_timer(0.2).timeout
	check("오른쪽으로 한 칸", room.player_cell, c + Vector2i.RIGHT)
	var blocked := Vector2i(-1, -1)
	for y in room.MH:
		for x in room.MW:
			if blocked.x < 0 and room.at(Vector2i(x, y)) == room.TREE:
				blocked = Vector2i(x, y)
	check("나무 칸은 막힌다", room.walkable(blocked), false)
	# 듀얼 그리드: 물 칸 하나(16픽셀 데이터 2×2)를 둘러싼 그림 타일 모양
	var layer = room.DualLayer.new()
	layer.data = {Vector2i(0, 0): true, Vector2i(1, 0): true, Vector2i(0, 1): true, Vector2i(1, 1): true}
	check("자동 타일 모양(왼위 모서리·위 변·가운데·오른아래 모서리)", [layer.shape(-1, -1), layer.shape(0, -1), layer.shape(0, 0), layer.shape(1, 1)], [8, 12, 15, 1])
	layer.free()
	# 자유 걷기(싸움 밖): 격자 없이 대각선으로 부드럽게, 막히면 그 축만 멈추고 다른 축으로는 미끄러진다
	check("자유 걷기가 기본", room.free_move, true)
	var p0: Vector2 = room.player.position
	room.walk(Vector2(1, 1).normalized(), 0.05)
	var p1: Vector2 = room.player.position
	check("대각선으로 칸 사이를 지난다", [p1.x > p0.x, p1.y > p0.y, (p1 - p0).length() < room.CS / 2.0], [true, true, true])
	for i in 60:
		room.walk(Vector2.LEFT, 1.0 / 60.0)
	check("방 밖 앞에서 멈춘다(발 상자가 칸 경계에 닿기 직전)", [room.player_cell.x, room.player.position.x >= 7.0 and room.player.position.x <= 8.0], [0, true])
	var y0: float = room.player.position.y
	for i in 5:
		room.walk(Vector2(-1, 1).normalized(), 1.0 / 60.0)
	check("벽에 대고 대각선이면 벽 따라 미끄러진다", [room.player.position.x <= 8.0, room.player.position.y > y0], [true, true])
	room.walk(Vector2.ZERO, 1.0 / 60.0)
	check("손을 떼면 멈춘다", room.moving, false)
	print("FAILS %d" % fails)
	quit(1 if fails else 0)
