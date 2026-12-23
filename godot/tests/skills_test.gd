extends SceneTree
## 손오공 기술 전투 판정과 미리보기, 조합·연마·장착, 시작 자원과 레벨업.
## godot --headless --path . --script res://tests/skills_test.gd

var fails := 0


func check(name: String, got, want) -> void:
	var ok: bool = got == want
	if not ok:
		fails += 1
	print("%s %s  got=%s want=%s" % ["OK " if ok else "FAIL", name, str(got), str(want)])


class Board:
	var w := 14
	var h := 9
	var block := {}
	var deep := {}
	var drop := {}
	var water := {}

	func _init(w_ := 14, h_ := 9, cells := []) -> void:
		w = w_
		h = h_
		for c in cells:
			block[c] = true

	func fight_in(p: Vector2i) -> bool:
		return p.x >= 0 and p.y >= 0 and p.x < w and p.y < h

	func fight_stand(p: Vector2i) -> bool:
		return fight_in(p) and not block.has(p) and not deep.has(p) and not drop.has(p)

	func fight_shot(p: Vector2i) -> bool:
		return not fight_stand(p) and not deep.has(p)

	func fight_deep(p: Vector2i) -> bool:
		return deep.has(p)

	func fight_drop(p: Vector2i) -> bool:
		return drop.has(p)

	func fight_water(p: Vector2i) -> bool:
		return water.has(p) or deep.has(p)


## 시험 과녁: dummy는 체력 5에 방어와 기술이 없는 요괴. 나머지는 make_foe 그대로
func _foe(kind: String, at: Vector2i) -> Fight.Unit:
	var u := Fight.make_foe("rock" if kind == "dummy" else kind, at)
	if kind == "dummy":
		u.max_hp = 5
		u.hp = u.max_hp
		u.def = 0
		u.ability = ""
	return u


## 판: 손오공(sk: 스킬 id → 강화 글자, pas: 패시브) + 요괴들 [[종류, 칸, 방향?]]. 요괴는 체력을 hp로 맞춘다(0이면 그대로)
func _fight(hero_at: Vector2i, foes: Array, sk := {}, pas := [], hp := 0, board: Board = null) -> Fight:
	var f := Fight.new(board if board != null else Board.new(), 1)
	var h := f.add_unit(Fight.make_hero(30, 30, hero_at))
	h.sk = {"stretch": ""}
	for k in sk:
		h.sk[k] = sk[k]
	h.pas = pas
	for s in foes:
		var u := f.add_unit(_foe(s[0], s[1]))
		u.face = s[2] if s.size() > 2 else Fight.away(u.cell, hero_at)
		if hp > 0:
			u.hp = hp
			u.max_hp = hp
	return f


func _ev(f: Fight) -> Array:
	return f.events.map(func(e): return e.e)


func _initialize() -> void:
	_sig()
	_stretch_clone()
	_flurry()
	_actives()
	_actives2()
	_passives()
	_magic()
	_magic_training()
	_levelup()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)


# ---------- 여의봉 늘리기 강화 ----------
func _sig() -> void:
	var f := _fight(Vector2i(1, 4), [["dummy", Vector2i(3, 4)]], {"stretch": "A"}, [], 9)
	var g: Fight.Unit = f.units[1]
	f.stretch(f.hero(), Vector2i.RIGHT)
	check("늘리기 1A 늘어나라!: 봉 끝 7칸째(8, 4)", [g.cell, g.hp], [Vector2i(8, 4), 7])

	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(5, 4)], ["dummy", Vector2i(3, 3)]], {"stretch": "B"}, [], 9)
	var area := f.skill_area(f.hero(), "stretch", Vector2i.RIGHT)
	f.stretch(f.hero(), Vector2i.RIGHT)
	check("천근봉은 일직선 4칸, 빈 땅에서는 기본 피해만", [area.size(), f.units[1].cell, f.units[1].hp, f.units[2].hp], [4, Vector2i(6, 4), 7, 9])

	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(3, 4)]], {"stretch": "B"}, [], 9, Board.new(14, 9, [Vector2i(5, 4)]))
	var preview := f.preview("stretch", Vector2i.RIGHT)
	f.stretch(f.hero(), Vector2i.RIGHT)
	check("천근봉 벽 충돌은 직접 2 + 충돌 3", [preview[1].hp, f.units[1].hp, f.units[1].cell], [4, 4, Vector2i(4, 4)])

	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(3, 4)], ["dummy", Vector2i(5, 4)]], {"stretch": "BA"}, [], 9)
	preview = f.preview("stretch", Vector2i.RIGHT)
	f.stretch(f.hero(), Vector2i.RIGHT)
	check("천근봉과 내장파열은 부딪힌 둘 다 충돌 3, 출혈 2", [preview[1].hp, preview[2].hp, f.units[1].hp, f.units[2].hp, f.units[1].bleed, f.units[2].bleed], [4, 6, 4, 6, 2, 2])

	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(3, 4)], ["dummy", Vector2i(4, 4)], ["dummy", Vector2i(5, 4)]], {"stretch": "BAA"}, [], 12)
	f.stretch(f.hero(), Vector2i.RIGHT)
	check("천근봉과 몰아붙이기는 연쇄 충돌마다 +2", [f.units[1].hp, f.units[2].hp, f.units[3].hp], [7, 6, 9])

	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(3, 4)], ["dummy", Vector2i(5, 4)]], {"stretch": "AA"}, [], 9)
	f.stretch(f.hero(), Vector2i.RIGHT)
	check("늘리기 2A 내장파열: 부딪힌 둘 다 출혈 +2", [f.units[1].bleed, f.units[2].bleed, f.units[1].cell], [2, 2, Vector2i(4, 4)])

	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(3, 4)]], {"stretch": "AB"}, [], 9)
	f.units[1].stun = 1
	f.stretch(f.hero(), Vector2i.RIGHT)
	check("늘리기 2B 정수리 깨기: 기절한 요괴 2+4", f.units[1].hp, 3)

	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(3, 4)], ["dummy", Vector2i(5, 4)], ["dummy", Vector2i(7, 4)]], {"stretch": "AAA"}, [], 9)
	f.stretch(f.hero(), Vector2i.RIGHT)
	check("몰아붙이기 연쇄 충돌", [f.units[1].cell.x, f.units[2].cell.x, f.units[3].cell.x, f.units[2].hp, f.units[2].bleed, f.units[3].stun, f.hero().cool], [6, 7, 8, 7, 2, 1, 3])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(3, 4)]], {"stretch": "AAB"}, [], 9)
	f.stretch(f.hero(), Vector2i.RIGHT)
	check("눌러 두기 빈 땅 기절", [f.units[1].stun, f.units[1].hp], [1, 7])


func _flurry() -> void:
	var h := Vector2i(5, 4)
	var t := Vector2i(6, 4)
	var f := _fight(h, [["dummy", t], ["dummy", h + Vector2i.ONE]], {"flurry": ""}, [], 12)
	check("난타 인접 직선만", f.skill_opts(f.hero(), "flurry"), [t])
	var pre := f.preview("flurry", t)
	check("난타 미리보기", [pre[1].hp, pre[1].cell.x, f.preview_hero.x, f.hero().cell, f.preview_path.has(Vector2i(9,4))], [9,9,8,h,true])
	f.use(f.hero(), "flurry", t)
	check("난타 따라붙기", [f.hero().cell.x, f.units[1].cell.x, f.units[1].hp, f.hero().cds.flurry], [8,9,9,3])
	f = _fight(h, [["dummy", t], ["dummy", t + Vector2i.DOWN]], {"flurry": "AA"}, [], 1)
	f.use(f.hero(), "flurry", t)
	check("본보기와 잔상, 사망 즉시 종료", [_ev(f).count("strike"), f.units[2].frail, f.unit_at(h).is_clone()], [1,2,true])
	f = _fight(h, [["dummy", t]], {"flurry": "AB"}, [], 12, Board.new(14,9,[t + Vector2i.RIGHT]))
	f.use(f.hero(), "flurry", t)
	check("벽에 세 번 충돌하면 혼절", [f.hero().cell, f.units[1].stun, f.units[1].hp], [h,2,6])
	f = _fight(h, [["dummy", t]], {"flurry": "ABA"}, [], 12)
	f.units[1].stun = 1
	f.use(f.hero(), "flurry", t)
	check("모진 매 매번 +1, 기존 기절은 유지", [f.units[1].hp, f.units[1].stun], [6,1])
	f = _fight(h, [["dummy", t], ["dummy", h + Vector2i.LEFT]], {"flurry": "BA"}, [], 12)
	f.use(f.hero(), "flurry", t)
	check("끌며 치기와 잔상", [f.hero().cell.x, f.units[1].cell.x, f.units[2].cell.x, f.unit_at(t).is_clone()], [2,3,1,true])
	f = _fight(h, [["dummy", t]], {"flurry": "BBB"}, [], 12)
	f.use(f.hero(), "flurry", t)
	check("두 번 당긴 뒤 5칸째까지 민다", [f.hero().cell.x, f.units[1].cell.x, f.units[1].stun], [3,8,1])
	f = _fight(h, [["dummy", t]], {"flurry": "B"}, [], 12, Board.new(14,9,[h + Vector2i.LEFT]))
	f.use(f.hero(), "flurry", t)
	check("물러날 수 없으면 오공과 충돌", [f.hero().hp, f.units[1].hp, f.hero().cell], [30,6,h])
	f = _fight(h, [["dummy", t]], {"flurry": ""}, [], 12)
	var clone := f.spawn_clone(f.hero(), t + Vector2i.RIGHT, true, true)
	var hp := clone.hp
	f.use(f.hero(), "flurry", t)
	check("분신이 길을 막아도 분신은 무사", [f.units[1].hp, clone.hp, clone.stun], [6,hp,0])
	var board := Board.new()
	board.deep[t + Vector2i.RIGHT] = true
	f = _fight(h, [["dummy", t]], {"flurry": "AB"}, [], 12, board)
	f.use(f.hero(), "flurry", t)
	check("깊은 물에서 연타 정지", [f.units[1].hp, f.units[1].stun, _ev(f).count("strike")], [11,0,1])


