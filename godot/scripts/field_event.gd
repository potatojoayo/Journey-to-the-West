extends Control
## 사건은 방의 시드로 고정한다. 대사를 읽는 동안에는 지급하거나 비용을 떼지 않는다.
const Art := preload("res://scripts/field_event_art.gd")
const KINDS := ["woman", "earthgod", "woodcutter", "buddha", "peddler", "statue"]
const NAMES := {"woman":"길가의 여인", "earthgod":"토지신", "woodcutter":"묶인 나무꾼", "buddha":"버려진 절", "peddler":"수상한 행상인", "statue":"부서진 불상"}
const CALLS := {"woman":"나그네님! 요기 좀 하고 가세요!", "earthgod":"대성! 길을 찾으시오?", "woodcutter":"도와주세요! 여기요!", "buddha":"뎅… 뎅…", "peddler":"쉿! 진귀한 물건이 있소.", "statue":"…돌 틈에서 빛이 난다."}
const HINTS := {"woman":"따끈한 밥 냄새가 난다.", "earthgod":"엽전 15닢에 산길과 굴을 알려 준다.", "woodcutter":"밧줄에 묶여 있다. 근처에 요괴가 있을지도 모른다.", "buddha":"엽전 10닢을 시주하면 다음 전투에 보호막을 얻는다.", "peddler":"엽전 45닢에 고유 장비를 판다.", "statue":"선석 1개로 복원하면 깨달음을 얻는다."}
const HERO := "손오공"
const COST := {"earthgod":15, "buddha":10, "peddler":45}
const SPEED := 28.0
const GUARD := 5
var room
var active := false
var kind := ""
var lines := []
var page := 0
var typed := 0.0
var action := ""
var prompt := ""
var fighting := false
var aftermath := ""
var mapped := false
var wares := {}
var shrine_met := false
var exchanges := 0
var callout := ""
var anchor := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_NEAREST

func reset() -> void:
	active = false
	fighting = false
	aftermath = ""
	mapped = false
	if not room.party.is_empty():
		room.party[0].buffs.erase("bless")
	wares.clear()
	shrine_met = false
	exchanges = 0
	callout = ""
	queue_redraw()

func _rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([room.world_seed, room.room_pos, room.room_event.get(room.room_pos, "")])
	return rng

func ambush() -> bool:
	var event: String = room.room_event.get(room.room_pos, "")
	return room.room_todo.has(room.room_pos) and event in ["woman", "woodcutter"] and _rng().randf() < (0.33 if event == "woman" else 0.5)

func _show(rows: Array, next := "", label := "") -> void:
	lines = rows
	action = next
	prompt = label
	page = 0
	typed = 0.0
	active = true
	callout = ""
	room.held.clear()
	room.queued = Vector2i.ZERO
	room.bubbles.dismiss()
	room._refresh_hud()
	queue_redraw()

func _close() -> void:
	active = false
	room._refresh_hud()
	queue_redraw()

func visit(place: String) -> void:
	kind = place
	if place == "merchant":
		if room.shops.has(room.room_pos):
			room.ui.open_shop(room.shops[room.room_pos])
			return
		_show([["떠돌이 상인", "아이고, 이게 누구십니까! 천궁을 뒤집어 놓으셨다는 그 대성 아니십니까?"],
			[HERO, "내 이름을 아는 걸 보니 얘기가 빠르겠군. 좀 깎아 주게."],
			["떠돌이 상인", "이름은 이름이고 장사는 장사지요. 자, 골라 보십시오!"]], "trade", "거래하기")
	elif not room.room_todo.has(room.room_pos):
		room.bubbles.mutter("산신께 신세를 톡톡히 졌군.")
	elif shrine_met:
		room.ui.open_shrine()
	else:
		_show([["산신", "먼 길을 오셨구려, 대성. 이 늙은이가 한 가지는 도와드릴 수 있소이다."],
			[HERO, "오호라, 마침 잘 만났군! 여의봉 좀 내려놓고 얘기해 볼까?"],
			["산신", "기운을 보충하셔도 좋고, 재주를 갈고닦아도 좋소. 재료를 바꿔 드릴 수도 있지."]], "shrine", "부탁 고르기")


func shrine_done(message: String) -> void:
	kind = "shrine"
	_finish([["산신", message], [HERO, "고맙소, 산신! 이 은혜는 잊지 않으리다."]])


