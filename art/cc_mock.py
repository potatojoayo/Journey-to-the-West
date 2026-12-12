# CrossCode식 규격으로 다시 그린 전투 한 화면 시안
# 16픽셀 타일 바탕, 전투 한 칸 32×32(타일 2×2), 화면에서 3배. 바닥은 재료마다 평평한 색 + 드문 장식,
# 높낮이는 벼랑 벽으로만, 캐릭터는 32픽셀 4방향(여기서는 앞모습). 이펙트(가스·안개·불빛)는 부드럽게 얹는다
import math, random, sys, os
exec(open(__file__.replace('cc_mock.py','bg_common.py'),encoding='utf-8').read())
from PIL import ImageFont
# ---------- 캐릭터 32×32 ----------
wk=Image.open(DST+'/wukong-c32.png').convert('RGBA');wp=wk.load()
for (x,y) in [(13,10),(13,11),(17,10),(17,11)]: wp[x,y]=(26,14,14,255)            # 눈을 또렷하게
for (x,y) in [(12,10),(14,10),(12,11),(14,11),(16,10),(18,10),(16,11),(18,11)]: wp[x,y]=(248,212,178,255)
for (x,y) in [(15,13),(16,13)]: wp[x,y]=(122,58,42,255)                              # 입
_ns={**globals(),'__name__':'foes'};exec(open(__file__.replace('cc_mock.py','foes_cell.py'),encoding='utf-8').read().split("if __name__=='__main__':")[0].replace("exec(open(__file__.replace('foes_cell.py','bg_common.py'),encoding='utf-8').read())",""),_ns)
S=32/48;_render=render
def _scale(sh):
    out=[]
    for kind,m,a in sh:
        if kind=='e': cx,cy,rx,ry=a;out.append((kind,m,(cx*S,cy*S,max(.9,rx*S),max(.9,ry*S))))
        else: (ax,ay),(bx,by),r=a;out.append((kind,m,((ax*S,ay*S),(bx*S,by*S),max(.85,r*S))))
    return out
_ns['W']=_ns['H']=32
_ns['render']=lambda w,h,sh,pal,**k:_render(32,32,_scale(sh),pal,tex_noise=noise(32,32,5,7))
_px=_ns['px'];_ns['px']=lambda im,pts,c:_px(im,[(int(x*S),int(y*S)) for x,y in pts],c)
FOX=_ns['fox']();BEAR=_ns['bear']()
fp=FOX.load()
for (x,y) in [(13,12),(14,12),(18,12),(19,12)]: fp[x,y]=(26,14,14,255)               # 여우 눈
for (x,y) in [(13,13),(18,13)]: fp[x,y]=(232,64,44,255)
bp=BEAR.load()
for (x,y) in [(13,10),(19,10)]: bp[x,y]=(12,8,8,255)                                  # 곰 눈
for _n,_im in (('wukong',wk),('fox',FOX),('bear',BEAR)): _im.save(DST+f'/{_n}-c32-final.png')   # 손본 32픽셀 스프라이트(Godot에서 쓴다)
# ---------- 판 ----------
CS=32;COLS,ROWS=13,8;TOP=58;BW,BH=COLS*CS,ROWS*CS;SW,SH2=BW,TOP+BH+6
def cell(r,c): return c*CS,TOP+r*CS
WK=(5,4);FOES={(5,8):'fox',(3,9):'fox',(2,6):'bear'}
TREES={(0,0),(1,0),(0,12),(3,12),(4,9),(7,0)};ROCKS={(5,9),(1,10),(6,6)}
PATH={(0,2),(1,2),(1,3),(2,3),(3,3),(4,3),(5,3),(6,3),(7,3)}
WATER={(6,9),(6,10),(6,11),(6,12),(7,8),(7,9),(7,10),(7,11),(7,12),(5,12)};PZ={(6,10),(7,9),(7,10)}
GAS={(1,5),(1,6),(1,7),(2,5),(2,6),(2,7),(3,5),(3,6),(3,7)};FOG={(5,1),(6,1),(6,2),(7,1),(7,2),(3,5)};FIRE={(2,3),(2,2)};HOVER=(3,9)
def reach(src,mv):
    seen={src:0};q=[src]
    while q:
        r,c=q.pop(0)
        for dr,dc in ((1,0),(-1,0),(0,1),(0,-1)):
            n=(r+dr,c+dc)
            if not(0<=n[0]<ROWS and 0<=n[1]<COLS) or n in seen or n in TREES or n in ROCKS or n in FOES or seen[(r,c)]+1>mv: continue
            seen[n]=seen[(r,c)]+1;q.append(n)
    return set(seen)
