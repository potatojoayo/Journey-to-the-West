# 시안: 검은 바탕에 띄우는 기호 타일과 캐릭터. 그림은 '인덱스 색'으로 칠한다.
# 회색 8단계(0, 1/7 … 7/7)가 팔레트 번호다: 0 바탕 · 1 짙은 그늘 · 2 그늘 쪽 색 · 3 빛 받는 쪽 색 · 4 밝은 빛 · 5 땅·길 · 6 강조(요괴) · 7 강조2(금빛).
# 게임이 장면마다 팔레트 8칸을 바꿔 칠한다(godot/art/glyph/palette.gdshader). 그래서 그릴 때는 색이 아니라 '몇 번'만 고른다.
# 표현 규칙(레퍼런스에서 가져온 기법, 모양은 우리 것):
#   - 빛 받는 왼쪽은 3번, 그늘진 오른쪽은 2번: 밝기만이 아니라 색 자체가 바뀐다(예: 연두 ↔ 청록)
#   - 나무·바위·덤불·돌은 한 줄 건너 한 줄만 칠한 가로 줄무늬(옛 모니터 주사선 느낌)
#   - 나무는 한 칸 폭, 두 칸 높이(위 칸으로 솟아 숲이 겹겹이 보인다), 층마다 톱니 끝
#   tiles.png  16픽셀 칸 8×6: 0줄 풀포기(빈 땅을 고르게 채운다), 1~2줄 비움,
#              3~4줄 나무(16×32: 큰 전나무·중간·작은 둘·잎나무)와 큰 바위(16×32: 큰 바위 하나·바위 둘 무더기),
#              5줄 작은 돌·자갈·덤불·꽃·석등(불 켜짐)·갈대·석등(불 꺼짐)
#   path.png  흙길 16×16: 열 0~4 자동 타일 다섯 장(외딴·세로·가로·안쪽 모서리·가득), 줄 = 닳은 정도(짙음·보통·옅음), 0줄 5~7은 길 위 돌
#   tall_grass.png  긴풀 16×16: 줄 = 모양 둘, 열 = 왼쪽으로 2·1도트 누움 · 선 것 · 오른쪽으로 1·2도트 누움 · 갈라짐 1·2도트
#   wukong_walk.png  손오공 16×16: 열 = 아래·위·왼·오른, 행 = 걷기 네 장(시안용 임시 그림)
# python3 art/glyph_kit.py <내보낼 폴더>   (보통 godot/art/glyph)
import math, os, sys
from PIL import Image

DST = sys.argv[1]
os.makedirs(DST, exist_ok=True)
T = 16


def ix(i):
    v = round(i * 255 / 7)
    return (v, v, v, 255)


def put(p, ox, oy, pts, i, w=T, h=T):
    for x, y in pts:
        if 0 <= x < w and 0 <= y < h:
            p[ox + x, oy + y] = ix(i)


# ---------- 풀포기·디딤돌·물결 ----------
def vtuft(p, ox, oy, x, y):
    """작은 풀포기 ᐯ"""
    put(p, ox, oy, [(x - 1, y), (x + 1, y)], 3)
    put(p, ox, oy, [(x, y + 1)], 2)


def sprout(p, ox, oy, x, y):
    """새싹 ✚ 꼴"""
    put(p, ox, oy, [(x, y - 1), (x - 1, y), (x + 1, y)], 3)
    put(p, ox, oy, [(x, y + 1)], 2)


def grass(p, ox, oy, k):
    """빈 땅을 고르게 채우는 풀포기: 타일마다 둘~셋, 자리는 엇갈린 격자(이어 붙이면 고른 리듬)"""
    if k == 0:
        vtuft(p, ox, oy, 4, 4)
        vtuft(p, ox, oy, 12, 12)
    elif k == 1:
        sprout(p, ox, oy, 11, 4)
        vtuft(p, ox, oy, 4, 11)
    elif k == 2:
        vtuft(p, ox, oy, 4, 5)
        vtuft(p, ox, oy, 12, 3)
        sprout(p, ox, oy, 8, 12)
    else:
        vtuft(p, ox, oy, 7, 7)
        put(p, ox, oy, [(13, 13)], 2)


