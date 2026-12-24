import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ai_repair/ai_chat_client.dart';
import '../ai_repair/ai_repair_settings.dart';
import '../ai_replace_rule/ai_replace_rule_generator.dart';
import '../network/source_tls.dart';
import '../network/network_service.dart';
import '../database/app_database.dart';
import '../database/dao/book_dao.dart';
import '../database/dao/bookmark_dao.dart';
import '../database/dao/ai_find_dao.dart';
import '../database/dao/highlight_dao.dart';
import '../database/dao/book_source_dao.dart';
import '../database/dao/chapter_dao.dart';
import '../database/dao/book_group_dao.dart';
import '../database/dao/book_classification_dao.dart';
import '../database/dao/cache_dao.dart';
import '../database/dao/cookie_dao.dart';
import '../database/dao/download_dao.dart';
import '../database/dao/read_record_dao.dart';
import '../database/dao/replace_rule_dao.dart';
import '../database/dao/search_book_dao.dart';
import '../database/dao/search_history_dao.dart';
import '../database/dao/search_keyword_dao.dart';
import '../database/dao/reader_chapter_content_dao.dart';
import '../database/dao/recommendation_dao.dart';
import '../database/dao/content_quality_dao.dart';
import '../content_quality/chapter_integrity_service.dart';
import '../source/book_source_service.dart';
import '../playback/tts_service.dart';
import '../source_check/check_source_service.dart';
import '../app_update/app_version.dart';
import '../diagnostics/app_log_service.dart';
import '../diagnostics/crash_handler.dart';
import '../engine/source_isolate/source_isolate.dart';

final getIt = GetIt.instance;

/// 首屏必需的相依性：註冊所有全域服務與單例，並先把 SharedPreferences
/// 讀好（主題、介面字型、外觀等設定同步讀取）。首幀前只做這些（ADR 0023）。
Future<void> configureStartupDependencies() async {
  // 1. 日誌服務 (優先註冊)
  getIt.registerSingleton<Logger>(
    Logger(
      printer: PrettyPrinter(
        methodCount: 0, // 設為 0 以隱藏日誌產生的原始碼行號資訊 (#0, #1)
        errorMethodCount: 5,
        lineLength: 80,
        colors: true,
        printEmojis: true,
        dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
        noBoxingByDefault: true, // 預設不畫框框，讓日誌更緊湊
      ),
    ),
  );

  // 2. 核心資料庫與 DAO
  registerDatabase(AppDatabase());

  // 3. 其它核心服務註冊
  getIt.registerSingleton<NetworkService>(NetworkService());
  useSourceConnectionForCovers();
  getIt.registerSingleton<TTSService>(TTSService());
  getIt.registerLazySingleton<CheckSourceService>(CheckSourceService.new);
  getIt.registerFactoryParam<AiReplaceRuleGenerator, AiService, void>(
    (service, _) => AiReplaceRuleGenerator(AiChatClient(service)),
  );

  // 預先載入 SharedPreferences，讓 SettingsProvider / BookshelfProvider 建構時同步讀取，消除第一幀閃爍
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);
}

/// 首幀後、進場播完才做的服務初始化（ADR 0023）：崩潰日誌的非同步部分、
/// 網路連線、版號、書源 isolate 與朗讀引擎。都不擋首幀，也不和進場動畫重疊。
Future<void> startDeferredDependencies({bool initNetwork = true}) async {
  Future<void> guarded(String name, Future<void> task) =>
      task.catchError((Object error, StackTrace stack) {
        AppLog.e('$name 失敗: $error', error: error, stackTrace: stack);
      });
  await Future.wait([
    guarded('CrashHandler 初始化', CrashHandler.initDeferred()),
    guarded(
      '網路連線初始化',
      initNetwork
          ? getIt<NetworkService>().init()
          : getIt<NetworkService>().ready,
    ),
    guarded('版號讀取', AppVersion.current()),
  ]);

  // 書源的抓取與解析改在書源 isolate（只有 App 的主 isolate 會開，見
  // [SourceIsolate.enabled]）；不等它開好，第一個書源工作才會等。
  SourceIsolate.start();

  // 朗讀引擎現在就開始開，和讀書架、載字典同時進行。開 App 的進場在底色
  // 時只等系統播放資訊的媒體工作階段（[SystemPlayback.ready]），不等引擎。
  unawaited(getIt<TTSService>().init());
}

/// 全部相依性（背景任務入口用）：首屏必需＋首幀後的服務。
Future<void> configureDependencies() async {
  await configureStartupDependencies();
  CrashHandler.installErrorHandlers();
  await startDeferredDependencies();
}

/// 註冊資料庫與所有 DAO。主 isolate 與書源 isolate（連到同一個資料庫）共用。
void registerDatabase(AppDatabase database) {
  getIt.registerSingleton<AppDatabase>(database);
  getIt.registerLazySingleton<BookDao>(() => BookDao(getIt<AppDatabase>()));
  getIt.registerLazySingleton<BookClassificationDao>(
    () => BookClassificationDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<BookSourceDao>(
    () => BookSourceDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<ChapterDao>(
    () => ChapterDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<BookGroupDao>(
    () => BookGroupDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<BookmarkDao>(
    () => BookmarkDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<HighlightDao>(
    () => HighlightDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<AiFindDao>(() => AiFindDao(getIt<AppDatabase>()));
  getIt.registerLazySingleton<CacheDao>(() => CacheDao(getIt<AppDatabase>()));
  getIt.registerLazySingleton<CookieDao>(() => CookieDao(getIt<AppDatabase>()));
  getIt.registerLazySingleton<DownloadDao>(
    () => DownloadDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<ReadRecordDao>(
    () => ReadRecordDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<ReplaceRuleDao>(
    () => ReplaceRuleDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<SearchBookDao>(
    () => SearchBookDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<SearchHistoryDao>(
    () => SearchHistoryDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<SearchKeywordDao>(
    () => SearchKeywordDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<ReaderChapterContentDao>(
    () => ReaderChapterContentDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<RecommendationDao>(
    () => RecommendationDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<ContentQualityDao>(
    () => ContentQualityDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<ChapterIntegrityService>(
    () => ChapterIntegrityService(
      dao: getIt<ContentQualityDao>(),
      contentDao: getIt<ReaderChapterContentDao>(),
      sourceDao: getIt<BookSourceDao>(),
      service: BookSourceService(),
    ),
  );
}
