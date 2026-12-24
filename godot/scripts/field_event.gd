extends Control
## 사건은 방의 시드로 고정한다. 대사를 읽는 동안에는 지급하거나 비용을 떼지 않는다.
const Art := preload("res://scripts/field_event_art.gd")
const KINDS := ["woman", "earthgod", "woodcutter", "buddha", "peddler", "statue"]
const NAMES := {"woman":"길가의 여인", "earthgod":"토지신", "woodcutter":"묶인 나무꾼", "buddha":"버려진 절", "peddler":"수상한 행상인", "statue":"부서진 불상"}
const CALLS := {"merchant":"대성! 물건 좀 보고 가시지요!", "shrine":"대성, 잠시 쉬어 가시오.", "woman":"나그네님! 요기 좀 하고 가세요!", "earthgod":"대성! 길을 찾으시오?", "woodcutter":"도와주세요! 여기요!", "buddha":"뎅… 뎅…", "peddler":"쉿! 진귀한 물건이 있소.", "statue":"…돌 틈에서 빛이 난다."}
const HINTS := {"woman":"따끈한 밥 냄새가 난다.", "earthgod":"엽전 15닢에 산길과 굴을 알려 준다.", "woodcutter":"밧줄에 묶여 있다. 근처에 요괴가 있을지도 모른다.", "buddha":"엽전 10닢을 시주하면 다음 전투에 보호막을 얻는다.", "peddler":"엽전 45닢에 고유 장비를 판다.", "statue":"선석 1개로 복원하면 깨달음을 얻는다."}
const HERO := "손오공"
const OFFERS := {
	"map": {"price":15, "verb":"지도 받기", "reward":"흑풍산의 산길과 굴 위치 공개"},
	"pray": {"price":10, "verb":"시주하기", "reward":"다음 전투 보호막 +5"},
	"repair": {"price":1, "verb":"복원하기", "reward":"깨달음 +1"},
	"buy": {"price":45, "verb":"구입하기"},
}
const SPEED := 28.0
const GUARD := 5
var room
var active := false
var confirming := false
var accept_selected := false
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
var heard := {}
var call_typed := 0.0
var anchor := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_NEAREST

func reset() -> void:
	active = false
	confirming = false
	accept_selected = false
	fighting = false
	aftermath = ""
	mapped = false
	if not room.party.is_empty():
		room.party[0].buffs.erase("bless")
	wares.clear()
	shrine_met = false
	exchanges = 0
	callout = ""
	heard.clear()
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
	confirming = false
	accept_selected = false
	heard[room.room_pos] = true
	callout = ""
	room.held.clear()
	room.queued = Vector2i.ZERO
	room.bubbles.dismiss()
	room._refresh_hud()
	queue_redraw()

func _close() -> void:
	active = false
	confirming = false
	accept_selected = false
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
			_show([[npc, "대성, 또 이리로 오셨구려. 저 대나무는 아까도 지나치셨소."], [HERO, "길이 다 똑같이 생겼잖소! 영감, 아는 길이 있으면 좀 그려 주시오."], [npc, "산길이며 숨은 굴까지 짚어 드리리다. 붓값으로 열다섯 닢만 주시오."]], "map")
		"buddha":
			_show([[HERO, "중도 없고 바람도 없는데 종이 울리네?"], ["시주함의 글귀", "한 닢에 한 번 울리니, 열 번 울리면 산길의 액을 막으리라."], [HERO, "이 종이 나 대신 한 대 맞아 준단 말이지?"]], "pray")
		"statue":
			_show([[HERO, "이런, 불상이 두 동강 났잖아."], ["희미한 목소리", "돌과 돌 사이에… 신령한 돌 하나를 끼워다오."], [HERO, "선석 말인가? 그거라면 금이 간 자리에도 꼭 맞겠군."]], "repair")
		"peddler":
			if wares.is_empty():
				wares = Items.make(_rng(), "u", "", "wukong", Items.tier(room.party[0].lv))
			_show([[npc, "쉿, 소문내지 마시오. 흑풍동에서 딱 하나 들고 나온 물건이오."], [HERO, "그 곰 녀석 눈을 피해? 어디, 보따리 좀 풀어 보시오."], [npc, "고유 %s · %s\n%s" % [Items.SLOT_NAME[wares.s], Items.label(wares), "  ·  ".join(Items.lines_of(wares))]]], "buy")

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


func after_rewards() -> void:
	if aftermath.is_empty():
		return
	kind = aftermath
	aftermath = ""
	if kind == "woodcutter":
		_rescue()
	else:
		_finish([[HERO, "밥은 온데간데없고 털만 한 줌 남았군. 어쩐지 비린내가 나더라니!"]])

func _owned() -> int:
	return room.mats.get("stone", 0) if action == "repair" else room.coins

