extends RefCounted
## 거래와 산신각의 공통 목록. 주머니에 다녀오면 현재 페이지와 선택을 유지한다.
const PAGE_ROWS := 14
const ACTIONS := ["휴식", "수련", "변환"]
const SHRINE_ICONS := ["peach", "mat:wis", "mat:stone"]
var ui: PartyUI
var room: RoomDesign
var page := ""
var cursor := 0
var scroll := 0
var confirm := false
var source := ""
var source_level := 0
var previous := 0
var targets := []
var font: Font
var origin: Vector2

func _init(owner: PartyUI) -> void:
	ui = owner
	room = ui.room

func show(next: String, at := 0) -> void:
	page = next
	scroll = 0
	confirm = false
	choose(at)
	targets.clear()

func resume() -> void:
	# 주머니에서 기술창으로 이동해 다른 갈래를 연마하거나 재료를 써 버렸을 수 있다.
	if page == "branch" and Skills.level(room.party[0], source) != source_level:
		show("train", previous)
	elif page == "take" and room.mats.get(source, 0) <= 0:
		show("give", previous)
	else:
		show(page, cursor)


func choose(at: int) -> void:
	cursor = clampi(at, 0, maxi(0, rows().size() - 1))
	scroll = clampi(scroll, maxi(0, cursor - PAGE_ROWS + 1), cursor)
	ui.msg = ""
	ui.queue_redraw()

func rows() -> Array:
	var m: Dictionary = room.party[0]
	match page:
		"buy": return ui.stock
		"sell": return room.bag
		"shrine": return ACTIONS
		"train":
			var ids: Array = [Skills.SIG] + m.acts
			return ids.filter(func(id): return Skills.main_of(id) != "" and Skills.level(m, id) < 3)
		"branch": return Skills.BRANCHES
		"give":
			return (Skills.MAINS + Skills.SUBS).filter(func(id): return room.mats.get(id, 0) > 0)
		"take":
			var group: Array = Skills.MAINS if source in Skills.MAINS else Skills.SUBS
			return group.filter(func(id): return id != source)
	return []

func back() -> void:
	if confirm:
		confirm = false
		ui.msg = ""
	elif page == "branch":
		show("train", previous)
	elif page == "take":
		show("give", previous)
	elif page == "train":
		show("shrine", 1)
	elif page == "give" and room.story.exchanges == 0:
		show("shrine", 2)
	else:
		ui.close()

func handle(key: Key, d: Vector2i, echo: bool) -> void:
	if not echo and key in [KEY_ESCAPE, KEY_TAB]:
		back()
	elif not echo and key in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		accept()
	elif not confirm:
		if d.y != 0:
			choose(cursor + d.y)
		elif (d.x != 0 or key in [KEY_LEFT, KEY_RIGHT]) and ui.mode == "shop" and not echo:
			show("sell" if page == "buy" else "buy")
		elif key == KEY_I and not echo:
			ui._return_service = true
			ui.open_bag()

func click(pos: Vector2) -> void:
	for hit in targets:
		if hit.rect.has_point(pos):
			match hit.kind:
				"row": choose(hit.index)
				"tab": show(hit.index)
				"key": handle(hit.index, Vector2i.ZERO, false)
			ui.queue_redraw()
			return

func _block(it: Dictionary) -> String:
	if it.get("left", 1) <= 0:
		return "품절된 물건이다."
	if room.coins < Items.price(it):
		return "엽전이 %d닢 모자란다." % (Items.price(it) - room.coins)
	if it.has("rar") and room.bag.size() >= Items.BAG_N:
		return "장비 주머니가 가득 찼다."
	if it.has("cons") and Items.count(room.items) >= Items.ITEM_N:
		return "소모품은 모두 합쳐 %d개까지 들 수 있다." % Items.ITEM_N
	return ""

func _buy(it: Dictionary) -> void:
	ui.msg = _block(it)
	if ui.msg != "":
		return
	var price := Items.price(it)
	room.coins -= price
	if it.has("cons"):
		room.items[it.cons] = int(room.items.get(it.cons, 0)) + 1
		room.unseen_items.append(it.cons)
	elif it.has("mat"):
		room.mats[it.mat] = int(room.mats.get(it.mat, 0)) + 1
	else:
		room.store_gear(it.duplicate(true))
	it.left = int(it.get("left", 1)) - 1
	ui.msg = "%s 구입  ·  엽전 -%d" % [_name(it), price]
	room._refresh_hud()