MOVE=reach(WK,3)-{WK};ATK={(5,5),(5,6),(5,7),(5,8)}
# ---------- 색(재료마다 확실히 갈리게) ----------
C={'g':'#78c043','g2':'#5ea438','g3':'#468a30','gL':'#9ad45a','d':'#e2aa5c','d2':'#c48a46','dL':'#f2c67c',
   'w':'#2f9fb4','w2':'#22809a','wL':'#7fd6dc','wD':'#176278','p':'#7c50aa','p2':'#5e3888','pL':'#b08ad8',
   'bank':'#9a5a30','bankD':'#5e3018','cl':'#c0703a','cl2':'#9a5228','clL':'#e8a060','clD':'#5a2a16','ol':'#2a1a12'}
H=lambda k:hx(C[k])+(255,)
img=Image.new('RGBA',(SW,SH2),H('g'));px=img.load()
# 재료 칸 지도 → 픽셀(볼록한 모서리는 둥글게 4px)
def mat(r,c):
    if not(0<=r<ROWS and 0<=c<COLS): return 'g'
    return 'p' if (r,c) in PZ else 'w' if (r,c) in WATER else 'd' if (r,c) in PATH else 'g'
def body(m): return 'w' if m in ('w','p') else m
M=[[None]*SW for _ in range(SH2)]
RAD=5
for y in range(TOP,TOP+BH):
    for x in range(BW):
        r,c=(y-TOP)//CS,x//CS;m=mat(r,c);lx,ly=x-c*CS,y-TOP-r*CS
        if m!='g':
            b=body(m)
            for (cx_,cy_,dr,dc) in ((RAD,RAD,-1,-1),(CS-1-RAD,RAD,-1,1),(RAD,CS-1-RAD,1,-1),(CS-1-RAD,CS-1-RAD,1,1)):
                inx=(lx<RAD) if dc<0 else (lx>CS-1-RAD);iny=(ly<RAD) if dr<0 else (ly>CS-1-RAD)
                if inx and iny and body(mat(r+dr,c))!=b and body(mat(r,c+dc))!=b and math.hypot(lx-cx_,ly-cy_)>RAD: m='g'
        M[y][x]=m
# 바탕 칠하기 + 재료별 결
rnd=random.Random(3)
for y in range(TOP,TOP+BH):
    for x in range(BW):
        m=M[y][x]
        if m=='g': px[x,y]=H('g')
        elif m=='d': px[x,y]=H('d')
        elif m=='w':
            px[x,y]=H('w')
            if (x+int(3*math.sin(y*0.8)))%11 in (0,1) and y%5==1: px[x,y]=H('wL')
        elif m=='p':
            px[x,y]=H('p')
            if (x+int(3*math.sin(y*0.7)))%10==0 and y%5==2: px[x,y]=H('pL')
def isM(x,y,ms): return 0<=x<SW and TOP<=y<TOP+BH and M[y][x] in ms
# 흙 가장자리 1px 어둡게, 물가: 위쪽이 땅이면 둑(3px), 둘레 거품 1px
for y in range(TOP,TOP+BH):
    for x in range(BW):
        m=M[y][x]
        if m=='d' and any(isM(x+a,y+b,('g',)) for a,b in ((1,0),(-1,0),(0,1),(0,-1))): px[x,y]=H('d2')
        if m in ('w','p'):
            up=[not isM(x,y-k,('w','p')) for k in (1,2,3,4)]
            if up[0] or up[1]: px[x,y]=H('bank') if not up[0] else H('bankD')
            elif up[2] or up[3]: px[x,y]=H('wL') if m=='w' else H('pL')
            elif any(not isM(x+a,y,('w','p')) for a in (1,-1)) or not isM(x,y+1,('w','p')): px[x,y]=H('wL') if m=='w' else H('pL')
