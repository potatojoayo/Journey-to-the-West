# 시안: 검은 바탕에 띄우는 기호 타일과 캐릭터. 그림은 '인덱스 색'으로 칠한다.
# 회색 8단계(0, 1/7 … 7/7)가 팔레트 번호다: 0 바탕 · 1 짙은 그늘 · 2 그늘 쪽 색 · 3 빛 받는 쪽 색 · 4 밝은 빛 · 5 땅·길 · 6 강조(요괴) · 7 강조2(금빛).
# 게임이 장면마다 팔레트 8칸을 바꿔 칠한다(godot/art/glyph/palette.gdshader). 그래서 그릴 때는 색이 아니라 '몇 번'만 고른다.
# 표현 규칙(레퍼런스에서 가져온 기법, 모양은 우리 것):
#   - 빛 받는 왼쪽은 3번, 그늘진 오른쪽은 2번: 밝기만이 아니라 색 자체가 바뀐다(예: 연두 ↔ 청록)
#   - 나무·바위·덤불·돌은 한 줄 건너 한 줄만 칠한 가로 줄무늬(옛 모니터 주사선 느낌)
#   - 나무는 한 칸 폭, 두 칸 높이(위 칸으로 솟아 숲이 겹겹이 보인다), 층마다 톱니 끝
#   tiles.png  16픽셀 칸 8×6: 0줄 풀포기(빈 땅을 고르게 채운다), 1~2줄 대나무(16×32 여덟 가지),
#              3~4줄 나무(16×32: 큰 전나무·중간·작은 둘·잎나무)와 큰 바위(16×32: 큰 바위 하나·바위 둘 무더기),
#              5줄 작은 돌·자갈·덤불·꽃·석등(불 켜짐)·갈대·석등(불 꺼짐)
#   path.png  흙길 16×16: 열 0~4 자동 타일 다섯 장(외딴·세로·가로·안쪽 모서리·가득), 줄 = 닳은 정도(짙음·보통·옅음), 0줄 5~7은 길 위 돌
#   flowers.png  들꽃 16×16: 긴풀과 같은 일곱 장(꽃송이가 왼쪽으로 2·1도트 · 선 것 · 오른쪽 1·2 · 밟혀 내려앉음 1·2)
#   reeds.png  물가 갈대 16×16: 긴풀과 같은 일곱 장(왼쪽으로 2·1도트 누움 · 선 것 · 오른쪽 1·2 · 갈라짐 1·2)
#   tall_grass.png  긴풀 16×16: 줄 = 모양 둘, 열 = 왼쪽으로 2·1도트 누움 · 선 것 · 오른쪽으로 1·2도트 누움 · 갈라짐 1·2도트
#   objects.png  방 안 물건 32×32 한 줄(발은 30줄, 한 칸 폭은 가운데): 0 붉은 궤짝(보물방) · 1 연 궤짝 · 2 등짐 상인(상인방, 두 칸 높이) ·
#              3 산신각(쉼터, 두 칸 폭) · 4 굴 입구(중간보스 굴, 두 칸 폭) · 사건 5 길가의 여인 · 6 토지신 · 7 묶인 나무꾼 · 8 버려진 절 불상 ·
#              9 작은 함 · 10 연 작은 함
#   wukong_walk.png  손오공 16×16: 열 = 아래·위·왼·오른, 행 = 걷기 네 장 + 서 있기 두 장 + 스킬 자세 한 장(원본 그림 art/sprites/wukong.png를 도트 편집기로 고친다)
# python3 art/glyph_kit.py <내보낼 폴더>   (보통 godot/art/glyph. 끝에 Godot 다시 가져오기까지 한다)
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


# ---------- 물가 갈대(reeds.png, 16×16, 긴풀과 같은 일곱 장) ----------
# 줄기 넷(빛 쪽 3·그늘 쪽 2), 둘은 부들 이삭(5), 둘은 흰 끝(4), 잎 두 장. 밑동(14줄)은 그대로, 위로 갈수록 크게 밀린다
# (끝이 lean도트, 이삭은 조금 더). part면 가운데 왼쪽 줄기는 왼쪽, 오른쪽 줄기는 오른쪽으로(손오공이 서 있을 때 갈라짐)
REED_STEMS = [(4, 5, 3), (7, 3, 3), (10, 4, 2), (12, 7, 2)]   # (x, 꼭대기 y, 번호)


