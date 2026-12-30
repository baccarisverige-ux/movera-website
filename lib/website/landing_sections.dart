import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:movera_rider/website/landing_style.dart';

/// The sticky top: logo bar, the three points and "Ladda ner appen".
class LandingTopBar extends StatelessWidget {
  const LandingTopBar({super.key, required this.onBook});

  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final bullet = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        '•',
        style: inter(9, weight: FontWeight.w700, height: 14 / 9),
      ),
    );
    final point = inter(11, weight: FontWeight.w500, height: 14 / 11);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: const BoxDecoration(
            color: Lc.white,
            border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
          ),
          child: Row(
            children: [
              Text(
                'Movera',
                style: inter(22, weight: FontWeight.w800, letterSpacing: -.5),
              ),
              const Spacer(),
              Text('SV', style: inter(15, weight: FontWeight.w500)),
              const SizedBox(width: 6),
              svgIcon(Icons24.chevron, 12),
              const SizedBox(width: 26),
              SizedBox(
                width: 22,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const SizedBox(height: 5),
                      Container(
                        height: 2,
                        decoration: const BoxDecoration(
                          color: Lc.navy,
                          borderRadius: BorderRadius.all(Radius.circular(2)),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          color: const Color(0xFFF5F7FA),
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Snabb hämtning', style: point),
              bullet,
              Text('Trygg avlämning', style: point),
              bullet,
              Text('Pris innan du bokar', style: point),
            ],
          ),
        ),
        LandingTap(
          label: 'Ladda ner appen',
          onTap: onBook,
          child: Container(
            height: 58,
            color: Lc.green,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    svgIcon(Icons24.download, 17),
                    const SizedBox(width: 8),
                    Text(
                      'Ladda ner appen',
                      style: inter(
                        15,
                        weight: FontWeight.w700,
                        color: Lc.white,
                        height: 17.3 / 15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Finns för iPhone och Android',
                  style: inter(
                    11,
                    color: const Color(0xD9FFFFFF),
                    height: 12.6 / 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// "BOKA DIN RESA": the two address rows and "Se priser".
class LandingBooking extends StatelessWidget {
  const LandingBooking({super.key, required this.onBook});

  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 64, 22, 64),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'BOKA DIN RESA',
            style: inter(
              12,
              weight: FontWeight.w500,
              color: Lc.green,
              letterSpacing: 1.6,
              height: 15 / 12,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Åk vart du vill',
            style: serif(36, letterSpacing: -.4, height: 41 / 36),
          ),
          const SizedBox(height: 26),
          SizedBox(
            height: 58,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 5.6,
                  top: 40,
                  width: 1.2,
                  height: 36,
                  child: Container(
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(2)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFB8C0CA), Color(0xFFD5DAE0)],
                      ),
                    ),
                  ),
                ),
                const Positioned(left: 2, top: 25, child: _PulseDot()),
                _rowText('Nuvarande plats', Lc.navy),
                Positioned(
                  right: 4,
                  top: 20,
                  child: svgIcon(Icons24.navigate, 18),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 58,
            child: Stack(
              children: [
                const Positioned(
                  left: 2,
                  top: 25,
                  child: SizedBox(
                    width: 8,
                    height: 8,
                    child: ColoredBox(color: Lc.navy),
                  ),
                ),
                _rowText('Vart vill du åka?', const Color(0xFF6B7280)),
              ],
            ),
          ),
          const SizedBox(height: 40),
          LandingTap(
            label: 'Se priser',
            onTap: onBook,
            child: Container(
              height: 50,
              padding: const EdgeInsets.only(right: 18),
              decoration: const BoxDecoration(
                color: Lc.navy,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 18),
                      child: Text(
                        'Se priser',
                        textAlign: TextAlign.center,
                        style: inter(
                          15,
                          weight: FontWeight.w500,
                          color: Lc.white,
                        ),
                      ),
                    ),
                  ),
                  svgIcon(Icons24.seeArrow, 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _rowText(String text, Color color) => Positioned(
    left: 28,
    right: 0,
    top: 0,
    height: 58,
    child: Container(
      padding: const EdgeInsets.only(right: 70),
      alignment: Alignment.centerLeft,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE2E5EA))),
      ),
      child: Text(text, style: inter(15, color: color)),
    ),
  );
}

/// The green pickup dot with its slow ring (4 s).
class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, _) {
      // 0 -> 70 %: ring 0 -> 9 px, .45 -> 0; 70 -> 100 %: back to 0.
      final t = _c.value;
      final k = t < .7
          ? Curves.easeInOut.transform(t / .7)
          : 1 - Curves.easeInOut.transform((t - .7) / .3);
      final alpha = t < .7 ? .45 * (1 - k) : 0.0;
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: Lc.green,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Lc.green.withValues(alpha: alpha),
              spreadRadius: 9 * k,
            ),
          ],
        ),
      );
    },
  );
}

