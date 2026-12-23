import 'book_fingerprint.dart';

/// 正文的近似重複簽章：64-bit SimHash 轉 16 進位字串。
///
/// 同一段文字被搬到不同書／不同章、或少數幾個字被改掉時，漢明距離會很小。
String computeSimhash(String content) {
  final normalized = normalizeLiteraryText(content);
  if (normalized.isEmpty) return ''.padRight(16, '0');
  final shingles = <String>{};
  if (normalized.length <= 4) {
    shingles.add(normalized);
  } else {
    for (var i = 0; i + 4 <= normalized.length; i++) {
      shingles.add(normalized.substring(i, i + 4));
    }
  }
  final low = List<int>.filled(32, 0);
  final high = List<int>.filled(32, 0);
  for (final shingle in shingles) {
    final hash = _fnv64(shingle);
    for (var bit = 0; bit < 32; bit++) {
      final mask = 1 << bit;
      low[bit] += (hash.low & mask) != 0 ? 1 : -1;
      high[bit] += (hash.high & mask) != 0 ? 1 : -1;
    }
  }
  var outLow = 0;
  var outHigh = 0;
  for (var bit = 0; bit < 32; bit++) {
    if (low[bit] > 0) outLow |= 1 << bit;
    if (high[bit] > 0) outHigh |= 1 << bit;
  }
  return '${outHigh.toRadixString(16).padLeft(8, '0')}'
      '${outLow.toRadixString(16).padLeft(8, '0')}';
}

({int high, int low}) _fnv64(String value) {
  var h1 = 0x811c9dc5;
  var h2 = 0x9e3779b9;
  for (final unit in value.codeUnits) {
    h1 ^= unit;
    h1 = (h1 * 0x01000193) & 0xffffffff;
    h2 ^= unit + 0x9e37;
    h2 = (h2 * 0x85ebca6b) & 0xffffffff;
  }
  return (high: h1, low: h2);
}

int _hammingHex(String a, String b) {
  if (a.length != 16 || b.length != 16) return 64;
  var distance = 0;
  for (var i = 0; i < 8; i++) {
    final left = int.tryParse(a.substring(i * 2, i * 2 + 2), radix: 16);
    final right = int.tryParse(b.substring(i * 2, i * 2 + 2), radix: 16);
    if (left == null || right == null) return 64;
    var xor = left ^ right;
    while (xor != 0) {
      distance += xor & 1;
      xor >>= 1;
    }
  }
  return distance;
}

/// 兩段正文是否幾乎相同：長度相近且 SimHash 漢明距離 <= [maxDistance]。
bool isNearDuplicateText(
  String a,
  String b, {
  String? simhashA,
  String? simhashB,
  int maxDistance = 10,
}) {
  final lenA = normalizeLiteraryText(a).length;
  final lenB = normalizeLiteraryText(b).length;
  if (lenA < 40 || lenB < 40) return false;
  final ratio = lenA > lenB ? lenA / lenB : lenB / lenA;
  if (ratio > 1.6) return false;
  if (a == b) return true;
  final hashA = simhashA ?? computeSimhash(a);
  final hashB = simhashB ?? computeSimhash(b);
  return _hammingHex(hashA, hashB) <= maxDistance;
}

int simhashDistance(String a, String b) => _hammingHex(a, b);
