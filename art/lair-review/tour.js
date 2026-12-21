const el=id=>document.getElementById(id)
let timer
function say(s){clearTimeout(timer);el('msg').textContent=s;timer=setTimeout(()=>el('msg').textContent='',2300)}
function reset(){
 hero=58;dir=1;walking=0;say('')
}
function refresh(){
 el('grid').setAttribute('aria-pressed',grid)
 el('win').setAttribute('aria-pressed',won)
 el('hint').textContent=won?'북쪽 중앙의 '+r.prize+' 앞에서 Space로 조사해 보세요.':r.tip
 el('rewardTitle').textContent=idx===3||won?'전투 후':'입구 단서'
 el('loot').textContent=idx!==3&&!won?r.hint:r.prize+' · '+r.gain+(r.used?' (사용함)':'')
 if(won&&idx!==3)el('hint').textContent='처치 보상은 경험치 60, 엽전 15닢, 무작위 주재료 1개입니다. '+(r.used?'굴 안의 물건도 사용했습니다.':'북쪽 중앙에서 Space로 조사하세요.')
}
function select(i){
 idx=i;r=rooms[i];won=r.cleared;reset()
 document.body.style.setProperty('--gold','#'+r.pal[7])
 el('title').textContent=r.boss
 el('area').textContent='0'+(idx+1)+'　/　'+r.name
 el('story').textContent=r.story
 el('minion').textContent=r.mob.join(' · ')
 el('terrain').textContent=r.land
 Array.from(el('places').children).forEach((b,j)=>b.setAttribute('aria-pressed',i===j))
 refresh()
}
function move(i){
 dir=i
 const k=hero+[1,-1,-10,10][i]
 if(hero===58&&i===0){say('굴 입구 · 아래쪽은 필드로 이어집니다.');return}
 if(k===50&&hero===51){inspect();return}
 if(k!==58&&(k%10<1||k%10>7||k<11||k>97))return
 if(r.wall.includes(k)||r.wet?.includes(k))return
 if(!won&&r.start.slice(1).includes(k)){say(k===r.start[1]?r.boss:r.mob[r.start.indexOf(k)-2]);return}
 hero=k;walking=time+.09
 if(k===57&&!won)say('전투 시작 위치 · 답사에서는 자유롭게 이동합니다.')
 if(!won&&r.fire?.includes(k))say('불바닥 · 진입 시 화상 2')
}
function inspect(){
 if(hero===58)return say(idx<3&&!won?r.hint:'중앙 입구 · 앞으로 한 칸 이동하세요.')
 if(hero!==51)return say('북쪽 중앙에서 조사할 수 있습니다.')
 if(!won)return say(r.boss+' 처치 후 이용할 수 있습니다.')
 if(r.used)return say('이미 조사했습니다.')
 r.used=true;refresh();say(r.gain)
}
rooms.forEach((a,i)=>{
 const b=document.createElement('button');b.textContent=a.name;b.onclick=()=>select(i);el('places').append(b)
})
el('reset').onclick=reset
el('new').onclick=()=>{newChapter();select(idx);say('새 챕터 · 세 굴의 보상을 섞었습니다.')}
el('grid').onclick=()=>{grid=!grid;refresh()}
el('win').onclick=()=>{won=!won;r.cleared=won;if(!won&&r.start.slice(1).includes(hero))reset();say(won?'승리 후 · 북쪽 보상을 조사하세요.':'전투 전');refresh()}
const arrows=['ArrowDown','ArrowUp','ArrowLeft','ArrowRight']
for(let i of [2,1,0,3]){
 const b=document.createElement('button');b.textContent=['↓','↑','←','→'][i];b.onclick=()=>move(i);el('pad').append(b)
}
document.addEventListener('keydown',e=>{
 if(e.altKey||e.ctrlKey||e.metaKey)return
 if(arrows.includes(e.code)){e.preventDefault();move(arrows.indexOf(e.code));return}
 if(e.code==='Space'){e.preventDefault();if(!e.repeat)inspect();return}
 if(e.repeat)return
 if(/^[1-4]$/.test(e.key))select(+e.key-1)
 if(e.code==='KeyG')el('grid').click()
 if(e.code==='KeyV')el('win').click()
})
select(0)
Promise.all(atlas.map(async im=>{
 await im.decode()
 const c=document.createElement('canvas');c.width=im.width;c.height=im.height
 const g=c.getContext('2d');g.drawImage(im,0,0);im.pixels=g.getImageData(0,0,im.width,im.height).data
})).then(()=>{
 function frame(ms){if(ms/1000-time>.06){time=ms/1000;draw()}requestAnimationFrame(frame)}
 draw();requestAnimationFrame(frame)
})
