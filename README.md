# just_web_shell

[![pub package](https://img.shields.io/pub/v/just_web_shell.svg)](https://pub.dev/packages/just_web_shell)
[![License: BSD-3-Clause](https://img.shields.io/badge/license-BSD--3--Clause-blue.svg)](LICENSE)

Fast first load and SEO for Flutter web, in pure Dart.

A Flutter web app is one empty `index.html` until the engine has downloaded
and drawn its first frame: a blank screen for visitors, and little for search
engines and link previews. just_web_shell turns the build into **a page per
route**: the built `index.html`, filled with that page's `<head>` (title,
description, canonical URL, share tags, JSON-LD) and its content as real
HTML. The page shows at once, and fades out when Flutter draws its first
frame. Along with the pages come `404.html`, `sitemap.xml`, `robots.txt`,
fonts named by their content, and the hosting rules that serve it all.

It is pure Dart, with no Flutter dependency, so a build script, a Dart
package that builds pages, and the Flutter app itself can all use it.

## How a page loads

1. **HTML first.** `/docs/ecs` is `docs/ecs.html`, served at `/docs/ecs` by
   clean URLs. It holds the page's `<head>`, its CSS inline, and its content.
   Small Latin subsets of the fonts, preloaded, draw it in the right type.
   Crawlers and link previews read this.
2. **Flutter starts behind it.** On its first frame, the `flutter-first-frame`
   event fades the HTML out (`ShellTemplate.handoffScript`).
3. **Moving around** happens in Flutter. `applyHead` keeps the title,
   description, robots, canonical URL and share tags right on every
   navigation.

The words in the HTML should come from the same source as the Flutter views
(a pure Dart content file both import), so the page doesn't change when
Flutter takes over.

## Set up a site

Add it to your Flutter app:

```sh
flutter pub add just_web_shell
```

### 1. `web/index.html`

Give it the three slots, the shell `<div>` and the hand-over script. Start
from `ShellTemplate.starterIndexHtml(...)`, or add them to your own:

```html
<head>
  <base href="$FLUTTER_BASE_HREF">
  …
  <style>/*SHELL_CSS*/ html,body{margin:0;background:#080B17} /*/SHELL_CSS*/</style>
  <!--SEO_HEAD-->
  <title>My app</title>
  <!--/SEO_HEAD-->
</head>
<body>
  <div id="static-shell"><!--SEO_BODY--><!--/SEO_BODY--></div>
  <script>/* ShellTemplate.handoffScript */</script>
  <script src="flutter_bootstrap.js" async></script>
</body>
```

Each marker appears once, and the body slot sits inside the shell `<div>`.
`flutter run` shows what sits between each pair of markers.

### 2. `tool/build.dart`

```dart
import 'dart:io';

import 'package:just_web_shell/build.dart';

const site = SiteIdentity(
  name: 'My app',
  baseUrl: 'https://my.app',
  image: ShareImage('/og/default.png', alt: 'My app'),
  publisherId: 'https://my.app/#org',
);

Future<void> main(List<String> args) async {
  exitCode = await ShellBuild(
    site: site,
    // Your pages: their heads and HTML, from the content the app shows.
    pages: (site, template) => ShellSite(
      site: site,
      template: template,
      css: myCss,
      pages: [for (final p in myPages) ShellPage(head: p.head, body: p.html)],
      notFound: ShellPage(head: notFoundHead, body: notFoundHtml),
    ),
    hosting: const HostingRules(redirects: {'/old': '/new'}),
  ).run(args);
}
```

`dart run tool/build.dart` runs `flutter build web` (WebAssembly with a
JavaScript fallback, no service worker, an empty output folder first), then
writes the pages around its `index.html` and the hosting rules into
`firebase.json`. `--stage flutter|static` runs one step, `--no-wasm` skips
WebAssembly, and `--base-url` builds for a preview address. Deploy
`build/web` as usual.

A site that cannot be built (a template without its slots, two pages in one
file, a path outside the site) stops the build with a `WebShellException`
saying what is wrong.

### 3. The app

Keep `<head>` right as the app changes page:

```dart
import 'package:just_web_shell/just_web_shell.dart';

router.addListener(() => applyHead(site, headFor(router.currentPath)));
```

`applyHead` does nothing off the web, so tests and other platforms can call
it. `MaterialApp` writes its `title` to the tab on every build, so give it
`onGenerateTitle` with the current page's title instead.

To keep the HTML on screen until the real first frame is ready, rather than
showing fallback fonts, hold that frame while the fonts load:

```dart
void main() {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  binding.deferFirstFrame();
  loadFonts()
      .timeout(const Duration(seconds: 3), onTimeout: () {})
      .whenComplete(binding.allowFirstFrame);
  runApp(const MyApp()); // and start Firebase and the like in the background
}
```

### 4. Fonts

Cut the fonts to the characters the pages use, as WOFF2 (`pip install
fonttools brotli`, then `pyftsubset Inter.ttf --unicodes=U+0000-00FF,…
--flavor=woff2`). Then:

```dart
final fonts = loadWebFonts('tool/fonts', const [
  WebFont('Inter', 400, 'Inter-Regular', preload: true),
  WebFont('Inter', 600, 'Inter-SemiBold'),
], extras: ['OFL.txt']);
// ShellSite(css: '${fonts.css}\n$myCss', links: fonts.preloads, files: fonts.files, …)
```

They are served from `/static/fonts/<name>.<hash>.woff2`, which
`HostingRules.flutterCache` caches for a year.

## What's in it

| Library | |
|---|---|
| `just_web_shell.dart` | `ShellTemplate`, `PageHead`, `MetaTag`, `LinkTag`, `JsonLd`, `ShellSite`, `ShellPage`, `buildSitemap`, `buildRobots`, `WebFontSet`, `WebFont`, `hashedName`, `HostingRules`, `CacheRule`, `applyHead`, `WebShellException`, and HTML helpers (`escapeHtml`, `safeHref`, `htmlLink`…). Runs anywhere: the web (JavaScript and WebAssembly), the Dart VM and Flutter. |
| `build.dart` | All of the above, plus `ShellBuild`, `buildFlutterWeb`, `loadWebFonts`, `writeSiteFiles` and `writeFirebaseHosting`. Uses `dart:io`, for build scripts. |

`dart run example/example.dart` builds a two-page site in memory and prints
it.

## Good to know

- **Hosting.** `ShellSite` writes `/x` as `x.html` and expects clean URLs, a
  real 404 (`404.html`) and no catch-all rewrite to `index.html`.
  `HostingRules.firebase()` sets this up for Firebase Hosting. On another
  host, set up the same: Cloudflare Pages does it on its own. The site is
  served from the root of its host.
- **`firebase.json`.** The build replaces the keys of the `hosting` section
  it owns (`public`, `cleanUrls`, `trailingSlash`, `ignore`, `redirects`,
  `headers`) and keeps the rest (`site`, `target`, `predeploy`,
  `rewrites`…). With several sites, pass `ShellBuild.firebaseSite`.
- **Regex rules.** `HostingRules` writes every redirect and header as a
  regex. `firebase serve` on Windows ignores glob rules, and it matches
  header regexes against the file's path, so path-based cache headers only
  show once deployed.
- **Sitemap dates.** A page's `<lastmod>` is its `ShellPage.lastModified`.
  Search engines ignore a date that is always the day of the build, so
  `ShellSite.buildDate` is only used for pages without their own when you
  pass it.
- **Links.** `htmlLink` and `safeHref` refuse `javascript:`, `data:` and
  other schemes; an unsafe link becomes plain text. Links to other sites
  open in a new tab.
- **The HTML leaves after Flutter's first frame.** Search engines index it
  from the page as served. Google's rendering pass sees the Flutter app.
- **No service worker.** `buildFlutterWeb` passes `--pwa-strategy=none`,
  which Flutter warns is deprecated. It is still the only way to avoid the
  default offline-first worker, which would serve stale pages. The empty
  worker it writes also replaces one an earlier build installed.
- **Windows builds.** `buildFlutterWeb` empties the output folder first (and
  refuses to empty the project or a drive). After a build with other
  settings, Flutter deletes files from the previous build that it doesn't
  recognise, comparing paths by case. `d:\` and `D:\` then count as
  different, and it can delete files from `web/` it has just copied.

## Used by

- [engine.justunknown.com](https://engine.justunknown.com), the Just Game
  Engine site.

## Contributing

Issues and pull requests are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md)
and the [Code of Conduct](CODE_OF_CONDUCT.md).

## License

BSD 3-Clause. See [LICENSE](LICENSE).
