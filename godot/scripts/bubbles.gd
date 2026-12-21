class_name Bubbles
extends Control
## 말풍선: 캐릭터 머리 위에 하는 말. 화면 위 층(HUD)에 그려서 카메라·확대와 상관없이 글 크기는 그대로다.
## - 모양은 '줄마다 띠': 줄마다 따로 어두운 띠(BG_A)에 왼쪽 색 막대(BAR_W, 뜻 색: 경험치 초록·레벨과 희귀 장비 금빛·체력 잃음 빨강).
##   띠 묶음은 머리 바로 위에 붙고 꼬리는 없다. 띠는 왼쪽을 맞추고 묶음 전체가 머리 가운데에 온다(화면 끝이면 안으로)
## - 한 번 하는 말(say)의 줄들은 ROW_DELAY마다 하나씩 머리 위에 들어오고(POP_T 동안 옅게 → 또렷이, 왼쪽에서 살짝 밀려 들어온다),
##   새 줄이 들어오면 앞 줄들은 위로 밀려 올라간다(위가 먼저 한 말). 다 들어온 뒤 읽을 만큼 머물고(HOLD + 글자마다 PER_CHAR,
##   길어도 HOLD_MAX까지) 함께 옅어지며 사라진다(FADE_T)
## - 말하는 쪽(이름: "lead" 대표 캐릭터 등, 자리는 room.speaker(이름)의 발 자리)마다 따로 뜬다. 같은 쪽이 말하는 중에 또 말하면
##   기다리지 않고 지금 띠 묶음 맨 아래에 바로 잇는다(들어오는 중인 줄이 있으면 그 뒤 ROW_DELAY마다, 앞 줄들은 위로 밀려 올라간다).
##   묶음은 새 줄을 읽을 만큼 더 머문다. 이미 다 사라진 뒤(GAP 동안)면 새 묶음으로
## - 줄은 [조각들, 아이콘, 막대 색(팔레트 번호, 없으면 회색), 희귀도(m·r, 장비면 아이콘 둘레에 희귀도 테두리)].
##   조각은 "글" 또는 [글, 팔레트 번호(색)] 또는 [글, 팔레트 번호, 굵게, 글 앞 아이콘]. 굵게와 아이콘은 생략 가능. 아이콘은 PartyUI.icon_rows 키.

const POP_T := 0.16          # 줄 하나가 들어오는 시간
const ROW_DELAY := 0.2       # 다음 줄이 들어오기까지
const SLIDE := 6.0           # 왼쪽에서 밀려 들어오는 거리(픽셀)
const FADE_T := 0.3
const HOLD := 1.6            # 다 들어온 뒤 머무는 시간 바탕(초)
const PER_CHAR := 0.045      # 글자마다 더(초)
const HOLD_MAX := 5.5        # 아무리 길어도 이만큼까지
const GAP := 0.12            # 다 사라진 묶음을 거두기까지
const HEAD := 32.0           # 발 자리에서 띠 묶음 아래까지(월드 픽셀, 머리 바로 위. 전투 중에는 room.speaker_head가 체력 칸 위로 올린다)
const ABOVE := 2.0           # 머리와 맨 아래 띠 사이(화면 픽셀)
const PAD := 7.0             # 글 양옆 여백
const ROW_H := 18.0          # 띠 높이(아이콘 14픽셀 + 위아래 희귀도 테두리 2픽셀씩이 들어간다)
const ROW_GAP := 2.0         # 띠 사이
const BAR_W := 2.0           # 왼쪽 색 막대
const FONT_SIZE := 11
const ICON_S := 2.0          # 아이콘 도트 크기(7도트 그림 → 14픽셀)
const BG_A := 0.6            # 띠 바탕 불투명도

var room                     # RoomDesign
var hint := ""
var thought := ""
var thought_left := 0.0
var talks: Array = []        # [{who: 말하는 쪽 이름, queue: [{rows, starts: 줄마다 들어오기 시작하는 때, life}](늘 하나), t: 묶음이 뜬 뒤 시간, node: Bubble}]


## 획득 내역과 따로 관리해 같은 물건을 여러 번 눌러도 한 줄만 보인다.
func mutter(text: String) -> void:
	thought = text
	thought_left = clampf(1.6 + PER_CHAR * text.length(), 2.2, 3.0)
	queue_redraw()

func dismiss() -> void:
	thought = ""
	thought_left = 0.0
	queue_redraw()



func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


## who가 rows([조각들, 아이콘, 막대 색] 줄들)를 말한다. 같은 쪽이 말하는 중이면 그 띠 묶음 맨 아래에 바로 잇는다
func say(who: String, rows: Array) -> void:
	if rows.is_empty():
		return
	for tk in talks:
		if tk.who != who:
			continue
		if tk.t >= tk.queue[0].life:   # 이미 다 사라졌다: 새 묶음으로
			if tk.node != null:
				tk.node.queue_free()
				tk.node = null
			tk.queue = [{"rows": [], "starts": [], "life": 0.0}]
			tk.t = 0.0
		_add(tk, rows)
		return
	var tk := {"who": who, "queue": [{"rows": [], "starts": [], "life": 0.0}], "t": 0.0, "node": null}
	talks.append(tk)
	_add(tk, rows)


