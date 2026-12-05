import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/helper/html_helper.dart';

void main() {
  test('HTML description becomes plain text', () {
    expect(
      HtmlHelper.toPlainText(
        '<p>Fresh &amp; cold</p><script>alert(1)</script><br/>2&nbsp;L &lt;b&gt; &#44032;',
      ),
      'Fresh & cold\n\n2 L <b> 가',
    );
    expect(HtmlHelper.toPlainText(null), '');
    expect(HtmlHelper.toPlainText('<style>p{}</style>  '), '');
  });
}
