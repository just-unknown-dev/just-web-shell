import 'package:just_web_shell/just_web_shell.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  test('isoDuration', () {
    expect(isoDuration(const Duration(seconds: 90)), 'PT1M30S');
    expect(isoDuration(const Duration(hours: 1, seconds: 5)), 'PT1H5S');
    expect(isoDuration(const Duration(hours: 2)), 'PT2H');
    expect(isoDuration(Duration.zero), 'PT0S');
  });

  test('a graph has the schema.org context', () {
    expect(JsonLd.graph(const []), {
      '@context': 'https://schema.org',
      '@graph': <Object?>[],
    });
  });

  test('organization leaves out what it is not given', () {
    final o = JsonLd.organization(
      id: 'https://example.com/#org',
      name: 'Org',
      url: 'https://example.com',
    );
    expect(o.keys, ['@type', '@id', 'name', 'url']);
  });

  test('website and web page point at each other', () {
    final w = JsonLd.website(
      const SiteIdentity(
        name: 'X',
        baseUrl: 'https://example.com/',
        publisherId: 'https://example.com/#org',
      ),
    );
    expect(w['url'], 'https://example.com');
    expect(w['@id'], 'https://example.com/#website');
    expect(w['publisher'], {'@id': 'https://example.com/#org'});
    final p = JsonLd.webPage(site, head('/a'), type: 'AboutPage');
    expect(p['@type'], 'AboutPage');
    expect(p['@id'], 'https://example.com/a#webpage');
    expect(p['isPartOf'], {'@id': site.websiteId});
  });

  test('videos with clips', () {
    final v = JsonLd.video(
      site,
      path: '/',
      key: 'trailer',
      name: 'N',
      description: 'D',
      thumbnails: ['/t.webp', 'https://cdn.dev/t.jpg'],
      uploadDate: '2026-11-08',
      duration: const Duration(seconds: 90),
      clips: const [VideoClip('Intro', 0, 16), VideoClip('More', 16, 90)],
    );
    expect(v['@id'], 'https://example.com#video-trailer');
    expect(v['thumbnailUrl'], [
      'https://example.com/t.webp',
      'https://cdn.dev/t.jpg',
    ]);
    expect(v['duration'], 'PT1M30S');
    expect(v['publisher'], {'@id': 'https://example.com/#org'});
    expect(v.containsKey('isFamilyFriendly'), isFalse);
    expect((v['hasPart']! as List).length, 2);
    final family = JsonLd.video(
      site,
      path: '/',
      key: 'k',
      name: 'N',
      description: 'D',
      thumbnails: const [],
      uploadDate: '2026-11-08',
      duration: Duration.zero,
      familyFriendly: true,
    );
    expect(family['isFamilyFriendly'], isTrue);
    expect(family.containsKey('hasPart'), isFalse);
  });

  test('software, article, breadcrumbs and item lists', () {
    final s = JsonLd.software(
      site,
      path: '/',
      name: 'Engine',
      description: 'D',
      version: '2.0.0',
      operatingSystem: 'Web',
      license: 'BSD-3-Clause',
    );
    expect(s['softwareVersion'], '2.0.0');
    expect(s['license'], 'BSD-3-Clause');
    final a = JsonLd.article(site, head('/docs/a'), keywords: ['a', 'b']);
    expect(a['headline'], 'T /docs/a');
    expect(a['keywords'], 'a, b');
    expect(a['mainEntityOfPage'], {
      '@id': 'https://example.com/docs/a#webpage',
    });
    final crumbs = JsonLd.breadcrumbs(site, [('Docs', '/docs'), ('A', '/a')]);
    expect((crumbs['itemListElement']! as List).last, {
      '@type': 'ListItem',
      'position': 2,
      'name': 'A',
      'item': 'https://example.com/a',
    });
    final list = JsonLd.itemList(site, [('A', '/a')]);
    expect(list['numberOfItems'], 1);
  });
}
