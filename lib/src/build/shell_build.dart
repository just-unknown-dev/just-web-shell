import 'dart:io';

import 'package:args/args.dart';

import '../exception.dart';
import '../hosting.dart';
import '../shell_site.dart';
import '../site_identity.dart';
import 'files_io.dart';
import 'flutter_web_build.dart';

/// A site's build command, for its `tool/build.dart`:
///
/// ```dart
/// Future<void> main(List<String> args) async {
///   exitCode = await ShellBuild(
///     site: mySite,
///     pages: (site, template) => ShellSite(site: site, template: template, …),
///     hosting: const HostingRules(redirects: {'/old': '/new'}),
///   ).run(args);
/// }
/// ```
///
/// `dart run tool/build.dart [--stage all|flutter|static] [--no-wasm]
/// [--base-url https://preview.example.com]` builds Flutter into [out]
/// ([buildFlutterWeb]), then writes the pages around its `index.html`, and
/// puts [hosting] in [firebaseJson] when given.
final class ShellBuild {
  /// The build of [site], whose [pages] go around the Flutter build.
  const ShellBuild({
    required this.site,
    required this.pages,
    this.out = 'build/web',
    this.hosting,
    this.firebaseJson = 'firebase.json',
    this.firebaseSite,
  });

  /// The site at its own address; `--base-url` moves it.
  final SiteIdentity site;

  /// The site's pages for `site` (its own address, or a preview's) around
  /// `template`, the built `index.html`.
  final ShellSite Function(SiteIdentity site, String template) pages;

  /// Where the build goes, relative to the current folder; also the
  /// `public` folder [hosting] serves.
  final String out;

  /// Written to [firebaseJson]'s `hosting` section on each static stage.
  final HostingRules? hosting;

  /// The `firebase.json` [hosting] goes in, in the same folder as [out].
  final String firebaseJson;

  /// When [firebaseJson] serves several sites, the `site` or `target` whose
  /// hosting section is written.
  final String? firebaseSite;

  static final ArgParser _parser = ArgParser()
    ..addOption(
      'stage',
      defaultsTo: 'all',
      allowed: ['all', 'flutter', 'static'],
      help: 'Build Flutter, write the static pages around it, or both.',
    )
    ..addOption(
      'base-url',
      help:
          'The address the site is served from (a preview channel); its own '
          'by default.',
      valueHelp: 'https://preview.example.com',
    )
    ..addFlag(
      'wasm',
      defaultsTo: true,
      help: 'Compile to WebAssembly too (other browsers get JavaScript).',
    )
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show this help.');

  static const _usage =
      'Builds the site: flutter build web, then a page per route around '
      'its index.html.\n\nUsage: dart run tool/build.dart [options]\n';

  /// Runs the command with the command-line [args]; returns its exit code:
  /// 0 when it built, 64 for a bad command line, Flutter's code when its
  /// build failed, 1 for anything else.
  Future<int> run(List<String> args) async {
    final ArgResults opts;
    try {
      opts = _parser.parse(args);
    } on FormatException catch (e) {
      stderr
        ..writeln('build: ${e.message}')
        ..writeln()
        ..write(_usage)
        ..writeln(_parser.usage);
      return 64;
    }
    if (opts.flag('help')) {
      stdout
        ..write(_usage)
        ..writeln(_parser.usage);
      return 0;
    }
    if (opts.rest.isNotEmpty) {
      stderr.writeln('build: unexpected arguments: ${opts.rest.join(' ')}');
      return 64;
    }
    final base = opts.option('base-url');
    if (base != null && !_isSiteUrl(base)) {
      stderr.writeln(
        'build: --base-url must be an http or https address, such as '
        'https://preview.example.com; "$base" is not.',
      );
      return 64;
    }
    final stage = opts.option('stage')!;
    try {
      if (stage != 'static') {
        final code = await buildFlutterWeb(out: out, wasm: opts.flag('wasm'));
        if (code != 0) return code;
      }
      if (stage != 'flutter') {
        _static(base == null ? site : site.at(base));
      }
    } on WebShellException catch (e) {
      stderr.writeln('build: ${e.message}');
      return 1;
    } on FileSystemException catch (e) {
      stderr.writeln('build: $e');
      return 1;
    }
    stdout.writeln('build: done -> $out');
    return 0;
  }

  static bool _isSiteUrl(String s) {
    final uri = Uri.tryParse(s);
    return uri != null &&
        (uri.isScheme('http') || uri.isScheme('https')) &&
        uri.host.isNotEmpty &&
        !uri.hasQuery &&
        !uri.hasFragment;
  }

  void _static(SiteIdentity site) {
    final template = File('$out/index.html');
    if (!template.existsSync()) {
      throw WebShellException(
        'there is no $out/index.html. Run the flutter stage first.',
      );
    }
    final files = pages(site, template.readAsStringSync()).build();
    final bytes = writeSiteFiles(out, files);
    final html = files.keys.where((p) => p.endsWith('.html')).length;
    stdout.writeln(
      'build: $html pages and ${files.length - html} other files '
      '(${(bytes / 1024).round()} KB) for ${site.origin}',
    );
    final rules = hosting;
    if (rules != null &&
        writeFirebaseHosting(
          firebaseJson,
          rules,
          public: out,
          site: firebaseSite,
        )) {
      stdout.writeln('build: updated the hosting rules in $firebaseJson');
    }
  }
}
