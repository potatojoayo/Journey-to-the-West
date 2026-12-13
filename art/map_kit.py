# 2D 맵 꾸러미: 위에서 비스듬히 내려다본 숲(밝은 풀밭, 짙은 풀 덩이, 물, 나무·덤불·바위·꽃).
# 16픽셀 타일(전투 칸 32 = 2×2 타일). 땅 경계는 '듀얼 그리드' 자동 타일이다:
#   데이터는 16픽셀 칸마다 '짙은 풀인가/물인가'이고, 그림 타일은 반 칸 어긋나 네 모서리(데이터 칸 넷)를 보고 16가지 모양 중 하나를 고른다.
#   모양 번호 m = 왼위 1 + 오른위 2 + 왼아래 4 + 오른아래 8.
# 큰 무늬가 16픽셀마다 되풀이되지 않게 무늬는 64픽셀 주기로 그리고, 같은 모양도 자리(x%4, y%4)마다 따로 그린다.
#   ground.png  128×128  밝은 풀밭(이어 붙는 무늬, 경계 없음)
#   dark.png    1024×64  짙은 풀 덩이: 모양 m마다 64×64 묶음(그 안에 자리별 16픽셀 타일 4×4). 위 가장자리는 밝게, 아래 밝은 풀에 그늘
#   water.png   1024×64  물: 북쪽 물가에 흙 둑, 물가에 물거품, 얕은 곳은 밝게
#   tree.png    64×80 ×3 큰 나무(발밑이 아래 가운데), bush.png 32×24 ×2, rock.png 32×32 ×3, deco.png 8×8 ×8(꽃·풀포기)
import math, random, sys, os
from PIL import Image
DST = sys.argv[1]
os.makedirs(DST, exist_ok=True)
HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 'bg_common.py'), encoding='utf-8').read())   # noise(), hx()

def rgba(c, a=255):
    return hx(SWAP.get(c, c)) + (a,)

SWAP = {}   # 팔레트를 바꿀 때 코드에 바로 적힌 색(꽃)을 바꾼다

C = {
    # 밝은 풀밭(노란빛 도는 연두)
    'g0': '#8ccb45', 'g1': '#7fbe40', 'g2': '#9bd551', 'g3': '#6dab37', 'g4': '#b4e169', 'g5': '#5c9a33',
    # 짙은 풀(빽빽한 잎 덩이)
    'd0': '#4e9a3b', 'd1': '#448c35', 'd2': '#5cab43', 'd3': '#3a7b2f', 'd4': '#73bd4b', 'd5': '#2f6a2a',
    # 물
    'w0': '#1c4a5c', 'w1': '#22596e', 'w2': '#2b6f84', 'w3': '#3f8e9c', 'w4': '#a6e6de', 'w5': '#6fc2c0',
    # 물가 흙 둑
    'b0': '#6b5236', 'b1': '#56412c', 'b2': '#433224', 'b3': '#2f241c',
    # 나무 잎·줄기
    't0': '#3f8c3b', 't1': '#327737', 't2': '#56a744', 't3': '#7cc451', 't4': '#255f2f', 'tO': '#173d22',
    'k0': '#6f4a2b', 'k1': '#573822', 'k2': '#8c6038', 'k3': '#3e2818',
    # 바위(보랏빛 도는 갈색 돌)
    'r0': '#93766b', 'r1': '#795e59', 'r2': '#b29384', 'r3': '#d0b3a0', 'r4': '#5c4548', 'rO': '#36262b',
}
# 둘째 인자 r64: Resurrect 64(Kerrie Lake, lospec.com/palette-list/resurrect-64)의 색만 쓴다
#          r64m: 같은 팔레트에서 어둡고 누런 쪽(올리브·세이지·남색)만 골라 Sea of Stars처럼 차분하게
PAL = sys.argv[2] if len(sys.argv) > 2 else ''
if PAL in ('r64', 'r64m'):
    C.update({
        # 밝은 풀: 91db69와 1ebc73 사이 색이 없어 어두운 얼룩은 빼고 밝은 얼룩(cddf6c)만, 풀잎 그늘은 1ebc73
        'g0': '#91db69', 'g1': '#91db69', 'g2': '#cddf6c', 'g3': '#1ebc73', 'g4': '#d5e04b', 'g5': '#165a4c',
        'd0': '#239063', 'd1': '#165a4c', 'd2': '#1ebc73', 'd3': '#165a4c', 'd4': '#91db69', 'd5': '#0b5e65',
        'w0': '#0b5e65', 'w1': '#0b5e65', 'w2': '#0b8a8f', 'w3': '#0eaf9b', 'w4': '#8ff8e2', 'w5': '#30e1b9',
        'b0': '#966c6c', 'b1': '#694f62', 'b2': '#45293f', 'b3': '#2e222f',
        't0': '#239063', 't1': '#165a4c', 't2': '#1ebc73', 't3': '#91db69', 't4': '#0b5e65', 'tO': '#313638',
        'k0': '#694f62', 'k1': '#45293f', 'k2': '#966c6c', 'k3': '#2e222f',
        'r0': '#7f708a', 'r1': '#625565', 'r2': '#9babb2', 'r3': '#c7dcd0', 'r4': '#3e3546', 'rO': '#2e222f',
    })
    SWAP.update({
        '#f4f1e6': '#ffffff', '#f0a6c0': '#eaaded', '#f6d24a': '#f9c22b',
        '#f6f3e8': '#ffffff', '#f2c94a': '#f9c22b', '#f2a2bf': '#ed8099', '#fff0b0': '#fbff86',
        '#f7dc5c': '#f9c22b', '#c7832a': '#cd683d', '#e2503f': '#e83b3b', '#5a2a1e': '#6e2727',
    })
