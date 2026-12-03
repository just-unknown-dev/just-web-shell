import 'dart:convert';

import 'package:just_web_shell/just_web_shell.dart';
import 'package:test/test.dart';

void main() {
  test('escapeHtml escapes text and attribute values', () {
    expect(
      escapeHtml('<a href="x">&\''),
      '&lt;a href=&quot;x&quot;&gt;&amp;&#39;',
    );
  });

  test('escapeJsonForScript keeps the script open and the JSON the same', () {
    const json = '{"a":"</script><!--"}';
    expect(escapeJsonForScript(json), isNot(contains('<')));
    expect(jsonDecode(escapeJsonForScript(json)), {'a': '</script><!--'});
  });

  group('safeHref', () {
    for (final ok in [
      '/docs',
      'docs/a',
      './a',
      '../a',
      '#top',
      '?q=1',
      'https://x.dev',
      'HTTPS://x.dev',
      'http://x.dev/a:b',
      'mailto:a@x.dev',
      'tel:+123',
      'a/b:c',
    ]) {
      test('lets through $ok', () => expect(safeHref(ok), ok));
    }
    for (final bad in [
      'javascript:alert(1)',
      'JavaScript:alert(1)',
      ' javascript:alert(1)',
      'java\tscript:alert(1)',
      'java\nscript:alert(1)',
      'data:text/html,<p>',
      'vbscript:x',
      '//evil.dev',
      r'/\evil.dev',
      r'\evil.dev',
      '',
    ]) {
      test('refuses ${jsonEncode(bad)}', () => expect(safeHref(bad), isNull));
    }
    test('trims', () => expect(safeHref('  /docs '), '/docs'));
  });

  test('isExternalHref: only other web sites', () {
    expect(isExternalHref('https://x.dev'), isTrue);
    expect(isExternalHref('http://x.dev'), isTrue);
    expect(isExternalHref('//x.dev'), isTrue);
    expect(isExternalHref('/docs'), isFalse);
    expect(isExternalHref('#top'), isFalse);
    expect(isExternalHref('docs/a'), isFalse);
    expect(isExternalHref('mailto:a@x.dev'), isFalse);
  });

  group('htmlLink', () {
    test('links on the site stay in the tab', () {
      expect(htmlLink('Docs', '/docs'), '<a href="/docs">Docs</a>');
      expect(htmlLink('Top', '#top'), '<a href="#top">Top</a>');
    });

    test('links to other sites open a new tab', () {
      expect(
        htmlLink('X', 'https://x.dev'),
        '<a href="https://x.dev" rel="noopener" target="_blank">X</a>',
      );
    });

    test('escapes the label, the href and the class', () {
      expect(
        htmlLink('<b>', '/a?x=1&y=2', cls: '"><script>'),
        '<a href="/a?x=1&amp;y=2" class="&quot;&gt;&lt;script&gt;">'
        '&lt;b&gt;</a>',
      );
    });

    test('an unsafe href leaves the label as text', () {
      expect(htmlLink('<Click>', 'javascript:alert(1)'), '&lt;Click&gt;');
    });
  });
}
