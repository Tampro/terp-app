import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/features/inbox/domain/models/inbox_model.dart';
import 'package:homeplus_express/features/inbox/domain/services/inbox_service.dart';
import 'package:homeplus_express/features/inbox/domain/repositories/inbox_repository_interface.dart';
import 'package:homeplus_express/helper/route_helper.dart';

class _NoRepo implements InboxRepositoryInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  final service = InboxService(inboxRepository: _NoRepo());

  test('entry json with an order link', () {
    final e = InboxEntryModel.fromJson({
      'id': 7,
      'tab': 'ORDER',
      'type': 'ORDER_PAID',
      'title': 't',
      'link': {'kind': 'ORDER', 'orderNo': 'HE-1'},
      'read': false,
    });
    expect(e.id, '7');
    expect(e.link?.orderNo, 'HE-1');
    expect(e.markedRead().read, isTrue);
    expect(service.routeOf(e.link), RouteHelper.getOrderDetailRoute('HE-1'));
  });

  test('inquiry and item links, unknown leads nowhere', () {
    expect(
      service.routeOf(const InboxLink(kind: 'INQUIRY', inquiryId: '3')),
      RouteHelper.getInquiryDetailRoute('3'),
    );
    expect(
      service.routeOf(const InboxLink(kind: 'ITEM', itemId: '5', storeId: '1')),
      RouteHelper.getItemRoute('5'),
    );
    expect(service.routeOf(const InboxLink(kind: 'COUPON')), isNull);
    expect(service.routeOf(const InboxLink(kind: 'ORDER')), isNull);
    expect(service.routeOf(null), isNull);
  });

  test('unread counts', () {
    final u = InboxUnreadModel.fromJson({
      'total': 3,
      'byTab': {'ORDER': 2, 'CS': 1, 'BENEFIT': 0},
    });
    expect(u.total, 3);
    expect(u.of(InboxTab.order), 2);
    expect(u.of('X'), 0);
  });

  test('list query drops an unknown tab', () {
    expect(InboxService.listQuery('ORDER', 1)['tab'], 'ORDER');
    expect(InboxService.listQuery('X', 0)['tab'], isNull);
  });
}
