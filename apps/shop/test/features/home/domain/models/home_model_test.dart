import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/features/home/domain/models/home_model.dart';

void main() {
  test('parses slots in display order (store-service Home DTO)', () {
    final home = HomeModel.fromJson({
      'banners': {
        'HOME_PARTNER': [
          {'id': 'p1', 'imageUrl': 'https://img/p1'},
        ],
        'HOME_MAIN': [
          {'id': 'm1', 'title': '세일', 'linkType': 'CATEGORY'},
        ],
      },
      'themes': {
        'THEME_BOTTOM': [
          {'id': 't2', 'name': 'Bottom', 'items': null},
        ],
        'THEME_TOP': [
          {
            'id': 't1',
            'name': 'Top',
            'items': [
              {'itemId': 'i1', 'name': '우유', 'salePrice': '2500.00'},
              {'itemId': 'i2', 'soldOut': true},
            ],
          },
        ],
      },
      'supportSlug': 'help',
    });

    expect(home.banners.map((b) => b.id), ['m1', 'p1']);
    expect(home.banners.first.title, '세일');
    expect(home.themes.map((t) => t.id), ['t1', 't2']);
    expect(home.themes.first.items.first.salePrice, '2500.00');
    expect(home.themes.first.items.last.soldOut, isTrue);
    expect(home.themes.last.items, isEmpty);
    expect(home.supportSlug, 'help');
    expect(home.isEmpty, isFalse);
  });

  test('missing or malformed fields give an empty home', () {
    final home = HomeModel.fromJson({
      'banners': null,
      'themes': {'THEME_TOP': 'oops'},
    });
    expect(home.banners, isEmpty);
    expect(home.themes, isEmpty);
    expect(home.isEmpty, isTrue);
    expect(HomeModel.fromJson(const {}).isEmpty, isTrue);
  });

  test('item with no fields parses with defaults', () {
    final item = ItemModel.fromJson(const {});
    expect(item.itemId, isNull);
    expect(item.soldOut, isFalse);
  });

  test('home gains maintenance, store status and pinned notices (P10)', () {
    final home = HomeModel.fromJson({
      'banners': {},
      'themes': {},
      'supportSlug': null,
      'maintenance': {
        'enabled': true,
        'active': false,
        'scheduled': true,
        'message': '정기 점검',
        'startsAt': '2026-12-06T17:00:00Z',
        'endsAt': null,
      },
      'store': {
        'storeId': '7',
        'orderableNow': true,
        'opensAt': null,
        'pause': {'paused': false},
      },
      'notices': [
        {
          'id': '1',
          'kind': 'DELIVERY',
          'title': '성탄절 배송 휴무',
          'body': null,
          'pinned': true,
          'important': true,
          'postedAt': '2026-12-01T00:00:00Z',
          'endsAt': '2026-12-26T00:00:00Z',
        },
      ],
    });
    expect(home.maintenance!.scheduled, isTrue);
    expect(home.maintenance!.message, '정기 점검');
    expect(home.store!.storeId, '7');
    expect(home.store!.pause!.paused, isFalse);
    expect(home.notices.single.kind, 'DELIVERY');
    expect(home.notices.single.important, isTrue);
    final old = HomeModel.fromJson(const {'banners': {}, 'themes': {}});
    expect(old.maintenance, isNull);
    expect(old.store, isNull);
    expect(old.notices, isEmpty);
  });
}
