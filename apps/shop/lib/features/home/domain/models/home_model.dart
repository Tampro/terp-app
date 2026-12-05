import 'package:homeplus_express/features/item/domain/models/item_model.dart';
import 'package:homeplus_express/features/notice/domain/models/notice_model.dart';
import 'package:homeplus_express/features/store/domain/models/shop_status_model.dart';

export 'package:homeplus_express/features/item/domain/models/item_model.dart'
    show ItemModel;

List<T> _list<T>(Object? raw, T Function(Map<String, dynamic>) item) =>
    raw is List
    ? raw.whereType<Map<String, dynamic>>().map(item).toList()
    : <T>[];

/// Slot map (`{"HOME_MAIN": [...]}`) or a bare list → items in [order] first, then any other slot.
List<T> _slots<T>(
  Object? raw,
  List<String> order,
  T Function(Map<String, dynamic>) item,
) {
  if (raw is List) return _list(raw, item);
  if (raw is! Map<String, dynamic>) return <T>[];
  final keys = [...order, ...raw.keys.where((k) => !order.contains(k))];
  return [for (final key in keys) ..._list(raw[key], item)];
}

class BannerModel {
  final String? id;
  final String? title;
  final String? imageUrl;

  /// CATEGORY (a shop category id) / ITEM (an inventory item id) / URL (https)
  final String? linkType;
  final String? linkTarget;

  const BannerModel({
    this.id,
    this.title,
    this.imageUrl,
    this.linkType,
    this.linkTarget,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) => BannerModel(
    id: json['id']?.toString(),
    title: json['title']?.toString(),
    imageUrl: json['imageUrl']?.toString(),
    linkType: json['linkType']?.toString(),
    linkTarget: json['linkTarget']?.toString(),
  );
}

class ThemeModel {
  final String? id;
  final String? name;

  /// Empty without a selected store (the backend sends null).
  final List<ItemModel> items;

  const ThemeModel({this.id, this.name, this.items = const []});

  factory ThemeModel.fromJson(Map<String, dynamic> json) => ThemeModel(
    id: json['id']?.toString(),
    name: json['name']?.toString(),
    items: _list(json['items'], ItemModel.fromJson),
  );
}

class HomeModel {
  final List<BannerModel> banners;
  final List<ThemeModel> themes;
  final String? supportSlug;

  /// Maintenance now / announced (P10); null from an older backend.
  final MaintenanceModel? maintenance;

  /// The store's status (null without storeId).
  final StoreStatusModel? store;

  /// Pinned notices on display, at most 3.
  final List<NoticeModel> notices;

  const HomeModel({
    this.banners = const [],
    this.themes = const [],
    this.supportSlug,
    this.maintenance,
    this.store,
    this.notices = const [],
  });

  bool get isEmpty => banners.isEmpty && themes.isEmpty;

  factory HomeModel.fromJson(Map<String, dynamic> json) => HomeModel(
    banners: _slots(json['banners'], const [
      'HOME_MAIN',
      'HOME_PARTNER',
    ], BannerModel.fromJson),
    themes: _slots(json['themes'], const [
      'THEME_TOP',
      'THEME_BOTTOM',
    ], ThemeModel.fromJson),
    supportSlug: json['supportSlug']?.toString(),
    maintenance: MaintenanceModel.tryParse(json['maintenance']),
    store: StoreStatusModel.tryParse(json['store']),
    notices: NoticeModel.listFromJson(json['notices']),
  );
}
