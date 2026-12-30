import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:movera_rider/website/document_scroll.dart';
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

  /// In the browser the document scrolls and the page follows it
  /// (see [DocumentScroll]); elsewhere the page scrolls itself.
  final DocumentScroll _document = createDocumentScroll();
  final ScrollController _scroll = ScrollController();

  /// CSS pixels per page pixel, and the page's height in page pixels
  /// (both from the last layout).
  double _scale = 1;
  double _pageHeight = 0;
  double _lastDocumentY = 0;

  /// A document scroll smaller than this (CSS pixels) keeps the top as it is.
  static const _directionSlop = 4.0;

  @override
  void initState() {
    super.initState();
    _document.listen(_onDocumentScroll);
  }

  @override
  void dispose() {
    _document.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _apply(double pixels, {bool? down}) {
    final show = pixels >= LandingPriceBar.showAfter;
    var top = _topBar;
    if (pixels < _topBarNearTop) {
      top = true;
    } else if (down != null) {
      top = !down;
    }
    if (show != _priceBar || top != _topBar) {
      setState(() {
        _priceBar = show;
        _topBar = top;
      });
    }
  }

  void _onDocumentScroll(double y) {
    if (!mounted || !_scroll.hasClients) return;
    final position = _scroll.position;
    final target = (y / _scale).clamp(0.0, position.maxScrollExtent);
    if (target != position.pixels) _scroll.jumpTo(target);
    final delta = y - _lastDocumentY;
    bool? down;
    if (delta.abs() >= _directionSlop) {
      down = delta > 0;
      _lastDocumentY = y;
    }
    _apply(y / _scale, down: down);
  }

  /// The document scrolls as far as the page can with the top hidden, so
  /// its length stays the same while the top slides away and back.
  void _updateDocumentRange(ScrollMetrics metrics) {
    if (!_document.active || _pageHeight <= 0) return;
    final content = metrics.maxScrollExtent + metrics.viewportDimension;
    _document.scrollRange = (content - _pageHeight) * _scale;
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    _updateDocumentRange(n.metrics);
    if (_document.active) {
      // The document scroll handler decides the top; this keeps the price
      // bar right when the page moves for any other reason.
      _apply(n.metrics.pixels);
      return false;
    }
    bool? down;
    if (n is UserScrollNotification) {
      // Only the visitor's own scrolling: the viewport grows as the top
      // hides, and a clamp at the end must not bring it back.
      if (n.direction == ScrollDirection.reverse) down = true;
      if (n.direction == ScrollDirection.forward) down = false;
    }
    _apply(n.metrics.pixels, down: down);
    return false;
  }

  void _afterLayout() {
    if (!_document.active) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) {
        _updateDocumentRange(_scroll.position);
      }
    });
  }

  bool _onMetrics(ScrollMetricsNotification n) {
    if (n.depth == 0) _updateDocumentRange(n.metrics);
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
              NotificationListener<ScrollMetricsNotification>(
                onNotification: _onMetrics,
                child: NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(
                      context,
                    ).copyWith(scrollbars: false),
                    child: SingleChildScrollView(
                      controller: _scroll,
                      // In the browser the document takes the swipes and the
                      // wheel; the page only follows it.
                      physics: _document.active
                          ? const NeverScrollableScrollPhysics()
                          : null,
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
            _scale = scale;
            _pageHeight = box.maxHeight / scale;
            _afterLayout();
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
          _scale = 1;
          _pageHeight = box.maxHeight;
          _afterLayout();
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
