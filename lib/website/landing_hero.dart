import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:movera_rider/website/landing_style.dart';

/// The car route on the Paris map, in the block's logical pixels (the map
/// picture is the block's top 390 x 520). A real car route on IGN BD TOPO
/// streets with one-way streets respected: Bd Saint-Germain, Bd Saint-Michel,
/// Pont Saint-Michel, Île de la Cité, Pont au Change, Châtelet
/// (design/real-map/, approved mockup "A1, style 3", 2026-12-31).
const String _route =
    'M77.7,397.9 L87.6,401.2 L94.7,404.1 L105.5,408.3 L108.8,409.2 '
    'L113.9,410.6 L122.4,413.9 L131.8,417.7 L144.0,421.9 L160.0,427.6 '
    'L168.0,430.4 L181.1,435.5 L184.9,437.0 L202.8,443.5 L212.2,446.8 '
    'L230.5,453.9 L232.4,448.2 L233.8,443.1 L240.4,420.5 L243.2,412.5 '
    'L245.5,404.5 L247.9,396.5 L249.3,395.1 L253.5,388.5 L256.8,384.3 '
    'L257.7,382.4 L272.8,360.8 L274.7,356.6 L276.1,353.8 L282.7,338.3 '
    'L283.6,335.9 L291.1,316.6 L292.1,314.3 L293.0,312.9 L296.3,314.3 '
    'L299.1,311.5 L300.0,310.1 L303.3,301.1 L304.7,298.3 L307.1,291.3 '
    'L310.4,282.8 L310.9,280.9 L312.3,276.7';

/// Radius of the rounded corners of the route line.
const double _corner = 6.6;

/// The map picture's height in the block.
const double _mapHeight = 520;

/// Top of the two address fields, and the white floor that ends the map
/// (a 56 px fade, then plain white) so the fields never sit on streets.
const double _fieldsTop = 522;
const double _floorTop = _fieldsTop - 18;
const double _floorFade = 56;

/// Top of the "Ladda ner" pill: where the map shows clearly under the
/// title's white.
const double _downloadTop = 204;

const Color _ink = Color(0xFF15161A);
const Color _pickupGreen = Color(0xFF079A60);
const Color _fieldFill = Color(0xFFF2F3F5);
const Color _fieldTag = Color(0xFF8A9298);

List<Offset> _routePoints() => [
  for (final part in _route.split(' '))
    Offset(
      double.parse(part.substring(1).split(',')[0]),
      double.parse(part.substring(1).split(',')[1]),
    ),
];

/// The route as a path with rounded corners (a short curve at each turn,
/// so the line stays on the street).
@visibleForTesting
Path landingRoutePath() {
  final p = _routePoints();
  final path = Path()..moveTo(p.first.dx, p.first.dy);
  for (var i = 1; i < p.length - 1; i++) {
    final a = p[i - 1], b = p[i], c = p[i + 1];
    final ab = (a - b).distance, bc = (c - b).distance;
    final k1 = math.min(_corner, ab / 2), k2 = math.min(_corner, bc / 2);
    final p1 = b + (a - b) * (k1 / ab);
    final p2 = b + (c - b) * (k2 / bc);
    path
      ..lineTo(p1.dx, p1.dy)
      ..quadraticBezierTo(b.dx, b.dy, p2.dx, p2.dy);
  }
  path.lineTo(p.last.dx, p.last.dy);
  return path;
}

/// The first block: title, the real Paris map with the moving car, the
/// pickup chip and the two address fields (each opens the booking).
class LandingHero extends StatelessWidget {
  const LandingHero({super.key, required this.onBook, this.fieldsKey});

  final VoidCallback onBook;

  /// Marks the two address fields, so the menu's "Boka resa" link can
  /// scroll to them.
  final Key? fieldsKey;

