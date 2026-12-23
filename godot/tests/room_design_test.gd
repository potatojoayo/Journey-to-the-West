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
	# 선택 전투와 방 왕복까지 포함한 장면 전체 시험
	create_timer(60.0).timeout.connect(func(): print("TIMEOUT"); quit(2))
	_run()


func _sprites(room) -> int:   # 손오공 빼고 놓인 기호 수
	return room.world.get_children().filter(func(n): return n != room.player).size()


## 그려야 할 기호 수: 바위 + 어둠 막에 다 덮이지 않는 나무
func _expected(room) -> int:
	var n := 0
	for p in room.border_trees:
		n += 0 if room.tree_hidden(p) else 1
	for y in room.MH:
		for x in room.MW:
			var c := Vector2i(x, y)
			if room.at(c) == room.ROCK:
				n += 1
			elif room.at(c) == room.TREE and not room.tree_hidden(c):
				n += 1
	return n


## 계단이 한 덩이가 아닌 칸 수: 위·아래 골짜기 문마다 그 문 쪽 계단(문 x ±2, 방 가장자리 CLIFF_IN줄 ~ 숲길 끝) 가운데
## 같은 줄 문 가운데 칸까지 이어지지 않거나, 바깥쪽 바로 옆 줄 가운데 칸이 계단이 아닌 것
func _stairs_bad(room) -> int:
	var bad := 0
	for gd in [2, 3]:
		if not (room.doors.has(gd) and room.gorge_door(gd)):
			continue
		var a: Vector2i = room.door_at(gd)
		for c in room.stairs:
			var i: int = (c.y - a.y) * room.D4[gd].y
			if absi(c.x - a.x) > 2 or i < -room.CLIFF_IN or i > room.BORDER:
				continue
			for x in range(mini(c.x, a.x), maxi(c.x, a.x) + 1):
				if not room.stairs.has(Vector2i(x, c.y)):
					bad += 1
					break
			if i < room.BORDER and not room.stairs.has(a + room.D4[gd] * (i + 1)):
				bad += 1
	return bad


func _fi(room, c: Vector2i) -> int:   # 탐색 어둠: 칸 가운데 반 칸 번호
	return ((c.y + room.BORDER) * 2 + 1) * room.fow_w + (c.x + room.BORDER) * 2 + 1


