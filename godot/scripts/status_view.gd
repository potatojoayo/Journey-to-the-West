extends RefCounted
## 능력 · 기술 · 주머니 쪽을 PartyUI 위에 그린다. 목록을 그린 자리와 클릭 영역을 같이 만든다.
## 전투/인벤토리 데이터 변경은 모두 PartyUI의 키 처리 경로를 거친다.

var ui: PartyUI
var room: RoomDesign
var m: Dictionary
var font: Font
var targets: Array = []
var left: Rect2
var right: Rect2
var base: Color
var edge: Color
var jade: Color
var mint: Color
var ink: Color
var fg: Color
var soft: Color
var dim: Color
var gold: Color
var green: Color
var loss: Color
var primary := ""
var secondary: Array = []
var reach_end := 0.0   # 마지막 범위 그림의 아래 끝(그 밑으로 소제목 줄을 내린다)


func target(r: Rect2, kind: String, i: int) -> void:
	targets.append([r, kind, i])


func point(owner: PartyUI, at: Vector2, click: bool) -> bool:
	var key := KEY_NONE
	var hit := []
	for k in owner._reward_btns:
		if owner._reward_btns[k].has_point(at):
			key = k
			break
	for item in targets:
		if item[0].has_point(at):
			hit = item
			break
	if key != owner._reward_hot:
		owner._reward_hot = key
		owner.queue_redraw()
	var active := key != KEY_NONE or not hit.is_empty()
	owner.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if active else Control.CURSOR_ARROW
	if not hit.is_empty() and hit[1] == "branch" and owner.tr_up and owner.tr_ab != hit[2]:
		owner.tr_ab = hit[2]
		owner.msg = ""
		owner.queue_redraw()
	if not click or not active:
		return false
	if key != KEY_NONE:
		var e := InputEventKey.new()
		e.keycode = key
		e.pressed = true
		owner.handle(e)
	else:
		var i: int = hit[2]
		owner.on_tab = false
		owner.tab_key = ""
		owner.drop_t = 0.0
		owner.msg = ""
		match hit[1]:
			"stat":
				owner.focus = "stat"
				owner.idx = i
				if not owner.read_only() and int(owner.room.party[owner.mi].get("pts", 0)) > 0:
					owner._char_act()
			"train": owner.tr_sel = i
			"binding": owner._open_binding()
			"position": owner.tr_slot = i
			"learn":
				owner.tr_ab = -1
				owner._train_ok()
			"branch":
				owner.tr_up = true
				owner.tr_ab = i
			"bag": owner.idx = i
			"swap": owner.swap = i
			"who": owner.mi = i
			_:
				owner.focus = hit[1]
				owner.idx = i
		owner.queue_redraw()
	return true


func _text(x: float, y: float, s: String, color: Color, align := 0, size := 10) -> void:
	PartyUI.text(ui, font, Vector2(x, y), s, size, color, align)


## 작은 글(갈무리7 8px): 이름 밑 상태 줄처럼 이름과 갈라 적는 글
func _small(x: float, y: float, s: String, color: Color, align := 0) -> void:
	PartyUI.text(ui, UiFont.small(), Vector2(x, y), s, UiFont.SMALL_PX, color, align)


func _width(s: String, size := 10) -> float:
	return font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


func _paragraph(x: float, y: float, w: float, s: String, color: Color, step := 15) -> float:
	for line in PartyUI.wrap_text(font, s, 10, w):
		_text(x, y, line, color)
		y += step
	return y


func _rule(x: float, y: float, w: float, title: String, extra := "", accent := Color.TRANSPARENT) -> void:
	_text(x, y, title, soft)
	var start: float = _width(title) + 10
	var length: float = w - start - (_width(extra) + 10 if extra != "" else 0)
	if length > 0:
		ui.draw_rect(Rect2(x + start, y - 5, length, 1), edge)
	_text(x + w, y, extra, dim if accent == Color.TRANSPARENT else accent, 2)


func _select(r: Rect2, brackets := true) -> void:
	FightView.draw_box(ui, r, jade, room.pcol(2), 1)
	if brackets and not ui.on_tab:
		ui._bracket(r, fg)


func _key(x: float, y: float, label: String, color: Color) -> void:
	FightView.draw_key(ui, Rect2(x, y, 18, 16), color, label, font, 9, ink)


func _face(at: Vector2, id: String, scale: int) -> void:
	PartyUI.icon(ui, at.round(), room.party_hud.FACES.get(id, room.party_hud.FACES.wukong), scale, room)


func _glyph(center: Vector2, rows: Array) -> void:
	var scale := 4 if ui.mode == "train" else 5
	for size in [10, 8, 6]:
		var w: int = size * scale
		ui.draw_rect(Rect2(center - Vector2.ONE * w / 2, Vector2.ONE * w), Color(room.pcol(2), 0.10))
	if not rows.is_empty():
		PartyUI.icon(ui, (center - Vector2(rows[0].length(), rows.size()) * (scale * 0.5)).round(), rows, scale, room)


func _heading(title: String, sub: String, color: Color, icon_space := true) -> void:
	var x := right.position.x + (64 if icon_space else 0)
	var size := 20 if _width(title, 20) <= right.end.x - x else 10
	_text(x, 84, title, color, 0, size)
	_text(x, 104, sub, soft)


func _change(x: float, y: float, before: int, after: int) -> void:
	_text(x - 48, y, str(before), fg, 2, 20)
	_text(x - 34, y - 4, "→", soft, 1)
	_text(x, y, str(after), green if after > before else loss, 2, 20)


func draw(owner: PartyUI) -> void:
	ui = owner
	room = ui.room
	m = room.party[ui.mi]
	font = ui.get_theme_default_font()
	ink = room.pcol(0)
	jade = room.pcol(1)
	fg = room.pcol(4)
	base = ink.lerp(jade, 0.2)
	edge = base.lerp(room.pcol(2), 0.47)
	mint = room.pcol(2).lerp(fg, 0.35)
	gold = room.pcol(7)
	green = room.pcol(3)
	loss = room.pcol(6).lerp(fg, 0.4)
	soft = FightView.head_col(room)
	dim = base.lerp(fg, 0.58)
	primary = ""
	secondary = []
	ui._reward_btns.clear()
	targets.clear()
	var o := ui._origin()
	var rx := ui._right_rect(o).position.x
	var vs := ui._vs()
	left = Rect2(o.x + 18, 54, ui.HALF - 26, vs.y - 120)
	right = Rect2(rx + 26, 54, ui.HALF - 54, vs.y - 120)
	ui.draw_rect(Rect2(Vector2.ZERO, vs), Color(ink, 0.49 * (1.0 - ui.slide)))
	for side in [Rect2(o.x, 10, ui.HALF, vs.y - 20), Rect2(rx, 10, ui.HALF - 10, vs.y - 20)]:
		FightView.draw_box(ui, side, base, edge, 1)
		ui._bracket(side, room.pcol(2))
		var seam: float = side.end.x - 8 if side.position.x == o.x else rx
		ui.draw_rect(Rect2(seam, 11, 8, vs.y - 22), base)
		ui.draw_rect(Rect2(side.position.x + 14, 46, side.size.x - 28, 1), edge)
	ui.draw_rect(Rect2(rx + 8, 58, 1, right.size.y - 3), edge)
	_header()
	match ui.mode:
		"char": _character()
		"bag": _bag()
		"train": _skills()
	_footer()