if PAL == 'r64m':
    C.update({
        # 풀밭: 올리브(밝기 0.4쯤, 노란 쪽으로 기운 초록)
        # 676633과 a2a947 사이 색이 없어 밝은 얼룩은 빼고 잔 풀잎 끝만 a2a947
        'g0': '#676633', 'g1': '#676633', 'g2': '#676633', 'g3': '#4c3e24', 'g4': '#a2a947', 'g5': '#4c3e24',
        # 짙은 풀 덩이: 세이지(회색 섞인 초록)
        'd0': '#374e4a', 'd1': '#313638', 'd2': '#547e64', 'd3': '#313638', 'd4': '#92a984', 'd5': '#2e222f',
        # 물: 남색
        'w0': '#323353', 'w1': '#323353', 'w2': '#484a77', 'w3': '#4d65b4', 'w4': '#c7dcd0', 'w5': '#4d65b4',
        # 나무 잎: 볕 받는 쪽은 누런 올리브, 그늘은 푸른 세이지로
        't0': '#547e64', 't1': '#374e4a', 't2': '#676633', 't3': '#a2a947', 't4': '#313638', 'tO': '#2e222f',
        # 바위: 한 단계 어둡게
        'r0': '#625565', 'r1': '#3e3546', 'r2': '#7f708a', 'r3': '#9babb2', 'r4': '#2e222f', 'rO': '#2e222f',
    })
    SWAP.update({'#f4f1e6': '#c7dcd0', '#f6f3e8': '#c7dcd0', '#f6d24a': '#fbb954', '#f2c94a': '#fbb954', '#f7dc5c': '#fbb954'})
P = 64   # 무늬 주기
T = 16   # 타일

def wrap(a, x, y):
    return a[y % P][x % P]

