extends Node2D
## 전투 없는 고정 시작 방. 산문을 지나기 전까지 던전 시드와 파티를 만들지 않는다.
const Art := preload("res://scripts/guanyin_art.gd")
signal departed

const FOREST := "res://scenes/room_design.tscn"
const FADE_IN := 0.75
const CALL_START := FADE_IN + 0.15
const CALL_TEXT := "오공아! 이리 오너라!"
const CALL_DURATION := 0.55
const CALL_RISE := 0.35
const MONK := Vector2i(0,0)
const GATE := Vector2i(0,6)
const LAMPS := [Vector2i(-4,1),Vector2i(4,1),Vector2i(-3,4),Vector2i(3,4)]
const RUINS := [Vector2i(-7,3),Vector2i(7,3)]
const LINES := [
	["삼장법사","오공아! 불길을 피해 나오고 보니 가사가 보이지 않는구나."],
	["손오공","스승님, 저기 기왓장에 검은 털이 걸려 있습니다."],
	["손오공","킁킁… 이놈 봐라. 흑풍산까지 요기를 흘리고 갔군!"],
	["손오공","여기서 잠시만 기다리십시오. 제가 얼른 찾아오겠습니다."]
]
const ZONES := [
	# 아래 중심, 폭, 높이
	[-178,79,46,56],[-119,83,74,69],[-92,111,37,45],
	[92,113,44,43],[133,81,69,77],[172,80,63,54],
	[-57,44,40,29],[51,44,49,39],[71,65,28,25],
	[-146,128,87,42],[158,129,85,47],[-143,163,39,26],
	[150,176,40,31],[-181,193,52,37],[193,155,38,23],
	[-78,214,41,26],[116,217,54,37]
]
const SANG := [
	".....7.7.7.....","....7577757....","....7767677....","....5777775....",
	"....0555550....","...054444450...","...050444050...","....5444445....",
	"...670555076...","..66774447662..","..67566766572..","..67447574472..",
	"...766777662...","...567676665...","...577777775...","....11...11...."
]
const LAMP := [
	".....7.....","....252....","....151....","..2225522..",".212111212.",
	"22255555222","...57775...","...57475...","...57775...","..2225522..",
	"...11111...","....251....","....211....","....211....","...22221...","..2111111.."
]
var time := 0.0
var cell := Vector2i(0,2)
var facing := 0
var hop := -1.0
var pause := 0.0
var previous := cell
var step := 0
var story_done := false
var chats := preload("res://scripts/monk_chats.gd").new()
var lines := LINES
var page := -1
var typed := 0.0
var leaving := false
var arriving := false
var fade := 0.0
var camera := Camera2D.new()
var hero := Sprite2D.new()
var monk := Sprite2D.new()
var overlay := Control.new()
var lights: Array[Sprite2D] = []
var gate_lights: Array[Sprite2D] = []
var path_light: Sprite2D
var gate_warmth := 0.0
var motes := Node2D.new()
var material_fire := ShaderMaterial.new()
var halo := GradientTexture2D.new()
var held: Array[Vector2i] = []
var queued := Vector2i.ZERO

func _ready() -> void:
	UiFont.apply()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var art := Art.new()
	var backdrop := Sprite2D.new()
	backdrop.texture = art.paint()
	backdrop.centered = false
	backdrop.position = -Vector2(Art.OFFSET)
	add_child(backdrop)
	material_fire.shader = preload("res://art/guanyin/blaze.gdshader")
	halo.fill = GradientTexture2D.FILL_RADIAL
	halo.fill_from = Vector2(0.5,0.5)
	halo.fill_to = Vector2(1,0.5)
	halo.width = 128
	halo.height = 128
	halo.gradient = Gradient.new()
	halo.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,.42),Color(1,1,1,.08),Color(1,1,1,0)])
	halo.gradient.offsets = PackedFloat32Array([0,.29,.69,1])
	for z in ZONES:
		if z[3] >= 34:
			_blaze(Vector2(z[0],z[1]-z[3]*.28),Vector2(z[2]*1.55,z[3]*2.18), true)
	for z in ZONES:
		_blaze(Vector2(z[0],z[1]),Vector2(z[2],z[3]),false)
		_glow(Vector2(z[0],z[1]-z[3]*.3),z[2]*2.0)
	for x in [-23,23]:
		gate_lights.append(_glow(Vector2(x,220),45))
	path_light = _glow(foot(GATE)-Vector2(0,23),80)
	path_light.scale.x *= .65
	path_light.modulate = Color(1,.57,.22,0)
	for x in [-56,-28,0,28,56]:
		_glow(Vector2(x,88),53)
	var debris := Sprite2D.new()
	debris.texture = art.foreground()
	debris.centered = false
	debris.position = backdrop.position
	add_child(debris)
	var actors := Node2D.new()
	actors.y_sort_enabled = true
	add_child(actors)
	for c in LAMPS:
		var lamp := Sprite2D.new()
		lamp.texture = _icon(LAMP)
		lamp.offset.y = -8
		lamp.position = foot(c)
		actors.add_child(lamp)
		_glow(lamp.position-Vector2(0,9),42)
	monk.texture = _icon(SANG)
	monk.position = foot(MONK)
	hero.texture = PartyUI.paletted(preload("res://art/glyph/wukong_walk.png"),Rect2i(0,0,64,128),self)
	hero.region_enabled = true
	hero.position = foot(cell)
	for actor in [hero,monk]:
		actor.offset.y = -8
		actors.add_child(actor)
		var shadow := Polygon2D.new()
		shadow.polygon = PackedVector2Array([Vector2(-8,0),Vector2(-5,-2),Vector2(5,-2),Vector2(8,0),Vector2(4,1),Vector2(-5,1)])
		shadow.color = Color(0,0,0,.6)
		shadow.show_behind_parent = true
		actor.add_child(shadow)
	add_child(motes)
	motes.draw.connect(_embers)
	add_child(camera)
	camera.make_current()
	get_viewport().size_changed.connect(_resize)
	_resize()
	if arriving:
		story_done = true
		gate_warmth = 1.
		facing = RoomDesign.DIRS.find(Vector2i.UP)
		cell = GATE + Vector2i.DOWN * _road_length()
		pause = .16
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.draw.connect(_hud)
	_update_pose(0)