# ---------- 액티브 ----------
func _actives() -> void:
	# 휘두르기: 둘레 8칸 2 피해, 특성으로 바깥(대각선도) 1칸
	var f := _fight(Vector2i(5, 4), [["dummy", Vector2i(6, 4)], ["dummy", Vector2i(4, 5)]], {"swing": ""}, [], 9)
	check("휘두르기: 쓸 수 있다", f.skill_ready(f.hero(), "swing"), true)
	check("휘두르기: 2 피해, 특성으로 바깥 1칸(대각선 요괴는 대각선으로)", [f.use(f.hero(), "swing", Vector2i(5, 4)), f.units[1].hp, f.units[1].cell, f.units[2].cell, f.hero().cds.swing, f.hero().acted], [true, 7, Vector2i(7, 4), Vector2i(3, 6), 3, true])
	f = _fight(Vector2i(5, 4), [["dummy", Vector2i(6, 4)]], {"swing": "A"}, [], 9)
	f.use(f.hero(), "swing", Vector2i(5, 4))
	check("휘두르기 1A 날려 버리기: 2칸", f.units[1].cell, Vector2i(8, 4))
	var center := Vector2i(5, 4)
	f = _fight(center, [["dummy", Vector2i(6, 4)]], {"swing": "BAB"}, [], 9)
	check("휘두르기 자신만", f.skill_opts(f.hero(), "swing"), [center])
	f.use(f.hero(), "swing", center)
	check("눌러 치기 · 골병 · 한 바퀴 더", [f.units[1].cell.x, f.units[1].hp, f.units[1].frail, f.hero().cds.swing], [6,4,2,3])
	f = _fight(center, [["dummy", Vector2i(6, 4)], ["dummy", Vector2i(7, 4)]], {"swing": "ABA"}, [], 9)
	f.units[1].weak = 2
	f.units[2].weak = 2
	f.units[2].stun = 1
	f.use(f.hero(), "swing", center)
	check("큰 원 바깥부터 · 깨진 균형 한 번씩", [f.units[1].cell.x, f.units[2].cell.x, f.units[1].hp, f.units[2].hp], [8,9,5,5])

	# 분신술
	f = _fight(Vector2i(5, 4), [["grunt", Vector2i(9, 4)]], {"hair": ""})
	check("분신술: 둘을 세운다", f.use(f.hero(), "hair", [Vector2i(6, 4), Vector2i(5, 5)]), true)
	var cl: Array = f.allies().filter(func(u): return u.is_clone())
	check("분신술: 체력 5(30/6) · 이번 차례엔 못 움직임 · 2턴", [cl.size(), cl[0].hp, cl[0].acted, cl[0].life], [2, 5, true, 2])
	f.end_player_turn()
	check("분신술: 요괴는 분신을 먼저 친다", cl[0].hp < 5 or cl[1].hp < 5, true)
	check("분신술: 다음 아군 차례에 움직일 수 있다(이동 2)", [cl[0].acted if cl[0].alive() else false, f.reach(cl[0]).values().max() if cl[0].alive() else 2], [false, 2])
	f.wait(f.hero())
	for k in cl:
		if k.alive():
			f.wait(k)
	f.end_player_turn()
	check("분신술: 두 번째 아군 차례가 오기 전에 사라진다", cl.filter(func(k): return k.alive()).size(), 0)
	f = _fight(Vector2i(5, 4), [["grunt", Vector2i(9, 4)]], {"hair": "AAA"})
	check("분신술 2A·3A: 2-1+1 = 둘, 1A 3턴", [f.hair_need(f.hero()), f.use(f.hero(), "hair", [Vector2i(6, 4)]), f.allies()[1].life], [2, true, 3])
	var k1: Fight.Unit = f.allies()[1]
	f.end_player_turn()
	f.wait(f.hero())
	var g: Fight.Unit = f.units[1]
	if f.man(k1.cell, g.cell) != 1:
		g.cell = k1.cell + Vector2i.RIGHT
	check("분신술 2A 찌르기: 피해 없이 1칸, 부딪히면 충돌은 그대로", [f.poke(k1, g), g.cell, g.hp], [true, k1.cell + Vector2i.RIGHT * 2, 3])

	# 장대 내려꽂기
	f = _fight(Vector2i(2, 4), [["dummy", Vector2i(6, 4)], ["dummy", Vector2i(7, 4)], ["dummy", Vector2i(3, 4)]], {"slam": ""}, [], 9)
	check("장대: 앞줄에 요괴가 있는 칸만", [f.skill_opts(f.hero(), "slam").has(Vector2i(4, 4)), f.skill_opts(f.hero(), "slam").has(Vector2i(2, 2))], [true, false])
	f.use(f.hero(), "slam", Vector2i(4, 4))
	check("장대: (4,4)로 넘어 내려 앞 4칸 2 피해 + 기절, 밀지 않는다(넘은 요괴는 그대로)", [f.hero().cell, f.units[1].hp, f.units[1].stun, f.units[1].cell, f.units[2].stun, f.units[3].hp], [Vector2i(4, 4), 7, 1, Vector2i(6, 4), 1, 9])
	f = _fight(Vector2i(2, 4), [["dummy", Vector2i(6, 4)], ["dummy", Vector2i(3, 4)], ["dummy", Vector2i(4, 5)]], {"slam": "BAB"}, [], 9)
	f.use(f.hero(), "slam", Vector2i(4, 4))
	check("장대 1B 넓은 장대 · 2A 넘으며 걷어차기(넘은 요괴는 등 뒤에서 맞아 2+1) · 3B 혼절", [f.units[1].stun, f.units[2].stun, f.units[2].hp, f.units[3].hp], [2, 2, 6, 9])
	f = _fight(Vector2i(2, 4), [["dummy", Vector2i(6, 4)], ["dummy", Vector2i(4, 5)]], {"slam": "ABA"}, [], 9)
	f.use(f.hero(), "slam", Vector2i(4, 4))
	check("장대 2B 착지 충격(둘레 1칸 밀기) · 3A 불타는 장대(앞줄 불바닥)", [f.units[2].cell, f.fire.has(Vector2i(5, 4)), f.fire.has(Vector2i(10, 4)), f.fire.has(Vector2i(4, 4))], [Vector2i(4, 6), true, true, false])

	# 발구르기
	f = _fight(Vector2i(5, 4), [["dummy", Vector2i(6, 4)], ["dummy", Vector2i(4, 3)]], {"stomp": ""}, [], 9)
	f.use(f.hero(), "stomp", Vector2i(5, 4))
	check("발구르기: 둘레 모두 기절, 피해·밀기 없음", [f.units[1].stun, f.units[2].stun, f.units[1].hp, f.units[1].cell, f.hero().cds.stomp], [1, 1, 9, Vector2i(6, 4), 4])
	f = _fight(Vector2i(5, 4), [["dummy", Vector2i(6, 4)]], {"stomp": "A"}, [], 9)
	f.use(f.hero(), "stomp", Vector2i(5, 4))
	check("발구르기 1A 묵직한 발: 2 피해, 특성으로도 안 민다", [f.units[1].hp, f.units[1].cell], [7, Vector2i(6, 4)])
	f = _fight(Vector2i(5, 4), [["dummy", Vector2i(6, 4)]], {"stomp": "BB"}, [], 9)
	f.use(f.hero(), "stomp", Vector2i(3, 4))
	check("발구르기 1B 밀쳐내기 · 2B 찍고 뛰기", [f.units[1].cell, f.units[1].stun, f.hero().cell], [Vector2i(7, 4), 1, Vector2i(3, 4)])

	# 여의봉 넘기기
	f = _fight(Vector2i(5, 4), [["dummy", Vector2i(4, 4)]], {"vault": ""}, [], 9)
	check("넘기기: 반대편 4칸이 후보", [f.skill_opts(f.hero(), "vault").has(Vector2i(9, 4)), f.skill_opts(f.hero(), "vault").has(Vector2i(10, 4))], [true, false])
	f.use(f.hero(), "vault", Vector2i(8, 4))
	check("넘기기: 2 피해, (8,4)까지, 빈 칸이라도 패대기(충돌 1 + 기절)", [f.units[1].cell, f.units[1].hp, f.units[1].stun], [Vector2i(8, 4), 6, 1])
	for upgrade in ["", "A", "B"]:
		for distance in [1, 3]:
			var wall := Vector2i(5 + distance, 4)
			f = _fight(Vector2i(5, 4), [["dummy", Vector2i(4, 4)]], {"vault": upgrade}, [], 9, Board.new(14, 9, [wall]))
			var targets := f.skill_opts(f.hero(), "vault")
			check("넘기기 %s: 첫 벽까지 선택" % upgrade, [targets.size(), targets.back()], [distance, wall])
			check("넘기기: 벽 너머 사용 거부", f.use(f.hero(), "vault", wall + Vector2i.RIGHT), false)
			check("넘기기: 벽 선택 시 충돌", [f.use(f.hero(), "vault", wall), f.units[1].stun, f.units[1].hp], [true, 1, 6])
	f = _fight(Vector2i(5, 4), [["dummy", Vector2i(4, 4)], ["dummy", Vector2i(7, 4)], ["dummy", Vector2i(6, 5)]], {"vault": "BAB"}, [], 9)
	f.units[1].frail = 2
	f.use(f.hero(), "vault", Vector2i(9, 4))
	check("땅울림 중복 없음 · 실제 착지 거리 · 혼절", [f.units[1].cell.x, f.units[1].hp, f.units[2].hp, f.units[2].stun, f.units[3].hp], [6,4,8,2,8])
	check("땅울림만 맞으면 일반 기절", f.units[3].stun, 1)
	f = _fight(Vector2i(5,4), [["dummy", Vector2i(4,4)], ["dummy", Vector2i(6,4)], ["dummy", Vector2i(8,4)]], {"vault":"AB"}, [], 9)
	f.use(f.hero(), "vault", Vector2i(9,4))
	check("구슬치기 연쇄와 마지막 패대기 · 출혈은 처음만", [f.units[1].bleed, f.units[2].cell.x, f.units[2].bleed, f.units[3].cell.x, f.units[3].hp], [2,7,0,9,7])
	f = _fight(Vector2i(5,4), [["dummy", Vector2i(4,4)], ["dummy", Vector2i(13,6)]], {"vault":"BBA"}, [], 9)
	f.units[1].stun = 1
	f.use(f.hero(), "vault", Vector2i(11,4))
	check("멀리 던지기 · 바닥에 갈기 · 한곳에 모아", [f.units[1].hp, f.units[1].bleed, f.units[2].cell], [4,3,Vector2i(12,5)])

	# 근두운 박치기
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(5, 4)]], {"ram": ""}, [], 9)
	f.use(f.hero(), "ram", Vector2i.RIGHT)
	check("근두운 박치기: (4,4)까지 날아 2 피해, 2칸", [f.hero().cell, f.units[1].hp, f.units[1].cell], [Vector2i(4, 4), 7, Vector2i(7, 4)])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(5, 4)]], {"ram": "AB"}, [], 9)
	f.use(f.hero(), "ram", Vector2i.RIGHT)
	check("근두운 1A 몰아붙이기(6-3=3칸, 뒤따라간다) · 2B 가속(+3)", [f.units[1].cell, f.hero().cell, f.units[1].hp], [Vector2i(8, 4), Vector2i(7, 4), 4])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(2, 4)]], {"ram": "BAB"}, [], 9, Board.new(14, 9, [Vector2i(5, 4)]))
	f.use(f.hero(), "ram", Vector2i.RIGHT)
	check("근두운 2A 들이받아 기절(안 부딪혀도) · 3B 충돌 강화", [f.units[1].stun, f.units[1].cell, f.units[1].hp], [1, Vector2i(4, 4), 5])

	# 이리오너라(개편안 2)
	f = _fight(Vector2i(1, 4), [["grunt", Vector2i(2, 4)], ["dummy", Vector2i(4, 4)], ["grunt", Vector2i(1, 6)]], {"pull": ""}, [], 9)
	var po := f.skill_opts(f.hero(), "pull")
	check("이리오너라: 2~5칸, 붙은 요괴 너머도 건다(붙은 요괴 자신은 못 고른다)", [po.has(Vector2i(4, 4)), po.has(Vector2i(2, 4)), po.has(Vector2i(1, 6))], [true, false, true])
	f.use(f.hero(), "pull", Vector2i(4, 4))
	check("이리오너라: 사이의 요괴 앞에서 멎어 둘이 부딪힌다(박치기 없음)", [f.units[2].cell, f.units[2].hp, f.units[1].hp, f.units[2].stun, f.units[1].stun], [Vector2i(3, 4), 8, 8, 1, 1])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(5, 4)]], {"pull": ""}, [], 9)
	f.use(f.hero(), "pull", Vector2i(5, 4))
	check("이리오너라: 코앞까지 끌어와 박치기 2 + 기절(특성으로 안 민다)", [f.units[1].cell, f.units[1].hp, f.units[1].stun, f.units[1].face, f.hero().acted], [Vector2i(2, 4), 7, 1, Vector2i.LEFT, true])
	f = _fight(Vector2i(1, 4), [["grunt", Vector2i(3, 4)], ["dummy", Vector2i(5, 4)]], {"pull": "A"}, [], 9)
	f.use(f.hero(), "pull", Vector2i(5, 4))
	check("1A 몰아오기: 부딪혀도 함께 코앞까지, 앞놈은 충돌 + 박치기", [f.units[1].cell, f.units[1].hp, f.units[2].cell, f.units[2].hp, f.units[2].face], [Vector2i(2, 4), 6, Vector2i(3, 4), 8, Vector2i.LEFT])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(5, 4)]], {"pull": "AAA"}, [], 9)
	f.use(f.hero(), "pull", Vector2i(5, 4))
	var scare := f.allies().filter(func(x): return x.is_clone())
	check("3A 허수아비: 끌려 나간 칸에 털 분신(이번 차례는 못 움직인다)", [scare.size(), scare[0].cell if scare.size() > 0 else null, scare[0].acted if scare.size() > 0 else null, scare[0].life if scare.size() > 0 else null], [1, Vector2i(5, 4), true, 2])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(5, 4)]], {"pull": "B"}, [], 9)
	f.use(f.hero(), "pull", Vector2i(5, 4))
	var r: Fight.Unit = f.units[1]
	check("1B 넋 빼기: 박치기 피해가 다 들어간 뒤 취약 2", [r.hp, r.frail], [7, 2])
	check("취약: 받는 피해 25% 증가, 올림(1→2 · 2→3 · 4→5 · 6→8)", [Fight.frail_dmg(1), Fight.frail_dmg(2), Fight.frail_dmg(4), Fight.frail_dmg(6)], [2, 3, 5, 8])
	f._hit(r, 2, false, true)
	var hp_crash := r.hp
	r.hp = 9
	r.bleed = 2
	r.burn = 1
	f._dot_tick(r)
	check("취약: 충돌도 커지고, 화상·출혈은 합쳐서 한 번(1+2=3 → 4)", [hp_crash, r.hp], [4, 5])
	f.end_player_turn()
	check("취약: 기절해 쉰 자기 차례에도 1 준다", [r.frail, r.stun], [1, 0])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(5, 4)]], {"pull": "AB"}, [], 9)
	f.units[1].stun = 1
	f.use(f.hero(), "pull", Vector2i(5, 4))
	check("2B 박살 내기: 이미 기절해 있던 요괴 박치기 +3", f.units[1].hp, 4)
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(5, 4)]], {"pull": "AB"}, [], 9)
	f.use(f.hero(), "pull", Vector2i(5, 4))
	check("2B 박살 내기: 이 박치기로 처음 기절하면 그대로", f.units[1].hp, 7)
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(5, 4)]], {"pull": "AA"}, [], 9)
	f.hero().hp = 20
	f.use(f.hero(), "pull", Vector2i(5, 4))
	var hp_drain := f.hero().hp
	f = _fight(Vector2i(1, 4), [["grunt", Vector2i(3, 4)], ["dummy", Vector2i(5, 4)]], {"pull": "BA"}, [], 9)
	f.hero().hp = 20
	f.use(f.hero(), "pull", Vector2i(5, 4))
	check("2A 빼앗은 기운: 박치기를 맞히면 체력을 기술(1)만큼, 막혀서 박치기가 없으면 그대로", [hp_drain, f.hero().hp], [21, 20])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(5, 4)]], {"pull": "AA"}, [], 9)
	f.hero().hp = 20
	f.hero().tech = 3
	f.use(f.hero(), "pull", Vector2i(5, 4))
	check("2A 빼앗은 기운: 기술 3이면 체력 3", f.hero().hp, 23)
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(5, 4)]], {"pull": "BAB"}, [], 9)
	f.use(f.hero(), "pull", Vector2i(5, 4))
	var quick := [f.hero().acted, f.cd_left(f.hero(), "pull") > 0]
	var poked := f.poke(f.hero(), f.units[1])
	check("3B 단숨에: 쓰고 나서도 행동이 남는다 → 찌르기(취약이라 2 → 3)", [quick, poked, f.units[1].hp, f.hero().acted], [[false, true], true, 4, true])

