import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/features/category/domain/models/category_model.dart';

void main() {
  test('parses a list and tolerates missing fields', () {
    final list = CategoryModel.listFromJson([
      {'id': 'c1', 'name': '과일', 'color': '#10b981'},
      {'id': 'c2'},
      'not a map',
    ]);
    expect(list.length, 2);
    expect(list.first.name, '과일');
    expect(list.first.color, '#10b981');
    expect(list.last.name, isNull);
    expect(list.last.color, isNull);
  });

  test('non-list data gives an empty list', () {
    expect(CategoryModel.listFromJson(null), isEmpty);
    expect(CategoryModel.listFromJson({'content': []}), isEmpty);
  });
}
