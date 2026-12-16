class_name Bubbles
extends Control
## 말풍선: 캐릭터 머리 위에 하는 말. 화면 위 층(HUD)에 그려서 카메라·확대와 상관없이 글 크기는 그대로다.
## - 한 번 하는 말은 말풍선 하나에 여러 줄로 한꺼번에(전투가 끝나면 얻은 것을 줄마다). 톡 튀어나와(POP_T, 꼬리 끝을 축으로 커진다)
##   읽을 만큼 머물고(HOLD + 글자마다 PER_CHAR, 길어도 HOLD_MAX까지) 옅어지며 사라진다(FADE_T)
## - 말하는 쪽(이름: "lead" 대표 캐릭터 등, 자리는 room.speaker(이름)의 발 자리)마다 따로 뜨고, 같은 쪽이 또 말하면 앞 말이 끝난 뒤(GAP)
## - 줄은 [조각들, 아이콘]. 조각은 "글" 또는 [글, 팔레트 번호(색)] 또는 [글, 팔레트 번호, 굵게]. 아이콘은 PartyUI.ICON 이름(없으면 "")
## - 모양은 창과 같은 회색 둥근 실선에 반투명 검은 바탕(뒤 방이 비친다), 아래 가운데 꼬리가 머리를 가리킨다(화면 끝이면 꼬리만 머리 쪽으로)

const POP_T := 0.12
const FADE_T := 0.3
const HOLD := 1.6            # 머무는 시간 바탕(초)
const PER_CHAR := 0.045      # 글자마다 더(초)
const HOLD_MAX := 5.5        # 아무리 길어도 이만큼까지
const GAP := 0.12            # 같은 쪽의 다음 말풍선까지
const HEAD := 32.0           # 발 자리에서 꼬리 끝까지(월드 픽셀, 머리 바로 위)
const PAD := 7.0             # 글 양옆 여백
const PAD_Y := 3.0           # 위아래 여백
const ROW_H := 16.0          # 줄 높이(아이콘 14픽셀이 들어간다)
const TAIL := 3.0            # 꼬리 길이(픽셀)
const FONT_SIZE := 11
const ICON_S := 2.0          # 아이콘 도트 크기(7도트 그림 → 14픽셀)
const BG_A := 0.55           # 바탕 불투명도
const LINE_A := 0.7          # 테두리 불투명도

var room                     # RoomDesign
var talks: Array = []        # [{who: 말하는 쪽 이름, queue: [{rows, life}], t: 지금 말풍선이 뜬 뒤 시간, node: Bubble}]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


## who가 rows([조각들, 아이콘] 줄들)를 말풍선 하나로 말한다(같은 쪽이 앞서 한 말이 끝나면)
func say(who: String, rows: Array) -> void:
	if rows.is_empty():
		return
	var n := 0
	for r in rows:
		n += text_of(r[0]).length()
	var line := {"rows": rows, "life": POP_T + minf(HOLD + PER_CHAR * n, HOLD_MAX) + FADE_T}
	for tk in talks:
		if tk.who == who:
			tk.queue.append(line)
			return
	talks.append({"who": who, "queue": [line], "t": 0.0, "node": null})


## 모두 거둔다(새 전투·새 던전)
func clear() -> void:
	for tk in talks:
		if tk.node != null:
			tk.node.queue_free()
	talks.clear()


## who가 지금 말하고 있거나 할 말의 줄들(글만, 말풍선 순서대로 이어서. 테스트용)
func lines_of(who: String) -> Array:
	var out := []
	for tk in talks:
		if tk.who == who:
			for l in tk.queue:
				out += l.rows.map(func(r): return text_of(r[0]))
	return out


static func text_of(parts: Array) -> String:
	return "".join(parts.map(func(p): return p if p is String else p[0]))


## 받침이 있으면 a(과·을·이), 없으면 b(와·를·가). 끝이 숫자면 읽는 소리로(1·3·6·7·8과 0으로 끝나는 수는 받침이 있다)
static func josa(word: String, a: String, b: String) -> String:
	if word.is_empty():
		return a
	var c := word.unicode_at(word.length() - 1)
	if c >= 0xAC00 and c <= 0xD7A3:
		return a if (c - 0xAC00) % 28 != 0 else b
	if c >= 48 and c <= 57:
		return a if c in [48, 49, 51, 54, 55, 56] else b
	return a