/// "Från bokning till framme."
class LandingIntro extends StatelessWidget {
  const LandingIntro({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
    child: Column(
      children: [
        Text(
          'Från bokning till framme.',
          textAlign: TextAlign.center,
          style: inter(
            36,
            weight: FontWeight.w800,
            height: 1.08,
            letterSpacing: -1.4,
          ),
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 330),
          child: Text(
            'Välj din resa, se priset och bekräfta. Vi hittar en förare nära '
            'dig, och du följer bilen hela vägen.',
            textAlign: TextAlign.center,
            style: inter(
              16.5,
              weight: FontWeight.w500,
              color: const Color(0xFF5B6470),
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _fade(double height, List<Color> colors) => SizedBox(
  height: height,
  child: DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ),
    ),
  ),
);

const _deep = Color(0xFF09160F);
const _deepClear = Color(0x0009160F);
const _aboutGreen = Color(0xFF19813F);
const _aboutFade = [
  Color(0xFF19813F),
  Color(0xFF197E3E),
  Color(0xFF17763A),
  Color(0xFF166A35),
  Color(0xFF135B2E),
  Color(0xFF114C27),
  Color(0xFF0F3C20),
  Color(0xFF0C2D19),
  Color(0xFF0B2114),
  Color(0xFF091910),
  Color(0xFF09160F),
];

/// A tap area over a button that is drawn inside a picture, placed in the
/// picture's own pixels.
Widget _hotspot(
  LandingPicture picture,
  Rect box,
  String label,
  VoidCallback onTap,
) => Positioned.fill(
  child: LayoutBuilder(
    builder: (context, c) {
      final s = c.maxWidth / picture.width;
      return Stack(
        children: [
          Positioned(
            left: box.left * s,
            top: box.top * s,
            width: box.width * s,
            height: box.height * s,
            child: LandingTap(
              label: label,
              onTap: onTap,
              child: const SizedBox.expand(),
            ),
          ),
        ],
      );
    },
  ),
);

/// The dark rounded card: about, plan ahead ("Boka nu") and the app
/// download ("Ladda ner appen").
class LandingDarkCard extends StatelessWidget {
  const LandingDarkCard({super.key, required this.onBook});

  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: ColoredBox(
          color: Lc.deepCard,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const WidePicture(Pics.about),
              // The phone's shadow lies over the gradient below it, as the
              // design's CSS filter does.
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        color: _aboutGreen,
                        // The design's inline picture leaves 4 px under it.
                        padding: const EdgeInsets.only(top: 10, bottom: 4),
                        child: const FractionallySizedBox(
                          widthFactor: .62,
                          child: WidePicture(Pics.phone, visible: false),
                        ),
                      ),
                      _fade(320, _aboutFade),
                    ],
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    top: 10,
                    child: FractionallySizedBox(
                      widthFactor: .62,
                      child: _DropShadowPicture(Pics.phone),
                    ),
                  ),
                ],
              ),
              Stack(
                children: [
                  const WidePicture(Pics.plan),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: _fade(80, const [_deep, _deepClear]),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: _fade(140, const [_deepClear, _deep]),
                  ),
                  // "Boka nu" in the picture.
                  _hotspot(
                    Pics.plan,
                    const Rect.fromLTRB(64, 1454, 269, 1557),
                    'Boka nu',
                    onBook,
                  ),
                ],
              ),
              _fade(70, const [_deep, Lc.deepCard]),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(24)),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x73000000),
                        offset: Offset(0, 24),
                        blurRadius: 50,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: const WidePicture(Pics.dlPhoto),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 18, bottom: 38),
                child: FractionallySizedBox(
                  widthFactor: .86,
                  child: Stack(
                    children: [
                      const WidePicture(Pics.dlLow),
                      // "Ladda ner appen" in the picture.
                      _hotspot(
                        Pics.dlLow,
                        const Rect.fromLTRB(65, 1511, 715, 1601),
                        'Ladda ner appen',
                        onBook,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A picture with a soft shadow that follows its shape
/// (CSS drop-shadow(0 30px 40px rgba(0,0,0,.35))).
class _DropShadowPicture extends StatelessWidget {
  const _DropShadowPicture(this.picture);

  final LandingPicture picture;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Transform.translate(
        offset: const Offset(0, 30),
        child: ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: ColorFiltered(
            colorFilter: const ColorFilter.mode(
              Color(0x59000000),
              BlendMode.srcIn,
            ),
            child: WidePicture(picture),
          ),
        ),
      ),
      WidePicture(picture),
    ],
  );
}

/// The light part after the dark card: discover, points, drive/business
/// and help pictures.
class LandingPictures extends StatelessWidget {
  const LandingPictures({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WidePicture(Pics.boxes),
        const SizedBox(height: 64),
        const FractionallySizedBox(
          widthFactor: .96,
          child: WidePicture(Pics.points),
        ),
        Stack(
          children: [
            const WidePicture(Pics.footTop),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: _fade(80, const [Lc.white, Color(0x00FFFFFF)]),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _fade(80, const [Color(0x00FFFFFF), Lc.white]),
            ),
          ],
        ),
        const _HelpPicture(),
      ],
    );
  }
}

/// The help picture with the three typing dots of the chat card.
class _HelpPicture extends StatefulWidget {
  const _HelpPicture();

  @override
  State<_HelpPicture> createState() => _HelpPictureState();
}

class _HelpPictureState extends State<_HelpPicture>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(hours: 1),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final dot = w * .0215;
        return Stack(
          children: [
            const WidePicture(Pics.help),
            for (final (i, left) in const [.2295, .2637, .2979].indexed)
              Positioned(
                left: w * left - w * .011,
                top: w / Pics.help.ratio * .72296 - w * .011,
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) {
                    final secs =
                        (_c.lastElapsedDuration ?? Duration.zero)
                            .inMicroseconds /
                        1e6;
                    final t = secs < i * .2
                        ? 0.0
                        : ((secs - i * .2) % 1.2) / 1.2;
                    // 0, 60, 100 %: at rest, .45; 30 %: up 35 %, 1.
                    final k = t < .3
                        ? Curves.easeInOut.transform(t / .3)
                        : t < .6
                        ? 1 - Curves.easeInOut.transform((t - .3) / .3)
                        : 0.0;
                    return Transform.translate(
                      offset: Offset(0, -.35 * dot * k),
                      child: Opacity(
                        opacity: .45 + .55 * k,
                        child: Container(
                          width: dot,
                          height: dot,
                          decoration: const BoxDecoration(
                            color: Color(0xFF9AA1AB),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