func _blocked_reason() -> String:
	var missing: int = OFFERS[action].price - _owned()
	if missing > 0:
		return "선석이 %d개 부족합니다" % missing if action == "repair" else "엽전이 %d닢 부족합니다" % missing
	if action == "buy" and room.bag.size() >= Items.BAG_N:
		return "장비 주머니가 가득 찼습니다"
	return ""

func _apply() -> void:
	var m: Dictionary = room.party[0]
	if OFFERS.has(action):
		if not confirming or not accept_selected or not _blocked_reason().is_empty():
			return
		if action == "repair":
			room.mats.stone -= OFFERS[action].price
		else:
			room.coins -= OFFERS[action].price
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
	if confirming:
		match key:
			KEY_LEFT, KEY_A:
				accept_selected = false
			KEY_RIGHT, KEY_D:
				accept_selected = _blocked_reason().is_empty()
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				if accept_selected:
					_apply()
				else:
					_close()
		queue_redraw()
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
	elif OFFERS.has(action):
		confirming = true
		accept_selected = false
	else:
		_apply()
	queue_redraw()

func calling() -> bool:
	return not callout.is_empty() and call_typed < callout.length()

func _npc_head(event: String) -> Vector2:
	var sprite: Sprite2D = room.obj_sprite
	var rows := Art.rows(event, not room.room_todo.has(room.room_pos))
	return (sprite.get_global_transform_with_canvas() * Vector2(sprite.offset.x + 16, -rows.size()-1)).round()

func _nearby_call() -> String:
	if not is_instance_valid(room.obj_sprite) or room.obj_cells.is_empty() or room.iris.visible:
		return ""
	# 첫 부름이 끝날 때까지 이동과 그림자가 함께 멈춘다.
	if room.fight_view != null or (not calling() and room.shade_paused()):
		return ""
	var cell: Vector2i = room.obj_cells.keys()[0]
	var event: String = room.obj_cells[cell]
	if not CALLS.has(event) or cell.distance_squared_to(room.player_cell) > 144:
		return ""
	if event == "merchant":
		if room.shops.has(room.room_pos): return ""
	elif not room.room_todo.has(room.room_pos) or (event == "shrine" and shrine_met):
		return ""
	anchor = _npc_head(event)
	return CALLS[event]

func _process(delta: float) -> void:
	if active:
		typed = minf(_body().length(), typed + delta * SPEED)
		queue_redraw()
		return
	var before := callout
	callout = _nearby_call()
	if callout != "":
		if before != callout:
			call_typed = callout.length() if heard.has(room.room_pos) else 0.
		call_typed = minf(callout.length(), call_typed + delta*SPEED)
		if not calling():
			heard[room.room_pos] = true
	if before != "" or callout != "":
		queue_redraw()

