import 'package:web/web.dart' as web;

/// Sets the title and updates the tags the page's HTML already has
/// (`PageHead.render` writes them); a tag that isn't there is left out.
void setDocumentHead({
  required String title,
  required String description,
  required String url,
  required bool noindex,
}) {
  web.document.title = title;
  final head = web.document.head;
  if (head == null) return;
  void set(String selector, String attribute, String value) =>
      head.querySelector(selector)?.setAttribute(attribute, value);
  void meta(String selector, String content) =>
      set('meta[$selector]', 'content', content);

  meta('name="description"', description);
  meta(
    'name="robots"',
    noindex ? 'noindex, nofollow' : 'index, follow, max-image-preview:large',
  );
  meta('property="og:title"', title);
  meta('property="og:description"', description);
  meta('property="og:url"', url);
  meta('name="twitter:title"', title);
  meta('name="twitter:description"', description);
  set('link[rel="canonical"]', 'href', url);
}