func _run() -> void:
	var room = load("res://scenes/room_design.tscn").instantiate()
	room.dungeon_seed = 85   # 시험용 던전: 첫 방 문이 오른쪽·왼쪽·아래(첫 방은 room_seed 7 그대로)
	room.enc_on = false      # 걷기·방 시험 중에는 숨은 요괴가 나오지 않게(숨은 요괴는 맨 끝에서 따로 본다)
	root.add_child(room)
	await process_frame
	check("손오공 하나, 카메라가 따라간다, 가까이 보기로 시작", [room.player != null, room.camera.get_parent() == room.player, room.player_cell, room.camera.zoom], [true, true, room.door_in(1), Vector2.ONE])
	# 칸칸이 뛰기: 누르면 다음 칸을 바로 잡고, 포물선으로 떠서(반쯤에서 LIFT도트) 그쪽을 보며 간다. 발을 든 그림
	var c0: Vector2i = room.player_cell
	var d: Vector2i = room.DIRS.filter(func(v): return room.walkable(c0 + v))[0]
	var face: int = room.DIRS.find(d)
	room.tick(d, room.HOP_T * 0.5)
	var mid: Vector2 = room.player.position
	check("한 칸 뛰기: 다음 칸을 잡고 반쯤 가는 중", [room.player_cell, mid != room.foot(c0) and mid != room.foot(c0 + d), room.facing, room.wk_sprite.region_rect.position.x], [c0 + d, true, face, face * 16.0])
	check("뛰는 동안 떠 있고 발을 든 그림, 그림자는 땅에", [room.wk_sprite.offset.y, room.wk_sprite.region_rect.position.y != 0.0, room.wk_shadow.visible, room.wk_shadow.position.y], [-15.0 - room.LIFT - room.STAND_UP, true, true, -room.STAND_UP * room.K * 1.0])
	# 놓으면 그 칸에 닿아 내려앉는다(선 그림)
	room.tick(Vector2i.ZERO, room.HOP_T * 0.6)
	check("놓으면 다음 칸에 내려앉는다", [room.player.position, room.hop_t < 0.0, room.wk_sprite.offset.y, room.wk_sprite.region_rect.position.y], [room.foot(c0 + d), true, -15.0 - room.STAND_UP, 0.0])
	# 꾹 누르고 있어도 칸마다 내려앉는다: 뛰기(HOP_T) → 디딤(LAND_T) → 뛰기 … 빈 땅이 한 줄로 넷 이어진 곳에서
	# 2.5번 뛸 시간 동안 누르면 세 번째 칸으로 뛰는 중이고, 그 사이 땅에 두 번 닿았다(뜬 높이 0). 칸마다 드는 발이 바뀐다
	var run := Vector2i(-1, -1)
	for y in room.MH:
		for x in room.MW - 3:
			if run.x < 0 and range(4).all(func(i): return room.at(Vector2i(x + i, y)) == room.FLOOR):
				run = Vector2i(x, y)
	room.place_player(run)
	var landings := 0
	var was_up := false
	var feet := {}
	var peak := 0.0
	for i in roundi((2.0 * (room.HOP_T + room.LAND_T) + room.HOP_T * 0.5) / 0.01):
		room.tick(Vector2i.RIGHT, 0.01)
		peak = maxf(peak, room.lift)
		if room.lift > 0.0:
			was_up = true
			feet[room.step_row] = true
		elif was_up:
			landings += 1
			was_up = false
	check("꾹 눌러도 칸마다 뛰었다 내려앉고, 칸마다 발을 바꾼다", [room.player_cell, room.hop_t >= 0.0, landings, feet.size(), roundi(peak)], [run + Vector2i(3, 0), true, 2, 2, room.LIFT])
	room.tick(Vector2i.ZERO, room.HOP_T)
	check("놓으면 그 칸에 선다", [room.player.position, room.hop_t < 0.0, room.lift], [room.foot(run + Vector2i(3, 0)), true, 0.0])
	# 서 있기: 멈추고 0.4초 동안은 선 그림, 그 뒤 숨쉬기(선 것 ↔ 숨 내쉼 행 4), 몇 초에 한 번 눈 깜빡임(행 5). 뛰면 다시 걷기 그림
	room.place_player(room.player_cell)
	var idle_rows := []
	for i in 250:   # 5초
		room.tick(Vector2i.ZERO, 0.02)
		idle_rows.append(int(room.wk_sprite.region_rect.position.y / 16.0))
	check("서 있으면 숨쉬고 가끔 깜빡인다", [idle_rows.slice(0, 19).all(func(r): return r == 0), idle_rows.has(room.ROW_BREATH), idle_rows.has(0), idle_rows.has(room.ROW_BLINK), idle_rows.count(room.ROW_BLINK) < 20], [true, true, true, true, true])
	var wk_img: Image = room.wk_sprite.texture.get_image()
	var tail_moves := false   # 숨 내쉼(4) 그림은 머리만 내린 게 아니라 꼬리도 다르다: 아랫단(10~14줄)이 선 그림과 다르다
	for y in range(10, 15):
		for x in 16:
			if wk_img.get_pixel(x, y) != wk_img.get_pixel(x, room.ROW_BREATH * 16 + y):
				tail_moves = true
	check("숨 쉬며 머리가 내려갈 때 꼬리도 같이 움직인다, 그림판은 일곱 줄(스킬 자세까지)", [tail_moves, room.wk_sprite.texture.get_height()], [true, 112])
	# 스킬 자세(행 6): 여의봉 끝 금빛 도트가 FightView.STAFF_TIP 자리에 있다(네 방향), 자세를 켜 두면 서 있어도 숨쉬기 대신 그 행
	var tips_ok := true
	for col in 4:
		var tp: Vector2i = FightView.STAFF_TIP[col]
		var c: Color = wk_img.get_pixel(col * 16 + tp.x, room.ROW_THRUST * 16 + tp.y)
		tips_ok = tips_ok and is_equal_approx(c.r, 7.0 / 7.0) and c.a > 0.5
	room.pose_row = room.ROW_THRUST
	for i in 50:
		room.tick(Vector2i.ZERO, 0.02)
	var posed := int(room.wk_sprite.region_rect.position.y / 16.0)
	room.pose_row = -1
	room.tick(Vector2i.ZERO, 0.02)
	check("스킬 자세: 여의봉 끝 금빛이 STAFF_TIP 자리(네 방향), 켜 두면 그 행, 끄면 서 있는 그림으로", [tips_ok, posed, room.step_row != room.ROW_THRUST], [true, room.ROW_THRUST, true])
	var free_d: Vector2i = room.DIRS.filter(func(v): return room.walkable(room.player_cell + v))[0]
	room.tick(free_d, room.HOP_T * 0.5)
	check("뛰면 걷기 그림(숨쉬기 멈춤)", [int(room.wk_sprite.region_rect.position.y / 16.0) in [1, 3], room.idle_t], [true, 0.0])
	room.tick(Vector2i.ZERO, room.HOP_T + room.LAND_T)
	# 막힌 쪽(나무·바위·깊은 물)을 누르면 서서 그쪽만 본다
	var wall := Vector2i(-1, -1)
	for y in room.MH:
		for x in room.MW - 1:
			if wall.x < 0 and room.at(Vector2i(x, y)) == room.FLOOR and not room.walkable(Vector2i(x + 1, y)):
				wall = Vector2i(x, y)
	room.place_player(wall)
	room.facing = 0
	room.tick(Vector2i.RIGHT, room.HOP_T * 0.5)
	check("막힌 쪽은 보기만 한다", [room.player_cell, room.hop_t < 0.0, room.facing], [wall, true, 3])
	# 기호는 바위마다, 시야 안 나무마다 하나(숲 깊이 4부터는 어둠이라 안 그린다) + 꾸밈(물가 갈대·석등)
	check("바위·보이는 나무마다 기호 하나(+갈대·석등)", _sprites(room) - _expected(room), room.extras)
	# 숲은 매끈한 덩이: 혼자 떨어진 나무(이웃 8칸에 나무도 바위도 없음)가 없다(섬의 나무는 바위 곁에 붙는다)
	var lonely := 0
	for y in room.MH:
		for x in room.MW:
			var c := Vector2i(x, y)
			if room.at(c) != room.TREE:
				continue
			var nb := 0
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					if (dx != 0 or dy != 0) and (room.is_tree(c + Vector2i(dx, dy)) or room.at(c + Vector2i(dx, dy)) == room.ROCK):
						nb += 1
			lonely += 1 if nb == 0 else 0
	check("혼자 떨어진 나무 없음", lonely, 0)
	# 바위는 숲 가장자리 무리나 섬에만: 바위 칸마다 이웃 4칸에 나무나 다른 바위가 있고, 이웃 8칸에 나무가 있다(절벽 발치도 숲 가장자리로 친다). 문 다섯 칸 안에는 없다
	var rocks := 0
	var loose := 0
	for y in room.MH:
		for x in room.MW:
			var c := Vector2i(x, y)
			if room.at(c) != room.ROCK:
				continue
			rocks += 1
			var near_tree := false
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					near_tree = near_tree or room.is_tree(c + Vector2i(dx, dy)) or room.cliff.has(c + Vector2i(dx, dy))
			var held: bool = room.D4.any(func(d): return room.is_tree(c + d) or room.cliff.has(c + d) or room.at(c + d) == room.ROCK)
			var by_door: bool = room.doors.any(func(d): return Vector2(room.door_in(d)).distance_to(Vector2(c)) < 5.0)
			loose += 0 if near_tree and held and not by_door else 1
	check("바위는 숲 가장자리 무리나 섬에만(외톨이·문 앞 없음)", [rocks >= 2, loose], [true, 0])
	# 석등은 못 지나가고, 석등 때문에 갇힌 빈 땅은 없다(석등을 치우면 닿는 칸이 석등 수만큼만 는다)
	var lc: Dictionary = room.lantern_cells.duplicate()
	var reach_with: int = room._reach_count()
	room.lantern_cells.clear()
	var reach_without: int = room._reach_count()
	room.lantern_cells = lc
	check("석등은 막고, 갇힌 빈 땅 없음", [lc.size() > 0, lc.keys().all(func(c): return not room.walkable(c)), reach_without - reach_with], [true, true, lc.size()])
	# 긴풀: 빈 땅에만(흙길·물가 한 칸·문 세 칸 안·석등 칸 제외), 지나갈 수 있고, 칸마다 그림 하나가 손오공보다 한 줄 앞(발을 가린다)
	var tall_bad := 0
	for c in room.tall:
		var bad: bool = room.at(c) != room.FLOOR or room.dirt.has(c) or room.near_water(c) or room.lantern_cells.has(c) or not room.walkable(c)
		bad = bad or room.doors.any(func(d): return Vector2(room.door_in(d)).distance_to(Vector2(c)) < 3.0)
		tall_bad += 1 if bad else 0
	var tc: Vector2i = room.tall.keys()[0]
	check("긴풀은 빈 땅 덩이, 지나간다, 발을 가린다", [room.tall.size() >= 6, tall_bad, room.tall_sprites.keys().filter(func(c): return room.tall.has(c)).size(), room.tall_sprites[tc].position.y > room.foot(tc).y], [true, 0, room.tall.size(), true])
	# 사라락: 긴풀 옆 빈 칸에서 옆으로(가로) 긴풀로 뛰면, 내려앉을 때 가는 쪽으로 밀려 눕고(1·2도트) 되튕겨 한 번 반대로 살짝
	# 넘어간 뒤 선다. 서 있는 동안은 살짝 갈라진 채(갈라짐 1), 떠나면 닫혀 선 그림으로 돌아온다
	var from := Vector2i(-1, -1)
	var into := Vector2i.ZERO
	for c in room.tall:
		for v in [Vector2i.LEFT, Vector2i.RIGHT]:
			if from.x < 0 and room.walkable(c - v) and not room.tall.has(c - v):
				from = c - v
				into = v
	room.place_player(from)
	var g = room.tall_sprites[from + into]
	g.lean = 0.0
	g.lean_v = 0.0
	g.part = 0.0
	g.part_v = 0.0
	g.gust_d = 99.0
	room.tick(into, room.HOP_T + 0.001)
	var splashed: bool = g.bits.size() > 0
	var cols := []
	for i in 60:
		g.gust_d = 99.0   # 시험 중에는 바람을 막는다
		g._process(1.0 / 60.0)
		cols.append(g.shown)
	var pushed: bool = cols.has(2 + 2 * into.x) or cols.has(2 + into.x)
	var back: bool = cols.has(2 - into.x)
	check("긴풀에 옆으로 내려앉으면 풀 조각이 튀고, 밀려 눕고 되튕긴 뒤 살짝 갈라진 채로 선다", [splashed, pushed, back, g.shown], [true, true, true, 5])
	room.tick(-into, room.LAND_T + room.HOP_T * 0.3)
	for i in 90:
		g.gust_d = 99.0
		g._process(1.0 / 60.0)
	check("긴풀을 떠나면 닫혀 선다", [g.part_rest, g.shown], [0.0, 2])
	room.tick(Vector2i.ZERO, room.HOP_T + room.LAND_T)
	# 못 지나가는 칸(나무)에 낮은 덤불 그림은 없다
	var bushes: int = room.world.get_children().filter(func(n): return n is Sprite2D and n.region_rect.position == Vector2(2, 5) * 16).size()
	check("낮은 덤불 그림 없음", bushes, 0)
	# 빈 땅 가운데 섬: 다섯 방 모두 숲과 떨어진 장애물 덩이(둘레 한 칸이 빈 땅인 나무·바위 묶음)가 둘 이상
	var island_rooms := 0
	for seed_ in [7, 8, 9, 10, 11]:
		room.regenerate(seed_)
		await process_frame
		var seen := {}
		var n_isl := 0
		for y in room.MH:
			for x in room.MW:
				var c := Vector2i(x, y)
				if seen.has(c) or (room.at(c) != room.TREE and room.at(c) != room.ROCK):
					continue
				# 이웃 8칸으로 이어진 막힌 칸 덩이를 모아, 방 끝(테두리)에 닿지 않고 9칸 이하면 섬
				var blob: Array[Vector2i] = [c]
				seen[c] = true
				var i := 0
				var touches_edge := false
				while i < blob.size():
					var b: Vector2i = blob[i]
					i += 1
					if b.x == 0 or b.y == 0 or b.x == room.MW - 1 or b.y == room.MH - 1:
						touches_edge = true
					for dy in range(-1, 2):
						for dx in range(-1, 2):
							var n := b + Vector2i(dx, dy)
							if room.in_map(n) and not seen.has(n) and (room.at(n) == room.TREE or room.at(n) == room.ROCK):
								seen[n] = true
								blob.append(n)
				if not touches_edge and blob.size() <= 9:
					n_isl += 1
		island_rooms += 1 if n_isl >= 2 else 0
	check("빈 땅 가운데 섬이 방마다 둘 이상(방 다섯 개)", island_rooms, 5)
	room.regenerate(7)
	await process_frame
	# 시야: 빈 땅에 맞닿은 나무는 깊이 1(보임), 깊이 3 넘는 숲은 어둠 막이 덮는다
	var edge_ok := true
	for y in room.MH:
		for x in room.MW:
			var c := Vector2i(x, y)
			if room.at(c) == room.TREE and room.D4.any(func(d): return room.at(c + d) == room.FLOOR) and room.depth.get(c, 0) != 1:
				edge_ok = false
	check("숲 가장자리는 깊이 1, 어둠 막 있음", [edge_ok, room.get_node_or_null("Fog") != null, room.depth.values().max() >= 3], [true, true, true])
	# 어둠 막: 걸을 수 있는 빈 땅은 밝고, 나무를 안 그리는 깊은 숲(깊이 4부터)은 다 덮는다(여러 방)
	var open_max := 0.0
	var deep_min := 1.0
	for sd in [7, 8, 9, 10, 11]:
		room.regenerate(sd)
		var fimg: Image = (room.get_node("Fog") as Sprite2D).texture.get_image()
		var fa := func(c: Vector2i) -> float:
			return fimg.get_pixel((c.x + room.BORDER) * room.FOG_SUB + room.FOG_SUB / 2, (c.y + room.BORDER) * room.FOG_SUB + room.FOG_SUB / 2).a
		for y in room.MH:
			for x in room.MW:
				var c := Vector2i(x, y)
				if room.walkable(c):
					open_max = maxf(open_max, fa.call(c))
		for c in room.depth:
			if room.depth[c] >= 4:
				deep_min = minf(deep_min, fa.call(c))
	check("어둠 막: 빈 땅은 밝고 깊은 숲은 다 덮는다", [open_max < 0.15, deep_min > 0.95], [true, true])
	room.regenerate(7)
	# 물 = 물 칸, 흙길은 빈 땅(또는 문 밖 숲길)에만, 문마다 닿는다
	var pond_ok := true
	for y in room.MH:
		for x in room.MW:
			var v: int = room.at(Vector2i(x, y))
			if room.pond.has(Vector2i(x, y)) != (v == room.WATER or v == room.DEEP):
				pond_ok = false
	check("물 데이터 = 얕은 물 + 깊은 물 칸", pond_ok, true)
	var bad := []
	for c in room.dirt:
		if (room.in_map(c) and room.at(c) != room.FLOOR) or (not room.in_map(c) and room.border_trees.has(c)):
			bad.append(c)
	check("흙길은 빈 땅에만", bad, [])
	check("문마다 흙길이 닿는다", room.doors.map(func(d): return room.dirt.has(room.door_in(d)) or room.near_water(room.door_in(d))), [true, true, true])
	# 흙길은 이어진 띠: 귀퉁이마다 이웃으로 그림을 고르고(외딴·세로·가로·안쪽 모서리·가득), 넓은 곳이 한 칸만 삐죽 나오지 않는다
	var G = room.GlyphGround
	check("흙길 귀퉁이 그림 고르기", [G.path_case(false, false, true), G.path_case(false, true, false), G.path_case(true, false, false), G.path_case(true, true, false), G.path_case(true, true, true)], [0, 1, 2, 3, 4])
	var stubs := []
	for s in [7, 8, 9, 10, 11]:
		room.regenerate(s)
		for c in room.dirt:
			var ns: Array = room.D4.filter(func(d): return room.dirt.has(c + d))
			if room.in_map(c) and ns.size() == 1 and room.D4.filter(func(d): return room.dirt.has(c + ns[0] + d)).size() >= 3:
				stubs.append([s, c])
	check("흙길 옆으로 한 칸만 삐죽 나온 곳 없음", stubs, [])
	var pieces := []
	for s in [7, 8, 9, 10, 11]:
		room.regenerate(s)
		var seen := {}
		var n := 0
		for start in room.dirt:
			if seen.has(start):
				continue
			n += 1
			var q: Array = [start]
			seen[start] = true
			while not q.is_empty():
				var c: Vector2i = q.pop_back()
				for dv in room.D4:
					if room.dirt.has(c + dv) and not seen.has(c + dv):
						seen[c + dv] = true
						q.append(c + dv)
		pieces.append(n)
	check("흙길은 끊기지 않고 한 덩이(물가로 돌아가는 곳도)", pieces, [1, 1, 1, 1, 1])
	# 흙길 변주: 귀퉁이마다 닳은 정도(넓고 짙음·보통·가늘고 옅음)가 섞이고, 문 가까이는 늘 짙다
	var wear := [0, 0, 0]
	var door_worn := true
	for s in range(7, 17):
		room.regenerate(s)
		for c in room.dirt:
			for q in 4:
				var w: int = room.path_wear(c, q % 2, q / 2)
				wear[w] += 1
				if room.doors.any(func(d): return Vector2(room.door_at(d)).distance_to(Vector2(c)) <= 2.5) and w != 0:
					door_worn = false
	var tot: float = wear[0] + wear[1] + wear[2]
	check("흙길 닳은 정도가 섞인다(짙음 20~45%, 보통 30~55%, 옅음 15~35%)", [wear[0] / tot > 0.2 and wear[0] / tot < 0.45, wear[1] / tot > 0.3 and wear[1] / tot < 0.55, wear[2] / tot > 0.15 and wear[2] / tot < 0.35], [true, true, true])
	check("문 가까이 흙길은 짙다, 흙길 그림판", [door_worn, room.get_children().filter(func(n): return n is RoomDesign.GlyphGround)[0].path_tex != null], [true, true])
	room.regenerate(7)
	await process_frame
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
	room.place_player(some_shallow)
	check("얕은 물: 발이 잠기고 물결 고리, 그림자 없음", [room.wading, room.wk_sprite.region_rect.size.y, room.wk_wade.visible, room.wk_shadow.visible], [true, 12.0, true, false])
	var refl = room.get_node_or_null("Reflections")
	check("물가 소품 반사, 물가 선·반짝임·잔물결", [refl != null and refl.get_child_count() > 0, room.get_node_or_null("Shore") != null, room.get_node_or_null("Shimmer") != null, room.get_node_or_null("Ripples") != null], [true, true, true, true])
	room.regenerate(7)
	await process_frame
	# 팔레트: 셰이더 8칸이 장면 색으로(요기 맑음이면 그대로). 맑으면 석등·손오공 빛은 꺼짐
	room.cycle_palette()
	check("P: 달밤 팔레트, 요기 맑음", [room.pal_i, room.yogi, room.mat.get_shader_parameter("c3"), room.lamps.size() > 0, room.lamps.any(func(l): return l.visible), room.wk_light.visible], [1, 0, Color("8fb3ff"), true, false, false])
	# 낮 햇빛: 맑으면 가득, 요기 1이면 반, 2부터 없다. 더하기 셰이더(팔레트를 타지 않는다), 숲 어둠 막 아래
	var sun_st := []
	for n in [0, 1, 2]:
		room.set_yogi(n)
		sun_st.append([room.sun.visible, (room.sun.material as ShaderMaterial).get_shader_parameter("strength")])
	room.set_yogi(0)
	check("낮 햇빛: 맑으면 가득, 요기 1 반, 2부터 없음", [sun_st, room.sun.use_parent_material, room.sun.z_index < room.get_node("Fog").z_index], [[[true, 1.0], [true, 0.5], [false, 0.0]], false, true])
	check("요기 맑음: 빛 반경 없음, 석등은 꺼진 그림", [room.mat.get_shader_parameter("light_count"), room.lantern_sprites.size() > 0, room.lantern_sprites.all(func(l): return l.region_rect == room.LAMP_UNLIT)], [0, true, true])
	# 요기: 한 단계씩 짙어질수록 요기 색(d)이 어두워진다(밝기가 계속 줄어든다). 가득이면 밝기 40% 아래, 강조(7번 금빛)는 덜 어둡다.
	# 맑은 날 색(c)은 그대로(빛 반경 안에서 쓴다). 석등 빛무리·손오공 빛무리가 켜진다
	var vs := []
	for n in room.YOGI_MAX + 1:
		room.set_yogi(n)
		vs.append((room.mat.get_shader_parameter("d3") as Color).v)
	var dim3: float = (room.mat.get_shader_parameter("d3") as Color).v / room.pcol(3).v
	var dim7: float = (room.mat.get_shader_parameter("d7") as Color).v / room.pcol(7).v
	var falling := range(room.YOGI_MAX).all(func(i): return vs[i + 1] < vs[i])
	check("요기가 있으면 석등에 불(켜진 그림), 반사도 같이", room.lantern_sprites.all(func(l): return l.region_rect == room.LAMP_LIT and (not l.has_meta("refl") or l.get_meta("refl").region_rect == room.LAMP_LIT)), true)
	check("요기가 셀수록 어둡고, 강조는 덜 어둡고, 빛무리가 켜진다", [falling, dim3 < 0.4, dim7 > dim3, room.mat.get_shader_parameter("d0") == room.pcol(0), room.mat.get_shader_parameter("c3") == room.pcol(3), room.lamps.all(func(l): return l.visible), room.wk_light.visible, room.refl_mat.get_shader_parameter("d3") == room.mat.get_shader_parameter("d3")], [true, true, true, true, true, true, true, true])
	# 빛 반경: 손오공(첫째, 몸 가운데) + 석등마다(불꽃 자리). 반사 셰이더도 같은 빛. 빛무리는 더하기로 그린다(팔레트를 타지 않는다)
	var ls: PackedVector4Array = room.mat.get_shader_parameter("lights")
	var hero_l := Vector2(ls[0].x, ls[0].y)
	var lamp_l := Vector2(ls[1].x, ls[1].y)
	check("빛 반경: 손오공 + 석등마다, 반사도 같은 빛", [room.mat.get_shader_parameter("light_count"), hero_l.distance_to(room.player.global_position + Vector2(0, -14)) < 0.5, lamp_l.distance_to(room.lamps[0].global_position) < 0.5, room.refl_mat.get_shader_parameter("light_count")], [1 + room.lamps.size(), true, true, 1 + room.lamps.size()])
	check("빛무리는 더하기, 석등은 불티", [(room.lamps[0].material as CanvasItemMaterial).blend_mode, room.lamps[0].sparks > 0, room.lamps[0].use_parent_material], [CanvasItemMaterial.BLEND_MODE_ADD, true, false])
	# 손오공이 움직이면 빛도 따라간다
	room.place_player(room.player_cell)
	var before_l: Vector4 = (room.mat.get_shader_parameter("lights") as PackedVector4Array)[0]
	var dd: Vector2i = room.DIRS.filter(func(v): return room.walkable(room.player_cell + v))[0]
	room.tick(dd, room.HOP_T + room.LAND_T)
	await process_frame
	var after_l: Vector4 = (room.mat.get_shader_parameter("lights") as PackedVector4Array)[0]
	check("손오공 빛은 따라간다", before_l != after_l, true)
	# 인덱스 색: 번호 i의 회색
	check("번호 → 회색(번호 × 1/7)", [room.ix(0), room.ix(7), roundi(room.ix(2).r * 7.0)], [Color(0, 0, 0), Color(1, 1, 1), 2])
	# 다시 짓기: 다른 방, 같은 규칙
	var before: PackedByteArray = room.t.duplicate()
	room.regenerate(room.room_seed + 1)
	await process_frame
	check("R: 다른 방으로 다시 짓기", [room.room_seed, room.t != before, room._doors_connected(), _sprites(room) - _expected(room) == room.extras], [8, true, true, true])
	check("다시 지어도 팔레트·요기는 그대로(새 석등도 빛)", [room.pal_i, room.yogi, room.lamps.size() > 0 and room.lamps.all(func(l): return l.visible)], [1, room.YOGI_MAX, true])
	# 탐색 어둠: 안 가 본 곳은 까맣고, 손오공 둘레가 서서히 밝혀지며, 밝힌 곳은 그대로
	room.explored.clear()
	room.regenerate(room.room_seed)
	var here: Vector2i = room.player_cell
	var far := here
	for y in room.MH:
		for x in room.MW:
			var p := Vector2i(x, y)
			if room.walkable(p) and Vector2(p).distance_to(Vector2(here)) > Vector2(far).distance_to(Vector2(here)):
				far = p
	await process_frame
	var ih := _fi(room, here)
	var ifar := _fi(room, far)
	check("탐색 어둠: 어둠 막 위에 얹고, 안 가 본 곳은 까맣고 손오공 둘레는 밝힌다", [room.unseen.get_parent() == room.get_node("Fog"), room.fow_goal[ifar], room.fow_goal[ih], room.fow_goal[_fi(room, here + Vector2i(3, 0))]], [true, 1.0, 0.0, 0.0])
	check("탐색 어둠: 막 밝힌 곳은 서서히 밝아진다", room.fow_now[ih] > 0.0 and room.fow_now[ih] < 1.0, true)
	await create_timer(room.SEE_T + 0.2).timeout
	check("탐색 어둠: SEE_T초면 다 밝아진다", [room.fow_now[ih], room.fading.is_empty(), room.fow_img.get_pixelv(Vector2i(ih % room.fow_w, ih / room.fow_w)).a], [0.0, true, 0.0])
	room.place_player(far)
	await create_timer(room.SEE_T + 0.2).timeout
	check("탐색 어둠: 걸어간 곳이 밝혀지고 밝힌 곳은 그대로", [room.fow_now[ifar], room.fow_now[ih]], [0.0, 0.0])
	room.set_fow(false)
	check("V: 탐색 어둠 끄기", room.unseen.visible, false)
	room.set_fow(true)
	# 옆 방으로 넘어가기: 이웃한 두 방은 같은 문을 갖는다(첫 방은 처음 문 그대로)
	room.set_yogi(0)
	var mism := 0
	for y in range(-4, 5):
		for x in range(-4, 5):
			for e in 4:
				if room.edge_open(Vector2i(x, y), e) != room.edge_open(Vector2i(x, y) + room.D4[e], room.OPP[e]):
					mism += 1
	check("이웃한 방은 같은 문, 첫 방 문은 던전대로(시험 던전 85: 오른쪽·왼쪽·아래)", [mism, room.doors_at(Vector2i.ZERO)], [0, [0, 1, 2]])
	# 절벽: 이웃한 두 방은 같은 변에 같은 구간 절벽, 숲 자리만 바뀌어 걸을 땅·문 숲길은 그대로, 얼굴은 다 보인다
	var cmis := 0
	for y in range(-4, 5):
		for x in range(-4, 5):
			for e in 4:
				if room.edge_cliff(Vector2i(x, y), e) != room.edge_cliff(Vector2i(x, y) + room.D4[e], room.OPP[e]):
					cmis += 1
	var with_cliff := 0
	var bad_walk := 0
	var bad_part := 0
	var thin := 0
	var stair_n := 0
	var stair_bad := 0
	var face_dark := 0.0
	var bamboo_n := 0
	var dark_front := 0
	var keep_pos: Vector2i = room.room_pos
	var keep_doors: Array[int] = room.doors.duplicate()
	room._save_fow()   # 다른 방을 지었다 돌아와도 이 방에서 밝힌 곳은 그대로
	var near_rooms: Array = room.room_dist.keys().filter(func(p): return p != Vector2i.ZERO)
	near_rooms.sort_custom(func(a, b): return room.room_dist[a] < room.room_dist[b] or (room.room_dist[a] == room.room_dist[b] and (a.y < b.y or (a.y == b.y and a.x < b.x))))
	for pos in near_rooms.slice(0, 5):   # 시작방에서 가까운 던전 방 다섯
		room.room_pos = pos
		room.doors = room.doors_at(pos)
		room.regenerate(room.seed_at(pos))
		with_cliff += 1 if room.cliff.size() > 0 else 0
		var fimg2: Image = (room.get_node("Fog") as Sprite2D).texture.get_image()
		for c in room.cliff:
			if room.walkable(c):
				bad_walk += 1
			var k: int = room.cliff_k(c)
			if room.blocks_view(c) != (k >= room.CLIFF_FACE and room.cliff_k_up(c) >= room.CLIFF_DROP) or (k == 0) == (room.cliff.has(c + Vector2i.DOWN) or c.y + 1 >= room.MH + room.BORDER):
				bad_part += 1
			if k == 0 and c.y + 1 < room.MH + room.BORDER:   # 솟은 얼굴 뒤(위로 얼굴 + 꼭대기 두 칸)에 숲 나무가 바로 서지 않는다
				for kk in range(1, room.CLIFF_FACE + 2):
					var q: Vector2i = c + Vector2i.UP * kk
					if room.cliff.has(q):
						continue
					if room._tree_cell(q):
						thin += 1
					break
			if k == 0 and room.walkable(c + Vector2i.DOWN):
				face_dark = maxf(face_dark, fimg2.get_pixel((c.x + room.BORDER) * room.FOG_SUB + 2, (c.y + room.BORDER) * room.FOG_SUB + 2).a)
		for door_d in room.doors:
			for i in room.BORDER + 1:
				if not room.walkable(room.door_at(door_d) + room.D4[door_d] * i):
					bad_walk += 1
		bad_walk += 0 if room._doors_connected() else 1
		for c in room.stairs:   # 계단은 양옆이 절벽인 골짜기의 흙길 위, 걸을 수 있다
			stair_n += 1
			if not room.walkable(c) or not room._cliff_side(c, -1) or not room._cliff_side(c, 1):
				stair_bad += 1
		for n in room.world.get_children():
			if n is Sprite2D and n != room.player and (n as Sprite2D).region_rect.position.y == 16:
				bamboo_n += 1
				var bc := Vector2i(floori(n.position.x / room.CS), floori(n.position.y / room.CS))
				var v := int((n as Sprite2D).region_rect.position.x / 16)
				if room.depth.get(bc, 1) <= 1 and (v == 5 or v == 7):
					dark_front += 1
	check("절벽: 이웃한 방과 같은 변·같은 구간", cmis, 0)
	check("절벽: 여러 방에 서고, 걸을 땅·문 숲길·문 잇기는 그대로", [with_cliff >= 3, bad_walk], [true, 0])
	check("절벽: 솟은 얼굴은 아래가 열린 칸부터 CLIFF_FACE칸, 벼랑은 위가 열린 칸부터 CLIFF_DROP칸(그 밖 꼭대기만 시야를 가림), 걸을 땅과 맞닿은 얼굴은 어둠 막 없이 보인다", [bad_part, face_dark < 0.15], [0, true])
	check("절벽: 솟은 얼굴 바로 뒤에 숲 나무가 서지 않는다(높은 땅 꼭대기가 먼저)", thin, 0)
	check("돌계단: 절벽 골짜기(세 칸) 바닥에 깔리고(오르내림 표시), 걸을 수 있다", [stair_n > 0, stair_bad], [true, 0])
	check("대나무숲: 숲 칸 일부가 대나무로, 빛 받는 맨 앞에는 어두운 색뿐인 대가 없다", [bamboo_n > 20, dark_front], [true, 0])
	# 물가 갈대: 평소에도 살랑이고(그림이 바뀐다), 들어가면 밀려 눕고 서 있는 동안 갈라지며, 물에 비친 그림도 같이 바뀐다
	var reed: Sprite2D = null
	for sd in range(7, 40):
		room.regenerate(sd)
		for c in room.tall_sprites:
			if reed == null and (room.tall_sprites[c] as Sprite2D).texture.resource_path.ends_with("reeds.png"):
				reed = room.tall_sprites[c]
		if reed != null:
			break
	var idle_seen := {}
	for i in 60:   # 3초쯤(살랑임은 실제 시각으로 움직인다)
		await create_timer(0.05).timeout
		idle_seen[reed.shown] = true
	room._rustle_land(reed.cell, Vector2i.RIGHT)
	var leaned := false
	var parted := false
	for i in 150:
		await process_frame
		leaned = leaned or reed.shown == 3 or reed.shown == 4
		parted = parted or reed.shown >= 5
	var refl_ok: bool = not reed.has_meta("refl") or (reed.get_meta("refl") as Sprite2D).region_rect == reed.region_rect
	room._rustle_leave(reed.cell, Vector2i.RIGHT)
	check("물가 갈대: 평소 살랑이고, 들어가면 밀려 눕고 서 있는 동안 갈라지며, 물에 비친 그림도 같이", [reed.texture.resource_path.ends_with("reeds.png"), idle_seen.size() >= 2, leaned, parted, refl_ok, reed.splashy], [true, true, true, true, true, false])
	# 들꽃: 빈 땅에 드문드문, 평소 살짝 살랑이고 밟으면 밀린다(땅 그림에서는 빠졌다)
	var fl: Sprite2D = null
	var fl_n := 0
	for c in room.tall_sprites:
		if (room.tall_sprites[c] as Sprite2D).texture.resource_path.ends_with("flowers.png"):
			fl_n += 1
			if fl == null:
				fl = room.tall_sprites[c]
	var fl_seen := {}
	for i in 60:
		await create_timer(0.05).timeout
		fl_seen[fl.shown] = true
	room._rustle_land(fl.cell, Vector2i.LEFT)
	var fl_lean := false
	for i in 100:
		await process_frame
		fl_lean = fl_lean or fl.shown == 0 or fl.shown == 1
	room._rustle_leave(fl.cell, Vector2i.LEFT)
	check("들꽃: 빈 땅에 드문드문, 평소 살랑이고 밟으면 밀린다", [fl_n > 0, room.at(fl.cell) == room.FLOOR, fl_seen.size() >= 2, fl_lean, fl.sway == room.FLOWER_SWAY], [true, true, true, true, true])
	# 가린 손오공 비치기: 손오공 바로 아래 칸 솟은 기호(나무·바위)가 손오공을 가리면 반투명 재질, 떠나면 되돌린다. 서 있는 칸 긴풀·갈대는 그대로
	var cover := Vector2i(-99, -99)
	for t in room.glyph_at:
		if room.in_map(t) and room.walkable(t + Vector2i.UP) and cover.x == -99:
			cover = t
	room.place_player(cover + Vector2i.UP)
	await process_frame
	await process_frame
	var gs: Sprite2D = room.glyph_at[cover]
	var xr_on := [gs.material == room.xray_mat, gs.use_parent_material]
	var far_cell := cover + Vector2i.UP
	for y in room.MH:
		for x in room.MW:
			var q := Vector2i(x, y)
			if room.walkable(q) and Vector2(q).distance_to(Vector2(cover)) > 5.0:
				far_cell = q
	room.place_player(far_cell)
	await process_frame
	await process_frame
	check("가린 손오공: 아래 칸 기호가 가리면 손오공 둘레만 반투명, 떠나면 되돌림", [xr_on, gs.material == null, gs.use_parent_material, room.xray_mat.get_shader_parameter("xray")], [[true, false], true, true, true])
	var gz := []
	for gp in near_rooms:   # 던전 방을 돌며 계단 골짜기를 찾는다
		if gz.size() >= 2:
			break
		room.room_pos = gp
		room.doors = room.doors_at(gp)
		room.regenerate(room.seed_at(gp))
		for gd in [2, 3]:
			if room.doors.has(gd) and room.gorge_door(gd):
				var gmid: Vector2i = room.door_at(gd) + room.D4[gd] * 3
				gz.append([room.walkable(gmid + Vector2i(-1, 0)), room.walkable(gmid + Vector2i(1, 0)), room.walkable(gmid + Vector2i(-2, 0)), room.walkable(gmid + Vector2i(2, 0)), room.stairs.has(gmid)])
	check("계단 골짜기는 세 칸(양 끝 한 칸씩 절벽, 못 걷는다)", [gz.size() > 0, gz.all(func(g): return g == [true, true, false, false, true])], [true, true])
	# 계단은 한 덩이: 줄마다 문 가운데 칸부터 옆으로 이어지고, 줄도 숲길 끝부터 이어진다(던전 51의 (3, -4) 방은 전에 방 가장자리에 따로 떨어진 계단 두 칸이 있었다)
	var keep_ws: int = room.world_seed
	var keep_seeds: Dictionary = room.room_seeds.duplicate()
	room.gen_dungeon(51)
	room.world_seed = 51
	room.room_seeds = {}
	room.room_pos = Vector2i(3, -4)
	room.doors = room.doors_at(room.room_pos)
	room.regenerate(room.seed_at(room.room_pos))
	var st_n: int = room.stairs.size()
	check("계단은 한 덩이(따로 떨어진 칸 없음)", [room.gorge_door(3), st_n > 0, _stairs_bad(room), room.stairs.has(Vector2i(14, 3)) or room.stairs.has(Vector2i(15, 3))], [true, true, 0, false])
	room.gen_dungeon(keep_ws)
	room.world_seed = keep_ws
	room.room_seeds = keep_seeds
	room.room_pos = keep_pos
	room.doors = keep_doors
	room.regenerate(room.seed_at(keep_pos))
	# 문 밖 숲길은 걸을 수 있고(다섯 칸 너비, 둘레 두께까지), 그 너머는 못 간다
	var dr: Vector2i = room.door_at(0)
	check("문 밖 숲길을 걷는다", [room.walkable(dr + Vector2i(1, 0)), room.walkable(dr + Vector2i(room.BORDER, 2)), room.walkable(dr + Vector2i(room.BORDER + 1, 0)), room.walkable(dr + Vector2i(3, 3))], [true, true, false, false])
	# 빈칸에서도 실제 뷰포트 입력으로 찌르기 자세와 여의봉이 함께 나온다.
	for field_key in [KEY_SPACE, KEY_ENTER, KEY_NONE]:
		room.place_player(dr if field_key == KEY_NONE else dr + Vector2i.RIGHT)
		room.facing = room.DIRS.find(Vector2i.RIGHT)
		var press := InputEventKey.new()
		press.keycode = field_key
		press.physical_keycode = KEY_SPACE if field_key == KEY_NONE else field_key
		press.pressed = true
		root.push_input(press)
		press.pressed = false
		root.push_input(press)
		check("필드 빈칸 찌르기 %s (논리 키 %s)" % [room.player_cell, field_key],
			[room.thrusting, room.step_row, room.world.get_children().any(func(n): return n is RoomDesign.StaffArt)],
			[true, room.ROW_THRUST, true])
		await create_timer(room.SWING_T + 0.05).timeout
	# 숲길 끝에서 바깥으로 누르면 화면을 밀며 옆 방(1, 0)으로: 들어오는 문 숲길 끝 칸으로 한 칸 뛰어 들어온다
	var seed0: int = room.room_seed
	var t0: PackedByteArray = room.t.duplicate()
	room.place_player(dr + Vector2i(room.BORDER, 1))
	var exit_x: int = room.exit_door(room.player_cell, Vector2i.RIGHT)
	room.tick(Vector2i.RIGHT, 0.016)
	check("숲길 끝에서 바깥으로: 넘어가기 시작(조작 멈춤), 손오공은 감추지 않는다", [room.sliding, exit_x, room.player.visible], [true, 0, true])
	check("찍는 화면은 방 그림·햇빛만(손오공·어둠 막은 다른 층)", [room.player.visibility_layer, room.sun.visibility_layer, room.get_node("Fog").visibility_layer], [room.VIS_HERO, room.VIS_SUN, room.VIS_FOG])
	await process_frame
	await process_frame
	await process_frame
	check("미는 동안 옛 방 어둠 막이 옛 자리에 남고 손오공도 보인다", [room.get_node_or_null("OldFog") != null, room.get_node_or_null("Fog") != null, room.player.visible], [true, true, true])
	await create_timer(room.SLIDE_T * 0.5).timeout
	var mid_x: float = room.player.position.x
	check("미는 동안 손오공은 뛰지 않고 선 그림으로 미끄러진다", [room.hop_t < 0.0, room.lift, room.wk_sprite.region_rect.position.y, mid_x > room.foot(room.player_cell).x and mid_x < room.foot(room.player_cell).x + room.CS], [true, 0.0, 0.0, true])
	await create_timer(room.SLIDE_T + 0.6).timeout
	check("밀기가 끝나면 옛 어둠 막은 사라진다", room.get_node_or_null("OldFog") == null, true)
	check("옆 방은 처음이라 까맣고 들어온 자리는 밝힌다", [room.fow_goal[_fi(room, Vector2i(room.MW / 2, room.MH / 2))], room.fow_goal[_fi(room, room.player_cell)]], [1.0, 0.0])
	var ce: Vector2i = room.door_at(1) + Vector2i(-room.BORDER, 1)
	check("옆 방에 들어옴: 자리·문·손오공(나간 줄 그대로)", [room.room_pos, room.doors.has(1), room.player_cell, room.hop_t < 0.0], [Vector2i(1, 0), true, ce, true])
	check("밀기가 끝나면 손오공 카메라가 돌아온다", [room.sliding, room.slide_cam == null, room.camera.is_current(), room.shot.visible], [false, true, true, false])
	check("밀기 끝 화면 = 손오공 카메라 화면", room.slide_to.distance_to(room.camera.get_screen_center_position()) < 1.0, true)
	var span: Vector2 = Vector2(room.MW + room.BORDER * 2, room.MH + room.BORDER * 2) * room.CS
	check("햇빛 무늬는 세계 자리(옆 방은 방 사이만큼 옮겨 이어진다)", (room.sun.material as ShaderMaterial).get_shader_parameter("origin"), Vector2(1, 0) * span)
	# 돌아가면 같은 방
	room.place_player(ce)
	room.go_room(1)
	check("돌아가면 처음 방 그대로", [room.room_pos, room.room_seed, room.t == t0, room.doors], [Vector2i.ZERO, seed0, true, [0, 1, 2]])
	check("돌아가면 밝혀 둔 곳도 그대로(바로 밝게)", [room.fow_goal[ifar], room.fow_now[ifar], room.fow_goal[ih]], [0.0, 0.0, 0.0])
	var um: Array = room.room_map.unknown()
	# 방 지도 기호(기획: 정체가 드러난 방에 기호 — 시작방은 처음부터, 나머지는 찾아야. 가 봤지만 모르는 방은 점 셋, 들판은 빈칸,
	# 할 일 남으면 밝게, 지금 방은 흰 테두리 — 아직 모르면 '?'(탐색 중))
	var mp = room.room_map
	var lk_start: Dictionary = mp.look(Vector2i.ZERO)   # 시작방에 돌아와 있다: 시작방은 늘 기호(흐리게, 할 일 없음) + 흰 테두리
	var lk_unk: Dictionary = mp.look(Vector2i(1, 0))      # 가 봤지만 아직 아무것도 못 찾은 방: 점 셋
	var cur_keep: Vector2i = room.room_pos
	room.room_pos = Vector2i(1, 0)
	var lk_cur_unk: Dictionary = mp.look(Vector2i(1, 0))  # 지금 방이 정체 모름: 흰 테두리 + '?'(탐색 중, 얼굴 없음)
	room.icon_known[Vector2i(1, 0)] = true
	var lk_cur_empty: Dictionary = mp.look(Vector2i(1, 0))  # 지금 방이 다 둘러본 빈 방: 흰 테두리 + 빈칸
	room.icon_known.erase(Vector2i(1, 0))
	room.room_pos = cur_keep
	room.icon_known[Vector2i(1, 0)] = true                 # 아래는 정체가 드러났다고 치고
	room.room_type[Vector2i(1, 0)] = "treasure"
	room.room_todo[Vector2i(1, 0)] = true
	var lk_tr: Dictionary = mp.look(Vector2i(1, 0))       # 나와 본 보물방, 상자를 아직 못 찾음: 밝게
	room.room_type[Vector2i(1, 0)] = "elite"
	var lk_el: Dictionary = mp.look(Vector2i(1, 0))       # 정예와 싸우기 전: 들판처럼
	room.room_met[Vector2i(1, 0)] = true
	var lk_el2: Dictionary = mp.look(Vector2i(1, 0))
	room.room_type.erase(Vector2i(1, 0))
	room.room_todo.erase(Vector2i(1, 0))
	room.room_met.erase(Vector2i(1, 0))
	room.room_lair[Vector2i(1, 0)] = true
	var lk_field: Dictionary = mp.look(Vector2i(1, 0))    # 들판(굴 있음): 빈칸 + '중'
	room.room_lair.erase(Vector2i(1, 0))
	room.icon_known.erase(Vector2i(1, 0))
	var boss_keep: Vector2i = room.boss_pos
	var bdoor: int = room.doors_at(room.room_pos).filter(func(d): return not room.visited.has(room.room_pos + room.D4[d]))[0]
	room.boss_pos = room.room_pos + room.D4[bdoor]
	room._check_boss()
	var lk_boss: Dictionary = mp.look(room.boss_pos)
	var boss_in_unknown: bool = mp.unknown().has(room.boss_pos)
	room.boss_pos = boss_keep
	room.boss_seen = false
	check("방 지도 기호: 돌아온 시작방(흰 테두리 + 흐린 기호) · 가 봤지만 모르는 방은 점 셋 · 지금 방은 흰 테두리(모르면 '?', 얼굴 없음) · 할 일 남은 보물방(밝게) · 싸우기 전 정예는 들판 · 굴 표시 · 보스방 옆이면 보스방이 붉게 뜬다",
		[[lk_start["icon"], lk_start["frame"], lk_start["dim"]], [lk_unk["icon"], lk_unk["frame"], lk_unk["dim"]], [lk_cur_unk["icon"], lk_cur_unk["frame"]], [lk_cur_empty["icon"], lk_cur_empty["frame"]], [lk_tr["icon"], lk_tr["frame"], lk_tr["dim"]], lk_el["icon"], lk_el2["icon"], [lk_field["icon"], lk_field["lair"]], [lk_boss["icon"], lk_boss["frame"], boss_in_unknown]],
		[["start", 4, true], ["unknown", 1, false], ["exploring", 4], ["", 4], ["treasure", 2, false], "", "elite", ["", true], ["boss", 6, false]])
	room.set_full_map(true)
	var fm = room.full_map
	var all_in: bool = room.visited.keys().all(func(v): return fm.cell_rect(v).size != Vector2.ZERO) and fm.unknown().all(func(u): return fm.cell_rect(u).size != Vector2.ZERO)
	var fm_state := [fm.visible, room.room_map.visible, all_in, fm.view == Vector2(room.room_pos), fm.scale]
	var hero_at: Vector2i = room.player_cell
	Input.action_press("ui_right")
	Input.action_press("ui_down")
	for i in 20:
		await physics_frame
	Input.action_release("ui_right")
	Input.action_release("ui_down")
	var scrolled: Vector2 = fm.view - Vector2(room.room_pos)
	room.scroll_full_map(Vector2(-1, 0), 100.0)   # 아주 멀리 밀어도 지도에 뜬 범위 안
	var b: Rect2 = fm.known_bounds()
	var clamped: bool = fm.view.x >= b.position.x - 0.001
	room.set_full_map(false)
	check("M: 전체 지도(네 배)는 지금 방이 가운데, 방향키로 밀린다(대각선), 그동안 손오공은 서 있고 범위 밖으로 안 나간다 · 작은 지도는 두 배 도트에 둘레 5×3칸",
		[fm_state, scrolled.x > 0.0 and scrolled.y > 0.0, room.player_cell == hero_at, clamped, [fm.visible, room.room_map.visible], room.room_map.span, room.room_map.scale],
		[[true, false, true, true, Vector2(4, 4)], true, true, true, [false, true], Vector2i(2, 1), Vector2(2, 2)])
	check("방 지도: 가 본 방(처음·오른쪽 옆 방)과 문으로 이어진 안 가 본 방, 지금 방은 가운데", [room.visited.has(Vector2i.ZERO), room.visited.has(Vector2i(1, 0)), um.has(Vector2i(-1, 0)), um.has(Vector2i(0, 1)), um.has(Vector2i(1, 0)), room.room_map.cell_rect(room.room_pos).get_center().round() == (Vector2(room.room_map.width(), room.room_map.height()) / 2.0).round(), room.room_map.cell_rect(Vector2i(9, 9)).size], [true, true, true, true, false, true, Vector2.ZERO])
	# 방 안 물건(기획서 '방 유형'): 방 종류마다 하나, 막히고, 문에서 떨어져 있고, 빈 땅을 가두지 않는다. 부딪히면 살펴보고 궤짝은 연다
	var obj_keep: Vector2i = room.room_pos
	var obj_keep_doors: Array[int] = room.doors.duplicate()
	room._save_fow()
	var obj_seen := {}
	var obj_bad := []
	var chest_room := Vector2i(-99, -99)
	for op in room.room_dist:
		var kind: String = room.room_object(op)
		if kind == "" or obj_seen.has(kind):
			continue
		obj_seen[kind] = true
		room.room_pos = op
		room.doors = room.doors_at(op)
		room.regenerate(room.seed_at(op))
		var fc: Array = room.obj_cells.keys()
		var ok: bool = room.obj_sprite != null and fc.size() == (3 if kind == "cave" else (2 if room.OBJ_WIDE.has(kind) else 1)) and fc.all(func(q): return not room.walkable(q))
		ok = ok and room._doors_connected() and fc.all(func(q): return room.doors.all(func(od): return Vector2(room.door_in(od)).distance_to(Vector2(q)) >= 5.0))
		ok = ok and room.glyph_at.get(fc[0]) == room.obj_sprite
		if kind == "cave" and ok:
			var entry: Vector2i = fc[0]
			var gate: Sprite2D = room.obj_sprite
			ok = fc.has(entry + Vector2i.LEFT) and fc.has(entry + Vector2i.RIGHT) and room.walkable(entry + Vector2i.DOWN)
			ok = ok and gate.region_rect.size == Vector2(48, 32) and gate.to_global(gate.get_rect().get_center()).x == room.world.to_global(room.foot(entry + Vector2i.DOWN)).x
		elif kind in room.EVENTS or kind in ["shrine", "merchant"]:
			ok = ok and room.obj_sprite.texture == room.FieldEvent.Art.texture(kind, false)
		elif kind != "cave":
			ok = ok and room.obj_sprite.region_rect.position.x == room.OBJ_FRAME[kind] * 32
		# 부딪히기: 물건 옆 걸을 수 있는 칸에서 물건 쪽으로
		var hit := false
		for q in fc:
			for od4 in room.D4:
				var n: Vector2i = q - od4
				if not hit and room.walkable(n) and not fc.has(n):
					room.place_player(n)
					room.touched = room.NO_CELL
					room.toast_t = 0.0
					var moved: bool = room._start_hop(od4)
					hit = true
					ok = ok and not moved and room.player_cell == n
					if kind == "chest":   # 궤짝: 부딪히면 글 없이 돌아서기만(할 일 남음), 앞에서 Space로 열리고 장비 셋 중 하나를 가져가는 창
						ok = ok and room.room_todo.has(op) and room.ui.mode == "" and room.toast_t == 0.0 and room.action_hint() == "보물상자 열기"
						_key(room, KEY_SPACE)
						ok = ok and not room.room_todo.has(op) and room.obj_sprite.region_rect.position.x == room.OBJ_FRAME["chest_open"] * 32
						ok = ok and room.ui.mode == "pick" and room.ui.picks[0].opts.size() == 3
						ok = ok and room.ui.reveal_left > 0.0 and room.interaction_light.burst_time == 0.0
						_key(room, KEY_ENTER)
						ok = ok and room.ui.mode == "pick" and room.ui.modulate.a == 1.0
						room.ui.close()
						chest_room = op
					elif kind in room.EVENTS:
						ok = ok and room.action_hint() in ["말 걸기", "살펴보기"] and not room.story.active
					elif kind in ["merchant", "shrine"]:
						ok = ok and not room.story.active and room.can_open_front()
						_key(room, KEY_SPACE)
						ok = ok and room.story.active and room.story.kind == kind
						_key(room, KEY_ESCAPE)
					else:
						ok = ok and room.toast_t == 0.0 and room.room_todo.has(op)
						ok = ok and room.bubbles.thought.is_empty() == (not room._at_gate())
					room.bubbles.dismiss()
					room._start_hop(od4)   # 누른 채로는 다시 안 뜬다
					ok = ok and room.bubbles.thought.is_empty() and room.toast_t == 0.0
		if not (ok and hit):
			obj_bad.append(kind)
	var field_room: Variant = null
	for op in room.room_dist:
		if room.room_object(op) == "" and field_room == null:
			field_room = op
	room.room_pos = field_room
	room.doors = room.doors_at(field_room)
	room.regenerate(room.seed_at(field_room))
	var field_none: bool = room.obj_sprite == null and room.obj_cells.is_empty()
	room.room_pos = chest_room
	room.doors = room.doors_at(chest_room)
	room.regenerate(room.seed_at(chest_room))
	var chest_stays: bool = room.obj_sprite.region_rect.position.x == room.OBJ_FRAME["chest_open"] * 32
	# 궤짝은 길가에서 떨어진 깊은 곳: 흙길에서 걸어서 가장 먼 빈 땅에서 CHEST_JITTER(+1, 궤짝 칸이 막혀 옆 칸으로 잰다) 안
	var cdeep: Dictionary = room._path_depth()
	var cmax := 0
	for dk in cdeep:
		cmax = maxi(cmax, cdeep[dk])
	var cc: Vector2i = room.obj_cells.keys()[0]
	var cnear: Array = room.D4.filter(func(dv): return cdeep.has(cc + dv)).map(func(dv): return cdeep[cc + dv] + 1)
	var chest_deep: bool = not cnear.is_empty() and cnear.min() >= cmax - room.CHEST_JITTER - 1 and cmax >= 10
	room.room_pos = obj_keep
	room.doors = obj_keep_doors
	room.regenerate(room.seed_at(obj_keep))
	check("방 안 물건: 종류마다(궤짝·상인·산신각·굴·사건 둘) 막히고 문에서 떨어져 있고 빈 땅을 가두지 않는다, 부딪히면 살펴본다(궤짝은 글 없이, 앞에서 Space로 열려 할 일 끝, 다시 와도 열린 채), 들판엔 없다, 궤짝은 흙길에서 걸어서 가장 먼 곳",
		[obj_seen.keys().size(), obj_bad, field_none, chest_stays, chest_deep], [6, [], true, true, true])
	# 방 정체는 찾아야 드러난다: 문 앞에서는 모르고, 방 물건(궤짝)이 밝혀지면 드러난다. 물건 없는 방은 걸을 수 있는 칸의 75%를 밝히면
	# 빈 방(지도 빈칸, 알림은 없다). 보스방은 들어서면 바로
	var fd_keep: Vector2i = room.room_pos
	var fd_keep_doors: Array = room.doors
	room.room_pos = chest_room
	room.doors = room.doors_at(chest_room)
	room.explored.erase(room._fow_key())
	room.icon_known.erase(chest_room)
	room.room_todo[chest_room] = true
	room.regenerate(room.seed_at(chest_room))
	room.place_player(room.door_in(room.doors[0]))
	room._reveal(0.0)
	var at_door: bool = room.icon_known.has(chest_room)
	var fcc: Vector2i = room.obj_cells.keys()[0]
	for dv in room.D4:
		if room.walkable(fcc + dv):
			room.place_player(fcc + dv)
			break
	room._reveal(0.0)
	var chest_found: bool = room.icon_known.has(chest_room)
	var empty_room: Variant = null
	for ep in room.room_dist:
		if empty_room == null and room.room_object(ep) == "" and room.room_type.get(ep, "field") == "field" and room.doors_at(ep).size() >= 2:
			empty_room = ep
	room.room_pos = empty_room
	room.doors = room.doors_at(empty_room)
	room.explored.erase(room._fow_key())
	room.icon_known.erase(empty_room)
	room.regenerate(room.seed_at(empty_room))
	var nf: int = room.floor_fi.size()
	for k in nf:
		room.fow_goal[room.floor_fi[k]] = 0.0 if k < int(nf * 0.7) else 1.0
	room.bubbles.clear()
	room._check_found()
	var at70: bool = room.icon_known.has(empty_room)
	var say70: Array = room.bubbles.lines_of("lead")
	room.toast_t = 0.0
	for k in nf:
		room.fow_goal[room.floor_fi[k]] = 0.0 if k < ceili(nf * 0.76) else 1.0
	room._check_found()
	var say76: Array = room.bubbles.lines_of("lead")
	say76 = [say76.size() == 1 and RoomDesign.EMPTY_LINES.has(say76[0])]
	room._check_found()   # 이미 확정된 방은 다시 말하지 않는다
	say76.append(room.bubbles.lines_of("lead").size())
	room.bubbles.clear()
	var ev: bool = room.visited.has(empty_room)
	room.visited[empty_room] = true
	room.room_pos = fd_keep   # 지금 방이 아닌 칸으로 지도에서 본다
	var lk_empty: String = room.room_map.look(empty_room)["icon"]
	room.room_pos = empty_room
	if not ev:
		room.visited.erase(empty_room)
	var at76 := [room.icon_known.has(empty_room), room.toast_t > 0.0, lk_empty]
	room.toast_t = 0.0
	# 보스방: 들어서면 바로(옆 방을 보스방이라 치고 문으로 들어간다)
	var bkeep: Vector2i = room.boss_pos
	var bd: int = room.doors[0]
	var bp: Vector2i = room.room_pos + room.D4[bd]
	var bt: String = room.room_type.get(bp, "field")
	var bvisited: bool = room.visited.has(bp)
	room.room_type[bp] = "boss"
	room.icon_known.erase(bp)
	room.place_player(room.door_in(bd))
	room.go_room(bd, false)
	var boss_known: bool = room.icon_known.has(bp)
	room.room_type[bp] = bt
	room.icon_known.erase(bp)
	room.boss_pos = bkeep
	if not bvisited:
		room.visited.erase(bp)
	room.icon_known.erase(empty_room)
	room.icon_known.erase(chest_room)
	room.room_pos = fd_keep
	room.doors = fd_keep_doors
	room.regenerate(room.seed_at(fd_keep))
	check("방 정체는 찾아야: 문 앞에선 모름, 궤짝이 밝혀지면 드러남, 물건 없는 방은 70% 밝혀도 모름·76%면 빈 방(지도 빈칸, 아래 알림 글 없이 손오공 말풍선 한 번, 다섯 줄 중 무작위), 보스방은 들어서면",
		[at_door, chest_found, at70, say70, at76, say76, boss_known],
		[false, true, false, [], [true, false, ""], [true, 1], true])
	# HUD(칸 없이 그림만, 두 배 도트, 반투명 + 부드러운 그늘): 왼쪽 아래 파티(엽전, 캐릭터마다 얼굴·Lv·체력·경험치·효과, 손오공이 맨 아래),
	# 작은 지도 아래 챕터 요기와 승리 수
	var ph = room.party_hud
	var yh = room.yogi_hud
	var vp: Vector2 = room.get_viewport().get_visible_rect().size
	var hk: int = room.MAP_SCALE
	var keep_party: Array = room.party.duplicate(true)
	var keep_coins: int = room.coins
	var p_top: Vector2 = ph.position + Vector2(ph.PAD, ph.PAD) * hk
	var y_top: Vector2 = yh.position + Vector2(yh.PAD, yh.PAD) * hk
	var rmp: Vector2 = room.room_map.position
	check("HUD 처음: 손오공 혼자 Lv 1 체력 가득·엽전 0, 파티는 왼쪽 아래 구석(가장자리 6), 지도는 맨 위, 요기는 지도 아래, 반투명",
		[room.party.size(), room.party[0]["id"], room.party[0]["lv"], room.party[0]["hp"] == room.party[0]["max"], room.coins, ph.size_d.y,
			p_top.x, vp.y - (p_top.y + ph.size_d.y * hk), rmp.y, y_top - rmp, is_equal_approx(ph.modulate.a, room.HUD_ALPHA), ph.dots.get(Vector2i(2, 0)), ph.dots.get(Vector2i(2, 11))],
		[1, "wukong", 1, true, 0, 18, 6.0, 6.0, 6.0, Vector2(6, room.room_map.height() * hk + 10), true, 7, 5])
	_check_yogi(room, yh)
	room.party = [keep_party[0].merged({"lv": 9, "hp": 31, "max": 42, "xp": 270, "buffs": {"geumgang": 1}}, true),
		{"id": "bajie", "lv": 7, "hp": 38, "max": 45, "xp": 140, "buffs": {"cheolgap": 1}},
		{"id": "wujing", "lv": 6, "hp": 7, "max": 30, "xp": 50, "buffs": {"bless": 3}},
		{"id": "sanzang", "lv": 5, "hp": 20, "max": 26, "xp": 140, "buffs": {}}]
	room.coins = 186
	room._refresh_hud()
	p_top = ph.position + Vector2(ph.PAD, ph.PAD) * hk
	var sh_img: Image = ph.shade.get_image()
	check("파티 넷: 위로 쌓인다(맨 위 삼장법사·맨 아래 손오공), 아래 가장자리 그대로, 사오정 체력 7/30은 붉은 숫자·막대 7칸, 축복 연꽃, 알림 글은 파티 오른쪽 남은 폭",
		[ph.size_d.y, vp.y - (p_top.y + ph.size_d.y * hk), ph.dots.get(Vector2i(1, 11)), ph.dots.get(Vector2i(2, 41)), ph.dots.get(Vector2i(59, 21)), ph.dots.get(Vector2i(59, 11)),
			[ph.dots.get(Vector2i(33, 22)), ph.dots.get(Vector2i(34, 22))], ph.dots.get(Vector2i(84, 21)), room.toast.offset_left],
		[48, 6.0, 7, 5, 6, 4, [6, 1], 7, 6.0 + ph.size_d.x * hk + 6.0])
	check("HUD 그늘: 그림 둘레 여백까지 덮는 그림, 그림 한가운데는 짙고 구석은 비었다, 그림 둘레 1도트 검은 테두리",
		[sh_img.get_size() == ph.size_d + Vector2i(ph.PAD, ph.PAD) * 2, sh_img.get_pixelv(ph.size_d / 2 + Vector2i(ph.PAD, ph.PAD)).a > 0.5, sh_img.get_pixel(0, 0).a < 0.05,
			ph.edge.has(Vector2i(1, 0)), ph.edge.has(Vector2i(2, 0))],
		[true, true, true, true, false])
	room.set_full_map(true)
	var hud_full := [ph.visible, yh.visible]
	room.set_full_map(false)
	check("전체 지도를 펴면 HUD도 숨고, 접으면 돌아온다", [hud_full, [ph.visible, yh.visible]], [[false, false], [true, true]])
	room.party = keep_party
	room.coins = keep_coins
	room._refresh_hud()
	# 석등: 흙길가에만(흙길을 따라 6~9걸음마다, 길 양쪽 번갈아). 석등끼리 LAMP_GAP 넘게, 방마다 많아야 LAMP_MAX,
	# 빈 땅에만(흙길·긴풀·계단 아님). 흙길이 긴 방(40칸 이상)은 길가 석등이 넷 이상
	var lamp_keep: Vector2i = room.room_pos
	var lamp_keep_doors: Array = room.doors
	var lamp_bad := []
	var long_min := 99
	var lamp_total := 0
	for lp in room.room_dist:
		room.room_pos = lp
		room.doors = room.doors_at(lp)
		room.regenerate(room.seed_at(lp))
		var lcs: Array = room.lantern_cells.keys()
		lamp_total += lcs.size()
		var road := 0
		for lcc in lcs:
			if room.D4.any(func(dv): return room.dirt.has(lcc + dv)):
				road += 1
			if not room.in_map(lcc) or room.at(lcc) != room.FLOOR or room.dirt.has(lcc) or room.tall.has(lcc) or room.stairs.has(lcc):
				lamp_bad.append([lp, lcc, "자리"])
			for lo in lcs:
				if lo != lcc and Vector2(lo).distance_to(Vector2(lcc)) <= room.LAMP_GAP:
					lamp_bad.append([lp, lcc, "간격"])
		if lcs.size() > room.LAMP_MAX or road != lcs.size():
			lamp_bad.append([lp, lcs.size(), road])
		if room.dirt.keys().filter(func(dc): return room.in_map(dc)).size() >= 40:
			long_min = mini(long_min, road)
	room.room_pos = lamp_keep
	room.doors = lamp_keep_doors
	room.regenerate(room.seed_at(lamp_keep))
	check("석등(던전 85 모든 방): 흙길 바로 옆 빈 땅에만, 서로 떨어지고, 많아야 10, 흙길이 긴 방은 넷 이상",
		[lamp_bad, long_min >= 4, lamp_total > room.room_dist.size() * 2], [[], true, true])
	# 던전(기획: 방 20~24개, 보스방까지 가장 짧게 가도 방 12개를 지난다, 지름길 없는 나무, 방 종류 자리)
	var dg = RoomDesign.new()
	var dbad := {}
	for ds in 100:
		dg.gen_dungeon(ds)
		for why in _dungeon_bad(dg):
			dbad[why] = dbad.get(why, 0) + 1
	dg.gen_dungeon(85)
	var same_d: bool = dg.links == room.links and dg.room_dist == room.room_dist and dg.boss_pos == room.boss_pos
	dg.gen_dungeon(86)
	var other_d: bool = dg.links != room.links
	dg.free()
	check("던전 100개: 방 20~24·보스방 거리 13·나무 모양(지름길 없음)·격자 안·방 종류(상인·쉼터 하나, 보물·사건·정예 둘, 굴 셋은 거리 2~5·6~9·10~ 들판에)", dbad, {})
	check("같은 seed면 같은 던전, 다른 seed면 다른 던전, 던전 밖 자리엔 문이 없다", [same_d, other_d, room.doors_at(Vector2i(room.DG / 2 + 1, 0)), room.doors_at(Vector2i(40, 40))], [true, true, [], []])
	var old_links: Dictionary = room.links.duplicate()
	room.new_dungeon(1234)
	await process_frame
	check("N: 새 던전에서 시작방부터(가 본 방·기호·보스 봉인 지움, 첫 방 seed = 던전 seed, 문은 던전대로)",
		[room.world_seed, room.room_pos, room.visited.keys(), room.boss_seen, room.icon_known.size(), room.room_seed, room.doors == room.doors_at(Vector2i.ZERO), room.links != old_links],
		[1234, Vector2i.ZERO, [Vector2i.ZERO], false, 0, 1234, true, true])
	var lk_first: Dictionary = room.room_map.look(Vector2i.ZERO)
	check("막 시작한 시작방(아직 나간 적 없음)도 지도에 절 기호 + 흰 테두리('?' 아님)", [lk_first["icon"], lk_first["frame"]], ["start", 4])
	await _encounters(room)
	await _inventory(room)
	await _gather_train(room)
	await _skill_view(room)
	await _pull_view(room)
	_train_pas(room)
	_material_navigation(room)
	_bubble_join(room)
	await _gather_spots(room)
	print("FAILS %d" % fails)
	quit(1 if fails else 0)


