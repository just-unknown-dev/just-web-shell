/// A picture that shared links show (Open Graph, Twitter): a path on the
/// site or a full URL, best 1200×630.
final class ShareImage {
  const ShareImage(
    this.src, {
    this.width = 1200,
    this.height = 630,
    this.alt = '',
  });

  final String src;
  final int width;
  final int height;
  final String alt;
}

/// A site's name and address, and the defaults its pages' `<head>` uses.
final class SiteIdentity {
  const SiteIdentity({
    required this.name,
    required this.baseUrl,
    this.description = '',
    this.locale = 'en',
    this.ogLocale = 'en_US',
    this.image,
    this.twitterSite,
    this.publisherId,
  });

  final String name;

  /// Where it is served, without a final `/`: `https://example.com`.
  final String baseUrl;

  /// What the site is, for its `WebSite` JSON-LD node.
  final String description;

  /// The `lang` of its pages.
  final String locale;

  /// Its `og:locale`.
  final String ogLocale;

  /// The share picture of pages without their own.
  final ShareImage? image;

  /// Its Twitter/X account, `@name`.
  final String? twitterSite;

  /// The JSON-LD `@id` of whoever publishes it (an `Organization` node the
  /// pages include).
  final String? publisherId;

  /// [path] on this site as an absolute URL; full URLs pass through.
  String absolute(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    if (path.isEmpty || path == '/') return baseUrl;
    return path.startsWith('/') ? '$baseUrl$path' : '$baseUrl/$path';
  }

  /// Its `WebSite` node's `@id`.
  String get websiteId => '$baseUrl/#website';

  /// The same site served from [base] instead: a preview channel.
  SiteIdentity at(String base) => SiteIdentity(
    name: name,
    baseUrl: base.endsWith('/') ? base.substring(0, base.length - 1) : base,
    description: description,
    locale: locale,
    ogLocale: ogLocale,
    image: image,
    twitterSite: twitterSite,
    publisherId: publisherId,
  );
}
