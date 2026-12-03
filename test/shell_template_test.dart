import 'package:just_web_shell/just_web_shell.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  test('fills its slots and can be filled again', () {
    final t = ShellTemplate(template);
    final once = t.fill(
      head: '<title>A</title>',
      body: '<p>A</p>',
      css: 'p{}',
      shellClass: 'x',
    );
    expect(once, contains('<title>A</title>'));
    expect(once, isNot(contains('Fallback.')));
    expect(once, contains('/*SHELL_CSS*/\np{}\n/*/SHELL_CSS*/'));
    expect(once, contains('<div id="static-shell" class="x">'));
    expect(once, contains('<!--SEO_BODY-->\n<p>A</p>\n<!--/SEO_BODY-->'));
    final twice = ShellTemplate(
      once,
    ).fill(head: '<title>B</title>', body: '<p>B</p>', shellClass: 'y');
    expect(twice, contains('<title>B</title>'));
    expect(twice, isNot(contains('<title>A</title>')));
    expect(twice, contains('<div id="static-shell" class="y">'));
    final thrice = ShellTemplate(twice).fill(head: '', body: '');
    expect(thrice, contains('<div id="static-shell">'));
  });

  test('keeps the shell div\'s other attributes and escapes its class', () {
    final t = ShellTemplate(
      template.replaceFirst(
        '<div id="static-shell">',
        '<div id="static-shell" class="old" data-x="1">',
      ),
    );
    expect(
      t.fill(head: '', body: '', shellClass: '"a'),
      contains('<div id="static-shell" class="&quot;a" data-x="1">'),
    );
  });

  test('content that looks like a marker does not move the slots', () {
    final out = ShellTemplate(
      template,
    ).fill(head: '<title>/*SHELL_CSS*/</title>', body: '<p>B</p>', css: 'x{}');
    expect(out, contains('<title>/*SHELL_CSS*/</title>'));
    expect(out, contains('/*SHELL_CSS*/\nx{}\n/*/SHELL_CSS*/'));
  });

  group('refuses a template', () {
    test('without a slot, naming it', () {
      expect(
        () => ShellTemplate(template.replaceFirst('<!--SEO_HEAD-->', '')),
        throwsShell('SEO_HEAD'),
      );
    });

    test('with a marker twice', () {
      expect(
        () => ShellTemplate(
          template.replaceFirst('</body>', '<!--SEO_BODY--></body>'),
        ),
        throwsShell('2 times'),
      );
    });

    test('with a pair the wrong way round', () {
      final swapped = template
          .replaceFirst('<!--SEO_HEAD-->', '@@')
          .replaceFirst('<!--/SEO_HEAD-->', '<!--SEO_HEAD-->')
          .replaceFirst('@@', '<!--/SEO_HEAD-->');
      expect(() => ShellTemplate(swapped), throwsShell('head slot'));
    });

    test('with the body outside the shell', () {
      final outside = template
          .replaceFirst('<!--SEO_BODY--><!--/SEO_BODY-->', '')
          .replaceFirst('<body>', '<body><!--SEO_BODY--><!--/SEO_BODY-->');
      expect(() => ShellTemplate(outside), throwsShell('not inside'));
    });

    test('that never starts Flutter', () {
      expect(
        () => ShellTemplate(template.replaceFirst('flutter_bootstrap.js', '')),
        throwsShell('flutter_bootstrap.js'),
      );
    });
  });

  test('the starter has the hand-over and its language', () {
    final t = ShellTemplate.starterIndexHtml(
      title: 'A',
      description: 'B',
      lang: 'de',
      headExtra: '<link rel="x">',
    );
    expect(t, contains('<html lang="de">'));
    expect(t, contains(ShellTemplate.handoffScript));
    expect(t, contains('<link rel="x">'));
    expect(t, contains(r'$FLUTTER_BASE_HREF'));
  });
}
