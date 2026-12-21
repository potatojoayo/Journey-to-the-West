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
		var board := Lair.new(i,"gear",Vector2i.ZERO,false,false)
		var f := Fight.new(board)
		board.arm(f,Fight.make_hero(30,30,Lair.cell(57)))
		expect(f.foes().size(), 3, "보스 한 명과 졸개 둘")
		expect(f.units[3].kind, ["wolfkin", "grunt", "rock", "wolfkin"][i], "추가 졸개")
		for enemy in f.foes():
			expect(f.stand_ok(enemy.cell) and not f.fire.has(enemy.cell), true, "요괴 시작 칸")
		expect(board.in_sight(Lair.cell(57)), false, "입장 직후 정찰 가능")
		var h := f.hero()
		var b: Fight.Unit = f.units[1]
		var m: Fight.Unit = f.units[2]
		expect([b.hp,b.atk,b.ab_cd],[[10,3,0],[8,2,0],[8,2,0],[16,3,0]][i],"보스 초기값")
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
				f._dot_tick(h)
				f._dot_tick(h)
				expect([h.hp,h.poison],[25,0],"독 2와 1 피해")
			2:
				h.cell=Lair.cell(55)
				f._use_ability(b,f.ability_plan(b))
				expect([h.hp,h.burn,f.fire.has(Lair.cell(45)),f.fire.has(Lair.cell(55)),f.fire.has(Lair.cell(65))],[28,0,true,true,true],"가사 태우기")
				f._hit(m,3,false)
				expect(f.fire.has(m.cell),true,"잿불이 남는 칸")
			3:
				expect(f.ability_plan(b).is_empty(),true,"절반 전 5칸 밖")
				f._hit(b,9,false)
				expect(b.hp,8,"방어 1")
				m.cell=Lair.cell(54)
				h.cell=Lair.cell(55)
				var ab := f.ability_plan(b)
				expect(ab.cells.has(Lair.cell(57)),true,"절반 이후 길이 5칸")
				f._use_ability(b,ab)
				expect([h.hp,h.cell,m.cell,m.hp],[28,Lair.cell(57),Lair.cell(56),7],"먼 대상부터 밀어내기")
				expect(f._gust_area(b,Vector2i.RIGHT).has(Lair.cell(92)),false,"기둥 뒤 바람 차단")
		expect(b.ab_cd,3,"재사용 대기")
		f._hit(b,50,false)
		f._check_end()
		expect(f.phase,"won","보스가 죽으면 승리")
		board.free()
	print("FAILS ", failures)
	quit(failures)
