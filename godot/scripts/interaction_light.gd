extends Node2D
## 상호작용할 수 있는 물건에만 더하기 합성으로 빛을 얹는다. 부재료의 별빛만 탐색 어둠(z 5) 위로 올린다.
const Lair := preload("res://scripts/lair.gd")
const COLORS := {
	"chest": Color("ffbf42"), "box": Color("ffeac2"), "gather": Color("c699ff"),
	"forge": Color("ff7025"), "wis": Color("ffb858"), "spring": Color("57ffeb"), "exit": Color("ffefc9")
}
var room
var tex: Texture2D
var active := {}
var beacon := Node2D.new()
var elapsed := 0.0
var inside := false
const BURST_T := 0.62
var burst_time := BURST_T
var burst_at := Vector2.ZERO
var forging := false

func burst(cell: Vector2i, forge := false) -> void:
	burst_at = room.foot(cell) - Vector2(0, 12)
	forging = forge
	burst_time = 0.0
	room.ui.reveal_reward()
	queue_redraw()


func _init(r) -> void:
	room = r
	tex = r.light_tex
	var blend := CanvasItemMaterial.new()
	blend.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = blend
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	z_index = 4
	beacon.z_index = 2  # 부모 4 + 2 = 석등 빛무리와 같은 6
	beacon.hide()
	beacon.material = blend
	beacon.draw.connect(_draw_beacon)
	add_child(beacon)

func _process(delta: float) -> void:
	elapsed += delta
	var cave = room.lair
	if inside != (cave != null):
		inside = cave != null
		beacon.hide()
		active.clear()
		queue_redraw()
	if room.fight_view != null or room.starting_fight or (inside and (cave.fighting or not cave.cleared)):
		beacon.hide()
		if not active.is_empty():
			active.clear()
			queue_redraw()
		return
	for key in active:
		active[key].target = 0.0
	if inside:
		for c in cave.reward_cells():
			if not cave.available(c):
				continue
			var kind := "chest"
			if c == Lair.GIFT:
				kind = "spring" if cave.gift == Lair.GIFTS.spring else ("forge" if cave.gift == Lair.GIFTS.forge else "wis")
			_mark(c, kind)
		_mark(Lair.ENTRY, "exit")
	else:
		if room.room_todo.has(room.room_pos):
			for c in room.obj_cells:
				if room.obj_cells[c] == "chest":
					_mark(c, "chest")
		for c in room.box_sprites:
			if not room.box_open.has(room._box_key(c)):
				_mark(c, "box")
		if not room.gathered.has(room.room_pos):
			for c in room.gather_sprites:
				_mark(c, "gather")
	if burst_time < BURST_T:
		burst_time = minf(BURST_T, burst_time + delta)
		queue_redraw()
	if active.is_empty():
		return
	var glowing := false
	for c in active.keys():
		var fx: Dictionary = active[c]
		fx.alpha = move_toward(fx.alpha, fx.target, delta * 3.6)
		if fx.alpha <= 0.0 and fx.target == 0.0:
			active.erase(c)
		elif fx.kind == "gather":
			glowing = true
	beacon.visible = glowing
	if glowing:
		beacon.queue_redraw()
	queue_redraw()

func _mark(c: Vector2i, kind: String) -> void:
	if kind != "gather" and not inside and room.fow_on and not room.fow_goal.is_empty() and room.fow_goal[room._cell_fi(c)] > 0.5:
		return
	var dist := Vector2(room.player_cell).distance_to(Vector2(c))
	var focus: bool = room.player_cell == c if kind == "exit" else room.player_cell + room.DIRS[room.facing] == c
	var far_alpha := 0.88 if kind == "gather" else 0.54
	var intensity := lerpf(1.0, far_alpha, smoothstep(1.0, 4.0, dist))
	if not active.has(c) or active[c].kind != kind:
		active[c] = {"kind":kind, "alpha":0.0, "target":0.0}
	active[c].target = 1.22 if focus else intensity

func _light(pos: Vector2, radius: Vector2, color: Color, alpha: float, layer: Node2D = self) -> void:
	if alpha > 0.005:
		layer.draw_texture_rect(tex, Rect2(pos - radius, radius * 2.0), false, Color(color, alpha))

## 안개는 그대로 두고 보랏빛 무리와 별만 비친다. 가까워지면 아래쪽 입자와 채집물이 드러난다.
func _draw_beacon() -> void:
	for c in active:
		var fx: Dictionary = active[c]
		if fx.kind != "gather":
			continue
		var t := elapsed + fposmod(c.x * 2.37 + c.y * 4.71, TAU)
		var pulse := 0.5 + 0.5 * sin(t * 3.4)
		var a: float = fx.alpha * (0.86 + 0.14 * pulse)
		var p: Vector2 = room.foot(c) - Vector2(0, 16)
		var star := p - Vector2(0, 20 + 2 * sin(t * 2.1))
		var tint: Color = COLORS.gather
		var fog: float = room.fow_now[room._cell_fi(c)] if room.fow_on and not room.fow_now.is_empty() else 0.0
		_light(p, Vector2.ONE * 76, tint, a * fog * 0.23, beacon)
		_light(p, Vector2(26, 34), tint, a * fog * 0.30, beacon)
		_light(star, Vector2.ONE * (17 + pulse * 5), tint, a * 0.92, beacon)
		_light(star, Vector2(10 + pulse * 5, 2), Color.WHITE, a * 1.65, beacon)
		_light(star, Vector2(2, 13 + pulse * 6), Color.WHITE, a * 1.65, beacon)

