import 'package:flutter/widgets.dart';
import 'package:movera_rider/features/ride_booking/presentation/ride_restore_gate.dart';
import 'package:movera_rider/website/landing_page.dart';

/// The website's first screen: the landing page. Its booking buttons open the
/// app as it is (the same start the rider app has: sign in, then Home and the
/// booking flow).
class WebsiteEntry extends StatefulWidget {
  const WebsiteEntry({super.key});

  @override
  State<WebsiteEntry> createState() => _WebsiteEntryState();
}

class _WebsiteEntryState extends State<WebsiteEntry> {
  bool _booking = false;

  void _book() {
    if (!_booking) setState(() => _booking = true);
  }

  @override
  Widget build(BuildContext context) => _booking
      ? RideRestoreGate(key: RideRestoreGate.gateKey)
      : WebsiteLanding(onBook: _book);
}
