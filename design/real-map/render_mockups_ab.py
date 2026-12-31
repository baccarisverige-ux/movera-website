"""Premium hero mockups A and B on the real Paris map (design only)."""
import math, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter

SP = '/tmp/claude-0/s/804925229539/scratchpad/'
REPO = '/home/user/movera-website/'
OUT = sys.argv[1]
MAP2 = Image.open(SP + 'out2/paris_light_map@2x.png').convert('RGBA')  # 1792x2296
INTER = REPO + 'preview-build/assets/assets/fonts/inter/'
SERIF = REPO + 'preview-build/assets/assets/fonts/caladea/Caladea-Regular.ttf'
S = 2      # screenshot scale
SS = 3     # supersampling for vector overlays
BLUE = (53, 115, 213)
INK = '#15161A'
PICK = '#079A60'

def font(name, size):
    return ImageFont.truetype(INTER + name if not name.endswith('Caladea') else SERIF, round(size * S))

def serif(size):
    return ImageFont.truetype(SERIF, round(size * S))

# route in map picture pixels (896x1148)
pts = []
for part in open(SP + 'out2/paris_route.txt').read().split():
    x, y = part[1:].split(',')
    pts.append((float(x), float(y)))

def rounded(points, r=14, steps=8):
    """Round every corner with a quadratic curve of radius ~r (stays on the street)."""
    out = [points[0]]
    for a, b, c in zip(points, points[1:], points[2:]):
        ab, bc = math.dist(a, b), math.dist(b, c)
        k1, k2 = min(r, ab / 2), min(r, bc / 2)
        p1 = (b[0] + (a[0] - b[0]) * k1 / ab, b[1] + (a[1] - b[1]) * k1 / ab)
        p2 = (b[0] + (c[0] - b[0]) * k2 / bc, b[1] + (c[1] - b[1]) * k2 / bc)
        for i in range(steps + 1):
            t = i / steps
            out.append(((1 - t) ** 2 * p1[0] + 2 * (1 - t) * t * b[0] + t * t * p2[0],
                        (1 - t) ** 2 * p1[1] + 2 * (1 - t) * t * b[1] + t * t * p2[1]))
    out.append(points[-1])
    return out

smooth = rounded(pts)

def along(poly, f):
    lens = [math.dist(a, b) for a, b in zip(poly, poly[1:])]
    target, acc = sum(lens) * f, 0
    for (a, b), L in zip(zip(poly, poly[1:]), lens):
        if L and acc + L >= target:
            t = (target - acc) / L
            return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t), math.atan2(b[1] - a[1], b[0] - a[0])
        acc += L
    return poly[-1], 0

def shadow(img, box, radius, blur, alpha, dy, ellipse=False):
    sh = Image.new('RGBA', img.size, (0, 0, 0, 0))
    x0, y0, x1, y1 = box
    dr = ImageDraw.Draw(sh)
    if ellipse:
        dr.ellipse((x0, y0 + dy, x1, y1 + dy), fill=(11, 18, 32, alpha))
    else:
        dr.rounded_rectangle((x0, y0 + dy, x1, y1 + dy), radius, fill=(11, 18, 32, alpha))
    img.alpha_composite(sh.filter(ImageFilter.GaussianBlur(blur)))

def hero(height, z, center, top_fade=None):
    """Map view: z screen px per map px, the route box centre at `center`."""
    xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
    mcx, mcy = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
    # map px at screen (0,0)
    ox = mcx - center[0] / z
    oy = mcy - center[1] / z
    w, h = 390 / z, height / z
    MW, MH = MAP2.size[0] / 2, MAP2.size[1] / 2
    ox = max(0, min(ox, MW - w)); oy = max(0, min(oy, MH - h))
    print('crop', round(ox), round(oy), round(w), round(h), MW, MH)
    crop = MAP2.crop((round(ox * 2), round(oy * 2), round((ox + w) * 2), round((oy + h) * 2)))
    img = crop.resize((390 * S, height * S), Image.LANCZOS)
    tos = lambda p: ((p[0] - ox) * z * S, (p[1] - oy) * z * S)
    return img, tos

