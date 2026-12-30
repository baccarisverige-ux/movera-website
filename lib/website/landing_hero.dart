import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:movera_rider/website/landing_style.dart';

/// The route the car follows on the map, in the map picture's pixels
/// (896 x 1148), from design/approved-page.html.
const String _route =
    'M184,951 L190,951 L196,952 L202,953 L213,954 L225,954 L237,955 L249,956 '
    'L261,956 L273,955 L285,954 L297,952 L309,949 L321,946 L332,941 L343,936 '
    'L354,931 L366,927 L376,921 L389,907 L400,893 L410,878 L418,862 L423,845 '
    'L426,826 L429,807 L427,795 L426,783 L426,771 L427,759 L430,747 L433,735 '
    'L438,725 L445,715 L451,706 L456,696 L462,687 L464,679 L466,672 L465,662 '
    'L462,652 L462,642 L462,634 L465,627 L470,618 L477,612 L486,606 L498,603 '
    'L508,599 L518,595 L528,592 L540,590 L549,590 L558,590 L567,592 L576,595 '
    'L586,599 L595,603 L605,608 L615,613 L625,619 L635,625 L642,633 L650,641 '
    'L656,646 L659,650 L662,653 L663,657';

Path _routePath() {
  final path = Path();
  final parts = _route.split(' ');
  for (final part in parts) {
    final xy = part.substring(1).split(',');
    final p = Offset(double.parse(xy[0]), double.parse(xy[1]));
    if (part.startsWith('M')) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }
  return path;
}

/// The first block: title, map with the moving car, pickup chip and
/// "Boka på webben".
class LandingHero extends StatelessWidget {
  const LandingHero({super.key, required this.onBook});

  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 640,
      child: ClipRect(
        child: ColoredBox(
          color: const Color(0xFFF3F6F9),
          child: Stack(
            children: [
              const Positioned(
                left: 0,
                top: 90,
                width: landingWidth,
                height: 500,
                child: FittedBox(child: _MovingMap()),
              ),
              const Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 360,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Lc.white, Lc.white, Color(0x00FFFFFF)],
                      stops: [0, .6, 1],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                top: 30,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Din resa.\nNu eller senare.',
                      style: serif(52, height: 1.03, letterSpacing: -.6),
                    ),
                    const SizedBox(height: 14),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 300),
                      child: Text(
                        'Åk direkt eller boka i förväg. Du ser priset innan '
                        'du bokar.',
                        style: inter(
                          15.5,
                          weight: FontWeight.w700,
                          color: const Color(0xFF4B5565),
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Positioned(left: 14, top: 450, child: _PickupChip()),
              Positioned(
                left: 22,
                right: 22,
                bottom: 26,
                height: 56,
                child: LandingTap(
                  label: 'Boka på webben',
                  onTap: onBook,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: Lc.white,
                      borderRadius: BorderRadius.all(Radius.circular(999)),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x260B1220),
                          offset: Offset(0, 10),
                          blurRadius: 30,
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 24, right: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Boka på webben',
                              style: inter(16, weight: FontWeight.w600),
                            ),
                          ),
                          Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: Lc.green,
                              shape: BoxShape.circle,
                            ),
                            child: svgIcon(Icons24.goArrow, 16),
                          ),
                        ],
                      ),
                    ),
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

class _PickupChip extends StatelessWidget {
  const _PickupChip();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: const BoxDecoration(
      color: Lc.white,
      borderRadius: BorderRadius.all(Radius.circular(999)),
      boxShadow: [
        BoxShadow(
          color: Color(0x22000000),
          offset: Offset(0, 3),
          blurRadius: 10,
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: Lc.blue,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text('Hämtning 07:30', style: inter(11, weight: FontWeight.w600)),
      ],
    ),
  );
}

/// The map picture, the blue route and the car driving its second half
/// (25 s, again and again) with a soft green glow (1.6 s pulse).
class _MovingMap extends StatefulWidget {
  const _MovingMap();

  @override
  State<_MovingMap> createState() => _MovingMapState();
}

class _MovingMapState extends State<_MovingMap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(hours: 1),
  )..repeat();
  final Path _path = _routePath();
  ui.Image? _car;

  @override
  void initState() {
    super.initState();
    _loadCar();
  }

  Future<void> _loadCar() async {
    final data = await rootBundle.load(Pics.car.asset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    if (mounted) setState(() => _car = frame.image);
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: Pics.map.width,
      height: Pics.map.height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(Pics.map.asset, fit: BoxFit.fill),
          AnimatedBuilder(
            animation: _clock,
            builder: (context, _) => CustomPaint(
              painter: _RoutePainter(
                path: _path,
                seconds:
                    (_clock.lastElapsedDuration ?? Duration.zero)
                        .inMicroseconds /
                    1e6,
                car: _car,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  _RoutePainter({required this.path, required this.seconds, this.car});

  final Path path;
  final double seconds;
  final ui.Image? car;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      path,
      Paint()
        ..color = Lc.blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final metric = path.computeMetrics().first;
    // keyPoints 0.5 -> 1 over 25 s, linear, repeating.
    final along = .5 + .5 * ((seconds % 25) / 25);
    final tangent = metric.getTangentForOffset(metric.length * along);
    if (tangent == null) return;
    canvas.save();
    canvas.translate(tangent.position.dx, tangent.position.dy);
    canvas.rotate(math.atan2(tangent.vector.dy, tangent.vector.dx));
    // The glow: r 26 -> 40 -> 26 and opacity .55 -> .25 -> .55 in 1.6 s.
    final phase = (seconds % 1.6) / 1.6;
    final wave = phase < .5 ? phase * 2 : (1 - phase) * 2;
    canvas.drawCircle(
      Offset.zero,
      26 + 14 * wave,
      Paint()
        ..color = const Color(0xFF22C55E).withValues(alpha: .55 - .3 * wave)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    final image = car;
    if (image != null) {
      canvas.rotate(math.pi / 2);
      paintImage(
        canvas: canvas,
        rect: const Rect.fromLTWH(-15, -32.5, 30, 65),
        image: image,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RoutePainter old) =>
      old.seconds != seconds || old.car != car;
}
