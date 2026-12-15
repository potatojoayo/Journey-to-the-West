"""흑풍산 잡요괴 4방향 걷기 + idle 그림 뽑기: python3 render_sprites.py (이 폴더에서)
칸 배치는 손오공 게임 그림(godot/art/glyph/wukong_walk.png)과 같다:
  열 = 아래·위·왼·오른, 행 = 걷기 0~3(0·2 서 있기, 1 보는 사람 오른쪽 다리 듦, 3 왼쪽 다리 듦) · 4 숨 내쉼 · 5 깜빡임
sprites.json → 요괴마다 <id>-sheet-16.png(64×96), 모두 모은 blackwind-atlas-16.png(64×672, atlas_order 순서로 세로),
확대 미리보기 preview.png, 움직이는 walk.gif(게임 걸음 박자)·walk-slow.gif(한 장씩 천천히)·idle.gif"""
import json, os
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
D = json.load(open(os.path.join(HERE, 'sprites.json')))
PAL = {k: tuple(int(v[i:i + 2], 16) for i in (0, 2, 4, 6)) for k, v in D['palette'].items()}
T = 16
ROWS = 6
DIRS = ('down', 'up', 'left', 'right')


def step(rows, legs, lift):
    """걷기 1·3: 몸 전체를 1도트 올린다. 디딘 다리(legs[left|right] 열 범위)는 row 줄부터 아래가 땅에 남고,
    그 위 한 줄에 row 줄을 한 번 더 그어 다리가 늘어난다. 든 다리는 몸과 같이 올라가 발이 땅에서 뜬다"""
    plant = legs['left'] if lift == 'right' else legs['right']
    g = [['.'] * T for _ in range(T)]
    for y in range(T):
        for x in range(T):
            if plant[0] <= x <= plant[1] and y >= legs['row']:
                g[y][x] = rows[y][x]
            elif y + 1 < T:
                g[y][x] = rows[y + 1][x]
    return [''.join(r) for r in g]


def shift(rows, moves):
    """다리 없는 요괴(독사): 사각형 [x0,y0,x1,y1,dx,dy] 안 그림을 옮긴다(원래 그림에서 한꺼번에)"""
    g = [list(r) for r in rows]
    put = []
    for x0, y0, x1, y1, dx, dy in moves:
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                if rows[y][x] != '.':
                    put.append((x + dx, y + dy, rows[y][x]))
                g[y][x] = '.'
    for x, y, ch in put:
        g[y][x] = ch
    return [''.join(r) for r in g]


def exhale(rows, rects, clip):
    """숨 내쉼: 사각형들 안 그림을 1도트 내린다(원래 그림에서 한꺼번에 옮긴다).
    clip이 아니면 사각형 바로 아래 줄을 덮는다(턱이 옷깃을 덮듯), clip이면 사각형 밖으로 나가는 줄은 버린다(불꽃이 작아진다)"""
    g = [list(r) for r in rows]
    inside, moves = set(), []
    for x0, y0, x1, y1 in rects:
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                inside.add((x, y))
                if rows[y][x] != '.':
                    moves.append((x, y + 1, rows[y][x]))
    for x, y in inside:
        g[y][x] = '.'
    for x, y, ch in moves:
        if clip and (x, y) not in inside:
            continue
        g[y][x] = ch
    return [''.join(r) for r in g]


def blink(rows, eyes):
    g = [list(r) for r in rows]
    for key, ch in eyes.items():
        x, y = map(int, key.split(','))
        g[y][x] = ch
    return [''.join(r) for r in g]


def walk_frame(sp, d, n):
    base = sp[d]
    w = sp['walk']
    if n in (0, 2):
        return list(base)
    if 'legs' in w:
        return step(base, w['legs'][d], 'right' if n == 1 else 'left')
    return shift(base, w['shift'][d][str(n)])


def frames(sp):
    """[행][열] 그림: 열 = 아래·위·왼·오른, 행 = 걷기 0~3 · 숨 내쉼 · 깜빡임"""
    cols = {}
    for d in ('down', 'up', 'left'):
        base = sp[d]
        cols[d] = [walk_frame(sp, d, n) for n in range(4)] + [
            exhale(base, sp['exhale'][d], sp['exhale_clip']), blink(base, sp['blink'].get(d, {}))]
    cols['right'] = [[r[::-1] for r in f] for f in cols['left']]
    return [[cols[d][row] for d in DIRS] for row in range(ROWS)]


