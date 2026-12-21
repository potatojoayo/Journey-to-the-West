const canvas=document.querySelector('canvas'),ctx=canvas.getContext('2d')
const base=['080a0b','12302e','2c8a86','9bd34f','eef3dc','b0703a','e24b3b','f4c64e']
let idx=0,r=rooms[0],seed=1,time=0,P=[],hero=58,dir=1,won=false,grid=false,walking=0
const X=k=>56+16*Math.floor(k/10)+8,Y=k=>40+16*(k%10)
const rand=n=>Math.floor(((seed=(Math.imul(1664525,seed)+1013904223)>>>0)/4294967296)*n)
function box(x,y,w,h,c,a=1){
 ctx.fillStyle=typeof c==='number'?P[c]:c;ctx.globalAlpha=a;ctx.fillRect(Math.round(x),Math.round(y),w,h);ctx.globalAlpha=1
}
function light(x,y,R,c,a){
 const g=ctx.createRadialGradient(x,y,0,x,y,R)
 g.addColorStop(0,P[c]);g.addColorStop(1,P[c]+'00');ctx.globalCompositeOperation='screen'
 box(x-R,y-R,2*R,2*R,g,a);ctx.globalCompositeOperation='source-over'
}
function pattern(x,y,s,p=P,z=1){
 const rows=s.split('/');rows.forEach((l,j)=>[...l].forEach((a,i)=>{if(a!=='.')box(x+z*(i-(l.length>>1)),y+z*(j-rows.length+1),z,z,p[+a])}))
}
const atlas=sheets.map(src=>{const im=new Image();im.src=src;return im})
function sprite(im,sx,sy,x,y,p,w=16,h=16){
 const data=im.pixels
 for(let j=0;j<h;j++)for(let i=0;i<w;i++){
  const k=((sy+j)*im.width+sx+i)*4
  if(data[k+3])box(x+i-w/2,y+j-h+1,1,1,p[Math.round(data[k]*7/255)])
 }
}
function flame(x,y,n=1){
 const t=Math.floor(time*6+x)%3
 for(let i=0;i<n;i++){
  const a=x+6*i-3*(n-1),d=(i+t)%3
  box(a-3,y-4,7,4,6);box(a-2,y-7,4,5,6);box(a-2+d,y-8-d,2,5,3)
  box(a-3,y-5+d,5,4,3);box(a-1,y-4,3,4,7);box(a,y-2,1,2,4)
  box(a+2-d,y-13+d,1,2,7)
 }
 light(x,y-4,16+n*4,3,.34)
}
function stone(x,y,w,h,lit=1){
 for(let j=0;j<h;j++){
  const u=j/h,b=Math.floor(w*(.38+.59*Math.sqrt(1-(1-u)**2))),l=x-(b>>1)+Math.floor((1-u)*2)
  box(l,y-h+j,b,1,0)
  if(j%2===0){
   box(l+1,y-h+j,b-2,1,1)
   box(l+1,y-h+j,Math.floor(b*.64),1,2,lit)
   box(l+1,y-h+j,Math.max(1,Math.floor(b*(.44-u*.4))),1,j===0?4:3,lit)
  }
 }
}
function crag(x,y,w,h,v){
 for(let j=0;j<h;j+=2){
  let m=Math.floor(w*(1-j/h)*.6)+rand(4),b=w-m
  box(x+m/2,y-h+j,b,3,0)
  box(x+m/2,y-h+j,b,1,1,v)
  box(x+m/2,y-h+j,1+rand(1+Math.floor(b*.5)),1,2,v*.6)
  if(rand(4)===0)box(x+m/2,y-h+j,2,1,3,v*.6)
 }
}
function pagoda(x,y,w){
 for(let j=0;j<6;j++){
  let a=w-13+j*3
  box(x-a,y+j*2,2*a,2,0);box(x-a,y+j*2,2*a,1,j===5?3:2)
  for(let i=0;i<a*2;i+=5)box(x-a+i,y+j*2,1,1,5)
 }
 for(let s of [-1,1])for(let j=0;j<5;j++)box(x+s*(w+j)-1,y+10-j,3,1,j===4?7:3)
}
function chain(x,y,n){
 for(let i=0;i<n;i++){box(x,y+3*i,1,2,5);box(x-1,y+3*i+2,3,1,2)}
}
function hanging(x,y){
 chain(x,y,4);box(x-3,y+11,7,2,5);box(x-4,y+13,9,8,6);box(x-3,y+13,4,8,3);box(x-2,y+14,2,6,7)
 box(x-3,y+21,7,2,5);box(x,y+23,1,5,6);light(x,y+17,20,3,.34)
}
function spring(x,y){
 for(let j=0;j<7;j++)box(x-9+j%2,y-j,19-j%2*2,1,j%2?1:2)
 box(x-7,y-7,15,1,3);box(x-6,y-5,13,2,0);box(x-4,y-5,8,1,4)
 for(let k=0;k<4;k++)box(x-4+k*3,y-8-((k*3+time*5)%8),1,1,4)
 light(x,y-6,15,3,.45)
}
function shrine(){
 const x=144
 for(let s of [-1,1]){
  const a=x+s*28
  if(idx===2||idx===3){
   box(a-4,8,9,40,1);box(a-4,9,2,38,2);box(a-2,10,1,34,3)
   for(let j of [17,20,40,45])box(a-6,j,13,2,5)
  }
  if(idx===0||idx===3){
   for(let i=0;i<15;i++)box(x+s*(12+2*i),22-Math.floor(i*i/18),2,1,i%2?5:2)
   const b=a+s*12
   box(b-6,12,13,25,1);box(b-6,12,1,24,idx===0?5:2);box(b+6,12,1,24,2)
   box(b-7,11,15,2,5);box(b-2,16,5,1,3);box(b-1,19,3,9,2)
   for(let j=0;j<5;j++)box(b-5+j*2,37,1,rand(5)+1,2)
   pattern(b,30,'...3.../..323../.3.2.3./...2.../..323../.3.2.3./...3...')
  }
 }
 if(idx===0){
  pattern(x,32,'2...........2/32.........23/312..222..213/3112222222113/.23333333332./.23222222232./..147212741../..112333211../...1322231.../...13...31.../....4...4....',P,2)
 }else if(idx===1){
  for(let j=-2;j<=2;j++){
   const a=x+j*9
   for(let y=0;y<46;y+=2){
    box(a,y,7,1,2,.45);box(a+(Math.floor(time*12+y+j*2)%5),y,2,1,3,.8)
   }
   light(a,41,20,3,.14)
  }
  for(let i=0;i<17;i++)box(x-27+rand(54),42+rand(6),rand(6)+1,1,3)
 }else{
  box(117,8,54,34,0)
  for(let j=0;j<12;j++)box(121+j*4,17,1,24,1)
  pagoda(x,6,37)
  if(idx===2){for(let a of [108,180])hanging(a,10);box(x-12,21,25,6,1);box(x-9,23,19,1,5)}
  else{
   for(let j=0;j<19;j++){
    let a=j*.43,d=2+j*.52
    box(x+Math.cos(a)*d-2,29+Math.sin(a)*d,5,1,j%3?3:7)
   }
  }
 }
 if(r.prize==="선단 화로"){
  pattern(x,46,'5...........5/55..77777..55/.55555555555./..233333332../..222727222../...2222222.../....5...5..../...55...55...')
  if(!r.used)flame(x,38,2)
 }else if(r.prize==="영천")spring(x,46)
 else if(r.prize) sprite(atlas[2],r.used?32:0,0,x,48,base.map(c=>'#'+c),32,32)
 if(won&&r.prize&&!r.used)pattern(x,28+Math.round(Math.sin(time*3)), '..7../.747./74.47/.747./..7..')
}
function pool(x,y){
 for(let j=0;j<16;j++){
  box(x-8,y-8+j,16,1,j%3===0?1:0)
  if(j%3===0)box(x-7+rand(8),y-8+j,rand(5)+1,1,2)
 }
 box(x-5+Math.round(Math.sin(time*2)),y-3,6,1,3);box(x+1,y+4,3,1,4)
}
function walls(){
 for(let i=0;i<50;i++)crag(rand(285),30+rand(20),8+rand(19),20+rand(35),.25+rand(5)*.12)
 for(let s of [-1,1])for(let i=0;i<27;i++){
  const j=rand(58),x=144+s*(84+j)-8,y=44+rand(137)
  if(idx===1)pool(x,y)
  crag(x,y,9+rand(16),16+rand(32),1-j/68)
 }
 for(let s of [-1,1]){
  for(let i=0;i<6;i++){
   const x=144+s*81,y=58+19*i
   if(idx===2){
    box(x-6,y-18,13,20,1);box(x-6,y-18,1,20,3)
    for(let j=0;j<3;j++)box(x-5,y-16+6*j,10,2,rand(2)?5:2)
    box(x-7,y,15,1,3)
   }else crag(x-8,y+5,14,18+rand(23),.85)
  }
 }
 for(let i=0;i<20;i++){
  const x=rand(238)+18
  if(x<114||x>154)crag(x,198+rand(12),11+rand(24),22+rand(19),.55)
 }
}
function stage(){
 box(0,0,288,192,0);walls()
 box(72,48,144,112,0);box(120,160,48,32,0)
 for(let i=0;i<430;i++){
  let x=74+rand(138),y=49+rand(110)
  box(x,y,1+rand(3),1,rand(14)?1:5,.25+rand(5)*.1)
 }
 if(idx>=2){
  for(let i=0;i<9;i++)for(let j=0;j<7;j++){
   let x=72+i*16,y=48+j*16
   box(x,y,15,15,1,.22);box(x,y,rand(14),1,2,.24)
  }
 }
 for(let x of [71,216])box(x,48,1,112,2,.68)
 for(let x=72;x<216;x+=4){
  box(x,47,3,1,2);if(x<136||x>=152)box(x,160,3,1,2)
 }
 for(let j=0;j<7;j++){box(134-j,163+j*4,20+j*2,3,1);box(134-j,163+j*4,20+j*2,1,5,.87)}
 for(let a of [124,164]){
  stone(a,172,12,7);box(a-2,155,5,11,1);box(a-2,155,1,11,3);box(a-4,156,9,2,5);flame(a,155)
 }
 for(let x of [61,227])for(let y of [70,127]){
  box(x-2,y-2,5,10,1);box(x-4,y-2,9,2,5);flame(x,y-2);light(x,y-4,35,3,.23)
 }
 shrine()
 for(let k of r.wet||[])pool(X(k),Y(k))
 for(let k of r.fire||[])if(!won){box(X(k)-7,Y(k)-6,14,13,6,.22);flame(X(k),Y(k)+4,2)}
 if(idx===3)for(let j=0;j<5;j++){
  const x=92+(j*49+Math.floor(time*14))%100,y=65+j*20
  box(x,y,17,1,2,.55);box(x+15,y-2,5,1,3,.52);box(x+19,y-4,1,2,3,.7)
 }
 for(let i=0;i<60;i++){
  let x=rand(244)+22,y=(rand(190)+190-Math.floor(time*3)%190)%190
  if(x<72||x>216||y<48||y>160)box(x,y,1,1,i%4?3:4,.65)
 }
}
function obstacle(k){
 const x=X(k),y=Y(k)+6
 if(idx===0){stone(x-1,y,14,13);stone(x+5,y,7,6)}
 if(idx===1){
  for(let i=0;i<3;i++){
   let h=[12,21,8][i],a=x-6+i*5
   for(let j=0;j<h;j++){let b=Math.floor(j*3/h);box(a-b,y-h+j,1+b*2,1,2);box(a-b,y-h+j,1,1,j<5?4:3)}
  }
  box(x-7,y,15,1,3)
 }
 if(idx===2){
  box(x-7,y-16,15,17,1);box(x-8,y-16,17,1,7)
  for(let j=0;j<2;j++){
   box(x-6,y-14+7*j,13,5,0)
   for(let i=0;i<4;i++)box(x-5+i*3,y-13+7*j,2,4,[5,6,3,2][(i+j+k)%4])
   box(x-7,y-9+7*j,15,1,3)
  }
 }
 if(idx===3){
  box(x-5,y-23,11,23,1);box(x-5,y-21,2,19,2);box(x-3,y-21,1,19,3)
  for(let j of [0,3,20,23]){box(x-7,y-j,15,2,2);box(x-7,y-j,15,1,j===20?7:3)}
  pattern(x+1,y-7,'.7./727/.2./.2./727/.7.')
 }
}
// 보스 위치를 표시하는 답사용 도트. 일반 요괴와 오공은 게임 원본.
const bosses=[
'..4.........4../..34.......43../..324..4..423../..23244444232../...244444442.../.4442244422444./..24260406242../...224000422.../..42224442224../.5443666663445./.2543222223452./..56222722265../..5.1111111.5../....22...22..../...133...331...',
'......44......./....444444...../...43333444..3./..4444444444.5./..4324444234.5./..4402442044.5./...44455444..5./..433344433445./..443244423435./.4432244422345./.4322244422235./..442244422445./...442222244.5./..444433344445./.3333222223333.',
'.......7......./.....77777...../.....76667...../....7777777..7./....4555554.777/...5440440445.5./....4455544..5./..664444444665./.6673444443765./.6766344436675./.5676634366765./.5667667667665./...667666766.5./..766677766675./..111.....111..',
'..555.....555../.5212555552125./.5222222222225./..22222222222../.2221122211222./.2217611167122./.2222555552222./722255000552227/272225555522272/127222222222721/112776666677211/.1222777772221./..22222122222../..21112.21112../.15555...55551.'
]
function shadow(x,y){box(x-7,y+5,14,3,0);box(x-5,y+4,10,1,0)}
function draw(){
 seed=311+idx;P=r.pal.map(c=>'#'+c);stage()
 if(grid){
  for(let i=0;i<=9;i++)for(let j=0;j<112;j+=4)box(72+i*16,48+j,1,2,3,.68)
  for(let i=0;i<=7;i++)for(let j=0;j<144;j+=4)box(72+j,48+i*16,2,1,3,.68)
  for(let k of r.wall)box(X(k)-7,Y(k)-7,14,14,6,.35)
  for(let k of [57,58])box(X(k)-8,Y(k)-8,16,16,7,.18)
 }
 let [,b,...mobs]=r.start
 const colors=base.map(c=>'#'+c)
 for(let j=1;j<=8;j++){
  for(const k of r.wall)if(k%10===j)obstacle(k)
  if(!won&&b%10===j){
   const x=X(b),y=Y(b);shadow(x,y);light(x,y,19,6,.18)
   pattern(x,y+5,bosses[idx]);pattern(x,y-12+Math.round(Math.sin(time*3)),'.7./747/.7.')
  }
  if(!won)mobs.forEach((m,i)=>{
   if(m%10!==j)return
   shadow(X(m),Y(m));sprite(atlas[1],r.art[i]*64,64,X(m),Y(m)+6,colors)
  })
  if(hero%10===j){
   shadow(X(hero),Y(hero));light(X(hero),Y(hero),24,7,.1)
   const walk=walking>time
   sprite(atlas[0],dir*16,walk?16:64,X(hero),Y(hero)+(walk?4:6),colors)
  }
 }
}