func _actives2() -> void:
	# 여의봉 던지기
	var f := _fight(Vector2i(1, 4), [["dummy", Vector2i(4, 4)], ["dummy", Vector2i(2, 5)]], {"throw": ""}, [], 9)
	check("던지기: 2~7칸 처음 보이는 요괴만", [f.skill_opts(f.hero(), "throw").has(Vector2i(4, 4)), f.skill_opts(f.hero(), "throw").size()], [true, 1])
	f.use(f.hero(), "throw", Vector2i(4, 4))
	check("던지기: 기절만(피해·밀기 없음)", [f.units[1].stun, f.units[1].hp, f.units[1].cell], [1, 9, Vector2i(4, 4)])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(4, 4)]], {"throw": "BA"}, [], 9)
	f.use(f.hero(), "throw", Vector2i(4, 4))
	check("던지기 1B 꽂히는 봉 + 2A 튕겨 내기: 뒤에 꽂힌 봉에 부딪힌다", [f.posts.has(Vector2i(5, 4)), f.units[1].cell, f.units[1].hp, f.stand_ok(Vector2i(5, 4))], [true, Vector2i(4, 4), 8, false])
	f.wait(f.hero())
	f.end_player_turn()
	f.wait(f.hero())
	f.end_player_turn()
	check("꽂힌 봉: 두 라운드 뒤 사라진다", f.posts.has(Vector2i(5, 4)), false)
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(5, 4)]], {"throw": "AB"}, [], 9)
	f.use(f.hero(), "throw", Vector2i(5, 4))
	check("던지기 1A 묵직한 봉 2 피해 · 2B 봉 따라가기", [f.units[1].hp, f.hero().cell], [7, Vector2i(4, 4)])

	_swap()

	# 바위 둔갑
	f = _fight(Vector2i(5, 4), [["grunt", Vector2i(6, 4)]], {"rock": "A"})
	f.use(f.hero(), "rock", Vector2i(5, 4))
	check("바위 둔갑: 바위가 된다", f.hero().rock, true)
	f.end_player_turn()
	check("바위 둔갑: 맞아도 피해 없음, 친 요괴는 튕겨 나가고(1칸) 1A 2 피해 · 다음 턴에 풀린다", [f.hero().hp, f.units[1].cell, f.units[1].hp, f.hero().rock], [30, Vector2i(7, 4), 1, false])

	# 여의봉 바늘
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(3, 4)], ["dummy", Vector2i(5, 4)]], {"needle": ""}, [], 9)
	f.use(f.hero(), "needle", Vector2i.RIGHT)
	check("바늘: 줄 위 요괴 모두 출혈 +2, 피해·밀기 없음", [f.units[1].bleed, f.units[2].bleed, f.units[1].hp, f.units[1].cell], [2, 2, 9, Vector2i(3, 4)])
	f.end_player_turn()
	check("출혈: 자기 차례에 2 피해, 1 준다", [f.units[1].hp, f.units[1].bleed], [7, 1])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(3, 4)], ["dummy", Vector2i(5, 4)]], {"needle": "AAB"}, [], 9)
	f.units[1].bleed = 3
	f.use(f.hero(), "needle", Vector2i.RIGHT)
	check("바늘 1A 꿰어 당기기(앞 요괴에 부딪힘) · 2A 터뜨리기(쌓인 3 바로) · 3B 꿰미(+2)", [f.units[2].cell, f.units[1].hp, f.units[1].bleed, f.units[2].bleed, f.units[2].stun], [Vector2i(4, 4), 5, 7, 4, 1])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(3, 4)]], {"needle": "BBA"}, [], 9)
	f.units[1].stun = 1
	f.use(f.hero(), "needle", Vector2i.RIGHT)
	check("바늘 1B 깊이 찌르기 3 · 2B 찢어진 상처 2 · 3A 급소(기절 두 배)", [f.units[1].bleed, f.units[1].torn], [6, 2])

	# 벼락 부르기
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(6, 4)], ["dummy", Vector2i(6, 5)]], {"cloud": ""}, [], 9)
	f.use(f.hero(), "cloud", Vector2i(6, 4))
	check("벼락: 먹구름만 뜨고 아직 아무 일 없다", [f.clouds.size(), f.units[1].hp], [1, 9])
	f._storm()
	check("벼락: 중심 4 · 주변 2 피해와 감전 · 마른 칸 불바닥", [f.units[1].hp, f.units[2].hp, f.units[1].stun, f.units[2].stun, f.clouds.size(), f.fire.size()], [5, 7, 1, 1, 0, 9])
	f = _fight(Vector2i(4, 4), [["dummy", Vector2i(6, 5)], ["dummy", Vector2i(7, 6)]], {"cloud":"A"}, [], 9)
	var bait := f.spawn_clone(f.hero(), Vector2i(5, 4))
	f.use(f.hero(), "cloud", bait.cell)
	f._storm()
	check("먹구름 키우기: 대각선 피해 · 바깥은 감전만 · 오공과 분신 보호", [f.units[1].hp, f.units[2].hp, f.units[2].stun, f.fire.size(), f.hero().hp, bait.hp], [7, 9, 1, 9, 30, 5])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(9, 4)]], {"cloud": "AAB"}, [], 9)
	f.use(f.hero(), "cloud", Vector2i(5, 4))
	f.end_player_turn()
	check("벼락 3B 머무는 구름: 요괴 차례 끝에 떨어지고 한 번 더 남는다(3×3 불바닥)", [f.clouds.size(), f.fire.size()], [1, 9])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(4, 4)], ["dummy", Vector2i(4, 5)]], {"cloud": "BB"}, [], 9)
	var bolt_preview := f.preview("cloud", Vector2i(4, 4))
	f.use(f.hero(), "cloud", Vector2i(4, 4))
	check("날벼락 미리보기와 실제 피해 · 중심만 감전 및 뇌진탕", [bolt_preview[2].hp, f.units[1].hp, f.units[2].hp, f.units[1].stun, f.units[2].stun, f.units[1].burn, f.units[2].burn, f.units[1].frail, f.units[2].frail], [7, 5, 7, 1, 0, 1, 1, 2, 0])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(6, 4)]], {"cloud":"BAB"}, [], 9)
	f.use(f.hero(), "cloud", Vector2i(4, 4))
	check("휘몰아치는 구름: 빈 중심 옆으로 당긴 뒤 2 피해", [f.units[1].cell, f.units[1].hp], [Vector2i(5, 4), 7])
	f._storm()
	check("머무는 구름: 두 번째 낙뢰에도 둘레 2 피해", [f.units[1].hp, f.clouds.size()], [5, 0])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(5, 4)], ["dummy", Vector2i(8, 5)]], {"cloud":"AAA"}, [], 9)
	f.use(f.hero(), "cloud", Vector2i(5, 4))
	f.units[1].cell = Vector2i(7, 4)
	f._storm()
	check("천벌: 이동한 중심 기준으로 6과 둘레 2 피해", [f.units[1].hp, f.units[2].hp], [3, 7])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(4, 4)], ["dummy", Vector2i(5, 4)]], {"cloud":"BBA"}, [], 9)
	f.units[1].wet = 1
	f.units[2].wet = 1
	f.use(f.hero(), "cloud", Vector2i(4, 4))
	check("천벌 즉시 6 · 젖은 적은 감전 전파 후 마르고 뇌진탕 적용", [f.units[1].hp, f.units[1].wet, f.units[1].burn, f.units[2].frail, f.units[2].burn], [3, 0, 0, 2, 0])
	f = _fight(Vector2i(1, 4), [["dummy", Vector2i(6, 4)]], {"cloud":"AB"}, [], 9)
	f.use(f.hero(), "cloud", Vector2i(4, 4))
	f._storm()
	check("뇌진탕: 바깥 고리에는 피해와 화상 없이 취약", [f.units[1].hp, f.units[1].burn, f.units[1].frail], [9, 0, 2])
	var lake := Board.new()
	for x in range(3, 8):
		lake.water[Vector2i(x, 4)] = true
	f = _fight(Vector2i(3, 4), [["dummy", Vector2i(4, 4)], ["dummy", Vector2i(7, 4)]], {"cloud":"BB"}, [], 9, lake)
	f.use(f.hero(), "cloud", Vector2i(4, 4))
	check("뇌진탕: 물을 타고 감전된 요괴만 취약, 아군은 감전만", [f.hero().stun, f.hero().frail, f.units[1].burn, f.units[2].stun, f.units[2].frail], [1, 0, 0, 1, 2])


