/// 閱讀模式：連續上下捲動或左右分頁（預設）。
enum ReaderReadingMode {
  vertical('上下滾動'),
  horizontal('左右翻頁');

  const ReaderReadingMode(this.label);

  final String label;

  static const ReaderReadingMode defaultMode = horizontal;

  static ReaderReadingMode parse(String? name) => values.firstWhere(
    (value) => value.name == name,
    orElse: () => defaultMode,
  );
}
