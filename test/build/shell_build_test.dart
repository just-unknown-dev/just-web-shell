@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:just_web_shell/build.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

void main() {
  late Directory dir;
  late String out;
  late String firebaseJson;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('just_web_shell');
    out = '${dir.path}/web';
    firebaseJson = '${dir.path}/firebase.json';
  });
  tearDown(() => dir.deleteSync(recursive: true));

  ShellBuild build({List<ShellPage>? pages}) => ShellBuild(
    site: site,
    out: out,
    firebaseJson: firebaseJson,
    hosting: const HostingRules(redirects: {'/old': '/'}),
    pages: (site, template) => ShellSite(
      site: site,
      template: template,
      pages: pages ?? [page('/'), page('/docs/a')],
      notFound: page('/404'),
    ),
  );

  void builtFlutter() => (File(
    '$out/index.html',
  )..createSync(recursive: true)).writeAsStringSync(template);

  test('the static stage writes the pages and the hosting rules', () async {
    builtFlutter();
    expect(await build().run(['--stage', 'static']), 0);
    expect(File('$out/docs/a.html').readAsStringSync(), contains('/docs/a'));
    expect(
      File('$out/sitemap.xml').readAsStringSync(),
      contains('<loc>https://example.com/docs/a</loc>'),
    );
    final config =
        jsonDecode(File(firebaseJson).readAsStringSync())
            as Map<String, Object?>;
    expect((config['hosting']! as Map)['public'], out);
    // Again, from the index.html the first run filled.
    expect(await build().run(['--stage', 'static']), 0);
  });

  test('--base-url builds for a preview address', () async {
    builtFlutter();
    expect(
      await build().run([
        '--stage=static',
        '--base-url',
        'https://x--preview.web.app/',
      ]),
      0,
    );
    expect(
      File('$out/docs/a.html').readAsStringSync(),
      contains(
        '<link rel="canonical" href="https://x--preview.web.app/docs/a">',
      ),
    );
  });

  test('a bad command line is 64', () async {
    expect(await build().run(['--stage', 'nope']), 64);
    expect(await build().run(['--base-url', 'ftp://x.dev']), 64);
    expect(await build().run(['--base-url', 'preview.example.com']), 64);
    expect(await build().run(['stray']), 64);
    expect(await build().run(['--help']), 0);
  });

  test('a site that cannot be built is 1', () async {
    expect(await build().run(['--stage', 'static']), 1);
    builtFlutter();
    expect(
      await build(pages: [page('/a'), page('/a/')]).run(['--stage', 'static']),
      1,
    );
    File('$out/index.html').writeAsStringSync('<html></html>');
    expect(await build().run(['--stage', 'static']), 1);
  });
}
