import 'package:homeplus_express/util/app_constants.dart';

/// Outcome of the Smartro pay page, read from the backend's deep link
/// `homeplus-express://pay-result?moid=…&orderNo=…&status=…` (payment-service PublicReturnController).
enum PayOutcome { approved, failed, pending, stopped, expired, unknown }

class PayResult {
  final PayOutcome outcome;
  final String? orderNo;
  const PayResult(this.outcome, {this.orderNo});

  static const String host = 'pay-result';

  /// Null when [url] is not the pay-result deep link.
  static PayResult? tryParse(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        uri.scheme != AppConstants.appScheme ||
        uri.host != host) {
      return null;
    }
    final outcome = switch (uri.queryParameters['status']) {
      'APPROVED' => PayOutcome.approved,
      'FAILED' => PayOutcome.failed,
      'PENDING' => PayOutcome.pending,
      'STOPPED' => PayOutcome.stopped,
      'EXPIRED' => PayOutcome.expired,
      _ => PayOutcome.unknown,
    };
    return PayResult(outcome, orderNo: uri.queryParameters['orderNo']);
  }
}
