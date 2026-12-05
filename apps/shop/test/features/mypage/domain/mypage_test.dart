import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/mypage/domain/models/mypage_model.dart';
import 'package:homeplus_express/features/mypage/domain/repositories/mypage_repository_interface.dart';
import 'package:homeplus_express/features/mypage/domain/services/mypage_service.dart';
import 'package:homeplus_express/features/preferences/domain/models/preferences_model.dart';

/// MyPageDtos.WishDto page (storeId given): one on sale, one sold out, one not sold here.
const _wishPage = {
  'content': [
    {
      'itemId': '12',
      'addedAt': '2026-12-04T01:00:00Z',
      'shelf': {
        'onSale': true,
        'name': '우유 1L',
        'salePrice': 2980.00,
        'soldOut': false,
        'mainImageId': '7',
        'mainImageUrl': 'https://media.example.invalid/7?sig=x',
        'mainImageExpiresAt': 1767225600000,
      },
    },
    {
      'itemId': '13',
      'addedAt': '2026-12-03T01:00:00Z',
      'shelf': {
        'onSale': true,
        'name': '계란 10구',
        'salePrice': '4500',
        'soldOut': true,
        'mainImageId': null,
      },
    },
    {
      'itemId': '14',
      'addedAt': '2026-12-02T01:00:00Z',
      'shelf': {
        'onSale': false,
        'name': null,
        'salePrice': null,
        'soldOut': null,
        'mainImageId': null,
      },
    },
  ],
  'page': 0,
  'size': 20,
  'totalElements': 3,
  'totalPages': 1,
  'last': true,
};

/// MyPageDtos.FrequentDto.
const _frequent = {
  'itemId': '12',
  'name': '우유 1L',
  'times': 5,
  'quantity': 8,
  'lastBoughtAt': '2026-12-01T03:00:00Z',
  'shelf': null,
};

/// MyPageDtos.RestockDto.
const _restock = {
  'id': '91',
  'itemId': '13',
  'itemName': '계란 10구',
  'storeId': '3',
  'status': 'WAITING',
  'requestedAt': '2026-12-04T01:00:00Z',
  'notifiedAt': null,
};

/// MyPageDtos.ReferralDto.
const _referral = {
  'code': 'K7P2M9QX',
  'codeApplied': false,
  'rewardPoints': 2000,
  'monthlyCap': 10,
  'rewardedThisMonth': 1,
  'referrals': [
    {
      'status': 'REWARDED',
      'appliedAt': '2026-11-01T01:00:00Z',
      'settledAt': '2026-11-03T01:00:00Z',
      'rewardPoints': 2000,
    },
    {
      'status': 'PENDING',
      'appliedAt': '2026-12-01T01:00:00Z',
      'settledAt': null,
      'rewardPoints': 0,
    },
  ],
};

/// MyPageDtos.ReceiptDto (CANCEL, an item removed before pick-up).
const _receipt = {
  'type': 'CANCEL',
  'orderNo': 'SO-20261205-000001',
  'storeName': '서초점',
  'orderedAt': '2026-12-05T01:00:00Z',
  'paidAt': '2026-12-05T01:01:00Z',
  'refundedAt': '2026-12-05T02:00:00Z',
  'lines': [
    {
      'itemId': '12',
      'name': '우유 1L',
      'unitPrice': 2980.00,
      'quantity': 2,
      'amount': 5960.00,
      'promoDiscount': 500.00,
    },
  ],
  'subtotal': 5960.00,
  'promoDiscount': 500.00,
  'couponDiscount': 0,
  'pointsUsed': 100,
  'deliveryFee': 3000.00,
  'bagFee': 0,
  'total': 8360.00,
  'adjustedAmount': 1000.00,
  'paidAmount': 7360.00,
  'issuedAt': '2026-12-05T03:00:00Z',
};

/// PrivacyHistoryService.EventDto list, newest first.
const _privacy = [
  {
    'type': 'PUSH_WITHDRAWN',
    'membershipId': '5',
    'version': '2026-11',
    'source': 'APP',
    'at': '2026-12-03T01:00:00Z',
  },
  {
    'type': 'AGE_VERIFIED',
    'membershipId': '5',
    'version': null,
    'source': null,
    'at': '2026-12-02T01:00:00Z',
  },
  {'type': 'SOMETHING_NEW', 'membershipId': '5', 'at': '2026-12-01T01:00:00Z'},
];

class _Repo implements MyPageRepositoryInterface {
  /// Wished ids answered in pages of [pageSize].
  List<String> wished = [];
  int pageSize = 2;
  final List<int> wishPagesAsked = [];
  String? appliedCode;

  @override
  Future<ApiResult<IPage<WishModel>>> getWishlist({
    String? storeId,
    required int page,
    required int size,
  }) async {
    wishPagesAsked.add(page);
    final start = page * pageSize;
    final rows = wished.skip(start).take(pageSize).toList();
    return ApiResult(
      statusCode: 200,
      data: IPage(
        content: [for (final id in rows) WishModel(itemId: id)],
        page: page,
        last: start + pageSize >= wished.length,
      ),
    );
  }

