import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';

void main() {
  test('shelf page parses (store-service items JSON, ShelfItemDto)', () {
    final page = ItemModel.pageFromJson({
      'content': [
        {
          'itemId': '11',
          'name': '소주',
          'sku': 'S-1',
          'categoryId': '3',
          'salePrice': '1990.00',
          'purchaseLimitQty': 5,
          'soldOut': false,
          'is19Plus': true,
          'mainImageUrl': 'signed',
        },
        {'itemId': '12'},
        'junk',
      ],
      'page': 1,
      'size': 20,
      'totalElements': 22,
      'totalPages': 2,
      'last': true,
      'imagesExpireAt': 1,
    });
    expect(page.content, hasLength(2));
    final first = page.content.first;
    expect(first.salePrice, '1990.00');
    expect(first.purchaseLimitQty, 5);
    expect(first.is19Plus, isTrue);
    expect(first.soldOut, isFalse);
    final bare = page.content.last;
    expect(bare.name, isNull);
    expect(bare.is19Plus, isFalse);
    expect(bare.purchaseLimitQty, isNull);
    expect(page.page, 1);
    expect(page.last, isTrue);
    expect(ItemModel.pageFromJson(null).content, isEmpty);
  });

  test('item detail with missing fields', () {
    final d = ItemDetailModel.fromJson({
      'item': {'itemId': '11', 'name': '우유', 'salePrice': 2500},
      'description': '<p>x</p>',
      'imageUrls': ['a', '', null, 'b'],
    });
    expect(d.item.name, '우유');
    expect(d.imageUrls, ['a', 'b']);
    expect(d.shortDescription, isNull);

    final empty = ItemDetailModel.fromJson(const {});
    expect(empty.item.itemId, isNull);
    expect(empty.imageUrls, isEmpty);
  });

  test('shop categories', () {
    final list = ShopCategoryModel.listFromJson([
      {'id': '7', 'name': 'Best', 'placement': 'MENU'},
      <String, dynamic>{},
    ]);
    expect(list.first.placement, 'MENU');
    expect(list.last.id, isNull);
    expect(ShopCategoryModel.listFromJson({'no': 'list'}), isEmpty);
  });

  test('recent items: newest first, no duplicate, at most 10, names cut', () {
    var list = <RecentItemModel>[];
    for (var i = 0; i < 12; i++) {
      list = RecentItemModel.push(list, RecentItemModel(id: '$i', name: 'n$i'));
    }
    expect(list, hasLength(RecentItemModel.max));
    expect(list.first.id, '11');
    list = RecentItemModel.push(list, RecentItemModel(id: '5', name: 'x' * 60));
    expect(list.first.id, '5');
    expect(list.first.name.length, RecentItemModel.nameMax);
    expect(list.where((e) => e.id == '5'), hasLength(1));
    expect(RecentItemModel.fromJson({'id': 1, 'name': 'x'}), isNull);
  });
}