# ---------- 패시브 ----------
func _passives() -> void:
	var pair := _fight(Vector2i(5,4), [["dummy", Vector2i(6,4)], ["dummy", Vector2i(7,4)]], {}, ["tangle"], 12)
	pair.units[1].atk = 5
	pair.poke(pair.hero(), pair.units[1])
	check("뒤엉키기 두 적 약화, 공격력 내림", [pair.units[1].weak, pair.units[2].weak, pair.est_dmg(pair.units[1], pair.hero(), Vector2i(6,4))], [2,2,3])
	pair._debuff_tick(pair.units[1])
	pair._debuff_tick(pair.units[1])
	check("약화 해제", pair.est_dmg(pair.units[1], pair.hero(), Vector2i(6,4)), 5)
	pair = _fight(Vector2i(5,4), [["dummy", Vector2i(4,4)]], {"vault":""}, ["tangle"], 12)
	pair.use(pair.hero(), "vault", Vector2i(7,4))
	check("빈 땅 패대기는 뒤엉키지 않음", pair.units[1].weak, 0)
	var f := _fight(Vector2i(2, 4), [["dummy", Vector2i(3, 4)]], {}, ["hardpoke"], 9)
	f.poke(f.hero(), f.units[1])
	check("힘껏 찌르기: 2칸", f.units[1].cell, Vector2i(5, 4))
	f = _fight(Vector2i(2, 4), [["dummy", Vector2i(3, 4)], ["dummy", Vector2i(4, 5)]], {}, ["aimpoke"], 9)
	f.poke(f.hero(), f.units[1])
	check("노려 찌르기: 대각선 뒤 요괴 쪽으로 밀어 부딪힌다", [f.units[1].cell, f.units[1].stun, f.units[2].stun], [Vector2i(3, 4), 1, 1])
	f = _fight(Vector2i(5, 4), [["dummy", Vector2i(6, 4)], ["dummy", Vector2i(4, 4)]], {"swing": ""}, ["momentum"], 9)
	f.hero().hp = 20
	f.use(f.hero(), "swing", Vector2i(5, 4))
	check("기세: 기술 1에 둘 맞히면 체력 기술+1 = 2", f.hero().hp, 22)
	f = _fight(Vector2i(5, 4), [["dummy", Vector2i(6, 4)], ["dummy", Vector2i(4, 4)]], {"swing": ""}, ["momentum"], 9)
	f.hero().hp = 20
	f.hero().tech = 2
	f.use(f.hero(), "swing", Vector2i(5, 4))
	check("기세: 기술 2에 둘 맞히면 체력 기술+1 = 3", f.hero().hp, 23)
	f = _fight(Vector2i(2, 4), [["dummy", Vector2i(3, 4)], ["dummy", Vector2i(7, 4)]], {}, ["slump"], 9)
	f.units[1].stun = 1
	f.poke(f.hero(), f.units[1])
	check("나가떨어지기: 기절해 있던 요괴는 4칸 안 처음 닿는 것까지 날아가 부딪힌다", [f.units[1].cell, f.units[2].stun], [Vector2i(6, 4), 1])
	f = _fight(Vector2i(5, 4), [["grunt", Vector2i(6, 4)]], {}, ["iron"])
	f.wait(f.hero())
	f.end_player_turn()
	check("동두철액: 붙어 친 요괴를 1칸 튕겨 낸다", f.units[1].cell, Vector2i(7, 4))
	f = _fight(Vector2i(5, 4), [["dummy", Vector2i(6, 4)], ["dummy", Vector2i(4, 4)], ["dummy", Vector2i(5, 5)]], {"swing": ""}, ["rush"], 9)
	f.use(f.hero(), "swing", Vector2i(5, 4))
	check("파죽지세: 셋을 맞혀도 처치 없이는 추가 행동이나 쿨타임 감소 없음", [f.hero().acted, f.hero().cds.swing], [true, Skills.DEFS.swing.cd])
	f = _fight(Vector2i(5, 4), [["dummy", Vector2i(6, 4)], ["dummy", Vector2i(4, 4)], ["dummy", Vector2i(8, 4)]], {"swing": ""}, ["rush", "hitrun"], 1)
	f.hero().cool = 2
	f.use(f.hero(), "swing", Vector2i(5, 4))
	check("파죽지세: 둘을 처치해도 쓴 기술만 -1, 치고 빠지기 동시 발동", [f.foes().size(), f.hero().cds.swing, f.hero().cool, f.hero().extra], [1, Skills.DEFS.swing.cd - 1, 2, 2])
	f = _fight(Vector2i(2, 4), [["dummy", Vector2i(3, 4)]], {}, ["rush"], 1)
	f.stretch(f.hero(), Vector2i.RIGHT)
	check("파죽지세: 고유 기술로 마지막 적 처치", f.hero().cool, f.stretch_cd(f.hero()) - 1)
	f = _fight(Vector2i(2, 4), [["dummy", Vector2i(3, 4)]], {}, ["rush"], 1)
	f.hero().cool = 2
	f.poke(f.hero(), f.units[1])
	check("파죽지세: 기본 공격은 제외", f.hero().cool, 2)
	f = _fight(Vector2i(2, 4), [["dummy", Vector2i(3, 4)]], {}, ["wound"], 9)
	f.units[1].bleed = 1
	f.poke(f.hero(), f.units[1])
	check("상처를 노린다: 출혈 중이면 +1", f.units[1].hp, 6)
	f = _fight(Vector2i(2, 4), [["dummy", Vector2i(3, 4)]], {}, [], 9)
	f._set_fire(Vector2i(2, 5))
	f.move_to(f.hero(), Vector2i(2, 5))
	check("불바닥 한 칸을 밟으면 화상 +1", f.hero().burn, 1)
	f = _fight(Vector2i(2, 4), [["dummy", Vector2i(3, 4)]], {}, ["furnace"], 9)
	f.fire[Vector2i(2, 5)] = {"t": 3}
	f.fire[Vector2i(3, 4)] = {"t": 3}
	f.move_to(f.hero(), Vector2i(2, 5))
	var b0 := f.hero().burn
	f.move_to(f.hero(), Vector2i(2, 4))
	f.poke(f.hero(), f.units[1])
	check("팔괘로 단련: 불바닥을 걸어도 화상 없음, 불바닥 위 요괴를 밀면 화상 +2", [b0, f.units[1].burn], [0, 2])
	f = _fight(Vector2i(2, 4), [["grunt", Vector2i(3, 4)], ["grunt", Vector2i(9, 4)]], {}, ["hitrun"])
	f.units[1].hp = 1
	f.poke(f.hero(), f.units[1])
	check("치고 빠지기: 쓰러뜨리면 2칸 더 걷는다(행동은 못 함)", [f.hero().acted, f.hero().extra, f.can_act(f.hero()), f.reach(f.hero()).has(Vector2i(4, 4)), f.reach(f.hero()).has(Vector2i(5, 4))], [false, 2, false, true, false])
	f = _fight(Vector2i(2, 4), [["grunt", Vector2i(3, 4)], ["dummy", Vector2i(6, 4)]], {}, ["launch"])
	f.units[1].hp = 2
	f.poke(f.hero(), f.units[1])
	check("날려 보내기: 민 요괴가 쓰러지면 날아가 처음 닿은 요괴와 부딪힌다", [f.units[1].alive(), f.units[2].stun, f.units[2].hp], [false, 1, 4])
	f = Fight.new(Board.new(), 3)
	var h := Fight.make_hero(30, 30, Vector2i(6, 4))
	h.pas = ["onehair"]
	f.setup(h, ["grunt", "grunt"], Vector2i(14, 9))
	check("털 한 가닥: 시작하면 분신 하나(첫 턴부터 움직인다)", [f.allies().size(), f.allies()[1].acted, f.man(f.allies()[1].cell, h.cell)], [2, false, 1])


