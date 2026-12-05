import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/helper/paginator.dart';

ApiResult<IPage<int>> _page(int page, {bool last = false}) => ApiResult(
  statusCode: 200,
  data: IPage(content: [page * 10, page * 10 + 1], page: page, last: last),
);

void main() {
  test('zero-based pages append; error keeps the loaded items', () async {
    var fail = false;
    final p = Paginator<int>(
      (page) async => fail ? const ApiResult.network() : _page(page),
    );
    await p.refresh();
    await p.loadMore();
    expect(p.items, [0, 1, 10, 11]);
    fail = true;
    await p.loadMore();
    expect(p.items, hasLength(4));
    expect(p.error!.isNetworkError, isTrue);
    fail = false;
    await p.loadMore();
    expect(p.items!.last, 21);
  });

  test('an empty page ends the list', () async {
    final p = Paginator<int>(
      (page) async => page == 0
          ? _page(0)
          : const ApiResult(statusCode: 200, data: IPage(last: false)),
    );
    await p.refresh();
    await p.loadMore();
    expect(p.last, isTrue);
  });

  test('a slow answer of an older query is dropped', () async {
    final slow = Completer<ApiResult<IPage<int>>>();
    final p = Paginator<int>((_) => slow.future);
    final first = p.refresh();
    await p.reset((page) async => _page(5, last: true));
    slow.complete(_page(0));
    await first;
    expect(p.items, [50, 51]);
    expect(p.last, isTrue);
  });
}
