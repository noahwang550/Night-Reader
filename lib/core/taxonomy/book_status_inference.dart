import '../models/book/book.dart';
import '../models/book/book_classification.dart';
import 'book_taxonomy.dart';

/// 用書源已有的資料（最新章節標題、kind、customTag、分類標籤）推測連載
/// 狀態；推不出來回 [ShelfStatus.unknown]。
///
/// 使用者手動鎖定的狀態最優先；已有明確狀態（PC/同步/手動寫入）也不覆蓋。
/// 書名與簡介不列入，避免「完结之后」這類字樣誤判。
class BookStatusInference {
  BookStatusInference._();

  static const List<String> completedKeywords = [
    '大結局',
    '大结局',
    '最終章',
    '最终章',
    '最終話',
    '最终话',
    '最終回',
    '最终回',
    '終章',
    '终章',
    '後記',
    '后记',
    '尾聲',
    '尾声',
    '全書完',
    '全书完',
    '全書終',
    '全书终',
    '已完本',
    '完本',
    '已完結',
    '已完结',
    '完結',
    '完结',
    '全本',
    'completed',
    'complete',
    'finished',
  ];

  static const List<String> ongoingKeywords = [
    '未完結',
    '未完结',
    '未完本',
    '未完待續',
    '未完待续',
    '連載中',
    '连载中',
    '連載',
    '连载',
    '更新中',
    '更新至',
    '更新到',
    'ongoing',
    'serializing',
    'in progress',
    'updating',
  ];

  /// 含「未…」的詞會同時命中「完結」，必須先判連載。
  static bool _isNegatedOngoing(String text, Iterable<String> ongoing) {
    for (final keyword in ongoing) {
      final normalized = _normalize(keyword);
      if (normalized.contains('未') && text.contains(normalized)) return true;
    }
    return false;
  }

  static ShelfStatus statusOf(
    Book book, {
    List<String> tags = const [],
    BookTaxonomy? taxonomy,
  }) {
    if (book.shelfStatusLocked) return ShelfStatus.parse(book.shelfStatus);
    final stored = ShelfStatus.parse(book.shelfStatus);
    if (stored != ShelfStatus.unknown) return stored;

    final completed = <String>{
      ...completedKeywords,
      ...?taxonomy?.statusKeywords['completed'],
    };
    final ongoing = <String>{
      ...ongoingKeywords,
      ...?taxonomy?.statusKeywords['serializing'],
    };

    final latest = book.latestChapterTitle?.trim() ?? '';
    final fromLatest = _detect(latest, completed, ongoing);
    if (fromLatest != null) return fromLatest;

    final metadata = [
      book.kind ?? '',
      book.customTag ?? '',
      ...tags,
    ].where((value) => value.trim().isNotEmpty).join(' ');
    return _detect(metadata, completed, ongoing) ?? ShelfStatus.unknown;
  }

  static ShelfStatus? _detect(
    String raw,
    Iterable<String> completed,
    Iterable<String> ongoing,
  ) {
    if (raw.trim().isEmpty) return null;
    final text = _normalize(raw);
    if (_isNegatedOngoing(text, ongoing)) return ShelfStatus.ongoing;
    for (final keyword in completed) {
      if (text.contains(_normalize(keyword))) return ShelfStatus.completed;
    }
    for (final keyword in ongoing) {
      if (text.contains(_normalize(keyword))) return ShelfStatus.ongoing;
    }
    return null;
  }

  static String _normalize(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}