func _draw() -> void:
	if confirming:
		_confirm_dialog()
	elif active:
		_dialog()
	elif callout != "":
		var font := get_theme_default_font()
		var w := ceilf(font.get_string_size(callout, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x) + 18
		var p := Vector2(clampf(anchor.x - w/2, 10, size.x - w - 10), clampf(anchor.y - 30, 54, size.y - 76)).round()
		# 오공 옆의 조작 안내는 가리지 않는다.
		if not room.action_hint().is_empty():
			p.y = minf(p.y, maxf(6., room.player.get_global_transform_with_canvas().origin.y - 92.))
		var gold: Color = room.pcol(7)
		FightView.draw_box(self, Rect2(p, Vector2(w, 23)), Color(room.pcol(0), 0.78), gold, 1)
		PartyUI.text(self, font, p + Vector2(9, 16), callout.left(int(call_typed)), 11, room.pcol(4))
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

func _choice() -> String:
	if page != lines.size()-1: return ""
	if OFFERS.has(action): return "조건 확인"
	if action == "receipt": return "장비 확인"
	if prompt.is_empty(): return ""
	var label := prompt
	if action == "heal":
		label += " (현재 %d/%d)" % [room.party[0].hp, Items.max_hp(room.party[0])]
	return label

func _dialog() -> void:
	var font := UiFont.font
	var who: String = lines[page][0]
	var hero := who == HERO
	var accent: Color = room.pcol(3 if hero else 7)
	var fg: Color = room.pcol(4)
	var parts := PackedStringArray()
	var label := _choice()
	var cancel: bool = label != "" and room.room_todo.has(room.room_pos)
	var w := maxf(150, font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + (110 if cancel else 36))
	for line in _body().split("
"):
		parts.append_array(PartyUI.wrap_text(font, line, 10, 212))
	for part in parts:
		w = maxf(w, font.get_string_size(part, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 24)
	var h := 36 + parts.size()*16 + (24 if label != "" else 0)
	var player_head: Vector2 = room.player.get_global_transform_with_canvas() * Vector2(0,-32)
	var npc_head := _npc_head(kind)
	var tip := (player_head if hero else npc_head) - Vector2(0,3)
	var other := npc_head if hero else player_head
	var x := tip.x - w/2
	if other.y < tip.y and absf(other.x-tip.x) < w/2 + 24:
		var side := 1 if other.x < tip.x else -1
		if absf(other.x-tip.x) < 26:
			tip.x += side*14
		x = maxf(tip.x - 8, other.x + 29) if side > 0 else minf(tip.x + 8, other.x - 29) - w
	var rect := Rect2(Vector2(clampf(x,8,size.x-w-8),clampf(tip.y-h-10,8,size.y-h-8)).round(), Vector2(w,h))
	var tail := Vector2(clampf(tip.x,rect.position.x+9,rect.end.x-9),rect.end.y)
	if tip.y > tail.y:
		draw_colored_polygon(PackedVector2Array([tail-Vector2(5,1),tail+Vector2(5,-1),tip]),accent)
	FightView.draw_box(self,rect,Color("100e13f2"),accent,1)
	PartyUI.text(self,font,rect.position+Vector2(12,16),who,10,accent)
	var left := int(typed)
	for i in parts.size():
		if left <= 0: break
		PartyUI.text(self,font,rect.position+Vector2(12,34+i*16),parts[i].left(left),10,fg)
		left -= parts[i].length()+1
	if typed < _body().length(): return
	if label != "":
		var y := rect.end.y-10
		draw_rect(Rect2(rect.position.x+10,y-16,w-20,1),room.pcol(1))
		PartyUI.text(self,font,Vector2(rect.position.x+12,y),label,10,accent)
		if cancel:
			PartyUI.text(self,font,Vector2(rect.end.x-24,y),"Esc 나중에",10,fg,2)
	var bottom := rect.end.y-10+roundf(sin(Time.get_ticks_msec()*.006))
	for i in 3:
		draw_rect(Rect2(rect.end.x-16+2*i,bottom+i*2,10-4*i,2),accent)

func _confirm_dialog() -> void:
	var offer: Dictionary = OFFERS[action]
	var stone := action == "repair"
	var reason := _blocked_reason()
	var price := ("선석 %d개" if stone else "엽전 %d닢") % offer.price
	var owned := ("보유 %d개" if stone else "보유 %d닢") % _owned()
	var reward: String = "고유 %s · %s" % [Items.SLOT_NAME[wares.s], Items.label(wares)] if action == "buy" else offer.reward
	var font := UiFont.font
	var details := PackedStringArray()
	if action == "buy":
		for line in Items.lines_of(wares):
			details.append_array(PartyUI.wrap_text(font, line, 10, 274))
	var fg: Color = room.pcol(4)
	var gold: Color = room.pcol(7)
	var ink: Color = room.pcol(0)
	var border: Color = room.pcol(2)
	var dim := fg.darkened(.35)
	var panel := Vector2(360, 184 + details.size()*16)
	var at := ((size-panel)/2).floor()
	draw_rect(Rect2(Vector2.ZERO,size),Color(0,0,0,.65))
	FightView.draw_box(self,Rect2(at,panel),ink,border)
	PartyUI.text(self,font,at+Vector2(18,25),NAMES[kind],12,gold)
	PartyUI.text(self,font,at+Vector2(342,24),offer.verb,10,dim,2)
	draw_rect(Rect2(at+Vector2(18,36),Vector2(324,1)),room.pcol(1))
	PartyUI.text(self,font,at+Vector2(18,58),"소모",10,dim)
	PartyUI.item_icon(self,at+Vector2(64,46),"mat:stone" if stone else "coin",2,room)
	PartyUI.text(self,font,at+Vector2(88,58),price,11,gold)
	PartyUI.text(self,font,at+Vector2(342,58),owned,10,fg,2)
	PartyUI.text(self,font,at+Vector2(18,83),"보상",10,dim)
	PartyUI.text(self,font,at+Vector2(64,83),reward,11,room.pcol(3))
	for i in details.size():
		PartyUI.text(self,font,at+Vector2(64,101+i*16),details[i],10,fg)
	var y := panel.y-80
	draw_rect(Rect2(at+Vector2(18,y-7),Vector2(324,1)),room.pcol(1))
	var hint := "← → 선택     Space / Enter 결정     Esc 취소" if reason.is_empty() else reason
	PartyUI.text(self,font,at+Vector2(180,y+13),hint,10,dim if reason.is_empty() else room.pcol(6),1)
	for i in 2:
		var focus := accept_selected == (i == 1)
		var rect := Rect2(at+Vector2(18+168*i,y+26),Vector2(156,34))
		var color := gold if focus else (dim.darkened(.5) if i == 1 and reason != "" else dim)
		FightView.draw_box(self,rect,gold.darkened(.85) if focus else ink,color,2 if focus else 1)
		PartyUI.text(self,font,rect.get_center()+Vector2(0,4),"나중에" if i == 0 else offer.verb,11,color,1)
