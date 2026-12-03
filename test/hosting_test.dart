import 'package:just_web_shell/just_web_shell.dart';
import 'package:test/test.dart';

void main() {
  const rules = HostingRules(redirects: {'/docs': '/docs/intro', '/a.b': '/'});

  test('exactly matches the path alone', () {
    final re = RegExp(HostingRules.exactly('/a.b(c)'));
    expect(re.hasMatch('/a.b(c)'), isTrue);
    expect(re.hasMatch('/axb(c)'), isFalse);
    expect(re.hasMatch('/a.b(c)/d'), isFalse);
  });

  test('Firebase: clean URLs, regex redirects and headers, no rewrite', () {
    final h = rules.firebase(public: 'dist');
    expect(h['public'], 'dist');
    expect(h['cleanUrls'], isTrue);
    expect(h['trailingSlash'], isFalse);
    expect(h.containsKey('rewrites'), isFalse);
    final redirects = h['redirects']! as List<Object?>;
    expect(redirects.first, {
      'regex': r'^/docs$',
      'destination': '/docs/intro',
      'type': 301,
    });
    final headers = h['headers']! as List<Object?>;
    for (final rule in headers) {
      expect((rule! as Map<String, Object?>).containsKey('regex'), isTrue);
    }
    expect(headers.first, {
      'regex': '.*',
      'headers': [
        for (final MapEntry(:key, :value)
            in HostingRules.securityHeaders.entries)
          {'key': key, 'value': value},
      ],
    });
  });

  test('no header rule for empty headers', () {
    final h = const HostingRules(headers: {}, cache: []).firebase();
    expect(h['headers'], isEmpty);
  });

  test('the default cache rules', () {
    String? cacheFor(String path) {
      for (final r in HostingRules.flutterCache) {
        if (RegExp(r.pattern).hasMatch(path)) return r.cacheControl;
      }
      return null;
    }

    expect(cacheFor('/docs/ecs'), HostingRules.noCache);
    expect(cacheFor('/main.dart.wasm'), HostingRules.noCache);
    expect(cacheFor('/flutter_bootstrap.js'), HostingRules.noCache);
    expect(
      cacheFor('/static/fonts/Inter.0123456789ab.woff2'),
      HostingRules.forever,
    );
    expect(cacheFor('/assets/x.webp'), isNull);
  });
}
