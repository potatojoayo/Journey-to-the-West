// node export.cjs 로 답사 시안의 배경과 보스 도트를 게임용으로 내보낸다.
const fs=require('fs'),path=require('path'),{chromium}=require('playwright')
;(async()=>{
 const browser=await chromium.launch(process.env.CHROMIUM?{executablePath:process.env.CHROMIUM}:{})
 try{
 const page=await browser.newPage()
 await page.goto(require('url').pathToFileURL(path.join(__dirname,'index.html')).href)
 await page.waitForFunction(()=>atlas.every(im=>im.pixels))
 const images=await page.evaluate(()=>{
  const out={}
  const save=name=>out[name]=canvas.toDataURL().split(',')[1]
  // 소품은 플레이 중 배치하므로 배경에는 남기지 않는다.
  const old=shrine
  shrine=()=>{r.prize='';old()}
  for(let i=0;i<4;i++){
   select(i);time=0;seed=311+i;won=true;P=r.pal.map(c=>'#'+c)
   stage();for(const k of r.wall)obstacle(k)
   save('room'+i)
  }
  canvas.width=256;canvas.height=32
  for(let i=0;i<4;i++){
   const gray=base.map((_,k)=>'rgb('+Array(3).fill(Math.round(255*k/7))+')')
   for(let j=0;j<4;j++)for(let k=0;k<2;k++)pattern(i*64+j*16+8,14+k*17,bosses[i],gray)
  }
  save('bosses')
  canvas.width=128;canvas.height=32
  P=['090807','362420','975436','ed9744','fff2cc','705451','e74e27','ffcf65'].map(c=>'#'+c)
  pattern(16,30,'5...........5/55..77777..55/.55555555555./..233333332../..222727222../...2222222.../....5...5..../...55...55...')
  flame(16,22,2)
  P=rooms[1].pal.map(c=>'#'+c);spring(48,30)
  for(let j=0;j<2;j++)sprite(atlas[2],32*j,0,80+j*32,31,base.map(c=>'#'+c),32,32)
  save('prizes')
  return out
 })
 for(const [name,data] of Object.entries(images))fs.writeFileSync(path.join(__dirname,'../../godot/art/lairs/'+name+'.png'),Buffer.from(data,'base64'))
 }finally{await browser.close()}
})()
