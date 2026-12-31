import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movera_rider/website/landing_hero.dart';
import 'package:movera_rider/website/landing_style.dart';

Widget _hero(VoidCallback onBook) => Directionality(
  textDirection: TextDirection.ltr,
  child: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: landingWidth,
      child: LandingHero(onBook: onBook),
    ),
  ),
);

/// A phone-sized screen (390 x 844), so the 640 px block fits.
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('Website first screen, real Paris map (owner 2026-12-31)', () {
    testWidgets('shows the title, chip, source line and both address '
        'fields, and no "Boka på webben" pill', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_hero(() {}));
      await tester.pump();

      expect(find.text('Din resa.\nNu eller senare.'), findsOneWidget);
      expect(find.text('Hämtning 07:30'), findsOneWidget);
      expect(find.text('© IGN BD TOPO'), findsOneWidget);
      expect(find.text('Nuvarande plats'), findsOneWidget);
      expect(find.text('Från'), findsOneWidget);
      expect(find.text('Châtelet'), findsOneWidget);
      expect(find.text('Till'), findsOneWidget);
      expect(find.text('Boka på webben'), findsNothing);
      expect(tester.getSize(find.byType(LandingHero)).height, 640);
    });

    testWidgets('a tap on either address field opens the booking', (
      tester,
    ) async {
      var opened = 0;
      _phone(tester);
      await tester.pumpWidget(_hero(() => opened++));
      await tester.pump();

      await tester.tap(find.text('Nuvarande plats'));
      expect(opened, 1);
      await tester.tap(find.text('Châtelet'));
      expect(opened, 2);
      await tester.tap(find.text('Från'));
      expect(opened, 3);
      // "Ladda ner" on the map opens the same as the old top row did.
      await tester.tap(find.text('Ladda ner'));
      expect(opened, 4);
    });

    testWidgets('the fields sit on the white floor, below the map route', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(_hero(() {}));
      await tester.pump();
      final route = landingRoutePath().getBounds();
      final fieldTop = tester.getTopLeft(find.text('Nuvarande plats')).dy;
      expect(route.bottom, lessThan(fieldTop - 40));
      // "Ladda ner" stays clear of the drop-off marker (route end).
      final pill = tester.getRect(find.text('Ladda ner'));
      final end = landingRoutePath().computeMetrics().single;
      final endPoint = end.getTangentForOffset(end.length)!.position;
      expect(pill.bottom + 9, lessThan(endPoint.dy - 11));
      // The pickup chip stays clear of the title's white.
      expect(
        tester.getTopLeft(find.text('Hämtning 07:30')).dy,
        greaterThan(250),
      );
    });

    test('the route runs from Saint-Germain to Châtelet inside the map', () {
      final path = landingRoutePath();
      final b = path.getBounds();
      expect(b.left, greaterThanOrEqualTo(0));
      expect(b.right, lessThanOrEqualTo(landingWidth));
      expect(b.top, greaterThan(250));
      expect(b.bottom, lessThan(520));
      final metric = path.computeMetrics().single;
      final start = metric.getTangentForOffset(0)!.position;
      final end = metric.getTangentForOffset(metric.length)!.position;
      expect(start.dx, lessThan(end.dx)); // west to east
      expect(start.dy, greaterThan(end.dy)); // south of the Seine to north
      expect(metric.length, greaterThan(300));
    });

    test('page weight: the map is one small WebP, the old PNG is gone', () {
      expect(Pics.map.asset, 'assets/website/paris_map.webp');
      final map = File(Pics.map.asset);
      expect(map.existsSync(), isTrue);
      // Today's AI map picture was 916 KB.
      expect(map.lengthSync(), lessThan(150 * 1024));
      final head = map.readAsBytesSync().sublist(0, 12);
      expect(String.fromCharCodes(head.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(head.sublist(8, 12)), 'WEBP');
      expect(File('assets/website/newmap_soft.png').existsSync(), isFalse);
    });
  });
}
