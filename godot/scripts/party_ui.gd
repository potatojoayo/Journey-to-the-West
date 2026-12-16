class_name PartyUI
extends Control
## 화면 가운데에 뜨는 창들(키보드로만 다룬다. 떠 있는 동안 걷기·전투 조작은 멈춘다):
## - party 파티 창(I, 또는 살펴보기에서 아군에 Space): 왼쪽은 캐릭터를 한 줄 목록으로(얼굴·Lv·체력·경험치·붙은 부적, 공격·방어·이동·기술,
##   장비 세 줄, 스킬 여섯 줄: 기본 공격·고유 기술·액티브 넷, 패시브 이름 세 줄로), 오른쪽은 파티 공용 장비 주머니(6칸)·소모품(6개)과
##   고른 것(장비·스킬·패시브·물건)의 설명. 방향키로 고르고 Space로 끼기·빼기·쓰기, X 두 번으로 버리기,
##   Q/E로 동료 바꾸기. 전투 중에는 볼 수만 있다(장비·소모품은 필드에서만)
## - pick 장비 고르기(붉은 궤짝 셋 중 하나, 주머니가 가득 찼을 때 떨어진 장비): Space 끼기(낀 것은 주머니로) · Enter 주머니에 · Esc 두고 가기
## - shop 떠돌이 상인: 위는 상인의 물건(사기), 아래는 주머니의 장비(팔기, 값의 25%)
## - foe 요괴 정보(살펴보기에서 요괴에 Space): 체력·공격·이동·사거리, 하는 짓, 상태
## 글은 테마 기본 글꼴, 그림(장비·소모품 기호, 얼굴)은 팔레트 색 도트

const PW := 728              # 두 칸 창 전체 폭
const PH := 404
const HALF := 360
const BAG_ROWS := 10         # 장비 주머니는 상인 창처럼 그림 + 이름 줄(바탕 없이), 열 줄씩 두 열(20칸)
const BAG_ROW_H := 18        # 주머니 한 줄 높이(그림 2배 14 + 위아래 희귀도 테두리 2픽셀씩)
const BAG_VIS := 7           # 주머니 목록은 일곱 줄만 보이고 스크롤된다(두 열이 함께, 고른 줄이 보이게)
const BAG_VIEW_H := 140      # 주머니 목록 칸 높이(보이는 일곱 줄 + 아래 세모 자리)
const CONS_ROWS := 3         # 소모품도 장비와 같은 모양: 제목 아래 세 줄씩 두 열(6개)
const CONS_ROW_H := 14       # 소모품 한 줄 높이(그림 2배 = 14, 테두리 없음)
const SHOP_ROW := 24         # 상인 창 한 줄 높이(칸 22 + 틈 2)
const DROP_T := 2.0          # 버리기: 한 번 누르고 이 안에 한 번 더
const ACTIVE_N := 4          # 액티브 칸(기본 공격 · 고유 기술 다음 3~6번 · 스킬 칸은 모두 여섯)
const PASSIVE_COLS := 3      # 패시브 이름을 세 줄로 나눠 적는다
const ICON := {
	"w": ["......7", ".....5.", "....5..", "...7...", "..5....", ".5.....", "7......"],
	"h": ["...7...", "..777..", ".7.7.7.", "7777777", "7.....7", "7777777", "......."],
	"b": [".55.55.", "5544455", "5554555", ".55455.", ".55455.", ".55555.", "......."],
	"herb": ["...3...", "..333..", ".3.3.3.", "...3...", "..333..", "...5...", "...5..."],
	"charm": ["77777", "77m77", "7mmm7", "77m77", "7m7m7", "77777", "..7.."],
}
const CHARM_MARK := {"geumgang": 6, "cheolgap": 2, "chukji": 3}
const NAMES := {"wukong": "손오공", "bajie": "저팔계", "wujing": "사오정", "sanzang": "삼장법사"}
const FOE_DESC := {
	"grunt": ["다가와 붙으면 칼로 벤다."],
	"archer": ["3칸 안에서 활을 쏜다(나무·바위가 화살을 막는다).", "아군이 둘레 8칸에 붙으면 못 쏘고, 붙은 아군만 친다(공격 절반)."],
	"rock": ["느리지만 단단하다. 붙으면 친다."],
	"fox": ["빠르게 다가와 붙으면 친다."],
	"wolfkin": ["빠르게 다가와 세게 친다."],
	"bearkin": ["느리지만 체력과 공격이 높다."],
}

var room                     # RoomDesign
var mode := ""               # "" 닫힘 · party · pick · shop · foe
var mi := 0                  # 파티 창: 보고 있는 동료
var shop_scroll := 0         # 상인 창 목록이 창보다 길면 위에서 이만큼(픽셀) 내려 보인다
var bag_scroll := 0          # 파티 창 주머니 목록: 맨 위에 보이는 줄
var focus := "bag"           # 파티 창: eq 장비 칸 · skill 스킬 칸 · pas 패시브 · bag 장비 주머니 · cons 소모품
var idx := 0
var msg := ""                # 창 아래 알림(못 한 까닭·한 일)
var drop_t := 0.0
var picks: Array = []        # 장비 고르기 차례: {title, sub, opts, full}
var sel := 0
var stock: Array = []        # 상인 물건(상인방마다 하나, 사면 빠진다)
var foe = null               # 요괴 정보: Fight.Unit
var foe_fight: Fight
var _tex := {}               # 얼굴 그림(팔레트 색으로 바꾼 것)


func _init(r) -> void:
	room = r


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _process(delta: float) -> void:
	if drop_t > 0.0:
		drop_t -= delta
		if drop_t <= 0.0 and msg.begins_with("한 번 더"):
			msg = ""
			queue_redraw()


func is_open() -> bool:
	return mode != ""


func _show(m: String) -> void:
	mode = m
	msg = ""
	drop_t = 0.0
	visible = m != ""
	mouse_filter = Control.MOUSE_FILTER_STOP if visible else Control.MOUSE_FILTER_IGNORE
	queue_redraw()
	if room.is_inside_tree():
		room._refresh_ui()   # 창이 뜨면 파티 HUD·살펴보기 정보 칸이 숨는다


func close() -> void:
	if mode == "pick" and not picks.is_empty():
		picks.pop_front()
		if not picks.is_empty():
			sel = 0
			_show("pick")
			return
	_show("")
	room.ui_closed()


func read_only() -> bool:
	return room.fight_view != null


# ---------- 여는 것 ----------
func open_party(member := 0, f := "bag") -> void:
	room.new_items = 0   # 새 아이템 뱃지는 파티 창을 열면 지운다
	mi = clampi(member, 0, room.party.size() - 1)
	focus = f
	idx = 0
	bag_scroll = 0
	_show("party")


## 장비 고르기 창(차례가 있으면 뒤에 선다). full: 주머니가 가득 차 넣을 수 없다(끼거나 두고 간다)
func open_pick(title: String, sub: String, opts: Array, full := false) -> void:
	picks.append({"title": title, "sub": sub, "opts": opts, "full": full})
	if mode != "pick":
		sel = 0
		_show("pick")


func open_shop(st: Array) -> void:
	stock = st
	idx = 0
	shop_scroll = 0
	_show("shop")


func open_foe(u, f: Fight) -> void:
	foe = u
	foe_fight = f
	_show("foe")


