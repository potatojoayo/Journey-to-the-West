extends "res://tests/skills_test.gd"
## godot --headless --script res://tests/gear_test.gd

const HOME := Vector2i(4, 4)
const R := Vector2i.RIGHT

func _initialize() -> void:
	_generation()
	_attacks()
	_turns()
	_magic_gear()
	print("FAILS ", fails)
	quit(int(fails > 0))


func _generation() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3901
	var found := {}
	var valid := true
	for slot in Items.SLOTS:
		for rarity in ["m","r","u"]:
			for i in 100:
				var it := Items.make(rng, rarity, slot)
				var grades := Items.line_rars(it)
				valid = valid and PartyUI.gear_key(it) == it.base and Items.lines_of(it).size() == it.lines.size()
				if rarity == "u":
					found[it.name] = true
					valid = valid and grades == ["u","m"] and Items.reforge(it,rng).is_empty() and Items.sell_price(it) == 45
				elif rarity == "r":
					valid = valid and grades.has("r") and not grades.has("u")
				else:
					valid = valid and grades == ["m"] and Items.line_rars(Items.reforge(it,rng)) == ["m","r"]
	check("등급별 생성·제련과 판매가", [valid, found.size(), PartyUI.rar_slot("u")], [true,18,3])
	var sources := {}
	for i in 1000:
		var chest := Items.chest_opts(rng)
		if chest[0].rar == "u":
			sources.chest = true
			valid = valid and chest.all(func(it): return it.rar == "u" and chest.filter(func(o): return it.name == o.name).size() == 1)
		for elite in [true,false]:
			if Items.drop(rng,1,elite).get("rar") == "u":
				sources[elite] = true
	check("고유 장비 획득처 셋과 상자 내 중복 방지", [sources.size(),valid],[3,true])


func _arena(lines: Array, cells: Array, blocks := []) -> Fight:
	var f := _fight(HOME, cells.map(func(c): return ["dummy", c]), {"pull":"","swap":"","swing":"","cloud":"B"}, [], 20, Board.new(14,9,blocks))
	f.hero().fx = Items.fx({"eq":{"w":{"lines":lines}}})
	f.prepare_turn_one(f.hero())
	return f


func _attacks() -> void:
	var near := HOME + R
	var far := HOME + 2*R
	var side := near + Vector2i.UP
	var f := _arena(["w_rebound","w_wall_cut","h_stun_guard","s_stun_move"], [near], [HOME + 4*R])
	var pre := f.preview("stretch", R)
	f.stretch(f.hero(), R)
	check("반탄봉 · 벽 충돌 출혈과 미리보기", [f.units[1].cell, pre[1].cell, f.units[1].bleed, f.hero().shield], [near,near,1,1])
	f._new_round()
	check("기절 뒤 이동", f.move_of(f.hero()), 5)
	f = _arena(["w_fork","g_far_push"], [near,side])
	f.stretch(f.hero(), R)
	check("갈래죽과 3칸 이상 밀기", [f.units[1].hp,f.units[2].hp],[17,19])
	f = _arena(["w_crack"], [near,side], [far])
	f.poke(f.hero(), f.units[1])
	check("벽력봉",f.units[2].hp,18)
	f = _arena(["g_claw","a_echo","a_pair_heal"], [near,far,far+Vector2i.UP])
	f.hero().hp = 20
	f.poke(f.hero(),f.units[1])
	check("늑대발톱 · 메아리 방울", [f.units[1].bleed,f.units[2].bleed,f.units[3].stun,f.hero().hp],[1,1,1,21])
	for wall in [false,true]:
		f = _arena(["g_hook","g_drag_cut"], [far], [HOME-R] if wall else [])
		f.use(f.hero(),"pull",far)
		check("낚아채는 손 · 뒤가 막히면 앞에서 정지", [f.units[1].cell,f.units[1].bleed], [near if wall else HOME-R,2])
	f = _arena(["g_brand"],[near])
	f.units[1].burn = 1
	f.poke(f.hero(),f.units[1])
	check("화인권갑",f.fire.has(near),true)
	f = _arena(["a_flask","s_tiger","s_first_step"],[HOME+4*R])
	f._set_fire(HOME)
	f.move_to(f.hero(),HOME+3*R)
	f.poke(f.hero(),f.units[1])
	check("범걸음과 불씨병", [f.fire.has(HOME+4*R),f.units[1].cell,f.units[1].hp], [true,HOME+7*R,16])
	f = _arena(["w_weak_hit","w_wet_hit","w_full_hit","s_still","g_guard_hit","g_pin","g_back_cut"],[near])
	var e: Fight.Unit = f.units[1]
	e.stun = 1
	e.face = R
	e.weak = 1
	e.wet = 1
	f.hero().shield = 1
	f.poke(f.hero(),e)
	check("약화·젖음·첫 타격·제자리·보호막과 출혈", [e.hp,e.bleed], [20-2-Fight.BACK-5,3])
	f = _arena(["w_finish","b_kill_guard","s_kill_move"],[near,far+R])
	f.units[1].hp = 3
	f.poke(f.hero(),f.units[1])
	f._new_round()
	check("마무리 후 보호막과 이동", [f.units[1].alive(),f.hero().shield,f.move_of(f.hero())],[false,2,4])


