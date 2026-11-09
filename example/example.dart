// A two-page site made in memory: what tool/build.dart does around a real
// Flutter build. Run it with `dart run example/example.dart`.
import 'dart:convert';

import 'package:just_web_shell/just_web_shell.dart';

const site = SiteIdentity(
  name: 'Example',
  baseUrl: 'https://example.com',
  description: 'A Flutter web app that loads fast and reads well to search.',
  image: ShareImage('/og.png', alt: 'Example'),
  publisherId: 'https://example.com/#org',
);

ShellPage page(String path, String title, String text) {
  final head = PageHead(
    path: path,
    title: '$title · Example',
    description: text,
  );
  return ShellPage(
    head: PageHead(
      path: head.path,
      title: head.title,
      description: head.description,
      jsonLd: [
        JsonLd.organization(
          id: site.publisherId!,
          name: 'Example Ltd',
          url: 'https://example.com',
        ),
        JsonLd.website(site),
        JsonLd.webPage(site, head),
      ],
    ),
    body:
        '<header>${htmlLink('Example', '/')} ${htmlLink('About', '/about')}'
        '</header><main id="main"><h1>${escapeHtml(title)}</h1>'
        '<p>${escapeHtml(text)}</p></main>',
  );
}

void main() {
  // In a real build this is the index.html `flutter build web` wrote from
  // a web/index.html with the slots.
  final template = ShellTemplate.starterIndexHtml(
    title: 'Example',
    description: 'Loading…',
  );
  final shell = ShellSite(
    site: site,
    template: template,
    css: 'body{font-family:system-ui;margin:0 auto;max-width:720px}',
    pages: [
      page('/', 'Home', 'What the app is, in words a crawler can read.'),
      page('/about', 'About', 'Who makes it.'),
    ],
    notFound: page('/404', 'Not found', 'There is no page here.'),
  );
  for (final MapEntry(key: path, value: bytes) in shell.build().entries) {
    print('$path (${bytes.length} bytes)');
  }
  print('');
  print(
    utf8.decode(shell.build()['about.html']!).split('\n').take(12).join('\n'),
  );
  print('…');
  print('');
  const rules = HostingRules(redirects: {'/team': '/about'});
  print(const JsonEncoder.withIndent('  ').convert(rules.firebase()));
}
