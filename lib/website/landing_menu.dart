import 'package:flutter/widgets.dart';
import 'package:movera_rider/website/landing_style.dart';

/// Where the menu's links lead: a widget of the page, and how far down it
/// (as a share of its height) the part's heading starts.
class LandingAnchors {
  /// The hero's two address fields (the "Boka din resa" block is gone).
  final booking = GlobalKey(debugLabel: 'booking');
  final about = GlobalKey(debugLabel: 'about');
  final plan = GlobalKey(debugLabel: 'plan');
  final footTop = GlobalKey(debugLabel: 'footTop');
  final help = GlobalKey(debugLabel: 'help');

  /// The menu's links, in order, with the page's own words.
  late final List<LandingLink> links = [
    LandingLink('Boka resa', booking),
    // The green "Om oss" part of the about picture.
    LandingLink('Om oss', about, .613),
    LandingLink('Planera din resa', plan),
    LandingLink('Kör med Movera', footTop),
    // The second half of the same picture.
    LandingLink('Movera för företag', footTop, .548),
    // "Behöver du hjälp?" in the help picture.
    LandingLink('Hjälp', help, .31),
  ];
}

class LandingLink {
  const LandingLink(this.label, this.key, [this.share = 0]);

  final String label;
  final GlobalKey key;
  final double share;
}

/// Owner 2026-12-30: "Meny" opens a clean white panel with links to the
/// page's parts and "Logga in" at the bottom.
class LandingMenu extends StatelessWidget {
  const LandingMenu({
    super.key,
    required this.open,
    required this.links,
    required this.onLink,
    required this.onSignIn,
    required this.onClose,
  });

  final bool open;
  final List<LandingLink> links;
  final ValueChanged<LandingLink> onLink;
  final VoidCallback onSignIn;
  final VoidCallback onClose;

  static const _line = Color(0xFFE3E6EC);
  static const _duration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !open,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: onClose,
              child: AnimatedOpacity(
                opacity: open ? 1 : 0,
                duration: _duration,
                child: const ColoredBox(color: Color(0x660B1220)),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: AnimatedSlide(
              offset: open ? Offset.zero : const Offset(0, -1.2),
              duration: _duration,
              curve: Curves.easeOutCubic,
              child: Container(
                decoration: const BoxDecoration(
                  color: Lc.white,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x260B1220),
                      offset: Offset(0, 12),
                      blurRadius: 30,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 68,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: _line)),
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Movera',
                            style: inter(
                              22,
                              weight: FontWeight.w800,
                              letterSpacing: -.5,
                            ),
                          ),
                          const Spacer(),
                          LandingTap(
                            label: 'Stäng',
                            onTap: onClose,
                            child: Container(
                              width: 38,
                              height: 32,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: _line, width: 1.2),
                              ),
                              alignment: Alignment.center,
                              child: svgIcon(Icons24.close, 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (final link in links)
                      LandingTap(
                        label: link.label,
                        onTap: () => onLink(link),
                        child: Container(
                          height: 56,
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: const BoxDecoration(
                            border: Border(bottom: BorderSide(color: _line)),
                          ),
                          child: Row(
                            children: [
                              Text(
                                link.label,
                                style: inter(17, weight: FontWeight.w500),
                              ),
                              const Spacer(),
                              svgIcon(Icons24.chevronRight, 16),
                            ],
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                      child: LandingTap(
                        label: 'Logga in',
                        onTap: onSignIn,
                        child: Container(
                          height: 50,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Lc.navy, width: 1.4),
                          ),
                          child: Text(
                            'Logga in',
                            style: inter(16, weight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