func _header() -> void:
	var x := left.position.x
	PartyUI.icon(ui, Vector2(x, 19), RoomDesign.HudArt.icon_rows(ui.mode), 2, room)
	_text(x + 28, 32, PartyUI.TAB_NAME[ui.mode], fg)
	ui.draw_rect(Rect2(x + 74, 23, 1, 10), edge)
	match ui.mode:
		"char":
			_text(x + 88, 32, "분배 가능", soft)
			_text(x + 140, 32, "%d점" % m.get("pts", 0), gold)
		"train":
			var name_text: String = PartyUI.NAMES.get(m.id, m.id)
			_text(x + 88, 32, name_text, fg)
			_text(x + 140, 32, "Lv %d" % m.lv, soft)
			PartyUI.icon(ui, Vector2(x + 194, 21), PartyUI.mat_rows("wis"), 2, room)
			_text(x + 214, 32, "깨달음 %d" % m.get("wis", 0), gold)
		"bag":   # 엽전: 혼자면 머리줄 오른쪽 끝(Q/E 자리), 동료가 있으면 '공용' 옆
			_text(x + 88, 32, "공용", fg)
			var coin := "%d닢" % room.coins
			var cx := x + 136 if room.party.size() > 1 or ui.read_only() else right.end.x - _width(coin) - 20
			PartyUI.icon(ui, Vector2(cx, 21), room.party_hud.COIN, 2, room)
			_text(cx + 20, 32, coin, gold)
	if ui.msg != "" and not ui.pick_who:
		_paragraph(right.position.x - 5, 27 if _width(ui.msg) > right.size.x else 32, right.size.x, ui.msg, gold, 13)
	elif ui.read_only():
		_text(right.end.x, 32, "소모품 · 턴마다 1개" if ui.mode == "bag" else "전투 중에는 볼 수만 있다", soft, 2)
	elif room.party.size() > 1 and ui.swap < 0 and not ui.tr_up:
		for i in 2:
			var k := KEY_Q if i == 0 else KEY_E
			var xx := right.end.x - 115 + i * 94
			_key(xx, 20, "Q" if i == 0 else "E", fg if ui._reward_hot == k else soft)
			ui._reward_btns[k] = Rect2(xx - 4, 16, 26, 24)
		_text(right.end.x - 59, 32, PartyUI.NAMES.get(m.id, m.id) if ui.mode == "bag" else "동료", soft, 1)


func buttons(r: Rect2, entries: Array) -> void:
	ui.draw_rect(r, base.lerp(jade, 0.52))
	if entries.is_empty():
		return
	var unit := r.size.x / entries.size()
	for i in entries.size():
		var p: Array = entries[i]
		var b := Rect2(roundf(r.position.x + unit * i), r.position.y, floorf(unit), r.size.y)
		if i > 0:
			ui.draw_rect(Rect2(b.position.x, b.position.y + 10, 1, b.size.y - 20), room.pcol(2))
		ui._reward_button(b, p[0], p[1], p[2])


func _footer() -> void:
	var back := ui.swap >= 0 or ui.tr_up
	var entries := [[KEY_ESCAPE, "Esc", "돌아가기" if back else "닫기"]]
	if not back:
		entries.append([KEY_TAB, "Tab", PartyUI.TAB_NAME[ui._next_tab()]])
	var arrows := "↑↓" if ui.mode == "bag" or ui.swap >= 0 or ui.on_tab else "방향키"
	entries.append([KEY_NONE, arrows, "고르기"])
	if ui.on_tab:
		if ui.face_switch_active():
			entries.append([KEY_NONE, "←→", "동료 변경"])
		var destination: String = "주머니로" if ui.mode == "bag" else PartyUI.TAB_NAME[ui.mode] + " 창으로"
		entries.append([KEY_SPACE, "Space", destination])
	elif ui.mode == "train" and not ui.tr_up:
		entries.append([KEY_SPACE, "Space / Enter", "상세"])
	elif ui.read_only() and ui.mode == "bag":
		if primary != "" and ui.idx < ui._bag_rows().size() and ui._bag_rows()[ui.idx][0] == "cons":
			entries.append([KEY_SPACE, "Space / Enter", primary])
	elif not ui.read_only():
		if not secondary.is_empty():
			entries.append(secondary)
		if primary != "":
			entries.append([KEY_SPACE, "Space / Enter" if ui.mode == "train" else "Space", primary])
	var y := ui._vs().y - PartyUI.FOOT_FROM_BOTTOM
	# 왼쪽 칸에는 오가는 키(닫기 · 다음 창 · 고르기), 오른쪽 칸에는 지금 고른 것에 하는 일. 벌어질 때는 저마다 제 칸과 함께 움직인다
	var split := 3 if back == false else 2
	buttons(Rect2(left.position.x - 16, y, ui.HALF - 2, 40), entries.slice(0, split))
	buttons(Rect2(right.position.x - 26, y, ui.HALF - 12, 40), entries.slice(split))
	ui.draw_rect(Rect2(right.position.x - 26, y + 11, 1, 18), room.pcol(2))


# 능력
func _character() -> void:
	var st := Items.stats(m)
	if ui.read_only() and ui.mi == 0:
		for key in room.fight_view.fight.item_buffs:
			var item: Dictionary = Items.CONS[key]
			st[item.stat] += item.bonus
	var x := left.position.x
	var w := left.size.x
	var tex := ui._portrait(m.id)
	var portrait := Rect2(x, 56, 64, 64)
	ui.draw_rect(portrait, base.lerp(jade, 0.5))
	if tex != null:
		ui.draw_texture_rect(tex, portrait, false)
	else:
		_face(portrait.position + Vector2(11, 11), m.id, 6)
	var name_text: String = PartyUI.NAMES.get(m.id, m.id)
	_text(x + 80, 76, name_text, fg, 0, 20)
	_text(x + 92 + _width(name_text, 20), 75, "Lv %d" % m.lv, gold)
	for i in 2:
		var y := 97 + 17 * i
		var value: int = m.hp if i == 0 else m.xp
		var limit: int = st.max if i == 0 else RoomDesign.xp_need(m.lv)
		_text(x + 80, y, "체력" if i == 0 else "경험치", soft)
		PartyUI.bar(ui, Rect2(x + 123, y - 8, w - 194, 6), float(value) / limit, room.pcol(6) if i == 0 else green, jade)
		_text(left.end.x - 4, y, "%d / %d" % [value, limit], fg, 2)
	var step := floorf((w + 4) / 4)
	var can_raise := int(m.get("pts", 0)) > 0 and not ui.read_only()
	for i in 4:
		var k: String = Items.STAT_KEYS[i]
		var rect := Rect2(x + i * step, 131, step - 4, 34)
		if _row(rect, "stat", i):
			_stat(k, st[k], can_raise)
		else:
			FightView.draw_box(ui, rect, base, edge, 1)
		_text(rect.position.x + (8 if can_raise else 11), 152, Items.STAT_NAME[k], soft)
		_text(rect.end.x - (26 if can_raise else 12), 156, str(st[k]), fg, 2, 20)
		if can_raise:
			var center := Vector2(rect.end.x - 13, rect.get_center().y)
			ui.draw_rect(Rect2(center - Vector2(7, 7), Vector2(14, 14)), green)
			ui.draw_rect(Rect2(center - Vector2(4, 1), Vector2(8, 2)), ink)
			ui.draw_rect(Rect2(center - Vector2(1, 4), Vector2(2, 8)), ink)
	_rule(x, 185, w, "착용 장비")
	var col_w := floorf((w - 6) / 2)
	for i in Items.SLOTS.size():
		var k: String = Items.SLOTS[i]
		var it = m.eq.get(k)
		var y := 191 + (i % PartyUI.EQ_ROWS) * 22
		var xx := x + (i / PartyUI.EQ_ROWS) * (col_w + 6)
		if _row(Rect2(xx, y, col_w, 22), "eq", i):
			_equipment(k, it)
		ui._item_icon(Vector2(xx + 6, y + 4), k if it == null else PartyUI.gear_key(it), 2, it == null, it.rar if it != null else "")
		_small(xx + 26, y + 14, Items.SLOT_NAME[k], soft)
		var nm: String = "비어 있음" if it == null else it.name
		var tone := dim if it == null else ui._rar_col(it)
		if _width(nm) > col_w - 64:
			_small(xx + 56, y + 14, nm, tone)
		else:
			_text(xx + 56, y + 15, nm, tone)
	_rule(x, 274, w, "전투 기술", "액티브 %d/%d" % [Skills.on_list(m).size(), Skills.ACTIVE_SLOTS])
	var skills := ui._skills(m)
	for i in skills.size():
		var r := Rect2(x + (i % 2) * (w + 4) / 2, 282 + (i / 2) * 23, (w - 4) / 2, 22)
		var sk = skills[i]
		if _row(r, "skill", i):
			if sk == null:
				_heading("%d번 빈 칸" % (i + 1), "액티브", fg, false)
				_paragraph(right.position.x, 136, right.size.x, "기술 창(K)에서 배운 액티브 기술의 상세를 열고 전투 기술 장착을 고른다.", soft)
			else:
				_character_skill(sk)
		var y := r.position.y + 15
		_key(r.position.x + 5, y - 12, str(i + 1), dim if sk == null else soft)
		_text(r.position.x + 31, y, "빈 칸" if sk == null else sk.name, dim if sk == null else fg)
		if sk != null and sk.lv:
			_text(r.end.x - 10, y, Skills.tier(int(sk.lv)), gold, 2)
	ui.draw_rect(Rect2(x, 355, w, 1), edge)
	var pas := PartyUI.passives(m)
	_text(x, 376, "패시브", soft)
	if pas.is_empty():
		_text(x + 62, 376, "기술 창(K)에서 익힌다.", dim)
	var cols := PartyUI.PASSIVE_COLS
	var count := maxi(1, int((left.end.y - 360) / 22))
	var first := maxi(0, ui.idx / cols - count + 1) if ui.focus == "pas" else 0
	var step_x := floorf((w - 52) / cols)
	for i in range(first * cols, mini(pas.size(), (first + count) * cols)):
		var r := Rect2(x + 52 + (i % cols) * step_x, 361 + (i / cols - first) * 22, step_x - 2, 20)
		var p: Dictionary = pas[i]
		if _row(r, "pas", i):
			_heading(p.name, "패시브", fg, false)
			_paragraph(right.position.x, 138, right.size.x, p.desc, fg)
		ui.draw_rect(Rect2(r.position.x + 5, r.position.y + 8, 4, 4), mint)
		_text(r.position.x + 13, r.position.y + 14, p.name, fg)
	if pas.size() > count * cols:
		_text(x, 389, "%d/%d" % [first + 1, ceili(float(pas.size()) / cols)], mint)