func accept() -> void:
	var list := rows()
	if cursor >= list.size():
		return
	var picked = list[cursor]
	match page:
		"buy":
			_buy(picked)
		"sell":
			if not confirm:
				confirm = true
				ui.msg = "이 장비를 %d닢에 팔까?" % Items.sell_price(picked)
				return
			confirm = false
			room.coins += Items.sell_price(picked)
			ui._seen_gear(picked)
			room.bag.remove_at(cursor)
			choose(cursor)
			ui.msg = "%s 판매  ·  엽전 +%d" % [picked.name, Items.sell_price(picked)]
			room._refresh_hud()
		"shrine", "train", "branch", "give", "take":
			_shrine(picked)

func _shrine(picked: String) -> void:
	var m: Dictionary = room.party[0]
	if not room.room_todo.has(room.room_pos):
		return
	if page in ["give", "train"]:
		previous = cursor
		source = picked
		source_level = Skills.level(m, source) if page == "train" else 0
		show("take" if page == "give" else "branch")
		return
	if page == "shrine":
		if picked == "수련":
			show("train")
			return
		if picked == "변환":
			show("give")
			return
		if m.hp >= Items.max_hp(m):
			ui.msg = "이미 체력이 가득 찼다."
			return
	if page == "branch" and m.wis < 1:
		ui.msg = "수련하려면 깨달음 1개가 필요하다."
		return
	if not confirm:
		confirm = true
		ui.msg = {"shrine":"휴식을 취할까?", "take":"이대로 재료를 변환할까?", "branch":"이 갈래로 연마할까?"}[page]
		return
	var reply := ""
	match page:
		"shrine":
			var hp := Items.heal(m, roundi(Items.max_hp(m) * 0.3))
			reply = "안색이 한결 낫구려. 남은 길도 조심히 가시오.  ·  체력 +%d" % hp
		"branch":
			var lv := Skills.level(m, source)
			if not Skills.learn(m, {"t":"up","id":source}, picked):
				return
			m.wis -= 1
			reply = "벌써 요령을 터득하셨군!  ·  %s  %d%s 연마" % [Skills.DEFS[source].name, lv + 1, picked]
		"take":
			if room.mats.get(source, 0) < 1 or room.story.exchanges >= 2:
				return
			room.mats[source] -= 1
			room.mats[picked] = int(room.mats.get(picked, 0)) + 1
			room.story.exchanges += 1
			var receipt := "%s -1  ·  %s +1" % [Skills.MAT_NAME[source], Skills.MAT_NAME[picked]]
			if room.story.exchanges == 1:
				show("give")
				ui.msg = receipt + "  ·  한 번 더 변환할 수 있다."
				room._refresh_hud()
				return
			reply = "자, 여기 있소. 요긴하게 쓰시게.  ·  " + receipt
	ui.close()
	room.story.shrine_done(reply)

func _name(it: Dictionary) -> String:
	if it.has("mat"):
		return Skills.MAT_NAME[it.mat]
	if it.has("cons"):
		return Items.CONS[it.cons].name
	return Items.label(it)

func _icon(it: Dictionary) -> String:
	if it.has("mat"):
		return "mat:" + it.mat
	if it.has("cons"):
		return it.cons
	return PartyUI.gear_key(it)

func _text(x: float, y: float, value: String, tone := 4, align := 0, size := 11) -> void:
	var color := FightView.head_col(room) if tone == -1 else room.pcol(tone)
	PartyUI.text(ui, font, origin + Vector2(x, y), value, size, color, align)

func _lines(y: float, value: String, tone := 4) -> float:
	for line in PartyUI.wrap_text(font, value, 11, 352):
		_text(352, y, line, tone)
		y += 17
	return y

func _rect(x: int, y: int, w: int, h: int) -> Rect2:
	return Rect2(origin + Vector2(x, y), Vector2(w, h))

func _target(rect: Rect2, kind: String, index) -> void:
	targets.append({"rect":rect, "kind":kind, "index":index})

func _button(x: int, width: int, key: Key, cap: String, label: String, enabled := true) -> void:
	var r := _rect(x, 364, width, 38)
	ui._reward_button(r, key, cap, label, enabled)
	if enabled and key != KEY_NONE:
		_target(r, "key", key)