# ---------- 깨달음과 재료(기술창) ----------
## 모든 극의 조합에서 겨누기와 실제 사용의 위치·피해가 같은지 비교한다.
func _staff_preview() -> void:
	var h := Vector2i(5,4)
	var targets := {"pull": Vector2i(9,4), "vault": Vector2i(9,4), "swing": h, "flurry": Vector2i(6,4), "stretch": Vector2i.RIGHT}
	var foes := [["dummy", Vector2i(4,4)], ["dummy", Vector2i(6,4)], ["dummy", Vector2i(9,4)], ["dummy", Vector2i(7,5)]]
	for id in targets:
		for path in ["AAA", "AAB", "ABA", "ABB", "BAA", "BAB", "BBA", "BBB"]:
			var f := _fight(h, foes, {id: path}, ["tangle"], 20)
			var pre := f.preview(id, targets[id])
			var same := not pre.is_empty() and f.use(f.hero(), id, targets[id])
			for e in f.foes():
				var dest := Vector2i(foes[e.id - 1][1])
				var p: Dictionary = pre.get(e.id, {"hp":20, "cell":dest})
				same = same and e.hp == p.hp and e.cell == p.cell
			check(id + " " + path + " 미리보기", [same, f.hero().cell], [true, f.preview_hero])


func _staff_training() -> void:
	var room := RoomDesign.new()
	for branch in ["A", "B"]:
		room._start_party()
		var m: Dictionary = room.party[0]
		check("시작과 재시작은 고유기만", [m.sk, m.acts, m.on, m.pas, m.wis, room.mats], [{"stretch": ""}, [], [], [], 0, {}])
		m.wis = 19
		room.mats = {"iron":34, "seal":1, "feather":1, "leaf":1, "fang":1}
		for id in ["pull", "vault", "swing", "flurry", "stretch"]:
			if id != "stretch":
				check(id + " 습득", Skills.train(m, room.mats, {"t":"new", "id":id}), true)
			for stage in range(1, 4):
				var ok := Skills.train(m, room.mats, {"t":"up", "id":id}, branch)
				check(id + " " + branch + str(stage), [ok, Skills.level(m, id)], [true, stage])
		check("다섯 기술 극의까지 모두 사용", [m.wis, room.mats], [0, {"iron":0, "seal":0, "feather":0, "leaf":0, "fang":0}])
	room.free()


