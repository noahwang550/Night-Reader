import 'package:shared_preferences/shared_preferences.dart';

/// 書架自動分類的設定：AI 分類預設關，開啟前必須明確同意會送出的資料。
/// 規則/元資料分類是本機運算，不需要這個開關。
class BookClassificationSettings {
  BookClassificationSettings([this._prefs]);

  static const String aiClassificationEnabledKey =
      'shelf.aiClassificationEnabled';
  static const String aiClassificationConsentKey =
      'shelf.aiClassificationConsent';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _ensure() async =>
      _prefs ??= await SharedPreferences.getInstance();

  Future<bool> aiClassificationEnabled() async {
    final prefs = await _ensure();
    return prefs.getBool(aiClassificationEnabledKey) == true &&
        prefs.getBool(aiClassificationConsentKey) == true;
  }

  Future<void> setAiClassification({
    required bool enabled,
    required bool consent,
  }) async {
    final prefs = await _ensure();
    await prefs.setBool(aiClassificationEnabledKey, enabled);
    await prefs.setBool(aiClassificationConsentKey, consent);
  }
}
