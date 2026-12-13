extends SceneTree
## Ninja Adventure 그림으로 그린 방(room_na)을 화면 없이 띄워 그림 데이터·자동 타일·걷기 그림을 확인한다.
## godot --headless --path . --script res://tests/room_na_test.gd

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
	var room = load("res://scenes/room_na.tscn").instantiate()
	root.add_child(room)
	await process_frame
	check("방 짓기는 room.gd 그대로(문끼리 이어진다)", room._doors_connected(), true)
	# 듀얼 그리드: 꺼짐(0)을 뺀 15모양 모두 팩 타일 자리가 있다
	var shapes: Array = room.SHAPES.keys()
	shapes.sort()
	check("자동 타일 15모양", shapes, range(1, 16))
	# 팩 타일이 정말 그 모양인지: 타일 사분면 가운데가 풀빛(노란 초록)인지로 모양을 되읽는다
	var img: Image = load("res://art/ninja/TilesetWater.png").get_image()
	var bad := []
	for m in room.SHAPES:
		var o: Vector2i = (room.WATER_BLOCK + room.SHAPES[m]) * 16
		var got := 0
		for q in 4:
			var c := img.get_pixel(o.x + 4 + (q % 2) * 8, o.y + 4 + (q / 2) * 8)
			var grass := c.h * 360.0 >= 45.0 and c.h * 360.0 <= 110.0 and c.s > 0.3
			got |= (0 if grass else 1) << q
		if got != m:
			bad.append([m, got])
	check("물 타일 사분면이 모양과 맞다", bad, [])
	# 물은 물 칸 그대로, 흙길은 빈 땅(또는 문 밖 숲길)에만, 물 둘레 한 칸에는 없다
	var pond_ok := true
	for y in room.MH:
		for x in room.MW:
			if room.pond.has(Vector2i(x, y)) != (room.at(Vector2i(x, y)) == room.WATER):
				pond_ok = false
	check("물 데이터 = 물 칸", pond_ok, true)
	var dirt_bad := []
	for c in room.dirt:
		if room._near_water(c) or (room.in_map(c) and room.at(c) != room.FLOOR) or (not room.in_map(c) and room.border_trees.has(c)):
			dirt_bad.append(c)
	check("흙길은 빈 땅에만(물가 한 칸 제외)", dirt_bad, [])
	var doors_on := []
	for d in room.doors:
		doors_on.append(room.dirt.has(room.door_in(d)) or room._near_water(room.door_in(d)))
	check("문마다 흙길이 닿는다", doors_on, [true, true, true])
	# 손오공: 원숭이 걷기 그림(4×4), 오른쪽으로 걸으면 오른쪽 열을 본다
	var spr: Sprite2D = room.player.get_child(0)
	check("원숭이 그림 4×4장, 두 배", [spr.hframes, spr.vframes, spr.scale], [4, 4, Vector2(2, 2)])
	var from: Vector2i = room.player_cell
	check("오른쪽으로 한 칸", room.step(Vector2i.RIGHT), true)
	await create_timer(0.3).timeout
	check("오른쪽을 보고 선다", [room.player_cell, spr.frame % 4, spr.flip_h], [from + Vector2i.RIGHT, 3, false])
	# 자유 걷기 그림: 4방향 그림이라 대각선은 보던 쪽을 지키고, 한쪽이 크면 그쪽을 본다
	room.walk(Vector2(1, -1).normalized(), 0.05)
	check("↗는 보던 쪽(오른쪽) 그대로", spr.frame % 4, 3)
	room.walk(Vector2.UP, 0.05)
	check("↑면 뒷모습", spr.frame % 4, 1)
	room.walk(Vector2.ZERO, 0.05)
	check("멈추면 걷기 첫 장(뒷모습)", spr.frame, 1)
	print("FAILS %d" % fails)
	quit(1 if fails else 0)
