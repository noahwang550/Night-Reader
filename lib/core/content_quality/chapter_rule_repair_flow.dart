import 'package:dio/dio.dart';
import 'package:night_reader/core/ai_repair/ai_chat_client.dart';
import 'package:night_reader/core/ai_repair/ai_repair_settings.dart';
import 'package:night_reader/core/content_quality/chapter_integrity_service.dart';
import 'package:night_reader/core/content_quality/source_rule_repair_service.dart';
import 'package:night_reader/core/database/dao/book_source_dao.dart';
import 'package:night_reader/core/database/dao/replace_rule_dao.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_chapter.dart';

/// 給某章產生「書源規則修復」提案：確保有原始 HTML、帶上目前正文與品質
/// 原因，交給 AI 產生規則並逐頁重播驗證。過程不改任何已存章節。
Future<SourceRuleRepairProposal> generateChapterRuleRepairProposal({
  required Book book,
  required BookChapter chapter,
  required int chapterIndex,
  required ChapterIntegrityService integrity,
  AiService? aiService,
  CancelToken? cancelToken,
}) async {
  final source = await integrity.sourceDao.getByUrl(book.origin);
  if (source == null) {
    throw const SourceRuleRepairException('找不到這本書的書源');
  }
  var snapshots = await integrity.rawSnapshotsFor(
    origin: book.origin,
    bookUrl: book.bookUrl,
    chapterIndex: chapterIndex,
  );
  if (snapshots.isEmpty) {
    await integrity.captureRawSnapshot(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
    );
    snapshots = await integrity.rawSnapshotsFor(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
    );
  }
  if (snapshots.isEmpty) {
    throw const SourceRuleRepairException('沒有原始 HTML 頁面；請先重新抓取本章再試');
  }
  final current =
      await integrity.currentStoredContent(book: book, chapter: chapter) ?? '';
  final record = await integrity.dao.getQualityRecord(
    origin: book.origin,
    bookUrl: book.bookUrl,
    chapterIndex: chapterIndex,
  );
  final sample = SourceRuleRepairSample(
    chapter: chapter,
    chapterIndex: chapterIndex,
    rawHtml: snapshots.map((page) => page.body).join('\n'),
    pageUrl: snapshots.first.pageUrl,
    badContent: current,
    qualityReasons: record?.reasons ?? const <String>[],
  );
  final fingerprint = await integrity.fingerprintFor(
    book,
    excludeChapterIndex: chapterIndex,
  );
  final service = aiService ?? await AiRepairSettings().service();
  if (service == null) {
    throw const SourceRuleRepairException('尚未設定 AI 服務');
  }
  final repair = SourceRuleRepairService(client: AiChatClient(service));
  return repair.generateAndVerify(
    source: source,
    book: book,
    samples: [sample],
    cancelToken: cancelToken,
    fingerprint: fingerprint,
  );
}

Future<void> saveChapterRuleRepairProposal(
  SourceRuleRepairProposal proposal, {
  required BookSourceDao sourceDao,
  required ReplaceRuleDao replaceRuleDao,
}) => SourceRuleRepairService().saveVerifiedProposal(
  proposal,
  sourceDao: sourceDao,
  replaceRuleDao: replaceRuleDao,
);