def draw_route(img, tos, z, car_f=.62, drop='square'):
    W, H = img.size
    big = []
    for x, y in map(tos, smooth):
        if not big or math.dist(big[-1], (x * SS, y * SS)) > 4 * SS:
            big.append((x * SS, y * SS))
    big[-1] = tuple(v * SS for v in tos(smooth[-1]))
    lw = 6.5 * S * SS
    # soft blue glow
    glow = Image.new('RGBA', (W * SS, H * SS), (0, 0, 0, 0))
    ImageDraw.Draw(glow).line(big, fill=BLUE + (90,), width=round(lw * 2.6), joint='curve')
    glow = glow.resize((W, H), Image.LANCZOS).filter(ImageFilter.GaussianBlur(6 * S))
    img.alpha_composite(glow)
    lay = Image.new('RGBA', (W * SS, H * SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for width, col in ((lw + 4 * S * SS, (255, 255, 255, 255)), (lw, BLUE + (255,))):
        d.line(big, fill=col, width=round(width), joint='curve')
        for x, y in (big[0], big[-1]):
            r = width / 2
            d.ellipse((x - r, y - r, x + r, y + r), fill=col)
    img.alpha_composite(lay.resize((W, H), Image.LANCZOS))
    # markers
    p0, p1 = tos(smooth[0]), tos(smooth[-1])
    for (x, y), inner, square in ((p0, PICK, False), (p1, INK, True))[:1 if drop == 'pin' else 2]:
        R = 11 * S
        shadow(img, (x - R, y - R, x + R, y + R), R, 3 * S, 70, 2 * S, ellipse=True)
        m = Image.new('RGBA', (W * SS, H * SS), (0, 0, 0, 0))
        md = ImageDraw.Draw(m)
        X, Y, RR = x * SS, y * SS, R * SS
        md.ellipse((X - RR, Y - RR, X + RR, Y + RR), fill='white')
        r = 6 * S * SS
        if square:
            md.rounded_rectangle((X - r, Y - r, X + r, Y + r), 2 * S * SS, fill=inner)
        else:
            md.ellipse((X - r, Y - r, X + r, Y + r), fill=inner)
        img.alpha_composite(m.resize((W, H), Image.LANCZOS))
    if drop == 'pin':
        map_pin(img, p1[0] / S, p1[1] / S)
    # car with the green glow
    (cx, cy), ang = along(smooth, car_f)
    cx, cy = tos((cx, cy))
    g = Image.new('RGBA', img.size, (0, 0, 0, 0))
    gr = 30 * z * S
    ImageDraw.Draw(g).ellipse((cx - gr, cy - gr, cx + gr, cy + gr), fill=(34, 197, 94, 120))
    img.alpha_composite(g.filter(ImageFilter.GaussianBlur(12 * z * S)))
    car = Image.open(REPO + 'assets/website/car_ai.png').convert('RGBA')
    car = car.resize((round(30 * z * S), round(65 * z * S)), Image.LANCZOS)
    car = car.rotate(-(math.degrees(ang) + 90), expand=True, resample=Image.BICUBIC)
    img.alpha_composite(car, (round(cx - car.width / 2), round(cy - car.height / 2)))
    return p0, p1

def map_pin(img, x, y, r=10):
    """Map drop-off pin, tip at (x, y) in screen px: dark head, white ring and hole."""
    k = S * SS
    shadow(img, ((x - r) * S, (y - 2.4 * r) * S, (x + r) * S, (y - .4 * r) * S), r * S, 3 * S, 60, 2 * S, ellipse=True)
    lay = Image.new('RGBA', (img.size[0] * SS, img.size[1] * SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    cx, cy = x * k, (y - 1.45 * r) * k
    for rr, col in ((r + 2.5, 'white'), (r, INK)):
        R = rr * k
        d.ellipse((cx - R, cy - R, cx + R, cy + R), fill=col)
        d.polygon([(cx - R * .8, cy + R * .6), (cx + R * .8, cy + R * .6), (cx, y * k + (rr - r) * k * .9)], fill=col)
    h = r * .38 * k
    d.ellipse((cx - h, cy - h, cx + h, cy + h), fill='white')
    img.alpha_composite(lay.resize(img.size, Image.LANCZOS))

def chip(img, x, y, text, anchor='left'):
    d = ImageDraw.Draw(img)
    f = font('Inter-SemiBold.ttf', 11.5)
    tw = d.textlength(text, font=f)
    w, h = 10 * S + 6 * S + 6 * S + tw + 11 * S, 26 * S
    if anchor == 'center':
        x -= w / 2
    box = (x, y, x + w, y + h)
    shadow(img, box, h / 2, 6 * S, 45, 3 * S)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(box, h / 2, fill='white')
    d.ellipse((x + 10 * S, y + 10 * S, x + 16 * S, y + 16 * S), fill=PICK)
    d.text((x + 22 * S, y + h / 2), text, font=f, fill=INK, anchor='lm')

def fade(img, h_full, h_end, color=(255, 255, 255)):
    W = img.size[0]
    m = Image.new('L', (1, h_end * S))
    for y in range(h_end * S):
        t = y / S
        m.putpixel((0, y), 255 if t <= h_full else round(255 * (1 - (t - h_full) / (h_end - h_full)) ** 1.6))
    img.paste(Image.new('RGBA', (W, h_end * S), color + (255,)), (0, 0), m.resize((W, h_end * S)))

def address_card(img, x0, y0, x1, go=False, radius=22):
    ROW = 60
    y1 = y0 + 2 * ROW + 1 + 12
    box = (x0 * S, y0 * S, x1 * S, y1 * S)
    shadow(img, box, radius * S, 18 * S, 46, 12 * S)
    shadow(img, box, radius * S, 3 * S, 18, 1 * S)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(box, radius * S, fill='white')
    top = y0 + 6
    dx = x0 + 22
    c1, c2 = top + ROW / 2, top + ROW + 1 + ROW / 2
    # joining line
    d.line((dx * S, (c1 + 8) * S, dx * S, (c2 - 8) * S), fill='#C3C9CF', width=round(1.6 * S))
    lay = Image.new('RGBA', (img.size[0] * SS, img.size[1] * SS), (0, 0, 0, 0))
    ld = ImageDraw.Draw(lay)
    k = S * SS
    ld.ellipse(((dx - 8) * k, (c1 - 8) * k, (dx + 8) * k, (c1 + 8) * k), fill='#DCEFE6')
    ld.ellipse(((dx - 5) * k, (c1 - 5) * k, (dx + 5) * k, (c1 + 5) * k), fill=PICK)
    ld.rounded_rectangle(((dx - 5) * k, (c2 - 5) * k, (dx + 5) * k, (c2 + 5) * k), 1.6 * k, fill=INK)
    img.alpha_composite(lay.resize(img.size, Image.LANCZOS))
    d = ImageDraw.Draw(img)
    tx = (x0 + 44) * S
    d.line((tx, (top + ROW) * S, (x1 - 16) * S, (top + ROW) * S), fill='#ECEEF1', width=S)
    small = font('Inter-Medium.ttf', 12)
    main = font('Inter-SemiBold.ttf', 16.5)
    for c, lab, val in ((c1, 'Upphämtning', 'Saint-Germain-des-Prés'), (c2, 'Destination', 'Châtelet')):
        d.text((tx, (c - 2) * S), lab, font=small, fill='#6E767C', anchor='ls')
        d.text((tx, (c + 2) * S), val, font=main, fill=INK, anchor='lt')
    if go:
        gx, gy = (x1 - 16 - 21) * S, c2 * S
        r = 21 * S
        d.ellipse((gx - r, gy - r, gx + r, gy + r), fill='#15803D')
        d.line((gx - 6 * S, gy, gx + 6 * S, gy), fill='white', width=2 * S)
        d.line((gx + 1 * S, gy - 5 * S, gx + 6 * S, gy, gx + 1 * S, gy + 5 * S), fill='white', width=2 * S, joint='curve')
    return y1

def attribution(img, y, right=10):
    d = ImageDraw.Draw(img)
    f = font('Inter-Regular.ttf', 7)
    t = '© IGN BD TOPO'
    d.text(((390 - right) * S - d.textlength(t, font=f), y * S), t, font=f, fill='#9AA0A6')

# ---------------- A: map fills the block, smaller title on a soft fade
HA = 640
img, tos = hero(HA, .58, (195, 368))
p0, p1 = draw_route(img, tos, .58)
fade(img, 150, 250)
d = ImageDraw.Draw(img)
d.text((22 * S, 26 * S), 'Din resa.', font=serif(40), fill='#0B1220')
d.text((22 * S, 67 * S), 'Nu eller senare.', font=serif(40), fill='#0B1220')
sub = font('Inter-Bold.ttf', 14.5)
d.text((22 * S, 124 * S), 'Åk direkt eller boka i förväg. Du ser', font=sub, fill='#4B5565')
d.text((22 * S, 145 * S), 'priset innan du bokar.', font=sub, fill='#4B5565')
chip(img, p0[0] + 4 * S, p0[1] - 42 * S, 'Hämtning 07:30')
y1 = address_card(img, 16, HA - 20 - 133, 390 - 16)
attribution(img, HA - 20 - 133 - 14)
img.convert('RGB').save(OUT + '/website-real-map-paris-A.png')

# ---------------- B: full-bleed map, title on a floating glass card
HB = 720
img, tos = hero(HB, .66, (195, 432))
p0, p1 = draw_route(img, tos, .66)
# glass title card
box = (14 * S, 14 * S, (390 - 14) * S, 156 * S)
blur = img.crop(box).filter(ImageFilter.GaussianBlur(10 * S))
shadow(img, box, 22 * S, 16 * S, 34, 8 * S)
mask = Image.new('L', blur.size, 0)
ImageDraw.Draw(mask).rounded_rectangle((0, 0, blur.size[0] - 1, blur.size[1] - 1), 22 * S, fill=255)
white = Image.new('RGBA', blur.size, (255, 255, 255, 218))
blur.alpha_composite(white)
img.paste(blur, box[:2], mask)
d = ImageDraw.Draw(img)
d.text((32 * S, 30 * S), 'Din resa.', font=serif(34), fill='#0B1220')
d.text((32 * S, 65 * S), 'Nu eller senare.', font=serif(34), fill='#0B1220')
sub = font('Inter-Bold.ttf', 13.5)
d.text((32 * S, 111 * S), 'Åk direkt eller boka i förväg.', font=sub, fill='#4B5565')
d.text((32 * S, 130 * S), 'Du ser priset innan du bokar.', font=sub, fill='#4B5565')
chip(img, p0[0] + 4 * S, p0[1] - 42 * S, 'Hämtning 07:30')
address_card(img, 14, HB - 18 - 133, 390 - 14, go=True)
attribution(img, HB - 18 - 133 - 14)
img.convert('RGB').save(OUT + '/website-real-map-paris-B.png')
print('ok')

# ---------------- A1 / A2: variant A with a classic, simple address box
def pin(img, x, y, size, color=INK):
    """Small map pin: round head with a point, a white hole (screen px at S)."""
    k = SS
    lay = Image.new('RGBA', (img.size[0] * k, img.size[1] * k), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    r = size * .42 * S * k
    cx, cy = x * S * k, (y - size * .14) * S * k
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=color)
    d.polygon([(cx - r * .86, cy + r * .5), (cx + r * .86, cy + r * .5), (cx, cy + r * 2.05)], fill=color)
    h = r * .4
    d.ellipse((cx - h, cy - h, cx + h, cy + h), fill='white')
    img.alpha_composite(lay.resize(img.size, Image.LANCZOS))

def dot(img, x, y):
    k = SS
    lay = Image.new('RGBA', (img.size[0] * k, img.size[1] * k), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    X, Y = x * S * k, y * S * k
    r = 5 * S * k
    d.ellipse((X - r, Y - r, X + r, Y + r), fill=PICK)
    img.alpha_composite(lay.resize(img.size, Image.LANCZOS))

def rrect(img, box, radius, fill='white', outline='#D5DAE0', width=1):
    k = SS
    lay = Image.new('RGBA', (img.size[0] * k, img.size[1] * k), (0, 0, 0, 0))
    x0, y0, x1, y1 = box
    ImageDraw.Draw(lay).rounded_rectangle((x0 * S * k, y0 * S * k, x1 * S * k, y1 * S * k), radius * S * k,
                                          fill=fill, outline=outline, width=round(width * S * k))
    img.alpha_composite(lay.resize(img.size, Image.LANCZOS))

FIELD = font('Inter-Medium.ttf', 15.5)

def fields_two(img, x0, x1, y1):
    """A1: two plain fields stacked, 8 px apart."""
    H, GAP = 48, 8
    ya = y1 - 2 * H - GAP
    for i, (text, icon) in enumerate((('Saint-Germain-des-Prés', 'dot'), ('Châtelet', 'pin'))):
        top = ya + i * (H + GAP)
        rrect(img, (x0, top, x1, top + H), 10)
        cy = top + H / 2
        dot(img, x0 + 20, cy) if icon == 'dot' else pin(img, x0 + 20, cy, 17)
        ImageDraw.Draw(img).text(((x0 + 40) * S, cy * S), text, font=FIELD, fill=INK, anchor='lm')
    return ya

def fields_one(img, x0, x1, y1):
    """A2: one bordered box, two lines, a thin divider."""
    H = 48
    ya = y1 - 2 * H - 1
    rrect(img, (x0, ya, x1, y1), 12)
    d = ImageDraw.Draw(img)
    d.line(((x0 + 40) * S, (ya + H) * S, (x1 - 14) * S, (ya + H) * S), fill='#E6E9ED', width=S)
    for i, (text, icon) in enumerate((('Saint-Germain-des-Prés', 'dot'), ('Châtelet', 'pin'))):
        cy = ya + i * (H + 1) + H / 2
        dot(img, x0 + 20, cy) if icon == 'dot' else pin(img, x0 + 20, cy, 17)
        ImageDraw.Draw(img).text(((x0 + 40) * S, cy * S), text, font=FIELD, fill=INK, anchor='lm')
    return ya

def variant_a(boxfn, name):
    img, tos = hero(HA, .58, (195, 360))
    p0, p1 = draw_route(img, tos, .58)
    fade(img, 150, 250)
    # quiet white floor under the fields so they sit on the page, not on busy streets
    fl = Image.new('L', (1, 150 * S))
    for y in range(150 * S):
        fl.putpixel((0, y), round(235 * min(1, y / (70 * S)) ** 1.4))
    img.paste(Image.new('RGBA', (390 * S, 150 * S), (255, 255, 255, 255)), (0, (HA - 150) * S), fl.resize((390 * S, 150 * S)))
    d = ImageDraw.Draw(img)
    d.text((22 * S, 26 * S), 'Din resa.', font=serif(40), fill='#0B1220')
    d.text((22 * S, 67 * S), 'Nu eller senare.', font=serif(40), fill='#0B1220')
    sub = font('Inter-Bold.ttf', 14.5)
    d.text((22 * S, 124 * S), 'Åk direkt eller boka i förväg. Du ser', font=sub, fill='#4B5565')
    d.text((22 * S, 145 * S), 'priset innan du bokar.', font=sub, fill='#4B5565')
    chip(img, p0[0] + 4 * S, p0[1] - 42 * S, 'Hämtning 07:30')
    top = boxfn(img, 18, 390 - 18, HA - 22)
    attribution(img, top - 13)
    img.convert('RGB').save(OUT + '/' + name)
    return img

a1 = variant_a(fields_two, 'website-real-map-paris-A1.png')
a2 = variant_a(fields_one, 'website-real-map-paris-A2.png')
both = Image.new('RGB', (a1.width * 2 + 40 * S, a1.height + 40 * S), '#E9ECEF')
both.paste(a1.convert('RGB'), (0, 40 * S)); both.paste(a2.convert('RGB'), (a1.width + 40 * S, 40 * S))
bd = ImageDraw.Draw(both)
bf = font('Inter-SemiBold.ttf', 14)
bd.text((a1.width / 2, 20 * S), 'A1  två fält', font=bf, fill=INK, anchor='mm')
bd.text((a1.width * 1.5 + 40 * S, 20 * S), 'A2  en ruta, två rader', font=bf, fill=INK, anchor='mm')
both.save(OUT + '/website-real-map-paris-A1-A2.png')
print('ok2')

# ---------------- A1 polished: three field styles, fields on plain white
def square(img, x, y, s=9, color=INK):
    rrect(img, (x - s / 2, y - s / 2, x + s / 2, y + s / 2), 1.8, fill=color, outline=None, width=0)

def small_dot(img, x, y, r=4.5, color=PICK):
    k = SS
    lay = Image.new('RGBA', (img.size[0] * k, img.size[1] * k), (0, 0, 0, 0))
    R = r * S * k
    ImageDraw.Draw(lay).ellipse((x * S * k - R, y * S * k - R, x * S * k + R, y * S * k + R), fill=color)
    img.alpha_composite(lay.resize(img.size, Image.LANCZOS))

ROWS = (('Saint-Germain-des-Prés', 'Från'), ('Châtelet', 'Till'))

def style1(img, y1):  # grey filled, no border
    H, G, x0, x1 = 52, 8, 18, 372
    ya = y1 - 2 * H - G
    f = font('Inter-SemiBold.ttf', 16)
    for i, (t, _) in enumerate(ROWS):
        top = ya + i * (H + G); cy = top + H / 2
        rrect(img, (x0, top, x1, top + H), 12, fill='#F2F3F5', outline=None, width=0)
        small_dot(img, x0 + 20, cy) if i == 0 else square(img, x0 + 20, cy)
        ImageDraw.Draw(img).text(((x0 + 40) * S, cy * S), t, font=f, fill=INK, anchor='lm')
    return ya, 'square'

def style2(img, y1):  # white, very soft shadow, icons outside with dotted line
    H, G, x0, x1 = 52, 10, 44, 372
    ya = y1 - 2 * H - G
    f = font('Inter-Medium.ttf', 16)
    c = [ya + H / 2, ya + H + G + H / 2]
    d = ImageDraw.Draw(img)
    y = c[0] + 9
    while y < c[1] - 13:
        small_dot(img, 25, y, r=1.1, color='#A7AEB5'); y += 5
    for i, (t, _) in enumerate(ROWS):
        top = ya + i * (H + G)
        box = (x0 * S, top * S, x1 * S, (top + H) * S)
        shadow(img, box, 14 * S, 9 * S, 26, 3 * S)
        shadow(img, box, 14 * S, 1.2 * S, 12, .5 * S)
        rrect(img, (x0, top, x1, top + H), 14, fill='white', outline=None, width=0)
        ImageDraw.Draw(img).text(((x0 + 18) * S, c[i] * S), t, font=f, fill=INK, anchor='lm')
    small_dot(img, 25, c[0], r=5.5)
    pin(img, 25, c[1], 18)
    return ya, 'pin'

def style3(img, y1):  # compact grey, inline labels at right
    H, G, x0, x1 = 44, 6, 18, 372
    ya = y1 - 2 * H - G
    f = font('Inter-Medium.ttf', 15)
    lf = font('Inter-Medium.ttf', 12)
    for i, (t, lab) in enumerate(ROWS):
        top = ya + i * (H + G); cy = top + H / 2
        rrect(img, (x0, top, x1, top + H), 10, fill='#F2F3F5', outline=None, width=0)
        small_dot(img, x0 + 18, cy, r=4) if i == 0 else square(img, x0 + 18, cy, 8)
        d = ImageDraw.Draw(img)
        d.text(((x0 + 36) * S, cy * S), t, font=f, fill=INK, anchor='lm')
        d.text(((x1 - 16) * S, cy * S), lab, font=lf, fill='#8A9298', anchor='rm')
    return ya, 'square'

def variant_p(stylefn):
    # dry run for the field top and the marker kind
    probe = Image.new('RGBA', (390 * S, HA * S))
    ya, drop = stylefn(probe, HA - 24)
    z = .47
    img, tos = hero(HA, z, (195, 345))
    p0, p1 = draw_route(img, tos, z, drop=drop)
    fade(img, 150, 250)
    # clean white under the fields: fade over 56 px above them, then plain white
    top_white = ya - 18
    fl = Image.new('L', (1, (HA - top_white + 56) * S))
    for y in range(fl.size[1]):
        t = y / S
        fl.putpixel((0, y), 255 if t >= 56 else round(255 * (t / 56) ** 1.3))
    img.paste(Image.new('RGBA', (390 * S, fl.size[1]), (255, 255, 255, 255)), (0, (top_white - 56) * S), fl.resize((390 * S, fl.size[1])))
    d = ImageDraw.Draw(img)
    d.text((22 * S, 26 * S), 'Din resa.', font=serif(40), fill='#0B1220')
    d.text((22 * S, 67 * S), 'Nu eller senare.', font=serif(40), fill='#0B1220')
    sub = font('Inter-Bold.ttf', 14.5)
    d.text((22 * S, 124 * S), 'Åk direkt eller boka i förväg. Du ser', font=sub, fill='#4B5565')
    d.text((22 * S, 145 * S), 'priset innan du bokar.', font=sub, fill='#4B5565')
    chip(img, p0[0] + 4 * S, p0[1] - 42 * S, 'Hämtning 07:30')
    stylefn(img, HA - 24)
    attribution(img, top_white - 50)
    return img

imgs = [variant_p(f) for f in (style1, style2, style3)]
names = ['1  Grå fält', '2  Vita fält, mjuk skugga', '3  Kompakt, Från / Till']
G = 32 * S
both = Image.new('RGB', (imgs[0].width * 3 + G * 2, imgs[0].height + 44 * S), '#E9ECEF')
bd = ImageDraw.Draw(both)
for i, (im, n) in enumerate(zip(imgs, names)):
    x = i * (im.width + G)
    both.paste(im.convert('RGB'), (x, 44 * S))
    bd.text((x + im.width / 2, 22 * S), n, font=font('Inter-SemiBold.ttf', 14), fill=INK, anchor='mm')
    im.convert('RGB').save(OUT + '/website-real-map-paris-A1-style%d.png' % (i + 1))
both.save(OUT + '/website-real-map-paris-A1-styles.png')
print('ok3')
