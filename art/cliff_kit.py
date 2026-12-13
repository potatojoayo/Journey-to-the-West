# HD-2D 벽 꾸러미: 벽 무늬 4가지(한 층 = 32×24), 풀·흙 처마, 벽 밑 부스러기(돌·풀포기)
# - 벽: 세로 바위 기둥 다발(원통 명암, 층마다 둥근 머리), 맨 아래 2줄은 지층 띠(층을 셀 수 있게). 노멀맵도 함께 뽑는다
#   0 그냥 / 1 깨진 금 / 2 이끼 / 3 늘어진 덩굴
# - 처마(64×16): 위 8줄 풀 처마 두 가지, 아래 8줄 흙 턱 두 가지. 투명 바탕
# - 부스러기(24×8): 돌 셋, 풀포기(8×6) 하나
import random, sys
from PIL import Image
DST=sys.argv[1]
hx=lambda c:tuple(int(c.lstrip('#')[i:i+2],16) for i in (0,2,4))+(255,)
C={'b':'#9a6c45','b2':'#7e5636','b3':'#5f3d24','bL':'#b98a5c','bH':'#cfa271','o':'#3d2716',
   'm':'#6f8a3c','mL':'#8aa64a','mD':'#55702e','k':'#2e1c10','s':'#9a988c','sL':'#c2c0b2','sD':'#64625a','r':'#6a4428'}
VW,VH=32,24
# Sea of Stars식 세로 바위 기둥: 기둥마다 원통처럼 왼쪽 위가 밝고 오른쪽이 어둡다. 층마다 둥근 머리가 있어 층이 쌓인 기둥으로 보인다.
P={'H':'#e2bf93','L':'#cfa173','B':'#b5845a','S':'#946540','D':'#6f4a2d','O':'#4a2e1b'}
def variant(seed,kind):
    """한 층(32×24) 무늬와 높이 지도(0~1)를 함께 만든다. 높이 지도로 노멀맵을 뽑는다"""
    im=Image.new('RGBA',(VW,VH),hx(P['O']));p=im.load();rnd=random.Random(seed)
    hgt=[[0.0]*VW for _ in range(VH)]
    x=0
    while x<VW:   # 기둥: 폭 6~10, 위아래로 둥근 바위 덩이 1~3개를 쌓는다
        w=rnd.randint(6,10) if VW-x>11 else VW-x
        y=rnd.randint(0,2);bot=VH-2
        while y<bot-2:
            lh=min(bot-y,rnd.randint(6,12)) if bot-y>14 else bot-y
            x0=x+rnd.randint(0,1);x1=x+w-1-rnd.randint(0,1);y0,y1=y,y+lh-1
            for yy in range(y0,y1+1):
                for xx in range(x0,x1+1):
                    cx=min(xx-x0,x1-xx);cy=min(yy-y0,y1-yy)
                    if cx<2 and cy<2 and (2-cx)**2+(2-cy)**2>5: continue   # 둥근 모서리
                    t=(xx-x0+.5)/(x1-x0+1);sv=(yy-y0+.5)/(y1-y0+1)
                    ph=max(0.0,1-(2*t-1)**2)**0.5;pv=max(0.0,1-(2*sv-1)**4)**0.5
                    hgt[yy][xx]=ph*pv
                    edge=(xx in (x0,x1)) or yy==y1 or (cx<2 and cy<2)
                    if edge: k='O' if (yy==y1 or xx==x1) else 'D'
                    elif sv<0.18: k='H' if t<0.7 else 'L'
                    elif t<0.3: k='H' if sv<0.55 else 'L'
                    elif t<0.42: k='L'
                    elif t<0.7: k='B' if sv<0.82 else 'S'
                    elif t<0.86: k='S'
                    else: k='D'
                    if k=='B' and (xx*7+yy*5+seed)%11==0: k='S'
                    p[xx,yy]=hx(P[k])
            y+=lh+rnd.randint(0,1)
        x+=w
    for xx in range(VW):   # 지층 띠: 층마다 하나
        p[xx,VH-2]=hx(P['D']);p[xx,VH-1]=hx(P['O'] if xx%4 else P['D']);hgt[VH-2][xx]=0.15;hgt[VH-1][xx]=0.05
    if kind==1:   # 기둥 하나가 가로로 깨진 금
        y=rnd.randint(8,16)
        for xx in range(rnd.randint(3,10),rnd.randint(16,28)):
            p[xx,y]=hx(P['O']);hgt[y][xx]=0.1
            if rnd.random()<.3: y=max(5,min(VH-4,y+rnd.choice((-1,1))))
    if kind==2:   # 이끼: 기둥 머리 위에
        for yy in range(0,7):
            for xx in range(VW):
                if hgt[yy][xx]>0.45 and rnd.random()<0.8-yy*0.11:
                    p[xx,yy]=hx(C['mL'] if yy<3 else C['m'])
    if kind==3:   # 늘어진 덩굴
        for _ in range(2):
            xx=rnd.randint(3,VW-4)
            for yy in range(0,rnd.randint(10,20)):
                if yy%2==0 or rnd.random()<.5: p[xx,yy]=hx(C['mD'] if yy%3 else C['m']);hgt[yy][xx]=max(hgt[yy][xx],0.8)
                if rnd.random()<.25: xx=max(1,min(VW-2,xx+rnd.choice((-1,1))))
    return im,hgt
def normal_map(hgt,strength=2.2):
    """높이 지도 → 노멀맵(OpenGL식: 초록이 위). 가로는 이 무늬 안에서 감싼다"""
    nm=Image.new('RGBA',(VW,VH));q=nm.load()
    for y in range(VH):
        for x in range(VW):
            gx=hgt[y][(x+1)%VW]-hgt[y][(x-1)%VW]
            gy=hgt[min(VH-1,y+1)][x]-hgt[max(0,y-1)][x]
            nx,ny,nz=-gx*strength,gy*strength,1.0
            l=(nx*nx+ny*ny+nz*nz)**0.5
            q[x,y]=(int((nx/l*0.5+0.5)*255),int((ny/l*0.5+0.5)*255),int((nz/l*0.5+0.5)*255),255)
    return nm
atlas=Image.new('RGBA',(VW*4,VH));natlas=Image.new('RGBA',(VW*4,VH))
for k in range(4):
    im,h=variant(11+k*7,k);atlas.alpha_composite(im,(VW*k,0));natlas.alpha_composite(normal_map(h),(VW*k,0))
atlas.save(DST+'/cliff-atlas.png');natlas.save(DST+'/cliff-atlas-normal.png')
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
