# HD-2D 시안용 벼랑 옆면 텍스처(32×16, 한 층 높이): 흙빛 바위 덩이, 위쪽은 풀 처마 그림자, 가로로 이어 붙는다
import random, math, sys
from PIL import Image
DST=sys.argv[1]
W,H=32,16
C={'b':'#8e6440','b2':'#74502f','b3':'#573a22','bL':'#a97c52','o':'#3a2616'}
hx=lambda c:tuple(int(c.lstrip('#')[i:i+2],16) for i in (0,2,4))+(255,)
im=Image.new('RGBA',(W,H),hx(C['b3']));p=im.load();rnd=random.Random(5)
def blob(cx,cy,rx,ry):
    for y in range(H):
        for x in range(-4,W+4):
            dx=(x+.5-cx)/rx;dy=(y+.5-cy)/ry;d=dx*dx+dy*dy
            if d>1: continue
            k='o' if d>0.8 else 'bL' if dx+dy<-0.5 else 'b2' if dx+dy>0.5 else 'b'
            p[x%W,y]=hx(C[k])
x=0
while x<W:   # 가로로 이어지게 W에서 감싼다
    rx=rnd.uniform(4,6.5);blob(x+rx,8+rnd.uniform(-1,1),rx,6.5);x+=int(2*rx)-1
for x in range(W):   # 윗날: 풀 처마 아래 짙은 그늘
    p[x,0]=hx('#2e4a22');p[x,1]=hx(C['o'])
im.save(DST+'/cliff-side.png');print('ok',im.size)