def stone(p, ox, oy, x0, y0, w, h):
    """디딤돌: 줄무늬(한 줄 5번, 한 줄 1번)"""
    for y in range(y0, y0 + h):
        for x in range(x0, x0 + w):
            if (x == x0 or x == x0 + w - 1) and (y == y0 or y == y0 + h - 1):
                continue
            put(p, ox, oy, [(x, y)], 5 if (y - y0) % 2 == 0 else 1)


# ---------- 흙길(4분할 자동 타일, path.png) ----------
# 길은 칸마다 따로 찍지 않고 이어진 띠로 그린다. 한 칸을 8×8 귀퉁이 넷으로 나눠, 귀퉁이마다 그쪽 가로·세로·대각 이웃이
# 흙길인지로 다섯 장(열) 중 하나의 같은 귀퉁이를 가져다 붙인다(게임: GlyphGround._path_cell)
#   0 외딴(둥근 바깥 모서리) · 1 세로로 이어짐(좌우 가장자리) · 2 가로로 이어짐(위아래 가장자리) · 3 안쪽 모서리(작은 홈) · 4 가득
# 줄은 닳은 정도(게임이 귀퉁이마다 노이즈로 고른다): 0 많이 다닌 곳(넓고 짙음) · 1 보통 · 2 풀이 덮어 가는 곳(좁고 옅음)
# 흙은 엇갈린 격자 점(5번), 가끔 두 도트 자갈, 가장자리 쪽은 성기게. 점 자리·가장자리 들쭉날쭉은 16 주기라 어느 장끼리 붙여도 이어진다
PATH_EDGE_V = [3, 3, 4, 4, 3, 2, 2, 3, 3, 4, 3, 3, 2, 3, 4, 3]   # 좌우 가장자리 들어감(줄마다, 오른쪽은 5줄 밀어 쓴다). 닳은 정도마다 +1
PATH_EDGE_H = [3, 2, 3, 4, 4, 3, 3, 2, 2, 3, 4, 3, 3, 3, 2, 3]   # 위아래 가장자리 들어감(열마다, 아래는 9열 밀어 쓴다)
PATH_KEEP = [95, 75, 50]   # 닳은 정도마다 격자 점을 남기는 몫(%)


def _h16(x, y):
    return ((x * 7 + y * 13 + (x * y) % 5) * 2654435761 >> 7) % 97


def _path_in(case, x, y, wear):
    if not (0 <= x < T and 0 <= y < T):
        return case == 4
    l, r, u, d = x, T - 1 - x, y, T - 1 - y
    el, er = PATH_EDGE_V[y] + wear, PATH_EDGE_V[(y + 5) % T] + wear
    eu, ed = PATH_EDGE_H[x] + wear, PATH_EDGE_H[(x + 9) % T] + wear
    if case in (0, 1) and (l < el or r < er):
        return False
    if case in (0, 2) and (u < eu or d < ed):
        return False
    if case == 0 and any(a + b < ea + eb + 2 for a, b, ea, eb in [(l, u, el, eu), (r, u, er, eu), (l, d, el, ed), (r, d, er, ed)]):
        return False
    if case == 3 and any(a + b < 3 for a, b in [(l, u), (r, u), (l, d), (r, d)]):
        return False
    return True


def path_case(p, ox, oy, case, wear):
    for y in range(T):
        for x in range(T):
            if not ((x % 4 == 0 and y % 4 == 0) or (x % 4 == 2 and y % 4 == 2)) or not _path_in(case, x, y, wear):
                continue
            h = _h16(x, y)
            edge = case != 4 and not all(_path_in(case, x + dx, y + dy, wear) for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)])
            if h * 31 % 100 >= PATH_KEEP[wear] or (edge and h % 5 < 2):
                continue
            put(p, ox, oy, [(x, y), (x + 1, y)] if h % 7 == 0 else [(x, y)], 5)


def path_stone(p, ox, oy, k):
    """흙길 위에 가끔 얹는 돌(띠 가운데 4~11 안에만): 납작한 디딤돌 · 자갈 둘 · 긴 디딤돌"""
    if k == 0:
        stone(p, ox, oy, 5, 6, 5, 3)
    elif k == 1:
        put(p, ox, oy, [(5, 9), (6, 9), (9, 5), (10, 5)], 5)
        put(p, ox, oy, [(5, 10), (6, 10), (9, 6), (10, 6)], 1)
    else:
        stone(p, ox, oy, 4, 8, 6, 3)


