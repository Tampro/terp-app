import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/inquiry/domain/models/inquiry_model.dart';
import 'package:homeplus_express/features/inquiry/domain/repositories/inquiry_repository_interface.dart';
import 'package:homeplus_express/features/inquiry/domain/services/inquiry_service.dart';

/// InquiryDtos.InquiryDto.
const _inquiry = {
  'id': '3',
  'kind': 'ONE_TO_ONE',
  'category': 'DELIVERY',
  'orderNo': 'HE-20261128-000001',
  'storeId': null,
  'itemId': null,
  'itemName': null,
  'title': '계란이 깨져서 왔어요',
  'body': '두 개가 깨졌습니다.',
  'secret': false,
  'authorName': 'H**',
  'status': 'ANSWERED',
  'hidden': false,
  'answer': '죄송합니다.',
  'answeredAt': '2026-12-01T03:00:00Z',
  'createdDate': '2026-12-01T01:00:00Z',
  'customerId': null,
  'photos': [
    {
      'id': '1',
      'fileName': 'egg.jpg',
      'size': 1024,
      'viewUrl': null,
      'expiresAt': 0,
    },
  ],
};

/// InquiryDtos.QuestionDto: someone else's secret question.
const _secret = {
  'id': '8',
  'authorName': 'K**',
  'secret': true,
  'body': null,
  'status': 'OPEN',
  'answer': null,
  'answeredAt': null,
  'createdDate': '2026-12-02T01:00:00Z',
};

class _Repo implements InquiryRepositoryInterface {
  AskInquiryBody? asked;

  @override
  Future<ApiResult<InquiryModel>> ask(AskInquiryBody body) async {
    asked = body;
    return const ApiResult(statusCode: 200, data: InquiryModel());
  }

  @override
  Future<ApiResult<IPage<InquiryModel>>> getMine(int page, int size) async =>
      const ApiResult(statusCode: 200, data: IPage());

  @override
  Future<ApiResult<InquiryModel>> get(String id) async =>
      const ApiResult(statusCode: 200, data: InquiryModel());

  @override
  Future<ApiResult<dynamic>> delete(String id) async =>
      const ApiResult(statusCode: 200);

  @override
  Future<ApiResult<IPage<QuestionModel>>> getItemQuestions(
    String itemId,
    int page,
    int size,
  ) async => ApiResult(
    statusCode: 200,
    data: QuestionModel.pageFromJson({
      'content': [_secret],
      'page': 0,
      'size': size,
      'totalElements': 1,
      'totalPages': 1,
      'last': true,
    }),
  );
}

void main() {
  test('InquiryDto and QuestionDto parse', () {
    final q = InquiryModel.fromJson(_inquiry);
    expect(InquiryKind.fromApi(q.kind), InquiryKind.oneToOne);
    expect(InquiryCategory.fromApi(q.category), InquiryCategory.delivery);
    expect(q.isOpen, isFalse);
    expect(q.answer, '죄송합니다.');
    expect(q.photos.single.viewUrl, isNull);
    final s = QuestionModel.fromJson(_secret);
    expect(s.isMasked, isTrue);
    expect(InquiryStatus.labelKey(s.status), 'iq_st_open');
  });

  test('ask body per kind', () {
    expect(
      const AskInquiryBody(
        kind: InquiryKind.oneToOne,
        category: InquiryCategory.order,
        title: ' 배송 문의 ',
        body: ' 언제 오나요? ',
        orderNo: 'HE-1',
        storeId: '7',
        secret: true,
      ).toJson(),
      {
        'kind': 'ONE_TO_ONE',
        'category': 'ORDER',
        'title': '배송 문의',
        'body': '언제 오나요?',
        'orderNo': 'HE-1',
        'storeId': null,
        'itemId': null,
        'secret': false,
      },
    );
    expect(
      const AskInquiryBody(
        kind: InquiryKind.product,
        category: InquiryCategory.other,
        title: 'ignored',
        body: '유통기한이 언제인가요?',
        orderNo: 'HE-1',
        storeId: '7',
        itemId: '11',
        secret: true,
      ).toJson(),
      {
        'kind': 'PRODUCT',
        'category': null,
        'title': null,
        'body': '유통기한이 언제인가요?',
        'orderNo': null,
        'storeId': 7,
        'itemId': 11,
        'secret': true,
      },
    );
  });

  test('missing fields are refused before sending', () async {
    expect(
      InquiryService.problem(
        const AskInquiryBody(kind: InquiryKind.oneToOne, title: 't', body: 'b'),
      ),
      'iq_fill_all',
    );
    expect(
      InquiryService.problem(
        const AskInquiryBody(kind: InquiryKind.product, body: 'b', itemId: '1'),
      ),
      'iq_fill_all',
    );
    expect(
      InquiryService.problem(
        AskInquiryBody(
          kind: InquiryKind.product,
          body: 'x' * 1001,
          storeId: '7',
          itemId: '1',
        ),
      ),
      'iq_fill_all',
    );
    final repo = _Repo();
    final service = InquiryService(inquiryRepository: repo);
    final refused = await service.ask(
      const AskInquiryBody(kind: InquiryKind.oneToOne, body: ' '),
    );
    expect(refused.code, InquiryService.localProblemCode);
    expect(repo.asked, isNull);
    await service.ask(
      const AskInquiryBody(
        kind: InquiryKind.oneToOne,
        category: InquiryCategory.other,
        title: 't',
        body: 'b',
      ),
    );
    expect(repo.asked, isNotNull);
  });

  test('item questions use the default page size', () async {
    final service = InquiryService(inquiryRepository: _Repo());
    final r = await service.getItemQuestions('11', 0);
    expect(r.data?.size, 20);
    expect(r.data?.content.single.isMasked, isTrue);
  });
}
