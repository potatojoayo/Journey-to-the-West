extends SceneTree
## 숲 방 싸움 한 판(battle_na)을 화면 없이 띄워 시작·규칙(등 뒤, 밀기·충돌, 스킬, 출혈·기절, 받는 피해 감소, 회복)·요괴 판단·끝을 확인한다.
## godot --headless --path . --script res://tests/battle_na_test.gd

var fails := 0


func check(name: String, got, want) -> void:
	var ok: bool = got == want
	if not ok:
		fails += 1
	print("%s %s  got=%s want=%s" % ["OK " if ok else "FAIL", name, str(got), str(want)])


func _initialize() -> void:
	create_timer(60.0).timeout.connect(func(): print("TIMEOUT"); quit(2))
	_run()


func _new_room():
	var room = load("res://scenes/battle_na.tscn").instantiate()
	room.fast = true
	root.add_child(room)
	await process_frame
	return room


## 손오공을 요괴 3칸 옆 빈 칸에 세우고 한 번 움직여 싸움을 건다
func _trigger(room) -> void:
	for e in room.foes:
		for y in room.MH:
			for x in room.MW:
				var c := Vector2i(x, y)
				if room.manhattan(c, e.cell) == 3 and room.at(c) == room.FLOOR:
					room.player_cell = c
					room.player.position = room.foot(c)
					room._physics_process(1.0 / 60.0)
					return


## 가로 7칸이 모두 빈 땅인 줄의 왼쪽 끝
func _run7(room) -> Vector2i:
	for y in range(1, room.MH - 1):
		for x in range(1, room.MW - 8):
			var ok := true
			for k in 7:
				if room.at(Vector2i(x + k, y)) != room.FLOOR:
					ok = false
			if ok:
				return Vector2i(x, y)
	return Vector2i(-1, -1)


## 판을 비우고 [유닛, 칸]만 세운다(체력·상태 처음으로). 나머지 유닛은 잠시 쓰러진 셈 친다
func _stage(room, pairs: Array) -> void:
	room.board.units.clear()
	var keep := pairs.map(func(p): return p[0])
	for u in room.heroes + room.foes:
		if not keep.has(u):
			u.hp = 0
	for p in pairs:
		var f = p[0]
		var c: Vector2i = p[1]
		f.cell = c
		f.origin = c
		f.position = room.foot(c)
		f.hp = f.max_hp
		f.stun = 0
		f.stun_guard = false
		f.bleed = 0
		f.acted = false
		f.cool = 0
		f.visible = true
		room.board.units[c] = f


func _foe(room, title: String):
	for e in room.foes:
		if e.title == title:
			return e
	return null


