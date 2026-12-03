import 'package:web/web.dart' as web;

import '../page_head.dart';
import '../site_identity.dart';

/// Sets the title, and updates (or adds) the tags [PageHead.render] writes
/// that change between pages.
void setDocumentHead(SiteIdentity site, PageHead page) {
  web.document.title = page.title;
  final head = web.document.head;
  if (head == null) return;
  final url = page.canonical(site);

  void meta(String attribute, String key, String content) {
    var tag = head.querySelector('meta[$attribute="$key"]');
    if (tag == null) {
      tag = web.document.createElement('meta')..setAttribute(attribute, key);
      head.appendChild(tag);
    }
    tag.setAttribute('content', content);
  }

  meta('name', 'description', page.description);
  meta('name', 'robots', page.robots);
  meta('property', 'og:type', page.ogType);
  meta('property', 'og:title', page.title);
  meta('property', 'og:description', page.description);
  meta('property', 'og:url', url);
  meta('name', 'twitter:title', page.title);
  meta('name', 'twitter:description', page.description);

  final canonical = head.querySelector('link[rel="canonical"]');
  if (page.noindex) {
    canonical?.remove();
  } else if (canonical != null) {
    canonical.setAttribute('href', url);
  } else {
    head.appendChild(
      web.document.createElement('link')
        ..setAttribute('rel', 'canonical')
        ..setAttribute('href', url),
    );
  }
}
