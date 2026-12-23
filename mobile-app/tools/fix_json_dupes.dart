import 'dart:convert';
import 'dart:io';

void main() {
  final base = 'assets/language';
  for (final lang in ['en', 'hi', 'ur']) {
    final path = '$base/$lang.json';
    final file = File(path);
    if (!file.existsSync()) {
      print('$lang: FILE NOT FOUND at $path');
      continue;
    }
    try {
      final raw = file.readAsStringSync();
      // json.decode with Map automatically takes last value for duplicate keys
      final map = json.decode(raw) as Map<String, dynamic>;
      file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(map));
      print('$lang: OK  keys=${map.length}');
    } catch (e) {
      print('$lang: ERROR $e');
    }
  }
}