func _run() -> void:
	var room = await _new_room()
	# 요괴 무리: 다섯, 빈 땅, 손오공이 걸어갈 수 있는 곳
	var reach: Dictionary = room.bfs(room.player_cell, 99, func(c): return room.walkable(c))
	var ok_spots: bool = room.foes.all(func(e): return room.at(e.cell) == room.FLOOR and reach.has(e.cell))
	check("요괴 무리 다섯, 걸어갈 수 있는 빈 땅", [room.foes.size(), ok_spots, room.in_battle], [5, true, false])
	# 가까이 가면 싸움: 동료 셋이 나타나 넷이 판에 선다
	await _trigger(room)
	var cells := {}
	for h in room.heroes:
		cells[h.cell] = true
	check("가까이 가면 싸움 시작", [room.in_battle, room.phase, room.turn, room.heroes.size(), cells.size()], [true, "player", 1, 4, 4])
	check("손오공부터 고른다, 탐험 그림은 숨김", [room.selected == room.heroes[0], room.player.visible], [true, false])
	var wk = room.heroes[0]
	var pg = room.heroes[1]
	var sj = room.heroes[2]
	var sz = room.heroes[3]
	var r: Vector2i = _run7(room)
	check("시험용 빈 줄", r.x >= 0, true)
	var R := func(k): return r + Vector2i(k, 0)
	room.auto = false   # 규칙만: 행동 뒤 요괴 차례로 넘어가지 않게
	var grunt_a = room.foes[0]
	var grunt_b = room.foes[1]
	var bear = _foe(room, "곰 졸개")
	var archer = _foe(room, "활")
	# 등 뒤: 오른쪽을 보는 요괴의 왼쪽은 등 뒤
	_stage(room, [[grunt_a, R.call(3)]])
	grunt_a.facing = Vector2i.RIGHT
	check("등 뒤(바라보는 반대쪽)", [room.is_back(R.call(2), grunt_a), room.is_back(R.call(4), grunt_a), room.is_back(R.call(3) + Vector2i(0, 1), grunt_a)], [true, false, false])
	# 손오공 기본 공격: 2 피해, 1칸 민다. 밀린 요괴는 민 쪽을 본다
	_stage(room, [[wk, R.call(1)], [grunt_a, R.call(2)]])
	room.selected = wk
	grunt_a.facing = Vector2i.LEFT
	await room.basic_attack(wk, grunt_a)
	check("여의봉 찌르기: 2 피해, 1칸 밀림, 민 쪽을 봄", [grunt_a.hp, grunt_a.cell, grunt_a.facing, wk.acted], [1, R.call(3), Vector2i.LEFT, true])
	# 충돌: 밀린 요괴가 요괴에 부딪히면 둘 다 2 피해와 기절, 손오공이 밀었으면 부딪힌 요괴도 1칸 밀린다
	_stage(room, [[wk, R.call(1)], [grunt_a, R.call(2)], [grunt_b, R.call(3)]])
	room.selected = wk
	grunt_a.facing = Vector2i.LEFT
	grunt_b.facing = Vector2i.LEFT
	await room.basic_attack(wk, grunt_a)
	check("충돌: 앞 요괴 쓰러짐, 뒤 요괴 2 피해·기절·1칸 밀림", [grunt_a.alive(), grunt_b.hp, grunt_b.stun, grunt_b.cell], [false, 1, 1, R.call(4)])
	# 여의봉 늘리기: 처음 맞은 요괴 2 피해, 봉 끝(5칸)까지
	_stage(room, [[wk, R.call(0)], [bear, R.call(2)]])
	room.selected = wk
	bear.facing = Vector2i.LEFT
	var opts: Array = room.skill_options(wk)
	var right = opts.filter(func(o): return o.dir == Vector2i.RIGHT)
	check("여의봉 늘리기 고를 거리(오른쪽)", right.size(), 1)
	await room.cast(wk, right[0])
	check("여의봉 늘리기: 2 피해, 5칸째까지 밀림, 쿨타임 3", [bear.hp, bear.cell, wk.cool], [5, R.call(5), 3])
	# 기절은 쉰 뒤 한 번 막힌다, 출혈은 자기 차례 시작에 쌓인 만큼
	bear.stun_guard = true
	room.stun_unit(bear)
	bear.bleed = 2
	room._tick_bleed(bear)
	check("기절 막힘·출혈 2 피해 후 1", [bear.stun, bear.hp, bear.bleed], [0, 3, 1])
	# 저팔계: 받는 피해 -1(최소 1), 출혈은 줄지 않는다
	_stage(room, [[pg, R.call(0)]])
	var a: int = room.hurt(pg, 3, grunt_a)
	var b: int = room.hurt(pg, 1, grunt_a)
	var c: int = room.hurt(pg, 1, null)
	check("두꺼운 살: 3→2, 1→1, 출혈 1→1", [a, b, c, pg.hp], [2, 1, 1, 24])
	# 저팔계 쇠스랑(일직선 2칸): 2칸 앞 요괴도 친다
	_stage(room, [[pg, R.call(0)], [grunt_a, R.call(2)]])
	check("쇠스랑: 2칸 앞까지", room.basic_targets(pg).has(grunt_a), true)
	# 사오정 휘둘러 베기: 앞 가로 3칸 + 양옆, 2 피해와 출혈 1
	_stage(room, [[sj, R.call(2)], [grunt_a, R.call(3)], [bear, R.call(3) + Vector2i(0, 1)]])
	room.selected = sj
	var sweep = room.skill_options(sj).filter(func(o): return o.dir == Vector2i.RIGHT)
	await room.cast(sj, sweep[0])
	check("휘둘러 베기: 둘 다 맞고 출혈", [grunt_a.hp, grunt_a.bleed, bear.hp, bear.bleed], [1, 1, 5, 1])
	# 삼장 정화: 둘레 아군 출혈을 풀고 3 회복
	_stage(room, [[sz, R.call(0)], [sj, R.call(1)]])
	sj.hp = 20
	sj.bleed = 2
	room.selected = sz
	await room.cast(sz, room.skill_options(sz)[0])
	check("정화: 출혈 풀고 3 회복", [sj.hp, sj.bleed], [23, 0])
	# 요괴 판단: 근접 요괴는 다가와 친다
	_stage(room, [[sj, R.call(0)], [grunt_a, R.call(4)]])
	var plan: Dictionary = room.plan_enemy(grunt_a)
	check("졸개: 3칸 걸어 붙어서 친다", [plan.target == sj, plan.path[-1] if not plan.path.is_empty() else null], [true, R.call(1)])
	await room.enemy_turn(grunt_a)
	check("졸개가 쳤다(2 피해)", [grunt_a.cell, sj.hp], [R.call(1), 28])
	# 활: 3칸 안 곧게 보이면 쏘고, 둘레 8칸에 아군이 있으면 붙은 아군을 절반으로
	_stage(room, [[sj, R.call(0)], [archer, R.call(3)]])
	check("활: 3칸 거리에서 쏜다", room.enemy_damage(archer, R.call(3), sj), 2)
	_stage(room, [[sj, R.call(2)], [archer, R.call(3)]])
	check("활: 붙으면 절반", room.enemy_damage(archer, R.call(3), sj), 1)
	# 나무·바위는 화살을 막는다(유닛은 막지 않는다)
	room.board.blocked[R.call(1)] = true
	var shut: bool = room.los(R.call(0), R.call(3))
	room.board.blocked.erase(R.call(1))
	check("가운데 막힌 칸이 화살을 막는다", [shut, room.los(R.call(0), R.call(3))], [false, true])
	# 이기면: 동료가 사라지고 다시 자유 걷기
	_stage(room, [[wk, R.call(0)], [grunt_a, R.call(1)]])
	room.auto = true
	room.phase = "player"
	room.hurt(grunt_a, 99, wk)
	var ended: bool = room.check_end()
	check("요괴 전멸이면 승리, 다시 탐험", [ended, room.in_battle, room.won, room.player.visible, room.player_cell], [true, false, true, true, R.call(0)])
	room.queue_free()
	await process_frame
	# 한 바퀴: 턴 끝 → 요괴 차례 → 다음 아군 차례
	var room2 = await _new_room()
	await _trigger(room2)
	await room2.end_turn()
	check("턴 끝 → 요괴 차례 → 2턴 아군 차례", [room2.phase, room2.turn], ["player", 2])
	var moved: int = room2.foes.filter(func(e): return e.alive()).size()
	check("요괴가 살아서 움직였다(판에 그대로 섬)", room2.foes.all(func(e): return not e.alive() or room2.board.units.get(e.cell) == e), true)
	print("alive foes %d" % moved)
	print("FAILS %d" % fails)
	quit(1 if fails else 0)