func _row(r: Rect2, kind: String, i: int) -> bool:
	if ui.swap < 0:
		target(r, kind, i)
	if ui.focus != kind or ui.idx != i:
		return false
	# 책갈피에 있을 때도 설명은 유지하되 본문 커서는 그리지 않는다.
	if not ui.on_tab:
		_select(r, ui.swap < 0)
	elif kind == "stat":
		FightView.draw_box(ui, r, base, edge, 1)
	return true


func _stat(k: String, current: int, can_raise: bool) -> void:
	var x := right.position.x
	var w := right.size.x
	var name_text: String = Items.STAT_NAME[k]
	var graphic: Array = {"atk": FightView.skill_rows("poke"), "def": PartyUI.ICON.b, "move": PartyUI.mat_rows("feather"), "tech": PartyUI.mat_rows("wis")}[k]
	_glyph(Vector2(x + 25, 86), graphic)
	_heading(name_text, "", fg)
	if can_raise:
		_change(right.end.x - 10, 92, current, current + 1)
	else:
		_text(right.end.x - 10, 92, str(current), fg, 2, 20)
	_paragraph(x + 64, 105, w - 64, Items.STAT_DESC[k], soft, 12)
	var basic: int = Items.CHARS.get(m.id, Items.CHARS.wukong)[k]
	var spent := Items.up_of(m, k)
	_rule(x, 154, w, "현재 " + name_text)
	var gear_label := "장비 효과 (찌르기만)" if k == "atk" else "장비 효과"
	var gear_value: int = Items.stats(m)[k] - basic - spent
	for i in 3:
		var y := 175 + i * 20
		_text(x, y, ["기본", "올린 능력치", gear_label][i], soft)
		_text(right.end.x - 8, y, [str(basic), "%+d" % spent, "%+d" % (gear_value)][i], fg, 2)
	ui.draw_rect(Rect2(x, 228, w, 44), base.lerp(jade, 0.74))
	if can_raise:
		_text(x + 12, 246, "1점을 사용해 %s%s 올린다." % [name_text, Bubbles.josa(name_text, "을", "를")], gold)
		_text(x + 12, 262, "한 번 올리면 되돌릴 수 없다.", soft)
		_text(right.end.x - 14, 254, name_text + " +1", green, 2)
		primary = name_text + " 올리기"
	else:
		_text(x + 12, 254, "전투 중에는 능력치를 올릴 수 없다." if ui.read_only() else "Lv %d에 능력치를 1점 올릴 수 있다." % PartyUI.next_stat_lv(m), soft)
	_rule(x, 302, w, "소모품 효과", "부적은 한 번에 하나만 적용")
	var y := 324
	if ui.read_only() and ui.mi == 0:
		var f := room.fight_view.fight
		for key in f.item_buffs:
			var item: Dictionary = Items.CONS[key]
			ui._item_icon(Vector2(x + 4, y - 12), key, 2)
			_text(x + 28, y, item.name, fg)
			_text(right.end.x - 10, y, "%s +%d · %d턴" % [Items.STAT_NAME[item.stat], item.bonus, f.buff_left(key)], mint, 2)
			y += 24
	if y == 324:
		_text(x, y, "전투 중 주머니에서 부적과 영약을 쓸 수 있다.", dim)


func _equipment(slot: String, it) -> void:
	var x := right.position.x
	var w := right.size.x
	var list := ui._swap_list(m, slot)
	if ui.swap >= 0:
		targets.clear()
		it = room.bag[list[ui.swap]] if list[ui.swap] >= 0 else null
		primary = "끼기" if it != null else "빼기"
	elif not list.is_empty():
		primary = "장비 바꾸기"
	var y := 135.0
	if it == null:
		_heading(Items.SLOT_NAME[slot], "비어 있음" if ui.swap < 0 else "장비를 빼서 주머니에 넣는다.", soft, false)
	else:
		_item_heading(it)
		y = _effects(x, y, w, it, fg)
	y = maxf(y + 22, 178)
	_rule(x, y, w, "바꿀 장비", "후보 %d개" % list.filter(func(v): return v >= 0).size())
	y += 10
	if list.is_empty():
		_text(x, y + 18, "주머니에 이 칸에 낄 장비가 없다.", dim)
		return
	var visible_count := maxi(1, int((right.end.y - y) / 24))
	var first := maxi(ui.swap - visible_count + 1, 0)
	for i in range(first, mini(list.size(), first + visible_count)):
		var row := Rect2(x, y + (i - first) * 24, w, 22)
		if i == ui.swap:
			_select(row)
		if not ui.read_only():
			target(row, "swap", i)
		var choice = room.bag[list[i]] if list[i] >= 0 else null
		ui._item_icon(row.position + Vector2(7, 4), slot if choice == null else PartyUI.gear_key(choice), 2, choice == null, choice.rar if choice != null else "")
		_text(x + 30, row.position.y + 15, Items.label(choice) if choice != null else "빼기", ui._rar_col(choice) if choice != null else fg)
		var end := row.end.x - 6
		for part in ui._diff_parts(m, slot, choice):
			_text(end, row.position.y + 15, part[0], part[1], 2)
			end -= _width(part[0]) + 12
	if first + visible_count < list.size():
		_text(right.get_center().x, right.end.y + 7, "↓", mint, 1)



# 설명 머리 · 효과 줄
## 장비 머리: 그림 상자 · 이름(희귀도 빛깔) · 등급 칸 · 누가 끼나
func _item_heading(it: Dictionary) -> void:
	var c := Vector2(right.position.x + 25, 86)
	for s in [50, 40, 30]:
		ui.draw_rect(Rect2(c - Vector2.ONE * s / 2, Vector2.ONE * s), Color(ui._rar_col(it), 0.08))
	ui._item_icon(c - Vector2(17, 17), PartyUI.gear_key(it), 5, false, it.rar)
	_heading(it.name, ui._gear_sub(it), ui._rar_col(it))


## 효과 줄(앞에 작은 네모). 줄마다 접어 쓰고 다음 y를 돌려준다. mark가 없으면 글 색과 같다
func _effects(x: float, y: float, w: float, it: Dictionary, color: Color, mark := Color.TRANSPARENT, limit := INF) -> float:
	for line in Items.lines_of(it):
		if y > limit:
			break
		ui.draw_rect(Rect2(x + 2, y - 7, 4, 4), color if mark.a == 0 else mark)
		y = _paragraph(x + 14, y, w - 14, line, color) + 6
	return y


## 작은 금빛 딱지(이름 옆 '1강' · '미장착'). 다음 x
func _tag(x: float, y: float, s: String, color: Color) -> float:
	var w := _width(s) + 14
	ui.draw_rect(Rect2(x, y - 13, w, 18), base.lerp(color, 0.16))
	_text(x + w / 2, y, s, color, 1)
	return x + w + 6