# ---------- 긴풀(지나갈 수 있다) ----------
# 가는 풀잎 아홉(키 5~9도트: 손오공 다리·허리까지만 가린다), 빛 쪽 3번·그늘 쪽 2번이 섞이고 큰 잎 끝 몇은 밝은 4번.
# 눕는 장: 잎마다 위로 갈수록 옆으로 밀린다(끝이 1도트·2도트). 갈라진 장은 가운데 왼쪽 잎은 왼쪽, 오른쪽 잎은 오른쪽으로 눕는다.
# 게임이 용수철처럼 밀렸다 되튕기는 값을 이 장들로 보여 준다(TallGrass)
TALL = [
    # (밑동 x, 키, 번호, 끝 휨, 끝 밝음)
    [(1, 5, 2, 0, 0), (3, 7, 3, -1, 0), (5, 9, 3, 1, 1), (6, 5, 2, 0, 0), (8, 9, 3, -1, 1), (10, 6, 2, 1, 0), (11, 8, 3, 1, 0), (13, 5, 2, -1, 0), (14, 7, 3, 0, 0)],
    [(0, 6, 3, 1, 0), (2, 8, 3, 1, 1), (4, 5, 2, 0, 0), (6, 7, 2, -1, 0), (7, 9, 3, 1, 1), (9, 6, 3, 0, 0), (11, 8, 2, -1, 0), (12, 6, 3, 1, 0), (14, 8, 3, -1, 1)],
]


def tall_grass(p, ox, oy, spec, lean, part=False):
    """lean: 끝이 옆으로 밀리는 도트 수(-2~2). part면 가운데 왼쪽 잎은 왼쪽, 오른쪽 잎은 오른쪽으로"""
    for x0, h, i, bend, tip in spec:
        top = T - h
        side = (-1 if x0 < 7.5 else 1) if part else 1
        for y in range(top, T):
            v = lean * side * (((T - 1 - y) / 8.0) ** 1.4)
            s = int(math.copysign(math.floor(abs(v) + 0.5), v))
            x = x0 + s + (bend if y == top else 0)
            put(p, ox, oy, [(x, y)], 4 if tip and y == top else i)


TALL_FRAMES = [(-2, False), (-1, False), (0, False), (1, False), (2, False), (1, True), (2, True)]


# ---------- 나무(16×32) ----------
def fir(p, ox, oy, cx, base, tiers, w=T, h=T * 2):
    """층층 전나무. tiers: 층마다 (위 반폭, 가운데 반폭, 아래 반폭). 한 층은 세 줄(한 줄 건너 칠함 = 주사선 줄무늬),
    층 아래 끝 두 점은 한 칸 처진다(톱니). 다음 층은 다시 좁게 시작해 층 사이가 파인다.
    왼쪽(빛) 3번, 가운데·오른쪽(그늘) 2번, 꼭대기 4번, 줄기 1번"""
    y = base - 1 - len(tiers) * 6
    for t, widths in enumerate(tiers):
        for r, hw in enumerate(widths):
            for x in range(cx - hw, cx + hw + 1):
                i = 3 if x < cx else 2
                if t == 0 and r == 0:
                    i = 4
                put(p, ox, oy, [(x, y)], i, w, h)
            if r == len(widths) - 1 and hw >= 2:       # 처진 끝
                put(p, ox, oy, [(cx - hw, y + 1)], 3, w, h)
                put(p, ox, oy, [(cx + hw, y + 1)], 2, w, h)
            y += 2
    put(p, ox, oy, [(cx, y), (cx, y + 1)], 1, w, h)   # 줄기


def leafy(p, ox, oy, cx, cy, r, base, w=T, h=T * 2):
    """잎나무: 둥근 잎 덩이(줄무늬, 왼쪽 위 3번·오른쪽 아래 2번) + 줄기"""
    for y in range(h):
        if y % 2 == 1:
            continue
        for x in range(w):
            d = math.hypot(x - cx, (y - cy) * 0.9)
            if d <= r:
                i = 3 if (x - cx) + (y - cy) * 0.6 < 0 else 2
                if d < r * 0.35 and x < cx:
                    i = 4
                put(p, ox, oy, [(x, y)], i, w, h)
    put(p, ox, oy, [(cx, y) for y in range(int(cy + r * 0.8), base + 1)], 1, w, h)


