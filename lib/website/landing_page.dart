import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:movera_rider/website/landing_footer.dart';
import 'package:movera_rider/website/landing_hero.dart';
import 'package:movera_rider/website/landing_price_bar.dart';
import 'package:movera_rider/website/landing_sections.dart';
import 'package:movera_rider/website/landing_style.dart';

/// The website first page (design/approved-page.html, 390 px mobile).
/// "Boka på webben", "Se priser" (also the bottom button), "Boka nu" and
/// "Ladda ner appen" call
/// [onBook], which opens the app's booking flow.
class WebsiteLanding extends StatefulWidget {
  const WebsiteLanding({super.key, required this.onBook});

  final VoidCallback onBook;

  @override
  State<WebsiteLanding> createState() => _WebsiteLandingState();
}

class _WebsiteLandingState extends State<WebsiteLanding> {
  bool _priceBar = false;

  /// Owner 2026-12-30: the sticky top hides while scrolling down and comes
  /// back on scrolling up or near the top.
  bool _topBar = true;

  /// Closer to the top than this, the sticky top always shows.
  static const _topBarNearTop = 80.0;

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    final pixels = n.metrics.pixels;
    final show = pixels >= LandingPriceBar.showAfter;
    var top = _topBar;
    if (pixels < _topBarNearTop) {
      top = true;
    } else if (n is UserScrollNotification) {
      // Only the visitor's own scrolling: the viewport grows as the top
      // hides, and a clamp at the end must not bring it back.
      if (n.direction == ScrollDirection.reverse) top = false;
      if (n.direction == ScrollDirection.forward) top = true;
    }
    if (show != _priceBar || top != _topBar) {
      setState(() {
        _priceBar = show;
        _topBar = top;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final onBook = widget.onBook;
    final page = Column(
      children: [
        ClipRect(
          child: AnimatedAlign(
            alignment: Alignment.bottomCenter,
            heightFactor: _topBar ? 1 : 0,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            child: LandingTopBar(onBook: onBook),
          ),
        ),
        Expanded(
          // The design page shows no scrollbar of its own.
          child: Stack(
            children: [
              NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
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
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: LandingPriceBar(visible: _priceBar, onBook: onBook),
              ),
            ],
          ),
        ),
      ],
    );
    return Material(
      color: Lc.white,
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth;
          // Owner 2026-12-30: on a phone wider than the 390 px design the
          // page grows to the full screen width, with the same proportions,
          // so no white strip is left at the sides.
          if (width > landingWidth &&
              width <= landingPhoneMaxWidth &&
              box.hasBoundedHeight) {
            final scale = width / landingWidth;
            return FittedBox(
              fit: BoxFit.fill,
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: landingWidth,
                height: box.maxHeight / scale,
                child: page,
              ),
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: landingWidth),
              child: page,
            ),
          );
        },
      ),
    );
  }
}
