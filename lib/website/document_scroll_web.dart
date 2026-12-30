import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;

import 'package:movera_rider/core/web/web_standalone.dart';
import 'package:movera_rider/website/document_scroll.dart';
import 'package:web/web.dart' as web;

DocumentScroll platformDocumentScroll() => _BrowserDocumentScroll();

const _rootClass = 'movera-doc-scroll';
const _styleId = 'movera-doc-scroll-style';

/// While html has [_rootClass]: the body scrolls (Flutter makes it fixed
/// and overflow hidden), the Flutter view stays fixed on screen, and a
/// vertical swipe on it scrolls the document (Flutter sets touch-action:
/// none). Taps still reach Flutter; a swipe sends it pointercancel.
const _css =
    '''
html.$_rootClass, html.$_rootClass body {
  height: auto !important;
  overscroll-behavior: auto !important;
}
html.$_rootClass {
  overflow-x: hidden !important;
  overflow-y: auto !important;
}
html.$_rootClass body {
  position: static !important;
  overflow: visible !important;
  touch-action: pan-y !important;
}
html.$_rootClass flutter-view {
  position: fixed !important;
  top: 0 !important;
  left: 0 !important;
}
html.$_rootClass flutter-view, html.$_rootClass flutter-view * {
  touch-action: pan-y !important;
}
#movera-doc-spacer {
  display: block;
  width: 1px;
  visibility: hidden;
  pointer-events: none;
}
''';

class _BrowserDocumentScroll implements DocumentScroll {
  _BrowserDocumentScroll() {
    if (web.document.getElementById(_styleId) == null) {
      final style = web.document.createElement('style') as web.HTMLStyleElement
        ..id = _styleId
        ..textContent = _css;
      web.document.head?.append(style);
    }
    _spacer = web.document.createElement('div') as web.HTMLDivElement
      ..id = 'movera-doc-spacer'
      ..setAttribute('aria-hidden', 'true');
    web.document.body?.append(_spacer);
    web.document.documentElement?.classList.add(_rootClass);
    _setViewportFitCover(true);
    _subscriptions.add(
      web.EventStreamProvider<web.Event>(
        'resize',
      ).forTarget(web.window).listen((_) => _layout()),
    );
    _layout();
  }

  late final web.HTMLDivElement _spacer;
  final List<StreamSubscription<web.Event>> _subscriptions = [];
  double _range = 0;
  String? _viewportBefore;

  @override
  bool get active => true;

  @override
  set scrollRange(double cssPixels) {
    final range = math.max(0.0, cssPixels);
    if ((range - _range).abs() < .5) return;
    _range = range;
    _layout();
  }

  void _layout() {
    _spacer.style.height = '${web.window.innerHeight + _range}px';
  }

  @override
  void listen(void Function(double cssPixels) onScroll) {
    _subscriptions.add(
      web.EventStreamProvider<web.Event>(
        'scroll',
      ).forTarget(web.window).listen((_) => onScroll(web.window.scrollY)),
    );
  }

  @override
  void scrollTo(double cssPixels) {
    web.window.scrollTo(
      web.ScrollToOptions(top: cssPixels, behavior: 'smooth'),
    );
  }

  /// The full-width "Se priser" bar sits at the very bottom, so the page
  /// covers the whole screen and pays the home line back with
  /// env(safe-area-inset-bottom) (SafeAreaFromPage). Not in the installed
  /// app: web/index.html explains why it has no viewport-fit=cover there.
  void _setViewportFitCover(bool on) {
    if (on && isInstalledWebApp()) return;
    final meta =
        web.document.querySelector('meta[name="viewport"]')
            as web.HTMLMetaElement?;
    if (meta == null) return;
    if (on) {
      _viewportBefore = meta.content;
      if (!meta.content.contains('viewport-fit')) {
        meta.content = '${meta.content}, viewport-fit=cover';
      }
    } else if (_viewportBefore != null) {
      meta.content = _viewportBefore!;
    } else {
      return;
    }
    // SafeAreaFromPage and the engine read the new insets on resize.
    web.window.dispatchEvent(web.Event('resize'));
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
    _spacer.remove();
    web.document.documentElement?.classList.remove(_rootClass);
    web.window.scrollTo(0.toJS, 0);
    _setViewportFitCover(false);
  }
}
