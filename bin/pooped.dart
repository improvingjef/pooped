import 'dart:io';

import 'package:args/args.dart';
import 'package:pooped/pooped.dart';

Future<void> main(List<String> args) async {
  final parser =
      ArgParser()
        ..addOption('path', defaultsTo: Directory.current.path)
        ..addOption('rev-range', defaultsTo: 'HEAD~50..HEAD')
        ..addOption('limit', defaultsTo: '20')
        ..addOption('coverage');

  final matches = parser.parse(args);
  final coveragePath = matches.option('coverage');
  final coverage = coveragePath == null ? <String, double>{} : await readCoverageCsv(coveragePath);
  final limit = int.tryParse(matches.option('limit') ?? '20') ?? 20;

  final results = await analyze(
    matches.option('path') ?? Directory.current.path,
    revRange: matches.option('rev-range') ?? 'HEAD~50..HEAD',
    coverage: coverage,
  );

  stdout.writeln('path,complexity,coverage,crap,churn,predicted_risk,band');
  results.take(limit).forEach((row) {
    stdout.writeln(
      '${row.path},${row.complexity},${row.coverage.toStringAsFixed(2)},'
      '${row.crap.toStringAsFixed(3)},${row.churn},${row.predictedRisk.toStringAsFixed(3)},'
      '${row.band.name}',
    );
  });
}
