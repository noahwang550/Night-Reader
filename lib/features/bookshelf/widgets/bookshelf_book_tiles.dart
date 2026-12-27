import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:night_reader/shared/widgets/glass/tab_bar_look.dart';
import 'package:night_reader/shared/widgets/lists/press_ink.dart';
import 'package:night_reader/shared/widgets/lists/selection_circle.dart';
import 'package:night_reader/shared/widgets/text/ui_text.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_classification.dart';
import 'package:night_reader/core/taxonomy/book_taxonomy.dart';
import 'package:night_reader/core/taxonomy/book_status_inference.dart';
import 'package:night_reader/core/taxonomy/taxonomy_display.dart';
import 'package:night_reader/core/utils/word_count.dart';
import 'package:night_reader/core/download/book_update_service.dart';
import 'package:night_reader/core/chinese/chinese_display.dart';
import 'package:night_reader/shared/widgets/book/book_cover_widget.dart';
import 'package:night_reader/shared/widgets/book/default_book_cover.dart';
import 'package:night_reader/features/bookshelf/bookshelf_read_progress.dart';
import 'package:night_reader/shared/navigation/transition_origin.dart';
import 'package:night_reader/shared/theme/app_chrome.dart';
import 'package:night_reader/shared/theme/app_style.dart';
import 'package:night_reader/shared/theme/app_text_styles.dart';
import 'package:night_reader/shared/theme/app_tokens.dart';
import 'package:night_reader/shared/theme/context_ext.dart';
import 'package:night_reader/shared/widgets/skeleton/cover_reveal.dart';
import 'package:night_reader/shared/widgets/skeleton/skeleton.dart';
import 'package:night_reader/shared/widgets/glass/glass.dart';
import 'package:night_reader/shared/widgets/glass/glass_menu.dart';
import 'package:night_reader/shared/widgets/text/drag_overflow_text.dart';
import 'package:night_reader/core/chinese/ui_language.dart';
import 'package:night_reader/shared/widgets/loading_spinner.dart';

/// 書卡上選取（勾號、圓圈、讓位、卡片底色）與角標的動畫時長：系統關閉動畫
/// 時一律為 0，這組同步的動畫一起直接到位。
Duration _motion(BuildContext context, Duration duration) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;

/// 系統關閉動畫的設定一改，整張書卡重新建立：正在播的選取與角標動畫直接
/// 停在終點，不播完剩下那段。
Widget _landOnMotionChange(BuildContext context, Widget child) => KeyedSubtree(
  key: ValueKey(('motion', MediaQuery.disableAnimationsOf(context))),
  child: child,
);

/// 書卡上顯示的書名：書名裡的換行當空白，照欄寬換行，放不下時收在「…」。
/// 匯入的書名可能帶換行，照原樣排時換行後的字被丟掉卻沒有「…」。骨架照同一份
/// 書名畫。
String bookshelfTitleText(BuildContext context, String name) =>
    context.zh(name).replaceAll(RegExp(r'\s*[\r\n]+\s*'), ' ');

String _cleanIntro(String? intro) {
  if (intro == null) return '';
  final cleaned = intro.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (cleaned.isEmpty) return '';
  return cleaned.length > 160 ? cleaned.substring(0, 160) : cleaned;
}

/// 編輯模式的圓形勾選記號（Telegram 編輯清單左側的圓圈）。
///
/// 選取時填色與勾號一起淡入（同書源管理的勾選圈）：畫在獨立繪製層裡的
/// 填色只換圖層透明度，一幀同時有好幾張書卡在動時每一幀不重建、不重畫圓
/// （ADR 0037 策略二）。
class BookshelfCheckMark extends StatelessWidget {
  const BookshelfCheckMark({
    super.key,
    required this.selected,
    this.onCover = false,
  });

  static const double size = 22;

  final bool selected;