# 기술 범위
## 기술이 닿는 칸(손오공 자리 (0,0) 기준, 방향을 고르는 기술은 위를 보고). 고른 강화를 따른다. 그릴 수 없으면 []
static func reach(m: Dictionary, id: String) -> Array:
	var out := []
	var line := func(a: int, b: int, k := 0) -> void:
		for i in range(a, b + 1):
			out.append(Vector2i(k, -i))
	var diamond := func(n: int) -> void:
		for dy in range(-n, n + 1):
			for dx in range(-n, n + 1):
				if absi(dx) + absi(dy) in range(1, n + 1):
					out.append(Vector2i(dx, dy))
	var rings := func(n: int) -> void:
		for r in range(1, n + 1):
			for c in Fight.ring(Vector2i.ZERO, r):
				out.append(c)
	match id:
		"poke", "flurry":
			line.call(1, 1)
		Skills.SIG:
			line.call(1, Fight.STRETCH_LEN + (2 if Skills.up(m, id, 1) == "A" else 0))
		"needle":
			line.call(1, 6 if Skills.up(m, id, 1) == "B" else 4)
		"ram":
			line.call(1, 6)
		"pull":
			line.call(2, Fight.PULL_LEN)
		"throw":
			line.call(2, 7)
		"slam":
			line.call(2, 3 + (6 if Skills.up(m, id, 1) == "A" else 4))
		"vault":
			out.append(Vector2i(0, -1))
			for i in range(1, (6 if Skills.up(m, id, 1) == "B" else 4) + 1):
				out.append(Vector2i(0, i))
		"swing", "stomp":
			rings.call(2 if Skills.up(m, id, 3) == "A" else 1)
		"rock":
			if Skills.up(m, id, 2) == "A":
				rings.call(1)
		"hair":
			diamond.call(3)
		"fly":
			diamond.call(5 if Skills.up(m, id, 1) == "B" else 4)
		"ride":
			diamond.call(7 if Skills.up(m, id, 1) == "B" else 5)
		"flame":
			var tier := Skills.up(m, id, 1)
			for i in range(1, 6 if tier == "A" else (3 if tier == "B" else 4)):
				for offset in ([-1, 0, 1] if tier == "B" else [0]):
					out.append(Vector2i(offset, i))
		"swap", "wind":
			diamond.call(4)
		"cloud":
			diamond.call(5)
	return out


## 범위 그림: 닿는 칸은 테두리 칸에 점, 가운데는 그 동료 얼굴. 칸 크기는 넓이에 맞춘다(왼쪽 위 at, 한 변 size, 오른쪽에 붙인다).
## 그린 폭을 돌려준다(설명 글은 그 왼쪽에 접는다)
func _reach(at: Vector2, size: float, id: String, dry := false) -> float:
	var cells := reach(m, id)
	var lo := Vector2i.ZERO
	var hi := Vector2i.ZERO
	for c in cells:
		lo = Vector2i(mini(lo.x, c.x), mini(lo.y, c.y))
		hi = Vector2i(maxi(hi.x, c.x), maxi(hi.y, c.y))
	var n := maxi(hi.x - lo.x, hi.y - lo.y) + 1
	n = maxi(n, 3)
	var gap := 3.0 if n <= 4 else 1.0
	var cell := floorf((size + gap) / n - gap)
	var cols := hi.x - lo.x + 1
	var rows := hi.y - lo.y + 1
	var origin := at + Vector2(size - cols * (cell + gap) + gap, (size - rows * (cell + gap) + gap) / 2.0).floor()
	if rows < 3 and cols >= 3:
		origin.y = at.y + floorf((size - rows * (cell + gap)) / 2.0)
	if dry:
		return cols * (cell + gap) - gap
	reach_end = origin.y + rows * (cell + gap) - gap
	for c in cells:
		var r := Rect2(origin + Vector2(c - lo) * (cell + gap), Vector2(cell, cell))
		FightView.draw_box(ui, r, base.lerp(jade, 0.45), room.pcol(2), 1)
		if cell >= 6:
			ui.draw_rect(Rect2(r.get_center() - Vector2(1, 1), Vector2(2, 2)), mint)
	var me := Rect2(origin + Vector2(-lo) * (cell + gap), Vector2(cell, cell))
	if cell >= 14:
		_face(me.get_center() - Vector2(7, 7), m.id, 2)
	else:
		ui.draw_rect(me.grow(-maxf(1.0, floorf(cell / 5.0))), gold)
	return cols * (cell + gap) - gap


## 범위 그림 위 끝: 이름 · 딱지 · 둘째 줄(head_end까지, sub)과 겹치지 않으면 이름 줄 높이, 겹치면 그 아래
func _reach_top(head_end: float, sub: String, id: String) -> float:
	var left_edge := right.end.x - _reach(Vector2.ZERO, 80, id, true) - 8
	return 86.0 if maxf(head_end, right.position.x + 64 + _width(sub)) < left_edge else 112.0


## 고른 강화 줄들(경지 · 이름 · 그 글). 다음 y
func _chosen_ups(x: float, y: float, w: float, id: String, limit: float) -> float:
	var lines := Skills.up_lines(m, id)
	for i in lines.size():
		if y > limit:
			break
		_text(x, y, Skills.tier(i + 1), gold)
		_text(x + 34, y, lines[i][0], fg)
		y = _paragraph(x, y + 17, w, lines[i][1], soft, 14) + 6
	return y


# 능력 쪽: 고른 전투 기술
func _character_skill(sk: Dictionary) -> void:
	var x := right.position.x
	var w := right.size.x
	var id: String = sk.id
	_glyph(Vector2(x + 25, 86), FightView.skill_rows(id))
	_heading(sk.name, "", fg)
	var tx := x + 64 + _width(sk.name, 20) + 10
	if sk.id != "poke":
		_tag(tx, 84, Skills.tier(int(sk.lv)), gold if int(sk.lv) > 0 else soft)
	var sub := "%s · %s" % [sk.kind, "매 턴" if int(sk.cd) == 0 else "재사용 대기 %d턴" % int(sk.cd)]
	_text(x + 64, 104, sub, soft)
	var cells := reach(m, id)
	var tw := w
	if not cells.is_empty():
		tw = w - _reach(Vector2(right.end.x - 80, _reach_top(tx + 30, sub, id)), 80, id) - 14
	var y := _paragraph(x, 133, tw, sk.desc, fg) + 8
	if not cells.is_empty():
		y = maxf(y, reach_end + 18)
	if id != "poke" and Skills.DEFS.has(id):
		_rule(x, y, w, "이룬 경지", "%d/3" % int(sk.lv))
		y += 24
		if int(sk.lv) == 0:
			_text(x, y, "아직 연마하지 않았다.", dim)
		else:
			_chosen_ups(x, y, w, id, right.end.y - 30)
	_text(x, right.end.y - 4, "기술 창(K)에서 배우고 연마한다.", dim)


# 주머니
const ROW := 24.0
## 묶음 셋(착용 중 · 보관 장비 · 소모품)의 자리(스크롤 전): {heads: [묶음 제목 밑줄 y], ys: [줄 위 끝 y], end}
func _bag_layout(ns: Array) -> Dictionary:
	var heads := []
	var ys := []
	var y := 12.0
	for g in ns.size():
		heads.append(y)
		y += 7
		if int(ns[g]) == 0:
			y += ROW
		for i in int(ns[g]):
			ys.append(y)
			y += ROW
		y += 21
	return {"heads": heads, "ys": ys, "end": y - 21}


