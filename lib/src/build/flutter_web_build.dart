import 'dart:io';

import '../exception.dart';
import 'output_folder.dart';

/// Runs `flutter build web` for a site with static pages in front:
/// release, WebAssembly (with JavaScript for browsers without it) when
/// [wasm], no caching service worker, served from [baseHref], into [out].
/// [extraArgs] go after these.
///
/// [clean] empties [out] first, so nothing of an earlier build stays: a
/// page since removed, or the files Flutter deletes after a build with
/// other settings (it compares paths by case, so on Windows `d:\` and `D:\`
/// differ, and it can delete what it has just copied from `web/`). It
/// throws a [WebShellException] rather than delete a drive root, the
/// current folder or one of its parents.
///
/// Returns Flutter's exit code.
Future<int> buildFlutterWeb({
  String out = 'build/web',
  bool wasm = true,
  String baseHref = '/',
  bool clean = true,
  List<String> extraArgs = const [],
}) async {
  if (clean) {
    checkOutputFolder(out);
    final dir = Directory(out);
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }
  final args = [
    'build',
    'web',
    '--release',
    if (wasm) '--wasm',
    // Deprecated, but still the only way to get no caching service worker
    // (the default is offline-first, which would serve stale pages). The
    // empty worker it writes replaces one an earlier build installed.
    '--pwa-strategy=none',
    '--base-href',
    baseHref,
    '--output',
    out,
    ...extraArgs,
  ];
  stdout.writeln('build: flutter ${args.join(' ')}');
  final proc = await Process.start(
    'flutter',
    args,
    runInShell: true,
    mode: ProcessStartMode.inheritStdio,
  );
  return proc.exitCode;
}
