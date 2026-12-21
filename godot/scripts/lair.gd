extends Node2D
## 들판을 다시 만들지 않도록 같은 월드의 떨어진 곳에 굴을 놓는다.
## 전장 좌표는 art/lair-review/rooms.js의 열·행(11~97)이다.
const ORIGIN := Vector2i(100, 100)
const AREA := Rect2i(ORIGIN, Vector2i(9, 7))
const ENTRY := ORIGIN + Vector2i(4, 7)
const ALTAR := ORIGIN + Vector2i(4, -1) # 흑풍대왕 보물
const CHEST := ALTAR + Vector2i.LEFT
const GIFT := ALTAR + Vector2i.RIGHT
const CENTER := Vector2(ORIGIN * 32) + Vector2(144, 112)
# paint.js의 배경 안에서 전장 첫 칸은 (72, 48)에서 시작한다.
const BOARD_OFFSET := Vector2(72, 48) * 2
const BG_ORIGIN := Vector2(ORIGIN * 32) - BOARD_OFFSET
const ROOMS := [
	{title="늑대굴", enemies=["wolf_lord","grunt","wolfkin","archer"], at=[52,73,33,81], wall=[22,34,63,84,76,26], block="바위"},
	{title="뱀굴", enemies=["white_snake","viper","grunt","archer"], at=[72,24,85,62], wall=[32,64,36,86], wet=[42,43,73,74,45,46], block="석순"},
	{title="관음원 지하 보물고", enemies=["elder","ember","rock","bearkin"], at=[52,74,34,64], wall=[32,33,72,73,35,36,75,76], fire=[44,65], block="가사 선반"},
	{title="흑풍동", enemies=["black_bear","bearkin","wolfkin","wolfkin"], at=[52,34,74,63], wall=[22,82,26,86], block="돌기둥"},
]
const GIFTS := {wis=["선단 화로",0], spring=["영천",1], forge=["제련 화로",0], final=["흑풍대왕의 보물",2]}
const BG := [
	preload("res://art/lairs/room0.png"), preload("res://art/lairs/room1.png"),
	preload("res://art/lairs/room2.png"), preload("res://art/lairs/room3.png")]
var site: int
var data: Dictionary
var field_cell: Vector2i
var guard := {}
var walls := {}
var deep := {}
var fires := {}
var gift: Array
var cleared := false
var claimed := false
var chest_taken := false
var fighting := false
var elapsed := 0.0

static func cell(code: int) -> Vector2i:
	return ORIGIN + Vector2i(code / 10 - 1, code % 10 - 1)

func _init(index: int, prize: String, outside: Vector2i, defeated: bool, used: bool) -> void:
	site = index
	data = ROOMS[index]
	field_cell = outside
	cleared = defeated
	claimed = used
	chest_taken = site == 3
	gift = GIFTS[prize]
	for i in data.enemies.size():
		guard[cell(data.at[i])] = data.enemies[i]
	for k in data.wall:
		walls[cell(k)] = true
	for k in data.get("wet", []):
		deep[cell(k)] = true
	for k in data.get("fire", []):
		fires[cell(k)] = true
	material = CanvasItemMaterial.new()

func fight_stand(p: Vector2i) -> bool:
	return AREA.has_point(p) and not walls.has(p) and not deep.has(p)

func fight_in(p: Vector2i) -> bool:
	return AREA.has_point(p)

func fight_shot(p: Vector2i) -> bool:
	return not AREA.has_point(p) or walls.has(p)

func fight_deep(p: Vector2i) -> bool:
	return deep.has(p)

func can_walk(p: Vector2i) -> bool:
	return (not fighting and p == ENTRY) or (fight_stand(p) and (cleared or fighting or not guard.has(p)))

func in_sight(p: Vector2i) -> bool:
	if fighting or cleared:
		return false
	for c in guard:
		if Fight.man(c, p) == 1:
			return true
	var boss := cell(data.at[0])
	if p.x != boss.x or p.y <= boss.y or p.y > boss.y + 4:
		return false
	for y in range(boss.y + 1, p.y):
		if walls.has(Vector2i(boss.x,y)):
			return false
	return true

