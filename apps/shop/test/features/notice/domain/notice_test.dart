import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/notice/domain/models/notice_model.dart';
import 'package:homeplus_express/features/notice/domain/repositories/notice_repository_interface.dart';
import 'package:homeplus_express/features/notice/domain/services/notice_service.dart';

/// NoticeService.PublicNoticeDto list page (body null) as served by GET /public/shop/{slug}/notices.
const _page = {
  'content': [
    {
      'id': '12',
      'kind': 'DELIVERY',
      'title': '성탄절 배송 휴무',
      'body': null,
      'pinned': true,
      'important': true,
      'postedAt': '2026-12-01T00:00:00Z',
      'endsAt': '2026-12-26T00:00:00Z',
    },
    {
      'id': '11',
      'kind': 'GENERAL',
      'title': '앱 출시',
      'body': null,
      'pinned': false,
      'important': false,
      'postedAt': '2026-11-20T03:00:00Z',
      'endsAt': null,
    },
  ],
  'page': 0,
  'size': 20,
  'totalElements': 2,
  'totalPages': 1,
  'last': true,
};

class _Repo implements NoticeRepositoryInterface {
  Map<String, Object?>? query;
  String? asked;

  @override
  Future<ApiResult<IPage<NoticeModel>>> getNotices(
    Map<String, Object?> query,
  ) async {
    this.query = query;
    return ApiResult(statusCode: 200, data: NoticeModel.pageFromJson(_page));
  }

  @override
  Future<ApiResult<NoticeModel>> getNotice(String id) async {
    asked = id;
    return const ApiResult(
      statusCode: 404,
      result: false,
      code: 'STO_047',
      message: '공지사항이 존재하지 않습니다.',
    );
  }
}

NoticeModel _n({String? postedAt, String? endsAt}) =>
    NoticeModel(id: '1', postedAt: postedAt, endsAt: endsAt);

void main() {
  test('PublicNoticeDto page and detail parse', () {
    final page = NoticeModel.pageFromJson(_page);
    expect(page.content, hasLength(2));
    final first = page.content.first;
    expect(first.id, '12');
    expect(first.kind, 'DELIVERY');
    expect(first.pinned, isTrue);
    expect(first.important, isTrue);
    expect(first.body, isNull);
    expect(first.endsAt, '2026-12-26T00:00:00Z');
    final detail = NoticeModel.fromJson({
      ...(_page['content'] as List).first as Map<String, dynamic>,
      'body': '12월 25일은 배송하지 않습니다.',
    });
    expect(detail.body, '12월 25일은 배송하지 않습니다.');
    expect(NoticeModel.pageFromJson(null).content, isEmpty);
  });

  test('kind labels; unknown → general', () {
    expect(NoticeKind.labelKey('EVENT'), 'notice_kind_event');
    expect(NoticeKind.labelKey('NEW'), 'notice_kind_general');
    expect(NoticeKind.labelKey(null), 'notice_kind_general');
  });

  test('list query: kind filter, trimmed keyword, page size', () async {
    expect(NoticeService.listQuery(0), {
      'kind': null,
      'pinned': null,
      'keyword': null,
      'page': 0,
      'size': 20,
    });
    expect(
      NoticeService.listQuery(1, kind: 'STORE', pinned: true, keyword: ' 휴무 '),
      {
        'kind': 'STORE',
        'pinned': 'true',
        'keyword': '휴무',
        'page': 1,
        'size': 20,
      },
    );
    expect(NoticeService.listQuery(0, kind: 'BOGUS')['kind'], isNull);
    final repo = _Repo();
    final r = await NoticeService(noticeRepository: repo)
        .getNotices(2, kind: 'EVENT');
    expect(repo.query!['kind'], 'EVENT');
    expect(repo.query!['page'], 2);
    expect(r.data!.content, hasLength(2));
  });

  test('display window: posted and not ended', () {
    final now = DateTime.utc(2026, 12, 5, 12);
    expect(NoticeService.onDisplay(_n(), now), isTrue);
    expect(
      NoticeService.onDisplay(_n(postedAt: '2026-12-01T00:00:00Z'), now),
      isTrue,
    );
    expect(
      NoticeService.onDisplay(_n(postedAt: '2026-12-06T00:00:00Z'), now),
      isFalse,
    );
    expect(
      NoticeService.onDisplay(_n(endsAt: '2026-12-05T12:00:00Z'), now),
      isFalse,
      reason: 'endsAt is exclusive',
    );
    expect(
      NoticeService.onDisplay(_n(endsAt: '2026-12-26T00:00:00Z'), now),
      isTrue,
    );
  });

  test('home keeps at most 3 notices still on display', () {
    final now = DateTime.utc(2026, 12, 5);
    final list = [
      _n(endsAt: '2026-12-04T00:00:00Z'),
      for (var i = 0; i < 4; i++) NoticeModel(id: '$i'),
    ];
    final shown = NoticeService.forHome(list, now);
    expect(shown, hasLength(3));
    expect(shown.map((n) => n.id), ['0', '1', '2']);
  });

  test('detail: 404 STO_047 comes back as is', () async {
    final repo = _Repo();
    final r = await NoticeService(noticeRepository: repo).getNotice('99');
    expect(repo.asked, '99');
    expect(r.code, NoticeService.notFoundCode);
  });
}
