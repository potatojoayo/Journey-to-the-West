# 받은 생성 그림 다듬기: 바깥 배경을 모서리에서부터 지우고(흰색·마젠타), 잘라서 높이 h로 줄이고, 색을 줄이고, 어두운 테두리를 두른다
import sys
from collections import deque
from PIL import Image
def clean(path,bg='auto',tol=42):
    im=Image.open(path).convert('RGBA');W,H=im.size;px=im.load()
    ref=px[2,2][:3] if bg=='auto' else bg
    near=lambda c:sum(abs(a-b) for a,b in zip(c[:3],ref))<=tol
    seen=bytearray(W*H);q=deque([(0,0),(W-1,0),(0,H-1),(W-1,H-1)])
    while q:
        x,y=q.popleft()
        if not(0<=x<W and 0<=y<H) or seen[y*W+x]: continue
        seen[y*W+x]=1
        if not near(px[x,y]): continue
        px[x,y]=(0,0,0,0);q.extend(((x+1,y),(x-1,y),(x,y+1),(x,y-1)))
    return im.crop(im.getbbox())
def shrink(cut,h,colors=24):
    w=max(1,round(cut.width*h/cut.height));im=cut.resize((w,h),Image.BOX)
    a=im.split()[3].point(lambda v:255 if v>120 else 0)
    rgb=im.convert('RGB').quantize(colors=colors,method=Image.Quantize.MEDIANCUT).convert('RGBA');rgb.putalpha(a)
    # 어두운 테두리: 바깥 빈칸 중 몸에 닿은 칸
    p=rgb.load();o=rgb.copy();q=o.load();W,H=rgb.size
    for y in range(H):
        for x in range(W):
            if p[x,y][3]==0 and any(0<=x+dx<W and 0<=y+dy<H and p[x+dx,y+dy][3] for dx,dy in((1,0),(-1,0),(0,1),(0,-1))): q[x,y]=(34,18,16,255)
    return o
if __name__=='__main__':
    cut=clean(sys.argv[1]);print(cut.size)
