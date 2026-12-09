import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:image_picker/image_picker.dart';

import 'package:night_reader/core/ai_repair/ai_chat_client.dart';

/// 從相簿或相機選一張圖，轉成送給模型的 [AiImage]（ADR 0095）。
/// `image_picker` 的 [maxWidth]/[maxHeight] 會在平台側壓縮並按 EXIF 轉正，
/// base64 編碼是純字串運算，放背景 isolate 做、不佔主執行緒。
///
/// 回傳 null 表示讀者取消。不自己解碼像素（`dart:ui` 只能在主 isolate），
/// 不切段（實測單圖可讀完，切段只為延遲、非正確性必需）。
Future<AiImage?> pickSearchImage({
  ImageSource source = ImageSource.gallery,
  int maxDimension = 1600,
}) async {
  final picker = ImagePicker();
  final file = await picker.pickImage(
    source: source,
    maxWidth: maxDimension.toDouble(),
    maxHeight: maxDimension.toDouble(),
    imageQuality: 85,
  );
  if (file == null) return null;
  final bytes = await File(file.path).readAsBytes();
  final base64 = await Isolate.run(() => base64Encode(bytes));
  return AiImage(base64, mime: _mime(file.path));
}

/// 純函式：路徑副檔名 → MIME；認不出來當 JPEG（模型都收）。
String mimeFromPath(String path) => _mime(path);

String _mime(String path) {
  final lower = path.toLowerCase();
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.webp')) return 'image/webp';
  if (lower.endsWith('.gif')) return 'image/gif';
  return 'image/jpeg';
}
