import 'package:just_web_shell/just_web_shell.dart';
import 'package:test/test.dart';

void main() {
  const a = WebFont('Inter', 400, 'Inter-Regular', preload: true);
  const b = WebFont('Inter', 600, 'Inter-SemiBold');
  final fonts = WebFontSet(
    {
      a: [1, 2, 3],
      b: [4, 5, 6],
    },
    extras: const {
      'OFL.txt': [7],
    },
  );

  test('names fonts by their content', () {
    expect(
      fonts.pathOf(a),
      matches(RegExp(r'^static/fonts/Inter-Regular\.[0-9a-f]{12}\.woff2$')),
    );
    expect(fonts.pathOf(a), isNot(fonts.pathOf(b)));
    expect(hashedName('x', 'bin', [1]), hashedName('x', 'bin', [1]));
    expect(hashedName('x', 'bin', [1]), isNot(hashedName('x', 'bin', [2])));
    // Equal fonts made apart find the same file.
    expect(
      fonts.pathOf(WebFont('Inter', 400, 'Inter-Regular', preload: true)),
      fonts.pathOf(a),
    );
  });

  test('@font-face rules, preloads and files', () {
    expect(
      fonts.css,
      contains("font-family:'Inter';font-style:normal;font-weight:600"),
    );
    expect(fonts.css, contains("src:url('/${fonts.pathOf(a)}')"));
    expect(fonts.preloads.map((l) => l.href), ['/${fonts.pathOf(a)}']);
    expect(
      fonts.files.keys,
      unorderedEquals([
        fonts.pathOf(a),
        fonts.pathOf(b),
        'static/fonts/OFL.txt',
      ]),
    );
  });

  test('escapes family names in CSS', () {
    final odd = WebFontSet({
      const WebFont("O'Brien", 400, 'O'): [1],
    });
    expect(odd.css, contains(r"font-family:'O\'Brien'"));
  });

  test('a font it does not have is an ArgumentError', () {
    expect(
      () => fonts.pathOf(const WebFont('Other', 400, 'Other')),
      throwsArgumentError,
    );
  });
}
