## 0.1.0

First release, taken out of the Just Game Engine site
([engine.justunknown.com](https://engine.justunknown.com)).

`package:just_web_shell/just_web_shell.dart` (runs anywhere, WebAssembly
included):

- `ShellTemplate`: the slots of a Flutter build's `index.html` (each checked
  to be there once, in order), the script that hands over to Flutter on its
  first frame, and a starter `web/index.html`.
- `PageHead`, `MetaTag`, `LinkTag`: a page's `<head>` (title, description,
  canonical, robots, Open Graph, Twitter, JSON-LD), with `copyWith`.
- `JsonLd`: organization, website, web page, software, article, video (with
  clips), breadcrumbs and item list nodes.
- `ShellSite`, `ShellPage`: a page per route with clean-URL file names,
  `404.html`, `sitemap.xml` (with `<lastmod>` only where it is known) and
  `robots.txt`; page and file paths are checked to stay inside the site.
- `WebFontSet`, `WebFont`, `hashedName`: fonts named by their content, their
  `@font-face` rules and preloads.
- `HostingRules`, `CacheRule`: Firebase Hosting's `hosting` section, as regex
  rules.
- `applyHead`: keeps `<head>` right as the app changes page; does nothing off
  the web.
- `escapeHtml`, `escapeJsonForScript`, `safeHref`, `htmlLink` and friends:
  HTML that is escaped, with links limited to safe schemes.
- `WebShellException`: what a site that cannot be built throws.

`package:just_web_shell/build.dart` (`dart:io`, for build scripts):

- `ShellBuild`: a site's whole build command (`--stage`, `--base-url`,
  `--no-wasm`).
- `buildFlutterWeb`, `loadWebFonts`, `writeSiteFiles`, and
  `writeFirebaseHosting`, which updates the `hosting` section of
  `firebase.json` and keeps its other keys, for one site or several.
