extends RefCounted
## 시작 화면의 한 도트가 그림판의 한 픽셀. 산문 중심선 x=0, 마당 첫 줄 y=127.
const OFFSET := Vector2i(384, 160)
const INK := 0x0b0d13
const DARK := 0x161820
const JADE := 0x24474a
const LIT := 0x50807a
const CRIMSON := 0x902e20
const BRICK := 0x4b2120
const GOLD := 0xe59342
const SUN := 0xffdc78

var canvas := Image.create(768, 544, false, Image.FORMAT_RGBA8)
var rng := RandomNumberGenerator.new()

func box(x: int, y: int, w: int, h: int, ink: int) -> void:
	canvas.fill_rect(Rect2i(Vector2i(x,y) + OFFSET, Vector2i(w,h)), Color.hex((ink << 8) | 255))

func beam(x: int, y: int, u: int, v: int, width: int, ink: int) -> void:
	var length := maxi(1, maxi(absi(x-u), absi(y-v)))
	for i in length + 1:
		box(x + (u-x)*i/length, y + (v-y)*i/length, width, width, ink)

func disk(x: int, y: int, radius: int, ink: int) -> void:
	for i in range(-radius, radius+1):
		var w := roundi(sqrt(radius*radius-i*i))
		box(x-w, y+i, w*2+1, 1, ink)

func sky() -> void:
	canvas.fill(Color("16111f"))
	for y in range(-96, 116):
		var t := smoothstep(-68.0, 88.0, y)
		var col := Color("16111f").lerp(Color("ec5830"),t)
		box(-384, y, 768, 1, col.to_rgba32() >> 8)
	for i in 100:
		var y := rng.randi_range(-36, 57)
		var x := rng.randi_range(-390, 350)
		box(x, y, rng.randi_range(5, 62), 1, 0x612932 if y < 15 else 0xc04429)
	# 연기 너머 산등성이
	for k in 3:
		var h := 0.0
		for x in range(-384, 384):
			h = h * 0.9 + rng.randf_range(-1.3, 1.3)
			var y := int(39 + 14*k + 12*sin(x*0.032+k) + 5*sin(x*0.09+k) + h)
			box(x, y, 1, 120-y, [0x74303a,0x482231,0x261b28][k])
	for x in [-149, 207]:
		for i in 5:
			var y := 21 + i*8
			box(x-3-i, y, 7+i*2, 10, 0x471f2a)
			for a in range(-7-i, 8+i):
				box(x+a, y+mini(3,absi(a))-int(absi(a)==7+i),1,2,0x471f2a)
			box(x-1,y+5,2,2,0xe26534)
		box(x,10,1,14,0x471f2a)

func roof(x: int, y: int, w: int, rise: int, ridge: int, dark := false) -> void:
	# 아래에서 치켜 올라간 처마와 기와 골, 양쪽 용마루 끝의 치미.
	for i in range(-w, w+1):
		var t := absf(float(i)/w)
		var eave := y - roundi(3*t*t + 8*pow(t,12))
		var k := maxf(0.0, float(absi(i)-ridge)/(w-ridge))
		var top := y-rise + int((rise-10)*pow(k,0.72)) - roundi(5*pow(k,16))
		var tile := posmod(i, 5)
		box(x+i, top, 1, eave-top+4, INK)
		box(x+i, top, 1, eave-top-1, [0x10171c,0x2d2025,0x1e1920,0x10171c,0x10171c][tile] if dark else [0x101d24,0x214044,0x162930,0x10212a,0x14222b][tile])
		for a in range(eave-6,top,-5):
			box(x+i,a,1,1,0x231820 if dark else 0x0f1c23)
			if tile == 1: box(x+i,a+1,1,1,0x5c3430 if dark else 0x366062)
		if tile == 1:
			box(x+i, top, 1, rng.randi_range(2,5), 0x754135 if dark else 0x477474)
		box(x+i, top, 1, 1, 0xda6633 if not dark else 0x833121)
		box(x+i, eave-1, 1, 1, 0x392426 if dark else LIT)
		if tile == 0:
			box(x+i-1, eave, 3, 2, INK)
			box(x+i, eave, 1, 1, GOLD if not dark else CRIMSON)
			box(x+i, eave+2, 2, 2, BRICK)
		if tile == 3 and not dark:
			box(x+i, eave-5, 1, 4, JADE)
	box(x-ridge-2,y-rise-3,ridge*2+5,4,INK)
	box(x-ridge-2,y-rise-3,ridge*2+5,1,GOLD if not dark else CRIMSON)
	for sign_x in [-1,1]:
		for i in 6:
			box(x+sign_x*(ridge+i)-1,y-rise-3-i*i/6,3,4,INK)
			box(x+sign_x*(ridge+i),y-rise-4-i*i/6,1,1,GOLD)
			box(x+sign_x*(w-5+i)-1,y-12-i*i/4,3,4,INK)
			box(x+sign_x*(w-5+i),y-13-i*i/4,1,1,GOLD)
		var corner: int = x+sign_x*(w-7)
		box(corner,y-4,1,6,INK)
		box(corner-1,y+1,3,2,GOLD)
		box(corner-2,y+3,5,1,BRICK)