func _bag() -> void:
	var x := left.position.x
	var w := left.size.x
	var rows := ui._bag_rows()
	var worn := ui._worn_rows()
	var ks := ui._cons_list()
	var ns := [worn.size(), room.bag.size(), ks.size()]
	var groups := [
		["착용 중", "%d개" % worn.size(), "낀 장비가 없다."],
		["보관 장비", "%d/%d" % [room.bag.size(), Items.BAG_N], "요괴 · 궤짝 · 상인에게서 장비를 얻는다."],
		["소모품", "%d/%d" % [Items.count(room.items), Items.ITEM_N], "작은 함에서 약과 부적을 찾을 수 있다."]]
	var lay := _bag_layout(ns)
	var top := left.position.y
	var view := left.size.y - 4
	ui.idx = clampi(ui.idx, 0, maxi(0, rows.size() - 1))
	# 스크롤: 고른 줄이 보이게(묶음 첫 줄이면 그 제목까지)
	var sc := float(ui.bag_scroll)
	if ui.idx < rows.size():
		var g := 0 if ui.idx < ns[0] else (1 if ui.idx < ns[0] + ns[1] else 2)
		var first: int = [0, ns[0], ns[0] + ns[1]][g]
		var want_top: float = lay.heads[g] - 12 if ui.idx == first else lay.ys[ui.idx]
		var want_end: float = lay.ys[ui.idx] + ROW
		if want_top < sc:
			sc = want_top
		elif want_end > sc + view:
			sc = want_end - view
	sc = clampf(sc, 0, maxf(0, lay.end - view))
	ui.bag_scroll = int(sc)
	var shown := func(a: float, b: float) -> bool: return a >= sc - 0.5 and b <= sc + view + 0.5
	for g in 3:
		var hy: float = lay.heads[g]
		if not shown.call(hy - 12, hy + 4):
			continue
		_rule(x, top + hy - sc, w, groups[g][0], groups[g][1])
		if int(ns[g]) == 0 and shown.call(hy + 7, hy + 7 + ROW):
			_text(x + 8, top + hy + 7 - sc + 15, groups[g][2], dim)
	for i in rows.size():
		var ry: float = lay.ys[i]
		if not shown.call(ry, ry + ROW):
			continue
		var row: Array = rows[i]
		var r := Rect2(x - 4, top + ry - sc, w + 8, ROW + 1)
		if i == ui.idx and not ui.pick_who:
			_select(r)
		elif i == ui.idx:
			FightView.draw_box(ui, r, jade, room.pcol(2), 1)
		if not ui.pick_who:   # 전투 중에도 눌러 골라 볼 수는 있다
			target(r, "bag", i)
		var ty := r.position.y + 16
		if ui.bag_row_new(row):
			var label: String = Items.label(room.bag[row[1]]) if row[0] == "gear" else Items.CONS[row[1]].name
			_tag(x + 44 + _width(label), ty, "NEW", gold)
		match row[0]:
			"worn":
				var wm: Dictionary = room.party[row[1]]
				var it: Dictionary = wm.eq[row[2]]
				ui._item_icon(Vector2(x + 8, r.position.y + 5), PartyUI.gear_key(it), 2, false, it.rar)
				ui._gear_text(it, ui.get_theme_default_font(), Vector2(x + 36, ty), Items.label(it), 10, ui._rar_col(it))
				_text(x + 205, ty, Items.SLOT_NAME[it.s], soft, 1)
				var nm: String = PartyUI.NAMES.get(wm.id, wm.id)
				_text(left.end.x - 6, ty, nm, soft, 2)
				_face(Vector2(left.end.x - 6 - _width(nm) - 22, r.position.y + 5), wm.id, 2)
			"gear":
				var it: Dictionary = room.bag[row[1]]
				ui._item_icon(Vector2(x + 8, r.position.y + 5), PartyUI.gear_key(it), 2, false, it.rar)
				ui._gear_text(it, ui.get_theme_default_font(), Vector2(x + 36, ty), Items.label(it), 10, ui._rar_col(it))
				var ok := ui._only_wearer(row) >= 0 or Items.can_wear(m, it)
				_text(left.end.x - 6, ty, Items.SLOT_NAME[it.s] if ok else ("Lv.%d 필요" % Items.level_of(it) if Items.level_of(it) > m.lv else Items.who(it)), soft if ok else loss, 2)
			_:
				var k: String = row[1]
				ui._item_icon(Vector2(x + 8, r.position.y + 5), k, 2)
				_text(x + 36, ty, Items.CONS[k].name, fg)
				_text(x + 205, ty, Items.usage(k), soft, 1)
				_text(left.end.x - 6, ty, "×%d" % int(room.items[k]), fg, 2)
	if sc > 0:
		_text(left.get_center().x, top + 2, "↑", mint, 1)
	if lay.end - sc > view + 1:
		_text(left.get_center().x, left.end.y + 8, "↓", mint, 1)
	if rows.is_empty():
		_heading("주머니가 비었다", "", dim, false)
		return
	var row: Array = rows[ui.idx]
	match row[0]:
		"cons": _bag_cons(row[1])
		"worn": _bag_worn(row)
		_: _bag_gear(row)


## 소모품: 그림 · 이름 · 설명 · 'OO에게 쓰면'
func _bag_cons(k: String) -> void:
	var x := right.position.x
	var w := right.size.x
	var c := Vector2(x + 25, 86)
	for s in [50, 40, 30]:
		ui.draw_rect(Rect2(c - Vector2.ONE * s / 2, Vector2.ONE * s), Color(jade, 0.5))
	ui._item_icon(c - Vector2(17, 17), k, 5)
	_heading(Items.CONS[k].name, "소모품 · " + Items.usage(k), fg)
	var y := _paragraph(x, 146, w, Items.CONS[k].desc, fg)
	var battle := ui.read_only()
	var nm: String = PartyUI.NAMES.get(m.id, m.id)
	var why := Items.cant_use(m, k)
	var hp := int(m.hp)
	var mx := Items.max_hp(m)
	if battle:
		var view: FightView = room.fight_view
		why = view.item_reason(k)
		hp = view.fight.hero().hp
		mx = view.fight.hero().max_hp
	else:
		secondary = [KEY_X, "X", "버리기 확정" if ui.drop_t > 0 else "버리기"]
	_rule(x, y + 18, w, "사용 조건" if why != "" else ("사용 방법" if battle else "%s에게 쓰면" % nm))
	y += 42
	if why != "":
		_paragraph(x, y, w, why, soft if k == "revive" else loss)
		return
	if Items.CONS[k].has("heal"):
		ui.draw_rect(Rect2(x, y - 18, w, 44), base.lerp(jade, 0.74))
		_text(x + 12, y + 8, "체력", soft)
		_change(right.end.x - 10, y + 12, hp, mini(mx, hp + int(Items.CONS[k].heal)))
	if battle:
		primary = "위치 선택" if k in Items.TARGET_ITEMS else "사용하기"
		var hint := "방향키로 칸을 고른 뒤 Space 또는 Enter로 확정한다. Esc로 취소할 수 있다." if k in Items.TARGET_ITEMS else "오공에게 즉시 사용한다."
		if k in Items.CHARMS:
			var f := room.fight_view.fight
			var old := f.active_charm()
			hint = "부적은 한 번에 하나만 쓸 수 있다."
			if old != "":
				primary = "갱신하기" if old == k else "교체하기"
				hint = "%s의 남은 %d턴을 3턴으로 갱신한다." % [Items.CONS[old].name, f.buff_left(old)] if old == k else "%s 효과가 사라지고 %s 효과가 적용된다." % [Items.CONS[old].name, Items.CONS[k].name]
		if not Items.CONS[k].has("heal"):
			y = _paragraph(x, y, w, hint, fg)
		_paragraph(x, y + 38, w, "한 턴에 하나만 쓸 수 있다. 공격 기회는 그대로 남는다.", mint)
	else:
		primary = "%s에게 쓰기" % nm if room.party.size() == 1 else "쓰기"


func _bag_worn(row: Array) -> void:
	var x := right.position.x
	var w := right.size.x
	var wm: Dictionary = room.party[row[1]]
	var it: Dictionary = wm.eq[row[2]]
	_item_heading(it)
	var y := _effects(x, 146, w, it, fg, mint)
	var nm: String = PartyUI.NAMES.get(wm.id, wm.id)
	_rule(x, y + 14, w, "착용", nm)
	_paragraph(x, y + 40, w, "%s이(가) 끼고 있다. 빼면 보관 장비로 돌아간다." % nm if room.party.size() == 1 else "%s이(가) 끼고 있다. 다른 동료를 고르면 옮겨 끼고, 같은 동료를 고르면 뺀다." % nm, soft)
	secondary = [KEY_X, "X", "빼기"]
	primary = "빼기" if room.party.size() == 1 else "옮겨 끼기"


