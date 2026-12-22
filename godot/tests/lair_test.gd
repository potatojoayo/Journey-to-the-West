extends SceneTree
## godot --headless --path godot --script res://tests/lair_test.gd
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		print("FAIL ", label)

func _initialize() -> void:
	run()

func run() -> void:
	var dg := RoomDesign.new()
	var orders := {}
	for n in 100:
		dg.gen_dungeon(n)
		var prizes := dg.room_lair.values().map(func(d): return d.prize)
		orders[str(prizes)] = true
		check(prizes.size() == 3 and ["wis", "forge", "spring"].all(func(k): return prizes.has(k)), "세 굴 보상 중복")
		var old := dg.room_lair.duplicate(true)
		dg.gen_dungeon(n)
		check(old == dg.room_lair, "같은 던전 보상 유지")
	check(orders.size() == 6, "여섯 가지 배치")
	dg.free()
	var room = load("res://scenes/room_design.tscn").instantiate()
	room.dungeon_seed = 85
	room.enc_on = false
	root.add_child(room)
	await process_frame
	room.set_fow(false)
	var m: Dictionary = room.party[0]
	for p in room.room_lair:
		room.room_pos = p
		room.doors = room.doors_at(p)
		room.regenerate(room.seed_at(p))
		var prize: String = room.room_lair[p].prize
		var c: Vector2i = room.obj_cells.keys()[0]
		check(room.look_info(c).lines.back() == room.LAIR_HINTS[prize], "입구 힌트")
		check(not room.claim_lair_prize() and room.lair_chest_options().is_empty() and not room.claim_lair_chest(0), "승리 전 사용 금지")
		room._enter_lair()
		room.place_player(RoomDesign.Lair.START)
		room.start_fight()
		room.end_fight("won")
		await process_frame
		check(room.ui.mode == "result" and room.ui.result.xp == 60 and room.ui.result.coins == 15 and room.ui.result.materials.values() == [1], "중간보스 승리창에는 처치 보상만")
		room.ui.close()
		check(not room.win_lair(), "처치 보상 한 번")
		room._leave_lair()
		var before: int = room.bag.size()
		var opts: Array = room.lair_chest_options().duplicate(true)
		check(opts.size() == 3 and opts.all(func(it):return it.rar == opts[0].rar), "같은 등급의 장비 세 개")
		check(not room.claim_lair_chest(3), "잘못된 선택")
		while room.bag.size() < Items.BAG_N:
			room.bag.append(Items.make(room.loot_rng, "r"))
		check(not room.claim_lair_chest(0) and room.lair_chest_options() == opts, "가득 찬 주머니로 상자 보존")
		var wis := int(m.wis)
		if prize == "spring":
			m.hp = Items.max_hp(m)
			check(not room.claim_lair_prize() and room.room_todo.has(p), "체력이 가득하면 영천 유지")
			m.hp = 1
		var slot := ""
		if prize == "forge":
			check(room.forge_options().is_empty() and not room.claim_lair_prize("b"), "일반 장비 없으면 제련 보류")
			Items.wear(m, "w", Items.make(room.loot_rng,"r","w"))
			check(not room.claim_lair_prize("w"), "희귀 장비 재제련 금지")
			Items.wear(m, "b", {"s":"b","rar":"m","name":"튼튼한 베옷","lines":["b_hp"],"ch":""})
			check(room.forge_options() == [m.eq.b], "착용 일반 장비만 표시")
			var prev: Dictionary = m.eq.duplicate()
			for k in Items.SLOTS:
				Items.wear(m, k, Items.make(room.loot_rng, "m", k))
			var all_gear: Array = room.forge_options()
			room.ui.open_pick("제련 화로", "장비 고르기", all_gear, "forge")
			for i in 5:
				room.ui._pick_action(KEY_RIGHT)
			await process_frame
			check(all_gear.size() == 6 and room.ui.sel == 5 and all_gear[room.ui.sel].s == "a", "여섯 번째 장비까지 제련 후보 선택")
			room.ui.close()
			for k in Items.SLOTS:
				Items.wear(m, k, prev[k])
			slot = "b"
		check(room.claim_lair_prize(slot) and not room.claim_lair_prize(slot), "고유 보상 한 번")
		match prize:
			"wis": check(m.wis == wis + 1, "깨달음 1")
			"spring": check(m.hp == 1 + roundi(Items.max_hp(m) * 0.4), "영천 40%")
			"forge":
				check(m.eq.b.rar == "r" and m.eq.b.lines.size() == 2 and m.eq.b.lines[0] == "b_hp" and not m.eq.b.lines.has("b_hp6"), "제련 효과 보존과 충돌 방지")
				check(Items.AFX[m.eq.b.lines[1]].r == "r" and room.bag.size() == Items.BAG_N, "희귀 전용 효과와 주머니 독립")
		room.bag.resize(before)
		room._enter_lair()
		check(room.lair.cleared and room.lair.claimed and not room.lair.chest_taken and room.room_todo.has(p), "재방문 시 상자만 남음")
		check(room.claim_lair_chest(2) and not room.claim_lair_chest(0), "상자 한 번")
		check(room.bag.size() == before + 1 and room.bag.back() == opts[2] and room.unseen_items.has(opts[2]), "선택 장비 새 물건 표시")
		room._leave_lair()
		check(not room.room_todo.has(p) and room.look_info(c).lines.back() == "이미 보상을 받았다.", "조사 완료")
		await process_frame
	check(room.coins == 45 and room.chapter_wins == 3 and room.hunt_cells.is_empty(), "엽전과 승수, 바깥 전투 분리")
	check(room.mats.values().reduce(func(a,b): return a+b, 0) == 3, "총 주재료 세 개")
	check(m.lv == 3 and m.xp == 25, "경험치 총 180")
	room.room_pos = room.boss_pos
	room._enter_lair()
	room.place_player(RoomDesign.Lair.START)
	room.start_fight()
	room.end_fight("won")
	await process_frame
	check(room.ui.mode == "result" and room.final_cleared and not room.final_claimed and room.ui.result.stage_up, "흑풍대왕 승리창과 요기 상승, 제단 보상은 미수령")
	check(room.ui.result.xp == 0 and room.ui.result.coins == 0 and room.ui.result.materials.is_empty(), "이전 굴의 보상은 남지 않는다")
	room.ui.close()
	print("FAILS ", failures)
	quit(failures)