  @override
  Future<ApiResult<ReferralModel>> applyReferral(String code) async {
    appliedCode = code;
    return const ApiResult(
      statusCode: 200,
      data: ReferralModel(codeApplied: true),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  group('models', () {
    test('wishlist page with shelf states', () {
      final page = WishModel.pageFromJson(_wishPage);
      expect(page.content, hasLength(3));
      final onSale = page.content[0];
      expect(onSale.itemId, '12');
      expect(onSale.shelf!.buyable, isTrue);
      expect(onSale.shelf!.name, '우유 1L');
      final item = onSale.shelf!.toItem('12');
      expect(item.itemId, '12');
      expect(item.salePrice, 2980.00);
      expect(
        onSale.shelf!.mainImageUrl,
        'https://media.example.invalid/7?sig=x',
      );
      expect(item.mainImageUrl, onSale.shelf!.mainImageUrl);
      expect(page.content[1].shelf!.mainImageUrl, isNull);
      expect(item.soldOut, isFalse);

      expect(page.content[1].shelf!.soldOut, isTrue);
      expect(page.content[1].shelf!.toItem('13').soldOut, isTrue);
      final gone = page.content[2].shelf!;
      expect(gone.onSale, isFalse);
      expect(gone.buyable, isFalse);
      expect(gone.toItem('14', fallbackName: 'x').name, 'x');
      expect(WishModel.fromJson({'itemId': 1}).shelf, isNull);
    });

    test('frequent, restock, referral', () {
      final f = FrequentItemModel.fromJson(_frequent);
      expect(f.times, 5);
      expect(f.quantity, 8);
      expect(f.shelf, isNull);

      final a = RestockAlertModel.fromJson(_restock);
      expect(a.id, '91');
      expect(a.status, RestockStatus.waiting);
      expect(a.storeId, '3');
      expect(RestockStatus.parse('NOTIFIED'), RestockStatus.notified);
      expect(RestockStatus.parse('X'), isNull);

      final r = ReferralModel.fromJson(_referral);
      expect(r.code, 'K7P2M9QX');
      expect(r.codeApplied, isFalse);
      expect(r.rewardPoints, 2000);
      expect(r.monthlyCap, 10);
      expect(r.rewardedThisMonth, 1);
      expect(r.referrals.first.status, ReferralStatus.rewarded);
      expect(r.referrals.last.status, ReferralStatus.pending);
      expect(r.referrals.last.settledAt, isNull);
    });

    test('receipt and privacy history', () {
      final r = ReceiptModel.fromJson(_receipt);
      expect(r.isCancel, isTrue);
      expect(r.lines.single.amount, 5960);
      expect(r.pointsUsed, 100);
      expect(r.paidAmount, 7360);
      expect(ReceiptModel.fromJson({}).type, ReceiptType.purchase);

      final events = PrivacyEventModel.listFromJson(_privacy);
      expect(events[0].type, PrivacyEventType.pushWithdrawn);
      expect(events[0].source, ConsentSource.app);
      expect(events[1].type, PrivacyEventType.ageVerified);
      expect(events[1].source, isNull);
      expect(events[2].type, PrivacyEventType.unknown);
    });
  });

  group('service', () {
    late _Repo repo;
    late MyPageService service;
    setUp(() {
      repo = _Repo();
      service = MyPageService(myPageRepository: repo);
    });

    test('optimistic heart: toggle and roll back only that item', () {
      final ids = {'1', '2'};
      final added = service.toggled(ids, '3');
      expect(added, {'1', '2', '3'});
      expect(ids, {'1', '2'}, reason: 'input not changed');
      expect(service.toggled(added, '1'), {'2', '3'});

      // Adding 3 failed while 4 was added meanwhile: 3 goes, 4 stays.
      expect(service.rolledBack({'1', '3', '4'}, '3', wish: true), {'1', '4'});
      // Removing 1 failed: 1 comes back.
      expect(service.rolledBack({'2'}, '1', wish: false), {'1', '2'});
    });

    test('wished ids read every page', () async {
      repo.wished = ['1', '2', '3', '4', '5'];
      final r = await service.getWishedIds();
      expect(r.isSuccess, isTrue);
      expect(r.data, {'1', '2', '3', '4', '5'});
      expect(repo.wishPagesAsked, [0, 1, 2]);
    });

    test('waiting alert of an item at a store', () {
      final a = RestockAlertModel.fromJson(_restock);
      expect(service.waitingFor([a], '13', '3'), same(a));
      expect(service.waitingFor([a], '13', '4'), isNull);
      expect(service.waitingFor([a], '12', '3'), isNull);
    });

    test('referral code eligibility and checks', () async {
      final open = ReferralModel.fromJson(_referral);
      expect(service.canApplyCode(open), isTrue);
      expect(service.canApplyCode(null), isFalse);
      expect(
        service.canApplyCode(const ReferralModel(codeApplied: true)),
        isFalse,
      );

      expect(service.validateCode('  ', open), 'ref_code_required');
      expect(service.validateCode('A' * 13, open), 'ref_code_too_long');
      expect(service.validateCode(' k7p2m9qx ', open), 'ref_code_own');
      expect(
        service.validateCode('AB', const ReferralModel(codeApplied: true)),
        'ref_already_applied',
      );
      expect(service.validateCode('abcd1234', open), isNull);

      await service.applyReferral('  abcd1234 ');
      expect(repo.appliedCode, 'ABCD1234');
    });

    test('receipt totals block', () {
      final rows = service.receiptRows(ReceiptModel.fromJson(_receipt));
      expect(
        [for (final r in rows) r.labelKey],
        [
          'rc_subtotal',
          'rc_promo_discount',
          'rc_points_used',
          'rc_delivery_fee',
          'rc_total',
          'rc_adjusted',
          'rc_paid_amount',
        ],
      );
      expect(rows[1].amount, -500);
      expect(rows[2].amount, -100);
      expect(rows[4].emphasis, isFalse);
      expect(rows.last.amount, 7360);
      expect(rows.last.emphasis, isTrue);

      final plain = service.receiptRows(
        const ReceiptModel(subtotal: 1000, total: 1000, paidAmount: 1000),
      );
      expect([for (final r in plain) r.labelKey], ['rc_subtotal', 'rc_total']);
      expect(plain.last.emphasis, isTrue);
    });
  });
}