## 보관 장비: 설명 · 끼면 바뀌는 능력치 · 얻는 효과 · 잃는 효과
func _bag_gear(row: Array) -> void:
	var x := right.position.x
	var w := right.size.x
	var it: Dictionary = room.bag[row[1]]
	var only := ui._only_wearer(row)
	var who: Dictionary = room.party[only] if only >= 0 else m
	var nm: String = PartyUI.NAMES.get(who.id, who.id)
	_item_heading(it)
	secondary = [KEY_X, "X", "버리기 확정" if ui.drop_t > 0 else "버리기"]
	if not Items.can_wear(who, it):
		_rule(x, 140, w, "%s 교체" % Items.SLOT_NAME[it.s], nm)
		_paragraph(x, 166, w, Items.requirement(who, it), loss)
		_rule(x, 202, w, "효과")
		_effects(x, 226, w, it, fg, mint)
		return
	var cur = who.eq.get(it.s)
	_rule(x, 140, w, "%s %s" % [Items.SLOT_NAME[it.s], "교체" if cur != null else "착용"], nm)
	var after: Dictionary = who.duplicate(true)
	after.eq[it.s] = it
	var s0 := Items.stats(who)
	var s1 := Items.stats(after)
	var diffs := []
	for k in ["max", "atk", "def", "move", "tech"]:
		if int(s0[k]) != int(s1[k]):
			diffs.append(k)
	var y := 152.0
	var bh := 48.0 if diffs.size() <= 1 else 14.0 + diffs.size() * 24
	ui.draw_rect(Rect2(x - 4, y, w + 8, bh), base.lerp(jade, 0.74))
	if diffs.is_empty():
		_text(x + 12, y + 28, "능력치는 그대로다.", soft)
	elif diffs.size() == 1:
		_text(x + 12, y + 28, "체력" if diffs[0] == "max" else Items.STAT_NAME[diffs[0]], fg)
		_change(right.end.x - 10, y + 32, int(s0[diffs[0]]), int(s1[diffs[0]]))
	else:
		for i in diffs.size():
			var k: String = diffs[i]
			var yy := y + 26 + i * 24
			_text(x + 12, yy, "체력" if k == "max" else Items.STAT_NAME[k], fg)
			_text(right.end.x - 58, yy, str(s0[k]), fg, 2)
			_text(right.end.x - 44, yy, "→", soft, 1)
			_text(right.end.x - 10, yy, str(s1[k]), green if int(s1[k]) > int(s0[k]) else loss, 2)
	y += bh + 26
	var limit := right.end.y - 24
	_rule(x, y, w, "얻는 효과", it.name, ui._rar_col(it))
	y = _effects(x, y + 24, w, it, fg, green, limit)
	if cur != null and y < limit - 20:
		_rule(x, y + 10, w, "잃는 효과", cur.name, ui._rar_col(cur))
		y = _effects(x, y + 34, w, cur, loss, loss, limit)
	if cur != null:
		_text(x, right.end.y - 4, "%s은(는) 주머니로 돌아간다." % cur.name, soft)
	primary = "%s에게 끼우기" % nm if only >= 0 else "끼기"


# 기술
const LINE_NAME := {"iron": "여의봉술", "stone": "칠십이변", "pill": "신통술"}


## 패시브 조합표와 상세에서 함께 쓰는 7×7 기호. 숫자는 방 팔레트 번호.
const PASSIVE_ICONS := {
	"hardpoke": [".....7.","..2...7","4444.7.","7555574","2222.7.","..2...7",".....7."],
	"aimpoke": ["..444..",".4...4.","4..7..4","4776774","4..7..4",".4...4.","..444.."],
	"tangle": ["..4.7..","4.4.7.7",".44.77.","..474..",".77.44.","7.7.4.4","..7.4.."],
	"iron": ["..444..",".44224.","4427222","4777772","4.2.2.2","2.444.2","..222.."],
	"onehair": [".....47","....47.","...47..","..47.7.",".47....",".7...4.","7...444"],
	"eyes": ["..7.7..",".77777.","7447447","7470747","7447447",".65556.","...6..."],
	"return": ["..444..",".4...2.","444..2.",".4..22.","...2...","7555557","......."],
	"hitrun": ["....44.","...474.","22.77..","..474..","2277.4.",".777777","..5555."],
	"wound": ["6..4..4",".6.4.4.","..644..","...64..","..446..",".4.4.6.","4..4..6"],
	"furnace": [".77777.","..555..",".77.77.","75.7.57","75.6.57",".77777.",".5...5."],
	"momentum": [".33.33.","3433333","3334333",".34443.","..343..","...3...","......."],
	"rush": ["..32..4",".333.47","..2.47.","...47..","..47.32",".47.333","47..32."],
}


func _skills() -> void:
	var x := left.position.x
	var slots := ui._tr_slots()
	ui.tr_sel = clampi(ui.tr_sel, 0, slots.size() - 1)
	_text(x + 2, slots[0].r.position.y + 16, "고유", soft)
	var cw: float = slots[1].r.size.x
	for k in Skills.MAINS.size():   # 칸 머리: 주재료 기호 · 이름과 가진 수
		var mat: String = Skills.MAINS[k]
		var n := int(room.mats.get(mat, 0))
		var label := "%s %d" % [Skills.MAT_NAME[mat], n]
		var cx: float = slots[1 + k].r.get_center().x
		var hx := roundf(cx - (PartyUI.MAT_ICON_W + _width(label)) / 2)
		PartyUI.icon(ui, Vector2(hx, slots[1].r.position.y - 19), PartyUI.mat_rows(mat), 2, room, 7, n == 0)
		_text(hx + PartyUI.MAT_ICON_W, slots[1].r.position.y - 8, label, fg if n > 0 else dim)
	for j in Skills.SUBS.size():   # 줄 머리: 부재료 기호 · 이름과 가진 수
		var mat: String = Skills.SUBS[j]
		var n := int(room.mats.get(mat, 0))
		var cy: float = slots[1 + j * 3].r.get_center().y
		PartyUI.icon(ui, Vector2(x, cy - 7), PartyUI.mat_rows(mat), 2, room, 7, n == 0)
		_text(x + PartyUI.MAT_ICON_W, cy + 5, "%s %d" % [Skills.MAT_NAME[mat], n], fg if n > 0 else dim)
	var pas_index := 1 + Skills.SUBS.size() * Skills.MAINS.size()
	var title_y := roundf((slots[pas_index - 1].r.end.y + slots[pas_index].r.position.y) / 2) + 5
	_rule(x, title_y, left.size.x, "패시브", "익힌 기술 %d" % (m.get("pas", []) as Array).size())
	for i in slots.size():
		_cell(slots[i], i)
	_skill_detail(slots[ui.tr_sel].o)


## 선택한 칸만 테두리를 두르고, 배운 기술은 바탕색으로 구분한다.
func _cell(s: Dictionary, i: int) -> void:
	var o: Dictionary = s.o
	var r: Rect2 = s.r
	var id: String = o.id
	var t: String = o.t
	var st: String = Skills.check(m, room.mats, o).state
	var owned := t == "up" or (t == "pas" and Skills.has_pas(m, id))
	var sel: bool = not ui.on_tab and i == ui.tr_sel
	if not ui.tr_up:
		target(r, "train", i)
	var tile := r.grow_individual(-2, -1, -2, -1)
	if sel:
		FightView.draw_box(ui, tile, jade, room.pcol(2), 1)
		if not ui.tr_up:
			ui._bracket(tile, fg)
	elif owned:
		ui.draw_rect(tile, base.lerp(jade, 0.52))
	var nm := PartyUI.tr_name(o)
	var name_col := fg
	if st == "soon":
		name_col = base.lerp(fg, 0.3)
	elif st == "ok" and not owned:
		name_col = mint
	elif not owned:
		name_col = soft
	var key := 3 + Skills.bindings(m).find(id) if PartyUI.tr_toggles(m, o) and Skills.is_on(m, id) else 0
	match String(s.kind):
		"sig":
			var rows := FightView.skill_rows(id)
			PartyUI.icon(ui, (r.position + Vector2(8, (r.size.y - rows.size() * 2) / 2)).round(), rows, 2, room)
			_small(r.position.x + 31, r.position.y + 15, nm, fg)
			var lv := Skills.level(m, id)
			var label := Skills.tier(lv) + (" · 연마" if st == "ok" else "")
			_small(r.end.x - 10, r.position.y + 15, label, gold if lv > 0 or st == "ok" else soft, 2)
		"act", "pas":
			var rows: Array = PASSIVE_ICONS[id] if t == "pas" else FightView.skill_rows(id)
			var scale := 2
			var cx := roundf(r.get_center().x)
			var at := Vector2(cx, r.position.y + (r.size.y - 10) / 2)
			if not rows.is_empty():
				var size := Vector2(rows[0].length(), rows.size()) * scale
				var pos := (at - size / 2).round()
				PartyUI.icon(ui, pos, rows, scale, room)
				if not owned and not sel and st != "ok":
					ui.draw_rect(Rect2(pos, size), Color(base, 0.35))
			_small(cx, r.end.y - 3, nm, name_col, 1)
			if key > 0:
				_small(r.position.x + 8, r.position.y + 12, str(key), gold)
			var rx := r.end.x - 8
			if st == "ok" and not owned:
				var mark := Vector2(rx - 6, r.position.y + 6).round()
				ui.draw_rect(Rect2(mark + Vector2(2, 0), Vector2(2, 6)), mint)
				ui.draw_rect(Rect2(mark + Vector2(0, 2), Vector2(6, 2)), mint)
			elif st == "ok":
				_small(rx, r.position.y + 12, "연마", gold, 2)
			elif owned and t == "pas":
				PartyUI.icon(ui, Vector2(rx - 6, r.position.y + 7).round(), ["....3","...3.","3.3..",".3..."], 1, room)
			elif owned:
				_small(rx, r.position.y + 12, Skills.tier(Skills.level(m, id)), soft, 2)
		_:   # 조합표 밖 액티브(이름 한 줄)
			var cx := r.get_center().x
			if key > 0:
				_num(Vector2(r.position.x + 4, r.get_center().y - 6), key)
				cx += 4
			_text(cx, r.position.y + r.size.y / 2 + 5, nm, name_col, 1)


