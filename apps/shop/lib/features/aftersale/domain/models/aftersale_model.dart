import 'package:homeplus_express/helper/json_helper.dart';

/// Return or exchange.
enum AftersaleKind {
  ret('return'),
  exchange('exchange');

  /// Route parameter value.
  final String param;
  const AftersaleKind(this.param);

  static AftersaleKind fromParam(String? p) =>
      p == exchange.param ? exchange : ret;

  String get titleKey => this == ret ? 'as_return_title' : 'as_exchange_title';
}

/// EReturnReason. CHANGE_OF_MIND pays the pick-up fee on a return and is refused for an exchange (EXC_001).
enum AftersaleReason {
  changeOfMind('CHANGE_OF_MIND'),
  defect('DEFECT'),
  wrongItem('WRONG_ITEM');

  final String apiValue;
  const AftersaleReason(this.apiValue);

  String get labelKey => 'as_reason_${apiValue.toLowerCase()}';

  static List<AftersaleReason> allowedFor(AftersaleKind kind) =>
      kind == AftersaleKind.exchange
      ? const [defect, wrongItem]
      : AftersaleReason.values;
}

/// Return statuses (EReturnStatus) and exchange statuses (EExchangeStatus) share one label set.
class AftersaleStatus {
  static const List<String> values = [
    'REQUESTED',
    'APPROVED',
    'REJECTED',
    'COMPLETED',
    'RECEIVED',
    'DISPATCHED',
    'DELIVERY_FAILED',
    'CONVERTED',
  ];

  static String? labelKey(String? status) =>
      values.contains(status) ? 'as_st_${status!.toLowerCase()}' : null;

  static String? reasonKey(String? reason) {
    for (final r in AftersaleReason.values) {
      if (r.apiValue == reason) return r.labelKey;
    }
    return null;
  }
}

/// ReturnDtos.LineDto / ExchangeDtos.LineDto (exchange lines have no prices).
class AftersaleLineModel {
  final String? itemId;
  final String? name;
  final int quantity;
  final Object? unitPrice;
  final Object? share;

  const AftersaleLineModel({
    this.itemId,
    this.name,
    this.quantity = 0,
    this.unitPrice,
    this.share,
  });

  factory AftersaleLineModel.fromJson(Map<String, dynamic> json) =>
      AftersaleLineModel(
        itemId: JsonHelper.toStr(json['itemId']),
        name: JsonHelper.toStr(json['name']),
        quantity: JsonHelper.toInt(json['quantity']) ?? 0,
        unitPrice: json['unitPrice'],
        share: json['share'],
      );
}

/// One return or exchange request of an order (ReturnDtos.ReturnDto / ExchangeDtos.ExchangeDto). The refund fields are
/// null on an exchange.
class AftersaleRequestModel {
  final AftersaleKind kind;
  final String? id;

  /// returnNo or exchangeNo.
  final String? number;
  final String? status;
  final String? reason;
  final String? note;
  final String? rejectNote;
  final Object? goodsAmount;
  final Object? pickupFee;
  final Object? refundAmount;
  final int pointsBack;
  final String? createdDate;
  final List<AftersaleLineModel> lines;

  const AftersaleRequestModel({
    required this.kind,
    this.id,
    this.number,
    this.status,
    this.reason,
    this.note,
    this.rejectNote,
    this.goodsAmount,
    this.pickupFee,
    this.refundAmount,
    this.pointsBack = 0,
    this.createdDate,
    this.lines = const [],
  });

  factory AftersaleRequestModel.fromJson(
    AftersaleKind kind,
    Map<String, dynamic> json,
  ) => AftersaleRequestModel(
    kind: kind,
    id: JsonHelper.toStr(json['id']),
    number: JsonHelper.toStr(
      kind == AftersaleKind.ret ? json['returnNo'] : json['exchangeNo'],
    ),
    status: JsonHelper.toStr(json['status']),
    reason: JsonHelper.toStr(json['reason']),
    note: JsonHelper.toStr(json['note']),
    rejectNote: JsonHelper.toStr(json['rejectNote']),
    goodsAmount: json['goodsAmount'],
    pickupFee: json['pickupFee'],
    refundAmount: json['refundAmount'],
    pointsBack: JsonHelper.toInt(json['pointsBack']) ?? 0,
    createdDate: JsonHelper.toStr(json['createdDate']),
    lines: JsonHelper.toList(json['lines'], AftersaleLineModel.fromJson),
  );

  static List<AftersaleRequestModel> listFromJson(
    AftersaleKind kind,
    Object? raw,
  ) => JsonHelper.toList(raw, (j) => AftersaleRequestModel.fromJson(kind, j));
}

/// POST …/returns or …/exchanges (RequestForm): reason, optional note (≤ 500), 1–100 lines {itemId, quantity}.
class AftersaleRequestBody {
  final AftersaleReason reason;
  final String? note;

  /// itemId → quantity (> 0).
  final Map<String, int> lines;

  const AftersaleRequestBody({
    required this.reason,
    this.note,
    required this.lines,
  });

  Map<String, dynamic> toJson() {
    final n = note?.trim();
    return {
      'reason': reason.apiValue,
      'note': n == null || n.isEmpty ? null : n,
      'lines': [
        for (final e in lines.entries)
          {'itemId': JsonHelper.idToJson(e.key), 'quantity': e.value},
      ],
    };
  }
}