# 풀 장식: 풀 포기(어두운 V), 밝은 끝, 드문 꽃 / 흙 자갈 / 독물 거품
for _ in range(260):
    x=rnd.randrange(2,BW-3);y=rnd.randrange(TOP+3,TOP+BH-2)
    if M[y][x]=='g' and M[y-2][x]=='g':
        px[x,y]=H('g3');px[x-1,y-1]=H('g2');px[x+1,y-1]=H('g2');px[x,y-2]=H('gL') if rnd.random()<.5 else px[x,y-2]
for _ in range(40):
    x=rnd.randrange(2,BW-3);y=rnd.randrange(TOP+3,TOP+BH-2)
    if M[y][x]=='g':
        col=rnd.choice(['#ff9ac2','#fff4d8','#ffd84a'])
        for a,b in ((0,-1),(-1,0),(1,0),(0,1)): px[x+a,y+b]=hx(col)+(255,)
        px[x,y]=hx('#f6b040')+(255,)
for _ in range(50):
    x=rnd.randrange(2,BW-3);y=rnd.randrange(TOP+3,TOP+BH-2)
    if M[y][x]=='d' and M[y][x+1]=='d': px[x,y]=H('dL');px[x+1,y]=H('d2')
d=ImageDraw.Draw(img)
for (r,c) in PZ:
    x,y=cell(r,c)
    for k in range(3):
        bx=x+6+k*8+rnd.randrange(0,4);by=y+10+rnd.randrange(0,12);d.ellipse([bx,by,bx+3,by+3],outline=hx('#c8f07a')+(255,))
# 연잎 두 장(물 위 장식)
for (bx,by) in [(cell(6,11)[0]+8,cell(6,11)[1]+14),(cell(7,12)[0]+12,cell(7,12)[1]+10)]:
    d.ellipse([bx,by,bx+9,by+6],fill=hx('#5fae4a')+(255,),outline=hx('#2e6a2c')+(255,));d.line([bx+5,by+3,bx+9,by+1],fill=hx('#2e6a2c')+(255,))
# ---------- 뒤쪽: 높은 풀밭과 벼랑 벽 ----------
PL=22;WALL=TOP-PL
for y in range(0,PL):
    for x in range(SW): px[x,y]=H('g')
for _ in range(90):
    x=rnd.randrange(2,SW-3);y=rnd.randrange(3,PL-2);px[x,y]=H('g3');px[x-1,y-1]=H('g2');px[x+1,y-1]=H('g2')
for y in range(PL,TOP): 
    for x in range(SW): px[x,y]=H('clD')
rw=random.Random(17)
def blob(cx,cy,rx,ry):   # 둥근 바위 덩이: 왼쪽 위 밝게, 오른쪽 아래 어둡게, 짙은 테
    for y in range(int(cy-ry)-1,int(cy+ry)+2):
        for x in range(int(cx-rx)-1,int(cx+rx)+2):
            if not(0<=x<SW and PL<=y<TOP): continue
            dx=(x+.5-cx)/rx;dy=(y+.5-cy)/ry;d=dx*dx+dy*dy
            if d>1: continue
            k='clD' if d>0.78 else 'clL' if dx+dy<-0.55 else 'cl2' if dx+dy>0.55 else 'cl'
            if k=='cl' and (x*3+y*5)%11==0: k='cl2'
            px[x,y]=H(k)
for row,(cy0,ry0) in enumerate(((PL+27,9),(PL+11,9))):   # 아래 줄 먼저, 위 줄이 겹쳐 덮는다
    x=-rw.randint(0,6) if row==0 else rw.randint(2,8)
    while x<SW+8:
        rx=rw.uniform(6,9.5);ry=ry0+rw.uniform(-1,1.5)
        blob(x+rx,cy0+rw.uniform(-1.5,1.5),rx,ry);x+=int(2*rx)-2
for x in range(SW):   # 풀 처마: 들쭉날쭉 늘어진 풀과 그 아래 짙은 선
    g=PL+(1 if rw.random()<.45 else 0)+(1 if rw.random()<.18 else 0)
    for y in range(PL-1,g+1): px[x,y]=H('g')
    px[x,g+1]=H('g3');px[x,g+2]=H('ol')