func _turns() -> void:
	var near := HOME + R
	var f := _arena(["h_wait_push","h_wait_cd","b_wait_guard","b_cleanse","a_wait_heal"], [near])
	var h := f.hero()
	h.hp = 10
	h.cool = 3
	h.burn = 2
	h.poison = 2
	f.wait(h)
	check("대기 장비", [h.hp,h.cool,h.shield,h.burn,h.poison],[12,2,1,0,0])
	f._new_round()
	f.poke(h,f.units[1])
	check("장로의 승모",f.units[1].cell,near+2*R)
	f = _arena(["b_briar","b_thorn"], [near,HOME-R])
	f.end_player_turn()
	check("가시 도롱이는 턴당 한 번만 반격", [f.units[1].cell,f.units[2].cell,f.units[1].bleed], [near+R,HOME-R,1])
	f = _arena(["h_open_guard","h_eye","g_frail_hit"], [near])
	check("화안금테와 시작 보호막", [f.units[1].frail,f.hero().shield],[3,2])
	f.poke(f.hero(),f.units[1])
	check("취약 적에게 추가 피해", f.units[1].hp,16)
	f = _arena(["b_melee_guard","b_burn_armor"], [near])
	f.units[1].atk = 5
	f.hero().burn = 1
	check("근접·화상 방어", f.est_dmg(f.units[1],f.hero(),near),3)
	f = _arena(["s_lotus","s_wet_move","s_lone_move","a_round_guard","h_low_guard"], [near])
	h = f.hero()
	h.hp = 10
	h.wet = 2
	f._set_fire(HOME)
	f._new_round()
	check("연화신과 턴 시작 효과", [h.hp,h.shield,f.move_of(h)],[12,4,4])
	f = _arena(["b_cinder"],[near])
	f._burn(f.hero(),2)
	f._burn(f.hero(),1)
	check("재가사는 첫 화상만 흡수", [f.hero().burn,f.hero().shield],[1,4])


func _magic_gear() -> void:
	var near := HOME + R
	var f := _arena(["h_stone_clone","h_clone_cd","s_cloud_step","a_clone_guard"], [HOME+4*R])
	var h := f.hero()
	var k := f.spawn_clone(h,near)
	h.cool = 4
	f._new_round()
	check("구름밟이",f.move_of(h),5)
	f._new_round()
	check("분신 소멸 · 돌원숭이 두건과 보호막·대기 감소",[k.alive(),f.stand_ok(near),f.clone().shot_blocked(near),h.shield,h.cool],[false,false,true,1,1])
	f.end_player_turn()
	check("돌원숭이 다음 아군 차례 종료",f.stones.is_empty(),true)
	f = _arena(["b_shed"],[near])
	h = f.hero()
	h.poison = 1
	h.burn = 2
	f.use(h,"swap",near)
	check("허물옷",[h.poison,h.burn,f.units[1].poison,f.units[1].burn],[0,0,1,2])
	f = _arena(["a_ember_out"],[near])
	f._set_fire(HOME,1)
	f._round_end()
	check("꺼진 불의 화상",f.units[1].burn,1)
	f = _arena(["a_shock_heal"],[near])
	f.hero().hp = 20
	f.use(f.hero(),"cloud",near)
	check("감전 부여만으로는 회복하지 않음",f.hero().hp,20)
	f.end_player_turn()
	f.poke(f.hero(),f.units[1])
	check("감전된 적 타격 회복",f.hero().hp,21)
	f = _arena(["a_jade","w_triple_heal","h_multi_cd"],[near,HOME-R,HOME+Vector2i.UP])
	h = f.hero()
	h.hp = 10
	h.cool = 8
	for e in f.foes():
		e.hp = 1
	f.use(h,"swing",HOME)
	check("환생옥과 세 명 타격 회복·쿨타임", [h.hp,h.cool],[17,7])
