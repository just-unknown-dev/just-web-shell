/// What runs at build time, with `dart:io`: [ShellBuild] (a site's whole
/// `tool/build.dart`), [buildFlutterWeb], [loadWebFonts], [writeSiteFiles]
/// and [writeFirebaseHosting]. Everything in `just_web_shell.dart` too.
library;

export 'just_web_shell.dart';
export 'src/build/files_io.dart';
export 'src/build/flutter_web_build.dart';
export 'src/build/shell_build.dart';
