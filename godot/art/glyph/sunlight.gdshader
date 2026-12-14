shader_type canvas_item;
render_mode blend_add, unshaded;
// 낮 햇빛(HD-2D 느낌): 방을 덮는 사각형에 더하기로 그린다. 팔레트를 타지 않는 매끈한 빛.
// 빛은 화면에 붙어 있다(무늬를 화면 픽셀 자리로 정한다): 걷거나 옆 방으로 넘어가도 빛줄기는 화면 그 자리에 머문다
// - 빛줄기: 왼쪽 위(빛이 오는 쪽)에서 오른쪽 아래로 비스듬히 내려오는 빛 띠 RAYS개. 띠마다 따로 한 생애(8~15초) 동안
//   서서히 생겼다가 → 천천히 옆으로 흐르며 → 서서히 사라지고, 다음 생애에는 다른 자리·굵기·세기로 다시 생긴다(띠마다 박자가 달라
//   늘 두세 줄쯤 보인다). 줄을 따라 군데군데 끊기고 이어지며, 빛이 오는 왼쪽 위가 밝고 오른쪽 아래로 갈수록 옅다
// - 먼지: 빛줄기 안에서만, 드문드문(28픽셀 칸 다섯에 하나꼴) 도트 하나 크기로 천천히 떠다니며 은은하게 반짝인다
// - 눈부심: 화면 왼쪽 위 구석이 따뜻하게 번진다(해가 화면 밖 왼쪽 위에 있는 듯)
// - 빛은 화면 도트(px: 도트 하나의 화면 픽셀, 가까이 2·넓게 1) 칸에 맞춰 칠한다. 숲 안쪽 어둠 막(z 5) 아래(z 4)에 그려 숲 속 빈 어둠에는 빛이 앉지 않는다
uniform float strength = 1.0;
uniform vec4 sun_color : source_color = vec4(1.0, 0.9, 0.66, 1.0);   // 옅은 금빛(어두우면 갈색으로 보이니 흰 쪽으로)
uniform bool dither = false;   // 켜면 빛 세기를 세 단계로 끊고 경계를 도트마다 4×4 디더로(요기 빛 고리와 같은 옛 게임식). 끄면 매끈(HD-2D)
uniform vec2 dir = vec2(0.45, 0.89);   // 빛이 내려가는 쪽(오른쪽 아래)
uniform float px = 2.0;

const float BAYER[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

float hash(float n) {
	return fract(sin(n * 12.9898) * 43758.5453);
}

float noise1(float x) {
	float i = floor(x);
	float f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(hash(i), hash(i + 1.0), f);
}

const int RAYS = 7;

void fragment() {
	vec2 S = 1.0 / SCREEN_PIXEL_SIZE;          // 화면 크기(픽셀)
	vec2 sp = SCREEN_UV * S;                   // 화면 픽셀 자리(왼쪽 위가 0)
	vec2 w = floor(sp / px) * px;
	vec2 perp = vec2(-dir.y, dir.x);
	float u = dot(w, perp);                    // 빛줄기를 가로지르는 자리
	float v = dot(w, dir);                     // 빛줄기를 따라 내려온 거리
	float u0 = min(0.0, S.x * perp.x) + min(0.0, S.y * perp.y);   // 화면이 덮는 u 범위
	float u1 = max(0.0, S.x * perp.x) + max(0.0, S.y * perp.y);
	float vmax = dot(S, dir);
	float t = TIME;
	float r = 0.0;
	for (int i = 0; i < RAYS; i++) {
		float fi = float(i);
		float per = 8.0 + hash(fi * 3.17 + 1.0) * 7.0;              // 한 생애 8~15초
		float ph = t / per + hash(fi * 7.71 + 2.0);                 // 띠마다 박자를 어긋나게
		float k = floor(ph);                                        // 몇 번째 생애
		float f = fract(ph);                                        // 생애 안 0 → 1
		float life = smoothstep(0.0, 0.35, f) * (1.0 - smoothstep(0.6, 1.0, f));   // 서서히 생겼다 서서히 사라짐
		float s = fi * 17.0 + k * 5.3;                              // 생애마다 새 자리·굵기·세기
		float c = mix(u0 - 40.0, u1 + 40.0, hash(s)) + (f - 0.5) * mix(-70.0, 70.0, hash(s + 3.0));   // 사는 동안 천천히 옆으로
		float hw = mix(8.0, 34.0, hash(s + 1.0) * hash(s + 1.0));   // 반폭(가는 줄이 더 많게)
		float a = mix(0.45, 1.0, hash(s + 2.0));
		float d = abs(u - c) / hw;
		float len = smoothstep(0.15, 0.5, noise1(v / 220.0 + s * 3.7 + t * 0.04));   // 줄을 따라 끊기고 이어짐(천천히 바뀜)
		r += life * a * (1.0 - smoothstep(0.35, 1.0, d)) * len;
	}
	r = min(r, 1.0) * mix(1.0, 0.55, clamp(v / vmax, 0.0, 1.0));   // 왼쪽 위가 밝고 오른쪽 아래로 옅게
	if (dither) {
		vec2 dd = floor(sp / px);
		int b = int(mod(dd.y, 4.0)) * 4 + int(mod(dd.x, 4.0));
		r = floor(r * 3.0 + (BAYER[b] + 0.5) / 16.0) / 3.0;
	}
	// 먼지: 28픽셀 칸마다 자리 하나, 다섯에 하나꼴만 있다. 칸 안에서 천천히 떠다니고(도트 하나) 은은하게 반짝인다. 빛줄기 밖은 안 보인다
	vec2 cell = floor(w / 28.0);
	float h = hash(cell.x * 7.0 + cell.y * 131.0);
	vec2 mote = cell * 28.0 + vec2(6.0 + h * 16.0, 6.0 + fract(h * 7.3) * 16.0)
		+ vec2(sin(t * 0.3 + h * 6.28) * 4.0, cos(t * 0.23 + h * 4.0) * 4.0);
	mote = floor(mote / px) * px;
	float m = (all(equal(w, mote)) && h > 0.8) ? (0.6 + 0.4 * sin(t * 1.2 + h * 30.0)) : 0.0;
	// 눈부심: 화면 왼쪽 위 구석
	float glare = pow(clamp(1.0 - distance(SCREEN_UV, vec2(-0.05, -0.1)) / 0.9, 0.0, 1.0), 2.0);
	float al = (r * 0.4 + m * r * 0.45 + glare * 0.1) * strength;
	COLOR = vec4(sun_color.rgb * al, 1.0);
}