# ---------- 밝은 풀밭 ----------
def make_ground():
    G = 128
    im = Image.new('RGBA', (G, G), rgba(C['g0']))
    p = im.load()
    n1 = noise(G, G, 3, 11, 3)
    n2 = noise(G, G, 9, 12, 2)
    for y in range(G):
        for x in range(G):
            v = n1[y][x] * 0.75 + n2[y][x] * 0.25
            k = 'g1' if v < 0.42 else 'g2' if v > 0.62 else 'g0'
            p[x, y] = rgba(C[k])
    rnd = random.Random(5)
    for _ in range(520):   # 잔 풀잎: 짧은 세로 획(밝은 끝·어두운 밑)
        x, y = rnd.randrange(G), rnd.randrange(G)
        base = p[x, y]
        dark = 'g3' if base == rgba(C['g1']) else 'g1' if base == rgba(C['g0']) else 'g0'
        p[x, (y + 1) % G] = rgba(C[dark])
        if rnd.random() < .6:
            p[x, y] = rgba(C['g4'] if base == rgba(C['g2']) else C['g2'])
    stamps = [['.H.H.', 'LGLGL', '.g.g.'], ['.H.', 'LGL', 'g.g'], ['H.H', 'GLG', '.g.'], ['.H..', 'LGH.', 'gGL.', '.g..']]
    sp = {'H': 'g4', 'L': 'g2', 'G': 'g0', 'g': 'g3'}
    for _ in range(70):    # 풀 포기
        st = rnd.choice(stamps)
        x0, y0 = rnd.randrange(G), rnd.randrange(G)
        for j, row in enumerate(st):
            for i, ch in enumerate(row):
                if ch != '.':
                    p[(x0 + i) % G, (y0 + j) % G] = rgba(C[sp[ch]])
    for _ in range(9):     # 작은 들꽃(드문드문)
        x, y = rnd.randrange(G), rnd.randrange(G)
        petal = rnd.choice(['#f4f1e6', '#f4f1e6', '#f0a6c0'])
        p[x, y] = rgba('#f6d24a')
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            p[(x + dx) % G, (y + dy) % G] = rgba(petal)
    return im

# ---------- 짙은 풀 무늬(잎 덩이 비늘) ----------
def make_dark_tex():
    a = [[C['d0']] * P for _ in range(P)]
    rnd = random.Random(21)
    clumps = [(rnd.randrange(P), rnd.randrange(P), rnd.choice((3, 3, 4, 4, 5))) for _ in range(150)]
    clumps.sort(key=lambda c: c[1])   # 위에서 아래로: 아래(앞) 덩이가 위 덩이를 덮는다
    for cx, cy, r in clumps:
        for dy in range(-r, r + 1):
            for dx in range(-r, r + 1):
                d = math.hypot(dx, dy * 1.15)
                if d > r + 0.2:
                    continue
                s = (-dx - dy) / (r * 1.41)   # 왼쪽 위가 밝다
                if d > r - 1.2:
                    k = 'd2' if s > 0.25 else 'd5' if s < -0.45 else 'd3' if s < -0.1 else 'd0'
                else:
                    k = 'd2' if s > 0.45 else 'd1' if s < -0.2 else 'd0'
                a[(cy + dy) % P][(cx + dx) % P] = C[k]
    for _ in range(40):
        x, y = rnd.randrange(P), rnd.randrange(P)
        a[y][x] = C['d4']
    return a

# ---------- 듀얼 그리드 경계 ----------
NB = noise(P, P, 4, 31, 3)     # 경계를 크게 구불리는 잡음
NF = noise(P, P, 16, 32, 2)    # 잎 덩이처럼 잘게 오톨도톨
NW = noise(P, P, 4, 41, 3)     # 물 경계는 덜 오톨도톨하게

def corners(m):
    return m & 1, (m >> 1) & 1, (m >> 2) & 1, (m >> 3) & 1

def field(m, gx, gy, x, y, a1, a2, nf):
    tl, tr, bl, br = corners(m)
    u = (x + 0.5) / T
    v = (y + 0.5) / T
    top = tl * (1 - u) + tr * u
    bot = bl * (1 - u) + br * u
    return top * (1 - v) + bot * v + a1 * (wrap(NB if nf is NF else NW, gx, gy) - 0.5) + a2 * (wrap(nf, gx, gy) - 0.5)

