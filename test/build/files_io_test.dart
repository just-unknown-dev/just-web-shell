@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:just_web_shell/build.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('just_web_shell'));
  tearDown(() => dir.deleteSync(recursive: true));

  const rules = HostingRules(redirects: {'/a': '/b'});

  Map<String, Object?> read(String path) =>
      jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

  group('writeFirebaseHosting', () {
    test('writes the hosting section and keeps the rest of the file', () {
      final path = '${dir.path}/firebase.json';
      File(path).writeAsStringSync(
        '{"flutter": {"x": 1}, "hosting": {"site": "mine", '
        '"predeploy": ["x"], "cleanUrls": false}}',
      );
      expect(writeFirebaseHosting(path, rules, public: 'dist'), isTrue);
      expect(writeFirebaseHosting(path, rules, public: 'dist'), isFalse);
      final config = read(path);
      expect(config['flutter'], {'x': 1});
      final hosting = config['hosting']! as Map<String, Object?>;
      expect(hosting['site'], 'mine');
      expect(hosting['predeploy'], ['x']);
      expect(hosting['cleanUrls'], isTrue);
      expect(hosting['public'], 'dist');
    });

    test('creates the file', () {
      final path = '${dir.path}/firebase.json';
      expect(writeFirebaseHosting(path, rules), isTrue);
      expect((read(path)['hosting']! as Map)['public'], 'build/web');
    });

    test('updates one of several sites', () {
      final path = '${dir.path}/firebase.json';
      File(path).writeAsStringSync(
        '{"hosting": [{"target": "docs", "public": "x"}, '
        '{"site": "app", "public": "y"}]}',
      );
      expect(
        () => writeFirebaseHosting(path, rules),
        throwsShell('several hosting sites'),
      );
      expect(
        () => writeFirebaseHosting(path, rules, site: 'none'),
        throwsShell('"none"'),
      );
      expect(writeFirebaseHosting(path, rules, site: 'app'), isTrue);
      final sites = read(path)['hosting']! as List<Object?>;
      expect(sites.first, {'target': 'docs', 'public': 'x'});
      expect((sites.last! as Map)['site'], 'app');
      expect((sites.last! as Map)['public'], 'build/web');
      expect((sites.last! as Map)['cleanUrls'], isTrue);
    });

    test('refuses a file that is not a JSON object', () {
      final path = '${dir.path}/firebase.json';
      File(path).writeAsStringSync('{oops');
      expect(() => writeFirebaseHosting(path, rules), throwsShell('JSON'));
      File(path).writeAsStringSync('[]');
      expect(() => writeFirebaseHosting(path, rules), throwsShell('object'));
    });
  });

  group('writeSiteFiles', () {
    test('writes files in their folders', () {
      final bytes = writeSiteFiles(dir.path, {
        'index.html': utf8.encode('<p>'),
        'docs/a/b.html': [1, 2],
      });
      expect(bytes, 5);
      expect(File('${dir.path}/docs/a/b.html').readAsBytesSync(), [1, 2]);
    });

    test('refuses a path outside the folder before writing anything', () {
      final out = '${dir.path}/out';
      expect(
        () => writeSiteFiles(out, {
          'a.html': [1],
          '../escaped.html': [1],
        }),
        throwsShell('../escaped.html'),
      );
      expect(Directory(out).existsSync(), isFalse);
      expect(File('${dir.path}/escaped.html').existsSync(), isFalse);
    });
  });

  test('loadWebFonts reads the faces and extras from a folder', () {
    File('${dir.path}/Inter-Regular.woff2').writeAsBytesSync([1, 2, 3]);
    File('${dir.path}/OFL.txt').writeAsStringSync('licence');
    const inter = WebFont('Inter', 400, 'Inter-Regular');
    final fonts = loadWebFonts(dir.path, const [inter], extras: ['OFL.txt']);
    expect(fonts.files[fonts.pathOf(inter)], [1, 2, 3]);
    expect(fonts.files['static/fonts/OFL.txt'], utf8.encode('licence'));
    expect(
      () => loadWebFonts(dir.path, const [WebFont('X', 400, 'Missing')]),
      throwsA(isA<FileSystemException>()),
    );
  });
}
