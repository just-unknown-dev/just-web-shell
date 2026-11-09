/// Escapes [s] for HTML text and attribute values.
String escapeHtml(Object? s) => '$s'
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');

final String _backslash = String.fromCharCode(0x5C);

/// [json] made safe inside a `<script>`: it can never hold `</` (which
/// would end the script), and JSON's unicode escapes keep it valid JSON.
String escapeJsonForScript(String json) => json
    .replaceAll('<', '${_backslash}u003c')
    .replaceAll('>', '${_backslash}u003e');

/// Whether [href] leaves the site: anything but a path starting with `/`.
bool isExternalHref(String href) =>
    !href.startsWith('/') || href.startsWith('//');

/// [href] when it is safe to link to (a path on this site, or an `http`,
/// `https` or `mailto` URL), otherwise null.
String? safeHref(String href) {
  final h = href.trim();
  if (h.startsWith('/') && !h.startsWith('//')) return h;
  final uri = Uri.tryParse(h);
  if (uri == null) return null;
  return const {'http', 'https', 'mailto'}.contains(uri.scheme) ? h : null;
}

/// The attributes a link to [href] gets: a new tab, without an opener,
/// when it leaves the site.
String linkAttributes(String href) =>
    isExternalHref(href) ? ' rel="noopener" target="_blank"' : '';

/// A link reading [label] (escaped) to [href], with [cls] as its class.
String htmlLink(String label, String href, {String? cls}) =>
    '<a href="${escapeHtml(href)}"${cls == null ? '' : ' class="$cls"'}'
    '${linkAttributes(href)}>${escapeHtml(label)}</a>';