def make_dark(tex):
    im = Image.new('RGBA', (P * 16, P), (0, 0, 0, 0))
    p = im.load()
    for m in range(16):
        for vj in range(4):
            for vi in range(4):
                for y in range(T):
                    for x in range(T):
                        gx, gy = vi * T + x, vj * T + y
                        F = lambda xx, yy: field(m, gx + xx - x, gy + yy - y, xx, yy, 0.44, 0.22, NF) >= 0.5
                        px, py = m * P + vi * T + x, vj * T + y
                        if F(x, y):
                            if not F(x, y - 1):
                                p[px, py] = rgba(C['d4'])          # 위 가장자리: 볕 받는 잎끝
                            elif not F(x, y - 2):
                                p[px, py] = rgba(C['d2'])
                            elif not F(x, y + 1):
                                p[px, py] = rgba(C['d5'])          # 아래 가장자리: 잎 그늘
                            elif not F(x - 1, y) or not F(x + 1, y):
                                p[px, py] = rgba(C['d3'])
                            else:
                                p[px, py] = rgba(wrap(tex, gx, gy))
                        elif F(x, y - 1) or F(x, y - 2) or F(x, y - 3):
                            p[px, py] = (24, 70, 26, 120 if F(x, y - 1) else 80)   # 짙은 풀 아래 밝은 풀에 지는 그늘
    return im

def make_water():
    im = Image.new('RGBA', (P * 16, P), (0, 0, 0, 0))
    p = im.load()
    rip = noise(P, P, 6, 51, 2)
    for m in range(16):
        for vj in range(4):
            for vi in range(4):
                for y in range(T):
                    for x in range(T):
                        gx, gy = vi * T + x, vj * T + y
                        W = lambda xx, yy: field(m, gx + xx - x, gy + yy - y, xx, yy, 0.30, 0.06, NF) >= 0.5
                        px, py = m * P + vi * T + x, vj * T + y
                        if not W(x, y):
                            if W(x, y + 1) or W(x - 1, y) or W(x + 1, y):
                                p[px, py] = rgba(C['g5'])            # 물가 풀 테두리
                            continue
                        bank = next((k for k in (1, 2, 3, 4) if not W(x, y - k)), 0)
                        if bank:   # 북쪽 물가: 땅이 물보다 높아 흙 둑이 보인다
                            p[px, py] = rgba(C[('b0', 'b1', 'b2', 'b3')[bank - 1]])
                        elif not W(x, y - 5) or not W(x - 1, y) or not W(x + 1, y) or not W(x, y + 1):
                            p[px, py] = rgba(C['w4'])                # 물거품
                        elif not W(x, y - 6) or not W(x - 2, y) or not W(x + 2, y) or not W(x, y + 2):
                            p[px, py] = rgba(C['w3'])                # 얕은 물
                        else:
                            v = wrap(rip, gx, gy)
                            k = 'w0' if v < 0.42 else 'w2' if v > 0.62 else 'w1'
                            if (gy % 5 == 2) and ((gx * 7 + gy * 3) % 23) < 4 and v > 0.5:
                                k = 'w5'                              # 잔물결
                            p[px, py] = rgba(C[k])
    return im

