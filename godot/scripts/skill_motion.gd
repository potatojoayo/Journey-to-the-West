extends RefCounted
## 전투 화면 전용 동작. 좌표는 월드 픽셀, 시간은 타격 정지를 따르는 게임 시간.
## 판정이나 난수를 읽지 않는다. 한 동작이 끝나도 잔상은 다음 사건 위에서 마저 사라진다.
const ROCK := [
	".....5555.....",
	"...5444455....",
	"..544455555...",
	"..5455515555..",
	".545551155155.",
	".555511551115.",
	"55557111175551",
	"55117711771151",
	"51111111111551",
	".115511155111.",
	"..1111111111.."]
const CLOUD := [
	".....1111......",
	"...11222211....",
	"..12211112211..",
	".1221111112211.",
	"122111111111121",
	".1222211122221.",
	"...11122211...."]
const MOTH := [
	["44...44","244.442",".22722.","..575..",".4.5.4."],
	["..4.4..","..474..","..272..","..575..","...5..."]]
const NIMBUS := [
	"........4444.....",
	"....4444422244...",
	"..4422222442244..",
	"4422244422422424.",
	"...44222242222224",
	"......4444222444."]
var effects: Array = []
var stone := false
var flight := ""
var clock := 0.0


func emit(kind: String, p: Vector2, duration: float, to := Vector2.ZERO, index := 0) -> void:
	effects.append({"kind":kind, "p":p, "to":to, "index":index, "age":0.0, "duration":duration})


func tick(delta: float) -> void:
	clock += delta
	for i in range(effects.size() - 1, -1, -1):
		var fx: Dictionary = effects[i]
		fx.age += delta
		if fx.age >= fx.duration:
			effects.remove_at(i)


static func _dot(ci: CanvasItem, p: Vector2, ink: int, n := 2, opacity := 1.0) -> void:
	var at := ((p - Vector2.ONE * (n / 2.0)) / 2).round() * 2
	ci.draw_rect(Rect2(at, Vector2(n, n)), RoomDesign.ix(ink, opacity))


static func _line(ci: CanvasItem, a: Vector2, b: Vector2, ink: int, n := 2, opacity := 1.0) -> void:
	var d := b - a
	var steps := maxi(1, ceili(maxf(absf(d.x), absf(d.y)) / 2.0))
	for i in steps + 1:
		_dot(ci, a.lerp(b, float(i) / steps), ink, n, opacity)


static func _staff(ci: CanvasItem, p: Vector2, tip: Vector2) -> void:
	_line(ci, p, tip, 0, 6)
	_line(ci, p, tip, 5, 2)
	_line(ci, tip.move_toward(p, 6), tip, 7, 4)
	_dot(ci, tip, 4)


static func _sweep(ci: CanvasItem, origin: Vector2, dir: Vector2, t: float, index: int) -> void:
	# 휘두르기는 바깥쪽에 긴 궤적, 연타는 서로 다른 각도로 짧게 교차한다.
	var circle := index < 0
	var radius := float(-index) if circle else 34.0
	var arc := TAU if circle else 2.25
	var sign_x := -1 if index == 1 else 1
	var progress := minf(t / 0.8, 1.0)
	var angle := dir.angle() + sign_x * arc * (progress - (1.0 if circle else 0.5))
	var fade := minf(1.0, (1.0 - t) * 5)
	for i in 44:
		var lag := i / 44.0
		if lag > progress * 2.4:
			break
		var unit := Vector2.from_angle(angle - sign_x * lag * 2.4)
		_dot(ci, origin + unit * radius, 4 if i < 8 else 7, 4 if i < 14 else 2, fade * (1.0 - lag))
		if i < 24:
			_dot(ci, origin + unit * (radius - 6), 5, 2, fade * (1.0 - lag))
	if t <= 0.8:
		var d := Vector2.from_angle(angle)
		_staff(ci, origin + d * 8, origin + d * radius)


static func _bolt(ci: CanvasItem, p: Vector2, t: float) -> void:
	var a := p + Vector2(0, -102)
	var flicker := -1 if t > 0.29 else 1
	var opacity := minf(1, (1.0 - t) * 2)
	for i in 1 + floori(8 * minf(1, t * 6)):
		var b := p + Vector2([6,-8,2,-10,10,0,8,-4,0][i] * flicker, (i-8)*12)
		_line(ci, a, b, 7, 6 if t < 0.38 else 4, opacity)
		_line(ci, a, b, 4, 2, opacity)
		if i == 3 or i == 5:
			var fork := b + Vector2(18 if i == 3 else -18, 10)
			_line(ci, b, fork, 4, 2, opacity)
			_line(ci, fork, fork + Vector2(-4, 12), 7, 2, opacity)
		a = b


