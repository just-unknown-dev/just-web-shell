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
  /// The built `index.html` [source]; throws a [StateError] naming the first
  /// slot it lacks.
  ShellTemplate(this.source) {
    for (final m in const [
      headOpen,
      headClose,
      bodyOpen,
      bodyClose,
      cssOpen,
      cssClose,
      shellOpen,
      bootstrap,
    ]) {
      if (!source.contains(m)) {
        throw StateError(
          'index.html has no "$m". See ShellTemplate for the slots it needs.',
        );
      }
    }
  }

  static const headOpen = '<!--SEO_HEAD-->';
  static const headClose = '<!--/SEO_HEAD-->';
  static const bodyOpen = '<!--SEO_BODY-->';
  static const bodyClose = '<!--/SEO_BODY-->';
  static const cssOpen = '/*SHELL_CSS*/';
  static const cssClose = '/*/SHELL_CSS*/';
  static const shellOpen = '<div id="static-shell"';
  static const bootstrap = 'flutter_bootstrap.js';

  /// Fades the shell out on Flutter's first frame (Flutter's view is drawn
  /// on top of it by then), then takes it out of the page.
  static const handoffScript =
      "(function(){function hide(){var s=document.getElementById('static-shell');"
      "if(!s)return;s.classList.add('is-hidden');setTimeout(function(){"
      "if(s.parentNode)s.parentNode.removeChild(s)},220)}"
      "window.addEventListener('flutter-first-frame',hide,{once:true})})();";

  /// The CSS the hand-over needs; `ShellSite` puts it before the site's.
  static const baseCss =
      '#static-shell{transition:opacity .16s ease}'
      '#static-shell.is-hidden{opacity:0;pointer-events:none}';

  final String source;

  /// The page with [head], [css] and [body] in their slots, and [shellClass]
  /// on the shell's `<div>`. The markers stay, so a page can be filled
  /// again.
  String fill({
    required String head,
    required String body,
    String css = '',
    String? shellClass,
  }) {
    var out = _between(source, headOpen, headClose, head);
    out = _between(out, bodyOpen, bodyClose, body);
    out = _between(out, cssOpen, cssClose, css);
    if (shellClass != null) {
      out = out.replaceFirst(
        shellOpen,
        '$shellOpen class="${escapeHtml(shellClass)}"',
      );
    }
    return out;
  }

  static String _between(String s, String open, String close, String with_) {
    final a = s.indexOf(open);
    final b = s.indexOf(close, a + open.length);
    return '${s.substring(0, a)}$open\n$with_\n$close'
        '${s.substring(b + close.length)}';
  }

  /// A `web/index.html` to start from: the slots, the hand-over and
  /// Flutter's bootstrap. [background] colours the page before anything
  /// else draws; [headExtra] goes in `<head>` before the slots (icons, a
  /// theme script).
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
