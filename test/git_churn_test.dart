import 'dart:io';

import 'package:pooped/src/git_churn.dart';
import 'package:test/test.dart';

void main() {
  test('counts file touches', () async {
    final repo = await _tempDir('pooped-churn');
    await _git(repo.path, ['init']);
    await _git(repo.path, ['config', 'user.email', 'pooped@example.com']);
    await _git(repo.path, ['config', 'user.name', 'Pooped']);

    await File('${repo.path}/a.dart').writeAsString('void a() {}\n');
    await File('${repo.path}/b.dart').writeAsString('void b() {}\n');
    await _git(repo.path, ['add', '.']);
    await _git(repo.path, ['commit', '-m', 'initial']);

    await File('${repo.path}/a.dart').writeAsString('void a() { print(1); }\n');
    await _git(repo.path, ['add', '.']);
    await _git(repo.path, ['commit', '-m', 'touch a']);

    await File('${repo.path}/a.dart').writeAsString('void a() { print(2); }\n');
    await File('${repo.path}/b.dart').writeAsString('void b() { print(2); }\n');
    await _git(repo.path, ['add', '.']);
    await _git(repo.path, ['commit', '-m', 'touch both']);

    final churn = await fileChurn(repo.path, 'HEAD~10..HEAD');
    expect(churn['a.dart'], 3);
    expect(churn['b.dart'], 2);
  });
}

Future<Directory> _tempDir(String prefix) async {
  final dir = await Directory.systemTemp.createTemp('$prefix-');
  return dir;
}

Future<void> _git(String cwd, List<String> args) async {
  final result = await Process.run('git', args, workingDirectory: cwd);
  expect(result.exitCode, 0, reason: 'git ${args.join(' ')} failed: ${result.stderr}');
}
