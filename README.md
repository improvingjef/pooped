# pooped

Dart risk analysis for codebases that are one refactor away from either enlightenment or incident response.

`pooped` is a CRAP4J-inspired analyzer that helps you prioritize cleanup by actual risk, not vibes.

Signals used:
- Cyclomatic complexity estimate
- CRAP score (`complexity^2 * (1 - coverage)^3 + complexity`)
- Git churn frequency
- Predicted risk (`crap * ln(churn + 2)`)

## Test First, Panic Later

```bash
dart test
```

## Run

```bash
dart run bin/pooped.dart --path /path/to/repo --rev-range HEAD~200..HEAD --limit 20
```

Output columns:

```text
path,complexity,coverage,crap,churn,predicted_risk,band
```

## Optional Coverage CSV

```text
# path,coverage_percent
lib/app.dart,81.2
lib/legacy.dart,14
```

```bash
dart run bin/pooped.dart --path /path/to/repo --coverage coverage.csv
```

## Expected Emotional Journey

1. "Nice, a tool."
2. "Oh no, that file is `veryHigh`."
3. "Okay, now we have a plan."