func _levelup() -> void:
	_staff_training()
	_staff_preview()
	var m := RoomDesign.new_member("wukong")
	check("처음 배운 것: 고유 기술만 · 켠 액티브 없음 · 시작 깨달음 0(재료는 없다)", [m.sk, m.acts, m.on, m.pas, m.wis], [{"stretch": ""}, [], [], [], 0])
	check("조합표: 액티브 열둘(주재료 셋 × 부재료 넷) · 패시브 열둘, 모든 기술 습득 가능",
		[Skills.grid_list().size(), Skills.PAS_COST.size(),
		Skills.grid_list().filter(func(r): return Skills.DEFS.has(r[0])).size(), Skills.PAS_COST.filter(func(p): return Skills.PASSIVES.has(p[0])).size()],
		[12, 12, 12, 12])
	var mats := {}
	var pull := {"t": "new", "id": "pull"}
	var stock := {"iron": 1, "pill": 1, "seal": 1}
	check("재료만 갖추고 깨달음이 없으면 안내하지 않는다", Skills.newly_available(m, stock, {"iron": 1}), [])
	var trained := RoomDesign.new_member("wukong")
	trained.wis = 1
	check("현철로 새로 열린 습득과 연마만 표시",
		Skills.newly_available(trained, stock, {"iron": 1}).map(func(o): return o.id), ["pull", "return", "rush", "stretch"])
	trained.pas = ["return"]
	check("첫 깨달음은 이미 재료를 갖춘 기술도 표시하고 익힌 패시브는 제외",
		Skills.newly_available(trained, stock, {}, 1).map(func(o): return o.id), ["pull", "flame", "rush", "stretch"])
	check("처음부터 가능했던 기술은 중복 안내하지 않고 두 번째 현철로 동두철액만 표시",
		Skills.newly_available(trained, {"iron": 2, "seal": 1}, {"iron": 1}), [{"t":"pas", "id":"iron"}])
	trained.sk.stretch = "A"
	check("연마 재료 두 개를 갖춘 순간 한 번만 표시",
		Skills.newly_available(trained, {"iron":2}, {"iron":1}).back(), {"t":"up", "id":"stretch"})
	check("이리오너라는 현철 + 부적, 재료가 없으면 못 배운다(둘 모자람)", [Skills.cost_of(m, pull), Skills.check(m, mats, pull).state], [["iron", "seal"], "short"])
	mats = {"iron": 1}
	check("하나 모자라면 near", Skills.check(m, mats, pull).state, "near")
	mats["seal"] = 1
	check("시작할 때는 재료가 있어도 깨달음이 없다", Skills.check(m, mats, pull).state, "nowis")
	RoomDesign.gain_xp(m, RoomDesign.xp_need(m.lv))
	check("첫 레벨업으로 깨달음 1을 얻는다", [m.lv, m.wis], [2, 1])
	check("깨달음 1 + 현철 1 + 부적 1이면 배울 수 있다", Skills.check(m, mats, pull).state, "ok")
	check("배우면 깨달음과 재료를 쓴다", [Skills.train(m, mats, pull), m.wis, mats, m.acts], [true, 0, {"iron": 0, "seal": 0}, ["pull"]])
	var up := {"t": "up", "id": "pull"}
	mats = {"iron": 3}
	check("강화는 처음 쓴 주재료를 1·2·3개: 1강 현철 1, 깨달음이 없으면 nowis", [Skills.cost_of(m, up), Skills.check(m, mats, up).state], [["iron"], "nowis"])
	m.wis = 3
	Skills.train(m, mats, up, "B")
	check("1강을 올리면 다음은 현철 2", [m.sk.pull, Skills.cost_of(m, up), mats.iron, m.wis], ["B", ["iron", "iron"], 2, 2])
	Skills.train(m, mats, up, "A")
	check("2강까지 현철 3개, 3강은 현철 3개가 더 든다", [m.sk.pull, mats.iron, Skills.check(m, mats, up).state], ["BA", 0, "short"])
	check("화면의 경지 이름: 0~3 → 입문 · 소성 · 대성 · 극의(넘으면 끝 이름)", [Skills.tier(Skills.level(m, "pull")), Skills.tier(0), Skills.tier(1), Skills.tier(3), Skills.tier(9)], ["대성", "입문", "소성", "극의", "극의"])
	var sig := {"t": "up", "id": "stretch"}
	check("늘어나라 여의봉! 강화도 깨달음 1 + 현철 1·2·3", [Skills.main_of("stretch"), Skills.cost_of(m, sig)], ["iron", ["iron"]])
	check("게임에 없는 칸은 준비 중(배울 수 없다)", [Skills.check(m, {"pill": 9, "seal": 9}, {"t": "new", "id": "unknown"}).state, Skills.train(m, {"pill": 9, "seal": 9}, {"t": "new", "id": "unknown"})], ["soon", false])
	var mp := RoomDesign.new_member("wukong")
	mp.wis = 9
	var bag := {"iron": 9, "stone": 9, "pill": 9, "seal": 9, "feather": 9, "leaf": 9, "fang": 9}
	var rush := {"t": "pas", "id": "rush"}
	check("파죽지세는 선행 기술 없이 습득", [Skills.train(mp, bag, rush), mp.wis, bag.iron, bag.pill, bag.stone], [true, 8, 8, 8, 9])
	Skills.train(mp, bag, {"t": "new", "id": "swing"})
	Skills.train(mp, bag, {"t": "new", "id": "hair"})
	Skills.train(mp, bag, {"t": "pas", "id": "iron"})
	check("동두철액은 현철 × 2, 익히면 done", [bag.iron, Skills.check(mp, bag, {"t": "pas", "id": "iron"}).state], [9 - 1 - 1 - 2, "done"])
	Skills.train(mp, bag, {"t": "new", "id": "rock"})
	Skills.train(mp, bag, {"t": "new", "id": "vault"})
	check("배운 액티브는 켤 칸(넷)이 남았으면 바로 켠다(배운 차례 = 전투 스킬 칸 3~6 차례)", [mp.acts, Skills.on_list(mp), Skills.on_full(mp)],
		[["swing", "hair", "rock", "vault"], ["swing", "hair", "rock", "vault"], true])
	var swap := {"t": "new", "id": "swap"}
	var w0: int = mp.wis
	var learned5 := Skills.train(mp, bag, swap)
	check("액티브는 수 제한 없이 배운다: 다섯째는 배우되 켤 칸이 다 차 꺼 둔다(아무것도 빠지지 않는다)",
		[learned5, mp.acts, Skills.on_list(mp), Skills.is_on(mp, "swap"), mp.sk.has("swing"), mp.wis], [true, ["swing", "hair", "rock", "vault", "swap"], ["swing", "hair", "rock", "vault"], false, true, w0 - 1])
	Skills.bind_slot(mp, "hair", 1)
	check("현재 기술을 다시 골라도 유지", Skills.bindings(mp)[1], "hair")
	Skills.bind_slot(mp, "", 1)
	check("해제해도 다른 단축키 유지", Skills.bindings(mp), ["swing", "", "rock", "vault"])
	Skills.bind_slot(mp, "swap", 1)
	Skills.bind_slot(mp, "vault", 0)
	check("빈 칸 배치와 맞교환", Skills.bindings(mp), ["vault", "swap", "rock", "swing"])
	Skills.bind_slot(mp, "hair", 3)
	check("비활성 기술로 교체해도 기존 기술 보존", [Skills.bindings(mp), Skills.has(mp, "swing")], [["vault", "swap", "rock", "hair"], true])
	check("고유 기술과 미습득 기술 배치 금지", [Skills.bind_slot(mp, "stretch", 0), Skills.bind_slot(mp, "pull", 0)], [false, false])
	var old := {"sk": {"stretch": "", "swing": "", "hair": "", "rock": "", "vault": "", "swap": ""}, "acts": ["swing", "hair", "rock", "vault", "swap"]}
	Skills.start(old)
	check("켠 목록이 없던 파티원은 배운 차례로 넷까지 켠다", Skills.on_list(old), ["swing", "hair", "rock", "vault"])
	var groups := Skills.train_groups(mp)
	check("기술창 묶음: 고유 기술 1 · 액티브 12(배운 것은 강화 줄, 켜 둔 것도 꺼 둔 것도) · 패시브 12",
		[groups.map(func(g): return (g[1] as Array).size()), (groups[1][1] as Array).filter(func(o): return o.t == "up").size()], [[1, 12, 12], 5])
	var lv0: int = m.lv
	var w1: int = m.wis
	RoomDesign.gain_xp(m, RoomDesign.xp_need(lv0))
	check("레벨이 오르면 깨달음 +1(고르는 창은 없다)", [m.lv, m.wis, m.has("picks")], [lv0 + 1, w1 + 1, false])


