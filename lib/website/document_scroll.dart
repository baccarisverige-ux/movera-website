import 'package:movera_rider/website/document_scroll_io.dart'
    if (dart.library.js_interop) 'package:movera_rider/website/document_scroll_web.dart';

/// Owner 2026-12-30: on a phone the browser's own address bar should shrink
/// while the visitor scrolls the website page down. Phone browsers do that
/// only when the real web document scrolls, and a Flutter page scrolls
/// inside its canvas. In the browser the landing page therefore makes the
/// document as tall as the page (a hidden spacer), keeps the Flutter view
/// fixed on screen and follows the document's scroll position.
abstract class DocumentScroll {
  /// False off the web: the page scrolls inside Flutter as before.
  bool get active;

  /// How far the document can scroll, in CSS pixels.
  set scrollRange(double cssPixels);

  /// Calls [onScroll] with the document's scroll position in CSS pixels.
  void listen(void Function(double cssPixels) onScroll);

  /// Scrolls the document smoothly to [cssPixels].
  void scrollTo(double cssPixels);

  /// Gives the page back to the app: normal fixed body, no spacer.
  void dispose();
}

DocumentScroll createDocumentScroll() => platformDocumentScroll();
