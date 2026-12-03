# Contributing to just_web_shell

Thank you for your interest in contributing to **just_web_shell**: fast first
load and SEO for Flutter web, in pure Dart. Bug fixes, new JSON-LD nodes,
support for other hosts, documentation and tests are all welcome.

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [How to Contribute](#how-to-contribute)
- [Development Setup](#development-setup)
- [Layout](#layout)
- [Coding Guidelines](#coding-guidelines)
- [Commit Message Convention](#commit-message-convention)
- [License](#license)

## Code of Conduct

This project follows our [Code of Conduct](CODE_OF_CONDUCT.md). By
participating you agree to abide by its terms. Report unacceptable behavior
to [contact@justunknown.com](mailto:contact@justunknown.com).

## Getting Started

1. **Fork** the repository on GitHub.
2. **Clone** your fork:

   ```sh
   git clone https://github.com/<you>/just-web-shell.git
   cd just-web-shell
   ```

3. **Install dependencies:**

   ```sh
   dart pub get
   ```

4. **Run the checks** to make sure everything passes before you start:

   ```sh
   dart analyze --fatal-infos
   dart test
   ```

## How to Contribute

### Reporting bugs

Search the [existing issues](https://github.com/just-unknown-dev/just-web-shell/issues)
first, and check the bug on the latest version. Then open an issue with:

- what you expected, and what happened instead;
- the smallest `ShellSite`, `PageHead` or `ShellBuild` setup that shows it,
  and the HTML, `sitemap.xml` or `firebase.json` it produced;
- your Dart and Flutter versions (`flutter --version`), your operating
  system, and the host you deploy to.

**Security problems** (HTML that is not escaped, a link or path that gets
past `safeHref` or the path checks) should not go in a public issue: email
[contact@justunknown.com](mailto:contact@justunknown.com) instead.

### Suggesting features

Open an issue labelled `enhancement` that describes the problem it solves:
a host, a schema.org type, a search engine's requirement. just_web_shell
stays small and has no Flutter dependency, so features that fit a site's
own code are often better there.

### Submitting a pull request

1. Create a branch from `main`:

   ```sh
   git checkout -b fix/sitemap-dates
   ```

2. Make your change, following the [Coding Guidelines](#coding-guidelines).
3. Add or update tests for what changed.
4. Run every check:

   ```sh
   dart format --output=none --set-exit-if-changed .
   dart analyze --fatal-infos
   dart test
   dart test -p chrome
   ```

5. Add a line to the top of [CHANGELOG.md](CHANGELOG.md) when users will
   notice the change.
6. Commit with a [conventional commit message](#commit-message-convention),
   push to your fork, and open a pull request against `main` that says what
   changed and why.

Small pull requests are easier to review. For a large change, open an issue
first to agree on the approach.

## Development Setup

| Tool | Version |
|---|---|
| Dart SDK | 3.11 or later |
| Flutter | only to try the package in a real site |
| Chrome | for `dart test -p chrome` |

To try your copy in a site, point the site at it without changing its
`pubspec.yaml`, in a `pubspec_overrides.yaml` next to it (keep that file out
of git):

```yaml
dependency_overrides:
  just_web_shell:
    path: ../just-web-shell
```

`dart run example/example.dart` builds a small site in memory and prints it.

Before a release, `dart pub publish --dry-run` and
[pana](https://pub.dev/packages/pana) (`dart pub global activate pana`, then
`pana .`) should report no issues.

## Layout

- `lib/just_web_shell.dart` is the main library. Everything it exports runs
  on every platform: no `dart:io`, no Flutter.
- `lib/build.dart` adds what build scripts need, with `dart:io`.
- `lib/src/` holds one file per part (`page_head.dart`, `shell_site.dart`,
  `hosting.dart`…). `src/head/` has the two versions of `applyHead`: the web
  one (`package:web`) and the stub the other platforms get, chosen by a
  conditional import. `src/build/` has the `dart:io` code.
- `test/` has a file per part. Tests that need `dart:io` are in
  `test/build/` and marked `@TestOn('vm')`; the DOM tests of `applyHead` are
  marked `@TestOn('browser')`.

## Coding Guidelines

- Follow [Effective Dart](https://dart.dev/effective-dart). `dart format`
  and the analyzer settings in `analysis_options.yaml` are the rule.
- Document every public API with `///` comments (the analyzer checks it).
- Escape everything that goes into HTML, XML or a `<script>`
  (`escapeHtml`, `escapeJsonForScript`), and check links with `safeHref`.
- Keep the main library free of `dart:io` and Flutter, so it runs anywhere.
- Report a site that cannot be built with a `WebShellException` whose
  message says what is wrong and where.
- Changes to the HTML, `sitemap.xml`, `robots.txt` or `firebase.json` the
  package writes reach every site that uses it: test them, and say so in
  the CHANGELOG.
- Discuss a new dependency in an issue before adding it.

## Commit Message Convention

We use [Conventional Commits](https://www.conventionalcommits.org/):

```text
<type>(<scope>): <short summary>
```

| Type | When to use |
|---|---|
| `feat` | A new feature |
| `fix` | A bug fix |
| `docs` | Documentation only |
| `refactor` | A change that neither fixes a bug nor adds a feature |
| `test` | Adding or updating tests |
| `chore` | Tooling, dependencies, releases |

Examples:

```text
feat(json-ld): add FAQPage nodes
fix(sitemap): leave out lastmod when a page has no date
docs(readme): explain hosting on Cloudflare Pages
```

## License

By contributing to just_web_shell you agree that your contributions will be
licensed under the [BSD 3-Clause License](LICENSE).