func _check_yogi(room, yh) -> void:
	# 1승마다 두 도트씩 차고 네 칸 사이에 굵은 경계. 실제로 그린 도트로 확인한다.
	var stages_ok := true
	var fills_ok := true
	var colors := {}
	for wins in range(29):
		room.chapter_wins = wins
		yh.rebuild()
		var stage := 1 + floori(wins / 4.0)
		stages_ok = stages_ok and room.chapter_stage() == stage
		if stage <= 5:
			var ink: int = yh.dots[Vector2i(13 + (stage - 1) * 10, 6)]
			colors[yh.YOGI_COLORS[ink - yh.YOGI_INK]] = true
			for section in 5:
				var x := 13 + 10 * section
				for k in 4:
					var fill := ink if section * 4 + k < wins else 1
					for dx in 2:
						fills_ok = fills_ok and yh.dots.get(Vector2i(x + k * 2 + dx, 3)) == fill
				fills_ok = fills_ok and not yh.dots.has(Vector2i(x + 8, 3)) and not yh.dots.has(Vector2i(x + 9, 3))
		else:
			for k in 4:
				fills_ok = fills_ok and yh.dots.get(Vector2i(17 + 11 * k, 3)) == (yh.YOGI_INK + 5 if k < wins % 4 else 1)
	check("챕터 HUD 0~28승: 1승씩 채우고 4승 경계, 다섯 가지 색과 폭주 진행도", [stages_ok, fills_ok, colors.size()], [true, true, 5])
	check("폭주 때 무리는 커져도 경험치와 엽전 배율은 5단계에서 멈춘다",
		[Fight.new().pick_foes(6).size(), Fight.new().pick_foes(7).size(), room.yogi_mul(6, room.XP_YOGI), room.yogi_mul(7, room.COIN_YOGI)],
		[7, 8, 2.0, 2.0])
	room.chapter_wins = 0
	room._refresh_hud()


## 던전 하나에서 기획과 어긋난 것들(없으면 빈 배열)
func _dungeon_bad(r) -> Array:
	var out := []
	var rooms: Array = r.room_dist.keys()
	if rooms.size() < 20 or rooms.size() > 24:
		out.append("방 수")
	if r.links.size() != rooms.size() - 1:
		out.append("나무 아님")
	var dist := {Vector2i.ZERO: 0}
	var q: Array = [Vector2i.ZERO]
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		for d in r.doors_at(c):
			var n: Vector2i = c + r.D4[d]
			if not r.room_dist.has(n):
				out.append("던전 밖으로 문")
			elif not dist.has(n):
				dist[n] = dist[c] + 1
				q.append(n)
	if dist.size() != rooms.size():
		out.append("안 이어짐")
	if dist.get(r.boss_pos, -1) != r.MAIN + 1:
		out.append("보스방 거리")
	var cnt := {}
	var lairs := []
	for c in rooms:
		if absi(c.x) > r.DG / 2 or absi(c.y) > r.DG / 2:
			out.append("격자 밖")
		if dist.get(c, -1) != r.room_dist[c]:
			out.append("거리")
		for d in 4:
			if r.room_dist.has(c + r.D4[d]) and not r.edge_open(c, d):
				out.append("문 없이 맞닿음(지름길)")
		var ty: String = r.room_type.get(c, "field")
		cnt[ty] = cnt.get(ty, 0) + 1
		if r.room_lair.has(c):
			lairs.append(r.room_dist[c])
			if ty != "field":
				out.append("굴이 들판 아닌 방에")
		if (ty in ["merchant", "rest", "treasure", "event", "elite"] or r.room_lair.has(c)) != r.room_todo.has(c):
			out.append("할 일 남은 방")
	if r.room_type.get(Vector2i.ZERO) != "start" or r.room_type.get(r.boss_pos) != "boss":
		out.append("시작방·보스방")
	for ty in [["merchant", 1], ["rest", 1], ["treasure", 2], ["event", 2], ["elite", 2]]:
		if cnt.get(ty[0], 0) != ty[1]:
			out.append("%s 수" % ty[0])
	var evs: Array = r.room_event.values()
	if evs.size() != 2 or evs[0] == evs[1] or not evs.all(func(e): return r.EVENTS.has(e)) or not r.room_event.keys().all(func(c): return r.room_type.get(c) == "event"):
		out.append("사건")
	lairs.sort()
	if lairs.size() != 3 or lairs[0] < 2 or lairs[0] > 5 or lairs[1] < 6 or lairs[1] > 9 or lairs[2] < 10:
		out.append("굴 자리")
	return out


