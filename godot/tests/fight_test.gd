extends SceneTree
## 전투 규칙(fight.gd)을 작은 판에서 확인한다: 찌르기·늘어나라 여의봉!·밀기·충돌(부딪힌 요괴는 안 밀림)·뒷치기·기절·요괴 판단·판 놓기.
## godot --headless --path . --script res://tests/fight_test.gd

var fails := 0


func check(name: String, got, want) -> void:
	var ok: bool = got == want
	if not ok:
		fails += 1
	print("%s %s  got=%s want=%s" % ["OK " if ok else "FAIL", name, str(got), str(want)])


## 시험용 판: w×h, block 칸은 나무·바위(설 수 없고 화살도 막는다)
class Board:
	var w := 10
	var h := 7
	var block := {}

	func _init(w_ := 10, h_ := 7, cells := []) -> void:
		w = w_
		h = h_
		for c in cells:
			block[c] = true

	var deep := {}   # 깊은 물(설 수 없고, 화살은 지나간다)
	var drop := {}   # 낭떠러지

	func fight_stand(p: Vector2i) -> bool:
		return p.x >= 0 and p.y >= 0 and p.x < w and p.y < h and not block.has(p) and not deep.has(p) and not drop.has(p)

	func fight_shot(p: Vector2i) -> bool:
		return not fight_stand(p) and not deep.has(p)

	func fight_deep(p: Vector2i) -> bool:
		return deep.has(p)

	func fight_drop(p: Vector2i) -> bool:
		return drop.has(p)


## 시험 과녁: dummy는 체력 5에 방어와 기술이 없는 요괴. 나머지는 make_foe 그대로
func _foe(kind: String, at: Vector2i) -> Fight.Unit:
	var u := Fight.make_foe("rock" if kind == "dummy" else kind, at)
	if kind == "dummy":
		u.max_hp = 5
		u.hp = u.max_hp
		u.def = 0
		u.ability = ""
	return u


func _fight(board: Board, hero_at: Vector2i, foes: Array) -> Fight:
	var f := Fight.new(board, 1)
	f.add_unit(Fight.make_hero(30, 30, hero_at))
	for s in foes:
		var u := f.add_unit(_foe(s[0], s[1]))
		u.face = s[2] if s.size() > 2 else Fight.away(u.cell, hero_at)
	return f


func _initialize() -> void:
	_run()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)


