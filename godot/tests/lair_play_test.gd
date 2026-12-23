extends SceneTree
## 외부 입구에서 들어가 자동 입장 → 도주 → 재도전 → 처치 → 보상 → 재방문.
## OUT가 있으면 창에서 전장별로 화면도 저장한다.
var fails := 0
var out := OS.get_environment("OUT")
var room

func check(ok: bool, label: String) -> void:
	if not ok:
		print("FAIL ",label)
		fails += 1

func _initialize() -> void:
	create_timer(160.0,true,false,true).timeout.connect(func(): print("TIMEOUT"); quit(2))
	run()

func capture(key: String) -> void:
	if out.is_empty():
		return
	for i in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(key+".png"))

func press_action(key: Key = KEY_SPACE) -> void:
	var e := InputEventKey.new()
	e.pressed = true
	e.keycode = key
	room._unhandled_input(e)

func transition(inside: bool) -> void:
	check(room.iris.visible and (room.lair == null) == inside, "장면을 바꾸기 전 암전 시작")
	press_action(KEY_ESCAPE)
	press_action(KEY_TAB)
	var black := false
	var zoomed := false
	while room.iris.visible:
		if (room.lair != null) == inside and not black:
			black = room.iris.material.get_shader_parameter("closed") == 1.0
		var base: float = 1.0 if room.lair != null else room.ZOOMS[room.zoom_i]
		zoomed = zoomed or room.camera.zoom.x > base * 1.03
		await process_frame
	check(black and zoomed and room.look == null, "완전 암전 중 장소 변경 · 줌 · 입력 차단")
	check(room.camera.zoom.is_equal_approx(Vector2.ONE * (1.0 if inside else room.ZOOMS[room.zoom_i])), "출입 후 배율 복원")
	if inside:
		check(room.player_cell == room.Lair.ENTRY and room.hop_t < 0.0, "전환 종료 후 자동 이동")

func approach(skip := false) -> void:
	check(room.entering_lair() and room.action_hint() == "", "자동 이동 시작")
	press_action(KEY_ESCAPE)
	press_action(KEY_TAB)
	press_action(KEY_ENTER)
	check(room.entering_lair() and room.look == null, "입장 중 입력 차단")
	while room.fight_view == null:
		await physics_frame
	check(room.player_cell == room.Lair.START and room.fight_view.fight.hero().cell == room.Lair.START, "중앙 착지 후 개전")
	var view: FightView = room.fight_view
	view.intro_skip = skip
	var steady := true
	while view.busy:
		for enemy in view.fight.foes():
			var art = view.arts.get(enemy.id)
			if art == null or not art.sprite.is_visible_in_tree() or art.drop != 0.0 or art.position != room.foot(enemy.cell) or room.lair.guard.get(enemy.cell) != enemy.kind:
				steady = false
		await process_frame
	check(steady, "굴 전투 시작 내내 보스와 졸개가 원래 자리에 서 있다")