  /// 疊在封面上時，未選取的圓圈用紙白描邊加淡墨底，在任何封面上都看得見。
  final bool onCover;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chrome = AppChrome.of(context);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 未選取的圓圈一直在，選取的填色與勾號疊在上面淡入。
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: onCover
                  ? AppPalette.ink700.withValues(alpha: 0.22)
                  : Colors.transparent,
              border: Border.all(
                color: onCover
                    ? AppPalette.paper50
                    : chrome.sectionText.withValues(alpha: 0.55),
                width: 1.5,
              ),
            ),
          ),
          SelectionFill(
            selected: selected,
            child: Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.primary,
                    border: Border.all(
                      color: onCover ? AppPalette.paper50 : scheme.primary,
                      width: 1.5,
                    ),
                  ),
                ),
                Icon(Icons.check_rounded, size: 16, color: scheme.onPrimary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 書架檢查後封面右上角的結果：有新章節是淺綠小膠囊「+N」，檢查失敗是
/// 淺紅小圓「!」。結果清掉時淡出。
///
/// 兩色取現有色票裡的淺綠 [AppPalette.mossDark] 與淺紅
/// [AppPalette.rustDark]，淺色與深色模式共用，配墨色字（8.6:1、7.3:1）。
/// 封面可能很淺，所以加一圈淡墨髮絲線分出邊緣。
class BookshelfUpdateBadge extends StatelessWidget {
  const BookshelfUpdateBadge({super.key, required this.result});

  static const double height = 16;
  static const Color newChaptersColor = AppPalette.mossDark;
  static const Color failedColor = AppPalette.rustDark;
  static const Color _textColor = AppPalette.ink700;

  final BookUpdateCheckResult? result;

  static final Border _edge = Border.all(
    color: AppPalette.ink700.withValues(alpha: 0.25),
    width: 0.5,
  );

  @override
  Widget build(BuildContext context) {
    final result = this.result;
    // 角標出現與清掉時整塊淡入淡出；換成另一個結果（「+12」→「+3」、
    // 「+3」→「!」）時同一塊膠囊留著，寬度與底色跟著淡換連續變化。
    return AnimatedSwitcher(
      duration: _motion(context, AppMotion.fade),
      switchInCurve: AppMotion.fadeCurve,
      switchOutCurve: AppMotion.fadeCurve,
      child: result == null
          ? const SizedBox.shrink(key: ValueKey('no-badge'))
          : _BadgePill(key: const ValueKey('badge'), result: result),
    );
  }
}

/// 角標膠囊：失敗的「!」是同高的正圓，也就是最窄的膠囊，所以兩種結果
/// 共用一塊，換結果時寬度、底色與字都在 [AppMotion.fade] 內連續換過去，
/// 淡換結束時不會再縮一下、整塊往右跳。
class _BadgePill extends StatelessWidget {
  const _BadgePill({super.key, required this.result});

  final BookUpdateCheckResult result;

  @override
  Widget build(BuildContext context) {
    final failed = result.failed;
    final count = result.newChapterCount;
    final style = AppTextStyles.micro.copyWith(
      height: 1,
      fontWeight: failed ? FontWeight.w700 : FontWeight.w600,
      color: BookshelfUpdateBadge._textColor,
    );
    final label = UiText(
      failed ? '!' : '+$count',
      key: ValueKey(failed ? 'failed' : 'new-$count'),
      style: style,
    );
    // 系統關閉動畫時字、大小與底色一起直接換好。AnimatedSize 時長為 0 時
    // 會在排版中途重設自己，不能只把時長設成 0，直接拿掉。
    final animate = !MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: context.ui(failed ? '檢查更新失敗' : '有 $count 個新章節'),
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: animate ? AppMotion.fade : Duration.zero,
          curve: AppMotion.fadeCurve,
          height: BookshelfUpdateBadge.height,
          constraints: const BoxConstraints(
            minWidth: BookshelfUpdateBadge.height,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: failed
                ? BookshelfUpdateBadge.failedColor
                : BookshelfUpdateBadge.newChaptersColor,
            borderRadius: AppRadius.pillShape,
            border: BookshelfUpdateBadge._edge,
          ),
          child: !animate
              ? label
              : AnimatedSize(
                  duration: AppMotion.fade,
                  curve: AppMotion.fadeCurve,
                  child: AnimatedSwitcher(
                    duration: AppMotion.fade,
                    switchInCurve: AppMotion.fadeCurve,
                    switchOutCurve: AppMotion.fadeCurve,
                    // 大小只照新的字量：舊字縮成 0×0 的錨點、從中央溢出畫，
                    // 外面的 AnimatedSize 一開始淡換就往新寬度走。預設的排法取
                    // 新舊之中較大者，舊字淡完那一刻才縮，角標會跳一下。
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        for (final child in previous)
                          SizedBox.shrink(
                            child: OverflowBox(
                              maxWidth: double.infinity,
                              maxHeight: double.infinity,
                              child: child,
                            ),
                          ),
                        ?current,
                      ],
                    ),
                    child: label,
                  ),
                ),
        ),
      ),
    );
  }
}

/// 書名下方的細進度線：只畫已讀比例，不顯示數字。
class BookshelfProgressLine extends StatelessWidget {
  const BookshelfProgressLine({super.key, required this.book});

  static const double height = 2;