func _run() -> void:
	# 능력치: 흑풍산은 공격 -1 뒤 +1(최소 1) → 졸개·활·여우 2, 바위 2, 늑대 요괴·곰 3
	check("흑풍산 요괴 공격", [Fight.make_foe("grunt", Vector2i.ZERO).atk, Fight.make_foe("archer", Vector2i.ZERO).atk, Fight.make_foe("rock", Vector2i.ZERO).atk, Fight.make_foe("bearkin", Vector2i.ZERO).atk], [2, 2, 2, 3])

	# 찌르기: 2 피해, 1칸 민다. 밀린 요괴는 민 쪽을 본다
	var f := _fight(Board.new(), Vector2i(2, 3), [["grunt", Vector2i(3, 3)]])
	var g: Fight.Unit = f.units[1]
	check("찌르기: 2 피해, 1칸 밀림, 민 쪽을 본다", [f.poke(f.hero(), g), g.hp, g.cell, g.face, f.hero().acted], [true, 1, Vector2i(4, 3), Vector2i.LEFT, true])

	# 뒷치기 +1: 요괴가 손오공 반대쪽을 보고 있으면
	f = _fight(Board.new(), Vector2i(2, 3), [["dummy", Vector2i(3, 3), Vector2i.RIGHT]])
	g = f.units[1]
	f.poke(f.hero(), g)
	check("뒷치기: 찌르기 3", [g.hp, f.events.filter(func(e): return e.e == "dmg")[0].back], [2, true])
	check("등 뒤 부채꼴: 대각선 뒤는 등, 옆은 아니다", [Fight.back_of(Vector2i(5, 5), Vector2i.RIGHT, Vector2i(4, 4)), Fight.back_of(Vector2i(5, 5), Vector2i.RIGHT, Vector2i(5, 4)), Fight.back_of(Vector2i(5, 5), Vector2i.RIGHT, Vector2i(6, 5))], [true, false, false])

	# 바위에 밀어 부딪히면: 충돌(민 쪽의 기술, 손오공 1) + 기절, 그다음 찌르기 2(죽을 요괴도 먼저 밀리고 부딪힌다)
	f = _fight(Board.new(10, 7, [Vector2i(4, 3)]), Vector2i(2, 3), [["dummy", Vector2i(3, 3)]])
	g = f.units[1]
	f.poke(f.hero(), g)
	check("바위에 부딪힘: 충돌 1(기술 1) · 기절 · 찌르기 2", [g.hp, g.cell, g.stun, f.events.map(func(e): return e.e)], [2, Vector2i(3, 3), 1, ["strike", "bump", "stun", "dmg", "dmg"]])

	# 밀린 요괴가 요괴에 부딪히면 둘 다 충돌·기절, 부딪힌 요괴는 밀리지 않는다
	f = _fight(Board.new(), Vector2i(2, 3), [["grunt", Vector2i(3, 3)], ["dummy", Vector2i(4, 3)]])
	var a: Fight.Unit = f.units[1]
	var b: Fight.Unit = f.units[2]
	f.poke(f.hero(), a)
	check("요괴끼리 부딪힘: 앞 요괴는 충돌+찌르기로 쓰러지고, 뒤 요괴는 충돌·기절에 제자리", [a.hp, a.cell, b.hp, b.cell, b.stun], [0, Vector2i(3, 3), 4, Vector2i(4, 3), 1])
	check("충돌 피해는 crash로 표시(부딪힘 사건에 n), 찌르기 피해는 아니다", [f.events.filter(func(e): return e.e == "bump")[0].n, f.events.filter(func(e): return e.e == "dmg").map(func(e): return e.crash)], [1, [true, true, false]])

	# 판 끝도 막힌다
	f = _fight(Board.new(), Vector2i(8, 3), [["dummy", Vector2i(9, 3)]])
	g = f.units[1]
	f.poke(f.hero(), g)
	check("판 끝에 부딪힘", [g.hp, g.cell, g.stun], [2, Vector2i(9, 3), 1])

	# 늘어나라 여의봉!: 처음 맞은 요괴만 2 피해, 손오공에게서 5칸째까지
	f = _fight(Board.new(), Vector2i(1, 3), [["dummy", Vector2i(3, 3)], ["grunt", Vector2i(3, 1)]])
	g = f.units[1]
	check("늘어나라 여의봉!: 2 피해, 5칸째(6, 3)까지, 쿨타임 3", [f.stretch(f.hero(), Vector2i.RIGHT), g.hp, g.cell, f.hero().cool, g.stun], [true, 3, Vector2i(6, 3), 3, 0])
	f = _fight(Board.new(10, 7, [Vector2i(5, 3)]), Vector2i(1, 3), [["dummy", Vector2i(2, 3)]])
	g = f.units[1]
	f.stretch(f.hero(), Vector2i.RIGHT)
	check("늘어나라 여의봉!: 가다가 바위에 막히면 충돌", [g.cell, g.hp, g.stun], [Vector2i(4, 3), 2, 1])
	# 가다가 요괴에 부딪히면 둘 다 충돌·기절하고 거기서 멈춘다(뒤 요괴는 안 밀린다)
	f = _fight(Board.new(), Vector2i(1, 3), [["dummy", Vector2i(3, 3)], ["grunt", Vector2i(5, 3)]])
	a = f.units[1]
	b = f.units[2]
	f.stretch(f.hero(), Vector2i.RIGHT)
	check("늘어나라 여의봉!: 요괴에 부딪히면 멈춘다(뒤 요괴는 제자리)", [a.cell, a.hp, a.stun, b.cell, b.hp, b.stun, f.events.filter(func(e): return e.e == "slide").size()], [Vector2i(4, 3), 2, 1, Vector2i(5, 3), 2, 1, 1])
	f = _fight(Board.new(), Vector2i(1, 3), [["dummy", Vector2i(3, 3)], ["grunt", Vector2i(4, 3)]])
	a = f.units[1]
	b = f.units[2]
	var pv2 := f.preview("stretch", Vector2i.RIGHT)
	f.stretch(f.hero(), Vector2i.RIGHT)
	check("늘어나라 여의봉!: 바로 뒤에 요괴면 그 자리에서 부딪히고 둘 다 안 움직인다(미리보기도 같다)", [a.cell, b.cell, b.hp, pv2[b.id].cell, f.events.filter(func(e): return e.e == "slide").size()], [Vector2i(3, 3), Vector2i(4, 3), 2, Vector2i(4, 3), 0])
	f = _fight(Board.new(10, 7, [Vector2i(2, 3)]), Vector2i(1, 3), [["dummy", Vector2i(3, 3)]])
	check("여의봉은 나무·바위에서 멈춘다(그 너머 요괴는 못 맞힌다)", [f.stretch_target(f.hero(), Vector2i.RIGHT), f.stretch_line(Vector2i(1, 3), Vector2i.RIGHT)], [null, []])

	# 기절: 다음 자기 차례를 쉬고(hold), 손오공의 다음 턴에도 기절, 그다음 자기 차례에 깨어나 바로 움직인다
	f = _fight(Board.new(10, 7, [Vector2i(5, 3)]), Vector2i(3, 3), [["dummy", Vector2i(4, 3)]])
	g = f.units[1]
	g.hp = 20
	f.poke(f.hero(), g)
	f.end_player_turn()
	check("기절한 요괴: 첫 차례는 쉰다(이어서 기절해 있다)", [f.events.filter(func(e): return e.u == g.id).map(func(e): return e.e), g.stun, g.hold, g.stunned(), f.phase, f.turn], [["skip"], 0, 1, true, "player", 2])
	# 쉬고 난 뒤 다시 부딪혀도 늘지 않는다
	f.hero().cell = Vector2i(3, 3)
	f.hero().origin = f.hero().cell
	f.poke(f.hero(), g)
	check("이미 기절해 있으면 다시 기절해도 늘지 않는다", [g.stun, g.hold, f.events.filter(func(e): return e.e == "stun").size()], [0, 1, 0])
	f.end_player_turn()
	check("그다음 자기 차례가 시작될 때 깨어나 바로 친다", [f.events.filter(func(e): return e.u == g.id).map(func(e): return e.e).slice(0, 2), f.hero().hp], [["wake", "strike"], 28])

	# 요괴 판단: 근접 요괴는 다가와 친다
	f = _fight(Board.new(), Vector2i(1, 3), [["grunt", Vector2i(5, 3)]])
	f.hero().acted = true
	f.end_player_turn()
	g = f.units[1]
	check("근접 요괴: 다가와 친다(공격 2)", [Fight.man(g.cell, Vector2i(1, 3)), f.hero().hp], [1, 28])
	# 못 닿으면 다가가기만 한다. 추격(상태): 못 친 차례마다 +1, 턴마다 쌓일 수 있는 데까지(1턴 0 · 2턴 1 · 4턴 2), 추격 n이면 이동 +n · 피해를 받으면 모두 풀린다 · 치면 0
	f = _fight(Board.new(14, 7), Vector2i(0, 3), [["dummy", Vector2i(13, 3)]])
	f.end_player_turn()
	g = f.units[1]
	var ch1 := [g.cell, f.hero().hp, g.chase, f.move_of(g), f.events.filter(func(e): return e.e == "chase").size()]
	f.end_player_turn()
	ch1 += [g.cell, g.chase, f.events.filter(func(e): return e.e == "chase").map(func(e): return e.n)]
	f.end_player_turn()
	ch1 += [g.cell, g.chase, f.move_of(g), f.events.filter(func(e): return e.e == "chase").size()]
	f.end_player_turn()
	ch1 += [g.cell, g.chase, f.move_of(g)]
	check("못 닿으면 다가가기만 · 추격은 1턴 0 · 2턴 1 · 3턴 그대로 1 · 4턴 2, 추격 n이면 이동 +n", ch1,
		[Vector2i(11, 3), 30, 0, 2, 0, Vector2i(9, 3), 1, [1], Vector2i(6, 3), 1, 3, 0, Vector2i(3, 3), 2, 4])
	f.events.clear()
	f._hit(g, 1, false)
	check("추격 중에 피해를 받으면 추격이 모두 풀린다(이동은 제 이동력)", [g.chase, f.move_of(g), f.events.map(func(e): return e.e)], [0, 2, ["dmg", "chase"]])
	g.chase = 2
	f.hero().cell = Vector2i(5, 3)
	f.end_player_turn()
	check("추격 중인 요괴가 치면 추격은 0", [f.hero().hp < 30, g.chase], [true, 0])

	# 원거리 요괴: 사거리에서 쏜다. 붙지 않는다
	f = _fight(Board.new(), Vector2i(1, 3), [["archer", Vector2i(6, 3)]])
	f.end_player_turn()
	g = f.units[1]
	check("활: 사거리 3에서 쏜다(붙으러 오지 않는다)", [Fight.man(g.cell, Vector2i(1, 3)) > 1, Fight.man(g.cell, Vector2i(1, 3)) <= 3, f.hero().hp], [true, true, 28])
	# 둘레 8칸에 붙어 있으면 못 쏘고, 상하좌우로 붙었으면 근접(절반)
	f = _fight(Board.new(), Vector2i(3, 3), [["archer", Vector2i(4, 4)]])
	g = f.units[1]
	check("붙으면 못 쏜다(대각선)", [f.pinned_at(g, g.cell), f.can_hit(g, g.cell, Vector2i(3, 3))], [true, false])
	f = _fight(Board.new(), Vector2i(3, 3), [["archer", Vector2i(4, 3)]])
	g = f.units[1]
	check("상하좌우로 붙으면 근접 절반(1)", [f.can_hit(g, g.cell, Vector2i(3, 3)), f.est_dmg(g, f.hero(), g.cell)], [true, 1])
	# 바위가 화살을 막는다
	f = _fight(Board.new(10, 7, [Vector2i(3, 3)]), Vector2i(1, 3), [["archer", Vector2i(4, 3)]])
	check("바위 너머는 못 쏜다", [f.los(Vector2i(4, 3), Vector2i(1, 3)), f.los(Vector2i(4, 2), Vector2i(1, 2))], [false, true])

	# 아군 이동: 시작 칸에서 이동력(3) 안이면 몇 번이든, 요괴 칸은 못 지나간다
	f = _fight(Board.new(), Vector2i(1, 3), [["dummy", Vector2i(2, 3)]])
	var h := f.hero()
	var r := f.reach(h)
	check("이동 범위: 3걸음, 요괴 칸은 못 지나 돌아간다", [r.has(Vector2i(3, 2)), r.has(Vector2i(3, 3)), r.has(Vector2i(2, 3)), r.has(Vector2i(1, 0)), r.has(Vector2i(4, 3))], [true, false, false, true, false])
	f.move_to(h, Vector2i(1, 0))
	check("옮긴 뒤에도 시작 칸 기준으로 다시 옮긴다", [h.cell, f.move_to(h, Vector2i(1, 5)), h.cell], [Vector2i(1, 0), true, Vector2i(1, 5)])

	# 이기고 지기
	f = _fight(Board.new(), Vector2i(2, 3), [["fox", Vector2i(3, 3)]])
	f.poke(f.hero(), f.units[1])
	check("마지막 요괴를 쓰러뜨리면 이긴다", f.phase, "won")
	f = _fight(Board.new(), Vector2i(1, 3), [["bearkin", Vector2i(2, 3)]])
	f.hero().hp = 3
	f.hero().acted = true
	f.end_player_turn()
	check("손오공 체력이 바닥나면 진다", [f.phase, f.hero().hp], ["lost", 0])

	# 미리보기: 복사본에서 해 본 결과(실제 판은 그대로)
	f = _fight(Board.new(10, 7, [Vector2i(5, 3)]), Vector2i(2, 3), [["grunt", Vector2i(3, 3)], ["dummy", Vector2i(4, 3)]])
	var pv := f.preview("poke", f.units[1].id)
	check("미리보기: 찌르기", [pv.keys().size(), pv[f.units[1].id].hp, pv[f.units[2].id].cell, pv[f.units[2].id].stun, f.units[1].hp, f.units[2].cell], [2, 0, Vector2i(4, 3), true, 3, Vector2i(4, 3)])

	# 무리: 요기 1단계는 셋(졸개·활), 근접이 하나는 있다
	f = Fight.new(Board.new(), 3)
	var ok := true
	for i in 50:
		var ks := f.pick_foes(1)
		ok = ok and ks.size() == 3 and ks.all(func(k): return k in ["grunt", "archer"]) and ks.has("grunt")
	check("요기 1단계 무리", ok, true)
	var normal := Fight.new(Board.new(), 2)
	var elite := Fight.new(Board.new(), 2)
	var later := Fight.new(Board.new(), 2)
	var peaks := [0, 0, 0]
	var sizes_ok := true
	for i in 1000:
		var n := normal.pick_foes(2)
		var e := elite.elite_pack(2, "rock")
		var l := later.pick_foes(4)
		sizes_ok = sizes_ok and n.size() == 4 and e.size() == 5 and e.count("fox") <= 1
		peaks = [maxi(peaks[0], n.count("rock")), maxi(peaks[1], e.count("rock")), maxi(peaks[2], l.count("rock"))]
	check("요기 2단계 일반·그림자와 정예는 바위 요괴 최대 둘, 4단계는 기존 편성 유지", [sizes_ok, peaks[0], peaks[1], peaks[2] > 2], [true, 2, 2, true])
	for stage in range(1, 8):
		var pool := Fight.elite_pool(stage)
		var pack_ok := true
		for kind in pool:
			var pack := elite.elite_pack(stage, kind)
			pack_ok = pack_ok and pack[0] == kind and pack.count("fox") <= 1
			pack_ok = pack_ok and pack.size() == [4,5,5,6,7,8,9][stage-1]
			pack_ok = pack_ok and pack.count("rock") <= 2 and pack.count("bearkin") <= 2
			if stage in [1, 3]:
				var guards := pack.slice(1)
				pack_ok = pack_ok and not guards.has("bearkin") and not guards.has("fox")
			elite.setup(Fight.make_hero(30, 30, Vector2i(3, 3)), pack, Vector2i(10, 7), true)
			pack_ok = pack_ok and elite.foes()[0].elite and elite.foes().filter(func(u): return u.elite).size() == 1
		check("요기 %d단계 정예 한 마리와 호위" % stage, [pack_ok,pool.size()], [true,3 if stage == 1 else (5 if stage == 2 else 6)])
	_elite_traits()
	_elite_art()
	check("요기 5단계: 여섯, 곰 하나 / 폭주 +1", [f.pick_foes(5).size(), f.pick_foes(5)[0], f.pick_foes(7).size()], [6, "bearkin", 8])

	# 깊은 물: 밀리면 부딪히지 않고 빠져 그 칸에 멈추고 젖는다(기절·충돌 없음, 직접 피해는 그대로)
	var wb := Board.new()
	wb.deep = {Vector2i(4, 3): true, Vector2i(5, 3): true}
	f = _fight(wb, Vector2i(2, 3), [["grunt", Vector2i(3, 3)]])
	g = f.units[1]
	var pv_w := f.preview("poke", g.id)
	f.poke(f.hero(), g)
	var w_evs: Array = f.events.map(func(ev): return String(ev.e))
	check("깊은 물로 밀림: 빠져 멈추고 젖는다, 부딪힘·기절 없음", [g.cell, g.hp, g.wet, g.stun, w_evs.has("sink"), w_evs.has("bump"), pv_w[g.id].get("sink", false)], [Vector2i(4, 3), 1, Fight.WET, 0, true, false, true])
	f = _fight(wb, Vector2i(1, 3), [["grunt", Vector2i(2, 3)]])
	g = f.units[1]
	f.stretch(f.hero(), Vector2i.RIGHT)
	check("늘어나라 여의봉!: 첫 깊은 물 칸에서 멈춘다(물속으로 더 밀리지 않는다)", [g.cell, g.wet], [Vector2i(4, 3), Fight.WET])
	# 깊은 물에서 시작한 차례: 붙어 있어도 못 치고, 물 밖으로 한 칸만. 나온 뒤 자기 차례 두 번 이동 -1
	wb = Board.new()
	wb.deep = {Vector2i(5, 3): true, Vector2i(6, 3): true}
	f = _fight(wb, Vector2i(5, 2), [["wolfkin", Vector2i(5, 3)]])
	g = f.units[1]
	g.wet = Fight.WET
	f.hero().acted = true
	f.end_player_turn()
	var sw_evs: Array = f.events.filter(func(ev): return int(ev.u) == g.id).map(func(ev): return String(ev.e))
	check("깊은 물의 요괴: 못 치고 물 밖으로 한 칸, 젖음은 그대로", [f.hero().hp, Fight.man(g.cell, Vector2i(5, 3)), f.deep_at(g.cell), sw_evs, g.wet], [30, 1, false, ["move"], Fight.WET])
	check("물에서 나온 다음 차례: 젖어서 이동 -1", f.move_of(g), 3)
	f.hero().acted = true
	f.end_player_turn()
	var wet_a := g.wet
	f.hero().acted = true
	f.end_player_turn()
	check("젖음은 물 밖에서 자기 차례마다 하나씩 준다", [wet_a, g.wet, f.move_of(g)], [1, 0, 4])
	# 손오공이 깊은 물에서 차례를 시작하면: 행동 없이 한 칸만
	wb = Board.new()
	wb.deep = {Vector2i(2, 3): true, Vector2i(3, 3): true}
	f = _fight(wb, Vector2i(2, 3), [["grunt", Vector2i(2, 4)]])
	f.hero().acted = true
	f.end_player_turn()
	var hr: Dictionary = f.reach(f.hero())
	var hr_keys: Array = hr.keys()
	hr_keys.sort()
	check("깊은 물의 손오공: 한 칸만(땅·깊은 물), 찌르기·여의봉 못 함", [f.hero().soak, hr_keys.size() <= 4, hr.values().all(func(v): return v <= 1), f.poke(f.hero(), f.unit_at(f.hero().cell + Vector2i.DOWN)), f.stretch_ready(f.hero())], [true, true, true, false, false])
	# 깊은 물에 있는 요괴 쪽으로 밀면 그 요괴와 부딪힌다
	wb = Board.new()
	wb.deep = {Vector2i(4, 3): true}
	f = _fight(wb, Vector2i(2, 3), [["grunt", Vector2i(3, 3)], ["dummy", Vector2i(4, 3)]])
	var ga: Fight.Unit = f.units[1]
	var gb: Fight.Unit = f.units[2]
	f.poke(f.hero(), ga)
	check("물속 요괴에게 밀리면 부딪힌다", [ga.cell, gb.cell, ga.stun, gb.stun], [Vector2i(3, 3), Vector2i(4, 3), 1, 1])
	# 낭떠러지: 밀리면 떨어져 바로 쓰러진다(뒤따르는 직접 피해 없음)
	var db := Board.new()
	db.drop = {Vector2i(5, 3): true, Vector2i(5, 2): true, Vector2i(5, 4): true}
	f = _fight(db, Vector2i(3, 3), [["bearkin", Vector2i(4, 3)], ["grunt", Vector2i(1, 1)]])
	g = f.units[1]
	var pv_d := f.preview("poke", g.id)
	f.poke(f.hero(), g)
	var d_evs: Array = f.events.map(func(ev): return String(ev.e))
	check("낭떠러지로 밀림: 떨어져 쓰러진다", [g.alive(), g.cell, d_evs, pv_d[g.id].hp, pv_d[g.id].get("fall", false)], [false, Vector2i(5, 3), ["strike", "slide", "fall", "die"], 0, true])
	f = _fight(db, Vector2i(1, 3), [["bearkin", Vector2i(2, 3)]])
	g = f.units[1]
	f.stretch(f.hero(), Vector2i.RIGHT)
	check("늘어나라 여의봉!로 낭떠러지까지: 떨어지고 싸움이 끝난다", [g.alive(), g.cell, f.phase], [false, Vector2i(5, 3), "won"])

	# 판 놓기: 요괴는 손오공에게서 4~7칸, 서로 한 칸 넘게 띄워, 판(11×9) 안
	var bd := Board.new(32, 20, [Vector2i(10, 8), Vector2i(11, 8), Vector2i(12, 8)])
	ok = true
	for s in 20:
		f = Fight.new(bd, s)
		var area := f.setup(Fight.make_hero(30, 30, Vector2i(16, 10)), f.pick_foes(3), Vector2i(32, 20))
		for e in f.foes():
			var dd := Fight.man(e.cell, Vector2i(16, 10))
			ok = ok and area.has_point(e.cell) and dd >= 4 and dd <= 7 and bd.fight_stand(e.cell)
			for o in f.foes():
				ok = ok and (o == e or Fight.cheb(o.cell, e.cell) >= 2)
		ok = ok and f.foes().size() == 4 and area.size == Vector2i(11, 9)
	check("판 놓기: 넷 모두 4~7칸, 서로 띄워, 판 안", ok, true)

	_loot_tests()
	_gear_tests()
	_extra_gear_tests()
	_feat_tests()
	_swimmer_tests()
	_ability_tests()


