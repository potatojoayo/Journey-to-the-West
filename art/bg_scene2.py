# 배경 시험 2: 칸끼리 이어지는 텍스처(경계는 들쭉날쭉), 또렷한 벼랑 옆면, 원근으로 기울인 바닥 위에 선 도트 판(HD-2D 방식), 가벼운 심도
import math, random, sys
exec(open(__file__.replace('bg_scene2.py','bg_common.py'),encoding='utf-8').read().replace("DST=sys.argv[1]","DST=sys.argv[1]"))
HG=[[2,2,2,2,2,2,2,2],
    [1,1,1,1,1,1,1,1],
    [0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0]]
TT=[['rock','rock','rock','grass','grass','rock','rock','rock'],
    ['grass','grass','grass','dirt','grass','grass','grass','grass'],
    ['grass','grass','dirt','dirt','grass','grass','grass','grass'],
    ['grass','grass','dirt','grass','grass','water','water','grass'],
    ['grass','dirt','dirt','grass','grass','water','water','grass'],
    ['dirt','dirt','grass','grass','grass','grass','grass','grass']]
ROWS,COLS=len(HG),len(HG[0]);TOP=92;W=COLS*TW;Hg=TOP+ROWS*TH+SH+6
# 지형마다 판 전체에 한 장(칸 사이 이음매가 없다), 결은 더 잘게
def big(kind,seed):
    w,h=W,ROWS*TH
    if kind=='water':
        n=noise(w,h,8,seed,2);im=Image.new('RGB',(w,h));d=im.load()
        for y in range(h):
            for x in range(w):
                v=n[y][x]+0.12*(1-y%TH/TH);i=1 if v<.44 else 2 if v<.62 else 3
                if (x+int(6*math.sin(y*0.8)))%19 in (0,1) and y%7==3: i=4
                d[x,y]=hx(P['water'][i])
        return im
    pal=P[kind];n=noise(w,h,10 if kind!='rock' else 7,seed,3);im=Image.new('RGB',(w,h));d=im.load();rnd=random.Random(seed)
    for y in range(h):
        for x in range(w):
            v=n[y][x];i=1 if v<.34 else 2 if v<.52 else 3 if v<.68 else 4
            d[x,y]=hx(pal[i])
    if kind=='grass':
        for _ in range(w*h//70):
            x=rnd.randrange(1,w-1);y=rnd.randrange(1,h)
            d[x,y]=hx(pal[4]);d[x-1,y-1]=hx(pal[3]);d[x+1,y-1]=hx(pal[3])
        for _ in range(w*h//900): d[rnd.randrange(w),rnd.randrange(h)]=hx(rnd.choice(['#f2e6a0','#f6f2e6','#e8a8b8']))
    if kind=='dirt':
        for _ in range(w*h//120):
            x=rnd.randrange(w-1);y=rnd.randrange(h-1);d[x,y]=hx(pal[4]);d[x,y+1]=hx(pal[1])
    if kind=='rock':
        mn=noise(w,h,6,seed+5,2)
        for y in range(h):
            for x in range(w):
                if mn[y][x]>0.64: d[x,y]=hx(P['grass'][2 if mn[y][x]<0.7 else 3])
    return im
BIG={k:big(k,i*17+3) for i,k in enumerate(['grass','dirt','rock','water'])}
warp=noise(W,ROWS*TH,22,77,2);warp2=noise(W,ROWS*TH,22,91,2);warp3=noise(W,ROWS*TH,7,33,2)
BW,BH=W,ROWS*TH
# 1) 판 전체의 지형 지도: 물·흙은 그 칸들의 가운데에서 자라난 덩어리(잡음으로 가장자리를 흔든다), 같은 높이끼리만
CEN={}
for r in range(ROWS):
    for c in range(COLS): CEN.setdefault((TT[r][c],HG[r][c]),[]).append((c*TW+TW/2,r*TH+TH/2))
def field(kind,h,wx,wy,rad):
    f=0
    for (cx,cy) in CEN.get((kind,h),[]):
        d2=((wx-cx)/rad)**2+((wy-cy)/(rad*0.85))**2
        if d2<1: f+=(1-d2)**2
    return f
KM=[[None]*BW for _ in range(BH)]
for wy in range(BH):
    r=wy//TH
    for wx in range(BW):
        c=wx//TW;h=HG[r][c];nz=(warp[wy][wx]-0.5)*0.30+(warp3[wy][wx]-0.5)*0.22
        k=TT[r][c] if TT[r][c]=='rock' else 'grass'
        fd=field('dirt',h,wx,wy,TW*0.95)
        if fd>0.05 and fd+nz>0.30: k='dirt'
        fw=field('water',h,wx,wy,TW*1.0)
        if fw>0.05 and fw+nz*0.7>0.34: k='water'
        KM[wy][wx]=k
def kat(x,y):
    return KM[y][x] if 0<=x<BW and 0<=y<BH else None
# 2) 색: 물가는 거품(먼 쪽)과 짙은 물(가까운 쪽), 물 둘레 땅은 젖어 어둡게, 풀이 흙 위로 한 줄 덮는다
def pix(wx,wy):
    k=KM[wy][wx];col=BIG[k].getpixel((wx,wy))
    if k=='water':
        up=kat(wx,wy-1);dn=kat(wx,wy+1);lf=kat(wx-1,wy);rt=kat(wx+1,wy)
        if up and up!='water': return hx('#e2f2ee')
        if kat(wx,wy-2) not in (None,'water'): return hx(P['water'][4])
        if (dn and dn!='water') or (lf and lf!='water') or (rt and rt!='water'): return hx(P['water'][0])
        # 하늘빛이 비친다(먼 쪽일수록 밝게)
        return col
    near=any(kat(wx+dx,wy+dy)=='water' for dx,dy in ((0,1),(0,2),(1,0),(-1,0),(0,-1),(1,1),(-1,1)))
    if near: return tuple(int(v*0.68) for v in col)
    if k=='grass':
        if kat(wx,wy+1)=='dirt' or kat(wx+1,wy)=='dirt' or kat(wx-1,wy)=='dirt': return hx(P['grass'][1])
    if k=='dirt' and kat(wx,wy-1)=='grass': return hx(P['dirt'][1])
    return col
ground=Image.new('RGBA',(W,Hg),(0,0,0,0))
def ytop(r,c): return TOP+r*TH-HG[r][c]*SH
for r in range(ROWS):
    for c in range(COLS):
        x0=c*TW;y0=ytop(r,c)
        tile=Image.new('RGBA',(TW,TH));td=tile.load()
        for yy in range(TH):
            for xx in range(TW):
                td[xx,yy]=pix(x0+xx,r*TH+yy)+(255,)
        # 높은 칸 가장자리: 빛 받는 테두리
        if r+1<ROWS and HG[r][c]>HG[r+1][c]:
            for xx in range(TW):
                td[xx,TH-1]=tuple(min(255,int(v*1.25)) for v in td[xx,TH-1][:3])+(255,)
                td[xx,TH-2]=tuple(min(255,int(v*1.12)) for v in td[xx,TH-2][:3])+(255,)
        # 뒤가 높으면 그늘
        if r>0 and HG[r-1][c]>HG[r][c]:
            for yy in range(10):
                a=0.55*(1-yy/10)
                for xx in range(TW):
                    p=td[xx,yy];td[xx,yy]=(int(p[0]*(1-a)+18*a),int(p[1]*(1-a)+22*a),int(p[2]*(1-a)+40*a),255)
        ground.alpha_composite(tile,(x0,y0))
        hf=HG[r+1][c] if r+1<ROWS else -1;lv=HG[r][c]-hf
        if lv>0:
            sk='rock' if HG[r][c]>=2 else 'dirt'
            s=side(sk,r*13+c+(0 if HG[r][c]>=2 else 5),lv).convert('RGBA');sd=s.load()
            for yy in range(s.height):
                k=0.62-0.18*(yy/s.height)
                for xx in range(TW):
                    p=sd[xx,yy];sd[xx,yy]=(int(p[0]*k+10),int(p[1]*k+10),int(p[2]*k+22),255)
            ground.alpha_composite(s,(x0,y0+TH))
# ---------- 원근: 바닥을 사다리꼴로(먼 쪽이 좁다). 소품과 손오공은 똑바로 선 판 ----------
def solve(A,b):
    n=len(b);M=[row[:]+[b[i]] for i,row in enumerate(A)]
    for i in range(n):
        p=max(range(i,n),key=lambda r:abs(M[r][i]));M[i],M[p]=M[p],M[i]
        for r in range(n):
            if r!=i:
                f=M[r][i]/M[i][i];M[r]=[a-f*bb for a,bb in zip(M[r],M[i])]
    return [M[i][n]/M[i][i] for i in range(n)]
def homog(src,dst):   # src 점 → dst 점 으로 보내는 계수
    A=[];b=[]
    for (x,y),(u,v) in zip(src,dst):
        A.append([x,y,1,0,0,0,-u*x,-u*y]);b.append(u)
        A.append([0,0,0,x,y,1,-v*x,-v*y]);b.append(v)
    return solve(A,b)
k=0.16;OW=W;OH=Hg
rect=[(0,0),(W,0),(W,Hg),(0,Hg)];quad=[(k*W,18),(W-k*W,18),(W,Hg),(0,Hg)]
inv=homog(quad,rect)    # 출력 → 입력(PIL용)
fwd=homog(rect,quad)    # 입력 → 출력(소품 자리)
def F(x,y):
    a,b_,c_,d,e,f,g,h=fwd;w=g*x+h*y+1;return ((a*x+b_*y+c_)/w,(d*x+e*y+f)/w)
groundP=ground.transform((OW,OH),Image.PERSPECTIVE,inv,Image.NEAREST)
# 하늘과 먼 산
out=Image.new('RGBA',(OW,OH));sd=ImageDraw.Draw(out)
for y in range(OH):
    t=y/OH;c=tuple(int(a*(1-t)+b*t) for a,b in zip(hx('#f4dca8'),hx('#a9c0b4')));sd.line([(0,y),(OW,y)],fill=c+(255,))
rnd=random.Random(3)
for base,amp,col,step in ((64,14,'#8aa39a',16),(84,10,'#6b8778',12)):
    pts=[(0,base)]+[(x,base+rnd.randint(-amp,amp//2)) for x in range(0,OW+step,step)]+[(OW,OH),(0,OH)]
    sd.polygon(pts,fill=hx(col)+(255,))
out=out.filter(ImageFilter.GaussianBlur(2.0))
out.alpha_composite(groundP)
props={(0,0):'pine',(0,2):'pine',(0,6):'pine',(1,7):'pine',(1,1):'pine',(3,1):'boulder',(5,7):'boulder',(2,5):'boulder'}
PINE={k_:pine(i*5+1) for i,k_ in enumerate(props) if props[k_]=='pine'}
BOU={k_:boulder(i*9+2) for i,k_ in enumerate(props) if props[k_]=='boulder'}
wk=Image.open(DST+'/wukong-hd.png').convert('RGBA');WK=(4,3)
for r in range(ROWS):
    for c in range(COLS):
        gx,gy=F(c*TW+TW/2,ytop(r,c)+TH*0.6);gx,gy=int(gx),int(gy)
        sh=Image.new('RGBA',out.size,(0,0,0,0));shd=ImageDraw.Draw(sh)
        if (r,c) in PINE:
            im=PINE[(r,c)];shd.ellipse([gx-9,gy-3,gx+19,gy+5],fill=(20,24,40,95));out.alpha_composite(sh);out.alpha_composite(im,(gx-im.width//2,gy-im.height+3))
        if (r,c) in BOU:
            im=BOU[(r,c)];shd.ellipse([gx-12,gy-3,gx+16,gy+5],fill=(20,24,40,80));out.alpha_composite(sh);out.alpha_composite(im,(gx-im.width//2,gy-im.height+4))
        if (r,c)==WK:
            shd.ellipse([gx-12,gy-4,gx+16,gy+5],fill=(20,24,40,115));out.alpha_composite(sh);out.alpha_composite(wk,(gx-wk.width//2+2,gy-wk.height+4))
            FOCUS=gy-24
base=out.convert('RGB')
# 먼 곳 안개(옅게)
fog=Image.new('RGB',base.size,hx('#d2dcc8'));m=Image.new('L',base.size);md=ImageDraw.Draw(m)
for y in range(OH): md.line([(0,y),(OW,y)],fill=int(max(0,min(1,(TOP+10-y)/110))*95))
base=Image.composite(fog,base,m)
# 왼쪽 위의 따뜻한 빛과 빛줄기
wm=Image.new('L',base.size);wd=ImageDraw.Draw(wm)
for y in range(OH):
    for x in range(0,OW,4): wd.line([(x,y),(x+3,y)],fill=int(max(0,1-math.hypot(x/OW*1.15,y/OH*1.05))*80))
base=Image.composite(ImageChops.screen(base,Image.new('RGB',base.size,hx('#ffd596'))),base,wm)
beam=Image.new('L',base.size);bd=ImageDraw.Draw(beam)
for (x0,wid) in ((30,22),(105,16),(176,28)): bd.polygon([(x0,0),(x0+wid,0),(x0+wid+150,OH),(x0+150,OH)],fill=34)
beam=beam.filter(ImageFilter.GaussianBlur(9))
base=Image.composite(ImageChops.screen(base,Image.new('RGB',base.size,hx('#fff0c8'))),base,beam)
# 심도(가볍게): 손오공 높이는 또렷, 먼 위쪽과 맨 앞만 살짝
b1=base.filter(ImageFilter.GaussianBlur(0.9));b2=base.filter(ImageFilter.GaussianBlur(1.7))
dm=Image.new('L',base.size);dd=ImageDraw.Draw(dm)
for y in range(OH):
    dist=(FOCUS-y)/OH if y<FOCUS else (y-FOCUS)/OH*1.3
    dd.line([(0,y),(OW,y)],fill=int(max(0,min(1,(dist-0.18)/0.4))*255))
base=Image.composite(b1,base,dm.point(lambda v:min(255,v*2)))
base=Image.composite(b2,base,dm.point(lambda v:max(0,v*2-255)))
# 빛 번짐
bright=base.convert('L').point(lambda v:255 if v>205 else 0).filter(ImageFilter.GaussianBlur(5))
glow=Image.composite(base,Image.new('RGB',base.size),bright).filter(ImageFilter.GaussianBlur(4))
base=ImageChops.add(base,ImageEnhance.Brightness(glow).enhance(0.4))
# 빛 알갱이
rnd=random.Random(11);pl=Image.new('RGBA',base.size,(0,0,0,0));pd=ImageDraw.Draw(pl)
for _ in range(26):
    x=rnd.randrange(OW);y=rnd.randrange(20,OH-30);rr=rnd.choice((1,1,1.5))
    pd.ellipse([x-rr*2,y-rr*2,x+rr*2,y+rr*2],fill=(255,240,190,40));pd.ellipse([x-rr/2,y-rr/2,x+rr/2,y+rr/2],fill=(255,250,220,220))
base=Image.alpha_composite(base.convert('RGBA'),pl.filter(ImageFilter.GaussianBlur(0.6))).convert('RGB')
vg=Image.new('L',base.size);vd=ImageDraw.Draw(vg)
for i in range(56): vd.rectangle([i,i,OW-1-i,OH-1-i],outline=int(140*(1-i/56)**2))
base=Image.composite(Image.new('RGB',base.size,(14,10,18)),base,vg)
base.resize((OW*2,OH*2),Image.NEAREST).save(DST+'/bg-scene.png');print('ok',base.size)
