extends SceneTree
## 전투 화면 찍기(창을 띄워 그린다). OUT=<폴더>: 나타남·손오공 차례·찌르기 겨눔·여의봉 겨눔·요괴 차례 뒤를 차례로 찍는다
## OUT=... [DSEED=n] godot --path . --script res://tests/fight_capture.gd

var out := ""


func _initialize() -> void:
	_run()


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(name + ".png"))


func _until(cond: Callable, cap := 6.0) -> void:
	var t := 0.0
	while not cond.call() and t < cap:
		await process_frame
		t += root.get_process_delta_time()


func _run() -> void:
	out = OS.get_environment("OUT")
	var room = load("res://scenes/room_design.tscn").instantiate()
	var ds := OS.get_environment("DSEED")
	room.dungeon_seed = int(ds) if ds != "" else 85
	room.enc_on = false
	root.add_child(room)
	await process_frame
	room.set_fow(true)
	# 방 안쪽으로 몇 칸 걸어 들어간 뒤 싸운다
	for i in 4:
		var d := Vector2i.ZERO
		for dd in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.UP]:
			if room.walkable(room.player_cell + dd) and room.in_map(room.player_cell + dd):
				d = dd
				break
		room.tick(d, room.HOP_T + room.LAND_T + 0.001)
		for k in 6:
			await process_frame
	room.enc_rng.seed = 11
	room.start_fight()
	var fv = room.fight_view
	await create_timer(0.5).timeout
	await _snap("1_appear")
	await _until(func(): return not fv.busy)
	for i in 30:
		await process_frame
	await _snap("2_turn")
	var f: Fight = fv.fight
	var h: Fight.Unit = f.hero()
	# 걷는 동안(뛰는 중)에도 이동 범위가 깔려 있는가
	var r0: Dictionary = f.reach(h)
	for c in r0:
		if r0[c] == 2:
			fv._move_hero(c)
			await create_timer(0.07).timeout
			await _snap("2b_walking")
			await _until(func(): return not fv.busy)
			fv._cancel()
			await _until(func(): return not fv.busy)
			break
	# 가까운 요괴 옆 칸으로 걸어가 겨눈다
	var best = null
	var bd := 999
	var r: Dictionary = f.reach(h)
	for e in f.foes():
		for d in Fight.D4:
			var c: Vector2i = e.cell + d
			if r.has(c) and r[c] < bd:
				bd = r[c]
				best = [c, -d, e]
	if best != null:
		await fv._move_hero(best[0])
		fv._press_dir(best[1])   # 요괴 쪽으로 돌아서기만
		fv._toggle_poke()        # 1: 찌르기 겨눔
		for i in 10:
			await process_frame
		await _snap("3_poke_aim")
		fv._cancel()
		fv._cancel()
		await _until(func(): return not fv.busy)
	fv._toggle_stretch()
	for i in 10:
		await process_frame
	await _snap("4_stretch_aim")
	fv._confirm()
	await create_timer(0.12).timeout
	await _snap("5_stretch_hit")
	await _until(func(): return not fv.busy or fv.done != "", 10.0)
	for i in 20:
		await process_frame
	await _snap("6_after_foes")
	# 요괴가 붙을 때까지 대기하고, 붙으면 찌르기를 겨눴다가 찌른다
	for k in 4:
		var adj = null
		for e in f.foes():
			if Fight.man(e.cell, h.cell) == 1:
				adj = e
		if adj != null:
			fv._toggle_poke()
			fv._press_dir(adj.cell - h.cell)
			for i in 10:
				await process_frame
			await _snap("7_poke_aim")
			fv._confirm()
			await create_timer(0.16).timeout
			await _snap("8_poke_hit")
			await _until(func(): return not fv.busy or fv.done != "", 10.0)
			for i in 10:
				await process_frame
			await _snap("9_after")
			break
		if fv.done != "":
			break
		fv._confirm()   # 대기: 바라볼 쪽 고르기
		fv._confirm()   # 그대로 넘긴다
		await _until(func(): return not fv.busy or fv.done != "", 10.0)
	quit()
