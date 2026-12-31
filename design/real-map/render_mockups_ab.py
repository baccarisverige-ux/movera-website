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

def draw_route(img, tos, z, car_f=.62):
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
    for (x, y), inner, square in ((p0, PICK, False), (p1, INK, True)):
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
