/// A `Cache-Control` value for the paths matching [pattern], a regular
/// expression (RE2) on the URL path.
final class CacheRule {
  /// The paths matching [pattern] get [cacheControl].
  const CacheRule(this.pattern, this.cacheControl);

  /// A regular expression on the path: `^/static/`, `\.wasm$`.
  final String pattern;

  /// The `Cache-Control` header's value.
  final String cacheControl;
}

/// How the host serves the site: redirects, cache rules and the headers
/// every response gets.
///
/// Every rule is written as a regular expression: Firebase Hosting takes
/// them as well as globs, and `firebase serve` on Windows applies only
/// regexes, so what you try locally is what you deploy.
final class HostingRules {
  /// The rules: [redirects], [cache] rules and the [headers] every response
  /// gets.
  const HostingRules({
    this.redirects = const {},
    this.cache = flutterCache,
    this.headers = securityHeaders,
  });

  /// Revalidate every time (cheap with an ETag).
  static const noCache = 'no-cache';

  /// Cache for a year: for files named by their content.
  static const forever = 'public, max-age=31536000, immutable';

  /// Pages (paths without a dot) and Flutter's own files (not named by
  /// content) revalidate; `/static/` (the pages' hashed fonts) is cached
  /// for ever.
  static const flutterCache = [
    CacheRule(r'^[^.]*$', noCache),
    CacheRule(r'\.(html|js|mjs|wasm|json|bin|symbols)$', noCache),
    CacheRule(r'^/static/', forever),
  ];

  /// What every response says: no type sniffing, no framing, a strict
  /// referrer, and no camera, microphone, location or payments.
  static const securityHeaders = {
    'X-Content-Type-Options': 'nosniff',
    'Referrer-Policy': 'strict-origin-when-cross-origin',
    'X-Frame-Options': 'DENY',
    'Permissions-Policy':
        'camera=(), microphone=(), geolocation=(), payment=()',
  };

  /// Old paths and where they moved to, answered with a 301.
  final Map<String, String> redirects;

  /// `Cache-Control` by path: [flutterCache] unless given. Keep the
  /// patterns apart, so no path matches two of them.
  final List<CacheRule> cache;

  /// Headers every response gets: [securityHeaders] unless given.
  final Map<String, String> headers;

  /// [path] as a regular expression matching it alone.
  static String exactly(String path) =>
      '^${path.replaceAllMapped(RegExp(r'[.^$*+?()\[\]{}|\\]'), (m) => '\\${m[0]}')}\$';

  /// Firebase Hosting's `hosting` section, serving the folder [public]
  /// (without the files matching [ignore]): clean URLs
  /// (`/docs/ecs` is `docs/ecs.html`), no trailing slash, a 404 for unknown
  /// paths (no catch-all rewrite), the redirects and the headers.
  Map<String, Object?> firebase({
    String public = 'build/web',
    List<String> ignore = const [
      'firebase.json',
      '**/.*',
      '**/node_modules/**',
    ],
  }) => {
    'public': public,
    'cleanUrls': true,
    'trailingSlash': false,
    'ignore': ignore,
    'redirects': [
      for (final MapEntry(key: from, value: to) in redirects.entries)
        {'regex': exactly(from), 'destination': to, 'type': 301},
    ],
    'headers': [
      if (headers.isNotEmpty)
        {
          'regex': '.*',
          'headers': [
            for (final MapEntry(:key, :value) in headers.entries)
              {'key': key, 'value': value},
          ],
        },
      for (final rule in cache)
        {
          'regex': rule.pattern,
          'headers': [
            {'key': 'Cache-Control', 'value': rule.cacheControl},
          ],
        },
    ],
  };
}
