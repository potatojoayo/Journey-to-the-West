extends RefCounted
## 정예 전용 16×16. 숫자는 방 팔레트 색인, .은 투명. 방향과 행은 FoeArt와 같다.
const FRONT := {
	0:[".4.....4.",".44...44.",".4277724.",".2227222.","420444024","444404444",".2444442."],
	1:[".2.....2.",".24...42.",".2444442.","..12221..",".4044404.",".2440442.","..24442.."],
	3:["5.......5","57.....75","547555745",".5774775.","440454044",".4440444.","..54445.."],
	4:[".........","11.....11","121111121",".1177711.","170111071","114400441",".1144441."],
	5:[".........","...44....",".442225..","42252112.","225771112","210000011","277007711"],
	7:["4.......4","42.....24","442222244","244414442","110414011","444404444","24.444.42"]
}
const SIDE := {
	0:["....4..4.","....4424.","...27772.","..422222.",".4404442.","04444422.",".244422.."],
	1:["....2..2.","....2442.","...44442.","..122222.",".4077442.","04444422.",".244422.."],
	3:["....5..5.","....7555.","...54775.","..575555.",".4044555.","0444445..","..4445..."],
	4:[".........",".....11..","...11121.","..117711.",".1071111.","04444111.",".444411.."],
	5:[".........","...44....","..44225..",".4225212.","422577112","000157111","770111111"],
	7:["....4..4.","....4224.","...44424.","..422224.",".4022442.","04444422.",".4444224."]
}
const COAT := {
	0:["667777766","5.16661.5","4.21712.4","..17771..",".5511155."],
	1:[".3337333.","42.313.24","..21312..","..57775..","..21112.."],
	3:["..67776..",".4417144.","451212154","..57775..",".2117112."],
	4:["775444577","211474112","211141112","417777714",".5511155."],
	5:["511111115","127757721","112272211","211171112","112212211"],
	7:["776444677","115666511","445171544",".1577751.",".5511155."]
}
const WEAPON := {
	0:["..7",".47",".47",".47","447","477",".5.","777",".4.",".5."],
	1:["7...","25..","2.7.","2..7","2..5","2..5","2..7","2.7.","25..","7..."],
	3:["..7.",".747","6746",".66.",".77.",".5..",".5..",".7..",".5..",".5..",".7.."],
	4:[".77.","7557","5555","5775","5555","7557",".55.",".55.",".77.",".55.",".55."],
	7:["..4.",".44.","447.","447.","447.","447.","447.","447.","477.","7777",".55.",".75."]
}
static var normal: Texture2D
static var hunting: Texture2D

static func sheet(red_eyes := false) -> Texture2D:
	if normal == null:
		normal = _atlas(false)
	if red_eyes and hunting == null:
		hunting = _atlas(true)
	return hunting if red_eyes else normal


static func _stamp(img: Image, lines: Array, x: int, y: int, flip := false) -> void:
	for j in lines.size():
		var line: String = lines[j]
		for i in line.length():
			var px := x + (line.length() - 1 - i if flip else i)
			if line[i] != "." and px >= 0 and px < 16 and y+j >= 0 and y+j < 16:
				img.set_pixel(px, y+j, RoomDesign.ix(int(line[i])))


static func _frame(id: int, face: int, row: int, red: bool) -> Image:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var side := face >= 2
	var back := face == 1
	var dy := 1 if row == 4 else 0
	var cx := 3 if id == 1 else 4
	if id == 5:
		cx = 3
	if side:
		cx = 3
	var base := 1 if id in [4,5] else 2
	for i in 2:
		var step := int(row == 1 + 2*i)
		_stamp(img, ["111","222" if id == 5 else "555"], cx+1+i*4, 13-step)
	if id == 3:
		_stamp(img, [".4..","44.4","54.4","7545",".575","..55"], 12, 6+dy)
	if id == 5:
		for x in [0,12]:
			_stamp(img, [".42.","2272","2151","1111"], x, 9+dy, x == 12)
	if id == 4:
		_stamp(img, ["..555555555..",".77511111577.","5711111111175","5511111111155","4411111111144"], 2, 7+dy)
	_stamp(img, COAT[id], cx, 8+dy)
	var head: Array = SIDE[id] if side else FRONT[id]
	_stamp(img, head, cx, 1+dy)
	if back and id == 5:
		_stamp(img, ["2225111","2117511","1177111","1512111"], cx+1, 5+dy)
	elif back:
		var fur := "5" if id == 3 else str(base)
		_stamp(img, [fur.repeat(7),fur.repeat(7),fur.repeat(7),"."+fur.repeat(5)+"."],cx+1,4+dy)
		_stamp(img, ["66666","66566","66.66","6...6"],cx+2,8+dy)
	elif id != 5:
		var eye := 2 if id != 3 else 1
		var color := 6 if red and id == 7 else (7 if id == 7 else 0)
		if row == 5:
			color = 4 if id != 4 else 1
		img.set_pixel(cx + (2 if side else eye), 5+dy, RoomDesign.ix(color))
		if not side:
			img.set_pixel(cx+8-eye, 5+dy, RoomDesign.ix(color))
	if id != 5:
		var right := id == 1 or side
		var wx := 16 - String(WEAPON[id][0]).length() if right else 0
		var wy: int = 13 - WEAPON[id].size() + dy
		if row == 7 and id in [0,7]:
			_stamp(img, ["...77777777","57744444444","...4444444."],0,9,true)
		else:
			_stamp(img, WEAPON[id], wx, wy - int(row == 6), side and id != 1)
		if id == 1 and row == 6:
			if side:
				_stamp(img, [".4......","47777777",".4......"],0,9)
			else:
				_stamp(img, [".5.",".5.",".5.","474",".4."],5,10)
	if face == 3 or back:
		img.flip_x()
	# 한 도트 외곽선
	var out := img.duplicate() as Image
	for y in 16:
		for x in 16:
			if img.get_pixel(x,y).a == 0:
				for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
					var c: Vector2i = Vector2i(x,y) + d
					if Rect2i(0,0,16,16).has_point(c) and img.get_pixelv(c).a > 0:
						out.set_pixel(x,y,RoomDesign.ix(0))
						break
	return out


static func _atlas(red: bool) -> Texture2D:
	var sheet_img := Image.create(512,128,false,Image.FORMAT_RGBA8)
	for id in FRONT:
		if red and id != 7:
			continue
		for face in 4:
			for row in 8:
				sheet_img.blit_rect(_frame(id, face, row, red), Rect2i(0,0,16,16), Vector2i(id*64+face*16,row*16))
	return ImageTexture.create_from_image(sheet_img)
