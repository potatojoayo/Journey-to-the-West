# 손오공 도트 한 장(32×40). 칸을 하나씩 찍고, 바깥 테두리는 자동으로 두른다
from PIL import Image
W,H=32,40
PAL={
 'K':'#2b1b16','F':'#c4843a','f':'#8f5a26','L':'#e2ac62','S':'#e8b48a','s':'#c4865e',
 'E':'#1b1212','G':'#f7c531','Y':'#f4c542','y':'#b8891d','R':'#b9362b','r':'#7e2219','H':'#dd5a3e',
 'C':'#2e6470','c':'#1d434c','T':'#e3a23a','t':'#b97a22','D':'#5a4233','d':'#3b2b22',
 'B':'#2d2420','b':'#4a3c34','P':'#a8262c','p':'#6d161b','Q':'#d6473f','V':'#efe2c4','W':'#f3dcb8',
}
g=[[None]*W for _ in range(H)]
def put(x,y,c):
    if 0<=x<W and 0<=y<H: g[y][x]=c
def rect(x0,y0,x1,y1,c):
    for y in range(y0,y1+1):
        for x in range(x0,x1+1): put(x,y,c)
# 꼬리(몸 뒤)
for (x,y) in [(10,31),(9,31),(8,30),(7,29),(6,28),(5,27),(5,26),(5,25),(5,24),(6,23),(7,22),(8,22),(9,22)]:
    put(x,y,'F');put(x,y+1,'f')
put(9,21,'F');put(10,21,'L')
# 여의봉(세로, 오른손에 쥔다)
for y in range(6,35): put(25,y,'Q' if y<12 else 'P'); put(26,y,'p')
for y in range(3,6): rect(24,y,27,y,'Y'); put(27,y,'y')
for y in range(35,38): rect(24,y,27,y,'Y'); put(27,y,'y')
# 다리·보운리(검은 신)
rect(12,31,14,33,'D');put(14,31,'d');put(14,32,'d');put(14,33,'d')
rect(17,31,19,33,'D');put(19,31,'d');put(19,32,'d');put(19,33,'d')
rect(11,34,14,36,'B');rect(17,34,20,36,'B');rect(12,34,13,34,'b');rect(18,34,19,34,'b')
# 호피 치마
for y,(a,b) in {26:(11,20),27:(10,21),28:(10,21),29:(9,22),30:(9,22)}.items():
    rect(a,y,b,y,'T')
    for x in range(b-2,b+1): put(x,y,'t')
for x in range(10,22,2): put(x,31,'T')
for (x,y) in [(12,27),(13,28),(13,29),(16,28),(16,29),(17,30),(20,27),(20,28),(10,30),(19,30)]: put(x,y,'K')
# 몸통(붉은 옷)
rect(12,17,19,17,'R');rect(11,18,20,25,'R')
for y in range(18,26): put(19,y,'r');put(20,y,'r')
for y in range(18,23): put(11,y,'H')
rect(14,17,17,17,'V');rect(15,18,16,18,'V')
rect(11,24,20,25,'C');put(19,24,'c');put(20,24,'c');put(19,25,'c');put(20,25,'c')
put(13,26,'C');put(13,27,'c')
# 왼팔(늘어뜨림)
for y in range(18,24): put(9,y,'H'); put(10,y,'r')
for y in range(24,26): put(9,y,'F'); put(10,y,'f')
rect(9,26,10,27,'S');put(10,27,'s')
# 오른팔(봉을 쥔다)
for y in range(18,21): put(21,y,'R'); put(22,y,'r')
rect(22,21,23,22,'F');put(23,22,'f')
rect(24,21,27,22,'S');put(27,22,'s');put(24,23,'s');put(25,23,'s')
# 머리(털)
cx,cy,r=15.5,9.5,6.6
for y in range(2,18):
    for x in range(6,26):
        if ((x-cx)/r)**2+((y-cy)/r)**2<=1:
            c='F'
            if x-cx>3.2 or y-cy>4.2: c='f'
            if x-cx<-2.5 and y-cy<-2.5: c='L'
            put(x,y,c)