func pillar(x: int, y: int, h: int) -> void:
	box(x-4,y,9,h,INK)
	box(x-3,y,6,h-3,BRICK)
	box(x-3,y,2,h-3,CRIMSON)
	box(x-4,y+8,9,1,GOLD)
	box(x-4,y+h-7,9,2,0xba5932)
	box(x-5,y+h-3,11,3,0x382932)
	box(x-5,y+h-3,11,1,0xa3654a)
	for i in 3:
		box(x-8+i*2,y+i*2,17-i*4,2,[JADE,0x843022,BRICK][i])
		box(x-6+i*2,y+i*2,2,1,GOLD)

func window(x: int, y: int, w: int, h: int) -> void:
	box(x-2,y-2,w+4,h+4,INK)
	for i in h:
		box(x,y+i,w,1,[0xea5224,0xff922e,0xffce52,0xffed95][i*4/h])
	for i in range(0,w,4):
		box(x+i,y,1,h,BRICK)
	for i in range(2,h,6):
		box(x,y+i,w,1,BRICK)
	box(x-2,y+h,w+4,2,CRIMSON)

func hall() -> void:
	box(-74,63,149,45,BRICK)
	box(-63,40,127,24,INK)
	for x in range(-54,55,12):
		window(x-3,43,7,13)
	roof(0,43,81,27,38)
	box(-74,72,149,35,INK)
	for x in [-56,-32,32,56]:
		window(x-9,77,19,22)
		box(x-10,100,21,4,BRICK)
	for x in [-70,-44,-20,20,44,70]:
		pillar(x,67,41)
	# 법당 안 금빛 후광과 좌불
	disk(0,88,13,0x762b1a)
	disk(0,88,11,0xffc04c)
	disk(0,88,10,0x933c1e)
	disk(0,83,2,INK)
	disk(0,87,4,INK)
	for i in 10:
		box(-4-i/2,90+i,9+i,1,INK)
		if i < 7:
			box(3-i,91+i,1,1,0xb26032)
	box(-11,98,23,3,INK)
	box(-13,101,27,1,GOLD)
	box(-14,103,29,2,BRICK)
	roof(0,66,96,20,54)
	_sign(66)
	for x in [-28,28]:
		box(x,68,1,6,INK)
		box(x-2,73,5,8,0xe83d1c)
		box(x-3,74,7,6,0xff6d21)
		box(x-1,74,2,6,SUN)
		box(x,81,1,4,GOLD)
	for i in 6:
		var w := 29+i*3
		box(-w,108+i*3,w*2+1,3,0x32242a)
		box(-w,108+i*3,w*2+1,1,0xb06849)
		for j in 3:
			box(rng.randi_range(-w,w-6),108+i*3,5,1,0x66413a)
		for side in [-1,1]:
			box(side*w-2,105+i*3,5,6,DARK)
			box(side*w-2,105+i*3,5,1,0xe79758)

