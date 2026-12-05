import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/support/domain/models/support_model.dart';
import 'package:homeplus_express/features/support/domain/repositories/support_repository_interface.dart';
import 'package:homeplus_express/features/support/domain/services/support_service.dart';

/// PublicSupportService.PortalInfo (fields the app does not read left out or null).
const _portal = {
  'slug': 'homeplus-help',
  'brandName': '홈플러스 고객센터',
  'logoUrl': null,
  'content': {
    'supportInformation': {
      'responseTime': '24시간 이내',
      'openingHours': '09:00',
      'closingHours': '18:00',
      'phoneSupport': null,
      'businessHours': [
        {'day': 'Monday', 'open': true},
      ],
    },
    'contactInformation': {
      'address': null,
      'phone': '1577-3355',
      'email': 'help@example.com',
      'mapEmbedUrl': null,
    },
    'quickLinks': [],
  },
  'pages': [
    {
      'id': '1',
      'title': '이용약관',
      'slug': 'terms',
      'description': null,
      'showInFooter': true,
    },
  ],
  'ticketCategories': [],
  'kbCategories': [],
  'ticketFields': [],
};

class _Repo implements SupportRepositoryInterface {
  (String, Map<String, Object?>)? faqCall;

  @override
  Future<ApiResult<SupportPortalModel>> getPortal(String slug) async =>
      ApiResult(statusCode: 200, data: SupportPortalModel.fromJson(_portal));

  @override
  Future<ApiResult<IPage<FaqModel>>> getFaqs(
    String slug,
    Map<String, Object?> query,
  ) async {
    faqCall = (slug, query);
    return const ApiResult(statusCode: 200, data: IPage());
  }

  @override
  Future<ApiResult<List<FaqCategoryModel>>> getFaqCategories(
    String slug,
  ) async => ApiResult(
    statusCode: 200,
    data: FaqCategoryModel.listFromJson(const [
      {'id': '9', 'name': '반품', 'sortOrder': 2},
      {'id': '3', 'name': '배송', 'sortOrder': 1},
    ]),
  );

  @override
  Future<ApiResult<SupportPageModel>> getPage(
    String slug,
    String pageSlug,
  ) async => const ApiResult(statusCode: 200, data: SupportPageModel());
}

void main() {
  test('PortalInfo parses contact, answer time and pages', () {
    final p = SupportPortalModel.fromJson(_portal);
    expect(p.slug, 'homeplus-help');
    expect(p.responseTime, '24시간 이내');
    expect(p.phone, '1577-3355', reason: 'falls back to the contact phone');
    expect(p.email, 'help@example.com');
    expect(p.pages.single.slug, 'terms');
    expect(const SupportPortalModel().pages, isEmpty);
  });

  test('FaqDto page and PageDto parse', () {
    final page = FaqModel.pageFromJson({
      'content': [
        {
          'id': '4',
          'title': '배송비는?',
          'description': '<p>3,000원</p>',
          'published': true,
          'createdDate': '2026-12-01T00:00:00Z',
          'updatedDate': null,
        },
      ],
      'page': 0,
      'size': 20,
      'totalElements': 1,
      'totalPages': 1,
      'last': true,
    });
    expect(page.content.single.title, '배송비는?');
    final doc = SupportPageModel.fromJson({
      'page': {'id': '1', 'title': '이용약관', 'slug': 'terms'},
      'contents': '<h1>약관</h1>',
    });
    expect(doc.page.title, '이용약관');
    expect(doc.contents, '<h1>약관</h1>');
  });

  test('slug from the home; blank means no portal', () async {
    final repo = _Repo();
    expect(
      await SupportService(
        supportRepository: repo,
        slugSource: () async => ' homeplus-help ',
      ).resolveSlug(),
      'homeplus-help',
    );
    expect(
      await SupportService(
        supportRepository: repo,
        slugSource: () async => '  ',
      ).resolveSlug(),
      isNull,
    );
    expect(
      await SupportService(
        supportRepository: repo,
        slugSource: () async => null,
      ).resolveSlug(),
      isNull,
    );
  });

  test('FAQ keyword is trimmed, blank = all', () async {
    final repo = _Repo();
    final service = SupportService(
      supportRepository: repo,
      slugSource: () async => 'help',
    );
    await service.getFaqs('help', '  배송  ', 1);
    expect(repo.faqCall!.$1, 'help');
    expect(repo.faqCall!.$2, {
      'keyword': '배송',
      'category': null,
      'page': 1,
      'size': 20,
    });
    await service.getFaqs('help', '   ', 0);
    expect(repo.faqCall!.$1, 'help');
    expect(repo.faqCall!.$2, {
      'keyword': null,
      'category': null,
      'page': 0,
      'size': 20,
    });
  });

  test('FAQ category filter goes with the keyword; blank / bad id = all', () {
    expect(SupportService.faqQuery(' 환불 ', 0, categoryId: '3'), {
      'keyword': '환불',
      'category': '3',
      'page': 0,
      'size': 20,
    });
    expect(SupportService.faqQuery(null, 2, categoryId: ' ')['category'], null);
    expect(SupportService.faqQuery(null, 0, categoryId: 'x')['category'], null);
    expect(SupportService.faqQuery(null, 0)['category'], null);
  });

  test('FAQ categories parse and sort; FaqDto carries its category', () async {
    final service = SupportService(
      supportRepository: _Repo(),
      slugSource: () async => 'help',
    );
    final r = await service.getFaqCategories('help');
    expect(r.data!.map((c) => c.name), ['배송', '반품']);
    expect(r.data!.first.sortOrder, 1);
    final faq = FaqModel.fromJson({
      'id': '4',
      'title': '배송비는?',
      'description': '<p>3,000원</p>',
      'published': true,
      'createdDate': '2026-12-01T00:00:00Z',
      'updatedDate': null,
      'categoryId': '3',
      'categoryName': '배송',
    });
    expect(faq.categoryId, '3');
    expect(faq.categoryName, '배송');
    expect(FaqModel.fromJson({'id': '5'}).categoryName, isNull);
  });
}
