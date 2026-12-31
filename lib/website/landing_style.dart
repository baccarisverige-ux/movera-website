import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Colours, type and pictures of the website first page, taken from
/// design/approved-page.html (390 px mobile).
abstract final class Lc {
  static const white = Color(0xFFFFFFFF);
  static const green = Color(0xFF15803D);
  static const navy = Color(0xFF0B1220);
  static const mint = Color(0xFFDCFCE7);
  static const blue = Color(0xFF3573D5);
  static const greenBright = Color(0xFF22A355);
  static const deepGreen = Color(0xFF07140D);
  static const deepCard = Color(0xFF0B0F0E);
  static const footer = Color(0xFF0A170F);
}

/// The page is drawn for this width (design body width).
const double landingWidth = 390;

/// Up to this screen width (phones) the page is scaled to fill the screen;
/// wider screens show it at [landingWidth] in the middle.
const double landingPhoneMaxWidth = 500;

/// Inter text with CSS-like line height (leading split above and below).
TextStyle inter(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = Lc.navy,
  double? height,
  double letterSpacing = 0,
}) => TextStyle(
  fontFamily: 'Inter',
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
  letterSpacing: letterSpacing,
  leadingDistribution: TextLeadingDistribution.even,
  decoration: TextDecoration.none,
);

/// The serif titles of the design (Caladea).
TextStyle serif(double size, {double? height, double letterSpacing = 0}) =>
    TextStyle(
      fontFamily: 'Caladea',
      fontSize: size,
      fontWeight: FontWeight.w400,
      color: Lc.navy,
      height: height,
      letterSpacing: letterSpacing,
      leadingDistribution: TextLeadingDistribution.even,
      decoration: TextDecoration.none,
    );

/// A picture from assets/website with its pixel size, so the page keeps its
/// height while the picture loads.
class LandingPicture {
  const LandingPicture(this.name, this.width, this.height, {this.type = 'png'});

  final String name;
  final double width;
  final double height;

  /// The file type: png, or webp for the map.
  final String type;

  String get asset => 'assets/website/$name.$type';
  double get ratio => width / height;
}

abstract final class Pics {
  /// Real Paris map (IGN BD TOPO, Licence Ouverte 2.0), the first screen's
  /// top 390 x 520 at 3x, made with design/real-map/.
  static const map = LandingPicture('paris_map', 1170, 1560, type: 'webp');
  static const car = LandingPicture('car_ai', 423, 923);
  static const phones = LandingPicture('phones_ai', 1664, 2404);
  static const about = LandingPicture('about_nophone', 780, 3108);
  static const phone = LandingPicture('phone_new', 920, 1785);
  static const plan = LandingPicture('plan_ai5', 780, 3280);
  static const dlPhoto = LandingPicture('dl_photo', 780, 985);
  static const dlLow = LandingPicture('dl_low', 780, 1679);
  static const boxes = LandingPicture('boxes_c', 1061, 742);
  static const points = LandingPicture('points_s', 1210, 230);
  static const footTop = LandingPicture('foot_top', 768, 2769);
  static const help = LandingPicture('help_ai3', 1024, 3938);
}

/// A picture at the full width it is given, at its own aspect ratio.
class WidePicture extends StatelessWidget {
  const WidePicture(this.picture, {super.key, this.visible = true});

  final LandingPicture picture;

  /// False keeps only the picture's place.
  final bool visible;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: picture.ratio,
    child: !visible
        ? null
        : Image.asset(
            picture.asset,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
          ),
  );
}

/// An inline SVG icon of the design.
Widget svgIcon(String svg, double width, [double? height]) =>
    SvgPicture.string(svg, width: width, height: height ?? width);