# ---------- 키 ----------
## 받았으면 true(창이 떠 있으면 키는 모두 여기서 끝난다)
func handle(e: InputEvent) -> bool:
	if mode == "":
		return false
	if not (e is InputEventKey):
		return e is InputEventMouseButton
	if not e.pressed:
		return true
	var d := Vector2i.ZERO
	for i in 4:
		if e.is_action_pressed(room.DIR_ACTIONS[i], true) or e.keycode == room.DIR_KEYS[i]:
			d = room.DIRS[i]
	match mode:
		"party":
			_party_key(e, d)
		"pick":
			_pick_key(e, d)
		"shop":
			_shop_key(e, d)
		"foe":
			if not e.echo and e.keycode in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_TAB]:
				close()
	queue_redraw()
	return true


func _party_key(e: InputEventKey, d: Vector2i) -> void:
	if d != Vector2i.ZERO:
		_nav(d)
		if msg.begins_with("한 번 더") or not e.echo:
			msg = ""
		drop_t = 0.0
		return
	if e.echo:
		return
	match e.keycode:
		KEY_ESCAPE, KEY_I, KEY_TAB:
			close()
		KEY_Q:
			mi = posmod(mi - 1, room.party.size())
			msg = ""
		KEY_E:
			mi = posmod(mi + 1, room.party.size())
			msg = ""
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			_party_act()
		KEY_X, KEY_DELETE, KEY_BACKSPACE:
			_party_drop()


func _nav(d: Vector2i) -> void:
	var pn: int = room.party[mi].get("passives", []).size()
	match focus:
		"eq":
			if d.y < 0:
				idx = maxi(idx - 1, 0)
			elif d.y > 0:
				if idx < 2:
					idx += 1
				else:
					focus = "skill"
					idx = 0
			elif d.x > 0:
				focus = "bag" if idx < 2 else "cons"
				idx = 0
		"skill":
			if d.y < 0:
				if idx > 0:
					idx -= 1
				else:
					focus = "eq"
					idx = 2
			elif d.y > 0:
				if idx < 1 + ACTIVE_N:
					idx += 1
				elif pn > 0:
					focus = "pas"
					idx = 0
			elif d.x > 0:
				focus = "cons"
				idx = 0
		"pas":
			var col := idx % PASSIVE_COLS
			if d.x < 0 and col > 0:
				idx -= 1
			elif d.x > 0:
				if col < PASSIVE_COLS - 1 and idx + 1 < pn:
					idx += 1
				else:
					focus = "cons"
					idx = 0
			elif d.y < 0:
				if idx >= PASSIVE_COLS:
					idx -= PASSIVE_COLS
				else:
					focus = "skill"
					idx = 1 + ACTIVE_N
			elif d.y > 0 and idx + PASSIVE_COLS < pn:
				idx += PASSIVE_COLS
		"bag":   # 열 줄씩 두 열(왼쪽 0~9, 오른쪽 10~19, 일곱 줄만 보이고 스크롤). 위아래·옆은 든 장비 사이로만(빈 줄은 건너뛴다)
			var n: int = room.bag.size()
			var col := idx / BAG_ROWS
			var row := idx % BAG_ROWS
			if d.x < 0:
				if col == 0:
					focus = "eq"
					idx = mini(row, 2)
				else:
					idx -= BAG_ROWS
			elif d.x > 0:
				if idx + BAG_ROWS < n:
					idx += BAG_ROWS
				elif col == 0 and n > BAG_ROWS:   # 오른쪽 열이 짧으면 그 열 맨 아래로
					idx = n - 1
			elif d.y < 0 and row > 0:
				idx -= 1
			elif d.y > 0:
				if row < BAG_ROWS - 1 and idx + 1 < n:
					idx += 1
				else:   # 아래 소모품의 같은 열 맨 위로(그 열이 비었으면 첫 줄)
					focus = "cons"
					idx = _land_top(_cons_list().size(), CONS_ROWS, col)
		"cons":   # 세 줄씩 두 열(장비와 같은 모양). 든 것 사이로만
			var kn := _cons_list().size()
			var col := idx / CONS_ROWS
			var row := idx % CONS_ROWS
			if d.x < 0:
				if col == 0:
					focus = "eq"
					idx = 2
				else:
					idx -= CONS_ROWS
			elif d.x > 0:
				if idx + CONS_ROWS < kn:
					idx += CONS_ROWS
				elif col == 0 and kn > CONS_ROWS:
					idx = kn - 1
			elif d.y < 0:
				if row > 0:
					idx -= 1
				else:   # 위 주머니의 같은 열 맨 아래 장비로(그 열이 비었으면 왼쪽 열)
					focus = "bag"
					idx = _land_bottom(room.bag.size(), BAG_ROWS, col)
			elif d.y > 0 and row < CONS_ROWS - 1 and idx + 1 < kn:
				idx += 1


## 주머니 목록 스크롤: 고른 줄(주머니에 있을 때)이 보이는 일곱 줄 안에 오게, 든 줄 수를 넘지 않게
func fit_bag_scroll() -> void:
	if focus == "bag":
		var row := idx % BAG_ROWS
		if row < bag_scroll:
			bag_scroll = row
		elif row >= bag_scroll + BAG_VIS:
			bag_scroll = row - BAG_VIS + 1
	bag_scroll = clampi(bag_scroll, 0, maxi(0, mini(room.bag.size(), BAG_ROWS) - BAG_VIS))


## 두 열 목록(rows줄씩, 든 것 n개)의 col열 맨 위 자리. 그 열이 비었으면 0
func _land_top(n: int, rows: int, col: int) -> int:
	return col * rows if col * rows < n else 0


## 두 열 목록의 col열 맨 아래 든 자리. 그 열이 비었으면 왼쪽 열 맨 아래, 다 비었으면 0
func _land_bottom(n: int, rows: int, col: int) -> int:
	if col == 1 and n > rows:
		return n - 1
	return maxi(0, mini(n, rows) - 1)


## 스킬 칸 여섯: 1 기본 공격 · 2 고유 기술 · 3~6 액티브(빈 칸은 null).
## 칸마다 {name, kind, lv(0이면 레벨 없음), cd(0이면 매 턴), desc, up: 고른 강화 글들}
func _skills(m: Dictionary) -> Array:
	var st := Items.stats(m)
	var g := Items.fx(m)
	var out: Array = [
		{"name": "찌르기", "kind": "기본 공격", "lv": 0, "cd": 0, "desc": "붙은 요괴 하나 %d 피해, 1칸 민다" % st.atk, "up": []},
		{"name": "늘어나라 여의봉!", "kind": "고유 기술", "lv": int(m.get("sig_lv", 1)),
			"cd": maxi(mini(2, Fight.STRETCH_CD), Fight.STRETCH_CD - int(g.get("stretch_cd", 0))),
			"desc": "일직선 %d칸, 처음 맞은 요괴 %d 피해, %d칸째까지 민다" % [Fight.STRETCH_LEN, Fight.STRETCH_DMG + int(g.get("stretch_dmg", 0)), Fight.STRETCH_LEN + 1],
			"up": m.get("sig_up", [])},
	]
	var acts: Array = m.get("actives", [])
	for i in ACTIVE_N:
		out.append(acts[i] if i < acts.size() else null)
	return out


