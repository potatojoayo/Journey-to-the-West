extends SceneTree
## 실제 필드와 굴의 보상 상태를 바꾸며 광원이 상호작용 가능 여부와 일치하는지 확인한다.
var room
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		print("FAIL ", label)
		failures += 1

func _initialize() -> void:
	run()

func run() -> void:
	room = load("res://scenes/room_design.tscn").instantiate()
	room.dungeon_seed = 85
	root.add_child(room)
	await process_frame
	for kind in ["chest", "box", "gather"]:
		var found := false
		for p in room.room_type:
			if kind == "chest" and room.room_type[p] != "treasure":
				continue
			if kind == "gather" and not room.gather_at.has(p):
				continue
			room.room_pos = p
			room.doors = room.doors_at(p)
			room.regenerate(room.seed_at(p))
			var cells: Dictionary = room.obj_cells if kind == "chest" else (room.box_sprites if kind == "box" else room.gather_sprites)
			if cells.is_empty():
				continue
			found = true
			var c: Vector2i = cells.keys()[0]
			var fx = room.interaction_light
			room.fow_on = true
			room.fow_goal[room._cell_fi(c)] = 1.0
			fx._process(1.0)
			if kind == "gather":
				check(fx.active.has(c) and fx.beacon.visible and fx.z_index + fx.beacon.z_index > 5, "탐색 전에도 부재료 별빛은 어둠 위에 표시")
				check(room.fow_goal[room._cell_fi(c)] == 1.0, "별빛이 지형을 밝히지 않는다")
			else:
				check(not fx.active.has(c), kind + " 탐색 전 숨김")
			room.fow_goal[room._cell_fi(c)] = 0.0
			room.player_cell = c + Vector2i.DOWN * 5
			fx._process(1.0)
			var far: float = fx.active[c].alpha
			if kind == "gather":
				check(far >= 0.85, "멀리서도 채집물의 별빛 유지")
			room.player_cell = c + Vector2i.DOWN
			room.facing = room.DIRS.find(Vector2i.UP)
			fx._process(1.0)
			var near: float = fx.active[c].alpha
			check(fx.active[c].kind == kind and near > far, kind + " 가까이서 강조")
			match kind:
				"chest": room.room_todo.erase(p)
				"box": room.box_open[room._box_key(c)] = true
				"gather": room.open_front()
			fx._process(0.1)
			check(fx.active[c].alpha > 0.0 and fx.active[c].alpha < near and fx.active[c].target == 0.0, kind + " 사용 뒤 감쇠")
			fx._process(1.0)
			check(not fx.active.has(c), kind + " 사용 뒤 꺼짐")
			if kind == "gather":
				check(not fx.beacon.visible, "채집 후 별빛 꺼짐")
			break
		check(found, kind + " 배치")
	var fx = room.interaction_light
	for p in room.room_lair:
		room.room_pos = p
		room._enter_lair()
		fx._process(1.0)
		check(fx.active.is_empty(), "전투 전 보상 숨김")
		room.lair.cleared = true
		fx._process(1.0)
		check(fx.active.size() == 3 and fx.active[room.Lair.GIFT].kind == room.room_lair[p].prize, "굴 보상과 출구")
		room.lair.chest_taken = true
		fx._process(1.0)
		check(not fx.active.has(room.Lair.CHEST) and fx.active.has(room.Lair.GIFT), "상자만 열면 고유 보상 유지")
		room.lair.claimed = true
		fx._process(1.0)
		check(fx.active.keys() == [room.Lair.ENTRY], "출구만 유지")
		room._leave_lair()
	print("FAILS ", failures)
	quit(1 if failures else 0)
