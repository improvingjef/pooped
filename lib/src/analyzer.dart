import 'dart:io';
import 'dart:math' as math;

import 'complexity.dart';
import 'crap.dart';
import 'git_churn.dart';

class RiskResult {
  RiskResult({
    required this.path,
    required this.complexity,
    required this.coverage,
    required this.crap,
    required this.churn,
    required this.predictedRisk,
    required this.band,
  });

  final String path;
  final int complexity;
  final double coverage;
  final double crap;
  final int churn;
  final double predictedRisk;
  final RiskBand band;
}

Future<List<RiskResult>> analyze(
  String repoPath, {
  String revRange = 'HEAD~50..HEAD',
  Map<String, double> coverage = const {},
}) async {
  final churn = await fileChurn(repoPath, revRange);
  final files = await _sourceFiles(repoPath);

  final results = await Future.wait(
    files.map((file) async {
      final rel = _relativePath(repoPath, file.path);
      final source = await file.readAsString();
      final cx = fromSource(source);
      final cov = coverage[rel] ?? 0;
      final crapScore = score(cx, cov);
      final touches = churn[rel] ?? 0;
      final predicted = crapScore * math.log(touches + 2);

      return RiskResult(
        path: rel,
        complexity: cx,
        coverage: cov.toDouble(),
        crap: _round3(crapScore),
        churn: touches,
        predictedRisk: _round3(predicted),
        band: band(crapScore),
      );
    }),
  );

  results.sort((a, b) => b.predictedRisk.compareTo(a.predictedRisk));
  return results;
}

Future<List<File>> _sourceFiles(String rootPath) async {
  final root = Directory(rootPath);

  return root
      .list(recursive: true, followLinks: false)
      .where((e) => e is File)
      .cast<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) => !_shouldIgnore(_relativePath(rootPath, f.path)))
      .toList();
}

bool _shouldIgnore(String relativePath) {
  final parts = relativePath.split('/');
  const blocked = {'target', 'deps', '.git', '.dart_tool'};
  return parts.any(blocked.contains);
}

String _relativePath(String rootPath, String fullPath) {
  final root = rootPath.endsWith(Platform.pathSeparator)
      ? rootPath
      : '$rootPath${Platform.pathSeparator}';
  final rel = fullPath.startsWith(root) ? fullPath.substring(root.length) : fullPath;
  return rel.replaceAll('\\', '/');
}

double _round3(num value) => (value * 1000).round() / 1000;
