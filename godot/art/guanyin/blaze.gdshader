shader_type canvas_item;
render_mode unshaded;

// R은 불길마다 다른 위상, G는 연기 여부.
float hash(vec2 p) {
	vec3 a = fract(p.xyx * vec3(.1031, .1030, .0973));
	a += dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash(cell),hash(cell+vec2(1,0)),f.x),
		mix(hash(cell+vec2(0,1)),hash(cell+vec2(1)),f.x),f.y);
}
void fragment() {
	float seed = COLOR.r*46.;
	float h = 1.-UV.y;
	float x = UV.x-.5;
	vec4 result;
	if (COLOR.g > .5) {
		// 바람에 휘는 연기
		float t = TIME*.42+seed;
		x -= h*.19 + .07*sin(t+h*6.);
		vec2 p = vec2(x*4.-TIME*.09, h*5.-t);
		float n = noise(p)*.6+noise(p*2.2+vec2(.5,-t*.43))*.27+noise(p*5.1)*.13;
		float cloud = smoothstep(.1,.52,n-abs(x)*1.25+.15*h);
		float fade = smoothstep(0.,.18,h)*(1.-smoothstep(.56,.99,h))*(1.-smoothstep(.32,.49,abs(UV.x-.5)));
		result=vec4(mix(vec3(.055,.045,.071),vec3(.26,.14,.145),n*(1.-h)),cloud*fade*.96);
	} else {
		float t = TIME*2.7+seed;
		vec2 p = vec2(x*7.5, h*3.-t);
		p.x += h*(noise(p*.7+seed)-.45)*3.-h*.8;
		float n = noise(p)*.68+noise(p*2.4+vec2(0,-.6*t))*.22+noise(p*4.8)*.10;
		float f = n+.38-h*.99-abs(x)*.79;
		float mask = smoothstep(.08,.23,f)*(1.-smoothstep(.36,.50,abs(x)))*smoothstep(.02,.19,h+(.06*noise(vec2(x*10.,seed))))*(1.-smoothstep(.82,1.,h));
		vec3 col = mix(vec3(.78,.10,.018),vec3(1.,.32,.04),smoothstep(.20,.38,f));
		col = mix(col,vec3(1.,.73,.12),smoothstep(.37,.57,f));
		col = mix(col,vec3(1.,.965,.65),smoothstep(.64,.82,f));
		result=vec4(col,mask);
	}
	COLOR = result;
}