func _cons_list() -> Array:
	return Items.CONS_ORDER.filter(func(k): return int(room.items.get(k, 0)) > 0)


func _party_act() -> void:
	if focus in ["skill", "pas"]:
		msg = "스킬은 레벨업 때 고른다"
		return
	if read_only():
		msg = "전투 중에는 볼 수만 있다"
		return
	var m: Dictionary = room.party[mi]
	match focus:
		"eq":
			var s: String = Items.SLOTS[idx]
			var it = m.eq.get(s)
			if it == null:
				msg = "주머니의 장비를 골라 Space로 낀다"
			elif room.bag.size() >= Items.BAG_N:
				msg = "주머니가 가득 찼다"
			else:
				Items.wear(m, s, null)
				room.bag.append(it)
				msg = "%s을(를) 뺐다" % it.name
		"bag":
			if idx >= room.bag.size():
				msg = "빈 칸이다"
				return
			var it: Dictionary = room.bag[idx]
			if not Items.can_wear(m, it):
				msg = "%s만 낄 수 있다" % Items.who(it).trim_suffix(" 전용")
				return
			var old = Items.wear(m, it.s, it)
			if old != null:
				room.bag[idx] = old
			else:
				room.bag.remove_at(idx)
			msg = "%s을(를) 꼈다" % it.name
		"cons":
			var ks := _cons_list()
			if idx >= ks.size():
				msg = "빈 칸이다"
				return
			var k: String = ks[idx]
			var why := Items.use(room.party, room.items, k)
			msg = why if why != "" else "%s · %s" % [Items.CONS[k].name, "체력이 올랐다" if k == "herb" else "다음 전투에 붙는다"]
	room._refresh_hud()


func _party_drop() -> void:
	if focus in ["skill", "pas"]:
		msg = "스킬은 버릴 수 없다"
		return
	if read_only():
		msg = "전투 중에는 볼 수만 있다"
		return
	var name := ""
	match focus:
		"eq":
			msg = "낀 장비는 먼저 빼서(Space) 주머니에서 버린다"
			return
		"bag":
			if idx < room.bag.size():
				name = room.bag[idx].name
		"cons":
			var ks := _cons_list()
			if idx < ks.size():
				name = Items.CONS[ks[idx]].name
	if name == "":
		msg = "빈 칸이다"
		return
	if drop_t <= 0.0:
		drop_t = DROP_T
		msg = "한 번 더 X를 누르면 %s을(를) 버린다" % name
		return
	drop_t = 0.0
	if focus == "bag":
		room.bag.remove_at(idx)
	else:
		var k: String = _cons_list()[idx]
		room.items[k] = int(room.items[k]) - 1
		if room.items[k] <= 0:
			room.items.erase(k)
	msg = "%s을(를) 버렸다" % name
	room._refresh_hud()


func _pick_key(e: InputEventKey, d: Vector2i) -> void:
	var pk: Dictionary = picks[0]
	if d.x != 0:
		sel = clampi(sel + d.x, 0, pk.opts.size() - 1)
		msg = ""
		return
	if e.echo:
		return
	match e.keycode:
		KEY_ESCAPE:
			room.show_toast("두고 갔다")
			close()
		KEY_SPACE:
			var it: Dictionary = pk.opts[sel]
			var m = _wearer(it)
			if m == null:
				msg = "낄 수 있는 동료가 없다"
				return
			var old = Items.wear(m, it.s, it)
			var t := "%s: %s을(를) 꼈다" % [NAMES.get(m.id, m.id), it.name]
			if old != null:
				if room.bag.size() < Items.BAG_N:
					room.bag.append(old)
					t += " · %s은(는) 주머니에" % old.name
				else:
					t += " · 주머니가 가득 차 %s을(를) 버렸다" % old.name
			room.show_toast(t)
			room._refresh_hud()
			close()
		KEY_ENTER, KEY_KP_ENTER:
			if room.bag.size() >= Items.BAG_N:
				msg = "주머니가 가득 찼다(%d칸)" % Items.BAG_N
				return
			room.bag.append(pk.opts[sel])
			room.show_toast("%s을(를) 주머니에 넣었다" % pk.opts[sel].name)
			close()


func _wearer(it: Dictionary):
	for m in room.party:
		if Items.can_wear(m, it):
			return m
	return null


func _shop_rows() -> Array:
	var out := []
	for i in stock.size():
		out.append(["buy", i])
	for i in room.bag.size():
		out.append(["sell", i])
	return out


func _shop_key(e: InputEventKey, d: Vector2i) -> void:
	var rows := _shop_rows()
	if d.y != 0:
		idx = clampi(idx + d.y, 0, maxi(0, rows.size() - 1))
		msg = ""
		return
	if e.echo:
		return
	match e.keycode:
		KEY_ESCAPE, KEY_TAB:
			close()
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			if idx >= rows.size():
				return
			var row: Array = rows[idx]
			if row[0] == "buy":
				var it: Dictionary = stock[row[1]]
				var pr := Items.price(it)
				if room.coins < pr:
					msg = "엽전이 모자란다(%d닢)" % pr
				elif room.bag.size() >= Items.BAG_N:
					msg = "주머니가 가득 찼다"
				else:   # 산 장비는 바로 끼지 않고 주머니에(끼는 건 파티 창에서)
					room.coins -= pr
					stock.remove_at(row[1])
					room.bag.append(it)
					msg = "%s을(를) 사서 주머니에 넣었다" % it.name
			else:
				var it: Dictionary = room.bag[row[1]]
				room.bag.remove_at(row[1])
				room.coins += Items.sell_price(it)
				msg = "%s을(를) 팔았다(엽전 +%d)" % [it.name, Items.sell_price(it)]
			idx = clampi(idx, 0, maxi(0, _shop_rows().size() - 1))
			room._refresh_hud()


# ---------- 그리기 도우미(살펴보기 정보 칸도 쓴다) ----------
static func bold_font(font: Font) -> Font:
	var b := FontVariation.new()
	b.base_font = font
	b.variation_embolden = 0.6
	return b


