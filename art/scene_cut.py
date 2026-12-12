# 생성된 장면 그림에서 캐릭터·소품을 오려 게임 크기로 줄인다.
# 바깥에서부터 밝은 칸만 따라 지워 나가고(짙은 테두리에서 멈춘다), 같은 배율로 줄여 크기 비율을 지킨다
import sys
from collections import deque
from PIL import Image, ImageDraw, ImageFont
SRC=Image.open('incoming/scene-gen1.webp').convert('RGBA')
def lum(c): return 0.3*c[0]+0.59*c[1]+0.11*c[2]
def cutout(box,dark=70):
    im=SRC.crop(box);W,H=im.size;p=im.load();seen=bytearray(W*H)
    q=deque([(x,0) for x in range(W)]+[(x,H-1) for x in range(W)]+[(0,y) for y in range(H)]+[(W-1,y) for y in range(H)])
    while q:
        x,y=q.popleft()
        if not(0<=x<W and 0<=y<H) or seen[y*W+x]: continue
        seen[y*W+x]=1
        if lum(p[x,y])<dark: continue
        p[x,y]=(0,0,0,0);q.extend(((x+1,y),(x-1,y),(x,y+1),(x,y-1)))
    return im.crop(im.getbbox())
def shrink(im,k,colors=20):
    w,h=max(1,round(im.width*k)),max(1,round(im.height*k));s=im.resize((w,h),Image.BOX)
    a=s.split()[3].point(lambda v:255 if v>140 else 0)
    q=s.convert('RGB').quantize(colors=colors,method=Image.Quantize.MEDIANCUT).convert('RGBA');q.putalpha(a)
    pp=q.load();o=q.copy();oo=o.load()
    for y in range(h):
        for x in range(w):
            if pp[x,y][3]==0 and any(0<=x+dx<w and 0<=y+dy<h and pp[x+dx,y+dy][3] for dx,dy in((1,0),(-1,0),(0,1),(0,-1))): oo[x,y]=(30,18,14,255)
    return o
PARTS={'wukong':(768,430,895,590),'fox':(118,488,262,632),'bear':(272,462,420,642),'shrine':(425,262,562,412),'lantern':(1192,288,1268,420),'burner':(1383,328,1497,428),'bridge':(1048,438,1285,606)}
if __name__=='__main__':
    K=31/150   # 손오공이 32픽셀 높이가 되는 배율, 모두 같은 배율
    outs={}
    for k,b in PARTS.items():
        c=cutout(b);s=shrink(c,K);s.save(f'incoming/cut-{k}.png');outs[k]=s;print(k,c.size,'->',s.size)
    Sc=4;pad=14;font=ImageFont.truetype('/System/Library/Fonts/AppleSDGothicNeo.ttc',16)
    wsum=sum(s.width*Sc+pad for s in outs.values())+pad;hmax=max(s.height for s in outs.values())*Sc
    sheet=Image.new('RGBA',(wsum,hmax+pad*2+24),(207,195,173,255));d=ImageDraw.Draw(sheet);x=pad
    for k,s in outs.items():
        big=s.resize((s.width*Sc,s.height*Sc),Image.NEAREST);sheet.alpha_composite(big,(x,24+pad+hmax-big.height));d.text((x,4),f'{k} {s.width}×{s.height}',fill=(40,30,24),font=font);x+=big.width+pad
    sheet.save('incoming/scene-cuts.png');print('ok')