  @override
  Widget build(BuildContext context) {
    final start = _routePoints().first;
    return SizedBox(
      height: 640,
      child: ClipRect(
        child: ColoredBox(
          color: Lc.white,
          child: Stack(
            children: [
              const Positioned(
                left: 0,
                top: 0,
                width: landingWidth,
                height: _mapHeight,
                child: _MovingMap(),
              ),
              // The title's white: plain to 150 px, then a soft fade.
              const Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 250,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Lc.white,
                        Lc.white,
                        Color(0x8CFFFFFF),
                        Color(0x00FFFFFF),
                      ],
                      stops: [0, .6, .78, 1],
                    ),
                  ),
                ),
              ),
              // The fields' white floor.
              const Positioned(
                left: 0,
                right: 0,
                top: _floorTop - _floorFade,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00FFFFFF), Lc.white, Lc.white],
                      stops: [
                        0,
                        _floorFade / (640 - _floorTop + _floorFade),
                        1,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 22,
                right: 22,
                top: 26,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Din resa.\nNu eller senare.',
                      style: serif(40, height: 41 / 40, letterSpacing: -.4),
                    ),
                    const SizedBox(height: 14),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 300),
                      child: Text(
                        'Åk direkt eller boka i förväg. Du ser priset innan '
                        'du bokar.',
                        style: inter(
                          14.5,
                          weight: FontWeight.w700,
                          color: const Color(0xFF4B5565),
                          height: 21 / 14.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Owner 2026-12-31: "Ladda ner" on the map's top right, in
              // place of the old "Ladda ner appen" row under the top; it
              // opens the same as that row did.
              Positioned(
                right: 16,
                top: _downloadTop,
                child: _DownloadPill(onTap: onBook),
              ),
              Positioned(
                left: start.dx + 4,
                top: start.dy - 42,
                child: const _PickupChip(),
              ),
              // IGN's licence (Licence Ouverte 2.0) asks for the source.
              Positioned(
                right: 10,
                top: _floorTop - 50,
                child: Text(
                  '© IGN BD TOPO',
                  style: inter(8, color: const Color(0xFF9AA0A6)),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                top: _fieldsTop,
                child: Column(
                  key: fieldsKey,
                  children: [
                    _AddressField(
                      text: 'Nuvarande plats',
                      tag: 'Från',
                      icon: const _Dot(),
                      onTap: onBook,
                    ),
                    const SizedBox(height: 6),
                    _AddressField(
                      text: 'Châtelet',
                      tag: 'Till',
                      icon: const _Square(),
                      onTap: onBook,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One address field: grey, 44 px, the icon, the address and its small
/// "Från" / "Till" at the right. A tap opens the booking.
class _AddressField extends StatelessWidget {
  const _AddressField({
    required this.text,
    required this.tag,
    required this.icon,
    required this.onTap,
  });

  final String text;
  final String tag;
  final Widget icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => LandingTap(
    label: '$tag: $text',
    onTap: onTap,
    child: Container(
      height: 44,
      padding: const EdgeInsets.only(left: 14, right: 16),
      decoration: const BoxDecoration(
        color: _fieldFill,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: Row(
        children: [
          SizedBox(width: 8, height: 8, child: icon),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: inter(15, weight: FontWeight.w500, color: _ink),
            ),
          ),
          Text(
            tag,
            style: inter(12, weight: FontWeight.w500, color: _fieldTag),
          ),
        ],
      ),
    ),
  );
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(color: _pickupGreen, shape: BoxShape.circle),
  );
}

class _Square extends StatelessWidget {
  const _Square();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      color: _ink,
      borderRadius: BorderRadius.all(Radius.circular(1.8)),
    ),
  );
}

/// "Ladda ner": a small white pill with the green download icon.
class _DownloadPill extends StatelessWidget {
  const _DownloadPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => LandingTap(
    label: 'Ladda ner',
    onTap: onTap,
    child: Container(
      height: 34,
      padding: const EdgeInsets.only(left: 12, right: 14),
      decoration: const BoxDecoration(
        color: Lc.white,
        borderRadius: BorderRadius.all(Radius.circular(999)),
        boxShadow: [
          BoxShadow(
            color: Color(0x260B1220),
            offset: Offset(0, 4),
            blurRadius: 14,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          svgIcon(Icons24.downloadGreen, 15),
          const SizedBox(width: 7),
          Text(
            'Ladda ner',
            style: inter(13.5, weight: FontWeight.w600, color: _ink),
          ),
        ],
      ),
    ),
  );
}

class _PickupChip extends StatelessWidget {
  const _PickupChip();

  @override
  Widget build(BuildContext context) => Container(
    height: 26,
    padding: const EdgeInsets.only(left: 10, right: 11),
    decoration: const BoxDecoration(
      color: Lc.white,
      borderRadius: BorderRadius.all(Radius.circular(999)),
      boxShadow: [
        BoxShadow(
          color: Color(0x260B1220),
          offset: Offset(0, 3),
          blurRadius: 12,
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
            color: _pickupGreen,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          'Hämtning 07:30',
          style: inter(11.5, weight: FontWeight.w600, color: _ink),
        ),
      ],
    ),
  );
}

/// The map picture, the blue route with its markers, and the car driving
/// the route's second half (25 s, again and again) with a soft green glow
/// (1.6 s pulse).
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
  final Path _path = landingRoutePath();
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
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          Pics.map.asset,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.medium,
        ),
        RepaintBoundary(
          child: CustomPaint(painter: _RouteLinePainter(path: _path)),
        ),
        AnimatedBuilder(
          animation: _clock,
          builder: (context, _) => CustomPaint(
            painter: _CarPainter(
              path: _path,
              seconds:
                  (_clock.lastElapsedDuration ?? Duration.zero).inMicroseconds /
                  1e6,
              car: _car,
            ),
          ),
        ),
      ],
    );
  }
}