# ---------- 들꽃(flowers.png, 16×16, 긴풀과 같은 일곱 장) ----------
# 흰 꽃잎 넷(4)·금빛 가운데(7)·줄기 두 점(2). 밑동(8, 13)은 그대로, 줄기(12줄)는 반만, 꽃송이는 lean도트 옆으로.
# 갈라짐 자리(밟힘)는 꽃송이가 한 줄 내려앉고 반대쪽으로 한 도트(1) · 두 도트(2) 기운다
def flower(p, ox, oy, lean, part=False):
    head = lean
    drop = 0
    if part:
        head = -lean
        drop = 1
    stem = int(math.copysign(math.floor(abs(head) / 2.0 + 0.5), head)) if head else 0
    put(p, ox, oy, [(8 + head, 9 + drop), (7 + head, 10 + drop), (9 + head, 10 + drop), (8 + head, 11 + drop)], 4)
    put(p, ox, oy, [(8 + head, 10 + drop)], 7)
    put(p, ox, oy, [(8 + stem, 12)], 2)
    put(p, ox, oy, [(8, 13)], 2)


def reed(p, ox, oy, lean, part=False):
    def dx(x0, y):
        side = (-1 if x0 < 8 else 1) if part else 1
        v = lean * side * (((14 - y) / 10.0) ** 1.4)
        return int(math.copysign(math.floor(abs(v) + 0.5), v))
    for x0, top, i in REED_STEMS:
        for y in range(top, 15):
            put(p, ox, oy, [(x0 + dx(x0, y), y)], i)
    for x0, y in [(7, 1), (7, 2), (10, 2), (10, 3)]:     # 부들 이삭
        put(p, ox, oy, [(x0 + dx(x0, y), y)], 5)
    for x0, y in [(4, 4), (12, 6)]:                       # 흰 끝
        put(p, ox, oy, [(x0 + dx(x0, y), y)], 4)
    for x0, (x, y) in [(4, (5, 10)), (4, (6, 9)), (12, (11, 11)), (12, (12, 10))]:   # 잎(붙은 줄기를 따라 밀린다)
        put(p, ox, oy, [(x + dx(x0, y), y)], 3)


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


# ---------- 대나무(16×32, 흑풍산 대나무숲) ----------
# 여덟 가지. 빽빽해도 어지럽지 않게 키·대 수·기울기·잎 덩이·앞뒤 밝기를 서로 다르게 한다.
# 대 한 줄기 = (x, 꼭대기 y, 층, 기울기, 잎 덩이 크기). 층: 'f' 앞(빛 3번) · 'b' 뒤(그늘 2번) · 'd' 더 뒤(짙은 1번, 마디는 비운다).
# 기울기 -1·1이면 밑동에서 위로 10줄마다 한 도트씩 옆으로. 마디는 꼭대기에서 6줄마다(앞·뒤 대는 짙은 1번 한 점).
# 잎은 바깥 아래로 비스듬히 처진 가는 잎(앞 대는 왼쪽 잎 3번·오른쪽 2번, 뒤 대 2번, 더 뒤 대 1번). 꼭대기는 양옆 짧게,
# 그 아래로 두 줄마다 한쪽씩 번갈아 잎 덩이 크기만큼(깃털처럼 고르지 않게). 중간 마디에도 짧은 잎 하나를 번갈아 단다
BAMBOO = [
    [(4, 2, 'f', 0, 3), (10, 6, 'b', 0, 2)],                       # 0 앞뒤 두 대
    [(7, 1, 'f', 0, 5)],                                           # 1 한 대, 큰 잎 덩이
    [(3, 5, 'b', 0, 2), (8, 2, 'f', 1, 2), (13, 8, 'd', 0, 1)],    # 2 성긴 셋
    [(5, 15, 'f', 0, 2), (11, 18, 'b', 0, 1)],                     # 3 어린 대(낮다)
    [(6, 3, 'f', -1, 3), (12, 9, 'd', 0, 2)],                      # 4 기운 대
    [(5, 4, 'b', 0, 5), (10, 2, 'b', 0, 4)],                       # 5 잎 덩이(꼭대기가 우거짐)
    [(7, 2, 'f', 0, 3), (9, 4, 'b', 0, 3)],                        # 6 붙은 두 대
    [(3, 4, 'd', 0, 2), (8, 1, 'd', 0, 2), (12, 6, 'd', 0, 1)],    # 7 뒤쪽 어두운 대(차분)
]
BAMBOO_COL = {'f': 3, 'b': 2, 'd': 1}


