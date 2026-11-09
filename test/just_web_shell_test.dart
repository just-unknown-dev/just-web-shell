import 'dart:convert';
import 'dart:io';

import 'package:just_web_shell/build.dart';
import 'package:just_web_shell/head.dart' show applyHead;
import 'package:test/test.dart';

const site = SiteIdentity(
  name: 'Example',
  baseUrl: 'https://example.com',
  description: 'An example site.',
  image: ShareImage('/og.png', alt: 'Example'),
  publisherId: 'https://example.com/#org',
);

final template = ShellTemplate.starterIndexHtml(
  title: 'Example',
  description: 'Fallback.',
  background: '#101010',
);

PageHead head(String path, {bool noindex = false}) => PageHead(
  path: path,
  title: 'T $path',
  description: 'D $path',
  noindex: noindex,
);

ShellPage page(String path, {bool noindex = false}) => ShellPage(
  head: head(path, noindex: noindex),
  body: '<main id="main"><h1>$path</h1></main>',
);

void main() {
  group('html', () {
    test('escapes text, attributes and script JSON', () {
      expect(
        escapeHtml('<a href="x">&\''),
        '&lt;a href=&quot;x&quot;&gt;&amp;&#39;',
      );
      expect(escapeJsonForScript('{"a":"</script>"}'), isNot(contains('</')));
      expect(jsonDecode(escapeJsonForScript('{"a":"</script>"}')), {
        'a': '</script>',
      });
    });

    test('links: safe ones only, external ones in a new tab', () {
      expect(safeHref('/docs'), '/docs');
      expect(safeHref('https://x.dev'), 'https://x.dev');
      expect(safeHref('javascript:alert(1)'), isNull);
      expect(safeHref('//evil.dev'), isNull);
      expect(htmlLink('Docs', '/docs'), '<a href="/docs">Docs</a>');
      expect(htmlLink('X', 'https://x.dev'), contains('target="_blank"'));
    });
  });

  group('PageHead', () {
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
      expect(
        h,
        contains('<link rel="canonical" href="https://example.com/a">'),
      );
      expect(
        h,
        contains(
          '<meta property="og:image" content="https://example.com/og.png">',
        ),
      );
      expect(h, contains('summary_large_image'));
      expect(h, contains('as="font" type="font/woff2" crossorigin'));
      expect(h, contains('"@context": "https://schema.org"'));
    });

    test('a noindex page has no canonical link', () {
      final h = head('/x', noindex: true).render(site);
      expect(h, contains('noindex, nofollow'));
      expect(h, isNot(contains('rel="canonical"')));
    });
  });

  group('JsonLd', () {
    test('durations and videos with clips', () {
      expect(isoDuration(const Duration(seconds: 90)), 'PT1M30S');
      expect(isoDuration(const Duration(hours: 1, seconds: 5)), 'PT1H5S');
      expect(isoDuration(Duration.zero), 'PT0S');
      final v = JsonLd.video(
        site,
        path: '/',
        key: 'trailer',
        name: 'N',
        description: 'D',
        thumbnails: ['/t.webp'],
        uploadDate: '2026-11-08',
        duration: const Duration(seconds: 90),
        clips: const [VideoClip('Intro', 0, 16), VideoClip('More', 16, 90)],
      );
      expect(v['thumbnailUrl'], ['https://example.com/t.webp']);
      expect(v['publisher'], {'@id': 'https://example.com/#org'});
      expect((v['hasPart'] as List).length, 2);
    });
  });

  group('ShellTemplate', () {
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
      expect(once, contains('<div id="static-shell" class="x">'));
      final twice = ShellTemplate(
        once,
      ).fill(head: '<title>B</title>', body: '<p>B</p>');
      expect(twice, contains('<title>B</title>'));
      expect(twice, isNot(contains('<title>A</title>')));
    });

    test('names the slot a template lacks', () {
      expect(
        () => ShellTemplate('<html></html>'),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('SEO_HEAD'),
          ),
        ),
      );
    });
  });

  group('ShellSite', () {
    final shell = ShellSite(
      site: site,
      template: template,
      pages: [page('/'), page('/docs/a'), page('/hidden', noindex: true)],
      notFound: page('/404'),
      css: 'main{}',
      files: const {
        'static/x.txt': [120],
      },
      buildDate: DateTime.utc(2026, 11, 10),
    );

    test('a file per page, served with clean URLs', () {
      expect(ShellSite.fileFor('/'), 'index.html');
      expect(ShellSite.fileFor('/docs/a'), 'docs/a.html');
      expect(ShellSite.fileFor('/docs/a/'), 'docs/a.html');
      final files = shell.build();
      expect(
        files.keys,
        containsAll([
          'index.html',
          'docs/a.html',
          'hidden.html',
          '404.html',
          'sitemap.xml',
          'robots.txt',
          'static/x.txt',
        ]),
      );
      final html = utf8.decode(files['docs/a.html']!);
      expect(html, contains('<h1>/docs/a</h1>'));
      expect(html, contains(ShellTemplate.baseCss));
      expect(html, contains('main{}'));
    });

    test('404.html and noindex pages stay out of search', () {
      final text = shell.textFiles();
      expect(text['404.html'], contains('noindex, nofollow'));
      expect(
        text['sitemap.xml'],
        contains('<loc>https://example.com/docs/a</loc>'),
      );
      expect(text['sitemap.xml'], isNot(contains('/hidden')));
      expect(text['sitemap.xml'], contains('<lastmod>2026-11-10</lastmod>'));
      expect(text['robots.txt'], contains('Disallow: /404'));
      expect(
        text['robots.txt'],
        contains('Sitemap: https://example.com/sitemap.xml'),
      );
    });

    test('two pages in one file is an error', () {
      final bad = ShellSite(
        site: site,
        template: template,
        pages: [page('/a'), page('/a/')],
        notFound: page('/404'),
      );
      expect(bad.build, throwsStateError);
    });
  });

  group('WebFontSet', () {
    test('names fonts by their content and preloads the marked ones', () {
      const a = WebFont('Inter', 400, 'Inter-Regular', preload: true);
      const b = WebFont('Inter', 600, 'Inter-SemiBold');
      final fonts = WebFontSet(
        {
          a: [1, 2, 3],
          b: [4, 5, 6],
        },
        extras: const {
          'OFL.txt': [7],
        },
      );
      expect(
        fonts.pathOf(a),
        matches(RegExp(r'^static/fonts/Inter-Regular\.[0-9a-f]{12}\.woff2$')),
      );
      expect(fonts.pathOf(a), isNot(fonts.pathOf(b)));
      expect(
        fonts.css,
        contains("font-family:'Inter';font-style:normal;font-weight:600"),
      );
      expect(fonts.preloads.map((l) => l.href), ['/${fonts.pathOf(a)}']);
      expect(
        fonts.files.keys,
        containsAll([fonts.pathOf(a), fonts.pathOf(b), 'static/fonts/OFL.txt']),
      );
      // Equal fonts made apart find the same file.
      expect(
        fonts.pathOf(WebFont('Inter', 400, 'Inter-Regular', preload: true)),
        fonts.pathOf(a),
      );
    });
  });

  group('HostingRules', () {
    const rules = HostingRules(
      redirects: {'/docs': '/docs/intro', '/a.b': '/'},
    );

    test('Firebase: clean URLs, regex redirects and headers, no rewrite', () {
      final h = rules.firebase();
      expect(h['cleanUrls'], isTrue);
      expect(h['trailingSlash'], isFalse);
      expect(h.containsKey('rewrites'), isFalse);
      final redirects = h['redirects'] as List;
      expect(redirects.first, {
        'regex': r'^/docs$',
        'destination': '/docs/intro',
        'type': 301,
      });
      expect(
        RegExp((redirects[1] as Map)['regex'] as String).hasMatch('/a.b'),
        isTrue,
      );
      expect(
        RegExp((redirects[1] as Map)['regex'] as String).hasMatch('/axb'),
        isFalse,
      );
      for (final rule in h['headers'] as List) {
        expect((rule as Map).containsKey('regex'), isTrue);
      }
    });

    test('the default cache rules', () {
      String? cacheFor(String path) {
        for (final r in HostingRules.flutterCache) {
          if (RegExp(r.pattern).hasMatch(path)) return r.cacheControl;
        }
        return null;
      }

      expect(cacheFor('/docs/ecs'), HostingRules.noCache);
      expect(cacheFor('/main.dart.wasm'), HostingRules.noCache);
      expect(
        cacheFor('/static/fonts/Inter.0123456789ab.woff2'),
        HostingRules.forever,
      );
      expect(cacheFor('/assets/x.webp'), isNull);
    });

    test('writes only the hosting section of firebase.json', () {
      final dir = Directory.systemTemp.createTempSync('just_web_shell');
      addTearDown(() => dir.deleteSync(recursive: true));
      final path = '${dir.path}/firebase.json';
      File(path).writeAsStringSync('{"flutter": {"x": 1}, "hosting": {}}');
      expect(writeFirebaseHosting(path, rules), isTrue);
      expect(writeFirebaseHosting(path, rules), isFalse);
      final config = jsonDecode(File(path).readAsStringSync()) as Map;
      expect(config['flutter'], {'x': 1});
      expect((config['hosting'] as Map)['cleanUrls'], isTrue);
    });
  });

  test('applyHead does nothing off the web', () {
    applyHead(site, head('/a'));
  });
}
