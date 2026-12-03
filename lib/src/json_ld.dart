import 'page_head.dart';
import 'site_identity.dart';

/// [d] as ISO 8601: `PT1M30S`.
String isoDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  final s = d.inSeconds % 60;
  final b = StringBuffer('PT');
  if (h > 0) b.write('${h}H');
  if (m > 0) b.write('${m}M');
  if (s > 0 || d.inSeconds == 0) b.write('${s}S');
  return b.toString();
}

/// A part of a video: its name, where it starts and ends (seconds), and a
/// link to that moment.
final class VideoClip {
  /// The part called [name], from [start] to [end] seconds.
  const VideoClip(this.name, this.start, this.end, {this.url});

  /// What the part is about.
  final String name;

  /// Where it starts, in seconds from the beginning.
  final int start;

  /// Where it ends, in seconds from the beginning.
  final int end;

  /// A link that plays the video from [start]
  /// (`https://youtu.be/<id>?t=<start>`).
  final String? url;
}

/// schema.org nodes for a page's JSON-LD graph, as plain maps.
/// `PageHead.jsonLd` takes a list of them and writes one `@graph`.
abstract final class JsonLd {
  /// [nodes] as one graph, with the schema.org context.
  static Map<String, Object?> graph(List<Map<String, Object?>> nodes) => {
    '@context': 'https://schema.org',
    '@graph': nodes,
  };

  /// Who publishes a site. Give the site's `SiteIdentity.publisherId` as
  /// [id] so its pages point here.
  static Map<String, Object?> organization({
    required String id,
    required String name,
    required String url,
    String? logo,
    String? email,
    String? description,
    List<String> sameAs = const [],
  }) => {
    '@type': 'Organization',
    '@id': id,
    'name': name,
    'url': url,
    if (logo != null) 'logo': {'@type': 'ImageObject', 'url': logo},
    'email': ?email,
    'description': ?description,
    if (sameAs.isNotEmpty) 'sameAs': sameAs,
  };

  /// The site, published by its `publisherId`.
  static Map<String, Object?> website(SiteIdentity site) => {
    '@type': 'WebSite',
    '@id': site.websiteId,
    'url': site.origin,
    'name': site.name,
    if (site.description.isNotEmpty) 'description': site.description,
    if (site.publisherId case final id?) 'publisher': {'@id': id},
    'inLanguage': site.locale,
  };

  /// [page] itself; [type] is its schema.org type (`WebPage`,
  /// `CollectionPage`, `AboutPage`…).
  static Map<String, Object?> webPage(
    SiteIdentity site,
    PageHead page, {
    String type = 'WebPage',
  }) => {
    '@type': type,
    '@id': '${page.canonical(site)}#webpage',
    'url': page.canonical(site),
    'name': page.title,
    'description': page.description,
    'isPartOf': {'@id': site.websiteId},
    'inLanguage': site.locale,
  };

  /// A free app or library, described on the page at [path]: offered at no
  /// cost (`price: 0`), under [license] (a URL or SPDX name) when given.
  static Map<String, Object?> software(
    SiteIdentity site, {
    required String path,
    required String name,
    required String description,
    required String version,
    required String operatingSystem,
    String category = 'DeveloperApplication',
    String? license,
    List<String> sameAs = const [],
  }) => {
    '@type': 'SoftwareApplication',
    '@id': '${site.absolute(path)}#software',
    'name': name,
    'description': description,
    'url': site.absolute(path),
    'applicationCategory': category,
    'operatingSystem': operatingSystem,
    'softwareVersion': version,
    'license': ?license,
    'isAccessibleForFree': true,
    'offers': {'@type': 'Offer', 'price': '0', 'priceCurrency': 'USD'},
    if (site.publisherId case final id?) 'publisher': {'@id': id},
    if (sameAs.isNotEmpty) 'sameAs': sameAs,
  };

  /// [page] as an article (a guide: `TechArticle`), titled [headline] (the
  /// page's title when null; give the article's own when the title carries
  /// the site's name).
  static Map<String, Object?> article(
    SiteIdentity site,
    PageHead page, {
    String? headline,
    String type = 'TechArticle',
    String? section,
    List<String> keywords = const [],
    Map<String, Object?>? about,
  }) {
    final url = page.canonical(site);
    return {
      '@type': type,
      '@id': '$url#article',
      'headline': headline ?? page.title,
      'description': page.description,
      'url': url,
      'articleSection': ?section,
      if (keywords.isNotEmpty) 'keywords': keywords.join(', '),
      'inLanguage': site.locale,
      'isPartOf': {'@id': site.websiteId},
      'mainEntityOfPage': {'@id': '$url#webpage'},
      if (site.publisherId case final id?) 'publisher': {'@id': id},
      'about': ?about,
    };
  }

  /// A video shown on the page at [path]; its [clips] become `Clip`s, so a
  /// search result can offer its key moments.
  ///
  /// [key] tells the page's videos apart in their `@id`. [uploadDate] is an
  /// ISO 8601 date (`2026-11-08`) or date and time with a time zone.
  /// [familyFriendly] sets `isFamilyFriendly` when given.
  static Map<String, Object?> video(
    SiteIdentity site, {
    required String path,
    required String key,
    required String name,
    required String description,
    required List<String> thumbnails,
    required String uploadDate,
    required Duration duration,
    String? contentUrl,
    String? embedUrl,
    int? width,
    int? height,
    bool? familyFriendly,
    List<VideoClip> clips = const [],
  }) => {
    '@type': 'VideoObject',
    '@id': '${site.absolute(path)}#video-$key',
    'name': name,
    'description': description,
    'thumbnailUrl': [for (final t in thumbnails) site.absolute(t)],
    'uploadDate': uploadDate,
    'duration': isoDuration(duration),
    'contentUrl': ?contentUrl,
    'embedUrl': ?embedUrl,
    'width': ?width,
    'height': ?height,
    'inLanguage': site.locale,
    'isFamilyFriendly': ?familyFriendly,
    if (site.publisherId case final id?) 'publisher': {'@id': id},
    if (clips.isNotEmpty)
      'hasPart': [
        for (final c in clips)
          {
            '@type': 'Clip',
            'name': c.name,
            'startOffset': c.start,
            'endOffset': c.end,
            'url': ?c.url,
          },
      ],
  };

  /// A trail of (name, path) pairs, outermost first.
  static Map<String, Object?> breadcrumbs(
    SiteIdentity site,
    List<(String, String)> trail,
  ) => {
    '@type': 'BreadcrumbList',
    'itemListElement': [
      for (final (i, (name, path)) in trail.indexed)
        {
          '@type': 'ListItem',
          'position': i + 1,
          'name': name,
          'item': site.absolute(path),
        },
    ],
  };

  /// A list of (name, path) pairs, in order.
  static Map<String, Object?> itemList(
    SiteIdentity site,
    List<(String, String)> entries,
  ) => {
    '@type': 'ItemList',
    'numberOfItems': entries.length,
    'itemListElement': [
      for (final (i, (name, path)) in entries.indexed)
        {
          '@type': 'ListItem',
          'position': i + 1,
          'name': name,
          'url': site.absolute(path),
        },
    ],
  };
}
