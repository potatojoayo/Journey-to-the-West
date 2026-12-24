extends SceneTree

var room: RoomDesign
var failures := 0

func _initialize() -> void:
	create_timer(30).timeout.connect(func(): quit(2))
	run()

func check(label: String, ok: bool) -> void:
	print("OK " if ok else "FAIL ", label)
	if not ok:
		failures += 1

func press(key: Key, echo := false) -> void:
	var e := InputEventKey.new()
	e.keycode = key
	e.pressed = true
	e.echo = echo
	room._unhandled_input(e)

func prepare(kind: String, fight := false) -> void:
	room.room_event[room.room_pos] = kind
	room.room_todo[room.room_pos] = true
	for i in 100:
		room.world_seed = i
		if room.story.ambush() == fight:
			break
	room.regenerate(7)
	room.place_player(room.obj_cells.keys()[0] + Vector2i.DOWN)
	room.facing = 1

func finish() -> void:
	for i in 24:
		if not room.story.active:
			return
		press(KEY_ENTER)
	check("대화가 종료된다", false)

func offer(can_pay := true) -> void:
	var s := room.story
	var before := [room.coins,room.mats.get("stone",0),room.bag.size()]
	for i in 16:
		if s.confirming: break
		press(KEY_ENTER)
	check(s.kind + " 대화 연타 후 나중에 선택", s.active and s.confirming and not s.accept_selected)
	press(KEY_RIGHT,true)
	check(s.kind + " 반복 키 무시 및 차감 없음",not s.accept_selected and before == [room.coins,room.mats.get("stone",0),room.bag.size()])
	press(KEY_RIGHT)
	check(s.kind + " 지불 가능 여부",s.accept_selected == can_pay)
	press(KEY_SPACE)
	finish()

