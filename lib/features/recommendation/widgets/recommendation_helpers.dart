import 'package:night_reader/core/models/recommendation/recommendation_models.dart';
import 'package:night_reader/core/models/search/search_book.dart';

/// 把快取裡的推薦卡還原成搜尋結果，給「查看」與「加入書架」用。
SearchBook searchBookOfItem(RecommendationItem item) {
  final book = SearchBook(
    bookUrl: item.bookUrl,
    name: item.title,
    author: item.author,
    kind: item.kind,
    coverUrl: item.coverUrl,
    intro: item.intro,
    wordCount: item.wordCount,
    origin: item.origin,
    originName: item.originName,
    type: item.bookType,
  );
  book.addOrigin(item.origin, name: item.originName);
  for (final origin in item.origins) {
    book.addOrigin(origin.url, name: origin.name);
  }
  return book;
}

String formatRecommendationUpdatedAt(DateTime? time) {
  if (time == null) return '尚未更新';
  final local = time.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  final now = DateTime.now();
  final sameDay =
      now.year == local.year &&
      now.month == local.month &&
      now.day == local.day;
  final clock = '${two(local.hour)}:${two(local.minute)}';
  if (sameDay) return '上次更新 $clock';
  return '上次更新 ${local.month}/${local.day} $clock';
}
