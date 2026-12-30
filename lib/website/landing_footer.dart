import 'package:flutter/widgets.dart';
import 'package:movera_rider/website/landing_style.dart';

const _line = Color(0xFF1D3226);
const _ring = Color(0xFF23392C);
const _muted = Color(0xFF7F9488);

/// The dark footer of the website first page.
class LandingFooter extends StatelessWidget {
  const LandingFooter({super.key});

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      // Covers the sub-pixel seam between the help picture and the footer.
      const Positioned(
        left: 0,
        right: 0,
        top: -1,
        height: 2,
        child: ColoredBox(color: Lc.footer),
      ),
      _content(),
    ],
  );

  Widget _content() {
    final divider = Container(
      height: 1,
      color: _line,
      margin: const EdgeInsets.symmetric(vertical: 34),
    );
    return Container(
      color: Lc.footer,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 44),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Movera',
            style: inter(
              30,
              weight: FontWeight.w800,
              color: Lc.white,
              letterSpacing: -1,
              height: 36 / 30,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Din resa. Nu eller senare.',
            style: inter(
              14.5,
              color: const Color(0xFF8FA398),
              height: 17 / 14.5,
            ),
          ),
          const SizedBox(height: 26),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: _ring),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Hjälpcenter',
                  style: inter(
                    15,
                    weight: FontWeight.w600,
                    color: Lc.white,
                    height: 19 / 15,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '→',
                  style: inter(
                    15,
                    weight: FontWeight.w600,
                    color: Lc.greenBright,
                    height: 19 / 15,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 38),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _LinkColumn('Företaget', [
                  'Om oss',
                  'Nyheter',
                  'Jobb',
                  'Kontakt',
                ]),
              ),
              SizedBox(width: 20),
              Expanded(
                child: _LinkColumn('Tjänster', [
                  'Åk',
                  'Kör med Movera',
                  'Bud',
                  'Movera för företag',
                ]),
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _LinkColumn('Resor', [
                  'Boka i förväg',
                  'Flygplats',
                  'Städer',
                ]),
              ),
              SizedBox(width: 20),
              Expanded(child: SizedBox()),
            ],
          ),
          divider,
          Row(
            children: [
              for (final (i, icon) in const [
                Icons24.instagram,
                Icons24.facebook,
                Icons24.linkedin,
                Icons24.tiktok,
              ].indexed) ...[
                if (i > 0) const SizedBox(width: 12),
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _ring),
                  ),
                  child: svgIcon(icon, 17),
                ),
              ],
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              _pill(svgIcon(Icons24.globe, 15), 'Svenska'),
              const SizedBox(width: 10),
              _pill(svgIcon(Icons24.pin, 14), 'Stockholm'),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _StoreBadge(svgIcon(Icons24.apple, 18, 20), 'App Store'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StoreBadge(
                  svgIcon(Icons24.play, 18, 20),
                  'Google Play',
                ),
              ),
            ],
          ),
          divider,
          Text(
            '© 2026 Movera',
            style: inter(13, color: _muted, height: 16 / 13),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                'Integritet',
                style: inter(13, color: _muted, height: 16 / 13),
              ),
              const SizedBox(width: 20),
              Text(
                'Tillgänglighet',
                style: inter(13, color: _muted, height: 16 / 13),
              ),
              const SizedBox(width: 20),
              Text(
                'Villkor',
                style: inter(13, color: _muted, height: 16 / 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _pill(Widget icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: BoxDecoration(
      color: const Color(0xFF10251A),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 8),
        Text(
          text,
          style: inter(14, color: const Color(0xFFE8EFEA), height: 17 / 14),
        ),
      ],
    ),
  );
}

class _LinkColumn extends StatelessWidget {
  const _LinkColumn(this.title, this.links);

  final String title;
  final List<String> links;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title.toUpperCase(),
        style: inter(
          11.5,
          weight: FontWeight.w600,
          color: Lc.greenBright,
          letterSpacing: 1.6,
          height: 14 / 11.5,
        ),
      ),
      const SizedBox(height: 14),
      for (final link in links)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            link,
            style: inter(15, color: const Color(0xFFDCE6E0), height: 1),
          ),
        ),
    ],
  );
}

class _StoreBadge extends StatelessWidget {
  const _StoreBadge(this.icon, this.store);

  final Widget icon;
  final String store;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
    decoration: BoxDecoration(
      border: Border.all(color: const Color(0xFF2C4537)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        icon,
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ladda ner på',
              style: inter(10, color: const Color(0xFFA9B8AF), height: 1.2),
            ),
            Text(
              store,
              style: inter(
                15,
                weight: FontWeight.w600,
                color: Lc.white,
                height: 19 / 15,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