def tree(p, ox, oy, k):
    if k == 0:     # 큰 전나무(다섯 층)
        fir(p, ox, oy, 8, 31, [(0, 1, 2), (1, 2, 3), (1, 3, 4), (2, 4, 5), (3, 5, 7)])
    elif k == 1:   # 중간(네 층)
        fir(p, ox, oy, 8, 31, [(0, 1, 2), (1, 2, 3), (1, 3, 4), (2, 4, 6)])
    elif k == 2:   # 작은 둘
        fir(p, ox, oy, 4, 27, [(0, 1, 1), (0, 1, 2), (1, 2, 3)])
        fir(p, ox, oy, 11, 31, [(0, 1, 2), (1, 2, 3), (1, 3, 4)])
    else:
        leafy(p, ox, oy, 8, 17, 6.5, 30)


# ---------- 큰 바위(16×32, 길을 막는다) ----------
# 한 칸 폭 꽉 차게, 손오공(16)보다 높게(19도트) 솟아 위 칸으로 조금 넘어온다: 못 지나갈 것처럼 묵직하게.
# 숲과 어울리게 나무 그늘 쪽 색으로 칠한다: 몸은 빛 쪽 2번·그늘 쪽 1번, 윗면(위 테두리에서 몇 줄)만 빛 쪽이 밝은 4번(돌 윗면에 빛이
# 맺힌 테두리. 이게 있어 덤불이 아니라 돌로 읽힌다), 금은 1번. 연두(3번)는 쓰지 않는다. 모두 한 줄 건너 칠한 줄무늬(나무와 같은 주사선)
def _inside(poly, x, y):
    c = False
    for i in range(len(poly)):
        x1, y1 = poly[i]
        x2, y2 = poly[(i + 1) % len(poly)]
        if (y1 > y) != (y2 > y) and x < x1 + (y - y1) * (x2 - x1) / (y2 - y1):
            c = not c
    return c


def boulder(p, ox, oy, parts):
    """parts: [(테두리 꼭짓점, 빛·그늘 경계 x(y), 금 자리, 윗면 줄 수)]를 뒤에서 앞 순서로 겹친다"""
    W, H = T, T * 2
    for poly, ridge, cracks, face_rows in parts:
        cells = [(x, y) for y in range(H) for x in range(W) if _inside(poly, x + 0.5, y + 0.5)]
        top = {}
        for x, y in cells:
            top[x] = min(top.get(x, H), y)
            p[ox + x, oy + y] = (0, 0, 0, 0)    # 앞 바위가 뒤 바위를 가린다
        bottom = max(y for _, y in cells)
        for x, y in cells:
            face = y - top[x] < face_rows
            lit = x < ridge(y)
            if (bottom - y) % 2 == 1:
                continue
            if face:
                i = 4 if lit else 2
            else:
                i = 2 if lit else 1
            if y >= bottom - 1 and not lit:
                i = 1
            put(p, ox, oy, [(x, y)], i, W, H)
        for x, y in cracks:
            if (x, y) in cells and p[ox + x, oy + y][3] > 0:
                put(p, ox, oy, [(x, y)], 1, W, H)


BOULDERS = [
    # 큰 바위 하나: 어깨가 깨진 둥근 덩이, 가운데로 금 하나
    [([(0.5, 31.5), (0, 26), (1, 21), (3, 18), (5, 14), (8, 12.5), (11, 13), (12, 14.5), (14, 15), (15.5, 19), (16, 25), (15.5, 31.5)],
      lambda y: 9 - (y - 12) * 0.1, [(9, 16), (9, 17), (10, 18), (10, 19), (11, 20), (3, 25), (4, 26)], 3)],
    # 바위 둘 무더기: 뒤에 큰 것, 앞 오른쪽에 작은 것
    [([(1, 30), (0, 24), (2, 19), (5, 15), (8, 14), (11, 15), (13, 18), (13.5, 24), (12, 30)],
      lambda y: 7 - (y - 14) * 0.05, [(8, 18), (8, 19), (9, 20)], 3),
     ([(8, 31.5), (8.5, 28), (10, 25), (13, 24), (15.5, 26), (16, 31.5)], lambda y: 12.5, [], 2)],
]


