shader_type canvas_item;
// 인덱스 색: 그림은 회색 8단계(0, 1/7, 2/7 … 1)로 '몇 번 색'만 칠하고, 장면 팔레트 8칸이 실제 색을 정한다.
//   0 바탕 · 1 짙은 그늘 · 2 그늘(빛 반대쪽 색) · 3 빛 받는 쪽 색 · 4 밝은 빛·흰빛 · 5 땅·길 · 6 강조(요괴) · 7 강조2(금빛)
// 요기 어둠과 빛 반경(손오공·석등 둘레는 맑은 날 색)은 palette_light.gdshaderinc. 투명도는 그대로
#include "res://art/glyph/palette_light.gdshaderinc"

varying vec2 world;

// 손오공 앞을 가리는 그림(아래 칸 나무·대나무·바위)에만 켠다: 손오공 그림 둘레 타원 안은 반투명(가린 손오공이 비친다).
// 타원은 도트(2픽셀) 칸에 맞춰 자른다
uniform bool xray = false;
uniform vec2 xray_center = vec2(0.0);
uniform vec2 xray_radius = vec2(18.0, 20.0);
uniform float xray_alpha = 0.8;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

// Godot 4 canvas_item의 fragment()에서 COLOR는 이미 '그림 색 × modulate'다. 그래서 그림을 다시 곱하지 않고 COLOR만 읽는다
// (draw_rect 같은 칠하기는 흰 그림 × 칠한 색이라 같은 규칙을 탄다)
void fragment() {
	vec4 t = COLOR;
	float l = clamp((t.r + t.g + t.b) / 3.0, 0.0, 1.0);
	int i = int(round(l * 7.0));
	float alpha = t.a;
	if (xray) {
		vec2 q = ((floor(world / 2.0) + 0.5) * 2.0 - xray_center) / xray_radius;
		if (dot(q, q) <= 1.0) {
			alpha *= xray_alpha;
		}
	}
	COLOR = vec4(lit_col(i, world, floor(UV / TEXTURE_PIXEL_SIZE)), alpha);
}