func wing(side: int) -> void:
	var x := 147*side
	box(x-64,89,129,36,BRICK)
	for i in range(-50,51,20):
		window(x+i-7,96,15,21)
		pillar(x+i-10,90,32)
	roof(x,90,78,24,38,true)
	for i in 4:
		var a: int = side * rng.randi_range(101,191)
		beam(a,120,a+side*24,84,4,INK)
		beam(a,119,a+side*24,83,1,GOLD)
	box(x-67,122,135,4,INK)
	box(x-67,122,135,1,0xff833d)

func court() -> void:
	box(-384,100,768,440,INK)
	for j in 19:
		for i in range(-15,16):
			var x := i*24 + 12*(j%2)
			var y := 105+j*8
			var t := absf(x/180.0) + absf(y-156)/160
			var ink: int = [0x32282c,0x29242a,0x211e26,0x191923,0x12141b][clampi(int(t*3)+rng.randi_range(-1,0),0,4)]
			box(x,y,23,7,ink)
			if rng.randf()<0.3:
				box(x,y,10,1,0x493037)
	for j in 21:
		var y := 126+j*9
		var w := 31+j/4
		for i in 3:
			var x := -w+i*21
			box(x,y,20,8,[0x443139,0x392c33,0x372a31,0x463338][rng.randi_range(0,3)])
			box(x,y,rng.randi_range(5,20),1,0x735044)
			if rng.randf()<0.35 and i!=1:
				beam(x+3,y,x+7,y+3,1,0x231921)
				beam(x+7,y+3,x+5,y+6,1,0x231921)
	for i in 1800:
		var x := rng.randi_range(-240,240)
		var y := rng.randi_range(109,264)
		if abs(x)<32 and i%4!=0: continue
		box(x,y,rng.randi_range(1,4),1,[0x63382b,0x94512c,0x16111c,INK,DARK][i%5])

func pine(x: int,y: int,side: int, depth: int, size: int) -> void:
	var u := x+side*size/3
	var v := y-size
	beam(x,y,u,v,depth*2,INK)
	beam(x,y,u,v,1,0x85351f)
	for j in 3:
		var a := u+side*(j-1)*size
		var b := v+rng.randi_range(-7,4)
		beam(u,v,a,b,depth,INK)
		if depth>1:
			pine(a,b,side if j>0 else -side,depth-1,size/2)
		else:
			for i in 6:
				box(a+rng.randi_range(-7,3),b+rng.randi_range(-4,3),rng.randi_range(3,12),2,INK)

func paint() -> Texture2D:
	rng.seed = 112
	sky()
	court()
	hall()
	for side in [-1,1]:
		wing(side)
		pine(side*181,151,-side,3,32)
		pine(side*247,161,side,3,41)
		for i in 90:
			var x: int = side*rng.randi_range(124,249)
			var y := rng.randi_range(125,200)
			var w := rng.randi_range(2,13)
			box(x,y,w,4,INK)
			box(x,y,w,1,0x69342a)
		for i in 8:
			var x: int = side*rng.randi_range(134,214)
			var y := rng.randi_range(130,178)
			beam(x,y,x+side*24,y-11,4,INK)
			beam(x,y,x+side*24,y-11,1,0xb44621)
		# 남쪽 행랑과 산문 기둥
		box(33 if side>0 else -352,216,320,144,INK)
		for i in range(63,310,34):
			pillar(i*side,216,58)
		roof(side*187,221,151,23,118,true)
		pillar(side*32,211,36)
		box(side*32-6,207,13,5,DARK)
		box(side*32-6,207,13,1,GOLD)
		for i in range(3):
			box(side*32-3-i,208-i*2,7+i*2,2,BRICK)
		disk(side*32,201,3,INK)
		box(side*32,198,1,2,GOLD)
	# 바닥에 비친 불빛
	for k in 270:
		var x := rng.randi_range(48,135)*(-1 if k%2 else 1)
		var y := rng.randi_range(128,193)
		var w := rng.randi_range(1,5)
		if abs(x)>100 or k%5==0:
			box(x,y,w,1,0x944225 if k%3 else 0xdc7034)
	return ImageTexture.create_from_image(canvas)

