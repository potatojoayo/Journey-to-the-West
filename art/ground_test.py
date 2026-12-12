# 바닥 시험: 풀과 흙만. 참고 화면처럼 연한 흙바닥 위에 올리브빛 풀밭이 들쭉날쭉한 경계로 덮인다.
# 풀·흙은 둘 다 걸을 수 있는 땅이라 경계가 칸을 따르지 않아도 된다(물·독물처럼 규칙이 있는 바닥만 칸을 따른다).
import math, random, sys
exec(open(__file__.replace('ground_test.py','bg_common.py'),encoding='utf-8').read())
import os
W,H=int(os.environ.get('GW',384)),int(os.environ.get('GH',224))   # 기본: 16픽셀 타일 24×14 = 전투 칸(32) 12×7
OUT=os.environ.get('GOUT','ground-test')
KS=W/384   # 크기가 달라도 풀 덩이 크기가 같게 잡음 칸 수를 늘린다
C={'d':'#c3b48c','d2':'#b9aa82','d3':'#a8996f','dL':'#ccbe96','sp':'#9e9070',
   'g':'#7a9446','gL':'#86a04e','gH':'#a2ba64','g2':'#67823c','g3':'#557034','g4':'#41582a'}
T=lambda k:hx(C[k])+(255,)
img=Image.new('RGBA',(W,H),T('d'));p=img.load()
rnd=random.Random(11)
# ---------- 어디가 풀인가: 부드러운 잡음 + 가장자리 픽셀 다듬기 ----------
nb=noise(W,H,max(2,round(5*KS)),21,4);nm=noise(W,H,max(4,round(11*KS)),8,2);nf=noise(W,H,max(8,round(26*KS)),5,2)
grass=[[nb[y][x]*0.68+nm[y][x]*0.22+nf[y][x]*0.10>0.5 for x in range(W)] for y in range(H)]
for _ in range(2):   # 외톨이 픽셀 없애기(다수결)
    g2=[[False]*W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            s=sum(grass[(y+b)%H][(x+a)%W] for a in (-1,0,1) for b in (-1,0,1))
            g2[y][x]=s>=5
    grass=g2
G=lambda x,y:0<=x<W and 0<=y<H and grass[y][x]
# ---------- 흙: 큰 덩이로 두 단, 경계는 바둑 디더, 작은 점과 자갈 ----------
nd=noise(W,H,max(3,round(6*KS)),33,3)
for y in range(H):
    for x in range(W):
        v=nd[y][x]
        k='d2' if v<0.40 else 'dL' if v>0.66 else 'd'
        if 0.38<v<0.42 or 0.64<v<0.68: k=k if (x+y)%2 else 'd'
        p[x,y]=T(k)
for _ in range(int(120*KS*KS)):
    x,y=rnd.randrange(W),rnd.randrange(H);p[x,y]=T('sp' if rnd.random()<.6 else 'dL')
for _ in range(int(14*KS*KS)):   # 자갈
    x,y=rnd.randrange(2,W-3),rnd.randrange(2,H-3)
    p[x,y]=hx('#a99d84')+(255,);p[x+1,y]=hx('#8b806a')+(255,);p[x,y+1]=hx('#7a6f5a')+(255,);p[x+1,y+1]=hx('#6a604c')+(255,);p[x,y-1]=hx('#cfc6ae')+(255,)
# ---------- 풀: 세 단 덩이, 안쪽 덩이 무늬, 가장자리 ----------
ng=noise(W,H,max(4,round(8*KS)),41,3)
for y in range(H):
    for x in range(W):
        if not grass[y][x]: continue
        v=ng[y][x]
        k='g2' if v<0.36 else 'gL' if v>0.68 else 'g'
        if 0.34<v<0.38 or 0.66<v<0.70: k=k if (x+y)%2 else 'g'
        p[x,y]=T(k)
STAMPS=[
 ['.HL.','LGGL','gGGg','.gg.'],
 ['..HL..','.LGGL.','LGGGGL','gGggGg','.g..g.'],
 ['.L.','HGL','gGg'],
 ['.HL.L.','LGGLGL','gGGgGg','.ggdg.'],
]
SP={'H':'gH','L':'gL','G':'g','g':'g2','d':'g3'}
def clump(x,y):
    st=rnd.choice(STAMPS);fl=rnd.random()<.5
    for j,row in enumerate(st):
        for i,ch in enumerate(row):
            if ch=='.': continue
            xx=x+((len(row)-1-i) if fl else i);yy=y+j
            if G(xx,yy) and G(xx,yy+2): p[xx,yy]=T(SP[ch])
cn=noise(W,H,max(4,round(9*KS)),77,2)
for y in range(1,H-6,4):          # 잎 덩이를 엇갈린 격자로 촘촘히(흔들어서)
    for x in range((y//4)%2*3,W-7,6):
        xx,yy=x+rnd.randrange(-2,3),y+rnd.randrange(-1,2)
        if G(xx,yy) and rnd.random()<(0.55+0.4*cn[min(H-1,yy)][min(W-1,xx)]): clump(xx,yy)
# 가장자리: 풀 바깥 한 줄은 짙게, 위쪽 가장자리는 밝은 테, 흙 쪽으로 풀잎이 삐죽
for y in range(H):
    for x in range(W):
        if not grass[y][x]: continue
        out=[not G(x+a,y+b) for a,b in ((1,0),(-1,0),(0,1),(0,-1))]
        if any(out):
            p[x,y]=T('g2')
            if out[3] and not out[2]: p[x,y]=T('gH')     # 위가 흙이면 빛 받는 테
for y in range(H):
    for x in range(W):
        if grass[y][x] or rnd.random()>0.32: continue
        for a,b in ((0,-1),(1,0),(-1,0),(0,1)):
            if G(x+a,y+b):
                p[x,y]=T('g2');
                if rnd.random()<.4 and not G(x-a,y-b) and 0<=x-a<W and 0<=y-b<H: p[x-a,y-b]=T('g3')
                break
# 흙 위 그림자: 풀 아래쪽 1~2픽셀
for y in range(H):
    for x in range(W):
        if grass[y][x]: continue
        if G(x,y-1) and p[x,y][:3]!=hx(C['g2']) and p[x,y][:3]!=hx(C['g3']): p[x,y]=T('d3') if x%3 else T('d2')
        elif G(x,y-2) and not G(x,y-1) and (x%2==0): p[x,y]=T('d2')
# ---------- 큰 풀포기(고사리) 몇 개 ----------
FERN=['....g....','.g..g..g.','..g.G.g..','g.gGGGg.g','.gGGHGGg.','..gGGGg..','...ddd...']
FP={'g':'g2','G':'g','H':'gH','d':'g4'}
for _ in range(int(7*KS*KS)):
    x,y=rnd.randrange(6,W-10),rnd.randrange(8,H-8)
    if all(G(x+i,y+j) for i in (0,8) for j in (0,6)):
        for j,row in enumerate(FERN):
            for i,ch in enumerate(row):
                if ch!='.': p[x+i,y+j]=T(FP[ch])
# ---------- 작은 꽃 ----------
for _ in range(int(30*KS*KS)):
    x,y=rnd.randrange(2,W-2),rnd.randrange(2,H-2)
    if G(x,y) and G(x+1,y) and G(x,y+1):
        col=rnd.choice(['#f4efe0','#f0d27a','#e9a7b8']);p[x,y]=hx(col)+(255,);p[x+1,y]=hx('#cfc6ae' if col=='#f4efe0' else col)+(255,)
img.save(DST+'/'+OUT+'-1x.png')
# ---------- 보기: 그대로 / 전투 칸(32) / 이동 범위 얹기 ----------
S=3
def big(im): return im.resize((W*S,H*S),Image.NEAREST)
a=big(img)
gridded=img.copy();ov=Image.new('RGBA',img.size,(0,0,0,0));od=ImageDraw.Draw(ov)
for x in range(32,W,32): od.line([x,0,x,H],fill=(30,40,20,50))
for y in range(32,H,32): od.line([0,y,W,y],fill=(30,40,20,50))
cells={(r,c) for r in range(2,6) for c in range(3,9) if abs(r-4)+abs(c-6)<=3}
for (r,c) in cells: od.rectangle([c*32+1,r*32+1,c*32+30,r*32+30],fill=(70,150,255,80))
for (r,c) in cells:
    x0,y0=c*32+1,r*32+1
    if (r-1,c) not in cells: od.line([x0,y0,x0+29,y0],fill=(170,220,255,255))
    if (r+1,c) not in cells: od.line([x0,y0+29,x0+29,y0+29],fill=(170,220,255,255))
    if (r,c-1) not in cells: od.line([x0,y0,x0,y0+29],fill=(170,220,255,255))
    if (r,c+1) not in cells: od.line([x0+29,y0,x0+29,y0+29],fill=(170,220,255,255))
gridded.alpha_composite(ov);b=big(gridded)
sheet=Image.new('RGBA',(a.width,a.height*2+10),(24,22,26,255));sheet.alpha_composite(a,(0,0));sheet.alpha_composite(b,(0,a.height+10))
sheet.save(DST+'/'+OUT+'.png');print('ok',img.size,sheet.size)
