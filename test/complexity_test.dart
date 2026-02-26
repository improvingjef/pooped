import 'package:pooped/src/complexity.dart';
import 'package:test/test.dart';
import 'dart:io';

void main() {
  test('counts control-flow tokens and ignores string literals', () {
    const source = '''
void run(int x) {
  final t = "if while switch";
  if (x > 0) {
    switch (x) {
      case 1:
        break;
      default:
        break;
    }
  }
}
''';

    expect(fromSource(source), 3);
  });

  test('all production Dart files stay low complexity', () async {
    final files = [
      ...Directory('bin').listSync(recursive: true, followLinks: false),
      ...Directory('lib').listSync(recursive: true, followLinks: false),
    ].whereType<File>().where((f) => f.path.endsWith('.dart'));

    await Future.wait(
      files.map((file) async {
        final source = await file.readAsString();
        final value = fromSource(source);
        expect(value <= 4, isTrue, reason: '${file.path} should be <= 4, got $value');
      }),
    );
  });
}