func _magic() -> void:
	var start := Vector2i(1, 4)
	var at := Vector2i(5, 4)
	var right := at + Vector2i.RIGHT
	var up := at + Vector2i.UP
	var down := at + Vector2i.DOWN
	var f := _fight(start, [["dummy", at], ["dummy", up]], {"fly":"AAA"}, ["return"], 12)
	f.hero().hp = 20
	f.hero().cool = 2
	f.units[1].stun = 1
	f.units[1].bleed = 1
	f.units[2].bleed = 1
	var preview := f.preview("fly", at)
	check("날벌레 미리보기는 본판을 바꾸지 않는다", [f.preview_hero, preview[f.units[1].id].back, f.hero().hp, f.hero().cool], [right, true, 20, 2])
	f.use(f.hero(), "fly", at)
	check("모기·귓속 윙윙·벌 떼", [f.hero().hp, f.hero().cool, f.units[1].hp, f.units[1].face, f.units[1].weak, f.units[1].bleed, f.units[2].bleed, f.units[2].hp < 12], [22, 1, 9, Vector2i.LEFT, 2, 3, 3, true])
	f = _fight(start, [["dummy", at]], {"fly":""}, [], 10, Board.new(14, 9, [right]))
	check("등 뒤가 막히면 발동하지 않는다", [f.use(f.hero(), "fly", at), f.hero().acted, f.hero().cds], [false, false, {}])
	f.hero().sk.fly = "BBB"
	f.use(f.hero(), "fly", at)
	check("나비 동률은 위부터 · 쏘고 빠지기 분신과 교환", [f.hero().cell, f.allies()[1].cell, f.units[1].hp], [start, right + Vector2i.UP, 7])

	f = _fight(start, [["dummy", right], ["dummy", up + Vector2i.RIGHT]], {"ride":"BAB"}, [], 12)
	f.use(f.hero(), "ride", at)
	check("구름 다리·구름 꼬리·한 바퀴 돌아", [f.hero().cell, f.allies()[1].cell, f.hero().shield, f.units[1].hp, f.units[1].weak, f.units[2].hp], [start, at, 2, 10, 2, 12])
	f._hit(f.hero(), 1, false)
	f._hit(f.hero(), 3, false)
	check("보호막은 남은 양만 차감", [f.hero().shield, f.hero().hp], [0,28])
	f = _fight(start, [["dummy", at + Vector2i(2,2)]], {"ride":"ABA"}, [], 12)
	f.units[1].weak = 1
	f.use(f.hero(), "ride", at)
	check("구름 골짜기 후 넓은 구름 · 천근 착지", [f.units[1].cell, f.units[1].hp, f.units[1].weak], [at + Vector2i.ONE, 8, 2])

	var d := Vector2i.RIGHT
	var mid := start + d * 2
	f = _fight(start, [["dummy", at]], {"flame":""}, [], 12, Board.new(14, 9, [mid]))
	check("불길은 벽 앞에서 멈춘다", f.skill_area(f.hero(), "flame", d), [start + d])
	f = _fight(start, [["dummy", mid], ["dummy", mid + Vector2i.UP]], {"flame":""}, [], 12)
	f._set_fire(mid)
	f.use(f.hero(), "flame", d)
	check("기존 불에서 양옆만 확산, 기본 밀기 없음", [f.fire.size(), f.units[1].cell, f.units[2].burn, f.units[2].hp, f.fire[mid].t, f.fire[start+d].t], [5, mid, 1, 11, 3, 2])
	f = _fight(start, [["dummy", at], ["dummy", mid + Vector2i.UP]], {"flame":"AAA"}, [], 12)
	f.use(f.hero(), "flame", d)
	check("길게 불기 · 불어 날리기", [f.units[1].hp, f.units[1].cell, f.units[1].burn, f.fire.size()], [9, right, 2, 5])
	f._round_end()
	f._new_round()
	check("화염산은 다음 턴 한 번만 번지고 오공은 제외", [f.fire.size(), f.fire.has(start), f.units[2].burn, f.wildfires.size()], [16, false, 1, 0])
	f = _fight(start, [["dummy", start + d]], {"flame":"AAB"}, [], 20)
	f.units[1].burn = 2
	f.use(f.hero(), "flame", d)
	check("화상 2에 3B만 더하면 직접 피해 3, 화상은 기본과 밀림으로 4", [f.units[1].hp, f.units[1].burn], [17,4])
	f = _fight(start, [["dummy", mid], ["dummy", mid + Vector2i.DOWN]], {"flame":"BBB"}, [], 20)
	f.units[1].burn = 3
	f.use(f.hero(), "flame", d)
	check("3B는 시전 전 화상만큼 추가 피해, 기존 화상 유지", [f.units[1].hp, f.units[1].burn, f.units[2].hp, f.units[2].burn, f.fire.size(), f.fire[mid].t], [14,4,19,1,6,3])

	f = _fight(start, [["dummy", right], ["dummy", right + Vector2i.RIGHT]], {"wind":"AAA"}, [], 20)
	f.use(f.hero(), "wind", at)
	check("눈 속의 원숭이·모래바람·약화", [f.allies()[1].cell, f.units[1].bleed, f.units[2].bleed, f.units[1].weak, f.units[2].weak], [at,2,2,2,0])
	f._storm()
	check("시전 라운드에는 되감지 않는다", f.winds.size(), 1)
	f.units[1].cell = Vector2i(10,4)
	f.turn += 1
	f.clouds.append({"at":right, "r":1, "owner":f.hero().id, "tech":1, "pull":false, "frail":false, "power":4, "center":false, "left":1, "follow":-1})
	var copy := f.clone()
	copy._storm()
	check("되감은 후 벼락, 원래 판과 독립", [copy.units[2].cell, copy.units[2].hp, copy.units[2].weak, copy.winds.size(), f.winds.size()], [right,15,0,0,1])
	f = _fight(start, [["dummy", up], ["dummy", right + Vector2i.DOWN]], {"wind":"BBB"}, [], 12)
	f.use(f.hero(), "wind", at)
	check("좁은 골짜기·거센 바람·중심 기절", [f.units[1].cell, f.units[2].cell, f.units[1].weak, f.units[1].stun, f.units[2].stun, f.units[2].hp], [at,right,2,1,0,10])

	for state in ["none", "weak", "frail", "clone", "front"]:
		f = _fight(at, [["dummy", right, Vector2i.LEFT if state == "front" else Vector2i.UP]], {}, ["eyes","return"], 12)
		f.hero().cool = 3
		if state == "clone":
			f.spawn_clone(f.hero(), right + Vector2i.UP)
		elif state == "frail":
			f.units[1].frail = 1
		elif state != "none":
			f.units[1].weak = 1
		var side: bool = state in ["weak", "frail", "clone"]
		check("화안금정 " + state, f.preview("poke", f.units[1].id)[f.units[1].id].back, side)
		f.poke(f.hero(), f.units[1])
		check("돌아오는 여의봉 " + state, f.hero().cool, 2 if side else 3)
	f = _fight(at, [["dummy", right, Vector2i.RIGHT]], {"flurry":""}, ["return"], 30)
	f.hero().cool = 3
	f.use(f.hero(), "flurry", right)
	check("난타 뒷치기는 세 번 맞혀도 한 라운드 한 번", [f.hero().cool, _ev(f).count("return")], [2,1])
	f = _fight(at, [["dummy", right, Vector2i.RIGHT]], {}, ["return"], 30)
	f.stretch(f.hero(), Vector2i.RIGHT)
	check("고유기로는 쿨타임을 줄이지 않는다", f.hero().cool, 3)