func begin(event: String) -> void:
	kind = event
	var npc: String = NAMES[kind]
	if not room.room_todo.has(room.room_pos):
		return
	match kind:
		"woman":
			var rows := [[npc, "나그네님, 잠깐만요! 산을 넘으시려면 든든히 드셔야죠."], [HERO, "허, 갓 지은 밥이로군. 그런데 이 깊은 산에 웬 밥장수요?"]]
			if ambush():
				rows.append([npc, "장사라뇨. 오늘은 제가… 원숭이 고기를 먹을 차례인걸요!"])
				rows.append([HERO, "하하! 치맛자락 밑에 꼬리부터 감추고 덤비시지!"])
				_show(rows, "fight", "요괴와 싸우기")
			else:
				rows.append([npc, "절에 공양을 올리고 내려오는 길이에요. 한 덩이 드세요."])
				_show(rows, "heal", "주먹밥 먹기 · 체력 +8")
		"woodcutter":
			var rows := [[npc, "도와주세요! 산에 나무하러 왔다가 그만…"], [HERO, "꽁꽁도 묶어 놨군. 이 몸이 한 번에 풀어 주마."]]
			if ambush():
				rows.append([npc, "조심해요! 저 바위 뒤에 아직 두 놈이 숨어 있어요!"])
				_show(rows, "fight", "요괴 둘과 싸우기")
			else:
				rows.append([npc, "놈들이 떠난 지 얼마 안 됐어요. 어서 이 줄 좀…"])
				_show(rows, "rescue", "밧줄 풀기")
		"earthgod":
			_show([[npc, "대성, 또 이리로 오셨구려. 저 대나무는 아까도 지나치셨소."], [HERO, "길이 다 똑같이 생겼잖소! 영감, 아는 길이 있으면 좀 그려 주시오."], [npc, "산길이며 숨은 굴까지 짚어 드리리다. 붓값으로 열다섯 닢만 주시오."]], "map", "산길 지도 받기")
		"buddha":
			_show([[HERO, "중도 없고 바람도 없는데 종이 울리네?"], ["시주함의 글귀", "한 닢에 한 번 울리니, 열 번 울리면 산길의 액을 막으리라."], [HERO, "이 종이 나 대신 한 대 맞아 준단 말이지?"]], "pray", "시주하기 · 다음 전투 보호막 +5")
		"statue":
			_show([[HERO, "이런, 불상이 두 동강 났잖아."], ["희미한 목소리", "돌과 돌 사이에… 신령한 돌 하나를 끼워다오."], [HERO, "선석 말인가? 그거라면 금이 간 자리에도 꼭 맞겠군."]], "repair", "복원하기 · 선석 1개 → 깨달음 +1")
		"peddler":
			if wares.is_empty():
				wares = Items.make(_rng(), "u", "", "wukong", Items.tier(room.party[0].lv))
			_show([[npc, "쉿, 소문내지 마시오. 흑풍동에서 딱 하나 들고 나온 물건이오."], [HERO, "그 곰 녀석 눈을 피해? 어디, 보따리 좀 풀어 보시오."], [npc, "고유 %s · %s\n%s" % [Items.SLOT_NAME[wares.s], Items.label(wares), "  ·  ".join(Items.lines_of(wares))]]], "buy", "구입하기")

func _change_art(done: bool) -> void:
	room.obj_sprite.texture = Art.texture(kind, done)
	if room.obj_sprite.has_meta("refl"):
		room.obj_sprite.get_meta("refl").texture = room.obj_sprite.texture


func _finish(rows: Array, next := "") -> void:
	room.room_todo.erase(room.room_pos)
	room.icon_known[room.room_pos] = true
	_change_art(true)
	_show(rows, next)

func _rescue() -> void:
	room.coins += 20
	_finish([["나무꾼", "휴, 살았다! 마을로 내려가면 오늘 이야기를 꼭 전하겠습니다."], ["나무꾼", "이건 오늘 장작을 팔아 번 돈입니다. 받아 주세요.  ·  엽전 +20"]])

func battle_ended(how: String) -> void:
	if not fighting:
		return
	fighting = false
	if how == "won":
		aftermath = kind
	elif how == "fled" and kind == "woman":
		_change_art(false)

