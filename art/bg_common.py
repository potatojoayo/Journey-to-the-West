# HD-2D 느낌 배경 시험: 이어 붙는 도트 텍스처 + 소품 + 높낮이 있는 전투판에 손오공, 빛·안개·심도·빛 번짐
import math, random, sys
from PIL import Image, ImageDraw, ImageFilter, ImageChops, ImageEnhance
DST=sys.argv[1]
def hx(c): c=c.lstrip('#'); return tuple(int(c[i:i+2],16) for i in (0,2,4))
P={
 'grass':['#2b4a30','#3e6634','#55803c','#6e9a47','#93b85a'],
 'dirt':['#4a3428','#694b34','#86633f','#a37c4d','#bf9862'],
 'rock':['#2e2c34','#47444e','#625e66','#837d80','#aaa29c'],
 'water':['#16304a','#1f4866','#2a6584','#4a8aa8','#9dd0e2'],
 'needle':['#132a22','#1d3e2c','#2c5a36','#447a40','#6e9e52'],
 'bark':['#2a1a16','#422a20','#5e3e2a','#7e5636','#9c7048'],
}
def noise(w,h,cells,seed,oct=3):
    rnd=random.Random(seed);out=[[0.0]*w for _ in range(h)];amp=1;tot=0
    for o in range(oct):
        gx=cells*2**o;gy=max(1,round(cells*2**o*h/w))
        g=[[rnd.random() for _ in range(gx)] for _ in range(gy)]
        for y in range(h):
            for x in range(w):
                fx=x/w*gx;fy=y/h*gy;x0=int(fx)%gx;y0=int(fy)%gy;x1=(x0+1)%gx;y1=(y0+1)%gy
                tx=fx-int(fx);ty=fy-int(fy);tx=tx*tx*(3-2*tx);ty=ty*ty*(3-2*ty)
                a=g[y0][x0]*(1-tx)+g[y0][x1]*tx;b=g[y1][x0]*(1-tx)+g[y1][x1]*tx
                out[y][x]+=amp*(a*(1-ty)+b*ty)
        tot+=amp;amp*=.5
    return [[v/tot for v in r] for r in out]
def q(v,th=(.36,.46,.56,.66)):
    return sum(v>t for t in th)
def tex(w,h,pal,seed,cells=4,th=(.36,.46,.56,.66),tilt=0.10):
    n=noise(w,h,cells,seed);im=Image.new('RGB',(w,h))
    for y in range(h):
        for x in range(w):
            v=n[y][x]+tilt*(0.5-(x/w+y/h)/2)
            im.putpixel((x,y),hx(pal[min(4,max(0,q(v,th)))]))
    return im
TW,TH,SH=48,36,24   # 칸 윗면 48×36(비스듬히 내려다본 모습), 한 층 옆면 24
def grass_top(seed):
    im=tex(TW,TH,P['grass'],seed,4);rnd=random.Random(seed+7);d=im.load()
    for _ in range(14):   # 풀 포기
        x=rnd.randrange(1,TW-1);y=rnd.randrange(2,TH)
        d[x,y]=hx(P['grass'][4]);d[x-1,y-1]=hx(P['grass'][3]);d[(x+1)%TW,y-1]=hx(P['grass'][3]);d[x,y-1]=hx(P['grass'][2])
    for _ in range(3):    # 들꽃
        x=rnd.randrange(TW);y=rnd.randrange(TH);d[x,y]=hx(rnd.choice(['#f2e6a0','#f0f0e8','#e8a0b0']))
    return im
def dirt_top(seed):
    im=tex(TW,TH,P['dirt'],seed,5);rnd=random.Random(seed+3);d=im.load()
    for _ in range(10):
        x=rnd.randrange(TW-1);y=rnd.randrange(TH-1);d[x,y]=hx(P['dirt'][4]);d[x+1,y]=hx(P['dirt'][3]);d[x,y+1]=hx(P['dirt'][1])
    return im
def rock_top(seed):
    im=tex(TW,TH,P['rock'],seed,3);rnd=random.Random(seed);d=im.load()
    for _ in range(3):    # 금
        x=rnd.randrange(TW);y=rnd.randrange(TH)
        for k in range(rnd.randrange(5,11)):
            d[x%TW,y%TH]=hx(P['rock'][0]);x+=rnd.choice((1,1,0));y+=rnd.choice((0,1,1,-1))
    mn=noise(TW,TH,3,seed+50)   # 이끼
    for y in range(TH):
        for x in range(TW):
            if mn[y][x]>0.62: d[x,y]=hx(P['grass'][2] if mn[y][x]<0.7 else P['grass'][3])
    return im
def water_top(seed,t=0):
    im=tex(TW,TH,P['water'],seed,3,th=(.30,.44,.62,.80),tilt=0);d=im.load()
    for y in range(TH):
        for x in range(TW):
            if (x+int(5*math.sin((y+t)*0.9)))%16 in (0,1) and y%6==2: d[x,y]=hx(P['water'][4])
            elif (x+int(4*math.sin(y*0.7+1)))%13==0 and y%6==4: d[x,y]=hx(P['water'][3])
    return im
