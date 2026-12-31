# Real Paris map for the website first screen (MOCKUP, step 1)

This is not built into the site yet. It waits for the owner's OK.

- `website-real-map-paris.png`: phone mockup (390 wide at 2x) with the title,
  the real Paris map, our blue route, the car, the "Hämtning" chip and the button.
- `paris_light_map.png`: the map picture alone, 896x1148 like
  `assets/website/newmap_soft.png`, so it can replace that picture directly.
- `paris_route.txt`: the new `_route` in picture pixels. It is a real car
  route on the road graph, and it follows one-way streets:
  Bd Saint-Germain, Bd Saint-Michel, Pont Saint-Michel, Île de la Cité,
  Pont au Change, Châtelet (about 1.7 km).
- `render_paris_map.py`: the script that made these files (Python, Pillow, networkx).
  Run it as `python3 render_paris_map.py OUTDIR 2.3336,48.8536 2.3485,48.8588`,
  with the WFS downloads in its data folder.

Data: IGN BD TOPO (Géoplateforme, data.geopf.fr WFS), Licence Ouverte /
Etalab 2.0. The data is free, also for commercial use, and we may store it
as a file. There is no share-alike rule. The only condition is to name the
source, so the page shows "Karta © IGN BD TOPO".
Colours: the apps' map style (`lib/shared/styles/reference_map_style.dart`),
with the streets kept light grey.