## 묶음 tk 맨 아래에 rows를 잇는다: 지금부터(들어오는 중인 줄이 있으면 그 뒤) ROW_DELAY마다 한 줄씩 들어오고,
## 묶음은 새로 온 줄을 읽을 만큼(HOLD + 글자마다 PER_CHAR, HOLD_MAX까지) 더 머문다
func _add(tk: Dictionary, rows: Array) -> void:
	var line: Dictionary = tk.queue[0]
	var at: float = tk.t
	if not line.starts.is_empty():
		at = maxf(at, float(line.starts.back()) + ROW_DELAY)
	var n := 0
	for i in rows.size():
		line.rows.append(rows[i])
		line.starts.append(at + ROW_DELAY * i)
		n += text_of(rows[i][0]).length()
	line.life = maxf(line.life, float(line.starts.back()) + POP_T + minf(HOLD + PER_CHAR * n, HOLD_MAX) + FADE_T)


## 모두 거둔다(새 전투·새 던전)
func clear() -> void:
	dismiss()
	for tk in talks:
		if tk.node != null:
			tk.node.queue_free()
	talks.clear()


## who가 지금 말하고 있거나 할 말의 줄들(글만, 순서대로 이어서. 테스트용)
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


## 한 번 하고 사라지는 말과 달리, 조작 안내는 실제로 쓸 수 있는 동안만 남긴다.
func _draw() -> void:
	if room.player == null or room.ui_blocking() or room.full_map.visible:
		return
	if not hint.is_empty():
		_balloon(hint, true)
	if not thought.is_empty() and room.fight_view == null:
		_balloon(thought, false)


func _balloon(text: String, action: bool) -> void:
	var font := get_theme_default_font()
	var dir: Vector2i = room.hint_direction() if action else Vector2i.ZERO
	var key_w := 34 if dir == Vector2i.ZERO else 16
	var w := ceilf(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x) + 18 + (key_w if action else 0)
	var head: Vector2 = (room.player.get_global_transform_with_canvas() * Vector2(0, -HEAD)).round()
	var side := 1 if head.x + w + 30 < get_viewport_rect().size.x else -1
	if room.lair != null and room.player_cell.x < room.Lair.START.x and head.x > w + 30:
		side = -1
	var x := head.x + 24 if side == 1 else head.x - 24 - w
	var y := maxf(4, head.y - 24)
	# 조작 안내가 함께 있을 때는 그 아래, 오공 얼굴 옆에 한 줄 더 놓는다.
	if not action and not hint.is_empty():
		y += 28
	var ink: Color = room.pcol(0)
	var edge: Color = room.pcol(7 if action else 4)
	var fg: Color = room.pcol(4)
	if not action:
		var alpha := minf(1.0, thought_left / FADE_T)
		ink.a = alpha
		edge.a = alpha
		fg.a = alpha
	for dx in [0, w-2]:
		draw_rect(Rect2(x+dx, y+2, 2, 20), edge)
	for dy in [0, 22]:
		draw_rect(Rect2(x+2, y+dy, w-4, 2), edge)
	draw_rect(Rect2(x+2, y+2, w-4, 20), ink)
	for i in 4:
		draw_rect(Rect2(head.x + side * (23 - i*2) - 1, y+16+i*2, 2, 8-i*2), edge)
	if action:
		FightView.draw_key(self, Rect2(x+5, y+5, key_w, 15), edge, "Space" if dir == Vector2i.ZERO else "", font, 9, ink, false, 1)
		if dir != Vector2i.ZERO:
			draw_rect(Rect2(x+12, y+8, 2, 8), ink)
			for i in 4:
				draw_rect(Rect2(x+12-i, y+11+dir.y*(3-i), 2+2*i, 1), ink)
	var base := roundf(y + (24 + font.get_ascent(FONT_SIZE) - font.get_descent(FONT_SIZE)) / 2.0)
	draw_string(font, Vector2(x + (key_w + 11 if action else 9), base), text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, fg)


func _process(delta: float) -> void:
	if not thought.is_empty():
		if not room.ui_blocking() and not room.full_map.visible:
			thought_left -= delta
		if thought_left <= 0.0:
			dismiss()
		queue_redraw()
	var next: String = room.action_hint()
	if not next.is_empty() or not hint.is_empty():
		hint = next
		queue_redraw()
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
			tk.node.line = line
			add_child(tk.node)
		if tk.node == null:
			continue
		var who: Node2D = room.speaker(tk.who)   # 방을 새로 지으면 그림 노드가 바뀐다: 그때그때 찾는다
		tk.node.visible = shown and who != null and who.is_inside_tree() and who.is_visible_in_tree()
		if not tk.node.visible:
			continue
		var tip: Vector2 = (who.get_global_transform_with_canvas() * Vector2(0, -room.speaker_head(tk.who))).round()   # 전투 중에는 체력 칸 위로
		var b: Bubble = tk.node
		b.sync()
		var w := b.width()
		b.position = Vector2(clampf(roundf(tip.x - w / 2.0), 4.0 + SLIDE, vw - 4.0 - w), tip.y - ABOVE - (26 if tk.who == "lead" and (not hint.is_empty() or not thought.is_empty()) else 0))
		b.modulate.a = clampf((line.life - tk.t) / FADE_T, 0.0, 1.0)
		b.layout(tk.t)


