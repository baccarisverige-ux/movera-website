"""Render a light Paris map (IGN BD TOPO, Licence Ouverte 2.0) at 896x1148,
plan a real car route on the road graph, and compose the phone mockup."""
import json, math, sys
import networkx as nx
from PIL import Image, ImageDraw, ImageFont, ImageFilter

D = '/tmp/claude-0/s/804925229539/scratchpad/ign/'
REPO = '/home/user/movera-website/'
OUT = sys.argv[1]
W, H = 896, 1148
SS = 3  # supersampling

def load(*names):
    feats = []
    for n in names:
        feats += json.load(open(D + n + '.json'))['features']
    return feats

roads = load('troncon_de_route', 'troncon2')
water = load('surface_hydrographique')
veg = load('zone_de_vegetation')
zai = load('zai')
bats = load(*['bat%d' % i for i in range(5)])

# --- road graph, car roads only, one-way respected
CAR = {'Route à 1 chaussée', 'Route à 2 chaussées', 'Rond-point'}
G = nx.DiGraph()
LAT0 = 48.857
KX = 111320 * math.cos(math.radians(LAT0))
KY = 110950

def m(lon, lat):
    return (lon * KX, -lat * KY)

for f in roads:
    p = f['properties']
    if p['nature'] not in CAR or p['fictif'] or p.get('reserve_aux_bus') == 'Réservé aux bus':
        continue
    if p.get('acces_vehicule_leger') not in (None, 'Libre', 'A péage'):
        continue
    if str(p.get('position_par_rapport_au_sol')).startswith('-'):
        continue  # skip tunnels (voie Georges-Pompidou etc.)
    c = [tuple(round(v, 7) for v in pt[:2]) for pt in f['geometry']['coordinates']]
    s = p['sens_de_circulation']
    for a, b in zip(c, c[1:]):
        ma, mb = m(*a), m(*b)
        L = math.dist(ma, mb)
        if s in ('Double sens', 'Sans objet', None):
            G.add_edge(a, b, w=L); G.add_edge(b, a, w=L)
        elif s == 'Sens direct':
            G.add_edge(a, b, w=L)
        elif s == 'Sens inverse':
            G.add_edge(b, a, w=L)

def nearest(lon, lat):
    t = m(lon, lat)
    return min(G.nodes, key=lambda n: math.dist(m(*n), t))

# Start: Rue de Rennes by Saint-Germain-des-Prés; end: Place du Châtelet.
START = nearest(*map(float, sys.argv[2].split(',')))
END = nearest(*map(float, sys.argv[3].split(',')))
path = nx.shortest_path(G, START, END, weight='w')
print([ (f['properties'].get('nom_voie_ban_gauche')) for f in []])
print('route nodes', len(path), 'length m',
      round(sum(G[a][b]['w'] for a, b in zip(path, path[1:]))))

# --- fit: start of route at (184,951), end at (663,657) as today (approx,
# uniform scale, no rotation: north stays up).
ps, pe = m(*START), m(*END)
tx0, ty0, tx1, ty1 = 184, 951, 663, 657
sc = math.dist((tx0, ty0), (tx1, ty1)) / math.dist(ps, pe)
cx, cy = (ps[0] + pe[0]) / 2, (ps[1] + pe[1]) / 2
ox, oy = (tx0 + tx1) / 2, (ty0 + ty1) / 2
PADX = int(__import__('os').environ.get('PADX', '0')); PADY = int(__import__('os').environ.get('PADY', '0'))
W, H = W + 2 * PADX, H + 2 * PADY
ox, oy = ox + PADX, oy + PADY
print('px per m', round(sc, 3), 'map width m', round(W / sc))

def px(lon, lat, k=1):
    x, y = m(lon, lat)
    return ((ox + (x - cx) * sc) * k, (oy + (y - cy) * sc) * k)

