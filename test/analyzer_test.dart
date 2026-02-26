import 'dart:io';

import 'package:pooped/src/analyzer.dart';
import 'package:test/test.dart';

void main() {
  test('ranks high-risk file first', () async {
    final repo = await Directory.systemTemp.createTemp('pooped-analyze-');
    await _git(repo.path, ['init']);
    await _git(repo.path, ['config', 'user.email', 'pooped@example.com']);
    await _git(repo.path, ['config', 'user.name', 'Pooped']);
    await Directory('${repo.path}/lib').create(recursive: true);

    final high = File('${repo.path}/lib/high.dart');
    final low = File('${repo.path}/lib/low.dart');
    await high.writeAsString('''
int high(int x) {
  if (x > 10) {
    switch (x) {
      case 11: return 1;
      default: return 0;
    }
  }
  return 0;
}
''');
    await low.writeAsString('int low() => 1;\n');

    await _git(repo.path, ['add', '.']);
    await _git(repo.path, ['commit', '-m', 'initial']);

    for (var i = 0; i < 3; i++) {
      await high.writeAsString('// bump $i\n${await high.readAsString()}');
      await _git(repo.path, ['add', '.']);
      await _git(repo.path, ['commit', '-m', 'high $i']);
    }

    final results = await analyze(
      repo.path,
      revRange: 'HEAD~50..HEAD',
      coverage: {'lib/high.dart': 0, 'lib/low.dart': 100},
    );

    expect(results.first.path, 'lib/high.dart');
    expect(results.first.predictedRisk, greaterThan(results.last.predictedRisk));
  });

  test('ignores target and deps directories at any depth', () async {
    final root = await Directory.systemTemp.createTemp('pooped-ignore-');
    await Directory('${root.path}/lib').create(recursive: true);
    await Directory('${root.path}/target/debug').create(recursive: true);
    await Directory('${root.path}/nested/deps/pkg').create(recursive: true);

    await File('${root.path}/lib/app.dart').writeAsString('int app() => 1;\n');
    await File('${root.path}/target/debug/tmp.dart').writeAsString('int bad() => 0;\n');
    await File('${root.path}/nested/deps/pkg/dep.dart').writeAsString('int dep() => 0;\n');

    final results = await analyze(root.path, revRange: 'HEAD~1..HEAD', coverage: {});

    expect(results.any((r) => r.path == 'lib/app.dart'), isTrue);
    expect(results.any((r) => r.path.contains('target/')), isFalse);
    expect(results.any((r) => r.path.contains('deps/')), isFalse);
  });
}

Future<void> _git(String cwd, List<String> args) async {
  final result = await Process.run('git', args, workingDirectory: cwd);
  expect(result.exitCode, 0, reason: 'git ${args.join(' ')} failed: ${result.stderr}');
}