sh=Image.new('RGBA',img.size,(0,0,0,0));sd=ImageDraw.Draw(sh);sd.rectangle([0,TOP,SW,TOP+5],fill=(20,30,10,90));sh=sh.filter(ImageFilter.GaussianBlur(2));img.alpha_composite(sh)
# ---------- 칸 선(옅게) ----------
ov=Image.new('RGBA',img.size,(0,0,0,0));od=ImageDraw.Draw(ov)
for r in range(1,ROWS): od.line([0,TOP+r*CS,BW,TOP+r*CS],fill=(20,40,10,46))
for c in range(1,COLS): od.line([c*CS,TOP,c*CS,TOP+BH],fill=(20,40,10,46))
img.alpha_composite(ov)
# ---------- 바닥 표시 ----------
def area(cells,fill,edge,ins=1,w=1):
    o=Image.new('RGBA',img.size,(0,0,0,0));dd=ImageDraw.Draw(o)
    for (r,c) in cells:
        x,y=cell(r,c);dd.rectangle([x+ins,y+ins,x+CS-1-ins,y+CS-1-ins],fill=fill)
    for (r,c) in cells:
        x,y=cell(r,c);a,b,e,f=x+ins,y+ins,x+CS-1-ins,y+CS-1-ins
        if (r-1,c) not in cells: dd.line([a,b,e,b],fill=edge,width=w)
        if (r+1,c) not in cells: dd.line([a,f,e,f],fill=edge,width=w)
        if (r,c-1) not in cells: dd.line([a,b,a,f],fill=edge,width=w)
        if (r,c+1) not in cells: dd.line([e,b,e,f],fill=edge,width=w)
    img.alpha_composite(o)
area(GAS,(190,230,60,48),(214,250,96,210))
area(FOG,(240,246,255,60),(250,252,255,210))
area(MOVE,(70,150,255,80),(170,220,255,255))
area(ATK,(255,60,40,96),(255,150,120,255))
ICON={'pz':(['.p...','ppp..','pPp..','ppp..','.....'],{'p':'#9a68d8','P':'#e6d0ff'}),
      'gas':(['ggg..','g.g..','ggg..','.....','.....'],{'g':'#c8f04a'}),
      'fog':(['ww.w.','..w.w','.....','.....','.....'],{'w':'#ffffff'}),
      'fire':(['.o...','oyo..','oyo..','.....','.....'],{'o':'#ff7a1c','y':'#ffe066'})}
def icon(r,c,k,slot=0):
    x,y=cell(r,c);x+=2+slot*5;y+=2;rows,pal=ICON[k]
    for j,row in enumerate(rows):
        for i,ch in enumerate(row):
            if ch!='.': px[x+i,y+j]=hx(pal[ch])+(255,)
