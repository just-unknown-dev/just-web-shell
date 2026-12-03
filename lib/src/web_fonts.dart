import 'package:crypto/crypto.dart';

import 'page_head.dart';

/// `stem.<12 hex of its SHA-256>.extension`: a name that changes when the
/// content does, so the file can be cached for ever.
String hashedName(String stem, String extension, List<int> bytes) =>
    '$stem.${sha256.convert(bytes).toString().substring(0, 12)}.$extension';

/// One font face: its CSS [family], [weight] and [style], from the WOFF2
/// file named [file] (without `.woff2`). [preload] fetches it with the page,
/// for the faces the first screen shows.
final class WebFont {
  /// The face of [family] at [weight], from [file]`.woff2`.
  const WebFont(
    this.family,
    this.weight,
    this.file, {
    this.style = 'normal',
    this.preload = false,
  });

  /// Its CSS `font-family`: the name the pages' CSS asks for.
  final String family;

  /// Its `font-weight`: 400, 600…
  final int weight;

  /// Its `font-style`: `normal` or `italic`.
  final String style;

  /// Its file's name, without `.woff2`.
  final String file;

  /// Whether the pages preload it.
  final bool preload;

  @override
  bool operator ==(Object other) =>
      other is WebFont &&
      other.family == family &&
      other.weight == weight &&
      other.style == style &&
      other.file == file &&
      other.preload == preload;

  @override
  int get hashCode => Object.hash(family, weight, style, file, preload);
}

/// The pages' fonts, served from [folder] under names made from their
/// content, with their `@font-face` rules and preload links. Cut them to
/// the characters the pages use (fonttools' `pyftsubset --flavor=woff2`)
/// so they stay small; Flutter keeps its own full copies.
final class WebFontSet {
  /// [faces] with their WOFF2 bytes; [extras] (licences) are served in the
  /// same folder under their own names.
  WebFontSet(
    Map<WebFont, List<int>> faces, {
    this.folder = 'static/fonts',
    Map<String, List<int>> extras = const {},
  }) : _faces = {
         for (final MapEntry(key: font, value: bytes) in faces.entries)
           font: (hashedName(font.file, 'woff2', bytes), bytes),
       },
       _extras = extras;

  /// Where the fonts are served, from the site's root (no leading `/`).
  final String folder;
  final Map<WebFont, (String, List<int>)> _faces;
  final Map<String, List<int>> _extras;

  /// The faces, in the order given.
  Iterable<WebFont> get fonts => _faces.keys;

  /// Where [font] is served, from the site's root. Throws an
  /// [ArgumentError] when [font] is not one of [fonts].
  String pathOf(WebFont font) {
    final face = _faces[font];
    if (face == null) {
      throw ArgumentError.value(font.file, 'font', 'is not in this WebFontSet');
    }
    return '$folder/${face.$1}';
  }

  /// The `@font-face` rules, one per line. They load from `/[folder]`, so
  /// the site is served from the root of its host.
  String get css => [
    for (final f in fonts)
      "@font-face{font-family:'${_cssString(f.family)}';font-style:${f.style};"
          'font-weight:${f.weight};font-display:swap;'
          "src:url('/${_cssString(pathOf(f))}') format('woff2')}",
  ].join('\n');

  static String _cssString(String s) =>
      s.replaceAll(r'\', r'\\').replaceAll("'", r"\'");

  /// Preloads for the faces marked [WebFont.preload].
  List<LinkTag> get preloads => [
    for (final f in fonts)
      if (f.preload) LinkTag.preloadFont('/${pathOf(f)}'),
  ];

  /// Every file to serve: the faces and the extras.
  Map<String, List<int>> get files => {
    for (final MapEntry(key: font, value: (_, bytes)) in _faces.entries)
      pathOf(font): bytes,
    for (final MapEntry(:key, :value) in _extras.entries) '$folder/$key': value,
  };
}
