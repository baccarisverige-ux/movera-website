import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movera_rider/website/landing_sections.dart';

void main() {
  testWidgets('the top has no "Ladda ner appen" row any more and "Meny" '
      'is light green (owner 2026-12-31)', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 390,
            child: LandingTopBar(onBook: () {}, onMenu: () {}),
          ),
        ),
      ),
    );

    expect(LandingTopBar.height, 69);
    expect(tester.getSize(find.byType(LandingTopBar)).height, 69);
    expect(find.text('Ladda ner appen'), findsNothing);
    expect(find.text('App Store · Google Play'), findsNothing);

    final menu = tester.widget<Container>(
      find
          .ancestor(of: find.text('Meny'), matching: find.byType(Container))
          .first,
    );
    final box = menu.decoration! as BoxDecoration;
    expect(box.color, LandingTopBar.menuGreen);
    expect(LandingTopBar.menuGreen, const Color(0xFFC8F0CC));
  });
}
