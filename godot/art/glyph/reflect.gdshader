shader_type canvas_item;
// 물에 비친 그림: 위아래로 뒤집은 스프라이트에 씌운다.
// - 물 모양 마스크 밖(땅)은 그리지 않는다(mask_origin·mask_size: 마스크가 덮는 세계 좌표 사각형)
// - 도트 한 줄 건너 칠한다(주사선 줄무늬), 줄마다 시간에 따라 좌우로 1도트씩 흔들린다
// - 밝기를 dim만큼 낮춘 뒤 팔레트 번호로 칠한다(어두운 번호 = 물에 비친 어두운 색). 팔레트는 palette.gdshader와 같은 8칸
uniform vec4 c0 : source_color;
uniform vec4 c1 : source_color;
uniform vec4 c2 : source_color;
uniform vec4 c3 : source_color;
uniform vec4 c4 : source_color;
uniform vec4 c5 : source_color;
uniform vec4 c6 : source_color;
uniform vec4 c7 : source_color;
uniform sampler2D water_mask : filter_nearest;
uniform vec2 mask_origin;
uniform vec2 mask_size;
uniform float dim = 0.6;
uniform bool enabled = false;  // 방에 물이 없으면 끈다
uniform float px = 2.0;          // 도트 하나의 세계 크기

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	if (!enabled) {
		discard;
	}
	float row = floor(world.y / px);
	if (mod(row, 2.0) > 0.5) {
		discard;
	}
	vec2 muv = (world - mask_origin) / mask_size;
	if (muv.x < 0.0 || muv.y < 0.0 || muv.x > 1.0 || muv.y > 1.0 || texture(water_mask, muv).a < 0.5) {
		discard;
	}
	float shift = round(sin(TIME * 1.6 + row * 0.8));
	vec4 t = texture(TEXTURE, UV + vec2(shift * TEXTURE_PIXEL_SIZE.x, 0.0));
	if (t.a < 0.5) {
		discard;
	}
	float l = clamp((t.r + t.g + t.b) / 3.0 * dim, 0.0, 1.0);
	int i = int(round(l * 7.0));
	vec3 o = c0.rgb;
	if (i == 1) o = c1.rgb;
	else if (i == 2) o = c2.rgb;
	else if (i == 3) o = c3.rgb;
	else if (i == 4) o = c4.rgb;
	else if (i == 5) o = c5.rgb;
	else if (i == 6) o = c6.rgb;
	else if (i == 7) o = c7.rgb;
	COLOR = vec4(o, 1.0);
}
