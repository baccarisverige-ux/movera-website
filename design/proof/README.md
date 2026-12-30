# Proof: website first page at 390 px

Built with `flutter build web --release` (Flutter 3.47.7) and shot with Playwright (Chromium, 390 px wide, scale 1).

- `website-390-full.png`: the built page, full length. Flutter draws on one canvas, so the page was scrolled in 500 px steps and the shots were joined under the fixed top bar.
- `design-390-full.png`: `design/approved-page.html` in the same browser at 390 px.
- `side-by-side-390.png`: design on the left, built page on the right.
- `after-boka-pa-webben-390.png`: what opens after "Boka på webben": the app's Home with "Where to?". The map is grey because no Maps key is set in this test.

## Differences found

1. Height: 11,307 px built vs 11,306 px design. Every block lines up within 1 px (the design has fractions of a pixel).
2. The moving parts (the car on its route, the green glow, the pulsing pickup dot, the three typing dots) are caught at a different moment than in the design shot.
3. Text is drawn by Flutter with the app's own Inter files, not by Chrome with the computer's Inter. Letter shapes can differ slightly, and small footer text looks a little heavier.
4. Wider than 390 px, the page stays a 390 px column in the middle. The design shows only 390 px.

## Version 2 (owner change, 2026-12-30)

Two changes the owner approved: the green "Ladda ner appen" bar is one 40 px line, and a "Se priser" button stays at the bottom once the page is scrolled down 700 px.

- `v2-top-390.png`: the top of the page with the thinner bar. The bottom button is hidden.
- `v2-scrolled-1200px-390.png`: scrolled 1200 px. The bottom "Se priser" button shows.
- `v2-back-near-top-390.png`: scrolled back to 200 px. The button is hidden again.
- `v2-after-bottom-se-priser-390.png`: after tapping the bottom button, the app's Home opens with "Where to?".

The full-page files above show version 1. With the thinner bar, the page is now 18 px shorter.
