import 'dart:convert';
import 'dart:io';

import '../exception.dart';
import '../hosting.dart';
import '../paths.dart';
import '../web_fonts.dart';

/// [faces] from the WOFF2 files in [dir] (`<dir>/<file>.woff2`), served
/// from [folder], with [extras] (licences) from the same folder. Throws a
/// [FileSystemException] when a file is missing.
WebFontSet loadWebFonts(
  String dir,
  List<WebFont> faces, {
  List<String> extras = const [],
  String folder = 'static/fonts',
}) => WebFontSet(
  {for (final f in faces) f: File('$dir/${f.file}.woff2').readAsBytesSync()},
  folder: folder,
  extras: {for (final e in extras) e: File('$dir/$e').readAsBytesSync()},
);

/// Writes [files] under the folder [out], making folders as needed;
/// returns how many bytes it wrote.
///
/// Throws a [WebShellException], before writing anything, when a path is
/// not a relative path inside [out] (`static/x.txt`, not `/x`, `../x` or
/// `a\b`).
int writeSiteFiles(String out, Map<String, List<int>> files) {
  files.keys.forEach(checkFilePath);
  var bytes = 0;
  for (final MapEntry(key: path, value: content) in files.entries) {
    File('$out/$path')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(content);
    bytes += content.length;
  }
  return bytes;
}

/// Puts [rules] in the `hosting` section of the `firebase.json` at [path],
/// serving [public] (relative to that file's folder); returns whether the
/// file changed. A missing file is created.
///
/// The keys [HostingRules.firebase] writes are replaced; the section's
/// others (`site`, `target`, `predeploy`, `rewrites`…) and the rest of the
/// file are kept. Keep any `rewrites` away from a catch-all to
/// `index.html`, or unknown paths are no longer a 404.
///
/// When `hosting` is a list (several sites), [site] picks the entry whose
/// `site` or `target` it is. Throws a [WebShellException] when the file is
/// not a JSON object, or when the list has no entry for [site].
bool writeFirebaseHosting(
  String path,
  HostingRules rules, {
  String public = 'build/web',
  String? site,
}) {
  final file = File(path);
  final before = file.existsSync() ? file.readAsStringSync() : null;
  final Object? decoded;
  try {
    decoded = before == null ? <String, Object?>{} : jsonDecode(before);
  } on FormatException catch (e) {
    throw WebShellException('$path is not valid JSON: ${e.message}');
  }
  if (decoded is! Map<String, Object?>) {
    throw WebShellException('$path is not a JSON object.');
  }
  final generated = rules.firebase(public: public);
  switch (decoded['hosting']) {
    case null:
      decoded['hosting'] = generated;
    case final Map<String, Object?> hosting:
      decoded['hosting'] = {...hosting, ...generated};
    case final List<Object?> sites:
      if (site == null) {
        throw WebShellException(
          '$path has several hosting sites; say which one to update.',
        );
      }
      final i = sites.indexWhere(
        (s) => s is Map && (s['site'] == site || s['target'] == site),
      );
      if (i == -1) {
        throw WebShellException(
          '$path has no hosting site with "site" or "target" "$site".',
        );
      }
      sites[i] = {...sites[i]! as Map<String, Object?>, ...generated};
    default:
      throw WebShellException(
        'The "hosting" section of $path is neither an object nor a list.',
      );
  }
  final text = '${const JsonEncoder.withIndent('  ').convert(decoded)}\n';
  if (before?.replaceAll('\r\n', '\n') == text) return false;
  file.writeAsStringSync(text);
  return true;
}
