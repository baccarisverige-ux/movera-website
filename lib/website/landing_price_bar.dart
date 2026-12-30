import 'package:flutter/widgets.dart';
import 'package:movera_rider/website/landing_style.dart';

/// Owner 2026-12-30: a "Se priser" button fixed at the bottom. It slides up
/// once the page is scrolled down about 700 px and hides again near the top.
/// Full width at the very bottom, above the phone's home line.
class LandingPriceBar extends StatelessWidget {
  const LandingPriceBar({
    super.key,
    required this.visible,
    required this.onBook,
  });

  /// Scrolled this far, the button shows.
  static const showAfter = 700.0;

  final bool visible;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) => AnimatedSlide(
    offset: visible ? Offset.zero : const Offset(0, 1.2),
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
    child: IgnorePointer(
      ignoring: !visible,
      child: LandingTap(
        label: 'Se priser',
        onTap: onBook,
        child: Container(
          height: 54 + MediaQuery.paddingOf(context).bottom,
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom,
          ),
          decoration: const BoxDecoration(
            color: Lc.navy,
            boxShadow: [
              BoxShadow(
                color: Color(0x330B1220),
                offset: Offset(0, 10),
                blurRadius: 30,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Se priser',
                style: inter(16, weight: FontWeight.w600, color: Lc.white),
              ),
              const SizedBox(width: 10),
              svgIcon(Icons24.seeArrow, 18),
            ],
          ),
        ),
      ),
    ),
  );
}
