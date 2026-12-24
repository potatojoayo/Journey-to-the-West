extends "res://tests/skills_test.gd"
## godot --headless --fixed-fps 60 --script res://tests/consumables_test.gd
const START := Vector2i(4,4)
const NEAR := START + Vector2i.RIGHT
const Lair := preload("res://scripts/lair.gd")

func _initialize() -> void:
	_rules()
	_buffs()
	await _play_items()
	print("FAILS ", fails)
	quit(int(fails > 0))


func _rules() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 389
	var drops := {}
	for i in 2000:
		drops[Items.small_box(rng)] = true
	check("작은 함 모든 종류", [drops.size(),Items.CONS_ORDER.all(func(k):return drops.has(k))],[15,true])
	var m := RoomDesign.new_member("wukong")
	m.hp = 10
	var bag := {"peach":1,"stride":1}
	check("필드 반도와 전투용 제한", [Items.use(m,bag,"peach"),m.hp,Items.use(m,bag,"stride") != "",bag],["",18,true,{"stride":1}])
	var f := _fight(START, [["grunt",NEAR]])
	for k in Items.CONS_ORDER:
		f.inventory[k] = 1
	var h := f.hero()
	check("낭비 방지", [f.use_item("herb"),f.use_item("antidote"),f.use_item("reset"),f.use_item("revive"),f.use_item("unknown")],[false,false,false,false,false])
	h.hp = 5
	check("회복 후 행동 가능 · 같은 턴 중복 금지", [f.use_item("herb"),h.hp,f.use_item("peach"),f.can_act(h)], [true,10,false,true])
	f._new_round()
	h.burn = 4
	h.poison = 2
	check("해독단", [f.use_item("antidote"),h.burn,h.poison],[true,0,0])
	f._new_round()
	f.use_item("diamond")
	check("금강단 이번 턴", h.def,3)
	f._new_round()
	check("금강단 만료", h.def,0)
	f.use_item("stride")
	check("신행부", f.move_of(h),7)
	f._new_round()
	check("방어·이동 원복", [h.def,h.move],[0,3])
	h.cool = 3
	h.cds = {"swing":1,"hair":5}
	check("환원단", [f.use_item("reset"),h.cool,h.cds],[true,1,{"swing":0,"hair":3}])
	f._new_round()
	check("화염부", [f.use_item("flame_seal",NEAR),f.fire.size(),f.units[1].burn],[true,5,1])
	var b := Board.new()
	b.deep[NEAR] = true
	b.water[NEAR + Vector2i.UP] = true
	f = _fight(START,[["grunt", START + Vector2i.LEFT]],{},[],0,b)
	f.inventory = {"frost_seal":1,"blink":1,"revive":1}
	h = f.hero()
	check("빙결부로 물 건너기", [f.use_item("frost_seal",NEAR),f.reach(h).has(NEAR),f.clone().water_at(NEAR),f.ice.size()],[true,true,false,2])
	check("얼음이 녹아도 전리품을 줍는 땅", f.loot_cell(NEAR) != NEAR, true)
	f._new_round()
	check("축지부 범위 밖", [f.use_item("blink",Vector2i(11,4)),f.inventory.has("blink")],[false,true])
	f.move_to(h, NEAR)
	var dst := NEAR + Vector2i.RIGHT * 3
	check("축지부 남은 이동력", [f.use_item("blink",dst),h.cell,h.swap_steps],[true,dst,2])
	var sim := f.clone()
	sim._hit(sim.hero(),99,false)
	check("구명단 미리보기 격리", [sim.hero().hp,f.inventory.has("revive")],[5,true])
	f._hit(h,99,false)
	check("구명단 실제 소모", [h.hp,f.inventory.has("revive")],[5,false])


