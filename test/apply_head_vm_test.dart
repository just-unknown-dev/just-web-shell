@TestOn('vm')
library;

import 'package:just_web_shell/just_web_shell.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  test('applyHead does nothing off the web', () {
    applyHead(site, head('/a'));
  });
}
