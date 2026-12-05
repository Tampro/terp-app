import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/helper/json_helper.dart';

/// 홈플ONE grades, lowest first (order-service EGrade).
class Grade {
  static const List<String> values = ['FAMILY', 'SILVER', 'GOLD', 'VIP'];

  /// Translation key of a grade; null for an unknown value.
  static String? labelKey(String? grade) =>
      values.contains(grade) ? 'grade_${grade!.toLowerCase()}' : null;
}

/// GradeDtos.ThresholdDto: spend (won) and delivered orders needed in the 2-month period.
class GradeThresholdModel {
  final String? grade;
  final Object? minSpend;
  final int minOrders;
  const GradeThresholdModel({this.grade, this.minSpend, this.minOrders = 0});

  factory GradeThresholdModel.fromJson(Map<String, dynamic> json) =>
      GradeThresholdModel(
        grade: JsonHelper.toStr(json['grade']),
        minSpend: json['minSpend'],
        minOrders: JsonHelper.toInt(json['minOrders']) ?? 0,
      );
}

/// GradeDtos.NextDto: the grade above and what is still missing.
class NextGradeModel {
  final String? grade;
  final Object? spendMissing;
  final int ordersMissing;
  const NextGradeModel({this.grade, this.spendMissing, this.ordersMissing = 0});

  factory NextGradeModel.fromJson(Map<String, dynamic> json) => NextGradeModel(
    grade: JsonHelper.toStr(json['grade']),
    spendMissing: json['spendMissing'],
    ordersMissing: JsonHelper.toInt(json['ordersMissing']) ?? 0,
  );
}

/// GET `shop('/me/grade')` (GradeDtos.MyGradeDto). [next] is null at VIP.
class MyGradeModel {
  final String? month;
  final String? grade;
  final List<GradeThresholdModel> thresholds;

  /// Last month + this month so far: what decides next month's grade.
  final Object? runningSpend;
  final int runningOrders;
  final NextGradeModel? next;

  const MyGradeModel({
    this.month,
    this.grade,
    this.thresholds = const [],
    this.runningSpend,
    this.runningOrders = 0,
    this.next,
  });

  factory MyGradeModel.fromJson(Map<String, dynamic> json) {
    final running = JsonHelper.toMap(json['running']);
    final next = JsonHelper.toMap(json['next']);
    return MyGradeModel(
      month: JsonHelper.toStr(json['month']),
      grade: JsonHelper.toStr(json['grade']),
      thresholds: JsonHelper.toList(
        json['thresholds'],
        GradeThresholdModel.fromJson,
      ),
      runningSpend: running?['spend'],
      runningOrders: JsonHelper.toInt(running?['orders']) ?? 0,
      next: next == null ? null : NextGradeModel.fromJson(next),
    );
  }
}

/// Mileage entry types (order-service EMileageEntryType): EARN +, USE −, RELEASE + (cancelled order), EXPIRE −,
/// ADJUST ±, RETURN + (points spent on returned goods), CLAWBACK − (points earned on returned goods).
class MileageType {
  static const List<String> values = [
    'EARN',
    'USE',
    'RELEASE',
    'EXPIRE',
    'ADJUST',
    'RETURN',
    'CLAWBACK',
  ];

  static String? labelKey(String? type) =>
      values.contains(type) ? 'mil_t_${type!.toLowerCase()}' : null;
}

/// MileageDtos.EntryDto.
class MileageEntryModel {
  final String? id;
  final String? type;
  final int points;
  final String? orderNo;
  final String? reason;
  final String? createdDate;

  const MileageEntryModel({
    this.id,
    this.type,
    this.points = 0,
    this.orderNo,
    this.reason,
    this.createdDate,
  });

  factory MileageEntryModel.fromJson(Map<String, dynamic> json) =>
      MileageEntryModel(
        id: JsonHelper.toStr(json['id']),
        type: JsonHelper.toStr(json['type']),
        points: JsonHelper.toInt(json['points']) ?? 0,
        orderNo: JsonHelper.toStr(json['orderNo']),
        reason: JsonHelper.toStr(json['reason']),
        createdDate: JsonHelper.toStr(json['createdDate']),
      );
}

/// GET `shop('/mileage')?page&size` (MileageDtos.AccountDto): balance plus one page of the history. Not a
/// `ResponseListDto`: [totalEntries] tells whether more pages exist.
class MileageStatementModel {
  final int balance;

  /// Points that expire within 30 days.
  final int expiringSoon;
  final List<MileageEntryModel> entries;
  final int totalEntries;

  const MileageStatementModel({
    this.balance = 0,
    this.expiringSoon = 0,
    this.entries = const [],
    this.totalEntries = 0,
  });

  factory MileageStatementModel.fromJson(Map<String, dynamic> json) =>
      MileageStatementModel(
        balance: JsonHelper.toInt(json['balance']) ?? 0,
        expiringSoon: JsonHelper.toInt(json['expiringSoon']) ?? 0,
        entries: JsonHelper.toList(json['entries'], MileageEntryModel.fromJson),
        totalEntries: JsonHelper.toInt(json['totalEntries']) ?? 0,
      );

  /// The history of page [page] (zero-based) as a list page: more pages exist while fewer than [totalEntries] were
  /// shown.
  IPage<MileageEntryModel> toPage(int page, int size) => IPage(
    content: entries,
    page: page,
    size: size,
    totalElements: totalEntries,
    totalPages: size <= 0 ? 0 : (totalEntries + size - 1) ~/ size,
    last: entries.isEmpty || page * size + entries.length >= totalEntries,
  );
}