func run() -> void:
	room = load("res://scenes/room_design.tscn").instantiate()
	room.dungeon_seed = 85
	root.add_child(room)
	await process_frame
	room.room_pos = room.room_event.keys()[0]
	room.doors = room.doors_at(room.room_pos)
	var s := room.story
	prepare("woodcutter")
	var start := room.player_cell
	room.place_player(start + 5 * Vector2i.DOWN)
	await process_frame
	await process_frame
	check("멀리서 구조 요청", s.callout.contains("도와주세요"))
	check("첫 부름이 나오는 동안 이동 잠금", s.calling() and room.ui_blocking())
	press(KEY_SPACE)
	check("첫 부름 중 대화 시작 불가", not s.active)
	s._process(1.0)
	check("첫 부름 완료 후 이동 가능", not room.ui_blocking())
	room.place_player(start)
	await process_frame
	await process_frame
	check("바로 앞에서도 구조 요청과 말 걸기 동시 표시", s.callout.contains("도와주세요") and room.action_hint() == "말 걸기")
	press(KEY_SPACE)
	check("대화 시작", s.active and room.ui_blocking() and s.typed == 0 and not room.party_hud.visible)
	press(KEY_I)
	press(KEY_M)
	check("대화 중 주머니와 지도 차단", not room.ui.is_open() and not room.full_map.visible)
	s._process(0.1)
	check("한 글자씩 출력", s.typed > 0 and s.typed < s._body().length())
	press(KEY_ENTER)
	press(KEY_SPACE, true)
	s._process(30)
	check("첫 입력은 완성, 기다리거나 누르고 있어도 유지", s.typed == s._body().length() and s.page == 0)
	press(KEY_SPACE)
	check("다음 대사", s.page == 1 and s.typed == 0)
	press(KEY_ESCAPE)
	check("중단하면 사건 유지", not s.active and room.party_hud.visible and room.room_todo.has(room.room_pos))
	s._process(0.01)
	check("이미 들은 부름은 다시 이동을 막지 않는다", not s.calling() and not s.callout.is_empty())
	press(KEY_KP_ENTER)
	finish()
	check("구출 보상 한 번", room.coins == 20 and not room.room_todo.has(room.room_pos))
	room.regenerate(7)
	check("재방문 시 구출된 모습", room.obj_sprite.texture == s.Art.texture("woodcutter", true))
	room.place_player(start)
	room.facing = 1
	press(KEY_ENTER)
	check("완료한 사건은 다시 시작하지 않는다", not s.active and room.coins == 20)
	prepare("woman")
	press(KEY_SPACE)
	finish()
	check("체력이 가득 차면 나중에 먹을 수 있다", room.room_todo.has(room.room_pos))
	room.party[0].hp = 10
	press(KEY_ENTER)
	finish()
	check("주먹밥 회복", room.party[0].hp == 18)
	prepare("earthgod")
	room.coins = 0
	press(KEY_ENTER)
	offer(false)
	check("엽전 부족 시 재시도", not s.mapped and room.room_todo.has(room.room_pos))
	room.coins = 15
	var visits := room.visited.duplicate()
	press(KEY_SPACE)
	finish()
	check("엔터만 연타하면 지도 구매 보류",not s.mapped and room.coins == 15 and room.room_todo.has(room.room_pos))
	press(KEY_ENTER)
	offer()
	check("지도는 실제 방문과 별개", s.mapped and room.coins == 0 and room.visited == visits and room.room_map.look(room.room_lair.keys()[0]).lair)
	prepare("statue")
	press(KEY_SPACE)
	offer(false)
	check("선석이 없을 때는 복원하지 않는다", room.party[0].wis == 0 and room.room_todo.has(room.room_pos))
	room.mats.stone = 1
	press(KEY_SPACE)
	for i in 6: press(KEY_SPACE)
	press(KEY_RIGHT)
	press(KEY_ESCAPE)
	check("복원 선택 후 Esc로 취소",not s.active and room.mats.stone == 1 and room.party[0].wis == 0 and room.room_todo.has(room.room_pos))
	press(KEY_SPACE)
	offer()
	check("불상 복원", room.mats.stone == 0 and room.party[0].wis == 1)
	prepare("peddler")
	room.coins = 45
	press(KEY_SPACE)
	var it := s.wares
	for i in Items.BAG_N:
		room.bag.append(it.duplicate())
	offer(false)
	check("가득 찬 주머니로는 엽전을 쓰지 않는다", room.coins == 45 and room.room_todo.has(room.room_pos))
	room.bag.clear()
	press(KEY_SPACE)
	press(KEY_ESCAPE)
	press(KEY_SPACE)
	offer()
	check("같은 상품 구입", room.coins == 0 and room.bag.size() == 1 and is_same(it, room.bag[0]) and room.ui.mode == "gain")
	room.ui.close()
	prepare("buddha")
	room.coins = 10
	press(KEY_SPACE)
	for i in 7: press(KEY_SPACE)
	check("스페이스만 연타하면 시주 보류",room.coins == 10 and not room.party[0].buffs.has("bless") and room.room_todo.has(room.room_pos))
	press(KEY_SPACE)
	offer()
	check("시주", room.party[0].buffs.get("bless") == 1 and room.coins == 0)
	for event in ["woman", "woodcutter"]:
		prepare(event, true)
		check("전투 사건 기습 중복 방지", room.enc_next == -1)
		press(KEY_SPACE)
		finish()
		check("전투 시작", s.fighting and room.fight_view.fight.foes().size() == 2)
		if event == "woman":
			check("보호막 적용", room.fight_view.fight.hero().shield == 5 and not room.party[0].buffs.has("bless"))
		room.end_fight("won")
		var before := room.coins
		room.ui.close()
		check("승리 보상 뒤 대화", s.active and not room.room_todo.has(room.room_pos) and room.coins == before + (20 if event == "woodcutter" else 0))
		finish()
		await process_frame
	room.new_dungeon(85)
	check("새 던전 초기화", not s.active and not s.mapped and s.wares.is_empty())
	print("FAILS ", failures)
	quit(int(failures > 0))