## 요괴 특징(흑풍산 요괴.html): 바위 요괴 방어 1, 늑대 요괴 등을 노린다, 곰 문지기 후려치기, 여우 술사 여우불. 요괴는 불바닥을 피한다
## 요괴 기술(흑풍산 요괴.html의 요괴 기술): 첫 차례에는 안 쓰고, 쓰면 두 차례 쉰다. 구르기 · 여우 구슬 · 덮치기 · 땅 구르기
func _ability_tests() -> void:
	# 쉼: 처음엔 1(첫 차례에 못 쓴다) → 자기 차례 끝에 0(준비)
	var f := _fight(Board.new(), Vector2i(8, 3), [["rock", Vector2i(1, 3)]])
	var r: Fight.Unit = f.units[1]
	var was := [r.ab_cd, f.ability_ready(r)]
	f.hero().acted = true
	f.end_player_turn()
	check("요괴 기술: 첫 차례엔 못 쓰고 그 차례 끝에 준비된다", was + [r.ab_cd, f.ability_ready(r), _evs(f).has("roll")], [1, false, 0, true, false])

	# 구르기: 곧은 줄로 굴러가 막은 아군을 친다(공격 2). 쓰고 나면 두 차례 쉰다
	f = _fight(Board.new(), Vector2i(6, 3), [["rock", Vector2i(1, 3)]])
	r = f.units[1]
	r.ab_cd = 0
	var th: Dictionary = f.threat(r)
	check("구르기: 준비되면 곧은 줄 3~6칸도 칠 수 있는 칸으로 보인다", [th.has(Vector2i(4, 3)), th.has(Vector2i(7, 3)), th.has(Vector2i(8, 3))], [true, true, false])
	var h := f.hero()
	h.acted = true
	f.end_player_turn()
	check("구르기: 굴러가 손오공 앞에 멈추고 친다, 쉼 2", [r.cell, h.hp, _evs(f).filter(func(e): return e in ["roll", "strike", "dmg"]), r.ab_cd], [Vector2i(5, 3), 28, ["roll", "strike", "dmg"], 2])
	for i in 2:
		h.acted = true
		f.end_player_turn()
	check("구르기: 두 차례 쉰 뒤 다시 준비", [r.ab_cd, f.ability_ready(r)], [0, true])
	f = _fight(Board.new(), Vector2i(4, 3), [["rock", Vector2i(1, 3)]])
	r = f.units[1]
	r.ab_cd = 0
	f.hero().acted = true
	f.end_player_turn()
	check("구르기: 걸어가서 칠 수 있으면 아껴 둔다", [r.cell, f.hero().hp, _evs(f).has("roll"), r.ab_cd], [Vector2i(3, 3), 28, false, 0])
	f = _fight(Board.new(), Vector2i(6, 3), [["rock", Vector2i(1, 3)], ["grunt", Vector2i(3, 3)]])
	r = f.units[1]
	r.ab_cd = 0
	f.hero().acted = true
	f.end_player_turn()
	check("구르기: 2칸 넘게 굴러갈 수 없으면 안 쓴다", [_evs(f).has("roll"), r.ab_cd], [false, 0])

	# 여우 구슬: 걸어가서 2칸 안의 가장 다친 요괴를 2 회복(자기는 못 고친다)
	f = _fight(Board.new(), Vector2i(9, 6), [["fox", Vector2i(1, 0)], ["grunt", Vector2i(2, 3)]])
	var fx: Fight.Unit = f.units[1]
	var g: Fight.Unit = f.units[2]
	fx.ab_cd = 0
	g.hp = 1
	f.hero().acted = true
	f.end_player_turn()
	check("여우 구슬: 다친 졸개를 2 회복, 쉼 2", [g.hp, _evs(f).filter(func(e): return e in ["orb", "heal"]), fx.ab_cd, Fight.man(fx.cell, Vector2i(2, 3)) <= 2], [3, ["orb", "heal"], 2, true])
	f = _fight(Board.new(), Vector2i(9, 6), [["fox", Vector2i(1, 0)], ["grunt", Vector2i(2, 3)]])
	fx = f.units[1]
	fx.ab_cd = 0
	fx.hp = 1
	f.hero().acted = true
	f.end_player_turn()
	check("여우 구슬: 자기 자신은 못 고친다(다친 요괴가 없으면 안 쓴다)", [fx.hp, _evs(f).has("orb"), fx.ab_cd], [1, false, 0])

	# 덮치기: 걸어가서 붙은 아군을 뛰어넘어 너머 칸에 내려서며 친다(마주 보고 있었으면 등)
	f = _fight(Board.new(), Vector2i(3, 3), [["wolfkin", Vector2i(0, 3)]])
	h = f.hero()
	h.face = Vector2i.LEFT
	var w: Fight.Unit = f.units[1]
	w.ab_cd = 0
	h.acted = true
	f.end_player_turn()
	var dm: Array = f.events.filter(func(e): return e.e == "dmg")
	check("덮치기: 앞에서 뛰어넘어 등 뒤에 내려서서 친다(뒷치기 4)", [w.cell, h.hp, _evs(f).has("pounce"), dm.size() == 1 and dm[0].back, w.ab_cd], [Vector2i(4, 3), 26, true, true, 2])
	f = _fight(Board.new(10, 7, [Vector2i(4, 3)]), Vector2i(3, 3), [["wolfkin", Vector2i(0, 3)]])
	h = f.hero()
	h.face = Vector2i.LEFT
	w = f.units[1]
	w.ab_cd = 0
	h.acted = true
	f.end_player_turn()
	check("덮치기: 너머 칸이 막혀 등을 칠 수 없으면 아껴 두고 그냥 친다", [_evs(f).has("pounce"), h.hp, w.ab_cd], [false, 27, 0])

	# 땅 구르기: 둘레 8칸의 아군을 모두 1칸 밀어낸다(대각선으로도). 밀기 규칙 그대로
	var db := Board.new(10, 7, [Vector2i(4, 3), Vector2i(3, 4)])
	db.drop = {Vector2i(5, 5): true}
	f = _fight(db, Vector2i(4, 4), [["bearkin", Vector2i(3, 3)]])
	h = f.hero()
	var b: Fight.Unit = f.units[1]
	b.ab_cd = 0
	h.acted = true
	f.end_player_turn()
	check("땅 구르기: 대각선의 손오공을 낭떠러지로 밀어낸다(체력 절반, 제자리)",
		[h.cell, h.hp, _evs(f).filter(func(e): return e in ["stomp", "slide", "fall", "dmg"]), b.cell, b.ab_cd], [Vector2i(4, 4), 15, ["stomp", "slide", "fall", "dmg"], Vector2i(3, 3), 2])
	db = Board.new(10, 7, [Vector2i(4, 3), Vector2i(3, 4)])
	f = _fight(db, Vector2i(4, 4), [["bearkin", Vector2i(3, 3)]])
	h = f.hero()
	b = f.units[1]
	b.ab_cd = 0
	h.acted = true
	f.end_player_turn()
	check("땅 구르기: 빈 땅으로 한 칸 밀기만이면 아껴 둔다", [_evs(f).has("stomp"), h.cell, b.ab_cd], [false, Vector2i(4, 4), 0])
	db = Board.new(10, 7, [Vector2i(4, 3), Vector2i(3, 4), Vector2i(2, 3), Vector2i(3, 2), Vector2i(1, 1)])
	db.drop = {Vector2i(5, 5): true}
	f = _fight(db, Vector2i(4, 4), [["bearkin", Vector2i(3, 3)]])
	h = f.hero()
	b = f.units[1]
	b.ab_cd = 0
	var cl := f.spawn_clone(h, Vector2i(2, 2))
	h.acted = true
	f.end_player_turn()
	check("땅 구르기: 둘레를 한꺼번에 민다(손오공은 낭떠러지, 털 분신은 벽에 부딪혀 충돌 1)",
		[_evs(f).has("stomp"), h.cell, h.hp, cl.cell, cl.max_hp - cl.hp, _evs(f).has("bump")], [true, Vector2i(4, 4), 15, Vector2i(2, 2), 1, true])

	check("벽에 부딪힌 분신은 기절하지 않고 기절 연출도 없다",
		[cl.stunned(), f.events.any(func(ev): return ev.e == "stun" and ev.u == cl.id)], [false, false])

	# 무리에 여우 술사는 하나만
	f = Fight.new(Board.new(), 7)
	var foxes := 0
	for i in 300:
		foxes = maxi(foxes, f.pick_foes(3 + i % 2).count("fox"))
	check("무리에 여우 술사는 하나만", foxes, 1)


