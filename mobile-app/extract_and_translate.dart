import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

Future<void> main() async {
  print('Starting extraction script...');

  final screensDir = Directory('lib/view/screens');
  if (!screensDir.existsSync()) {
    print('Screens directory not found!');
    return;
  }

  // Load existing JSOns
  Map<String, String> enMap = _loadJson('assets/language/en.json');
  Map<String, String> hiMap = _loadJson('assets/language/hi.json');
  Map<String, String> urMap = _loadJson('assets/language/ur.json');

  final RegExp textRegex = RegExp(r'''Text\(\s*('[^'$]+'|"[^"$]+")\s*(,|\))''');
  final RegExp hintLabelRegex = RegExp(r'''(hintText|labelText):\s*('[^'$]+'|"[^"$]+")\s*(,|\))''');
  final RegExp toastRegex = RegExp(r'''Fluttertoast\.showToast\(\s*msg:\s*('[^'$]+'|"[^"$]+")\s*(,|\))''');

  Set<String> newlyFoundStrings = {};
  int filesModifiedCount = 0;
  int replaceCount = 0;

  List<FileSystemEntity> files = screensDir.listSync(recursive: true);

  for (var entity in files) {
    if (entity is File && entity.path.endsWith('.dart')) {
      bool fileModified = false;
      String content = entity.readAsStringSync();

      // 1. Process Text(...)
      content = content.replaceAllMapped(textRegex, (match) {
        String quoteStr = match.group(1)!;
        String ending = match.group(2)!;

        // Extract raw string without quotes
        String rawStr = quoteStr.substring(1, quoteStr.length - 1);
        
        // Exclude empty strings or single spaces or special chars only
        if (rawStr.trim().isEmpty || rawStr.trim().length <= 1) {
          return match.group(0)!; 
        }

        newlyFoundStrings.add(rawStr);
        replaceCount++;
        fileModified = true;
        return "Text($quoteStr.tr$ending";
      });

      // 2. Process hintText / labelText
      content = content.replaceAllMapped(hintLabelRegex, (match) {
        String prop = match.group(1)!;
        String quoteStr = match.group(2)!;
        String ending = match.group(3)!;

        String rawStr = quoteStr.substring(1, quoteStr.length - 1);
        if (rawStr.trim().isEmpty || rawStr.trim().length <= 1) {
          return match.group(0)!;
        }

        newlyFoundStrings.add(rawStr);
        replaceCount++;
        fileModified = true;
        return "$prop: $quoteStr.tr$ending";
      });

      // 3. Process Fluttertoast
      content = content.replaceAllMapped(toastRegex, (match) {
        String quoteStr = match.group(1)!;
        String ending = match.group(2)!;

        String rawStr = quoteStr.substring(1, quoteStr.length - 1);
        if (rawStr.trim().isEmpty || rawStr.trim().length <= 1) {
          return match.group(0)!;
        }

        newlyFoundStrings.add(rawStr);
        replaceCount++;
        fileModified = true;
        return "Fluttertoast.showToast(msg: $quoteStr.tr$ending";
      });

      if (fileModified) {
        entity.writeAsStringSync(content);
        filesModifiedCount++;
      }
    }
  }

  print('Finished parsing.');
  print('Modifed $filesModifiedCount files with $replaceCount replacements.');
  print('Total NEW unique strings found: ${newlyFoundStrings.length}');

  // Filter only strings not yet in EN map to avoid re-translating
  List<String> neededTranslations = newlyFoundStrings.where((s) => !enMap.containsKey(s)).toList();
  print('Translating ${neededTranslations.length} strings...');

  for (String txt in neededTranslations) {
    enMap[txt] = txt; // fallback

    try {
      if (!hiMap.containsKey(txt)) {
        hiMap[txt] = await _translate(txt, 'hi');
      }
      if (!urMap.containsKey(txt)) {
        urMap[txt] = await _translate(txt, 'ur');
      }
      // Delay so google doesn't block (Free tier is rate limited)
      await Future.delayed(Duration(milliseconds: 300));
      print('Translated: $txt');
    } catch (e) {
      print('Error translating $txt : $e');
      hiMap[txt] = txt;
      urMap[txt] = txt;
    }
  }

  // Save JSON
  _saveJson('assets/language/en.json', enMap);
  _saveJson('assets/language/hi.json', hiMap);
  _saveJson('assets/language/ur.json', urMap);

  print('All done! JSONs updated successfully.');
}

Map<String, String> _loadJson(String path) {
  File f = File(path);
  if (!f.existsSync()) return {};
  try {
    String c = f.readAsStringSync();
    if (c.trim().isEmpty) return {};
    Map<String, dynamic> j = json.decode(c);
    return j.map((k, v) => MapEntry(k, v.toString()));
  } catch (e) {
    return {};
  }
}

void _saveJson(String path, Map<String, String> data) {
  File f = File(path);
  // Sort keys alphabetically
  var sortedKeys = data.keys.toList()..sort();
  Map<String, String> sortedData = {
    for (var k in sortedKeys) k: data[k]!
  };
  
  f.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(sortedData));
}

Future<String> _translate(String text, String targetLang) async {
  if (text.trim().isEmpty) return text;
  
  final uri = Uri.parse(
      'https://translate.googleapis.com/translate_a/single?client=gtx&sl=en&tl=$targetLang&dt=t&q=${Uri.encodeComponent(text)}');
  final response = await http.get(uri);

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    // Google returns a nested array for sentences
    String translatedText = '';
    for (var i = 0; i < data[0].length; i++) {
        translatedText += data[0][i][0];
    }
    return translatedText;
  }
  return text;
}