func _magic_training() -> void:
	for id in ["fly", "ride", "flame", "wind"]:
		for branch in ["AAA","AAB","ABA","ABB","BAA","BAB","BBA","BBB"]:
			var m := RoomDesign.new_member("wukong")
			m.wis = 4
			var bag := {Skills.main_of(id):7, "seal":1, "leaf":1, "feather":1, "fang":1}
			var ok := Skills.train(m, bag, {"t":"new","id":id})
			for choice in branch:
				ok = ok and Skills.train(m, bag, {"t":"up","id":id}, choice)
			var at := Vector2i(5,4)
			var f := _fight(Vector2i(2,4), [["dummy", at], ["dummy", at + Vector2i.UP]], m.sk, [], 15)
			var arg := Vector2i.RIGHT if id == "flame" else (at + Vector2i.LEFT if id == "ride" else at)
			var pr := f.preview(id, arg)
			ok = ok and f.use(f.hero(), id, arg)
			for key in pr:
				ok = ok and f.by_id(key).hp == pr[key].hp and f.by_id(key).cell == pr[key].cell
			check("습득·연마·미리보기·발동 " + id + branch, [ok, m.wis, bag[Skills.main_of(id)], f.hero().cell, f.hero().cds.get(id), FightView.skill_rows(id).size()], [true, 0, 0, f.preview_hero, Skills.DEFS[id].cd, 7])
	var m := RoomDesign.new_member("wukong")
	m.wis = 2
	var bag := {"stone":1, "iron":1, "pill":2}
	for id in ["eyes", "return"]:
		check("패시브 습득 " + id, Skills.train(m, bag, {"t":"pas", "id":id}), true)
	check("패시브 비용과 조합", [m.pas, m.wis, bag], [["eyes","return"], 0, {"stone":0, "iron":0, "pill":0}])

func _swap() -> void:
	var start := Vector2i(3, 4)
	var dest := Vector2i(7, 4)
	var near := start + Vector2i.UP
	var f := _fight(start, [["dummy", dest, Vector2i.RIGHT], ["grunt", near]], {"swap":"A"}, [], 12)
	f.use(f.hero(), "swap", dest)
	var foe: Fight.Unit = f.units[1]
	var fooled: Fight.Unit = f.units[2]
	check("몸 바꾸기: 대상에게 2 피해와 기절", [f.hero().cell, foe.cell, foe.hp, foe.stun], [dest, start, 10, 1])
	check("눈속임: 인접 요괴가 교환된 대상을 우선한다", f.plan_of(fooled).target == foe, true)
	f.end_player_turn()
	check("눈속임: 이번 요괴 차례에만 아군을 공격한다", [foe.hp < 10, fooled.trick_target, f.hero().hp], [true, -1, 30])

	f = _fight(start, [["dummy", dest, Vector2i.RIGHT], ["dummy", near]], {"swap":"B"}, [], 12)
	var pre := f.preview("swap", dest)
	f.use(f.hero(), "swap", dest)
	check("곤두박질: 타격 2와 충돌 2, 주변 충돌 1 및 미리보기", [f.units[1].hp, f.units[2].hp, pre[1].hp, pre[2].hp, f.units[2].stun], [8, 11, 8, 11, 1])
	f = _fight(start, [["dummy", near]], {"swap":"BA", "hair":"ABA"}, [], 12)
	var decoy := f.spawn_clone(f.hero(), dest)
	f.hero().cds.hair = 3
	f.use(f.hero(), "swap", dest)
	check("곤두박질: 떨어진 분신은 무사하고 주변만 충돌", [decoy.cell, decoy.hp, f.units[1].hp], [start, 5, 11])
	var copies := f.allies().filter(func(k): return k.is_clone() and k != decoy)
	check("분신백변: 분신술 1A·3A 적용, 독립 쿨타임", [copies.size(), copies.all(func(k): return k.life == 3 and k.acted), f.hero().cds.hair], [3, true, 3])

	f = _fight(start, [["dummy", dest], ["dummy", dest + Vector2i.RIGHT]], {"swap":"AB", "rock":"AA"}, [], 12)
	f.hero().cds.rock = 2
	f.use(f.hero(), "swap", dest)
	check("석원숭이: 도착지에서 굴러 내리기, 원래 쿨타임 유지", [f.hero().rock, f.units[2].cell, f.hero().cds.rock], [true, dest + Vector2i.RIGHT * 2, 2])
	f.end_player_turn()
	check("석원숭이: 가시 바위 반격 후 해제", [f.hero().hp, f.units[2].hp, f.hero().rock], [30, 10, false])

	f = _fight(start, [["dummy", dest]], {"swap":"AAA"}, [], 18)
	f.move_to(f.hero(), start + Vector2i.RIGHT)
	f.use(f.hero(), "swap", dest)
	check("신출귀몰: 이동 잔여량과 행동을 보존하고 쿨타임은 3", [f.can_act(f.hero()), f.hero().origin, f.hero().swap_steps, f.cd_left(f.hero(), "swap"), f.allies().size()], [true, dest, f.move_of(f.hero()) - 1, 3, 3])
	f = _fight(start, [["dummy", dest]], {"swap":"BBB"}, [], 25)
	f.use(f.hero(), "swap", dest)
	check("천변만화: 바위 둔갑 미습득 시에도 발동", [f.hero().rock, f.cd_left(f.hero(), "swap")], [true, 3])
	f.end_player_turn()
	var skipped := f.clone()
	check("천변만화: 다음 턴에 한 번 더", [f.skill_ready(f.hero(), "swap"), f.use(f.hero(), "swap", start), f.cd_left(f.hero(), "swap")], [true, true, 3])
	f.end_player_turn()
	skipped.end_player_turn()
	check("천변만화: 재시전 시 쿨타임 새로 시작, 안 쓰면 원래 쿨타임 유지", [f.cd_left(f.hero(), "swap"), skipped.cd_left(skipped.hero(), "swap")], [2, 1])

func _stretch_clone() -> void:
	var start := Vector2i(1,4)
	var d := Vector2i.RIGHT
	var f := _fight(start, [["dummy", start + Vector2i.DOWN]], {"stretch":"BBB"})
	var h := f.hero()
	var k := f.spawn_clone(h, start + 2*d)
	check("늘어나라 여의봉으로 분신 조준", f.stretch_target(h,d) == k, true)
	f.preview("stretch",d)
	check("분신 착지 미리보기는 원본을 움직이지 않는다", [f.preview_clones,k.cell],[[start+5*d],start+2*d])
	f.stretch(h,d)
	check("눌러 두기도 분신은 피해·기절 없이 밀기", [k.cell,k.hp,k.stun],[start+5*d,k.max_hp,0])
	f = _fight(start, [["dummy", start + 4*d]], {}, [], 10)
	h = f.hero()
	k = f.spawn_clone(h,start+d)
	var preview := f.preview("stretch", d)
	f.stretch(h,d)
	check("분신 너머 요괴는 직접 피해 없이 충돌만", [k.cell,f.units[1].hp,f.units[1].stun,preview.get(1,{}).get("hp")],[start+3*d,9,1,9])
	f = _fight(start, [["dummy", start + 2*d]], {}, [], 10)
	h = f.hero()
	k = f.spawn_clone(h,start+4*d)
	check("요괴가 앞이면 요괴부터 맞는다", f.stretch_target(h,d) == f.units[1],true)
	f = _fight(start, [["dummy", start + Vector2i.DOWN]], {}, [], 10, Board.new(14,9,[start+d]))
	k = f.spawn_clone(f.hero(),start+2*d)
	check("벽 너머 분신은 조준 불가", f.stretch_target(f.hero(),d),null)