abstract final class Icons24 {
  static const close =
      '<svg viewBox="0 0 24 24" fill="none" stroke="#0B1220" stroke-width="1.8" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg>';
  static const chevronRight =
      '<svg viewBox="0 0 24 24" fill="none" stroke="#94A3B8" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg>';
  static const downloadGreen =
      '<svg viewBox="0 0 24 24" fill="none" stroke="#15803D" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3.5v12M7 10.5l5 5 5-5M4 15.5v3.5a1 1 0 001 1h14a1 1 0 001-1v-3.5"/></svg>';
  static const chevron =
      '<svg viewBox="0 0 24 24" fill="none" stroke="#475569" stroke-width="2.4"><path d="M6 9l6 6 6-6"/></svg>';
  static const download =
      '<svg viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.2" stroke-linecap="round"><path d="M12 4v11M7 10l5 5 5-5M4 16v3a1 1 0 001 1h14a1 1 0 001-1v-3"/></svg>';
  static const goArrow =
      '<svg viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.4" stroke-linecap="round"><path d="M5 12h14M13 6l6 6-6 6"/></svg>';
  static const navigate =
      '<svg viewBox="0 0 24 24" fill="#15803D"><path d="M21 3L3 10.5l7.5 3 3 7.5z"/></svg>';
  static const seeArrow =
      '<svg viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2"><path d="M4 12h16M14 6l6 6-6 6"/></svg>';
  static const instagram =
      '<svg viewBox="0 0 24 24" fill="none" stroke="#E8EFEA" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="18" height="18" rx="5"/><circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r=".8" fill="#E8EFEA"/></svg>';
  static const facebook =
      '<svg viewBox="0 0 24 24" fill="none" stroke="#E8EFEA" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M14 8h3V4h-3a4 4 0 00-4 4v3H7v4h3v6h4v-6h3l1-4h-4V8z"/></svg>';
  static const linkedin =
      '<svg viewBox="0 0 24 24" fill="none" stroke="#E8EFEA" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="18" height="18" rx="3"/><path d="M8 10v7M8 7v.01M12 17v-4a2 2 0 014 0v4M12 10v7"/></svg>';
  static const tiktok =
      '<svg viewBox="0 0 24 24" fill="none" stroke="#E8EFEA" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M15 3c.4 2.6 2 4 4.5 4.2v3.3A8 8 0 0115 9v6.5A5.5 5.5 0 119.5 10v3.3A2.3 2.3 0 1012 15.5V3z"/></svg>';
  static const globe =
      '<svg viewBox="0 0 24 24" fill="none" stroke="#E8EFEA" stroke-width="1.7"><circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3a14 14 0 010 18M12 3a14 14 0 000 18"/></svg>';
  static const pin =
      '<svg viewBox="0 0 24 24" fill="#22A355"><path d="M12 2a7 7 0 00-7 7c0 5 7 13 7 13s7-8 7-13a7 7 0 00-7-7zm0 9.5A2.5 2.5 0 1112 6.5a2.5 2.5 0 010 5z"/></svg>';
  static const apple =
      '<svg viewBox="0 0 24 24" fill="#fff"><path d="M16.4 12.6c0-2.4 2-3.5 2-3.6-1.1-1.6-2.8-1.8-3.4-1.8-1.4-.1-2.8.9-3.5.9s-1.9-.9-3.1-.8A4.6 4.6 0 004.5 9.6c-1.7 2.9-.4 7.2 1.2 9.5.8 1.1 1.7 2.4 2.9 2.4 1.2-.1 1.6-.8 3-.8s1.8.8 3.1.7c1.3 0 2.1-1.1 2.8-2.3a9.8 9.8 0 001.3-2.6 4 4 0 01-2.4-3.9zM14.1 5.5A3.9 3.9 0 0015 2.7a4 4 0 00-2.6 1.3 3.7 3.7 0 00-.9 2.7 3.3 3.3 0 002.6-1.2z"/></svg>';
  static const play =
      '<svg viewBox="0 0 24 24"><path fill="#34A853" d="M3.6 2.3l10 9.7-10 9.7a1.6 1.6 0 01-.6-1.3V3.6c0-.5.2-1 .6-1.3z"/><path fill="#FBBC04" d="M17 8.6l-3.4 3.4L17 15.4l3.6-2a1.6 1.6 0 000-2.8z"/><path fill="#4285F4" d="M3.6 2.3L13.6 12 17 8.6 5.4 2a1.6 1.6 0 00-1.8.3z"/><path fill="#EA4335" d="M13.6 12l-10 9.7c.5.4 1.2.5 1.8.2L17 15.4z"/></svg>';
}

/// A tap target that leads into the booking flow (hand cursor on the web).
class LandingTap extends StatelessWidget {
  const LandingTap({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
  });

  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: child,
      ),
    ),
  );
}
