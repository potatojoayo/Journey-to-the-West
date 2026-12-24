extends Node2D
## 관음원 산문의 산쪽 면. 가운데 세 칸은 오공이 지나는 돌계단.
var halo: Texture2D
var fire := ShaderMaterial.new()
var time := 0.0

func _ready() -> void:
	var gate := Sprite2D.new()
	gate.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gate.texture = preload("res://scripts/guanyin_art.gd").new().mountain_gate()
	gate.position.y = -9
	add_child(gate)
	fire.shader = preload("res://art/guanyin/blaze.gdshader")
	for side in [-1, 1]:
		_flame(side*37, 9, 40, 68, true)
		_flame(side*38, 8, 22, 36)
		_flame(side*32, 17, 16, 22)
		_flame(side*29, 29, 10, 12)
		var light := Sprite2D.new()
		light.texture = halo
		light.position = Vector2(side*32, 0)
		light.scale = Vector2.ONE*104/halo.get_width()
		light.modulate = Color(1,.28,.04,.68)
		light.material = CanvasItemMaterial.new()
		light.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		add_child(light)

func _flame(x: int, y: int, w: int, h: int, smoke := false) -> void:
	var fx := ColorRect.new()
	fx.material = fire
	fx.color = Color(fposmod(x*.131,1.),float(smoke),0)
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.size = Vector2(w,h)
	fx.position = Vector2(x-w*.5,y-h)
	add_child(fx)

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	for i in 26:
		var t := fmod(time*.56+i*.37,1.)
		var x := (30+i%9)*(1 if i%2 else -1)+sin(t*7+i)*4
		draw_rect(Rect2(roundi(x),roundi(24-t*62),1,1), Color("ffb548" if t<.7 else "ed622b"))
