import 'exception.dart';

/// Throws a [WebShellException] unless [path] is a page's path on the site:
/// `/`, or `/` and segments, with no query, fragment, backslash, `.` or
/// `..` segment, or empty segment (a final `/` is allowed).
void checkPagePath(String path) {
  if (!path.startsWith('/')) {
    throw WebShellException('The page path "$path" does not start with "/".');
  }
  if (path == '/') return;
  final trimmed = path.endsWith('/')
      ? path.substring(1, path.length - 1)
      : path.substring(1);
  _checkSegments(trimmed, 'The page path "$path"');
}

/// Throws a [WebShellException] unless [path] is a file's path from the
/// site's root: relative, `/`-separated, with no backslash, `.`, `..` or
/// empty segment, so it can never be written outside the output folder.
void checkFilePath(String path) {
  if (path.startsWith('/')) {
    throw WebShellException(
      'The file path "$path" starts with "/"; give it from the site\'s root.',
    );
  }
  _checkSegments(path, 'The file path "$path"');
}

void _checkSegments(String path, String what) {
  if (path.isEmpty) throw WebShellException('$what is empty.');
  if (path.contains(r'\')) {
    throw WebShellException('$what has a backslash; use "/".');
  }
  if (path.contains('?') || path.contains('#')) {
    throw WebShellException('$what has a query or a fragment.');
  }
  if (path.codeUnits.any((c) => c < 0x20 || c == 0x7F)) {
    throw WebShellException('$what has a control character.');
  }
  for (final segment in path.split('/')) {
    if (segment.isEmpty || segment == '.' || segment == '..') {
      throw WebShellException('$what has an empty, "." or ".." segment.');
    }
  }
}
