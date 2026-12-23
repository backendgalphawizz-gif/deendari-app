import 'dart:convert';
import 'dart:io';

void main() {
  var files = [
    'assets/language/en.json',
    'assets/language/hi.json',
    'assets/language/ur.json',
  ];

  var maps = <String, Map<String, dynamic>>{};
  for (var f in files) {
    var content = File(f).readAsStringSync();
    maps[f] = jsonDecode(content) as Map<String, dynamic>;
  }

  var allKeys = <String>{};
  for (var m in maps.values) {
    allKeys.addAll(m.keys);
  }

  var ok = true;
  for (var f in files) {
    var missing = allKeys.difference(maps[f]!.keys.toSet());
    print('$f missing ${missing.length}');
    if (missing.isNotEmpty) {
      ok = false;
      print(missing.join('\n'));
    }
  }

  if (ok) print('All locales have equal keys');
}