## 띠 묶음 하나: (0, 0)이 맨 아래 띠의 왼쪽 아래. 줄마다 Strip(제 투명도·자리로 들어온다)
class Bubble extends Control:
	var room
	var line: Dictionary = {}    # Bubbles의 말 {rows, starts, life}: 말이 이어지면 줄이 늘어난다
	var strips: Array = []
	var bold: Font

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		bold = UiFont.bold(get_theme_default_font())   # 굵게는 색으로(픽셀 글꼴, UiFont)
		sync()

	## 말에 이어진 줄만큼 띠를 더 만든다(새 띠는 아직 투명, layout이 들여온다)
	func sync() -> void:
		if not is_node_ready():
			return
		while strips.size() < line.rows.size():
			var s := Strip.new()
			s.room = room
			s.row = line.rows[strips.size()]
			s.bold = bold
			s.modulate.a = 0.0
			add_child(s)
			strips.append(s)

	func width() -> float:
		var w := 0.0
		for s in strips:
			w = maxf(w, s.width())
		return w

	## 묶음이 뜬 뒤 t초: 줄 i는 starts[i]에 들어오기 시작한다(한 번에 한 말은 ROW_DELAY마다). 들어오는 줄만큼 위 줄들이 밀려 올라간다
	func layout(t: float) -> void:
		var up := 0.0
		for i in range(strips.size() - 1, -1, -1):
			var k := clampf((t - float(line.starts[i])) / Bubbles.POP_T, 0.0, 1.0)
			k = 1.0 - pow(1.0 - k, 3.0)
			up += k * (Bubbles.ROW_H + Bubbles.ROW_GAP)
			var s: Strip = strips[i]
			s.position = Vector2(roundf(-Bubbles.SLIDE * (1.0 - k)), roundf(-up + Bubbles.ROW_GAP))
			s.modulate.a = k


## 띠 한 줄(그림만): 왼쪽 위가 (0, 0)
class Strip extends Control:
	var room
	var row: Array = []
	var bold: Font

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _font(p) -> Font:
		return bold if (p is Array and p.size() > 2 and p[2]) else get_theme_default_font()

	func _rar() -> String:
		return String(row[3]) if row.size() > 3 else ""

	## 아이콘 몫 폭(테두리가 있으면 양옆 2픽셀씩 더)
	func _icon_w(key: String, rar := "") -> float:
		if key == "":
			return 0.0
		return 7.0 * Bubbles.ICON_S + 4.0 + (4.0 if rar != "" else 0.0)

	func _inline_icon(p) -> String:
		return p[3] if p is Array and p.size() > 3 else ""

	func width() -> float:
		var w := _icon_w(row[1], _rar())
		for p in row[0]:
			w += _icon_w(_inline_icon(p))
			w += _font(p).get_string_size(p if p is String else p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, Bubbles.FONT_SIZE).x
		return roundf(Bubbles.BAR_W + Bubbles.PAD * 2.0 + w)

	func _draw() -> void:
		draw_rect(Rect2(0, 0, width(), Bubbles.ROW_H), Color(0, 0, 0, Bubbles.BG_A))
		var bar: Color = room.pcol(int(row[2])) if row.size() > 2 else FightView.line_col(room, true)
		draw_rect(Rect2(0, 0, Bubbles.BAR_W, Bubbles.ROW_H), bar)
		var x := Bubbles.BAR_W + Bubbles.PAD
		x += _draw_icon(x, row[1], _rar())
		var font := get_theme_default_font()
		var base := roundf((Bubbles.ROW_H - font.get_height(Bubbles.FONT_SIZE)) / 2.0 + font.get_ascent(Bubbles.FONT_SIZE))
		for p in row[0]:
			x += _draw_icon(x, _inline_icon(p))
			var s: String = p if p is String else p[0]
			var col: Color = room.pcol(4 if p is String else int(p[1]))
			draw_string(_font(p), Vector2(x, base), s, HORIZONTAL_ALIGNMENT_LEFT, -1, Bubbles.FONT_SIZE, col)
			x += _font(p).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, Bubbles.FONT_SIZE).x

	func _draw_icon(x: float, key: String, rar := "") -> float:
		if key == "":
			return 0.0
		var ix := roundf(x) + (2.0 if rar != "" else 0.0)
		PartyUI.item_icon(self, Vector2(ix, (Bubbles.ROW_H - 7.0 * Bubbles.ICON_S) / 2.0), key, Bubbles.ICON_S, room, false, rar)
		return _icon_w(key, rar)