# --- palette: the apps' style (lib/shared/styles/reference_map_style.dart),
# streets kept light grey as the owner asked.
BG = '#FAFCFA'
BUILD = '#ECEFF1'
WATER = '#ADE2FC'
PARK = '#C8F0CC'
ROAD = '#DCE0E3'
ROAD_MAJOR = '#D0D5D9'
PATH = '#E6E9EB'

img = Image.new('RGB', (W * SS, H * SS), BG)
d = ImageDraw.Draw(img)

def polys(geom):
    t = geom['type']
    if t == 'Polygon':
        return [geom['coordinates']]
    if t == 'MultiPolygon':
        return geom['coordinates']
    return []

def fill(feats, color, outline=None):
    for f in feats:
        for poly in polys(f['geometry']):
            ring = [px(*pt[:2], SS) for pt in poly[0]]
            if len(ring) > 2:
                d.polygon(ring, fill=color, outline=outline)
            for hole in poly[1:]:
                h = [px(*pt[:2], SS) for pt in hole]
                if len(h) > 2:
                    d.polygon(h, fill=BG)

parks = [f for f in zai if f['geometry']['type'] != 'Point' and
         (f['properties'].get('toponyme') or '').startswith(('Jardin', 'Square', 'Parc'))]
fill(parks, PARK)
fill([f for f in veg if f['properties']['nature'] != 'Haie'], PARK)
fill(water, WATER)
fill(bats, BUILD)

WIDTH = {'1': 16, '2': 14, '3': 11, '4': 8, '5': 5.5, '6': 4}
for imp in ['6', '5', '4', '3', '2', '1']:
    for f in roads:
        p = f['properties']
        if p['importance'] != imp or str(p.get('position_par_rapport_au_sol')).startswith('-'):
            continue
        g = f['geometry']['coordinates']
        pts = [px(*pt[:2], SS) for pt in g]
        if p['nature'] in ('Sentier', 'Escalier'):
            d.line(pts, fill=PATH, width=int(2.5 * SS))
            continue
        w = WIDTH.get(imp, 4)
        d.line(pts, fill=ROAD_MAJOR if imp in '123' else ROAD, width=int(w * SS), joint='curve')
        r = w * SS / 2
        for x, y in (pts[0], pts[-1]):
            d.ellipse((x - r, y - r, x + r, y + r), fill=ROAD_MAJOR if imp in '123' else ROAD)

K = int(__import__('os').environ.get('MAPK', '1'))
img = img.resize((W * K, H * K), Image.LANCZOS)

# --- labels (the app shows a few: water, parks, areas)
d = ImageDraw.Draw(img)
FONT = REPO + 'assets/google_fonts/Roboto-Medium.ttf'
def label(text, lon, lat, size, color, angle=0, stroke='#FAFCFA'):
    f = ImageFont.truetype(FONT, size * K)
    l, t, r, b = d.textbbox((0, 0), text, font=f, stroke_width=3 * K)
    tile = Image.new('RGBA', (r - l + 8, b - t + 8), (0, 0, 0, 0))
    ImageDraw.Draw(tile).text((4 - l, 4 - t), text, font=f, fill=color,
                              stroke_width=3 * K, stroke_fill=stroke)
    tile = tile.rotate(angle, expand=True, resample=Image.BICUBIC)
    x, y = px(lon, lat, K)
    img.paste(tile, (int(x - tile.width / 2), int(y - tile.height / 2)), tile)

label('Seine', 2.3290, 48.8589, 22, '#2C5EA2', angle=-14, stroke='#ADE2FC')
label('Jardin du Luxembourg', 2.3372, 48.8467, 18, '#3D8549')
label('Louvre', 2.3376, 48.8607, 20, '#3F4A51')
label('Île de la Cité', 2.3505, 48.8541, 17, '#6F8B9D')
if not __import__('os').environ.get('NOENDS'): label('Saint-Germain-des-Prés', 2.3330, 48.8540, 17, '#6F8B9D')
if not __import__('os').environ.get('NOENDS'): label('Châtelet', 2.3478, 48.8601, 17, '#6F8B9D')
img.save(OUT + ('/paris_light_map.png' if K == 1 else '/paris_light_map@%dx.png' % K))