# 불꽃의 아래쪽을 가리는 처마 마감재와 불탄 서까래
func foreground() -> Texture2D:
	canvas = Image.create(768,544,false,Image.FORMAT_RGBA8)
	rng.seed = 514
	for side in [-1,1]:
		for x in [1,2]:
			var start: int = 84 if x==1 else 118
			var v: int = 108 if x==1 else 124
			var len_x: int = 29 if x==1 else 81
			beam(start*side,v-2,(start+len_x)*side,v,3,INK)
			for j in range(0,len_x,3):
				var y: int = v+rng.randi_range(-4,1)
				box(side*(start+j),y,3,v+3-y,INK)
				box(side*(start+j),y,2,1,0xfa6627 if j%4==0 else 0x943524)
		for j in range(84,216):
			var i := absf(j-147.0)/78.
			var y := 75 + int(3*i*i)-int(10*pow(i,10))+roundi(sin(j*.14))
			box(j*side,y,1,7,0x12121b if j%4 else 0x432427)
			box(j*side,y+5,1,1,0x662818 if j%4 else 0xbc4e26)
			box(j*side,y,1,1,0x92321c if j%4 else 0xff9739)
			if j%4==0: box(j*side,y+1,1,2,GOLD)
		for j in 7:
			var x: int = side*rng.randi_range(114,196)
			timber(x,125,x+side*rng.randi_range(-30,30),rng.randi_range(95,121),rng.randi_range(2,4))
		# 깨진 기와
		for i in 80:
			var x: int = side*rng.randi_range(125,197)
			var y := rng.randi_range(129,188)
			var w := rng.randi_range(3,7)
			box(x,y,w,3,INK)
			box(x+1,y-1,w-2,1,0x6c3b32 if i%4 else 0xe5642e)
			box(x,y,1,1,0xa13e25)
		for x in [45,66,86,109]:
			for j in 14:
				var a: int = (x+rng.randi_range(-6,6))*side
				var b := rng.randi_range(190,199)
				beam(a,b,a+rng.randi_range(-3,2),b-rng.randi_range(1,7),1,0x17151b)
				box(a,b,2,1,0x712d1e)
		for i in range(41,212):
			var y := 212 - roundi(5*pow(absf(i-187.)/154.,6))
			box(i*side,y,1,5,0x0e1119 if i%5 else 0x482324)
			box(i*side,y,1,1,0x642428 if i%4 else 0xc44824)
		# 산문 곁 소나무
		pine(side*218,227,-side,3,32)
		pine(side*160,268,-side,3,29)
	for z in [[-140,161], [147,174], [-185,191],[187,155]]:
		for j in 4:
			var x: int = z[0]+rng.randi_range(-6,9)
			var y: int = z[1]+rng.randi_range(-4,5)
			timber(x-15,y,x+15,y+rng.randi_range(-12,10),rng.randi_range(2,4))
	for side in [-1,1]:
		for i in range(31,76):
			var e := 43 - roundi(3*pow(i/81.,2)+8*pow(i/81.,12))
			box(side*i,e-2,1,4,INK)
			box(side*i,e-2,1,1,0xff862e if i%4 else SUN)
			if i%5==0: box(side*i,e,1,1,GOLD)
		# 지붕 위의 부러진 들보
		timber(48*side,40,62*side,32,2)
	timber(126,124,103,74,4)
	timber(102,100,149,86,3)
	timber(-160,122,-142,80,3)
	timber(-149,105,-109,91,3)
	for side in [-1,1]:
		var x: int = side * 32
		box(x-4,215,9,28,INK)
		box(x-3,216,7,24,0x63211b)
		box(x-2,216,2,24,CRIMSON)
		for y in [217,236]:
			box(x-4,y,9,2,0xb36933)
			box(x-2,y,3,1,SUN)
		box(x-6,240,13,4,DARK)
		box(x-6,240,13,1,0x805040)
		box(x-7,244,15,2,INK)
		var lantern_x: int = x - 9*side
		box(mini(x,lantern_x)-1,211,12,2,INK)
		box(lantern_x,213,1,3,GOLD)
		box(lantern_x-3,216,7,10,0xc43619)
		box(lantern_x-4,217,9,7,0xee5720)
		box(lantern_x-2,217,5,7,0xff9724)
		box(lantern_x,217,1,7,SUN)
		box(lantern_x-3,225,7,1,GOLD)
		box(lantern_x,226,1,4,CRIMSON)
	# 쓰러진 석탑과 탄 나무 함
	for j in 2:
		var y := 166-j*10
		box(108,y,9,8,0x493d40)
		box(109,y,3,8,0x856455)
		box(105,y-3,15,3,0x292630)
		box(104,y-3,17,1,0xdb8042)
		box(107,y-5,11,2,0x4e4343)
		box(109,y-6,7,1,0xb97645)
		box(112,y+2,3,4,INK)
	box(104,172,17,3,0x524249)
	box(103,175,19,2,INK)
	beam(108,158,115,150,1,INK)
	beam(113,152,118,154,1,INK)
	box(-121,164,18,11,INK)
	box(-120,165,16,8,0x4e2520)
	box(-120,166,16,1,0xbc5528)
	for x in [-118,-108]:
		box(x,165,2,9,INK)
		box(x,166,1,1,GOLD)
	timber(-123,161,-106,156,4)
	return ImageTexture.create_from_image(canvas)

