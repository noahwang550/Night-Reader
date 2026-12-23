/// 每本書的閱讀狀態。只用使用者明確標記的，不從進度推論「讀完」。
enum BookReadingStatus { reading, finished, dropped }

extension BookReadingStatusLabel on BookReadingStatus {
  String get label => switch (this) {
    BookReadingStatus.reading => '在讀',
    BookReadingStatus.finished => '已讀完',
    BookReadingStatus.dropped => '已棄讀',
  };

  String get menuLabel => switch (this) {
    BookReadingStatus.reading => '還在看',
    BookReadingStatus.finished => '標記看完',
    BookReadingStatus.dropped => '棄讀',
  };
}

/// 推薦回饋：喜歡、沒興趣、加入書架。
enum RecommendationFeedbackAction { like, notInterested, addedToShelf }

/// 一筆推薦是本地分數算的，還是 AI 重排過的。
enum RecommendationProvenance { local, ai }