func after_rewards() -> void:
	if aftermath.is_empty():
		return
	kind = aftermath
	aftermath = ""
	if kind == "woodcutter":
		_rescue()
	else:
		_finish([[HERO, "밥은 온데간데없고 털만 한 줌 남았군. 어쩐지 비린내가 나더라니!"]])

func _apply() -> void:
	var m: Dictionary = room.party[0]
	var cost: int = COST.get(kind, 0)
	if action in ["map", "pray", "buy"]:
		if room.coins < cost:
			_show([[HERO, "엽전이 %d닢 모자라네. 더 모아서 오자." % (cost - room.coins)]])
			return
		if action == "buy" and room.bag.size() >= Items.BAG_N:
			_show([[HERO, "주머니가 가득 찼군. 자리를 좀 비우고 오자."]])
			return
		room.coins -= cost
	match action:
		"trade":
			_close()
			room.shops[room.room_pos] = Items.shop_stock(room.loot_rng, m.lv)
			room.ui.open_shop(room.shops[room.room_pos])
		"shrine":
			_close()
			shrine_met = true
			room.ui.open_shrine()
		"fight":
			_close()
			fighting = true
			if kind == "woman":
				_change_art(true)
			room.start_fight()
		"rescue":
			_rescue()
		"heal":
			var n := Items.heal(m, 8)
			if n == 0:
				_show([[HERO, "지금은 배가 부르니 이따 들르겠소!"]])
			else:
				_finish([[HERO, "껄껄, 산해진미가 따로 없구려! 잘 먹었소.  ·  체력 +%d" % n]])
		"map":
			mapped = true
			room.full_map.queue_redraw()
			_finish([["토지신", "여기 갈림길에 먹으로 표시해 뒀소. 굴을 찾거든 지도부터 펼쳐 보시오.  ·  M 지도"]])
		"pray":
			m.buffs.bless = 1
			_finish([["종소리", "뎅… 마지막 울림이 가슴에 남았다.  ·  다음 전투 보호막 +5"]])
		"repair":
			if room.mats.get("stone", 0) < 1:
				_show([[HERO, "선석이 없군. 하나 구해 와야겠어."]])
				return
			room.mats.stone -= 1
			m.wis += 1
			_finish([[HERO, "돌을 하나 끼웠을 뿐인데 내 마음까지 고요해지는군.  ·  깨달음 +1"]])
		"buy":
			room.store_gear(wares)
			_finish([["수상한 행상인", "거래는 끝났소. 곰이 묻거든 나를 본 적이 없다고 하시오!"]], "receipt")
		"receipt":
			_close()
			room.ui.open_gain([wares], "행상인에게 구입했다")
		_:
			_close()

func _body() -> String:
	return lines[page][1]

