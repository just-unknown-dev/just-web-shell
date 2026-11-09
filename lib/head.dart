/// Keeps `<head>` right while a Flutter web app changes pages: each page's
/// HTML arrives with its own head, but after that the app moves between
/// pages without loading HTML. Call [applyHead] on every navigation. Off the
/// web it does nothing, so the app and its tests can call it anywhere.
library;

import 'src/head/head_stub.dart'
    if (dart.library.js_interop) 'src/head/head_web.dart'
    as impl;
import 'src/page_head.dart';
import 'src/site_identity.dart';

export 'src/page_head.dart' show PageHead;
export 'src/site_identity.dart' show SiteIdentity, ShareImage;

/// Sets the document's title, and its description, robots, canonical URL
/// and share tags, to [page]'s on [site].
void applyHead(SiteIdentity site, PageHead page) => impl.setDocumentHead(
  title: page.title,
  description: page.description,
  url: page.canonical(site),
  noindex: page.noindex,
);
