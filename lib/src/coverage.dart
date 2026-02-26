import 'dart:convert';
import 'dart:io';

Future<Map<String, double>> readCoverageCsv(String path) async {
  final file = File(path);
  final exists = await file.exists();
  final raw = exists ? await file.readAsString() : '';

  final entries =
      const LineSplitter()
      .convert(raw)
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .where((line) => !line.startsWith('#'))
      .map(_entry)
      .whereType<MapEntry<String, double>>();

  final out = <String, double>{};
  entries.forEach((e) => out[e.key] = e.value);
  return out;
}

MapEntry<String, double>? _entry(String line) {
  final parts = line.split(',');
  final hasValue = parts.length >= 2;
  final value = hasValue ? double.tryParse(parts.sublist(1).join(',').trim()) : null;
  return value == null ? null : MapEntry(parts.first.trim(), value);
}