# ---------- 작은 돌·자갈·덤불·꽃·석등 ----------
def mound(p, ox, oy, cx, cy, rx, ry, lit=3, shade=2):
    for y in range(T):
        for x in range(T):
            d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
            if d <= 1.0 and (y - round(cy - ry)) % 2 == 0:
                i = lit if x < cx else shade
                if d > 0.6 and y > cy:
                    i = 1
                put(p, ox, oy, [(x, y)], i)


def props(p, ox, oy, k):
    if k == 0:     # 바위: 납작, 밝은 윗면(4)·그늘 오른쪽(2)·밑단(1)
        mound(p, ox, oy, 8, 10.5, 6.0, 3.6, 4, 2)
    elif k == 1:   # 자갈 둘
        mound(p, ox, oy, 5, 11, 3.0, 2.0, 4, 2)
        mound(p, ox, oy, 11, 12, 2.4, 1.6, 4, 2)
    elif k == 2:   # 덤불: 낮은 혹 셋
        for cx, cy in ((5, 11), (8, 10), (11, 11)):
            mound(p, ox, oy, cx, cy, 3.0, 2.6)
    elif k == 3:   # 꽃
        put(p, ox, oy, [(8, 9), (7, 10), (9, 10), (8, 11)], 4)
        put(p, ox, oy, [(8, 10)], 7)
        put(p, ox, oy, [(8, 12), (7, 13)], 2)
    elif k == 5:   # 갈대: 줄기 넷(빛 쪽 3·그늘 쪽 2), 둘은 부들 이삭(5), 둘은 흰 끝(4), 잎 두 장
        for x, top, i in [(4, 5, 3), (7, 3, 3), (10, 4, 2), (12, 7, 2)]:
            put(p, ox, oy, [(x, y) for y in range(top, 15)], i)
        put(p, ox, oy, [(7, 1), (7, 2), (10, 2), (10, 3)], 5)
        put(p, ox, oy, [(4, 4), (12, 6)], 4)
        put(p, ox, oy, [(5, 10), (6, 9), (11, 11), (12, 10)], 3)
    elif k in (4, 6):   # 석등: 지붕(4)·불창(켜짐 7 금빛 / 꺼짐 1 어둠)·돌(2)·받침(1)
        put(p, ox, oy, [(x, 3) for x in range(5, 11)] + [(x, 4) for x in range(4, 12)], 4)
        put(p, ox, oy, [(5, 5), (10, 5), (5, 6), (10, 6), (5, 7), (10, 7)], 2)
        put(p, ox, oy, [(x, y) for x in range(6, 10) for y in range(5, 8)], 7 if k == 4 else 1)
        put(p, ox, oy, [(x, 8) for x in range(5, 11)], 2)
        put(p, ox, oy, [(7, y) for y in range(9, 13)] + [(8, y) for y in range(9, 13)], 2)
        put(p, ox, oy, [(x, 13) for x in range(5, 11)] + [(x, 14) for x in range(4, 12)], 1)


atlas = Image.new('RGBA', (T * 8, T * 6), (0, 0, 0, 0))
px = atlas.load()
for k in range(4):
    grass(px, k * T, 0, k)
for k in range(4):
    tree(px, k * T, T * 3, k)
for k, parts in enumerate(BOULDERS):
    boulder(px, (4 + k) * T, T * 3, parts)
for k in range(7):
    props(px, k * T, T * 5, k)
atlas.save(os.path.join(DST, 'tiles.png'))

pa = Image.new('RGBA', (T * 8, T * 3), (0, 0, 0, 0))
pap = pa.load()
for wear in range(3):
    for k in range(5):
        path_case(pap, k * T, wear * T, k, wear)
for k in range(3):
    path_stone(pap, (5 + k) * T, 0, k)
pa.save(os.path.join(DST, 'path.png'))

tg = Image.new('RGBA', (T * len(TALL_FRAMES), T * len(TALL)), (0, 0, 0, 0))
tgp = tg.load()
for k, spec in enumerate(TALL):
    for f, (lean, part) in enumerate(TALL_FRAMES):
        tall_grass(tgp, f * T, k * T, spec, lean, part)
tg.save(os.path.join(DST, 'tall_grass.png'))