for (x,y) in [(13,2),(15,1),(16,1),(16,2),(18,2),(12,3)]: put(x,y,'F')
put(15,1,'L')
# 귀
rect(7,9,8,11,'F');put(8,10,'S');put(7,10,'s')
rect(23,9,24,11,'f');put(23,10,'S');put(24,10,'s')
# 긴고아(금테)
for x in range(10,22): put(x,6,'Y'); put(x,7,'y')
put(15,6,'L');put(16,6,'L')
# 얼굴(하트 모양 살갗, 봉 쪽으로 살짝 돌았다: 오른쪽으로 1칸)
face={8:[(13,15),(17,19)],9:[(12,20)],10:[(12,20)],11:[(12,20)],12:[(13,19)],13:[(13,19)],14:[(14,19)],15:[(15,18)]}
for y,segs in face.items():
    for a,b in segs:
        for x in range(a,b+1): put(x,y,'S')
# 눈두덩(어둡게)과 눈썹 뼈
for x in (13,14,15,17,18,19): put(x,9,'f')
for x in (12,16,20): put(x,9,'s')
# 화안금정(금빛 눈, 검은 눈동자가 봉 쪽)
for (x,y,c) in [(13,10,'s'),(14,10,'G'),(15,10,'E'),(14,11,'G'),(15,11,'E'),(17,10,'G'),(18,10,'E'),(17,11,'G'),(18,11,'E'),(19,10,'s')]: put(x,y,c)
put(16,10,'s');put(16,11,'s')
# 주둥이: 밝고 튀어나온 아래 얼굴, 콧구멍 둘, 씩 웃는 입
for x in range(14,19): put(x,12,'W')
for x in range(14,19): put(x,13,'W')
put(13,12,'s');put(19,12,'s');put(13,13,'s');put(19,13,'s')
put(16,12,'E');put(17,12,'E')
for (x,y) in [(14,14),(15,14),(16,14),(17,14),(18,14),(19,13)]: put(x,y,'K')
put(15,15,'s');put(16,15,'s');put(17,15,'s')
# 볼 털(구레나룻)
for (x,y,c) in [(10,12,'F'),(11,12,'L'),(10,13,'F'),(11,13,'F'),(11,14,'F'),(12,14,'F'),(9,13,'L'),(21,12,'f'),(21,13,'f'),(20,14,'f'),(22,13,'f')]: put(x,y,c)
# 다듬기: 금색 소맷부리, 다리 감개, 봉 끝 빛, 옷 주름
put(9,23,'Y');put(10,23,'y');put(21,20,'Y');put(22,20,'y')
for x in (12,13):put(x,32,'V')
put(14,32,'s')
for x in (17,18):put(x,32,'V')
put(19,32,'s')
put(24,3,'L');put(24,35,'L')
for y in (20,21,22):put(16,y,'r')
put(17,19,'r')
# 바깥 테두리
out=[row[:] for row in g]
for y in range(H):
    for x in range(W):
        if g[y][x] is None and any(0<=x+dx<W and 0<=y+dy<H and g[y+dy][x+dx] not in (None,) for dx,dy in ((1,0),(-1,0),(0,1),(0,-1))):
            out[y][x]='K'
im=Image.new('RGBA',(W,H),(0,0,0,0))
for y in range(H):
    for x in range(W):
        c=out[y][x]
        if c: im.putpixel((x,y),Image.new('RGB',(1,1),PAL[c]).getpixel((0,0))+(255,))
import sys
dst=sys.argv[1]
im.save(dst+'/wukong.png')
# 미리보기: 8배, 바닥 칸과 그림자 위에
S=8;bg=Image.new('RGBA',(W*S+64,H*S+64),'#d8cdb9')
from PIL import ImageDraw
d=ImageDraw.Draw(bg)
d.ellipse([32+9*S,32+35*S,32+23*S,32+39*S],fill=(60,45,35,110))
big=im.resize((W*S,H*S),Image.NEAREST)
bg.alpha_composite(big,(32,32))
# 실제 크기(1배·3배)도 옆에
sheet=Image.new('RGBA',(bg.width+200,bg.height),'#d8cdb9');sheet.alpha_composite(bg,(0,0))
sheet.alpha_composite(im,(bg.width+20,40));sheet.alpha_composite(im.resize((W*3,H*3),Image.NEAREST),(bg.width+70,40))
sheet.save(dst+'/wukong-preview.png')
print('ok')
