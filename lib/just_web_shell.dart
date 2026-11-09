/// Fast first load and SEO for Flutter web, in pure Dart.
///
/// Each route ships as real HTML: the built `index.html` ([ShellTemplate])
/// filled with the page's `<head>` ([PageHead], [JsonLd]) and content,
/// shown until Flutter's first frame. [ShellSite] makes a whole site of
/// them, with `404.html`, `sitemap.xml` and `robots.txt`; [WebFontSet] names
/// its fonts by their content; [HostingRules] says how the host serves it.
///
/// - `package:just_web_shell/build.dart` adds what runs at build time:
///   `ShellBuild` (a site's whole build command), `flutter build web`,
///   reading fonts and writing files.
/// - `package:just_web_shell/head.dart` updates `<head>` inside the app.
library;

export 'src/hosting.dart';
export 'src/html.dart';
export 'src/json_ld.dart';
export 'src/page_head.dart';
export 'src/shell_site.dart';
export 'src/shell_template.dart';
export 'src/site_identity.dart';
export 'src/sitemap.dart';
export 'src/web_fonts.dart';
