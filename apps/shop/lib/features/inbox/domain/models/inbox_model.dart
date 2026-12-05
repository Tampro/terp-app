import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/helper/json_helper.dart';

/// Inbox tabs (notification-service `ECustomerInboxTab`).
class InboxTab {
  static const String order = 'ORDER';
  static const String benefit = 'BENEFIT';
  static const String cs = 'CS';
  static const List<String> values = [order, benefit, cs];

  static String labelKey(String tab) => 'inbox_tab_${tab.toLowerCase()}';
}

/// Where an entry leads: `{kind: ORDER, orderNo}`, `{kind: INQUIRY, inquiryId}`, `{kind: ITEM, itemId, storeId}`.
class InboxLink {
  static const String order = 'ORDER';
  static const String inquiry = 'INQUIRY';
  static const String item = 'ITEM';

  final String? kind;
  final String? orderNo;
  final String? inquiryId;
  final String? itemId;
  final String? storeId;

  const InboxLink({
    this.kind,
    this.orderNo,
    this.inquiryId,
    this.itemId,
    this.storeId,
  });

  factory InboxLink.fromJson(Map<String, dynamic> json) => InboxLink(
    kind: JsonHelper.toStr(json['kind']),
    orderNo: JsonHelper.toStr(json['orderNo']),
    inquiryId: JsonHelper.toStr(json['inquiryId']),
    itemId: JsonHelper.toStr(json['itemId']),
    storeId: JsonHelper.toStr(json['storeId']),
  );
}

/// One inbox entry; title and body come already rendered in the request's language.
class InboxEntryModel {
  final String? id;
  final String? tab;
  final String? type;
  final String? title;
  final String? body;
  final InboxLink? link;
  final bool read;
  final String? createdAt;

  const InboxEntryModel({
    this.id,
    this.tab,
    this.type,
    this.title,
    this.body,
    this.link,
    this.read = false,
    this.createdAt,
  });

  InboxEntryModel markedRead() => InboxEntryModel(
    id: id,
    tab: tab,
    type: type,
    title: title,
    body: body,
    link: link,
    read: true,
    createdAt: createdAt,
  );

  factory InboxEntryModel.fromJson(Map<String, dynamic> json) =>
      InboxEntryModel(
        id: JsonHelper.toStr(json['id']),
        tab: JsonHelper.toStr(json['tab']),
        type: JsonHelper.toStr(json['type']),
        title: JsonHelper.toStr(json['title']),
        body: JsonHelper.toStr(json['body']),
        link: json['link'] is Map<String, dynamic>
            ? InboxLink.fromJson(json['link'] as Map<String, dynamic>)
            : null,
        read: json['read'] == true,
        createdAt: JsonHelper.toStr(json['createdAt']),
      );

  static IPage<InboxEntryModel> pageFromJson(Object? raw) =>
      raw is Map<String, dynamic>
      ? IPage.fromJson(raw, InboxEntryModel.fromJson)
      : const IPage();
}

/// `GET …/inbox/unread-count`: `{total, byTab: {ORDER, BENEFIT, CS}}`.
class InboxUnreadModel {
  final int total;
  final Map<String, int> byTab;
  const InboxUnreadModel({this.total = 0, this.byTab = const {}});

  int of(String tab) => byTab[tab] ?? 0;

  factory InboxUnreadModel.fromJson(Map<String, dynamic> json) {
    final raw = json['byTab'];
    return InboxUnreadModel(
      total: JsonHelper.toInt(json['total']) ?? 0,
      byTab: raw is Map
          ? raw.map((k, v) => MapEntry(k.toString(), JsonHelper.toInt(v) ?? 0))
          : const {},
    );
  }
}
