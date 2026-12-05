import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/helper/json_helper.dart';

/// PortalSettingsService.PageRow: a custom page of the portal (terms, guides).
class SupportPageRowModel {
  final String? id;
  final String? title;
  final String? slug;
  final String? description;
  final bool showInFooter;

  const SupportPageRowModel({
    this.id,
    this.title,
    this.slug,
    this.description,
    this.showInFooter = false,
  });

  factory SupportPageRowModel.fromJson(Map<String, dynamic> json) =>
      SupportPageRowModel(
        id: JsonHelper.toStr(json['id']),
        title: JsonHelper.toStr(json['title']),
        slug: JsonHelper.toStr(json['slug']),
        description: JsonHelper.toStr(json['description']),
        showInFooter: json['showInFooter'] == true,
      );
}

/// GET `/v1/public/support/{slug}` (PublicSupportService.PortalInfo): only what the app shows — brand, answer time,
/// phone / email, the custom pages. Ticket forms and KB are not used (the app's channel is the 1:1 question).
class SupportPortalModel {
  final String? slug;
  final String? brandName;
  final String? responseTime;
  final String? openingHours;
  final String? closingHours;
  final String? phone;
  final String? email;
  final List<SupportPageRowModel> pages;

  const SupportPortalModel({
    this.slug,
    this.brandName,
    this.responseTime,
    this.openingHours,
    this.closingHours,
    this.phone,
    this.email,
    this.pages = const [],
  });

  factory SupportPortalModel.fromJson(Map<String, dynamic> json) {
    final content = JsonHelper.toMap(json['content']);
    final support = JsonHelper.toMap(content?['supportInformation']);
    final contact = JsonHelper.toMap(content?['contactInformation']);
    return SupportPortalModel(
      slug: JsonHelper.toStr(json['slug']),
      brandName: JsonHelper.toStr(json['brandName']),
      responseTime: JsonHelper.toStr(support?['responseTime']),
      openingHours: JsonHelper.toStr(support?['openingHours']),
      closingHours: JsonHelper.toStr(support?['closingHours']),
      phone:
          JsonHelper.toStr(support?['phoneSupport']) ??
          JsonHelper.toStr(contact?['phone']),
      email: JsonHelper.toStr(contact?['email']),
      pages: JsonHelper.toList(json['pages'], SupportPageRowModel.fromJson),
    );
  }
}

/// An active FAQ category of the portal (FaqCategoryService.PublicFaqCategoryDto, G-08).
class FaqCategoryModel {
  final String? id;
  final String? name;
  final int sortOrder;
  const FaqCategoryModel({this.id, this.name, this.sortOrder = 0});

  factory FaqCategoryModel.fromJson(Map<String, dynamic> json) =>
      FaqCategoryModel(
        id: JsonHelper.toStr(json['id']),
        name: JsonHelper.toStr(json['name']),
        sortOrder: JsonHelper.toInt(json['sortOrder']) ?? 0,
      );

  static List<FaqCategoryModel> listFromJson(Object? raw) =>
      JsonHelper.toList(raw, FaqCategoryModel.fromJson);
}

/// FaqService.FaqDto; [description] is sanitized HTML (shown as text). categoryId / categoryName are null for an
/// uncategorised FAQ.
class FaqModel {
  final String? id;
  final String? title;
  final String? description;
  final String? categoryId;
  final String? categoryName;
  const FaqModel({
    this.id,
    this.title,
    this.description,
    this.categoryId,
    this.categoryName,
  });

  factory FaqModel.fromJson(Map<String, dynamic> json) => FaqModel(
    id: JsonHelper.toStr(json['id']),
    title: JsonHelper.toStr(json['title']),
    description: JsonHelper.toStr(json['description']),
    categoryId: JsonHelper.toStr(json['categoryId']),
    categoryName: JsonHelper.toStr(json['categoryName']),
  );

  static IPage<FaqModel> pageFromJson(Object? raw) =>
      raw is Map<String, dynamic>
      ? IPage.fromJson(raw, FaqModel.fromJson)
      : const IPage();
}

/// GET `…/pages/{pageSlug}` (PortalSettingsService.PageDto); [contents] is HTML (shown as text).
class SupportPageModel {
  final SupportPageRowModel page;
  final String? contents;
  const SupportPageModel({
    this.page = const SupportPageRowModel(),
    this.contents,
  });

  factory SupportPageModel.fromJson(Map<String, dynamic> json) {
    final page = JsonHelper.toMap(json['page']);
    return SupportPageModel(
      page: page == null
          ? const SupportPageRowModel()
          : SupportPageRowModel.fromJson(page),
      contents: JsonHelper.toStr(json['contents']),
    );
  }
}
