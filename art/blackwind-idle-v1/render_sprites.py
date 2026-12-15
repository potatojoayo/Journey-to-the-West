"""흑풍산 잡요괴 4방향 + idle 그림 뽑기: python3 render_sprites.py (이 폴더에서)
sprites.json → 요괴마다 <id>-sheet-16.png(64×48: 열 아래·위·왼·오른, 행 서 있기·숨 내쉼·깜빡임),
모두 모은 blackwind-idle-atlas-16.png(64×336, atlas_order 순서로 세로), 확대 미리보기 preview.png, 움직이는 idle.gif"""
import json, os
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
D = json.load(open(os.path.join(HERE, 'sprites.json')))
PAL = {k: tuple(int(v[i:i + 2], 16) for i in (0, 2, 4, 6)) for k, v in D['palette'].items()}
T = 16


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


def frames(sp):
    """[행][열] 그림: 열 = 아래·위·왼·오른, 행 = 서 있기·숨 내쉼·깜빡임"""
    cols = {}
    for d in ('down', 'up', 'left'):
        base = sp[d]
        cols[d] = [base, exhale(base, sp['exhale'][d], sp['exhale_clip']), blink(base, sp['blink'].get(d, {}))]
    cols['right'] = [[r[::-1] for r in f] for f in cols['left']]
    return [[cols[d][row] for d in ('down', 'up', 'left', 'right')] for row in range(3)]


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


order = D['atlas_order']
sps = {s['id']: s for s in D['sprites']}
for s in D['sprites']:
    for d in ('down', 'up', 'left'):
        assert len(s[d]) == T and all(len(r) == T for r in s[d]), (s['id'], d)
        assert set(''.join(s[d])) <= set(PAL), (s['id'], d)
atlas = Image.new('RGBA', (T * 4, T * 3 * len(order)), (0, 0, 0, 0))
for n, i in enumerate(order):
    fr = frames(sps[i])
    sheet = Image.new('RGBA', (T * 4, T * 3), (0, 0, 0, 0))
    for row in range(3):
        for col in range(4):
            paint(sheet, fr[row][col], col * T, row * T)
    sheet.save(os.path.join(HERE, '%s-sheet-16.png' % i))
    atlas.alpha_composite(sheet, (0, n * T * 3))
atlas.save(os.path.join(HERE, 'blackwind-idle-atlas-16.png'))

# 미리보기: 요괴마다 한 줄, 열 = 아래·위·왼·오른 × (서 있기·숨 내쉼·깜빡임), 5배
Z = 5; cw = T * Z + 6; gap = 18
prev = Image.new('RGBA', (8 + 4 * (3 * cw + gap), 8 + len(order) * (T * Z + 10)), (8, 10, 11, 255))
pd = ImageDraw.Draw(prev)
for n, i in enumerate(order):
    fr = frames(sps[i])
    for col in range(4):
        for row in range(3):
            x = 8 + col * (3 * cw + gap) + row * cw; y = 8 + n * (T * Z + 10)
            pd.rectangle([x, y, x + T * Z - 1, y + T * Z - 1], fill=(16, 27, 27, 255))
            paint(prev, fr[row][col], x, y, Z)
prev.save(os.path.join(HERE, 'preview.png'))

# 움직이는 idle: 게임과 같은 박자(숨 0.6초씩 오가고, 3초쯤마다 0.12초 깜빡임), 4배, 둘레에 0번 윤곽(게임처럼)
Z = 4; cw = T * Z + 12
seq = [(0, 600), (1, 600), (0, 600), (1, 600), (0, 480), (2, 120)]
frames_gif = []
for row, ms in seq:
    im = Image.new('RGB', (8 + 4 * cw, 8 + len(order) * (T * Z + 12)), (16, 27, 27))
    for n, i in enumerate(order):
        fr = frames(sps[i])
        for col in range(4):
            paint(im, fr[row][col], 8 + col * cw, 8 + n * (T * Z + 12), Z, outline=PAL['k'])
    frames_gif.append(im)
frames_gif[0].save(os.path.join(HERE, 'idle.gif'), save_all=True, append_images=frames_gif[1:],
                   duration=[ms for _, ms in seq], loop=0, disposal=1)
print('rendered %d yokai: sheets, atlas, preview, idle.gif' % len(order))
