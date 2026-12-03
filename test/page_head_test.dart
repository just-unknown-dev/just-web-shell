import 'dart:convert';

import 'package:just_web_shell/just_web_shell.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  test('writes title, description, canonical, share tags and JSON-LD', () {
    final h = PageHead(
      path: '/a',
      title: 'A & B',
      description: 'About <a>.',
      jsonLd: [JsonLd.webPage(site, head('/a'))],
      links: const [LinkTag.preloadFont('/f.woff2')],
    ).render(site);
    expect(h, contains('<title>A &amp; B</title>'));
    expect(h, contains('content="About &lt;a&gt;."'));
    expect(h, contains('<link rel="canonical" href="https://example.com/a">'));
    expect(
      h,
      contains(
        '<meta property="og:image" content="https://example.com/og.png">',
      ),
    );
    expect(h, contains('<meta property="og:image:alt" content="Example">'));
    expect(h, contains('summary_large_image'));
    expect(h, contains('as="font" type="font/woff2" crossorigin'));
    expect(h, contains('"@context": "https://schema.org"'));
  });

  test('JSON-LD cannot end its script', () {
    final h = PageHead(
      path: '/a',
      title: 'A',
      description: 'D',
      jsonLd: const [
        {'@type': 'Thing', 'name': '</script><script>alert(1)</script>'},
      ],
    ).render(site);
    final script = h.substring(h.indexOf('application/ld+json">') + 21);
    final json = script.substring(0, script.indexOf('</script>'));
    expect((jsonDecode(json) as Map<String, Object?>)['@graph'], [
      {'@type': 'Thing', 'name': '</script><script>alert(1)</script>'},
    ]);
  });

  test('a noindex page has no canonical link', () {
    final h = head('/x', noindex: true).render(site);
    expect(h, contains('<meta name="robots" content="noindex, nofollow">'));
    expect(h, isNot(contains('rel="canonical"')));
  });

  test('without a picture, a summary card', () {
    const bare = SiteIdentity(name: 'X', baseUrl: 'https://x.dev');
    final h = head('/').render(bare);
    expect(h, contains('content="summary"'));
    expect(h, isNot(contains('og:image')));
  });

  test('copyWith changes only what it is given', () {
    const a = PageHead(
      path: '/a',
      title: 'A',
      description: 'D',
      ogType: 'article',
      image: ShareImage('/a.png'),
      links: [LinkTag('alternate', '/a.md', type: 'text/markdown')],
    );
    final b = a.copyWith(noindex: true, title: 'B');
    expect(b.title, 'B');
    expect(b.noindex, isTrue);
    expect(b.path, '/a');
    expect(b.ogType, 'article');
    expect(b.image?.src, '/a.png');
    expect(b.links.single.href, '/a.md');
    expect(a.robots, 'index, follow, max-image-preview:large');
    expect(b.robots, 'noindex, nofollow');
  });

  test('MetaTag and LinkTag escape their values', () {
    expect(
      const MetaTag.name('theme-color', '"#000"').render(),
      '<meta name="theme-color" content="&quot;#000&quot;">',
    );
    expect(
      const MetaTag.property('og:video', '/v.mp4').render(),
      '<meta property="og:video" content="/v.mp4">',
    );
    expect(
      const LinkTag(
        'alternate',
        '/de/a',
        hreflang: 'de',
        media: '(min-width: 600px)',
        title: 'A & B',
      ).render(),
      '<link rel="alternate" href="/de/a" title="A &amp; B" hreflang="de" '
      'media="(min-width: 600px)">',
    );
  });
}