func timber(x: int, y: int, u: int, v: int, w: int) -> void:
	beam(x,y,u,v,w,INK)
	beam(x,y,u,v,1,0x983524)
	for i in 4:
		var k := rng.randf()
		box(roundi(lerpf(x,u,k)),roundi(lerpf(y,v,k)),2,1,0xff7521)


func _sign(y: int) -> void:
	box(-17,y-6,35,13,INK)
	box(-16,y-5,33,11,0xce7931)
	box(-15,y-4,31,9,0x142728)
	# 관음원
	var sign_rows := [
		"1111.1...01110...0110..1",
		"...1.1...10001...1001..1",
		".1.1.11..01110...0110..1",
		"1111.1..1111111.11111011",
		".....1...11111....1....1",
		".1.......1...1...1.....1",
		".11111...11111...1111111"]
	for j in sign_rows.size():
		for i in sign_rows[j].length():
			if sign_rows[j][i] == "1": box(i-12,y-3+j,1,1,SUN)


## 산 쪽에서 보이는 산문. 본당의 기와·현판과 같은 도안을 쓴다.
func mountain_gate() -> Texture2D:
	rng.seed = 23
	box(-27,-24,55,26,0x34191c)
	for i in 12:
		var y := -12 + i*4
		var w := 20 + i/2
		box(-w,y,w*2+1,4,0x261d1d)
		box(-w,y,w*2+1,1,0x88503c if i<5 else 0x614339)
		box(-w+1,y,4+i%4,1,0xf6ae5d)
		box(w-6,y,5,1,0xcf8047)
		box(i*13%31-15,y,1,2,0x321e22)
	for side in [-1,1]:
		pillar(side*28,-23,29)
		var x: int = side*20
		box(x,-23,1,15,GOLD)
		box(x-2,-19,5,8,0xcd331b)
		box(x-3,-18,7,6,0xff6821)
		box(x-1,-18,3,6,SUN)
		box(x-2,-11,5,1,GOLD)
	roof(0,-26,44,17,17)
	_sign(-26)
	return ImageTexture.create_from_image(canvas.get_region(Rect2i(OFFSET-Vector2i(48,54), Vector2i(96,90))))
