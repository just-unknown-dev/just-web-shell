import 'dart:convert';

import 'page_head.dart';
import 'shell_template.dart';
import 'site_identity.dart';
import 'sitemap.dart';

/// One page of a [ShellSite]: its `<head>` and the HTML it shows before
/// Flutter starts.
final class ShellPage {
  const ShellPage({
    required this.head,
    required this.body,
    this.shellClass,
    this.priority = 0.5,
    this.lastModified,
  });

  final PageHead head;

  /// Everything in the shell: header, `<main>`, footer.
  final String body;

  /// A class on the shell's `<div>`, for a layout of its own.
  final String? shellClass;

  /// Its rank in the sitemap, 0 to 1.
  final double priority;

  /// When it last changed; the build date when null.
  final DateTime? lastModified;

  String get path => head.path;
}

/// A whole site as files around a Flutter web build: a page per route
/// (`/` is `index.html`, `/docs/ecs` is `docs/ecs.html`, which hosts with
/// clean URLs serve at `/docs/ecs`), `404.html`, `sitemap.xml`,
/// `robots.txt`, and whatever else it is given (fonts, say).
final class ShellSite {
  ShellSite({
    required this.site,
    required String template,
    required this.pages,
    required this.notFound,
    this.css = '',
    this.links = const [],
    this.robotsDisallow = const ['/404'],
    this.files = const {},
    DateTime? buildDate,
  }) : template = ShellTemplate(template),
       buildDate = buildDate ?? DateTime.now().toUtc();

  final SiteIdentity site;
  final ShellTemplate template;
  final List<ShellPage> pages;

  /// Written to `404.html`, kept out of search results.
  final ShellPage notFound;

  /// The pages' CSS, after [ShellTemplate.baseCss].
  final String css;

  /// `<link>` tags every page gets: font preloads, say.
  final List<LinkTag> links;

  /// Paths `robots.txt` keeps crawlers out of.
  final List<String> robotsDisallow;

  /// More files, by their path from the site's root.
  final Map<String, List<int>> files;

  final DateTime buildDate;

  /// The file the page at [path] is served from.
  static String fileFor(String path) {
    if (path == '/' || path.isEmpty) return 'index.html';
    final p = path.startsWith('/') ? path.substring(1) : path;
    return '${p.endsWith('/') ? p.substring(0, p.length - 1) : p}.html';
  }

  String _render(ShellPage page, {bool noindex = false}) {
    var head = page.head.withLinks(links);
    if (noindex) head = head.asNoindex();
    return template.fill(
      head: head.render(site),
      body: page.body,
      css: '${ShellTemplate.baseCss}\n$css',
      shellClass: page.shellClass,
    );
  }

  /// The text files: every page, `404.html`, `sitemap.xml`, `robots.txt`.
  /// Throws a [StateError] when two pages share a file.
  Map<String, String> textFiles() {
    final out = <String, String>{};
    for (final page in pages) {
      final file = fileFor(page.path);
      if (out.containsKey(file)) {
        throw StateError('Two pages are both written to $file (${page.path}).');
      }
      out[file] = _render(page);
    }
    out['404.html'] = _render(notFound, noindex: true);
    out['sitemap.xml'] = buildSitemap(site, sitemap());
    out['robots.txt'] = buildRobots(site, disallow: robotsDisallow);
    return out;
  }

  /// Every page search engines should know: the pages not kept out.
  List<SitemapEntry> sitemap() => [
    for (final page in pages)
      if (!page.head.noindex)
        SitemapEntry(
          page.path,
          lastmod: page.lastModified ?? buildDate,
          priority: page.priority,
        ),
  ];

  /// Every file, as bytes, by its path from the site's root.
  Map<String, List<int>> build() {
    final out = <String, List<int>>{
      for (final MapEntry(:key, :value) in textFiles().entries)
        key: utf8.encode(value),
    };
    for (final MapEntry(:key, :value) in files.entries) {
      if (out.containsKey(key)) {
        throw StateError('$key is both a page and a file.');
      }
      out[key] = value;
    }
    return out;
  }
}
