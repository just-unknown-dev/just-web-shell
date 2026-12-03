@TestOn('vm')
library;

import 'dart:io';

import 'package:just_web_shell/src/build/output_folder.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

void main() {
  test('a folder inside the project may be emptied', () {
    checkOutputFolder('build/web');
    checkOutputFolder('./build/../build/web');
  });

  test('the current folder, its parents and roots may not', () {
    expect(() => checkOutputFolder(''), throwsShell('empty'));
    expect(() => checkOutputFolder('.'), throwsShell('current folder'));
    expect(() => checkOutputFolder('..'), throwsShell('current folder'));
    expect(() => checkOutputFolder('build/..'), throwsShell('current folder'));
    expect(
      () => checkOutputFolder(Directory.current.path),
      throwsShell('current folder'),
    );
    final root = Platform.isWindows
        ? '${Directory.current.path.substring(0, 2)}\\'
        : '/';
    expect(() => checkOutputFolder(root), throwsShell(''));
  });

  if (Platform.isWindows) {
    test('compares Windows paths without case', () {
      expect(
        () => checkOutputFolder(Directory.current.path.toUpperCase()),
        throwsShell('current folder'),
      );
    });
  }
}