func _swimmer_tests() -> void:
	var board := Board.new()
	var start := Vector2i(1, 3)
	var shore := Vector2i(2, 3)
	var pool := Vector2i(3, 3)
	var bank := Vector2i(5, 3)
	board.deep = {pool:true, pool + Vector2i.RIGHT:true}
	var f := _fight(board, start, [["white_snake", shore]])
	var snake: Fight.Unit = f.units[1]
	check("수영은 땅에서도 깊은 물로 진입", f.bfs(snake, shore, 2).has(pool + Vector2i.RIGHT), true)
	f.poke(f.hero(), snake)
	check("물에 밀린 백의수사는 이동 +1과 독니 사거리 유지",
		[snake.cell, f.move_of(snake), f.threat(snake).has(start), f.bfs(snake, pool, 3).has(bank + Vector2i.RIGHT)], [pool, 3, true, true])
	f.end_player_turn()
	check("수중 독니 일섬은 피해 2와 독 2, 다음 턴 감속", [f.hero().hp, f.hero().poison, f.move_of(f.hero())], [26, 1, 2])
	snake.burn = 2
	f._walk_path(snake, [pool + Vector2i.RIGHT, bank])
	check("수영은 물을 지나면 화상이 꺼지고 젖어도 감속 없음", [snake.burn, snake.wet, f.move_of(snake)], [0, Fight.WET, 2])
	f = _fight(board, shore, [["white_snake", pool]])
	snake = f.units[1]
	f.end_player_turn()
	check("수중 근접 물기는 피해 1, 독 1, 감속 없음", [f.hero().hp, f.hero().poison, f.move_of(f.hero()), _evs(f).has("poison")], [28, 0, 3, true])
	f.hero().fx = {"antidote":1}
	f._strike_foe(snake, f.hero())
	check("백의수사 물기도 독 면역 적용", f.hero().poison, 0)
	f.hero().fx = {}
	snake.cell = bank
	f._strike_foe(snake, f.hero())
	check("일반 원거리 사격에는 독이 없다", f.hero().poison, 0)
	f = _fight(board, shore, [["viper", pool]])
	check("일반 독사는 물에 빠지면 공격 불가", f.threat(f.units[1]).is_empty(), true)
	f.end_player_turn()
	check("물에 빠진 독사는 여전히 한 칸만 헤엄친다", [f.hero().hp, Fight.man(f.units[1].cell, pool)], [30, 1])


