import 'package:just_web_shell/just_web_shell.dart';
import 'package:test/test.dart';

void main() {
  const site = SiteIdentity(name: 'X', baseUrl: 'https://example.com/');

  test('absolute URLs ignore a final / on baseUrl', () {
    expect(site.origin, 'https://example.com');
    expect(site.absolute('/'), 'https://example.com');
    expect(site.absolute(''), 'https://example.com');
    expect(site.absolute('/docs/a'), 'https://example.com/docs/a');
    expect(site.absolute('og.png'), 'https://example.com/og.png');
    expect(site.websiteId, 'https://example.com/#website');
  });

  test('full and protocol-relative URLs', () {
    expect(site.absolute('https://cdn.dev/a'), 'https://cdn.dev/a');
    expect(site.absolute('http://cdn.dev/a'), 'http://cdn.dev/a');
    expect(site.absolute('//cdn.dev/a'), 'https://cdn.dev/a');
  });

  test('at moves the site and keeps the rest', () {
    const full = SiteIdentity(
      name: 'X',
      baseUrl: 'https://example.com',
      publisherId: 'https://example.com/#org',
      twitterSite: '@x',
    );
    final preview = full.at('https://x--preview.web.app/');
    expect(preview.absolute('/a'), 'https://x--preview.web.app/a');
    expect(preview.publisherId, full.publisherId);
    expect(preview.twitterSite, '@x');
  });
}