static func text(ci: CanvasItem, font: Font, at: Vector2, t: String, size: int, col: Color, align := 0) -> void:
	var tw := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	ci.draw_string(font, (at - Vector2(tw * align / 2.0, 0)).round(), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


static func bar(ci: CanvasItem, r: Rect2, frac: float, col: Color, back: Color) -> void:
	ci.draw_rect(r, back)
	var w := roundf(r.size.x * clampf(frac, 0.0, 1.0))
	if w > 0.0:
		ci.draw_rect(Rect2(r.position, Vector2(w, r.size.y)), col)


## 글을 폭 w 안에 낱말(띄어쓰기) 단위로 나눈다
static func wrap_text(font: Font, t: String, size: int, w: float) -> PackedStringArray:
	var out := PackedStringArray()
	var cur := ""
	for word in t.split(" "):
		var tryt := word if cur == "" else cur + " " + word
		if cur != "" and font.get_string_size(tryt, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > w:
			out.append(cur)
			cur = word
		else:
			cur = tryt
	if cur != "":
		out.append(cur)
	return out


static func caps_width(ci: CanvasItem, caps: Array) -> float:
	var font: Font = ThemeDB.fallback_font
	var x := 0.0
	for p in caps:
		x += _cap_w(font, p[0]) + 6
	return x - 6


static func _cap_w(font: Font, k: String) -> int:
	var w := maxi(18, int(font.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x) + 12)
	return w + w % 2


## 키 줄(전투 키와 같은 밝은 회색 키보드 키 + 아래에 하는 일): [키, 하는 일]
static func draw_caps(ci: CanvasItem, at: Vector2, caps: Array, rm) -> void:
	var font: Font = ThemeDB.fallback_font
	var x := at.x
	for p in caps:
		var w := _cap_w(font, p[0])
		var r := Rect2(x, at.y, w, KeyCapsH)
		FightView.draw_key(ci, r, FightView.key_col(rm), p[0], font, 9, rm.pcol(0))
		text(ci, font, Vector2(r.get_center().x, r.end.y + 13), p[1], 9, rm.pcol(4), 1)
		x += w + 6

const KeyCapsH := 16


## 도트 기호(글자 = 팔레트 번호, m = mark 색)
static func icon(ci: CanvasItem, at: Vector2, rows: Array, s: float, rm, mark := 7, dim := false) -> void:
	for j in rows.size():
		var row: String = rows[j]
		for k in row.length():
			var ch := row[k]
			if ch == ".":
				continue
			var c: Color = rm.pcol(mark if ch == "m" else int(ch))
			if dim:
				c = c.darkened(0.65)
			ci.draw_rect(Rect2(at + Vector2(k, j) * s, Vector2(s, s)), c)


func _bracket(r: Rect2, col: Color) -> void:
	var L := 7.0
	for p in [r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), r.end]:
		var sx: bool = p.x == r.position.x
		var sy: bool = p.y == r.position.y
		draw_rect(Rect2(p.x if sx else p.x - L, p.y if sy else p.y - 2, L, 2), col)
		draw_rect(Rect2(p.x if sx else p.x - 2, p.y if sy else p.y - L, 2, L), col)


func _box(r: Rect2) -> void:
	FightView.draw_box(self, r, Color(room.pcol(0), 0.94), FightView.line_col(room))


func _rule(x0: float, x1: float, y: float) -> void:
	draw_rect(Rect2(x0, y, x1 - x0, 1), FightView.line_col(room, true))


func _rar_col(it: Dictionary) -> Color:
	return room.pcol(rar_slot(it.rar))


func _item_icon(at: Vector2, k: String, s: float, dim := false, rar := "", ring_s := 1.0) -> void:
	item_icon(self, at, k, s, room, dim, rar, ring_s)


## 희귀도 색(희귀 금빛 7 · 일반 크림 4): 이름 글자·테두리·띠 막대
static func rar_slot(rar: String) -> int:
	return 7 if rar == "r" else 4


## 희귀도 테두리 도트: 그림(up배로 키운 것) 둘레 8방향 한 도트 검은 띠(0), 그 바깥 4방향 한 도트 희귀도 색(-1, 그릴 때 정한다).
## 모서리는 저절로 깎여 그림 모양을 따라 둥글게 감싼다. {Vector2i(키운 격자 자리): 0 또는 -1}, 그림·배율마다 한 번 셈
static var _rings := {}
static func ring_of(k: String, up := 1) -> Dictionary:
	var key := "%s/%d" % [k, up]
	if _rings.has(key):
		return _rings[key]
	var fill := {}
	var rows: Array = ICON[k]
	for j in rows.size():
		for i in (rows[j] as String).length():
			if rows[j][i] != ".":
				for v in up:
					for u in up:
						fill[Vector2i(i * up + u, j * up + v)] = true
	var band := {}
	for p in fill:
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var q: Vector2i = p + Vector2i(dx, dy)
				if not fill.has(q):
					band[q] = 0
	var out := {}
	for p in band:
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q: Vector2i = p + d
			if not fill.has(q) and not band.has(q):
				out[q] = -1
	out.merge(band, true)
	_rings[key] = out
	return out


## 아이템 아이콘(k: 장비 칸 w·h·b 또는 소모품 이름. 부적은 부적 그림에 그 부적 빛깔 표시). 말풍선도 쓴다.
## rar(장비 희귀도 m·r)를 주면 둘레에 희귀도 테두리. ring_s: 테두리 도트 크기(1이면 한 픽셀씩 얇게 — 줄이 빽빽한 목록 · s면 그림 도트만큼 굵게)
static func item_icon(ci: CanvasItem, at: Vector2, k: String, s: float, rm, dim := false, rar := "", ring_s := 1.0) -> void:
	if ICON.has(k):
		if rar != "":
			var up := maxi(1, roundi(s / ring_s))
			var rc: Color = rm.pcol(rar_slot(rar))
			var ring := ring_of(k, up)
			for p in ring:
				var c: Color = rc if ring[p] < 0 else rm.pcol(0)
				if dim:
					c = c.darkened(0.65)
				ci.draw_rect(Rect2(at + Vector2(p) * (s / up), Vector2(s / up, s / up)), c)
		icon(ci, at, ICON[k], s, rm, 7, dim)
	else:   # 부적
		icon(ci, at + Vector2(s, 0), ICON.charm, s, rm, CHARM_MARK.get(k, 7), dim)


## 얼굴 그림: 손오공은 서 있는 그림(아래 보기), 그 밖은 HUD 얼굴 도트
func _portrait(id: String) -> Texture2D:
	if _tex.has(id):
		return _tex[id]
	var tex: Texture2D = null
	if id == "wukong":
		tex = paletted(load(RoomDesign.GL + "wukong_walk.png"), Rect2i(0, 0, 16, 16), room)
	_tex[id] = tex
	return tex


## 회색 도트 그림(8단계 = 팔레트 번호)을 팔레트 색 그림으로
static func paletted(src: Texture2D, region: Rect2i, rm) -> ImageTexture:
	var img := src.get_image().get_region(region)
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.0:
				img.set_pixel(x, y, rm.pcol(clampi(roundi(c.r * 7.0), 0, 7)))
	return ImageTexture.create_from_image(img)


# ---------- 그리기 ----------
func _draw() -> void:
	if mode == "":
		return
	draw_rect(Rect2(Vector2.ZERO, _vs()), Color(room.pcol(0), 0.72))
	match mode:
		"party":
			_draw_party()
		"pick":
			_draw_pick()
		"shop":
			_draw_shop()
		"foe":
			_draw_foe()


## 화면 크기(창은 화면 층에 붙어 있어 화면 전체를 쓴다)
func _vs() -> Vector2:
	return get_viewport_rect().size


func _origin() -> Vector2:
	return ((_vs() - Vector2(PW, PH)) / 2.0).round() + Vector2(0, 4)


func _draw_party() -> void:
	var font := get_theme_default_font()
	var bold := bold_font(font)
	var o := _origin()
	var m: Dictionary = room.party[mi]
	var L := Rect2(o, Vector2(HALF, PH))
	var R := Rect2(o + Vector2(PW - HALF, 0), Vector2(HALF, PH))
	text(self, bold, Vector2(_vs().x / 2, o.y - 8), "파티", 12, room.pcol(7), 1)
	_box(L)
	_box(R)
	var dim: Color = room.pcol(4).darkened(0.4)
	var lx := L.position.x + 12
	var ly := L.position.y
	# 동료 이름(보고 있는 동료는 금빛) · Q/E
	var nx := lx
	for i in room.party.size():
		var nm: String = NAMES.get(room.party[i].id, room.party[i].id)
		text(self, bold if i == mi else font, Vector2(nx, ly + 18), nm, 11, room.pcol(7) if i == mi else dim)
		nx += font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 14
	if room.party.size() > 1:
		draw_caps(self, Vector2(L.end.x - 58, ly + 5), [["Q", ""], ["E", ""]], room)
	_rule(L.position.x + 6, L.end.x - 6, ly + 28)
	# 얼굴 · 이름 · Lv · 체력 · 경험치 · 붙은 부적(이름 줄 오른쪽)
	var st := Items.stats(m)
	var pr := Rect2(lx, ly + 36, 48, 48)
	FightView.frame_round(self, pr, FightView.line_col(room, true), 1.0)
	var tex := _portrait(m.id)
	if tex != null:
		draw_texture_rect(tex, pr, false)
	else:
		icon(self, pr.position + Vector2(4, 4), room.party_hud.FACES.get(m.id, room.party_hud.FACES.wukong), 6, room)
	var hx := lx + 60
	text(self, bold, Vector2(hx, ly + 50), NAMES.get(m.id, m.id), 15, room.pcol(4))
	text(self, bold, Vector2(hx + bold.get_string_size(NAMES.get(m.id, m.id), HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 10, ly + 50), "Lv %d" % m.lv, 11, room.pcol(7))
	text(self, font, Vector2(hx, ly + 67), "체력", 9, dim)
	bar(self, Rect2(hx + 34, ly + 61, 120, 5), float(m.hp) / st.max, room.pcol(6), FightView.slot_col(room))
	text(self, bold, Vector2(hx + 162, ly + 67), "%d/%d" % [m.hp, st.max], 9, room.pcol(4))
	text(self, font, Vector2(hx, ly + 81), "경험치", 9, dim)
	bar(self, Rect2(hx + 34, ly + 77, 120, 3), float(m.xp) / RoomDesign.xp_need(m.lv), room.pcol(3), FightView.slot_col(room))
	text(self, bold, Vector2(hx + 162, ly + 81), "%d/%d" % [m.xp, RoomDesign.xp_need(m.lv)], 9, room.pcol(4))
	var bx := L.end.x - 12   # 붙은 부적: 이름 줄 오른쪽 끝부터 왼쪽으로(다음 전투 하나 동안)
	for b in m.buffs:
		var nm: String = Items.CONS[b].name if Items.CONS.has(b) else String(b)
		bx -= font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		text(self, font, Vector2(bx, ly + 48), nm, 9, room.pcol(4))
		_item_icon(Vector2(bx - 14, ly + 38), b, 2)
		bx -= 24
	# 능력치(장비 몫은 초록 +n)
	var base: Dictionary = Items.CHARS.get(m.id, Items.CHARS.wukong)
	var y := ly + 104
	var cols := [["공격", "atk"], ["방어", "def"], ["이동", "move"], ["기술", "tech"]]
	for i in cols.size():
		var x := lx + i * 86
		text(self, font, Vector2(x, y), cols[i][0], 9, dim)
		text(self, bold, Vector2(x + 28, y + 1), str(st[cols[i][1]]), 13, room.pcol(4))
		var plus := int(st[cols[i][1]]) - int(base[cols[i][1]])
		if plus > 0:
			text(self, bold, Vector2(x + 42, y), "+%d" % plus, 9, room.pcol(3))
	_rule(L.position.x + 6, L.end.x - 6, ly + 113)
	# 장비 세 줄: 칸 · 이름(효과는 오른쪽 설명 칸)
	var want := ""
	if focus == "bag" and idx < room.bag.size():
		want = room.bag[idx].s
	text(self, bold, Vector2(lx - 2, ly + 130), "장비", 11, FightView.head_col(room))
	for k in 3:
		var s: String = Items.SLOTS[k]
		var it = m.eq.get(s)
		var ry := ly + 136 + k * 18
		var row := Rect2(L.position.x + 6, ry - 1, HALF - 12, 18)
		if focus == "eq" and idx == k:
			FightView.fill_round(self, row, FightView.sel_col(room))
			_bracket(row, FightView.cursor_col(room))
		elif want == s:   # 주머니에서 고른 장비가 들어갈 칸: 각진 점선
			FightView.frame_dash(self, row, FightView.line_col(room), 2.0, 4.0, 4.0)
		_item_icon(Vector2(lx + 1, ry + 1), s, 2, it == null, "" if it == null else it.rar)
		text(self, font, Vector2(lx + 24, ry + 12), Items.SLOT_NAME[s], 9, dim)
		if it == null:
			text(self, font, Vector2(lx + 52, ry + 12), "비어 있음", 10, dim)
		else:
			text(self, bold, Vector2(lx + 52, ry + 12), it.name, 10, _rar_col(it))
	_rule(L.position.x + 6, L.end.x - 6, ly + 196)
	# 스킬 여섯 줄: 번호 · 이름 · 강화 레벨(점 셋) · 쿨타임
	var sk := _skills(m)
	text(self, bold, Vector2(lx - 2, ly + 212), "스킬", 11, FightView.head_col(room))
	text(self, font, Vector2(L.end.x - 12, ly + 212), "액티브 %d/%d" % [sk.slice(2).filter(func(v): return v != null).size(), ACTIVE_N], 9, dim, 2)
	for i in sk.size():
		var v = sk[i]
		var sy := ly + 218 + i * 17
		if focus == "skill" and idx == i:
			FightView.fill_round(self, Rect2(L.position.x + 6, sy - 1, HALF - 12, 17), FightView.sel_col(room))
			_bracket(Rect2(L.position.x + 6, sy - 1, HALF - 12, 17), FightView.cursor_col(room))
		text(self, bold, Vector2(lx, sy + 12), str(i + 1), 10, room.pcol(7) if v != null else dim)
		if v == null:
			text(self, font, Vector2(lx + 14, sy + 12), "빈 칸", 10, dim)
			continue
		text(self, bold, Vector2(lx + 14, sy + 12), v.name, 10, room.pcol(4))
		if int(v.lv) > 0:
			for k in 3:
				var dot := Rect2(lx + 200 + k * 8, sy + 6, 5, 5)
				if k < int(v.lv):
					draw_rect(dot, room.pcol(7))
				else:
					FightView.frame_round(self, dot, dim.darkened(0.3), 1.0)
		text(self, font, Vector2(L.end.x - 12, sy + 12), String(v.kind) if int(v.cd) == 0 else "쿨 %d" % int(v.cd), 9, dim, 2)
	_rule(L.position.x + 6, L.end.x - 6, ly + 326)
	# 패시브: 제목 옆부터 이름을 세 줄로(효과는 오른쪽 설명 칸)
	var ps: Array = m.get("passives", [])
	text(self, bold, Vector2(lx - 2, ly + 342), "패시브", 11, FightView.head_col(room))
	if ps.is_empty():
		text(self, font, Vector2(lx + 50, ly + 342), "아직 없음 · 레벨업 때 고른다", 9, dim)
	var pw := (HALF - 12 - 50 - 12) / float(PASSIVE_COLS)
	for i in ps.size():
		var px := lx + 50 + (i % PASSIVE_COLS) * pw
		var py := ly + 342 + (i / PASSIVE_COLS) * 14
		if focus == "pas" and idx == i:
			FightView.fill_round(self, Rect2(px - 5, py - 11, pw - 2, 15), FightView.sel_col(room), 1.0)
			_bracket(Rect2(px - 5, py - 11, pw - 2, 15), FightView.cursor_col(room))
		text(self, bold if ps[i].get("legend", false) else font, Vector2(px, py), ps[i].name, 10, room.pcol(7) if ps[i].get("legend", false) else room.pcol(4))
	# 오른쪽: 장비 주머니 · 소모품
	var rx := R.position.x + 12
	var ry0 := R.position.y
	text(self, bold, Vector2(rx - 2, ry0 + 18), "장비", 11, FightView.head_col(room))
	text(self, font, Vector2(R.end.x - 12, ry0 + 18), "%d/%d" % [room.bag.size(), Items.BAG_N], 9, dim, 2)
	var colw := (HALF - 24 - 8) / 2.0
	var used := mini(room.bag.size(), BAG_ROWS)   # 든 줄 수(오른쪽 열은 왼쪽 열이 다 차야 쓴다)
	fit_bag_scroll()
	for i in Items.BAG_N:
		var vr := i % BAG_ROWS - bag_scroll
		if vr < 0 or vr >= BAG_VIS:
			continue
		var x0 := rx + (i / BAG_ROWS) * (colw + 8)
		var y0 := ry0 + 24 + vr * BAG_ROW_H
		var it = room.bag[i] if i < room.bag.size() else null
		var r := Rect2(x0 - 6, y0, colw + 2, BAG_ROW_H)
		if focus == "bag" and idx == i:
			FightView.fill_round(self, r, FightView.sel_col(room), 1.0)
			_bracket(r, FightView.cursor_col(room))
		if it == null:   # 빈 칸은 아무것도 그리지 않는다
			continue
		_item_icon(Vector2(x0, y0 + 2), it.s, 2, false, it.rar)
		text(self, bold if it.rar == "r" else font, Vector2(x0 + 20, y0 + 13), it.name, 10, _rar_col(it))
	# 가려진 줄이 있으면 목록 위·아래 가운데에 작은 세모(상인 창과 같다)
	var mx := R.get_center().x
	if bag_scroll > 0:
		draw_colored_polygon(PackedVector2Array([Vector2(mx - 5, ry0 + 22), Vector2(mx + 5, ry0 + 22), Vector2(mx, ry0 + 17)]), FightView.cursor_col(room))
	if used - bag_scroll > BAG_VIS:
		var by := ry0 + 24 + BAG_VIS * BAG_ROW_H + 2
		draw_colored_polygon(PackedVector2Array([Vector2(mx - 5, by), Vector2(mx + 5, by), Vector2(mx, by + 5)]), FightView.cursor_col(room))
	# 소모품: 장비와 같은 모양(제목 · 개수, 그림 · 이름 · 몇 개 줄을 세 줄씩 두 열)
	var ks := _cons_list()
	var yc := ry0 + 24 + BAG_VIEW_H + 4
	text(self, bold, Vector2(rx - 2, yc + 18), "소모품", 11, FightView.head_col(room))
	text(self, font, Vector2(R.end.x - 12, yc + 18), "%d/%d" % [Items.count(room.items), Items.ITEM_N], 9, dim, 2)
	for i in Items.ITEM_N:
		var x0 := rx + (i / CONS_ROWS) * (colw + 8)
		var y0 := yc + 24 + (i % CONS_ROWS) * CONS_ROW_H
		var r := Rect2(x0 - 6, y0, colw + 2, CONS_ROW_H)
		if focus == "cons" and idx == i:
			FightView.fill_round(self, r, FightView.sel_col(room), 1.0)
			_bracket(r, FightView.cursor_col(room))
		if i >= ks.size():   # 빈 칸은 아무것도 그리지 않는다
			continue
		_item_icon(Vector2(x0, y0), ks[i], 2)
		text(self, font, Vector2(x0 + 18, y0 + 11), Items.CONS[ks[i]].name, 10, room.pcol(4))
		text(self, bold, Vector2(r.end.x - 8, y0 + 11), "×%d" % int(room.items[ks[i]]), 9, room.pcol(4), 2)
	# 고른 것의 설명
	var cy := ry0 + 24 + BAG_VIEW_H + 4 + 24 + CONS_ROWS * CONS_ROW_H + 12
	_rule(R.position.x + 6, R.end.x - 6, cy - 6)
	var cw := HALF - 24
	match focus:
		"eq":
			var s: String = Items.SLOTS[idx]
			var it = m.eq.get(s)
			if it == null:
				text(self, bold, Vector2(rx, cy + 14), "%s 칸 · 비어 있음" % Items.SLOT_NAME[s], 13, dim)
				text(self, font, Vector2(rx, cy + 36), "주머니의 장비를 골라 Space로 낀다", 10, dim)
			else:
				_card(it, Vector2(rx, cy), cw, font, bold)
		"bag":
			if idx < room.bag.size():
				var it: Dictionary = room.bag[idx]
				var bot := _card(it, Vector2(rx, cy), cw, font, bold)
				var cur = m.eq.get(it.s)
				text(self, font, Vector2(rx, bot + 14), "지금 %s: %s" % [Items.SLOT_NAME[it.s], cur.name if cur != null else "비어 있음"], 9, dim)
				if cur != null:   # 지금 낀 것의 효과(아래 단추 줄에 닿으면 거기까지만, 잘린 줄 끝은 …)
					var cy2 := bot + 27
					var ws: Array = []
					for l in Items.lines_of(cur):
						ws.append_array(wrap_text(font, l, 9, cw))
					for j in ws.size():
						if cy2 > R.end.y - 42:
							break
						var w: String = ws[j]
						if j + 1 < ws.size() and cy2 + 12 > R.end.y - 42:
							w += " …"
						text(self, font, Vector2(rx + 8, cy2), w, 9, dim.darkened(0.25))
						cy2 += 12
			else:
				text(self, bold, Vector2(rx, cy + 14), "빈 칸", 13, dim)
				text(self, font, Vector2(rx, cy + 36), "궤짝·상인·요괴 무리에게서 장비를 얻는다", 10, dim)
		"skill":
			var v = sk[idx]
			if v == null:
				text(self, bold, Vector2(rx, cy + 14), "%d번 · 빈 액티브 칸" % (idx + 1), 13, dim)
				var yy := cy + 36
				for w in wrap_text(font, "레벨업 때 새 액티브를 배우면 들어간다. 액티브 칸 %d개가 다 차면 하나를 빼고 배운다(뺀 스킬의 강화도 사라진다)" % ACTIVE_N, 10, cw):
					text(self, font, Vector2(rx, yy), w, 10, dim)
					yy += 14
			else:
				_skill_card(v, Vector2(rx, cy), cw, font, bold)
		"pas":
			if idx < ps.size():
				text(self, bold, Vector2(rx, cy + 14), ps[idx].name, 14, room.pcol(7) if ps[idx].get("legend", false) else room.pcol(4))
				text(self, font, Vector2(rx, cy + 32), "패시브 · 전설" if ps[idx].get("legend", false) else "패시브", 9, dim)
				var yy := cy + 52
				for w in wrap_text(font, ps[idx].desc, 11, cw):
					text(self, bold, Vector2(rx, yy), w, 11, room.pcol(4))
					yy += 15
		"cons":
			if idx < ks.size():
				var k: String = ks[idx]
				text(self, bold, Vector2(rx, cy + 14), Items.CONS[k].name, 14, room.pcol(4))
				text(self, font, Vector2(rx, cy + 32), "소모품 · 필드에서만 쓴다", 9, dim)
				var yy := cy + 52
				for w in wrap_text(font, Items.CONS[k].desc, 11, cw):
					text(self, bold, Vector2(rx, yy), w, 11, room.pcol(4))
					yy += 15
			else:
				text(self, bold, Vector2(rx, cy + 14), "빈 칸", 13, dim)
				text(self, font, Vector2(rx, cy + 36), "작은 함에서 약초와 부적이 나온다", 10, dim)
	if msg != "":
		text(self, bold, Vector2(rx, R.end.y - 52), msg, 10, room.pcol(7))
	var caps := [["방향키", "고르기"]]
	if read_only():
		caps.append(["Esc", "닫기"])
		text(self, font, Vector2(rx, R.end.y - 52 + (14 if msg != "" else 0)), "전투 중에는 볼 수만 있다", 9, dim)
	elif focus in ["skill", "pas"]:
		caps.append(["Esc", "닫기"])
	else:
		caps.append(["Space", {"eq": "빼기", "bag": "끼기", "cons": "쓰기"}[focus]])
		caps.append(["X", "버리기"])
		caps.append(["Esc", "닫기"])
	draw_caps(self, Vector2(rx, R.end.y - 38), caps, room)


## 스킬 설명(이름 · 종류·레벨·쿨타임 · 하는 일 · 고른 강화). 쓴 아래 끝 y
func _skill_card(v: Dictionary, at: Vector2, w: float, font: Font, bold: Font) -> float:
	var dim: Color = room.pcol(4).darkened(0.4)
	text(self, bold, at + Vector2(0, 14), v.name, 14, room.pcol(4))
	var sub := [String(v.kind)]
	if int(v.lv) > 0:
		sub.append("Lv %d/3" % int(v.lv))
	sub.append("매 턴" if int(v.cd) == 0 else "쿨타임 %d턴" % int(v.cd))
	text(self, font, at + Vector2(0, 32), " · ".join(sub), 9, dim)
	var y := at.y + 52
	for l in wrap_text(font, v.desc, 11, w):
		text(self, bold, Vector2(at.x, y), l, 11, room.pcol(4))
		y += 15
	var ups: Array = v.get("up", [])
	if not ups.is_empty():
		y += 4
		text(self, font, Vector2(at.x, y), "고른 강화", 9, FightView.head_col(room))
		y += 13
		for u in ups:
			for l in wrap_text(font, u, 9, w - 8):
				text(self, font, Vector2(at.x + 8, y), l, 9, dim)
				y += 12
	return y


## 장비 설명(이름 · 등급·칸·누가 · 줄들). 쓴 아래 끝 y
func _card(it: Dictionary, at: Vector2, w: float, font: Font, bold: Font) -> float:
	var dim: Color = room.pcol(4).darkened(0.4)
	var y := at.y + 14
	for l in wrap_text(bold, it.name, 14, w):
		text(self, bold, Vector2(at.x, y), l, 14, _rar_col(it))
		y += 18
	text(self, font, Vector2(at.x, y), "%s · %s · %s" % [Items.RAR_NAME[it.rar], Items.SLOT_NAME[it.s], Items.who(it)], 9, room.pcol(7) if it.rar == "r" else dim)
	y += 20
	for l in Items.lines_of(it):
		for w2 in wrap_text(font, l, 11, w):
			text(self, bold, Vector2(at.x, y), w2, 11, room.pcol(4))
			y += 15
	return y


func _draw_pick() -> void:
	var font := get_theme_default_font()
	var bold := bold_font(font)
	var pk: Dictionary = picks[0]
	var n: int = pk.opts.size()
	var cw := 216.0
	var w := n * cw + (n - 1) * 10 + 28
	var h := 292.0
	var o := ((_vs() - Vector2(w, h)) / 2.0).round()
	_box(Rect2(o, Vector2(w, h)))
	text(self, bold, Vector2(o.x + w / 2, o.y + 24), pk.title, 14, room.pcol(7), 1)
	text(self, font, Vector2(o.x + w / 2, o.y + 42), pk.sub, 10, room.pcol(4).darkened(0.3), 1)
	for i in n:
		var it: Dictionary = pk.opts[i]
		var r := Rect2(o.x + 14 + i * (cw + 10), o.y + 56, cw, 172)
		FightView.draw_box(self, r, FightView.sel_col(room) if i == sel else Color(0, 0, 0, 0), room.pcol(7) if it.rar == "r" else FightView.line_col(room, true))
		if i == sel:
			_bracket(r.grow(3), FightView.cursor_col(room))
		_item_icon(r.position + Vector2(10, 10), it.s, 3, false, it.rar)
		var bot := _card(it, r.position + Vector2(36, 0), cw - 46, font, bold)
		var m = _wearer(it)
		var cur = m.eq.get(it.s) if m != null else null
		text(self, font, Vector2(r.position.x + 10, maxf(bot + 6, r.end.y - 12)), "지금: %s" % (cur.name if cur != null else "비어 있음"), 9, room.pcol(4).darkened(0.4))
	if msg != "":
		text(self, bold, Vector2(o.x + w / 2, o.y + h - 46), msg, 10, room.pcol(7), 1)
	var caps := []
	if n > 1:
		caps.append(["방향키", "고르기"])
	caps.append(["Space", "끼기"])
	if not pk.full:
		caps.append(["Enter", "주머니에"])
	caps.append(["Esc", "두고 가기"])
	var cwid := caps_width(self, caps)
	draw_caps(self, Vector2(o.x + (w - cwid) / 2, o.y + h - 38), caps, room)


func _draw_shop() -> void:
	var font := get_theme_default_font()
	var bold := bold_font(font)
	var o := _origin()
	var L := Rect2(o, Vector2(HALF, PH))
	var R := Rect2(o + Vector2(PW - HALF, 0), Vector2(HALF, PH))
	var dim: Color = room.pcol(4).darkened(0.4)
	text(self, bold, Vector2(_vs().x / 2, o.y - 8), "떠돌이 상인", 12, room.pcol(7), 1)
	_box(L)
	_box(R)
	var lx := L.position.x + 12
	text(self, bold, Vector2(lx - 2, o.y + 18), "사기", 11, FightView.head_col(room))
	text(self, bold, Vector2(L.end.x - 12, o.y + 18), "엽전 %d" % room.coins, 11, room.pcol(7), 2)
	# 목록: 사기 줄 · (팔기 제목) · 팔기 줄. 창보다 길면 고른 줄이 보이게 위아래로 민다(shop_scroll)
	var rows := _shop_rows()
	var top := o.y + 30
	var view_h := PH - 30 - 14   # 아래 세모 자리를 남긴다
	var ys: Array = []      # 줄마다 목록 안 y(맨 위 0)
	var head_y := -1        # 팔기 제목 자리(목록 안 y)
	var vy := 24 if stock.is_empty() else 0   # 다 팔렸으면 맨 위 한 줄은 '다 팔렸다'
	for i in rows.size() + (1 if room.bag.is_empty() else 0):
		if i == stock.size():
			head_y = vy
			vy += 24 + (22 if room.bag.is_empty() else 0)
		if i < rows.size():
			ys.append(vy)
			vy += SHOP_ROW
	if idx < ys.size():
		var want_top: int = head_y if idx == stock.size() else ys[idx]
		if want_top < shop_scroll:
			shop_scroll = want_top
		elif ys[idx] + 22 > shop_scroll + view_h:
			shop_scroll = ys[idx] + 22 - view_h
	var end_y := vy - (SHOP_ROW - 22)   # 마지막 줄 아래 끝(줄 틈은 빼고)
	shop_scroll = clampi(shop_scroll, 0, maxi(0, end_y - view_h))
	var shown := func(at: int, h: int) -> bool: return at >= shop_scroll and at + h <= shop_scroll + view_h
	if head_y >= 0 and shown.call(head_y, 22):
		var y := top + head_y - shop_scroll
		_rule(L.position.x + 6, L.end.x - 6, y + 4)
		text(self, bold, Vector2(lx - 2, y + 18), "팔기 · 장비 %d/%d" % [room.bag.size(), Items.BAG_N], 11, FightView.head_col(room))
		if room.bag.is_empty():
			text(self, font, Vector2(lx, y + 38), "팔 장비가 없다", 10, dim)
	var cur_it = null
	for i in rows.size():
		if not shown.call(ys[i], 22):
			if i == idx:
				cur_it = stock[rows[i][1]] if rows[i][0] == "buy" else room.bag[rows[i][1]]
			continue
		var row: Array = rows[i]
		var y: float = top + ys[i] - shop_scroll
		var it: Dictionary = stock[row[1]] if row[0] == "buy" else room.bag[row[1]]
		var r := Rect2(L.position.x + 6, y, HALF - 12, 22)
		if i == idx:
			FightView.fill_round(self, r, FightView.sel_col(room))
			_bracket(r, FightView.cursor_col(room))
			cur_it = it
		_item_icon(Vector2(lx, y + 4), it.s, 2, false, it.rar)
		text(self, bold if it.rar == "r" else font, Vector2(lx + 20, y + 15), it.name, 10, _rar_col(it))
		var pr := Items.price(it) if row[0] == "buy" else Items.sell_price(it)
		text(self, bold, Vector2(L.end.x - 12, y + 15), "%s%d" % ["" if row[0] == "buy" else "+", pr], 10, room.pcol(6) if row[0] == "buy" and room.coins < pr else room.pcol(7), 2)
	# 가려진 줄이 있으면 목록 위·아래 가운데에 작은 세모
	var mx := L.get_center().x
	if shop_scroll > 0:
		draw_colored_polygon(PackedVector2Array([Vector2(mx - 5, top - 2), Vector2(mx + 5, top - 2), Vector2(mx, top - 7)]), FightView.cursor_col(room))
	if end_y - shop_scroll > view_h:
		var by := top + view_h + 2
		draw_colored_polygon(PackedVector2Array([Vector2(mx - 5, by), Vector2(mx + 5, by), Vector2(mx, by + 5)]), FightView.cursor_col(room))
	if stock.is_empty() and shop_scroll == 0:
		text(self, font, Vector2(lx, top + 15), "다 팔렸다", 10, dim)
	var rx := R.position.x + 12
	if cur_it != null:
		var bot := _card(cur_it, Vector2(rx, R.position.y + 6), HALF - 24, font, bold)
		var m = _wearer(cur_it)
		var eq = m.eq.get(cur_it.s) if m != null else null
		text(self, font, Vector2(rx, bot + 14), "지금 %s: %s" % [Items.SLOT_NAME[cur_it.s], eq.name if eq != null else "비어 있음"], 9, dim)
		if eq != null:
			var cy2 := bot + 27
			for l in Items.lines_of(eq):
				for w in wrap_text(font, l, 9, HALF - 32):
					text(self, font, Vector2(rx + 8, cy2), w, 9, dim.darkened(0.25))
					cy2 += 12
	if msg != "":
		text(self, bold, Vector2(rx, R.end.y - 52), msg, 10, room.pcol(7))
	var selling := idx >= stock.size()
	draw_caps(self, Vector2(rx, R.end.y - 38), [["방향키", "고르기"], ["Space", "팔기" if selling else "사기"], ["Esc", "닫기"]], room)


func _draw_foe() -> void:
	if foe == null:
		return
	var font := get_theme_default_font()
	var bold := bold_font(font)
	var u = foe
	var w := 380.0
	var h := 230.0
	var o := ((_vs() - Vector2(w, h)) / 2.0).round()
	var dim: Color = room.pcol(4).darkened(0.4)
	_box(Rect2(o, Vector2(w, h)))
	var pr := Rect2(o + Vector2(14, 14), Vector2(64, 64))
	FightView.frame_round(self, pr, FightView.line_col(room, true), 1.0)
	var key := "foe%d" % u.art
	if not _tex.has(key):
		_tex[key] = paletted(load(FightView.FoeArt.TEX), Rect2i(u.art * 64, 0, 16, 16), room)
	draw_texture_rect(_tex[key], pr, false)
	var x := o.x + 92
	text(self, bold, Vector2(x, o.y + 32), u.name, 15, room.pcol(6) if u.elite else room.pcol(4))
	text(self, font, Vector2(x, o.y + 52), "체력", 9, dim)
	bar(self, Rect2(x + 30, o.y + 46, 100, 5), float(u.hp) / u.max_hp, room.pcol(6), FightView.slot_col(room))
	text(self, bold, Vector2(x + 138, o.y + 52), "%d/%d" % [u.hp, u.max_hp], 9, room.pcol(4))
	var mv: int = foe_fight.move_of(u) + u.chase
	text(self, bold, Vector2(x, o.y + 72), "공격 %d · 이동 %d · %s" % [u.atk, mv, "사거리 %d" % u.reach_l if u.reach_l > 1 else "근접"], 10, room.pcol(4))
	var y := o.y + 100
	_rule(o.x + 6, o.x + w - 6, y - 8)
	for l in FOE_DESC.get(u.kind, []):
		for wl in wrap_text(font, l, 10, w - 28):
			text(self, font, Vector2(o.x + 14, y + 6), wl, 10, room.pcol(4))
			y += 15
	if u.chase > 0:
		text(self, font, Vector2(o.x + 14, y + 6), "치지 못해 쫓아오는 중: 이동 +%d" % u.chase, 10, room.pcol(4))
		y += 15
	var st := []
	if u.stun > 0:
		st.append("기절: 다음 차례를 쉰다")
	elif u.hold > 0:
		st.append("기절: 다음 차례가 시작될 때 깨어난다")
	if foe_fight.in_deep(u):
		st.append("깊은 물: 행동 못 하고 한 칸만 옮긴다")
	elif u.wet > 0:
		st.append("젖음 %d: 이동 -1" % u.wet)
	for s in st:
		text(self, bold, Vector2(o.x + 14, y + 8), s, 10, room.pcol(3))
		y += 15
	draw_caps(self, Vector2(o.x + w - 14 - caps_width(self, [["Esc", "닫기"]]), o.y + h - 38), [["Esc", "닫기"]], room)
