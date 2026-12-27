import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:night_reader/core/constant/prefer_key.dart';
import 'package:night_reader/features/settings/appearance_settings_page.dart';
import 'package:night_reader/features/settings/settings_provider.dart';
import 'package:night_reader/features/settings/theme_settings_provider.dart';
import 'package:night_reader/shared/theme/app_style.dart';
import 'package:night_reader/shared/theme/custom_app_theme.dart';
import 'package:night_reader/shared/widgets/glass/tab_bar_look.dart';
import 'package:night_reader/shared/widgets/skeleton/skeleton.dart';
import 'package:night_reader/shared/widgets/skeleton/skeleton_reveal.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late ThemeSettingsProvider themeSettings;
  late SettingsProvider appSettings;

  /// 預設是一般手機的大小（393×852）。
  Future<void> pumpPage(
    WidgetTester tester, {
    Size size = const Size(393, 852),
    Map<String, Object> initialValues = const <String, Object>{},
  }) async {
    SharedPreferences.setMockInitialValues(initialValues);
    prefs = await SharedPreferences.getInstance();
    GetIt.instance.registerSingleton<SharedPreferences>(prefs);
    addTearDown(GetIt.instance.reset);
    themeSettings = ThemeSettingsProvider();
    appSettings = SettingsProvider();
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: themeSettings),
          ChangeNotifierProvider.value(value: appSettings),
        ],
        child: Consumer2<ThemeSettingsProvider, SettingsProvider>(
          builder: (context, theme, settings, _) {
            final brightness = settings.themeMode == ThemeMode.light
                ? Brightness.light
                : Brightness.dark;
            return MaterialApp(
              theme: buildAppTheme(
                theme.styleFor(brightness),
                brightness,
                accent: theme.accent,
                pureBlack: theme.pureBlack,
              ),
              home: const AppearanceSettingsPage(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('預設只露出三套主題與五個推薦強調色，其餘收在更多主題與更多顏色', (tester) async {
    await pumpPage(tester);
    for (final preset in AppThemePreset.values) {
      expect(find.bySemanticsLabel(preset.label), findsOneWidget);
    }
    for (final accent in AppAccent.recommended) {
      expect(find.bySemanticsLabel(accent.label), findsOneWidget);
    }
    for (final accent in AppAccent.values) {
      if (!AppAccent.recommended.contains(accent)) {
        expect(find.bySemanticsLabel(accent.label), findsNothing);
      }
    }
    expect(find.text('更多主題'), findsOneWidget);
    expect(find.text('更多顏色'), findsOneWidget);
    expect(find.bySemanticsLabel(AppStyle.kraft.label), findsNothing);
    expect(find.text('深色用純黑'), findsNothing);
  });

  testWidgets('點預設主題會同時換深淺、風格與純黑並保存', (tester) async {
    await pumpPage(tester);
    expect(themeSettings.lightStyle, AppStyle.paper);
    expect(themeSettings.darkStyle, ThemeSettingsProvider.defaultDarkStyle);
    expect(themeSettings.pureBlack, isTrue);
    expect(appSettings.themeMode, ThemeMode.dark);

    await tester.tap(find.bySemanticsLabel('紙墨'));
    await tester.pumpAndSettle();
    expect(appSettings.themeMode, ThemeMode.light);
    expect(prefs.getString(PreferKey.themeMode), ThemeMode.light.name);
    expect(themeSettings.lightStyle, AppStyle.paper);
    expect(
      prefs.getString(PreferKey.lightStyle),
      anyOf(isNull, AppStyle.paper.name),
    );
    expect(themeSettings.darkStyle, ThemeSettingsProvider.defaultDarkStyle);
    final lightContext = tester.element(find.byType(AppearanceSettingsPage));
    expect(
      Theme.of(lightContext).scaffoldBackgroundColor,
      AppStyle.paper.light.background,
    );

    await tester.tap(find.bySemanticsLabel('夜墨'));
    await tester.pumpAndSettle();
    expect(appSettings.themeMode, ThemeMode.dark);
    expect(themeSettings.darkStyle, AppStyle.paper);
    expect(themeSettings.pureBlack, isFalse);
    expect(prefs.getString(PreferKey.darkStyle), AppStyle.paper.name);
    expect(prefs.getBool(PreferKey.pureBlack), isFalse);
    final nightContext = tester.element(find.byType(AppearanceSettingsPage));
    expect(
      Theme.of(nightContext).scaffoldBackgroundColor,
      AppStyle.paper.dark.background,
    );

    await tester.tap(find.bySemanticsLabel('純黑'));
    await tester.pumpAndSettle();
    expect(appSettings.themeMode, ThemeMode.dark);
    expect(themeSettings.darkStyle, AppStyle.plain);
    expect(themeSettings.pureBlack, isTrue);
    expect(prefs.getBool(PreferKey.pureBlack), isTrue);
    final blackContext = tester.element(find.byType(AppearanceSettingsPage));
    expect(
      Theme.of(blackContext).scaffoldBackgroundColor,
      const Color(0xFF000000),
    );
  });

  testWidgets('舊版保存的風格、純黑與強調色照原值讀回，不被預設主題覆蓋', (tester) async {
    await pumpPage(
      tester,
      initialValues: <String, Object>{
        PreferKey.lightStyle: AppStyle.tea.name,
        PreferKey.darkStyle: AppStyle.kraft.name,
        PreferKey.appAccent: AppAccent.lotus.name,
        PreferKey.pureBlack: true,
        PreferKey.themeMode: 'light',
      },
    );
    expect(themeSettings.lightStyle, AppStyle.tea);
    expect(themeSettings.darkStyle, AppStyle.kraft);
    expect(themeSettings.accent, AppAccent.lotus);
    expect(appSettings.themeMode, ThemeMode.light);
    expect(prefs.getString(PreferKey.lightStyle), AppStyle.tea.name);
    expect(prefs.getString(PreferKey.darkStyle), AppStyle.kraft.name);
    expect(find.text('藕荷'), findsOneWidget);
  });

  testWidgets('更多主題展開後才有六種風格、純黑、對比與深淺，兩排各改各的深淺', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('更多主題'));
    await tester.pumpAndSettle();

    // 預設主題卡也有「紙墨」，所以紙墨多一張；其餘風格淺色、深色各一張。
    expect(
      find.bySemanticsLabel(AppStyle.paper.label),
      findsNWidgets(3),
      reason: '預設主題紙墨加上淺色、深色兩張',
    );
    final tops = <double>[];
    for (final style in AppStyle.values) {
      if (style == AppStyle.paper) continue;
      final cards = find.bySemanticsLabel(style.label);
      expect(cards, findsNWidgets(2), reason: '${style.label}淺色、深色各一張');
      for (final card in cards.evaluate()) {
        tops.add(
          tester.getTopLeft(find.byElementPredicate((e) => e == card)).dy,
        );
      }
    }
    expect(tops.toSet(), hasLength(2), reason: '排成兩排');
    expect(
      tops.where((top) => top == tops.first),
      hasLength(AppStyle.values.length - 1),
    );
    expect(find.text('深色用純黑'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('對比'), 200);
    expect(find.text('對比'), findsOneWidget);

    await tester.ensureVisible(find.bySemanticsLabel(AppStyle.tea.label).first);
    await tester.tap(find.bySemanticsLabel(AppStyle.tea.label).first);
    await tester.pumpAndSettle();
    expect(themeSettings.lightStyle, AppStyle.tea);
    expect(themeSettings.darkStyle, ThemeSettingsProvider.defaultDarkStyle);

    await tester.ensureVisible(
      find.bySemanticsLabel(AppStyle.kraft.label).last,
    );
    await tester.tap(find.bySemanticsLabel(AppStyle.kraft.label).last);
    await tester.pumpAndSettle();
    expect(themeSettings.darkStyle, AppStyle.kraft);
    expect(themeSettings.lightStyle, AppStyle.tea);
    expect(prefs.getString(PreferKey.lightStyle), AppStyle.tea.name);
    expect(prefs.getString(PreferKey.darkStyle), AppStyle.kraft.name);
    final context = tester.element(find.byType(AppearanceSettingsPage));
    expect(
      Theme.of(context).scaffoldBackgroundColor,
      const Color(0xFF000000),
      reason: '純黑開著，深色換成牛皮仍是純黑底',
    );

    await tester.ensureVisible(find.text('深色用純黑'));
    await tester.tap(find.text('深色用純黑'));
    await tester.pumpAndSettle();
    expect(themeSettings.pureBlack, isFalse);
    expect(prefs.getBool(PreferKey.pureBlack), isFalse);
    expect(
      Theme.of(context).scaffoldBackgroundColor,
      AppStyle.kraft.dark.background,
    );
  });

  testWidgets('更多顏色選單列出全部強調色，推薦色可直接點', (tester) async {
    await pumpPage(tester);
    expect(themeSettings.accent, AppAccent.defaultAccent);

    await tester.tap(find.text('更多顏色'));
    await tester.pumpAndSettle();
    for (final accent in AppAccent.values.skip(1)) {
      expect(find.text(accent.label), findsWidgets);
    }

    await tester.ensureVisible(find.text('藕荷').last);
    await tester.tap(find.text('藕荷').last);
    await tester.pumpAndSettle();
    expect(themeSettings.accent, AppAccent.lotus);
    expect(prefs.getString(PreferKey.appAccent), AppAccent.lotus.name);
    expect(find.text('更多顏色'), findsOneWidget);
    expect(find.text('藕荷'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('朱紅'));
    await tester.pumpAndSettle();
    expect(themeSettings.accent, AppAccent.cinnabar);
    expect(prefs.getString(PreferKey.appAccent), AppAccent.cinnabar.name);
    final context = tester.element(find.byType(AppearanceSettingsPage));
    final primary = Theme.of(context).colorScheme.primary;
    expect(
      HSLColor.fromColor(primary).hue,
      closeTo(HSLColor.fromColor(AppAccent.cinnabar.dark!).hue, 2),
      reason: '純黑深色選朱紅，主色是朱紅而不是白色',
    );
  });

  testWidgets('逐項切換對比與分頁列，核對套用結果與儲存的選項', (tester) async {
    final original = TabBarLook.current.value;
    addTearDown(() => TabBarLook.current.value = original);
    await pumpPage(tester);
    TabBarLook.restore(prefs);
    await tester.ensureVisible(find.text('更多主題'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('更多主題'));
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      final hidden = find.text(label, skipOffstage: false);
      await tester.scrollUntilVisible(
        hidden.last,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    for (final contrast in AppContrast.values) {
      await tap(contrast.label);
      expect(themeSettings.contrast, contrast);
      expect(prefs.getString(PreferKey.layerContrast), contrast.name);
    }
    for (final look in TabBarLook.values) {
      await tap('分頁列');
      await tap(look.label);
      expect(themeSettings.tabBarLook, look);
      expect(prefs.getString(PreferKey.tabBarLook), look.name);
    }
  });

  testWidgets('介面語言維持單列，選簡體後能儲存並切回系統', (tester) async {
    await pumpPage(tester);
    expect(find.text('介面語言'), findsOneWidget);
    await tester.ensureVisible(find.text('介面語言'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('介面語言'));
    await tester.pumpAndSettle();
    expect(find.text('简体中文'), findsWidgets);
    await tester.tap(find.text('简体中文').last);
    await tester.pumpAndSettle();
    expect(prefs.getString(PreferKey.language), 'zh_CN');
    await tester.tap(find.text('介面語言'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('跟隨系統').last);
    await tester.pumpAndSettle();
    expect(prefs.getString(PreferKey.language), 'system');
  });

  testWidgets('窄螢幕加大字級時，風格名稱維持單行且可左右拖動', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpPage(tester, size: const Size(320, 640));
    await tester.tap(find.text('更多主題'));
    await tester.pumpAndSettle();
    expect(AppStyle.kraft.label, '牛皮');
    await tester.scrollUntilVisible(find.text(AppStyle.kraft.label), 200);
    await tester.pumpAndSettle();
    for (final style in AppStyle.values) {
      for (final element in find.text(style.label).evaluate()) {
        final label = element.renderObject! as RenderParagraph;
        expect(label.text.toPlainText(), style.label);
        expect(label.didExceedMaxLines, isFalse, reason: style.label);
      }
    }

    final horizontalView = find.ancestor(
      of: find.text(AppStyle.kraft.label).last,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is SingleChildScrollView &&
            widget.scrollDirection == Axis.horizontal,
      ),
    );
    expect(horizontalView, findsOneWidget);
    final scrollable = find.descendant(
      of: horizontalView,
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(scrollable).position;
    expect(position.maxScrollExtent, greaterThan(0));

    await tester.drag(horizontalView, const Offset(-40, 0));
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(0));
    expect(themeSettings.darkStyle, ThemeSettingsProvider.defaultDarkStyle);
  });

  testWidgets('一頁放得下到玻璃效果', (tester) async {
    await pumpPage(tester);
    final glass = tester.getBottomLeft(find.text('玻璃'));
    expect(glass.dy, lessThan(852), reason: '不用往下捲就看得到玻璃效果');
  });

  testWidgets('骨架照固定的樣子與換場', (tester) async {
    await pumpPage(tester);
    final context = tester.element(find.byType(AppearanceSettingsPage));
    expect(SkeletonLook.of(context).strength, SkeletonStrength.standard);
    expect(SkeletonLook.of(context).breath, SkeletonBreath.gentleSweep);
    expect(SkeletonReveal.of(context), const SkeletonReveal());
    expect(SkeletonReveal.of(context).sweeps, isTrue);
    expect(
      SkeletonReveal.of(context).duration,
      const Duration(milliseconds: 600),
    );
  });
}