## 전투 키 번호 딱지(금빛 칸에 검은 숫자)
func _num(at: Vector2, n: int) -> void:
	ui.draw_rect(Rect2(at, Vector2(12, 13)), gold)
	_text(at.x + 6, at.y + 11, str(n), ink, 1)


## 경지마다 A·B 중 하나를 선택한다. 같은 효과는 전투에서 쓰는 도트 기호를 함께 쓴다.
const TREE_MARKS := {
	"bleed": FightView.BLEED_ICON, "stun": FightView.STUN_ICON, "weak": FightView.WEAK_ICON,
	"frail": FightView.FRAIL_ICON, "speed": FightView.CHASE_ICON, "time": FightView.READY_ICON,
	"impact": ["7..4..7", ".7.4.7.", "..747..", "4447444", "..747..", ".7.4.7.", "7..4..7"],
	"range": [".......","....7..",".....7.","4455577",".....7.","....7..","......."],
	"pin": ["..777..","...7...",".7.7.7.","..777..","...7...",".......","2244422"],
	"heart": [".......",".66.66.","6466666","6666666",".66666.","..666..","...6..."],
	"spike": ["...4...","4..7..4","7.777.7","77.7.77",".77777.",".55555.","......."],
	"ring": ["..444..",".4...4.","4.....4","4..7..4","2.....2",".2...2.","..222.."],
	"wings": ["4.....4","44...44","244.442",".22722.",".33733.",".3...3.","......."],
	"swarm": ["..77...","..54...",".......","77...77","54...54","...77..","...54.."],
	"weight": ["..444..","..4.4..",".77777.",".75755.","7755555","7555555","5555555"],
	"gather": [".......","4.....4",".4...4.","227.722",".4...4.","4.....4","......."],
	"burst": ["...6...",".6.7.6.","..777..","6744476","..777..",".6.7.6.","...6..."],
}
const TREE_ICONS := {
	"stretch": ["range","weight","bleed","impact","speed","pin"],
	"pull": ["gather","frail","heart","impact","hair","speed"],
	"vault": ["speed","range","impact","bleed","gather","stun"],
	"swing": ["range","weight","frail","impact","ring","swing"],
	"flurry": ["frail","pull","hair","stun","flurry","range"],
	"rock": ["spike","ring","rock","bleed","time","stun"],
	"swap": ["frail","pin","hair","rock","speed","swap"],
	"hair": ["time","spike","poke","swap","hair","burst"],
	"fly": ["fly","wings","weak","hair","swarm","speed"],
	"flame": ["range","ring","speed","time","flame","burst"],
	"ride": ["ring","range","hair","weight","gather","swap"],
	"wind": ["wind","gather","bleed","impact","hair","stun"],
	"cloud": ["ring","cloud","gather","frail","impact","time"],
}


func _skill_button(y: float, label: String, action: String, enabled: bool, focused: bool) -> void:
	var button := Rect2(right.end.x - 110, y - 15, 110, 22)
	if enabled:
		target(button, action, 0)
	FightView.draw_box(ui, button, jade if enabled else base, mint if enabled else edge, 1)
	if focused:
		ui._bracket(button, gold)
		if enabled:
			primary = label
	_text(button.get_center().x, y, label, fg if enabled else dim, 1)


func _skill_detail(o: Dictionary) -> void:
	var id: String = o.id
	var x := right.position.x
	var w := right.size.x
	var c := Skills.check(m, room.mats, o)
	if o.t == "pas":
		var known := Skills.has_pas(m, id)
		_glyph(Vector2(x + 25, 86), PASSIVE_ICONS[id])
		_heading(PartyUI.tr_name(o), "", fg)
		if known:
			_tag(x + 74 + _width(PartyUI.tr_name(o), 20), 84, "익힘", mint)
		var cost := Skills.cost_of(m, o)
		_text(x + 64, 104, "패시브 · " + " + ".join(cost.map(func(k): return Skills.MAT_NAME[k])), soft)
		var y := _paragraph(x, 133, w, Skills.PASSIVES[id].desc, fg)
		if not known:
			var enabled: bool = not ui.read_only() and c.state == "ok"
			_cost_rule(x, y + 14, w - 119, "습득", cost)
			_skill_button(y + 14, "배우기", "learn", enabled, ui.tr_up and enabled)
			if c.state != "ok":
				_paragraph(x, y + 40, w, c.why, loss)
		if ui.tr_up and (known or ui.read_only() or c.state != "ok"):
			ui._bracket(Rect2(x - 5, 57, w + 10, right.end.y - 140), fg)
		_battle_keys(right.end.y - 62, id)
		return

	var defn: Dictionary = Skills.DEFS[id]
	var lv := Skills.level(m, id)
	var owned: bool = o.t == "up"
	var slot := Skills.bindings(m).find(id)
	var mat := Skills.main_of(id)
	var w_desc := w
	if not reach(m, id).is_empty():
		w_desc -= _reach(Vector2(right.end.x - 56, 58), 56, id) + 8
	_glyph(Vector2(x + 24, 78), FightView.skill_rows(id))
	_text(x + 58, 77, defn.name, fg, 0, 20)
	_tag(x + 66 + _width(defn.name, 20), 77, Skills.tier(lv) if owned else "미습득", gold if owned else dim)
	var sub: String = "고유 기술" if id == Skills.SIG else LINE_NAME.get(mat, "조합표 밖")
	_text(x + 58, 97, "%s · 재사용 대기 %d턴" % [sub, Fight.skill_cd(id, Skills.ups(m, id))], soft)
	_paragraph(x, 116, w_desc, defn.desc, fg, 12)
	var keys_y := right.end.y - 46
	if not TREE_ICONS.has(id):
		_chosen_ups(x, 183, w, id, keys_y - 36)
		_battle_keys(keys_y, id)
		return
	var action := id != Skills.SIG
	var focused := ui.tr_up and ui.tr_ab >= 0
	if action:
		var label := ("위치 변경 · 해제" if slot >= 0 else "전투 기술 장착") if owned else "배우기"
		var enabled: bool = not ui.read_only() and (owned or c.state == "ok")
		_skill_button(161, label, "binding" if owned else "learn", enabled, ui.tr_up and not focused)
		if owned:
			_rule(x, 161, w - 124, "연마", "%d번 장착 중" % (slot + 3) if slot >= 0 else "미장착")
		else:
			_cost_rule(x, 161, w - 119, "습득", Skills.cost_of(m, o))
	else:
		_rule(x, 161, w, "연마", "경지마다 한 가지 선택")
	var pick := ui.tr_ab if focused else PartyUI.tree_default(m, id)
	_tree(id, 175, pick, focused, owned, c.state == "ok")
	_battle_keys(keys_y, id)


