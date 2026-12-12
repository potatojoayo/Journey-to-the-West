# 비스듬히 내려다본 전투 한 화면 시안. 네모 칸(윗면 48×36)을 그대로 쓰고, 캐릭터는 48×48(약 1.3칸 높이).
# 바닥 정보가 읽히는지 보는 게 목적: 이동 범위, 공격 미리보기, 독물·독 가스·안개·독안개·불바닥, 커서 칸 앞 가림 처리
import math, random, sys
exec(open(__file__.replace('battle_mock.py','bg_common.py'),encoding='utf-8').read())
from PIL import ImageFont
sys.path.insert(0,DST)
exec(open(__file__.replace('battle_mock.py','foes_cell.py'),encoding='utf-8').read().split("if __name__=='__main__':")[0].replace("exec(open(__file__.replace('foes_cell.py','bg_common.py'),encoding='utf-8').read())","").replace("W=H=48","FW=FH=48").replace("render(W,H,","render(FW,FH,").replace("noise(W,H,","noise(FW,FH,").replace("0<=x<W and 0<=y<H","0<=x<FW and 0<=y<FH"))
P['pwater']=['#1e1430','#2e1f4a','#45306a','#6a4c8e','#a88cc8']
COLS,ROWS=13,8;TOP=92;BW=COLS*TW;BH=ROWS*TH;SW,SHh=BW,TOP+BH+18
def cell(r,c): return c*TW,TOP+r*TH
# ---------- 판 ----------
WK=(5,4)
FOES={(5,8):'fox',(3,9):'fox',(2,6):'bear'}
PINES={(0,0),(1,0),(0,12),(3,12),(4,9),(7,0)}
ROCKS={(5,9),(1,10),(6,6)}
PATH={(0,2),(1,2),(1,3),(2,3),(3,3),(4,3),(5,3),(6,3),(7,3)}
WATER={(6,9),(6,10),(6,11),(6,12),(7,8),(7,9),(7,10),(7,11),(7,12),(5,12)}
PZ={(6,10),(7,9),(7,10)}
GAS={(1,5),(1,6),(1,7),(2,5),(2,6),(2,7),(3,5),(3,6),(3,7)}
FOG={(5,1),(6,1),(6,2),(7,1),(7,2),(3,5)}     # (3,5)는 독 가스와 겹쳐 독안개
FIRE={(2,3),(2,2)}
HOVER=(3,9)
blocked=PINES|ROCKS|WATER-WATER   # 물은 지나갈 수 있다
occ={WK}|set(FOES)
def reach(src,mv):
    seen={src:0};q=[src]
    while q:
        r,c=q.pop(0)
        for dr,dc in ((1,0),(-1,0),(0,1),(0,-1)):
            n=(r+dr,c+dc)
            if not(0<=n[0]<ROWS and 0<=n[1]<COLS) or n in seen or n in PINES or n in ROCKS or n in FOES: continue
            if seen[(r,c)]+1>mv: continue
            seen[n]=seen[(r,c)]+1;q.append(n)
    return set(seen)
MOVE=reach(WK,3)
ATK=[(5,5),(5,6),(5,7),(5,8)]
# ---------- 바닥 텍스처(판 전체에 이어진 무늬를 칸마다 잘라 쓴다) ----------
def big(pal,seed,cells,th=(.36,.46,.56,.66),tilt=0.06): return tex(BW,BH,pal,seed,cells,th,tilt)
TX={'grass':big(P['grass'],3,10),'dirt':big(P['dirt'],7,12),'water':big(P['water'],11,8,(.30,.44,.62,.80),0),'pwater':big(P['pwater'],13,8,(.30,.44,.62,.80),0)}
from PIL import ImageEnhance
for k in ('grass','dirt'): TX[k]=ImageEnhance.Contrast(TX[k]).enhance(0.55)   # 얼룩을 옅게: 바닥 표시가 먼저 읽히게
gd=TX['grass'].load();rnd=random.Random(4)
for _ in range(900):   # 풀 포기
    x=rnd.randrange(1,BW-1);y=rnd.randrange(2,BH)
    gd[x,y]=hx(P['grass'][4]);gd[x-1,y-1]=hx(P['grass'][3]);gd[x+1,y-1]=hx(P['grass'][3])
for _ in range(120):
    x=rnd.randrange(BW);y=rnd.randrange(BH);gd[x,y]=hx(rnd.choice(['#f2e6a0','#f0f0e8','#e8a0b0']))
