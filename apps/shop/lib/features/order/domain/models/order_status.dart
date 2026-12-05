/// Labels and rules of the order / delivery statuses (old app lib/order-status.ts).
class OrderStatus {
  static const String pendingPayment = 'PENDING_PAYMENT';
  static const String paid = 'PAID';
  static const String paymentFailed = 'PAYMENT_FAILED';
  static const String delivered = 'DELIVERED';

  static const List<String> orderStatuses = [
    'PENDING_PAYMENT',
    'PAID',
    'PAYMENT_FAILED',
    'CANCELLED',
    'EXPIRED',
    'REFUNDED',
  ];
  static const List<String> deliveryStatuses = [
    'READY',
    'ASSIGNED',
    'PICKED_UP',
    'DELIVERED',
    'CANCELLED',
  ];

  /// Translation key of an order status; unknown values fall back to the raw text.
  static String? orderKey(String? status) => orderStatuses.contains(status)
      ? 'ord_status_${status!.toLowerCase()}'
      : null;

  static String? deliveryKey(String? status) =>
      deliveryStatuses.contains(status)
      ? 'delivery_status_${status!.toLowerCase()}'
      : null;

  /// The customer can cancel only before payment (ORD_017 otherwise). A paid order's self-cancel is AP-05.
  static bool canCancel(String? status) =>
      status == pendingPayment || status == paymentFailed;

  static bool canPay(String? status) => status == pendingPayment;
}
