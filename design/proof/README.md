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