for k in ('water','pwater'):
    d=TX[k].load();lite=hx(P[k][4]);mid=hx(P[k][3])
    for y in range(BH):
        for x in range(BW):
            if (x+int(5*math.sin(y*0.9)))%16 in (0,1) and y%6==2: d[x,y]=lite
            elif (x+int(4*math.sin(y*0.7+1)))%13==0 and y%6==4: d[x,y]=mid
img=Image.new('RGBA',(SW,SHh),hx('#1e3424')+(255,))
# ---------- 뒤쪽: 숲과 벼랑(한 층 높은 땅) ----------
rnd=random.Random(5)
for layer,(y0,col) in enumerate(((0,'#203a28'),(14,'#284630'),(28,'#305236'))):
    d=ImageDraw.Draw(img)
    for x in range(-20,SW+20,13):
        hgt=rnd.randint(22,40);d.polygon([(x,y0+44),(x+7,y0+44-hgt),(x+14,y0+44)],fill=hx(col)+(255,))
    d.rectangle([0,y0+42,SW,y0+70],fill=hx(col)+(255,))
img=img.filter(ImageFilter.GaussianBlur(1.2))
UPY=TOP-SH-TH   # 뒤쪽 높은 땅의 윗면
for c in range(COLS):
    img.paste(grass_top(c*7+1),(c*TW,UPY));img.paste(side('rock',c*5+2),(c*TW,TOP-SH))
props=[]
rnd=random.Random(21)
for c in range(COLS):
    for j in (0,1): props.append((-1.25+j*0.15,c+rnd.uniform(-.35,.35),'pine' if rnd.random()<.8 else 'bush'))
# ---------- 바닥 칸 ----------
for r in range(ROWS):
    for c in range(COLS):
        x,y=cell(r,c)
        k='pwater' if (r,c) in PZ else 'water' if (r,c) in WATER else 'dirt' if (r,c) in PATH else 'grass'
        img.paste(TX[k].crop((x,y-TOP,x+TW,y-TOP+TH)),(x,y))
# 물가: 위쪽이 땅이면 둑(흙 옆면 4px), 물 위 칸의 밝은 물결 테
d=ImageDraw.Draw(img)
for (r,c) in WATER:
    x,y=cell(r,c)
    if r>0 and (r-1,c) not in WATER:
        d.rectangle([x,y,x+TW-1,y+3],fill=hx(P['dirt'][1])+(255,));d.line([x,y+4,x+TW-1,y+4],fill=hx(P['water'][4])+(255,))
    if c>0 and (r,c-1) not in WATER: d.line([x,y,x,y+TH-1],fill=hx(P['water'][4])+(255,))
# 독물 거품
rnd=random.Random(8)
for (r,c) in PZ:
    x,y=cell(r,c)
    for _ in range(5):
        bx=x+rnd.randrange(6,TW-6);by=y+rnd.randrange(8,TH-6);d.ellipse([bx,by,bx+2,by+2],outline=hx('#c8f07a')+(255,))
# 칸 선(전투 중에만 옅게)
ov=Image.new('RGBA',img.size,(0,0,0,0));od=ImageDraw.Draw(ov)
for r in range(ROWS+1): od.line([0,TOP+r*TH,BW,TOP+r*TH],fill=(10,20,10,55))
for c in range(COLS+1): od.line([c*TW,TOP,c*TW,TOP+BH],fill=(10,20,10,55))
img.alpha_composite(ov)
# ---------- 바닥 표시: 이동 범위, 공격 미리보기, 불바닥 바닥빛, 가스·안개 바닥 빛깔 ----------
def area(cells,fill,edge,inset=1):
    o=Image.new('RGBA',img.size,(0,0,0,0));dd=ImageDraw.Draw(o)
    for (r,c) in cells:
        x,y=cell(r,c);dd.rectangle([x+inset,y+inset,x+TW-1-inset,y+TH-1-inset],fill=fill)
    for (r,c) in cells:   # 바깥 테두리만
        x,y=cell(r,c)
        if (r-1,c) not in cells: dd.line([x+inset,y+inset,x+TW-1-inset,y+inset],fill=edge,width=2)
        if (r+1,c) not in cells: dd.line([x+inset,y+TH-1-inset,x+TW-1-inset,y+TH-1-inset],fill=edge,width=2)
        if (r,c-1) not in cells: dd.line([x+inset,y+inset,x+inset,y+TH-1-inset],fill=edge,width=2)
        if (r,c+1) not in cells: dd.line([x+TW-1-inset,y+inset,x+TW-1-inset,y+TH-1-inset],fill=edge,width=2)
    img.alpha_composite(o)