# ---------- 손오공(16×16, 4방향 × 걷기 4장 + 서 있기 2장) ----------
# 번호: 5 털(갈색 계열) · 4 얼굴·옷(밝은 빛) · 7 금테(긴고아)·여의봉(금빛) · 1 눈 · 2 그늘
# 앞모습·뒷모습·옆모습(왼쪽)을 그리고 오른쪽은 왼쪽을 뒤집는다. 걷기: 0 섬, 1 왼발 내딛고 몸 1도트 위, 2 섬, 3 오른발
# 서 있기(행 4·5): 4 숨 내쉼(머리·어깨가 1도트 내려온다), 5 눈 깜빡임(눈 1번 → 얼굴 4번. 뒷모습은 꼬리 끝을 한 칸 튕긴다)
WK_FRONT = [
    "................",
    "......5555......",
    ".....555555.....",
    "....57777775..7.",
    "....54444445..7.",
    "....54144145..7.",
    "....55444455..7.",
    ".....544445...7.",
    "....44455444.47.",
    "...4.444444.4.7.",
    "...4.444444.447.",
    ".....555555...7.",
    ".....444444...7.",
    ".....44..44...7.",
    ".....55..55...7.",
    "................",
]
WK_BACK = [
    "................",
    "......5555......",
    ".7...555555.....",
    ".7..57777775....",
    ".7..55555555....",
    ".7..55555555....",
    ".7..55555555....",
    ".7...555555.....",
    ".74.44444444....",
    ".7.4.444444.4...",
    ".744.444444.4...",
    ".7...555555.....",
    ".7...444444.55..",
    ".7...44..44..5..",
    ".7...55..55.5...",
    "................",
]
WK_SIDE = [   # 왼쪽을 본다
    "................",
    ".......5555.....",
    "......555555....",
    ".....777777755..",
    "....444444555...",
    "....414445555...",
    "....44444555....",
    ".....44455......",
    "......44444.....",
    "....744444444.5.",
    "....7.444444.5..",
    "....7.555555.5..",
    "....7.444444....",
    "....7..44.44....",
    "....7..55.55....",
    "................",
]


def wk_frame(rows, step):
    """걷기 한 장: step 1·3은 몸(0~12줄)을 1도트 올리고 한쪽 발을 든다"""
    g = [list(r) for r in rows]
    if step in (1, 3):
        g = g[1:13] + [list('.' * 16)] + g[13:]
        legs13, legs14 = list(rows[13]), list(rows[14])
        lift = range(0, 8) if step == 3 else range(8, 16)   # 3이면 왼쪽(그림 왼쪽) 발, 1이면 오른쪽 발을 든다
        for x in lift:
            if legs14[x] != '.':
                legs13[x] = legs14[x]
                legs14[x] = '.'
        g[12] = list(rows[12])
        g[13] = legs13
        g[14] = legs14
    return [''.join(r) for r in g]


def wk_breath(rows):
    """숨 내쉼: 머리·어깨(0~9줄)를 1도트 내리고 팔 둘째 줄(10)을 뺀다. 허리 아래는 그대로"""
    return ['.' * 16] + rows[0:10] + rows[11:]


def wk_blink(rows, back=False):
    """눈 깜빡임: 눈(1번)을 얼굴(4번)로. 뒷모습은 꼬리 끝(12~14줄 오른쪽)을 한 칸 오른쪽으로 튕긴다"""
    if not back:
        return [r.replace('1', '4') for r in rows]
    g = list(rows)
    g[12] = ".7...444444..55."
    g[13] = ".7...44..44...5."
    g[14] = ".7...55..55..5.."
    return g


wk = Image.new('RGBA', (T * 4, T * 6), (0, 0, 0, 0))
wp = wk.load()
for col, base in enumerate([WK_FRONT, WK_BACK, WK_SIDE, None]):
    for step in range(4):
        rows = wk_frame(base if base else WK_SIDE, step)
        if base is None:
            rows = [r[::-1] for r in rows]   # 오른쪽 = 왼쪽 뒤집기
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                if ch != '.':
                    wp[col * T + x, step * T + y] = ix(int(ch))
    src = base if base else WK_SIDE
    for k, rows in enumerate([wk_breath(src), wk_blink(src, src is WK_BACK)]):
        if base is None:
            rows = [r[::-1] for r in rows]
        step = 4 + k
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                if ch != '.':
                    wp[col * T + x, step * T + y] = ix(int(ch))
wk.save(os.path.join(DST, 'wukong_walk.png'))

print('ok')
