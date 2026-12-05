import 'package:homeplus_express/common/models/page_model.dart';

int? _int(Object? raw) =>
    raw is num ? raw.toInt() : int.tryParse(raw?.toString() ?? '');

/// Store shelf card (inventory `ShelfItemDto` + signed `mainImageUrl`). Price and sold-out are per store.
/// The backend has no list / discount price yet: [salePrice] is the only price.
class ItemModel {
  final String? itemId;
  final String? name;
  final String? sku;
  final String? categoryId;

  /// Number or decimal string (BigDecimal).
  final Object? salePrice;
  final int? purchaseLimitQty;
  final bool soldOut;
  final bool is19Plus;
  final String? mainImageUrl;

  const ItemModel({
    this.itemId,
    this.name,
    this.sku,
    this.categoryId,
    this.salePrice,
    this.purchaseLimitQty,
    this.soldOut = false,
    this.is19Plus = false,
    this.mainImageUrl,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) => ItemModel(
    itemId: json['itemId']?.toString(),
    name: json['name']?.toString(),
    sku: json['sku']?.toString(),
    categoryId: json['categoryId']?.toString(),
    salePrice: json['salePrice'],
    purchaseLimitQty: _int(json['purchaseLimitQty']),
    soldOut: json['soldOut'] == true,
    is19Plus: json['is19Plus'] == true,
    mainImageUrl: json['mainImageUrl']?.toString(),
  );

  static List<ItemModel> listFromJson(Object? raw) => raw is List
      ? raw.whereType<Map<String, dynamic>>().map(ItemModel.fromJson).toList()
      : const [];

  /// `{content, page, …}` of the items endpoint; anything else is an empty last page.
  static IPage<ItemModel> pageFromJson(Object? raw) =>
      raw is Map<String, dynamic>
      ? IPage.fromJson(raw, ItemModel.fromJson)
      : const IPage();
}

/// `GET /stores/{storeId}/items/{itemId}`: {item, shortDescription, description (HTML), imageUrls, imagesExpireAt}.
class ItemDetailModel {
  final ItemModel item;
  final String? shortDescription;
  final String? description;
  final List<String> imageUrls;

  const ItemDetailModel({
    this.item = const ItemModel(),
    this.shortDescription,
    this.description,
    this.imageUrls = const [],
  });

  factory ItemDetailModel.fromJson(Map<String, dynamic> json) {
    final item = json['item'];
    final images = json['imageUrls'];
    return ItemDetailModel(
      item: item is Map<String, dynamic>
          ? ItemModel.fromJson(item)
          : const ItemModel(),
      shortDescription: json['shortDescription']?.toString(),
      description: json['description']?.toString(),
      imageUrls: images is List
          ? images.whereType<String>().where((u) => u.isNotEmpty).toList()
          : const [],
    );
  }
}

/// Storefront shop category (`PublicShopCategory`): MENU = sub-pages, THEME_* = home rows.
class ShopCategoryModel {
  final String? id;
  final String? name;
  final String? placement;

  const ShopCategoryModel({this.id, this.name, this.placement});

  factory ShopCategoryModel.fromJson(Map<String, dynamic> json) =>
      ShopCategoryModel(
        id: json['id']?.toString(),
        name: json['name']?.toString(),
        placement: json['placement']?.toString(),
      );

  static List<ShopCategoryModel> listFromJson(Object? raw) => raw is List
      ? raw
            .whereType<Map<String, dynamic>>()
            .map(ShopCategoryModel.fromJson)
            .toList()
      : const [];
}

/// Recently viewed item, kept on the device only. Ids are inventory ids, the same at every store.
class RecentItemModel {
  static const int max = 10;
  static const int nameMax = 40;

  final String id;
  final String name;
  const RecentItemModel({required this.id, required this.name});

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  static RecentItemModel? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final name = raw['name'];
    return id is String && name is String
        ? RecentItemModel(id: id, name: name)
        : null;
  }

  /// Puts [item] first, drops its older copy, keeps at most [max]; long names are cut.
  static List<RecentItemModel> push(
    List<RecentItemModel> list,
    RecentItemModel item,
  ) {
    final name = item.name.length > nameMax
        ? item.name.substring(0, nameMax)
        : item.name;
    return [
      RecentItemModel(id: item.id, name: name),
      ...list.where((x) => x.id != item.id),
    ].take(max).toList();
  }
}
