import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movera_rider/website/landing_hero.dart';
import 'package:movera_rider/website/landing_menu.dart';
import 'package:movera_rider/website/landing_page.dart';

void main() {
  testWidgets('the "Boka din resa" block is gone and "Boka resa" in the '
      'menu leads to the hero address fields (owner 2026-12-31)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The test font (Ahem) is wider than Inter, so a few footer rows
    // overflow here only; this test is about the page's parts.
    final onError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.toString().contains('A RenderFlex overflowed')) return;
      onError?.call(details);
    };
    addTearDown(() => FlutterError.onError = onError);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: WebsiteLanding(onBook: () {}),
      ),
    );
    await tester.pump();

    expect(find.text('BOKA DIN RESA'), findsNothing);
    expect(find.text('Åk vart du vill'), findsNothing);
    expect(find.text('Vart vill du åka?'), findsNothing);
    expect(find.byType(LandingHero), findsOneWidget);

    // The menu's first link is "Boka resa"; its key marks the fields.
    final menu = tester.widget<LandingMenu>(find.byType(LandingMenu));
    final booking = menu.links.firstWhere((l) => l.label == 'Boka resa');
    final fields = find.byKey(booking.key);
    expect(fields, findsOneWidget);
    expect(
      find.descendant(of: fields, matching: find.text('Nuvarande plats')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: fields, matching: find.text('Châtelet')),
      findsOneWidget,
    );
    expect(
      find.ancestor(of: fields, matching: find.byType(LandingHero)),
      findsOneWidget,
    );
  });
}
