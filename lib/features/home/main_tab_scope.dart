import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// 讓分頁知道「自己是不是目前分頁、主頁是不是正在換頁」；只讀不重建，
/// 給需要延後非同步更新、避免在換頁動畫中重建內容的分頁使用。
class MainTabScope extends InheritedWidget {
  const MainTabScope({
    super.key,
    required this.active,
    required this.switching,
    required super.child,
  });

  final ValueListenable<bool> active;
  final ValueListenable<bool> switching;

  static MainTabScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<MainTabScope>();

  @override
  bool updateShouldNotify(MainTabScope oldWidget) => false;
}
