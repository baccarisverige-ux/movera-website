import 'package:movera_rider/website/document_scroll.dart';

/// Store apps and tests: the page scrolls inside Flutter.
DocumentScroll platformDocumentScroll() => _None();

class _None implements DocumentScroll {
  @override
  bool get active => false;

  @override
  set scrollRange(double cssPixels) {}

  @override
  void listen(void Function(double cssPixels) onScroll) {}

  @override
  void scrollTo(double cssPixels) {}

  @override
  void dispose() {}
}
