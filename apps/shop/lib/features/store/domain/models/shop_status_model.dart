import 'package:homeplus_express/helper/json_helper.dart';

/// Shop maintenance (store-service ShopStatusService.MaintenanceDto, AP-07). [active] = under maintenance now;
/// [scheduled] = switched on, not started yet. message / startsAt / endsAt are null while switched off.
class MaintenanceModel {
  final bool enabled;
  final bool active;
  final bool scheduled;
  final String? message;
  final String? startsAt;
  final String? endsAt;

  const MaintenanceModel({
    this.enabled = false,
    this.active = false,
    this.scheduled = false,
    this.message,
    this.startsAt,
    this.endsAt,
  });

  static const MaintenanceModel off = MaintenanceModel();

  factory MaintenanceModel.fromJson(Map<String, dynamic> json) =>
      MaintenanceModel(
        enabled: json['enabled'] == true,
        active: json['active'] == true,
        scheduled: json['scheduled'] == true,
        message: JsonHelper.toStr(json['message']),
        startsAt: JsonHelper.toStr(json['startsAt']),
        endsAt: JsonHelper.toStr(json['endsAt']),
      );

  static MaintenanceModel? tryParse(Object? raw) {
    final map = JsonHelper.toMap(raw);
    return map == null ? null : MaintenanceModel.fromJson(map);
  }
}

/// Why a store stopped taking orders (store-service `EPauseReason`). Unknown codes show as [other].
class PauseReason {
  static const String temporary = 'TEMPORARY';
  static const String staffShortage = 'STAFF_SHORTAGE';
  static const String weather = 'WEATHER';
  static const String system = 'SYSTEM';
  static const String other = 'OTHER';
  static const List<String> values = [
    temporary,
    staffShortage,
    weather,
    system,
    other,
  ];

  /// Translation key of [reason]; null without a reason.
  static String? labelKey(String? reason) {
    if (reason == null || reason.isEmpty) return null;
    final known = values.contains(reason) ? reason : other;
    return 'store_pause_reason_${known.toLowerCase()}';
  }
}

/// A store's pause (StoreService.PauseDto, G-07); `paused` is false once `resumeAt` has passed.
class PauseModel {
  final bool paused;
  final String? reason;
  final String? message;
  final String? pausedAt;
  final String? resumeAt;

  const PauseModel({
    this.paused = false,
    this.reason,
    this.message,
    this.pausedAt,
    this.resumeAt,
  });

  factory PauseModel.fromJson(Map<String, dynamic> json) => PauseModel(
    paused: json['paused'] == true,
    reason: JsonHelper.toStr(json['reason']),
    message: JsonHelper.toStr(json['message']),
    pausedAt: JsonHelper.toStr(json['pausedAt']),
    resumeAt: JsonHelper.toStr(json['resumeAt']),
  );

  static PauseModel? tryParse(Object? raw) {
    final map = JsonHelper.toMap(raw);
    return map == null ? null : PauseModel.fromJson(map);
  }
}

/// ShopStatusService.StoreStatusDto: orderableNow is false while paused, outside hours or on a day-off.
class StoreStatusModel {
  final String? storeId;
  final bool orderableNow;
  final String? opensAt;
  final PauseModel? pause;

  const StoreStatusModel({
    this.storeId,
    this.orderableNow = true,
    this.opensAt,
    this.pause,
  });

  factory StoreStatusModel.fromJson(Map<String, dynamic> json) =>
      StoreStatusModel(
        storeId: JsonHelper.toStr(json['storeId']),
        orderableNow: json['orderableNow'] != false,
        opensAt: JsonHelper.toStr(json['opensAt']),
        pause: PauseModel.tryParse(json['pause']),
      );

  static StoreStatusModel? tryParse(Object? raw) {
    final map = JsonHelper.toMap(raw);
    return map == null ? null : StoreStatusModel.fromJson(map);
  }
}

/// `GET pub('/status')?storeId` (ShopStatusService.StatusDto); [store] is null without storeId.
class ShopStatusModel {
  final MaintenanceModel maintenance;
  final StoreStatusModel? store;

  const ShopStatusModel({this.maintenance = MaintenanceModel.off, this.store});

  factory ShopStatusModel.fromJson(Map<String, dynamic> json) =>
      ShopStatusModel(
        maintenance:
            MaintenanceModel.tryParse(json['maintenance']) ??
            MaintenanceModel.off,
        store: StoreStatusModel.tryParse(json['store']),
      );
}
