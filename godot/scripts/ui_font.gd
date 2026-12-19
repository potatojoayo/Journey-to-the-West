class_name UiFont
## 게임 글꼴: 갈무리9(Galmuri9, quiple 작, SIL OFL 1.1 · 사용 허락은 art/font/Galmuri-LICENSE.txt). 픽셀 글꼴, 한 벌 10px.
## - 방(RoomDesign)이 만들어질 때 apply()로 테마 기본 글꼴을 바꾼다(get_theme_default_font · ThemeDB.fallback_font를 쓰는 글 모두).
##   project.godot은 건드리지 않는다
## - 또렷하게: 안티에일리어싱 · 힌팅 · 서브픽셀 위치 끔. 크기는 10의 정수배로만 그린다(fixed_size PX + INTEGER_ONLY):
##   코드에서 14 이하로 부른 글은 10px, 15~24는 20px(두 배), 25~34는 30px. 재는 폭(get_string_size)도 같은 크기로 나온다
## - 굵게는 따로 없다: 픽셀 글꼴을 억지로 굵히면(variation_embolden) 획이 뭉개진다. bold()는 같은 글꼴을 돌려주고 강조는 색으로 한다
## - 없는 글자는 시스템 글꼴로 채운다(allow_system_fallback)

const PATH := "res://art/font/Galmuri9.ttf"
const PX := 10                # 갈무리9의 도트 크기
static var font: FontFile     # apply() 뒤의 게임 글꼴


## 게임 글꼴을 테마 기본 글꼴로(여러 번 불러도 한 번만)
static func apply() -> void:
	if font != null:
		return
	font = load(PATH) as FontFile
	font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	font.hinting = TextServer.HINTING_NONE
	font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	font.generate_mipmaps = false
	font.allow_system_fallback = true
	font.fixed_size = PX
	font.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_INTEGER_ONLY
	ThemeDB.fallback_font = font
	ThemeDB.get_default_theme().default_font = font


## 굵은 글(예전에는 variation_embolden으로 두껍게 했다): 픽셀 글꼴은 같은 글꼴 그대로
static func bold(f: Font) -> Font:
	return f