func draw() -> void:
	font = ui.get_theme_default_font()
	origin = ui._origin()
	var shop := ui.mode == "shop"
	var m: Dictionary = room.party[0]
	targets.clear()
	ui._reward_btns.clear()
	var list := rows()
	if cursor >= list.size():
		cursor = maxi(0, list.size() - 1)
		scroll = maxi(0, cursor - PAGE_ROWS + 1)
	var current = null if list.is_empty() else list[cursor]
	FightView.draw_box(ui, _rect(0, 0, 728, 404), room.pcol(0).lerp(room.pcol(1), 0.2), room.pcol(2), 1)
	ui._bracket(_rect(0, 0, 728, 404), room.pcol(7))
	ui.draw_rect(_rect(332, 12, 1, 307), room.pcol(1))
	ui.draw_rect(_rect(12, 41, 704, 1), room.pcol(1))
	ui.draw_rect(_rect(2, 364, 724, 38), room.pcol(1))
	_text(352, 26, "떠돌이 상인" if shop else "산신각", 7)
	if shop:
		_text(706, 26, "엽전 %d닢" % room.coins, 7, 2)
		for i in 2:
			var tab := "buy" if i == 0 else "sell"
			var r := _rect(12 + 154*i, 8, 154, 32)
			if tab == page:
				ui.draw_rect(r, room.pcol(1))
				ui.draw_rect(Rect2(r.position.x, r.end.y - 2, 154, 2), room.pcol(3))
			_text(89 + 154*i, 28, "구매" if i == 0 else "판매", 4 if tab == page else -1, 1)
			if not confirm:
				_target(r, "tab", tab)
	else:
		_text(22, 26, {"shrine":"산신의 도움", "train":"수련할 기술", "branch":"연마할 갈래", "give":"내어 줄 재료", "take":"받을 재료"}[page])
		_text(706, 26, "체력 %d/%d    깨달음 %d" % [m.hp, Items.max_hp(m), m.wis], -1, 2)
	var top := 49
	if page == "shrine":
		PartyUI.icon(ui, origin + Vector2(101, 65), room.FieldEvent.Art.ROWS.shrine, 4, room)
		top = 204
	var step := 22 if shop or list.size() > 8 else (46 if page == "shrine" else 38)
	for i in range(scroll, mini(list.size(), scroll + PAGE_ROWS)):
		var r := _rect(12, top + (i - scroll)*step, 306, step)
		if i == cursor:
			ui.draw_rect(r, room.pcol(1))
			ui._bracket(r, FightView.cursor_col(room))
		if not confirm:
			_target(r, "row", i)
		_row(i, list[i], r)
	if list.size() > PAGE_ROWS:
		var h := floori(300.0 * PAGE_ROWS / list.size())
		ui.draw_rect(_rect(322, 50, 2, 300), room.pcol(1))
		ui.draw_rect(_rect(322, 50 + roundi((300.0-h)*scroll/(list.size()-PAGE_ROWS)), 2, h), room.pcol(2))
	if current == null:
		_text(165, 99, "목록이 비어 있다.", -1, 1)
		_lines(90, {"sell":"주머니에 보관한 장비만 팔 수 있다.", "give":"변환할 재료가 없다.", "train":"연마할 수 있는 기술이 없다."}.get(page, "남은 물건이 없다."), -1)
	elif shop:
		_goods(current)
	else:
		_blessing(current)
	ui.draw_rect(_rect(344, 323, 370, 1), room.pcol(1))
	_text(528, 347, ui.msg if ui.msg != "" else _hint(current), 7 if ui.msg != "" else -1, 1, 10)
	_button(2, 134, KEY_ESCAPE, "Esc", "취소" if confirm else "돌아가기")
	if not confirm:
		_button(136, 162, KEY_NONE, "↑↓", "고르기")
		if shop:
			_button(298, 134, KEY_LEFT, "←→", "구매 / 판매")
		_button(432, 100, KEY_I, "I", "주머니")
	var verb: String = {"buy":"구매", "sell":"판매", "branch":"연마", "take":"변환"}.get(page, "선택")
	if confirm:
		verb = "확정"
	elif current != null and page == "buy" and current.get("left", 1) == 0:
		verb = "품절"
	_button(532, 194, KEY_SPACE, "Space / Enter", verb, current != null and verb != "품절")

