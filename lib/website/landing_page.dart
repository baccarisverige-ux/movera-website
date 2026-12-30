import 'package:flutter/material.dart';
import 'package:movera_rider/website/document_scroll.dart';
import 'package:movera_rider/website/landing_footer.dart';
import 'package:movera_rider/website/landing_hero.dart';
import 'package:movera_rider/website/landing_menu.dart';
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

  /// Owner 2026-12-30 (new top): the top stays on screen; once the page
  /// is scrolled it gets a soft shadow.
  bool _scrolled = false;

  /// "Meny": the links sheet over the page.
  bool _menuOpen = false;
  final LandingAnchors _anchors = LandingAnchors();
  final GlobalKey _content = GlobalKey(debugLabel: 'content');

  /// In the browser the document scrolls and the page follows it
  /// (see [DocumentScroll]); elsewhere the page scrolls itself.
  final DocumentScroll _document = createDocumentScroll();
  final ScrollController _scroll = ScrollController();

  /// CSS pixels per page pixel, and the page's height in page pixels
  /// (both from the last layout).
  double _scale = 1;
  double _pageHeight = 0;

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

  void _apply(double pixels) {
    final show = pixels >= LandingPriceBar.showAfter;
    final scrolled = pixels > .5;
    if (show != _priceBar || scrolled != _scrolled) {
      setState(() {
        _priceBar = show;
        _scrolled = scrolled;
      });
    }
  }

  void _onDocumentScroll(double y) {
    if (!mounted || !_scroll.hasClients) return;
    final position = _scroll.position;
    final target = (y / _scale).clamp(0.0, position.maxScrollExtent);
    if (target != position.pixels) _scroll.jumpTo(target);
    _apply(target);
  }

  /// The document scrolls exactly as far as the page can.
  void _updateDocumentRange(ScrollMetrics metrics) {
    if (!_document.active || _pageHeight <= 0) return;
    final content = metrics.maxScrollExtent + metrics.viewportDimension;
    _document.scrollRange = (content - _pageHeight) * _scale;
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    _updateDocumentRange(n.metrics);
    _apply(n.metrics.pixels);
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

  void _setMenu(bool open) {
    if (open != _menuOpen) setState(() => _menuOpen = open);
  }

  /// Closes the menu and scrolls so the part's heading sits just under
  /// the top.
  void _goTo(LandingLink link) {
    _setMenu(false);
    final target = link.key.currentContext?.findRenderObject();
    final content = _content.currentContext?.findRenderObject();
    if (target is! RenderBox || content is! RenderBox || !_scroll.hasClients) {
      return;
    }
    final y =
        target.localToGlobal(Offset.zero, ancestor: content).dy +
        target.size.height * link.share -
        LandingTopBar.height;
    final offset = y.clamp(0.0, _scroll.position.maxScrollExtent);
    if (_document.active) {
      _document.scrollTo(offset * _scale);
    } else {
      _scroll.animateTo(
        offset,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _signIn() {
    _setMenu(false);
    widget.onBook();
  }

  bool _onMetrics(ScrollMetricsNotification n) {
    if (n.depth == 0) _updateDocumentRange(n.metrics);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final onBook = widget.onBook;
    // The page scrolls under the top, which stays on screen.
    final page = Stack(
      children: [
        Positioned.fill(
          child: NotificationListener<ScrollMetricsNotification>(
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
                    key: _content,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: LandingTopBar.height),
                      // "Senare" opens the app like "Nu": Home's own Later flow
                      // cannot be started from the website yet.
                      LandingHero(onBook: onBook, onLater: onBook),
                      KeyedSubtree(
                        key: _anchors.booking,
                        child: LandingBooking(onBook: onBook),
                      ),
                      const LandingIntro(),
                      const WidePicture(Pics.phones),
                      const SizedBox(height: 28),
                      LandingDarkCard(onBook: onBook, anchors: _anchors),
                      const SizedBox(height: 40),
                      LandingPictures(anchors: _anchors),
                      const LandingFooter(),
                    ],
                  ),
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
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: LandingTopBar(
            onBook: onBook,
            onMenu: () => _setMenu(true),
            scrolled: _scrolled,
          ),
        ),
        Positioned.fill(
          child: LandingMenu(
            open: _menuOpen,
            links: _anchors.links,
            onLink: _goTo,
            onSignIn: _signIn,
            onClose: () => _setMenu(false),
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
