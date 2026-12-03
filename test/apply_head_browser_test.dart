@TestOn('browser')
library;

import 'package:just_web_shell/just_web_shell.dart';
import 'package:test/test.dart';
import 'package:web/web.dart' as web;

import 'fixtures.dart';

void main() {
  final docHead = web.document.head!;

  String? attribute(String selector, String name) =>
      docHead.querySelector(selector)?.getAttribute(name);

  setUp(() {
    for (final selector in [
      'meta[name="description"]',
      'meta[name="robots"]',
      'meta[property^="og:"]',
      'meta[name^="twitter:"]',
      'link[rel="canonical"]',
    ]) {
      final found = docHead.querySelectorAll(selector);
      for (var i = 0; i < found.length; i++) {
        (found.item(i)! as web.Element).remove();
      }
    }
    // What a page's HTML might already have.
    docHead.appendChild(
      web.document.createElement('meta')
        ..setAttribute('name', 'description')
        ..setAttribute('content', 'Old.'),
    );
  });

  test('updates the tags there and adds the missing ones', () {
    applyHead(site, head('/docs/a'));
    expect(web.document.title, 'T /docs/a');
    expect(docHead.querySelectorAll('meta[name="description"]').length, 1);
    expect(attribute('meta[name="description"]', 'content'), 'D /docs/a');
    expect(
      attribute('meta[name="robots"]', 'content'),
      'index, follow, max-image-preview:large',
    );
    expect(
      attribute('link[rel="canonical"]', 'href'),
      'https://example.com/docs/a',
    );
    expect(
      attribute('meta[property="og:url"]', 'content'),
      'https://example.com/docs/a',
    );
    expect(attribute('meta[property="og:type"]', 'content'), 'website');
    expect(attribute('meta[name="twitter:title"]', 'content'), 'T /docs/a');
  });

  test('a noindex page loses its canonical link, and the next gets one', () {
    applyHead(site, head('/a'));
    applyHead(site, head('/missing', noindex: true));
    expect(docHead.querySelector('link[rel="canonical"]'), isNull);
    expect(attribute('meta[name="robots"]', 'content'), 'noindex, nofollow');
    applyHead(site, head('/b'));
    expect(docHead.querySelectorAll('link[rel="canonical"]').length, 1);
    expect(attribute('link[rel="canonical"]', 'href'), 'https://example.com/b');
  });
}
