import 'package:url_launcher/url_launcher.dart';

import '../../features/subscriptions/data/subscription_models.dart';

/// Outcome of handing the user to the payment provider. It never means "paid": the payment
/// status always comes from the API, which only marks a payment as succeeded after the
/// provider's verified webhook.
enum PaymentLaunch {
  /// The provider's payment page was opened; wait for its confirmation.
  openedCheckout,

  /// Nothing to open (the provider confirms asynchronously); poll the status.
  awaitingProvider,

  /// The checkout page could not be opened.
  failedToOpen,
}

/// Payment provider port. A real Azerbaijan-compatible gateway (card acquirer with a hosted
/// payment page) plugs in by returning a `checkoutUrl` from the API; [HostedCheckoutGateway]
/// opens it. No provider is hard-coded in the app.
abstract interface class PaymentGateway {
  Future<PaymentLaunch> start(Payment payment);
}

class HostedCheckoutGateway implements PaymentGateway {
  const HostedCheckoutGateway({this.launcher = _launch});

  final Future<bool> Function(Uri) launcher;

  static Future<bool> _launch(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);

  @override
  Future<PaymentLaunch> start(Payment payment) async {
    final url = payment.checkoutUrl;
    if (url == null || url.isEmpty) return PaymentLaunch.awaitingProvider;
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') return PaymentLaunch.failedToOpen;
    return await launcher(uri) ? PaymentLaunch.openedCheckout : PaymentLaunch.failedToOpen;
  }
}
