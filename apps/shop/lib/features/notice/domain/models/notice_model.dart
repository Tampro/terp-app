import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/helper/json_helper.dart';

/// Notice kinds (store-service `SiteNotice.EKind`). Unknown codes show as [general].
class NoticeKind {
  static const String general = 'GENERAL';
  static const String delivery = 'DELIVERY';
  static const String store = 'STORE';
  static const String event = 'EVENT';
  static const String system = 'SYSTEM';
  static const List<String> values = [general, delivery, store, event, system];

  static String labelKey(String? kind) =>
      'notice_kind_${(values.contains(kind) ? kind! : general).toLowerCase()}';
}

/// A shop notice (NoticeService.PublicNoticeDto). [body] is plain text and null in lists (detail only);
/// [postedAt] = startsAt, else the creation time.
class NoticeModel {
  final String? id;
  final String? kind;
  final String? title;
  final String? body;
  final bool pinned;
  final bool important;
  final String? postedAt;
  final String? endsAt;

  const NoticeModel({
    this.id,
    this.kind,
    this.title,
    this.body,
    this.pinned = false,
    this.important = false,
    this.postedAt,
    this.endsAt,
  });

  factory NoticeModel.fromJson(Map<String, dynamic> json) => NoticeModel(
    id: JsonHelper.toStr(json['id']),
    kind: JsonHelper.toStr(json['kind']),
    title: JsonHelper.toStr(json['title']),
    body: JsonHelper.toStr(json['body']),
    pinned: json['pinned'] == true,
    important: json['important'] == true,
    postedAt: JsonHelper.toStr(json['postedAt']),
    endsAt: JsonHelper.toStr(json['endsAt']),
  );

  static List<NoticeModel> listFromJson(Object? raw) =>
      JsonHelper.toList(raw, NoticeModel.fromJson);

  static IPage<NoticeModel> pageFromJson(Object? raw) =>
      raw is Map<String, dynamic>
      ? IPage.fromJson(raw, NoticeModel.fromJson)
      : const IPage();
}
