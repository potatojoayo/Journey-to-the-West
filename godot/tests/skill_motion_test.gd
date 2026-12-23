extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/skill_motion_test.gd
## 실제 전투 판정에서 나온 사건을 각 기술별로 재생하고 다음 행동에 남는 자세를 검사한다.
const Lair := preload("res://scripts/lair.gd")
var room: RoomDesign
var failures := 0


func _initialize() -> void:
	create_timer(60.0, true, false, true).timeout.connect(func(): quit(2))
	_run()


func _run() -> void:
	room = load("res://scenes/room_design.tscn").instantiate()
	room.dungeon_seed = 85
	root.add_child(room)
	await process_frame
	room.room_pos = room.room_lair.keys()[0]
	room._enter_lair()
	room.lair.fighting = true
	room.toast.hide()
	room.toast_t = 0
	var ids := ["poke", Skills.SIG]
	for row in Skills.grid_list():
		ids.append(row[0])
	for id in ids:
		await _exercise(id)
	for branch in ["AAA", "BBB"]:
		await _exercise("swap", branch)
		await _exercise("cloud", branch)
		await _exercise("flame", branch)
	await _stretch_clone()
	await _burn_steps()
	print("FAILS ", failures)
	quit(failures)


func _exercise(id: String, branch := "") -> void:
	var at := Lair.cell(55)
	room.facing = 3
	room.place_player(at)
	var f := Fight.new(room.lair, 1)
	var hero := f.add_unit(Fight.make_hero(30, 30, at))
	hero.face = Vector2i.RIGHT
	hero.sk = {"stretch":""}
	if id != "poke":
		hero.sk[id] = branch
	var target := Lair.cell(65) if id in ["poke","swing","flurry","vault","rock"] else Lair.cell(85)
	var foe := f.add_unit(Fight.make_foe("grunt", target))
	foe.face = Vector2i.LEFT
	if id == "cloud":
		foe.move = 0
	foe.hp = 10
	foe.max_hp = 10
	if id == "swing":
		f.add_unit(Fight.make_foe("grunt", Lair.cell(54)))
	if id == "wind":
		f.add_unit(Fight.make_foe("grunt", Lair.cell(66)))
	f.prepare_turn_one(hero)
	room._mount_fight(f, Lair.AREA)
	var v := room.fight_view
	v.intro_skip = true
	while v.busy:
		await process_frame
	v.busy = true
	v._refresh()
	var arg = {"flame":Vector2i.RIGHT, "stretch":Vector2i.RIGHT, "hair":[Lair.cell(45), Lair.cell(54)], "rock":at, "swing":at,
		"vault":Lair.cell(25), "ride":Lair.cell(75), "wind":Lair.cell(65)}.get(id, target)
	var used := f.poke(hero, foe) if id == "poke" else f.use(hero, id, arg)
	await v._play(f.events.duplicate())
	if id in ["rock", "cloud", "flame"] or hero.rock:
		f.end_player_turn()
		await v._play(f.events.duplicate())
	await create_timer(0.55).timeout
	var ok := used and room.pose_row == -1 and room.player_cell == hero.cell and room.wk_sprite.visible \
		and room.wk_sprite.position == Vector2.ZERO and v.top.motion.effects.is_empty() \
		and not v.top.motion.stone and v.top.motion.flight.is_empty() and not v.top.staff_on
	for e in f.units:
		if e != hero and e.alive():
			ok = ok and v.arts.has(e.id) and v.arts[e.id].position == room.foot(e.cell) and v.arts[e.id].visible and v.arts[e.id].sprite.visible
	if not ok:
		failures += 1
	print("OK " if ok else "FAIL ", id, branch)
	room.fight_view = null
	v.queue_free()
	await process_frame

## 두 칸을 한 번에 걸어도 각 불바닥 위에서 한 번만 뜨고, 이동이 끝난 뒤 다시 뜨지 않는다.
func _burn_steps() -> void:
	var start := Lair.cell(45)
	room.place_player(start)
	var f := Fight.new(room.lair, 1)
	var hero := f.add_unit(Fight.make_hero(30, 30, start))
	var foe := f.add_unit(Fight.make_foe("grunt", Lair.cell(95)))
	f.prepare_turn_one(hero)
	for code in [55, 65, 75, 85, 95]:
		f._set_fire(Lair.cell(code))
	room._mount_fight(f, Lair.AREA)
	var v := room.fight_view
	v.intro_skip = true
	while v.busy:
		await process_frame
	await v._move_hero(Lair.cell(65))
	_check_words(v, "오공 연속 이동", [55, 65], ["화상 +1", "화상 +1"])
	await v._move_hero(Lair.cell(55))
	_check_words(v, "같은 턴에 밟은 칸 재방문", [], [])
	v.busy = true
	foe.wet = 1
	f.events.clear()
	f._walk_path(foe, [Lair.cell(85), Lair.cell(75)])
	await v._play(f.events.duplicate())
	_check_words(v, "젖은 요괴 이동", [85, 75], ["치익", "화상 +1"])
	f.events.clear()
	f._push(foe, Vector2i.RIGHT, 2, hero)
	await v._play(f.events.duplicate())
	_check_words(v, "요괴 두 칸 밀림", [85, 95], ["화상 +1", "화상 +1"])
	var decoy := f.spawn_clone(hero, Lair.cell(65), false)
	v._foe_art(decoy)
	v.cur = decoy.id
	await v._move_hero(Lair.cell(85))
	_check_words(v, "분신 연속 이동", [75, 85], ["화상 +1", "화상 +1"])
	room.fight_view = null
	v.queue_free()
	await process_frame


func _check_words(v: FightView, label: String, cells: Array, expected: Array) -> void:
	var words := v.word_layer.words
	var ok := words.map(func(w): return w.s) == expected
	for i in mini(cells.size(), words.size()):
		ok = ok and words[i].p.x == room.foot(Lair.cell(cells[i])).x
	if not ok:
		failures += 1
	print("OK " if ok else "FAIL ", label, " ", words)
	words.clear()

func _stretch_clone() -> void:
	var start := Lair.cell(55)
	room.place_player(start)
	var f := Fight.new(room.lair, 1)
	var h := f.add_unit(Fight.make_hero(30,30,start))
	h.sk = {"stretch":""}
	f.add_unit(Fight.make_foe("grunt",Lair.cell(85)))
	f.prepare_turn_one(h)
	var k := f.spawn_clone(h,Lair.cell(65),false)
	room._mount_fight(f,Lair.AREA)
	var v := room.fight_view
	v.intro_skip = true
	while v.busy:
		await process_frame
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_2
	v.handle(key)
	await process_frame
	var landing := Lair.cell(75)
	var ok := v.aim == Skills.SIG and v.aim_dir == Vector2i.RIGHT and f.preview_clones == [landing]
	key.keycode = KEY_ENTER
	v.handle(key)
	while v.busy:
		await process_frame
	ok = ok and k.cell == landing and v.arts[k.id].position == room.foot(landing) and v.me() == k
	if not ok:
		failures += 1
	print("OK " if ok else "FAIL ", "늘어나라 여의봉 분신 조준·착지·분신 차례")
	room.fight_view = null
	v.queue_free()
	await process_frame
