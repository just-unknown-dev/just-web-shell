import 'dart:convert';

import 'package:just_web_shell/just_web_shell.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  final shell = ShellSite(
    site: site,
    template: template,
    pages: [
      page('/'),
      page('/docs/a', shellClass: 'docs'),
      page('/hidden', noindex: true),
    ],
    notFound: page('/404'),
    css: 'main{}',
    links: const [LinkTag.preloadFont('/f.woff2')],
    files: const {
      'static/x.txt': [120],
    },
  );

  group('fileFor', () {
    test('a file per page, served with clean URLs', () {
      expect(ShellSite.fileFor('/'), 'index.html');
      expect(ShellSite.fileFor('/docs/a'), 'docs/a.html');
      expect(ShellSite.fileFor('/docs/a/'), 'docs/a.html');
    });

    for (final bad in [
      '',
      'docs',
      '//a',
      '/a//b',
      '/../x',
      '/a/./b',
      r'/a\b',
      '/a?x=1',
      '/a#b',
    ]) {
      test('refuses "$bad"', () {
        expect(() => ShellSite.fileFor(bad), throwsA(isA<WebShellException>()));
      });
    }
  });

  test('every page, the 404, the sitemap, robots.txt and the files', () {
    final files = shell.build();
    expect(
      files.keys,
      unorderedEquals([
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
    expect(html, contains('<div id="static-shell" class="docs">'));
    expect(html, contains(ShellTemplate.baseCss));
    expect(html, contains('main{}'));
    expect(html, contains('<link rel="preload" href="/f.woff2"'));
  });

  test('404.html and noindex pages stay out of search', () {
    final text = shell.textFiles();
    expect(text['404.html'], contains('noindex, nofollow'));
    expect(text['404.html'], contains('<link rel="preload" href="/f.woff2"'));
    expect(
      text['sitemap.xml'],
      contains('<loc>https://example.com/docs/a</loc>'),
    );
    expect(text['sitemap.xml'], isNot(contains('/hidden')));
    expect(text['robots.txt'], contains('Disallow: /404'));
    expect(
      text['robots.txt'],
      contains('Sitemap: https://example.com/sitemap.xml'),
    );
  });

  group('sitemap lastmod', () {
    ShellSite withDates({DateTime? buildDate}) => ShellSite(
      site: site,
      template: template,
      pages: [
        page('/'),
        page('/a', lastModified: DateTime.utc(2026, 1, 2)),
      ],
      notFound: page('/404'),
      buildDate: buildDate,
    );

    test('only for pages that say when they changed', () {
      final xml = withDates().textFiles()['sitemap.xml']!;
      expect('<lastmod>'.allMatchesIn(xml), 1);
      expect(xml, contains('<lastmod>2026-01-02</lastmod>'));
    });

    test('the build date for the rest when given', () {
      final xml = withDates(
        buildDate: DateTime.utc(2026, 11, 10),
      ).textFiles()['sitemap.xml']!;
      expect(xml, contains('<lastmod>2026-11-10</lastmod>'));
      expect(xml, contains('<lastmod>2026-01-02</lastmod>'));
    });
  });

  group('refuses', () {
    ShellSite with_(List<ShellPage> pages, {Map<String, List<int>>? files}) =>
        ShellSite(
          site: site,
          template: template,
          pages: pages,
          notFound: page('/404'),
          files: files ?? const {},
        );

    test('two pages in one file', () {
      expect(with_([page('/a'), page('/a/')]).build, throwsShell('a.html'));
    });

    test('a page where the site writes its own file', () {
      expect(with_([page('/404')]).build, throwsShell('404.html'));
    });

    test('a file outside the site', () {
      expect(
        with_(
          [page('/')],
          files: const {
            '../x': [1],
          },
        ).build,
        throwsShell('../x'),
      );
    });

    test('a file that is also a page', () {
      expect(
        with_(
          [page('/a')],
          files: const {
            'a.html': [1],
          },
        ).build,
        throwsShell('both a page and a file'),
      );
    });
  });
}

extension on String {
  int allMatchesIn(String s) => allMatches(s).length;
}