func run() -> void:
	room = load("res://scenes/room_design.tscn").instantiate()
	room.dungeon_seed = 85
	root.add_child(room)
	await process_frame
	for op in room.room_lair.keys() + [room.boss_pos]:
		if op != room.boss_pos and room.room_lair[op].site == 2:
			# 세 번째 굴부터는 방어 장비를 갖춘 상태로 전투와 화로 동작을 확인한다.
			var armor := Items.make(room.loot_rng, "r", "b")
			armor.lines = ["b_hp6", "b_def"]
			Items.wear(room.party[0], "b", armor)
		if op == room.boss_pos:
			# 최종전은 일반 전투로 5레벨을 채우고 방어에 1점 투자한 상태로 시험한다.
			var lead: Dictionary = room.party[0]
			while lead.lv < 5:
				room.gain_xp(lead, room.xp_need(lead.lv) - lead.xp)
			check(Items.raise(lead, "def"), "방어 투자")
		room.room_pos = op
		room.doors = room.doors_at(op)
		room.regenerate(room.seed_at(op))
		var gate: Vector2i = room.obj_cells.keys()[0]
		var outside := gate + Vector2i.DOWN
		room.place_player(outside)
		room.facing = 1
		var before := [room.steps,room.room_steps,room.enc_next,room.chapter_wins,room.coins]
		check(room.action_hint().contains("전투"), "입구 전투 예고")
		await capture("gate"+str(3 if op == room.boss_pos else room.room_lair[op].site))
		room._start_hop(Vector2i.UP)
		check(room.lair == null and room.player_cell == outside, "방향키만으로 입장하지 않는다")
		press_action()
		await transition(true)
		var site: int = room.lair.site
		print("굴 ", site)
		await capture("room"+str(site))
		await approach()
		await capture("fight"+str(site))
		var hero_hp: int = room.party[0].hp
		await room.fight_view.flee()
		await transition(false)
		await process_frame
		check(room.lair == null and room.player_cell == outside and room.party[0].hp == hero_hp-3, "도망")
		check(before == [room.steps,room.room_steps,room.enc_next,room.chapter_wins,room.coins], "바깥 상태 유지")
		room.facing = 1
		press_action(KEY_ENTER)
		await transition(true)
		await approach(true)
		var v: FightView = room.fight_view
		var f: Fight = v.fight
		var boss: Fight.Unit = f.units[1]
		check(boss.kind == Fight.BOSSES[site] and f.foes().size() == 4,"보스 배치")
		var warned := false
		var retreating := {}
		for action in 24:
			if room.fight_view == null:
				break
			var h := f.hero()
			var best := -9999.0
			var to := h.cell
			var aim := ""
			var direction := Vector2i.UP
			for c in f.reach(h):
				for enemy in f.foes():
					var dist := Fight.man(c, enemy.cell)
					var dir := Fight.away(c, enemy.cell)
					var stretch: bool = dist <= 4 and c + dir * dist == enemy.cell and f.stretch_ready(h) and f.first_staff_target(f.stretch_line(c, dir)) == enemy
					var skill := "stretch" if stretch else ("poke" if dist == 1 else "")
					var score := (1000.0 if skill != "" else 0.0) - dist * 2 - Fight.man(h.cell, c)
					if site == 3 and enemy.kind == "wolfkin":
						score += 80 # 흑풍동에서는 먼저 달려오는 늑대부터 처리한다.
					elif enemy == boss:
						score += 50
					if skill != "" and not f.stand_ok(enemy.cell + dir):
						score += 20
					if f.fire.has(c):
						score -= 30
					if score > best:
						best = score
						to = c
						aim = skill
						direction = dir
			if h.cell != to:
				await v._move_hero(to)
				check(room.player_cell == h.cell, "이동 연출")
			if aim == "":
				v._end_turn()
			else:
				v._set_aim(aim, direction)
				v._confirm()
			while room.fight_view != null and v.busy:
				if f.phase == "won":
					warned = warned or v.word_layer.words.any(func(w): return w.s == "도망쳐!")
					for enemy in f.foes():
						var art = v.arts.get(enemy.id)
						if art != null and art.gone and art.modulate.a < 1.0 and (art.position != room.foot(enemy.cell) or art.lift > 0):
							retreating[enemy.id] = true
				await process_frame
		check(warned == (not f.foes().is_empty()) and retreating.size() == f.foes().size(), "살아남은 졸개만 외침 뒤 흩어진다")
		print("라운드 ", f.turn, " ", f.phase, " 체력 ",f.hero().hp)
		check(f.phase=="won", "보스 처치")
		if f.phase!="won":
			quit(1)
			return
		await process_frame
		check(room.lair.cleared and room.fight_view == null,"승리")
		await capture("won"+str(site))
		if room.ui.mode == "result":
			press_action(KEY_ESCAPE)
		room.facing = 1
		if site != 3:
			room.place_player(room.Lair.CHEST + Vector2i.DOWN)
			await capture("hint"+str(site))
			check(room.action_hint() == "보물상자 열기" and room.can_open_front() and room.look_ok(room.Lair.CHEST), "굴 상자 접근")
			press_action()
			check(room.ui.mode == "pick" and room.ui.picks[0].opts.size() == 3, "상자 장비 셋")
			check(room.interaction_light.burst_time == 0.0 and not room.interaction_light.forging, "굴 상자 개봉 빛")
			var original: Array = room.ui.picks[0].opts.duplicate(true)
			await capture("chest"+str(site))
			press_action(KEY_ESCAPE)
			check(not room.lair.chest_taken, "취소하면 상자 유지")
			press_action(KEY_ENTER)
			check(room.ui.picks[0].opts == original, "다시 열어도 장비 고정")
			press_action(KEY_RIGHT)
			press_action(KEY_ENTER)
			check(room.bag.back() == original[1] and room.lair.chest_taken and not room.lair.claimed, "선택 장비만 지급")
			check(not room.can_open_front() and room.room_todo.has(op), "고유 보상은 남아 있다")
		var forge: bool = site != 3 and room.room_lair[op].prize == "forge"
		if forge:
			Items.wear(room.party[0], "w", Items.make(room.loot_rng, "m", "w"))
		room.place_player((room.Lair.ALTAR if site == 3 else room.Lair.GIFT) + Vector2i.DOWN)
		room.party[0].hp = 10
		press_action()
		if forge:
			check(room.ui.mode == "pick", "제련 장비 고르기")
			await capture("forge")
			press_action(KEY_ESCAPE)
			check(not room.lair.claimed, "제련 취소")
			press_action()
			press_action(KEY_KP_ENTER)
			check(room.interaction_light.burst_time == 0.0 and room.interaction_light.forging, "제련 성공 불꽃")
			check(room.party[0].eq.w.rar == "r" and room.ui.mode == "gain", "장착한 채 제련 완료")
			await capture("reforged")
			Items.wear(room.party[0], "w", null)
		check(room.lair.claimed,"보상 사용")
		if room.ui.is_open():
			room.ui.close()
		press_action(KEY_ESCAPE)
		await transition(false)
		room.set_zoom(1)
		room.facing = 1
		press_action()
		await transition(true)
		check(room.lair.cleared and room.lair.claimed and room.lair.chest_taken,"재방문")
		check(room.action_hint() == "굴 나가기", "재방문 출구 안내")
		await capture("exit"+str(site))
		room._start_hop(Vector2i.DOWN)
		check(room.lair != null and room.player_cell == room.Lair.ENTRY, "방향키만으로 나가지 않는다")
		press_action(KEY_SPACE if site == 0 else KEY_KP_ENTER)
		await transition(false)
		room.set_zoom(0)
		check(room.lair == null and room.player_cell == outside, "계단 귀환")
		room.party[0].hp = Items.max_hp(room.party[0])
		await process_frame
	check(room.chapter_wins == 4 and room.coins == 45 and room.bag.size() == 4, "승수 및 보상")
	print("FAILS ",fails)
	quit(fails)