func _process(delta: float) -> void:
	for tk in talks:
		tk.t += delta
		if tk.t >= tk.queue[0].life + GAP:
			tk.queue.pop_front()
			tk.t = 0.0
			if tk.node != null:
				tk.node.queue_free()
				tk.node = null
	talks = talks.filter(func(k): return not k.queue.is_empty())
	var vw := get_viewport_rect().size.x
	for tk in talks:
		var line: Dictionary = tk.queue[0]
		var shown: bool = tk.t <= line.life
		if shown and tk.node == null:
			tk.node = Bubble.new()
			tk.node.room = room
			tk.node.rows = line.rows
			add_child(tk.node)
		if tk.node == null:
			continue
		var who: Node2D = room.speaker(tk.who)   # 방을 새로 지으면 그림 노드가 바뀐다: 그때그때 찾는다
		tk.node.visible = shown and who != null and who.is_inside_tree() and who.is_visible_in_tree()
		if not tk.node.visible:
			continue
		var tip: Vector2 = (who.get_global_transform_with_canvas() * Vector2(0, -HEAD)).round()
		var b: Bubble = tk.node
		var sz := b.box_size()
		var x := clampf(roundf(tip.x - sz.x / 2.0), 4.0, vw - 4.0 - sz.x)
		b.position = Vector2(x, tip.y - sz.y - TAIL)
		b.tail_x = clampf(tip.x - x, 8.0, sz.x - 8.0)
		b.pivot_offset = Vector2(b.tail_x, sz.y + TAIL)
		var pop := clampf(tk.t / POP_T, 0.0, 1.0)
		b.scale = Vector2.ONE * lerpf(0.6, 1.0, 1.0 - pow(1.0 - pop, 3.0))
		b.modulate.a = clampf((line.life - tk.t) / FADE_T, 0.0, 1.0) * clampf(tk.t / (POP_T * 0.5), 0.0, 1.0)
		b.queue_redraw()


## 말풍선 하나(그림만): 왼쪽 위가 (0, 0), 꼬리 끝은 (tail_x, 상자 높이 + TAIL)
class Bubble extends Control:
	var room
	var rows: Array = []
	var tail_x := 0.0
	var bold: FontVariation

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		bold = FontVariation.new()
		bold.base_font = get_theme_default_font()
		bold.variation_embolden = 0.6

	func _font(p) -> Font:
		return bold if (p is Array and p.size() > 2 and p[2]) else get_theme_default_font()

	func _row_w(r: Array) -> float:
		var w := 7.0 * Bubbles.ICON_S + 4.0 if r[1] != "" else 0.0
		for p in r[0]:
			w += _font(p).get_string_size(p if p is String else p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, Bubbles.FONT_SIZE).x
		return w

	func box_size() -> Vector2:
		var w := 0.0
		for r in rows:
			w = maxf(w, _row_w(r))
		return Vector2(roundf(Bubbles.PAD * 2.0 + w), Bubbles.PAD_Y * 2.0 + Bubbles.ROW_H * rows.size())

	func _draw() -> void:
		var sz := box_size()
		var line := Color(FightView.line_col(room, true), Bubbles.LINE_A)
		var bg := Color(0, 0, 0, Bubbles.BG_A)
		# 바탕(반투명)과 둥근 테두리(1픽셀, 귀퉁이 비스듬한 점). 아래 선은 꼬리 자리에서 끊는다(반투명이라 덧칠해 지울 수 없다)
		FightView.fill_round(self, Rect2(Vector2.ZERO, sz), bg, 1.0)
		var tx := roundf(tail_x)
		var w := sz.x
		var h := sz.y
		draw_rect(Rect2(2, 0, w - 4, 1), line)
		draw_rect(Rect2(0, 2, 1, h - 4), line)
		draw_rect(Rect2(w - 1, 2, 1, h - 4), line)
		draw_rect(Rect2(2, h - 1, tx - 3 - 2, 1), line)
		draw_rect(Rect2(tx + 4, h - 1, w - 2 - (tx + 4), 1), line)
		for c in [Vector2(1, 1), Vector2(w - 2, 1), Vector2(1, h - 2), Vector2(w - 2, h - 2)]:
			draw_rect(Rect2(c, Vector2.ONE), line)
		# 꼬리: 끊긴 자리에서 세 줄 좁아지며 내려가 한 점(테두리 회색, 상자 밖 줄만 안을 바탕으로)
		for k in 3:
			var hw := 3 - k
			var y := h - 1.0 + k
			if k > 0:
				draw_rect(Rect2(tx - hw + 1, y, hw * 2 - 1, 1), bg)
			draw_rect(Rect2(tx - hw, y, 1, 1), line)
			draw_rect(Rect2(tx + hw, y, 1, 1), line)
		draw_rect(Rect2(tx, h + 2.0, 1, 1), line)
		var font := get_theme_default_font()
		var y0 := Bubbles.PAD_Y
		for r in rows:
			var x := Bubbles.PAD
			if r[1] != "":
				PartyUI.item_icon(self, Vector2(x, y0 + (Bubbles.ROW_H - 7.0 * Bubbles.ICON_S) / 2.0), r[1], Bubbles.ICON_S, room)
				x += 7.0 * Bubbles.ICON_S + 4.0
			var base := roundf(y0 + (Bubbles.ROW_H - font.get_height(Bubbles.FONT_SIZE)) / 2.0 + font.get_ascent(Bubbles.FONT_SIZE))
			for p in r[0]:
				var s: String = p if p is String else p[0]
				var col: Color = room.pcol(4 if p is String else int(p[1]))
				draw_string(_font(p), Vector2(x, base), s, HORIZONTAL_ALIGNMENT_LEFT, -1, Bubbles.FONT_SIZE, col)
				x += _font(p).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, Bubbles.FONT_SIZE).x
			y0 += Bubbles.ROW_H
