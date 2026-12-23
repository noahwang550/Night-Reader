/// 抓取正文時順便留下的原始頁面，給章節異常時保存與規則修復用。
class FetchedRawPage {
  const FetchedRawPage({
    required this.pageUrl,
    required this.body,
    this.contentType = 'text/html',
    this.metadata = const <String, Object?>{},
  });

  final String pageUrl;
  final String body;
  final String contentType;
  final Map<String, Object?> metadata;
}

class ContentFetchSnapshot {
  const ContentFetchSnapshot({
    required this.content,
    this.pages = const <FetchedRawPage>[],
  });

  final String content;
  final List<FetchedRawPage> pages;
}