func pcol(i: int) -> Color:
	return Color(RoomDesign.PALETTES[0].c[i])

func _icon(rows: Array) -> Texture2D:
	var img := Image.create(rows[0].length(),rows.size(),false,Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] != ".":
				img.set_pixel(x,y,pcol(int(rows[y][x])))
	return ImageTexture.create_from_image(img)

func _blaze(at: Vector2, extent: Vector2, smoke: bool) -> void:
	var fx := ColorRect.new()
	fx.color = Color(fposmod(at.x*.131,1.),float(smoke),0)
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.material = material_fire
	fx.size = extent
	fx.position = (at-extent*Vector2(.5,1)).round()
	add_child(fx)

func _glow(at: Vector2, width: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = halo
	s.material = CanvasItemMaterial.new()
	s.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	s.modulate = Color(1,.31,.05,.55)
	s.position = at
	s.scale = Vector2.ONE*width/128.
	add_child(s)
	lights.append(s)
	return s

func _embers() -> void:
	for i in 230:
		var z: Array = ZONES[i%ZONES.size()]
		var life := fposmod(i*.379 + time*(.19 + (i%11)*.018),1.)
		var x: float = z[0]+sin(i*14.5)*z[2]*.38+life*42+sin(time*2+i)*life*9
		var p := Vector2(x,z[1]-life*104)
		var c := Color("ff9c36") if i%3 else Color("fff3a9")
		c.a = sin(life*PI)*(.76+.22*sin(time*7+i))
		motes.draw_rect(Rect2(p.round(),Vector2(1,2 if i%7==0 else 1)),c)
	for i in 50:
		var p := Vector2(fposmod(i*17+time*9,460)-230, fposmod(i*67+time*(5+i%6),280))
		motes.draw_rect(Rect2(p.round(),Vector2.ONE), Color(.9,.8,.66,.45))

func _resize() -> void:
	var vs := get_viewport_rect().size
	camera.zoom = Vector2.ONE*maxf(2,floorf(minf(vs.x/400.,vs.y/225.)+.2))
	camera.zoom = Vector2.ONE * maxf(camera.zoom.x, ceilf(maxf(vs.x/648.,vs.y/440.)))

func foot(c: Vector2i) -> Vector2:
	return Vector2(c.x*16,127+c.y*16)

func walkable(c: Vector2i) -> bool:
	if c == MONK or c in LAMPS or c in RUINS: return false
	if c.y == 0: return absi(c.x) <= 2
	if c.y == GATE.y and not story_done: return false
	if c.y >= 5: return c.y <= GATE.y and absi(c.x) <= 1
	return c.y >= 1 and absi(c.x) <= 7

func _near_monk() -> bool:
	return cell.length_squared() <= 2

func _unhandled_input(event: InputEvent) -> void:
	if leaving or arriving or not event is InputEventKey or event.echo: return
	var key: Key = event.keycode if event.keycode != KEY_NONE else event.physical_keycode
	for i in 4:
		if key == RoomDesign.DIR_KEYS[i] or event.is_action(RoomDesign.DIR_ACTIONS[i]):
			var d: Vector2i = RoomDesign.DIRS[i]
			held.erase(d)
			if event.pressed and page == -1:
				held.append(d)
				if not _calling():
					queued = d
			return
	if not event.pressed: return
	if key in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER] and hop < 0:
		if page >= 0:
			var length: int = lines[page][1].length()
			if not _line_complete():
				typed = length
			else:
				page += 1
				typed = 0.
				if page == lines.size():
					story_done = true
					facing = 0
					page = -1
		elif _can_talk():
			held.clear()
			queued = Vector2i.ZERO
			facing = RoomDesign.DIRS.find(Vector2i(-cell.x,0)) if cell.y == 0 else 1
			lines = chats.next_chat() if story_done else LINES
			page = 0
		elif cell.y >= GATE.y-1:
			_depart()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		held.clear()
		queued = Vector2i.ZERO

