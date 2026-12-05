/// Labels and rules of the order / delivery statuses (old app lib/order-status.ts).
class OrderStatus {
  static const String pendingPayment = 'PENDING_PAYMENT';
  static const String paid = 'PAID';
  static const String paymentFailed = 'PAYMENT_FAILED';
  static const String refunded = 'REFUNDED';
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

  static const String ready = 'READY';
  static const int cancelReasonMax = 150;

  /// The customer can cancel before payment, and a paid order while its delivery is still READY or not created
  /// yet (AP-05, refunded). Once a rider is assigned the backend answers ORD_031: only the store / CS can cancel.
  static bool canCancel(String? status, {String? deliveryStatus}) =>
      status == pendingPayment ||
      status == paymentFailed ||
      isRefundCancel(status, deliveryStatus: deliveryStatus);

  /// Cancelling now refunds the payment.
  static bool isRefundCancel(String? status, {String? deliveryStatus}) =>
      status == paid && (deliveryStatus == null || deliveryStatus == ready);

  static bool canPay(String? status) => status == pendingPayment;

  /// A receipt exists for a PAID (purchase) or REFUNDED (cancel) order; others answer MYP_011.
  static bool hasReceipt(String? status) =>
      status == paid || status == refunded;
}
