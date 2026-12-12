# 손오공 48×48(한 칸) 도트: wukong_hd.py(48×64)의 모양을 그대로 쓰고 세로만 줄인다. 머리는 조금, 몸은 많이 줄여 두 등신으로.
# 원래 48×64 좌표로 모양을 정의하고, 칸마다 원래 좌표로 되돌려 재 본다(Yi). 손으로 찍는 점은 Yf로 옮긴다.
# 원본 설명: 모양마다 부피(법선)를 주고 왼쪽 위 빛으로 5단 음영, 부품끼리 그림자, 색 테두리. 눈·입·무늬는 손으로
import math, sys
from PIL import Image, ImageDraw
W,H=48,48
HA,HB,Y0,HY=0.92,0.578,1.0,24   # 머리(0~24) 배율, 몸(24~) 배율
def Yf(y): return Y0+y*HA if y<=HY else Y0+HY*HA+(y-HY)*HB
def Yi(yp):
    k=Y0+HY*HA
    return (yp-Y0)/HA if yp<=k else HY+(yp-k)/HB
def hx(c): c=c.lstrip('#'); return tuple(int(c[i:i+2],16) for i in (0,2,4))
R={ # 어두움 → 밝음 5단(그림자는 보랏빛 쪽, 빛은 노란빛 쪽으로)
 'fur':['#3d2219','#6e3d22','#a8652d','#d4914a','#f2c47e'],
 'skin':['#5e3029','#94523f','#c98065','#e8aa86','#f8d4b2'],
 'robe':['#35111d','#651a25','#a52b2b','#d04c39','#ee8657'],
 'gold':['#4e3010','#8a5c18','#c9932a','#f0c64a','#fff0a6'],
 'sash':['#0f2229','#1b3c47','#2b5f6b','#478b90','#8cc5bd'],
 'tiger':['#4e2c12','#8f561c','#d38c2c','#f0b548','#fbe08c'],
 'cream':['#5e4e40','#9c8670','#d2bea0','#ecdcc0','#fff6e4'],
 'boot':['#0e0c12','#1d1820','#332a32','#52454b','#7a6a6c'],
 'pants':['#2a1a1e','#4a2c2a','#6e4234','#94603f','#b88456'],
 'staff':['#2e0b12','#5e1820','#9c242a','#cc433a','#ee7a62'],
}
L=(-0.52,-0.62,0.58); n=math.sqrt(sum(v*v for v in L)); L=tuple(v/n for v in L)
part=[[None]*W for _ in range(H)]; nrm=[[None]*W for _ in range(H)]; zb=[[-1]*W for _ in range(H)]
mat={}; ZS={}
def setpx(x,y,pid,z,nv):
    if 0<=x<W and 0<=y<H and z>=zb[y][x]:
        zb[y][x]=z; part[y][x]=pid; nrm[y][x]=nv
def ellipse(pid,m,z,cx,cy,rx,ry,flat=1.0):
    mat[pid]=m;ZS[pid]=z
    for y in range(H):
        for x in range(W):
            dx=(x+.5-cx)/rx; dy=(Yi(y+.5)-cy)/ry; d=dx*dx+dy*dy
            if d<=1: setpx(x,y,pid,z,(dx*flat,dy*flat,math.sqrt(max(0,1-d*flat*flat))))
def capsule(pid,m,z,pts,r):
    mat[pid]=m;ZS[pid]=z
    for y in range(H):
        for x in range(W):
            px,py=x+.5,Yi(y+.5);best=None
            for (ax,ay),(bx,by) in zip(pts,pts[1:]):
                vx,vy=bx-ax,by-ay;t=max(0,min(1,((px-ax)*vx+(py-ay)*vy)/(vx*vx+vy*vy or 1)))
                qx,qy=ax+t*vx,ay+t*vy;dd=math.hypot(px-qx,py-qy)
                if best is None or dd<best[0]: best=(dd,px-qx,py-qy)
            if best[0]<=r:
                nx,ny=best[1]/r,best[2]/r;setpx(x,y,pid,z,(nx,ny,math.sqrt(max(0,1-nx*nx-ny*ny))))