func _feat_tests() -> void:
	# 바위 요괴: 찌르기에 1칸 밀리고 피해 2-1. 다른 요괴를 박으면 충돌 피해는 그대로 1 · 기절
	var f := _fight(Board.new(), Vector2i(2, 3), [["rock", Vector2i(3, 3)]])
	var g: Fight.Unit = f.units[1]
	f.poke(f.hero(), g)
	check("바위 요괴: 체력 4, 방어 1, 찌르기에 한 칸 밀리고 피해 1", [g.max_hp, g.def, g.cell, g.hp, g.stun], [4, 1, Vector2i(4, 3), 3, 0])
	f = _fight(Board.new(), Vector2i(2, 3), [["grunt", Vector2i(3, 3)], ["rock", Vector2i(4, 3)]])
	g = f.units[2]
	f.poke(f.hero(), f.units[1])
	check("바위 요괴에 박으면: 충돌 1은 그대로 · 기절, 밀리지 않는다", [g.hp, g.stun, g.cell], [3, 1, Vector2i(4, 3)])
	f = _fight(Board.new(), Vector2i(1, 3), [["rock", Vector2i(5, 3)]])
	g = f.units[1]
	var hs := []
	for k in [[3, ""], [1, ""], [1, "burn"]]:
		f._hit(g, k[0], false, false, k[1])
		hs.append(g.hp)
	check("방어 1: 맞는 피해 -1(최소 1), 화상은 그대로", hs, [2, 1, 0])
	f = _fight(Board.new(), Vector2i(1, 3), [["rock", Vector2i(3, 3)], ["grunt", Vector2i(1, 6)]])
	var target := Vector2i(3, 3)
	check("바위 요괴를 이리오너라 · 몸 바꾸기로 고를 수 있다", [f.skill_opts(f.hero(), "pull").has(target), f.skill_opts(f.hero(), "swap").has(target)], [true, true])
	f.hero().sk["pull"] = ""
	f.use(f.hero(), "pull", target)
	check("바위 요괴를 바로 앞까지 끌어온다", f.units[1].cell, Vector2i(2, 3))
	f = _fight(Board.new(), Vector2i(1, 3), [["rock", target]])
	f.hero().sk["swap"] = ""
	f.use(f.hero(), "swap", target)
	check("바위 요괴와 자리를 바꾼다", [f.hero().cell, f.units[1].cell], [target, Vector2i(1, 3)])
	f = _fight(Board.new(), Vector2i(2, 3), [["rock", target]])
	var landing := Vector2i(1, 3)
	check("바위 요괴를 여의봉 넘기기로 고를 수 있다", f.skill_opts(f.hero(), "vault").has(landing), true)
	f.hero().sk["vault"] = ""
	f.use(f.hero(), "vault", landing)
	check("바위 요괴를 반대편으로 넘긴다", f.units[1].cell, landing)

	# 늑대 요괴: 아군의 등 뒤(대각선 뒤까지)에서 치면 +1. 졸개는 아니다
	f = _fight(Board.new(), Vector2i(4, 3), [["wolfkin", Vector2i(3, 3)], ["grunt", Vector2i(8, 6)]])
	var h := f.hero()
	h.face = Vector2i.RIGHT
	var w: Fight.Unit = f.units[1]
	check("늑대 요괴: 등 뒤 · 대각선 뒤 4, 옆 · 앞 3 / 졸개는 등 뒤도 2",
		[f.est_dmg(w, h, Vector2i(3, 3)), f.est_dmg(w, h, Vector2i(3, 2)), f.est_dmg(w, h, Vector2i(4, 2)), f.est_dmg(w, h, Vector2i(5, 3)), f.est_dmg(f.units[2], h, Vector2i(3, 3))],
		[4, 4, 3, 3, 2])
	f = _fight(Board.new(), Vector2i(4, 3), [["wolfkin", Vector2i(5, 1)]])
	h = f.hero()
	h.face = Vector2i.RIGHT
	w = f.units[1]
	h.acted = true
	f.end_player_turn()
	var dm: Array = f.events.filter(func(e): return e.e == "dmg")
	check("늑대 요괴: 앞으로 2칸이면 닿아도 돌아 들어가 등을 친다(뒷치기로 보인다)", [w.cell, h.hp, dm.size() == 1 and dm[0].back], [Vector2i(3, 3), 26, true])

	# 곰 문지기 후려치기: 곰이 바라보는 쪽으로 먼저 1칸 밀고 3 피해. 손오공은 충돌에 기절하지 않는다
	f = _fight(Board.new(), Vector2i(3, 3), [["bearkin", Vector2i(2, 3)]])
	h = f.hero()
	h.acted = true
	f.end_player_turn()
	check("후려치기: 1칸 밀고 3 피해(먼저 밀린다)", [h.cell, h.hp, _evs(f).filter(func(e): return e in ["strike", "slide", "bump", "dmg"])], [Vector2i(4, 3), 27, ["strike", "slide", "dmg"]])
	f = _fight(Board.new(10, 7, [Vector2i(4, 3)]), Vector2i(3, 3), [["bearkin", Vector2i(2, 3)]])
	h = f.hero()
	h.acted = true
	f.end_player_turn()
	check("후려치기: 막히면 부딪혀 충돌 1 + 3, 손오공은 기절하지 않는다", [h.cell, h.hp, h.stun, _evs(f).has("bump"), _evs(f).has("stun")], [Vector2i(3, 3), 26, 0, true, false])
	var db := Board.new()
	db.drop = {Vector2i(4, 3): true}
	f = _fight(db, Vector2i(3, 3), [["bearkin", Vector2i(2, 3)]])
	h = f.hero()
	h.acted = true
	f.end_player_turn()
	var fl: Array = f.events.filter(func(e): return e.e == "fall")
	check("후려치기: 손오공은 낭떠러지로 떨어져 체력 절반(15)을 잃고 밀리기 전 칸에 다시 선다. 그다음 3 피해",
		[h.alive(), h.cell, h.hp, h.stun, _evs(f).filter(func(e): return e in ["strike", "slide", "bump", "fall", "dmg"]), fl.size() == 1 and fl[0].at == Vector2i(4, 3) and fl[0].rise == Vector2i(3, 3)],
		[true, Vector2i(3, 3), 12, 0, ["strike", "slide", "fall", "dmg", "dmg"], true])
	check("낭떠러지: 잃는 체력은 지금 체력의 절반(올림), 1은 남는다", [Fight.fall_loss(30), Fight.fall_loss(29), Fight.fall_loss(3), Fight.fall_loss(2), Fight.fall_loss(1)], [15, 15, 2, 1, 0])
	db = Board.new()
	db.drop = {Vector2i(3, 4): true}
	f = _fight(db, Vector2i(3, 3), [["bearkin", Vector2i(2, 3)]])
	h = f.hero()
	var bear: Fight.Unit = f.units[1]
	h.acted = true
	f.end_player_turn()
	check("후려치기: 곰은 손오공을 낭떠러지 쪽으로 밀려고 돌아 들어간다", [bear.cell, h.cell, h.hp], [Vector2i(3, 2), Vector2i(3, 3), 12])
	var wb := Board.new()
	wb.deep = {Vector2i(4, 3): true}
	f = _fight(wb, Vector2i(3, 3), [["bearkin", Vector2i(2, 3)]])
	h = f.hero()
	h.acted = true
	f.end_player_turn()
	check("후려치기: 깊은 물로 밀리면 빠지고, 다음 차례는 한 칸만", [h.cell, h.wet, _evs(f).has("sink"), h.soak], [Vector2i(4, 3), Fight.WET, true, true])
	f = _fight(Board.new(), Vector2i(3, 3), [["bearkin", Vector2i(2, 3)], ["grunt", Vector2i(4, 3)]])
	bear = f.units[1]
	g = f.units[2]
	g.stun = 1
	f.hero().acted = true
	f.end_player_turn()
	check("후려치기: 곰은 되도록 다른 요괴 쪽으로 밀지 않는다(위나 아래로 돌아서 반대쪽으로 민다)",
		[bear.cell in [Vector2i(3, 2), Vector2i(3, 4)], f.hero().cell == Vector2i(6, 6) - bear.cell, g.hp, g.stun], [true, true, 3, 0])
	f = _fight(Board.new(), Vector2i(3, 3), [["bearkin", Vector2i(2, 3)]])
	h = f.hero()
	h.pas = ["iron"]
	h.acted = true
	f.end_player_turn()
	check("후려치기와 동두철액: 밀려도 붙어서 친 곰은 튕겨 낸다", [h.cell, f.units[1].cell], [Vector2i(4, 3), Vector2i(1, 3)])

	# 여우 술사 여우불: 2칸 떨어진 줄에서 쏘아 피해 2 · 화상 1 · 그 칸 불바닥(3턴). 다음 차례 시작에 화상 1
	f = _fight(Board.new(), Vector2i(2, 3), [["fox", Vector2i(6, 3)]])
	h = f.hero()
	var fx: Fight.Unit = f.units[1]
	h.acted = true
	f.end_player_turn()
	var st: Array = f.events.filter(func(e): return e.e == "strike")
	check("여우불: 2칸에서 쏘아 2 · 화상 1(다음 차례 시작에 1 피해) · 그 칸 불바닥",
		[fx.cell, _evs(f).has("burn"), h.hp, h.burn, f.fire.has(Vector2i(2, 3)), st.size() == 1 and st[0].kind == "shoot" and st[0].get("fx", "") == "fire"], [Vector2i(4, 3), true, 27, 0, true, true])
	f = _fight(Board.new(10, 7, [Vector2i(3, 3)]), Vector2i(2, 3), [["fox", Vector2i(4, 3)]])
	check("여우불: 나무 · 바위 너머로는 못 쏜다", f.can_hit(f.units[1], Vector2i(4, 3), Vector2i(2, 3)), false)

	# 요괴는 불바닥에 서지 않고, 같은 걸음이면 불바닥을 덜 밟는 길로 간다
	f = _fight(Board.new(), Vector2i(3, 3), [["grunt", Vector2i(3, 0)]])
	f.fire[Vector2i(3, 2)] = {"t": 3}
	g = f.units[1]
	f.hero().acted = true
	f.end_player_turn()
	check("요괴는 불바닥에 서서 치지 않는다", [g.cell != Vector2i(3, 2), g.burn, f.hero().hp], [true, 0, 30])
	f = _fight(Board.new(), Vector2i(9, 6), [["grunt", Vector2i(0, 0)]])
	f.fire[Vector2i(1, 0)] = {"t": 3}
	var m := f.bfs(f.units[1], Vector2i(0, 0), 5)
	check("같은 걸음이면 불바닥을 피해 간다", Fight._path_of(m, Vector2i(1, 1)), [Vector2i(0, 1), Vector2i(1, 1)])


