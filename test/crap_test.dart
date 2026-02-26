import 'package:pooped/src/crap.dart';
import 'package:test/test.dart';

void main() {
  test('computes CRAP score', () {
    expect(score(10, 75), closeTo(11.5625, 1e-6));
    expect(score(20, 0), 420);
  });

  test('maps score to risk band', () {
    expect(band(10), RiskBand.low);
    expect(band(31), RiskBand.moderate);
    expect(band(65), RiskBand.high);
    expect(band(150), RiskBand.veryHigh);
  });
}