func _draw() -> void:
	if burst_time < BURST_T and room.fight_view == null:
		_draw_burst()
	for c in active:
		var fx: Dictionary = active[c]
		var kind: String = fx.kind
		var tint: Color = COLORS[kind]
		var seed_ := fposmod(c.x * 2.37 + c.y * 4.71, TAU)
		var t := elapsed + seed_
		var a: float = fx.alpha * (0.91 + 0.09 * sin(t * 2.4))
		if kind == "gather":
			a *= 0.62  # 가까이에서는 별빛 아래 재료의 도트가 뭉개지지 않게 한다.
		var p: Vector2 = room.foot(c) - Vector2(0, 11)
		if kind == "exit":
			_light(p, Vector2(30, 8), tint, 1.05 * a)
			for i in 3:
				_light(p + Vector2((i - 1) * 7, -9), Vector2(6, 19 + sin(t * 2 + i) * 5), tint, 0.46 * a)
			continue
		var hot := kind == "forge" or kind == "wis"
		var small := kind == "box"
		if hot:
			a *= 1.0 + 0.13 * sin(t * 12) + 0.06 * sin(t * 23)
		_light(p, Vector2.ONE * (26 if small else 39), tint, a * (0.24 if small else 0.32))
		if kind == "gather":
			_light(p + Vector2(0, 8), Vector2(24, 6), tint, a * 0.72)
			_light(p - Vector2(0, 11), Vector2(10, 32), tint, a * 0.42)
		elif kind == "chest" or small:
			_light(p + Vector2(0, 2), Vector2(13 if small else 19, 4), tint, a * (0.36 if small else 0.58))
		elif hot or kind == "spring":
			_light(p - Vector2(0, 6), Vector2(13, 9), tint, a * 0.9)
		# 입자가 서로 다른 속도로 떠오른다. 가까워지면 희미하던 입자도 보인다.
		for i in (3 if small else 7):
			var phase := i * 2.4 + seed_
			var u := fposmod(elapsed / ((1.4 if hot else 2.6) + 0.4 * cos(phase)) + phase, 1.0)
			var dx := sin(phase) * (8 if hot else 15) + sin(phase + u * 5) * 3
			var point := p + Vector2(dx, 3 - u * (41 if hot else 34))
			var strength := maxf(0.0, a - (0.46 if i >= 3 else 0.0)) * sin(PI * u)
			_light(point, Vector2.ONE * 4.6, tint, strength * 0.68)
			_light(point, Vector2.ONE * 1.9, tint.lightened(0.5), strength * 1.6)
		if not hot and kind != "gather":
			var flash := maxf(0.0, 1.0 - absf(fposmod(t, 3.8) - 1.9) * 3.0)
			var tip := p + Vector2(6, -6 if small else -10)
			_light(tip, Vector2(9, 1.8), Color.WHITE, flash * a)
			_light(tip, Vector2(1.8, 10), Color.WHITE, flash * a)
			_light(tip, Vector2.ONE * 6, tint, flash * a)

## 상자에서는 금빛이 위로 새고, 제련 성공 시엔 불똥이 양옆으로 튄다.
func _draw_burst() -> void:
	var t := burst_time / BURST_T
	var p := burst_at
	var tint := Color("ff6926") if forging else Color("ffcb46")
	var flash := pow(1.0 - t, 4.0)
	_light(p, Vector2.ONE * (46 + 65 * t), tint, flash * 1.15)
	_light(p, Vector2(54, 6), Color("fff9ce"), flash * 1.8)
	if forging:
		draw_arc(p, 8 + 38 * sqrt(t), 0, TAU, 48, Color(tint, flash), 1.6, true)
	else:
		for i in range(-2, 3):
			draw_set_transform(p, i * 0.29)
			var h := (35.0 + 45 * t) * (1.0 if i % 2 == 0 else 0.7)
			_light(Vector2(0, -h * 0.6), Vector2(6, h), Color("ffe695"), (1.0 - t) * 0.78)
		draw_set_transform(Vector2.ZERO)
	for i in 20:
		var angle := i * 2.4
		var u := clampf((t - 0.012 * (i % 5)) * (1.0 + 0.11 * (i % 4)), 0, 1)
		if u <= 0 or u >= 1:
			continue
		# 첫 섬광 때 빨리 뻗고, 보상 창이 나타날 때는 속도가 줄어든다.
		var travel := u * (2.0 - u)
		var v := Vector2(cos(angle) * (74 if forging else 49), -29 - 48 * absf(sin(angle)))
		var gravity := 85 if forging else 28
		var at := p + v * travel + Vector2(0, gravity * travel * travel)
		var alpha := 1.0 - smoothstep(0.35, 1.0, u)
		_light(at, Vector2.ONE * 5.5, tint, alpha)
		_light(at, Vector2.ONE * 2, Color("fff8bf"), alpha * 1.6)
		if forging:
			draw_line(at, at - (v + Vector2(0, 2 * gravity * travel)) * (0.14 * (1.0 - u)), Color(tint, alpha), 1.2, true)
		elif i % 3 == 0:
			_light(at, Vector2(1.5, 6), Color.WHITE, alpha)
			_light(at, Vector2(5, 1.5), Color.WHITE, alpha)