# ---------- 공 여럿을 합친 덩이(나무 잎·덤불·바위): 높이 지도 → 햇빛 명암 ----------
def blob_sprite(w, h, balls, pal, outline, seed, bump=0.0, leafy=False):
    """balls: (cx, cy, rx, ry). 위에서 비스듬히 본 공 덩이. 왼쪽 위에서 빛. pal: 밝은 것부터 어두운 것까지 5색"""
    rnd = random.Random(seed)
    hgt = [[-1.0] * w for _ in range(h)]
    nz = noise(64, 64, 10, seed, 2)
    for cx, cy, rx, ry in balls:
        for y in range(h):
            for x in range(w):
                dx = (x + 0.5 - cx) / rx
                dy = (y + 0.5 - cy) / ry
                if leafy:   # 잎 덩이 가장자리를 오톨도톨하게
                    ang = math.atan2(dy, dx)
                    rr = 1 + bump * (math.sin(ang * 7 + cx) * 0.5 + (nz[y % 64][x % 64] - 0.5))
                else:
                    rr = 1 + bump * (nz[y % 64][x % 64] - 0.5)
                d = dx * dx + dy * dy
                if d <= rr * rr:
                    z = math.sqrt(max(0.0, rr * rr - d)) / rr
                    # 앞(아래) 덩이가 위에 온다: 높이에 아래쪽일수록 조금 더
                    val = z + (cy / h) * 0.6
                    if val > hgt[y][x]:
                        hgt[y][x] = val
                        BID[(x, y)] = (cx, cy)
                        lx = -0.55 * dx - 0.75 * dy + 0.35 * z   # 빛 방향과의 내적
                        hgt_l = lx
                        LIT[(x, y)] = hgt_l
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    p = im.load()
    for y in range(h):
        for x in range(w):
            if hgt[y][x] < 0:
                continue
            l = LIT[(x, y)] + (nz[(y * 3) % 64][(x * 3) % 64] - 0.5) * (0.5 if leafy else 0.25)
            k = 0 if l > 0.75 else 1 if l > 0.35 else 2 if l > -0.1 else 3 if l > -0.5 else 4
            p[x, y] = rgba(pal[k])
    # 덩이 사이 틈: 앞(아래) 덩이에 덮인 뒤 덩이 가장자리를 어둡게
    for y in range(h):
        for x in range(w):
            if hgt[y][x] < 0:
                continue
            for dx, dy in ((0, 1), (1, 0), (-1, 0)):
                xx, yy = x + dx, y + dy
                if 0 <= xx < w and 0 <= yy < h and hgt[yy][xx] >= 0 and BID.get((xx, yy)) != BID.get((x, y)) and hgt[yy][xx] > hgt[y][x] + 0.05:
                    p[x, y] = rgba(pal[4])
                    break
    # 테두리
    for y in range(h):
        for x in range(w):
            if hgt[y][x] < 0:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                xx, yy = x + dx, y + dy
                if not (0 <= xx < w and 0 <= yy < h) or hgt[yy][xx] < 0:
                    p[x, y] = rgba(outline)
                    break
    LIT.clear()
    BID.clear()
    return im

LIT = {}
BID = {}

def make_tree(seed):
    rnd = random.Random(seed)
    w, h = 64, 80
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    # 줄기와 뿌리
    tr = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    q = tr.load()
    for y in range(50, 79):
        half = 5 if y < 72 else 5 + (y - 71)
        for x in range(32 - half, 32 + half):
            t = (x - (32 - half)) / (2 * half)
            k = 'k2' if t < 0.3 else 'k0' if t < 0.65 else 'k1'
            if y >= 76 and (x % 3 == 0):
                k = 'k3'
            if (x * 5 + y * 3) % 11 == 0 and 0.2 < t < 0.8:
                k = 'k1'
            q[x, y] = rgba(C[k])
        q[32 - half, y] = rgba(C['k3'])
        q[32 + half - 1, y] = rgba(C['k3'])
    for x in range(32 - 13, 32 + 13):
        if tr.getpixel((x, 78))[3]:
            q[x, 79] = rgba(C['k3'])
    im.alpha_composite(tr)
    # 잎: 큰 덩이 여럿(뒤 → 앞)
    base = [(32, 13, 12, 10), (19, 19, 11, 10), (45, 19, 11, 10), (11, 31, 10, 10), (53, 31, 10, 10),
            (26, 27, 12, 11), (39, 27, 12, 11), (20, 41, 12, 10), (44, 41, 12, 10), (32, 43, 13, 10)]
    balls = [(cx + rnd.uniform(-2, 2), cy + rnd.uniform(-2, 2), rx + rnd.uniform(-1.5, 1.5), ry + rnd.uniform(-1, 1)) for cx, cy, rx, ry in base]
    leaves = blob_sprite(w, 58, balls, [C['t3'], C['t2'], C['t0'], C['t1'], C['t4']], C['tO'], seed, bump=0.16, leafy=True)
    # 잎 밑 그늘이 줄기 위에 진다
    sh = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    s = sh.load()
    for y in range(50, 56):
        for x in range(26, 38):
            if im.getpixel((x, y))[3]:
                s[x, y] = (20, 40, 20, 150)
    im.alpha_composite(sh)
    im.alpha_composite(leaves, (0, 0))
    return im

def make_bush(seed):
    rnd = random.Random(seed)
    balls = [(10 + rnd.uniform(-1, 1), 13, 8, 7), (22 + rnd.uniform(-1, 1), 13, 8, 7), (16, 9, 9, 7), (16, 16, 9, 6)]
    return blob_sprite(32, 24, balls, [C['t3'], C['t2'], C['t0'], C['t1'], C['t4']], C['tO'], seed, bump=0.2, leafy=True)

