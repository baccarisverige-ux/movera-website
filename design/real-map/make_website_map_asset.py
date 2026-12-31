"""Website asset: the approved A / style-3 map view, 390x520 logical at 3x,
and the route in those logical pixels (for _route in landing_hero.dart)."""
import importlib.util, math, sys
spec = importlib.util.spec_from_file_location('m', sys.argv[1]); 
src = open(sys.argv[1]).read().split('# ---------------- A: map fills')[0]
ns = {'__name__': 'x'}; sys.argv = ['x', '/tmp/claude-0/s/804925229539/scratchpad/out2']
exec(compile(src, 'mock2', 'exec'), ns)
from PIL import Image
pts, smooth, MAP2 = ns['pts'], ns['smooth'], ns['MAP2']
HA, z, center = 640, .47, (195, 345)
xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
mcx, mcy = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
ox, oy = mcx - center[0] / z, mcy - center[1] / z
w, h = 390 / z, HA / z
MW, MH = MAP2.size[0] / 2, MAP2.size[1] / 2
ox = max(0, min(ox, MW - w)); oy = max(0, min(oy, MH - h))
LW, LH, K = 390, 520, 3
crop = MAP2.crop((round(ox * 2), round(oy * 2), round((ox + LW / z) * 2), round((oy + LH / z) * 2)))
crop.convert('RGB').resize((LW * K, LH * K), Image.LANCZOS).save('/home/user/movera-website/assets/website/paris_map.webp', quality=80, method=6)
lp = [((x - ox) * z, (y - oy) * z) for x, y in pts]
out = [lp[0]]
for p in lp[1:]:
    if math.dist(p, out[-1]) >= 1.5: out.append(p)
if out[-1] != lp[-1]: out[-1] = lp[-1]
print(' '.join(('M' if i == 0 else 'L') + '%.1f,%.1f' % p for i, p in enumerate(out)))
