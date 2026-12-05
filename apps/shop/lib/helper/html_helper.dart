/// Item descriptions come as HTML: shown as plain text, never rendered as HTML (no WebView, no remote content).
/// Script / style blocks are dropped whole.
class HtmlHelper {
  static final _blocks = RegExp(
    r'<(script|style)\b[^>]*>[\s\S]*?</\1\s*>',
    caseSensitive: false,
  );
  static final _br = RegExp(r'<br\s*/?>', caseSensitive: false);
  static final _blockEnd = RegExp(
    r'</(p|div|li|h\d|tr)\s*>',
    caseSensitive: false,
  );
  static final _tag = RegExp(r'<[^>]+>');
  static final _blankLines = RegExp(r'\n{3,}');
  static final _numeric = RegExp(r'&#(x?)([0-9a-fA-F]+);');

  static String toPlainText(String? html) {
    if (html == null || html.isEmpty) return '';
    var text = html
        .replaceAll(_blocks, '')
        .replaceAll(_br, '\n')
        .replaceAll(_blockEnd, '\n')
        .replaceAll(_tag, '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");
    text = text.replaceAllMapped(_numeric, (m) {
      final code = int.tryParse(m[2]!, radix: m[1]!.isEmpty ? 10 : 16);
      return code == null || code > 0x10FFFF ? '' : String.fromCharCode(code);
    });
    return text.replaceAll('&amp;', '&').replaceAll(_blankLines, '\n\n').trim();
  }
}
