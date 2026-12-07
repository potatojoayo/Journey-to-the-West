# 텍스처·소품 견본 판(배경 시험과 같은 색)
import sys
exec(open(__file__.replace('bg_tiles.py','bg_common.py'),encoding='utf-8').read())
items=[grass_top(1),dirt_top(2),rock_top(3),water_top(4),side('dirt',5,2),side('rock',6,2)]
S=3;wd=sum(i.width*S+12 for i in items)+12
sheet=Image.new('RGB',(wd,TH*S+SH*2*S+180),hx('#2a2622'));x=12
for im in items:
    sheet.paste(im.resize((im.width*S,im.height*S),Image.NEAREST),(x,12));x+=im.width*S+12
pn=pine(1).resize((40*S,70*S),Image.NEAREST);sheet.paste(pn,(12,SH*2*S+20),pn)
for i,sd in enumerate((2,11,20)):
    bo=boulder(sd).resize((30*S,22*S),Image.NEAREST);sheet.paste(bo,(150+i*100,SH*2*S+120),bo)
sheet.save(DST+'/bg-tiles.png');print('ok')