func _row(i: int, it, rect: Rect2) -> void:
	var y := rect.get_center().y - origin.y + 4
	var pos := rect.position + Vector2(8, rect.size.y/2 - 7)
	var m: Dictionary = room.party[0]
	if ui.mode == "shop":
		var sold: bool = it.get("left", 1) == 0
		var cost := Items.price(it) if page == "buy" else Items.sell_price(it)
		var tone := PartyUI.rar_slot(it.get("rar", "m"))
		ui._item_icon(pos, _icon(it), 2, sold, it.get("rar",""))
		var group := "장비" if it.has("rar") else ("재료" if it.has("mat") else "소모품")
		_text(42, y, group, -1, 0, 10)
		_text(85, y, _name(it) + (" ×%d" % it.left if it.get("left", 1) > 1 else ""), -1 if sold else tone, 0, 10)
		var price := ("+" if page == "sell" else "") + str(cost)
		_text(308, y, "품절" if sold else price, -1 if sold else (6 if page == "buy" and cost > room.coins else 7), 2, 10)
		return
	match page:
		"shrine":
			ui._item_icon(pos, SHRINE_ICONS[i], 2)
			_text(50, y, it)
			_text(306, y, ["체력 30% 회복", "기술 한 단계 연마", "같은 분류끼리 교환"][i], -1, 2, 10)
		"train":
			var icon := FightView.skill_rows(it)
			PartyUI.icon(ui, pos + Vector2.ONE * (7 - icon.size()), icon, 2, room)
			_text(50, y, Skills.DEFS[it].name)
			_text(306, y, Skills.tier(Skills.level(m, it)), -1, 2)
		"branch":
			var pair: Array = Skills.DEFS[source].up[Skills.level(m, source)]
			_text(24, y, it, 7)
			_text(50, y, pair[i*2])
		"give", "take":
			ui._item_icon(pos, "mat:" + it, 2)
			_text(50, y, Skills.MAT_NAME[it])
			_text(306, y, "%s  ·  %d개" % ["주재료" if it in Skills.MAINS else "부재료", room.mats.get(it, 0)], -1, 2, 10)

func _hint(current) -> String:
	if current == null:
		return ""
	match page:
		"sell": return "판매하면 엽전 %d닢을 받는다." % Items.sell_price(current)
		"buy":
			var why := _block(current)
			return why if why != "" else "구매 후 엽전 %d닢" % (room.coins - Items.price(current))
		"train", "branch": return "깨달음 1개 소모  ·  주재료 면제"
		"give", "take":
			return "변환을 시작하면 휴식과 수련은 이용할 수 없다." if room.story.exchanges == 0 else "남은 변환 1회  ·  나중에 다시 와도 된다."
	return "산신의 도움은 한 가지만 받을 수 있다."

func _goods(it: Dictionary) -> void:
	if it.has("rar"):
		ui._item_icon(origin + Vector2(354, 65), _icon(it), 4, false, it.rar)
		_text(404, 75, it.name, PartyUI.rar_slot(it.rar), 0, 14)
		ui._gear_text(it, font, origin + Vector2(404, 95), ui._gear_sub(it), 10, FightView.head_col(room))
		_effects(it, 120)
		ui.draw_rect(_rect(352, 177, 354, 1), room.pcol(1))
		var eq = ui._equipped_for(it)
		_text(352, 199, "착용 중  ·  " + Items.SLOT_NAME[it.s], -1)
		if eq == null:
			_text(352, 229, "착용 중인 장비가 없다.", -1)
		else:
			ui._item_icon(origin + Vector2(354, 211), PartyUI.gear_key(eq), 3, false, eq.rar)
			_text(392, 227, Items.label(eq) + "  ·  " + Items.RAR_NAME[eq.rar], PartyUI.rar_slot(eq.rar))
			_effects(eq, 251)
		return
	ui._item_icon(origin + Vector2(354, 68), _icon(it), 5)
	_text(408, 82, _name(it), 7, 0, 14)
	if it.has("cons"):
		_text(408, 102, "보유 %d개  ·  소모품 %d/%d" % [room.items.get(it.cons, 0), Items.count(room.items), Items.ITEM_N], -1)
		_text(352, 150, Items.usage(it.cons), 3)
		_lines(180, Items.CONS[it.cons].desc)
	else:
		_text(408, 102, "%s  ·  보유 %d개" % ["주재료" if it.mat in Skills.MAINS else "부재료", room.mats.get(it.mat, 0)], -1)
		_recipes(it.mat, 143, it.get("left", 1) > 0)

