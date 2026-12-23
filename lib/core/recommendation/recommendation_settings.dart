import 'package:shared_preferences/shared_preferences.dart';

/// 推薦的設定：AI 重排預設關、開啟要明確同意；冷啟動的題材／作者偏好。
class RecommendationSettings {
  RecommendationSettings([this._prefs]);

  static const String aiRerankEnabledKey = 'recommendation.aiRerankEnabled';
  static const String aiRerankConsentKey = 'recommendation.aiRerankConsent';
  static const String bootstrapCategoriesKey =
      'recommendation.bootstrapCategories';
  static const String bootstrapAuthorsKey = 'recommendation.bootstrapAuthors';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _ensure() async =>
      _prefs ??= await SharedPreferences.getInstance();

  Future<bool> aiRerankEnabled() async {
    final prefs = await _ensure();
    return prefs.getBool(aiRerankEnabledKey) == true &&
        prefs.getBool(aiRerankConsentKey) == true;
  }

  Future<void> setAiRerank({
    required bool enabled,
    required bool consent,
  }) async {
    final prefs = await _ensure();
    if (enabled && consent) {
      await prefs.setBool(aiRerankEnabledKey, true);
      await prefs.setBool(aiRerankConsentKey, true);
    } else {
      await prefs.setBool(aiRerankEnabledKey, false);
      await prefs.setBool(aiRerankConsentKey, false);
    }
  }

  Future<List<String>> bootstrapCategories() async {
    final prefs = await _ensure();
    return prefs.getStringList(bootstrapCategoriesKey) ?? const [];
  }

  Future<List<String>> bootstrapAuthors() async {
    final prefs = await _ensure();
    return prefs.getStringList(bootstrapAuthorsKey) ?? const [];
  }

  Future<void> saveBootstrap({
    required List<String> categories,
    required List<String> authors,
  }) async {
    final prefs = await _ensure();
    final categoriesClean = _clean(categories);
    final authorsClean = _clean(authors);
    if (categoriesClean.isEmpty) {
      await prefs.remove(bootstrapCategoriesKey);
    } else {
      await prefs.setStringList(bootstrapCategoriesKey, categoriesClean);
    }
    if (authorsClean.isEmpty) {
      await prefs.remove(bootstrapAuthorsKey);
    } else {
      await prefs.setStringList(bootstrapAuthorsKey, authorsClean);
    }
  }

  static List<String> _clean(List<String> values) {
    final out = <String>[];
    final seen = <String>{};
    for (final value in values) {
      final trimmed = value.trim();
      if (trimmed.isEmpty || !seen.add(trimmed)) continue;
      out.add(trimmed);
    }
    return out;
  }
}
