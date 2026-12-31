import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MindxAiService {
  static String hashPass(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }

  static Future<bool> checkAdminPass(String input) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('mindx_ai_admin_pass') ?? hashPass('MINDX2026');
    return hashPass(input) == saved;
  }

  static Future<void> setAdminPass(String newPass) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mindx_ai_admin_pass', hashPass(newPass));
  }

  static Future<Map<String, dynamic>> getAdminConfig() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'dailyLimit': prefs.getInt('daily_limit') ?? 50,
      'img2imgEnabled': prefs.getBool('img2img_enabled') ?? true,
      'notice': prefs.getString('admin_notice') ?? '',
    };
  }

  static Future<void> saveAdminConfig({
    required int dailyLimit,
    required bool img2imgEnabled,
    required String notice,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('daily_limit', dailyLimit);
    await prefs.setBool('img2img_enabled', img2imgEnabled);
    await prefs.setString('admin_notice', notice);
  }

  static Future<int> getTodayUsage() async {
    final prefs = await SharedPreferences.getInstance();
    final todayKey = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = prefs.getString('usage_date') ?? '';
    if (savedDate != todayKey) {
      await prefs.setString('usage_date', todayKey);
      await prefs.setInt('usage_count', 0);
      return 0;
    }
    return prefs.getInt('usage_count') ?? 0;
  }

  static Future<void> incrementUsage(int count) async {
    final current = await getTodayUsage();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('usage_count', current + count);
  }

  static bool _containsPersian(String text) {
    return RegExp(r'[\u0600-\u06FF]').hasMatch(text);
  }

  static Future<String> translateToEnglishIfNeeded(String prompt) async {
    if (!_containsPersian(prompt)) return prompt;
    try {
      final host = 'https://translate.' + 'googleapis.com';
      final uri = Uri.parse(
        '$host/translate_a/single?client=gtx&sl=fa&tl=en&dt=t&q=${Uri.encodeComponent(prompt)}',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is List && decoded.isNotEmpty && decoded[0] is List) {
          final buffer = StringBuffer();
          for (final item in decoded[0]) {
            if (item is List && item.isNotEmpty) {
              buffer.write(item[0]);
            }
          }
          final translated = buffer.toString().trim();
          if (translated.isNotEmpty) return translated;
        }
      }
    } catch (_) {}
    return prompt;
  }

  static Future<String?> _uploadTempReference(File imageFile) async {
    try {
      final host = 'https://tmpfiles.' + 'org';
      final request = http.MultipartRequest('POST', Uri.parse('$host/api/v1/upload'));
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));
      final streamed = await request.send().timeout(const Duration(seconds: 25));
      final resp = await http.Response.fromStream(streamed);
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final rawUrl = data['data']?['url']?.toString() ?? '';
        if (rawUrl.contains('tmpfiles.org/')) {
          return rawUrl.replaceFirst('tmpfiles.org/', 'tmpfiles.org/dl/');
        }
      }
    } catch (_) {}
    return null;
  }

  static Future<List<Uint8List>> generateBatch({
    required String rawPrompt,
    required String stylePrompt,
    required int width,
    required int height,
    required int batchCount,
    File? referenceImage,
  }) async {
    final englishPrompt = await translateToEnglishIfNeeded(rawPrompt);
    final combined = '$englishPrompt, $stylePrompt';
    final encoded = Uri.encodeComponent(combined);

    String? refUrl;
    if (referenceImage != null) {
      refUrl = await _uploadTempReference(referenceImage);
    }

    final List<Uint8List> results = [];
    final rng = Random();
    final host = 'https://image.' + 'pollinations.ai';

    for (int i = 0; i < batchCount; i++) {
      final seed = rng.nextInt(9999999);
      String urlStr =
          '$host/prompt/$encoded?width=$width&height=$height&seed=$seed&nologo=true';
      if (refUrl != null && refUrl.isNotEmpty) {
        urlStr += '&model=kontext&image=${Uri.encodeComponent(refUrl)}';
      }
      final response = await http.get(Uri.parse(urlStr)).timeout(const Duration(seconds: 80));
      if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
        results.add(response.bodyBytes);
      }
    }
    return results;
  }

  static Future<Directory> getGalleryDir() async {
    final baseDir = await getApplicationDocumentsDirectory();
    final dir = Directory('${baseDir.path}/MINDX_Gallery');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<File> saveToGallery(Uint8List bytes, int index) async {
    final dir = await getGalleryDir();
    final file = File('${dir.path}/MINDX_${DateTime.now().millisecondsSinceEpoch}_$index.jpg');
    await file.writeAsBytes(bytes);
    try {
      final publicDir = Directory('/storage/emulated/0/Download/MINDX_AI');
      if (!await publicDir.exists()) {
        await publicDir.create(recursive: true);
      }
      await File('${publicDir.path}/MINDX_${DateTime.now().millisecondsSinceEpoch}_$index.jpg')
          .writeAsBytes(bytes);
    } catch (_) {}
    return file;
  }

  static Future<List<File>> loadSavedGallery() async {
    final dir = await getGalleryDir();
    if (!await dir.exists()) return [];
    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.jpg') || f.path.endsWith('.png'))
        .toList();
    files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    return files;
  }
}