func _tree(id: String, y: float, pick: int, focused: bool, owned: bool, ready: bool) -> void:
	var x := right.position.x
	var w := right.size.x
	var lv := Skills.level(m, id)
	var rows: Array = Skills.DEFS[id].up
	var bw := floorf((w - 44) / 2)
	var step := clampf(floorf((right.end.y - 114 - y) / 3), 30, 40)
	for tier in 3:
		var cy := y + tier * step + floorf((step - 8) / 2)
		var chosen := Skills.up(m, id, tier + 1)
		var current := owned and tier == lv
		var tone := gold if current else (green if tier < lv else dim)
		if tier < 2:
			ui.draw_rect(Rect2(x + 13, cy + 9, 1, step - 18), edge)
		_text(x + 13, cy + 4, Skills.tier(tier + 1), tone, 1)
		for branch in 2:
			var index := tier * 2 + branch
			var active := pick == index and focused
			var learned: bool = chosen == Skills.BRANCHES[branch]
			var r := Rect2(x + 36 + branch * (bw + 8), y + tier * step, bw, step - 8)
			target(r.grow(2), "branch", index)
			if active or learned or current:
				ui.draw_rect(r, jade if active else base.lerp(jade, 0.55))
			if active:
				ui._bracket(r, gold)
			var px := r.position.x
			_text(px + 10, cy + 4, Skills.BRANCHES[branch], gold if active else tone, 1)
			var icon: String = TREE_ICONS[id][index]
			var pixels: Array = TREE_MARKS[icon] if TREE_MARKS.has(icon) else FightView.skill_rows(icon)
			PartyUI.icon(ui, Vector2(px + 27, cy) - Vector2(pixels[0].length(), pixels.size()), pixels, 2, room)
			_text(px + 41, cy + 4, rows[tier][branch * 2], fg if active or current or learned else soft)
			if learned:
				PartyUI.icon(ui, Vector2(r.end.x - 13, cy - 3), ["....3","...3.","3.3..",".3..."], 2, room)
	var tier := pick / 2
	var branch := pick % 2
	var label: String = Skills.tier(tier + 1) + " " + Skills.BRANCHES[branch] + " · " + str(rows[tier][branch * 2])
	var top := y + step * 3 + 3
	ui.draw_rect(Rect2(x, top, w, 56), base.lerp(jade, 0.48))
	if owned and tier == lv:
		_cost_rule(x + 9, top + 16, w - 18, label, Skills.cost_of(m, {"id":id, "t":"up"}))
		if focused and ready:
			primary = "연마"
	else:
		var status := "먼저 기술 습득" if not owned else Skills.tier(lv + 1) + "부터 연마"
		if tier < lv:
			status = "연마 완료" if Skills.up(m, id, tier + 1) == Skills.BRANCHES[branch] else "다른 갈래 선택"
		_rule(x + 9, top + 16, w - 18, label, status, mint)
	_paragraph(x + 9, top + 34, w - 18, rows[tier][branch * 2 + 1], fg, 13)


## 드는 것: [기호 이름, 이름과 수, 수만, 모자란가] 줄들. 깨달음 1 다음 재료(주재료 · 부재료 차례)
func _cost_parts(cost: Array) -> Array:
	var need := Skills.tally(cost)
	var miss := Skills.missing(room.mats, cost)
	var out := [["wis", "깨달음 1", "1", int(m.get("wis", 0)) < 1]]
	for k in Skills.MAINS + Skills.SUBS:
		if need.has(k):
			out.append([k, "%s %d" % [Skills.MAT_NAME[k], need[k]], str(need[k]), miss.has(k)])
	return out


## 소제목 줄('대성 ——— ✦깨달음 1 + ▭현철 2'): 오른쪽에 드는 것을 재료 기호와 함께, 넉넉한 것은 금빛 · 모자란 것은 붉게.
## 줄이 모자라면(재료 넷) 이름 없이 기호와 수만
func _cost_rule(x: float, y: float, w: float, title: String, cost: Array) -> void:
	var parts := _cost_parts(cost)
	var plus := " + "
	var col := 1
	var total := 0.0
	for c in 2:
		total = _width(plus) * (parts.size() - 1)
		for p in parts:
			total += PartyUI.MAT_ICON_W + _width(p[1 + c])
		col = 1 + c
		if total <= w - _width(title) - 40:
			break
	_rule(x, y, w - total - 10, title)
	var cx := x + w - total
	for i in parts.size():
		var p: Array = parts[i]
		if i > 0:
			_text(cx, y, plus, soft)
			cx += _width(plus)
		PartyUI.icon(ui, Vector2(cx, y - 11), PartyUI.mat_rows(p[0]), 2, room)
		cx += PartyUI.MAT_ICON_W
		_text(cx, y, p[col], loss if p[3] else gold)
		cx += _width(p[col])


## 기술창 아래 네 칸은 현재 장착 상태만 보여 준다.
func _battle_keys(y: float, id: String) -> void:
	var w := right.size.x
	var keys := Skills.bindings(m)
	_rule(right.position.x, y, w, "전투 기술  %d/%d" % [Skills.on_list(m).size(), Skills.ACTIVE_SLOTS])
	_draw_positions(Vector2(right.position.x, y + 9), w, 38, keys, id, false)


func _draw_positions(at: Vector2, w: float, h: float, keys: Array, id: String, dialog: bool) -> void:
	var bw := (w - 6 * (Skills.ACTIVE_SLOTS - 1)) / Skills.ACTIVE_SLOTS
	for i in Skills.ACTIVE_SLOTS:
		var r := Rect2(roundf(at.x + i * (bw + 6)), at.y, floorf(bw), h)
		var skill: String = keys[i] if i < keys.size() else ""
		var selected := ui.tr_slot == i if dialog else (not ui.on_tab and skill == id)
		if dialog:
			target(r, "position", i)
		if dialog or selected:
			FightView.draw_box(ui, r, jade if selected else base, room.pcol(2) if selected else edge, 1)
		if selected and dialog:
			ui._bracket(r, gold)
		_key(r.get_center().x - 9, r.position.y + (9 if dialog else 3), str(3 + i), gold if selected else soft)
		var nm: String = Skills.DEFS[skill].name if skill != "" else "빈 칸"
		_text(r.get_center().x, r.end.y - (10 if dialog else 5), nm, fg if skill != "" else dim, 1)


func stat_dialog() -> void:
	targets.clear()
	ui.draw_rect(Rect2(Vector2.ZERO, ui._vs()), Color(ink, 0.78))
	var key: String = Items.STAT_KEYS[ui.idx]
	var stat_name: String = Items.STAT_NAME[key]
	var value: int = Items.stats(m)[key]
	var w := 320.0
	var h := 102.0
	var at := ui._reward_panel(w, h, "분배 가능 %d점" % m.pts, 7, false, "능력치 분배")
	_text(at.x + 24, at.y + 38, stat_name, fg, 0, 20)
	_change(at.x + w - 24, at.y + 38, value, value + 1)
	_text(at.x + w / 2, at.y + 65, "1점을 사용해 %s%s 올릴까요?" % [stat_name, Bubbles.josa(stat_name, "을", "를")], gold, 1)
	_text(at.x + w / 2, at.y + 83, "한 번 올리면 되돌릴 수 없습니다.", soft, 1)
	buttons(Rect2(at + Vector2(2, h), Vector2(w - 4, PartyUI.REWARD_FOOT - 2)), [[KEY_ESCAPE, "Esc", "취소"], [KEY_SPACE, "Space / Enter", "올리기"]])


func binding_dialog() -> void:
	targets.clear()
	ui.draw_rect(Rect2(Vector2.ZERO, ui._vs()), Color(ink, 0.78))
	var id: String = ui._tr_slots()[ui.tr_sel].o.id
	var keys := Skills.bindings(m)
	var prev := keys.find(id)
	var slot := ui.tr_slot
	var other: String = keys[slot] if slot < keys.size() else ""
	var action := "장착"
	var note := "%d번에 장착합니다." % (slot + 3)
	if slot == prev:
		action = "해제"
		note = "현재 위치를 선택하면 장착이 해제됩니다."
	elif other != "":
		action = "교환" if prev >= 0 else "교체"
		note = "%s%s 자리를 바꿉니다." % [Skills.DEFS[other].name, Bubbles.josa(Skills.DEFS[other].name, "과", "와")] if prev >= 0 else "%s 대신 장착합니다." % Skills.DEFS[other].name
	elif prev >= 0:
		action = "이동"
		note = "%d번에서 %d번으로 옮깁니다." % [prev + 3, slot + 3]
	var w := 416.0
	var h := 126.0
	var at := ui._reward_panel(w, h, "전투 기술", 7, false, Skills.DEFS[id].name + " 장착")
	_text(at.x + w / 2, at.y + 24, "장착할 위치를 선택하세요.", fg, 1)
	_draw_positions(at + Vector2(16, 36), w - 32, 54, keys, id, true)
	_text(at.x + w / 2, at.y + 111, note, gold if slot == prev else soft, 1)
	buttons(Rect2(at + Vector2(2, h), Vector2(w - 4, PartyUI.REWARD_FOOT - 2)), [[KEY_ESCAPE, "Esc", "취소"], [KEY_NONE, "← →", "선택"], [KEY_SPACE, "Space", action]])