def make_rock(seed):
    rnd = random.Random(seed)
    balls = [(16, 19, 13, 10), (11 + rnd.uniform(-1, 1), 16, 8, 8), (21 + rnd.uniform(-1, 1), 15, 8, 9)]
    im = blob_sprite(32, 32, balls, [C['r3'], C['r2'], C['r0'], C['r1'], C['r4']], C['rO'], seed, bump=0.12)
    p = im.load()
    for _ in range(2):   # 금
        x, y = rnd.randrange(10, 22), rnd.randrange(14, 22)
        for _ in range(rnd.randrange(3, 6)):
            if p[x, y][3] and p[x, y] != rgba(C['rO']):
                p[x, y] = rgba(C['r4'])
            x += rnd.choice((-1, 0, 1)); y += 1
    for x in range(32):   # 꼭대기 이끼
        for y in range(32):
            if p[x, y][3] and p[x, y] != rgba(C['rO']) and p[x, y - 1 if y else 0] == rgba(C['rO']) and rnd.random() < .55:
                p[x, y] = rgba(C['d2'])
                if y + 1 < 32 and p[x, y + 1][3] and rnd.random() < .5:
                    p[x, y + 1] = rgba(C['d0'])
    return im

def make_deco():
    """8×8 칸 여덟: 흰 꽃, 분홍 꽃, 노란 꽃, 빨간 꽃, 풀포기 둘, 작은 돌 둘"""
    im = Image.new('RGBA', (64, 8), (0, 0, 0, 0))
    p = im.load()
    def flower(ox, petal, mid):
        for dx, dy in ((0, -1), (-1, 0), (1, 0), (0, 1)):
            p[ox + 3 + dx, 3 + dy] = rgba(petal)
        p[ox + 3, 3] = rgba(mid)
        p[ox + 3, 5] = rgba(C['g5'])
        p[ox + 2, 6] = rgba(C['g3'])
    flower(0, '#f6f3e8', '#f2c94a')
    flower(8, '#f2a2bf', '#fff0b0')
    flower(16, '#f7dc5c', '#c7832a')
    flower(24, '#e2503f', '#5a2a1e')
    for ox, rows in ((32, ['..H.H...', '.LGLGL..', '.g.g.g..']), (40, ['.H...H..', 'LGH.HGL.', '.gGLGg..', '..g.g...'])):
        for j, row in enumerate(rows):
            for i, ch in enumerate(row):
                if ch != '.':
                    p[ox + i, 4 + j] = rgba(C[{'H': 'g4', 'L': 'g2', 'G': 'g0', 'g': 'g3'}[ch]])
    for ox, rows in ((48, ['.lL.', 'lrrd', '.dd.']), (56, ['lL', 'rd'])):
        for j, row in enumerate(rows):
            for i, ch in enumerate(row):
                if ch != '.':
                    p[ox + 2 + i, 4 + j] = rgba(C[{'l': 'r3', 'L': 'r2', 'r': 'r0', 'd': 'r4'}[ch]])
    return im

make_ground().save(os.path.join(DST, 'ground.png'))
make_dark(make_dark_tex()).save(os.path.join(DST, 'dark.png'))
make_water().save(os.path.join(DST, 'water.png'))
trees = Image.new('RGBA', (64 * 3, 80), (0, 0, 0, 0))
for i in range(3):
    trees.alpha_composite(make_tree(7 + i * 13), (64 * i, 0))
trees.save(os.path.join(DST, 'tree.png'))
bushes = Image.new('RGBA', (64, 24), (0, 0, 0, 0))
for i in range(2):
    bushes.alpha_composite(make_bush(3 + i * 5), (32 * i, 0))
bushes.save(os.path.join(DST, 'bush.png'))
rocks = Image.new('RGBA', (96, 32), (0, 0, 0, 0))
for i in range(3):
    rocks.alpha_composite(make_rock(2 + i * 9), (32 * i, 0))
rocks.save(os.path.join(DST, 'rock.png'))
make_deco().save(os.path.join(DST, 'deco.png'))
print('ok')