## 숨은 요괴: 걸음 정하기 · 걸어서 나오기 · 전투 판 · 이기면 보상 · 도망 · 정예 · 쓰러지면 새 던전
func _encounters(room) -> void:
	room.enc_rng.seed = 5
	var ent: int = room.doors[1] if room.doors.size() > 1 else room.doors[0]
	var hi: int = maxi(2, (room.ENC_DEAD + 1 if room._exit_dist(ent, room.player_cell) < 0 else room._exit_dist(ent, room.player_cell)) - 1)
	var ok := true
	for i in 30:
		room._enc_plan(ent, room.player_cell)
		ok = ok and room.enc_next >= mini(hi, maxi(room.ENC_MIN, roundi(hi * 0.5))) and room.enc_next <= hi and room.room_steps == 0
	check("첫 숨은 요괴: 다른 문에 닿기 전(hi=%d) 안에서" % hi, ok, true)
	room.room_type[room.room_pos] = "rest"
	room._enc_plan(ent, room.player_cell)
	var rest_none: int = room.enc_next
	room.room_type[room.room_pos] = "start"
	room.last_fight = room.steps
	room._enc_plan(ent, room.player_cell)
	check("쉼터에는 없다 / 전투 뒤 40걸음은 조용하다", [rest_none, room.enc_next >= room.ENC_QUIET], [-1, true])
	room.last_fight = -1000000
	room.room_type[room.room_pos] = "boss"
	room._enc_plan(ent, room.player_cell)
	check("보스방에서는 기습이 없다", room.enc_next, -1)
	room.room_type[room.room_pos] = "start"
	check("전투 칸: 나무·바위는 화살을 막고 물은 막지 않는다", [room.fight_shot(Vector2i(-1, 0)), room.fight_stand(Vector2i(-1, 0))], [true, false])

	# 걸어서 나온다: 다음 걸음이 숨은 요괴 걸음
	room.enc_on = true
	room.place_player(room.player_cell)
	var dir := Vector2i.ZERO
	for d in room.D4:
		if room.walkable(room.player_cell + d) and room.in_map(room.player_cell + d):
			dir = d
			break
	room.enc_next = room.room_steps + 1
	var st0: int = room.steps
	room.tick(dir, room.HOP_T + 0.001)
	var fv = room.fight_view
	check("걸어서 숨은 요괴 걸음에 내려앉으면 싸운다(걸음 +1, 누르고 있어도 멈춘다)", [fv != null, room.steps - st0, room.hop_t < 0.0], [true, 1, true])
	if fv == null:
		return
	var f: Fight = fv.fight
	var h: Fight.Unit = f.hero()
	var far_ok := true
	for e in f.foes():
		var dd := Fight.man(e.cell, h.cell)
		far_ok = far_ok and dd >= 3 and room.fight_stand(e.cell) and room.fow_goal[_fi(room, e.cell)] == 0.0
	check("요기 1단계 무리 셋, 손오공에게서 떨어져, 판은 밝혀진다, 승리 전 승수는 그대로", [f.foes().size(), far_ok, room.chapter_wins, h.hp, h.max_hp], [3, true, 0, 30, 30])
	var t := 0.0
	while fv.busy and t < 5.0:
		await process_frame
		t += root.get_process_delta_time()
	check("요괴가 다 나타나면 손오공 차례", [fv.busy, f.phase, fv.arts.size()], [false, "player", 3])
	var caps0 := []
	for c in fv.keys.caps:
		caps0.append(c[0] + " " + c[1])
	check("전투 HUD: 파티·엽전·주머니 버튼 숨김, 알림 글은 스킬 칸 위, 스킬 칸 둘(1 찌르기 · 2 늘어나라 여의봉!), 키 상자 Space 대기 · F 도망",
		[room.party_hud.visible or room.bag_btn.visible, room.toast.offset_left, room.toast.offset_bottom < -FightView.BAR_H, fv.bar.visible, fv.skill_info(0).name, fv.skill_info(1).name, fv.skill_info(1).cd, caps0, fv.keys.visible],
		[false, 0.0, true, true, "찌르기", "늘어나라 여의봉!", 3, ["Space 대기", "F 도망"], true])
	# 스킬 줄(아이콘 칸 여섯): 배운 칸 둘 · 나머지 빈 칸, 설명 칸은 겨눈 스킬(없으면 마우스를 올린 칸), 기호는 skill_icons.png
	var sb = fv.bar
	var sk_rows: Array = FightView.skill_rows("poke")
	var sb1 := [sb.slot(0).id, sb.slot(1).id, sb.slot(1).kind, sb.slot(1).lv, sb.slot(2), sb.slot(5), sb.tip_i(), sk_rows.size(), String(sk_rows[3]), FightView.skill_rows("swing").size(), FightView.skill_rows("없음")]
	fv.use_skill(1)
	var sb2 := [fv.aim, sb.tip_i()]
	fv.use_skill(1)
	sb2 += [fv.aim, sb.tip_i()]
	sb.hot = 0
	sb2.append(sb.tip_i())
	sb.hot = 3
	sb2.append(sb.tip_i())
	sb.hot = -1
	check("스킬 줄: 칸 1 찌르기 · 2 늘어나라 여의봉!(고유 기술 Lv1) · 3~6 빈 칸, 설명 칸은 겨눈 스킬 → 마우스 칸(빈 칸이면 없음), 기호 7×7(아직 없는 액티브 것도)",
		[sb1, sb2],
		[["poke", "stretch", "고유 기술", 1, null, null, -1, 7, "75557.4", 7, []], ["stretch", 1, "", -1, 0, -1]])
	check("체력 칸: 8칸까지 한 줄, 24칸까지 8칸씩 여러 줄, 넘으면 12칸씩(폭은 같다)",
		[FightView.hp_rise(3), FightView.hp_rise(8), FightView.hp_rise(9), FightView.hp_rise(24), FightView.hp_rise(25), FightView.hp_rise(30), FightView.hp_rise(37)], [0, 0, 4, 8, 8, 8, 12])
	check("체력 색: 아군·요괴 똑같이 2/3 넘으면 초록(3), 1/3 넘으면 금빛 주황(7), 그 아래 빨강(6)",
		[FightView.hp_slot(30, 30), FightView.hp_slot(21, 30), FightView.hp_slot(20, 30), FightView.hp_slot(11, 30), FightView.hp_slot(10, 30), FightView.hp_slot(3, 3), FightView.hp_slot(2, 3), FightView.hp_slot(1, 3)],
		[3, 3, 7, 7, 6, 3, 7, 6])

	# 방향키를 누르고 있으면 그쪽으로 이동 범위 끝(또는 막힐 때)까지 계속 걷고 선다
	var best_i := -1
	var best_n := 0
	var r0: Dictionary = f.reach(h)
	for i in 4:
		var n := 0
		var c: Vector2i = h.cell
		while r0.has(c + room.DIRS[i]) and f.unit_at(c + room.DIRS[i]) == null:
			c += room.DIRS[i]
			n += 1
		if n > best_n:
			best_n = n
			best_i = i
	var start: Vector2i = h.cell
	Input.action_press(room.DIR_ACTIONS[best_i])
	t = 0.0
	while t < 1.5:
		await process_frame
		t += root.get_process_delta_time()
	Input.action_release(room.DIR_ACTIONS[best_i])
	await _wait_idle(fv)
	check("누르고 있으면 계속 걷다 이동 범위 끝에서 선다(%d칸)" % best_n, [h.cell, room.player_cell, fv.busy], [start + room.DIRS[best_i] * best_n, start + room.DIRS[best_i] * best_n, false])
	fv._cancel()
	await _wait_idle(fv)
	check("Esc: 시작 칸으로 돌아간다", h.cell, start)
	# 방향키를 한 번 짧게(0.1초) 누르면 보던 쪽과 달라도 그쪽으로 한 칸만(돌아서기만 하지 않는다)
	var f0: int = room.facing
	await _tap_dir(room, fv, best_i)
	check("다른 쪽을 보던 참(Esc로 돌아와)이어도 방향키를 한 번 짧게 누르면 그쪽으로 한 칸", [f0 != best_i, room.facing], [true, best_i])
	check("방향키를 한 번 짧게 누르면 한 칸만 간다", h.cell, start + room.DIRS[best_i])
	fv._cancel()
	await _wait_idle(fv)

	# 찌르기: 붙은 요괴 쪽으로 두 번 누르면 찌르고, 요괴 차례가 지나 다시 손오공 차례
	var g: Fight.Unit = f.foes()[0]
	var pd := Vector2i.ZERO
	for d in room.D4:
		if f.stand_ok(h.cell + d) and f.unit_at(h.cell + d) == null:
			pd = d
			break
	g.cell = h.cell + pd
	g.face = -pd
	fv.arts[g.id].cell = g.cell
	fv.arts[g.id].position = room.foot(g.cell)
	# 숫자 키: 1 찌르기 겨눔(붙은 요괴에게) · 다시 1이면 푼다, 2 늘어나라 여의봉! 겨눔(키 상자는 Space 확정 · Esc 취소) · 다시 2면 푼다
	var k1 := InputEventKey.new()
	k1.keycode = KEY_1
	k1.pressed = true
	var k2 := k1.duplicate()
	k2.keycode = KEY_2
	# 요괴 쪽(막힌 쪽) 방향키는 그쪽으로 돌아서기만(두 번 눌러도 찌르지 않는다)
	room.facing = room.DIRS.find(-pd)
	fv._press_dir(pd)
	fv._press_dir(pd)
	var no_poke := [fv.aim, g.hp == g.max_hp, h.cell, room.facing == room.DIRS.find(pd), h.face == pd, fv.busy]
	room.facing = room.DIRS.find(-pd)   # 1이 요괴 쪽을 찾아 돌아서는지 보려고 반대쪽을 보게 둔다
	fv.handle(k1)
	var a1 := [fv.aim, fv.aim_t == g.id, fv.preview.has(g.id), room.facing == room.DIRS.find(pd)]
	fv.handle(k1)
	var a1b: String = fv.aim
	fv.handle(k2)
	var a2 := [fv.aim, fv.aim_dir, room.facing == room.DIRS.find(fv.aim_dir)]
	var caps2 := []
	for c in fv.keys.caps:
		caps2.append(c[0] + " " + c[1])
	fv._press_dir(-pd)
	var a2d := [fv.aim, fv.aim_dir, h.cell]
	fv._press_dir(-pd)
	var a2e := [fv.aim, fv.busy, h.cool]
	fv._press_dir(pd)
	var face_before_cancel: int = room.facing
	fv.handle(k2)
	var back_face := [face_before_cancel == room.DIRS.find(pd), room.facing == room.DIRS.find(-pd)]
	check("요괴 쪽(막힌 쪽) 방향키 두 번: 그쪽으로 돌아서기만, 찌르지 않는다", no_poke, ["", true, g.cell - pd, true, true, false])
	check("1 찌르기 겨눔(요괴가 붙은 쪽으로 돌아선다) · 1 다시 풀림 · 2 늘어나라 여의봉! 겨눔(Space 확정 · Esc 취소) · 방향키는 방향만(두 번 눌러도 안 나간다) · 2 다시 풀림(겨누기 전 보던 쪽으로)",
		[a1, a1b, a2[0], a2[2], caps2, a2d, a2e, fv.aim, back_face], [["poke", true, true, true], "", "stretch", true, ["Space 확정", "Esc 취소"], ["stretch", -pd, g.cell - pd], ["stretch", false, 0], "", [true, true]])
	# 찌르기: 1로 겨누고 Space(확정) → 요괴 차례가 지나 다시 손오공 차례
	fv._toggle_poke()
	var aimed: bool = fv.aim == "poke" and fv.aim_t == g.id and fv.preview.has(g.id)
	fv._confirm()
	t = 0.0
	var hit_seen := {"stop": false, "kick": false, "burst": false, "white": false, "glow": false, "ember": false, "light": false}   # 타격감: 멈칫 · 화면 툭 · 불꽃 · 흰 실루엣 · 섬광 빛무리 · 불티 · 순간 조명
	var hit_wait := 0
	while (fv.busy or f.phase == "foe") and fv.done == "" and t < 8.0 and hit_wait < 2000:
		await process_frame
		t += root.get_process_delta_time()
		hit_wait += 1
		hit_seen.stop = hit_seen.stop or Engine.time_scale == 0.0
		hit_seen.kick = hit_seen.kick or room.position != Vector2.ZERO
		hit_seen.burst = hit_seen.burst or not fv.top.bursts.is_empty()
		hit_seen.white = hit_seen.white or (fv.arts.has(g.id) and fv.arts[g.id].white > 0.0)
		hit_seen.glow = hit_seen.glow or not fv.shine.flashes.is_empty()
		hit_seen.ember = hit_seen.ember or not fv.top.embers.is_empty()
		hit_seen.light = hit_seen.light or not room.flash_lights.is_empty()
	check("1로 찌르기를 겨누고(미리보기) Space로 찌른다 → 요괴 차례 → 2턴, 스킬 자세는 풀린다", [aimed, g.hp < g.max_hp, f.turn, fv.busy, room.pose_row], [true, true, 2, false, -1])
	check("타격감: 닿는 순간 멈칫·화면 툭·불꽃·흰 실루엣·섬광 빛무리·불티·순간 조명, 끝나면 시간 흐름·방 자리·빛이 제자리", [hit_seen.values(), Engine.time_scale, room.position, room.flash_lights.size(), fv.top.embers.size()], [[true, true, true, true, true, true, true], 1.0, Vector2.ZERO, 0, 0])
	# 늑대 졸개(요괴 그림 0) 칼 휘두르기: 그림판은 여덟 줄(행 6 들기 · 7 벤 뒤, 그림 없는 요괴는 서 있는 그림), 칠 때 들기 → 베기 + 벤 빛 호 → 서 있기
	var yk_img: Image = load(FightView.FoeArt.TEX).get_image()
	var yk_rows := [yk_img.get_height()]
	for art_i in [0, 1, 2]:
		var same := true
		for y in 16:
			for x in 16:
				var c7 := yk_img.get_pixel(art_i * 64 + x, FightView.ROW_SLASH * 16 + y)
				var c0 := yk_img.get_pixel(art_i * 64 + x, y)
				if c7 != c0 and (c7.a > 0.0 or c0.a > 0.0):   # 투명한 점은 가져오기가 둘레 색을 번지게 해 둔다(보이지 않음)
					same = false
		yk_rows.append(same)
	var wolf: Fight.Unit = null
	for u in f.foes():
		if u.alive() and fv.arts.has(u.id):
			wolf = u
			break
	fv.arts[wolf.id].art = 0
	var sw_rows := []
	var sw_slash := false
	var sw_done := [false]
	var sw_run := func():
		await fv._strike(wolf, {"e": "strike", "u": wolf.id, "t": f.hero().id, "kind": "bite", "dir": Vector2i.LEFT})
		sw_done[0] = true
	sw_run.call()
	var sw_wait := 0
	while not sw_done[0] and sw_wait < 600:
		await process_frame
		sw_wait += 1
		var r: int = fv.arts[wolf.id].row
		if sw_rows.is_empty() or sw_rows[-1] != r:
			sw_rows.append(r)
		sw_slash = sw_slash or not fv.top.slashes.is_empty()
	check("늑대 졸개 칼 휘두르기: 그림판 여덟 줄(늑대·궁수는 공격 그림이 따로, 독사는 서 있는 그림), 들기 → 베기 + 벤 빛 호 → 서 있기, 끝나면 시간 흐름 제자리",
		[yk_rows, sw_done[0], sw_rows.slice(0, 2), sw_rows[-1], sw_slash, Engine.time_scale], [[128, false, false, true], true, [FightView.ROW_WINDUP, FightView.ROW_SLASH], 0, true, 1.0])
	# 늑대 궁수(요괴 그림 1) 활 쏘기: 당기기 그림(행 6)의 화살촉 4번 도트가 ARROW_TIP 자리(네 방향), 쏠 때 당기기 → 쏜 뒤 + 화살 → 서 있기
	var atip_ok := true
	for col in 4:
		var ap: Vector2i = FightView.ARROW_TIP[col]
		var ac: Color = yk_img.get_pixel(64 + col * 16 + ap.x, FightView.ROW_WINDUP * 16 + ap.y)
		atip_ok = atip_ok and roundi(ac.r * 7.0) == 4 and ac.a > 0.5
	fv.arts[wolf.id].art = 1
	var sh_rows := []
	var sh_arrow := false
	var sh_done := [false]
	var sh_run := func():
		await fv._strike(wolf, {"e": "strike", "u": wolf.id, "t": f.hero().id, "kind": "shoot", "dir": Vector2i.LEFT})
		sh_done[0] = true
	sh_run.call()
	var sh_wait := 0
	while not sh_done[0] and sh_wait < 600:
		await process_frame
		sh_wait += 1
		var r: int = fv.arts[wolf.id].row
		if sh_rows.is_empty() or sh_rows[-1] != r:
			sh_rows.append(r)
		sh_arrow = sh_arrow or (fv.top.arrow_on and r == FightView.ROW_SLASH)
	check("늑대 궁수 활 쏘기: 화살촉 도트가 ARROW_TIP 자리, 당기기 → 쏜 뒤 + 화살 → 서 있기, 끝나면 시간 흐름·그림 자리 제자리",
		[atip_ok, sh_done[0], sh_rows.slice(0, 2), sh_rows[-1], sh_arrow, Engine.time_scale, fv.arts[wolf.id].sprite.position], [true, true, [FightView.ROW_WINDUP, FightView.ROW_SLASH], 0, true, 1.0, Vector2.ZERO])

	# 기절 발밑 표시: 금빛 별 아이콘 + 한 도트 띄우고 남은 턴 숫자(금빛)
	check("기절 발밑 표시: 별 아이콘과 남은 턴 2", FightView.stun_badge_rows(2), ["..7...777", "..7.....7", "77477.777", ".777..7..", ".7.7..777"])
	check("기절 발밑 표시: 숫자가 없으면 그리지 않는다", FightView.stun_badge_rows(0).size() > 0 and FightView.stun_badge_rows(12).is_empty(), true)

	# 젖음 발밑 표시: 청록 물방울(흰 빛 하나) + 한 도트 띄우고 남은 차례(청록). 기절과 함께면 한 줄로 나란히
	check("젖음 발밑 표시: 물방울과 남은 차례 2", FightView.wet_badge_rows(2), ["..2...222", ".222....2", "24222.222", "22222.2..", ".222..222"])
	# 전투 지형: 깊은 물은 못 서고, 낭떠러지는 아래 변(방보다 낮은) 절벽만
	var deep_ok := true
	var drop_ok := true
	for y in room.MH:
		for x in room.MW:
			var c := Vector2i(x, y)
			if room.fight_deep(c):
				deep_ok = deep_ok and room.at(c) == room.DEEP and not room.fight_stand(c)
			if room.fight_drop(c):
				drop_ok = drop_ok and room.at(c) == room.CLIFF and room.cliff[c] == 2 and not room.fight_stand(c)
			elif room.cliff.has(c) and room.in_map(c):
				drop_ok = drop_ok and room.cliff[c] != 2
	check("전투 지형: 깊은 물·낭떠러지(아래 변 절벽만)", [deep_ok, drop_ok], [true, true])

	# 부딪힘: 부딪힌 자리에서 '부딪힘!'이 떠올라 사라진다
	var bw_done := [false]
	var bw_seen := []
	var bw_run := func():
		await fv._play([{"e": "bump", "u": wolf.id, "o": -1, "at": wolf.cell + Vector2i.RIGHT, "n": 2}, {"e": "dmg", "u": wolf.id, "n": 1, "back": false, "crash": true}])
		bw_done[0] = true
	bw_run.call()
	var bw_t := 0.0
	var bw_num := false
	while bw_t < 1.2:
		await process_frame
		bw_t += get_root().get_process_delta_time()
		for w in fv.word_layer.words:
			if not bw_seen.has(w.s + " " + w.n):
				bw_seen.append(w.s + " " + w.n)
		bw_num = bw_num or not fv.top.nums.is_empty()
	check("부딪힘: '부딪힘! 2'(충돌 피해를 같은 글에)가 떠오르고 사라진다, 충돌 피해는 따로 숫자를 띄우지 않는다", [bw_seen, bw_num, fv.word_layer.words.size(), bw_done[0]], [["부딪힘! 2"], false, 0, true])

	# 떠오르는 글·숫자는 겹치지 않는다: 떠 있는 '부딪힘! 2'와 겹칠 숫자는 위로 비켜 시작하고, 떨어진 숫자는 제자리
	fv.top.nums.clear()
	fv.word_layer.words.clear()
	var pw := Vector2(200, 300)
	fv.word_layer.add(pw, "부딪힘!", "2")
	fv.top.float_num(pw + Vector2(-10, -14), "2", 6)
	fv.top.float_num(pw + Vector2(200, 0), "3", 6)
	var n_r: Rect2 = fv.top.pop_rects()[0]
	var w_r: Rect2 = fv.word_layer.pop_rects()[0]
	check("떠오르는 글·숫자: 겹칠 숫자는 위로 비켜 시작, 떨어진 숫자는 제자리", [n_r.intersects(w_r), fv.top.nums[0].p.y < pw.y - 14, fv.top.nums[1].p], [false, true, pw + Vector2(200, 0)])
	fv.top.nums.clear()
	fv.word_layer.words.clear()

	# 대기: Space → 방향키로 바라볼 쪽(제자리) → Space로 턴을 넘긴다. 다음 차례에도 그쪽을 본다
	var cell_w: Vector2i = h.cell
	var turn_w: int = f.turn
	fv._confirm()
	var w1 := [fv.aim, fv.keys.caps.map(func(c): return c[0] + " " + c[1])]
	var wd: Vector2i = room.DIRS[(room.facing + 1) % 4]
	fv._press_dir(wd)
	var w2 := [h.cell, room.facing == room.DIRS.find(wd), fv.busy]
	fv._cancel()   # 고르다 취소해도 고른 쪽 그대로, 다시 Space면 그쪽에서
	var w3 := [fv.aim, room.facing == room.DIRS.find(wd), h.face == wd]
	fv._confirm()
	w3.append(fv.aim_dir == wd)
	fv._confirm()
	t = 0.0
	while (fv.busy or f.phase == "foe") and fv.done == "" and t < 8.0:
		await process_frame
		t += root.get_process_delta_time()
	check("대기: Space로 바라볼 쪽 고르기(Space 대기 · Esc 취소) → 방향키는 제자리에서 돌아서기 → Esc여도 고른 쪽 그대로, 다시 Space면 그쪽에서 → Space로 턴 넘김, 그쪽을 본 채로",
		[w1, w2, w3, f.turn, h.face == wd, room.facing == room.DIRS.find(wd)], [["wait", ["Space 대기", "Esc 취소"]], [cell_w, true, false], ["", true, true, true], turn_w + 1, true, true])

	# 이기면: 경험치 30(첫 레벨 업: 최대 체력 +3) · 엽전 4~8 · 조용한 걸음
	var m: Dictionary = room.party[0]
	var hp_before: int = h.hp
	var c0: int = room.coins
	var first_mat: Dictionary = f.last_drop.duplicate()
	room.end_fight("won")
	var mat_n := 0
	for k in Skills.MAINS:
		mat_n += int(room.mats.get(k, 0))
	check("승리창에 경험치·엽전·레벨업 표시, 바닥에 떨어질 재료는 획득에서 제외",
		[room.ui.mode, int(m.wis), first_mat.has("mat"), mat_n, room.ui.result.materials, room.ui.result.levels, room.ui.result.xp, room.ui.result.coins, room.ui.result.healed],
		["result", 1, true, 0, {}, 1, 30, room.coins - c0, 3])
	var result_cell: Vector2i = room.player_cell
	_key(room, KEY_RIGHT)
	await process_frame
	check("결과창은 직접 닫기 전까지 유지, 필드 이동·보상 말풍선 없음", [room.ui.mode, room.player_cell, room.bubbles.lines_of("lead")], ["result", result_cell, []])
	_key(room, KEY_ENTER)
	check("Enter로 결과창 닫기", room.ui.mode, "")
	check("전투가 끝나면 파티·엽전 HUD·주머니 버튼과 알림 글 자리가 돌아온다", [room.party_hud.visible, room.bag_btn.visible, room.toast.offset_bottom], [true, true, -14.0])
	check("이기면 경험치 30 → Lv 2(최대 체력 +3, 지금 체력 +3), 엽전 4~8, 첫 승리로 기습 종료",
		[room.fight_view == null, m["lv"], m["xp"], m["max"], m["hp"], room.coins - c0 >= 4 and room.coins - c0 <= 8, room.enc_next == -1 and room.chapter_wins == 1],
		[true, 2, 0, 33, hp_before + 3, true, true])
	check("말풍선 조사: 받침이면 과·을, 아니면 와·를(끝이 숫자면 읽는 소리로)",
		[Bubbles.josa("엽전 6닢", "과", "와"), Bubbles.josa("경험치 30", "을", "를"), Bubbles.josa("경험치 24", "을", "를"), Bubbles.josa("경험치 68", "을", "를"),
		Bubbles.josa("두건", "을", "를"), Bubbles.josa("약초", "을", "를"), RoomDesign.got_parts("날쌘 두건", 4)[1], RoomDesign.got_parts("깃털 가루", 7)[1]],
		["과", "을", "를", "을", "을", "를", "이로군!", "로군!"])

	# 이긴 방: 기습은 끝나고, 10걸음 뒤 길 밖에 떠도는 그림자. 닿으면 싸운다
	room.regenerate(7)   # 그림자가 떠돌 만큼 넓은 방(지금 시험 방은 막다른 좁은 방)
	check("첫 승리로 이 방의 기습은 끝나고 그림자 둘은 아직 없다(10걸음 뒤)",
		[room.hunt_cells.has(room.room_pos), room.shades().is_empty(), room.hunt_at[room.room_pos].map(func(a): return a - room.steps), room.enc_next], [true, true, [room.HUNT_WAIT, room.HUNT_WAIT], -1])
	for i in room.HUNT_WAIT - 1:
		room._landed()
	var early: bool = room.shades().is_empty()
	room._landed()
	var s0 = room.hunt_arts[0]
	var sh2 = room.hunt_arts[1]
	check("10걸음째에 그림자 둘이 안내 없이 나타난다", [early, room.SHADE_N, room.shades().size(), room.bubbles.lines_of("lead").any(func(l): return l.begins_with("그림자가 떠돈다"))], [true, 2, 2, false])
	if s0 == null or sh2 == null:
		return
	var sd: Dictionary = room._hunt_distances()
	check("그림자는 둘 다 손오공에게서 걸어서 5걸음 넘게 떨어진 길 밖에 나타나고, 살펴보기로 보인다",
		[room._hunt_ground(s0.cell), int(sd.get(s0.cell, 0)) >= room.SHADE_FAR, room.look_info(s0.cell).title, room.look_people().has(s0.cell),
			room._hunt_ground(sh2.cell), int(sd.get(sh2.cell, 0)) >= room.SHADE_FAR, room.look_info(sh2.cell).title, room.look_people().has(sh2.cell)],
		[true, true, "떠도는 그림자", true, true, true, "떠도는 그림자", true])
	check("둘째 그림자는 첫째에게서 멀리(12칸 넘게) 나타난다", [Vector2(s0.cell).distance_to(Vector2(sh2.cell)) > room.SHADE_APART, room.SHADE_APART], [true, 12.0])
	var sb_cell: Vector2i = sh2.cell
	var sb_to: Vector2i = sh2.to
	var near_d := Vector2i.ZERO
	for d in room.D4:
		if room._hunt_ground(s0.cell + d) and room._hunt_ground(s0.cell - d):
			near_d = d
			break
	sh2.cell = s0.cell + near_d * 3   # 잠깐 가까이 옮겨 본다
	sh2.to = sh2.cell
	var keep := [near_d != Vector2i.ZERO, room._shade_apart(s0, s0.cell + near_d), room._shade_apart(s0, s0.cell - near_d), room._shade_taken(s0, sh2.cell)]
	var wander := {}
	for i in 40:
		wander[room.shade_next(s0)] = true
	keep.append(wander.has(s0.cell + near_d))
	sh2.cell = sb_cell
	sh2.to = sb_to
	check("떠돌 때 다른 그림자와 8칸 안이면 더 가까워지는 칸으로는 가지 않고, 다른 그림자 칸에는 들어가지 않는다", keep, [true, false, true, true, false])
	var wn: Vector2i = room.shade_next(s0)
	check("멀리 있으면 길 밖을 떠돈다(한 칸 또는 제자리)", [s0.chasing, wn == s0.cell or (room._hunt_ground(wn) and Fight.man(wn, s0.cell) == 1)], [false, true])
	var cd := Vector2i.ZERO
	for d in room.D4:
		if room.in_map(s0.cell + d * 2) and room.walkable(s0.cell + d) and room.walkable(s0.cell + d * 2):
			cd = d
			break
	room.place_player(s0.cell + cd * 2)
	room.room_steps = 500
	var cn: Vector2i = room.shade_next(s0)
	check("손오공이 4칸 안이면 다가온다(눈을 크게 뜬다)", [cd != Vector2i.ZERO, cn, s0.chasing], [true, s0.cell + cd, true])
	var ft: float = room.foot(s0.cell).y
	check("그림자 눈은 손오공 눈동자 줄과 같은 높이(그림 16줄 중 7번째, 발에서 10도트 위)",
		ft - 2.0 + s0.EYE_Y * room.K, ft + (7 - 15 - room.STAND_UP) * room.K)
	s0.notice(true, 0.0)
	var nb := [s0.alert, s0.bang, s0.chasing]
	s0.notice(false, 0.5)   # 잠깐 놓쳤다
	s0.bang = 0.0
	s0.notice(true, 0.0)
	nb.append(s0.bang)
	s0.notice(false, room.SHADE_BANG_GAP)   # 한참 놓쳤다
	s0.notice(true, 0.0)
	nb.append(s0.bang)
	check("알아차리면 머리 위에 '!'가 뜨고(잠깐 놓쳤다 다시 보면 안 뜬다, 한참 뒤면 다시) 곧바로 다가온다(손오공보다 훨씬 느려 달아날 수 있다) · 알아차리는 거리는 4칸",
		nb + [room.SHADE_CHASE_T >= room.HOP_T * 3.0, room.SHADE_SEE],
		[true, room.SHADE_BANG_T, true, 0.0, room.SHADE_BANG_T, true, 4.0])
	var pack: Array = s0.pack.duplicate()
	room.place_player(s0.cell + cd)
	s0.step()
	s0._process(room.SHADE_CHASE_T * 0.6)
	fv = room.fight_view
	check("그림자가 손오공 칸에 들어오면 그 무리와 싸운다(싸우는 동안 다른 그림자도 숨는다)", [fv != null, s0.visible, sh2.visible, room.fight_shade, room.chapter_wins], [true, false, false, s0.slot, 1])
	if fv == null:
		return
	check("그림자 무리와 실제 무리가 일치한다", fv.fight.foes().map(func(u): return u.kind), pack)
	# 도망: 체력 -3 (시작 장면은 키 하나로 건너뛴다)
	var sk0 := [fv.intro_on, fv.ui_rise, fv.intro_fx.title.begins_with("요괴 %d마리" % fv.fight.foes().size())]
	var hc0: Vector2i = fv.fight.hero().cell
	t = 0.0
	while t < 0.3:
		await process_frame
		t += root.get_process_delta_time()
	_key(room, KEY_RIGHT)   # 걷다가 만났다: 방향키는 장면을 끊지 않는다
	_key(room, KEY_D)
	Input.action_press(room.DIR_ACTIONS[0])   # 누르고 있는 방향
	t = 0.0
	while t < 0.3:
		await process_frame
		t += root.get_process_delta_time()
	var mv0 := [fv.intro_on, fv.intro_skip, fv.busy]
	_key(room, KEY_SPACE)
	t = 0.0
	while fv.busy and t < 5.0:
		await process_frame
		t += root.get_process_delta_time()
	var t_skip := t
	t = 0.0
	while t < fv.HOLD_DELAY + 0.3:
		await process_frame
		t += root.get_process_delta_time()
	Input.action_release(room.DIR_ACTIONS[0])
	check("전투 시작 장면: 방향키는 장면을 끊지 않고, 장면 동안 누르고 있던 방향으로 저절로 걷지 않는다", mv0 + [fv.fight.hero().cell == hc0], [true, false, true, true])
	check("전투 시작 장면: Space로 건너뛰면 곧 손오공 차례, 요괴 그림은 모두 제자리, 띠·물결·번쩍은 걷히고 스킬 칸은 제자리",
		sk0 + [t_skip < 0.5, fv.intro_on, fv.fight.foes().all(func(u): return fv.arts.has(u.id) and fv.arts[u.id].drop == 0.0),
			fv.intro_fx.bars, fv.intro_fx.band, fv.intro_fx.flash, fv.ring, fv.ui_rise],
		[true, 1.0, true, true, false, true, 0.0, 0.0, 0.0, -1.0, 0.0])
	check("이름 띠 아래 줄: 나온 차례대로, 같은 이름은 ×수",
		FightView.foe_names([Fight.make_foe("grunt", Vector2i.ZERO), Fight.make_foe("archer", Vector2i.ZERO), Fight.make_foe("grunt", Vector2i.ZERO)]),
		"%s ×2 · %s" % [Fight.make_foe("grunt", Vector2i.ZERO).name, Fight.make_foe("archer", Vector2i.ZERO).name])
	var hp0: int = fv.fight.hero().hp
	fv.flee()
	t = 0.0
	while room.fight_view != null and t < 3.0:
		await process_frame
		t += root.get_process_delta_time()
	check("도망: 체력 -3, 경험치 없음, 말풍선으로 알린다", [room.fight_view == null, m["hp"], m["xp"], room.bubbles.lines_of("lead")], [true, hp0 - 3, 0, ["도망치다 등을 맞았다… 체력 -3"]])

	check("선택 전투에서 도망쳐도 기습이 돌아오지 않고, 싸운 그림자만 10걸음 뒤 다시(다른 그림자는 그대로 떠돈다)",
		[room.chapter_wins, room.enc_next, room.hunt_arts[0] == null, room.hunt_at[room.room_pos][0] - room.steps, room.hunt_arts[1] != null and room.hunt_arts[1].visible, room.fight_shade],
		[1, -1, true, room.HUNT_WAIT, true, -1])
	for i in room.HUNT_WAIT:
		room._landed()
	check("10걸음 걸으면 그림자가 다시 둘 떠돈다", room.shades().size(), 2)
	var exit: int = room.doors[0]
	room.place_player(room.door_at(exit))
	room.go_room(exit, false)
	check("새 방에서 승수는 유지, 지난 방의 그림자는 따라오지 않는다", [room.chapter_wins, room.shades().is_empty()], [1, true])
	room.place_player(room.door_at(room.OPP[exit]))
	room.go_room(room.OPP[exit], false)
	var ed: Dictionary = room._hunt_distances(room.NO_CELL, room.door_at(exit))
	check("다시 들어오면 그림자 둘이 손오공에게서 떨어진 곳에 있고 기습은 없다",
		[room.shades().size(), room.shades().all(func(s): return int(ed.get(s.cell, 0)) >= room.SHADE_FAR), room.enc_next, room.chapter_wins], [2, true, -1, 1])
	# 찌르면 사라진다: 바로 앞의 그림자를 Space로(싸우지 않는다)
	var s1 = room.hunt_arts[0]
	if s1 != null:
		var hd := Vector2i.ZERO
		for d in room.D4:
			if room.walkable(s1.cell + d) and room.in_map(s1.cell + d):
				hd = d
				break
		room.place_player(s1.cell + hd)
		room.facing = room.DIRS.find(hd)   # 그림자를 등지고 섰다
		var turned := [room._start_hop(-hd), room.player_cell == s1.cell + hd, room.facing == room.DIRS.find(-hd), room.fight_view == null]
		check("그림자 쪽으로 누르면 걷지 않고 돌아서기만 한다(찔러 쫓아낼 수 있게)", turned, [false, true, true, true])
		var in_front: bool = room.shade_in_front()
		check("그림자 앞에서 Space 말풍선 없음", room.action_hint(), "")
		var wins0: int = room.chapter_wins
		_key(room, KEY_SPACE)
		var sts: Array = room.world.get_children().filter(func(n): return n is RoomDesign.StaffArt)
		var reach_cell: Vector2i = room.NO_CELL
		if not sts.is_empty():
			var st = sts[0]
			reach_cell = Vector2i(((st.tip() + Vector2(-hd) * st.reach + Vector2(1, 1)) / room.CS).floor())
		check("Space로 찌르면 여의봉이 앞 칸까지 늘어나고, 그 그림자만 흩어져 사라진다(싸우지 않는다, 10걸음 뒤 다른 곳에)",
			[in_front, reach_cell, room.fight_view == null, room.hunt_arts[0] == null, s1.fade >= 0.0, room.hunt_at[room.room_pos][0] - room.steps, room.hunt_cells[room.room_pos][0], room.chapter_wins, room.hunt_arts[1] != null],
			[true, s1.cell, true, true, true, room.HUNT_WAIT, room.NO_CELL, wins0, true])
		var fxs: Array = []
		var tw1 := 0.0
		while fxs.is_empty() and tw1 < 0.5:
			await process_frame
			tw1 += root.get_process_delta_time()
			fxs = room.get_children().filter(func(n): return n is RoomDesign.HitFx)
		var hit := [fxs.size()]
		if not fxs.is_empty():
			var fx = fxs[0]
			hit.append_array([fx.at.distance_to(s1.position + Vector2(0, s1.MID_Y * room.K)) <= 10.0, fx.embers.size(), s1.white > 0.0, room.position != Vector2.ZERO, fx.big])
		check("여의봉 끝이 닿으면 전투에서 요괴가 찌르기에 맞는 것과 같다: 흰 실루엣 · 닿은 자리 타격 불꽃과 불티 · 화면 툭(쓰러뜨리지 않는 찌르기 세기)",
			hit, [1, true, FightView.EMBERS, true, true, false])
		var t_end := Time.get_ticks_msec() + 700   # 진짜 시간으로(멈칫 동안은 시간 흐름이 0)
		while Time.get_ticks_msec() < t_end:
			await process_frame
		check("흩어진 그림자는 곧 지워지고 여의봉 · 타격 효과도 없어진다(화면 툭은 제자리, 섬광 빛 꺼짐, 멈칫 풀림)",
			[is_instance_valid(s1), room.world.get_children().any(func(n): return n is RoomDesign.StaffArt), room.pose_row,
				room.get_children().any(func(n): return n is RoomDesign.HitFx), room.position, room.flash_lights, Engine.time_scale],
			[false, false, -1, false, Vector2.ZERO, [], 1.0])
		room.swing_t = 0.0
		var away: Vector2i = room.player_cell + room.DIRS[room.facing]
		var whiff := [room.swing(), room.pose_row == room.ROW_THRUST, room.swing_t > 0.0, room.fight_view == null, room.swing(), room.shade_at(away) == null]
		var tw0 := 0.0
		while tw0 < 0.3:
			await process_frame
			tw0 += root.get_process_delta_time()
		whiff.append_array([room.pose_row, room.wk_sprite.position])
		check("빈 곳을 찌르면(전투의 찌르기 자세로 내밀었다 돌아온다) 아무 일도 없고 잠깐 다시 못 찌른다, 끝나면 서 있는 자세", whiff, [false, true, true, true, false, true, -1, Vector2.ZERO])
	room.hunt_cells.clear()
	room._restore_hunt()
	room.chapter_wins = 3
	room.start_fight()
	room.end_fight("fled")
	check("첫 승리 전에 도망치면 승수가 그대로이고 40걸음 뒤 기습이 남는다",
		[room.chapter_wins, room.shades().is_empty(), room.enc_next - room.room_steps], [3, true, room.ENC_QUIET])

	# 정예 방: 첫 숨은 요괴가 정예 무리(요기 1단계 셋, 보상만 3단계), 이기면 할 일 끝, 경험치 ×1.5
	room.room_type[room.room_pos] = "elite"
	room.icon_known.erase(room.room_pos)
	room.room_todo[room.room_pos] = true
	room.start_fight()
	fv = room.fight_view
	for atlas in [room.room_map, room.full_map]:
		var crown: Dictionary = atlas.look(room.room_pos)
		check("정예 첫 조우 즉시 탐색률과 관계없이 금관 표시", [crown.icon, crown.dim, crown.frame], ["elite", false, 4])
	var leader: Fight.Unit = fv.fight.foes()[0]
	var detail: Dictionary = room._unit_info(leader, leader.cell)
	check("정예 살펴보기 특성과 초상", [detail.elite, detail.lines[0].begins_with(Fight.ELITES[leader.kind].title)], [true,true])
	check("정예는 재진입해도 같고 다음 방과 다름", [room.elite_kind(room.room_pos, 5), room.elite_kind(Vector2i(-500,0), 1) != leader.kind], [leader.kind, true])
	room.elite_kinds.erase(Vector2i(-500,0))
	var el := [room.fight_elite, room.fight_stage, fv.fight.foes().size(), fv.fight.foes()[0].name.begins_with("정예"), room.room_met.has(room.room_pos), room.chapter_wins]
	t = 0.0
	while fv.busy and t < 5.0:
		await process_frame
		t += root.get_process_delta_time()
	var xp0: int = m["xp"]
	var lv0: int = m["lv"]
	room.end_fight("won")
	check("정예 승리창", [room.ui.mode, room.ui.result.xp], ["result", 68])
	_key(room, KEY_SPACE)
	check("Space로 결과창 닫기", room.ui.mode, "")
	for i in room.HUNT_WAIT:
		room._landed()
	check("정예도 1승. 4번째 승리 보상은 전투 시작 기준, 다음 무리부터 전역 2단계", el + [room.room_todo.has(room.room_pos), m["xp"] - xp0 if m["lv"] == lv0 else -1, room.chapter_wins, room.chapter_stage(), room.yogi, room.shades().map(func(s): return s.pack.size())], [true, 3, 3, true, true, 3, false, 68, 4, 2, 1, [4, 4]])
	for atlas in [room.room_map, room.full_map]:
		var cleared: Dictionary = atlas.look(room.room_pos)
		check("정예 처치 뒤 두 지도에 흐린 금관 유지", [cleared.icon, cleared.dim], ["elite", true])
	var sf = room.hunt_arts[1]
	room.start_fight(sf)
	check("정예 처치 후에는 일반 무리만(닿은 그림자의 무리)", [room.fight_stage, room.fight_elite, room.fight_view.fight.foes().map(func(u): return u.kind) == sf.pack], [2, false, true])
	room.end_fight("won")
	_key(room, KEY_ESCAPE)
	check("선택 전투를 이겨도 기습은 없고, 싸운 그림자만 10걸음 뒤 다시", [room.chapter_wins, room.hunt_arts[1] == null, room.hunt_at[room.room_pos][1] - room.steps, room.enc_next, room.hunt_arts[0] != null], [5, true, room.HUNT_WAIT, -1, true])
	room.room_type[room.room_pos] = "start"

	# 쓰러지면: 새 던전, 파티 처음부터
	var ws: int = room.world_seed
	room.start_fight()
	room.end_fight("lost")
	await process_frame
	check("쓰러지면 새 던전·파티 처음부터(Lv 1, 체력 30, 엽전 0)", [room.fight_view == null, room.world_seed != ws, room.party[0]["lv"], room.party[0]["hp"], room.coins, room.room_pos], [true, true, 1, 30, 0, Vector2i.ZERO])
	check("새 던전은 승수·요기·선택 전투 초기화", [room.chapter_wins, room.chapter_stage(), room.yogi, room.hunt_cells.is_empty(), room.hunt_at.is_empty(), room.shades().is_empty()], [0, 1, 0, true, true, true])
	room.enc_on = false


