## 0.1.0

First release, taken out of the Just Game Engine site (engine.justunknown.com):

- `ShellTemplate`: the slots of a Flutter build's `index.html`, the script that
  hands over to Flutter on its first frame, and a starter `web/index.html`.
- `PageHead`, `MetaTag`, `LinkTag`: a page's `<head>` (title, description,
  canonical, robots, Open Graph, Twitter, JSON-LD).
- `JsonLd`: organization, website, web page, software, article, video (with
  clips), breadcrumbs and item list nodes.
- `ShellSite`, `ShellPage`: a page per route with clean-URL file names,
  `404.html`, `sitemap.xml` and `robots.txt`.
- `WebFontSet`, `WebFont`, `hashedName`: fonts named by their content, their
  `@font-face` rules and preloads.
- `HostingRules`: Firebase Hosting's `hosting` section, as regex rules.
- `build.dart`: `ShellBuild` (a site's whole build command), `buildFlutterWeb`,
  `loadWebFonts`, `writeSiteFiles`, `writeFirebaseHosting`.
- `head.dart`: `applyHead`, to keep `<head>` right as the app changes page.