def poly(pid,m,z,P,bulge=1.0):
    mat[pid]=m;ZS[pid]=z
    ys=[p[1] for p in P];y0,y1=min(ys),max(ys)
    for y in range(H):
        py=Yi(y+.5)
        xs=[]
        for (ax,ay),(bx,by) in zip(P,P[1:]+P[:1]):
            if (ay<=py<by) or (by<=py<ay): xs.append(ax+(py-ay)*(bx-ax)/(by-ay))
        xs.sort()
        for a,b in zip(xs[::2],xs[1::2]):
            c=(a+b)/2;hw=max(.5,(b-a)/2)
            for x in range(W):
                px=x+.5
                if a<=px<=b:
                    nx=(px-c)/hw*bulge;ny=0.35*((py-y0)/(y1-y0+1e-9)*2-1)
                    setpx(x,y,pid,z,(nx,ny,math.sqrt(max(0.05,1-nx*nx-ny*ny))))
# ---------- 모양(뒤 → 앞) ----------
capsule('tail','fur',1,[(15,49),(10,50),(6,48),(4.5,44),(5.5,39.5),(8.5,37.5),(11,38.5)],1.7)
ellipse('tailtip','fur',1,11.5,38.6,2.1,1.8)
capsule('armB','robe',2,[(15.5,27.5),(12,35.5)],2.6)            # 뒤쪽 팔(소매)
capsule('armB2','fur',2,[(12,36.5),(11.3,43)],1.8)          # 털 난 아래팔
ellipse('handB','skin',2,11.3,44.6,2.2,2.1)
capsule('legB','pants',3,[(19,50),(18.5,57.5)],2.4)
poly('bootB','boot',3,[(15.5,57),(21.5,57),(22,61.5),(14.5,61.5)])
capsule('legF','pants',4,[(26,50),(27,57.5)],2.5)
poly('bootF','boot',4,[(24.5,57),(30,57),(31.5,61.5),(24,61.5)])
poly('robe','robe',5,[(14.5,24.5),(30.5,24.5),(30.5,41),(15.5,41)],0.95)
poly('skirt','tiger',6,[(14,41.5),(31.5,41.5),(33.5,51.5),(11.5,52)],0.9)
poly('sash','sash',7,[(14.5,39),(31,39),(31,42.3),(14.5,42.3)],0.95)
capsule('sashend1','sash',7,[(17,42),(15.5,46),(14,49.5)],1.2)
capsule('sashend2','sash',7,[(18.5,42),(18.2,46.5),(17.2,50.5)],1.1)
ellipse('knot','sash',8,17.6,41.6,1.9,1.7)
capsule('staff','staff',8,[(39.3,6),(35.2,60)],1.6)
poly('capT','gold',9,[(36.8,1.5),(41.6,1.5),(41.2,7.5),(37.2,7.5)],0.95)
poly('capB','gold',9,[(32.8,56.5),(37.4,56.5),(37.2,62.5),(32.9,62.5)],0.95)
capsule('armF','robe',9,[(30,27.5),(34,34.5)],2.6)          # 앞쪽 팔(소매)
capsule('armF2','fur',9,[(34,34.8),(36,36.6)],1.8)
ellipse('handF','skin',10,37.4,37.2,2.6,2.3)              # 봉을 쥔 손
ellipse('earB','fur',10,12.6,16.2,2.9,3.3)
ellipse('earF','fur',10,32.2,16.4,1.7,2.9)
ellipse('head','fur',11,22.5,15,9.4,9.2)
for i,(x0,y0,x1,y1,x2,y2) in enumerate([(16.5,8.2,13.6,5.6,19.6,6.6),(19.5,6.4,20.4,3.4,24,6),(23.6,6,27.8,4.6,27.6,7.8)]):
    poly('tuft%d'%i,'fur',12,[(x0,y0),(x1,y1),(x2,y2)],0.6)
