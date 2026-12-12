# 손오공 이미지 생성 프롬프트

다른 AI로 손오공 그림을 만들 때 쓰는 규격과 프롬프트다. 받은 그림은 이 저장소에서 픽셀 복원, 팔레트 통일, 배경 제거, 48×48 한 칸 맞춤으로 다듬는다.

## 규격

- 시점: 비스듬히 내려다본 3/4 시점, 정면(나중에 뒤·옆)
- 비율: 2~2.5등신. 최종은 48×48 한 칸 안(발이 칸 아래쪽)
- 그림체: 또렷한 픽셀, 색 20개 안팎, 1픽셀 어두운 갈색 테두리(순수 검정 아님)
- 빛: 왼쪽 위. 밝은 곳은 따뜻하게, 그림자는 보랏빛으로
- 배경: 단색 마젠타(#FF00FF), 바닥·그림자·글자 없음
- 한 장에 한 캐릭터, 가운데, 온몸

## 손오공 생김새

옅은 황갈색 털, 둥근 원숭이 얼굴에 크림색 주둥이, 금빛 눈(화안금정), 자신만만한 웃음. 가는 금테(긴고아) 위로 삐죽한 털. 짧은 붉은 주황 옷에 크림색 V 옷깃과 금빛 단, 청록 허리띠, 호피 치마, 구름무늬 짙은 신(보운리). 오른손에 금빛 고리가 양끝에 달린 붉은 여의봉을 세워 쥔다. 몸 뒤로 말린 꼬리.

## 1. 기본(대기, 정면) - 먼저 이것부터

```
Pixel art game sprite of Sun Wukong, the Monkey King from Journey to the West, as a cute chibi character about 2.5 heads tall. Full body, standing idle, facing the viewer, seen from a high three-quarter top-down angle like a 16-bit RPG overworld sprite. Light tan-brown monkey fur, a round monkey face with a cream-colored muzzle, bright golden eyes and a confident grin. A thin golden circlet on his head with spiky fur tufts above it. Short red-orange robe with a cream V-shaped collar and gold trim, a teal cloth sash tied at the waist, a tiger-skin skirt (orange with dark stripes), dark boots with a small gold cloud pattern. He holds a long red staff with gold caps at both ends upright in his right hand. A curled monkey tail behind him.
Style: clean modern pixel art with crisp, hard-edged, clearly visible pixels, as if a 48x48 sprite was scaled up 8 times. Limited palette of about 20 colors. 1-pixel dark brown outline (not pure black). Light from the top-left, warm highlights, cool purple-tinted shadows.
Composition: one character only, centered, full body, feet near the bottom edge, square image. Plain solid magenta (#FF00FF) background.
No ground, no cast shadow, no text, no border, no blur, no gradient, no anti-aliasing, no background scenery.
```

마음에 드는 한 장이 나오면, 다음부터는 그 그림을 참고 이미지로 같이 넣는다.

## 2. 네 방향(참고 이미지와 함께)

```
Using the attached sprite as the exact character reference, draw the same character in 4 views side by side in one row: front, back, left side, right side. Keep the exact same proportions, colors, outline, pixel size and staff. Same high three-quarter top-down angle, standing idle. Plain solid magenta (#FF00FF) background, evenly spaced, no ground, no shadow, no text.
```

## 3. 공격 자세(참고 이미지와 함께)

```
Using the attached sprite as the exact character reference, draw the same character in an attack pose: thrusting the red staff forward to the right with both hands, body leaning into the strike, tail flicking. Keep the exact same proportions, colors, outline and pixel size. Same high three-quarter top-down angle. Plain solid magenta (#FF00FF) background, no ground, no shadow, no text.
```

## 4. 장면 시안(CrossCode 화면을 참고 이미지로)

참고 이미지에서는 그리는 방식(픽셀 크기, 색 나누기, 벼랑·물가 표현, 시점)만 가져오고 배치·캐릭터·UI는 가져오지 않는다.

```
Use the attached image ONLY as a reference for the art style: 16x16 pixel tiles, crisp hard-edged pixels, top-down 3/4 view, bold saturated colors with clear separation between materials, layered rocky cliffs with dark outlines, teal water with lighter ripples, lush grass with small plant details. Do not copy its layout, characters, trees, objects or UI.

Create an original in-game screenshot of a 2D pixel art action RPG based on the Chinese classic Journey to the West, at the foothills of Black Wind Mountain. In the middle of the screen stands a small sprite of Sun Wukong, the Monkey King, about two tiles tall, facing down: tan monkey fur, thin golden circlet, short red-orange robe with a cream collar, teal sash, tiger-skin skirt, dark boots, holding a red staff with gold caps upright, curled tail.
Around him: a clearing with lime-green grass and golden dirt paths; tall dark-green pines and a small bamboo grove; layered red-brown sandstone cliffs at the top with a thin waterfall falling into a winding teal stream with lotus pads and pink lotus flowers; a small red wooden arched bridge over the stream; the burnt ruins of a small Buddhist temple courtyard on one side (scorched wooden walls, broken roof tiles, red pillars, a stone incense burner, stone lanterns); a tiny roadside earth-god shrine of stone with a red cloth. Two small fox demons in purple robes and a bear soldier holding a spear wait at the edge of the clearing.
Lighting: warm late-afternoon light from the top-left, soft drifting mist near the cliffs, a few falling leaves, soft light rays. Keep the pixels crisp and the floor easy to read.
16:9 landscape, about 1280x720. No text, no letters, no UI, no watermark.
```

## 넣을 때 주의

- 같은 문장 틀을 쓰고, 고친 곳만 바꾼다.
- 상업적으로 써도 되는 서비스인지 이용 조건을 확인한다.
- 특정 게임 이름을 넣지 말고 특징을 말로 적는다.
- 몇 장 뽑아 마음에 드는 것을 고르면 된다. 색이 조금 달라도 팔레트는 다듬을 때 맞춘다.
