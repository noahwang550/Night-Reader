import 'package:flutter/widgets.dart';

/// 左右翻頁的自訂頁面框：只露出目前頁的高度；底下的正文仍用同一個捲動
/// 視窗排版，由這裡裁掉下一頁與頁尾空白。頁面身分由 ReaderTextView 的
/// 頁錨點（章節＋頁碼）狀態決定。
final class ReaderPagedViewport extends StatelessWidget {
  const ReaderPagedViewport({
    super.key,
    required this.pageHeight,
    required this.viewportHeight,
    required this.child,
  });

  final double pageHeight;
  final double viewportHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: pageHeight,
      width: double.infinity,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: viewportHeight,
          maxHeight: viewportHeight,
          child: child,
        ),
      ),
    );
  }
}
