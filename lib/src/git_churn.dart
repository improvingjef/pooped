import 'dart:io';

Future<Map<String, int>> fileChurn(String repoPath, String revRange) async {
  final ranged = await _runGit(repoPath, ['log', '--name-only', '--pretty=format:', revRange]);
  final full = await _runGit(repoPath, ['log', '--name-only', '--pretty=format:']);
  final output = _successfulOutput(ranged) ?? _successfulOutput(full) ?? '';
  return _parse(output);
}

Future<ProcessResult> _runGit(String repoPath, List<String> args) => Process.run('git', ['-C', repoPath, ...args]);

String? _successfulOutput(ProcessResult result) => switch (result.exitCode) {
  0 => result.stdout.toString(),
  _ => null,
};

Map<String, int> _parse(String output) => output
    .split('\n')
    .map((line) => line.trim())
    .where((line) => line.isNotEmpty)
    .fold(<String, int>{}, (acc, path) => acc..update(path, (v) => v + 1, ifAbsent: () => 1));