ellipse('lobeL','skin',13,19.7,16.6,3.3,2.8)
ellipse('lobeR','skin',13,25.9,16.6,3.1,2.8)
ellipse('muzzle','skin',13,23.4,20.4,4.3,3.3)
# ---------- 음영 ----------
SHIFT={'muz2':0,'tailtip':1}
idx=[[None]*W for _ in range(H)]
for y in range(H):
    for x in range(W):
        p=part[y][x]
        if not p: continue
        nx,ny,nz=nrm[y][x];v=nx*L[0]+ny*L[1]+nz*L[2]
        i=1 if v<0.1 else 2 if v<0.42 else 3 if v<0.72 else 4
        i=min(4,i+SHIFT.get(p,0))
        # 앞 부품이 빛 쪽(왼쪽 위)에 있으면 그림자가 진다
        for (ox,oy) in ((-1,-1),(-1,-2),(0,-2)):
            qx,qy=x+ox,y+oy
            if 0<=qx<W and 0<=qy<H and part[qy][qx] and ZS[part[qy][qx]]>ZS[p]+0 and mat[part[qy][qx]]!=mat[p]:
                i=max(0,i-1);break
        idx[y][x]=i
# 털 결: 밝은 곳에 짧은 빛살, 어두운 곳에 결
for y in range(H):
    for x in range(W):
        p=part[y][x]
        if p and mat[p]=='fur' and idx[y][x] is not None:
            if idx[y][x]==3 and (x*2+y*3)%7==0: idx[y][x]=4
            elif idx[y][x]==2 and (x*3+y)%8==0: idx[y][x]=1
img=[[None]*W for _ in range(H)]
for y in range(H):
    for x in range(W):
        p=part[y][x]
        if p: img[y][x]=R[mat[p]][idx[y][x]]
def put(x,y,c):
    y=int(Yf(y+.5))
    if 0<=x<W and 0<=y<H: img[y][x]=c
G=R['gold'];F=R['fur'];S=R['skin'];K='#1c0e10'
# ---------- 손으로 찍는 곳 ----------
# 긴고아(금테): 머리를 두른 테, 가운데가 살짝 내려온다
for x in range(14,32):
    t=(x+.5-22.6)/9.2
    if abs(t)>1: continue
    yb=10.3+1.6*math.sqrt(1-t*t)
    yy=int(yb)
    c=G[4] if x in (18,19) else G[3] if x<22 else G[2] if x<28 else G[1]
    put(x,yy,c);put(x,yy+1,G[1] if x>26 else G[2])
put(14,10,G[1]);put(31,10,G[0])
# 눈썹 뼈(짙은 털)
for x,y in [(17,14),(18,13),(19,13),(20,13),(21,14),(24,14),(25,13),(26,13),(27,13),(28,14)]: put(x,y,F[1])
# 화안금정: 눈두덩 그늘, 금빛 홍채, 검은 눈동자(봉 쪽), 빛 한 점
for (ex,ey,w) in ((19,16,1),(25,16,0)):
    for x in range(ex-1,ex+3-(1-w)): put(x,ey-1,S[0])
    put(ex-1,ey,S[1]);put(ex,ey,'#ffd23f');put(ex+1,ey,'#1a0e0e')
    put(ex,ey+1,'#c48a18');put(ex+1,ey+1,'#3a1a10')
    put(ex-1,ey+1,S[1])
put(19,16,'#ffe680');put(25,16,'#ffe680')
# 코와 입(씩 웃음, 봉 쪽 입꼬리가 올라간다)
put(23,19,S[0]);put(25,19,S[0]);put(24,18,S[3])
for x in range(21,26): put(x,22,S[0])
put(26,21,S[0]);put(27,21,S[0]);put(20,21,S[1])
for x in range(22,26): put(x,23,S[2])
# 귀 안쪽
for x,y in [(12,16),(12,17),(13,16)]: put(x,y,S[2])
put(32,16,S[1]);put(32,17,S[1])
# 옷깃(크림 V)과 금빛 단
for y in range(25,31):
    w=max(0,4-(y-25))
    for x in range(22-w,23+w): put(x,y,R['cream'][3] if x<22 else R['cream'][2])
for y in range(25,39):
    t=(y-25)/14;xl=int(18.5+3.5*t);xr=int(26.5-3.5*t)
    put(xl,y,G[3]);put(xr,y,G[2])

