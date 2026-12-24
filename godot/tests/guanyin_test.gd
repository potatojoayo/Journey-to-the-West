extends SceneTree
## godot --headless --fixed-fps 60 --script tests/guanyin_test.gd
const Start := preload("res://scenes/guanyin.tscn")
var start
var fails := 0

func _initialize() -> void:
	call_deferred("_run")

func check(label: String, ok: bool) -> void:
	if not ok:
		fails += 1
	print("OK " if ok else "FAIL ",label)

func key(k: Key, down := true) -> void:
	var ev := InputEventKey.new()
	ev.keycode = k
	ev.pressed = down
	root.push_input(ev)

func tap(k: Key) -> void:
	key(k)
	key(k,false)

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func chat(temple) -> int:
	tap(KEY_SPACE)
	if temple.page != 0 or temple.lines == temple.LINES:
		return -1
	var id: int = temple.chats.last
	for i in temple.lines.size():
		if temple.page != i or temple._line_complete(): return -1
		tap(KEY_ENTER)
		if not temple._line_complete(): return -1
		tap(KEY_SPACE)
	return id if temple._can_talk() and temple.story_done else -1

func _run() -> void:
	start = Start.instantiate()
	root.add_child(start)
	current_scene = start
	await frames(3)
	check("시작은 관음원",ProjectSettings.get_setting("application/run/main_scene") == Start.resource_path)
	check("첫 위치",start.cell == Vector2i(0,2))
	check("처음에는 말풍선 숨김",start._call_alpha() == 0)
	tap(KEY_RIGHT)
	await frames(10)
	check("부름 전에 누른 이동은 예약되지 않음",start.cell == Vector2i(0,2) and start.queued == Vector2i.ZERO)
	start.time = start.CALL_START + start.CALL_RISE/2
	check("부드럽게 나타남",is_equal_approx(start._call_alpha(),0.5))
	key(KEY_DOWN)
	await frames(5)
	check("첫 대사 타이핑 중 이동 잠금",start._call_chars() > 0 and start._calling() and start.cell == Vector2i(0,2))
	await frames(22)
	check("첫 대사 완료 후 누르고 있던 방향으로 이동",not start._calling() and start.cell == Vector2i(0,3))
	for c in start.LAMPS + start.RUINS + [start.MONK]:
		check("장애물 %s" % c, not start.walkable(c))
	tap(KEY_ESCAPE)
	check("Esc로 도입부 생략 불가",not start.leaving)
	await frames(55)
	key(KEY_DOWN,false)
	tap(KEY_SPACE)
	tap(KEY_ENTER)
	check("대화 전에는 이동과 확인 키로 산문 통과 불가",start.cell == Vector2i(0,5) and not start.leaving)
	key(KEY_UP)
	await frames(55)
	key(KEY_UP,false)
	await frames(12)
	check("삼장에게 접근",start.cell == Vector2i(0,1))
	check("삼장의 부름과 말 걸기 동시 표시",start._call_alpha() == 1 and start._can_talk())
	tap(KEY_SPACE)
	check("대화 중에는 말 걸기 숨김",start.page == 0 and not start._can_talk())
	tap(KEY_ESCAPE)
	check("대화 중 Esc로 생략 불가",start.page == 0 and not start.leaving)
	tap(KEY_DOWN)
	await frames(4)
	check("대화 중 이동 잠금",start.cell == Vector2i(0,1))
	for i in start.LINES.size():
		check("타이핑 중 진행 표시 숨김",not start._line_complete())
		tap(KEY_ENTER if i%2 else KEY_SPACE)
		check("대사 완성 %d" % i, start.page == i and start._line_complete())
		tap(KEY_SPACE if i%2 else KEY_ENTER)
	check("대화 완료",start.page == -1 and start.story_done)
	check("첫 대화 뒤 말 걸기 다시 표시",start._can_talk())
	var first := chat(start)
	check("잡담을 끝내도 산문 개방 유지",first >= 0 and start.walkable(start.GATE))
	key(KEY_S)
	await frames(65)
	key(KEY_S,false)
	await frames(7)
	check("산문을 지나서도 자동으로 내려간다",start.leaving and start.cell.y > start.GATE.y and start.fade == 0)
	for i in 150:
		if start.fade > 0: break
		await frames(1)
	check("머리까지 화면 밖으로 나간 뒤 암전",start.fade > 0 and start.hero.get_global_transform_with_canvas().origin.y - 16*start.camera.zoom.y >= root.get_visible_rect().size.y)
	await frames(35)
	check("남쪽 산문에서 흑풍산 시작",current_scene is RoomDesign)
	if current_scene is RoomDesign:
		check("초기 상태 유지",current_scene.chapter_wins == 0 and current_scene.party[0].wis == 0 and current_scene.fight_view == null)
		await frames(45)
		var room: RoomDesign = current_scene
		var entry := room.door_at(room.NORTH) + Vector2i.UP
		check("북쪽은 산문 전용",room.doors.has(room.NORTH) and not room.room_dist.has(Vector2i.UP))
		check("진입 연출 후 남쪽을 보고 착지",room.player_cell == entry and room.facing == 0 and not room.descending and room.steps == 0)
		room.coins = 33
		var next := room.enc_next
		Input.action_press("ui_up")
		await frames(39)
		Input.action_release("ui_up")
		var temple = root.get_node_or_null("Guanyin")
		check("위로 걸어 관음원에 재진입",temple != null and not room.visible and not room.can_process())
		if temple:
			check("복귀하면 화면 아래에서 시작",temple.arriving and temple.hero.get_global_transform_with_canvas().origin.y > root.get_visible_rect().size.y)
			tap(KEY_SPACE)
			await frames(28)
			check("들어오는 도중에는 다시 나갈 수 없다",temple.arriving and not temple.leaving and temple.hero.get_global_transform_with_canvas().origin.y < root.get_visible_rect().size.y)
			for i in 150:
				if not temple.arriving: break
				await frames(1)
			check("대화 완료 상태로 산문 안에 도착",temple.story_done and temple.page == -1 and temple.cell == Vector2i(0,5))
			key(KEY_UP)
			await frames(54)
			key(KEY_UP,false)
			check("재방문 후 삼장과 다시 대화 가능",temple._can_talk() and temple.chats.last == first)
			var seen := [first]
			for i in 19:
				var id := chat(temple)
				if id < 0 or id in seen: break
				seen.append(id)
			check("왕복을 포함해 서로 다른 잡담 20개 진행",seen.size() == 20)
			var again := chat(temple)
			check("다음 묶음 첫 대화도 직전 대화와 다름",again >= 0 and again != seen.back())
			key(KEY_DOWN)
			for i in 80:
				if temple.cell.y == 5: break
				await frames(1)
			key(KEY_DOWN,false)
			await frames(10)
			tap(KEY_ENTER)
			for i in 240:
				await frames(1)
				if room.can_process() and not room.descending: break
			check("원래 흑풍산으로 복귀",room.visible and room.can_process() and room.camera.is_current() and room.player_cell == entry and not room.descending)
			check("소지금과 전투 진행 유지",room.coins == 33 and room.steps == 0 and room.enc_next == next)
			var d: int = room.doors_at(Vector2i.ZERO)[0]
			room.place_player(room.door_at(d))
			room.go_room(d, false)
			check("이웃 방에는 던전 통로만 생성",room.doors == room.doors_at(room.room_pos))
			room.place_player(room.door_at(room.OPP[d]))
			room.go_room(room.OPP[d], false)
			check("첫 방 재방문 시에도 관음원 길 유지",room.room_pos == Vector2i.ZERO and room.doors.has(room.NORTH) and room.walkable(entry))
	quit(fails)