def paint(im, rows, ox, oy, z=1, outline=None):
    dr = ImageDraw.Draw(im)
    if outline:
        for y in range(T):
            for x in range(T):
                if rows[y][x] == '.' and any(0 <= y + dy < T and 0 <= x + dx < T and rows[y + dy][x + dx] != '.'
                                             for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                    dr.rectangle([ox + x * z, oy + y * z, ox + x * z + z - 1, oy + y * z + z - 1], fill=outline)
    for y, r in enumerate(rows):
        assert len(r) == T
        for x, ch in enumerate(r):
            if ch != '.':
                dr.rectangle([ox + x * z, oy + y * z, ox + x * z + z - 1, oy + y * z + z - 1], fill=PAL[ch])


def main():
    order = D['atlas_order']
    sps = {s['id']: s for s in D['sprites']}
    for s in D['sprites']:
        for d in ('down', 'up', 'left'):
            assert len(s[d]) == T and all(len(r) == T for r in s[d]), (s['id'], d)
            assert set(''.join(s[d])) <= set(PAL), (s['id'], d)
    FR = {i: frames(sps[i]) for i in order}

    atlas = Image.new('RGBA', (T * 4, T * ROWS * len(order)), (0, 0, 0, 0))
    for n, i in enumerate(order):
        sheet = Image.new('RGBA', (T * 4, T * ROWS), (0, 0, 0, 0))
        for row in range(ROWS):
            for col in range(4):
                paint(sheet, FR[i][row][col], col * T, row * T)
        sheet.save(os.path.join(HERE, '%s-sheet-16.png' % i))
        atlas.alpha_composite(sheet, (0, n * T * ROWS))
    atlas.save(os.path.join(HERE, 'blackwind-atlas-16.png'))

    # 미리보기: 요괴마다 한 줄, 방향마다 걷기 0·1·3 · 숨 내쉼 · 깜빡임(걷기 2는 0과 같아 뺀다), 4배
    SHOW = (0, 1, 3, 4, 5)
    Z = 4; cw = T * Z + 4; gap = 16
    prev = Image.new('RGBA', (8 + 4 * (len(SHOW) * cw + gap), 8 + len(order) * (T * Z + 8)), (8, 10, 11, 255))
    pd = ImageDraw.Draw(prev)
    for n, i in enumerate(order):
        for col in range(4):
            for k, row in enumerate(SHOW):
                x = 8 + col * (len(SHOW) * cw + gap) + k * cw; y = 8 + n * (T * Z + 8)
                pd.rectangle([x, y, x + T * Z - 1, y + T * Z - 1], fill=(16, 27, 27, 255))
                paint(prev, FR[i][row][col], x, y, Z)
    prev.save(os.path.join(HERE, 'preview.png'))


    def gif(name, seq, lift=False):
        """seq = [(행, 밀리초)], 4배, 둘레에 0번 윤곽(게임처럼). lift면 걷기 1·3에서 그림 전체를 1도트 띄운다(게임에서 칸을 뛸 때처럼)"""
        Z = 4; cw = T * Z + 12
        ims = []
        for row, ms in seq:
            im = Image.new('RGB', (8 + 4 * cw, 8 + len(order) * (T * Z + 12)), (16, 27, 27))
            up = Z if lift and row in (1, 3) else 0
            for n, i in enumerate(order):
                for col in range(4):
                    paint(im, FR[i][row][col], 8 + col * cw, 8 + n * (T * Z + 12) - up, Z, outline=PAL['k'])
            ims.append(im)
        ims[0].save(os.path.join(HERE, name), save_all=True, append_images=ims[1:],
                    duration=[ms for _, ms in seq], loop=0, disposal=1)


    # 게임 걸음: 한 칸 뛰는 0.12초는 걷기 1(다음 칸은 3), 내려앉아 디디는 0.05초는 서 있기
    gif('walk.gif', [(1, 120), (0, 50), (3, 120), (0, 50)], lift=True)
    gif('walk-slow.gif', [(0, 400), (1, 400), (2, 400), (3, 400)])
    gif('idle.gif', [(0, 600), (4, 600), (0, 600), (4, 600), (0, 480), (5, 120)])
    print('rendered %d yokai: sheets, atlas, preview, walk.gif, walk-slow.gif, idle.gif' % len(order))


if __name__ == '__main__':
    main()