  final Book book;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chrome = AppChrome.of(context);
    return Container(
      height: height,
      decoration: BoxDecoration(
        color:
            StylePalette.of(context).progressTrack ??
            chrome.separator.withValues(alpha: 0.5),
        borderRadius: AppRadius.pillShape,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: bookshelfReadProgress(book),
          child: Container(
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: AppRadius.pillShape,
            ),
          ),
        ),
      ),
    );
  }
}

/// 連載狀態角標：列表與網格共用；未知也明確顯示「狀態未知」，不猜。
class BookshelfStatusBadge extends StatelessWidget {
  const BookshelfStatusBadge({super.key, required this.status});

  static double heightFor(TextScaler textScaler) =>
      math.max(18, textScaler.scale(10) + 2);
  static const Color _textColor = AppPalette.ink700;

  final ShelfStatus status;

  @override
  Widget build(BuildContext context) {
    final background = switch (status) {
      ShelfStatus.ongoing => AppPalette.azuriteDark,
      ShelfStatus.completed => AppPalette.mossDark,
      ShelfStatus.hiatus => AppPalette.teaDark,
      ShelfStatus.unknown => AppPalette.paper400,
    };
    return ExcludeSemantics(
      child: Container(
        height: heightFor(MediaQuery.textScalerOf(context)),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: AppRadius.pillShape,
          border: Border.all(
            color: _textColor.withValues(alpha: 0.25),
            width: 0.5,
          ),
        ),
        child: UiText(
          status.label,
          style: AppTextStyles.micro.copyWith(
            height: 1,
            fontWeight: FontWeight.w600,
            color: _textColor,
          ),
        ),
      ),
    );
  }
}

/// 列表視圖的書：一本一張小紙卡，只放封面、書名、作者與細進度線。
/// 編輯模式時封面往右讓出位置、勾選圓圈在讓出的位置淡入（各做一件事，
/// ADR 0022），選取的卡片帶淡主色底。
class BookshelfListCard extends StatelessWidget {
  const BookshelfListCard({
    super.key,
    required this.book,
    this.selecting = false,
    this.selected = false,
    this.onTap,
    this.onLongPress,
    this.updateBadge,
    this.radius,
    this.classification,
    this.taxonomy,
  });

  /// 書卡的圓角；null 是一般的分組卡片圓角。「列表併成一面」時照
  /// [mergedRadius] 給（ADR 0079）。
  final BorderRadius? radius;

  /// 這本書的分類（分類表 id）；null 時只顯示狀態、字數與簡介。
  final BookClassification? classification;

  /// 共用分類表，用來把 categoryId / tag id 換成顯示名稱。
  final BookTaxonomy? taxonomy;

  /// 列表併成一面時第 [index] 本（共 [count] 本）的圓角：只有第一本的上緣、
  /// 最後一本的下緣是圓角，中間的書接成一片。
  static BorderRadius mergedRadius({required int index, required int count}) {
    const round = Radius.circular(AppGrouped.radius);
    final top = index == 0 ? round : Radius.zero;
    final bottom = index == count - 1 ? round : Radius.zero;
    return BorderRadius.only(
      topLeft: top,
      topRight: top,
      bottomLeft: bottom,
      bottomRight: bottom,
    );
  }

  static const double coverWidth = 52;
  static const double coverHeight = 72;

  /// 書名與作者的字型；載入骨架照它們量出每一行的寬度。
  static final TextStyle titleStyle = AppTextStyles.uiMd.copyWith(
    height: 1.3,
    fontWeight: FontWeight.w600,
  );
  static final TextStyle authorStyle = AppTextStyles.bodySm.copyWith(
    height: 1.3,
  );
  static final TextStyle metaStyle = AppTextStyles.bodyXs.copyWith(
    height: 1.25,
  );
  static final TextStyle introStyle = AppTextStyles.bodyXs.copyWith(
    fontSize: 12,
    height: 1.35,
  );

  /// 列表卡固定幾何：標題、作者、狀態/字數/分類列、兩行簡介與進度線。
  /// 書卡與骨架共用，字級放大時高度跟著長，不會被裁掉。
  static const double metaHeight = 20;

  static double metaHeightFor(TextScaler textScaler) => math.max(
    metaHeight,
    textScaler.scale(metaStyle.fontSize ?? 11) * (metaStyle.height ?? 1.25) + 1,
  );
  static const double metaGap = AppSpacing.xs;
  static const double introGap = AppSpacing.sm;
  static const double _introFontSize = 12;
  static const double _introLineHeight = 1.35;

  static double titleHeightFor(TextScaler textScaler) =>
      textScaler.scale(15) * 1.3;

  static double authorHeightFor(TextScaler textScaler) =>
      textScaler.scale(13) * 1.3;

  static double introHeightFor(TextScaler textScaler) =>
      textScaler.scale(_introFontSize) * _introLineHeight * 2;

