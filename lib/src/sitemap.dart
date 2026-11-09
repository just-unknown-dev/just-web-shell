import 'html.dart';
import 'site_identity.dart';

/// [d] as `yyyy-mm-dd`.
String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// One `<url>` of a sitemap: the page at [path], changed on [lastmod],
/// ranked [priority] from 0 to 1.
final class SitemapEntry {
  const SitemapEntry(this.path, {required this.lastmod, this.priority = 0.5});

  final String path;
  final DateTime lastmod;
  final double priority;
}

/// `sitemap.xml` for [entries] on [site].
String buildSitemap(SiteIdentity site, List<SitemapEntry> entries) {
  final b = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
    ..writeln('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">');
  for (final e in entries) {
    b
      ..writeln('  <url>')
      ..writeln('    <loc>${escapeHtml(site.absolute(e.path))}</loc>')
      ..writeln('    <lastmod>${isoDate(e.lastmod)}</lastmod>')
      ..writeln('    <priority>${e.priority.toStringAsFixed(1)}</priority>')
      ..writeln('  </url>');
  }
  b.writeln('</urlset>');
  return b.toString();
}

/// `robots.txt`: everything open but [disallow], and where the sitemap is.
String buildRobots(SiteIdentity site, {List<String> disallow = const []}) {
  final b = StringBuffer()
    ..writeln('User-agent: *')
    ..writeln('Allow: /');
  for (final d in disallow) {
    b.writeln('Disallow: $d');
  }
  b
    ..writeln()
    ..writeln('Sitemap: ${site.absolute('/sitemap.xml')}');
  return b.toString();
}