func _evs(f: Fight) -> Array:
	return f.events.map(func(e): return String(e.e))


## 요괴를 튼튼하게(장비 피해를 재려고)
func _tough(f: Fight, hp := 20) -> void:
	for e in f.foes():
		e.hp = hp
		e.max_hp = hp


## 장비 효과(Items.AFX의 fx): 손오공 Unit.fx에 넣으면 전투가 읽는다
func _extra_gear_tests() -> void:
	var m := RoomDesign.new_member("wukong")
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var slots := []
	for slot in Items.SLOTS:
		var gear := Items.make(rng, "m", slot)
		var forged := Items.reforge(gear, rng)
		Items.wear(m, slot, forged)
		if forged.s == slot and forged.lines[0] == gear.lines[0] and Items.AFX[forged.lines[1]].r == "r" and PartyUI.icon_rows(slot).size() == 7:
			slots.append(slot)
	check("여섯 부위 모두 그림·생성·제련·착용", [slots, m.eq.values().has(null)], [["w","h","b","g","s","a"], false])
	m = RoomDesign.new_member("wukong")
	Items.wear(m, "g", {"lines":["g_back","g_blood"]})
	Items.wear(m, "s", {"lines":["s_water","s_fire"]})
	Items.wear(m, "a", {"lines":["a_ember","a_tech"]})
	var f := _fight(Board.new(), Vector2i(3, 3), [["grunt", Vector2i(4, 3), Vector2i.RIGHT]])
	_tough(f)
	var h := f.hero()
	h.fx = Items.fx(m)
	var target: Fight.Unit = f.units[1]
	target.bleed = 1
	target.burn = 1
	f.poke(h, target)
	check("장갑 뒷치기·출혈과 장신구 화상 효과 중첩, 기술 +1", [target.hp, Items.stats(m).tech], [14, 2])
	h.wet = 1
	var steps := f.move_of(h)
	h.wet = 0
	f._set_fire(h.cell)
	f._enter(h, h.cell, false)
	check("신발은 젖음 이동 감소와 불바닥 화상 차단", [steps, h.burn], [h.move, 0])
	f._burn(h, 1)
	check("신발은 직접 걸린 화상에는 적용하지 않음", h.burn, 1)
	Items.wear(m, "a", {"lines":["a_clone","a_poison"]})
	Items.wear(m, "s", {"lines":["s_low","s_move"]})
	h.fx = Items.fx(m)
	h.hp = h.max_hp / 2
	h.move = Items.stats(m).move
	f._poison(h, 2, true)
	var clone := f.spawn_clone(h, Vector2i(2, 3))
	check("독 면역·분신 체력 +2·체력 절반 이동 +1", [h.poison, h.venom_turn, clone.hp, clone.max_hp, f.move_of(h)], [0, -1, 7, 7, 5])