# 소맷부리 금테
for x,y in [(11,36),(12,36),(13,36),(33,34),(34,34),(34,33)]: put(x,y,G[2])
# 호피 무늬
for pts in [[(16,43),(17,44),(17,45)],[(21,43),(21,44),(22,45),(22,46)],[(26,43),(27,44),(27,45)],[(14,47),(15,48),(15,49)],[(19,47),(19,48),(20,49),(20,50)],[(24,47),(25,48),(25,49)],[(29,46),(30,47),(30,48),(31,49)],[(12,50),(13,51)],[(28,50),(29,51)]]:
    for x,y in pts: put(x,y,'#2a1608')
# 치마 아랫단 들쭉날쭉
for x in range(11,35,3):
    put(x,52,None); put(x+1,52,None) if x%2 else None
for x0 in (17,25):
    for k,y in enumerate((52,54,56)):
        for x in range(x0+(0 if x0==17 else 1),x0+4): put(x,y,R['cream'][2] if x<x0+2 else R['cream'][1])
# 보운리: 신 위 금빛 구름 무늬
for x,y in [(16,58),(17,57),(18,58),(19,57),(20,58),(25,58),(26,57),(27,58),(28,57),(29,58)]: put(x,y,G[2])
# 봉: 금테 띠
for x,y in [(37,8),(38,8),(39,8),(40,8),(33,55),(34,55),(35,55),(36,55)]: put(x,y,G[1])
for y in range(2,7): put(37,y,G[4]) if y<5 else None
# ---------- 테두리: 바깥은 그 재료의 가장 어두운 색, 안쪽 겹침은 한 단 어둡게 ----------
out=[row[:] for row in img]
for y in range(H):
    for x in range(W):
        if img[y][x] is None:
            nb=[(x+dx,y+dy) for dx,dy in ((1,0),(-1,0),(0,1),(0,-1))]
            ps=[part[b][a] for a,b in nb if 0<=a<W and 0<=b<H and img[b][a] is not None and part[b][a]]
            if ps:
                p=max(ps,key=lambda q:ZS[q]);out[y][x]=R[mat[p]][0]
for y in range(H):
    for x in range(W):
        p=part[y][x]
        if not p or img[y][x] is None: continue
        for dx,dy in ((1,0),(-1,0),(0,1),(0,-1)):
            a,b=x+dx,y+dy
            if 0<=a<W and 0<=b<H and part[b][a] and part[b][a]!=p and ZS[part[b][a]]<ZS[p] and mat[part[b][a]]!=mat[p]:
                if out[y][x]==img[y][x]:
                    ci=R[mat[p]].index(img[y][x]) if img[y][x] in R[mat[p]] else None
                    if ci is not None: out[y][x]=R[mat[p]][max(0,ci-2)]
                break
im=Image.new('RGBA',(W,H),(0,0,0,0))
for y in range(H):
    for x in range(W):
        c=out[y][x]
        if c: im.putpixel((x,y),hx(c)+(255,))
dst=sys.argv[1];im.save(dst+'/wukong-cell.png')
Sc=6;pad=30
bg=Image.new('RGBA',(W*Sc+pad*2,H*Sc+pad*2),'#cfc3ad');d=ImageDraw.Draw(bg)
d.ellipse([pad+11*Sc,pad+43*Sc,pad+36*Sc,pad+48*Sc],fill=(55,40,32,120))
bg.alpha_composite(im.resize((W*Sc,H*Sc),Image.NEAREST),(pad,pad))
sheet=Image.new('RGBA',(bg.width+190,bg.height),'#cfc3ad');sheet.alpha_composite(bg,(0,0))
sheet.alpha_composite(im,(bg.width+16,30));sheet.alpha_composite(im.resize((W*2,H*2),Image.NEAREST),(bg.width+76,30))
old=Image.open(dst+'/wukong-hd.png').convert('RGBA');sheet.alpha_composite(old.resize((48*2,64*2),Image.NEAREST),(bg.width+76,30+H*2+20))
sheet.save(dst+'/wukong-cell-preview.png');print('ok')
