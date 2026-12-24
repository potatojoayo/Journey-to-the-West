extends "res://tests/field_event_test.gd"

func enter(place: String) -> void:
	room.room_pos = room.room_type.find_key(place)
	room.visited[room.room_pos] = true
	room.doors = room.doors_at(room.room_pos)
	room.regenerate(room.seed_at(room.room_pos))
	room.place_player(room.obj_cells.keys()[0] + Vector2i.DOWN)
	room.facing = 1
	room._place_camera()

func check_call(kind: String) -> void:
	var story := room.story
	story._process(.05)
	check(kind + " 첫 부름 중 이동 잠금", story.callout == story.CALLS[kind] and story.calling() and room.ui_blocking())
	story._process(1.)
	check(kind + " 부름 완료 후 상호작용", not story.calling() and not room.action_hint().is_empty())

func check_intro(key: Key) -> void:
	var s := room.story
	for i in s.lines.size():
		s._process(0.1)
		press(key)
		check("%s로 %s 대사 %d 전체 표시" % [OS.get_keycode_string(key), s.kind, i+1],
			s.active and s.page == i and s.typed == s._body().length() and room.ui.mode == "")
		press(key, true)
		check("키 반복으로 진행하지 않는다", s.active and s.page == i)
		press(key)
	check("마지막 대사 확인 뒤 메뉴로 이동", not s.active and room.ui.is_open())

func shrine() -> void:
	room.new_dungeon(85)
	enter("rest")
	check_call("shrine")
	press(KEY_SPACE)
	check("산신 첫 대화", room.story.active and room.story.kind == "shrine")
	check_intro(KEY_SPACE)
	check("산신각 메뉴", room.ui.mode == "shrine")

func run() -> void:
	room = load("res://scenes/room_design.tscn").instantiate()
	room.dungeon_seed = 85
	root.add_child(room)
	await process_frame
	var menu = room.ui.service
	var m: Dictionary = room.party[0]
	shrine()
	press(KEY_ENTER)
	check("체력 가득 차면 미사용", not menu.confirm and room.room_todo.has(room.room_pos))
	m.hp = 9
	press(KEY_ENTER)
	press(KEY_ESCAPE)
	check("휴식 확정 전 취소", m.hp == 9 and not menu.confirm)
	press(KEY_ENTER)
	press(KEY_SPACE)
	finish()
	check("휴식 한 번만", m.hp == 18 and not room.room_todo.has(room.room_pos) and not room.can_open_front())
	press(KEY_ENTER)
	check("완료 후 재사용 차단", room.ui.mode == "" and not room.story.active)
	shrine()
	m.sk.stretch = "AB"
	m.wis = 0
	press(KEY_DOWN)
	press(KEY_ENTER)
	press(KEY_ENTER)
	press(KEY_DOWN)
	press(KEY_SPACE)
	check("깨달음 부족 시 수련 불가", not menu.confirm and m.sk.stretch == "AB")
	m.wis = 1
	press(KEY_I)
	m.sk.stretch = "ABA"
	press(KEY_ESCAPE)
	check("주머니에서 연마를 끝낸 경우 기술 목록을 갱신", menu.page == "train" and menu.rows().is_empty())
	m.sk.stretch = "AB"
	press(KEY_ENTER)
	press(KEY_DOWN)
	press(KEY_ENTER)
	press(KEY_SPACE)
	finish()
	check("극의 B 연마, 주재료 면제", m.wis == 0 and m.sk.stretch == "ABB" and room.mats.is_empty())
	shrine()
	room.mats = {"iron":1,"seal":2}
	press(KEY_DOWN)
	press(KEY_DOWN)
	press(KEY_SPACE)
	press(KEY_SPACE)
	check("주재료만 교환", menu.rows() == ["stone","pill"])
	press(KEY_SPACE)
	press(KEY_ENTER)
	check("첫 교환", room.mats.iron == 0 and room.mats.stone == 1 and room.story.exchanges == 1)
	press(KEY_ESCAPE)
	enter("rest")
	press(KEY_ENTER)
	check("나중에 변환만 재개", not room.story.active and menu.page == "give")
	press(KEY_DOWN)
	press(KEY_SPACE)
	check("부재료만 교환", menu.rows() == ["feather","leaf","fang"])
	press(KEY_SPACE)
	press(KEY_SPACE)
	finish()
	check("두 번째 교환 후 종료", room.mats.seal == 1 and room.mats.feather == 1 and not room.room_todo.has(room.room_pos))
	enter("merchant")
	check_call("merchant")
	room.coins = 500
	press(KEY_ENTER)
	check("상인 첫 대화", room.story.active and room.story.kind == "merchant")
	check_intro(KEY_ENTER)
	await process_frame
	var stock := room.ui.stock
	check("구매 탭과 재고", menu.page == "buy" and stock.size() == 14 and stock.filter(func(it):return it.get("rar") == "r").size() == 3)
	menu.choose(6)
	room.items = {"herb":3,"peach":1}
	press(KEY_ENTER)
	press(KEY_SPACE)
	check("소모품 합계 제한", room.coins == 488 and room.items.herb == 4 and stock[6].left == 1)
	room.items.clear()
	press(KEY_SPACE)
	press(KEY_ENTER)
	check("약초 둘 구입 후 품절", room.coins == 476 and stock[6].left == 0)
	press(KEY_I)
	press(KEY_ESCAPE)
	check("주머니에서 복귀", menu.page == "buy" and menu.cursor == 6 and room.ui.mode == "shop")
	menu.choose(13)
	await process_frame
	var mat: String = stock[13].mat
	var n: int = room.mats.get(mat, 0)
	press(KEY_SPACE)
	check("주재료 구매", room.mats[mat] == n+1 and room.coins == 436)
	menu.choose(3)
	press(KEY_ENTER)
	check("희귀 장비 구입", room.bag.size() == 1 and room.coins == 366)
	press(KEY_RIGHT)
	press(KEY_ENTER)
	press(KEY_ESCAPE)
	check("판매 취소", room.bag.size() == 1 and room.coins == 366)
	press(KEY_ENTER)
	press(KEY_SPACE)
	check("판매 확정", room.bag.is_empty() and room.coins == 391)
	press(KEY_ESCAPE)
	enter("merchant")
	press(KEY_SPACE)
	check("상인 재방문 품절 유지", room.ui.mode == "shop" and is_same(room.ui.stock, stock) and stock[3].left == 0)
	room.ui.close()
	print("FAILS ", failures)
	quit(int(failures > 0))
