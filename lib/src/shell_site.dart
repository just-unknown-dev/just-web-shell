import 'dart:convert';

import 'exception.dart';
import 'page_head.dart';
import 'paths.dart';
import 'shell_template.dart';
import 'site_identity.dart';
import 'sitemap.dart';

/// One page of a [ShellSite]: its `<head>` and the HTML it shows before
/// Flutter starts.
final class ShellPage {
  /// The page [head] describes, showing [body].
  const ShellPage({
    required this.head,
    required this.body,
    this.shellClass,
    this.priority = 0.5,
    this.lastModified,
  }) : assert(priority >= 0 && priority <= 1);

  /// Its `<head>`; its path is where the page lives.
  final PageHead head;

  /// Everything in the shell: header, `<main>`, footer.
  final String body;

  /// A class on the shell's `<div>`, for a layout of its own.
  final String? shellClass;

  /// Its rank in the sitemap, 0 to 1.
  final double priority;

  /// When its content last changed, for the sitemap's `<lastmod>`;
  /// [ShellSite.buildDate] when null.
  final DateTime? lastModified;

  /// Where it lives: [head]'s path.
  String get path => head.path;
}

/// A whole site as files around a Flutter web build: a page per route
/// (`/` is `index.html`, `/docs/ecs` is `docs/ecs.html`, which hosts with
/// clean URLs serve at `/docs/ecs`), `404.html`, `sitemap.xml`,
/// `robots.txt`, and whatever else it is given (fonts, say).
final class ShellSite {
  /// The [pages] of [site] around the built `index.html` [template]. Throws
  /// a [WebShellException] when the template lacks its slots
  /// ([ShellTemplate]).
  ShellSite({
    required this.site,
    required String template,
    required this.pages,
    required this.notFound,
    this.css = '',
    this.links = const [],
    this.robotsDisallow = const ['/404'],
    this.files = const {},
    this.buildDate,
  }) : template = ShellTemplate(template);

  /// The site the pages belong to.
  final SiteIdentity site;

  /// The built `index.html`, with its slots.
  final ShellTemplate template;

  /// Every page, each written to [fileFor] its path.
  final List<ShellPage> pages;

  /// Written to `404.html`, kept out of search results.
  final ShellPage notFound;

  /// The pages' CSS, after [ShellTemplate.baseCss].
  final String css;

  /// `<link>` tags every page gets: font preloads, say.
  final List<LinkTag> links;

  /// Paths `robots.txt` keeps crawlers out of.
  final List<String> robotsDisallow;

  /// More files, by their path from the site's root (`static/x.txt`).
  final Map<String, List<int>> files;

  /// The sitemap's `<lastmod>` for pages without their own
  /// [ShellPage.lastModified]. When null, those pages have none: search
  /// engines ignore a `<lastmod>` that is always the day of the build.
  final DateTime? buildDate;

  /// The files [textFiles] writes besides the pages.
  static const reserved = {'404.html', 'sitemap.xml', 'robots.txt'};

  /// The file the page at [path] is served from: `/` is `index.html`,
  /// `/docs/ecs` and `/docs/ecs/` are `docs/ecs.html`. Throws a
  /// [WebShellException] when [path] is not a page path: one starting with
  /// `/`, without a query, fragment, backslash, or empty, `.` or `..`
  /// segment.
  static String fileFor(String path) {
    checkPagePath(path);
    if (path == '/') return 'index.html';
    final p = path.substring(1);
    return '${p.endsWith('/') ? p.substring(0, p.length - 1) : p}.html';
  }

  String _render(ShellPage page, {bool noindex = false}) {
    var head = page.head;
    if (links.isNotEmpty) {
      head = head.copyWith(links: [...head.links, ...links]);
    }
    if (noindex) head = head.copyWith(noindex: true);
    return template.fill(
      head: head.render(site),
      body: page.body,
      css: '${ShellTemplate.baseCss}\n$css',
      shellClass: page.shellClass,
    );
  }

  /// The text files: every page, `404.html`, `sitemap.xml`, `robots.txt`.
  /// Throws a [WebShellException] when a page's path is not valid, or when
  /// two pages, or a page and one of [reserved], share a file.
  Map<String, String> textFiles() {
    final out = <String, String>{};
    for (final page in pages) {
      final file = fileFor(page.path);
      if (reserved.contains(file)) {
        throw WebShellException(
          'The page ${page.path} would be written to $file, which the site '
          'writes itself. Give "not found" as notFound.',
        );
      }
      if (out.containsKey(file)) {
        throw WebShellException(
          'Two pages are both written to $file (${page.path}).',
        );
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

  /// Every file, as bytes, by its path from the site's root. Throws a
  /// [WebShellException] as [textFiles] does, and when a path in [files] is
  /// not a relative path inside the site or is already a page's.
  Map<String, List<int>> build() {
    final out = <String, List<int>>{
      for (final MapEntry(:key, :value) in textFiles().entries)
        key: utf8.encode(value),
    };
    for (final MapEntry(:key, :value) in files.entries) {
      checkFilePath(key);
      if (out.containsKey(key)) {
        throw WebShellException('$key is both a page and a file.');
      }
      out[key] = value;
    }
    return out;
  }
}