def side(kind,seed,levels=1):
    h=SH*levels;im=Image.new('RGB',(TW,h));d=im.load();rnd=random.Random(seed)
    if kind=='rock':
        n=noise(TW,h,3,seed)
        for y in range(h):
            band=(y//6)%2
            for x in range(TW):
                v=n[y][x]-0.08*band-0.18*(y/h)
                d[x,y]=hx(P['rock'][max(0,min(3,q(v,(.30,.42,.55,.7))))])
            if y%6==0:
                for x in range(TW):
                    if rnd.random()<.8: d[x,y]=hx(P['rock'][0])
        for _ in range(4):
            x=rnd.randrange(TW);y=rnd.randrange(h)
            for k in range(rnd.randrange(3,8)): d[x%TW,min(h-1,y+k)]=hx(P['rock'][0])
    else:
        n=noise(TW,h,4,seed)
        for y in range(h):
            for x in range(TW):
                v=n[y][x]-0.22*(y/h)
                d[x,y]=hx(P['dirt'][max(0,min(3,q(v,(.28,.4,.52,.66))))])
        for x in range(TW):   # 위쪽 풀이 늘어진다
            g=3+(rnd.random()<.45)+(rnd.random()<.2)
            for y in range(g): d[x,y]=hx(P['grass'][2] if y<g-1 else P['grass'][1])
        for _ in range(5):    # 돌
            x=rnd.randrange(1,TW-2);y=rnd.randrange(6,h-2);d[x,y]=hx(P['rock'][3]);d[x+1,y]=hx(P['rock'][2]);d[x,y+1]=hx(P['rock'][1])
    return im
# ---------- 소품(음영 있는 모양 그리기) ----------
L=(-0.52,-0.62,0.58);ln=math.sqrt(sum(v*v for v in L));L=tuple(v/ln for v in L)
def render(w,h,shapes,pal_of,outline=True,tex_noise=None):
    part=[[None]*w for _ in range(h)];nrm=[[None]*w for _ in range(h)]
    for z,(kind,m,args) in enumerate(shapes):
        for y in range(h):
            for x in range(w):
                px,py=x+.5,y+.5
                if kind=='e':
                    cx,cy,rx,ry=args;dx=(px-cx)/rx;dy=(py-cy)/ry;dd=dx*dx+dy*dy
                    if dd<=1: part[y][x]=m;nrm[y][x]=(dx,dy,math.sqrt(1-dd))
                else:
                    (ax,ay),(bx,by),r=args;vx,vy=bx-ax,by-ay;t=max(0,min(1,((px-ax)*vx+(py-ay)*vy)/(vx*vx+vy*vy)))
                    qx,qy=ax+t*vx,ay+t*vy;dd=math.hypot(px-qx,py-qy)
                    if dd<=r: nx,ny=(px-qx)/r,(py-qy)/r;part[y][x]=m;nrm[y][x]=(nx,ny,math.sqrt(max(0,1-nx*nx-ny*ny)))
    im=Image.new('RGBA',(w,h),(0,0,0,0));d=im.load()
    for y in range(h):
        for x in range(w):
            m=part[y][x]
            if not m: continue
            nx,ny,nz=nrm[y][x];v=nx*L[0]+ny*L[1]+nz*L[2]
            if tex_noise: v+=0.22*(tex_noise[y][x]-0.5)
            i=1 if v<0.1 else 2 if v<0.42 else 3 if v<0.72 else 4
            d[x,y]=hx(pal_of[m][i])+(255,)
    if outline:
        o=im.copy();od=o.load()
        for y in range(h):
            for x in range(w):
                if d[x,y][3]==0:
                    for dx,dy in ((1,0),(-1,0),(0,1),(0,-1)):
                        a,b=x+dx,y+dy
                        if 0<=a<w and 0<=b<h and part[b][a]: od[x,y]=hx(pal_of[part[b][a]][0])+(255,);break
        im=o
    return im
def pine(seed):
    w,h=40,70;rnd=random.Random(seed)
    sh=[('c','bark',((20,68),(20,48),2.6))]
    tiers=[(56,15,7),(46,13,7),(37,11,6.5),(28,9,6),(20,7,5.5),(13,5,4.5),(7.5,3,3.5)]
    for (cy,rx,ry) in tiers:
        jit=rnd.uniform(-1,1);sh.append(('e','needle',(20+jit,cy,rx,ry)))
    tn=noise(w,h,6,seed+9)
    return render(w,h,sh,{'bark':P['bark'],'needle':P['needle']},tex_noise=tn)
def boulder(seed):
    w,h=30,22;tn=noise(w,h,4,seed)
    im=render(w,h,[('e','rock',(15,13,13,9)),('e','rock',(10,10,6,5)),('e','rock',(20,11,7,6))],{'rock':P['rock']},tex_noise=tn)
    d=im.load();rnd=random.Random(seed)
    for x in range(6,24):   # 이끼 윗면
        for y in range(2,9):
            if d[x,y][3] and tn[y][x]>0.55 and y<6+rnd.random()*3: d[x,y]=hx(P['grass'][3 if tn[y][x]>0.62 else 2])+(255,)
    return im
