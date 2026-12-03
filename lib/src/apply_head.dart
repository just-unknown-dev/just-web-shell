import 'head/head_stub.dart'
    if (dart.library.js_interop) 'head/head_web.dart'
    as impl;
import 'page_head.dart';
import 'site_identity.dart';

/// Sets the document's `<head>` to [page]'s on [site]: its title,
/// description, robots, canonical URL (removed when the page is noindex),
/// and its Open Graph and Twitter title, description, URL and type. A tag
/// the page's HTML lacks is added.
///
/// Each page's HTML arrives with its own head ([PageHead.render]), but
/// after that a Flutter web app changes pages without loading HTML: call
/// this on every navigation. Share pictures stay as the HTML has them,
/// since link previews read the HTML and never run the app.
///
/// Off the web it does nothing, so the app and its tests can call it
/// anywhere.
void applyHead(SiteIdentity site, PageHead page) =>
    impl.setDocumentHead(site, page);
