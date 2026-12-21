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
	var arg = {"stretch":Vector2i.RIGHT, "hair":[Lair.cell(45), Lair.cell(54)], "rock":at, "swing":at,
		"vault":Lair.cell(25), "ride":Lair.cell(75), "wind":Lair.cell(65)}.get(id, target)
	var used := f.poke(hero, foe) if id == "poke" else f.use(hero, id, arg)
	await v._play(f.events.duplicate())
	if id in ["rock", "cloud"] or hero.rock:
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