def _bamboo_x(x, lean, y, H):
    return x + lean * ((H - 1 - y) // 10)


def _leaf(p, ox, oy, x, y, side, n, layer, W, H):
    """마디에서 바깥 아래로 비스듬히 처지는 잎 한 장(n도트): 첫 도트는 옆으로, 그다음부터 한 칸씩 내려가며 끝은 더 처진다"""
    col = BAMBOO_COL[layer] if layer != 'f' else (3 if side < 0 else 2)
    for i in range(1, n + 1):
        put(p, ox, oy, [(x + side * i, y + i - 1 + (1 if i == n and n >= 3 else 0))], col, W, H)


def bamboo(p, ox, oy, k):
    W, H = T, T * 2
    for x, top, layer, lean, crown in BAMBOO[k]:
        col = BAMBOO_COL[layer]
        for y in range(top, H):
            node = (y - top) % 6 == 5
            if node and layer == 'd':
                continue
            put(p, ox, oy, [(_bamboo_x(x, lean, y, H), y)], 1 if node else col, W, H)
        # 잎 덩이: 꼭대기는 양옆 짧게, 그 아래로 두 줄마다 한쪽씩 번갈아 길게 처진 잎(crown장). 양옆이 고르지 않아 깃털처럼 보인다
        cx = _bamboo_x(x, lean, top, H)
        _leaf(p, ox, oy, cx, top, -1, 2, layer, W, H)
        _leaf(p, ox, oy, cx, top, 1, 2, layer, W, H)
        for n in range(crown):
            y = top + 2 + n * 2
            if y >= H - 4:
                break
            side = -1 if (n + k) % 2 == 0 else 1
            _leaf(p, ox, oy, _bamboo_x(x, lean, y, H), y, side, 3 + (n + k) % 2, layer, W, H)
        # 중간 마디의 짧은 잎(번갈아 한쪽)
        for j, y in enumerate(range(top + 6 * max(1, crown // 2 + 1) - 1, H - 6, 6)):
            side = -1 if (j + k) % 2 == 0 else 1
            _leaf(p, ox, oy, _bamboo_x(x, lean, y, H), y, side, 2, layer, W, H)
        put(p, ox, oy, [(x - 1, H - 1), (x + 1, H - 1)], 1, W, H)   # 밑동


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
for k in range(len(BAMBOO)):
    bamboo(px, k * T, T * 1, k)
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

rd = Image.new('RGBA', (T * len(TALL_FRAMES), T), (0, 0, 0, 0))
rdp = rd.load()
for f, (lean, part) in enumerate(TALL_FRAMES):
    reed(rdp, f * T, 0, lean, part)
rd.save(os.path.join(DST, 'reeds.png'))

fl = Image.new('RGBA', (T * len(TALL_FRAMES), T), (0, 0, 0, 0))
flp = fl.load()
for f, (lean, part) in enumerate(TALL_FRAMES):
    flower(flp, f * T, 0, lean, part)
fl.save(os.path.join(DST, 'flowers.png'))


# ---------- 손오공(16×16, 4방향 × 걷기 4장 + 서 있기 2장 + 스킬 자세 1장) ----------
# 원본 그림: art/sprites/wukong.png(도트 편집기로 고친다. 편집용 팔레트 art/sprites/glyph-palette.gpl).
# 디자인은 art/concepts/wukong-glyph-v1.png(한 모습이 22×27도트쯤인 시안)를 16×16에 맞춰 다시 찍은 것.
# 원본은 게임 그림(wukong_walk.png)과 같은 칸 배치(16×16 칸, 열 = 아래·위·왼·오른, 행 = 걷기 0~3 · 4 숨 내쉼 · 5 눈 깜빡임)에
# 두 줄을 더 둔다: 6 숨 내쉴 때 꼬리(선 그림에서 꼬리만 바꾼 것). 숨 내쉼(4)을 저절로 만들 때 이 그림에서 머리를 내린다 →
# 숨 쉬며 머리가 내려갈 때 꼬리도 같이 움직인다. 비워 두면 선 그림 꼬리 그대로(이 줄은 게임 그림에는 들어가지 않는다).
# 7 스킬 자세: 두 손으로 여의봉을 보는 쪽으로 내민다(찌르기·늘어나라 여의봉!). 여의봉 끝 금빛(7번) 한 점에서 늘어난다 —
# 아래 (7, 15) · 위 (7, 0) · 왼 (0, 10) · 오른 (15, 10)(전투 코드 FightView.STAFF_TIP과 맞춘다). 게임 그림 행 6으로 들어간다.
# 비워 두면 서 있는 그림 그대로
#   - 행 0(서 있는 그림)의 앞·뒤·왼은 꼭 그린다. 나머지 칸은 비워 두면 행 0에서 저절로 만든다(그려 두면 그 그림을 그대로 쓴다)
#   - 오른쪽 열이 다 비어 있으면 왼쪽 열을 칸마다 뒤집는다
#   - 윤곽선은 그리지 않는다: 몸 둘레에 바탕색(0번) 한 줄을 저절로 두른다(풀·나무·흙길 위에서도 또렷하게. 검은 바탕에서는 안 보인다)
#   - 색은 편집용 팔레트 아홉 색만 쓴다(산기슭 숲 팔레트 그대로라 편집기에서 게임과 같은 색으로 보인다). 그 밖의 색은 가장 가까운 색으로 바꾸고 알린다.
#     게임에서는 색이 아니라 번호로 칠해 장면 팔레트에 따라 바뀐다
#       눈 080a0b(0번. 깜빡일 때 얼굴색으로) · 짙은 그늘 12302e(1번) · 옷 2c8a86(2번) · 밝은 초록 9bd34f(3번) · 얼굴·귀·손 eef3dc(4번)
#       털 b0703a(5번) · 여의봉 대 8a5228(5번. 숨쉴 때 이 세로줄은 움직이지 않는다) · 빨강 e24b3b(6번) · 금빛 f4c64e(7번)
# 저절로 만드는 칸(행 0을 바탕으로):
#   걷기 1·3: 다리(13줄 옷 2번·14줄 신 1번)만 땅에 두고 나머지(여의봉·꼬리까지)를 1도트 올리며 한쪽 신을 든다(1 그림 오른쪽, 3 왼쪽). 걷기 0·2는 서 있는 그림
#   숨 내쉼: 머리(0~8줄)를 1도트 내린다(여의봉 대 세로줄은 그대로). 눈 깜빡임: 눈을 얼굴색으로(눈이 없는 뒷모습은 그대로라, 꼬리 튕김은 원본에 직접 그려 둠)
WK_SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'sprites', 'wukong.png')
WK_COLORS = {'e': '080a0b', '1': '12302e', '2': '2c8a86', '3': '9bd34f', '4': 'eef3dc', '5': 'b0703a', 'b': '8a5228', '6': 'e24b3b', '7': 'f4c64e'}
WK_SLOT = {'0': 0, 'e': 0, '1': 1, '2': 2, '3': 3, '4': 4, '5': 5, 'b': 5, '6': 6, '7': 7}
WK_ROWS = 7       # 게임 그림 줄: 걷기 넷 · 숨 내쉼 · 깜빡임 · 스킬 자세
WK_SRC_ROWS = 8   # 원본 줄: 걷기 넷 · 숨 내쉼 · 깜빡임 · 숨 내쉴 때 꼬리 · 스킬 자세
WK_SRC_THRUST = 7


def wk_load(path):
    """원본 PNG → 칸마다 글자 그림(16줄 × 16글자, '.' 비움). 아무것도 안 그린 칸은 None"""
    im = Image.open(path).convert('RGBA')
    if im.size != (T * 4, T * WK_SRC_ROWS):
        sys.exit('%s: 크기가 %d×%d여야 한다(지금 %d×%d)' % (path, T * 4, T * WK_SRC_ROWS, im.size[0], im.size[1]))
    pal = {ch: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) for ch, h in WK_COLORS.items()}
    exact = {c: ch for ch, c in pal.items()}
    p = im.load()
    cells, odd = {}, []
    for col in range(4):
        for row in range(WK_SRC_ROWS):
            rows, empty = [], True
            for y in range(T):
                line = ''
                for x in range(T):
                    r, g, b_, a = p[col * T + x, row * T + y]
                    if a < 128:
                        line += '.'
                        continue
                    empty = False
                    ch = exact.get((r, g, b_))
                    if ch is None:
                        ch = min(pal, key=lambda k: sum((u - v) ** 2 for u, v in zip(pal[k], (r, g, b_))))
                        odd.append((col * T + x, row * T + y))
                    line += ch
                rows.append(line)
            cells[(col, row)] = None if empty else rows
    if odd:
        print('손오공 원본: 팔레트에 없는 색 %d점을 가까운 색으로 바꿨다(처음 몇 점: %s)' % (len(odd), odd[:5]))
    for col in range(3):
        if cells[(col, 0)] is None:
            sys.exit('%s: 행 0(서 있는 그림)의 %s 칸이 비었다' % (path, ['앞', '뒤', '왼'][col]))
    return cells


def wk_staff_x(rows):
    return next((x for x in range(T) if any(r[x] == 'b' for r in rows)), -1)


def wk_frame(rows, step):
    """걷기 한 장: step 1·3은 다리(13·14줄의 옷·신)만 땅에 두고 나머지를 1도트 올린다.
    다리 위 빈 줄(12)은 허리 아래 옷으로 잇고, 한쪽 신(14줄)을 13줄로 든다(3 그림 왼쪽, 1 오른쪽)"""
    if step in (0, 2):
        return list(rows)
    g = [['.'] * T for _ in range(T)]
    for y in range(T):
        for x in range(T):
            ch = rows[y][x]
            if ch == '.':
                continue
            if y in (13, 14) and ch in '12':
                g[y][x] = ch
            elif y > 0:
                g[y - 1][x] = ch
    for x in range(T):
        if rows[13][x] in '12' and g[12][x] == '.':
            g[12][x] = rows[12][x] if rows[12][x] in '12' else '2'
    for x in (range(0, 8) if step == 3 else range(8, T)):
        if rows[14][x] == '1':
            g[13][x] = '1'
            g[14][x] = '.'
    return [''.join(r) for r in g]


def wk_breath(rows):
    """숨 내쉼: 머리(0~8줄)를 1도트 내린다(턱이 옷깃을 덮는다). 여의봉 대 세로줄·팔·꼬리·허리 아래는 그대로"""
    sx = wk_staff_x(rows)
    g = [list(r) for r in rows]
    for y in range(9):
        for x in range(T):
            if x != sx and rows[y][x] != '.':
                g[y][x] = '.'
    for y in range(8, -1, -1):
        for x in range(T):
            if x != sx and rows[y][x] != '.':
                g[y + 1][x] = rows[y][x]
    return [''.join(r) for r in g]


def wk_blink(rows):
    """눈 깜빡임: 눈(e)을 얼굴(4번)로"""
    return [r.replace('e', '4') for r in rows]


def wk_outline(rows):
    """몸 둘레(위아래 옆 네 이웃)에 바탕색(0번) 윤곽 한 줄"""
    out = [list(r) for r in rows]
    for y in range(T):
        for x in range(T):
            if rows[y][x] == '.' and any(0 <= y + dy < T and 0 <= x + dx < T and rows[y + dy][x + dx] != '.'
                                         for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                out[y][x] = '0'
    return [''.join(r) for r in out]


def wk_frames(cells, col):
    """한 열(방향)의 일곱 장: 그려 둔 칸은 그대로, 빈 칸은 행 0에서 만든다(스킬 자세는 원본 행 7, 비면 서 있는 그림)"""
    base = cells[(col, 0)]
    tail = cells[(col, 6)] if cells[(col, 6)] is not None else base   # 숨 내쉴 때 꼬리
    made = [wk_frame(base, 0), wk_frame(base, 1), wk_frame(base, 2), wk_frame(base, 3), wk_breath(tail), wk_blink(base)]
    walk = [cells[(col, row)] if cells[(col, row)] is not None else made[row] for row in range(6)]
    thrust = cells[(col, WK_SRC_THRUST)]
    return walk + [thrust if thrust is not None else list(base)]


wk_cells = wk_load(WK_SRC)
wk_cols = [wk_frames(wk_cells, col) for col in range(3)]
if all(wk_cells[(3, row)] is None for row in range(WK_SRC_ROWS)):
    wk_cols.append([[r[::-1] for r in rows] for rows in wk_cols[2]])   # 오른쪽 = 왼쪽 뒤집기
else:
    wk_cols.append(wk_frames(wk_cells, 3))
wk = Image.new('RGBA', (T * 4, T * WK_ROWS), (0, 0, 0, 0))
wp = wk.load()
for col, frames in enumerate(wk_cols):
    for row, rows in enumerate(frames):
        for y, line in enumerate(wk_outline(rows)):
            for x, ch in enumerate(line):
                if ch != '.':
                    wp[col * T + x, row * T + y] = ix(WK_SLOT[ch])
wk.save(os.path.join(DST, 'wukong_walk.png'))


# ---------- 흑풍산 잡요괴(yokai_walk.png, 요괴마다 64×96을 가로로 이어 붙임) ----------
# 원본: art/blackwind-walk-v1/sprites.json(손으로 찍은 16×16 글자 그림)과 그 폴더 render_sprites.py의 frames(걷기·숨·깜빡임 규칙).
# 요괴 한 칸 배치는 손오공과 같다: 열 = 아래·위·왼·오른, 행 = 걷기 0~3 · 4 숨 내쉼 · 5 깜빡임 · 6·7 공격(sprites.json의 swing
# 칼 휘두르기 들기 · 벤 뒤는 늑대 졸개 · 늑대 요괴, shoot 활 쏘기 당기기 · 쏜 뒤는 늑대 궁수. 없는 요괴는 서 있는 그림, 오른쪽은 왼쪽을 뒤집는다).
# 요괴 순서는 atlas_order
# (늑대 졸개·늑대 궁수·독사·여우 술사·곰 문지기·바위 요괴·잿불 요괴·늑대 요괴), 요괴 n의 칸은 x = n × 64부터.
# 글자는 sprites.json의 slots로 팔레트 번호에 맞추고, 몸 둘레에 0번 윤곽을 두른다(손오공처럼)
import importlib.util
_ys = importlib.util.spec_from_file_location(
    'blackwind_walk', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'blackwind-walk-v1', 'render_sprites.py'))
YK = importlib.util.module_from_spec(_ys)
_ys.loader.exec_module(YK)
YK_ORDER = YK.D['atlas_order']
YK_SLOT = YK.D['slots']
YK_SWING = 2   # 공격 행 수(게임 그림 행 6·7: 칼 휘두르기·활 쏘기)
YK_ROWS = YK.ROWS + YK_SWING
yk = Image.new('RGBA', (T * 4 * len(YK_ORDER), T * YK_ROWS), (0, 0, 0, 0))
ykp = yk.load()
_yk_sp = {s['id']: s for s in YK.D['sprites']}
for n, yid in enumerate(YK_ORDER):
    sp = _yk_sp[yid]
    fr = YK.frames(sp)
    for k in range(YK_SWING):
        sw = sp.get('swing') or sp.get('shoot')
        fr.append([sw[d][k] for d in ('down', 'up', 'left')] + [[r[::-1] for r in sw['left'][k]]] if sw else list(fr[0]))
    for row in range(YK_ROWS):
        for col in range(4):
            for y, line in enumerate(wk_outline(fr[row][col])):
                for x, ch in enumerate(line):
                    if ch != '.':
                        ykp[n * T * 4 + col * T + x, row * T + y] = ix(0 if ch == '0' else YK_SLOT[ch])
yk.save(os.path.join(DST, 'yokai_walk.png'))


# ---------- 방 안 물건(objects.png, 32×32 한 줄) ----------
# 방 종류마다 하나(기획서 '방 유형'): 보물방 상자 · 상인방 떠돌이 상인 · 쉼터 산신각 · 중간보스 굴 입구 · 사건방 서유기 장면 넷.
# 글자 = 팔레트 번호('.' 투명, 0은 칠한 까망). 16줄짜리는 14줄이 발, 32줄짜리는 30줄이 발
OBJ_CHEST = [   # 붉은 궤짝. 둥근 뚜껑에 금테, 가운데는 네모난 구멍이 난 엽전 모양 자물쇠
    ".............7..",
    "............747.",
    ".............7..",
    "....44777777....",
    "...4766666675...",
    "..476766667675..",
    ".47667666676675.",
    ".76676777767665.",
    ".55554777775555.",
    ".00007400770000.",
    ".76667700776665.",
    ".76676577567665.",
    ".77676666667675.",
    ".57777777777775.",
    "..55........55..",
    "................"]
OBJ_CHEST_OPEN = [   # 뚜껑이 뒤로 젖혀지고 안은 비었다
    "....44777777....",
    "...4766666675...",
    "..476555555675..",
    "..765111111565..",
    "..765111111565..",
    "..755555555555..",
    ".75111111111155.",
    ".71000000000015.",
    ".71000000000015.",
    ".77777555577775.",
    ".76666777766665.",
    ".76676577567665.",
    ".77676666667675.",
    ".57777777777775.",
    "..55........55..",
    "................"]
OBJ_MERCHANT = [   # 삿갓 쓰고 짐 보따리를 높이 진 떠돌이 상인
    ".......55.......",
    ".....444444.....",
    "....44444444....",
    "....11111111....",
    "....44444444....",
    "...5555555555...",
    "...5555555555...",
    "...1111111111...",
    "...5555555555...",
    "...5555555555...",
    "...1111111111...",
    "...5555555555...",
    "...5...77...5...",
    "...5..7777..5...",
    "..777777777777..",
    "....11111111....",
    "....4e4444e4....",
    ".....444444.....",
    "...5222222225...",
    "..452222222254..",
    "...5666666665...",
    "...5222222225...",
    "...5.22..22.5...",
    "...5.11..11.5..."]
OBJ_SHRINE = [   # 산신각: 기와 지붕, 붉은 기둥, 현판, 산신 그림, 향
    "." * 15 + "22" + "." * 15,
    "." * 12 + "2" * 8 + "." * 12,
    "." * 8 + "2" * 16 + "." * 8,
    "." * 4 + "2" * 24 + "." * 4,
    ".." + "22" + "1" * 24 + "22" + "..",
    ".2" + "." * 28 + "2.",
    "." * 7 + "66" + "." * 14 + "66" + "." * 7,
    "." * 7 + "66" + "." * 5 + "6666" + "." * 5 + "66" + "." * 7,
    "." * 7 + "66" + "." * 5 + "6776" + "." * 5 + "66" + "." * 7,
    "." * 7 + "66" + "." * 5 + "6666" + "." * 5 + "66" + "." * 7,
    "." * 7 + "66" + "." * 14 + "66" + "." * 7,
    "." * 7 + "66" + "..." + "44444444" + "..." + "66" + "." * 7,
    "." * 7 + "66" + "..." + "41111114" + "..." + "66" + "." * 7,
    "." * 7 + "66" + "..." + "41111114" + "..." + "66" + "." * 7,
    "." * 7 + "66" + "..." + "44444444" + "..." + "66" + "." * 7,
    "." * 7 + "66" + "." * 6 + "77" + "." * 6 + "66" + "." * 7,
    "." * 7 + "66" + "." * 5 + "5555" + "." * 5 + "66" + "." * 7,
    "." * 4 + "2" * 24 + "." * 4,
    "." * 4 + "1" * 24 + "." * 4]
def obj_cave():   # 굴 입구: 줄무늬 바위 언덕(빛 쪽 4·그늘 쪽 2·밑단 1)에 까만 아가리, 안에 붉은 눈 둘, 앞에 뼈
    g = [["."] * 32 for _ in range(32)]
    cx, base, rx, ry = 15.5, 30.0, 15.0, 17.0
    top = int(base - ry)
    for y in range(32):
        for x in range(32):
            d = ((x - cx) / rx) ** 2 + ((y - base) / ry) ** 2
            if d <= 1.0 and y <= 30 and (y - top) % 2 == 0:
                g[y][x] = "4" if x < cx - 2 else "2"
                if d > 0.75 and y > base - 6:
                    g[y][x] = "1"
    ax, ay, ar = 15.5, 24.0, 6.0
    for y in range(17, 31):
        for x in range(32):
            if abs(x - ax) <= ar - 0.5 and (y >= ay or (x - ax) ** 2 + (y - ay) ** 2 <= (ar - 0.5) ** 2):
                g[y][x] = "0"
            elif abs(x - ax) <= ar + 0.5 and (y >= ay or (x - ax) ** 2 + (y - ay) ** 2 <= (ar + 0.6) ** 2):
                g[y][x] = "1"
    g[25][13] = g[25][18] = "6"
    for x, y in ((8, 30), (9, 29), (23, 30)):
        g[y][x] = "4"
    return ["".join(r) for r in g]
OBJ_WOMAN = [   # 길가의 여인(백골부인이 둔갑했을지도), 중국풍: 양쪽으로 올린 쌍상투에 붉은 댕기(머리는 둘레 2·안 1, 검은 바닥에서도 보이게), 눈,
    # 흰 저고리, 붉은 단을 댄 넓은 소매, 가슴께 높이 맨 붉은 허리띠, 땅에 닿는 청록 치마. 테가 넓은 둥근 바구니를 두 손으로 앞에 들었다
    "...222....222...",
    "...6212222126...",
    "....21111112....",
    "....24444442....",
    "....24044042....",
    "....24444442....",
    "....2.4444.1....",
    "...4442442444...",
    "..444444224444..",
    ".44466666666444.",
    ".44445555554444.",
    ".44425555552444.",
    ".66622555522666.",
    "...2212222122...",
    "...2222222222...",
    "................"]
OBJ_EARTHGOD = ["................"] * 6 + [   # 토지신: 땅에서 솟은 작은 노인, 흰 수염, 호리병 지팡이
    "......5555...7..",
    ".....555555..5..",
    ".....4e44e4..5..",
    ".....444444..5..",
    "....44444444.5..",
    ".....444444..5..",
    "....22444422.5..",
    "....22222222.5..",
    "....11....11.5..",
    "................"]
OBJ_WOODCUTTER = [   # 묶인 나무꾼: 나무 기둥에 밧줄로 묶였다
    ".......21.......",
    ".......21.......",
    "......1111......",
    ".....211112.....",
    ".....244442.....",
    ".....2e44e2.....",
    ".....244442.....",
    "......2442......",
    "....24444442....",
    "...5555555555...",
    "....24444442....",
    "...5555555555...",
    "....24444442....",
    "....24.44.42....",
    "....21.11.12....",
    "................"]
OBJ_BUDDHA = [   # 버려진 절: 이끼 낀 돌부처(앉은 모습)
    ".......44.......",
    "......4444......",
    ".....244442.....",
    "....22443422....",
    "....22144122....",
    "....22444422....",
    ".....224422.....",
    "...2244444422...",
    "..224434444422..",
    "..244447744442..",
    "..244444444442..",
    ".22444444444422.",
    ".24444444444442.",
    ".22222222222222.",
    "..111111111111..",
    ".11111111111111."]
OBJ_BOX = ["................"] * 7 + [   # 작은 나무 함. 평평한 뚜껑에 붉은 인장을 찍은 봉인지, 양쪽 귀퉁이에 청록색 장석
    "...775555555....",
    "...555444555....",
    "..47754445552...",
    "...500464005....",
    "...555444555....",
    "...555551155....",
    "...225555522....",
    "....55...55.....",
    "................"]
OBJ_BOX_OPEN = ["................"] * 5 + [   # 연 작은 함. 봉인지는 사라지고 젖힌 뚜껑 아래로 빈 속이 보인다
    "...755555555....",
    "...511111115....",
    "...511111115....",
    "...555555555....",
    "..51000000015...",
    "...500000005....",
    "...575555555....",
    "...555551155....",
    "...225555522....",
    "....55...55.....",
    "................"]
OBJECTS = [OBJ_CHEST, OBJ_CHEST_OPEN, OBJ_MERCHANT, OBJ_SHRINE, obj_cave(), OBJ_WOMAN, OBJ_EARTHGOD, OBJ_WOODCUTTER, OBJ_BUDDHA, OBJ_BOX, OBJ_BOX_OPEN]
ob = Image.new('RGBA', (32 * len(OBJECTS), 32), (0, 0, 0, 0))
op = ob.load()
for i, rows in enumerate(OBJECTS):
    w = len(rows[0])
    assert all(len(r) == w for r in rows), i
    foot = 14 if len(rows) == 16 else 30
    if len(rows) not in (16, 32):
        foot = len(rows) - 1
    oy = 30 - foot          # 발 줄을 30줄에
    ox = (32 - w) // 2      # 한 칸 폭은 가운데
    for y, line in enumerate(rows):
        for x, ch in enumerate(line):
            if ch != '.':
                op[i * 32 + ox + x, oy + y] = ix(0 if ch == 'e' else int(ch))
ob.save(os.path.join(DST, 'objects.png'))


# ---------- Godot 다시 가져오기 ----------
# Godot는 그림 파일이 바뀌어도 게임을 바로 켜면 예전에 가져온 사본(.godot/imported)을 쓴다.
# 내보낸 폴더가 Godot 프로젝트 안이고 godot 명령이 있으면 여기서 다시 가져온다(에디터를 열어도 다시 가져온다)
proj = os.path.abspath(DST)
while proj != os.path.dirname(proj) and not os.path.exists(os.path.join(proj, 'project.godot')):
    proj = os.path.dirname(proj)
if os.path.exists(os.path.join(proj, 'project.godot')):
    import shutil, subprocess
    if shutil.which('godot'):
        subprocess.run(['godot', '--headless', '--path', proj, '--import'], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        print('Godot 다시 가져옴')
    else:
        print('godot 명령이 없어 다시 가져오지 못했다: Godot 에디터로 프로젝트를 한 번 열면 바뀐 그림이 들어간다')

print('ok')