func _physics_process(delta: float) -> void:
	if page >= 0 or _calling(): return
	if hop >= 0:
		hop += delta/RoomDesign.HOP_T
		if hop >= 1:
			hop = -1.
			pause = RoomDesign.LAND_T
			if arriving:
				if cell.y == GATE.y-1:
					arriving = false
			elif cell.y == GATE.y:
				_depart()
	elif pause > 0:
		pause -= delta
	elif arriving:
		_step(Vector2i.UP)
	elif leaving:
		if cell.y < GATE.y + _road_length():
			_step(Vector2i.DOWN)
		else:
			fade = move_toward(fade, 1., delta/.32)
			if fade >= 1.:
				set_physics_process(false)
				_enter_forest()
	elif not held.is_empty() or queued != Vector2i.ZERO:
		var d: Vector2i = held.back() if not held.is_empty() else queued
		queued = Vector2i.ZERO
		facing = RoomDesign.DIRS.find(d)
		if walkable(cell+d):
			_step(d)

func _step(d: Vector2i) -> void:
	previous = cell
	cell += d
	step += 1
	hop = 0.

# 카메라는 산문 안쪽에 멈추고, 오공의 머리까지 화면 밖으로 나가도록 걷는다.
func _road_length() -> int:
	var bottom := _focus_y(foot(GATE + Vector2i.UP).y) + get_viewport_rect().size.y / (2.*camera.zoom.y)
	return maxi(1, ceili((bottom + 18. - foot(GATE).y)/16.))

func _focus_y(y: float) -> float:
	return 109+maxf(16*gate_warmth, (minf(y,foot(GATE + Vector2i.UP).y)-159)*.74)

func _depart() -> void:
	if leaving or arriving or not story_done: return
	held.clear()
	queued = Vector2i.ZERO
	facing = RoomDesign.DIRS.find(Vector2i.DOWN)
	leaving = true

func _enter_forest() -> void:
	if departed.has_connections():
		departed.emit()
		queue_free()
	else:
		var forest: RoomDesign = load(FOREST).instantiate()
		forest.temple_link = true
		forest.monk_chats = chats
		get_tree().change_scene_to_node(forest)

func _update_pose(delta: float) -> void:
	var row := 0
	if hop >= 0:
		row = 1 if step%2 else 3
		hero.position = foot(previous).lerp(foot(cell),hop).round()
	else:
		hero.position = foot(cell)
		if fmod(time,RoomDesign.BLINK_EVERY) < RoomDesign.BLINK_T:
			row = RoomDesign.ROW_BLINK
		elif int(time/RoomDesign.BREATH)%2:
			row = RoomDesign.ROW_BREATH
	hero.offset.y = -8 - roundi(RoomDesign.LIFT*4*hop*(1-hop)) if hop >= 0 else -8
	hero.region_rect = Rect2(facing*16,row*16,16,16)
	monk.offset.y = -8 - int(fmod(time,2.) > 1.55)
	var focus := Vector2(hero.position.x*.48,_focus_y(hero.position.y))
	camera.position = camera.position.lerp(focus,1.-exp(-delta*8)) if delta>0 else focus

func _process(delta: float) -> void:
	time += delta
	typed += delta*28 if page >= 0 else 0.
	gate_warmth = move_toward(gate_warmth, 1.0 if story_done else 0.0, delta*1.25)
	_update_pose(delta)
	for i in lights.size():
		lights[i].modulate.a = .46 + .09*sin(time*5+i) + .05*sin(time*13+i*4)
	for lamp in gate_lights:
		lamp.modulate.a += .28*gate_warmth
	path_light.modulate.a = gate_warmth*(.20 + .025*sin(time*3))
	motes.queue_redraw()
	overlay.queue_redraw()

func _call_alpha() -> float:
	return smoothstep(CALL_START, CALL_START + CALL_RISE, time)

func _call_chars() -> int:
	return floori(clampf((time-CALL_START)/CALL_DURATION, 0., 1.) * CALL_TEXT.length())

func _calling() -> bool:
	return not story_done and _call_chars() < CALL_TEXT.length()

func _can_talk() -> bool:
	return not _calling() and not arriving and not leaving and page < 0 and hop < 0 and _near_monk()

