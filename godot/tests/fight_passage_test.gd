extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/fight_passage_test.gd
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		print("FAIL ", label)

func _initialize() -> void:
	create_timer(30.0).timeout.connect(func(): quit(2))
	run()

func run() -> void:
	var room: RoomDesign = load("res://scenes/room_design.tscn").instantiate()
	room.dungeon_seed = 85
	root.add_child(room)
	await process_frame
	room.doors.assign([0, 1, 2, 3])
	room.world_seed = 86  # 북쪽 돌계단과 동쪽 숲길이 있는 지형
	room.regenerate(85)
	for d in room.doors:
		var dir: Vector2i = room.D4[d]
		var door := room.door_at(d)
		var last := door + dir * room.PASSAGE_DEPTH
		var wall := last + dir
		room.place_player(door)
		room.snap_camera()
		var open_lane := []
		for k in range(-2, 3):
			var lane := wall + Vector2i(-dir.y, dir.x) * k
			if room.walkable(lane):
				open_lane.append(lane)
		room.start_fight()
		var v := room.fight_view
		v.intro_skip = true
		while v.busy:
			await process_frame
		var f := v.fight
		var h := f.hero()
		h.move = room.PASSAGE_DEPTH + 2
		check(f.reach(h).has(last) and not f.reach(h).has(wall), "경계 바로 앞까지 이동")
		check(f.on_board(last) and not f.shot_blocked(last) and f.shot_blocked(wall) and not f.on_board(wall + dir), "사거리와 벽")
		check(room.look_ok(last) and room.glyph_at.has(wall) and not room.walkable(wall), "살펴보기와 경계 그림")
		for lane in open_lane:
			check(f.stand_ok(lane - dir) and not f.stand_ok(lane) and f.shot_blocked(lane) and room.glyph_at.has(lane), "통로 전체 폭 차단")
		if d == 0:
			check(room.fight_passages[wall] == room.TREE and open_lane.size() == 5, "숲길 나무")
		if d == 3:
			check(room.fight_passages[wall] == room.ROCK and not f.stand_ok(last + Vector2i.RIGHT * 2), "좁은 골짜기 바위")
		await v._move_hero(last)
		check(room.player_cell == last and h.cell == last, "문 밖 실제 이동")
		room.end_fight("won" if d % 2 == 0 else "fled")
		await process_frame
		if d % 2 == 0:
			check(room.ui.mode == "result", "승리 결과창")
			room.ui.close()
		check(room.walkable(wall) and not room.glyph_at.has(wall) and room.fight_passages.is_empty(), "전투 종료 후 통로 복원")
		for lane in open_lane:
			check(room.walkable(lane) and not room.glyph_at.has(lane), "통로 전체 폭 복원")
		check(room._hunt_distances().has(door), "문 밖에서 방 안까지 그림자 거리 계산")
		var count := int(room.mats.get("stone", 0))
		room.loot_here()[last] = {"mat":"stone"}
		room._landed()
		check(room.mats.get("stone") == count + 1, "숲길 전리품 획득")
		check(room.ui.mode == "result" and room.ui.result.pickup == "stone", "주재료 획득창")
		room.ui.close()
		room.tick(dir, room.HOP_T + 0.001)
		check(room.player_cell == wall, "전투 후 막혀 있던 칸에 실제로 진입")
	print("FAILS ", failures)
	quit(1 if failures else 0)
