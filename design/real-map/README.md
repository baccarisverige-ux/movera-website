# Real Paris map for the website first screen (MOCKUP, step 1)

This is not built into the site yet. It waits for the owner's OK.

- `website-real-map-paris.png`: phone mockup (390 wide at 2x) with the title,
  the real Paris map, our blue route, the car, the "Hämtning" chip and the button.
- `website-real-map-paris-addresses.png`: owner change 2026-12-31. The
  "Boka på webben" pill is gone. In its place is an address box like the rider
  app's route picker box: a white box with a #DDE1E8 frame and radius 18, two
  48 px rows, a green pickup dot with a halo, a dark drop-off dot, the grey
  line that joins them and a divider. The texts come from the website's own
  booking block: "Nuvarande plats" and "Vart vill du åka?".
- `paris_light_map.png`: the map picture alone, 896x1148 like
  `assets/website/newmap_soft.png`, so it can replace that picture directly.
- `paris_route.txt`: the new `_route` in picture pixels. It is a real car
  route on the road graph, and it follows one-way streets:
  Bd Saint-Germain, Bd Saint-Michel, Pont Saint-Michel, Île de la Cité,
  Pont au Change, Châtelet (about 1.7 km).
- `render_paris_map.py`: the script that made these files (Python, Pillow, networkx).
  Run it as `python3 render_paris_map.py OUTDIR 2.3336,48.8536 2.3485,48.8588 website-real-map-paris-addresses.png`,
  with the WFS downloads in its data folder.

Data: IGN BD TOPO (Géoplateforme, data.geopf.fr WFS), Licence Ouverte /
Etalab 2.0. The data is free, also for commercial use, and we may store it
as a file. There is no share-alike rule. The only condition is to name the
source, so the page shows "Karta © IGN BD TOPO".
Colours: the apps' map style (`lib/shared/styles/reference_map_style.dart`),
with the streets kept light grey.

## Mockup 3: variants A and B (owner: "Try better")

- `website-real-map-paris-A.png`: the block stays 640 tall. The map fills it and is
  zoomed in more. The title is smaller (40 instead of 52) and sits on a soft white
  fade. A floating address card with a soft shadow sits at the bottom.
- `website-real-map-paris-B.png`: the map fills the whole block, now 720 tall.
  The title sits on a frosted white card at the top. The address card has a
  green go button in the destination row.
- Both: the route has rounded corners, a white edge and a soft blue glow.
  A green pickup marker and a dark drop-off marker sit at the two route ends,
  and the "Hämtning 07:30" chip points at the pickup. The rows show example
  addresses "Saint-Germain-des-Prés" and "Châtelet", under the app's labels
  "Upphämtning" and "Destination". The source line is smaller ("© IGN BD TOPO", 7 px).
- To make them: `NOENDS=1 MAPK=2 PADX=120 PADY=300 python3 render_paris_map.py OUT
  2.3336,48.8536 2.3485,48.8588 x.png`, then `python3 render_mockups_ab.py OUT`
  (the script reads its inputs from the scratch folder paths at its top).

## Mockup 4: A with a classic, simple address box (owner chose A)

- `website-real-map-paris-A1-A2.png`: A1 and A2 side by side. Each is also saved alone.
- A1: two plain fields, one above the other, 8 px apart. Each is white with a
  thin grey frame (#D5DAE0), radius 10 and 48 px tall.
- A2: one white box with the same thin frame, radius 12, two lines and a thin divider.
- Both: a green dot for pickup and a dark pin for drop-off, then the address,
  with no labels above and no big shadow. A soft white floor fades in under the
  box so it sits on the page and not on busy streets. The rest is as in A.

## Mockup 5: A1 polished, three field styles (owner: "A1 but the box still bad")

- `website-real-map-paris-A1-styles.png`: the three styles side by side. Each is also saved alone as
  `website-real-map-paris-A1-style1.png` to `website-real-map-paris-A1-style3.png`.
- 1: light grey filled fields (#F2F3F5), no border, radius 12, 52 px tall,
  16 px semibold text, a green dot for pickup and a dark square for drop-off.
- 2: white fields with a very soft shadow and no border, radius 14, 52 px tall.
  The icons sit outside the fields (green dot, dark pin) joined by a thin dotted line.
- 3: compact grey fields 44 px tall, with "Från" and "Till" in grey at the right.
  Both words already exist in the app (resFrom, resTo).
- All three: the map ends in a clean white fade, and the fields sit on plain
  white. The drop-off marker on the map matches the field icon: a square in 1
  and 3, a pin in 2.

## Built (step 2): A1, style 3, "Nuvarande plats" as pickup

- `assets/website/paris_map.webp` (88 KB; the old `newmap_soft.png` was 916 KB and
  is removed): the block's top 390 x 520 at 3x, cut from the approved view by
  `make_website_map_asset.py`, which also prints `_route` in block pixels.
- `lib/website/landing_hero.dart` contains:
  - the A layout: a title of 40 on a white fade
  - the route with rounded corners, a white edge and a soft glow, a green
    pickup marker and a dark square drop-off marker
  - the car as before (the route's second half every 25 s, with its green pulse)
  - the "Hämtning 07:30" chip at the pickup
  - the small "© IGN BD TOPO" source line
  - a white floor under the fields
  - the two 44 px grey fields "Nuvarande plats · Från" and "Châtelet · Till".
    Each field opens the booking, as the pill did.
- `test/website/landing_hero_test.dart` checks the texts, that the pill is gone,
  the taps, the route bounds and the page weight.
- `built-first-screen.png`: screenshot of the real release build (390 x 844 at 2x).

## "Boka din resa" block removed (owner 2026-12-31: "Yes, remove that block")

- The lower block "BOKA DIN RESA / Åk vart du vill", with its two address rows
  and "Se priser", is no longer on the page, because the hero fields do the
  same job. Its code (`LandingBooking` in `landing_sections.dart`) is kept.
- The menu's "Boka resa" link now scrolls to the hero's address fields.
- Screenshots of the release build: `built-first-screen.png`,
  `built-where-block-was.png` (the hero is now followed directly by "Från bokning till
  framme.") and `built-menu-boka-resa.png` (where "Boka resa" lands).