func _talk_hint() -> void:
	var side := -1 if cell.x < 0 else 1
	var at := hero.get_global_transform_with_canvas().origin - Vector2(0, 9*camera.zoom.y)
	var tip := (at + Vector2(side*(8*camera.zoom.x+2), 0)).round()
	var w := UiFont.font.get_string_size("말 걸기", HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 106
	var tail := tip + Vector2(side*5, 0)
	var rect := Rect2(tail - Vector2(w if side < 0 else 0, 13), Vector2(w, 26))
	overlay.draw_colored_polygon(PackedVector2Array([tip, tail+Vector2.UP*4, tail+Vector2.DOWN*4]), pcol(3))
	FightView.draw_box(overlay, rect, Color("100e13e8"), pcol(3), 1)
	for i in 2:
		var cap := Rect2(rect.position + Vector2(6 + i*46,5),Vector2(36,16))
		FightView.draw_key(overlay,cap,pcol(4),"Space" if i == 0 else "Enter",UiFont.font,10,pcol(0),false,1)
	PartyUI.text(overlay,UiFont.font,rect.position+Vector2(47,17),"/",10,pcol(4),1)
	PartyUI.text(overlay,UiFont.font,rect.position+Vector2(96,17),"말 걸기",10,pcol(4))

func _line_complete() -> bool:
	return page >= 0 and typed >= lines[page][1].length()

func _speech() -> void:
	var font := UiFont.font
	var talking: bool = lines[page][0] == "손오공"
	var speaker := hero if talking else monk
	var color := pcol(3 if talking else 7)
	var line: String = lines[page][1]
	var rows := PartyUI.wrap_text(font, line, 10, 188)
	var width := 150.0
	for row in rows:
		width = maxf(width, font.get_string_size(row, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 24)
	var height := 36 + rows.size()*16
	var zoom := camera.zoom.y
	var head := speaker.get_global_transform_with_canvas().origin - Vector2(0, 16*zoom)
	var x := head.x - width/2
	var tip := head - Vector2(0, 3)
	if talking:
		# 오공이 바로 아래 서면 삼장의 몸을 피해 옆으로 꼬리를 뺀다.
		var side := -1 if cell.x < 0 else 1
		var center := monk.get_global_transform_with_canvas().origin.x
		var edge := center + side*(8*zoom+5)
		x = edge - width if side < 0 else edge
		tip.x += side*5*zoom
	var rect := Rect2(Vector2(clampf(x, 8, overlay.size.x-width-8), head.y-height-13).round(), Vector2(width,height))
	var tail := Vector2(clampf(tip.x,rect.position.x+10,rect.end.x-10),rect.end.y)
	overlay.draw_colored_polygon(PackedVector2Array([tail-Vector2(5,1),tail+Vector2(5,-1),tip]),color)
	FightView.draw_box(overlay,rect,Color("100e13f2"),color,1)
	PartyUI.text(overlay,font,rect.position+Vector2(12,16),lines[page][0],10,color)
	var left := int(typed)
	for i in rows.size():
		if left <= 0: break
		PartyUI.text(overlay,font,rect.position+Vector2(12,34+i*16),rows[i].left(left),10,pcol(4))
		left -= rows[i].length()+1
	if _line_complete():
		var y := rect.end.y - 10 + roundf(sin(time*6.0))
		for i in 3:
			overlay.draw_rect(Rect2(rect.end.x-16+2*i,y+i*2,10-4*i,2),color)

func _hud() -> void:
	var font := UiFont.font
	var gold := pcol(7)
	var white := pcol(4)
	var bg := Color("100e13e8")
	if page >= 0:
		_speech()
	elif not story_done and not leaving:
		var words := CALL_TEXT.left(_call_chars())
		var at := monk.get_global_transform_with_canvas().origin
		var alpha := _call_alpha()
		var w := font.get_string_size(CALL_TEXT,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x+18
		var y := at.y - monk.texture.get_height()*camera.zoom.y - 32 + 8*(1.0-alpha)
		var rect := Rect2(Vector2(at.x-w/2,y).round(),Vector2(w,22))
		var edge := Color(gold,alpha)
		FightView.draw_box(overlay,rect,Color(bg,bg.a*alpha),edge,1)
		PartyUI.text(overlay,font,rect.position+Vector2(9,15),words,10,Color(white,alpha))
		overlay.draw_colored_polygon(PackedVector2Array([rect.end-Vector2(w/2+4,0),rect.end-Vector2(w/2-4,0),rect.end-Vector2(w/2,-4)]),edge)
	if _can_talk():
		_talk_hint()
	var darkness := maxf(fade,1.-time/(.32 if arriving else FADE_IN))
	if darkness > 0:
		overlay.draw_rect(Rect2(Vector2.ZERO,overlay.size),Color(0,0,0,darkness))
