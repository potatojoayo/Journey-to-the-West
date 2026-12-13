extends SceneTree
## 방 디자인 보기(room_design)를 화면 없이 띄워 그림 데이터·나무 수·흙길·팔레트·다시 짓기를 확인한다.
## godot --headless --path . --script res://tests/room_design_test.gd

var fails := 0


func check(name: String, got, want) -> void:
	var ok: bool = got == want
	if not ok:
		fails += 1
	print("%s %s  got=%s want=%s" % ["OK " if ok else "FAIL", name, str(got), str(want)])


func _initialize() -> void:
	create_timer(30.0).timeout.connect(func(): print("TIMEOUT"); quit(2))
	_run()


func _sprites(room) -> int:
	return room.world.get_children().size()


func _run() -> void:
	var room = load("res://scenes/room_design.tscn").instantiate()
	root.add_child(room)
	await process_frame
	check("캐릭터 없음(카메라만)", [room.player == null, room.camera != null], [true, true])
	# 나무·바위 기호는 둘레 숲 + 방 안 나무·바위 칸마다 하나, 석등 셋까지
	var props: int = room.border_trees.size()
	for v in room.t:
		props += 1 if v == room.TREE or v == room.ROCK else 0
	var n: int = _sprites(room)
	check("나무·바위마다 기호 하나(+석등 1~3)", n - props >= 1 and n - props <= 3, true)
	# 물 = 물 칸, 흙길은 빈 땅(또는 문 밖 숲길)에만, 물 둘레 한 칸에는 없다, 문마다 닿는다
	var pond_ok := true
	for y in room.MH:
		for x in room.MW:
			if room.pond.has(Vector2i(x, y)) != (room.at(Vector2i(x, y)) == room.WATER):
				pond_ok = false
	check("물 데이터 = 물 칸", pond_ok, true)
	var bad := []
	for c in room.dirt:
		if room.near_water(c) or (room.in_map(c) and room.at(c) != room.FLOOR) or (not room.in_map(c) and room.border_trees.has(c)):
			bad.append(c)
	check("흙길은 빈 땅에만", bad, [])
	check("문마다 흙길이 닿는다", room.doors.map(func(d): return room.dirt.has(room.door_in(d)) or room.near_water(room.door_in(d))), [true, true, true])
	# 팔레트: 셰이더 8칸이 장면 색으로
	room.cycle_palette()
	check("P: 달밤 팔레트", [room.pal_i, room.mat.get_shader_parameter("c3")], [1, Color("8fb3ff")])
	# 인덱스 색: 번호 i의 회색
	check("번호 → 회색(번호 × 1/7)", [room.ix(0), room.ix(7), roundi(room.ix(2).r * 7.0)], [Color(0, 0, 0), Color(1, 1, 1), 2])
	# 다시 짓기: 다른 방, 같은 규칙
	var before: PackedByteArray = room.t.duplicate()
	room.regenerate(room.room_seed + 1)
	await process_frame
	var props2: int = room.border_trees.size()
	for v in room.t:
		props2 += 1 if v == room.TREE or v == room.ROCK else 0
	check("R: 다른 방으로 다시 짓기", [room.room_seed, room.t != before, room._doors_connected(), _sprites(room) - props2 >= 1], [8, true, true, true])
	check("다시 지어도 팔레트는 그대로", room.pal_i, 1)
	print("FAILS %d" % fails)
	quit(1 if fails else 0)
