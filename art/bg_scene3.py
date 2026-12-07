# 배경 시험 3: 판이 보이지 않게. 화면보다 넓은 지도를 만들고 카메라를 그 안쪽으로 잘라, 화면 전체가 필드가 되게 한다
import math, random, sys
exec(open(__file__.replace('bg_scene3.py','bg_common.py'),encoding='utf-8').read())
def bush(seed):
    w,h=26,18;rnd=random.Random(seed);sh=[]
    for i in range(5): sh.append(('e','leaf',(7+i*3+rnd.uniform(-1,1),11+rnd.uniform(-2,1),5.5,4.5)))
    sh.append(('e','leaf',(13,8,6,4.5)))
    return render(w,h,sh,{'leaf':['#1a3a24','#2a5430','#3f7438','#5c9444','#8bb85a']},tex_noise=noise(w,h,5,seed))
C=14;Rn=10
HG=[[3]*C,[2]*C,[1]*C]+[[0]*C for _ in range(7)]
TT=[['grass']*C,['grass']*C,['grass']*C]+[['grass']*C for _ in range(7)]
for (r,c) in [(2,6),(3,6),(3,5),(4,5),(5,5),(5,4),(6,4),(7,4),(7,3),(8,3),(9,3),(9,2)]: TT[r][c]='dirt'
for (r,c) in [(5,9),(5,10),(6,9),(6,10),(7,10),(8,10),(8,11),(9,11)]: TT[r][c]='water'
ROWS,COLS=Rn,C;TOP=150;W=COLS*TW;Hg=TOP+ROWS*TH+SH+6
BIG={k:big(k,i*17+3) for i,k in enumerate(['grass','dirt','rock','water'])} if False else None
exec(open(__file__.replace('bg_scene3.py','bg_scene2.py'),encoding='utf-8').read().split("BIG={k:big")[0].split("ROWS,COLS=len(HG),len(HG[0])")[1].split('\n',1)[1])
BIG={k:big(k,i*17+3) for i,k in enumerate(['grass','dirt','rock','water'])}
src2=open(__file__.replace('bg_scene3.py','bg_scene2.py'),encoding='utf-8').read()
body=src2.split("BIG={k:big(k,i*17+3) for i,k in enumerate(['grass','dirt','rock','water'])}")[1].split("# ---------- 원근")[0]
exec(body)
# ---------- 원근 ----------
src_persp=src2.split("# ---------- 원근")[1].split("groundP=")[0]
src_persp=src_persp.split('\n',1)[1]
exec(src_persp.replace("k=0.16;OW=W;OH=Hg","k=0.13;OW=W;OH=Hg").replace("quad=[(k*W,18),(W-k*W,18),(W,Hg),(0,Hg)]","quad=[(k*W,0),(W-k*W,0),(W,Hg),(0,Hg)]"))
groundP=ground.transform((OW,OH),Image.PERSPECTIVE,inv,Image.NEAREST)
out=Image.new('RGBA',(OW,OH),hx('#1e3424')+(255,))
# 숲 뒤 배경: 겹겹 나무 꼭대기(하늘이 안 보이게)
rnd=random.Random(5)
for layer,(y0,col) in enumerate(((0,'#25412c'),(18,'#2d4d32'),(36,'#355a38'))):
    d=ImageDraw.Draw(out)
    for x in range(-20,OW+20,14):
        hgt=rnd.randint(26,44);d.polygon([(x,y0+60),(x+7,y0+60-hgt),(x+14,y0+60)],fill=hx(col)+(255,))
    d.rectangle([0,y0+58,OW,y0+90],fill=hx(col)+(255,))
out=out.filter(ImageFilter.GaussianBlur(1.5))
out.alpha_composite(groundP)
# ---------- 소품: 위쪽 숲은 빽빽하게, 양옆도 나무, 들판에는 덤불·바위 ----------
items=[]
rnd=random.Random(21)
for r0 in (0,1):
    for c in range(COLS):
        for j in range(2): items.append((r0,c,rnd.uniform(-0.3,0.3)+j*0.5-0.25,'pine' if rnd.random()<.85 else 'bush'))
for c in range(COLS):
    if rnd.random()<0.65 and c not in (6,): items.append((2,c,rnd.uniform(-.3,.3),'pine' if rnd.random()<.6 else 'bush'))
for r in range(3,ROWS):
    for c in (0,1,12,13):
        if TT[r][c]!='water' and rnd.random()<0.75: items.append((r,c,rnd.uniform(-.3,.3),'pine' if (c in (0,13) or rnd.random()<.4) else 'bush'))
for (r,c,kd) in [(4,7,'boulder'),(6,2,'bush'),(8,6,'bush'),(7,8,'boulder'),(4,11,'bush'),(9,7,'boulder'),(3,9,'bush')]: items.append((r,c,0,kd))
WK=(6,7)
busy={WK}|{(r,c) for (r,c,_,_) in items}
for _ in range(26):
    r=rnd.randrange(3,ROWS);c=rnd.randrange(2,12)
    if TT[r][c] in ('dirt','water') or (r,c) in busy or abs(r-WK[0])+abs(c-WK[1])<=1: continue
    busy.add((r,c));items.append((r,c,rnd.uniform(-.3,.3),'bush' if rnd.random()<.7 else 'boulder'))
items.sort(key=lambda t:(t[0],t[1]))
cache={}
def get(kind,seed):
    key=(kind,seed%6)
    if key not in cache: cache[key]={'pine':pine,'bush':bush,'boulder':boulder}[kind](seed%6*7+1)
    return cache[key]
wk=Image.open(DST+'/wukong-hd.png').convert('RGBA');WK=(6,7)
placed=False;FOCUS=0
def stand(r,c,dx,img,shw):
    global out
    gx,gy=F(c*TW+TW/2+dx*TW,ytop(r,c)+TH*0.6);gx,gy=int(gx),int(gy)
    sh=Image.new('RGBA',out.size,(0,0,0,0));ImageDraw.Draw(sh).ellipse([gx-shw//2+3,gy-3,gx+shw//2+5,gy+5],fill=(16,22,30,100));out.alpha_composite(sh)
    out.alpha_composite(img,(gx-img.width//2,gy-img.height+4));return gx,gy
for i,(r,c,dx,kd) in enumerate(items):
    if not placed and (r,c)>=WK:
        gx,gy=stand(WK[0],WK[1],0,wk,28);FOCUS=gy-24;placed=True
    stand(r,c,dx,get(kd,i),30 if kd=='pine' else 24)
if not placed: gx,gy=stand(WK[0],WK[1],0,wk,28);FOCUS=gy-24
# ---------- 카메라: 손오공을 가운데쯤 두고 지도 안쪽만 잘라 낸다 ----------
VW,VH=480,360
cx0=max(int(k*W)+4,min(OW-int(k*W)-4-VW,gx-VW//2))
cy0=max(0,min(OH-VH-4,gy-int(VH*0.70)))
# 잘라 낸 창의 윗변이 사다리꼴 안에 들도록 확인
top_left=F(0,0)[0];assert cx0>=top_left-1,(cx0,top_left)
view=out.crop((cx0,cy0,cx0+VW,cy0+VH))
FOCUS-=cy0
base=view.convert('RGB');OW,OH=VW,VH
post=src2.split("base=out.convert('RGB')")[1]
post=post.replace("TOP+10-y","40-y").replace("DST+'/bg-scene.png'","DST+'/bg-field.png'")
exec(post)
