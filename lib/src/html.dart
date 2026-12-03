/// Escapes [s] for HTML text and attribute values (and XML, such as a
/// sitemap).
String escapeHtml(Object? s) => '$s'
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');

/// [json] made safe inside a `<script>`: it can never hold `</` or `<!--`
/// (which would end the script early), and JSON's unicode escapes keep it
/// the same JSON.
String escapeJsonForScript(String json) => json
    .replaceAll('<', '${_backslash}u003c')
    .replaceAll('>', '${_backslash}u003e');

// Built from its code so that no tool reading this file turns the escapes
// above into the characters they stand for.
final String _backslash = String.fromCharCode(0x5C);

/// The schemes [safeHref] lets through.
const _safeSchemes = {'http', 'https', 'mailto', 'tel'};

/// Whether [href] goes to another web site: an `http` or `https` URL, or one
/// starting with `//`. Paths, fragments, queries, `mailto:` and `tel:` links
/// stay on the site.
bool isExternalHref(String href) {
  final h = href.trim();
  if (h.startsWith('//')) return true;
  final scheme = _schemeOf(h);
  return scheme == 'http' || scheme == 'https';
}

/// [href], trimmed, when it is safe to link to, otherwise null.
///
/// Safe links are paths (`/docs`, `docs/a`), fragments (`#top`), queries
/// (`?q=1`), and `http`, `https`, `mailto` and `tel` URLs. Anything with
/// another scheme (`javascript:`, `data:`, `vbscript:`…), a protocol-relative
/// URL (`//host`), a backslash, or a control character is refused, since
/// browsers read some of those as other schemes or hosts.
String? safeHref(String href) {
  final h = href.trim();
  if (h.isEmpty || h.startsWith('//') || h.contains(r'\')) return null;
  if (h.codeUnits.any((c) => c < 0x20 || c == 0x7F)) return null;
  final scheme = _schemeOf(h);
  return scheme == null || _safeSchemes.contains(scheme) ? h : null;
}

/// The scheme of [href] in lower case, or null when it has none: a scheme
/// is what comes before a `:` that precedes any `/`, `?` or `#`.
String? _schemeOf(String href) {
  final colon = href.indexOf(':');
  if (colon == -1) return null;
  final end = href.indexOf(RegExp('[/?#]'));
  if (end != -1 && end < colon) return null;
  return href.substring(0, colon).toLowerCase();
}

/// The attributes a link to [href] gets: a new tab, without an opener, when
/// it goes to another site ([isExternalHref]); none otherwise.
String linkAttributes(String href) =>
    isExternalHref(href) ? ' rel="noopener" target="_blank"' : '';

/// A link reading [label] to [href], with [cls] as its class; both escaped.
///
/// When [href] is not safe to link to ([safeHref]), the label is written as
/// plain text instead, without a link.
String htmlLink(String label, String href, {String? cls}) {
  final safe = safeHref(href);
  if (safe == null) return escapeHtml(label);
  final classAttribute = cls == null ? '' : ' class="${escapeHtml(cls)}"';
  return '<a href="${escapeHtml(safe)}"$classAttribute'
      '${linkAttributes(safe)}>${escapeHtml(label)}</a>';
}
