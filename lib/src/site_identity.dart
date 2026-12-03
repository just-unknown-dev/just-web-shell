/// A picture that shared links show (Open Graph, Twitter): a path on the
/// site or a full URL, best 1200×630.
final class ShareImage {
  /// The picture at [src], [width] by [height] pixels, described by [alt].
  const ShareImage(
    this.src, {
    this.width = 1200,
    this.height = 630,
    this.alt = '',
  });

  /// Where it is: a path on the site (`/og/home.png`) or a full URL.
  final String src;

  /// Its width in pixels, for `og:image:width`.
  final int width;

  /// Its height in pixels, for `og:image:height`.
  final int height;

  /// What it shows, for `og:image:alt`; left out when empty.
  final String alt;
}

/// A site's name and address, and the defaults its pages' `<head>` uses.
final class SiteIdentity {
  /// The site called [name], served from [baseUrl].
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

  /// Its name, for `og:site_name` and its `WebSite` JSON-LD node.
  final String name;

  /// Where it is served from, such as `https://example.com`. A final `/`
  /// is ignored.
  final String baseUrl;

  /// What the site is, for its `WebSite` JSON-LD node.
  final String description;

  /// The language of its pages (`en`, `pt-BR`), for JSON-LD's
  /// `inLanguage`. The `<html lang>` attribute comes from the template.
  final String locale;

  /// Its `og:locale` (`en_US`).
  final String ogLocale;

  /// The share picture of pages without their own.
  final ShareImage? image;

  /// Its Twitter/X account, `@name`.
  final String? twitterSite;

  /// The JSON-LD `@id` of whoever publishes it (an `Organization` node the
  /// pages include).
  final String? publisherId;

  /// [baseUrl] without a final `/`.
  String get origin => baseUrl.endsWith('/')
      ? baseUrl.substring(0, baseUrl.length - 1)
      : baseUrl;

  /// [path] on this site as an absolute URL. Full `http`/`https` URLs pass
  /// through, and protocol-relative ones (`//cdn.example.com/x`) take the
  /// site's scheme.
  String absolute(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    if (path.startsWith('//')) return '${Uri.parse(origin).scheme}:$path';
    if (path.isEmpty || path == '/') return origin;
    return path.startsWith('/') ? '$origin$path' : '$origin/$path';
  }

  /// Its `WebSite` node's `@id`.
  String get websiteId => '$origin/#website';

  /// The same site served from [base] instead: a preview channel.
  SiteIdentity at(String base) => SiteIdentity(
    name: name,
    baseUrl: base,
    description: description,
    locale: locale,
    ogLocale: ogLocale,
    image: image,
    twitterSite: twitterSite,
    publisherId: publisherId,
  );
}