area(GAS,(170,210,60,60),(200,235,90,200),2)
area(FOG,(235,240,245,70),(245,248,250,190),2)
area(set(MOVE)-{WK},(80,160,255,70),(150,210,255,230),1)
area(set(ATK),(255,70,50,90),(255,140,110,240),1)
# 불바닥: 아랫빛
gl=Image.new('RGBA',img.size,(0,0,0,0));gdw=ImageDraw.Draw(gl)
for (r,c) in FIRE:
    x,y=cell(r,c);gdw.ellipse([x-8,y-6,x+TW+8,y+TH+8],fill=(255,140,40,90))
gl=gl.filter(ImageFilter.GaussianBlur(8));img.alpha_composite(gl)
# ---------- 칸 무늬(왼쪽 위 7×7): 독물·독 가스·안개·불 ----------
ICON={
 'pz':(['..p....','.ppp...','.ppp...','ppPpp..','pPPpp..','.ppp...','.......'],{'p':'#8a5cc8','P':'#d8b8ff'}),
 'gas':(['.ggg...','g...g..','g.g.g..','g..gg..','.gg....','.......','.......'],{'g':'#b8e04a'}),
 'fog':(['.......','ww.ww..','..w..w.','.......','.ww.ww.','w..w...','.......'],{'w':'#f4f8fc'}),
 'fire':(['...o...','..oo...','.oyo...','.oyyo..','oyyyo..','.ooo...','.......'],{'o':'#ff7a1c','y':'#ffe066'}),
}
def icon(r,c,k,slot=0):
    x,y=cell(r,c);x+=3+slot*8;y+=3;rows,pal=ICON[k];dd=img.load()
    for j,row in enumerate(rows):
        for i,ch in enumerate(row):
            if ch!='.':
                dd[x+i,y+j]=hx(pal[ch])+(255,)
                for a,b in ((1,0),(0,1),(-1,0),(0,-1)):   # 검은 테
                    if 0<=i+a<7 and 0<=j+b<7 and rows[j+b][i+a]=='.' and dd[x+i+a,y+j+b][:3]!=(12,10,14): dd[x+i+a,y+j+b]=(12,10,14,255)
