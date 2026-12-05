import 'dart:typed_data';

import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/helper/json_helper.dart';

/// EInquiryKind: ONE_TO_ONE private question to CS; PRODUCT public question on an item page.
enum InquiryKind {
  oneToOne('ONE_TO_ONE'),
  product('PRODUCT');

  final String apiValue;
  const InquiryKind(this.apiValue);

  static InquiryKind? fromApi(String? v) {
    for (final k in values) {
      if (k.apiValue == v) return k;
    }
    return null;
  }

  String get labelKey => 'iq_kind_${apiValue.toLowerCase()}';
}

/// EInquiryCategory: topic of a 1:1 question (required there).
enum InquiryCategory {
  order('ORDER'),
  delivery('DELIVERY'),
  claim('CLAIM'),
  product('PRODUCT'),
  other('OTHER');

  final String apiValue;
  const InquiryCategory(this.apiValue);

  static InquiryCategory? fromApi(String? v) {
    for (final c in values) {
      if (c.apiValue == v) return c;
    }
    return null;
  }

  String get labelKey => 'iq_cat_${apiValue.toLowerCase()}';
}

/// EInquiryStatus: OPEN until Back Office answers.
class InquiryStatus {
  static const String open = 'OPEN';
  static const String answered = 'ANSWERED';

  static String? labelKey(String? s) =>
      s == open || s == answered ? 'iq_st_${s!.toLowerCase()}' : null;
}

/// InquiryDtos.PhotoDto (signed, short-lived link; viewUrl null when media is unavailable).
class InquiryPhotoModel {
  final String? id;
  final String? fileName;
  final String? viewUrl;
  final int? size;
  const InquiryPhotoModel({this.id, this.fileName, this.viewUrl, this.size});

  factory InquiryPhotoModel.fromJson(Map<String, dynamic> json) =>
      InquiryPhotoModel(
        id: JsonHelper.toStr(json['id']),
        fileName: JsonHelper.toStr(json['fileName']),
        viewUrl: JsonHelper.toStr(json['viewUrl']),
        size: json['size'] is num ? (json['size'] as num).toInt() : null,
      );
}

/// InquiryDtos.InquiryDto (my own question).
class InquiryModel {
  final String? id;
  final String? kind;
  final String? category;
  final String? orderNo;
  final String? storeId;
  final String? itemId;
  final String? itemName;
  final String? title;
  final String? body;
  final bool secret;
  final String? authorName;
  final String? status;
  final bool hidden;
  final String? answer;
  final String? answeredAt;
  final String? createdDate;
  final List<InquiryPhotoModel> photos;

  const InquiryModel({
    this.id,
    this.kind,
    this.category,
    this.orderNo,
    this.storeId,
    this.itemId,
    this.itemName,
    this.title,
    this.body,
    this.secret = false,
    this.authorName,
    this.status,
    this.hidden = false,
    this.answer,
    this.answeredAt,
    this.createdDate,
    this.photos = const [],
  });

  /// Edit / delete only while OPEN (INQ_002).
  bool get isOpen => status == InquiryStatus.open;

  factory InquiryModel.fromJson(Map<String, dynamic> json) => InquiryModel(
    id: JsonHelper.toStr(json['id']),
    kind: JsonHelper.toStr(json['kind']),
    category: JsonHelper.toStr(json['category']),
    orderNo: JsonHelper.toStr(json['orderNo']),
    storeId: JsonHelper.toStr(json['storeId']),
    itemId: JsonHelper.toStr(json['itemId']),
    itemName: JsonHelper.toStr(json['itemName']),
    title: JsonHelper.toStr(json['title']),
    body: JsonHelper.toStr(json['body']),
    secret: json['secret'] == true,
    authorName: JsonHelper.toStr(json['authorName']),
    status: JsonHelper.toStr(json['status']),
    hidden: json['hidden'] == true,
    answer: JsonHelper.toStr(json['answer']),
    answeredAt: JsonHelper.toStr(json['answeredAt']),
    createdDate: JsonHelper.toStr(json['createdDate']),
    photos: JsonHelper.toList(json['photos'], InquiryPhotoModel.fromJson),
  );

  static IPage<InquiryModel> pageFromJson(Object? raw) =>
      raw is Map<String, dynamic>
      ? IPage.fromJson(raw, InquiryModel.fromJson)
      : const IPage();
}