static func _puff(ci: CanvasItem, p: Vector2, t: float, ink: int) -> void:
	for i in 10:
		var d := Vector2.from_angle(i * TAU / 10)
		var at := p + d * (4 + 17 * sqrt(t)) + Vector2.UP * t * 6
		_dot(ci, at, 4 if i % 3 == 0 else ink, 6 if t < 0.5 else 2, 1.0 - t*t)


func draw(ci: CanvasItem, foot: Vector2) -> void:
	var body := foot - Vector2(0, 14 + FightView.UP)
	if stone:
		FightView.pix_pattern(ci, foot - Vector2(0, 11 + FightView.UP), ROCK)
	if flight == "ride":
		FightView.pix_pattern(ci, foot - Vector2(0, FightView.UP), NIMBUS)
	elif flight == "insect":
		FightView.pix_pattern(ci, body, MOTH[int(clock * 32) % 2])
	for fx in effects:
		var t: float = fx.age / fx.duration
		var p: Vector2 = fx.p
		var q: Vector2 = fx.to
		match fx.kind:
			"sweep":
				_sweep(ci, p, q, t, fx.index)
			"jab":
				for side in [-1, 1]:
					var v: Vector2 = q.orthogonal() * 6 * side
					_line(ci, p + v + q * (8 + 18*t), p + v + q * (20 + 10*t), 7, 2, 1 - t)
			"vault":
				var tip := p.lerp(q, t) - Vector2(0, 40 * 4*t*(1-t))
				_staff(ci, (p + q) / 2 + Vector2(0, 4), tip)
				for k in 8:
					var u := t - k * 0.03
					if u > 0:
						_dot(ci, p.lerp(q, u) - Vector2(0, 40 * 4*u*(1-u)), 7, 2, 1-k/8.0)
			"hair", "swap":
				for i in 3:
					var k := clampf(t * 1.25 - i * 0.12, 0, 1)
					var arc := -20.0 if fx.kind == "hair" else 18.0
					var at := p.lerp(q, k) + (Vector2.DOWN if fx.kind == "hair" else (q-p).normalized().orthogonal()) * (arc * 4*k*(1-k))
					_dot(ci, at, 4 if i == 0 else (7 if fx.index >= 0 else 2), 6 - i * 2)
			"puff":
				_puff(ci, p, t, fx.index)
			"call":
				_staff(ci, p, p - Vector2(0, 16 + 18 * sin(t * PI)))
				for i in 5:
					_dot(ci, p + Vector2((i - 2)*6, -12 - fmod(t * 42 + i * 7, 34)), 7)
			"cloud":
				FightView.pix_pattern(ci, p + Vector2(0, -38 - roundf(t*8)), CLOUD, 2, true, minf(1, (1 - t)*3))
			"bolt":
				_bolt(ci, p, t)
			"flame":
				for i in 5:
					var k := clampf(t * 1.6 - i * 0.1, 0, 1)
					var at := p.lerp(q, k) + Vector2(0, -sin(PI * k) * 6 - maxf(0, t - 0.65) * 32)
					_dot(ci, at, 4 if i == 0 else (7 if i < 3 else 6), 6 - i, minf(1, (1 - t) * 4))
			"wind":
				# 중심으로 감겨 드는 바람. 좁은 골짜기는 평행한 두 줄에서 모인다.
				for i in 3:
					for j in 10:
						var angle := TAU * (t + i / 3.0) - j * 0.12
						var off := Vector2.from_angle(angle) * ((1.0 - t) * 64 + j)
						if q != Vector2.ZERO:
							off = q * (j - 4.5) * 14 + q.orthogonal() * (i - 1) * 32 * (1.0 - t)
						_dot(ci, p + off, 4 if j < 4 else 2, 4 if j < 3 else 2, 1.0 - t*t)
			"landing":
				for i in 24:
					var ray := Vector2.from_angle(TAU * i / 24.0)
					ray.y *= 0.55
					var radius := 5 + 38 * (1.0 - (1.0 - t) * (1.0 - t))
					_line(ci, p + ray * radius, p + ray * (radius + 6 - 4*t), 7 if i % 3 else 5, 2, 1.0 - t)
			"wake":
				_dot(ci, p + Vector2.UP * t * 5, fx.index, 4 if t < 0.45 else 2, 1 - t)