/// The still part: glow, white edge, blue line, pickup and drop-off markers.
class _RouteLinePainter extends CustomPainter {
  _RouteLinePainter({required this.path});

  final Path path;

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawPath(
        path,
        _stroke(Lc.blue.withValues(alpha: .35), 17)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      )
      ..drawPath(path, _stroke(Lc.white, 10.5))
      ..drawPath(path, _stroke(Lc.blue, 6.5));
    final metric = path.computeMetrics().first;
    final start = metric.getTangentForOffset(0)!.position;
    final end = metric.getTangentForOffset(metric.length)!.position;
    final shadow = Paint()
      ..color = const Color(0x46000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    final white = Paint()..color = Lc.white;
    for (final p in [start, end]) {
      canvas
        ..drawCircle(p + const Offset(0, 2), 11, shadow)
        ..drawCircle(p, 11, white);
    }
    canvas
      ..drawCircle(start, 6, Paint()..color = _pickupGreen)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: end, width: 12, height: 12),
          const Radius.circular(2),
        ),
        Paint()..color = _ink,
      );
  }

  @override
  bool shouldRepaint(_RouteLinePainter old) => old.path != path;
}

class _CarPainter extends CustomPainter {
  _CarPainter({required this.path, required this.seconds, this.car});

  final Path path;
  final double seconds;
  final ui.Image? car;

  @override
  void paint(Canvas canvas, Size size) {
    final metric = path.computeMetrics().first;
    // keyPoints 0.5 -> 1 over 25 s, linear, repeating.
    final along = .5 + .5 * ((seconds % 25) / 25);
    final tangent = metric.getTangentForOffset(metric.length * along);
    if (tangent == null) return;
    canvas.save();
    canvas.translate(tangent.position.dx, tangent.position.dy);
    canvas.rotate(math.atan2(tangent.vector.dy, tangent.vector.dx));
    // The glow: r 12 -> 19 -> 12 and opacity .55 -> .25 -> .55 in 1.6 s.
    final phase = (seconds % 1.6) / 1.6;
    final wave = phase < .5 ? phase * 2 : (1 - phase) * 2;
    canvas.drawCircle(
      Offset.zero,
      12 + 7 * wave,
      Paint()
        ..color = const Color(0xFF22C55E).withValues(alpha: .55 - .3 * wave)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.5),
    );
    final image = car;
    if (image != null) {
      canvas.rotate(math.pi / 2);
      paintImage(
        canvas: canvas,
        rect: const Rect.fromLTWH(-7, -15.25, 14, 30.5),
        image: image,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CarPainter old) =>
      old.seconds != seconds || old.car != car;
}
