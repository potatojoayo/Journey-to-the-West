extends SceneTree
const Lair := preload("res://scripts/lair.gd")
var failures := 0

func expect(got, want, label: String) -> void:
	if got != want:
		failures += 1
		print("FAIL ", label, " ",got," / ",want)

func _initialize() -> void:
	expect(Lair.BG_ORIGIN + Vector2(80, 56) * 2, Vector2(Lair.cell(11) * 32) + Vector2(16, 16), "굴 배경 첫 칸 중심")
	expect(Lair.BG_ORIGIN + Vector2(144, 168) * 2, Vector2(Lair.ENTRY * 32) + Vector2(16, 16), "계단 중심")
	for i in 4:
		var board := Lair.new(i,"forge",Vector2i.ZERO,false,false)
		var f := Fight.new(board)
		board.arm(f,Fight.make_hero(30,30,Lair.cell(57)))
		expect(f.foes().size(), 4, "보스 한 명과 졸개 셋")
		expect(f.units[4].kind, ["archer", "archer", "bearkin", "wolfkin"][i], "세 번째 호위")
		expect(f.units[3].kind, ["wolfkin", "grunt", "rock", "wolfkin"][i], "추가 졸개")
		for enemy in f.foes():
			expect(f.stand_ok(enemy.cell) and not f.fire.has(enemy.cell), true, "요괴 시작 칸")
		for y in range(Lair.START.y, Lair.ENTRY.y):
			var step := Vector2i(Lair.ENTRY.x, y)
			expect(board.fight_stand(step) and not board.guard.has(step) and not board.fires.has(step), true, "자동 입장 경로")
		var h := f.hero()
		var b: Fight.Unit = f.units[1]
		var m: Fight.Unit = f.units[2]
		expect([b.hp,b.atk,b.ab_cd],[[10,3,0],[10,2,0],[14,2,0],[16,3,0]][i],"보스 초기값")
		expect(f.stand_ok(b.cell) and f.stand_ok(m.cell),true,"배치")
		expect(f.stand_ok(Lair.ENTRY),false,"전투 중 계단 진입 차단")
		match i:
			0:
				h.cell=Lair.cell(54)
				board.walls[Lair.cell(55)]=true
				expect(f.ability_plan(b).is_empty(),true,"바위를 등지면 도약 차단")
				board.walls.erase(Lair.cell(55))
				f._use_ability(b,f.ability_plan(b))
				expect([b.cell,h.hp,h.bleed],[Lair.cell(55),27,1],"달 넘어 물기")
			1:
				b.cell=Lair.cell(54)
				h.cell=Lair.cell(57)
				m.cell=Lair.cell(55)
				expect(f.ability_plan(b).is_empty(),true,"독사가 가리는 사선")
				m.cell=Lair.cell(24)
				f._use_ability(b,f.ability_plan(b))
				expect([h.hp,h.poison,f.clone().hero().poison],[28,2,2],"독니 일섬")
				expect(f.move_of(h), 3, "독니 피격 시점에는 이동력 유지")
				f._new_round()
				var preview := f.clone()
				expect([f.move_of(h), preview.move_of(preview.hero())], [2, 2], "독니 다음 차례 이동력과 미리보기")
				h.wet = 1
				expect(f.move_of(h), 1, "젖음과 독니 중첩")
				h.wet = 0
				f._new_round()
				expect(f.move_of(h), 3, "한 차례 뒤 이동력 회복")
				expect([h.hp,h.poison],[25,0],"독 2와 1 피해")
				f._poison(h, 1)
				f._new_round()
				expect(f.move_of(h), 3, "일반 독은 이동력 유지")
				h.rock = true
				f._poison(h, 2, true)
				f._new_round()
				expect([f.move_of(h),h.poison], [3,0], "바위 둔갑은 독과 감속 모두 차단")
			2:
				expect([b.reach_l, b.move, Fight.man(b.cell, Lair.START)], [3, 2, 3], "금지장로 사거리·이동·시작 거리")
				h.cell=Lair.cell(55)
				f.fire.clear()
				var decoy := f.spawn_clone(h, Lair.cell(45))
				var guard := f.units[3] as Fight.Unit
				guard.cell = Lair.cell(65)
				f._use_ability(b,f.ability_plan(b))
				expect([h.hp,h.burn,f.fire.has(Lair.cell(45)),f.fire.has(Lair.cell(55)),f.fire.has(Lair.cell(65))],[28,1,true,true,true],"가사 태우기")
				expect([f.fire.size(),f.fire.has(Lair.cell(54)),f.fire.has(Lair.cell(56))],[5,true,true],"가사 태우기 십자 다섯 칸")
				expect([decoy.burn, guard.burn, b.ab_cd, f.fire[h.cell].t], [1, 0, 3, 3], "오공과 분신만 즉시 화상, 3턴 대기와 불바닥")
				decoy.hp = 0
				guard.cell = Lair.cell(34)
				h.pas = ["furnace"]
				f.fire.clear()
				board.walls[Lair.cell(45)] = true
				board.deep[Lair.cell(65)] = true
				b.ab_cd = 0
				f._use_ability(b,f.ability_plan(b))
				expect([f.fire.size(), f.fire.has(Lair.cell(45)), f.fire.has(Lair.cell(65))],[3,false,false],"선반과 물에는 불이 붙지 않는다")
				expect(h.burn, 1, "팔괘로 단련은 가사 태우기의 추가 화상 차단")
				f._hit(m,3,false)
				expect(f.fire.has(m.cell),true,"잿불이 남는 칸")
				var duel := Fight.new(board)
				duel.add_unit(Fight.make_hero(30, 30, Lair.START))
				var elder := duel.add_unit(Fight.make_foe("elder", Lair.cell(51)))
				duel._set_fire(Lair.cell(52))
				elder.hp = 9
				duel._push(elder, Vector2i.DOWN, 1, duel.hero())
				expect([elder.cell, elder.burn, elder.hp], [Lair.cell(52), 0, 9], "불에 밀려도 화상과 즉시 회복 없음")
				elder.stun = 1
				duel.end_player_turn()
				expect(elder.hp, 11, "기절해도 불 위에서 회복")
				duel._burn(elder, 2)
				expect(elder.burn, 2, "기술의 직접 화상은 적용")
				duel.end_player_turn()
				expect([elder.hp, elder.burn], [11, 1], "화상 2 피해 후 2 회복")
				elder.hp = 1
				duel.end_player_turn()
				expect(duel.phase, "won", "치명적인 화상 피해 뒤에는 회복하지 않음")
			3:
				expect(f.ability_plan(b).is_empty(),true,"절반 전 5칸 밖")
				var first := f.clone()
				var bear := first.by_id(b.id)
				first.hero().cell = Lair.cell(55)
				first._use_ability(bear, first.ability_plan(bear))
				expect([first.hero().hp, bear.ab_cd], [28, 3], "전환 전 피해와 대기")
				b.ab_cd = 2
				b.stun = 1
				f._hit(b,9,false)
				expect([b.ab_cd, b.stun, h.hp], [0, 1, 30], "전환 시 대기만 초기화하고 즉시 공격하지 않는다")
				b.stun = 0
				expect(b.hp,8,"방어 1")
				m.cell=Lair.cell(54)
				h.cell=Lair.cell(55)
				var ab := f.ability_plan(b)
				expect(ab.cells.has(Lair.cell(57)),true,"절반 이후 길이 5칸")
				f._use_ability(b,ab)
				expect([h.hp,h.cell,m.cell,m.hp],[26,Lair.cell(57),Lair.cell(56),7],"먼 대상부터 밀어내기")
				expect(f._gust_area(b,Vector2i.RIGHT).has(Lair.cell(92)),false,"기둥 뒤 바람 차단")
				f._ab_tick(b)
				f._hit(b,2,false)
				expect(b.ab_cd,1,"전환 후 추가 피격으로 대기가 초기화되지 않는다")
				f._ab_tick(b)
				expect(f.ability_ready(b),true,"강화 바람은 한 차례 쉰 뒤 준비")
		if i != 3:
			expect(b.ab_cd,3,"재사용 대기")
		f._hit(b,50,false)
		f._check_end()
		expect(f.phase,"won","보스가 죽으면 승리")
		board.free()
	print("FAILS ", failures)
	quit(failures)