func arm(f: Fight, h: Fight.Unit) -> void:
	fighting = true
	f.add_unit(h)
	for c in guard:
		var e := f.add_unit(Fight.make_foe(guard[c], c))
		e.face = Vector2i.DOWN
	f.prepare_turn_one(h)
	for c in fires:
		f._set_fire(c, 1)
	f.events.clear()
	queue_redraw()

func reward_cells() -> Array:
	return [ALTAR] if site == 3 else [CHEST, GIFT]


func available(c: Vector2i) -> bool:
	return cleared and c in reward_cells() and not (chest_taken if c == CHEST else claimed)


func inspect(c: Vector2i) -> Dictionary:
	if c in reward_cells():
		var title := "보물상자" if c == CHEST else str(gift[0])
		var line := "앞에서 Space로 사용한다."
		if c == CHEST:
			line = "장비 셋 중 하나를 고른다."
		elif gift == GIFTS.forge:
			line = "착용 중인 일반 장비 하나를 희귀로 제련한다."
		if not cleared:
			line = "보스를 처치한 뒤 사용할 수 있다."
		elif not available(c):
			line = "이미 사용했다."
		return {"title":title, "lines":[line]}
	if not fighting and not cleared and guard.has(c):
		var e := Fight.make_foe(guard[c], c)
		return {"foe_art":e.art, "title":e.name, "hp":[e.hp,e.max_hp], "stats":"공격 %d · 이동 %d" % [e.atk,e.move],
			"lines":[PartyUI.ABILITY_DESC.get(e.ability, PartyUI.FOE_DESC[e.kind][0])]}
	if walls.has(c):
		return {"title":data.block,"lines":["이동과 사격을 막는다. 밀리면 부딪힌다."]}
	if deep.has(c):
		return {"title":"깊은 물","lines":["빠지면 다음 차례에 한 칸만 헤엄친다."]}
	if not cleared and not fighting and fires.has(c):
		return {"title":"불바닥","lines":["전투 중 들어가면 화상 2."]}
	return {"title":"굴 입구" if c == ENTRY else data.title,"lines":[]}

func _process(delta: float) -> void:
	elapsed += delta
	if not fighting and (not claimed or not chest_taken):
		queue_redraw()

func _draw() -> void:
	var origin := BG_ORIGIN
	draw_rect(Rect2(CENTER - Vector2(2048,2048),Vector2(4096,4096)),Color("080a0b"))
	draw_texture_rect(BG[site],Rect2(origin, Vector2(576,384)),false)
	for c in reward_cells():
		var spent := chest_taken if c == CHEST else claimed
		var frame: int = 2 if c == CHEST else gift[1]
		if spent and frame == 2:
			frame = 3
		var tint := Color("686868") if spent else Color.WHITE
		if c == GIFT and gift == GIFTS.forge:
			tint *= Color("ff9260")
		var pos := Vector2(c * 32) - Vector2(16, 32)
		draw_texture_rect_region(preload("res://art/lairs/prizes.png"),Rect2(pos, Vector2(64,64)),Rect2(frame*32,0,32,32),tint)
		if not fighting and available(c):
			_marker(c)
	if fighting:
		return
	if not cleared:
		for c in fires:
			var pt := Vector2(c * 32)
			draw_rect(Rect2(pt+Vector2(2,2),Vector2(28,28)),Color("e24b3b55"))
			for i in 3:
				var ht := 8 + 2 * roundi(sin(elapsed * 7 + i * 2))
				draw_rect(Rect2(pt + Vector2(6+8*i,24-ht),Vector2(6,ht)),Color("ff9a40"))
		for c in guard:
			var art: int = Fight.FOES[guard[c]].art
			var tex := FightView.FoeArt.sheet(art)
			var src := Rect2i((art % 8)*64,0,16,16)
			if not portraits.has(art):
				portraits[art] = PartyUI.paletted(tex,src,get_parent())
			draw_texture_rect(portraits[art],Rect2(Vector2(c*32)+Vector2(0,-6),Vector2(32,32)),false)
		_marker(cell(data.at[0]))

var portraits := {}

func _marker(c: Vector2i) -> void:
	var p := Vector2(c*32)+Vector2(16,-12+roundf(2*sin(elapsed*3)))
	for i in 5:
		var w := 5 - 2*absi(i-2)
		draw_rect(Rect2(p+Vector2(-w,2*i-4),Vector2(w*2,2)),Color("ffda75"))
