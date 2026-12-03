import 'dart:io';

import '../exception.dart';

/// Throws a [WebShellException] unless the folder [out] is safe to delete
/// before a build: it must not be the root of a drive, the current folder
/// or one of its parents.
void checkOutputFolder(String out) {
  if (out.trim().isEmpty) {
    throw const WebShellException('The output folder is an empty path.');
  }
  final target = _segments(out);
  final here = _segments(Directory.current.path);
  if (target.length <= (Platform.isWindows ? 1 : 0)) {
    throw WebShellException('Refusing to empty "$out": it is a drive root.');
  }
  var holdsHere = target.length <= here.length;
  for (var i = 0; holdsHere && i < target.length; i++) {
    holdsHere = target[i] == here[i];
  }
  if (holdsHere) {
    throw WebShellException(
      'Refusing to empty "$out": it holds the current folder '
      '(${Directory.current.path}).',
    );
  }
}

/// The segments of [path] made absolute, `.` and `..` resolved; in lower
/// case on Windows, where paths ignore case.
List<String> _segments(String path) {
  final segments = Directory(
    path,
  ).absolute.uri.normalizePath().pathSegments.where((s) => s.isNotEmpty);
  return [for (final s in segments) Platform.isWindows ? s.toLowerCase() : s];
}
