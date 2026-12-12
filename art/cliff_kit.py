# HD-2D 벽 꾸러미: 벽 무늬 4가지(한 층 = 32×24), 풀·흙 처마, 벽 밑 부스러기(돌·풀포기)
# - 벽: 둥근 바위 두 줄, 맨 아래 2줄은 지층 띠(층을 셀 수 있게), 칸 경계는 세로 틈(변형끼리 이어 붙어도 이음매가 바위 틈으로 보이게)
#   0 그냥 / 1 금 / 2 이끼 / 3 박힌 회색 돌과 뿌리
# - 처마(64×16): 위 8줄 풀 처마 두 가지, 아래 8줄 흙 턱 두 가지. 투명 바탕
# - 부스러기(24×8): 돌 셋, 풀포기(8×6) 하나
import random, sys
from PIL import Image
DST=sys.argv[1]
hx=lambda c:tuple(int(c.lstrip('#')[i:i+2],16) for i in (0,2,4))+(255,)
C={'b':'#9a6c45','b2':'#7e5636','b3':'#5f3d24','bL':'#b98a5c','bH':'#cfa271','o':'#3d2716',
   'm':'#6f8a3c','mL':'#8aa64a','mD':'#55702e','k':'#2e1c10','s':'#9a988c','sL':'#c2c0b2','sD':'#64625a','r':'#6a4428'}
VW,VH=32,24
def variant(seed,kind):
    im=Image.new('RGBA',(VW,VH),hx(C['b3']));p=im.load();rnd=random.Random(seed)
    def blob(cx,cy,rx,ry):
        for y in range(VH-2):
            for x in range(-6,VW+6):
                dx=(x+.5-cx)/rx;dy=(y+.5-cy)/ry;d=dx*dx+dy*dy
                if d>1 or not(0<=x<VW): continue
                k='o' if d>0.78 else 'bH' if dx+dy<-0.8 else 'bL' if dx+dy<-0.35 else 'b2' if dx+dy>0.5 else 'b'
                if k=='b' and (x*7+y*3+seed)%13==0: k='b2'
                p[x,y]=hx(C[k])
    for row,(cy,ry) in enumerate(((16.5,6),(6.5,6))):   # 아래 줄 먼저, 위 줄이 덮는다
        x=rnd.randint(-3,2) if row==0 else rnd.randint(1,5)
        while x<VW+4:
            rx=rnd.uniform(4.5,7.5);blob(x+rx,cy+rnd.uniform(-1,1),rx,ry+rnd.uniform(-0.5,1));x+=int(2*rx)-2
    for x in range(VW):   # 지층 띠: 층마다 하나
        p[x,VH-2]=hx(C['b3']);p[x,VH-1]=hx(C['o'] if x%5 else C['b3'])
    for y in range(VH):   # 칸 경계는 옅은 틈만(반듯한 줄이 타일처럼 보이지 않게): 바위 사이 짙은 갈색, 군데군데 끊긴다
        if (y*5+seed)%7<4: p[0,y]=hx(C['b3'])
    if kind==1:   # 금
        x=rnd.randint(9,22)
        for y in range(2,VH-3):
            p[x,y]=hx(C['k']);p[min(VW-1,x+1),y]=hx(C['b3'])
            x=max(3,min(VW-4,x+rnd.choice((-1,0,0,1))))
    if kind==2:   # 이끼: 위쪽 바위 꼭대기에
        for y in range(0,9):
            for x in range(2,VW):
                if p[x,y][:3] in (hx(C['bL'])[:3],hx(C['bH'])[:3]) and rnd.random()<0.75-y*0.07:
                    p[x,y]=hx(C['mL'] if y<4 else C['m'])
        for x in range(2,VW,3):
            if rnd.random()<.6:
                for y in range(rnd.randint(1,5)): p[x,y]=hx(C['mD'])
    if kind==3:   # 박힌 회색 돌, 늘어진 뿌리
        cx,cy=rnd.randint(10,22),rnd.randint(9,15)
        for y in range(cy-3,cy+4):
            for x in range(cx-4,cx+5):
                dx=(x-cx)/4.2;dy=(y-cy)/3.2;d=dx*dx+dy*dy
                if d<=1: p[x,y]=hx(C['sD'] if d>0.7 else C['sL'] if dx+dy<-0.3 else C['s'])
        x=rnd.randint(4,8)
        for y in range(0,rnd.randint(9,15)):
            p[x,y]=hx(C['r']);x=max(2,min(VW-2,x+rnd.choice((0,0,1,-1))))
    return im
atlas=Image.new('RGBA',(VW*4,VH))
for k in range(4): atlas.alpha_composite(variant(11+k*7,k),(VW*k,0))
atlas.save(DST+'/cliff-atlas.png')
# ---------- 처마 ----------
G={'g':'#7a9446','g2':'#66803b','g3':'#4f6a2f','gL':'#92ac56','d':'#c3b48c','d2':'#a8996f','d3':'#8f8160'}
fr=Image.new('RGBA',(64,16),(0,0,0,0));fp=fr.load()
for v in range(2):
    rnd=random.Random(40+v);x0=v*32
    for x in range(32):   # 풀 처마: 윗줄은 풀빛, 아래로 풀잎이 들쭉날쭉 늘어진다
        n=2+rnd.choice((0,1,1,2,2,3,4,5,6)) if rnd.random()<.9 else 2
        for y in range(n):
            fp[x0+x,y]=hx(G['gL'] if y==0 else G['g'] if y<2 else G['g2'] if y<n-1 else G['g3'])
    for x in range(32):   # 흙 턱: 한두 줄 황토, 부스러지는 끝
        n=1+(rnd.random()<.6)+(rnd.random()<.25)
        for y in range(n): fp[x0+x,8+y]=hx(G['d'] if y==0 else G['d2'] if y<n-1 else G['d3'])
fr.save(DST+'/cliff-fringe.png')
# ---------- 부스러기 ----------
db=Image.new('RGBA',(32,8),(0,0,0,0));dp=db.load()
for i,(w,h) in enumerate(((7,5),(5,4),(8,6))):
    cx,cy=i*8+4,8-h/2-0.5
    for y in range(8):
        for x in range(i*8,i*8+8):
            dx=(x+.5-cx)/(w/2);dy=(y+.5-cy)/(h/2);d=dx*dx+dy*dy
            if d<=1: dp[x,y]=hx('#4e4c46' if d>0.72 else '#b6b4a6' if dx+dy<-0.3 else '#8a887c')
for x,y,c in [(26,7,'g3'),(27,6,'g2'),(28,7,'g3'),(28,5,'g'),(29,6,'g2'),(30,7,'g3'),(25,6,'g2'),(29,4,'gL')]: dp[x,y]=hx(G[c])
db.save(DST+'/cliff-debris.png');print('ok')