func handle(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	var key: Key = e.keycode if e.keycode != KEY_NONE else e.physical_keycode
	if key == KEY_ESCAPE and room.room_todo.has(room.room_pos):
		_close()
		return
	if key not in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		return
	# 타이핑 중에는 마지막 대사도 완성만 한다. 거래·전투 등은 다음 입력에서 실행한다.
	if typed < _body().length():
		typed = _body().length()
		queue_redraw()
		return
	if page + 1 < lines.size():
		page += 1
		typed = 0.0
	else:
		_apply()
	queue_redraw()

func _process(delta: float) -> void:
	if active:
		if typed < _body().length():
			typed = minf(_body().length(), typed + delta * SPEED)
			queue_redraw()
		return
	var before := callout
	callout = ""
	if room.room_event.has(room.room_pos) and room.room_todo.has(room.room_pos) and is_instance_valid(room.obj_sprite) \
			and room.lair == null and not room.shade_paused() and not room.iris.visible and room.action_hint().is_empty():
		var event: String = room.room_event[room.room_pos]
		var foot: Vector2 = room.obj_sprite.get_global_transform_with_canvas().origin
		var dist: Vector2i = room.obj_cells.keys()[0] - room.player_cell
		if dist.length_squared() <= 144:
			callout = CALLS[event]
			anchor = (foot - Vector2(0, (Art.ROWS[event].size() + 2) * room.obj_sprite.get_global_transform_with_canvas().get_scale().y)).round()
	if before != "" or callout != "":
		queue_redraw()

func _draw() -> void:
	if active:
		_dialog()
	elif callout != "":
		var font := get_theme_default_font()
		var w := ceilf(font.get_string_size(callout, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x) + 18
		var p := Vector2(clampf(anchor.x - w/2, 10, size.x - w - 10), clampf(anchor.y - 30, 54, size.y - 76)).round()
		var gold: Color = room.pcol(7)
		FightView.draw_box(self, Rect2(p, Vector2(w, 23)), Color(room.pcol(0), 0.78), gold, 1)
		PartyUI.text(self, font, p + Vector2(9, 16), callout, 11, room.pcol(4))
		var tip := Vector2(clampf(anchor.x, p.x + 7, p.x + w - 7), p.y + 23)
		var d := Vector2.DOWN
		if anchor.x < p.x or anchor.x > p.x + w:
			d = Vector2.LEFT if anchor.x < p.x else Vector2.RIGHT
			tip = p + Vector2(0 if d.x < 0 else w, 11)
		elif anchor.y < p.y:
			tip.y = p.y
			d = Vector2.UP
		for i in 3:
			var half := (3 - i) * 2
			var extent := Vector2(half, 1) if d.x == 0 else Vector2(1, half)
			draw_rect(Rect2(tip + d * (2*i + 1) - extent, extent * 2), gold)

func _dialog() -> void:
	var font := get_theme_default_font()
	var who: String = lines[page][0]
	var hero := who == HERO
	var fg: Color = room.pcol(4)
	var accent: Color = room.pcol(3 if hero else 7)
	var soft := FightView.head_col(room)
	var w := minf(600, size.x - 32)
	var parts := PackedStringArray()
	for line in _body().split("\n"):
		parts.append_array(PartyUI.wrap_text(font, line, 11, w - 122))
	var height := 120 + maxi(0, parts.size() - 2) * 16
	var o := Vector2(floorf((size.x - w)/2), size.y - height - 18)
	var base := Color(room.pcol(0), 0.96)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.23))
	FightView.draw_box(self, Rect2(o, Vector2(w, height)), base, room.pcol(2), 1)
	var portrait := Rect2(o + Vector2(12, 10), Vector2(68, 68))
	draw_rect(portrait, Color(room.pcol(1), 0.68))
	if hero:
		draw_texture_rect(room.ui._portrait("wukong"), portrait.grow(-2), false)
	else:
		var rows := Art.rows("spirit" if kind == "shrine" else kind, not room.room_todo.has(room.room_pos))
		if kind == "merchant":
			rows = rows.slice(1, 19)
		PartyUI.icon(self, portrait.get_center() - (Vector2(rows[0].length(), rows.size()) * 1.5).floor(), rows, 3, room)
	PartyUI.text(self, font, o + Vector2(96, 24), who, 11, accent)
	PartyUI.text(self, font, o + Vector2(w - 18, 24), "%d / %d" % [page+1, lines.size()], 10, soft, 2)
	var left := int(typed)
	for i in parts.size():
		if left <= 0:
			break
		PartyUI.text(self, font, o + Vector2(96, 47 + i*16), parts[i].left(left), 11, fg)
		left -= parts[i].length() + 1
	var y := height - 13
	draw_rect(Rect2(o + Vector2(14, height - 32), Vector2(w - 28, 1)), room.pcol(1))
	var last := page == lines.size() - 1
	var label := "다음" if not last else ("닫기" if action != "receipt" else "장비 확인")
	if typed < _body().length():
		label = "대사 전부 보기"
	elif last and prompt != "":
		label = prompt
		if action == "heal":
			label += " (현재 %d/%d)" % [room.party[0].hp, Items.max_hp(room.party[0])]
		elif action == "repair":
			label += " (보유 %d개)" % room.mats.get("stone", 0)
		if COST.has(kind):
			label += " · %d닢 (보유 %d닢)" % [COST[kind], room.coins]
	if room.room_todo.has(room.room_pos):
		PartyUI.text(self, font, o + Vector2(16, y), "Esc  나중에", 10, soft)
	var x := w - 16 - font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	FightView.draw_key(self, Rect2(o + Vector2(x - 86, y - 12), Vector2(78, 16)), fg, "Space / Enter", font, 9, room.pcol(0), false, 1)
	PartyUI.text(self, font, o + Vector2(x, y), label, 10, accent)