# --- route in picture pixels (as _route in landing_hero.dart)
route = [px(*n) for n in path]
# simplify very close points
simp = [route[0]]
for p in route[1:]:
    if math.dist(p, simp[-1]) >= 3:
        simp.append(p)
if simp[-1] != route[-1]:
    simp.append(route[-1])
svg = 'M' + ' L'.join('%d,%d' % (round(x), round(y)) for x, y in simp)
open(OUT + '/paris_route.txt', 'w').write(svg + '\n')

# --- mockup: phone width 390, hero 640 tall, drawn at 2x
S = 2
mock = Image.new('RGB', (390 * S, 640 * S), '#F3F6F9')
mapk = 500 / H  # FittedBox into 390x500
big = img.resize((round(W * mapk * S), round(H * mapk * S)), Image.LANCZOS).convert('RGBA')

# route + car on the map, at map scale
ov = Image.new('RGBA', big.size, (0, 0, 0, 0))
od = ImageDraw.Draw(ov)
k = mapk * S
rp = [(x * k, y * k) for x, y in simp]
od.line(rp, fill='#3573D5', width=round(7 * k), joint='curve')
for x, y in (rp[0], rp[-1]):
    r = 3.5 * k
    od.ellipse((x - r, y - r, x + r, y + r), fill='#3573D5')
# car at 72 % of the route
lens = [math.dist(a, b) for a, b in zip(rp, rp[1:])]
target = sum(lens) * .72
acc = 0
for (a, b), L in zip(zip(rp, rp[1:]), lens):
    if acc + L >= target:
        t = (target - acc) / L
        cxp, cyp = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
        ang = math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))
        break
    acc += L
glow = Image.new('RGBA', big.size, (0, 0, 0, 0))
gr = 33 * k
ImageDraw.Draw(glow).ellipse((cxp - gr, cyp - gr, cxp + gr, cyp + gr), fill=(34, 197, 94, 110))
glow = glow.filter(ImageFilter.GaussianBlur(14 * k))
big = Image.alpha_composite(big, glow)
big = Image.alpha_composite(big, ov)
car = Image.open(REPO + 'assets/website/car_ai.png').convert('RGBA')
car = car.resize((round(30 * k), round(65 * k)), Image.LANCZOS)
# car picture points up; heading ang (0 = east) -> rotate
car = car.rotate(-(ang + 90), expand=True, resample=Image.BICUBIC)
big.alpha_composite(car, (round(cxp - car.width / 2), round(cyp - car.height / 2)))

mock.paste(big, (0, 90 * S), big)
# top white gradient (white, white @60 %, clear), 360 tall
gl = Image.new('L', (1, 360 * S))
for y in range(360 * S):
    t = y / (360 * S)
    gl.putpixel((0, y), 255 if t <= .6 else round(255 * (1 - (t - .6) / .4)))
mock.paste(Image.new('RGB', (390 * S, 360 * S), 'white'), (0, 0), gl.resize((390 * S, 360 * S)))

md = ImageDraw.Draw(mock)
serif = ImageFont.truetype(REPO + 'preview-build/assets/assets/fonts/caladea/Caladea-Regular.ttf', 52 * S)
INTER = REPO + 'preview-build/assets/assets/fonts/inter/'
md.text((24 * S, 30 * S), 'Din resa.', font=serif, fill='#0B1220')
md.text((24 * S, (30 + 53.5) * S), 'Nu eller senare.', font=serif, fill='#0B1220')
sub = ImageFont.truetype(INTER + 'Inter-Bold.ttf', round(15.5 * S))
md.text((24 * S, 157 * S), 'Åk direkt eller boka i förväg. Du ser', font=sub, fill='#4B5565')
md.text((24 * S, 180 * S), 'priset innan du bokar.', font=sub, fill='#4B5565')