func _buffs() -> void:
	var f := _fight(START,[["grunt",NEAR]],{},[],30)
	var h := f.hero()
	h.def = 2
	h.move = 5
	h.fx.dmg = 2
	f.inventory = {"geumgang":2,"cheolgap":1,"chukji":1,"diamond":1,"might":1}
	var base := f.stretch_dmg(h)
	check("역사부 사용", [f.use_item("geumgang"),f.stretch_dmg(h)-base,f.buff_left("geumgang")],[true,1,3])
	check("같은 턴 교체 금지",f.use_item("cheolgap"),false)
	f._new_round()
	check("같은 능력 영약 차단 및 미소모",[f.use_item("might"),f.inventory.might,f.buff_left("geumgang")],[false,1,2])
	check("같은 부적 갱신", [f.use_item("geumgang"),h.f("dmg"),f.buff_left("geumgang")],[true,3,3])
	f._new_round()
	var preview := f.clone()
	preview.use_item("cheolgap")
	check("미리보기 교체 격리",[f.active_charm(),f.inventory.cheolgap,h.f("dmg")],["geumgang",1,3])
	check("방어 부적으로 교체", [f.use_item("cheolgap"),h.f("dmg"),h.def,f.item_buffs.size()],[true,2,3,1])
	f._new_round()
	check("방어 중첩 방지",f.use_item("diamond"),false)
	check("다른 능력의 영약 병용",[f.use_item("might"),h.f("dmg"),f.stretch_dmg(h)-base,h.def],[true,5,3,3])
	f._new_round()
	check("영약만 만료",[h.f("dmg"),h.def,f.buff_left("cheolgap")],[2,3,1])
	check("이동 부적으로 교체",[f.use_item("chukji"),h.def,h.move],[true,2,6])
	for i in 3:
		f._new_round()
	check("3턴 후 원래 능력치 복원",[h.move,h.def,h.f("dmg"),f.item_buffs.is_empty()],[5,2,2,true])
	f = _fight(START,[["grunt",NEAR]],{},[],30)
	f.inventory = {"might":1}
	var target: Fight.Unit = f.units[1]
	var plain := f.clone()
	plain.poke(plain.hero(),plain.units[1])
	f.use_item("might")
	f.poke(f.hero(),target)
	check("괴력단 찌르기 추가 피해",plain.units[1].hp-target.hp,3)


func _play_items() -> void:
	var room: RoomDesign = load("res://scenes/room_design.tscn").instantiate()
	room.dungeon_seed = 85
	root.add_child(room)
	await process_frame
	room.room_pos = room.room_lair.keys()[0]
	room._enter_lair()
	room.lair.fighting = true
	room.items = {"blink":1,"peach":1}
	var c := Lair.cell(55)
	room.place_player(c)
	var f := Fight.new(room.lair,1)
	f.inventory = room.items
	var h := f.add_unit(Fight.make_hero(30,30,c))
	f.add_unit(Fight.make_foe("grunt",Lair.cell(65)))
	f.prepare_turn_one(h)
	room._mount_fight(f,Lair.AREA)
	var v := room.fight_view
	v.intro_skip = true
	while v.busy:
		await process_frame
	var press := func(key):
		var ev := InputEventKey.new()
		ev.pressed = true
		ev.keycode = key
		room._unhandled_input(ev)
	var keys := func(): return v.keys.caps.map(func(cap): return cap[0])
	check("이동 전 소모품 안내",keys.call(),["I","Space"])
	v._move_hero(c + Vector2i.LEFT)
	check("점프 도중에도 소모품 안내 유지", [v.walking,room.hop_t >= 0.,keys.call()],[true,true,["I","Space"]])
	press.call(KEY_I)
	check("공중에서는 주머니 입력 잠금",room.ui.is_open(),false)
	while v.busy:
		await process_frame
	await v._move_hero(c)
	check("착지 후에도 같은 안내",keys.call(),["I","Space"])
	press.call(KEY_I)
	for i in 16:
		await process_frame
	press.call(KEY_ENTER)
	check("주머니에서 대상 선택",v.aim,"blink")
	await process_frame
	press.call(KEY_ESCAPE)
	check("취소해도 소모되지 않음",[v.aim,room.items.has("blink"),f.item_turn],["",true,-1])
	press.call(KEY_I)
	press.call(KEY_SPACE)
	press.call(KEY_ENTER)
	while v.busy:
		await process_frame
	check("전투에서 실제 이동과 소모", [h.cell != c,room.player_cell == h.cell,room.items.has("blink"),f.can_act(h)],[true,true,false,true])
	h.hp = 12
	f._new_round()
	press.call(KEY_I)
	press.call(KEY_SPACE)
	while v.busy:
		await process_frame
	check("즉시 사용과 화면 체력 동기화", [h.hp,room.party[0].hp,room.items.has("peach")],[20,20,false])
	room.free()
