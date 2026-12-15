// 팔레트 + 빛 반경. palette.gdshader(방 전체)와 reflect.gdshader(물에 비친 그림)가 같이 쓴다.
// - 팔레트 두 벌: c0~c7 맑은 날 색, d0~d7 요기 색(요기가 셀수록 어둡다. 요기 0이면 c와 같다)
// - 빛(lights: xy 세계 자리, z 반경 픽셀, w 세기 0~1) 안쪽은 맑은 날 색, 바깥으로 갈수록 요기 색.
//   어둠 정도를 네 단계(0·1/3·2/3·1)로 끊고 경계는 4×4 베이어 디더로 도트마다 섞는다: 매끈한 그라데이션 대신 옛 게임식 빛 고리
// - 디더 칸은 그림의 도트(텍스처 픽셀) 하나. 그래서 칸이 도트를 반으로 가르지 않는다
uniform vec4 c0 : source_color = vec4(0.03, 0.04, 0.04, 1.0);
uniform vec4 c1 : source_color = vec4(0.07, 0.19, 0.18, 1.0);
uniform vec4 c2 : source_color = vec4(0.17, 0.54, 0.53, 1.0);
uniform vec4 c3 : source_color = vec4(0.61, 0.83, 0.31, 1.0);
uniform vec4 c4 : source_color = vec4(0.93, 0.95, 0.86, 1.0);
uniform vec4 c5 : source_color = vec4(0.69, 0.44, 0.23, 1.0);
uniform vec4 c6 : source_color = vec4(0.89, 0.29, 0.23, 1.0);
uniform vec4 c7 : source_color = vec4(0.96, 0.78, 0.31, 1.0);
uniform vec4 d0 : source_color = vec4(0.03, 0.04, 0.04, 1.0);
uniform vec4 d1 : source_color = vec4(0.07, 0.19, 0.18, 1.0);
uniform vec4 d2 : source_color = vec4(0.17, 0.54, 0.53, 1.0);
uniform vec4 d3 : source_color = vec4(0.61, 0.83, 0.31, 1.0);
uniform vec4 d4 : source_color = vec4(0.93, 0.95, 0.86, 1.0);
uniform vec4 d5 : source_color = vec4(0.69, 0.44, 0.23, 1.0);
uniform vec4 d6 : source_color = vec4(0.89, 0.29, 0.23, 1.0);
uniform vec4 d7 : source_color = vec4(0.96, 0.78, 0.31, 1.0);
uniform vec4 lights[16];
uniform int light_count = 0;

const float BAYER[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

vec3 day_col(int i) {
	if (i == 1) return c1.rgb;
	if (i == 2) return c2.rgb;
	if (i == 3) return c3.rgb;
	if (i == 4) return c4.rgb;
	if (i == 5) return c5.rgb;
	if (i == 6) return c6.rgb;
	if (i == 7) return c7.rgb;
	return c0.rgb;
}

vec3 dark_col(int i) {
	if (i == 1) return d1.rgb;
	if (i == 2) return d2.rgb;
	if (i == 3) return d3.rgb;
	if (i == 4) return d4.rgb;
	if (i == 5) return d5.rgb;
	if (i == 6) return d6.rgb;
	if (i == 7) return d7.rgb;
	return d0.rgb;
}

// 빛 세기: 반경의 45% 안은 다 밝고, 반경 끝까지 부드럽게 줄어든다. 여러 빛은 가장 센 것
float light_at(vec2 w) {
	float L = 0.0;
	for (int k = 0; k < 16; k++) {
		if (k >= light_count) break;
		float d = distance(w, lights[k].xy);
		L = max(L, lights[k].w * (1.0 - smoothstep(lights[k].z * 0.45, lights[k].z, d)));
	}
	return L;
}

// 번호 i를 이 자리(world)의 빛에 맞춰 칠한다. dot = 도트 칸 번호(디더 자리)
vec3 lit_col(int i, vec2 world, vec2 dot) {
	if (light_count == 0) return dark_col(i);
	float dark = 1.0 - light_at(world);
	int b = int(mod(dot.y, 4.0)) * 4 + int(mod(dot.x, 4.0));
	float q = clamp(floor(dark * 3.0 + (BAYER[b] + 0.5) / 16.0) / 3.0, 0.0, 1.0);
	return mix(day_col(i), dark_col(i), q);
}