  static double contentHeightFor(TextScaler textScaler) =>
      titleHeightFor(textScaler) +
      2 +
      authorHeightFor(textScaler) +
      metaGap +
      metaHeightFor(textScaler) +
      metaGap +
      introHeightFor(textScaler) +
      introGap +
      BookshelfProgressLine.height;

  static double cardHeightFor(TextScaler textScaler) =>
      contentHeightFor(textScaler) + AppSpacing.md * 2;

  /// 編輯模式時勾選圓圈佔用的寬度（含與封面的間距）。
  static const double _checkSlot = BookshelfCheckMark.size + AppSpacing.md;

  final Book book;
  final bool selecting;
  final bool selected;
  final VoidCallback? onTap;

  /// 長按時回傳卡片在螢幕上的範圍，供情境預覽選單浮起。
  final ValueChanged<Rect>? onLongPress;

  /// 書架檢查後暫時顯示在封面右上角的結果。
  final BookUpdateCheckResult? updateBadge;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chrome = AppChrome.of(context);
    final slot = selecting ? _checkSlot : 0.0;
    final name = bookshelfTitleText(context, book.name);
    final author = context.zh(book.author).trim();
    final resolvedTaxonomy = taxonomy ?? BookTaxonomy.empty();
    final status = BookStatusInference.statusOf(
      book,
      tags: classification?.tags ?? const [],
      taxonomy: resolvedTaxonomy,
    );
    final wordCountText =
        WordCount.format(book.effectiveWordCount) ?? context.ui('字數未知');
    final introRaw = _cleanIntro(book.getShownIntro());
    final introText = introRaw.isEmpty
        ? context.ui('簡介暫無')
        : context.zh(introRaw);
    final labels = shelfClassificationLabels(
      context,
      resolvedTaxonomy,
      classification,
    );
    final categoryLabel = labels.categoryLabel;
    final tagsText = [
      if (categoryLabel != null && categoryLabel.isNotEmpty) categoryLabel,
      ...labels.tags.take(2),
    ].join(' · ');

    // 封面另外排一塊：一幀建一塊時（[CoverReveal.paced]）書卡的字和封面
    // 分在不同幀建。
    Widget cover = CoverRevealSlot(
      placeholderBuilder: (context) => SizedBox(
        key: const ValueKey('bookshelf-list-cover-placeholder'),
        width: coverWidth,
        height: coverHeight,
        child: ColoredBox(color: Skeleton.colorOf(context)),
      ),
      child: ValueListenableBuilder<bool>(
        valueListenable: UnifiedCovers.enabled,
        builder: (context, _, _) => BookCoverWidget(
          bookName: name,
          bookUrl: book.bookUrl,
          kind: book.bookKind,
          author: book.author,
          coverUrl: UnifiedCovers.coverOf(book),
          fallbackCoverUrl: UnifiedCovers.fallbackCoverOf(book),
          origin: book.origin,
          width: coverWidth,
          height: coverHeight,
          borderRadius: AppRadius.cardXs,
        ),
      ),
    );
    cover = Stack(
      clipBehavior: Clip.none,
      children: [
        cover,
        Positioned(
          top: -AppSpacing.xs,
          right: -AppSpacing.xs,
          child: BookshelfUpdateBadge(result: updateBadge),
        ),
      ],
    );

