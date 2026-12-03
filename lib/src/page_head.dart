import 'dart:convert';

import 'html.dart';
import 'json_ld.dart';
import 'site_identity.dart';

/// One more `<meta>` tag: `name="…"` or, for Open Graph, `property="…"`.
final class MetaTag {
  /// `<meta name="[key]" content="[content]">`.
  const MetaTag.name(this.key, this.content) : _attribute = 'name';

  /// `<meta property="[key]" content="[content]">`.
  const MetaTag.property(this.key, this.content) : _attribute = 'property';

  final String _attribute;

  /// Its `name` or `property`: `theme-color`, `og:video`…
  final String key;

  /// Its `content`.
  final String content;

  /// The tag, its values escaped.
  String render() =>
      '<meta $_attribute="${escapeHtml(key)}" content="${escapeHtml(content)}">';
}

/// A `<link>` tag: a preload, an alternate version, a feed.
final class LinkTag {
  /// `<link rel="[rel]" href="[href]">`, with the other attributes given.
  const LinkTag(
    this.rel,
    this.href, {
    this.type,
    this.as,
    this.title,
    this.hreflang,
    this.media,
    this.crossOrigin = false,
  });

  /// A font to fetch at once: `rel="preload" as="font" crossorigin`.
  const LinkTag.preloadFont(this.href, {this.type = 'font/woff2'})
    : rel = 'preload',
      as = 'font',
      title = null,
      hreflang = null,
      media = null,
      crossOrigin = true;

  /// How the target relates to the page: `preload`, `alternate`, `icon`…
  final String rel;

  /// Where it is.
  final String href;

  /// Its MIME type: `font/woff2`, `text/markdown`…
  final String? type;

  /// What a preload fetches: `font`, `image`, `style`…
  final String? as;

  /// Its title, for an alternate or a feed.
  final String? title;

  /// The language of an alternate version (`de`, `x-default`).
  final String? hreflang;

  /// The media it applies to (`(prefers-color-scheme: dark)`).
  final String? media;

  /// Whether it is fetched in CORS mode (`crossorigin`): fonts must be.
  final bool crossOrigin;

  /// The tag, its values escaped.
  String render() {
    final b = StringBuffer(
      '<link rel="${escapeHtml(rel)}" href="${escapeHtml(href)}"',
    );
    if (as != null) b.write(' as="${escapeHtml(as)}"');
    if (type != null) b.write(' type="${escapeHtml(type)}"');
    if (title != null) b.write(' title="${escapeHtml(title)}"');
    if (hreflang != null) b.write(' hreflang="${escapeHtml(hreflang)}"');
    if (media != null) b.write(' media="${escapeHtml(media)}"');
    if (crossOrigin) b.write(' crossorigin');
    b.write('>');
    return b.toString();
  }
}

/// What one page's `<head>` says: title, description, canonical URL,
/// robots, share tags (Open Graph, Twitter) and a JSON-LD graph.
final class PageHead {
  /// The head of the page at [path].
  const PageHead({
    required this.path,
    required this.title,
    required this.description,
    this.noindex = false,
    this.ogType = 'website',
    this.image,
    this.jsonLd = const [],
    this.meta = const [],
    this.links = const [],
  });

  /// Where the page lives (`/docs/ecs`); its canonical URL is this on the
  /// site.
  final String path;

  /// The document title.
  final String title;

  /// What a search result shows under the title; keep it near 155
  /// characters.
  final String description;

  /// Keeps the page out of search results (and leaves out its canonical
  /// link).
  final bool noindex;

  /// Its `og:type`: `website`, `article`…
  final String ogType;

  /// Its share picture; the site's when null.
  final ShareImage? image;

  /// Its JSON-LD nodes ([JsonLd]), written as one `@graph`.
  final List<Map<String, Object?>> jsonLd;

  /// More `<meta>` tags.
  final List<MetaTag> meta;

  /// `<link>` tags: preloads, alternates.
  final List<LinkTag> links;

  /// Its canonical URL on [site].
  String canonical(SiteIdentity site) => site.absolute(path);

  /// Its `robots` meta value.
  String get robots =>
      noindex ? 'noindex, nofollow' : 'index, follow, max-image-preview:large';

  /// The same head with the values given changed. ([image] cannot be set
  /// back to null this way.)
  PageHead copyWith({
    String? path,
    String? title,
    String? description,
    bool? noindex,
    String? ogType,
    ShareImage? image,
    List<Map<String, Object?>>? jsonLd,
    List<MetaTag>? meta,
    List<LinkTag>? links,
  }) => PageHead(
    path: path ?? this.path,
    title: title ?? this.title,
    description: description ?? this.description,
    noindex: noindex ?? this.noindex,
    ogType: ogType ?? this.ogType,
    image: image ?? this.image,
    jsonLd: jsonLd ?? this.jsonLd,
    meta: meta ?? this.meta,
    links: links ?? this.links,
  );

  /// The tags, one per line, indented for `<head>`.
  String render(SiteIdentity site) {
    final url = canonical(site);
    final picture = image ?? site.image;
    final lines = <String>[
      '<title>${escapeHtml(title)}</title>',
      '<meta name="description" content="${escapeHtml(description)}">',
      '<meta name="robots" content="$robots">',
      if (!noindex) '<link rel="canonical" href="${escapeHtml(url)}">',
      '<meta property="og:type" content="${escapeHtml(ogType)}">',
      '<meta property="og:site_name" content="${escapeHtml(site.name)}">',
      '<meta property="og:locale" content="${escapeHtml(site.ogLocale)}">',
      '<meta property="og:title" content="${escapeHtml(title)}">',
      '<meta property="og:description" content="${escapeHtml(description)}">',
      '<meta property="og:url" content="${escapeHtml(url)}">',
      if (picture != null) ...[
        '<meta property="og:image" content="${escapeHtml(site.absolute(picture.src))}">',
        '<meta property="og:image:width" content="${picture.width}">',
        '<meta property="og:image:height" content="${picture.height}">',
        if (picture.alt.isNotEmpty)
          '<meta property="og:image:alt" content="${escapeHtml(picture.alt)}">',
      ],
      '<meta name="twitter:card" content="${picture == null ? 'summary' : 'summary_large_image'}">',
      if (site.twitterSite case final handle?)
        '<meta name="twitter:site" content="${escapeHtml(handle)}">',
      '<meta name="twitter:title" content="${escapeHtml(title)}">',
      '<meta name="twitter:description" content="${escapeHtml(description)}">',
      if (picture != null)
        '<meta name="twitter:image" content="${escapeHtml(site.absolute(picture.src))}">',
      for (final m in meta) m.render(),
      for (final l in links) l.render(),
    ];
    final b = StringBuffer();
    for (final line in lines) {
      b.writeln('  $line');
    }
    if (jsonLd.isNotEmpty) {
      b
        ..writeln('  <script type="application/ld+json">')
        ..writeln(
          escapeJsonForScript(
            const JsonEncoder.withIndent(' ').convert(JsonLd.graph(jsonLd)),
          ),
        )
        ..writeln('  </script>');
    }
    return b.toString().trimRight();
  }
}