func _gear_tests() -> void:
	var b := Board.new()
	# 기절한 요괴에게 피해 +1(vs) · 찌르기가 기절한 요괴를 1칸 더(push_stun). 기절 안 한 요괴는 그대로
	var f := _fight(b, Vector2i(3, 3), [["grunt", Vector2i(4, 3), Vector2i.LEFT]])
	_tough(f)
	var g: Fight.Unit = f.units[1]
	f.hero().fx = {"vs": 1, "push_stun": 1}
	g.stun = 1
	f.poke(f.hero(), g)
	var r1 := [g.hp, g.cell]
	f = _fight(b, Vector2i(3, 3), [["grunt", Vector2i(4, 3), Vector2i.LEFT]])
	_tough(f)
	g = f.units[1]
	f.hero().fx = {"vs": 1, "push_stun": 1}
	f.poke(f.hero(), g)
	check("장비: 기절해 있던 요괴에게 피해 +1·찌르기 1칸 더 / 아니면 그대로", [r1, [g.hp, g.cell]], [[17, Vector2i(6, 3)], [18, Vector2i(5, 3)]])
	# 쓰러뜨리면 체력 1(kill) · 첫 처치는 쿨타임 -1(kill_cd, 전투마다 한 번)
	f = _fight(b, Vector2i(3, 3), [["grunt", Vector2i(4, 3), Vector2i.LEFT], ["grunt", Vector2i(7, 5), Vector2i.LEFT]])
	var h := f.hero()
	h.hp = 10
	h.cool = 2
	h.fx = {"kill": 1, "kill_cd": 1}
	g = f.units[1]
	g.hp = 1
	f.poke(h, g)
	var heal_ev: Array = f.events.filter(func(ev): return ev.e == "heal")
	var k1 := [g.alive(), h.hp, h.cool, heal_ev.size(), heal_ev[0].n if not heal_ev.is_empty() else 0]
	h.acted = false
	h.cool = 2
	var g2: Fight.Unit = f.units[2]
	g2.cell = Vector2i(5, 3)
	g2.hp = 1
	h.cell = Vector2i(4, 3)
	f.poke(h, g2)
	check("장비: 쓰러뜨리면 체력 기술(1), 첫 처치만 쿨타임 -1", k1 + [h.hp, h.cool], [false, 11, 1, 1, 1, 12, 2])
	f = _fight(b, Vector2i(3, 3), [["grunt", Vector2i(4, 3), Vector2i.LEFT]])
	h = f.hero()
	h.hp = 10
	h.tech = 3
	h.fx = {"kill": 1}
	f.units[1].hp = 1
	f.poke(h, f.units[1])
	check("장비: 기술 3이면 쓰러뜨려 체력 3", h.hp, 13)
	# 늘어나라 여의봉!: 첫 스킬 피해 +2(first_dmg) · 쿨타임 -1(stretch_cd, 2 아래로는 안 감) · 첫 스킬 쿨타임 1 짧게(first_cd) · 체력 절반 이하 +1(lowhp)
	f = _fight(b, Vector2i(1, 3), [["grunt", Vector2i(3, 3), Vector2i.LEFT]])
	_tough(f)
	h = f.hero()
	g = f.units[1]
	h.fx = {"first_dmg": 2, "stretch_dmg": 1}
	f.stretch(h, Vector2i.RIGHT)
	var s1 := [g.hp, h.cool, f.stretch_dmg(h)]
	h.fx = {"stretch_cd": 1}
	h.used_skill = false
	var c1 := f.stretch_cd(h)
	h.fx = {"stretch_cd": 5}
	var c2 := f.stretch_cd(h)
	h.fx = {"stretch_cd": 1, "first_cd": 1}
	var c3 := [f.stretch_cd(h)]
	h.used_skill = true
	c3.append(f.stretch_cd(h))
	h.fx = {"lowhp": 1}
	h.hp = 15
	var l1 := f.stretch_dmg(h)
	h.hp = 16
	check("장비: 첫 스킬 피해 +2·여의봉 피해 +1 → 5, 다음은 3 / 쿨타임 -1은 2까지 / 첫 스킬 쿨타임 한 번 더 짧게 / 체력 절반 이하 +1",
		[s1, c1, c2, c3, l1, f.stretch_dmg(h)], [[15, 3, 3], 2, 2, [1, 2], 3, 2])
	# 처음 기절시킨 요괴는 한 턴 더(deep) · 한 행동으로 둘 기절이면 체력 2(two_stun) · 충돌 피해 +1(bump, 기술 1이면 2)
	f = _fight(b, Vector2i(3, 3), [["grunt", Vector2i(4, 3), Vector2i.LEFT], ["grunt", Vector2i(5, 3), Vector2i.LEFT]])
	_tough(f)
	h = f.hero()
	h.hp = 20
	h.fx = {"deep": 1, "two_stun": 2, "bump": 1}
	var ga: Fight.Unit = f.units[1]
	var gb: Fight.Unit = f.units[2]
	f.poke(h, ga)
	var bump_ev: Array = f.events.filter(func(ev): return ev.e == "bump")
	check("장비: 처음 기절시킨 요괴 기절 +1턴 · 둘 기절이면 체력 기술+1 · 충돌 피해 2(부딪힘! 2)", [ga.stun, gb.stun, h.hp, gb.hp, ga.hp, bump_ev[0].n], [2, 1, 22, 18, 16, 2])
	f = _fight(b, Vector2i(3, 3), [["grunt", Vector2i(4, 3), Vector2i.LEFT], ["grunt", Vector2i(5, 3), Vector2i.LEFT]])
	_tough(f)
	h = f.hero()
	h.hp = 20
	h.tech = 2
	h.fx = {"two_stun": 2}
	f.poke(h, f.units[1])
	check("장비: 기술 2면 둘 기절시켜 체력 기술+1 = 3", h.hp, 23)
	# 충돌 피해 = 민 쪽의 기술. 아군은 장비 bump를 더한다. 요괴가 민 것은 1
	f = _fight(b, Vector2i(3, 3), [["grunt", Vector2i(4, 3), Vector2i.LEFT], ["grunt", Vector2i(5, 3), Vector2i.LEFT]])
	_tough(f)
	h = f.hero()
	h.tech = 3
	ga = f.units[1]
	gb = f.units[2]
	var t0 := [ga.hp, gb.hp]
	f.poke(h, ga)
	var t_ev: Array = f.events.filter(func(ev): return ev.e == "bump")
	var t1 := [t0[0] - ga.hp, t0[1] - gb.hp, t_ev[0].n]
	h.fx = {"bump": 1}
	check("충돌 = 기술: 기술 3이면 3(찌르기 2는 따로) · 장비 +1이면 4 · 기술 1이면 1 · 요괴가 민 것은 1",
		[t1, f.bump_of(h), Fight.make_hero(10, 10, Vector2i.ZERO).tech, f.bump_of(Fight.make_hero(10, 10, Vector2i.ZERO)), f.bump_of(ga)],
		[[5, 3, 3], 4, 1, 1, 1])
	# 쓰러질 피해를 체력 1로 버틴다(last, 전투마다 한 번)
	f = _fight(b, Vector2i(3, 3), [])
	h = f.hero()
	h.hp = 3
	h.fx = {"last": 1}
	f._hit(h, 5, false)
	var e1: Array = f.events.map(func(ev): return String(ev.e))
	var hp1 := h.hp
	f.events.clear()
	f._hit(h, 5, false)
	check("장비: 쓰러질 피해를 한 번은 체력 1로 버틴다", [hp1, e1, h.hp], [1, ["endure", "dmg"], 0])
	# 방어(def): 요괴가 직접 친 피해 -1(최소 1) · 화살 막는(ranged): 원거리로 쏜 피해만 -1
	f = _fight(b, Vector2i(3, 3), [["bearkin", Vector2i(4, 3)], ["archer", Vector2i(3, 6)]])
	h = f.hero()
	var bear: Fight.Unit = f.units[1]
	var arc: Fight.Unit = f.units[2]
	var d0 := [f.est_dmg(bear, h, bear.cell), f.est_dmg(arc, h, arc.cell)]
	h.def = 1
	var d1 := [f.est_dmg(bear, h, bear.cell), f.est_dmg(arc, h, arc.cell)]
	h.def = 0
	h.fx = {"ranged": 1}
	var d2 := [f.est_dmg(bear, h, bear.cell), f.est_dmg(arc, h, arc.cell), f.est_dmg(arc, h, Vector2i(3, 4))]
	check("장비: 방어 +1은 모든 직접 피해 -1, 화살 막기는 쏜 피해만 -1(최소 1)", [d0, d1, d2], [[3, 2], [2, 1], [3, 1, 1]])
	# 첫 턴 이동 +2(first_move)
	f = _fight(b, Vector2i(3, 3), [])
	h = f.hero()
	h.fx = {"first_move": 2}
	var mv := [f.move_of(h)]
	f.turn = 2
	mv.append(f.move_of(h))
	check("장비: 전투 첫 턴만 이동 +2", mv, [5, 3])
	# 전투 시작 때 가장 가까운 요괴 하나 기절(open)
	var bd := Board.new(32, 20)
	var opened := 0
	for sd in 10:
		f = Fight.new(bd, sd)
		var hh := Fight.make_hero(30, 30, Vector2i(16, 10))
		hh.fx = {"open": 1}
		f.setup(hh, ["grunt", "grunt", "grunt"], Vector2i(32, 20))
		var st: Array = f.foes().filter(func(e): return e.stun > 0)
		var near: int = f.foes().map(func(e): return Fight.man(e.cell, hh.cell)).min()
		if st.size() == 1 and Fight.man(st[0].cell, hh.cell) == near:
			opened += 1
	check("장비: 전투 시작 때 가장 가까운 요괴 하나만 기절", opened, 10)

	# 살펴보기: 요괴가 다음 차례에 칠 수 있는 칸 = 걸어 설 수 있는 칸에서 사거리 안(원거리는 시야, 둘레에 아군이 붙으면 못 쏨). 기절하면 없다
	f = _fight(Board.new(12, 9), Vector2i(1, 1), [["grunt", Vector2i(6, 4)], ["archer", Vector2i(10, 7)]])
	g = f.units[1]
	var th := f.threat(g)
	var all_in := true
	for c in th:
		all_in = all_in and Fight.man(c, g.cell) <= f.move_of(g) + 1 and f.stand_ok(c)
	var full := th.size() == 4 * 1 + 4 * 2 + 4 * 3 + 4 * 4 - 0 and th.has(Vector2i(6, 8)) and th.has(g.cell + Vector2i(4, 0)) and not th.has(g.cell)
	var arc_th := f.threat(f.units[2])
	g.stun = 1
	check("살펴보기: 졸개 위협은 이동 3 + 한 칸(마름모, 제자리 빼고) · 궁수는 이동 2 + 사거리 3 · 기절하면 없다",
		[all_in, full, arc_th.has(Vector2i(10, 2)), arc_th.has(Vector2i(5, 7)), f.threat(g).is_empty()], [true, true, true, true, true])