    final content = Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 圓圈的濃淡由此刻讓出的寬度決定：寬度不到圓圈本身（22）時完全
          // 透明，讓滿（34）時不透明，不會被邊緣削一半像在滑動。進場途中
          // 退出也從當下的寬度接著收，不另跑一條淡入淡出。
          AnimatedContainer(
            duration: _motion(context, AppMotion.menu),
            curve: AppMotion.menuCurve,
            width: slot,
            height: BookshelfCheckMark.size,
            child: ClipRect(
              child: LayoutBuilder(
                builder: (context, constraints) => OverflowBox(
                  alignment: Alignment.centerLeft,
                  minWidth: _checkSlot,
                  maxWidth: _checkSlot,
                  child: Opacity(
                    opacity:
                        ((constraints.maxWidth - BookshelfCheckMark.size) /
                                (_checkSlot - BookshelfCheckMark.size))
                            .clamp(0.0, 1.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: BookshelfCheckMark(selected: selected),
                    ),
                  ),
                ),
              ),
            ),
          ),
          cover,
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            // 書名、作者與進度線另外排一塊：一幀建一塊時（[CoverReveal.paced]）
            // 和書卡外框、封面分在不同幀建。卡片高度由封面撐，
            // 還沒建時佔位和封面同高，不會留一個透明空洞。
            child: CoverRevealSlot(
              placeholderBuilder: (context) => SizedBox(
                width: double.infinity,
                height: contentHeightFor(MediaQuery.textScalerOf(context)),
                child: ColoredBox(color: Skeleton.colorOf(context)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 書架的書名放不下時收在「…」，不像其他過長文字可以拖
                  //
                  SizedBox(
                    height: titleHeightFor(MediaQuery.textScalerOf(context)),
                    child: UiText(
                      name,
                      translate: false,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle.copyWith(color: scheme.onSurface),
                    ),
                  ),
                  // 沒有作者也留著這一行的高度：每張卡的文字位置一樣，
                  // 載入骨架（不知道哪本沒有作者）才對得上。
                  const SizedBox(height: 2),
                  SizedBox(
                    height: authorHeightFor(MediaQuery.textScalerOf(context)),
                    child: DragOverflowText(
                      child: UiText(
                        author,
                        translate: false,
                        maxLines: 1,
                        style: authorStyle.copyWith(color: chrome.sectionText),
                      ),
                    ),
                  ),
                  const SizedBox(height: metaGap),
                  SizedBox(
                    height: metaHeightFor(MediaQuery.textScalerOf(context)),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final metaText = [
                          wordCountText,
                          if (tagsText.isNotEmpty) tagsText,
                        ].join(' · ');
                        // 窄卡片（例如測試或極窄視窗）放不下角標時改成一行的
                        // 文字，狀態與字數都還在，不會擠出 overflow。
                        if (constraints.maxWidth < 112) {
                          return UiText(
                            [status.label, metaText].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: metaStyle.copyWith(
                              color: chrome.sectionText,
                            ),
                          );
                        }
                        return Row(
                          children: [
                            BookshelfStatusBadge(status: status),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: UiText(
                                metaText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: metaStyle.copyWith(
                                  color: chrome.sectionText,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: metaGap),
                  SizedBox(
                    height: introHeightFor(MediaQuery.textScalerOf(context)),
                    child: UiText(
                      introText,
                      translate: false,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: introStyle.copyWith(color: chrome.sectionText),
                    ),
                  ),
                  const SizedBox(height: introGap),
                  BookshelfProgressLine(book: book),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    final surface = chrome.groupedSurface;
    final card = Semantics(
      selected: selecting ? selected : null,
      child: TransitionSource(
        radius: AppGrouped.radius,
        // 選取的淡主色底與勾選圓圈的填色同時、同速漸變。淡的是底色那一層的
        // 透明度，卡片內容與按壓高亮留在另一層：一幀只換圖層透明度，
        // 不重建、不重畫整張卡（ADR 0037 策略二）。換深淺或風格時底色直接
        // 換成新配色，不另外慢慢過渡。
        child: ClipRRect(
          borderRadius: radius ?? AppGrouped.cardRadius,
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              Positioned.fill(child: ColoredBox(color: surface)),
              Positioned.fill(
                child: _SelectTint(
                  key: const ValueKey('bookshelf-select-tint'),
                  shown: selecting && selected,
                  duration: _motion(context, AppMotion.menu),
                  curve: AppMotion.menuCurve,
                  color: scheme.primary.withValues(alpha: 0.06),
                ),
              ),
              Material(
                type: MaterialType.transparency,
                child: PressInk(
                  onTap: onTap,
                  onLongPress: onLongPress == null
                      ? null
                      : () => onLongPress!(globalRectOf(context)),
                  child: content,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return _landOnMotionChange(context, card);
  }
}

/// 列表書卡選取的淡主色底：只換這一層的透明度，卡片內容不跟著重畫
/// （ADR 0037 策略二）。
class _SelectTint extends StatefulWidget {
  const _SelectTint({
    super.key,
    required this.shown,
    required this.duration,
    required this.curve,
    required this.color,
  });

  final bool shown;
  final Duration duration;
  final Curve curve;
  final Color color;

  @override
  State<_SelectTint> createState() => _SelectTintState();
}

class _SelectTintState extends State<_SelectTint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: widget.shown ? 1 : 0,
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _controller,
    curve: widget.curve,
  );

  @override
  void didUpdateWidget(_SelectTint oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shown == oldWidget.shown) return;
    if (widget.duration == Duration.zero ||
        MediaQuery.disableAnimationsOf(context)) {
      _controller.value = widget.shown ? 1 : 0;
    } else if (widget.shown) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: FadeTransition(
        opacity: _opacity,
        child: RepaintBoundary(child: ColoredBox(color: widget.color)),
      ),
    );
  }
}

/// 選取時封面縮小：動畫只更新這一層的繪製變換，每一幀不重建元件
/// （ADR 0037 策略二）。
class _CoverScale extends StatefulWidget {
  const _CoverScale({
    required this.scale,
    required this.duration,
    required this.curve,
    required this.child,
  });

  final double scale;
  final Duration duration;
  final Curve curve;
  final Widget child;

  @override
  State<_CoverScale> createState() => _CoverScaleState();
}

class _CoverScaleState extends State<_CoverScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late Animation<double> _scale = AlwaysStoppedAnimation(widget.scale);

  @override
  void didUpdateWidget(_CoverScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.scale == oldWidget.scale) return;
    _controller.duration = widget.duration;
    if (MediaQuery.disableAnimationsOf(context) ||
        widget.duration == Duration.zero) {
      _controller.stop();
      _scale = AlwaysStoppedAnimation(widget.scale);
      return;
    }
    _scale = Tween<double>(
      begin: _scale.value,
      end: widget.scale,
    ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _CoverScaleBox(animation: _scale, child: widget.child);
}

/// [_CoverScale] 的繪製層：只換畫上去的縮放，不重畫封面。
class _CoverScaleBox extends SingleChildRenderObjectWidget {
  const _CoverScaleBox({required this.animation, super.child});

  final Animation<double> animation;

  @override
  _RenderCoverScale createRenderObject(BuildContext context) =>
      _RenderCoverScale(animation);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderCoverScale renderObject,
  ) {
    renderObject.animation = animation;
  }
}

class _RenderCoverScale extends RenderProxyBox {
  _RenderCoverScale(this._animation) {
    _animation.addListener(_tick);
  }

  Animation<double> _animation;

  /// 同一個回呼物件加、移除，動畫換掉時監聽才真的拆得掉。
  late final VoidCallback _tick = markNeedsPaint;

  set animation(Animation<double> value) {
    if (identical(value, _animation)) return;
    _animation.removeListener(_tick);
    _animation = value;
    _animation.addListener(_tick);
    markNeedsPaint();
  }

  @override
  void dispose() {
    _animation.removeListener(_tick);
    super.dispose();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final scale = _animation.value;
    if (scale == 1) {
      super.paint(context, offset);
      return;
    }
    final center = size.center(Offset.zero);
    context.pushTransform(
      needsCompositing,
      offset,
      Matrix4.identity()
        ..translateByDouble(center.dx, center.dy, 0, 1)
        ..scaleByDouble(scale, scale, 1, 1)
        ..translateByDouble(-center.dx, -center.dy, 0, 1),
      super.paint,
    );
  }
}

/// 網格視圖的書籍：封面、兩行書名與細進度線；編輯模式時封面右上角
/// 顯示勾選圓圈，選取的封面微縮。
class BookshelfGridTile extends StatelessWidget {
  const BookshelfGridTile({
    super.key,
    required this.book,
    this.selecting = false,
    this.selected = false,
    this.onTap,
    this.onLongPress,
    this.updateBadge,
    this.classification,
    this.taxonomy,
  });

  /// 這本書的分類（分類表 id）；網格只顯示狀態角標與字數，簡介留給列表/詳情。
  final BookClassification? classification;

  /// 共用分類表；目前網格只顯示字數，保留給一致介面與未來標籤角標。
  final BookTaxonomy? taxonomy;

  static const double coverAspectRatio = 0.72;

  /// 一格至少這麼寬：畫面放得下幾格就排幾欄，手機上至少 3 欄。
  static const double minWidth = 130;
  static const int minColumns = 3;

  /// 欄與欄之間的距離。
  static const double columnGap = AppSpacing.lg;

  /// 內容寬 [width]（已扣掉左右外距）排幾欄：手機 3 欄，平板收在 640 寬
  /// 的內容欄裡，直拿橫拿都是 4 欄。書架與它的骨架共用。
  static int columnsFor(double width) => math.max(
    minColumns,
    ((width + columnGap) / (minWidth + columnGap)).floor(),
  );

  /// 內容寬 [width] 排 [columns] 欄時一格的寬度。
  static double cellWidthFor(double width, int columns) =>
      (width - columnGap * (columns - 1)) / columns;

  /// 書名字級與行高，[heightFor] 依此推算兩行書名佔的高度。
  static const double _titleFontSize = 11;
  static const double _titleLineHeight = 1.25;
  static const double _wordCountFontSize = 10;
  static const double _wordCountLineHeight = 1.1;
  static final TextStyle titleStyle = AppTextStyles.labelXs.copyWith(
    fontSize: _titleFontSize,
    fontWeight: FontWeight.w600,
    height: _titleLineHeight,
  );
  static final TextStyle wordCountStyle = AppTextStyles.micro.copyWith(
    fontSize: _wordCountFontSize,
    height: _wordCountLineHeight,
  );

  /// 一格的實際高度：封面、兩行書名（跟著系統字級放大）、字數與進度線，
  /// 網格據此決定列高，字級放大時才不會溢出。
  static double heightFor(double width, TextScaler textScaler) {
    return width / coverAspectRatio +
        AppSpacing.xs +
        2 +
        titleHeightFor(textScaler) +
        wordCountHeightFor(textScaler) +
        BookshelfProgressLine.height +
        1; // 字形度量取整的餘裕。
  }

  /// 書名區固定兩行高：一行的書名下方留白，同一列的進度線才對齊。
  static double titleHeightFor(TextScaler textScaler) =>
      textScaler.scale(_titleFontSize) * _titleLineHeight * 2;

  static double wordCountHeightFor(TextScaler textScaler) =>
      textScaler.scale(_wordCountFontSize) * _wordCountLineHeight;

  final Book book;
  final bool selecting;
  final bool selected;
  final VoidCallback? onTap;

  /// 長按時回傳封面在螢幕上的範圍。
  final ValueChanged<Rect>? onLongPress;

  /// 書架檢查後暫時顯示在封面右上角的結果；編輯模式時讓位給勾選圓圈。
  final BookUpdateCheckResult? updateBadge;

  /// 整格（封面在上、書名在下）裡封面的範圍。
  static Rect _coverOf(Rect tile) => Rect.fromLTWH(
    tile.left,
    tile.top,
    tile.width,
    tile.width / coverAspectRatio,
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chrome = AppChrome.of(context);
    final name = bookshelfTitleText(context, book.name);
    final resolvedTaxonomy = taxonomy ?? BookTaxonomy.empty();
    final status = BookStatusInference.statusOf(
      book,
      tags: classification?.tags ?? const [],
      taxonomy: resolvedTaxonomy,
    );
    final wordCountText =
        WordCount.format(book.effectiveWordCount) ?? context.ui('字數未知');

    final tile = Semantics(
      selected: selecting ? selected : null,
      child: PressScale(
        scale: 0.96,
        onTap: onTap,
        onLongPress: onLongPress == null
            ? null
            : () => onLongPress!(_coverOf(globalRectOf(context))),
        // 點封面或書名都從封面長出來。
        child: TransitionSource(
          radius: AppRadius.xs,
          area: _coverOf,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: coverAspectRatio,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _CoverScale(
                      scale: selected ? 0.92 : 1,
                      duration: _motion(context, AppMotion.spring),
                      curve: AppMotion.springCurve,
                      // 縮放只改這一層的位置，封面自己一塊：選取每一格縮小時
                      // 不重畫封面（ADR 0037 策略二）。
                      child: RepaintBoundary(
                        // 封面另外排一塊：一幀建一塊時（[CoverReveal.paced]）
                        // 書卡的字和封面分在不同幀建。
                        child: CoverRevealSlot(
                          placeholderBuilder: (context) => SizedBox.expand(
                            key: const ValueKey(
                              'bookshelf-grid-cover-placeholder',
                            ),
                            child: ColoredBox(color: Skeleton.colorOf(context)),
                          ),
                          child: ValueListenableBuilder<bool>(
                            valueListenable: UnifiedCovers.enabled,
                            builder: (context, _, _) => BookCoverWidget(
                              bookName: name,
                              bookUrl: book.bookUrl,
                              kind: book.bookKind,
                              author: book.author,
                              coverUrl: UnifiedCovers.coverOf(book),
                              fallbackCoverUrl: UnifiedCovers.fallbackCoverOf(
                                book,
                              ),
                              origin: book.origin,
                              width: double.infinity,
                              height: double.infinity,
                              borderRadius: AppRadius.cardXs,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // 角標與勾選圈另外排一塊：開 App 時兩個都看不到（還沒
                    // 檢查更新、不在選取中），一幀建一塊時
                    // （[CoverReveal.paced]）和書卡外框分在不同幀建。
                    CoverRevealSlot(
                      placeholder: const SizedBox.expand(),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Positioned(
                            top: AppSpacing.xs,
                            right: AppSpacing.xs,
                            child: BookshelfUpdateBadge(
                              result: selecting ? null : updateBadge,
                            ),
                          ),
                          Positioned(
                            left: AppSpacing.xs,
                            bottom: AppSpacing.xs,
                            child: BookshelfStatusBadge(status: status),
                          ),
                          Positioned(
                            top: AppSpacing.sm,
                            right: AppSpacing.sm,
                            child: AnimatedOpacity(
                              duration: _motion(context, AppMotion.menu),
                              opacity: selecting ? 1 : 0,
                              child: BookshelfCheckMark(
                                selected: selected,
                                onCover: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              // 書名與進度線另外排一塊：一幀建一塊時（[CoverReveal.paced]）
              // 和書卡外框、封面分在不同幀建。還沒建時照樣佔住
              // 同樣的高度。
              CoverRevealSlot(
                placeholderBuilder: (context) => SizedBox(
                  height:
                      titleHeightFor(MediaQuery.textScalerOf(context)) +
                      wordCountHeightFor(MediaQuery.textScalerOf(context)) +
                      2 +
                      BookshelfProgressLine.height,
                  child: ColoredBox(color: Skeleton.colorOf(context)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: titleHeightFor(MediaQuery.textScalerOf(context)),
                      // 放不下時收在「…」。
                      child: UiText(
                        name,
                        translate: false,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: titleStyle.copyWith(color: scheme.onSurface),
                      ),
                    ),
                    SizedBox(
                      height: wordCountHeightFor(
                        MediaQuery.textScalerOf(context),
                      ),
                      child: UiText(
                        wordCountText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: wordCountStyle.copyWith(
                          color: chrome.sectionText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    BookshelfProgressLine(book: book),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return _landOnMotionChange(context, tile);
  }
}

/// 編輯模式的一個工具列動作。
class BookshelfToolbarAction {
  const BookshelfToolbarAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.destructive = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool destructive;
}

/// 編輯模式的玻璃膠囊工具列，與浮動分頁列同高、佔用分頁列的位置；
/// 批次作業進行中時改顯示進度文字。
class BookshelfEditToolbar extends StatelessWidget {
  const BookshelfEditToolbar({
    super.key,
    required this.actions,
    this.progressLabel,
    this.showEnd = false,
    this.onEnd,
  });

  static double get height => TabBarLook.current.value.barHeight;

  final List<BookshelfToolbarAction> actions;

  /// 不為 null 時表示批次作業進行中。
  final String? progressLabel;

  /// 進度右邊有沒有「結束」；[onEnd] 是 null 時（正在結束）灰掉。
  final bool showEnd;
  final VoidCallback? onEnd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final danger = Theme.of(context).brightness == Brightness.dark
        ? AppPalette.rustDark
        : AppPalette.rust;
    final busy = progressLabel != null;

    final buttons = Row(
      key: const ValueKey('buttons'),
      // 每一格和工具列一樣高，圖示與字以外的地方也點得到。
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final action in actions)
          Expanded(
            child: Semantics(
              button: true,
              enabled: action.onPressed != null,
              child: PressScale(
                onTap: action.onPressed,
                // 系統字級很大時圖示加字會整個縮進這一格裡（同分頁列），
                // 不會只縮高度而讓字被裁掉。
                child: LayoutBuilder(
                  builder: (context, _) => FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          action.icon,
                          size: 22,
                          color: context.actionColor(
                            action.destructive ? danger : scheme.onSurface,
                            enabled: action.onPressed != null,
                          ),
                        ),
                        const SizedBox(height: 2),
                        DragOverflowText(
                          child: UiText(
                            action.label,
                            maxLines: 1,
                            style: AppTextStyles.uiXs.copyWith(
                              color: context.actionColor(
                                action.destructive ? danger : scheme.onSurface,
                                enabled: action.onPressed != null,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    final progressText = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        LoadingSpinner(size: 16, strokeWidth: 2, color: scheme.primary),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: DragOverflowText(
            child: UiText(
              progressLabel ?? '',
              maxLines: 1,
              style: AppTextStyles.uiSm.copyWith(color: scheme.onSurface),
            ),
          ),
        ),
      ],
    );
    // 「結束」的樣子同書源校驗狀態列。
    final progress = Row(
      key: const ValueKey('progress'),
      children: [
        Expanded(child: progressText),
        if (showEnd) ...[
          Container(
            width: 0.5,
            height: 16,
            color: AppChrome.of(context).sectionText,
          ),
          Semantics(
            button: true,
            enabled: onEnd != null,
            child: PressScale(
              onTap: onEnd,
              child: Container(
                height: double.infinity,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: UiText(
                  '結束',
                  maxLines: 1,
                  style: AppTextStyles.uiSm.copyWith(
                    color: context.actionColor(danger, enabled: onEnd != null),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );

    return FloatingGlassToolbar(
      height: height,
      child: AnimatedSwitcher(
        duration: _motion(context, AppMotion.fade),
        switchInCurve: AppMotion.fadeCurve,
        switchOutCurve: AppMotion.fadeCurve,
        child: busy ? progress : buttons,
      ),
    );
  }
}
