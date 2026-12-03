/// A site that cannot be built as given: a template without its slots, two
/// pages in one file, a path outside the site, a `firebase.json` it cannot
/// update. `ShellBuild` reports its [message] and exits with an error.
final class WebShellException implements Exception {
  /// An exception saying [message].
  const WebShellException(this.message);

  /// What is wrong, and where.
  final String message;

  @override
  String toString() => 'WebShellException: $message';
}
