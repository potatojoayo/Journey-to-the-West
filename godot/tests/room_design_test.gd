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


func _sprites(room) -> int:   # 손오공 빼고 놓인 기호 수
	return room.world.get_children().filter(func(n): return n != room.player).size()


## 그려야 할 기호 수: 바위 + 시야 안(숲 깊이 3 이하) 나무
func _expected(room) -> int:
	var n := 0
	for p in room.border_trees:
		n += 1 if room.depth.get(p, 1) < 4 else 0
	for y in room.MH:
		for x in room.MW:
			var c := Vector2i(x, y)
			if room.at(c) == room.ROCK:
				n += 1
			elif room.at(c) == room.TREE and room.depth.get(c, 1) < 4:
				n += 1
	return n


func _run() -> void:
	var room = load("res://scenes/room_design.tscn").instantiate()
	root.add_child(room)
	await process_frame
	check("손오공 하나, 카메라가 따라간다", [room.player != null, room.camera.get_parent() == room.player, room.player_cell], [true, true, room.door_in(1)])
	# 걷기: 오른쪽으로 걸으면 오른쪽(3열)을 보고 걷기 그림이 넘어간다, 멈추면 선 그림
	var x0: float = room.player.position.x
	room.walk(Vector2.RIGHT, 0.1)
	check("오른쪽으로 걷기", [room.player.position.x > x0, room.facing, room.wk_sprite.region_rect.position.x], [true, 3, 48.0])
	room.walk(Vector2.ZERO, 0.1)
	check("멈추면 선 그림", room.wk_sprite.region_rect.position.y, 0.0)
	# 기호는 바위마다, 시야 안 나무마다 하나(숲 깊이 4부터는 어둠이라 안 그린다) + 꾸밈(물가 갈대·석등)
	check("바위·보이는 나무마다 기호 하나(+갈대·석등)", _sprites(room) - _expected(room), room.extras)
	# 숲은 매끈한 덩이: 혼자 떨어진 나무(이웃 8칸에 나무 없음)가 없다
	var lonely := 0
	for y in room.MH:
		for x in room.MW:
			var c := Vector2i(x, y)
			if room.at(c) != room.TREE:
				continue
			var nb := 0
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					if (dx != 0 or dy != 0) and room.is_tree(c + Vector2i(dx, dy)):
						nb += 1
			lonely += 1 if nb == 0 else 0
	check("혼자 떨어진 나무 없음", lonely, 0)
	# 시야: 빈 땅에 맞닿은 나무는 깊이 1(보임), 깊이 3 넘는 숲은 어둠 막이 덮는다
	var edge_ok := true
	for y in room.MH:
		for x in room.MW:
			var c := Vector2i(x, y)
			if room.at(c) == room.TREE and room.D4.any(func(d): return room.at(c + d) == room.FLOOR) and room.depth.get(c, 0) != 1:
				edge_ok = false
	check("숲 가장자리는 깊이 1, 어둠 막 있음", [edge_ok, room.get_node_or_null("Fog") != null, room.depth.values().max() >= 3], [true, true, true])
	# 물 = 물 칸, 흙길은 빈 땅(또는 문 밖 숲길)에만, 물 둘레 한 칸에는 없다, 문마다 닿는다
	var pond_ok := true
	for y in room.MH:
		for x in room.MW:
			var v: int = room.at(Vector2i(x, y))
			if room.pond.has(Vector2i(x, y)) != (v == room.WATER or v == room.DEEP):
				pond_ok = false
	check("물 데이터 = 얕은 물 + 깊은 물 칸", pond_ok, true)
	var bad := []
	for c in room.dirt:
		if room.near_water(c) or (room.in_map(c) and room.at(c) != room.FLOOR) or (not room.in_map(c) and room.border_trees.has(c)):
			bad.append(c)
	check("흙길은 빈 땅에만", bad, [])
	check("문마다 흙길이 닿는다", room.doors.map(func(d): return room.dirt.has(room.door_in(d)) or room.near_water(room.door_in(d))), [true, true, true])
	# 연못이 있는 방(9)에서: 깊은 물은 이웃 8칸이 모두 물이고 못 들어가며, 얕은 물은 들어간다. 물가 소품은 반사가 있다
	room.regenerate(9)
	await process_frame
	var deep_ok := true
	var n_deep := 0
	var n_shallow := 0
	for y in room.MH:
		for x in room.MW:
			var c := Vector2i(x, y)
			if room.at(c) == room.DEEP:
				n_deep += 1
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						var v: int = room.at(c + Vector2i(dx, dy))
						if v != room.WATER and v != room.DEEP:
							deep_ok = false
			elif room.at(c) == room.WATER:
				n_shallow += 1
	var some_deep: Vector2i = room.pond.keys().filter(func(c): return room.at(c) == room.DEEP)[0] if n_deep > 0 else Vector2i(-1, -1)
	var some_shallow: Vector2i = room.pond.keys().filter(func(c): return room.at(c) == room.WATER)[0]
	check("깊은 물(가운데)·얕은 물(둘레)", [n_deep > 0, n_shallow > 0, deep_ok, room.walkable(some_deep), room.walkable(some_shallow)], [true, true, true, false, true])
	# 얕은 물에 들어가면 발이 잠긴다(그림 아래 4줄을 자른다)
	room.player_cell = some_shallow
	room._update_wading()
	check("얕은 물: 발이 잠기고 물결 고리", [room.wading, room.wk_sprite.region_rect.size.y, room.wk_wade.visible], [true, 12.0, true])
	var refl = room.get_node_or_null("Reflections")
	check("물가 소품 반사, 물가 선·반짝임·잔물결", [refl != null and refl.get_child_count() > 0, room.get_node_or_null("Shore") != null, room.get_node_or_null("Shimmer") != null, room.get_node_or_null("Ripples") != null], [true, true, true, true])
	room.regenerate(7)
	await process_frame
	# 팔레트: 셰이더 8칸이 장면 색으로
	room.cycle_palette()
	check("P: 달밤 팔레트", [room.pal_i, room.mat.get_shader_parameter("c3")], [1, Color("8fb3ff")])
	# 인덱스 색: 번호 i의 회색
	check("번호 → 회색(번호 × 1/7)", [room.ix(0), room.ix(7), roundi(room.ix(2).r * 7.0)], [Color(0, 0, 0), Color(1, 1, 1), 2])
	# 다시 짓기: 다른 방, 같은 규칙
	var before: PackedByteArray = room.t.duplicate()
	room.regenerate(room.room_seed + 1)
	await process_frame
	check("R: 다른 방으로 다시 짓기", [room.room_seed, room.t != before, room._doors_connected(), _sprites(room) - _expected(room) == room.extras], [8, true, true, true])
	check("다시 지어도 팔레트는 그대로", room.pal_i, 1)
	print("FAILS %d" % fails)
	quit(1 if fails else 0)