func _effects(it: Dictionary, y: int) -> void:
	var lines := Items.lines_of(it)
	var colors := Items.line_rars(it)
	for i in lines.size():
		for line in PartyUI.wrap_text(font, lines[i], 10, 340):
			_text(358, y, line, PartyUI.rar_slot(colors[i]), 0, 10)
			y += 14

func _recipes(mat: String, y: int, adding: bool) -> void:
	var m: Dictionary = room.party[0]
	var mats := room.mats.duplicate()
	if adding:
		mats[mat] = int(mats.get(mat, 0)) + 1
	if page == "take":
		mats[source] -= 1
	_text(352, y, "관련 기술", -1)
	_text(706, y, "획득 후  ·  깨달음 %d" % m.wis if adding else "현재  ·  깨달음 %d" % m.wis, -1, 2, 10)
	y += 22
	for group in Skills.train_groups(m):
		for o in group[1]:
			if mat not in Skills.cost_of(m, o):
				continue
			var def: Dictionary = Skills.PASSIVES[o.id] if o.t == "pas" else Skills.DEFS[o.id]
			var state: String = Skills.check(m, mats, o).state
			if state == "done":
				continue
			var note := "연마 가능" if o.t == "up" else "습득 가능"
			if state != "ok":
				note = "깨달음 부족" if state == "nowis" else "재료 부족"
			_text(352, y, def.name, 4, 0, 10)
			_text(706, y, note, 3 if state == "ok" else -1, 2, 10)
			y += 18

func _blessing(current: String) -> void:
	var m: Dictionary = room.party[0]
	match page:
		"shrine":
			ui._item_icon(origin + Vector2(353, 76), SHRINE_ICONS[cursor], 5)
			_text(412, 98, current, 7, 0, 16)
			var hp := Items.max_hp(m)
			match cursor:
				0:
					_lines(152, "산신각에서 잠시 쉬며 최대 체력의 30%를 회복한다.")
					_text(352, 208, "체력   %d → %d  /  %d" % [m.hp, mini(hp, m.hp + roundi(hp * 0.3)), hp], 3)
				1:
					_lines(152, "이미 익힌 전투 기술 하나를 한 단계 연마한다. 고유 기술도 수련할 수 있다.")
					_text(352, 208, "깨달음 1개 소모  ·  주재료 면제", 3)
				2:
					_lines(152, "주재료는 주재료끼리, 부재료는 부재료끼리 한 개씩 바꾼다. 두 번째 교환은 나중에 해도 된다.")
					_text(352, 218, "재료 1개 → 1개  ·  최대 2회", 3)
		"train", "branch":
			var id := current if page == "train" else source
			var lv := Skills.level(m, id)
			var pair: Array = Skills.DEFS[id].up[lv]
			_text(352, 80, Skills.DEFS[id].name, 7, 0, 14)
			_text(352, 107, "%s → %s    ·    %s %d개 절약" % [Skills.tier(lv), Skills.tier(lv + 1), Skills.MAT_NAME[Skills.main_of(id)], lv + 1], -1)
			for i in 2:
				_text(352, 152 + i*85, "%d%s   %s" % [lv+1, Skills.BRANCHES[i], pair[i*2]], 3 if page == "branch" and cursor == i else 7)
				_lines(176 + i*85, pair[i*2 + 1])
		"give":
			_text(352, 82, "내어 줄 재료  ·  %s" % Skills.MAT_NAME[current], 7)
			_text(352, 117, "바꿀 수 있는 재료", -1)
			var y := 155
			for id in (Skills.MAINS if current in Skills.MAINS else Skills.SUBS):
				if id != current:
					ui._mat_head(id, room.mats.get(id, 0), origin + Vector2(352, y), font, FightView.head_col(room))
					y += 35
		"take":
			_text(352, 80, "%s 1개  →  %s 1개" % [Skills.MAT_NAME[source], Skills.MAT_NAME[current]], 7)
			_recipes(current, 120, true)
