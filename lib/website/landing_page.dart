import 'package:flutter/material.dart';
import 'package:movera_rider/website/landing_footer.dart';
import 'package:movera_rider/website/landing_hero.dart';
import 'package:movera_rider/website/landing_sections.dart';
import 'package:movera_rider/website/landing_style.dart';

/// The website first page (design/approved-page.html, 390 px mobile).
/// "Boka på webben", "Se priser", "Boka nu" and "Ladda ner appen" call
/// [onBook], which opens the app's booking flow.
class WebsiteLanding extends StatelessWidget {
  const WebsiteLanding({super.key, required this.onBook});

  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Lc.white,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: landingWidth),
          child: Column(
            children: [
              LandingTopBar(onBook: onBook),
              Expanded(
                // The design page shows no scrollbar of its own.
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(
                    context,
                  ).copyWith(scrollbars: false),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LandingHero(onBook: onBook),
                        LandingBooking(onBook: onBook),
                        const LandingIntro(),
                        const WidePicture(Pics.phones),
                        const SizedBox(height: 28),
                        LandingDarkCard(onBook: onBook),
                        const SizedBox(height: 40),
                        const LandingPictures(),
                        const LandingFooter(),
                      ],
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
