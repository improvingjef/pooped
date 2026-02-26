enum RiskBand { low, moderate, high, veryHigh }

double score(num complexity, num coveragePercent) {
  final c = _normalizeCoverage(coveragePercent.toDouble());
  final cx = complexity.toDouble();
  return (cx * cx * _pow3(1 - c)) + cx;
}

RiskBand band(num crapScore) => switch (crapScore.toDouble()) {
  < 30 => RiskBand.low,
  < 60 => RiskBand.moderate,
  < 120 => RiskBand.high,
  _ => RiskBand.veryHigh,
};

double _normalizeCoverage(double value) => (value <= 1 ? value : value / 100).clamp(0, 1).toDouble();

double _pow3(num n) => n * n * n.toDouble();