for p in PZ: icon(*p,'pz')
for p in GAS: icon(*p,'gas')
for p in FOG: icon(*p,'fog',1 if p in GAS else 0)
for p in FIRE: icon(*p,'fire')
# ---------- 서 있는 것(뒤 → 앞) ----------
def shadow(cx,cy,w,a=95):
    s=Image.new('RGBA',img.size,(0,0,0,0));ImageDraw.Draw(s).ellipse([cx-w//2,cy-3,cx+w//2,cy+2],fill=(16,40,12,a));img.alpha_composite(s)
def faded(im,al):
    if al>=1: return im
    im=im.copy();im.putalpha(im.split()[3].point(lambda v:int(v*al)));return im
TP={'leaf':['#1e4a26','#2c6e30','#3f9438','#62b846','#9ad45a'],'bark':P['bark']}
def tree(seed):
    w,h=34,40;rr=random.Random(seed)
    shp=[('c','bark',((17,39),(17,28),3))]
    for (cx,cy,rad) in [(10,20,8),(24,20,8),(17,13,10),(11,10,6),(24,10,6),(17,24,8)]:
        shp.append(('e','leaf',(cx+rr.uniform(-.8,.8),cy+rr.uniform(-.8,.8),rad,rad*.9)))
    return render(w,h,shp,TP,tex_noise=noise(w,h,7,seed))
def rock(seed):
    w,h=24,17;tn=noise(w,h,4,seed)
    im=render(w,h,[('e','rock',(12,10,11,6.5)),('e','rock',(8,7,6,4.5)),('e','rock',(16,8,6,5))],{'rock':['#2e3440','#4a5466','#6a7890','#93a2b8','#c4d2e2']},tex_noise=tn)
    return im
TREEIM=tree(5);ROCKIM=rock(3)
TREEIM.save(DST+'/tree-c32.png');ROCKIM.save(DST+'/rock-c32.png')   # Godot HD-2D 시안에서 쓴다
def flames(r,c,seed):
    x,y=cell(r,c);rr=random.Random(seed)
    for k in range(3):
        fx=x+6+k*9+rr.randrange(-1,2);fy=y+CS-5-rr.randrange(0,8);hgt=rr.randrange(6,10)
        for j in range(hgt):
            wd=max(0,int((hgt-j)/hgt*2.6))
            for i in range(-wd,wd+1):
                col='#ffe066' if abs(i)<=wd-1 and j<hgt-2 else '#ff9a2a' if j<hgt-1 else '#d2421a'
                px[fx+i,fy-j]=hx(col)+(255,)
def clouds(r,c,col,al,seed):
    x,y=cell(r,c);rr=random.Random(seed);o=Image.new('RGBA',img.size,(0,0,0,0));dd=ImageDraw.Draw(o)
    for _ in range(4):
        cx=x+rr.randrange(2,CS-12);cy=y+rr.randrange(-4,CS-10);dd.ellipse([cx,cy,cx+rr.randrange(10,15),cy+rr.randrange(6,9)],fill=col+(al,))
    img.alpha_composite(o.filter(ImageFilter.GaussianBlur(1.8)))
# 뒤 풀밭의 나무(뒤에 어두운 한 겹)
TPD={'leaf':['#14321c','#1e4a24','#2a6430','#3e7e38','#5e9a44'],'bark':P['bark']}
for i in range(COLS*2+1):
    im=render(34,40,[('c','bark',((17,39),(17,28),3))]+[('e','leaf',(cx,cy,r_,r_*.9)) for (cx,cy,r_) in [(10,20,8),(24,20,8),(17,13,10),(11,10,6),(24,10,6),(17,24,8)]],TPD,tex_noise=noise(34,40,7,i));fx=int(i*CS/2);img.alpha_composite(im,(fx-17,PL-10-im.height+20))
for i,c in enumerate(range(COLS)):
    for j,dx in enumerate((0.25,0.75)):
        im=tree(i*7+j*3);fx=int((c+dx)*CS);fy=PL+2+(4 if (i+j)%2 else 0)
        img.alpha_composite(im,(fx-im.width//2,fy-im.height))
UI=[]
for r in range(ROWS):
    for (r2,c2) in FIRE:
        if r2==r: flames(r2,c2,r2*13+c2)
    for c in range(COLS):
        x,y=cell(r,c);al=0.38 if (r-1,c)==HOVER else 1.0;fx,fy=x+CS//2,y+CS-4
        if (r,c) in TREES:
            shadow(fx,fy,26);img.alpha_composite(faded(TREEIM,al),(fx-TREEIM.width//2,fy-TREEIM.height+2))
        elif (r,c) in ROCKS:
            shadow(fx,fy,24);img.alpha_composite(ROCKIM,(fx-ROCKIM.width//2,fy-ROCKIM.height+2))
        elif (r,c)==WK:
            ring=Image.new('RGBA',img.size,(0,0,0,0));ImageDraw.Draw(ring).ellipse([x+5,y+CS-9,x+CS-6,y+CS-1],outline=(255,214,70,255),width=1);img.alpha_composite(ring)
            shadow(fx,fy,20);img.alpha_composite(faded(wk,al),(fx-16,fy-31));UI.append(('hp',r,c,26,30,'#6fd04a'))
        elif (r,c) in FOES:
            im=FOX if FOES[(r,c)]=='fox' else BEAR;shadow(fx,fy,20 if im is FOX else 24)
            img.alpha_composite(faded(im,al),(fx-16,fy-31));mx=6 if im is FOX else 9;UI.append(('hp',r,c,4 if (r,c)==(3,9) else mx,mx,'#e0483a'))
            if (r,c)==(3,9): UI.append(('st',r,c,'pz'))
    for (r2,c2) in sorted(GAS|FOG):
        if r2!=r: continue
        g=(r2,c2) in GAS;f=(r2,c2) in FOG
        clouds(r2,c2,(220,244,200) if g and f else (196,240,80) if g else (255,255,255),78 if g and not f else 118,r2*31+c2)
# ---------- 맨 위: 화살표·충돌 별, 커서 칸, 체력 ----------
d=ImageDraw.Draw(img)
x,y=cell(5,8);x1,_=cell(5,9);ay=y+14
d.line([x+22,ay,x1+3,ay],fill=(255,244,226,255),width=2);d.polygon([(x1+6,ay),(x1+1,ay-4),(x1+1,ay+4)],fill=(255,244,226,255))
cx,cy=x1+2,ay-9
for k in range(8):
    a=k*math.pi/4;rr_=5 if k%2==0 else 2;d.line([cx,cy,cx+rr_*math.cos(a),cy+rr_*math.sin(a)],fill=(255,226,90,255),width=1)
x,y=cell(*HOVER)
for i in range(0,CS,4):
    d.line([x+i,y,x+min(CS-1,i+1),y],fill=(255,255,255,255));d.line([x+i,y+CS-1,x+min(CS-1,i+1),y+CS-1],fill=(255,255,255,255))
    d.line([x,y+i,x,y+min(CS-1,i+1)],fill=(255,255,255,255));d.line([x+CS-1,y+i,x+CS-1,y+min(CS-1,i+1)],fill=(255,255,255,255))
for u in UI:
    if u[0]=='hp':
        _,r,c,hp,mx,col=u;x,y=cell(r,c);w=20;bx=x+(CS-w)//2;by=y+CS-2
        d.rectangle([bx-1,by-1,bx+w,by+1],fill=(14,10,14,255));d.rectangle([bx,by,bx+max(1,int(w*hp/mx))-1,by],fill=hx(col)+(255,))
    else:
        _,r,c,k=u;xx,yy=cell(r,c);rows,pal=ICON[k]
        for j,row in enumerate(rows):
            for i,ch in enumerate(row):
                if ch!='.': px[xx+CS-6+i,yy+CS-9+j]=hx(pal[ch])+(255,)
# ---------- 현대식 빛: 불빛 번짐, 부드러운 햇빛, 아주 옅은 가장자리 ----------
gl=Image.new('RGB',img.size,(0,0,0));gd=ImageDraw.Draw(gl)
for (r,c) in FIRE:
    x,y=cell(r,c);gd.ellipse([x-12,y-10,x+CS+12,y+CS+10],fill=(150,80,20))
gl=gl.filter(ImageFilter.GaussianBlur(10));img=Image.merge('RGBA',(*ImageChops.screen(img.convert('RGB'),gl).split(),img.split()[3]));px=img.load()
lt=Image.new('RGBA',img.size,(0,0,0,0));ImageDraw.Draw(lt).ellipse([-SW*0.3,-SH2*0.5,SW*0.8,SH2*0.7],fill=(255,240,200,26));img.alpha_composite(lt.filter(ImageFilter.GaussianBlur(50)))
vg=Image.new('L',img.size,0);ImageDraw.Draw(vg).ellipse([-SW*0.15,-SH2*0.2,SW*1.15,SH2*1.15],fill=255);vg=vg.filter(ImageFilter.GaussianBlur(30))
dk=Image.new('RGBA',img.size,(8,14,10,255));dk.putalpha(ImageChops.invert(vg).point(lambda v:int(v*0.35)));img.alpha_composite(dk)
img.save(DST+'/cc-mock-1x.png')
# ---------- 3배 + 범례 ----------
K3=3;big3=img.resize((SW*K3,SH2*K3),Image.NEAREST);LH=150
sheet=Image.new('RGBA',(big3.width,big3.height+LH),(24,22,26,255));sheet.alpha_composite(big3,(0,0));dd=ImageDraw.Draw(sheet)
font=ImageFont.truetype('/System/Library/Fonts/AppleSDGothicNeo.ttc',20)
items=[((70,150,255),'이동 범위(3칸)'),((255,60,40),'여의봉 늘리기 미리보기 → 바위에 충돌'),((124,80,170),'독물(보라, 거품)'),((186,232,70),'독 가스(연두 구름)'),((244,248,255),'안개(흰 구름)'),((214,240,190),'독안개(표시 둘)'),((255,140,40),'불바닥(불빛 번짐)'),((255,255,255),'커서 칸: 앞 나무 반투명')]
for i,(col,txt) in enumerate(items):
    cx_=20+(i%2)*620;cy_=big3.height+14+(i//2)*34
    dd.rectangle([cx_,cy_+4,cx_+20,cy_+22],fill=col+(255,),outline=(240,240,240,255));dd.text((cx_+30,cy_),txt,fill=(236,230,220,255),font=font)
sheet.save(DST+'/cc-mock.png');print('ok',img.size,sheet.size)