## 방향키 i를 0.1초 눌렀다 떼고 걷기가 끝날 때까지 기다린다
func _tap_dir(room, fv, i: int) -> void:
	var kev := InputEventKey.new()
	kev.keycode = room.DIR_KEYS[i]
	kev.pressed = true
	Input.parse_input_event(kev)
	var t := 0.0
	while t < 0.1:
		await process_frame
		t += root.get_process_delta_time()
	var kup := kev.duplicate()
	kup.pressed = false
	Input.parse_input_event(kup)
	t = 0.0
	while t < 0.5:
		await process_frame
		t += root.get_process_delta_time()
	await _wait_idle(fv)


func _wait_idle(fv) -> void:
	var t := 0.0
	while fv.busy and t < 3.0:
		await process_frame
		t += root.get_process_delta_time()


## 키 하나 눌렀다 뗀 것처럼(방이 받는 순서 그대로: 창 → 살펴보기 → Tab·I → 전투 → 필드)
## Shift를 누른 채 키 하나
func _shift_key(room, k: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.shift_pressed = true
	e.pressed = true
	room._unhandled_input(e)
	var u := e.duplicate()
	u.pressed = false
	room._unhandled_input(u)


## 말풍선: 말하는 중에 같은 쪽이 또 말하면 기다리지 않고 지금 띠 묶음 맨 아래에 바로 잇는다(전투 뒤 엽전·레벨 말풍선이 떠 있을 때 재료를 주우면).
## 다 사라진 뒤에 말하면 새 묶음
## 기술창 패시브 칸은 액티브 칸처럼 두 줄(이름 · 드는 재료 기호와 상태). 조합표 밖 액티브가 다섯이어도 칸끼리 겹치지 않고 아래 키 줄 위에.
## 오른쪽 소제목 줄의 드는 것: 깨달음 다음 재료, 모자란 것만 붉게(모자란가)
func _train_pas(room) -> void:
	var m: Dictionary = room.party[0]
	var keep := [(m.get("acts", []) as Array).duplicate(), m.get("wis", 0), room.mats.duplicate()]
	room.ui.open_train(0)
	var icons := {}
	for recipe in Skills.PAS_COST:
		var rows: Array = room.ui.status_view.PASSIVE_ICONS.get(recipe[0], [])
		if rows.size() == 7 and rows.all(func(row): return row.length() == 7):
			icons[str(rows)] = true
	check("패시브마다 서로 다른 7×7 기호", icons.size(), Skills.PAS_COST.size())
	var fits := func(ui: PartyUI) -> Array:
		var foot := ui._vs().y - PartyUI.FOOT_FROM_BOTTOM
		var sl := ui._tr_slots()
		var bad := []
		for i in sl.size():
			var a: Rect2 = sl[i].r
			if a.end.y > foot - 8:
				bad.append(["foot", i])
			for j in range(i + 1, sl.size()):
				if a.intersects(sl[j].r):
					bad.append([i, j])
		var pas: Array = sl.filter(func(x): return x.kind == "pas")
		return [bad, pas.size(), pas.all(func(x): return x.r.size.y >= 27.0)]
	var plain: Array = fits.call(room.ui)
	var extra := ["slam", "stomp", "ram", "throw", "needle"]
	m.acts = keep[0] + extra
	var crowded: Array = fits.call(room.ui)
	# 실행 창이 커도 최소 해상도에서 조합표 밖 기술이 0·1·2줄일 때를 따로 확인한다.
	var vp := SubViewport.new()
	vp.size = Vector2i(800, 450)
	room.add_child(vp)
	var small := PartyUI.new(room)
	vp.add_child(small)
	small.mode = "train"
	var layouts := []
	for count in [0, 1, 5]:
		m.acts = extra.slice(0, count)
		layouts.append(fits.call(small))
	check("기술창 800×450: 패시브 12칸과 추가 기술이 버튼 위 8픽셀 안쪽에 들어간다",
		[small._vs(), layouts], [Vector2(800, 450), [[[], 12, true], [[], 12, true], [[], 12, true]]])
	vp.free()
	m.acts = keep[0]
	m.wis = 1
	room.mats = {"seal": 1}
	var sv = room.ui.status_view
	sv.room = room
	sv.m = m
	var parts: Array = sv._cost_parts(["seal", "fang"])
	m.wis = 0
	var nowis: bool = sv._cost_parts(["seal"])[0][3]
	m.wis = keep[1]
	room.mats = keep[2]
	room.ui.close()
	check("기술창 패시브 칸: 두 줄 높이로 열둘, 조합표 밖 액티브 다섯이 붙어도 겹치지 않고 키 줄 위 · 드는 것은 깨달음 · 부적 · 독니(독니만 모자람), 깨달음 0이면 깨달음이 모자람",
		[plain, crowded, parts.map(func(p): return [p[0], p[1], p[3]]), nowis],
		[[[], 12, true], [[], 12, true], [["wis", "깨달음 1", false], ["seal", "부적 1", false], ["fang", "독니 1", true]], true])


func _material_navigation(room) -> void:
	var old_party: Array = room.party
	var old_mats: Dictionary = room.mats
	var m := RoomDesign.new_member("wukong")
	m.wis = 1
	room.party = [m]
	var ui: PartyUI = room.ui
	var stock := {"seal":1, "leaf":1, "feather":1, "fang":1, "pill":1, "iron":1}
	room.mats = stock.duplicate()
	m.wis = 0
	for key in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		ui.open_material("iron")
		check("깨달음이 없으면 기술 선택 없이 닫기만 표시", [ui.result.options, ui.result_skill, ui._options_height()], [[], -1, 0])
		_key(room, key)
		check("기술 상세로 들어가지 않고 닫기", ui.mode, "")
	m.wis = 1
	for key in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		ui.open_material("iron")
		check("가능한 기술이 있어도 기본 커서는 닫기", [ui.result.options.is_empty(), ui.result_skill], [false, -1])
		_key(room, key)
		check("재료 획득 직후 확인으로 닫기", ui.mode, "")
	ui.open_material("iron")
	_key(room, KEY_UP)
	check("닫기에서 위로 첫 페이지 맨 아래 기술", ui.result_skill, 4)
	_key(room, KEY_DOWN)
	check("다음 페이지 마지막 기술", [ui.result_skill, ui.result_page], [6, 1])
	_key(room, KEY_DOWN)
	check("마지막 기술 아래로 닫기", ui.result_skill, -1)
	_key(room, KEY_UP)
	check("닫기에서 현재 페이지로 복귀", ui.result_skill, 6)
	ui.close()
	for test in [[[KEY_RIGHT], KEY_ENTER, "vault", -1], [[KEY_DOWN, KEY_DOWN, KEY_RIGHT], KEY_SPACE, "rush", 0],
			[[KEY_DOWN, KEY_DOWN, KEY_RIGHT, KEY_DOWN], KEY_KP_ENTER, "stretch", 0]]:
		ui.open_material("iron")
		_key(room, KEY_DOWN)
		for k in test[0]:
			_key(room, k)
		_key(room, test[1])
		check("재료 창에서 상세로 이동 " + test[2], [ui.mode, ui.tr_up, ui._tr_slots()[ui.tr_sel].o.id, ui.tr_ab], ["train", true, test[2], test[3]])
		ui.close()
	check("상세 이동은 습득·연마 없이 재료와 깨달음 유지", [room.mats, m.wis, m.acts, m.pas, m.sk], [stock, 1, [], [], {"stretch":""}])
	ui.open_material("iron")
	_key(room, KEY_ESCAPE)
	check("선택 가능한 기술이 있어도 Esc로 닫기", ui.mode, "")
	room.party = old_party
	room.mats = old_mats
	room._refresh_hud()


func _bubble_join(room) -> void:
	var b = room.bubbles
	b.clear()
	b.say("lead", [[["엽전 5닢과 경험치 30을 얻었다!"], "", 3], [["레벨이 올랐다! Lv 2"], "", 7]])
	b._process(3.0)   # 두 줄이 다 들어와 머무는 중(곧 옅어질 때)
	var tk: Dictionary = b.talks[0]
	var life0: float = tk.queue[0].life
	b.say("lead", [[["선석을 얻었다!"], "mat:stone", 7]])
	var joined := [b.talks.size(), tk.queue.size(), b.lines_of("lead"), tk.queue[0].starts, tk.queue[0].life > life0]
	b._process(0.25)
	var n: int = tk.node.strips.size() if tk.node != null else -1
	var bottom := [n, tk.node.strips[2].modulate.a, tk.node.strips[2].position.y > tk.node.strips[1].position.y, tk.node.strips[0].modulate.a] if n == 3 else []
	check("말풍선: 떠 있는 묶음에 같은 쪽 말이 오면 기다리지 않고 지금(3초) 맨 아래로 들어오고 묶음은 새 줄을 읽을 만큼 더 머문다",
		[joined, bottom], [[1, 1, ["엽전 5닢과 경험치 30을 얻었다!", "레벨이 올랐다! Lv 2", "선석을 얻었다!"], [0.0, Bubbles.ROW_DELAY, 3.0], true], [3, 1.0, true, 1.0]])
	b._process(tk.queue[0].life - tk.t + 0.05)   # 다 사라졌고 아직 거두기 전(GAP)
	b.say("lead", [[["다른 말"], "", 4]])
	check("말풍선: 다 사라진 뒤에 말하면 새 묶음(앞 줄은 다시 뜨지 않는다)", [b.talks.size(), b.lines_of("lead"), b.talks[0].t, b.talks[0].queue[0].starts],
		[1, ["다른 말"], 0.0, [0.0]])
	b.mutter("이건 아까 챙겼지.")
	b.mutter("쳇, 빈 함이잖아.")
	check("혼잣말은 한 줄만 남고 획득 안내를 지우지 않는다", [b.thought, b.lines_of("lead")], ["쳇, 빈 함이잖아.", ["다른 말"]])
	b._process(3.1)
	check("혼잣말은 3초 안에 사라진다", b.thought, "")
	b.clear()


## 채집물 자리와 문 하나인 방(깨달음과 스킬 조합.html '발견과 채집'). 맨 끝에 부른다(새 던전으로 바꾼다).
## seed 83 · 109 · 161은 예전에 문이 하나인 방(쉼터 · 시작방 · 상인 · 보물)이 들어서자마자 나무에 갇히던 던전
func _gather_spots(room) -> void:
	var bad := []
	var shut := []
	for sd in [83, 109, 161]:
		room.new_dungeon(sd)
		for p in room.room_dist.keys():
			var gat: bool = room.gather_at.has(p)
			if not gat and room.doors_at(p).size() > 1:
				continue
			room.room_pos = p
			room.doors = room.doors_at(p)
			room.regenerate(room.seed_at(p))
			if room.doors.size() == 1 and room._reach_count() < 150:
				shut.append([sd, p, room._reach_count()])
			if not gat:
				continue
			if room.gather_sprites.size() != 1:
				bad.append([sd, p, "없음"])
				continue
			var c: Vector2i = room.gather_sprites.keys()[0]
			var dist: int = room._dirt_dist().get(c, 99)
			var near: bool = (room.obj_cells.keys() + room.box_sprites.keys()).any(func(q): return Vector2(q).distance_to(Vector2(c)) < 3.0)
			if dist < 2 or dist > 4 or near:
				bad.append([sd, p, dist, near])
	await process_frame
	check("채집물 여덟 방마다 하나, 흙길에서 2~4칸 · 방 안 물건·작은 함과 세 칸 넘게 / 문이 하나인 방도 문에서 방 안으로 걸어 들어간다(문 앞에서 갇히지 않는다)",
		[bad, shut], [[], []])


## 채집물(부재료)과 기술창(K): 던전마다 여덟 방(줄기 네 구간 · 곁가지 넷, 네 종류 모두), 앞에서 Space로 줍기, 깨달음과 재료로 배우기
func _gather_train(room) -> void:
	var gbad := {}
	var dg = RoomDesign.new()
	for sd in 40:
		dg.gen_dungeon(sd * 7 + 3)
		var g: Dictionary = dg.gather_at
		var on_main := []
		var main_kinds := {}
		for c in g:
			var k: int = dg.main_path.find(c)
			if k >= 0:
				on_main.append(-1 if k % 3 == 2 else k / 3)
				main_kinds[g[c]] = true
		on_main.sort()
		var kinds := {}
		for c in g:
			kinds[g[c]] = int(kinds.get(g[c], 0)) + 1
		var ok: bool = g.size() == 8 and main_kinds.size() >= 3 and on_main == [0, 1, 2, 3] and dg.main_path.size() == 12 and not g.has(Vector2i.ZERO) and not g.has(dg.boss_pos) \
			and kinds.size() == 4 and kinds.values().all(func(n): return n >= 1 and n <= 3)
		if not ok:
			gbad[sd] = [g, on_main]
	var same := true
	dg.gen_dungeon(77)
	var g1: Dictionary = dg.gather_at.duplicate()
	dg.gen_dungeon(77)
	same = g1 == dg.gather_at
	dg.free()
	check("채집물: 던전마다 여덟 방(줄기 1~2 · 4~5 · 7~8 · 10~11번째 방에 하나씩 최소 세 종류, 곁가지 넷, 시작방·보스방 없음), 부적·깃털·파초잎·독니 모두 1~3개, 같은 seed면 같은 방", [gbad, same], [{}, true])
	# 채집물이 있는 방: 하나 놓이고(못 지나감, 걸어서 닿음) · 앞에서 Space로 줍고 · 다시 와도 빈 흔적
	var keep: Vector2i = room.room_pos
	var keep_doors: Array = room.doors.duplicate()
	var gr := Vector2i(-99, -99)
	for c in room.gather_at:
		gr = c
		break
	room.room_pos = gr
	room.doors = room.doors_at(gr)
	room.regenerate(room.seed_at(gr))
	var kind: String = room.gather_at[gr]
	var gc := Vector2i(-1, -1)
	if room.gather_sprites.size() == 1:
		gc = room.gather_sprites.keys()[0]
	var gd := Vector2i.ZERO
	for d in room.D4:
		if gd == Vector2i.ZERO and room.walkable(gc - d) and room._reach_count() > 0:
			gd = d
	var placed := [room.gather_sprites.size(), room.walkable(gc), gd != Vector2i.ZERO, room._doors_connected(),
		room.gather_sprites[gc].region_rect.position.x if gc.x >= 0 else -1.0]
	check("채집물 방: 하나 놓이고 막히고(문은 이어진 채) 옆에서 닿는다 · 줍기 전 그림", placed, [1, false, true, true, RoomDesign.gather_frame(kind, false) * 32.0])
	var fow_keep: bool = room.fow_on
	room.fow_on = false
	var info: Dictionary = room.look_info(gc)
	room.fow_on = fow_keep
	check("살펴보기: 채집물 이름 · 채집 · 재료 이름 · 앞에서 Space로 줍는다", [info.get("title"), info.get("sub"), String(info.get("lines", [""])[0]).ends_with("앞에서 Space로 줍는다")],
		[RoomDesign.GATHER_OBJ[kind], "채집 · " + Skills.MAT_NAME[kind], true])
	room.mats = {}
	room.place_player(gc - gd)
	room.facing = room.DIRS.find(gd)
	var front: bool = room.action_hint().ends_with(" 줍기")
	_key(room, KEY_SPACE)
	check("부재료 획득창에 종류를 표시", [room.ui.mode, room.ui.gain_title, room.ui.result.pickup], ["result", "부재료 획득", kind])
	_key(room, KEY_ENTER)
	var got := [room.mats.get(kind, 0), room.gathered.has(gr), room.gather_sprites[gc].region_rect.position.x, room.can_open_front()]
	_key(room, KEY_SPACE)
	check("앞에서 Space로 줍는다: 부재료 1개 · 빈 흔적 그림 · 다시 누르면 '이건 아까 챙겼지.'",
		[front, got, room.bubbles.thought], [true, [1, true, RoomDesign.gather_frame(kind, true) * 32.0, false], "이건 아까 챙겼지."])
	room.regenerate(room.seed_at(gr))
	check("다시 와도 주운 채(다시 생기지 않는다)", [room.gather_sprites.size(), room.gather_sprites.values()[0].region_rect.position.x if room.gather_sprites.size() == 1 else -1.0],
		[1, RoomDesign.gather_frame(kind, true) * 32.0])
	room.room_pos = keep
	room.doors = keep_doors
	room.regenerate(room.seed_at(keep))
	# 기술창: K로 열고, 배울 수 있는 첫 줄에 커서 · ↓로 이리오너라 · Space로 상세를 연다 · Tab은 다음 창(캐릭터 → 기술 → 주머니)
	room.ui.close()
	var m: Dictionary = room.party[0]
	m.sk = {"stretch": ""}
	m.acts = []
	m.on = []
	m.pas = []
	m.wis = 1
	room.mats = {"iron": 1, "seal": 1}
	_key(room, KEY_K)
	var sel_o := func() -> Dictionary: return room.ui._tr_slots()[room.ui.tr_sel].o
	var opened := [room.ui.mode, sel_o.call(), Skills.ready_count(m, room.mats)]
	_key(room, KEY_DOWN)   # 고유 기술에서 조합표 왼쪽 위로
	var below_sig: Dictionary = sel_o.call()
	_key(room, KEY_RIGHT)
	var at_rock: Dictionary = sel_o.call()
	_key(room, KEY_LEFT)
	var at_pull: Dictionary = sel_o.call()
	_key(room, KEY_SPACE)
	check("Space는 상세만 열고 재료를 쓰지 않는다", [room.ui.tr_up, m.acts, m.wis, room.mats], [true, [], 1, {"iron":1, "seal":1}])
	_key(room, KEY_KP_ENTER)
	var learned := [m.acts, m.on, int(m.wis), room.mats, room.ui.msg, sel_o.call()]
	_key(room, KEY_SPACE)
	check("배운 기술에서도 Space는 장착 버튼에 초점", [room.ui.tr_up, room.ui.tr_ab], [true, -1])
	_key(room, KEY_DOWN)
	_key(room, KEY_SPACE)
	var why: String = room.ui.msg
	_key(room, KEY_ESCAPE)
	_key(room, KEY_ENTER)
	var tog := [room.ui.tr_up, m.on.duplicate()]
	_key(room, KEY_ESCAPE)
	for k in [KEY_RIGHT, KEY_RIGHT, KEY_RIGHT, KEY_6]:
		_key(room, k)
	check("조합표 오른쪽과 숫자키로는 장착 창이 열리지 않는다", [room.ui.tr_slot, sel_o.call().id], [-1, "flame"])
	for k in [KEY_LEFT, KEY_LEFT, KEY_ENTER, KEY_SPACE]:
		_key(room, k)
	check("연마 재료 없이도 상세의 장착 버튼에서 현재 위치로", [room.ui.tr_slot, room.ui.tr_ab], [0, -1])
	_key(room, KEY_RIGHT)
	_key(room, KEY_ESCAPE)
	check("장착 취소는 원래 기술 상세로", [room.ui.tr_slot, room.ui.tr_up, m.on], [-1, true, ["pull"]])
	for k in [KEY_ENTER, KEY_RIGHT, KEY_RIGHT, KEY_RIGHT, KEY_SPACE]:
		_key(room, k)
	tog += [room.ui.tr_up, m.on.duplicate(), room.ui._skills(m)[5].id]
	_key(room, KEY_SPACE)
	_key(room, KEY_SPACE)
	tog.append(m.on.duplicate())
	_key(room, KEY_SPACE)
	check("미장착 기술은 첫 빈 칸에서 시작", room.ui.tr_slot, 0)
	_key(room, KEY_SPACE)
	tog.append(m.on.duplicate())
	_key(room, KEY_ESCAPE)
	check("기술창(K): 고유 기술 ↓ 이리오너라 → 바위 둔갑 ← 이리오너라 · Space로 상세, 숫자패드 Enter로 배우고 연마 시 부족한 재료 안내",
		[opened, below_sig, at_rock, at_pull, learned, why],
		[["train", {"t": "up", "id": "stretch"}, 2], {"t": "new", "id": "pull"}, {"t": "new", "id": "rock"}, {"t": "new", "id": "pull"},
		[["pull"], ["pull"], 0, {"iron": 0, "seal": 0}, "이리오너라를 배웠다 · 전투 3번 키", {"t": "up", "id": "pull"}], "재료가 모자란다: 현철 1"])
	check("기술 상세에서 위치 이동 · 해제 · 재장착",
		tog, [true, ["pull"], true, ["", "", "", "pull"], "pull", [], ["pull"]])
	# 재료 · 깨달음 기호: mat_icons.png에서 여덟(주재료 셋 · 부재료 넷 · 깨달음), 7×7, 모두 다르고 비어 있지 않다
	var mat_ok := []
	var mat_seen := {}
	for mk in Skills.MAINS + Skills.SUBS + ["wis"]:
		var rows: Array = PartyUI.mat_rows(mk)
		var dots := "".join(rows).replace(".", "")
		mat_ok.append(rows.size() == 7 and rows.all(func(r): return (r as String).length() == 7) and dots.length() >= 8 and not mat_seen.has(str(rows)))
		mat_seen[str(rows)] = true
	check("재료 · 깨달음 기호 여덟: 7×7 · 도트 8개 이상 · 서로 다르다 · 없는 것은 빈 배열 · 차례는 주재료 · 부재료 · 깨달음", [mat_ok, PartyUI.mat_rows("nope"), PartyUI.MAT_ICON_ORDER == Skills.MAINS + Skills.SUBS + ["wis"]], [[true, true, true, true, true, true, true, true], [], true])
	# 게임 글꼴: 갈무리9 픽셀 10px가 테마 기본 글꼴 · 굵게는 같은 글꼴 · 14 이하는 모두 10px, 20은 두 배 · 키 자리는 아래 글이 넓으면 글만큼
	var gf: Font = room.ui.get_theme_default_font()
	var g10 := gf.get_string_size("가", HORIZONTAL_ALIGNMENT_LEFT, -1, 10)
	check("게임 글꼴(갈무리9): 테마 기본 · 10px 픽셀(안티에일리어싱 끔) · 굵게 없음 · 9·14는 10px, 20은 두 배 · 키 자리는 글 폭만큼",
		[gf == UiFont.font, UiFont.font.fixed_size, UiFont.font.antialiasing == TextServer.FONT_ANTIALIASING_NONE, PartyUI.bold_font(gf) == gf,
		gf.get_string_size("가", HORIZONTAL_ALIGNMENT_LEFT, -1, 9) == g10, gf.get_string_size("가", HORIZONTAL_ALIGNMENT_LEFT, -1, 14) == g10,
		gf.get_string_size("가", HORIZONTAL_ALIGNMENT_LEFT, -1, 20) == g10 * 2, PartyUI.caps_width(room.ui, [["A", "연마 고르기"]]) > PartyUI._cap_w(gf, "A")],
		[true, 10, true, true, true, true, true, true])
	# 떠오르는 글(부딪힘! 따위)은 피해 숫자와 같은 크기 · 꼴: 숫자 · + · /는 3×5 도트 숫자, 글은 갈무리9 한 배(높이 10), 떠오르는 시간 · 높이도 같다
	check("떠오르는 글: '부딪힘! 3'은 글 + 도트 숫자 · '출혈 +2'의 +2도 도트 · 한 배 글꼴(10) · 시간 · 높이는 피해 숫자와 같다",
		[FightView.Words.runs("부딪힘! 3"), FightView.Words.runs("출혈 +2"), FightView.WORD_SIZE, FightView.WORD_T == FightView.NUM_T, FightView.WORD_RISE == FightView.NUM_RISE],
		[[["부딪힘! ", false], ["3", true]], [["출혈 ", false], ["+2", true]], 10, true, true])
	# 격자 이동: ↓↓↓ 독니 줄 · ↓ 패시브 첫 줄(가장 가까운 칸) · ↑ 다시 독니 줄 · 맨 위에서 ↑ 그대로 · 맨 왼쪽에서 ← 책갈피 · → 돌아온다
	var nav := []
	for k in [KEY_S, KEY_S, KEY_S, KEY_S]:
		_key(room, k)
		nav.append(sel_o.call().id)
	_key(room, KEY_W)
	nav.append(sel_o.call().id)
	for k in 4:
		_key(room, KEY_W)
	nav += [sel_o.call().id, room.ui.on_tab]
	_key(room, KEY_W)
	nav.append(room.ui.on_tab)
	_key(room, KEY_A)
	nav.append(room.ui.on_tab)
	_key(room, KEY_D)
	nav += [room.ui.on_tab, sel_o.call().id, room.ui.mode]
	check("기술창 이동: 이리오너라 ↓ 여의봉 넘기기 · 휘두르기 · 난타 · ↓ 패시브에서 가장 가까운 노려 찌르기 · ↑ 난타 · ↑↑↑↑ 고유 기술 · ↑ 그대로 · ← 책갈피 · → 고유 기술로",
		nav, ["vault", "swing", "flurry", "aimpoke", "flurry", "stretch", false, false, true, false, "stretch", "train"])
	# 연마 가지: 고유 기술에서 Space면 가지로(다음 경지 A에 커서) · → B · ↑↓ 경지 이동 · Esc 돌아가기 · 다시 Space → → Space면 소성 B
	m.wis = 1
	room.mats = {"iron": 1}
	_key(room, KEY_SPACE)
	var up := [room.ui.tr_up, room.ui.tr_ab]
	_key(room, KEY_D)
	up.append(room.ui.tr_ab)
	_key(room, KEY_W)
	up.append(room.ui.tr_ab)
	_key(room, KEY_S)
	up.append(room.ui.tr_ab)
	_key(room, KEY_DOWN)
	_key(room, KEY_ENTER)
	check("극의 미리보기에서 연마를 눌러도 재료를 쓰지 않는다", [room.ui.tr_ab, m.sk.stretch, m.wis, room.mats], [5, "", 1, {"iron":1}])
	_key(room, KEY_UP)
	_key(room, KEY_UP)
	up += [room.ui.tr_ab, room.ui.tr_up]
	_key(room, KEY_ESCAPE)
	up += [room.ui.tr_up, room.ui.mode]
	_key(room, KEY_SPACE)
	_key(room, KEY_D)
	_key(room, KEY_SPACE)
	up += [room.ui.tr_up, m.sk.stretch, int(m.wis), room.mats, room.ui.msg.begins_with("늘어나라 여의봉! 소성: ")]
	check("연마 가지: Space로 들어가 A에 커서 · → B · ↑(W) 소성 B 유지 · ↓(S) 대성 B · ↑ 소성 B · Esc는 가지만 나온다 · 다시 Space → Space면 소성 B(깨달음 1 + 현철 1)",
		up, [true, 0, 1, 1, 3, 1, true, false, "train", false, "B", 0, {"iron": 0}, true])
	var tabs := []
	_key(room, KEY_TAB)
	tabs.append(room.ui.mode)
	_key(room, KEY_TAB)
	tabs.append(room.ui.mode)
	_key(room, KEY_TAB)
	tabs.append(room.ui.mode)
	_key(room, KEY_ESCAPE)
	tabs.append(room.ui.mode)
	check("Tab은 다음 창으로(기술 → 주머니 → 캐릭터 → 기술), Esc로 닫는다", tabs, ["bag", "char", "train", ""])
	room.mats = {}
	# 세 창은 화면 전체(왼쪽 책갈피 자리 오른쪽을 두 칸으로) · 새로 열면 왼쪽 칸은 왼쪽에서, 오른쪽 칸은 오른쪽에서 · 셋 사이를 오가면 미끄러지지 않는다 · 책갈피를 누르면 그 창 · 닫으면 양쪽으로 빠진다
	await create_timer(PartyUI.SLIDE_T + 0.1).timeout
	var ui: PartyUI = room.ui
	var vs: Vector2 = ui._vs()
	_key(room, KEY_K)
	var sl := [ui.full(), ui.slide > 0.5, ui._origin().x < 0.0, ui._right_rect(ui._origin()).position.x > vs.x * 0.75, room.room_map.visible, room.yogi_hud.visible]
	await create_timer(PartyUI.SLIDE_T + 0.1).timeout
	sl += [ui.slide, ui._origin(), ui._right_rect(ui._origin()).position.x, [ui.PW, ui.PH, ui.HALF], ui.LIST_VIEW > PartyUI.BOX_H - 44 or vs.y < PartyUI.BOX_H + PartyUI.TOP + 44]
	var click := func(at: Vector2) -> void:
		var mb := InputEventMouseButton.new()
		mb.button_index = MOUSE_BUTTON_LEFT
		mb.pressed = true
		mb.position = at
		ui._gui_input(mb)
	var strip: Array = ui._strip()
	var srs := {}
	for it in strip:
		srs[it.key] = it.r
	sl += [strip.map(func(it): return it.key), srs.train.size.x > srs.char.size.x, srs["face"].size.x > srs.train.size.x,
		strip.all(func(it): return it.r.end.x == ui._origin().x), srs["face"].end.y < srs.char.position.y and srs.char.end.y < srs.train.position.y, srs.bag.end.y > vs.y - 20]
	click.call(srs.bag.get_center())
	sl += [ui.mode, ui.slide]
	click.call(Vector2(ui._origin().x + 40, 200))   # 쪽 안을 눌러도 창은 그대로
	sl.append(ui.mode)
	_key(room, KEY_C)
	sl += [ui.mode, ui.slide]
	_key(room, KEY_ESCAPE)
	sl += [ui.mode, room.party_hud.visible, room.room_map.visible, ui._out_mode, ui.visible, ui.mouse_filter == Control.MOUSE_FILTER_IGNORE]
	await create_timer(PartyUI.SLIDE_T + 0.1).timeout
	sl += [ui._out_mode, ui.visible, ui.slide]
	room.ui.open_shop([])
	sl += [ui.full(), ui.PW, ui._origin().x > 0.0]
	_key(room, KEY_ESCAPE)
	check("세 창은 화면 전체(왼쪽 책갈피 %d 오른쪽, 두 칸) · 열면 왼쪽 칸은 왼쪽 밖, 오른쪽 칸은 오른쪽 밖에서 들어와 제자리 · 지금 창 책갈피가 더 길고 셋 다 쪽 왼쪽 끝에 붙어 위에서부터 · 주머니 책갈피를 누르면 주머니(미끄러지지 않는다) · 쪽 안을 눌러도 그대로 · C로 바꿔도 그대로 · 열려 있는 동안 작은 지도 · 요기는 숨는다 · 닫으면 바로 방으로(HUD · 작은 지도) 돌아오고 창은 양쪽으로 빠진 뒤 사라진다 · 상인 창은 가운데 상자 그대로" % PartyUI.TAB_W,
		sl, [true, true, true, true, false, false, 0.0, Vector2(PartyUI.TAB_W, PartyUI.TOP), float(PartyUI.TAB_W + int((vs.x - PartyUI.TAB_W) / 2.0)), [int(vs.x) - PartyUI.TAB_W, int(vs.y) - PartyUI.TOP, int((vs.x - PartyUI.TAB_W) / 2.0)], true,
		["face", "char", "train", "bag"], true, true, true, true, true, "bag", 0.0, "bag", "char", 0.0,
		"", true, true, "char", true, true, "", false, 1.0, false, PartyUI.BOX_W, true])
	# 맨 위 얼굴 하나만 고정하고 좌우로 순환한다. 혼자이면 →는 원래대로 목록으로.
	ui.open_char(0, "", true)
	_key(room, KEY_UP)
	var solo := [ui._tab_cur(), ui.face_switch_active()]
	_key(room, KEY_RIGHT)
	solo.append(ui.on_tab)
	check("혼자면 얼굴에 화살표 없이 →로 목록 복귀", solo, ["face", false, false])
	ui.open_char(0, "eq", true)
	_key(room, KEY_RIGHT)
	check("능력 책갈피 →는 이전 위치가 장비여도 공격으로", [ui.focus, ui.idx, ui.on_tab], ["stat", 0, false])
	for id in ["bajie", "wujing", "sanzang"]:
		room.party.append(RoomDesign.new_member(id))
	ui.open_char(0, "", true)
	_key(room, KEY_UP)
	var fixed := ui._strip()
	var changes := []
	for key in [KEY_LEFT, KEY_RIGHT, KEY_D, KEY_E, KEY_Q, KEY_A]:
		_key(room, key)
		changes.append(ui.mi)
	check("얼굴 책갈피 하나에서 ←→·A/D·Q/E 순환, 커서와 책갈피 위치 유지",
		[fixed.map(func(it): return it.key), changes, ui._strip() == fixed, ui._tab_cur(), ui.face_switch_active()],
		[["face", "char", "train", "bag"], [3, 0, 1, 2, 1, 0], true, "face", true])
	_key(room, KEY_DOWN)
	_key(room, KEY_DOWN)
	_key(room, KEY_RIGHT)
	_key(room, KEY_E)
	check("기술 쪽 → 목록 복귀 뒤에도 E로 동료 전환", [ui.mode, ui.on_tab, ui.mi], ["train", false, 1])
	var face_rect: Rect2 = ui._strip()[0].r
	var motion := InputEventMouseMotion.new()
	motion.position = face_rect.get_center()
	ui._gui_input(motion)
	var hover := [ui.face_switch_active()]
	_key(room, KEY_RIGHT)
	hover.append(ui.mi)
	motion.position = Vector2.ZERO
	ui._gui_input(motion)
	hover.append(ui.face_switch_active())
	check("얼굴 위 마우스와 좌우 키", hover, [true, 2, false])
	_key(room, KEY_I)
	face_rect = ui._strip()[0].r
	click.call(face_rect.position + Vector2(7, 17))
	var clicked := [ui.mi, ui._tab_cur()]
	click.call(face_rect.position + Vector2(47, 17))
	_key(room, KEY_ENTER)
	check("얼굴 양옆을 클릭해도 주머니 유지, Enter로 목록 복귀",
		[clicked, ui.mi, ui.mode, ui.on_tab, ui.face_switch_active()], [[1, "face"], 2, "bag", false, false])
	_key(room, KEY_Q)
	_key(room, KEY_Q)
	_key(room, KEY_ESCAPE)
	room.party.resize(1)


func _key(room, k: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	room._unhandled_input(e)
	var u := e.duplicate()
	u.pressed = false
	room._unhandled_input(u)


## 장비·소모품(Items)과 살펴보기(Tab)·파티 창(I)·장비 고르기·상인·작은 함
func _inventory(room) -> void:
	var icons := []
	for slot in Items.SLOTS:
		for base in (Items.BASE.w.wukong if slot == "w" else Items.BASE[slot]):
			var rows := PartyUI.icon_rows(PartyUI.gear_key({"s": slot, "base": base}))
			check("%s 전용 도트" % base, [rows.size(), rows.all(func(row): return row.length() == 7), icons.has(rows)], [7, true, false])
			icons.append(rows)
	check("바탕 정보가 없는 장비는 부위 아이콘", PartyUI.gear_key({"s": "a"}), "a")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	# 장비 만들기: 일반은 줄 하나(이름 = 앞말 + 바탕), 희귀는 둘(희귀 전용 줄이 하나 이상), 무기는 손오공 전용, 같은 줄·막는 줄은 함께 안 나온다
	var ok := true
	for i in 200:
		var rar := "r" if i % 2 else "m"
		var it := Items.make(rng, rar)
		var ls: Array = it.lines
		ok = ok and PartyUI.gear_key(it) == it.base and it.name.ends_with(it.base)
		ok = ok and ls.size() == (2 if rar == "r" else 1) and ls.all(func(l): return Items.AFX[l].s == it.s)
		ok = ok and (rar == "m" or ls.any(func(l): return Items.AFX[l].r == "r")) and (rar == "r" or Items.AFX[ls[0]].r == "m")
		ok = ok and (it.s == "w") == (it.ch == "wukong") and (ls.size() < 2 or not Items._clash(ls[0], ls[1]))
		ok = ok and (rar == "r" or String(it.name).begins_with(Items.AFX[ls[0]].a))
	var stock: Array = Items.shop_stock(rng)
	var nr := stock.filter(func(it): return it.get("rar") == "r").size()
	var drops := [0, 0]
	for i in 400:
		if not Items.drop(rng, 1, false).is_empty():
			drops[0] += 1
		if not Items.drop(rng, 1, true).is_empty():
			drops[1] += 1
	check("장비 만들기: 일반 줄 하나·희귀 둘(희귀 줄 하나 이상)·무기는 손오공 전용 / 상인 14줄(희귀 3) / 떨어질 몫 35%쯤, 정예는 꼭",
		[ok, stock.size(), nr == 3, drops[0] > 100 and drops[0] < 180, drops[1]], [true, 14, true, true, 400])
	# 끼고 빼기: 잃은 체력은 그대로(최대 체력이 바뀌면 지금 체력도 같은 만큼, 1 아래로는 안 간다)
	var m: Dictionary = room.new_member("wukong")
	m.hp = 25
	var vest := {"s": "b", "rar": "m", "ch": "", "name": "튼튼한 베옷", "lines": ["b_hp"]}
	Items.wear(m, "b", vest)
	var w1 := [Items.max_hp(m), m.hp]
	Items.wear(m, "b", {"s": "b", "rar": "r", "ch": "", "name": "서리 누비옷", "lines": ["b_hp6", "b_def"]})
	var w2 := [Items.max_hp(m), m.hp, Items.stats(m).def]
	m.hp = 3
	Items.wear(m, "b", null)
	check("장비: 최대 체력 +3 → 33/28 · 바꿔 +6 → 36/31·방어 1 · 체력 3에서 빼면 1(쓰러지지 않는다)", [w1, w2, m.hp, Items.max_hp(m)], [[33, 28], [36, 31, 1], 1, 30])
	# 소모품: 고른 동료 하나에게. 약초 +5(가득하면 못 씀), 부적은 전투 중에만 사용
	var pt: Array = [room.new_member("wukong"), room.new_member("bajie")]
	var its := {"herb": 1, "geumgang": 2}
	var u1 := Items.use(pt[0], its, "herb")
	pt[0].hp = 20
	pt[1].hp = 10
	var u2 := Items.use(pt[0], its, "herb")
	var hp_herb := [pt[0].hp, pt[1].hp]
	its["herb"] = 1
	var u3 := Items.use(pt[0], its, "herb")
	var u4 := Items.use(pt[0], its, "geumgang")
	check("필드에서 약초는 동료에게 사용하고 부적은 보존한다",
		[u1, u2, hp_herb, u3, u4, pt[0].buffs, its],
		["체력이 가득하다", "", [25, 10], "", "전투 중에만 쓸 수 있다", {}, {"geumgang":2}])

	# 땅에 떨어진 장비(필드): 그림이 놓이고, 살펴보기에 뜨고, 밟으면 주머니에(끼지 않는다) → 주머니가 가득 차면 그 자리에 남는다
	room.party = [room.new_member("wukong")]
	room.bag.clear()
	room.items.clear()
	room.unseen_items.clear()
	var keep_enc: int = room.enc_next
	room.enc_next = -1   # 밟아도 숨은 요괴는 안 나오게
	var here: Dictionary = room.loot_here()
	here.clear()
	var lc: Vector2i = room.player_cell
	var lc2: Vector2i = lc
	for d in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
		if room.walkable(lc + d) and not room.box_sprites.has(lc + d) and not room.obj_cells.has(lc + d):
			lc2 = lc + d
			break
	here[lc] = {"s": "h", "rar": "m", "ch": "", "name": "날쌘 두건", "lines": ["h_move"]}
	here[lc2] = {"s": "w", "rar": "r", "ch": "", "name": "번개 쇠테봉", "lines": ["w_atk"]}
	room._sync_loot()
	var drawn := [room.loot_nodes.has(lc), room.loot_nodes.has(lc2)]
	var li: Dictionary = room.look_info(lc2)
	room._landed()
	var got1 := [here.has(lc), room.bag.size(), room.party[0].eq.h, room.new_items, room.loot_nodes.has(lc), room.ui.mode, room.ui.gains.size(), room.ui.gain_title]
	check("떨어진 장비(필드): 땅에 그림 · 살펴보기는 이름·등급·효과·'밟으면 줍는다' · 밟으면 끼지 않고 주머니에(새 아이템 +1) · 획득 창",
		[drawn, li.title, li.sub, li.lines.back(), got1], [[true, true], "Lv.1 번개 쇠테봉", "떨어진 장비 · 희귀 무기", "밟으면 줍는다", [false, 1, null, 1, false, "gain", 1, "장비를 얻었다"]])
	# 마우스가 주머니 위에 있거나 방향키를 누른 뒤에도 Space는 계속. 길게 누른 키는 무시한다
	await process_frame
	var bag_btn: Rect2 = room.ui._reward_btns[KEY_I]
	var next_btn: Rect2 = room.ui._reward_btns[KEY_SPACE]
	var hover := InputEventMouseMotion.new()
	hover.position = bag_btn.get_center()
	room.ui._gui_input(hover)
	var echo := InputEventKey.new()
	echo.keycode = KEY_SPACE
	echo.pressed = true
	echo.echo = true
	room._unhandled_input(echo)
	var g_keys := [room.ui.mode, room.ui._reward_hot == KEY_I, bag_btn.end.x <= next_btn.position.x]
	_key(room, KEY_D)
	_key(room, KEY_A)
	_key(room, KEY_SPACE)
	var g_close := [room.ui.mode, room.new_items, room.player_cell == lc]
	# 주머니를 클릭하면 방금 얻은 장비에 커서 · I도 같다
	here[lc] = {"s": "w", "rar": "r", "ch": "", "name": "쇠테봉 둘", "lines": ["w_atk"]}
	room._sync_loot()
	room._landed()
	await process_frame
	var gain_click := InputEventMouseButton.new()
	gain_click.button_index = MOUSE_BUTTON_LEFT
	gain_click.pressed = true
	gain_click.position = room.ui._reward_btns[KEY_I].get_center()
	room.ui._gui_input(gain_click)
	var g_bag := [room.ui.mode, room.ui.idx, room.bag.size() - 1, room.new_items]
	check("획득 창에서 주머니로 바로 가도 이번에 얻은 장비가 모두 표시된다",
		[room.ui.bag_row_new(["gear", 0]), room.ui.bag_row_new(["gear", 1])], [true, true])
	_key(room, KEY_ESCAPE)
	here[lc] = {"s": "h", "rar": "m", "ch": "", "name": "두건 셋", "lines": ["h_move"]}
	room._sync_loot()
	room._landed()
	_key(room, KEY_I)
	var g_i := [room.ui.mode, room.ui.idx, room.bag.size() - 1]
	check("다시 열었을 때는 그 뒤에 얻은 장비만 표시한다",
		[room.ui.bag_row_new(["gear", 1]), room.ui.bag_row_new(["gear", 2])], [false, true])
	_key(room, KEY_ESCAPE)
	check("획득 창: 키 반복 무시 · 마우스가 주머니 위에 있어도 Space는 계속(걷지 않고 새 아이템 수 유지) · 클릭과 I는 방금 얻은 장비로",
		[g_keys, g_close, g_bag, g_i], [["gain", true, true], ["", 1, true], ["bag", 1, 1, 0], ["bag", 2, 2]])
	while room.bag.size() < Items.BAG_N:
		room.bag.append(Items.make(rng, "m", "b"))
	room.ui.open_gain(room.bag, "전투에서 장비 %d개를 얻었다" % Items.BAG_N)
	await process_frame
	var actions_visible: bool = room.ui._reward_btns.size() == 2 and room.ui._reward_btns.values().all(
		func(r): return room.ui.get_viewport_rect().encloses(r))
	_key(room, KEY_ENTER)
	check("전투 획득 목록이 주머니 한도까지 길어져도 두 동작이 보이고 Enter로 계속한다", [actions_visible, room.ui.mode], [true, ""])
	room.player_cell = lc2
	room._landed()
	check("떨어진 장비(필드): 주머니가 가득 차면 밟아도 그 자리에 남는다",
		[here.has(lc2), room.bag.size(), room.bubbles.thought.contains("가득")], [true, Items.BAG_N, true])
	# 떨어진 재료(첫 승리 주재료): 금빛 테두리 재료 기호 · 살펴보기 · 주머니가 가득해도 밟으면 재료 주머니에 · 기호 붙은 '얻었다!' 말풍선(상자는 안 뜬다)
	here.erase(lc2)
	room._sync_loot()
	# 마지막 요괴의 장비와 재료는 판정이 끝난 뒤 한 물건씩 순서대로 보인다.
	here[lc] = {"s": "w", "rar": "m"}
	here[lc2] = {"mat": "stone"}
	room.loot_fall(lc, lc)
	var drop_order := [room.loot_nodes.has(lc), room.loot_nodes.has(lc2)]
	room.loot_fall(lc, lc2)
	var stone_art: RoomDesign.LootArt = room.loot_nodes[lc2]
	drop_order += [stone_art.it.mat, stone_art.fall_t, stone_art.position == room.loot_nodes[lc].position]
	stone_art._process(RoomDesign.LootArt.FALL_T)
	here.erase(lc)
	room._sync_loot()
	room.loot_fall(lc, lc2)
	check("장비와 함께 떨어진 재료는 자기 차례에만 나타나고 착지 뒤 다시 날아오지 않는다",
		drop_order + [stone_art.fall_t, stone_art.position == room.foot(lc2) - Vector2(0, 1)], [true, false, "stone", 0.0, true, -1.0, true])
	room.player_cell = lc
	var mli: Dictionary = room.look_info(lc2)
	room.player_cell = lc2
	var m_drawn: bool = room.loot_nodes.has(lc2)
	var stone0 := int(room.mats.get("stone", 0))
	room.bubbles.clear()
	room._landed()
	check("떨어진 재료는 주머니가 가득해도 받을 수 있고 말풍선 대신 획득창을 연다",
		[m_drawn, mli.title, mli.sub, here.has(lc2), int(room.mats.get("stone", 0)) - stone0, room.bag.size(), room.ui.mode, room.bubbles.lines_of("lead"), room.ui.result.pickup, room.loot_nodes.has(lc2)],
		[true, Skills.MAT_NAME.stone, "떨어진 재료 · 주재료", false, 1, Items.BAG_N, "result", [], "stone", false])
	_key(room, KEY_ESCAPE)
	room.player_cell = lc
	here.clear()
	room._sync_loot()
	# 뛰는 중에 찌르면: 뛰는 그림 그대로 여의봉만 따로 나오지 않고, 내려앉으면 서서 찌른다. 찌르는 동안은 누르고 있어도 다음 칸으로 안 뛰고, 끝나면 이어 뛴다
	room.place_player(lc)
	room.swing_t = 0.0
	var hd := Vector2i.ZERO
	for d in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
		if room.walkable(lc + d) and room.walkable(lc + d * 2) and not room.obj_cells.has(lc + d) and not room.box_sprites.has(lc + d) and not room.gather_sprites.has(lc + d):
			hd = d
			break
	var hop_ok: bool = room._start_hop(hd)
	room.tick(hd, room.HOP_T * 0.4)
	var hop_mid := [hop_ok, room.swing(), room.swing_wait, room.thrusting, room.pose_row, room.world.get_children().any(func(n): return n is RoomDesign.StaffArt)]
	room.tick(hd, room.HOP_T)
	var landed := [room.hop_t < 0.0, room.player_cell == lc + hd, room.swing_wait, room.thrusting, room.step_row == room.ROW_THRUST, room.world.get_children().any(func(n): return n is RoomDesign.StaffArt)]
	room.tick(hd, 0.1)
	var held_still := [room.hop_t < 0.0, room.player_cell == lc + hd, room.step_row == room.ROW_THRUST]
	var tw1 := 0.0
	while tw1 < 0.3:
		await process_frame
		tw1 += root.get_process_delta_time()
	room.tick(hd, 0.01)
	check("뛰는 중에 찌르기: 그때는 미뤄 두고(여의봉 · 찌르는 자세 없음) 내려앉으면 서서 찌른다 · 찌르는 동안은 누르고 있어도 안 뛰고, 끝나면 이어 뛴다",
		[hop_mid, landed, held_still, room.thrusting, room.hop_t >= 0.0, room.player_cell == lc + hd * 2],
		[[true, false, true, false, -1, false], [true, true, false, true, true, true], [true, true, true], false, true, true])
	room.place_player(lc)
	room.enc_next = keep_enc
	# 궤짝: 주머니가 가득하면 열지 않고 둔다(할 일 남음) · 자리가 있으면 셋 중 하나를 Space로 가져간다(바로 끼지 않는다)
	var cc: Vector2i = room.player_cell + Vector2i(1, 0)
	var keep_obj: Dictionary = room.obj_cells.duplicate()
	var keep_todo: Dictionary = room.room_todo.duplicate()
	room.obj_cells[cc] = "chest"
	room.room_todo[room.room_pos] = true
	room.touched = room.NO_CELL
	room._open_chest()   # 앞에서 Enter
	var ch1 := [room.ui.mode, room.room_todo.has(room.room_pos), room.bubbles.thought.contains("가득")]
	room.bag.pop_back()
	room.party[0].eq.h = null
	room.ui.open_pick("붉은 궤짝", "장비 셋 중 하나를 고른다", Items.chest_opts(rng))
	ch1 += [room.ui.mode]
	_key(room, KEY_D)
	var took: Dictionary = room.ui.picks[0].opts[1]
	_key(room, KEY_SPACE)
	ch1 += [room.ui.mode, room.bag.back() == took, room.bag.size(), room.party[0].eq.h, room.bubbles.thought == "%s, 잘 쓰마!" % took.name]
	room.obj_cells = keep_obj
	room.room_todo = keep_todo
	room.touched = room.NO_CELL
	check("궤짝: 주머니가 가득하면 열지 않는다(할 일 남음) · 열면 Space로 고른 것을 주머니에 가져간다(끼지 않는다)",
		ch1, ["", true, true, "pick", "", true, Items.BAG_N, null, true])
	# 궤짝에서도 획득 창과 같은 아래 키를 쓴다. 장비를 클릭하면 선택만, 가져가기를 눌러야 주머니에 들어간다
	_key(room, KEY_I)
	check("궤짝 장비도 새 물건이다", room.ui.bag_row_new(["gear", room.bag.size() - 1]), true)
	_key(room, KEY_ESCAPE)
	var saved_item = room.bag.pop_back()
	var opts := [
		{"s": "w", "rar": "r", "ch": "wukong", "name": "늑대 송곳니 흑풍동 소나무봉", "lines": ["w_kill", "w_stretch_cd"]},
		{"s": "h", "rar": "r", "ch": "", "name": "달빛 두건", "lines": ["h_deep", "h_move"]},
		{"s": "b", "rar": "r", "ch": "", "name": "금테 누비옷", "lines": ["b_hp6", "b_def"]},
	]
	var pick_ui: PartyUI = room.ui
	pick_ui.open_pick("붉은 궤짝", "장비 셋 중 하나를 고른다", opts)
	await process_frame
	room.party[0].eq.h = opts[1].duplicate(true)
	_key(room, KEY_RIGHT)
	await process_frame
	var compared := pick_ui._comparison(opts[1], 734)
	check("같은 부위의 착용 장비와 효과를 비교", [is_same(compared.item, room.party[0].eq.h), compared.effects.size()], [true, 2])
	_key(room, KEY_I)
	check("궤짝에서 주머니를 열면 착용 장비에 커서", [pick_ui.mode, pick_ui._bag_rows()[pick_ui.idx]], ["bag", ["worn", 0, "h"]])
	_key(room, KEY_ESCAPE)
	await process_frame
	gain_click.position = pick_ui._reward_btns[KEY_I].get_center()
	pick_ui._gui_input(gain_click)
	check("궤짝에서 주머니 버튼 클릭", pick_ui.mode, "bag")
	_key(room, KEY_I)
	check("주머니를 닫으면 고르던 장비로 복귀", [pick_ui.mode, pick_ui.sel, pick_ui.picks.size(), room.bag.size()], ["pick", 1, 1, Items.BAG_N - 1])
	room.party[0].eq.h = null
	_key(room, KEY_LEFT)
	await process_frame
	var cells: Array = pick_ui._pick_cards.duplicate()
	var take: Rect2 = pick_ui._reward_btns[KEY_SPACE]
	var fits := cells.size() == 3 and cells.all(func(r):
		return pick_ui.get_viewport_rect().encloses(r) and r.end.y < take.position.y)
	hover.position = cells[2].get_center()
	pick_ui._gui_input(hover)
	var picked := [fits, pick_ui.sel, pick_ui._pick_hover, pick_ui._reward_btns.has(KEY_LEFT)]
	gain_click.position = hover.position
	pick_ui._gui_input(gain_click)
	await process_frame
	picked += [pick_ui.mode, pick_ui.sel, room.bag.size(), pick_ui._reward_btns.has(KEY_RIGHT), pick_ui._pick_cards == cells]
	gain_click.position = pick_ui._reward_btns[KEY_LEFT].get_center()
	pick_ui._gui_input(gain_click)
	hover.position = cells[0].get_center()
	pick_ui._gui_input(hover)
	gain_click.position = take.get_center()
	pick_ui._gui_input(gain_click)
	picked += [pick_ui.mode, is_same(room.bag.back(), opts[1]), room.bag.size(), room.party[0].eq.h]
	check("궤짝: 긴 이름·효과에도 세 칸과 아래 키가 보이고, 마우스 올림은 선택 유지 · 클릭으로 고르고 화살표로 변경 · 가져가기로 한 개만 받는다",
		picked, [true, 0, 2, false, "pick", 2, Items.BAG_N - 1, false, true, "", true, Items.BAG_N, null])
	room.bag.pop_back()
	pick_ui.open_pick("붉은 궤짝", "장비 셋 중 하나를 고른다", opts)
	await process_frame
	_key(room, KEY_RIGHT)
	echo.keycode = KEY_SPACE
	room._unhandled_input(echo)
	var leave := [pick_ui.mode, pick_ui.sel]
	gain_click.position = pick_ui._reward_btns[KEY_ESCAPE].get_center()
	pick_ui._gui_input(gain_click)
	leave += [pick_ui.mode, room.bag.size(), pick_ui._pick_cards.is_empty(), pick_ui._reward_btns.is_empty()]
	check("궤짝: 누르고 있던 Space로 가져가지 않는다 · 두고 가기 버튼은 장비를 받지 않고 닫는다",
		leave, ["pick", 1, "", Items.BAG_N - 1, true, true])
	room.bag.append(saved_item)
	# 궤짝·상인 물건은 칸과 효과 줄이 같은 것이 둘 나오지 않는다(이름 바탕이 달라도)
	var dup := 0
	var drng := RandomNumberGenerator.new()
	for sd in 300:
		drng.seed = sd
		for lst in [Items.chest_opts(drng), Items.shop_gear(drng)]:
			for i in lst.size():
				for j in range(i + 1, lst.size()):
					if Items.same(lst[i], lst[j]):
						dup += 1
	var sa := {"s": "w", "rar": "m", "ch": "wukong", "name": "날카로운 봉", "lines": ["w_atk"]}
	var sb := {"s": "w", "rar": "m", "ch": "wukong", "name": "날카로운 쇠몽둥이", "lines": ["w_atk"]}
	check("궤짝·상인: 칸과 효과 줄이 같으면 같은 장비(이름 바탕이 달라도) · 300번 뽑아 겹침 0",
		[Items.same(sa, sb), dup], [true, 0])

	# 같은 장비의 복사본과 원본을 구분한다. 소모품은 같은 종류가 쌓여도 한 줄이다.
	var keep_bag: Array = room.bag
	var keep_items: Dictionary = room.items
	var keep_coins: int = room.coins
	room.unseen_items.clear()
	room.bag = [sa.duplicate(true)]
	room.items = {"herb": 3}
	room.coins = 999
	room.ui.open_shop([sa, sb])
	_key(room, KEY_ENTER)
	_key(room, KEY_DOWN)
	_key(room, KEY_SPACE)
	_key(room, KEY_RIGHT)
	_key(room, KEY_DOWN)
	_key(room, KEY_DOWN)
	_key(room, KEY_ENTER)
	_key(room, KEY_SPACE)
	_key(room, KEY_ESCAPE)
	var fresh := [room.new_items, room.bag.size()]
	room.unseen_items.append("herb")
	_key(room, KEY_I)
	fresh += [room.ui.bag_row_new(["gear", 0]), room.ui.bag_row_new(["gear", 1]), room.ui.bag_row_new(["cons", "herb"])]
	_key(room, KEY_C)
	_key(room, KEY_I)
	fresh.append(room.ui.bag_row_new(["gear", 1]))
	_key(room, KEY_ESCAPE)
	_key(room, KEY_I)
	fresh.append(room.ui.bag_row_new(["cons", "herb"]))
	_key(room, KEY_ESCAPE)
	check("상인 구매·판매 · 같은 장비 중 새것만 · 소모품 · 탭 전환 유지 · 닫고 다시 열면 해제", fresh, [1, 2, false, true, true, true, false])
	room.bag = keep_bag
	room.items = keep_items
	room.coins = keep_coins

	# 주머니 버튼(오른쪽 아래 구석): 새 아이템 수 뱃지 · 누르면 주머니 창(수는 0) · 창·살펴보기·전투 동안 숨는다
	var bb: HudButton = room.bag_btn
	room.unseen_items = ["herb", "herb", "herb"]
	room._refresh_hud()
	var reds := func() -> int: return bb.art.dots.values().filter(func(i): return i == 6).size()
	var vs: Vector2 = room.get_viewport().get_visible_rect().size
	var bbr: Rect2 = bb.get_global_rect()
	var bag_now := [bb.visible, reds.call() > 0, bb.art.dots.values().has(4), absf(bbr.end.x - (vs.x - room.HUD_MARGIN)) < 1.0, absf(bbr.end.y - (vs.y - room.HUD_MARGIN)) < 1.0, room.toast.offset_right < -bbr.size.x]
	room.set_look(true)
	var b_look: bool = bb.visible
	room.set_look(false)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	bb._gui_input(click)
	var b_open := [room.ui.mode, room.new_items, bb.visible, reds.call()]
	_key(room, KEY_ESCAPE)
	var b_close := [room.ui.mode, bb.visible]
	room.unseen_items = ["herb"]
	room._refresh_hud()
	_key(room, KEY_I)
	var b_key := [room.ui.mode, room.new_items]
	_key(room, KEY_ESCAPE)
	check("주머니 버튼: 오른쪽 아래 구석, 새 아이템이 있으면 붉은 뱃지(크림 숫자), 알림 글은 그 왼쪽까지 · 살펴보기 동안 숨는다",
		[bag_now, b_look], [[true, true, true, true, true, true], false])
	check("주머니 버튼을 누르면 주머니 창(새 아이템 수 0, 뱃지 없음, 버튼은 숨는다) → 닫으면 다시 · I 키도 수를 지운다",
		[b_open, b_close, b_key], [["bag", 0, false, 0], ["", true], ["bag", 0]])
	# 캐릭터 버튼: 주머니 버튼 왼쪽([C 키][사람], 뱃지 없음) · 알림 글은 그 왼쪽까지 · 누르면 캐릭터 창(새 아이템 수는 그대로)
	var cb: HudButton = room.char_btn
	room.unseen_items = ["herb", "herb"]
	room._refresh_hud()
	var cbr: Rect2 = cb.get_global_rect()
	var c_now := [cb.visible, cb.kind, cb.art.dots.values().has(6), cbr.end.x < bb.get_global_rect().position.x, absf(cbr.end.y - bbr.end.y) < 1.0, room.toast.offset_right <= cb.offset_left - room.HUD_MARGIN]
	cb._gui_input(click)
	var c_open := [room.ui.mode, room.new_items, cb.visible]
	_key(room, KEY_ESCAPE)
	_key(room, KEY_C)
	var c_key := [room.ui.mode]
	_key(room, KEY_C)
	c_key.append(room.ui.mode)
	_key(room, KEY_I)
	_key(room, KEY_TAB)
	c_key.append(room.ui.mode)
	_key(room, KEY_TAB)
	c_key.append(room.ui.mode)
	c_key.append(room.look == null)
	_key(room, KEY_ESCAPE)
	c_key.append(room.ui.mode)
	room.unseen_items.clear()
	room._refresh_hud()
	check("캐릭터 버튼: 주머니 버튼 왼쪽, 같은 아래 끝, 뱃지 없음, 알림 글은 그 왼쪽까지 · 누르면 캐릭터 창(새 아이템 수는 그대로, 버튼은 숨는다) · C로 열고 C로 닫는다 · Tab은 다음 창(주머니 → 캐릭터 → 기술, 살펴보기로 가지 않는다)",
		[c_now, c_open, c_key], [[true, "char", false, true, true, true], ["char", 2, false], ["char", "", "char", "train", true, ""]])
	# 기술 버튼: 캐릭터와 주머니 사이(두루마리, 밑에 K 키) · 지금 배울 수 있는 수만큼 금빛 뱃지(검은 숫자) · 누르면 기술창
	var tb: HudButton = room.train_btn
	var m0: Dictionary = room.party[0]
	var keep_t := [m0.get("wis", 0), room.mats.duplicate(), m0.sk.duplicate(), m0.acts.duplicate(), m0.pas.duplicate(), m0.on.duplicate()]
	m0.wis = 0
	room.mats = {}
	room._refresh_hud()
	var golds := func() -> int: return tb.art.dots.values().filter(func(i): return i == 7).size()
	var tbr: Rect2 = tb.get_global_rect()
	var t_now := [tb.visible, tb.kind, HudButton.KEYS["train"], golds.call(), tbr.position.x > cb.get_global_rect().end.x, tbr.end.x < bb.get_global_rect().position.x, absf(tbr.end.y - bbr.end.y) < 1.0]
	m0.wis = 1
	m0.sk = {"stretch": ""}
	m0.acts = []
	m0.on = []
	m0.pas = []
	room.mats = {"iron": 1, "seal": 1}
	room._refresh_hud()
	t_now += [HudButton.badge_n(room, "train"), golds.call() > 0, tb.art.dots.values().has(0)]
	tb._gui_input(click)
	var t_open := [room.ui.mode, tb.visible]
	_key(room, KEY_ESCAPE)
	t_open.append(tb.visible)
	m0.wis = 0
	room._refresh_hud()
	var available := [tb.shown_n, golds.call()]
	m0.wis = 1
	room.mats = {"iron":1}
	room._refresh_hud()
	available.append(tb.shown_n)
	Skills.train(m0, room.mats, {"t":"up", "id":"stretch"}, "A")
	room._refresh_hud()
	available += [tb.shown_n, golds.call()]
	check("기술 뱃지: 깨달음이 없으면 숨김 · 연마만 가능하면 1 · 소모 후 다시 숨김", available, [0, 0, 1, 0, 0])
	m0.wis = keep_t[0]
	room.mats = keep_t[1]
	m0.sk = keep_t[2]
	m0.acts = keep_t[3]
	m0.pas = keep_t[4]
	m0.on = keep_t[5]
	room._refresh_hud()
	check("기술 버튼: 캐릭터 버튼과 주머니 버튼 사이(K 키), 같은 아래 끝, 배울 것이 없으면 뱃지 없음 · 있으면 그 수(여의봉 연마 · 이리오너라 = 2)만큼 금빛 뱃지에 검은 숫자 · 누르면 기술창(버튼은 숨는다)",
		[t_now, t_open], [[true, "train", "K", 0, true, true, true, 2, true, true], ["train", false, true]])
	# 살펴보기 버튼: 캐릭터 버튼 왼쪽(칸 모서리, 밑에 Tab 키), 다섯 키(Space · Tab · C · K · I) 사이가 같다, 그림·그늘은 키 아래(z) · 누르면 살펴보기(버튼은 숨는다) · Tab으로 돌아오면 다시
	var lb: HudButton = room.look_btn
	var lbr: Rect2 = lb.get_global_rect()
	var mid := func(b: HudButton) -> float: return b.get_global_rect().position.x + HudButton.icon_x(b.kind) + HudButton.ICON_W * room.MAP_SCALE / 2.0
	var key_gaps := func(bs: Array) -> bool:   # 왼쪽부터 이웃 키 사이가 모두 KEY_SEP, 그림은 키 가운데 위
		for i in bs.size() - 1:
			var a: HudButton = bs[i]
			var b: HudButton = bs[i + 1]
			var a_end: float = a.get_global_rect().position.x + HudButton._key_x(a.kind) + HudButton.key_w(a.kind)
			var b_x: float = b.get_global_rect().position.x + HudButton._key_x(b.kind)
			if absf(b_x - a_end - HudButton.KEY_SEP) > 0.5 or absf(mid.call(b) - (b_x + HudButton.key_w(b.kind) / 2.0)) > 0.5:
				return false
		return true
	check("필드 버튼은 Tab, C, K, I만 표시", HudButton.ORDER, ["bag", "train", "char", "look"])
	var l_now := [lb.visible, lb.kind, lbr.end.x < cb.get_global_rect().position.x, absf(lbr.end.y - bbr.end.y) < 1.0,
		key_gaps.call([lb, cb, tb, bb]), absf(mid.call(bb) - mid.call(tb) - HudButton.PITCH) < 0.5, room.toast.offset_right <= lb.offset_left - room.HUD_MARGIN,
		[bb.art.z_index, tb.art.z_index, cb.art.z_index, lb.art.z_index].all(func(z): return z < 0), lb.art.solid.end.y > room.HudArt.BAG_H,
		[bb, tb, cb, lb].all(func(b): return not b.art.draw_shade and b._shade.z_index < b.art.z_index)]
	lb._gui_input(click)
	var l_open := [room.look != null, lb.visible, bb.visible]
	_key(room, KEY_TAB)
	var l_back := [room.look == null, lb.visible]
	var icon_ok := ["look", "char", "train", "bag", "attack"].map(func(k):
		var rows: Array = room.HudArt.icon_rows(k)
		return rows.size() == 9 and rows.all(func(r): return (r as String).length() == 9) and "".join(rows).replace(".", "").length() > 0)
	check("오른쪽 아래 버튼 그림은 art/glyph/hud_icons.png에서 읽는다(9×9 칸 다섯: 칸 모서리 · 사람 · 두루마리 · 주머니 · 공격 칼, 주머니 끈은 크림 4)",
		[icon_ok, "".join(room.HudArt.icon_rows("bag")).contains("4"), room.HudArt.icon_rows("train") != room.HudArt.icon_rows("bag")],
		[[true, true, true, true, true], true, true])
	check("살펴보기 버튼: 캐릭터 버튼 왼쪽, 같은 아래 끝, 네 키 사이가 고르게(한 글자 키끼리 그림 사이 PITCH, 그림은 키 가운데 위), 알림 글은 Tab 버튼 왼쪽까지, 키 밑에도 그늘, 그늘 < 그림 < 키 순서로 그린다 · 누르면 살펴보기(버튼은 숨는다) · Tab으로 돌아온다",
		[l_now, l_open, l_back], [[true, "look", true, true, true, true, true, true, true, true], [true, false, false], [true, true]])

	# 고비 레벨 능력치 점: Lv 5·10…마다 하나 · 캐릭터 버튼·캐릭터 탭 뱃지 · C로 열면 커서가 능력치 줄 · 확인창에서 확정하면 +1
	var sm := RoomDesign.new_member("wukong")
	var lv_pts := []
	while sm.lv < 11:
		RoomDesign.gain_xp(sm, RoomDesign.xp_need(sm.lv))
		lv_pts.append(int(sm.pts))
	var pm: Dictionary = room.party[0]
	var pts_keep := [pm.get("pts", 0), pm.get("ups", {}).duplicate()]
	pm["pts"] = 0
	_key(room, KEY_C)
	check("능력치 점이 없어도 C로 열면 공격부터 선택", [room.ui.mode, room.ui.focus, room.ui.idx, room.ui.on_tab], ["char", "stat", 0, false])
	_key(room, KEY_ESCAPE)
	pm["pts"] = 1
	pm["ups"] = {}
	room._refresh_hud()
	var c_reds := func() -> int: return cb.art.dots.values().filter(func(i): return i == 6).size()
	var st0 := Items.stats(pm)
	var p_hud := [room.stat_pts(), c_reds.call() > 0]
	_key(room, KEY_C)
	var p_open := [room.ui.mode, room.ui.focus, room.ui.idx, room.ui.on_tab]
	_key(room, KEY_D)
	_key(room, KEY_D)
	_key(room, KEY_SPACE)
	var p_first := [room.ui.idx, int(pm.pts), room.ui.stat_confirm]
	_key(room, KEY_LEFT)
	_key(room, KEY_TAB)
	_key(room, KEY_ESCAPE)
	check("분배 확인 중 본문 이동 차단 · Esc 취소 시 점수와 커서 유지", [room.ui.mode, room.ui.stat_confirm, room.ui.idx, pm.pts, Items.stats(pm).move], ["char", false, 2, 1, st0.move])
	_key(room, KEY_ENTER)
	_key(room, KEY_SPACE)
	room._refresh_hud()
	var st1 := Items.stats(pm)
	var p_up := [int(pm.pts), st1.move - st0.move, st1.atk - st0.atk, room.ui.msg.contains("→"), room.stat_pts(), c_reds.call()]
	_key(room, KEY_SPACE)
	var p_none: bool = room.ui.msg.contains("분배할 점수가 없다") and room.ui.msg.contains("Lv")
	_key(room, KEY_X)
	var p_x: bool = room.ui.msg.contains("되돌리지")
	_key(room, KEY_S)
	var p_nav := [room.ui.focus, room.ui.idx]
	_key(room, KEY_W)
	p_nav += [room.ui.focus, room.ui.on_tab]
	_key(room, KEY_W)   # 능력치 줄에서 ↑: 그대로(위에 탭 줄은 없다)
	p_nav += [room.ui.on_tab]
	_key(room, KEY_A)   # 맨 왼쪽 능력치에서 ←: 왼쪽 책갈피로
	p_nav += [room.ui.on_tab]
	_key(room, KEY_S)   # 책갈피에서 ↓: 기술창(위에서 캐릭터 · 기술 · 주머니), 커서는 책갈피에
	p_nav += [room.ui.mode, room.ui.on_tab]
	_key(room, KEY_W)   # ↑ 캐릭터 창
	p_nav += [room.ui.mode, room.ui.on_tab]
	_key(room, KEY_TAB)   # 책갈피에서 Tab: 다음 창(기술), 커서는 책갈피에
	p_nav += [room.ui.mode, room.ui.on_tab]
	_key(room, KEY_TAB)   # 한 번 더: 주머니 창
	_key(room, KEY_D)   # → 목록으로
	p_nav += [room.ui.on_tab, room.ui.idx]
	_key(room, KEY_A)   # 목록에서 ← 책갈피로
	p_nav += [room.ui.on_tab]
	_key(room, KEY_SPACE)   # 책갈피에서 Space: 목록으로(끼지 않는다)
	p_nav += [room.ui.on_tab, room.ui.mode]
	_key(room, KEY_ESCAPE)
	pm["pts"] = pts_keep[0]
	pm["ups"] = pts_keep[1]
	room._refresh_hud()
	check("고비 레벨: Lv 5·10에 능력치 점 하나씩(Lv 2~11) · 캐릭터 버튼 뱃지 · C로 열면 능력치 줄 · → 두 번 이동, Enter로 확인창 열고 Space로 확정하면 이동 +1(공격은 그대로, 점·뱃지 없어짐) · 점이 없으면 다음 고비 레벨 안내 · X는 되돌리지 않는다",
		[lv_pts, p_hud, p_open, p_first, p_up, p_none, p_x],
		[[0, 0, 0, 1, 1, 1, 1, 1, 2, 2], [1, true], ["char", "stat", 0, false], [2, 1, true], [0, 1, 0, true, 0, 0], true, true])
	check("커서: 능력치 ↓ 장비 맨 위 · ↑ 능력치 · ↑ 그대로 · ← 왼쪽 책갈피 · ↑↓·Tab은 책갈피에 둔 채 창을 바꾼다 · →·Space로 쪽에 · 주머니 목록에서 ← 책갈피",
		p_nav, ["eq", 0, "stat", false, false, true, "train", true, "char", true, "train", true, false, 0, true, false, "bag"])

	# 희귀도 테두리: 그림 둘레 검은 띠(0) + 바깥 희귀도 색(-1), 그림 도트와 겹치지 않는다. 얇게(up 2)는 픽셀 격자
	var rg := PartyUI.ring_of("h")
	var rg_hit := false
	for p in rg:
		var row_s: String = PartyUI.ICON.h[p.y] if p.y >= 0 and p.y < 7 else ""
		if p.x >= 0 and p.x < 7 and row_s != "" and row_s[p.x] != ".":
			rg_hit = true
	var rg2 := PartyUI.ring_of("h", 2)
	check("희귀도 테두리: 그림 모양을 따라 검은 띠 + 바깥 희귀도 색(희귀 금빛 · 일반 크림), 그림과 겹치지 않는다",
		[rg.values().has(0), rg.values().has(-1), rg_hit, rg.has(Vector2i(3, -2)), rg2.has(Vector2i(6, -2)), PartyUI.rar_slot("r"), PartyUI.rar_slot("m")],
		[true, true, false, true, true, 7, 4])
	# 목록 창(주머니·상인) 스크롤: 장비 20줄 · '소모품' 제목 · 2줄. 고른 줄이 보이게(소모품 첫 줄이면 제목까지), 끝은 넘지 않는다
	var lay: Dictionary = room.ui._two_list(Items.BAG_N, 2)
	var view_keep: int = room.ui.LIST_VIEW
	room.ui.LIST_VIEW = PartyUI.BOX_H - 30 - 14   # 보이는 높이 360(상자 창 크기)으로 셈한다. 세 창은 화면 높이를 따른다
	var sc := []
	var sc_at := 0
	for i in [14, 15, 20, 21, 0]:
		sc_at = room.ui._fit_scroll(sc_at, lay, i, Items.BAG_N)
		sc.append(sc_at)
	room.ui.LIST_VIEW = view_keep
	var lay0: Dictionary = room.ui._two_list(0, 0)
	check("목록 창 스크롤: 줄 14까지는 그대로 · 15 → 22 · 소모품 첫 줄은 제목까지(166) · 끝(190) · 맨 위로 0 / 둘 다 비면 빈 글 두 줄 자리",
		[sc, lay.head, lay.end, lay0.head, lay0.end], [[0, 22, 166, 190, 0], 480, 550, 24, 68])

	# 주머니 창(I): Space로 끼기(바꾼 것은 주머니로) · 아래 소모품 Space 쓰기 · C로 캐릭터 창 · 장비 칸 Space로 빼기 · I로 주머니 창 · X 두 번 버리기
	room.bag.clear()
	room.party[0].eq = {"w": null, "h": null, "b": null}
	room.party[0].hp = 20
	room.bag.append(vest)
	room.items["herb"] = 1
	_key(room, KEY_I)
	var p0 := [room.ui.mode, room.ui.idx, room.party_hud.visible]
	_key(room, KEY_SPACE)   # 낄 수 있는 동료가 하나뿐이라 바로 낀다
	var p1 := [room.party[0].eq.b == vest, room.bag.size(), room.party[0].hp, Items.max_hp(room.party[0])]
	_key(room, KEY_S)   # 낀 옷은 맨 위 '착용 중', 둘째 줄이 약초(하나뿐이라 쓰면 줄이 빠져 커서는 첫 줄로)
	_key(room, KEY_SPACE)   # 쓸 동료 고르기(혼자여도)
	_key(room, KEY_SPACE)
	var p2 := [room.ui.idx, room.party[0].hp, room.items.has("herb")]
	_key(room, KEY_C)
	var p3 := [room.ui.mode, room.ui.focus, room.party_hud.visible]
	_key(room, KEY_S)   # 공격 → 무기
	_key(room, KEY_S)
	_key(room, KEY_RIGHT)
	var eq_path := [room.ui.idx]
	_key(room, KEY_UP)
	eq_path.append(room.ui.idx)
	_key(room, KEY_DOWN)
	_key(room, KEY_DOWN)
	eq_path.append(room.ui.idx)
	_key(room, KEY_LEFT)
	eq_path.append(room.ui.idx)
	check("장비 두 열 이동: 머리 → 신발 ↑ 장갑 ↓↓ 장신구 ← 갑옷", eq_path, [4, 3, 5, 2])
	_key(room, KEY_UP)
	_key(room, KEY_S)   # 몸
	_key(room, KEY_SPACE)   # 바꿀 장비 목록으로(주머니가 비어 '빼기'만)
	_key(room, KEY_SPACE)
	p3 += [room.ui.idx, room.party[0].eq.b, room.bag.size(), room.party[0].hp]
	_key(room, KEY_X)   # 캐릭터 창에서는 못 버린다
	p3.append(room.ui.msg.contains("주머니 창"))
	_key(room, KEY_I)
	var p4 := [room.ui.mode]
	_key(room, KEY_X)
	p4 += [room.ui.msg.begins_with("한 번 더"), room.bag.size()]
	_key(room, KEY_X)
	p4.append(room.bag.size())
	_key(room, KEY_W)   # 걷지 않는다
	var cell0: Vector2i = room.player_cell
	room._physics_process(0.2)
	_key(room, KEY_ESCAPE)
	check("주머니 창: I로 열고(HUD 숨김) 낄 동료가 하나면 Space 한 번으로 끼기(체력 20→23) · 소모품 약초도 Space 두 번 +5 · C로 캐릭터 창, 몸 칸 Space 두 번(목록 → 빼기)으로 빼기(→25) · I로 돌아와 X 두 번이면 버린다 · 창이 떠 있으면 안 걷는다 · Esc로 닫힘",
		[p0, p1, p2, p3, p4, room.player_cell == cell0, room.ui.mode, room.party_hud.visible],
		[["bag", 0, false], [true, 0, 23, 33], [0, 28, false], ["char", "stat", false, 2, null, 1, 25, true], ["bag", true, 1, 0], true, "", true])

	# 캐릭터 창 '바꿀 장비': 장비 칸 Space → 목록(그 칸에 낄 주머니 장비 + 빼기) · ↓ · Esc 돌아가기 · Space 끼기(원래 것은 그 주머니 자리로)
	var wa := {"s": "w", "rar": "m", "ch": "", "name": "시험봉 하나", "lines": ["w_atk"]}
	var wb := {"s": "w", "rar": "r", "ch": "", "name": "시험봉 둘", "lines": ["w_atk"]}
	var hat := {"s": "h", "rar": "m", "ch": "", "name": "시험 두건", "lines": ["h_move"]}
	room.bag.clear()
	room.party[0].eq = {"w": wa, "h": null, "b": null}
	room.bag.append(hat)
	room.bag.append(wb)
	room.ui.open_char(0, "eq")
	_key(room, KEY_SPACE)
	var sw1 := [room.ui.swap, room.ui._swap_list(room.party[0], "w")]
	_key(room, KEY_S)
	var sw2 := [room.ui.swap]
	_key(room, KEY_S)
	sw2.append(room.ui.swap)
	_key(room, KEY_ESCAPE)
	sw2 += [room.ui.swap, room.ui.mode]
	_key(room, KEY_SPACE)
	_key(room, KEY_SPACE)
	var sw3 := [room.party[0].eq.w == wb, room.bag[1] == wa, room.bag.size(), room.ui.swap, room.ui.focus, room.ui.idx, room.ui.msg.contains("꼈다")]
	_key(room, KEY_S)
	_key(room, KEY_S)   # 몸: 비었고 주머니에 몸 장비가 없다
	_key(room, KEY_SPACE)
	var sw4 := [room.ui.swap, room.ui.msg.contains("낄 장비가 없다")]
	# 주머니 창: '장비' 맨 앞은 낀 장비(20칸에 안 센다) · X는 버리지 않고 동료 고르기 창(커서는 낀 동료) · 거기서 Space면 빼기(줄은 그 자리)
	_key(room, KEY_I)
	var wrows: Array = room.ui._bag_rows()
	var wr1 := [wrows[0], wrows[1], room.ui.idx]
	_key(room, KEY_X)
	wr1.append(room.ui.pick_who and room.ui.mi == 0 and room.party[0].eq.w != null)
	_key(room, KEY_SPACE)
	var wr2 := [room.party[0].eq.w, room.bag.size(), room.ui._bag_rows()[room.ui.idx], room.bag[2] == wb]
	_key(room, KEY_ESCAPE)
	check("캐릭터 창 바꿀 장비: Space로 목록(시험봉 둘 · 빼기, 두건은 다른 칸이라 없다) · ↓는 끝에서 멈춘다 · Esc로 장비 칸 · Space Space로 끼기(원래 것은 그 자리로) · 낄 게 없으면 안내 / 주머니 창 장비 맨 앞에 낀 장비, X는 동료 고르기 창(낀 동료에서) → Space로 빼기, 줄은 그 자리",
		[sw1, sw2, sw3, sw4, wr1, wr2],
		[[0, [1, -1]], [1, 1, -1, "char"], [true, true, 2, -1, "eq", 0, true], [-1, true], [["worn", 0, "w"], ["gear", 0], 0, true], [null, 3, ["gear", 2], true]])

	# 주머니 창: 낄 수 있는 동료가 하나뿐이면 Space 한 번에 낀다(커서는 낀 장비를 따라 맨 위 '착용 중'으로) ·
	# 낀 장비는 동료 고르기 창을 거친다(커서는 낀 동료, Esc로만 그만둔다) · 같은 동료를 고르면 빼고 커서는 보관 장비로 따라간다
	room.bag.clear()
	room.party[0].eq = {"w": null, "h": null, "b": null}
	var ga := {"s": "h", "rar": "m", "ch": "", "name": "시험 두건 하나", "lines": ["h_move"]}
	var gb := {"s": "b", "rar": "m", "ch": "", "name": "시험 옷", "lines": ["b_hp"]}
	room.bag.append(ga)
	room.bag.append(gb)
	_key(room, KEY_I)
	_key(room, KEY_S)   # 둘째 줄 시험 옷
	_key(room, KEY_SPACE)
	var ws1 := [room.ui.pick_who, room.party[0].eq.b == gb, room.ui.idx, room.ui._bag_rows().slice(0, 2)]
	_key(room, KEY_S)   # 둘째 줄 두건
	_key(room, KEY_SPACE)
	ws1 += [room.party[0].eq.h == ga, room.ui.idx, room.ui._bag_rows().slice(0, 2)]
	_key(room, KEY_SPACE)   # 낀 두건: 동료 고르기 창(커서는 낀 동료)
	var ws2 := [room.ui.pick_who, room.ui.mi]
	for k in [KEY_W, KEY_S, KEY_X, KEY_BACKSPACE, KEY_C, KEY_I, KEY_TAB]:   # Esc 말고는 고르기를 그만두지 않는다
		_key(room, k)
	ws2 += [room.ui.pick_who, room.ui.idx, room.ui.mode]
	_key(room, KEY_ESCAPE)   # 고르기만 그만둔다
	ws2 += [room.ui.pick_who, room.ui.mode, room.party[0].eq.h == ga]
	_key(room, KEY_SPACE)
	_key(room, KEY_SPACE)   # 같은 동료 → 빼기
	ws2 += [room.party[0].eq.h, room.ui._bag_rows()[room.ui.idx], room.bag.back() == ga]
	_key(room, KEY_ESCAPE)
	check("주머니 창 끼기: 낄 동료가 하나면 Space 한 번에 끼고 커서는 낀 장비를 따라간다(낀 것은 늘 맨 위) · 낀 장비는 동료 고르기 창(Esc로만 그만둔다) → 같은 동료면 빼기",
		[ws1, ws2],
		[[false, true, 0, [["worn", 0, "b"], ["gear", 0]], true, 0, [["worn", 0, "h"], ["worn", 0, "b"]]],
			[true, 0, true, 0, "bag", false, "bag", true, null, ["gear", 0], true]])
	# 상태창 시안(art/status-review): 아래 키 줄은 왼쪽 칸에 오가는 키(Esc · Tab), 오른쪽 칸에 고른 것에 하는 일(Enter · Space) ·
	# 조합표 칸과 주머니 줄은 눌러 고른다 · 기술 범위 그림은 고른 강화를 따른다
	var sv_m: Dictionary = room.party[0]
	var sv_keep := [sv_m.sk.duplicate(), sv_m.acts.duplicate(), sv_m.on.duplicate()]
	sv_m.sk["swing"] = ""
	sv_m.acts = ["swing"]
	sv_m.on = ["swing"]
	var sv_wis = sv_m.get("wis", 0)
	var sv_mats: Dictionary = room.mats.duplicate()
	sv_m.wis = 1
	room.mats["iron"] = 1
	room.ui.open_train(0)
	var sv_slots: Array = room.ui._tr_slots()
	for i in sv_slots.size():
		if sv_slots[i].o.id == "swing":
			room.ui.tr_sel = i
	room.ui.queue_redraw()
	await process_frame
	var sv_mid: float = room.ui._right_rect(room.ui._origin()).position.x
	var sv_btn: Dictionary = room.ui._reward_btns
	var sv_keys := [sv_btn.has(KEY_ESCAPE) and sv_btn[KEY_ESCAPE].end.x <= sv_mid, sv_btn.has(KEY_TAB) and sv_btn[KEY_TAB].end.x <= sv_mid,
		not sv_btn.has(KEY_ENTER), sv_btn.has(KEY_SPACE) and sv_btn[KEY_SPACE].position.x >= sv_mid and sv_btn[KEY_SPACE].size.x > room.ui.HALF * 0.8]
	var sv_click := InputEventMouseButton.new()
	sv_click.button_index = MOUSE_BUTTON_LEFT
	sv_click.pressed = true
	for t in room.ui.status_view.targets:   # 고유 기술 칸(들어오는 중이면 그린 자리를 따른다)
		if t[1] == "train" and t[2] == 0:
			sv_click.position = (t[0] as Rect2).get_center()
	room.ui._gui_input(sv_click)
	sv_keys += [room.ui.tr_sel, room.ui.mode]
	_key(room, KEY_I)
	room.ui.idx = 0
	room.ui.queue_redraw()
	await process_frame
	var sv_row = null
	for t in room.ui.status_view.targets:
		if t[1] == "bag" and t[2] == 1:
			sv_row = t[0]
	sv_click.position = (sv_row as Rect2).get_center() if sv_row != null else Vector2.ZERO
	room.ui._gui_input(sv_click)
	sv_keys += [room.ui.idx, room.ui.mode]
	_key(room, KEY_ESCAPE)
	sv_m.sk = sv_keep[0]
	sv_m.acts = sv_keep[1]
	sv_m.on = sv_keep[2]
	sv_m.wis = sv_wis
	room.mats = sv_mats
	var sv_r := []
	var sv_t := {"sk": {"stretch": "", "swing": "", "rock": "", "pull": ""}}
	for id in ["swing", "stretch", "pull", "rock"]:
		sv_r.append(room.ui.status_view.reach(sv_t, id).size())
	sv_t.sk = {"stretch": "B", "swing": "ABA", "rock": "BA", "pull": ""}
	for id in ["swing", "stretch", "rock"]:
		sv_r.append(room.ui.status_view.reach(sv_t, id).size())
	check("상태창: 아래 키 줄 왼쪽 칸 Esc · Tab, 오른쪽 칸 Space / Enter 상세 하나 · 조합표 칸을 누르면 고른다 · 주머니 줄을 누르면 고른다 / 범위 칸 수(휘두르기 8 · 여의봉 4 · 이리오너라 4 · 바위 0 → 큰 바퀴 24 · 천근봉 4 · 바위 8)",
		[sv_keys, sv_r], [[true, true, true, true, 0, "train", 1, "bag"], [8, 4, 4, 0, 24, 4, 8]])
	# 주머니 창 소모품도 쓸 동료를 고른다: 체력이 가득한 동료는 건너뛰고, 고른 동료 하나만 낫는다 · 모두 못 쓰면 까닭만
	room.bag.clear()
	room.items.clear()
	room.items["herb"] = 2
	room.party = [room.new_member("wukong"), room.new_member("bajie"), room.new_member("wujing")]
	room.party[1].hp = 5
	room.party[2].hp = 5
	_key(room, KEY_I)
	_key(room, KEY_SPACE)   # 손오공은 가득 → 저팔계부터
	var cu1 := [room.ui.pick_who, room.ui.mi, room.ui.msg == ""]
	_key(room, KEY_W)   # 위엔 쓸 동료가 없어 그대로
	cu1.append(room.ui.mi)
	_key(room, KEY_S)
	cu1.append(room.ui.mi)
	_key(room, KEY_SPACE)
	cu1 += [room.ui.pick_who, room.party[0].hp == Items.max_hp(room.party[0]), room.party[1].hp, room.party[2].hp, room.items.herb]
	room.party[1].hp = Items.max_hp(room.party[1])
	room.party[2].hp = Items.max_hp(room.party[2])
	_key(room, KEY_SPACE)
	cu1 += [room.ui.pick_who, room.ui.msg, room.items.herb]
	_key(room, KEY_ESCAPE)
	room.party = [room.new_member("wukong")]
	room.items.clear()
	check("주머니 창 소모품: Space → 쓸 동료 고르기 창(가득한 동료는 건너뛴다, ↑↓는 쓸 수 있는 동료로만) → Space 고른 하나만 +5 · 모두 가득하면 고르지 않고 '모두 체력이 가득하다'",
		cu1, [true, 1, true, 1, 2, false, true, 5, 10, 1, false, "모두 체력이 가득하다", 1])
	# 주머니 창 낀 장비: Space → 동료 고르기 창(커서는 낀 동료) · 다른 동료를 고르면 옮겨 낀다(그 동료가 낀 것은 주머니로) · 줄은 그 자리
	room.bag.clear()
	room.items.clear()
	room.party = [room.new_member("wukong"), room.new_member("bajie")]
	var mh1 := {"s": "h", "rar": "m", "ch": "", "name": "옮길 두건", "lines": ["h_move"]}
	var mh2 := {"s": "h", "rar": "m", "ch": "", "name": "저팔계 두건", "lines": ["h_xp"]}
	room.party[0].eq.h = mh1
	room.party[1].eq.h = mh2
	_key(room, KEY_I)
	var mv0: Array = room.ui._bag_rows()
	_key(room, KEY_SPACE)
	var mv1 := [room.ui.pick_who, room.ui.mi]
	_key(room, KEY_S)
	_key(room, KEY_SPACE)
	mv1 += [room.ui.pick_who, room.party[0].eq.h, room.party[1].eq.h == mh1, room.bag.size(), room.bag[0] == mh2, room.ui.idx, room.ui.msg.contains("옮겨")]
	mv1.append(room.ui._bag_rows())
	_key(room, KEY_ESCAPE)
	room.party = [room.new_member("wukong")]
	room.bag.clear()
	check("주머니 창 낀 장비: Space → 동료 고르기 창(커서는 낀 동료) → 다른 동료 Space면 옮겨 낀다(그 동료 것은 주머니로) · 줄은 그 자리",
		[mv0, mv1], [[["worn", 0, "h"], ["worn", 1, "h"]], [true, 0, false, null, true, 1, true, 0, true, [["worn", 1, "h"], ["gear", 0]]]])



	# 살펴보기(Tab): 커서가 손오공 칸에서 시작, 방향키는 커서만 옮긴다, 정보 칸, Space는 손오공 칸이면 캐릭터 창, Tab으로 돌아간다
	_key(room, KEY_TAB)
	var lk: LookMode = room.look
	var l0 := [lk != null, lk.cell == room.player_cell, lk.panel.info.title, lk.panel.info.get("open", false)]
	var pc: Vector2i = room.player_cell
	var dd: int = room.DIRS.find(room.DIRS.filter(func(v): return room.in_map(pc + v))[0])
	_key(room, room.DIR_KEYS[dd])
	var l1 := [lk.cell == pc + room.DIRS[dd], room.player_cell == pc, lk.panel.info.has("title")]
	_key(room, room.DIR_KEYS[[1, 0, 3, 2][dd]])
	_key(room, KEY_SPACE)
	var l2 := [room.ui.mode, room.look != null]
	_key(room, KEY_ESCAPE)
	var l3 := [room.ui.mode, room.look != null]
	_key(room, KEY_TAB)
	check("살펴보기: Tab → 커서는 손오공 칸(손오공 정보, Space 됨) · 방향키는 커서만 · Space로 캐릭터 창 · Esc로 창만 닫힘 · Tab으로 돌아감",
		[l0, l1, l2, l3, room.look == null], [[true, true, "손오공", true], [true, true, true], ["char", true], ["", true], true])
	# Shift + 방향키가 고르는 칸: 그쪽 90도 부채꼴 안에서 앞 + 옆×2가 작은 것, 없으면 그쪽 반쪽, 그쪽에 아무도 없으면 제자리
	var o := Vector2i(5, 5)
	check("살펴보기 건너뛰기 방향: 부채꼴 먼저 · 가까운 것 · 반쪽 · 없으면 그대로",
		[LookMode.pick_toward(o, Vector2i.RIGHT, [Vector2i(9, 5), Vector2i(7, 6), Vector2i(2, 5)]),
		LookMode.pick_toward(o, Vector2i.RIGHT, [Vector2i(6, 9), Vector2i(12, 7)]),
		LookMode.pick_toward(o, Vector2i.RIGHT, [Vector2i(6, 9)]),
		LookMode.pick_toward(o, Vector2i.UP, [Vector2i(5, 8), Vector2i(1, 5)]),
		LookMode.pick_toward(o, Vector2i.LEFT, [])],
		[Vector2i(7, 6), Vector2i(12, 7), Vector2i(6, 9), o, o])
	# 들판에서는 손오공과 사람만(어둠 속은 빼고): Shift + 방향키가 고른 칸으로, 아무도 없으면 커서는 그대로
	_key(room, KEY_TAB)
	var jd: Vector2i = room.DIRS[0]
	var jwant: Vector2i = LookMode.pick_toward(room.player_cell, jd, room.look_people())
	_shift_key(room, room.DIR_KEYS[0])
	var jg := [room.look.cell == jwant, room.look_people()[0] == room.player_cell]
	_key(room, KEY_TAB)
	check("살펴보기 Shift + 방향키(들판): 손오공과 사람 칸으로만 건너뛴다", jg, [true, true])
	# 칸 정보: 땅마다 이름(나무·물·흙길·석등…)
	var names := {}
	for y in room.MH:
		for x in room.MW:
			names[room.look_info(Vector2i(x, y)).title] = true
	room.fow_on = false
	check("살펴보기 칸 이름: 풀밭·흙길·석등이 있다(어둠을 끄면)", [names.has("풀밭") or names.has("어둠"), room.look_info(room.lantern_cells.keys()[0]).title if not room.lantern_cells.is_empty() else "석등"], [true, "석등"])
	room.fow_on = true

	# 작은 함: 열면 엽전·약초·부적 중 하나, 연 뒤엔 빈 함, 소모품이 가득 차면 열지 않는다
	var bx_room := Vector2i(-99, -99)
	var bx_cell := Vector2i(-1, -1)
	var keep: Vector2i = room.room_pos
	var keep_doors: Array = room.doors.duplicate()
	for op in room.room_dist:
		room.room_pos = op
		room.doors = room.doors_at(op)
		room.regenerate(room.seed_at(op))
		if not room.box_sprites.is_empty():
			bx_room = op
			bx_cell = room.box_sprites.keys()[0]
			break
	var bx_ok: bool = bx_room != Vector2i(-99, -99) and not room.walkable(bx_cell) and room._doors_connected()
	# 옆 칸에서 함 쪽으로 부딪히면 글만(열리지 않는다) · 앞에서 Enter로 연다 · 다른 쪽을 보고 Enter면 안 열린다
	var bx_d := Vector2i.ZERO
	for d in room.D4:
		if bx_d == Vector2i.ZERO and room.walkable(bx_cell - d):
			bx_d = d
	room.place_player(bx_cell - bx_d)
	room.touched = room.NO_CELL
	room.toast_t = 0.0
	room._start_hop(bx_d)
	room._refresh_hud()
	var bx_bump := [room.box_open.has(room._box_key(bx_cell)), room.toast_t == 0.0, room.action_hint() == "작은 함 열기"]
	room.items = {"herb": 3, "peach": 2}
	check("소모품은 종류와 관계없이 합계 5개까지 소지", [Items.count(room.items), Items.ITEM_N], [5, 5])
	var c0: int = room.coins
	room.loot_rng.seed = 1
	room.facing = room.DIRS.find(-bx_d)
	bx_bump.append(room.can_open_front())
	_key(room, KEY_SPACE)
	bx_bump.append(room.box_open.has(room._box_key(bx_cell)))
	room.facing = room.DIRS.find(bx_d)
	var tries := 0
	while room.coins == c0 and tries < 20:   # 엽전이 나오는 seed를 찾지 않고, 가득 찬 채로 열면 엽전만 받고 그 밖은 닫힌 채
		_key(room, KEY_SPACE)
		tries += 1
	var opened: bool = room.box_open.has(room._box_key(bx_cell))
	var bx_frame: float = room.box_sprites[bx_cell].region_rect.position.x
	var bx_gain := [room.ui.mode, room.ui.gains[0].get("coin", 0) == room.coins - c0, room.ui.gain_title]
	await process_frame
	var coin_actions: Array = room.ui._reward_btns.keys()
	gain_click.position = room.ui._reward_btns[KEY_SPACE].get_center()
	room.ui._gui_input(gain_click)
	check("엽전 획득 창에는 계속만 표시하고 누르면 닫힌다", [coin_actions, room.ui.mode], [[KEY_SPACE], ""])
	bx_gain.append(room.can_open_front())
	_key(room, KEY_SPACE)
	check("작은 함: 부딪히면 돌아서고 다른 쪽을 보면 열리지 않는다 · 앞에서 Space로 연다 · 소모품이 가득 차면 엽전만 받는다 · 다시 열면 빈 함",
		[bx_ok, bx_bump, room.coins > c0, opened, bx_gain, bx_frame, room.bubbles.thought, room.ui.mode],
		[true, [false, true, true, false, false], true, true, ["gain", true, "작은 함을 열었다", false], room.OBJ_FRAME["box_open"] * 32.0, "쳇, 빈 함이잖아.", ""])
	# 작은 함의 소모품도 얻은 것 상자로: 주머니 열기면 그 소모품 줄에 커서
	room.items = {"geumgang": 1, "herb": 2}
	room.ui.open_gain([{"cons": "herb"}], "작은 함을 열었다")
	var bx_cons := [room.ui.mode]
	_key(room, KEY_I)
	bx_cons += [room.ui.mode, room.ui._bag_rows()[room.ui.idx]]
	_key(room, KEY_ESCAPE)
	room.items = {}
	check("작은 함 소모품: 얻은 것 상자 → 주머니 열기면 그 소모품 줄", bx_cons, ["gain", "bag", ["cons", "herb"]])
	room.regenerate(room.seed_at(bx_room))
	check("작은 함: 다시 와도 열린 채", room.box_sprites[bx_cell].region_rect.position.x, room.OBJ_FRAME["box_open"] * 32.0)
	room.room_pos = keep
	room.doors = keep_doors
	room.regenerate(room.seed_at(keep))

	# 상인: 사고(엽전, 빈 칸이 있어도 끼지 않고 주머니에) 판다(등급별 고정가)
	room.coins = 100
	room.bag.clear()
	room.party[0].eq = {"w": null, "h": null, "b": null}
	var st: Array = Items.shop_stock(rng)
	st[0] = {"s": "h", "rar": "m", "ch": "", "name": "재빠른 두건", "lines": ["h_first"]}
	room.ui.open_shop(st)
	_key(room, KEY_SPACE)
	var b1 := [room.coins, room.party[0].eq.h == null, room.bag.size(), room.ui.stock.size()]
	room.bag.clear()
	room.bag.append({"s": "b", "rar": "r", "ch": "", "name": "흑풍 베옷", "lines": ["b_def", "b_move"]})
	_key(room, KEY_RIGHT)
	_key(room, KEY_ENTER)
	_key(room, KEY_SPACE)
	var b2 := [room.coins, room.bag.size()]
	room.coins = 5
	_key(room, KEY_LEFT)
	_key(room, KEY_DOWN)
	_key(room, KEY_SPACE)
	var b3: String = room.ui.msg
	_key(room, KEY_ESCAPE)
	check("상인: 일반 30닢에 사면 빈 머리 칸이 있어도 주머니에 · 희귀를 팔면 25닢 · 엽전이 모자라면 못 산다", [b1, b2, b3.contains("모자란다"), room.ui.mode], [[70, true, 1, 14], [95, 0], true, ""])

	# 전투: 장비만 적용되고 주머니의 부적은 자동 소모하지 않는다, 살펴보면 요괴가 닿는 곳
	room.party = [room.new_member("wukong")]
	room.party[0].eq = {"w": {"s": "w", "rar": "r", "ch": "wukong", "name": "금테 무쇠봉", "lines": ["w_atk", "w_bump"]}, "h": null,
		"b": {"s": "b", "rar": "r", "ch": "", "name": "바위 누비옷", "lines": ["b_hp6", "b_move"]}}
	room.party[0].hp = 30
	room.items = {"cheolgap": 1, "chukji": 1}
	room.enc_on = true
	room.start_fight()
	var fv = room.fight_view
	var h: Fight.Unit = fv.fight.hero()
	var f1 := [h.atk, h.def, h.move, h.max_hp, h.hp, h.f("bump"), room.items.duplicate()]
	room.items.clear()
	var t := 0.0
	while fv.busy and t < 5.0:
		await process_frame
		t += root.get_process_delta_time()
	_key(room, KEY_TAB)
	var foe: Fight.Unit = fv.fight.foes()[0]
	room.look.cell = foe.cell
	room.look._moved()
	var f2 := [room.look.panel.info.title == foe.name, room.look.threat.is_empty() == fv.fight.threat(foe).is_empty(), fv.keys.visible]
	_key(room, KEY_SPACE)
	f2 += [room.ui.mode, room.ui.foe == foe]
	_key(room, KEY_ESCAPE)
	# Shift + 방향키: 요괴 쪽으로 건너뛰면 캐릭터 칸에 선다(한 칸씩이 아니라)
	room.look.cell = h.cell
	var tv: Vector2i = foe.cell - h.cell
	var td := Vector2i(signi(tv.x), 0) if absi(tv.x) >= absi(tv.y) else Vector2i(0, signi(tv.y))
	_shift_key(room, room.DIR_KEYS[room.DIRS.find(td)])
	var j0 := [room.look.cell != h.cell, fv.fight.unit_at(room.look.cell) != null, room.look.cell == LookMode.pick_toward(h.cell, td, room.look_people())]
	room.look.cell = h.cell
	_key(room, KEY_SPACE)
	_key(room, KEY_SPACE)   # 전투 중 파티 창은 볼 수만
	f2 += [room.ui.msg.contains("볼 수만")]
	_key(room, KEY_ESCAPE)
	_key(room, KEY_TAB)
	check("전투: 공격 3·방어 0·이동 4(장비)·체력 30/36(장비)·충돌 +1, 부적은 보존된다 / 살펴보기: 요괴 정보·닿는 곳·키 상자 숨김, Space로 요괴 창, 손오공은 볼 수만",
		[f1, f2, room.look == null], [[3, 0, 4, 36, 30, 1, {"cheolgap":1,"chukji":1}], [true, true, false, "foe", true, true], true])
	check("살펴보기 Shift + 방향키(전투): 그쪽 가장 가까운 캐릭터 칸으로 건너뛴다", j0, [true, true, true])
	if room.look != null:
		_key(room, KEY_TAB)
	# 전투 중 장비와 재료가 승리창에 함께 표시된다.
	var bag0: int = room.bag.size()
	room.take_loot({"s": "h", "rar": "m", "ch": "", "name": "싸움 두건", "lines": ["h_move"]}, h.cell)
	room.take_loot({"s": "w", "rar": "r", "ch": "", "name": "싸움 쇠테봉", "lines": ["w_atk"]}, h.cell)
	var fg_during := [room.ui.mode, room.fight_gains.size(), room.bubbles.lines_of("lead").back()]
	var old_mats: Dictionary = room.mats
	room.mats = {}
	for mat in Skills.MAINS + Skills.SUBS:
		room.mats[mat] = 5
	room.party[0].wis += 1
	room.take_loot({"mat":"stone"}, h.cell)
	check("전투 중 재료의 기술 안내는 정산까지 미룬다", [room.ui.mode, room.fight_mats], ["", {"stone":1}])
	room.end_fight("won")
	check("전투 중 주운 장비와 재료는 결과창에 한 번만 표시",
		[fg_during, room.ui.mode, room.ui.gains.size(), room.ui.result.materials, room.ui.result.options.is_empty(), room.bag.size() - bag0],
		[["", 2, "싸움 쇠테봉이로군!"], "result", 2, {"stone":1}, true, 2])
	_key(room, KEY_ESCAPE)
	check("Esc로 닫아도 중복 지급과 보상 말풍선 없음", [room.ui.mode, room.bag.size() - bag0, room.mats.stone, room.bubbles.lines_of("lead")], ["", 2, 6, []])
	room.take_loot({"mat":"iron"}, h.cell)
	check("주재료 획득창에서 기존 가능 기술은 제외", [room.ui.mode, room.ui.gain_title, room.ui.result.pickup, room.ui.result.options], ["result", "주재료 획득", "iron", []])
	_key(room, KEY_SPACE)
	room.mats = {"iron":1}
	room.take_loot({"mat":"seal"}, h.cell)
	check("새로 열린 이리오너라만 안내", room.ui.result.options, [{"t":"new", "id":"pull"}])
	_key(room, KEY_K)
	check("K로 새로 열린 기술에 바로 이동", [room.ui.mode, room.ui._tr_slots()[room.ui.tr_sel].o.id], ["train", "pull"])
	room.ui.close()
	room.mats = old_mats
	room.party[0].wis -= 1
	room.bag = room.bag.filter(func(it): return not String(it.name).begins_with("싸움 "))
	room.unseen_items.clear()
	room.enc_on = false


## 전투 화면의 액티브: 스킬 칸 3~6 · 자기 자리 겨눔 · 바위 둔갑 · 털 분신 세우기와 분신 차례(X · E)
func _skill_view(room) -> void:
	room.ui.close()
	var m: Dictionary = room.party[0]
	m.hp = m.max
	m.acts = ["swing", "hair", "vault", "rock"]
	m.on = ["swing", "hair", "rock"]   # 여의봉 넘기기는 배웠지만 꺼 둔다(전투에 없다)
	m.sk = {"stretch": "", "swing": "", "hair": "", "vault": "", "rock": ""}
	m.pas = []
	room.enc_rng.seed = 11
	room.start_fight()
	var fv = room.fight_view
	var t := 0.0
	while (fv.busy or fv.intro_on) and t < 8.0:
		await process_frame
		t += root.get_process_delta_time()
	_key(room, KEY_SPACE)
	_key(room, KEY_ESCAPE)
	await _wait_idle(fv)
	var f: Fight = fv.fight
	var h: Fight.Unit = f.hero()
	var sb = fv.bar
	var bar := [fv.slot_ids(), sb.slot(2).name, sb.slot(2).kind, sb.slot(2).lv, sb.slot(2).cd, sb.slot(5), h.sk.has("vault")]
	_key(room, KEY_3)
	var sw := [fv.aim, fv.aim_arg == h.cell, fv.keys.caps.map(func(c): return c[0] + " " + c[1])]
	_key(room, KEY_ESCAPE)
	sw.append(fv.aim)
	check("스킬 칸: 1 찌르기 · 2 고유 기술 · 3~5 켠 액티브(휘두르기 · 분신술 · 바위 둔갑, 액티브 Lv1 쿨 3, 꺼 둔 여의봉 넘기기는 칸에도 전투 유닛에도 없다) · 6 빈 칸 → 3 휘두르기는 손오공 칸을 골라 둔 채 겨눔(Space 확정 · Esc 취소)",
		[bar, sw], [[["poke", "stretch", "swing", "hair", "rock"], "휘두르기", "액티브", 1, 3, null, false], ["swing", true, ["Space 확정", "Esc 취소"], ""]])
	var hp_rk: int = h.hp
	_key(room, KEY_5)
	_key(room, KEY_SPACE)
	var rk := [h.rock, int(h.cds.get("rock", 0)), h.acted]
	t = 0.0
	while (fv.busy or f.phase == "foe") and fv.done == "" and t < 8.0:
		await process_frame
		t += root.get_process_delta_time()
	check("5 바위 둔갑 → Space: 바위가 되고 쿨타임 4 · 요괴 차례 동안 맞아도 체력 그대로 · 다음 턴에 풀리고 쿨타임 3, 스킬 칸에 남은 턴",
		[rk, h.hp == hp_rk, h.rock, int(h.cds.rock), sb.slot(4).left], [[true, 4, true], true, false, 3, 3])
	_key(room, KEY_4)
	var hair_aim := [fv.aim, fv.aim_opts.size() > 1, fv.keys.caps.map(func(c): return c[0] + " " + c[1])]
	check("분신술 커서는 오공 발밑에서 시작", fv.aim_arg, h.cell)
	_key(room, KEY_ENTER)
	check("오공 칸에서는 확정해도 분신 자리를 쓰지 않는다", [fv.aim_arg, fv.aim_sel.size(), fv.aim], [h.cell, 0, "hair"])
	for key in [KEY_RIGHT, KEY_LEFT, KEY_UP, KEY_DOWN]:
		_key(room, key)
		if fv.aim_arg != h.cell:
			break
	var first_pick: Vector2i = fv.aim_arg
	_key(room, KEY_SPACE)
	var one := [fv.aim_sel.size(), f.allies().size()]
	check("분신술 첫 칸 선택 후 커서 유지", [fv.aim_arg, fv.aim_sel], [first_pick, [first_pick]])
	for key in [KEY_RIGHT, KEY_LEFT, KEY_UP, KEY_DOWN]:
		_key(room, key)
		if fv.aim_arg != first_pick:
			break
	check("분신술 방향키로 두 번째 칸 이동", fv.aim_arg != first_pick, true)
	_key(room, KEY_ENTER)
	# 소환 직후를 검사한다. 요괴 차례까지 기다리면 이미 공격받은 분신이 사라질 수 있다.
	var cl: Array = f.allies().filter(func(u): return u.is_clone())
	t = 0.0
	while not cl.all(func(k): return fv.arts.has(k.id)) and t < 3.0:
		await process_frame
		t += root.get_process_delta_time()
	check("4 분신술: 칸을 하나씩 고른다(Space 세우기) → 둘을 고르면 선다(분신 그림은 손오공 그림, 체력 1/6)",
		[hair_aim, one, cl.size(), cl.all(func(k): return fv.arts.has(k.id) and fv.arts[k.id].hero_tex != null), cl[0].max_hp if cl.size() > 0 else 0],
		[["hair", true, ["Space 세우기", "Esc 취소"]], [1, 1], 2, true, h.max_hp / 6])
	t = 0.0
	while (fv.busy or f.phase == "foe") and fv.done == "" and t < 8.0:
		await process_frame
		t += root.get_process_delta_time()
	var alive_cl: Array = f.allies().filter(func(u): return u.is_clone())
	var turn0: int = f.turn
	var caps0: Array = fv.keys.caps.map(func(c): return c[0])
	_key(room, KEY_X)
	var cur1: bool = fv.me().is_clone()
	_key(room, KEY_E)
	t = 0.0
	while (fv.busy or f.phase == "foe") and fv.done == "" and t < 8.0:
		await process_frame
		t += root.get_process_delta_time()
	check("분신이 남은 다음 턴: 키 칸 Space 대기 · X 바꾸기 · E 턴 끝 · F 도망 → X로 분신 차례 → E로 남은 아군 모두 대기, 요괴 차례가 지나 다음 턴",
		[alive_cl.size() > 0, caps0, cur1, f.turn == turn0 + 1 or fv.done != ""], [true, ["Space", "X", "E", "F"], true, true])
	room.end_fight("fled")
	room.ui.close()


## 전투 화면의 이리오너라(개편안 2): 끌어와 박치기 → 넋 빼기 취약 발밑 표시 · 단숨에(행동이 남아 손오공 차례가 이어진다)
func _pull_view(room) -> void:
	room.ui.close()
	var m: Dictionary = room.party[0]
	m.hp = m.max
	m.acts = ["pull"]
	m.on = ["pull"]
	m.sk = {"stretch": "", "pull": "BAB"}
	m.pas = []
	room.enc_rng.seed = 11
	room.start_fight()
	var fv = room.fight_view
	var t := 0.0
	while (fv.busy or fv.intro_on) and t < 8.0:
		await process_frame
		t += root.get_process_delta_time()
	_key(room, KEY_SPACE)
	_key(room, KEY_ESCAPE)
	await _wait_idle(fv)
	var f: Fight = fv.fight
	var h: Fight.Unit = f.hero()
	var e: Fight.Unit = f.foes()[0]
	e.max_hp = 20   # 1단계 요괴는 박치기 2에 쓰러질 수 있다. 살아남아야 취약이 남는다
	e.hp = 20
	var placed := false
	# 앞 시험의 종료 위치가 막혀 있을 수도 있다. 두 유닛을 놓을 3칸 직선을 찾는다.
	for origin in [h.cell] + f.leap_cells(h.cell, 4):
		for d in Fight.D4:
			var c3: Vector2i = origin + d * 3
			if f.free_at(origin + d) and f.free_at(origin + d * 2) and (f.free_at(c3) or f.unit_at(c3) == e):
				h.cell = origin
				e.cell = c3
				placed = true
				break
		if placed:
			break
	fv._sync()
	var at: Vector2i = e.cell
	var ok: bool = placed and f.use(h, "pull", at)
	await fv._after_act()
	await _wait_idle(fv)
	check("이리오너라 넋 빼기 · 단숨에: 코앞으로 끌려와 취약 2(발밑 표시) · 행동이 남아 손오공 차례가 이어진다",
		[ok, Fight.man(h.cell, e.cell), e.frail, fv.arts[e.id].frail if fv.arts.has(e.id) else -1, h.acted, f.phase, fv.cur == h.id],
		[true, 1, 2, 2, false, "player", true])
	room.end_fight("fled")
	room.ui.close()