## 떨어진 장비: 지닌 요괴가 쓰러진 칸에 떨어지고(낭떠러지면 가장 가까운 빈 땅), 아군이 밟거나 지나가면 줍는다(주머니 남은 칸만큼)
func _loot_tests() -> void:
	var it := {"s": "h", "rar": "r", "ch": "", "name": "시험 두건", "lines": ["h_move"]}
	var f := _fight(Board.new(), Vector2i(2, 3), [["grunt", Vector2i(3, 3)], ["grunt", Vector2i(7, 1)]])
	var g: Fight.Unit = f.units[1]
	g.hp = 1
	f.loot_of[g.id] = it
	f.poke(f.hero(), g)
	var evs := f.events.map(func(e): return e.e)
	f.hero().acted = false   # 줍기만 본다(행동한 뒤에는 못 걷는다)
	var pv := f.clone()
	pv.move_to(pv.hero(), Vector2i(4, 3))
	check("떨어진 장비: 지닌 요괴가 밀려 쓰러진 칸에 떨어진다('loot' 일) · 미리 보기(clone)는 땅을 건드리지 않는다",
		[g.alive(), evs.slice(-2), f.ground.get(Vector2i(4, 3), {}).get("name", ""), f.loot_of.is_empty(), pv.picked.size(), f.ground.size()],
		[false, ["die", "loot"], "시험 두건", true, 1, 1])
	f.bag_free = 1
	f.move_to(f.hero(), Vector2i(4, 3))
	check("떨어진 장비: 아군이 그 칸을 밟으면 줍는다('pick' 일, 주머니 남은 칸 -1)",
		[f.ground.is_empty(), f.picked.size(), f.picked[0].at, f.picked[0].it.name, f.bag_free], [true, 1, Vector2i(4, 3), "시험 두건", 0])

	f = _fight(Board.new(), Vector2i(1, 3), [["grunt", Vector2i(7, 1)]])
	f.ground[Vector2i(2, 3)] = it
	f.bag_free = 2
	f.move_to(f.hero(), Vector2i(3, 3))
	var passed := [f.ground.is_empty(), f.picked.size()]
	f = _fight(Board.new(), Vector2i(1, 3), [["grunt", Vector2i(7, 1)]])
	f.ground[Vector2i(2, 3)] = it
	f.bag_free = 0
	f.move_to(f.hero(), Vector2i(2, 3))
	check("떨어진 장비: 지나가는 칸의 것도 줍고, 주머니가 가득(남은 칸 0)이면 밟아도 그 자리에 남는다",
		[passed, f.ground.has(Vector2i(2, 3)), f.picked.size()], [[true, 1], true, 0])

	var db := Board.new()
	db.drop = {Vector2i(5, 3): true, Vector2i(5, 2): true, Vector2i(5, 4): true}
	f = _fight(db, Vector2i(3, 3), [["grunt", Vector2i(4, 3)], ["grunt", Vector2i(8, 1)]])
	g = f.units[1]
	f.loot_of[g.id] = it
	f.poke(f.hero(), g)
	check("떨어진 장비: 낭떠러지로 떨어지면 가장 가까운 설 수 있는 빈 땅에", [g.alive(), f.ground.keys()], [false, [Vector2i(4, 3)]])

	# 첫 승리 재료(last_drop): 마지막으로 쓰러진 요괴만 떨어뜨린다. 장비도 지녔으면 둘 다(재료는 곁 칸). 재료는 주머니가 가득해도 줍는다
	f = _fight(Board.new(), Vector2i(2, 3), [["grunt", Vector2i(3, 3)], ["grunt", Vector2i(3, 5)]])
	f.last_drop = {"mat": "iron"}
	var g1: Fight.Unit = f.units[1]
	var g2: Fight.Unit = f.units[2]
	g1.hp = 1
	f.poke(f.hero(), g1)
	var first := [g1.alive(), f.ground.size(), f.last_drop]
	f.hero().acted = false
	g2.hp = 1
	f.loot_of[g2.id] = it
	f.hero().face = Vector2i(0, 1)
	f.hero().cell = Vector2i(3, 4)
	f.poke(f.hero(), g2)
	var mat_at: Array = f.ground.keys().filter(func(c): return f.ground[c].has("mat"))
	check("첫 승리 재료: 먼저 쓰러진 요괴는 안 떨어뜨리고, 마지막 요괴가 장비와 재료를 둘 다(다른 칸에) · 'loot' 일 둘",
		[first, g2.alive(), f.ground.size(), mat_at.size(), f.ground[mat_at[0]] if mat_at.size() > 0 else {}, f.last_drop, f.events.filter(func(e): return e.e == "loot").size()],
		[[false, 0, {"mat": "iron"}], false, 2, 1, {"mat": "iron"}, {}, 2])
	f.bag_free = 0
	f.hero().acted = false
	var mc: Vector2i = mat_at[0] if mat_at.size() > 0 else Vector2i.ZERO
	f._pick_at(f.hero(), [mc])
	check("첫 승리 재료: 주머니가 가득(남은 칸 0)이어도 줍고, 주머니 칸은 그대로", [f.ground.has(mc), f.picked.size(), f.picked[0].it if f.picked.size() > 0 else {}, f.bag_free], [false, 1, {"mat": "iron"}, 0])


func _elite_traits() -> void:
	var b := Board.new()
	var f := Fight.new(b, 1)
	var h := f.add_unit(Fight.make_hero(30, 30, Vector2i(6, 3)))
	var g := f.add_unit(Fight.make_foe("grunt", Vector2i(3, 2), true))
	var guard := f.add_unit(Fight.make_foe("grunt", Vector2i(3, 3)))
	f.prepare_turn_one(h)
	var boost := f.est_dmg(guard, h, guard.cell)
	g.stun = 1
	check("무리의 기세는 기절하면 사라짐", [boost, f.est_dmg(guard, h, guard.cell)], [3, 2])
	var ar := f.add_unit(Fight.make_foe("archer", Vector2i(1, 3), true))
	b.block[Vector2i(4,3)] = true
	check("관통 사격은 벽에 막힘", f.can_hit(ar, ar.cell, h.cell), false)
	b.block.clear()
	check("관통 사격은 직선만", [f.can_hit(ar, ar.cell, h.cell), f.can_hit(ar, ar.cell, g.cell)], [true,false])
	var clone := f.spawn_clone(h, Vector2i(2, 3))
	f._strike_foe(ar, clone)
	check("관통 사격은 분신과 앞의 요괴, 뒤의 오공도 피해", [clone.hp, guard.hp, h.hp], [3,1,28])
	var rock := f.add_unit(Fight.make_foe("rock", Vector2i(5, 3), true))
	guard.cell = Vector2i(4, 2)
	var act := f._begin(h, "poke")
	f._crash(rock, h, act)
	f._crash(rock, h, act)
	check("파쇄는 주변 피아에 한 번", [h.hp, guard.hp, rock.stunned()], [27,0,true])
	var second := Fight.Act.new()
	second.u = h
	f._crash(rock, h, second)
	check("다음 행동에는 다시 파쇄", h.hp, 26)
	var fox := f.add_unit(Fight.make_foe("fox", Vector2i(1, 1), true))
	f._walk_path(fox, [Vector2i(2,1), Vector2i(3,1)])
	f._round_end()
	f._enter(fox, Vector2i(1,1), false)
	check("잔불은 출발점만 두 턴, 본인은 면역", [f.fire.size(), f.fire[Vector2i(1,1)].t, fox.burn], [1,2,0])
	f._set_fire(Vector2i(1,1))
	f._enter(fox, Vector2i(1,1), false)
	check("다른 불은 화상", fox.burn, 1)
	clone.hp = 0
	var wolf := f.add_unit(Fight.make_foe("wolfkin", Vector2i(0, 6), true))
	h.cell = Vector2i(7, 6)
	h.hp = 16
	var slow := f.plan_of(wolf)
	h.hp = 15
	var fast := f.plan_of(wolf)
	check("피 냄새 절반 경계", [slow.path.size(),fast.path.size(),fast.target == h], [4,6,true])
	clone.hp = 5
	clone.cell = Vector2i(6, 6)
	check("오공이 다쳐도 멀쩡한 분신은 이동 보너스 없음", [f.move_of(wolf, clone), f.move_of(wolf, h)], [4, 6])
	var bear := f.add_unit(Fight.make_foe("bearkin", Vector2i(2, 5), true))
	h.cell = Vector2i(3,5)
	f._strike_foe(bear,h)
	check("괴력 후려치기", h.cell, Vector2i(5,5))
	h.cell = Vector2i(3,5)
	f._use_ability(bear, {"path":[]})
	check("괴력 땅 구르기", h.cell, Vector2i(5,5))


func _elite_art() -> void:
	var sheet := FightView.FoeArt.sheet(0, true).get_image()
	var regular := FightView.FoeArt.sheet(0).get_image()
	for kind in Fight.ELITES:
		var id: int = Fight.FOES[kind].art
		var frames := 0
		for face in 4:
			for row in 8:
				var rect := Rect2i(id * 64 + face * 16, row * 16, 16, 16)
				var frame := sheet.get_region(rect)
				if frame.get_used_rect().has_area() and frame.get_data() != regular.get_region(rect).get_data():
					frames += 1
		check("정예 %s 전용 4방향 8행" % Fight.FOES[kind].name, frames, 32)
	var wolf := Rect2i(Fight.FOES.wolfkin.art * 64, 0, 16, 16)
	var hunting := FightView.FoeArt.sheet(7, true, true).get_image().get_region(wolf)
	check("피 냄새 발동 시 눈빛 변경", hunting.get_data() != sheet.get_region(wolf).get_data(), true)
