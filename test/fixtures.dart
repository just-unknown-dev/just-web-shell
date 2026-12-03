import 'package:just_web_shell/just_web_shell.dart';
import 'package:test/test.dart';

const site = SiteIdentity(
  name: 'Example',
  baseUrl: 'https://example.com',
  description: 'An example site.',
  image: ShareImage('/og.png', alt: 'Example'),
  publisherId: 'https://example.com/#org',
);

final template = ShellTemplate.starterIndexHtml(
  title: 'Example',
  description: 'Fallback.',
  background: '#101010',
);

PageHead head(String path, {bool noindex = false}) => PageHead(
  path: path,
  title: 'T $path',
  description: 'D $path',
  noindex: noindex,
);

ShellPage page(
  String path, {
  bool noindex = false,
  String? shellClass,
  DateTime? lastModified,
}) => ShellPage(
  head: head(path, noindex: noindex),
  body: '<main id="main"><h1>$path</h1></main>',
  shellClass: shellClass,
  lastModified: lastModified,
);

/// Matches a [WebShellException] whose message contains [text].
Matcher throwsShell(String text) => throwsA(
  isA<WebShellException>().having((e) => e.message, 'message', contains(text)),
);
