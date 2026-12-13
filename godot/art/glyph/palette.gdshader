shader_type canvas_item;
// 인덱스 색: 그림은 회색 8단계(0, 1/7, 2/7 … 1)로 '몇 번 색'만 칠하고, 장면 팔레트 8칸이 실제 색을 정한다.
//   0 바탕 · 1 짙은 그늘 · 2 그늘(빛 반대쪽 색) · 3 빛 받는 쪽 색 · 4 밝은 빛·흰빛 · 5 땅·길 · 6 강조(요괴) · 7 강조2(금빛)
// 투명도는 그대로
uniform vec4 c0 : source_color = vec4(0.03, 0.04, 0.04, 1.0);
uniform vec4 c1 : source_color = vec4(0.07, 0.19, 0.18, 1.0);
uniform vec4 c2 : source_color = vec4(0.17, 0.54, 0.53, 1.0);
uniform vec4 c3 : source_color = vec4(0.61, 0.83, 0.31, 1.0);
uniform vec4 c4 : source_color = vec4(0.93, 0.95, 0.86, 1.0);
uniform vec4 c5 : source_color = vec4(0.69, 0.44, 0.23, 1.0);
uniform vec4 c6 : source_color = vec4(0.89, 0.29, 0.23, 1.0);
uniform vec4 c7 : source_color = vec4(0.96, 0.78, 0.31, 1.0);

// Godot 4 canvas_item의 fragment()에서 COLOR는 이미 '그림 색 × modulate'다. 그래서 그림을 다시 곱하지 않고 COLOR만 읽는다
// (draw_rect 같은 칠하기는 흰 그림 × 칠한 색이라 같은 규칙을 탄다)
void fragment() {
	vec4 t = COLOR;
	float l = clamp((t.r + t.g + t.b) / 3.0, 0.0, 1.0);
	int i = int(round(l * 7.0));
	vec3 o = c0.rgb;
	if (i == 1) o = c1.rgb;
	else if (i == 2) o = c2.rgb;
	else if (i == 3) o = c3.rgb;
	else if (i == 4) o = c4.rgb;
	else if (i == 5) o = c5.rgb;
	else if (i == 6) o = c6.rgb;
	else if (i == 7) o = c7.rgb;
	COLOR = vec4(o, t.a);
}