def shadow_box(box, radius, blur, alpha, dy):
    sh = Image.new('RGBA', mock.size, (0, 0, 0, 0))
    x0, y0, x1, y1 = box
    ImageDraw.Draw(sh).rounded_rectangle((x0, y0 + dy, x1, y1 + dy), radius, fill=(11, 18, 32, alpha))
    sh = sh.filter(ImageFilter.GaussianBlur(blur))
    mock.paste(sh, (0, 0), sh)

# chip "Hämtning 07:30" at left 14, top 450
chipf = ImageFont.truetype(INTER + 'Inter-SemiBold.ttf', 11 * S)
tw = md.textlength('Hämtning 07:30', font=chipf)
cw, ch = 10 * S + 6 * S + 6 * S + tw + 10 * S, 24 * S
box = (14 * S, 450 * S, 14 * S + cw, 450 * S + ch)
shadow_box(box, ch / 2, 5 * S, 40, 3 * S)
md = ImageDraw.Draw(mock)
md.rounded_rectangle(box, ch / 2, fill='white')
md.ellipse((24 * S, 459 * S, 30 * S, 465 * S), fill='#3573D5')
md.text((36 * S, 455.5 * S), 'Hämtning 07:30', font=chipf, fill='#0B1220')

# address box (owner 2026-12-31: replaces "Boka på webben"), the rider
# app's route picker box: white, 1.6 px #DDE1E8 frame, radius 18, two 48 px
# rows, green pickup dot with halo, ink drop-off dot, grey joining line,
# divider. Words: the website's own booking block (landing_sections.dart).
ROW = 48
BX0, BX1 = 22 * S, (390 - 22) * S
BY1 = (640 - 26) * S
BY0 = BY1 - (2 * ROW + 1 + 3.2) * S
box = (BX0, BY0, BX1, BY1)
shadow_box(box, 18 * S, 15 * S, 30, 10 * S)
md = ImageDraw.Draw(mock)
md.rounded_rectangle(box, 18 * S, fill='white', outline='#DDE1E8', width=round(1.6 * S))
top = BY0 + 1.6 * S
c1 = top + ROW / 2 * S
c2 = top + (ROW + 1 + ROW / 2) * S
dx = BX0 + 17 * S
md.line((dx, c1, dx, c2), fill='#8A9298', width=round(1.6 * S))
md.ellipse((dx - 9 * S, c1 - 9 * S, dx + 9 * S, c1 + 9 * S), fill='#DCEFE6')
md.ellipse((dx - 5.5 * S, c1 - 5.5 * S, dx + 5.5 * S, c1 + 5.5 * S), fill='#079A60')
md.ellipse((dx - 5.5 * S, c2 - 5.5 * S, dx + 5.5 * S, c2 + 5.5 * S), fill='#15161A')
md.line((BX0 + 38 * S, top + ROW * S, BX1 - 12 * S, top + ROW * S), fill='#E8EBEE', width=S)
rf = ImageFont.truetype(INTER + 'Inter-Medium.ttf', round(16.5 * S))
hf = ImageFont.truetype(INTER + 'Inter-Regular.ttf', round(16.5 * S))
tx = BX0 + 38 * S
md.text((tx, c1), 'Nuvarande plats', font=rf, fill='#15161A', anchor='lm')
md.text((tx, c2), 'Vart vill du åka?', font=hf, fill='#6E767C', anchor='lm')

# attribution (Licence Ouverte asks for the source)
af = ImageFont.truetype(INTER + 'Inter-Regular.ttf', 8 * S)
at = 'Karta © IGN BD TOPO'
md.text(((390 - 6) * S - md.textlength(at, font=af), BY0 - 14 * S), at, font=af, fill='#8F9395')
mock.save(OUT + '/' + (sys.argv[4] if len(sys.argv) > 4 else 'website-real-map-paris.png'))
print('ok')