/// InquiryDtos.QuestionDto: a public product question; [body] / [answer] are null on someone else's secret one.
class QuestionModel {
  final String? id;
  final String? authorName;
  final bool secret;
  final String? body;
  final String? status;
  final String? answer;
  final String? answeredAt;
  final String? createdDate;

  const QuestionModel({
    this.id,
    this.authorName,
    this.secret = false,
    this.body,
    this.status,
    this.answer,
    this.answeredAt,
    this.createdDate,
  });

  /// Secret and not mine: nothing to read.
  bool get isMasked => secret && body == null;

  factory QuestionModel.fromJson(Map<String, dynamic> json) => QuestionModel(
    id: JsonHelper.toStr(json['id']),
    authorName: JsonHelper.toStr(json['authorName']),
    secret: json['secret'] == true,
    body: JsonHelper.toStr(json['body']),
    status: JsonHelper.toStr(json['status']),
    answer: JsonHelper.toStr(json['answer']),
    answeredAt: JsonHelper.toStr(json['answeredAt']),
    createdDate: JsonHelper.toStr(json['createdDate']),
  );

  static IPage<QuestionModel> pageFromJson(Object? raw) =>
      raw is Map<String, dynamic>
      ? IPage.fromJson(raw, QuestionModel.fromJson)
      : const IPage();
}

/// POST `shop('/inquiries')` (InquiryDtos.AskForm). ONE_TO_ONE: category + title (≤ 100) + body (≤ 2000), optional
/// orderNo / itemId. PRODUCT: storeId + itemId + body (≤ 1000), secret.
class AskInquiryBody {
  final InquiryKind kind;
  final InquiryCategory? category;
  final String? title;
  final String body;
  final String? orderNo;
  final String? storeId;
  final String? itemId;
  final bool secret;

  const AskInquiryBody({
    required this.kind,
    this.category,
    this.title,
    required this.body,
    this.orderNo,
    this.storeId,
    this.itemId,
    this.secret = false,
  });

  Map<String, dynamic> toJson() {
    String? blank(String? s) {
      final t = s?.trim();
      return t == null || t.isEmpty ? null : t;
    }

    final oneToOne = kind == InquiryKind.oneToOne;
    return {
      'kind': kind.apiValue,
      'category': oneToOne ? category?.apiValue : null,
      'title': oneToOne ? blank(title) : null,
      'body': body.trim(),
      'orderNo': oneToOne ? blank(orderNo) : null,
      'storeId': oneToOne ? null : JsonHelper.idToJson(blank(storeId)),
      'itemId': JsonHelper.idToJson(blank(itemId)),
      'secret': !oneToOne && secret,
    };
  }
}

/// PUT `shop('/inquiries/{id}')` (InquiryDtos.EditForm): full replacement of category, title, body, secret; only
/// while OPEN. ONE_TO_ONE needs category + title; PRODUCT ignores them.
class EditInquiryBody {
  final InquiryKind kind;
  final InquiryCategory? category;
  final String? title;
  final String body;
  final bool secret;

  const EditInquiryBody({
    required this.kind,
    this.category,
    this.title,
    required this.body,
    this.secret = false,
  });

  /// Pre-filled from the question as it is now.
  factory EditInquiryBody.of(InquiryModel q) => EditInquiryBody(
    kind: InquiryKind.fromApi(q.kind) ?? InquiryKind.oneToOne,
    category: InquiryCategory.fromApi(q.category),
    title: q.title,
    body: q.body ?? '',
    secret: q.secret,
  );

  Map<String, dynamic> toJson() {
    final oneToOne = kind == InquiryKind.oneToOne;
    final t = title?.trim();
    return {
      'category': oneToOne ? category?.apiValue : null,
      'title': oneToOne && t != null && t.isNotEmpty ? t : null,
      'body': body.trim(),
      'secret': !oneToOne && secret,
    };
  }
}

/// A picked photo ready for POST `shop('/inquiries/{id}/photos')` (multipart part `file`).
class PhotoUpload {
  final Uint8List bytes;
  final String fileName;
  const PhotoUpload({required this.bytes, required this.fileName});

  /// The backend only checks `image/*`; JPG / PNG / WEBP / GIF are the documented types.
  String? get contentType {
    final dot = fileName.lastIndexOf('.');
    final ext = dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
    return switch (ext) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      'gif' => 'image/gif',
      'heic' => 'image/heic',
      _ => null,
    };
  }
}
