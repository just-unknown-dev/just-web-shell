import 'exception.dart';
import 'html.dart';

/// A Flutter web build's `index.html` with three slots, filled once per
/// page: the page's `<head>` tags, its CSS and its content. The content
/// sits in `<div id="static-shell">`, shows at once, and fades out when
/// Flutter draws its first frame ([handoffScript]).
///
/// Put the slots in `web/index.html` (or start from [starterIndexHtml]):
///
/// ```html
/// <style>/*SHELL_CSS*//*/SHELL_CSS*/</style>
/// <!--SEO_HEAD--><title>Fallback</title><!--/SEO_HEAD-->
/// …
/// <div id="static-shell"><!--SEO_BODY--><!--/SEO_BODY--></div>
/// <script>…ShellTemplate.handoffScript…</script>
/// <script src="flutter_bootstrap.js" async></script>
/// ```
///
/// What sits between a pair of markers is the default `flutter run` shows.
final class ShellTemplate {
  /// The built `index.html` [source]. Throws a [WebShellException] when a
  /// marker is missing or repeated, when a pair is out of order, or when
  /// the body slot is not inside the shell's `<div>`.
  ShellTemplate(this.source) {
    for (final m in const [
      cssOpen,
      cssClose,
      headOpen,
      headClose,
      shellOpen,
      bodyOpen,
      bodyClose,
    ]) {
      final n = _count(source, m);
      if (n != 1) {
        throw WebShellException(
          n == 0
              ? 'index.html has no "$m". See ShellTemplate for the slots it '
                    'needs.'
              : 'index.html has "$m" $n times; it needs it once.',
        );
      }
    }
    if (!source.contains(bootstrap)) {
      throw const WebShellException(
        'index.html does not load "$bootstrap", so Flutter never starts.',
      );
    }
    final shell = source.indexOf(shellOpen);
    if (source.indexOf('>', shell) == -1) {
      throw const WebShellException('index.html never closes "$shellOpen".');
    }
    final regions = [
      (source.indexOf(cssOpen), source.indexOf(cssClose), 'the CSS slot'),
      (source.indexOf(headOpen), source.indexOf(headClose), 'the head slot'),
      (shell, source.indexOf('>', shell), 'the shell <div>'),
      (source.indexOf(bodyOpen), source.indexOf(bodyClose), 'the body slot'),
    ];
    for (final (open, close, name) in regions) {
      if (close < open) {
        throw WebShellException('In index.html, $name closes before it opens.');
      }
    }
    if (regions[3].$1 < regions[2].$2) {
      throw const WebShellException(
        'In index.html, the body slot is not inside <div id="static-shell">.',
      );
    }
    final sorted = [...regions]..sort((a, b) => a.$1.compareTo(b.$1));
    for (var i = 1; i < sorted.length; i++) {
      if (sorted[i].$1 < sorted[i - 1].$2) {
        throw WebShellException(
          'In index.html, ${sorted[i].$3} is inside ${sorted[i - 1].$3}.',
        );
      }
    }
  }

  /// Opens the head slot.
  static const headOpen = '<!--SEO_HEAD-->';

  /// Closes the head slot.
  static const headClose = '<!--/SEO_HEAD-->';

  /// Opens the body slot, inside the shell's `<div>`.
  static const bodyOpen = '<!--SEO_BODY-->';

  /// Closes the body slot.
  static const bodyClose = '<!--/SEO_BODY-->';

  /// Opens the CSS slot, inside a `<style>`.
  static const cssOpen = '/*SHELL_CSS*/';

  /// Closes the CSS slot.
  static const cssClose = '/*/SHELL_CSS*/';

  /// The start of the shell's `<div>`, which [handoffScript] hides.
  static const shellOpen = '<div id="static-shell"';

  /// The script that starts Flutter, which the template must load.
  static const bootstrap = 'flutter_bootstrap.js';

  /// Fades the shell out on Flutter's first frame (Flutter's view is drawn
  /// on top of it by then), then takes it out of the page.
  static const handoffScript =
      "(function(){function hide(){var s=document.getElementById('static-shell');"
      "if(!s)return;s.classList.add('is-hidden');setTimeout(function(){"
      'if(s.parentNode)s.parentNode.removeChild(s)},220)}'
      "window.addEventListener('flutter-first-frame',hide,{once:true})})();";

  /// The CSS the hand-over needs; `ShellSite` puts it before the site's.
  static const baseCss =
      '#static-shell{transition:opacity .16s ease}'
      '#static-shell.is-hidden{opacity:0;pointer-events:none}';

  /// The template's HTML.
  final String source;

  static final _classAttribute = RegExp(
    r'''\s+class\s*=\s*("[^"]*"|'[^']*'|[^\s>]+)''',
  );

  /// The page with [head], [css] and [body] in their slots, and
  /// [shellClass] as the class of the shell's `<div>` (replacing any class
  /// it had; none when null). The markers stay, so a filled page can be
  /// filled again.
  String fill({
    required String head,
    required String body,
    String css = '',
    String? shellClass,
  }) {
    final shell = source.indexOf(shellOpen);
    final shellEnd = source.indexOf('>', shell);
    final attributes = source
        .substring(shell + shellOpen.length, shellEnd)
        .replaceAll(_classAttribute, '');
    final edits = [
      _slot(cssOpen, cssClose, css),
      _slot(headOpen, headClose, head),
      (
        shell,
        shellEnd + 1,
        '$shellOpen'
            '${shellClass == null ? '' : ' class="${escapeHtml(shellClass)}"'}'
            '$attributes>',
      ),
      _slot(bodyOpen, bodyClose, body),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    final out = StringBuffer();
    var at = 0;
    for (final (start, end, text) in edits) {
      out
        ..write(source.substring(at, start))
        ..write(text);
      at = end;
    }
    out.write(source.substring(at));
    return out.toString();
  }

  (int, int, String) _slot(String open, String close, String content) => (
    source.indexOf(open) + open.length,
    source.indexOf(close),
    '\n$content\n',
  );

  static int _count(String s, String m) {
    var n = 0;
    for (var i = s.indexOf(m); i != -1; i = s.indexOf(m, i + m.length)) {
      n++;
    }
    return n;
  }

  /// A `web/index.html` to start from: the slots, the hand-over and
  /// Flutter's bootstrap. [lang] is the `<html lang>`; [background] colours
  /// the page before anything else draws; [headExtra] goes in `<head>`
  /// before the slots (icons, a theme script).
  static String starterIndexHtml({
    required String title,
    required String description,
    String lang = 'en',
    String background = '#ffffff',
    String headExtra = '',
  }) =>
      '''
<!DOCTYPE html>
<html lang="${escapeHtml(lang)}">
<head>
  <base href="\$FLUTTER_BASE_HREF">
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link rel="manifest" href="manifest.json">
  <link rel="icon" type="image/png" href="favicon.png">
$headExtra
  <style>$cssOpen
html,body{margin:0;background:${escapeHtml(background)}}
$cssClose</style>
  $headOpen
  <title>${escapeHtml(title)}</title>
  <meta name="description" content="${escapeHtml(description)}">
  $headClose
</head>
<body>
  $shellOpen>$bodyOpen$bodyClose</div>
  <script>$handoffScript</script>
  <script src="$bootstrap" async></script>
</body>
</html>
''';
}