for p in PZ: icon(*p,'pz')
for p in GAS: icon(*p,'gas')
for p in FOG: icon(*p,'fog',1 if p in GAS else 0)
for p in FIRE: icon(*p,'fire')
# ---------- 서 있는 것들(뒤 → 앞) ----------
import os
wk=Image.open(os.environ.get('HERO_SPRITE',DST+'/wukong-cell.png')).convert('RGBA')
if wk.width>48 or wk.height>48: wk=wk.crop(((wk.width-48)//2 if wk.width>48 else 0,0,((wk.width-48)//2 if wk.width>48 else 0)+min(48,wk.width),wk.height));FX={'fox':fox(),'bear':bear()}
BUSH=None
def bush(seed):
    w,h=26,18;rnd=random.Random(seed);sh=[]
    for i in range(5): sh.append(('e','leaf',(7+i*3+rnd.uniform(-1,1),11+rnd.uniform(-2,1),5.5,4.5)))
    sh.append(('e','leaf',(13,8,6,4.5)))
    return render(w,h,sh,{'leaf':['#1a3a24','#2a5430','#3f7438','#5c9444','#8bb85a']},tex_noise=noise(w,h,5,seed))
def shadow(cx,cy,w):
    s=Image.new('RGBA',img.size,(0,0,0,0));ImageDraw.Draw(s).ellipse([cx-w//2,cy-4,cx+w//2,cy+3],fill=(10,16,12,110));img.alpha_composite(s)
def stand(im,r,c,alpha=1.0,shw=26,dx=0):
    x,y=cell(r,c);fx=x+TW//2+int(dx*TW);fy=y+31
    shadow(fx,fy,shw)
    if alpha<1:
        a=im.split()[3].point(lambda v:int(v*alpha));im=im.copy();im.putalpha(a)
    img.alpha_composite(im,(fx-im.width//2,fy-im.height+2))
    return fx,fy
cache={}
def prop(kind,seed):
    k=(kind,seed%5)
    if k not in cache: cache[k]={'pine':pine,'boulder':boulder,'bush':bush}[kind](seed%5*7+1)
    return cache[k]
# 뒤쪽 높은 땅의 나무
for i,(rr,cc,kd) in enumerate(sorted(props)):
    im=prop(kd,i);fx=int(cc*TW+TW/2);fy=UPY+TH-6+int((rr+1.25)*40)
    img.alpha_composite(im,(fx-im.width//2,fy-im.height+2))
def puffs(r,c,col,alpha,seed):
    x,y=cell(r,c);rnd=random.Random(seed);o=Image.new('RGBA',img.size,(0,0,0,0));dd=ImageDraw.Draw(o)
    for _ in range(5):
        px_=x+rnd.randrange(2,TW-14);py_=y+rnd.randrange(-6,TH-14);w=rnd.randrange(12,20);h=rnd.randrange(7,11)
        dd.ellipse([px_,py_,px_+w,py_+h],fill=col+(alpha,))
    o=o.filter(ImageFilter.GaussianBlur(2.2));img.alpha_composite(o)
def flames(r,c,seed):
    x,y=cell(r,c);rnd=random.Random(seed);dd=img.load()
    for k in range(4):
        fx=x+8+k*10+rnd.randrange(-2,3);fy=y+TH-6-rnd.randrange(0,10);h=rnd.randrange(7,12)
        for j in range(h):
            w=max(0,int((h-j)/h*3.2))
            for i in range(-w,w+1):
                col='#ffe066' if abs(i)<=w-2 and j<h-2 else '#ff9a2a' if j<h-1 else '#d2421a'
                if 0<=fx+i<SW and 0<=fy-j<SHh: dd[fx+i,fy-j]=hx(col)+(255,)
UI=[]   # 맨 위에 그릴 것(체력 칸 등)
for r in range(ROWS):
    row=[]
    for c in range(COLS):
        if (r,c) in PINES: row.append(('pine',c))
        elif (r,c) in ROCKS: row.append(('boulder',c))
        elif (r,c)==WK: row.append(('wk',c))
        elif (r,c) in FOES: row.append((FOES[(r,c)],c))
    for (r2,c2) in FIRE:
        if r2==r: flames(r2,c2,r2*13+c2)
    for kind,c in row:
        # 커서 칸 바로 앞(아래 줄 같은 칸)의 것은 반투명
        al=0.38 if (r-1,c)==HOVER else 1.0
        if kind=='wk':
            x,y=cell(r,c);ring=Image.new('RGBA',img.size,(0,0,0,0));ImageDraw.Draw(ring).ellipse([x+8,y+25,x+40,y+37],outline=(255,214,70,255),width=2);img.alpha_composite(ring)
            stand(wk,r,c,al,24);UI.append(('hp',r,c,26,30,'#6fd04a'))
        elif kind in ('fox','bear'):
            stand(FX[kind],r,c,al,24 if kind=='fox' else 30);UI.append(('hp',r,c,{'fox':6,'bear':9}[kind] if (r,c)!=(3,9) else 4,{'fox':6,'bear':9}[kind],'#e0483a'))
            if (r,c)==(3,9): UI.append(('st',r,c,'pz'))
        elif kind=='pine':
            x,y=cell(r,c);im=prop('pine',r*13+c);shadow(x+TW//2,y+31,30)
            if al<1: a=im.split()[3].point(lambda v:int(v*al));im=im.copy();im.putalpha(a)
            img.alpha_composite(im,(x+TW//2-im.width//2,y+31-im.height+2))
        elif kind=='boulder':
            x,y=cell(r,c);im=prop('boulder',r*13+c).resize((36,26),Image.NEAREST);shadow(x+TW//2,y+30,34)
            img.alpha_composite(im,(x+TW//2-im.width//2,y+31-im.height+2))
    for (r2,c2) in GAS|FOG:
        if r2!=r: continue
        g=(r2,c2) in GAS;f=(r2,c2) in FOG
        col=(214,236,190) if g and f else (176,214,70) if g else (236,240,246)
        puffs(r2,c2,col,70 if g and not f else 85,r2*31+c2)
# ---------- 맨 위: 공격 미리보기 화살표·충돌, 커서 칸 테두리(가려져도 보이게), 체력 칸 ----------
d=ImageDraw.Draw(img)
x,y=cell(5,8);x1,_=cell(5,9);ay=y+20
d.line([x+30,ay,x1+6,ay],fill=(255,240,220,255),width=3);d.polygon([(x1+8,ay),(x1+1,ay-5),(x1+1,ay+5)],fill=(255,240,220,255))
cx,cy=x1+2,ay-12   # 충돌 별
for k in range(8):
    a=k*math.pi/4;r_=7 if k%2==0 else 3;d.line([cx,cy,cx+r_*math.cos(a),cy+r_*math.sin(a)],fill=(255,226,90,255),width=2)
x,y=cell(*HOVER)
for i in range(0,TW,6): d.line([x+i,y,x+min(TW-1,i+3),y],fill=(255,255,255,255),width=2);d.line([x+i,y+TH-1,x+min(TW-1,i+3),y+TH-1],fill=(255,255,255,255),width=2)
for j in range(0,TH,6): d.line([x,y+j,x,y+min(TH-1,j+3)],fill=(255,255,255,255),width=2);d.line([x+TW-1,y+j,x+TW-1,y+min(TH-1,j+3)],fill=(255,255,255,255),width=2)
for u in UI:
    if u[0]=='hp':
        _,r,c,hp,mx,col=u;x,y=cell(r,c);w=30;bx=x+(TW-w)//2;by=y+TH-2
        d.rectangle([bx-1,by-1,bx+w,by+3],fill=(12,10,14,255));d.rectangle([bx,by,bx+int(w*hp/mx)-1,by+2],fill=hx(col)+(255,))
    else:
        _,r,c,k=u;xx,yy=cell(r,c);rows,pal=ICON[k];dd=img.load();ox,oy=xx+TW-10,yy+TH-12
        for j,row in enumerate(rows):
            for i,ch in enumerate(row):
                if ch!='.': dd[ox+i,oy+j]=hx(pal[ch])+(255,)
# ---------- 빛: 왼쪽 위에서 따뜻하게, 가장자리 어둡게 ----------
lt=Image.new('RGBA',img.size,(0,0,0,0));ld=ImageDraw.Draw(lt)
ld.ellipse([-SW*0.4,-SHh*0.6,SW*0.9,SHh*0.8],fill=(255,226,170,34));lt=lt.filter(ImageFilter.GaussianBlur(60));img.alpha_composite(lt)
vg=Image.new('L',img.size,0);vd=ImageDraw.Draw(vg);vd.ellipse([-SW*0.18,-SHh*0.25,SW*1.18,SHh*1.2],fill=255);vg=vg.filter(ImageFilter.GaussianBlur(40))
dark=Image.new('RGBA',img.size,(6,10,12,150));dark.putalpha(ImageChops.invert(vg).point(lambda v:int(v*0.55)))
img.alpha_composite(dark)
OUT=os.environ.get('MOCK_OUT','battle-mock')
img.save(DST+'/'+OUT+'-1x.png')
# ---------- 두 배로 키우고 아래에 범례 ----------
S2=2;big2=img.resize((SW*S2,SHh*S2),Image.NEAREST)
LH=176;sheet=Image.new('RGBA',(big2.width,big2.height+LH),(24,22,26,255));sheet.alpha_composite(big2,(0,0))
dd=ImageDraw.Draw(sheet)
try: font=ImageFont.truetype('/System/Library/Fonts/AppleSDGothicNeo.ttc',20)
except Exception: font=None
items=[((80,160,255),'이동 범위(3칸)'),((255,70,50),'여의봉 늘리기 미리보기 → 바위에 충돌'),((150,90,210),'독물(보라, 거품)'),((176,214,70),'독 가스(연두 구름)'),((236,240,246),'안개(흰 구름)'),((214,236,190),'독안개(가스+안개, 표시 둘)'),((255,140,40),'불바닥'),((255,255,255),'커서 칸: 앞의 소나무 반투명, 테두리는 맨 위')]
for i,(col,txt) in enumerate(items):
    cx_=20+(i%2)*620;cy_=big2.height+14+(i//2)*40
    dd.rectangle([cx_,cy_+4,cx_+22,cy_+22],fill=col+(255,),outline=(240,240,240,255));dd.text((cx_+32,cy_),txt,fill=(236,230,220,255),font=font)
sheet.save(DST+'/'+OUT+'.png');print('ok',img.size,sheet.size)
