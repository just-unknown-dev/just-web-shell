/// Fast first load and SEO for Flutter web, in pure Dart.
///
/// Each route ships as real HTML: the built `index.html` ([ShellTemplate])
/// filled with the page's `<head>` ([PageHead], [JsonLd]) and content,
/// shown until Flutter's first frame. [ShellSite] makes a whole site of
/// them, with `404.html`, `sitemap.xml` and `robots.txt`; [WebFontSet] names
/// its fonts by their content; [HostingRules] says how the host serves it.
/// Inside the app, [applyHead] keeps `<head>` right as it changes pages.
///
/// This library runs anywhere: on the web, in the Dart VM and in Flutter.
/// `package:just_web_shell/build.dart` adds what runs at build time, with
/// `dart:io`: `ShellBuild` (a site's whole build command), running
/// `flutter build web`, reading fonts and writing files.
library;

export 'src/apply_head.dart';
export 'src/exception.dart';
export 'src/hosting.dart';
export 'src/html.dart';
export 'src/json_ld.dart';
export 'src/page_head.dart';
export 'src/shell_site.dart';
export 'src/shell_template.dart';
export 'src/site_identity.dart';
export 'src/sitemap.dart';
export 'src/web_fonts.dart';
