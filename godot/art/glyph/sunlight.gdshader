shader_type canvas_item;
render_mode blend_add, unshaded;
// 낮 햇빛(HD-2D 느낌): 방 전체를 덮는 사각형에 더하기로 그린다. 팔레트를 타지 않는 매끈한 빛.
// - 빛줄기: 왼쪽 위(빛이 오는 쪽)에서 오른쪽 아래로 비스듬히 내려오는 굵은 줄·가는 줄 두 겹. 천천히 옆으로 흐르고 숨쉬듯 밝아졌다
//   어두워지며, 줄을 따라 길이가 들쭉날쭉하다
// - 먼지: 빛줄기 안에서만 보이는 도트 하나 크기 먼지가 천천히 떠다니며 반짝인다(20픽셀 칸 다섯에 둘꼴)
// - 눈부심: 화면 왼쪽 위 구석이 따뜻하게 번진다(해가 화면 밖 왼쪽 위에 있는 듯)
// - 빛과 먼지는 도트(px) 칸에 맞춰 칠한다. 숲 안쪽 어둠 막(z 5) 아래(z 4)에 그려 숲 속 빈 어둠에는 빛이 앉지 않는다
// - 무늬는 세계 자리로 정한다(origin: 이 방이 세계에서 놓인 자리). 옆 방으로 넘어갈 때 두 방 빛줄기가 이음매 없이 이어진다
uniform float strength = 1.0;
uniform vec4 sun_color : source_color = vec4(1.0, 0.9, 0.66, 1.0);   // 옅은 금빛(어두우면 갈색으로 보이니 흰 쪽으로)
uniform bool dither = false;   // 켜면 빛 세기를 세 단계로 끊고 경계를 도트마다 4×4 디더로(요기 빛 고리와 같은 옛 게임식). 끄면 매끈(HD-2D)
uniform vec2 dir = vec2(0.45, 0.89);   // 빛이 내려가는 쪽(오른쪽 아래)
uniform float px = 2.0;
uniform vec2 origin = vec2(0.0);   // 이 방 왼쪽 위가 세계에서 놓인 자리(방 자리 × 방 사이)

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy + origin;
}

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

void fragment() {
	vec2 w = floor(world / px) * px;
	vec2 perp = vec2(-dir.y, dir.x);
	float u = dot(w, perp);
	float v = dot(w, dir);
	float t = TIME;
	float r = 0.0;
	r += smoothstep(0.62, 0.8, noise1(u / 140.0 + t * 0.02)) * 0.7;          // 굵은 빛줄기
	r += smoothstep(0.7, 0.84, noise1(u / 46.0 - t * 0.035 + 17.0)) * 0.45;  // 가는 빛줄기
	r = min(r, 1.0) * (0.75 + 0.25 * sin(t * 0.6 + u * 0.013));
	r *= smoothstep(0.2, 0.55, noise1(v / 300.0 + u / 800.0 + 5.0));   // 줄마다 길이가 들쭉날쭉
	if (dither) {
		vec2 d = floor(world / px);
		int b = int(mod(d.y, 4.0)) * 4 + int(mod(d.x, 4.0));
		r = floor(r * 3.0 + (BAYER[b] + 0.5) / 16.0) / 3.0;
	}
	// 먼지: 20픽셀 칸 다섯에 둘꼴로 하나, 칸 안에서 천천히 떠다닌다(도트 하나), 반짝임
	vec2 cell = floor(w / 20.0);
	float h = hash(cell.x * 7.0 + cell.y * 131.0);
	vec2 mote = cell * 20.0 + vec2(4.0 + h * 12.0, 4.0 + fract(h * 7.3) * 12.0)
		+ vec2(sin(t * 0.5 + h * 6.28) * 3.0, cos(t * 0.37 + h * 4.0) * 3.0);
	mote = floor(mote / px) * px;
	float m = (all(equal(w, mote)) && h > 0.6) ? (0.5 + 0.5 * sin(t * 2.0 + h * 30.0)) : 0.0;
	// 눈부심: 화면 왼쪽 위 구석
	float glare = pow(clamp(1.0 - distance(SCREEN_UV, vec2(-0.05, -0.1)) / 0.9, 0.0, 1.0), 2.0);
	float a = (r * 0.36 + m * r * 0.7 + glare * 0.1) * strength;
	COLOR = vec4(sun_color.rgb * a, 1.0);
}
