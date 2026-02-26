import 'dart:io';

import 'package:pooped/pooped.dart';
import 'package:test/test.dart';

void main() {
  test('public API can analyze a tiny project', () async {
    final root = await Directory.systemTemp.createTemp('pooped-smoke-');
    await Directory('${root.path}/lib').create(recursive: true);
    await File('${root.path}/lib/app.dart').writeAsString('int app() => 1;\n');

    final results = await analyze(root.path, coverage: {});
    expect(results.any((r) => r.path == 'lib/app.dart'), isTrue);
  });
}
