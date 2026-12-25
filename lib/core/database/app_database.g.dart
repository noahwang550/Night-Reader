// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $BooksTable extends Books with TableInfo<$BooksTable, Book> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'bookUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<String, String> tocUrl =
      GeneratedColumn<String>(
        'tocUrl',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<String>($BooksTable.$convertertocUrl);
  @override
  late final GeneratedColumnWithTypeConverter<String, String> origin =
      GeneratedColumn<String>(
        'origin',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<String>($BooksTable.$converterorigin);
  @override
  late final GeneratedColumnWithTypeConverter<String, String> originName =
      GeneratedColumn<String>(
        'originName',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<String>($BooksTable.$converteroriginName);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<String, String> author =
      GeneratedColumn<String>(
        'author',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<String>($BooksTable.$converterauthor);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customTagMeta = const VerificationMeta(
    'customTag',
  );
  @override
  late final GeneratedColumn<String> customTag = GeneratedColumn<String>(
    'customTag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverUrlMeta = const VerificationMeta(
    'coverUrl',
  );
  @override
  late final GeneratedColumn<String> coverUrl = GeneratedColumn<String>(
    'coverUrl',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverLocalPathMeta = const VerificationMeta(
    'coverLocalPath',
  );
  @override
  late final GeneratedColumn<String> coverLocalPath = GeneratedColumn<String>(
    'coverLocalPath',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customCoverUrlMeta = const VerificationMeta(
    'customCoverUrl',
  );
  @override
  late final GeneratedColumn<String> customCoverUrl = GeneratedColumn<String>(
    'customCoverUrl',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customCoverLocalPathMeta =
      const VerificationMeta('customCoverLocalPath');
  @override
  late final GeneratedColumn<String> customCoverLocalPath =
      GeneratedColumn<String>(
        'customCoverLocalPath',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _introMeta = const VerificationMeta('intro');
  @override
  late final GeneratedColumn<String> intro = GeneratedColumn<String>(
    'intro',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customIntroMeta = const VerificationMeta(
    'customIntro',
  );
  @override
  late final GeneratedColumn<String> customIntro = GeneratedColumn<String>(
    'customIntro',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _charsetMeta = const VerificationMeta(
    'charset',
  );
  @override
  late final GeneratedColumn<String> charset = GeneratedColumn<String>(
    'charset',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<int> type = GeneratedColumn<int>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _groupMeta = const VerificationMeta('group');
  @override
  late final GeneratedColumn<int> group = GeneratedColumn<int>(
    'group',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _latestChapterTitleMeta =
      const VerificationMeta('latestChapterTitle');
  @override
  late final GeneratedColumn<String> latestChapterTitle =
      GeneratedColumn<String>(
        'latestChapterTitle',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _latestChapterTimeMeta = const VerificationMeta(
    'latestChapterTime',
  );
  @override
  late final GeneratedColumn<int> latestChapterTime = GeneratedColumn<int>(
    'latestChapterTime',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastCheckTimeMeta = const VerificationMeta(
    'lastCheckTime',
  );
  @override
  late final GeneratedColumn<int> lastCheckTime = GeneratedColumn<int>(
    'lastCheckTime',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastCheckCountMeta = const VerificationMeta(
    'lastCheckCount',
  );
  @override
  late final GeneratedColumn<int> lastCheckCount = GeneratedColumn<int>(
    'lastCheckCount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalChapterNumMeta = const VerificationMeta(
    'totalChapterNum',
  );
  @override
  late final GeneratedColumn<int> totalChapterNum = GeneratedColumn<int>(
    'totalChapterNum',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durChapterTitleMeta = const VerificationMeta(
    'durChapterTitle',
  );
  @override
  late final GeneratedColumn<String> durChapterTitle = GeneratedColumn<String>(
    'durChapterTitle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chapterIndexMeta = const VerificationMeta(
    'chapterIndex',
  );
  @override
  late final GeneratedColumn<int> chapterIndex = GeneratedColumn<int>(
    'chapterIndex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _charOffsetMeta = const VerificationMeta(
    'charOffset',
  );
  @override
  late final GeneratedColumn<int> charOffset = GeneratedColumn<int>(
    'charOffset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _visualOffsetPxMeta = const VerificationMeta(
    'visualOffsetPx',
  );
  @override
  late final GeneratedColumn<double> visualOffsetPx = GeneratedColumn<double>(
    'visualOffsetPx',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _readerAnchorJsonMeta = const VerificationMeta(
    'readerAnchorJson',
  );
  @override
  late final GeneratedColumn<String> readerAnchorJson = GeneratedColumn<String>(
    'readerAnchorJson',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durChapterTimeMeta = const VerificationMeta(
    'durChapterTime',
  );
  @override
  late final GeneratedColumn<int> durChapterTime = GeneratedColumn<int>(
    'durChapterTime',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _progressTimeMeta = const VerificationMeta(
    'progressTime',
  );
  @override
  late final GeneratedColumn<int> progressTime = GeneratedColumn<int>(
    'progressTime',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _wordCountMeta = const VerificationMeta(
    'wordCount',
  );
  @override
  late final GeneratedColumn<String> wordCount = GeneratedColumn<String>(
    'wordCount',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wordCountIntMeta = const VerificationMeta(
    'wordCountInt',
  );
  @override
  late final GeneratedColumn<int> wordCountInt = GeneratedColumn<int>(
    'wordCountInt',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shelfStatusMeta = const VerificationMeta(
    'shelfStatus',
  );
  @override
  late final GeneratedColumn<String> shelfStatus = GeneratedColumn<String>(
    'shelfStatus',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shelfStatusLockedMeta = const VerificationMeta(
    'shelfStatusLocked',
  );
  @override
  late final GeneratedColumn<bool> shelfStatusLocked = GeneratedColumn<bool>(
    'shelfStatusLocked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("shelfStatusLocked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metadataEnrichedAtMeta =
      const VerificationMeta('metadataEnrichedAt');
  @override
  late final GeneratedColumn<int> metadataEnrichedAt = GeneratedColumn<int>(
    'metadataEnrichedAt',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _canUpdateMeta = const VerificationMeta(
    'canUpdate',
  );
  @override
  late final GeneratedColumn<bool> canUpdate = GeneratedColumn<bool>(
    'canUpdate',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("canUpdate" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _orderMeta = const VerificationMeta('order');
  @override
  late final GeneratedColumn<int> order = GeneratedColumn<int>(
    'order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _originOrderMeta = const VerificationMeta(
    'originOrder',
  );
  @override
  late final GeneratedColumn<int> originOrder = GeneratedColumn<int>(
    'originOrder',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _variableMeta = const VerificationMeta(
    'variable',
  );
  @override
  late final GeneratedColumn<String> variable = GeneratedColumn<String>(
    'variable',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ReadConfig?, String> readConfig =
      GeneratedColumn<String>(
        'readConfig',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<ReadConfig?>($BooksTable.$converterreadConfig);
  static const VerificationMeta _syncTimeMeta = const VerificationMeta(
    'syncTime',
  );
  @override
  late final GeneratedColumn<int> syncTime = GeneratedColumn<int>(
    'syncTime',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isInBookshelfMeta = const VerificationMeta(
    'isInBookshelf',
  );
  @override
  late final GeneratedColumn<bool> isInBookshelf = GeneratedColumn<bool>(
    'isInBookshelf',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("isInBookshelf" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _fileFingerprintMeta = const VerificationMeta(
    'fileFingerprint',
  );
  @override
  late final GeneratedColumn<String> fileFingerprint = GeneratedColumn<String>(
    'fileFingerprint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookUrl,
    tocUrl,
    origin,
    originName,
    name,
    author,
    kind,
    customTag,
    coverUrl,
    coverLocalPath,
    customCoverUrl,
    customCoverLocalPath,
    intro,
    customIntro,
    charset,
    type,
    group,
    latestChapterTitle,
    latestChapterTime,
    lastCheckTime,
    lastCheckCount,
    totalChapterNum,
    durChapterTitle,
    chapterIndex,
    charOffset,
    visualOffsetPx,
    readerAnchorJson,
    durChapterTime,
    progressTime,
    wordCount,
    wordCountInt,
    shelfStatus,
    shelfStatusLocked,
    metadataEnrichedAt,
    canUpdate,
    order,
    originOrder,
    variable,
    readConfig,
    syncTime,
    isInBookshelf,
    fileFingerprint,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'books';
  @override
  VerificationContext validateIntegrity(
    Insertable<Book> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bookUrl')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['bookUrl']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('customTag')) {
      context.handle(
        _customTagMeta,
        customTag.isAcceptableOrUnknown(data['customTag']!, _customTagMeta),
      );
    }
    if (data.containsKey('coverUrl')) {
      context.handle(
        _coverUrlMeta,
        coverUrl.isAcceptableOrUnknown(data['coverUrl']!, _coverUrlMeta),
      );
    }
    if (data.containsKey('coverLocalPath')) {
      context.handle(
        _coverLocalPathMeta,
        coverLocalPath.isAcceptableOrUnknown(
          data['coverLocalPath']!,
          _coverLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('customCoverUrl')) {
      context.handle(
        _customCoverUrlMeta,
        customCoverUrl.isAcceptableOrUnknown(
          data['customCoverUrl']!,
          _customCoverUrlMeta,
        ),
      );
    }
    if (data.containsKey('customCoverLocalPath')) {
      context.handle(
        _customCoverLocalPathMeta,
        customCoverLocalPath.isAcceptableOrUnknown(
          data['customCoverLocalPath']!,
          _customCoverLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('intro')) {
      context.handle(
        _introMeta,
        intro.isAcceptableOrUnknown(data['intro']!, _introMeta),
      );
    }
    if (data.containsKey('customIntro')) {
      context.handle(
        _customIntroMeta,
        customIntro.isAcceptableOrUnknown(
          data['customIntro']!,
          _customIntroMeta,
        ),
      );
    }
    if (data.containsKey('charset')) {
      context.handle(
        _charsetMeta,
        charset.isAcceptableOrUnknown(data['charset']!, _charsetMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('group')) {
      context.handle(
        _groupMeta,
        group.isAcceptableOrUnknown(data['group']!, _groupMeta),
      );
    }
    if (data.containsKey('latestChapterTitle')) {
      context.handle(
        _latestChapterTitleMeta,
        latestChapterTitle.isAcceptableOrUnknown(
          data['latestChapterTitle']!,
          _latestChapterTitleMeta,
        ),
      );
    }
    if (data.containsKey('latestChapterTime')) {
      context.handle(
        _latestChapterTimeMeta,
        latestChapterTime.isAcceptableOrUnknown(
          data['latestChapterTime']!,
          _latestChapterTimeMeta,
        ),
      );
    }
    if (data.containsKey('lastCheckTime')) {
      context.handle(
        _lastCheckTimeMeta,
        lastCheckTime.isAcceptableOrUnknown(
          data['lastCheckTime']!,
          _lastCheckTimeMeta,
        ),
      );
    }
    if (data.containsKey('lastCheckCount')) {
      context.handle(
        _lastCheckCountMeta,
        lastCheckCount.isAcceptableOrUnknown(
          data['lastCheckCount']!,
          _lastCheckCountMeta,
        ),
      );
    }
    if (data.containsKey('totalChapterNum')) {
      context.handle(
        _totalChapterNumMeta,
        totalChapterNum.isAcceptableOrUnknown(
          data['totalChapterNum']!,
          _totalChapterNumMeta,
        ),
      );
    }
    if (data.containsKey('durChapterTitle')) {
      context.handle(
        _durChapterTitleMeta,
        durChapterTitle.isAcceptableOrUnknown(
          data['durChapterTitle']!,
          _durChapterTitleMeta,
        ),
      );
    }
    if (data.containsKey('chapterIndex')) {
      context.handle(
        _chapterIndexMeta,
        chapterIndex.isAcceptableOrUnknown(
          data['chapterIndex']!,
          _chapterIndexMeta,
        ),
      );
    }
    if (data.containsKey('charOffset')) {
      context.handle(
        _charOffsetMeta,
        charOffset.isAcceptableOrUnknown(data['charOffset']!, _charOffsetMeta),
      );
    }
    if (data.containsKey('visualOffsetPx')) {
      context.handle(
        _visualOffsetPxMeta,
        visualOffsetPx.isAcceptableOrUnknown(
          data['visualOffsetPx']!,
          _visualOffsetPxMeta,
        ),
      );
    }
    if (data.containsKey('readerAnchorJson')) {
      context.handle(
        _readerAnchorJsonMeta,
        readerAnchorJson.isAcceptableOrUnknown(
          data['readerAnchorJson']!,
          _readerAnchorJsonMeta,
        ),
      );
    }
    if (data.containsKey('durChapterTime')) {
      context.handle(
        _durChapterTimeMeta,
        durChapterTime.isAcceptableOrUnknown(
          data['durChapterTime']!,
          _durChapterTimeMeta,
        ),
      );
    }
    if (data.containsKey('progressTime')) {
      context.handle(
        _progressTimeMeta,
        progressTime.isAcceptableOrUnknown(
          data['progressTime']!,
          _progressTimeMeta,
        ),
      );
    }
    if (data.containsKey('wordCount')) {
      context.handle(
        _wordCountMeta,
        wordCount.isAcceptableOrUnknown(data['wordCount']!, _wordCountMeta),
      );
    }
    if (data.containsKey('wordCountInt')) {
      context.handle(
        _wordCountIntMeta,
        wordCountInt.isAcceptableOrUnknown(
          data['wordCountInt']!,
          _wordCountIntMeta,
        ),
      );
    }
    if (data.containsKey('shelfStatus')) {
      context.handle(
        _shelfStatusMeta,
        shelfStatus.isAcceptableOrUnknown(
          data['shelfStatus']!,
          _shelfStatusMeta,
        ),
      );
    }
    if (data.containsKey('shelfStatusLocked')) {
      context.handle(
        _shelfStatusLockedMeta,
        shelfStatusLocked.isAcceptableOrUnknown(
          data['shelfStatusLocked']!,
          _shelfStatusLockedMeta,
        ),
      );
    }
    if (data.containsKey('metadataEnrichedAt')) {
      context.handle(
        _metadataEnrichedAtMeta,
        metadataEnrichedAt.isAcceptableOrUnknown(
          data['metadataEnrichedAt']!,
          _metadataEnrichedAtMeta,
        ),
      );
    }
    if (data.containsKey('canUpdate')) {
      context.handle(
        _canUpdateMeta,
        canUpdate.isAcceptableOrUnknown(data['canUpdate']!, _canUpdateMeta),
      );
    }
    if (data.containsKey('order')) {
      context.handle(
        _orderMeta,
        order.isAcceptableOrUnknown(data['order']!, _orderMeta),
      );
    }
    if (data.containsKey('originOrder')) {
      context.handle(
        _originOrderMeta,
        originOrder.isAcceptableOrUnknown(
          data['originOrder']!,
          _originOrderMeta,
        ),
      );
    }
    if (data.containsKey('variable')) {
      context.handle(
        _variableMeta,
        variable.isAcceptableOrUnknown(data['variable']!, _variableMeta),
      );
    }
    if (data.containsKey('syncTime')) {
      context.handle(
        _syncTimeMeta,
        syncTime.isAcceptableOrUnknown(data['syncTime']!, _syncTimeMeta),
      );
    }
    if (data.containsKey('isInBookshelf')) {
      context.handle(
        _isInBookshelfMeta,
        isInBookshelf.isAcceptableOrUnknown(
          data['isInBookshelf']!,
          _isInBookshelfMeta,
        ),
      );
    }
    if (data.containsKey('fileFingerprint')) {
      context.handle(
        _fileFingerprintMeta,
        fileFingerprint.isAcceptableOrUnknown(
          data['fileFingerprint']!,
          _fileFingerprintMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookUrl};
  @override
  Book map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Book(
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookUrl'],
      )!,
      tocUrl: $BooksTable.$convertertocUrl.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tocUrl'],
        ),
      ),
      origin: $BooksTable.$converterorigin.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}origin'],
        ),
      ),
      originName: $BooksTable.$converteroriginName.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}originName'],
        ),
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      author: $BooksTable.$converterauthor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}author'],
        ),
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      ),
      customTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customTag'],
      ),
      coverUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coverUrl'],
      ),
      coverLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coverLocalPath'],
      ),
      customCoverUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customCoverUrl'],
      ),
      customCoverLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customCoverLocalPath'],
      ),
      intro: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intro'],
      ),
      customIntro: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customIntro'],
      ),
      charset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}charset'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
      group: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group'],
      )!,
      latestChapterTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latestChapterTitle'],
      ),
      latestChapterTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}latestChapterTime'],
      )!,
      lastCheckTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lastCheckTime'],
      )!,
      lastCheckCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lastCheckCount'],
      )!,
      totalChapterNum: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}totalChapterNum'],
      )!,
      durChapterTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}durChapterTitle'],
      ),
      chapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapterIndex'],
      )!,
      charOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}charOffset'],
      )!,
      visualOffsetPx: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}visualOffsetPx'],
      )!,
      readerAnchorJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}readerAnchorJson'],
      ),
      durChapterTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}durChapterTime'],
      )!,
      progressTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}progressTime'],
      )!,
      wordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wordCount'],
      ),
      wordCountInt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wordCountInt'],
      ),
      shelfStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shelfStatus'],
      ),
      shelfStatusLocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}shelfStatusLocked'],
      )!,
      metadataEnrichedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}metadataEnrichedAt'],
      ),
      canUpdate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}canUpdate'],
      )!,
      order: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order'],
      )!,
      originOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}originOrder'],
      )!,
      variable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variable'],
      ),
      readConfig: $BooksTable.$converterreadConfig.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}readConfig'],
        ),
      ),
      syncTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}syncTime'],
      )!,
      isInBookshelf: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isInBookshelf'],
      )!,
      fileFingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fileFingerprint'],
      ),
    );
  }

  @override
  $BooksTable createAlias(String alias) {
    return $BooksTable(attachedDatabase, alias);
  }

  static TypeConverter<String, String?> $convertertocUrl =
      const EmptyStringConverter();
  static TypeConverter<String, String?> $converterorigin =
      const EmptyStringConverter();
  static TypeConverter<String, String?> $converteroriginName =
      const EmptyStringConverter();
  static TypeConverter<String, String?> $converterauthor =
      const EmptyStringConverter();
  static TypeConverter<ReadConfig?, String?> $converterreadConfig =
      const ReadConfigConverter();
}

class BooksCompanion extends UpdateCompanion<Book> {
  final Value<String> bookUrl;
  final Value<String> tocUrl;
  final Value<String> origin;
  final Value<String> originName;
  final Value<String> name;
  final Value<String> author;
  final Value<String?> kind;
  final Value<String?> customTag;
  final Value<String?> coverUrl;
  final Value<String?> coverLocalPath;
  final Value<String?> customCoverUrl;
  final Value<String?> customCoverLocalPath;
  final Value<String?> intro;
  final Value<String?> customIntro;
  final Value<String?> charset;
  final Value<int> type;
  final Value<int> group;
  final Value<String?> latestChapterTitle;
  final Value<int> latestChapterTime;
  final Value<int> lastCheckTime;
  final Value<int> lastCheckCount;
  final Value<int> totalChapterNum;
  final Value<String?> durChapterTitle;
  final Value<int> chapterIndex;
  final Value<int> charOffset;
  final Value<double> visualOffsetPx;
  final Value<String?> readerAnchorJson;
  final Value<int> durChapterTime;
  final Value<int> progressTime;
  final Value<String?> wordCount;
  final Value<int?> wordCountInt;
  final Value<String?> shelfStatus;
  final Value<bool> shelfStatusLocked;
  final Value<int?> metadataEnrichedAt;
  final Value<bool> canUpdate;
  final Value<int> order;
  final Value<int> originOrder;
  final Value<String?> variable;
  final Value<ReadConfig?> readConfig;
  final Value<int> syncTime;
  final Value<bool> isInBookshelf;
  final Value<String?> fileFingerprint;
  final Value<int> rowid;
  const BooksCompanion({
    this.bookUrl = const Value.absent(),
    this.tocUrl = const Value.absent(),
    this.origin = const Value.absent(),
    this.originName = const Value.absent(),
    this.name = const Value.absent(),
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    this.customTag = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.coverLocalPath = const Value.absent(),
    this.customCoverUrl = const Value.absent(),
    this.customCoverLocalPath = const Value.absent(),
    this.intro = const Value.absent(),
    this.customIntro = const Value.absent(),
    this.charset = const Value.absent(),
    this.type = const Value.absent(),
    this.group = const Value.absent(),
    this.latestChapterTitle = const Value.absent(),
    this.latestChapterTime = const Value.absent(),
    this.lastCheckTime = const Value.absent(),
    this.lastCheckCount = const Value.absent(),
    this.totalChapterNum = const Value.absent(),
    this.durChapterTitle = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.charOffset = const Value.absent(),
    this.visualOffsetPx = const Value.absent(),
    this.readerAnchorJson = const Value.absent(),
    this.durChapterTime = const Value.absent(),
    this.progressTime = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.wordCountInt = const Value.absent(),
    this.shelfStatus = const Value.absent(),
    this.shelfStatusLocked = const Value.absent(),
    this.metadataEnrichedAt = const Value.absent(),
    this.canUpdate = const Value.absent(),
    this.order = const Value.absent(),
    this.originOrder = const Value.absent(),
    this.variable = const Value.absent(),
    this.readConfig = const Value.absent(),
    this.syncTime = const Value.absent(),
    this.isInBookshelf = const Value.absent(),
    this.fileFingerprint = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BooksCompanion.insert({
    required String bookUrl,
    this.tocUrl = const Value.absent(),
    this.origin = const Value.absent(),
    this.originName = const Value.absent(),
    required String name,
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    this.customTag = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.coverLocalPath = const Value.absent(),
    this.customCoverUrl = const Value.absent(),
    this.customCoverLocalPath = const Value.absent(),
    this.intro = const Value.absent(),
    this.customIntro = const Value.absent(),
    this.charset = const Value.absent(),
    this.type = const Value.absent(),
    this.group = const Value.absent(),
    this.latestChapterTitle = const Value.absent(),
    this.latestChapterTime = const Value.absent(),
    this.lastCheckTime = const Value.absent(),
    this.lastCheckCount = const Value.absent(),
    this.totalChapterNum = const Value.absent(),
    this.durChapterTitle = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.charOffset = const Value.absent(),
    this.visualOffsetPx = const Value.absent(),
    this.readerAnchorJson = const Value.absent(),
    this.durChapterTime = const Value.absent(),
    this.progressTime = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.wordCountInt = const Value.absent(),
    this.shelfStatus = const Value.absent(),
    this.shelfStatusLocked = const Value.absent(),
    this.metadataEnrichedAt = const Value.absent(),
    this.canUpdate = const Value.absent(),
    this.order = const Value.absent(),
    this.originOrder = const Value.absent(),
    this.variable = const Value.absent(),
    this.readConfig = const Value.absent(),
    this.syncTime = const Value.absent(),
    this.isInBookshelf = const Value.absent(),
    this.fileFingerprint = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookUrl = Value(bookUrl),
       name = Value(name);
  static Insertable<Book> custom({
    Expression<String>? bookUrl,
    Expression<String>? tocUrl,
    Expression<String>? origin,
    Expression<String>? originName,
    Expression<String>? name,
    Expression<String>? author,
    Expression<String>? kind,
    Expression<String>? customTag,
    Expression<String>? coverUrl,
    Expression<String>? coverLocalPath,
    Expression<String>? customCoverUrl,
    Expression<String>? customCoverLocalPath,
    Expression<String>? intro,
    Expression<String>? customIntro,
    Expression<String>? charset,
    Expression<int>? type,
    Expression<int>? group,
    Expression<String>? latestChapterTitle,
    Expression<int>? latestChapterTime,
    Expression<int>? lastCheckTime,
    Expression<int>? lastCheckCount,
    Expression<int>? totalChapterNum,
    Expression<String>? durChapterTitle,
    Expression<int>? chapterIndex,
    Expression<int>? charOffset,
    Expression<double>? visualOffsetPx,
    Expression<String>? readerAnchorJson,
    Expression<int>? durChapterTime,
    Expression<int>? progressTime,
    Expression<String>? wordCount,
    Expression<int>? wordCountInt,
    Expression<String>? shelfStatus,
    Expression<bool>? shelfStatusLocked,
    Expression<int>? metadataEnrichedAt,
    Expression<bool>? canUpdate,
    Expression<int>? order,
    Expression<int>? originOrder,
    Expression<String>? variable,
    Expression<String>? readConfig,
    Expression<int>? syncTime,
    Expression<bool>? isInBookshelf,
    Expression<String>? fileFingerprint,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookUrl != null) 'bookUrl': bookUrl,
      if (tocUrl != null) 'tocUrl': tocUrl,
      if (origin != null) 'origin': origin,
      if (originName != null) 'originName': originName,
      if (name != null) 'name': name,
      if (author != null) 'author': author,
      if (kind != null) 'kind': kind,
      if (customTag != null) 'customTag': customTag,
      if (coverUrl != null) 'coverUrl': coverUrl,
      if (coverLocalPath != null) 'coverLocalPath': coverLocalPath,
      if (customCoverUrl != null) 'customCoverUrl': customCoverUrl,
      if (customCoverLocalPath != null)
        'customCoverLocalPath': customCoverLocalPath,
      if (intro != null) 'intro': intro,
      if (customIntro != null) 'customIntro': customIntro,
      if (charset != null) 'charset': charset,
      if (type != null) 'type': type,
      if (group != null) 'group': group,
      if (latestChapterTitle != null) 'latestChapterTitle': latestChapterTitle,
      if (latestChapterTime != null) 'latestChapterTime': latestChapterTime,
      if (lastCheckTime != null) 'lastCheckTime': lastCheckTime,
      if (lastCheckCount != null) 'lastCheckCount': lastCheckCount,
      if (totalChapterNum != null) 'totalChapterNum': totalChapterNum,
      if (durChapterTitle != null) 'durChapterTitle': durChapterTitle,
      if (chapterIndex != null) 'chapterIndex': chapterIndex,
      if (charOffset != null) 'charOffset': charOffset,
      if (visualOffsetPx != null) 'visualOffsetPx': visualOffsetPx,
      if (readerAnchorJson != null) 'readerAnchorJson': readerAnchorJson,
      if (durChapterTime != null) 'durChapterTime': durChapterTime,
      if (progressTime != null) 'progressTime': progressTime,
      if (wordCount != null) 'wordCount': wordCount,
      if (wordCountInt != null) 'wordCountInt': wordCountInt,
      if (shelfStatus != null) 'shelfStatus': shelfStatus,
      if (shelfStatusLocked != null) 'shelfStatusLocked': shelfStatusLocked,
      if (metadataEnrichedAt != null) 'metadataEnrichedAt': metadataEnrichedAt,
      if (canUpdate != null) 'canUpdate': canUpdate,
      if (order != null) 'order': order,
      if (originOrder != null) 'originOrder': originOrder,
      if (variable != null) 'variable': variable,
      if (readConfig != null) 'readConfig': readConfig,
      if (syncTime != null) 'syncTime': syncTime,
      if (isInBookshelf != null) 'isInBookshelf': isInBookshelf,
      if (fileFingerprint != null) 'fileFingerprint': fileFingerprint,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BooksCompanion copyWith({
    Value<String>? bookUrl,
    Value<String>? tocUrl,
    Value<String>? origin,
    Value<String>? originName,
    Value<String>? name,
    Value<String>? author,
    Value<String?>? kind,
    Value<String?>? customTag,
    Value<String?>? coverUrl,
    Value<String?>? coverLocalPath,
    Value<String?>? customCoverUrl,
    Value<String?>? customCoverLocalPath,
    Value<String?>? intro,
    Value<String?>? customIntro,
    Value<String?>? charset,
    Value<int>? type,
    Value<int>? group,
    Value<String?>? latestChapterTitle,
    Value<int>? latestChapterTime,
    Value<int>? lastCheckTime,
    Value<int>? lastCheckCount,
    Value<int>? totalChapterNum,
    Value<String?>? durChapterTitle,
    Value<int>? chapterIndex,
    Value<int>? charOffset,
    Value<double>? visualOffsetPx,
    Value<String?>? readerAnchorJson,
    Value<int>? durChapterTime,
    Value<int>? progressTime,
    Value<String?>? wordCount,
    Value<int?>? wordCountInt,
    Value<String?>? shelfStatus,
    Value<bool>? shelfStatusLocked,
    Value<int?>? metadataEnrichedAt,
    Value<bool>? canUpdate,
    Value<int>? order,
    Value<int>? originOrder,
    Value<String?>? variable,
    Value<ReadConfig?>? readConfig,
    Value<int>? syncTime,
    Value<bool>? isInBookshelf,
    Value<String?>? fileFingerprint,
    Value<int>? rowid,
  }) {
    return BooksCompanion(
      bookUrl: bookUrl ?? this.bookUrl,
      tocUrl: tocUrl ?? this.tocUrl,
      origin: origin ?? this.origin,
      originName: originName ?? this.originName,
      name: name ?? this.name,
      author: author ?? this.author,
      kind: kind ?? this.kind,
      customTag: customTag ?? this.customTag,
      coverUrl: coverUrl ?? this.coverUrl,
      coverLocalPath: coverLocalPath ?? this.coverLocalPath,
      customCoverUrl: customCoverUrl ?? this.customCoverUrl,
      customCoverLocalPath: customCoverLocalPath ?? this.customCoverLocalPath,
      intro: intro ?? this.intro,
      customIntro: customIntro ?? this.customIntro,
      charset: charset ?? this.charset,
      type: type ?? this.type,
      group: group ?? this.group,
      latestChapterTitle: latestChapterTitle ?? this.latestChapterTitle,
      latestChapterTime: latestChapterTime ?? this.latestChapterTime,
      lastCheckTime: lastCheckTime ?? this.lastCheckTime,
      lastCheckCount: lastCheckCount ?? this.lastCheckCount,
      totalChapterNum: totalChapterNum ?? this.totalChapterNum,
      durChapterTitle: durChapterTitle ?? this.durChapterTitle,
      chapterIndex: chapterIndex ?? this.chapterIndex,
      charOffset: charOffset ?? this.charOffset,
      visualOffsetPx: visualOffsetPx ?? this.visualOffsetPx,
      readerAnchorJson: readerAnchorJson ?? this.readerAnchorJson,
      durChapterTime: durChapterTime ?? this.durChapterTime,
      progressTime: progressTime ?? this.progressTime,
      wordCount: wordCount ?? this.wordCount,
      wordCountInt: wordCountInt ?? this.wordCountInt,
      shelfStatus: shelfStatus ?? this.shelfStatus,
      shelfStatusLocked: shelfStatusLocked ?? this.shelfStatusLocked,
      metadataEnrichedAt: metadataEnrichedAt ?? this.metadataEnrichedAt,
      canUpdate: canUpdate ?? this.canUpdate,
      order: order ?? this.order,
      originOrder: originOrder ?? this.originOrder,
      variable: variable ?? this.variable,
      readConfig: readConfig ?? this.readConfig,
      syncTime: syncTime ?? this.syncTime,
      isInBookshelf: isInBookshelf ?? this.isInBookshelf,
      fileFingerprint: fileFingerprint ?? this.fileFingerprint,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookUrl.present) {
      map['bookUrl'] = Variable<String>(bookUrl.value);
    }
    if (tocUrl.present) {
      map['tocUrl'] = Variable<String>(
        $BooksTable.$convertertocUrl.toSql(tocUrl.value),
      );
    }
    if (origin.present) {
      map['origin'] = Variable<String>(
        $BooksTable.$converterorigin.toSql(origin.value),
      );
    }
    if (originName.present) {
      map['originName'] = Variable<String>(
        $BooksTable.$converteroriginName.toSql(originName.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(
        $BooksTable.$converterauthor.toSql(author.value),
      );
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (customTag.present) {
      map['customTag'] = Variable<String>(customTag.value);
    }
    if (coverUrl.present) {
      map['coverUrl'] = Variable<String>(coverUrl.value);
    }
    if (coverLocalPath.present) {
      map['coverLocalPath'] = Variable<String>(coverLocalPath.value);
    }
    if (customCoverUrl.present) {
      map['customCoverUrl'] = Variable<String>(customCoverUrl.value);
    }
    if (customCoverLocalPath.present) {
      map['customCoverLocalPath'] = Variable<String>(
        customCoverLocalPath.value,
      );
    }
    if (intro.present) {
      map['intro'] = Variable<String>(intro.value);
    }
    if (customIntro.present) {
      map['customIntro'] = Variable<String>(customIntro.value);
    }
    if (charset.present) {
      map['charset'] = Variable<String>(charset.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (group.present) {
      map['group'] = Variable<int>(group.value);
    }
    if (latestChapterTitle.present) {
      map['latestChapterTitle'] = Variable<String>(latestChapterTitle.value);
    }
    if (latestChapterTime.present) {
      map['latestChapterTime'] = Variable<int>(latestChapterTime.value);
    }
    if (lastCheckTime.present) {
      map['lastCheckTime'] = Variable<int>(lastCheckTime.value);
    }
    if (lastCheckCount.present) {
      map['lastCheckCount'] = Variable<int>(lastCheckCount.value);
    }
    if (totalChapterNum.present) {
      map['totalChapterNum'] = Variable<int>(totalChapterNum.value);
    }
    if (durChapterTitle.present) {
      map['durChapterTitle'] = Variable<String>(durChapterTitle.value);
    }
    if (chapterIndex.present) {
      map['chapterIndex'] = Variable<int>(chapterIndex.value);
    }
    if (charOffset.present) {
      map['charOffset'] = Variable<int>(charOffset.value);
    }
    if (visualOffsetPx.present) {
      map['visualOffsetPx'] = Variable<double>(visualOffsetPx.value);
    }
    if (readerAnchorJson.present) {
      map['readerAnchorJson'] = Variable<String>(readerAnchorJson.value);
    }
    if (durChapterTime.present) {
      map['durChapterTime'] = Variable<int>(durChapterTime.value);
    }
    if (progressTime.present) {
      map['progressTime'] = Variable<int>(progressTime.value);
    }
    if (wordCount.present) {
      map['wordCount'] = Variable<String>(wordCount.value);
    }
    if (wordCountInt.present) {
      map['wordCountInt'] = Variable<int>(wordCountInt.value);
    }
    if (shelfStatus.present) {
      map['shelfStatus'] = Variable<String>(shelfStatus.value);
    }
    if (shelfStatusLocked.present) {
      map['shelfStatusLocked'] = Variable<bool>(shelfStatusLocked.value);
    }
    if (metadataEnrichedAt.present) {
      map['metadataEnrichedAt'] = Variable<int>(metadataEnrichedAt.value);
    }
    if (canUpdate.present) {
      map['canUpdate'] = Variable<bool>(canUpdate.value);
    }
    if (order.present) {
      map['order'] = Variable<int>(order.value);
    }
    if (originOrder.present) {
      map['originOrder'] = Variable<int>(originOrder.value);
    }
    if (variable.present) {
      map['variable'] = Variable<String>(variable.value);
    }
    if (readConfig.present) {
      map['readConfig'] = Variable<String>(
        $BooksTable.$converterreadConfig.toSql(readConfig.value),
      );
    }
    if (syncTime.present) {
      map['syncTime'] = Variable<int>(syncTime.value);
    }
    if (isInBookshelf.present) {
      map['isInBookshelf'] = Variable<bool>(isInBookshelf.value);
    }
    if (fileFingerprint.present) {
      map['fileFingerprint'] = Variable<String>(fileFingerprint.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BooksCompanion(')
          ..write('bookUrl: $bookUrl, ')
          ..write('tocUrl: $tocUrl, ')
          ..write('origin: $origin, ')
          ..write('originName: $originName, ')
          ..write('name: $name, ')
          ..write('author: $author, ')
          ..write('kind: $kind, ')
          ..write('customTag: $customTag, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('coverLocalPath: $coverLocalPath, ')
          ..write('customCoverUrl: $customCoverUrl, ')
          ..write('customCoverLocalPath: $customCoverLocalPath, ')
          ..write('intro: $intro, ')
          ..write('customIntro: $customIntro, ')
          ..write('charset: $charset, ')
          ..write('type: $type, ')
          ..write('group: $group, ')
          ..write('latestChapterTitle: $latestChapterTitle, ')
          ..write('latestChapterTime: $latestChapterTime, ')
          ..write('lastCheckTime: $lastCheckTime, ')
          ..write('lastCheckCount: $lastCheckCount, ')
          ..write('totalChapterNum: $totalChapterNum, ')
          ..write('durChapterTitle: $durChapterTitle, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('charOffset: $charOffset, ')
          ..write('visualOffsetPx: $visualOffsetPx, ')
          ..write('readerAnchorJson: $readerAnchorJson, ')
          ..write('durChapterTime: $durChapterTime, ')
          ..write('progressTime: $progressTime, ')
          ..write('wordCount: $wordCount, ')
          ..write('wordCountInt: $wordCountInt, ')
          ..write('shelfStatus: $shelfStatus, ')
          ..write('shelfStatusLocked: $shelfStatusLocked, ')
          ..write('metadataEnrichedAt: $metadataEnrichedAt, ')
          ..write('canUpdate: $canUpdate, ')
          ..write('order: $order, ')
          ..write('originOrder: $originOrder, ')
          ..write('variable: $variable, ')
          ..write('readConfig: $readConfig, ')
          ..write('syncTime: $syncTime, ')
          ..write('isInBookshelf: $isInBookshelf, ')
          ..write('fileFingerprint: $fileFingerprint, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class _$BookInsertable implements Insertable<Book> {
  Book _object;
  _$BookInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return BooksCompanion(
      bookUrl: Value(_object.bookUrl),
      tocUrl: Value(_object.tocUrl),
      origin: Value(_object.origin),
      originName: Value(_object.originName),
      name: Value(_object.name),
      author: Value(_object.author),
      kind: Value(_object.kind),
      customTag: Value(_object.customTag),
      coverUrl: Value(_object.coverUrl),
      coverLocalPath: Value(_object.coverLocalPath),
      customCoverUrl: Value(_object.customCoverUrl),
      customCoverLocalPath: Value(_object.customCoverLocalPath),
      intro: Value(_object.intro),
      customIntro: Value(_object.customIntro),
      charset: Value(_object.charset),
      type: Value(_object.type),
      group: Value(_object.group),
      latestChapterTitle: Value(_object.latestChapterTitle),
      latestChapterTime: Value(_object.latestChapterTime),
      lastCheckTime: Value(_object.lastCheckTime),
      lastCheckCount: Value(_object.lastCheckCount),
      totalChapterNum: Value(_object.totalChapterNum),
      durChapterTitle: Value(_object.durChapterTitle),
      chapterIndex: Value(_object.chapterIndex),
      charOffset: Value(_object.charOffset),
      visualOffsetPx: Value(_object.visualOffsetPx),
      readerAnchorJson: Value(_object.readerAnchorJson),
      durChapterTime: Value(_object.durChapterTime),
      progressTime: Value(_object.progressTime),
      wordCount: Value(_object.wordCount),
      wordCountInt: Value(_object.wordCountInt),
      shelfStatus: Value(_object.shelfStatus),
      shelfStatusLocked: Value(_object.shelfStatusLocked),
      metadataEnrichedAt: Value(_object.metadataEnrichedAt),
      canUpdate: Value(_object.canUpdate),
      order: Value(_object.order),
      originOrder: Value(_object.originOrder),
      variable: Value(_object.variable),
      readConfig: Value(_object.readConfig),
      syncTime: Value(_object.syncTime),
      isInBookshelf: Value(_object.isInBookshelf),
      fileFingerprint: Value(_object.fileFingerprint),
    ).toColumns(false);
  }
}

extension BookToInsertable on Book {
  _$BookInsertable toInsertable() {
    return _$BookInsertable(this);
  }
}

class $ChaptersTable extends Chapters
    with TableInfo<$ChaptersTable, BookChapter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isVolumeMeta = const VerificationMeta(
    'isVolume',
  );
  @override
  late final GeneratedColumn<bool> isVolume = GeneratedColumn<bool>(
    'isVolume',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("isVolume" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<String, String> baseUrl =
      GeneratedColumn<String>(
        'baseUrl',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<String>($ChaptersTable.$converterbaseUrl);
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'bookUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _indexMeta = const VerificationMeta('index');
  @override
  late final GeneratedColumn<int> index = GeneratedColumn<int>(
    'index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isVipMeta = const VerificationMeta('isVip');
  @override
  late final GeneratedColumn<bool> isVip = GeneratedColumn<bool>(
    'isVip',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("isVip" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isPayMeta = const VerificationMeta('isPay');
  @override
  late final GeneratedColumn<bool> isPay = GeneratedColumn<bool>(
    'isPay',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("isPay" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _resourceUrlMeta = const VerificationMeta(
    'resourceUrl',
  );
  @override
  late final GeneratedColumn<String> resourceUrl = GeneratedColumn<String>(
    'resourceUrl',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wordCountMeta = const VerificationMeta(
    'wordCount',
  );
  @override
  late final GeneratedColumn<String> wordCount = GeneratedColumn<String>(
    'wordCount',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<int> start = GeneratedColumn<int>(
    'start',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endMeta = const VerificationMeta('end');
  @override
  late final GeneratedColumn<int> end = GeneratedColumn<int>(
    'end',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startFragmentIdMeta = const VerificationMeta(
    'startFragmentId',
  );
  @override
  late final GeneratedColumn<String> startFragmentId = GeneratedColumn<String>(
    'startFragmentId',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endFragmentIdMeta = const VerificationMeta(
    'endFragmentId',
  );
  @override
  late final GeneratedColumn<String> endFragmentId = GeneratedColumn<String>(
    'endFragmentId',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _variableMeta = const VerificationMeta(
    'variable',
  );
  @override
  late final GeneratedColumn<String> variable = GeneratedColumn<String>(
    'variable',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    url,
    title,
    isVolume,
    baseUrl,
    bookUrl,
    index,
    isVip,
    isPay,
    resourceUrl,
    tag,
    wordCount,
    start,
    end,
    startFragmentId,
    endFragmentId,
    variable,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapters';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookChapter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('isVolume')) {
      context.handle(
        _isVolumeMeta,
        isVolume.isAcceptableOrUnknown(data['isVolume']!, _isVolumeMeta),
      );
    }
    if (data.containsKey('bookUrl')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['bookUrl']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('index')) {
      context.handle(
        _indexMeta,
        index.isAcceptableOrUnknown(data['index']!, _indexMeta),
      );
    } else if (isInserting) {
      context.missing(_indexMeta);
    }
    if (data.containsKey('isVip')) {
      context.handle(
        _isVipMeta,
        isVip.isAcceptableOrUnknown(data['isVip']!, _isVipMeta),
      );
    }
    if (data.containsKey('isPay')) {
      context.handle(
        _isPayMeta,
        isPay.isAcceptableOrUnknown(data['isPay']!, _isPayMeta),
      );
    }
    if (data.containsKey('resourceUrl')) {
      context.handle(
        _resourceUrlMeta,
        resourceUrl.isAcceptableOrUnknown(
          data['resourceUrl']!,
          _resourceUrlMeta,
        ),
      );
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    }
    if (data.containsKey('wordCount')) {
      context.handle(
        _wordCountMeta,
        wordCount.isAcceptableOrUnknown(data['wordCount']!, _wordCountMeta),
      );
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    }
    if (data.containsKey('end')) {
      context.handle(
        _endMeta,
        end.isAcceptableOrUnknown(data['end']!, _endMeta),
      );
    }
    if (data.containsKey('startFragmentId')) {
      context.handle(
        _startFragmentIdMeta,
        startFragmentId.isAcceptableOrUnknown(
          data['startFragmentId']!,
          _startFragmentIdMeta,
        ),
      );
    }
    if (data.containsKey('endFragmentId')) {
      context.handle(
        _endFragmentIdMeta,
        endFragmentId.isAcceptableOrUnknown(
          data['endFragmentId']!,
          _endFragmentIdMeta,
        ),
      );
    }
    if (data.containsKey('variable')) {
      context.handle(
        _variableMeta,
        variable.isAcceptableOrUnknown(data['variable']!, _variableMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookUrl, url};
  @override
  BookChapter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookChapter(
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      isVolume: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isVolume'],
      )!,
      baseUrl: $ChaptersTable.$converterbaseUrl.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}baseUrl'],
        ),
      ),
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookUrl'],
      )!,
      index: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}index'],
      )!,
      isVip: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isVip'],
      )!,
      isPay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isPay'],
      )!,
      resourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resourceUrl'],
      ),
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      ),
      wordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wordCount'],
      ),
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start'],
      ),
      end: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end'],
      ),
      startFragmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}startFragmentId'],
      ),
      endFragmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}endFragmentId'],
      ),
      variable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variable'],
      ),
    );
  }

  @override
  $ChaptersTable createAlias(String alias) {
    return $ChaptersTable(attachedDatabase, alias);
  }

  static TypeConverter<String, String?> $converterbaseUrl =
      const EmptyStringConverter();
}

class ChaptersCompanion extends UpdateCompanion<BookChapter> {
  final Value<String> url;
  final Value<String> title;
  final Value<bool> isVolume;
  final Value<String> baseUrl;
  final Value<String> bookUrl;
  final Value<int> index;
  final Value<bool> isVip;
  final Value<bool> isPay;
  final Value<String?> resourceUrl;
  final Value<String?> tag;
  final Value<String?> wordCount;
  final Value<int?> start;
  final Value<int?> end;
  final Value<String?> startFragmentId;
  final Value<String?> endFragmentId;
  final Value<String?> variable;
  final Value<int> rowid;
  const ChaptersCompanion({
    this.url = const Value.absent(),
    this.title = const Value.absent(),
    this.isVolume = const Value.absent(),
    this.baseUrl = const Value.absent(),
    this.bookUrl = const Value.absent(),
    this.index = const Value.absent(),
    this.isVip = const Value.absent(),
    this.isPay = const Value.absent(),
    this.resourceUrl = const Value.absent(),
    this.tag = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.startFragmentId = const Value.absent(),
    this.endFragmentId = const Value.absent(),
    this.variable = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChaptersCompanion.insert({
    required String url,
    required String title,
    this.isVolume = const Value.absent(),
    this.baseUrl = const Value.absent(),
    required String bookUrl,
    required int index,
    this.isVip = const Value.absent(),
    this.isPay = const Value.absent(),
    this.resourceUrl = const Value.absent(),
    this.tag = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.startFragmentId = const Value.absent(),
    this.endFragmentId = const Value.absent(),
    this.variable = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : url = Value(url),
       title = Value(title),
       bookUrl = Value(bookUrl),
       index = Value(index);
  static Insertable<BookChapter> custom({
    Expression<String>? url,
    Expression<String>? title,
    Expression<bool>? isVolume,
    Expression<String>? baseUrl,
    Expression<String>? bookUrl,
    Expression<int>? index,
    Expression<bool>? isVip,
    Expression<bool>? isPay,
    Expression<String>? resourceUrl,
    Expression<String>? tag,
    Expression<String>? wordCount,
    Expression<int>? start,
    Expression<int>? end,
    Expression<String>? startFragmentId,
    Expression<String>? endFragmentId,
    Expression<String>? variable,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (url != null) 'url': url,
      if (title != null) 'title': title,
      if (isVolume != null) 'isVolume': isVolume,
      if (baseUrl != null) 'baseUrl': baseUrl,
      if (bookUrl != null) 'bookUrl': bookUrl,
      if (index != null) 'index': index,
      if (isVip != null) 'isVip': isVip,
      if (isPay != null) 'isPay': isPay,
      if (resourceUrl != null) 'resourceUrl': resourceUrl,
      if (tag != null) 'tag': tag,
      if (wordCount != null) 'wordCount': wordCount,
      if (start != null) 'start': start,
      if (end != null) 'end': end,
      if (startFragmentId != null) 'startFragmentId': startFragmentId,
      if (endFragmentId != null) 'endFragmentId': endFragmentId,
      if (variable != null) 'variable': variable,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChaptersCompanion copyWith({
    Value<String>? url,
    Value<String>? title,
    Value<bool>? isVolume,
    Value<String>? baseUrl,
    Value<String>? bookUrl,
    Value<int>? index,
    Value<bool>? isVip,
    Value<bool>? isPay,
    Value<String?>? resourceUrl,
    Value<String?>? tag,
    Value<String?>? wordCount,
    Value<int?>? start,
    Value<int?>? end,
    Value<String?>? startFragmentId,
    Value<String?>? endFragmentId,
    Value<String?>? variable,
    Value<int>? rowid,
  }) {
    return ChaptersCompanion(
      url: url ?? this.url,
      title: title ?? this.title,
      isVolume: isVolume ?? this.isVolume,
      baseUrl: baseUrl ?? this.baseUrl,
      bookUrl: bookUrl ?? this.bookUrl,
      index: index ?? this.index,
      isVip: isVip ?? this.isVip,
      isPay: isPay ?? this.isPay,
      resourceUrl: resourceUrl ?? this.resourceUrl,
      tag: tag ?? this.tag,
      wordCount: wordCount ?? this.wordCount,
      start: start ?? this.start,
      end: end ?? this.end,
      startFragmentId: startFragmentId ?? this.startFragmentId,
      endFragmentId: endFragmentId ?? this.endFragmentId,
      variable: variable ?? this.variable,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (isVolume.present) {
      map['isVolume'] = Variable<bool>(isVolume.value);
    }
    if (baseUrl.present) {
      map['baseUrl'] = Variable<String>(
        $ChaptersTable.$converterbaseUrl.toSql(baseUrl.value),
      );
    }
    if (bookUrl.present) {
      map['bookUrl'] = Variable<String>(bookUrl.value);
    }
    if (index.present) {
      map['index'] = Variable<int>(index.value);
    }
    if (isVip.present) {
      map['isVip'] = Variable<bool>(isVip.value);
    }
    if (isPay.present) {
      map['isPay'] = Variable<bool>(isPay.value);
    }
    if (resourceUrl.present) {
      map['resourceUrl'] = Variable<String>(resourceUrl.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (wordCount.present) {
      map['wordCount'] = Variable<String>(wordCount.value);
    }
    if (start.present) {
      map['start'] = Variable<int>(start.value);
    }
    if (end.present) {
      map['end'] = Variable<int>(end.value);
    }
    if (startFragmentId.present) {
      map['startFragmentId'] = Variable<String>(startFragmentId.value);
    }
    if (endFragmentId.present) {
      map['endFragmentId'] = Variable<String>(endFragmentId.value);
    }
    if (variable.present) {
      map['variable'] = Variable<String>(variable.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChaptersCompanion(')
          ..write('url: $url, ')
          ..write('title: $title, ')
          ..write('isVolume: $isVolume, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('index: $index, ')
          ..write('isVip: $isVip, ')
          ..write('isPay: $isPay, ')
          ..write('resourceUrl: $resourceUrl, ')
          ..write('tag: $tag, ')
          ..write('wordCount: $wordCount, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('startFragmentId: $startFragmentId, ')
          ..write('endFragmentId: $endFragmentId, ')
          ..write('variable: $variable, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class _$BookChapterInsertable implements Insertable<BookChapter> {
  BookChapter _object;
  _$BookChapterInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return ChaptersCompanion(
      url: Value(_object.url),
      title: Value(_object.title),
      isVolume: Value(_object.isVolume),
      baseUrl: Value(_object.baseUrl),
      bookUrl: Value(_object.bookUrl),
      index: Value(_object.index),
      isVip: Value(_object.isVip),
      isPay: Value(_object.isPay),
      resourceUrl: Value(_object.resourceUrl),
      tag: Value(_object.tag),
      wordCount: Value(_object.wordCount),
      start: Value(_object.start),
      end: Value(_object.end),
      startFragmentId: Value(_object.startFragmentId),
      endFragmentId: Value(_object.endFragmentId),
      variable: Value(_object.variable),
    ).toColumns(false);
  }
}

extension BookChapterToInsertable on BookChapter {
  _$BookChapterInsertable toInsertable() {
    return _$BookChapterInsertable(this);
  }
}

class $ReaderChapterContentsTable extends ReaderChapterContents
    with TableInfo<$ReaderChapterContentsTable, ReaderChapterContent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReaderChapterContentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _contentKeyMeta = const VerificationMeta(
    'contentKey',
  );
  @override
  late final GeneratedColumn<String> contentKey = GeneratedColumn<String>(
    'contentKey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'bookUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterUrlMeta = const VerificationMeta(
    'chapterUrl',
  );
  @override
  late final GeneratedColumn<String> chapterUrl = GeneratedColumn<String>(
    'chapterUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIndexMeta = const VerificationMeta(
    'chapterIndex',
  );
  @override
  late final GeneratedColumn<int> chapterIndex = GeneratedColumn<int>(
    'chapterIndex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<int> status = GeneratedColumn<int>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _failureMessageMeta = const VerificationMeta(
    'failureMessage',
  );
  @override
  late final GeneratedColumn<String> failureMessage = GeneratedColumn<String>(
    'failureMessage',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updatedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    contentKey,
    origin,
    bookUrl,
    chapterUrl,
    chapterIndex,
    content,
    status,
    failureMessage,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reader_chapter_contents';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReaderChapterContent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('contentKey')) {
      context.handle(
        _contentKeyMeta,
        contentKey.isAcceptableOrUnknown(data['contentKey']!, _contentKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_contentKeyMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('bookUrl')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['bookUrl']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('chapterUrl')) {
      context.handle(
        _chapterUrlMeta,
        chapterUrl.isAcceptableOrUnknown(data['chapterUrl']!, _chapterUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterUrlMeta);
    }
    if (data.containsKey('chapterIndex')) {
      context.handle(
        _chapterIndexMeta,
        chapterIndex.isAcceptableOrUnknown(
          data['chapterIndex']!,
          _chapterIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chapterIndexMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('failureMessage')) {
      context.handle(
        _failureMessageMeta,
        failureMessage.isAcceptableOrUnknown(
          data['failureMessage']!,
          _failureMessageMeta,
        ),
      );
    }
    if (data.containsKey('updatedAt')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updatedAt']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {contentKey};
  @override
  ReaderChapterContent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReaderChapterContent(
      contentKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contentKey'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookUrl'],
      )!,
      chapterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapterUrl'],
      )!,
      chapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapterIndex'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status'],
      )!,
      failureMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}failureMessage'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updatedAt'],
      )!,
    );
  }

  @override
  $ReaderChapterContentsTable createAlias(String alias) {
    return $ReaderChapterContentsTable(attachedDatabase, alias);
  }
}

class ReaderChapterContent extends DataClass
    implements Insertable<ReaderChapterContent> {
  final String contentKey;
  final String origin;
  final String bookUrl;
  final String chapterUrl;
  final int chapterIndex;
  final String? content;
  final int status;
  final String? failureMessage;
  final int updatedAt;
  const ReaderChapterContent({
    required this.contentKey,
    required this.origin,
    required this.bookUrl,
    required this.chapterUrl,
    required this.chapterIndex,
    this.content,
    required this.status,
    this.failureMessage,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['contentKey'] = Variable<String>(contentKey);
    map['origin'] = Variable<String>(origin);
    map['bookUrl'] = Variable<String>(bookUrl);
    map['chapterUrl'] = Variable<String>(chapterUrl);
    map['chapterIndex'] = Variable<int>(chapterIndex);
    if (!nullToAbsent || content != null) {
      map['content'] = Variable<String>(content);
    }
    map['status'] = Variable<int>(status);
    if (!nullToAbsent || failureMessage != null) {
      map['failureMessage'] = Variable<String>(failureMessage);
    }
    map['updatedAt'] = Variable<int>(updatedAt);
    return map;
  }

  ReaderChapterContentsCompanion toCompanion(bool nullToAbsent) {
    return ReaderChapterContentsCompanion(
      contentKey: Value(contentKey),
      origin: Value(origin),
      bookUrl: Value(bookUrl),
      chapterUrl: Value(chapterUrl),
      chapterIndex: Value(chapterIndex),
      content: content == null && nullToAbsent
          ? const Value.absent()
          : Value(content),
      status: Value(status),
      failureMessage: failureMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(failureMessage),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReaderChapterContent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReaderChapterContent(
      contentKey: serializer.fromJson<String>(json['contentKey']),
      origin: serializer.fromJson<String>(json['origin']),
      bookUrl: serializer.fromJson<String>(json['bookUrl']),
      chapterUrl: serializer.fromJson<String>(json['chapterUrl']),
      chapterIndex: serializer.fromJson<int>(json['chapterIndex']),
      content: serializer.fromJson<String?>(json['content']),
      status: serializer.fromJson<int>(json['status']),
      failureMessage: serializer.fromJson<String?>(json['failureMessage']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'contentKey': serializer.toJson<String>(contentKey),
      'origin': serializer.toJson<String>(origin),
      'bookUrl': serializer.toJson<String>(bookUrl),
      'chapterUrl': serializer.toJson<String>(chapterUrl),
      'chapterIndex': serializer.toJson<int>(chapterIndex),
      'content': serializer.toJson<String?>(content),
      'status': serializer.toJson<int>(status),
      'failureMessage': serializer.toJson<String?>(failureMessage),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  ReaderChapterContent copyWith({
    String? contentKey,
    String? origin,
    String? bookUrl,
    String? chapterUrl,
    int? chapterIndex,
    Value<String?> content = const Value.absent(),
    int? status,
    Value<String?> failureMessage = const Value.absent(),
    int? updatedAt,
  }) => ReaderChapterContent(
    contentKey: contentKey ?? this.contentKey,
    origin: origin ?? this.origin,
    bookUrl: bookUrl ?? this.bookUrl,
    chapterUrl: chapterUrl ?? this.chapterUrl,
    chapterIndex: chapterIndex ?? this.chapterIndex,
    content: content.present ? content.value : this.content,
    status: status ?? this.status,
    failureMessage: failureMessage.present
        ? failureMessage.value
        : this.failureMessage,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReaderChapterContent copyWithCompanion(ReaderChapterContentsCompanion data) {
    return ReaderChapterContent(
      contentKey: data.contentKey.present
          ? data.contentKey.value
          : this.contentKey,
      origin: data.origin.present ? data.origin.value : this.origin,
      bookUrl: data.bookUrl.present ? data.bookUrl.value : this.bookUrl,
      chapterUrl: data.chapterUrl.present
          ? data.chapterUrl.value
          : this.chapterUrl,
      chapterIndex: data.chapterIndex.present
          ? data.chapterIndex.value
          : this.chapterIndex,
      content: data.content.present ? data.content.value : this.content,
      status: data.status.present ? data.status.value : this.status,
      failureMessage: data.failureMessage.present
          ? data.failureMessage.value
          : this.failureMessage,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReaderChapterContent(')
          ..write('contentKey: $contentKey, ')
          ..write('origin: $origin, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('content: $content, ')
          ..write('status: $status, ')
          ..write('failureMessage: $failureMessage, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    contentKey,
    origin,
    bookUrl,
    chapterUrl,
    chapterIndex,
    content,
    status,
    failureMessage,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReaderChapterContent &&
          other.contentKey == this.contentKey &&
          other.origin == this.origin &&
          other.bookUrl == this.bookUrl &&
          other.chapterUrl == this.chapterUrl &&
          other.chapterIndex == this.chapterIndex &&
          other.content == this.content &&
          other.status == this.status &&
          other.failureMessage == this.failureMessage &&
          other.updatedAt == this.updatedAt);
}

class ReaderChapterContentsCompanion
    extends UpdateCompanion<ReaderChapterContent> {
  final Value<String> contentKey;
  final Value<String> origin;
  final Value<String> bookUrl;
  final Value<String> chapterUrl;
  final Value<int> chapterIndex;
  final Value<String?> content;
  final Value<int> status;
  final Value<String?> failureMessage;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ReaderChapterContentsCompanion({
    this.contentKey = const Value.absent(),
    this.origin = const Value.absent(),
    this.bookUrl = const Value.absent(),
    this.chapterUrl = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.content = const Value.absent(),
    this.status = const Value.absent(),
    this.failureMessage = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReaderChapterContentsCompanion.insert({
    required String contentKey,
    required String origin,
    required String bookUrl,
    required String chapterUrl,
    required int chapterIndex,
    this.content = const Value.absent(),
    this.status = const Value.absent(),
    this.failureMessage = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : contentKey = Value(contentKey),
       origin = Value(origin),
       bookUrl = Value(bookUrl),
       chapterUrl = Value(chapterUrl),
       chapterIndex = Value(chapterIndex),
       updatedAt = Value(updatedAt);
  static Insertable<ReaderChapterContent> custom({
    Expression<String>? contentKey,
    Expression<String>? origin,
    Expression<String>? bookUrl,
    Expression<String>? chapterUrl,
    Expression<int>? chapterIndex,
    Expression<String>? content,
    Expression<int>? status,
    Expression<String>? failureMessage,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (contentKey != null) 'contentKey': contentKey,
      if (origin != null) 'origin': origin,
      if (bookUrl != null) 'bookUrl': bookUrl,
      if (chapterUrl != null) 'chapterUrl': chapterUrl,
      if (chapterIndex != null) 'chapterIndex': chapterIndex,
      if (content != null) 'content': content,
      if (status != null) 'status': status,
      if (failureMessage != null) 'failureMessage': failureMessage,
      if (updatedAt != null) 'updatedAt': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReaderChapterContentsCompanion copyWith({
    Value<String>? contentKey,
    Value<String>? origin,
    Value<String>? bookUrl,
    Value<String>? chapterUrl,
    Value<int>? chapterIndex,
    Value<String?>? content,
    Value<int>? status,
    Value<String?>? failureMessage,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return ReaderChapterContentsCompanion(
      contentKey: contentKey ?? this.contentKey,
      origin: origin ?? this.origin,
      bookUrl: bookUrl ?? this.bookUrl,
      chapterUrl: chapterUrl ?? this.chapterUrl,
      chapterIndex: chapterIndex ?? this.chapterIndex,
      content: content ?? this.content,
      status: status ?? this.status,
      failureMessage: failureMessage ?? this.failureMessage,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (contentKey.present) {
      map['contentKey'] = Variable<String>(contentKey.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (bookUrl.present) {
      map['bookUrl'] = Variable<String>(bookUrl.value);
    }
    if (chapterUrl.present) {
      map['chapterUrl'] = Variable<String>(chapterUrl.value);
    }
    if (chapterIndex.present) {
      map['chapterIndex'] = Variable<int>(chapterIndex.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(status.value);
    }
    if (failureMessage.present) {
      map['failureMessage'] = Variable<String>(failureMessage.value);
    }
    if (updatedAt.present) {
      map['updatedAt'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReaderChapterContentsCompanion(')
          ..write('contentKey: $contentKey, ')
          ..write('origin: $origin, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('content: $content, ')
          ..write('status: $status, ')
          ..write('failureMessage: $failureMessage, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookSourcesTable extends BookSources
    with TableInfo<$BookSourcesTable, BookSource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookSourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookSourceUrlMeta = const VerificationMeta(
    'bookSourceUrl',
  );
  @override
  late final GeneratedColumn<String> bookSourceUrl = GeneratedColumn<String>(
    'bookSourceUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookSourceNameMeta = const VerificationMeta(
    'bookSourceName',
  );
  @override
  late final GeneratedColumn<String> bookSourceName = GeneratedColumn<String>(
    'bookSourceName',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookSourceTypeMeta = const VerificationMeta(
    'bookSourceType',
  );
  @override
  late final GeneratedColumn<int> bookSourceType = GeneratedColumn<int>(
    'bookSourceType',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bookSourceGroupMeta = const VerificationMeta(
    'bookSourceGroup',
  );
  @override
  late final GeneratedColumn<String> bookSourceGroup = GeneratedColumn<String>(
    'bookSourceGroup',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookSourceCommentMeta = const VerificationMeta(
    'bookSourceComment',
  );
  @override
  late final GeneratedColumn<String> bookSourceComment =
      GeneratedColumn<String>(
        'bookSourceComment',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _loginUrlMeta = const VerificationMeta(
    'loginUrl',
  );
  @override
  late final GeneratedColumn<String> loginUrl = GeneratedColumn<String>(
    'loginUrl',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loginUiMeta = const VerificationMeta(
    'loginUi',
  );
  @override
  late final GeneratedColumn<String> loginUi = GeneratedColumn<String>(
    'loginUi',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loginCheckJsMeta = const VerificationMeta(
    'loginCheckJs',
  );
  @override
  late final GeneratedColumn<String> loginCheckJs = GeneratedColumn<String>(
    'loginCheckJs',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverDecodeJsMeta = const VerificationMeta(
    'coverDecodeJs',
  );
  @override
  late final GeneratedColumn<String> coverDecodeJs = GeneratedColumn<String>(
    'coverDecodeJs',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookUrlPatternMeta = const VerificationMeta(
    'bookUrlPattern',
  );
  @override
  late final GeneratedColumn<String> bookUrlPattern = GeneratedColumn<String>(
    'bookUrlPattern',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _headerMeta = const VerificationMeta('header');
  @override
  late final GeneratedColumn<String> header = GeneratedColumn<String>(
    'header',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _variableCommentMeta = const VerificationMeta(
    'variableComment',
  );
  @override
  late final GeneratedColumn<String> variableComment = GeneratedColumn<String>(
    'variableComment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customOrderMeta = const VerificationMeta(
    'customOrder',
  );
  @override
  late final GeneratedColumn<int> customOrder = GeneratedColumn<int>(
    'customOrder',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<int> weight = GeneratedColumn<int>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _enabledExploreMeta = const VerificationMeta(
    'enabledExplore',
  );
  @override
  late final GeneratedColumn<bool> enabledExplore = GeneratedColumn<bool>(
    'enabledExplore',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabledExplore" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _enabledCookieJarMeta = const VerificationMeta(
    'enabledCookieJar',
  );
  @override
  late final GeneratedColumn<bool> enabledCookieJar = GeneratedColumn<bool>(
    'enabledCookieJar',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabledCookieJar" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _lastUpdateTimeMeta = const VerificationMeta(
    'lastUpdateTime',
  );
  @override
  late final GeneratedColumn<int> lastUpdateTime = GeneratedColumn<int>(
    'lastUpdateTime',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _respondTimeMeta = const VerificationMeta(
    'respondTime',
  );
  @override
  late final GeneratedColumn<int> respondTime = GeneratedColumn<int>(
    'respondTime',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(180000),
  );
  static const VerificationMeta _lastCheckTimeMeta = const VerificationMeta(
    'lastCheckTime',
  );
  @override
  late final GeneratedColumn<int> lastCheckTime = GeneratedColumn<int>(
    'lastCheckTime',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _jsLibMeta = const VerificationMeta('jsLib');
  @override
  late final GeneratedColumn<String> jsLib = GeneratedColumn<String>(
    'jsLib',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _concurrentRateMeta = const VerificationMeta(
    'concurrentRate',
  );
  @override
  late final GeneratedColumn<String> concurrentRate = GeneratedColumn<String>(
    'concurrentRate',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exploreUrlMeta = const VerificationMeta(
    'exploreUrl',
  );
  @override
  late final GeneratedColumn<String> exploreUrl = GeneratedColumn<String>(
    'exploreUrl',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exploreScreenMeta = const VerificationMeta(
    'exploreScreen',
  );
  @override
  late final GeneratedColumn<String> exploreScreen = GeneratedColumn<String>(
    'exploreScreen',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _searchUrlMeta = const VerificationMeta(
    'searchUrl',
  );
  @override
  late final GeneratedColumn<String> searchUrl = GeneratedColumn<String>(
    'searchUrl',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SearchRule?, String> ruleSearch =
      GeneratedColumn<String>(
        'ruleSearch',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<SearchRule?>($BookSourcesTable.$converterruleSearch);
  @override
  late final GeneratedColumnWithTypeConverter<ExploreRule?, String>
  ruleExplore = GeneratedColumn<String>(
    'ruleExplore',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<ExploreRule?>($BookSourcesTable.$converterruleExplore);
  @override
  late final GeneratedColumnWithTypeConverter<BookInfoRule?, String>
  ruleBookInfo = GeneratedColumn<String>(
    'ruleBookInfo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<BookInfoRule?>($BookSourcesTable.$converterruleBookInfo);
  @override
  late final GeneratedColumnWithTypeConverter<TocRule?, String> ruleToc =
      GeneratedColumn<String>(
        'ruleToc',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<TocRule?>($BookSourcesTable.$converterruleToc);
  @override
  late final GeneratedColumnWithTypeConverter<ContentRule?, String>
  ruleContent = GeneratedColumn<String>(
    'ruleContent',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<ContentRule?>($BookSourcesTable.$converterruleContent);
  @override
  late final GeneratedColumnWithTypeConverter<ReviewRule?, String> ruleReview =
      GeneratedColumn<String>(
        'ruleReview',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<ReviewRule?>($BookSourcesTable.$converterruleReview);
  @override
  List<GeneratedColumn> get $columns => [
    bookSourceUrl,
    bookSourceName,
    bookSourceType,
    bookSourceGroup,
    bookSourceComment,
    loginUrl,
    loginUi,
    loginCheckJs,
    coverDecodeJs,
    bookUrlPattern,
    header,
    variableComment,
    customOrder,
    weight,
    enabled,
    enabledExplore,
    enabledCookieJar,
    lastUpdateTime,
    respondTime,
    lastCheckTime,
    jsLib,
    concurrentRate,
    exploreUrl,
    exploreScreen,
    searchUrl,
    ruleSearch,
    ruleExplore,
    ruleBookInfo,
    ruleToc,
    ruleContent,
    ruleReview,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookSource> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bookSourceUrl')) {
      context.handle(
        _bookSourceUrlMeta,
        bookSourceUrl.isAcceptableOrUnknown(
          data['bookSourceUrl']!,
          _bookSourceUrlMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bookSourceUrlMeta);
    }
    if (data.containsKey('bookSourceName')) {
      context.handle(
        _bookSourceNameMeta,
        bookSourceName.isAcceptableOrUnknown(
          data['bookSourceName']!,
          _bookSourceNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bookSourceNameMeta);
    }
    if (data.containsKey('bookSourceType')) {
      context.handle(
        _bookSourceTypeMeta,
        bookSourceType.isAcceptableOrUnknown(
          data['bookSourceType']!,
          _bookSourceTypeMeta,
        ),
      );
    }
    if (data.containsKey('bookSourceGroup')) {
      context.handle(
        _bookSourceGroupMeta,
        bookSourceGroup.isAcceptableOrUnknown(
          data['bookSourceGroup']!,
          _bookSourceGroupMeta,
        ),
      );
    }
    if (data.containsKey('bookSourceComment')) {
      context.handle(
        _bookSourceCommentMeta,
        bookSourceComment.isAcceptableOrUnknown(
          data['bookSourceComment']!,
          _bookSourceCommentMeta,
        ),
      );
    }
    if (data.containsKey('loginUrl')) {
      context.handle(
        _loginUrlMeta,
        loginUrl.isAcceptableOrUnknown(data['loginUrl']!, _loginUrlMeta),
      );
    }
    if (data.containsKey('loginUi')) {
      context.handle(
        _loginUiMeta,
        loginUi.isAcceptableOrUnknown(data['loginUi']!, _loginUiMeta),
      );
    }
    if (data.containsKey('loginCheckJs')) {
      context.handle(
        _loginCheckJsMeta,
        loginCheckJs.isAcceptableOrUnknown(
          data['loginCheckJs']!,
          _loginCheckJsMeta,
        ),
      );
    }
    if (data.containsKey('coverDecodeJs')) {
      context.handle(
        _coverDecodeJsMeta,
        coverDecodeJs.isAcceptableOrUnknown(
          data['coverDecodeJs']!,
          _coverDecodeJsMeta,
        ),
      );
    }
    if (data.containsKey('bookUrlPattern')) {
      context.handle(
        _bookUrlPatternMeta,
        bookUrlPattern.isAcceptableOrUnknown(
          data['bookUrlPattern']!,
          _bookUrlPatternMeta,
        ),
      );
    }
    if (data.containsKey('header')) {
      context.handle(
        _headerMeta,
        header.isAcceptableOrUnknown(data['header']!, _headerMeta),
      );
    }
    if (data.containsKey('variableComment')) {
      context.handle(
        _variableCommentMeta,
        variableComment.isAcceptableOrUnknown(
          data['variableComment']!,
          _variableCommentMeta,
        ),
      );
    }
    if (data.containsKey('customOrder')) {
      context.handle(
        _customOrderMeta,
        customOrder.isAcceptableOrUnknown(
          data['customOrder']!,
          _customOrderMeta,
        ),
      );
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('enabledExplore')) {
      context.handle(
        _enabledExploreMeta,
        enabledExplore.isAcceptableOrUnknown(
          data['enabledExplore']!,
          _enabledExploreMeta,
        ),
      );
    }
    if (data.containsKey('enabledCookieJar')) {
      context.handle(
        _enabledCookieJarMeta,
        enabledCookieJar.isAcceptableOrUnknown(
          data['enabledCookieJar']!,
          _enabledCookieJarMeta,
        ),
      );
    }
    if (data.containsKey('lastUpdateTime')) {
      context.handle(
        _lastUpdateTimeMeta,
        lastUpdateTime.isAcceptableOrUnknown(
          data['lastUpdateTime']!,
          _lastUpdateTimeMeta,
        ),
      );
    }
    if (data.containsKey('respondTime')) {
      context.handle(
        _respondTimeMeta,
        respondTime.isAcceptableOrUnknown(
          data['respondTime']!,
          _respondTimeMeta,
        ),
      );
    }
    if (data.containsKey('lastCheckTime')) {
      context.handle(
        _lastCheckTimeMeta,
        lastCheckTime.isAcceptableOrUnknown(
          data['lastCheckTime']!,
          _lastCheckTimeMeta,
        ),
      );
    }
    if (data.containsKey('jsLib')) {
      context.handle(
        _jsLibMeta,
        jsLib.isAcceptableOrUnknown(data['jsLib']!, _jsLibMeta),
      );
    }
    if (data.containsKey('concurrentRate')) {
      context.handle(
        _concurrentRateMeta,
        concurrentRate.isAcceptableOrUnknown(
          data['concurrentRate']!,
          _concurrentRateMeta,
        ),
      );
    }
    if (data.containsKey('exploreUrl')) {
      context.handle(
        _exploreUrlMeta,
        exploreUrl.isAcceptableOrUnknown(data['exploreUrl']!, _exploreUrlMeta),
      );
    }
    if (data.containsKey('exploreScreen')) {
      context.handle(
        _exploreScreenMeta,
        exploreScreen.isAcceptableOrUnknown(
          data['exploreScreen']!,
          _exploreScreenMeta,
        ),
      );
    }
    if (data.containsKey('searchUrl')) {
      context.handle(
        _searchUrlMeta,
        searchUrl.isAcceptableOrUnknown(data['searchUrl']!, _searchUrlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookSourceUrl};
  @override
  BookSource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookSource(
      bookSourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookSourceUrl'],
      )!,
      bookSourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookSourceName'],
      )!,
      bookSourceGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookSourceGroup'],
      ),
      bookSourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bookSourceType'],
      )!,
      bookUrlPattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookUrlPattern'],
      ),
      customOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}customOrder'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      enabledExplore: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabledExplore'],
      )!,
      jsLib: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jsLib'],
      ),
      enabledCookieJar: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabledCookieJar'],
      )!,
      concurrentRate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concurrentRate'],
      ),
      header: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}header'],
      ),
      loginUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loginUrl'],
      ),
      loginUi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loginUi'],
      ),
      loginCheckJs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loginCheckJs'],
      ),
      coverDecodeJs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coverDecodeJs'],
      ),
      bookSourceComment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookSourceComment'],
      ),
      variableComment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variableComment'],
      ),
      lastUpdateTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lastUpdateTime'],
      )!,
      respondTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}respondTime'],
      )!,
      lastCheckTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lastCheckTime'],
      )!,
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weight'],
      )!,
      exploreUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exploreUrl'],
      ),
      exploreScreen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exploreScreen'],
      ),
      ruleExplore: $BookSourcesTable.$converterruleExplore.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ruleExplore'],
        ),
      ),
      searchUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}searchUrl'],
      ),
      ruleSearch: $BookSourcesTable.$converterruleSearch.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ruleSearch'],
        ),
      ),
      ruleBookInfo: $BookSourcesTable.$converterruleBookInfo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ruleBookInfo'],
        ),
      ),
      ruleToc: $BookSourcesTable.$converterruleToc.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ruleToc'],
        ),
      ),
      ruleContent: $BookSourcesTable.$converterruleContent.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ruleContent'],
        ),
      ),
      ruleReview: $BookSourcesTable.$converterruleReview.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ruleReview'],
        ),
      ),
    );
  }

  @override
  $BookSourcesTable createAlias(String alias) {
    return $BookSourcesTable(attachedDatabase, alias);
  }

  static TypeConverter<SearchRule?, String?> $converterruleSearch =
      const SearchRuleConverter();
  static TypeConverter<ExploreRule?, String?> $converterruleExplore =
      const ExploreRuleConverter();
  static TypeConverter<BookInfoRule?, String?> $converterruleBookInfo =
      const BookInfoRuleConverter();
  static TypeConverter<TocRule?, String?> $converterruleToc =
      const TocRuleConverter();
  static TypeConverter<ContentRule?, String?> $converterruleContent =
      const ContentRuleConverter();
  static TypeConverter<ReviewRule?, String?> $converterruleReview =
      const ReviewRuleConverter();
}

class BookSourcesCompanion extends UpdateCompanion<BookSource> {
  final Value<String> bookSourceUrl;
  final Value<String> bookSourceName;
  final Value<int> bookSourceType;
  final Value<String?> bookSourceGroup;
  final Value<String?> bookSourceComment;
  final Value<String?> loginUrl;
  final Value<String?> loginUi;
  final Value<String?> loginCheckJs;
  final Value<String?> coverDecodeJs;
  final Value<String?> bookUrlPattern;
  final Value<String?> header;
  final Value<String?> variableComment;
  final Value<int> customOrder;
  final Value<int> weight;
  final Value<bool> enabled;
  final Value<bool> enabledExplore;
  final Value<bool> enabledCookieJar;
  final Value<int> lastUpdateTime;
  final Value<int> respondTime;
  final Value<int> lastCheckTime;
  final Value<String?> jsLib;
  final Value<String?> concurrentRate;
  final Value<String?> exploreUrl;
  final Value<String?> exploreScreen;
  final Value<String?> searchUrl;
  final Value<SearchRule?> ruleSearch;
  final Value<ExploreRule?> ruleExplore;
  final Value<BookInfoRule?> ruleBookInfo;
  final Value<TocRule?> ruleToc;
  final Value<ContentRule?> ruleContent;
  final Value<ReviewRule?> ruleReview;
  final Value<int> rowid;
  const BookSourcesCompanion({
    this.bookSourceUrl = const Value.absent(),
    this.bookSourceName = const Value.absent(),
    this.bookSourceType = const Value.absent(),
    this.bookSourceGroup = const Value.absent(),
    this.bookSourceComment = const Value.absent(),
    this.loginUrl = const Value.absent(),
    this.loginUi = const Value.absent(),
    this.loginCheckJs = const Value.absent(),
    this.coverDecodeJs = const Value.absent(),
    this.bookUrlPattern = const Value.absent(),
    this.header = const Value.absent(),
    this.variableComment = const Value.absent(),
    this.customOrder = const Value.absent(),
    this.weight = const Value.absent(),
    this.enabled = const Value.absent(),
    this.enabledExplore = const Value.absent(),
    this.enabledCookieJar = const Value.absent(),
    this.lastUpdateTime = const Value.absent(),
    this.respondTime = const Value.absent(),
    this.lastCheckTime = const Value.absent(),
    this.jsLib = const Value.absent(),
    this.concurrentRate = const Value.absent(),
    this.exploreUrl = const Value.absent(),
    this.exploreScreen = const Value.absent(),
    this.searchUrl = const Value.absent(),
    this.ruleSearch = const Value.absent(),
    this.ruleExplore = const Value.absent(),
    this.ruleBookInfo = const Value.absent(),
    this.ruleToc = const Value.absent(),
    this.ruleContent = const Value.absent(),
    this.ruleReview = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookSourcesCompanion.insert({
    required String bookSourceUrl,
    required String bookSourceName,
    this.bookSourceType = const Value.absent(),
    this.bookSourceGroup = const Value.absent(),
    this.bookSourceComment = const Value.absent(),
    this.loginUrl = const Value.absent(),
    this.loginUi = const Value.absent(),
    this.loginCheckJs = const Value.absent(),
    this.coverDecodeJs = const Value.absent(),
    this.bookUrlPattern = const Value.absent(),
    this.header = const Value.absent(),
    this.variableComment = const Value.absent(),
    this.customOrder = const Value.absent(),
    this.weight = const Value.absent(),
    this.enabled = const Value.absent(),
    this.enabledExplore = const Value.absent(),
    this.enabledCookieJar = const Value.absent(),
    this.lastUpdateTime = const Value.absent(),
    this.respondTime = const Value.absent(),
    this.lastCheckTime = const Value.absent(),
    this.jsLib = const Value.absent(),
    this.concurrentRate = const Value.absent(),
    this.exploreUrl = const Value.absent(),
    this.exploreScreen = const Value.absent(),
    this.searchUrl = const Value.absent(),
    this.ruleSearch = const Value.absent(),
    this.ruleExplore = const Value.absent(),
    this.ruleBookInfo = const Value.absent(),
    this.ruleToc = const Value.absent(),
    this.ruleContent = const Value.absent(),
    this.ruleReview = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookSourceUrl = Value(bookSourceUrl),
       bookSourceName = Value(bookSourceName);
  static Insertable<BookSource> custom({
    Expression<String>? bookSourceUrl,
    Expression<String>? bookSourceName,
    Expression<int>? bookSourceType,
    Expression<String>? bookSourceGroup,
    Expression<String>? bookSourceComment,
    Expression<String>? loginUrl,
    Expression<String>? loginUi,
    Expression<String>? loginCheckJs,
    Expression<String>? coverDecodeJs,
    Expression<String>? bookUrlPattern,
    Expression<String>? header,
    Expression<String>? variableComment,
    Expression<int>? customOrder,
    Expression<int>? weight,
    Expression<bool>? enabled,
    Expression<bool>? enabledExplore,
    Expression<bool>? enabledCookieJar,
    Expression<int>? lastUpdateTime,
    Expression<int>? respondTime,
    Expression<int>? lastCheckTime,
    Expression<String>? jsLib,
    Expression<String>? concurrentRate,
    Expression<String>? exploreUrl,
    Expression<String>? exploreScreen,
    Expression<String>? searchUrl,
    Expression<String>? ruleSearch,
    Expression<String>? ruleExplore,
    Expression<String>? ruleBookInfo,
    Expression<String>? ruleToc,
    Expression<String>? ruleContent,
    Expression<String>? ruleReview,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookSourceUrl != null) 'bookSourceUrl': bookSourceUrl,
      if (bookSourceName != null) 'bookSourceName': bookSourceName,
      if (bookSourceType != null) 'bookSourceType': bookSourceType,
      if (bookSourceGroup != null) 'bookSourceGroup': bookSourceGroup,
      if (bookSourceComment != null) 'bookSourceComment': bookSourceComment,
      if (loginUrl != null) 'loginUrl': loginUrl,
      if (loginUi != null) 'loginUi': loginUi,
      if (loginCheckJs != null) 'loginCheckJs': loginCheckJs,
      if (coverDecodeJs != null) 'coverDecodeJs': coverDecodeJs,
      if (bookUrlPattern != null) 'bookUrlPattern': bookUrlPattern,
      if (header != null) 'header': header,
      if (variableComment != null) 'variableComment': variableComment,
      if (customOrder != null) 'customOrder': customOrder,
      if (weight != null) 'weight': weight,
      if (enabled != null) 'enabled': enabled,
      if (enabledExplore != null) 'enabledExplore': enabledExplore,
      if (enabledCookieJar != null) 'enabledCookieJar': enabledCookieJar,
      if (lastUpdateTime != null) 'lastUpdateTime': lastUpdateTime,
      if (respondTime != null) 'respondTime': respondTime,
      if (lastCheckTime != null) 'lastCheckTime': lastCheckTime,
      if (jsLib != null) 'jsLib': jsLib,
      if (concurrentRate != null) 'concurrentRate': concurrentRate,
      if (exploreUrl != null) 'exploreUrl': exploreUrl,
      if (exploreScreen != null) 'exploreScreen': exploreScreen,
      if (searchUrl != null) 'searchUrl': searchUrl,
      if (ruleSearch != null) 'ruleSearch': ruleSearch,
      if (ruleExplore != null) 'ruleExplore': ruleExplore,
      if (ruleBookInfo != null) 'ruleBookInfo': ruleBookInfo,
      if (ruleToc != null) 'ruleToc': ruleToc,
      if (ruleContent != null) 'ruleContent': ruleContent,
      if (ruleReview != null) 'ruleReview': ruleReview,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookSourcesCompanion copyWith({
    Value<String>? bookSourceUrl,
    Value<String>? bookSourceName,
    Value<int>? bookSourceType,
    Value<String?>? bookSourceGroup,
    Value<String?>? bookSourceComment,
    Value<String?>? loginUrl,
    Value<String?>? loginUi,
    Value<String?>? loginCheckJs,
    Value<String?>? coverDecodeJs,
    Value<String?>? bookUrlPattern,
    Value<String?>? header,
    Value<String?>? variableComment,
    Value<int>? customOrder,
    Value<int>? weight,
    Value<bool>? enabled,
    Value<bool>? enabledExplore,
    Value<bool>? enabledCookieJar,
    Value<int>? lastUpdateTime,
    Value<int>? respondTime,
    Value<int>? lastCheckTime,
    Value<String?>? jsLib,
    Value<String?>? concurrentRate,
    Value<String?>? exploreUrl,
    Value<String?>? exploreScreen,
    Value<String?>? searchUrl,
    Value<SearchRule?>? ruleSearch,
    Value<ExploreRule?>? ruleExplore,
    Value<BookInfoRule?>? ruleBookInfo,
    Value<TocRule?>? ruleToc,
    Value<ContentRule?>? ruleContent,
    Value<ReviewRule?>? ruleReview,
    Value<int>? rowid,
  }) {
    return BookSourcesCompanion(
      bookSourceUrl: bookSourceUrl ?? this.bookSourceUrl,
      bookSourceName: bookSourceName ?? this.bookSourceName,
      bookSourceType: bookSourceType ?? this.bookSourceType,
      bookSourceGroup: bookSourceGroup ?? this.bookSourceGroup,
      bookSourceComment: bookSourceComment ?? this.bookSourceComment,
      loginUrl: loginUrl ?? this.loginUrl,
      loginUi: loginUi ?? this.loginUi,
      loginCheckJs: loginCheckJs ?? this.loginCheckJs,
      coverDecodeJs: coverDecodeJs ?? this.coverDecodeJs,
      bookUrlPattern: bookUrlPattern ?? this.bookUrlPattern,
      header: header ?? this.header,
      variableComment: variableComment ?? this.variableComment,
      customOrder: customOrder ?? this.customOrder,
      weight: weight ?? this.weight,
      enabled: enabled ?? this.enabled,
      enabledExplore: enabledExplore ?? this.enabledExplore,
      enabledCookieJar: enabledCookieJar ?? this.enabledCookieJar,
      lastUpdateTime: lastUpdateTime ?? this.lastUpdateTime,
      respondTime: respondTime ?? this.respondTime,
      lastCheckTime: lastCheckTime ?? this.lastCheckTime,
      jsLib: jsLib ?? this.jsLib,
      concurrentRate: concurrentRate ?? this.concurrentRate,
      exploreUrl: exploreUrl ?? this.exploreUrl,
      exploreScreen: exploreScreen ?? this.exploreScreen,
      searchUrl: searchUrl ?? this.searchUrl,
      ruleSearch: ruleSearch ?? this.ruleSearch,
      ruleExplore: ruleExplore ?? this.ruleExplore,
      ruleBookInfo: ruleBookInfo ?? this.ruleBookInfo,
      ruleToc: ruleToc ?? this.ruleToc,
      ruleContent: ruleContent ?? this.ruleContent,
      ruleReview: ruleReview ?? this.ruleReview,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookSourceUrl.present) {
      map['bookSourceUrl'] = Variable<String>(bookSourceUrl.value);
    }
    if (bookSourceName.present) {
      map['bookSourceName'] = Variable<String>(bookSourceName.value);
    }
    if (bookSourceType.present) {
      map['bookSourceType'] = Variable<int>(bookSourceType.value);
    }
    if (bookSourceGroup.present) {
      map['bookSourceGroup'] = Variable<String>(bookSourceGroup.value);
    }
    if (bookSourceComment.present) {
      map['bookSourceComment'] = Variable<String>(bookSourceComment.value);
    }
    if (loginUrl.present) {
      map['loginUrl'] = Variable<String>(loginUrl.value);
    }
    if (loginUi.present) {
      map['loginUi'] = Variable<String>(loginUi.value);
    }
    if (loginCheckJs.present) {
      map['loginCheckJs'] = Variable<String>(loginCheckJs.value);
    }
    if (coverDecodeJs.present) {
      map['coverDecodeJs'] = Variable<String>(coverDecodeJs.value);
    }
    if (bookUrlPattern.present) {
      map['bookUrlPattern'] = Variable<String>(bookUrlPattern.value);
    }
    if (header.present) {
      map['header'] = Variable<String>(header.value);
    }
    if (variableComment.present) {
      map['variableComment'] = Variable<String>(variableComment.value);
    }
    if (customOrder.present) {
      map['customOrder'] = Variable<int>(customOrder.value);
    }
    if (weight.present) {
      map['weight'] = Variable<int>(weight.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (enabledExplore.present) {
      map['enabledExplore'] = Variable<bool>(enabledExplore.value);
    }
    if (enabledCookieJar.present) {
      map['enabledCookieJar'] = Variable<bool>(enabledCookieJar.value);
    }
    if (lastUpdateTime.present) {
      map['lastUpdateTime'] = Variable<int>(lastUpdateTime.value);
    }
    if (respondTime.present) {
      map['respondTime'] = Variable<int>(respondTime.value);
    }
    if (lastCheckTime.present) {
      map['lastCheckTime'] = Variable<int>(lastCheckTime.value);
    }
    if (jsLib.present) {
      map['jsLib'] = Variable<String>(jsLib.value);
    }
    if (concurrentRate.present) {
      map['concurrentRate'] = Variable<String>(concurrentRate.value);
    }
    if (exploreUrl.present) {
      map['exploreUrl'] = Variable<String>(exploreUrl.value);
    }
    if (exploreScreen.present) {
      map['exploreScreen'] = Variable<String>(exploreScreen.value);
    }
    if (searchUrl.present) {
      map['searchUrl'] = Variable<String>(searchUrl.value);
    }
    if (ruleSearch.present) {
      map['ruleSearch'] = Variable<String>(
        $BookSourcesTable.$converterruleSearch.toSql(ruleSearch.value),
      );
    }
    if (ruleExplore.present) {
      map['ruleExplore'] = Variable<String>(
        $BookSourcesTable.$converterruleExplore.toSql(ruleExplore.value),
      );
    }
    if (ruleBookInfo.present) {
      map['ruleBookInfo'] = Variable<String>(
        $BookSourcesTable.$converterruleBookInfo.toSql(ruleBookInfo.value),
      );
    }
    if (ruleToc.present) {
      map['ruleToc'] = Variable<String>(
        $BookSourcesTable.$converterruleToc.toSql(ruleToc.value),
      );
    }
    if (ruleContent.present) {
      map['ruleContent'] = Variable<String>(
        $BookSourcesTable.$converterruleContent.toSql(ruleContent.value),
      );
    }
    if (ruleReview.present) {
      map['ruleReview'] = Variable<String>(
        $BookSourcesTable.$converterruleReview.toSql(ruleReview.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookSourcesCompanion(')
          ..write('bookSourceUrl: $bookSourceUrl, ')
          ..write('bookSourceName: $bookSourceName, ')
          ..write('bookSourceType: $bookSourceType, ')
          ..write('bookSourceGroup: $bookSourceGroup, ')
          ..write('bookSourceComment: $bookSourceComment, ')
          ..write('loginUrl: $loginUrl, ')
          ..write('loginUi: $loginUi, ')
          ..write('loginCheckJs: $loginCheckJs, ')
          ..write('coverDecodeJs: $coverDecodeJs, ')
          ..write('bookUrlPattern: $bookUrlPattern, ')
          ..write('header: $header, ')
          ..write('variableComment: $variableComment, ')
          ..write('customOrder: $customOrder, ')
          ..write('weight: $weight, ')
          ..write('enabled: $enabled, ')
          ..write('enabledExplore: $enabledExplore, ')
          ..write('enabledCookieJar: $enabledCookieJar, ')
          ..write('lastUpdateTime: $lastUpdateTime, ')
          ..write('respondTime: $respondTime, ')
          ..write('lastCheckTime: $lastCheckTime, ')
          ..write('jsLib: $jsLib, ')
          ..write('concurrentRate: $concurrentRate, ')
          ..write('exploreUrl: $exploreUrl, ')
          ..write('exploreScreen: $exploreScreen, ')
          ..write('searchUrl: $searchUrl, ')
          ..write('ruleSearch: $ruleSearch, ')
          ..write('ruleExplore: $ruleExplore, ')
          ..write('ruleBookInfo: $ruleBookInfo, ')
          ..write('ruleToc: $ruleToc, ')
          ..write('ruleContent: $ruleContent, ')
          ..write('ruleReview: $ruleReview, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class _$BookSourceInsertable implements Insertable<BookSource> {
  BookSource _object;
  _$BookSourceInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return BookSourcesCompanion(
      bookSourceUrl: Value(_object.bookSourceUrl),
      bookSourceName: Value(_object.bookSourceName),
      bookSourceType: Value(_object.bookSourceType),
      bookSourceGroup: Value(_object.bookSourceGroup),
      bookSourceComment: Value(_object.bookSourceComment),
      loginUrl: Value(_object.loginUrl),
      loginUi: Value(_object.loginUi),
      loginCheckJs: Value(_object.loginCheckJs),
      coverDecodeJs: Value(_object.coverDecodeJs),
      bookUrlPattern: Value(_object.bookUrlPattern),
      header: Value(_object.header),
      variableComment: Value(_object.variableComment),
      customOrder: Value(_object.customOrder),
      weight: Value(_object.weight),
      enabled: Value(_object.enabled),
      enabledExplore: Value(_object.enabledExplore),
      enabledCookieJar: Value(_object.enabledCookieJar),
      lastUpdateTime: Value(_object.lastUpdateTime),
      respondTime: Value(_object.respondTime),
      lastCheckTime: Value(_object.lastCheckTime),
      jsLib: Value(_object.jsLib),
      concurrentRate: Value(_object.concurrentRate),
      exploreUrl: Value(_object.exploreUrl),
      exploreScreen: Value(_object.exploreScreen),
      searchUrl: Value(_object.searchUrl),
      ruleSearch: Value(_object.ruleSearch),
      ruleExplore: Value(_object.ruleExplore),
      ruleBookInfo: Value(_object.ruleBookInfo),
      ruleToc: Value(_object.ruleToc),
      ruleContent: Value(_object.ruleContent),
      ruleReview: Value(_object.ruleReview),
    ).toColumns(false);
  }
}

extension BookSourceToInsertable on BookSource {
  _$BookSourceInsertable toInsertable() {
    return _$BookSourceInsertable(this);
  }
}

class $BookGroupsTable extends BookGroups
    with TableInfo<$BookGroupsTable, BookGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'groupId',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupNameMeta = const VerificationMeta(
    'groupName',
  );
  @override
  late final GeneratedColumn<String> groupName = GeneratedColumn<String>(
    'groupName',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderMeta = const VerificationMeta('order');
  @override
  late final GeneratedColumn<int> order = GeneratedColumn<int>(
    'order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _showMeta = const VerificationMeta('show');
  @override
  late final GeneratedColumn<bool> show = GeneratedColumn<bool>(
    'show',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _coverPathMeta = const VerificationMeta(
    'coverPath',
  );
  @override
  late final GeneratedColumn<String> coverPath = GeneratedColumn<String>(
    'coverPath',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enableRefreshMeta = const VerificationMeta(
    'enableRefresh',
  );
  @override
  late final GeneratedColumn<bool> enableRefresh = GeneratedColumn<bool>(
    'enableRefresh',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enableRefresh" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _bookSortMeta = const VerificationMeta(
    'bookSort',
  );
  @override
  late final GeneratedColumn<int> bookSort = GeneratedColumn<int>(
    'bookSort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
    'syncId',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    groupId,
    groupName,
    order,
    show,
    coverPath,
    enableRefresh,
    bookSort,
    syncId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookGroup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('groupId')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['groupId']!, _groupIdMeta),
      );
    }
    if (data.containsKey('groupName')) {
      context.handle(
        _groupNameMeta,
        groupName.isAcceptableOrUnknown(data['groupName']!, _groupNameMeta),
      );
    } else if (isInserting) {
      context.missing(_groupNameMeta);
    }
    if (data.containsKey('order')) {
      context.handle(
        _orderMeta,
        order.isAcceptableOrUnknown(data['order']!, _orderMeta),
      );
    }
    if (data.containsKey('show')) {
      context.handle(
        _showMeta,
        show.isAcceptableOrUnknown(data['show']!, _showMeta),
      );
    }
    if (data.containsKey('coverPath')) {
      context.handle(
        _coverPathMeta,
        coverPath.isAcceptableOrUnknown(data['coverPath']!, _coverPathMeta),
      );
    }
    if (data.containsKey('enableRefresh')) {
      context.handle(
        _enableRefreshMeta,
        enableRefresh.isAcceptableOrUnknown(
          data['enableRefresh']!,
          _enableRefreshMeta,
        ),
      );
    }
    if (data.containsKey('bookSort')) {
      context.handle(
        _bookSortMeta,
        bookSort.isAcceptableOrUnknown(data['bookSort']!, _bookSortMeta),
      );
    }
    if (data.containsKey('syncId')) {
      context.handle(
        _syncIdMeta,
        syncId.isAcceptableOrUnknown(data['syncId']!, _syncIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {groupId};
  @override
  BookGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookGroup(
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}groupId'],
      )!,
      groupName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}groupName'],
      )!,
      coverPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coverPath'],
      ),
      order: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order'],
      )!,
      enableRefresh: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enableRefresh'],
      )!,
      show: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show'],
      )!,
      bookSort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bookSort'],
      )!,
      syncId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}syncId'],
      ),
    );
  }

  @override
  $BookGroupsTable createAlias(String alias) {
    return $BookGroupsTable(attachedDatabase, alias);
  }
}

class BookGroupsCompanion extends UpdateCompanion<BookGroup> {
  final Value<int> groupId;
  final Value<String> groupName;
  final Value<int> order;
  final Value<bool> show;
  final Value<String?> coverPath;
  final Value<bool> enableRefresh;
  final Value<int> bookSort;
  final Value<String?> syncId;
  const BookGroupsCompanion({
    this.groupId = const Value.absent(),
    this.groupName = const Value.absent(),
    this.order = const Value.absent(),
    this.show = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.enableRefresh = const Value.absent(),
    this.bookSort = const Value.absent(),
    this.syncId = const Value.absent(),
  });
  BookGroupsCompanion.insert({
    this.groupId = const Value.absent(),
    required String groupName,
    this.order = const Value.absent(),
    this.show = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.enableRefresh = const Value.absent(),
    this.bookSort = const Value.absent(),
    this.syncId = const Value.absent(),
  }) : groupName = Value(groupName);
  static Insertable<BookGroup> custom({
    Expression<int>? groupId,
    Expression<String>? groupName,
    Expression<int>? order,
    Expression<bool>? show,
    Expression<String>? coverPath,
    Expression<bool>? enableRefresh,
    Expression<int>? bookSort,
    Expression<String>? syncId,
  }) {
    return RawValuesInsertable({
      if (groupId != null) 'groupId': groupId,
      if (groupName != null) 'groupName': groupName,
      if (order != null) 'order': order,
      if (show != null) 'show': show,
      if (coverPath != null) 'coverPath': coverPath,
      if (enableRefresh != null) 'enableRefresh': enableRefresh,
      if (bookSort != null) 'bookSort': bookSort,
      if (syncId != null) 'syncId': syncId,
    });
  }

  BookGroupsCompanion copyWith({
    Value<int>? groupId,
    Value<String>? groupName,
    Value<int>? order,
    Value<bool>? show,
    Value<String?>? coverPath,
    Value<bool>? enableRefresh,
    Value<int>? bookSort,
    Value<String?>? syncId,
  }) {
    return BookGroupsCompanion(
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      order: order ?? this.order,
      show: show ?? this.show,
      coverPath: coverPath ?? this.coverPath,
      enableRefresh: enableRefresh ?? this.enableRefresh,
      bookSort: bookSort ?? this.bookSort,
      syncId: syncId ?? this.syncId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (groupId.present) {
      map['groupId'] = Variable<int>(groupId.value);
    }
    if (groupName.present) {
      map['groupName'] = Variable<String>(groupName.value);
    }
    if (order.present) {
      map['order'] = Variable<int>(order.value);
    }
    if (show.present) {
      map['show'] = Variable<bool>(show.value);
    }
    if (coverPath.present) {
      map['coverPath'] = Variable<String>(coverPath.value);
    }
    if (enableRefresh.present) {
      map['enableRefresh'] = Variable<bool>(enableRefresh.value);
    }
    if (bookSort.present) {
      map['bookSort'] = Variable<int>(bookSort.value);
    }
    if (syncId.present) {
      map['syncId'] = Variable<String>(syncId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookGroupsCompanion(')
          ..write('groupId: $groupId, ')
          ..write('groupName: $groupName, ')
          ..write('order: $order, ')
          ..write('show: $show, ')
          ..write('coverPath: $coverPath, ')
          ..write('enableRefresh: $enableRefresh, ')
          ..write('bookSort: $bookSort, ')
          ..write('syncId: $syncId')
          ..write(')'))
        .toString();
  }
}

class _$BookGroupInsertable implements Insertable<BookGroup> {
  BookGroup _object;
  _$BookGroupInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return BookGroupsCompanion(
      groupId: Value(_object.groupId),
      groupName: Value(_object.groupName),
      order: Value(_object.order),
      show: Value(_object.show),
      coverPath: Value(_object.coverPath),
      enableRefresh: Value(_object.enableRefresh),
      bookSort: Value(_object.bookSort),
      syncId: Value(_object.syncId),
    ).toColumns(false);
  }
}

extension BookGroupToInsertable on BookGroup {
  _$BookGroupInsertable toInsertable() {
    return _$BookGroupInsertable(this);
  }
}

class $SearchHistoryTableTable extends SearchHistoryTable
    with TableInfo<$SearchHistoryTableTable, SearchHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SearchHistoryTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _keywordMeta = const VerificationMeta(
    'keyword',
  );
  @override
  late final GeneratedColumn<String> keyword = GeneratedColumn<String>(
    'keyword',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _searchTimeMeta = const VerificationMeta(
    'searchTime',
  );
  @override
  late final GeneratedColumn<int> searchTime = GeneratedColumn<int>(
    'searchTime',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, keyword, searchTime];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'search_history_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<SearchHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('keyword')) {
      context.handle(
        _keywordMeta,
        keyword.isAcceptableOrUnknown(data['keyword']!, _keywordMeta),
      );
    } else if (isInserting) {
      context.missing(_keywordMeta);
    }
    if (data.containsKey('searchTime')) {
      context.handle(
        _searchTimeMeta,
        searchTime.isAcceptableOrUnknown(data['searchTime']!, _searchTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_searchTimeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SearchHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SearchHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      keyword: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keyword'],
      )!,
      searchTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}searchTime'],
      )!,
    );
  }

  @override
  $SearchHistoryTableTable createAlias(String alias) {
    return $SearchHistoryTableTable(attachedDatabase, alias);
  }
}

class SearchHistoryRow extends DataClass
    implements Insertable<SearchHistoryRow> {
  final int id;
  final String keyword;
  final int searchTime;
  const SearchHistoryRow({
    required this.id,
    required this.keyword,
    required this.searchTime,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['keyword'] = Variable<String>(keyword);
    map['searchTime'] = Variable<int>(searchTime);
    return map;
  }

  SearchHistoryTableCompanion toCompanion(bool nullToAbsent) {
    return SearchHistoryTableCompanion(
      id: Value(id),
      keyword: Value(keyword),
      searchTime: Value(searchTime),
    );
  }

  factory SearchHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SearchHistoryRow(
      id: serializer.fromJson<int>(json['id']),
      keyword: serializer.fromJson<String>(json['keyword']),
      searchTime: serializer.fromJson<int>(json['searchTime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'keyword': serializer.toJson<String>(keyword),
      'searchTime': serializer.toJson<int>(searchTime),
    };
  }

  SearchHistoryRow copyWith({int? id, String? keyword, int? searchTime}) =>
      SearchHistoryRow(
        id: id ?? this.id,
        keyword: keyword ?? this.keyword,
        searchTime: searchTime ?? this.searchTime,
      );
  SearchHistoryRow copyWithCompanion(SearchHistoryTableCompanion data) {
    return SearchHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      keyword: data.keyword.present ? data.keyword.value : this.keyword,
      searchTime: data.searchTime.present
          ? data.searchTime.value
          : this.searchTime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SearchHistoryRow(')
          ..write('id: $id, ')
          ..write('keyword: $keyword, ')
          ..write('searchTime: $searchTime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, keyword, searchTime);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SearchHistoryRow &&
          other.id == this.id &&
          other.keyword == this.keyword &&
          other.searchTime == this.searchTime);
}

class SearchHistoryTableCompanion extends UpdateCompanion<SearchHistoryRow> {
  final Value<int> id;
  final Value<String> keyword;
  final Value<int> searchTime;
  const SearchHistoryTableCompanion({
    this.id = const Value.absent(),
    this.keyword = const Value.absent(),
    this.searchTime = const Value.absent(),
  });
  SearchHistoryTableCompanion.insert({
    this.id = const Value.absent(),
    required String keyword,
    required int searchTime,
  }) : keyword = Value(keyword),
       searchTime = Value(searchTime);
  static Insertable<SearchHistoryRow> custom({
    Expression<int>? id,
    Expression<String>? keyword,
    Expression<int>? searchTime,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (keyword != null) 'keyword': keyword,
      if (searchTime != null) 'searchTime': searchTime,
    });
  }

  SearchHistoryTableCompanion copyWith({
    Value<int>? id,
    Value<String>? keyword,
    Value<int>? searchTime,
  }) {
    return SearchHistoryTableCompanion(
      id: id ?? this.id,
      keyword: keyword ?? this.keyword,
      searchTime: searchTime ?? this.searchTime,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (keyword.present) {
      map['keyword'] = Variable<String>(keyword.value);
    }
    if (searchTime.present) {
      map['searchTime'] = Variable<int>(searchTime.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SearchHistoryTableCompanion(')
          ..write('id: $id, ')
          ..write('keyword: $keyword, ')
          ..write('searchTime: $searchTime')
          ..write(')'))
        .toString();
  }
}

class $ReplaceRulesTable extends ReplaceRules
    with TableInfo<$ReplaceRulesTable, ReplaceRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReplaceRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<String, String> name =
      GeneratedColumn<String>(
        'name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<String>($ReplaceRulesTable.$convertername);
  static const VerificationMeta _patternMeta = const VerificationMeta(
    'pattern',
  );
  @override
  late final GeneratedColumn<String> pattern = GeneratedColumn<String>(
    'pattern',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<String, String> replacement =
      GeneratedColumn<String>(
        'replacement',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<String>($ReplaceRulesTable.$converterreplacement);
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scopeTitleMeta = const VerificationMeta(
    'scopeTitle',
  );
  @override
  late final GeneratedColumn<bool> scopeTitle = GeneratedColumn<bool>(
    'scopeTitle',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("scopeTitle" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _scopeContentMeta = const VerificationMeta(
    'scopeContent',
  );
  @override
  late final GeneratedColumn<bool> scopeContent = GeneratedColumn<bool>(
    'scopeContent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("scopeContent" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _excludeScopeMeta = const VerificationMeta(
    'excludeScope',
  );
  @override
  late final GeneratedColumn<String> excludeScope = GeneratedColumn<String>(
    'excludeScope',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'isEnabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("isEnabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isRegexMeta = const VerificationMeta(
    'isRegex',
  );
  @override
  late final GeneratedColumn<bool> isRegex = GeneratedColumn<bool>(
    'isRegex',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("isRegex" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _timeoutMillisecondMeta =
      const VerificationMeta('timeoutMillisecond');
  @override
  late final GeneratedColumn<int> timeoutMillisecond = GeneratedColumn<int>(
    'timeoutMillisecond',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3000),
  );
  static const VerificationMeta _groupMeta = const VerificationMeta('group');
  @override
  late final GeneratedColumn<String> group = GeneratedColumn<String>(
    'group',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _orderMeta = const VerificationMeta('order');
  @override
  late final GeneratedColumn<int> order = GeneratedColumn<int>(
    'order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    pattern,
    replacement,
    scope,
    scopeTitle,
    scopeContent,
    excludeScope,
    isEnabled,
    isRegex,
    timeoutMillisecond,
    group,
    order,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'replace_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReplaceRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pattern')) {
      context.handle(
        _patternMeta,
        pattern.isAcceptableOrUnknown(data['pattern']!, _patternMeta),
      );
    } else if (isInserting) {
      context.missing(_patternMeta);
    }
    if (data.containsKey('scope')) {
      context.handle(
        _scopeMeta,
        scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta),
      );
    }
    if (data.containsKey('scopeTitle')) {
      context.handle(
        _scopeTitleMeta,
        scopeTitle.isAcceptableOrUnknown(data['scopeTitle']!, _scopeTitleMeta),
      );
    }
    if (data.containsKey('scopeContent')) {
      context.handle(
        _scopeContentMeta,
        scopeContent.isAcceptableOrUnknown(
          data['scopeContent']!,
          _scopeContentMeta,
        ),
      );
    }
    if (data.containsKey('excludeScope')) {
      context.handle(
        _excludeScopeMeta,
        excludeScope.isAcceptableOrUnknown(
          data['excludeScope']!,
          _excludeScopeMeta,
        ),
      );
    }
    if (data.containsKey('isEnabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['isEnabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('isRegex')) {
      context.handle(
        _isRegexMeta,
        isRegex.isAcceptableOrUnknown(data['isRegex']!, _isRegexMeta),
      );
    }
    if (data.containsKey('timeoutMillisecond')) {
      context.handle(
        _timeoutMillisecondMeta,
        timeoutMillisecond.isAcceptableOrUnknown(
          data['timeoutMillisecond']!,
          _timeoutMillisecondMeta,
        ),
      );
    }
    if (data.containsKey('group')) {
      context.handle(
        _groupMeta,
        group.isAcceptableOrUnknown(data['group']!, _groupMeta),
      );
    }
    if (data.containsKey('order')) {
      context.handle(
        _orderMeta,
        order.isAcceptableOrUnknown(data['order']!, _orderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReplaceRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReplaceRule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: $ReplaceRulesTable.$convertername.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}name'],
        ),
      ),
      group: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group'],
      ),
      pattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pattern'],
      )!,
      replacement: $ReplaceRulesTable.$converterreplacement.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}replacement'],
        ),
      ),
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      ),
      scopeTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}scopeTitle'],
      )!,
      scopeContent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}scopeContent'],
      )!,
      excludeScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}excludeScope'],
      ),
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isEnabled'],
      )!,
      isRegex: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isRegex'],
      )!,
      timeoutMillisecond: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timeoutMillisecond'],
      )!,
      order: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order'],
      )!,
    );
  }

  @override
  $ReplaceRulesTable createAlias(String alias) {
    return $ReplaceRulesTable(attachedDatabase, alias);
  }

  static TypeConverter<String, String?> $convertername =
      const EmptyStringConverter();
  static TypeConverter<String, String?> $converterreplacement =
      const EmptyStringConverter();
}

class ReplaceRulesCompanion extends UpdateCompanion<ReplaceRule> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> pattern;
  final Value<String> replacement;
  final Value<String?> scope;
  final Value<bool> scopeTitle;
  final Value<bool> scopeContent;
  final Value<String?> excludeScope;
  final Value<bool> isEnabled;
  final Value<bool> isRegex;
  final Value<int> timeoutMillisecond;
  final Value<String?> group;
  final Value<int> order;
  const ReplaceRulesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.pattern = const Value.absent(),
    this.replacement = const Value.absent(),
    this.scope = const Value.absent(),
    this.scopeTitle = const Value.absent(),
    this.scopeContent = const Value.absent(),
    this.excludeScope = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.isRegex = const Value.absent(),
    this.timeoutMillisecond = const Value.absent(),
    this.group = const Value.absent(),
    this.order = const Value.absent(),
  });
  ReplaceRulesCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    required String pattern,
    this.replacement = const Value.absent(),
    this.scope = const Value.absent(),
    this.scopeTitle = const Value.absent(),
    this.scopeContent = const Value.absent(),
    this.excludeScope = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.isRegex = const Value.absent(),
    this.timeoutMillisecond = const Value.absent(),
    this.group = const Value.absent(),
    this.order = const Value.absent(),
  }) : pattern = Value(pattern);
  static Insertable<ReplaceRule> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? pattern,
    Expression<String>? replacement,
    Expression<String>? scope,
    Expression<bool>? scopeTitle,
    Expression<bool>? scopeContent,
    Expression<String>? excludeScope,
    Expression<bool>? isEnabled,
    Expression<bool>? isRegex,
    Expression<int>? timeoutMillisecond,
    Expression<String>? group,
    Expression<int>? order,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (pattern != null) 'pattern': pattern,
      if (replacement != null) 'replacement': replacement,
      if (scope != null) 'scope': scope,
      if (scopeTitle != null) 'scopeTitle': scopeTitle,
      if (scopeContent != null) 'scopeContent': scopeContent,
      if (excludeScope != null) 'excludeScope': excludeScope,
      if (isEnabled != null) 'isEnabled': isEnabled,
      if (isRegex != null) 'isRegex': isRegex,
      if (timeoutMillisecond != null) 'timeoutMillisecond': timeoutMillisecond,
      if (group != null) 'group': group,
      if (order != null) 'order': order,
    });
  }

  ReplaceRulesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? pattern,
    Value<String>? replacement,
    Value<String?>? scope,
    Value<bool>? scopeTitle,
    Value<bool>? scopeContent,
    Value<String?>? excludeScope,
    Value<bool>? isEnabled,
    Value<bool>? isRegex,
    Value<int>? timeoutMillisecond,
    Value<String?>? group,
    Value<int>? order,
  }) {
    return ReplaceRulesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      pattern: pattern ?? this.pattern,
      replacement: replacement ?? this.replacement,
      scope: scope ?? this.scope,
      scopeTitle: scopeTitle ?? this.scopeTitle,
      scopeContent: scopeContent ?? this.scopeContent,
      excludeScope: excludeScope ?? this.excludeScope,
      isEnabled: isEnabled ?? this.isEnabled,
      isRegex: isRegex ?? this.isRegex,
      timeoutMillisecond: timeoutMillisecond ?? this.timeoutMillisecond,
      group: group ?? this.group,
      order: order ?? this.order,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(
        $ReplaceRulesTable.$convertername.toSql(name.value),
      );
    }
    if (pattern.present) {
      map['pattern'] = Variable<String>(pattern.value);
    }
    if (replacement.present) {
      map['replacement'] = Variable<String>(
        $ReplaceRulesTable.$converterreplacement.toSql(replacement.value),
      );
    }
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (scopeTitle.present) {
      map['scopeTitle'] = Variable<bool>(scopeTitle.value);
    }
    if (scopeContent.present) {
      map['scopeContent'] = Variable<bool>(scopeContent.value);
    }
    if (excludeScope.present) {
      map['excludeScope'] = Variable<String>(excludeScope.value);
    }
    if (isEnabled.present) {
      map['isEnabled'] = Variable<bool>(isEnabled.value);
    }
    if (isRegex.present) {
      map['isRegex'] = Variable<bool>(isRegex.value);
    }
    if (timeoutMillisecond.present) {
      map['timeoutMillisecond'] = Variable<int>(timeoutMillisecond.value);
    }
    if (group.present) {
      map['group'] = Variable<String>(group.value);
    }
    if (order.present) {
      map['order'] = Variable<int>(order.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReplaceRulesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('pattern: $pattern, ')
          ..write('replacement: $replacement, ')
          ..write('scope: $scope, ')
          ..write('scopeTitle: $scopeTitle, ')
          ..write('scopeContent: $scopeContent, ')
          ..write('excludeScope: $excludeScope, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('isRegex: $isRegex, ')
          ..write('timeoutMillisecond: $timeoutMillisecond, ')
          ..write('group: $group, ')
          ..write('order: $order')
          ..write(')'))
        .toString();
  }
}

class _$ReplaceRuleInsertable implements Insertable<ReplaceRule> {
  ReplaceRule _object;
  _$ReplaceRuleInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return ReplaceRulesCompanion(
      id: Value(_object.id),
      name: Value(_object.name),
      pattern: Value(_object.pattern),
      replacement: Value(_object.replacement),
      scope: Value(_object.scope),
      scopeTitle: Value(_object.scopeTitle),
      scopeContent: Value(_object.scopeContent),
      excludeScope: Value(_object.excludeScope),
      isEnabled: Value(_object.isEnabled),
      isRegex: Value(_object.isRegex),
      timeoutMillisecond: Value(_object.timeoutMillisecond),
      group: Value(_object.group),
      order: Value(_object.order),
    ).toColumns(false);
  }
}

extension ReplaceRuleToInsertable on ReplaceRule {
  _$ReplaceRuleInsertable toInsertable() {
    return _$ReplaceRuleInsertable(this);
  }
}

class $CookiesTable extends Cookies with TableInfo<$CookiesTable, Cookie> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CookiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cookieMeta = const VerificationMeta('cookie');
  @override
  late final GeneratedColumn<String> cookie = GeneratedColumn<String>(
    'cookie',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [url, cookie];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cookies';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cookie> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('cookie')) {
      context.handle(
        _cookieMeta,
        cookie.isAcceptableOrUnknown(data['cookie']!, _cookieMeta),
      );
    } else if (isInserting) {
      context.missing(_cookieMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {url};
  @override
  Cookie map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cookie(
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      cookie: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cookie'],
      )!,
    );
  }

  @override
  $CookiesTable createAlias(String alias) {
    return $CookiesTable(attachedDatabase, alias);
  }
}

class CookiesCompanion extends UpdateCompanion<Cookie> {
  final Value<String> url;
  final Value<String> cookie;
  final Value<int> rowid;
  const CookiesCompanion({
    this.url = const Value.absent(),
    this.cookie = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CookiesCompanion.insert({
    required String url,
    required String cookie,
    this.rowid = const Value.absent(),
  }) : url = Value(url),
       cookie = Value(cookie);
  static Insertable<Cookie> custom({
    Expression<String>? url,
    Expression<String>? cookie,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (url != null) 'url': url,
      if (cookie != null) 'cookie': cookie,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CookiesCompanion copyWith({
    Value<String>? url,
    Value<String>? cookie,
    Value<int>? rowid,
  }) {
    return CookiesCompanion(
      url: url ?? this.url,
      cookie: cookie ?? this.cookie,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (cookie.present) {
      map['cookie'] = Variable<String>(cookie.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CookiesCompanion(')
          ..write('url: $url, ')
          ..write('cookie: $cookie, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class _$CookieInsertable implements Insertable<Cookie> {
  Cookie _object;
  _$CookieInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return CookiesCompanion(
      url: Value(_object.url),
      cookie: Value(_object.cookie),
    ).toColumns(false);
  }
}

extension CookieToInsertable on Cookie {
  _$CookieInsertable toInsertable() {
    return _$CookieInsertable(this);
  }
}

class $ReadRecordsTable extends ReadRecords
    with TableInfo<$ReadRecordsTable, ReadRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _bookNameMeta = const VerificationMeta(
    'bookName',
  );
  @override
  late final GeneratedColumn<String> bookName = GeneratedColumn<String>(
    'bookName',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'deviceId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readTimeMeta = const VerificationMeta(
    'readTime',
  );
  @override
  late final GeneratedColumn<int> readTime = GeneratedColumn<int>(
    'readTime',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastReadMeta = const VerificationMeta(
    'lastRead',
  );
  @override
  late final GeneratedColumn<int> lastRead = GeneratedColumn<int>(
    'lastRead',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookName,
    deviceId,
    readTime,
    lastRead,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'read_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bookName')) {
      context.handle(
        _bookNameMeta,
        bookName.isAcceptableOrUnknown(data['bookName']!, _bookNameMeta),
      );
    } else if (isInserting) {
      context.missing(_bookNameMeta);
    }
    if (data.containsKey('deviceId')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['deviceId']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('readTime')) {
      context.handle(
        _readTimeMeta,
        readTime.isAcceptableOrUnknown(data['readTime']!, _readTimeMeta),
      );
    }
    if (data.containsKey('lastRead')) {
      context.handle(
        _lastReadMeta,
        lastRead.isAcceptableOrUnknown(data['lastRead']!, _lastReadMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deviceId'],
      )!,
      bookName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookName'],
      )!,
      readTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}readTime'],
      )!,
      lastRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lastRead'],
      )!,
    );
  }

  @override
  $ReadRecordsTable createAlias(String alias) {
    return $ReadRecordsTable(attachedDatabase, alias);
  }
}

class ReadRecordsCompanion extends UpdateCompanion<ReadRecord> {
  final Value<int> id;
  final Value<String> bookName;
  final Value<String> deviceId;
  final Value<int> readTime;
  final Value<int> lastRead;
  const ReadRecordsCompanion({
    this.id = const Value.absent(),
    this.bookName = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.readTime = const Value.absent(),
    this.lastRead = const Value.absent(),
  });
  ReadRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String bookName,
    required String deviceId,
    this.readTime = const Value.absent(),
    this.lastRead = const Value.absent(),
  }) : bookName = Value(bookName),
       deviceId = Value(deviceId);
  static Insertable<ReadRecord> custom({
    Expression<int>? id,
    Expression<String>? bookName,
    Expression<String>? deviceId,
    Expression<int>? readTime,
    Expression<int>? lastRead,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookName != null) 'bookName': bookName,
      if (deviceId != null) 'deviceId': deviceId,
      if (readTime != null) 'readTime': readTime,
      if (lastRead != null) 'lastRead': lastRead,
    });
  }

  ReadRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? bookName,
    Value<String>? deviceId,
    Value<int>? readTime,
    Value<int>? lastRead,
  }) {
    return ReadRecordsCompanion(
      id: id ?? this.id,
      bookName: bookName ?? this.bookName,
      deviceId: deviceId ?? this.deviceId,
      readTime: readTime ?? this.readTime,
      lastRead: lastRead ?? this.lastRead,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookName.present) {
      map['bookName'] = Variable<String>(bookName.value);
    }
    if (deviceId.present) {
      map['deviceId'] = Variable<String>(deviceId.value);
    }
    if (readTime.present) {
      map['readTime'] = Variable<int>(readTime.value);
    }
    if (lastRead.present) {
      map['lastRead'] = Variable<int>(lastRead.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadRecordsCompanion(')
          ..write('id: $id, ')
          ..write('bookName: $bookName, ')
          ..write('deviceId: $deviceId, ')
          ..write('readTime: $readTime, ')
          ..write('lastRead: $lastRead')
          ..write(')'))
        .toString();
  }
}

class _$ReadRecordInsertable implements Insertable<ReadRecord> {
  ReadRecord _object;
  _$ReadRecordInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return ReadRecordsCompanion(
      id: Value(_object.id),
      bookName: Value(_object.bookName),
      deviceId: Value(_object.deviceId),
      readTime: Value(_object.readTime),
      lastRead: Value(_object.lastRead),
    ).toColumns(false);
  }
}

extension ReadRecordToInsertable on ReadRecord {
  _$ReadRecordInsertable toInsertable() {
    return _$ReadRecordInsertable(this);
  }
}

class $ReadDaysTable extends ReadDays with TableInfo<$ReadDaysTable, ReadDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookNameMeta = const VerificationMeta(
    'bookName',
  );
  @override
  late final GeneratedColumn<String> bookName = GeneratedColumn<String>(
    'bookName',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [bookName, day, seconds];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'read_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadDay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bookName')) {
      context.handle(
        _bookNameMeta,
        bookName.isAcceptableOrUnknown(data['bookName']!, _bookNameMeta),
      );
    } else if (isInserting) {
      context.missing(_bookNameMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookName, day};
  @override
  ReadDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadDay(
      bookName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookName'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
    );
  }

  @override
  $ReadDaysTable createAlias(String alias) {
    return $ReadDaysTable(attachedDatabase, alias);
  }
}

class ReadDay extends DataClass implements Insertable<ReadDay> {
  final String bookName;
  final String day;
  final int seconds;
  const ReadDay({
    required this.bookName,
    required this.day,
    required this.seconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bookName'] = Variable<String>(bookName);
    map['day'] = Variable<String>(day);
    map['seconds'] = Variable<int>(seconds);
    return map;
  }

  ReadDaysCompanion toCompanion(bool nullToAbsent) {
    return ReadDaysCompanion(
      bookName: Value(bookName),
      day: Value(day),
      seconds: Value(seconds),
    );
  }

  factory ReadDay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadDay(
      bookName: serializer.fromJson<String>(json['bookName']),
      day: serializer.fromJson<String>(json['day']),
      seconds: serializer.fromJson<int>(json['seconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookName': serializer.toJson<String>(bookName),
      'day': serializer.toJson<String>(day),
      'seconds': serializer.toJson<int>(seconds),
    };
  }

  ReadDay copyWith({String? bookName, String? day, int? seconds}) => ReadDay(
    bookName: bookName ?? this.bookName,
    day: day ?? this.day,
    seconds: seconds ?? this.seconds,
  );
  ReadDay copyWithCompanion(ReadDaysCompanion data) {
    return ReadDay(
      bookName: data.bookName.present ? data.bookName.value : this.bookName,
      day: data.day.present ? data.day.value : this.day,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadDay(')
          ..write('bookName: $bookName, ')
          ..write('day: $day, ')
          ..write('seconds: $seconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bookName, day, seconds);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadDay &&
          other.bookName == this.bookName &&
          other.day == this.day &&
          other.seconds == this.seconds);
}

class ReadDaysCompanion extends UpdateCompanion<ReadDay> {
  final Value<String> bookName;
  final Value<String> day;
  final Value<int> seconds;
  final Value<int> rowid;
  const ReadDaysCompanion({
    this.bookName = const Value.absent(),
    this.day = const Value.absent(),
    this.seconds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadDaysCompanion.insert({
    required String bookName,
    required String day,
    this.seconds = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookName = Value(bookName),
       day = Value(day);
  static Insertable<ReadDay> custom({
    Expression<String>? bookName,
    Expression<String>? day,
    Expression<int>? seconds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookName != null) 'bookName': bookName,
      if (day != null) 'day': day,
      if (seconds != null) 'seconds': seconds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadDaysCompanion copyWith({
    Value<String>? bookName,
    Value<String>? day,
    Value<int>? seconds,
    Value<int>? rowid,
  }) {
    return ReadDaysCompanion(
      bookName: bookName ?? this.bookName,
      day: day ?? this.day,
      seconds: seconds ?? this.seconds,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookName.present) {
      map['bookName'] = Variable<String>(bookName.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadDaysCompanion(')
          ..write('bookName: $bookName, ')
          ..write('day: $day, ')
          ..write('seconds: $seconds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CacheTableTable extends CacheTable
    with TableInfo<$CacheTableTable, Cache> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CacheTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deadlineMeta = const VerificationMeta(
    'deadline',
  );
  @override
  late final GeneratedColumn<int> deadline = GeneratedColumn<int>(
    'deadline',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, deadline];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cache_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cache> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    }
    if (data.containsKey('deadline')) {
      context.handle(
        _deadlineMeta,
        deadline.isAcceptableOrUnknown(data['deadline']!, _deadlineMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Cache map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cache(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      ),
      deadline: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deadline'],
      )!,
    );
  }

  @override
  $CacheTableTable createAlias(String alias) {
    return $CacheTableTable(attachedDatabase, alias);
  }
}

class CacheTableCompanion extends UpdateCompanion<Cache> {
  final Value<String> key;
  final Value<String?> value;
  final Value<int> deadline;
  final Value<int> rowid;
  const CacheTableCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.deadline = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CacheTableCompanion.insert({
    required String key,
    this.value = const Value.absent(),
    this.deadline = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key);
  static Insertable<Cache> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? deadline,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (deadline != null) 'deadline': deadline,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CacheTableCompanion copyWith({
    Value<String>? key,
    Value<String?>? value,
    Value<int>? deadline,
    Value<int>? rowid,
  }) {
    return CacheTableCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      deadline: deadline ?? this.deadline,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (deadline.present) {
      map['deadline'] = Variable<int>(deadline.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CacheTableCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('deadline: $deadline, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class _$CacheInsertable implements Insertable<Cache> {
  Cache _object;
  _$CacheInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return CacheTableCompanion(
      key: Value(_object.key),
      value: Value(_object.value),
      deadline: Value(_object.deadline),
    ).toColumns(false);
  }
}

extension CacheToInsertable on Cache {
  _$CacheInsertable toInsertable() {
    return _$CacheInsertable(this);
  }
}

class $SearchBooksTable extends SearchBooks
    with TableInfo<$SearchBooksTable, SearchBook> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SearchBooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'bookUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverUrlMeta = const VerificationMeta(
    'coverUrl',
  );
  @override
  late final GeneratedColumn<String> coverUrl = GeneratedColumn<String>(
    'coverUrl',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _introMeta = const VerificationMeta('intro');
  @override
  late final GeneratedColumn<String> intro = GeneratedColumn<String>(
    'intro',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wordCountMeta = const VerificationMeta(
    'wordCount',
  );
  @override
  late final GeneratedColumn<String> wordCount = GeneratedColumn<String>(
    'wordCount',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latestChapterTitleMeta =
      const VerificationMeta('latestChapterTitle');
  @override
  late final GeneratedColumn<String> latestChapterTitle =
      GeneratedColumn<String>(
        'latestChapterTitle',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<String, String> origin =
      GeneratedColumn<String>(
        'origin',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<String>($SearchBooksTable.$converterorigin);
  static const VerificationMeta _originNameMeta = const VerificationMeta(
    'originName',
  );
  @override
  late final GeneratedColumn<String> originName = GeneratedColumn<String>(
    'originName',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originOrderMeta = const VerificationMeta(
    'originOrder',
  );
  @override
  late final GeneratedColumn<int> originOrder = GeneratedColumn<int>(
    'originOrder',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<int> type = GeneratedColumn<int>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _addTimeMeta = const VerificationMeta(
    'addTime',
  );
  @override
  late final GeneratedColumn<int> addTime = GeneratedColumn<int>(
    'addTime',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _variableMeta = const VerificationMeta(
    'variable',
  );
  @override
  late final GeneratedColumn<String> variable = GeneratedColumn<String>(
    'variable',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tocUrlMeta = const VerificationMeta('tocUrl');
  @override
  late final GeneratedColumn<String> tocUrl = GeneratedColumn<String>(
    'tocUrl',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookUrl,
    name,
    author,
    kind,
    coverUrl,
    intro,
    wordCount,
    latestChapterTitle,
    origin,
    originName,
    originOrder,
    type,
    addTime,
    variable,
    tocUrl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'search_books';
  @override
  VerificationContext validateIntegrity(
    Insertable<SearchBook> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bookUrl')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['bookUrl']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('coverUrl')) {
      context.handle(
        _coverUrlMeta,
        coverUrl.isAcceptableOrUnknown(data['coverUrl']!, _coverUrlMeta),
      );
    }
    if (data.containsKey('intro')) {
      context.handle(
        _introMeta,
        intro.isAcceptableOrUnknown(data['intro']!, _introMeta),
      );
    }
    if (data.containsKey('wordCount')) {
      context.handle(
        _wordCountMeta,
        wordCount.isAcceptableOrUnknown(data['wordCount']!, _wordCountMeta),
      );
    }
    if (data.containsKey('latestChapterTitle')) {
      context.handle(
        _latestChapterTitleMeta,
        latestChapterTitle.isAcceptableOrUnknown(
          data['latestChapterTitle']!,
          _latestChapterTitleMeta,
        ),
      );
    }
    if (data.containsKey('originName')) {
      context.handle(
        _originNameMeta,
        originName.isAcceptableOrUnknown(data['originName']!, _originNameMeta),
      );
    }
    if (data.containsKey('originOrder')) {
      context.handle(
        _originOrderMeta,
        originOrder.isAcceptableOrUnknown(
          data['originOrder']!,
          _originOrderMeta,
        ),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('addTime')) {
      context.handle(
        _addTimeMeta,
        addTime.isAcceptableOrUnknown(data['addTime']!, _addTimeMeta),
      );
    }
    if (data.containsKey('variable')) {
      context.handle(
        _variableMeta,
        variable.isAcceptableOrUnknown(data['variable']!, _variableMeta),
      );
    }
    if (data.containsKey('tocUrl')) {
      context.handle(
        _tocUrlMeta,
        tocUrl.isAcceptableOrUnknown(data['tocUrl']!, _tocUrlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookUrl};
  @override
  SearchBook map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SearchBook(
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookUrl'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      ),
      coverUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coverUrl'],
      ),
      intro: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intro'],
      ),
      wordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wordCount'],
      ),
      latestChapterTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latestChapterTitle'],
      ),
      origin: $SearchBooksTable.$converterorigin.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}origin'],
        ),
      ),
      originName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}originName'],
      ),
      originOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}originOrder'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
      addTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}addTime'],
      )!,
      variable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variable'],
      ),
      tocUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tocUrl'],
      ),
    );
  }

  @override
  $SearchBooksTable createAlias(String alias) {
    return $SearchBooksTable(attachedDatabase, alias);
  }

  static TypeConverter<String, String?> $converterorigin =
      const EmptyStringConverter();
}

class SearchBooksCompanion extends UpdateCompanion<SearchBook> {
  final Value<String> bookUrl;
  final Value<String> name;
  final Value<String?> author;
  final Value<String?> kind;
  final Value<String?> coverUrl;
  final Value<String?> intro;
  final Value<String?> wordCount;
  final Value<String?> latestChapterTitle;
  final Value<String> origin;
  final Value<String?> originName;
  final Value<int> originOrder;
  final Value<int> type;
  final Value<int> addTime;
  final Value<String?> variable;
  final Value<String?> tocUrl;
  final Value<int> rowid;
  const SearchBooksCompanion({
    this.bookUrl = const Value.absent(),
    this.name = const Value.absent(),
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.intro = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.latestChapterTitle = const Value.absent(),
    this.origin = const Value.absent(),
    this.originName = const Value.absent(),
    this.originOrder = const Value.absent(),
    this.type = const Value.absent(),
    this.addTime = const Value.absent(),
    this.variable = const Value.absent(),
    this.tocUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SearchBooksCompanion.insert({
    required String bookUrl,
    required String name,
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.intro = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.latestChapterTitle = const Value.absent(),
    this.origin = const Value.absent(),
    this.originName = const Value.absent(),
    this.originOrder = const Value.absent(),
    this.type = const Value.absent(),
    this.addTime = const Value.absent(),
    this.variable = const Value.absent(),
    this.tocUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookUrl = Value(bookUrl),
       name = Value(name);
  static Insertable<SearchBook> custom({
    Expression<String>? bookUrl,
    Expression<String>? name,
    Expression<String>? author,
    Expression<String>? kind,
    Expression<String>? coverUrl,
    Expression<String>? intro,
    Expression<String>? wordCount,
    Expression<String>? latestChapterTitle,
    Expression<String>? origin,
    Expression<String>? originName,
    Expression<int>? originOrder,
    Expression<int>? type,
    Expression<int>? addTime,
    Expression<String>? variable,
    Expression<String>? tocUrl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookUrl != null) 'bookUrl': bookUrl,
      if (name != null) 'name': name,
      if (author != null) 'author': author,
      if (kind != null) 'kind': kind,
      if (coverUrl != null) 'coverUrl': coverUrl,
      if (intro != null) 'intro': intro,
      if (wordCount != null) 'wordCount': wordCount,
      if (latestChapterTitle != null) 'latestChapterTitle': latestChapterTitle,
      if (origin != null) 'origin': origin,
      if (originName != null) 'originName': originName,
      if (originOrder != null) 'originOrder': originOrder,
      if (type != null) 'type': type,
      if (addTime != null) 'addTime': addTime,
      if (variable != null) 'variable': variable,
      if (tocUrl != null) 'tocUrl': tocUrl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SearchBooksCompanion copyWith({
    Value<String>? bookUrl,
    Value<String>? name,
    Value<String?>? author,
    Value<String?>? kind,
    Value<String?>? coverUrl,
    Value<String?>? intro,
    Value<String?>? wordCount,
    Value<String?>? latestChapterTitle,
    Value<String>? origin,
    Value<String?>? originName,
    Value<int>? originOrder,
    Value<int>? type,
    Value<int>? addTime,
    Value<String?>? variable,
    Value<String?>? tocUrl,
    Value<int>? rowid,
  }) {
    return SearchBooksCompanion(
      bookUrl: bookUrl ?? this.bookUrl,
      name: name ?? this.name,
      author: author ?? this.author,
      kind: kind ?? this.kind,
      coverUrl: coverUrl ?? this.coverUrl,
      intro: intro ?? this.intro,
      wordCount: wordCount ?? this.wordCount,
      latestChapterTitle: latestChapterTitle ?? this.latestChapterTitle,
      origin: origin ?? this.origin,
      originName: originName ?? this.originName,
      originOrder: originOrder ?? this.originOrder,
      type: type ?? this.type,
      addTime: addTime ?? this.addTime,
      variable: variable ?? this.variable,
      tocUrl: tocUrl ?? this.tocUrl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookUrl.present) {
      map['bookUrl'] = Variable<String>(bookUrl.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (coverUrl.present) {
      map['coverUrl'] = Variable<String>(coverUrl.value);
    }
    if (intro.present) {
      map['intro'] = Variable<String>(intro.value);
    }
    if (wordCount.present) {
      map['wordCount'] = Variable<String>(wordCount.value);
    }
    if (latestChapterTitle.present) {
      map['latestChapterTitle'] = Variable<String>(latestChapterTitle.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(
        $SearchBooksTable.$converterorigin.toSql(origin.value),
      );
    }
    if (originName.present) {
      map['originName'] = Variable<String>(originName.value);
    }
    if (originOrder.present) {
      map['originOrder'] = Variable<int>(originOrder.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (addTime.present) {
      map['addTime'] = Variable<int>(addTime.value);
    }
    if (variable.present) {
      map['variable'] = Variable<String>(variable.value);
    }
    if (tocUrl.present) {
      map['tocUrl'] = Variable<String>(tocUrl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SearchBooksCompanion(')
          ..write('bookUrl: $bookUrl, ')
          ..write('name: $name, ')
          ..write('author: $author, ')
          ..write('kind: $kind, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('intro: $intro, ')
          ..write('wordCount: $wordCount, ')
          ..write('latestChapterTitle: $latestChapterTitle, ')
          ..write('origin: $origin, ')
          ..write('originName: $originName, ')
          ..write('originOrder: $originOrder, ')
          ..write('type: $type, ')
          ..write('addTime: $addTime, ')
          ..write('variable: $variable, ')
          ..write('tocUrl: $tocUrl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class _$SearchBookInsertable implements Insertable<SearchBook> {
  SearchBook _object;
  _$SearchBookInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return SearchBooksCompanion(
      bookUrl: Value(_object.bookUrl),
      name: Value(_object.name),
      author: Value(_object.author),
      kind: Value(_object.kind),
      coverUrl: Value(_object.coverUrl),
      intro: Value(_object.intro),
      wordCount: Value(_object.wordCount),
      latestChapterTitle: Value(_object.latestChapterTitle),
      origin: Value(_object.origin),
      originName: Value(_object.originName),
      originOrder: Value(_object.originOrder),
      type: Value(_object.type),
      addTime: Value(_object.addTime),
      variable: Value(_object.variable),
      tocUrl: Value(_object.tocUrl),
    ).toColumns(false);
  }
}

extension SearchBookToInsertable on SearchBook {
  _$SearchBookInsertable toInsertable() {
    return _$SearchBookInsertable(this);
  }
}

class $DownloadTasksTable extends DownloadTasks
    with TableInfo<$DownloadTasksTable, DownloadTask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'bookUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookNameMeta = const VerificationMeta(
    'bookName',
  );
  @override
  late final GeneratedColumn<String> bookName = GeneratedColumn<String>(
    'bookName',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startChapterUrlMeta = const VerificationMeta(
    'startChapterUrl',
  );
  @override
  late final GeneratedColumn<String> startChapterUrl = GeneratedColumn<String>(
    'startChapterUrl',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endChapterUrlMeta = const VerificationMeta(
    'endChapterUrl',
  );
  @override
  late final GeneratedColumn<String> endChapterUrl = GeneratedColumn<String>(
    'endChapterUrl',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentChapterIndexMeta =
      const VerificationMeta('currentChapterIndex');
  @override
  late final GeneratedColumn<int> currentChapterIndex = GeneratedColumn<int>(
    'currentChapterIndex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalCountMeta = const VerificationMeta(
    'totalCount',
  );
  @override
  late final GeneratedColumn<int> totalCount = GeneratedColumn<int>(
    'totalChapterCount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<int> status = GeneratedColumn<int>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _successCountMeta = const VerificationMeta(
    'successCount',
  );
  @override
  late final GeneratedColumn<int> successCount = GeneratedColumn<int>(
    'successCount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _errorCountMeta = const VerificationMeta(
    'errorCount',
  );
  @override
  late final GeneratedColumn<int> errorCount = GeneratedColumn<int>(
    'errorCount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastUpdateTimeMeta = const VerificationMeta(
    'lastUpdateTime',
  );
  @override
  late final GeneratedColumn<int> lastUpdateTime = GeneratedColumn<int>(
    'addTime',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sortOrder',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorReasonMeta = const VerificationMeta(
    'lastErrorReason',
  );
  @override
  late final GeneratedColumn<String> lastErrorReason = GeneratedColumn<String>(
    'lastErrorReason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMessageMeta = const VerificationMeta(
    'lastErrorMessage',
  );
  @override
  late final GeneratedColumn<String> lastErrorMessage = GeneratedColumn<String>(
    'lastErrorMessage',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorChapterIndexMeta =
      const VerificationMeta('lastErrorChapterIndex');
  @override
  late final GeneratedColumn<int> lastErrorChapterIndex = GeneratedColumn<int>(
    'lastErrorChapterIndex',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookUrl,
    bookName,
    startChapterUrl,
    endChapterUrl,
    currentChapterIndex,
    totalCount,
    status,
    successCount,
    errorCount,
    lastUpdateTime,
    sortOrder,
    lastErrorReason,
    lastErrorMessage,
    lastErrorChapterIndex,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'download_tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DownloadTask> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bookUrl')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['bookUrl']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('bookName')) {
      context.handle(
        _bookNameMeta,
        bookName.isAcceptableOrUnknown(data['bookName']!, _bookNameMeta),
      );
    } else if (isInserting) {
      context.missing(_bookNameMeta);
    }
    if (data.containsKey('startChapterUrl')) {
      context.handle(
        _startChapterUrlMeta,
        startChapterUrl.isAcceptableOrUnknown(
          data['startChapterUrl']!,
          _startChapterUrlMeta,
        ),
      );
    }
    if (data.containsKey('endChapterUrl')) {
      context.handle(
        _endChapterUrlMeta,
        endChapterUrl.isAcceptableOrUnknown(
          data['endChapterUrl']!,
          _endChapterUrlMeta,
        ),
      );
    }
    if (data.containsKey('currentChapterIndex')) {
      context.handle(
        _currentChapterIndexMeta,
        currentChapterIndex.isAcceptableOrUnknown(
          data['currentChapterIndex']!,
          _currentChapterIndexMeta,
        ),
      );
    }
    if (data.containsKey('totalChapterCount')) {
      context.handle(
        _totalCountMeta,
        totalCount.isAcceptableOrUnknown(
          data['totalChapterCount']!,
          _totalCountMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('successCount')) {
      context.handle(
        _successCountMeta,
        successCount.isAcceptableOrUnknown(
          data['successCount']!,
          _successCountMeta,
        ),
      );
    }
    if (data.containsKey('errorCount')) {
      context.handle(
        _errorCountMeta,
        errorCount.isAcceptableOrUnknown(data['errorCount']!, _errorCountMeta),
      );
    }
    if (data.containsKey('addTime')) {
      context.handle(
        _lastUpdateTimeMeta,
        lastUpdateTime.isAcceptableOrUnknown(
          data['addTime']!,
          _lastUpdateTimeMeta,
        ),
      );
    }
    if (data.containsKey('sortOrder')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sortOrder']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('lastErrorReason')) {
      context.handle(
        _lastErrorReasonMeta,
        lastErrorReason.isAcceptableOrUnknown(
          data['lastErrorReason']!,
          _lastErrorReasonMeta,
        ),
      );
    }
    if (data.containsKey('lastErrorMessage')) {
      context.handle(
        _lastErrorMessageMeta,
        lastErrorMessage.isAcceptableOrUnknown(
          data['lastErrorMessage']!,
          _lastErrorMessageMeta,
        ),
      );
    }
    if (data.containsKey('lastErrorChapterIndex')) {
      context.handle(
        _lastErrorChapterIndexMeta,
        lastErrorChapterIndex.isAcceptableOrUnknown(
          data['lastErrorChapterIndex']!,
          _lastErrorChapterIndexMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookUrl};
  @override
  DownloadTask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadTask(
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookUrl'],
      )!,
      bookName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookName'],
      )!,
      startChapterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}startChapterUrl'],
      ),
      endChapterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}endChapterUrl'],
      ),
      currentChapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}currentChapterIndex'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status'],
      )!,
      totalCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}totalChapterCount'],
      )!,
      successCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}successCount'],
      )!,
      errorCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}errorCount'],
      )!,
      lastUpdateTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}addTime'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sortOrder'],
      )!,
      lastErrorReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lastErrorReason'],
      ),
      lastErrorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lastErrorMessage'],
      ),
      lastErrorChapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lastErrorChapterIndex'],
      ),
    );
  }

  @override
  $DownloadTasksTable createAlias(String alias) {
    return $DownloadTasksTable(attachedDatabase, alias);
  }
}

class DownloadTasksCompanion extends UpdateCompanion<DownloadTask> {
  final Value<String> bookUrl;
  final Value<String> bookName;
  final Value<String?> startChapterUrl;
  final Value<String?> endChapterUrl;
  final Value<int> currentChapterIndex;
  final Value<int> totalCount;
  final Value<int> status;
  final Value<int> successCount;
  final Value<int> errorCount;
  final Value<int> lastUpdateTime;
  final Value<int> sortOrder;
  final Value<String?> lastErrorReason;
  final Value<String?> lastErrorMessage;
  final Value<int?> lastErrorChapterIndex;
  final Value<int> rowid;
  const DownloadTasksCompanion({
    this.bookUrl = const Value.absent(),
    this.bookName = const Value.absent(),
    this.startChapterUrl = const Value.absent(),
    this.endChapterUrl = const Value.absent(),
    this.currentChapterIndex = const Value.absent(),
    this.totalCount = const Value.absent(),
    this.status = const Value.absent(),
    this.successCount = const Value.absent(),
    this.errorCount = const Value.absent(),
    this.lastUpdateTime = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.lastErrorReason = const Value.absent(),
    this.lastErrorMessage = const Value.absent(),
    this.lastErrorChapterIndex = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadTasksCompanion.insert({
    required String bookUrl,
    required String bookName,
    this.startChapterUrl = const Value.absent(),
    this.endChapterUrl = const Value.absent(),
    this.currentChapterIndex = const Value.absent(),
    this.totalCount = const Value.absent(),
    this.status = const Value.absent(),
    this.successCount = const Value.absent(),
    this.errorCount = const Value.absent(),
    this.lastUpdateTime = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.lastErrorReason = const Value.absent(),
    this.lastErrorMessage = const Value.absent(),
    this.lastErrorChapterIndex = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookUrl = Value(bookUrl),
       bookName = Value(bookName);
  static Insertable<DownloadTask> custom({
    Expression<String>? bookUrl,
    Expression<String>? bookName,
    Expression<String>? startChapterUrl,
    Expression<String>? endChapterUrl,
    Expression<int>? currentChapterIndex,
    Expression<int>? totalCount,
    Expression<int>? status,
    Expression<int>? successCount,
    Expression<int>? errorCount,
    Expression<int>? lastUpdateTime,
    Expression<int>? sortOrder,
    Expression<String>? lastErrorReason,
    Expression<String>? lastErrorMessage,
    Expression<int>? lastErrorChapterIndex,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookUrl != null) 'bookUrl': bookUrl,
      if (bookName != null) 'bookName': bookName,
      if (startChapterUrl != null) 'startChapterUrl': startChapterUrl,
      if (endChapterUrl != null) 'endChapterUrl': endChapterUrl,
      if (currentChapterIndex != null)
        'currentChapterIndex': currentChapterIndex,
      if (totalCount != null) 'totalChapterCount': totalCount,
      if (status != null) 'status': status,
      if (successCount != null) 'successCount': successCount,
      if (errorCount != null) 'errorCount': errorCount,
      if (lastUpdateTime != null) 'addTime': lastUpdateTime,
      if (sortOrder != null) 'sortOrder': sortOrder,
      if (lastErrorReason != null) 'lastErrorReason': lastErrorReason,
      if (lastErrorMessage != null) 'lastErrorMessage': lastErrorMessage,
      if (lastErrorChapterIndex != null)
        'lastErrorChapterIndex': lastErrorChapterIndex,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadTasksCompanion copyWith({
    Value<String>? bookUrl,
    Value<String>? bookName,
    Value<String?>? startChapterUrl,
    Value<String?>? endChapterUrl,
    Value<int>? currentChapterIndex,
    Value<int>? totalCount,
    Value<int>? status,
    Value<int>? successCount,
    Value<int>? errorCount,
    Value<int>? lastUpdateTime,
    Value<int>? sortOrder,
    Value<String?>? lastErrorReason,
    Value<String?>? lastErrorMessage,
    Value<int?>? lastErrorChapterIndex,
    Value<int>? rowid,
  }) {
    return DownloadTasksCompanion(
      bookUrl: bookUrl ?? this.bookUrl,
      bookName: bookName ?? this.bookName,
      startChapterUrl: startChapterUrl ?? this.startChapterUrl,
      endChapterUrl: endChapterUrl ?? this.endChapterUrl,
      currentChapterIndex: currentChapterIndex ?? this.currentChapterIndex,
      totalCount: totalCount ?? this.totalCount,
      status: status ?? this.status,
      successCount: successCount ?? this.successCount,
      errorCount: errorCount ?? this.errorCount,
      lastUpdateTime: lastUpdateTime ?? this.lastUpdateTime,
      sortOrder: sortOrder ?? this.sortOrder,
      lastErrorReason: lastErrorReason ?? this.lastErrorReason,
      lastErrorMessage: lastErrorMessage ?? this.lastErrorMessage,
      lastErrorChapterIndex:
          lastErrorChapterIndex ?? this.lastErrorChapterIndex,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookUrl.present) {
      map['bookUrl'] = Variable<String>(bookUrl.value);
    }
    if (bookName.present) {
      map['bookName'] = Variable<String>(bookName.value);
    }
    if (startChapterUrl.present) {
      map['startChapterUrl'] = Variable<String>(startChapterUrl.value);
    }
    if (endChapterUrl.present) {
      map['endChapterUrl'] = Variable<String>(endChapterUrl.value);
    }
    if (currentChapterIndex.present) {
      map['currentChapterIndex'] = Variable<int>(currentChapterIndex.value);
    }
    if (totalCount.present) {
      map['totalChapterCount'] = Variable<int>(totalCount.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(status.value);
    }
    if (successCount.present) {
      map['successCount'] = Variable<int>(successCount.value);
    }
    if (errorCount.present) {
      map['errorCount'] = Variable<int>(errorCount.value);
    }
    if (lastUpdateTime.present) {
      map['addTime'] = Variable<int>(lastUpdateTime.value);
    }
    if (sortOrder.present) {
      map['sortOrder'] = Variable<int>(sortOrder.value);
    }
    if (lastErrorReason.present) {
      map['lastErrorReason'] = Variable<String>(lastErrorReason.value);
    }
    if (lastErrorMessage.present) {
      map['lastErrorMessage'] = Variable<String>(lastErrorMessage.value);
    }
    if (lastErrorChapterIndex.present) {
      map['lastErrorChapterIndex'] = Variable<int>(lastErrorChapterIndex.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadTasksCompanion(')
          ..write('bookUrl: $bookUrl, ')
          ..write('bookName: $bookName, ')
          ..write('startChapterUrl: $startChapterUrl, ')
          ..write('endChapterUrl: $endChapterUrl, ')
          ..write('currentChapterIndex: $currentChapterIndex, ')
          ..write('totalCount: $totalCount, ')
          ..write('status: $status, ')
          ..write('successCount: $successCount, ')
          ..write('errorCount: $errorCount, ')
          ..write('lastUpdateTime: $lastUpdateTime, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('lastErrorReason: $lastErrorReason, ')
          ..write('lastErrorMessage: $lastErrorMessage, ')
          ..write('lastErrorChapterIndex: $lastErrorChapterIndex, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class _$DownloadTaskInsertable implements Insertable<DownloadTask> {
  DownloadTask _object;
  _$DownloadTaskInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return DownloadTasksCompanion(
      bookUrl: Value(_object.bookUrl),
      bookName: Value(_object.bookName),
      startChapterUrl: Value(_object.startChapterUrl),
      endChapterUrl: Value(_object.endChapterUrl),
      currentChapterIndex: Value(_object.currentChapterIndex),
      totalCount: Value(_object.totalCount),
      status: Value(_object.status),
      successCount: Value(_object.successCount),
      errorCount: Value(_object.errorCount),
      lastUpdateTime: Value(_object.lastUpdateTime),
      sortOrder: Value(_object.sortOrder),
      lastErrorReason: Value(_object.lastErrorReason),
      lastErrorMessage: Value(_object.lastErrorMessage),
      lastErrorChapterIndex: Value(_object.lastErrorChapterIndex),
    ).toColumns(false);
  }
}

extension DownloadTaskToInsertable on DownloadTask {
  _$DownloadTaskInsertable toInsertable() {
    return _$DownloadTaskInsertable(this);
  }
}

class $SearchKeywordsTable extends SearchKeywords
    with TableInfo<$SearchKeywordsTable, SearchKeyword> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SearchKeywordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
    'word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usageMeta = const VerificationMeta('usage');
  @override
  late final GeneratedColumn<int> usage = GeneratedColumn<int>(
    'usage',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastUseTimeMeta = const VerificationMeta(
    'lastUseTime',
  );
  @override
  late final GeneratedColumn<int> lastUseTime = GeneratedColumn<int>(
    'lastUseTime',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [word, usage, lastUseTime];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'search_keywords';
  @override
  VerificationContext validateIntegrity(
    Insertable<SearchKeyword> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('word')) {
      context.handle(
        _wordMeta,
        word.isAcceptableOrUnknown(data['word']!, _wordMeta),
      );
    } else if (isInserting) {
      context.missing(_wordMeta);
    }
    if (data.containsKey('usage')) {
      context.handle(
        _usageMeta,
        usage.isAcceptableOrUnknown(data['usage']!, _usageMeta),
      );
    }
    if (data.containsKey('lastUseTime')) {
      context.handle(
        _lastUseTimeMeta,
        lastUseTime.isAcceptableOrUnknown(
          data['lastUseTime']!,
          _lastUseTimeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {word};
  @override
  SearchKeyword map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SearchKeyword(
      word: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word'],
      )!,
      usage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usage'],
      )!,
      lastUseTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lastUseTime'],
      )!,
    );
  }

  @override
  $SearchKeywordsTable createAlias(String alias) {
    return $SearchKeywordsTable(attachedDatabase, alias);
  }
}

class SearchKeywordsCompanion extends UpdateCompanion<SearchKeyword> {
  final Value<String> word;
  final Value<int> usage;
  final Value<int> lastUseTime;
  final Value<int> rowid;
  const SearchKeywordsCompanion({
    this.word = const Value.absent(),
    this.usage = const Value.absent(),
    this.lastUseTime = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SearchKeywordsCompanion.insert({
    required String word,
    this.usage = const Value.absent(),
    this.lastUseTime = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : word = Value(word);
  static Insertable<SearchKeyword> custom({
    Expression<String>? word,
    Expression<int>? usage,
    Expression<int>? lastUseTime,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (word != null) 'word': word,
      if (usage != null) 'usage': usage,
      if (lastUseTime != null) 'lastUseTime': lastUseTime,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SearchKeywordsCompanion copyWith({
    Value<String>? word,
    Value<int>? usage,
    Value<int>? lastUseTime,
    Value<int>? rowid,
  }) {
    return SearchKeywordsCompanion(
      word: word ?? this.word,
      usage: usage ?? this.usage,
      lastUseTime: lastUseTime ?? this.lastUseTime,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (usage.present) {
      map['usage'] = Variable<int>(usage.value);
    }
    if (lastUseTime.present) {
      map['lastUseTime'] = Variable<int>(lastUseTime.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SearchKeywordsCompanion(')
          ..write('word: $word, ')
          ..write('usage: $usage, ')
          ..write('lastUseTime: $lastUseTime, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class _$SearchKeywordInsertable implements Insertable<SearchKeyword> {
  SearchKeyword _object;
  _$SearchKeywordInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return SearchKeywordsCompanion(
      word: Value(_object.word),
      usage: Value(_object.usage),
      lastUseTime: Value(_object.lastUseTime),
    ).toColumns(false);
  }
}

extension SearchKeywordToInsertable on SearchKeyword {
  _$SearchKeywordInsertable toInsertable() {
    return _$SearchKeywordInsertable(this);
  }
}

class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, Bookmark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookNameMeta = const VerificationMeta(
    'bookName',
  );
  @override
  late final GeneratedColumn<String> bookName = GeneratedColumn<String>(
    'bookName',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookAuthorMeta = const VerificationMeta(
    'bookAuthor',
  );
  @override
  late final GeneratedColumn<String> bookAuthor = GeneratedColumn<String>(
    'bookAuthor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _chapterIndexMeta = const VerificationMeta(
    'chapterIndex',
  );
  @override
  late final GeneratedColumn<int> chapterIndex = GeneratedColumn<int>(
    'chapterIndex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _chapterTitleMeta = const VerificationMeta(
    'chapterTitle',
  );
  @override
  late final GeneratedColumn<String> chapterTitle = GeneratedColumn<String>(
    'chapterTitle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _charOffsetMeta = const VerificationMeta(
    'charOffset',
  );
  @override
  late final GeneratedColumn<int> charOffset = GeneratedColumn<int>(
    'charOffset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _anchorMeta = const VerificationMeta('anchor');
  @override
  late final GeneratedColumn<String> anchor = GeneratedColumn<String>(
    'anchor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _excerptMeta = const VerificationMeta(
    'excerpt',
  );
  @override
  late final GeneratedColumn<String> excerpt = GeneratedColumn<String>(
    'excerpt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tocReversedMeta = const VerificationMeta(
    'tocReversed',
  );
  @override
  late final GeneratedColumn<bool> tocReversed = GeneratedColumn<bool>(
    'tocReversed',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tocReversed" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookName,
    bookAuthor,
    chapterIndex,
    chapterTitle,
    charOffset,
    anchor,
    excerpt,
    tocReversed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bookmark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bookName')) {
      context.handle(
        _bookNameMeta,
        bookName.isAcceptableOrUnknown(data['bookName']!, _bookNameMeta),
      );
    } else if (isInserting) {
      context.missing(_bookNameMeta);
    }
    if (data.containsKey('bookAuthor')) {
      context.handle(
        _bookAuthorMeta,
        bookAuthor.isAcceptableOrUnknown(data['bookAuthor']!, _bookAuthorMeta),
      );
    }
    if (data.containsKey('chapterIndex')) {
      context.handle(
        _chapterIndexMeta,
        chapterIndex.isAcceptableOrUnknown(
          data['chapterIndex']!,
          _chapterIndexMeta,
        ),
      );
    }
    if (data.containsKey('chapterTitle')) {
      context.handle(
        _chapterTitleMeta,
        chapterTitle.isAcceptableOrUnknown(
          data['chapterTitle']!,
          _chapterTitleMeta,
        ),
      );
    }
    if (data.containsKey('charOffset')) {
      context.handle(
        _charOffsetMeta,
        charOffset.isAcceptableOrUnknown(data['charOffset']!, _charOffsetMeta),
      );
    }
    if (data.containsKey('anchor')) {
      context.handle(
        _anchorMeta,
        anchor.isAcceptableOrUnknown(data['anchor']!, _anchorMeta),
      );
    }
    if (data.containsKey('excerpt')) {
      context.handle(
        _excerptMeta,
        excerpt.isAcceptableOrUnknown(data['excerpt']!, _excerptMeta),
      );
    }
    if (data.containsKey('tocReversed')) {
      context.handle(
        _tocReversedMeta,
        tocReversed.isAcceptableOrUnknown(
          data['tocReversed']!,
          _tocReversedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Bookmark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bookmark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookName'],
      )!,
      bookAuthor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookAuthor'],
      )!,
      chapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapterIndex'],
      )!,
      chapterTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapterTitle'],
      )!,
      charOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}charOffset'],
      )!,
      anchor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anchor'],
      ),
      excerpt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}excerpt'],
      )!,
      tocReversed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tocReversed'],
      ),
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class BookmarksCompanion extends UpdateCompanion<Bookmark> {
  final Value<int> id;
  final Value<String> bookName;
  final Value<String> bookAuthor;
  final Value<int> chapterIndex;
  final Value<String> chapterTitle;
  final Value<int> charOffset;
  final Value<String?> anchor;
  final Value<String> excerpt;
  final Value<bool?> tocReversed;
  const BookmarksCompanion({
    this.id = const Value.absent(),
    this.bookName = const Value.absent(),
    this.bookAuthor = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    this.charOffset = const Value.absent(),
    this.anchor = const Value.absent(),
    this.excerpt = const Value.absent(),
    this.tocReversed = const Value.absent(),
  });
  BookmarksCompanion.insert({
    this.id = const Value.absent(),
    required String bookName,
    this.bookAuthor = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    this.charOffset = const Value.absent(),
    this.anchor = const Value.absent(),
    this.excerpt = const Value.absent(),
    this.tocReversed = const Value.absent(),
  }) : bookName = Value(bookName);
  static Insertable<Bookmark> custom({
    Expression<int>? id,
    Expression<String>? bookName,
    Expression<String>? bookAuthor,
    Expression<int>? chapterIndex,
    Expression<String>? chapterTitle,
    Expression<int>? charOffset,
    Expression<String>? anchor,
    Expression<String>? excerpt,
    Expression<bool>? tocReversed,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookName != null) 'bookName': bookName,
      if (bookAuthor != null) 'bookAuthor': bookAuthor,
      if (chapterIndex != null) 'chapterIndex': chapterIndex,
      if (chapterTitle != null) 'chapterTitle': chapterTitle,
      if (charOffset != null) 'charOffset': charOffset,
      if (anchor != null) 'anchor': anchor,
      if (excerpt != null) 'excerpt': excerpt,
      if (tocReversed != null) 'tocReversed': tocReversed,
    });
  }

  BookmarksCompanion copyWith({
    Value<int>? id,
    Value<String>? bookName,
    Value<String>? bookAuthor,
    Value<int>? chapterIndex,
    Value<String>? chapterTitle,
    Value<int>? charOffset,
    Value<String?>? anchor,
    Value<String>? excerpt,
    Value<bool?>? tocReversed,
  }) {
    return BookmarksCompanion(
      id: id ?? this.id,
      bookName: bookName ?? this.bookName,
      bookAuthor: bookAuthor ?? this.bookAuthor,
      chapterIndex: chapterIndex ?? this.chapterIndex,
      chapterTitle: chapterTitle ?? this.chapterTitle,
      charOffset: charOffset ?? this.charOffset,
      anchor: anchor ?? this.anchor,
      excerpt: excerpt ?? this.excerpt,
      tocReversed: tocReversed ?? this.tocReversed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookName.present) {
      map['bookName'] = Variable<String>(bookName.value);
    }
    if (bookAuthor.present) {
      map['bookAuthor'] = Variable<String>(bookAuthor.value);
    }
    if (chapterIndex.present) {
      map['chapterIndex'] = Variable<int>(chapterIndex.value);
    }
    if (chapterTitle.present) {
      map['chapterTitle'] = Variable<String>(chapterTitle.value);
    }
    if (charOffset.present) {
      map['charOffset'] = Variable<int>(charOffset.value);
    }
    if (anchor.present) {
      map['anchor'] = Variable<String>(anchor.value);
    }
    if (excerpt.present) {
      map['excerpt'] = Variable<String>(excerpt.value);
    }
    if (tocReversed.present) {
      map['tocReversed'] = Variable<bool>(tocReversed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('id: $id, ')
          ..write('bookName: $bookName, ')
          ..write('bookAuthor: $bookAuthor, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('charOffset: $charOffset, ')
          ..write('anchor: $anchor, ')
          ..write('excerpt: $excerpt, ')
          ..write('tocReversed: $tocReversed')
          ..write(')'))
        .toString();
  }
}

class _$BookmarkInsertable implements Insertable<Bookmark> {
  Bookmark _object;
  _$BookmarkInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return BookmarksCompanion(
      id: Value(_object.id),
      bookName: Value(_object.bookName),
      bookAuthor: Value(_object.bookAuthor),
      chapterIndex: Value(_object.chapterIndex),
      chapterTitle: Value(_object.chapterTitle),
      charOffset: Value(_object.charOffset),
      anchor: Value(_object.anchor),
      excerpt: Value(_object.excerpt),
      tocReversed: Value(_object.tocReversed),
    ).toColumns(false);
  }
}

extension BookmarkToInsertable on Bookmark {
  _$BookmarkInsertable toInsertable() {
    return _$BookmarkInsertable(this);
  }
}

class $HighlightsTable extends Highlights
    with TableInfo<$HighlightsTable, Highlight> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HighlightsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookNameMeta = const VerificationMeta(
    'bookName',
  );
  @override
  late final GeneratedColumn<String> bookName = GeneratedColumn<String>(
    'bookName',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookAuthorMeta = const VerificationMeta(
    'bookAuthor',
  );
  @override
  late final GeneratedColumn<String> bookAuthor = GeneratedColumn<String>(
    'bookAuthor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _chapterIndexMeta = const VerificationMeta(
    'chapterIndex',
  );
  @override
  late final GeneratedColumn<int> chapterIndex = GeneratedColumn<int>(
    'chapterIndex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _chapterTitleMeta = const VerificationMeta(
    'chapterTitle',
  );
  @override
  late final GeneratedColumn<String> chapterTitle = GeneratedColumn<String>(
    'chapterTitle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _charOffsetMeta = const VerificationMeta(
    'charOffset',
  );
  @override
  late final GeneratedColumn<int> charOffset = GeneratedColumn<int>(
    'charOffset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _anchorMeta = const VerificationMeta('anchor');
  @override
  late final GeneratedColumn<String> anchor = GeneratedColumn<String>(
    'anchor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quoteMeta = const VerificationMeta('quote');
  @override
  late final GeneratedColumn<String> quote = GeneratedColumn<String>(
    'quote',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<HighlightColor, String> color =
      GeneratedColumn<String>(
        'color',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(HighlightColor.amber.name),
      ).withConverter<HighlightColor>($HighlightsTable.$convertercolor);
  @override
  late final GeneratedColumnWithTypeConverter<HighlightStyle, String> style =
      GeneratedColumn<String>(
        'style',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(HighlightStyle.fill.name),
      ).withConverter<HighlightStyle>($HighlightsTable.$converterstyle);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tocReversedMeta = const VerificationMeta(
    'tocReversed',
  );
  @override
  late final GeneratedColumn<bool> tocReversed = GeneratedColumn<bool>(
    'tocReversed',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tocReversed" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookName,
    bookAuthor,
    chapterIndex,
    chapterTitle,
    charOffset,
    anchor,
    quote,
    color,
    style,
    note,
    tocReversed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'highlights';
  @override
  VerificationContext validateIntegrity(
    Insertable<Highlight> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bookName')) {
      context.handle(
        _bookNameMeta,
        bookName.isAcceptableOrUnknown(data['bookName']!, _bookNameMeta),
      );
    } else if (isInserting) {
      context.missing(_bookNameMeta);
    }
    if (data.containsKey('bookAuthor')) {
      context.handle(
        _bookAuthorMeta,
        bookAuthor.isAcceptableOrUnknown(data['bookAuthor']!, _bookAuthorMeta),
      );
    }
    if (data.containsKey('chapterIndex')) {
      context.handle(
        _chapterIndexMeta,
        chapterIndex.isAcceptableOrUnknown(
          data['chapterIndex']!,
          _chapterIndexMeta,
        ),
      );
    }
    if (data.containsKey('chapterTitle')) {
      context.handle(
        _chapterTitleMeta,
        chapterTitle.isAcceptableOrUnknown(
          data['chapterTitle']!,
          _chapterTitleMeta,
        ),
      );
    }
    if (data.containsKey('charOffset')) {
      context.handle(
        _charOffsetMeta,
        charOffset.isAcceptableOrUnknown(data['charOffset']!, _charOffsetMeta),
      );
    }
    if (data.containsKey('anchor')) {
      context.handle(
        _anchorMeta,
        anchor.isAcceptableOrUnknown(data['anchor']!, _anchorMeta),
      );
    }
    if (data.containsKey('quote')) {
      context.handle(
        _quoteMeta,
        quote.isAcceptableOrUnknown(data['quote']!, _quoteMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('tocReversed')) {
      context.handle(
        _tocReversedMeta,
        tocReversed.isAcceptableOrUnknown(
          data['tocReversed']!,
          _tocReversedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Highlight map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Highlight(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookName'],
      )!,
      bookAuthor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookAuthor'],
      )!,
      chapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapterIndex'],
      )!,
      chapterTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapterTitle'],
      )!,
      charOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}charOffset'],
      )!,
      anchor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anchor'],
      ),
      quote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quote'],
      )!,
      color: $HighlightsTable.$convertercolor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}color'],
        )!,
      ),
      style: $HighlightsTable.$converterstyle.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}style'],
        )!,
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      tocReversed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tocReversed'],
      ),
    );
  }

  @override
  $HighlightsTable createAlias(String alias) {
    return $HighlightsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<HighlightColor, String, String> $convertercolor =
      const EnumNameConverter<HighlightColor>(HighlightColor.values);
  static JsonTypeConverter2<HighlightStyle, String, String> $converterstyle =
      const EnumNameConverter<HighlightStyle>(HighlightStyle.values);
}

class HighlightsCompanion extends UpdateCompanion<Highlight> {
  final Value<int> id;
  final Value<String> bookName;
  final Value<String> bookAuthor;
  final Value<int> chapterIndex;
  final Value<String> chapterTitle;
  final Value<int> charOffset;
  final Value<String?> anchor;
  final Value<String> quote;
  final Value<HighlightColor> color;
  final Value<HighlightStyle> style;
  final Value<String> note;
  final Value<bool?> tocReversed;
  const HighlightsCompanion({
    this.id = const Value.absent(),
    this.bookName = const Value.absent(),
    this.bookAuthor = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    this.charOffset = const Value.absent(),
    this.anchor = const Value.absent(),
    this.quote = const Value.absent(),
    this.color = const Value.absent(),
    this.style = const Value.absent(),
    this.note = const Value.absent(),
    this.tocReversed = const Value.absent(),
  });
  HighlightsCompanion.insert({
    this.id = const Value.absent(),
    required String bookName,
    this.bookAuthor = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    this.charOffset = const Value.absent(),
    this.anchor = const Value.absent(),
    this.quote = const Value.absent(),
    this.color = const Value.absent(),
    this.style = const Value.absent(),
    this.note = const Value.absent(),
    this.tocReversed = const Value.absent(),
  }) : bookName = Value(bookName);
  static Insertable<Highlight> custom({
    Expression<int>? id,
    Expression<String>? bookName,
    Expression<String>? bookAuthor,
    Expression<int>? chapterIndex,
    Expression<String>? chapterTitle,
    Expression<int>? charOffset,
    Expression<String>? anchor,
    Expression<String>? quote,
    Expression<String>? color,
    Expression<String>? style,
    Expression<String>? note,
    Expression<bool>? tocReversed,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookName != null) 'bookName': bookName,
      if (bookAuthor != null) 'bookAuthor': bookAuthor,
      if (chapterIndex != null) 'chapterIndex': chapterIndex,
      if (chapterTitle != null) 'chapterTitle': chapterTitle,
      if (charOffset != null) 'charOffset': charOffset,
      if (anchor != null) 'anchor': anchor,
      if (quote != null) 'quote': quote,
      if (color != null) 'color': color,
      if (style != null) 'style': style,
      if (note != null) 'note': note,
      if (tocReversed != null) 'tocReversed': tocReversed,
    });
  }

  HighlightsCompanion copyWith({
    Value<int>? id,
    Value<String>? bookName,
    Value<String>? bookAuthor,
    Value<int>? chapterIndex,
    Value<String>? chapterTitle,
    Value<int>? charOffset,
    Value<String?>? anchor,
    Value<String>? quote,
    Value<HighlightColor>? color,
    Value<HighlightStyle>? style,
    Value<String>? note,
    Value<bool?>? tocReversed,
  }) {
    return HighlightsCompanion(
      id: id ?? this.id,
      bookName: bookName ?? this.bookName,
      bookAuthor: bookAuthor ?? this.bookAuthor,
      chapterIndex: chapterIndex ?? this.chapterIndex,
      chapterTitle: chapterTitle ?? this.chapterTitle,
      charOffset: charOffset ?? this.charOffset,
      anchor: anchor ?? this.anchor,
      quote: quote ?? this.quote,
      color: color ?? this.color,
      style: style ?? this.style,
      note: note ?? this.note,
      tocReversed: tocReversed ?? this.tocReversed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookName.present) {
      map['bookName'] = Variable<String>(bookName.value);
    }
    if (bookAuthor.present) {
      map['bookAuthor'] = Variable<String>(bookAuthor.value);
    }
    if (chapterIndex.present) {
      map['chapterIndex'] = Variable<int>(chapterIndex.value);
    }
    if (chapterTitle.present) {
      map['chapterTitle'] = Variable<String>(chapterTitle.value);
    }
    if (charOffset.present) {
      map['charOffset'] = Variable<int>(charOffset.value);
    }
    if (anchor.present) {
      map['anchor'] = Variable<String>(anchor.value);
    }
    if (quote.present) {
      map['quote'] = Variable<String>(quote.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(
        $HighlightsTable.$convertercolor.toSql(color.value),
      );
    }
    if (style.present) {
      map['style'] = Variable<String>(
        $HighlightsTable.$converterstyle.toSql(style.value),
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (tocReversed.present) {
      map['tocReversed'] = Variable<bool>(tocReversed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HighlightsCompanion(')
          ..write('id: $id, ')
          ..write('bookName: $bookName, ')
          ..write('bookAuthor: $bookAuthor, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('charOffset: $charOffset, ')
          ..write('anchor: $anchor, ')
          ..write('quote: $quote, ')
          ..write('color: $color, ')
          ..write('style: $style, ')
          ..write('note: $note, ')
          ..write('tocReversed: $tocReversed')
          ..write(')'))
        .toString();
  }
}

class _$HighlightInsertable implements Insertable<Highlight> {
  Highlight _object;
  _$HighlightInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return HighlightsCompanion(
      id: Value(_object.id),
      bookName: Value(_object.bookName),
      bookAuthor: Value(_object.bookAuthor),
      chapterIndex: Value(_object.chapterIndex),
      chapterTitle: Value(_object.chapterTitle),
      charOffset: Value(_object.charOffset),
      anchor: Value(_object.anchor),
      quote: Value(_object.quote),
      color: Value(_object.color),
      style: Value(_object.style),
      note: Value(_object.note),
      tocReversed: Value(_object.tocReversed),
    ).toColumns(false);
  }
}

extension HighlightToInsertable on Highlight {
  _$HighlightInsertable toInsertable() {
    return _$HighlightInsertable(this);
  }
}

class $AiFindRecordsTable extends AiFindRecords
    with TableInfo<$AiFindRecordsTable, AiFindRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiFindRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _depthMeta = const VerificationMeta('depth');
  @override
  late final GeneratedColumn<String> depth = GeneratedColumn<String>(
    'depth',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'createdAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AiFindOutcome, String> outcome =
      GeneratedColumn<String>(
        'outcome',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AiFindOutcome>($AiFindRecordsTable.$converteroutcome);
  static const VerificationMeta _failureMeta = const VerificationMeta(
    'failure',
  );
  @override
  late final GeneratedColumn<String> failure = GeneratedColumn<String>(
    'failure',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _picksJsonMeta = const VerificationMeta(
    'picksJson',
  );
  @override
  late final GeneratedColumn<String> picksJson = GeneratedColumn<String>(
    'picks',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _roundsMeta = const VerificationMeta('rounds');
  @override
  late final GeneratedColumn<int> rounds = GeneratedColumn<int>(
    'rounds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _tokensMeta = const VerificationMeta('tokens');
  @override
  late final GeneratedColumn<int> tokens = GeneratedColumn<int>(
    'tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    description,
    depth,
    createdAt,
    outcome,
    failure,
    summary,
    picksJson,
    rounds,
    tokens,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_find_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<AiFindRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('depth')) {
      context.handle(
        _depthMeta,
        depth.isAcceptableOrUnknown(data['depth']!, _depthMeta),
      );
    } else if (isInserting) {
      context.missing(_depthMeta);
    }
    if (data.containsKey('createdAt')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('failure')) {
      context.handle(
        _failureMeta,
        failure.isAcceptableOrUnknown(data['failure']!, _failureMeta),
      );
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('picks')) {
      context.handle(
        _picksJsonMeta,
        picksJson.isAcceptableOrUnknown(data['picks']!, _picksJsonMeta),
      );
    }
    if (data.containsKey('rounds')) {
      context.handle(
        _roundsMeta,
        rounds.isAcceptableOrUnknown(data['rounds']!, _roundsMeta),
      );
    }
    if (data.containsKey('tokens')) {
      context.handle(
        _tokensMeta,
        tokens.isAcceptableOrUnknown(data['tokens']!, _tokensMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AiFindRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiFindRecord.row(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      depth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}depth'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}createdAt'],
      )!,
      outcome: $AiFindRecordsTable.$converteroutcome.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        )!,
      ),
      failure: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}failure'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      picksJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}picks'],
      )!,
      rounds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rounds'],
      )!,
      tokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tokens'],
      )!,
    );
  }

  @override
  $AiFindRecordsTable createAlias(String alias) {
    return $AiFindRecordsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AiFindOutcome, String, String> $converteroutcome =
      const EnumNameConverter<AiFindOutcome>(AiFindOutcome.values);
}

class AiFindRecordsCompanion extends UpdateCompanion<AiFindRecord> {
  final Value<String> id;
  final Value<String> description;
  final Value<String> depth;
  final Value<int> createdAt;
  final Value<AiFindOutcome> outcome;
  final Value<String> failure;
  final Value<String> summary;
  final Value<String> picksJson;
  final Value<int> rounds;
  final Value<int> tokens;
  final Value<int> rowid;
  const AiFindRecordsCompanion({
    this.id = const Value.absent(),
    this.description = const Value.absent(),
    this.depth = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.outcome = const Value.absent(),
    this.failure = const Value.absent(),
    this.summary = const Value.absent(),
    this.picksJson = const Value.absent(),
    this.rounds = const Value.absent(),
    this.tokens = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AiFindRecordsCompanion.insert({
    required String id,
    required String description,
    required String depth,
    required int createdAt,
    required AiFindOutcome outcome,
    this.failure = const Value.absent(),
    this.summary = const Value.absent(),
    this.picksJson = const Value.absent(),
    this.rounds = const Value.absent(),
    this.tokens = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       description = Value(description),
       depth = Value(depth),
       createdAt = Value(createdAt),
       outcome = Value(outcome);
  static Insertable<AiFindRecord> custom({
    Expression<String>? id,
    Expression<String>? description,
    Expression<String>? depth,
    Expression<int>? createdAt,
    Expression<String>? outcome,
    Expression<String>? failure,
    Expression<String>? summary,
    Expression<String>? picksJson,
    Expression<int>? rounds,
    Expression<int>? tokens,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (description != null) 'description': description,
      if (depth != null) 'depth': depth,
      if (createdAt != null) 'createdAt': createdAt,
      if (outcome != null) 'outcome': outcome,
      if (failure != null) 'failure': failure,
      if (summary != null) 'summary': summary,
      if (picksJson != null) 'picks': picksJson,
      if (rounds != null) 'rounds': rounds,
      if (tokens != null) 'tokens': tokens,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AiFindRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? description,
    Value<String>? depth,
    Value<int>? createdAt,
    Value<AiFindOutcome>? outcome,
    Value<String>? failure,
    Value<String>? summary,
    Value<String>? picksJson,
    Value<int>? rounds,
    Value<int>? tokens,
    Value<int>? rowid,
  }) {
    return AiFindRecordsCompanion(
      id: id ?? this.id,
      description: description ?? this.description,
      depth: depth ?? this.depth,
      createdAt: createdAt ?? this.createdAt,
      outcome: outcome ?? this.outcome,
      failure: failure ?? this.failure,
      summary: summary ?? this.summary,
      picksJson: picksJson ?? this.picksJson,
      rounds: rounds ?? this.rounds,
      tokens: tokens ?? this.tokens,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (depth.present) {
      map['depth'] = Variable<String>(depth.value);
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<int>(createdAt.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $AiFindRecordsTable.$converteroutcome.toSql(outcome.value),
      );
    }
    if (failure.present) {
      map['failure'] = Variable<String>(failure.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (picksJson.present) {
      map['picks'] = Variable<String>(picksJson.value);
    }
    if (rounds.present) {
      map['rounds'] = Variable<int>(rounds.value);
    }
    if (tokens.present) {
      map['tokens'] = Variable<int>(tokens.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiFindRecordsCompanion(')
          ..write('id: $id, ')
          ..write('description: $description, ')
          ..write('depth: $depth, ')
          ..write('createdAt: $createdAt, ')
          ..write('outcome: $outcome, ')
          ..write('failure: $failure, ')
          ..write('summary: $summary, ')
          ..write('picksJson: $picksJson, ')
          ..write('rounds: $rounds, ')
          ..write('tokens: $tokens, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class _$AiFindRecordInsertable implements Insertable<AiFindRecord> {
  AiFindRecord _object;
  _$AiFindRecordInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return AiFindRecordsCompanion(
      id: Value(_object.id),
      description: Value(_object.description),
      depth: Value(_object.depth),
      createdAt: Value(_object.createdAt),
      outcome: Value(_object.outcome),
      failure: Value(_object.failure),
      summary: Value(_object.summary),
      picksJson: Value(_object.picksJson),
      rounds: Value(_object.rounds),
      tokens: Value(_object.tokens),
    ).toColumns(false);
  }
}

extension AiFindRecordToInsertable on AiFindRecord {
  _$AiFindRecordInsertable toInsertable() {
    return _$AiFindRecordInsertable(this);
  }
}

class $ReadingStatusesTable extends ReadingStatuses
    with TableInfo<$ReadingStatusesTable, ReadingStatusRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingStatusesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recordNameMeta = const VerificationMeta(
    'recordName',
  );
  @override
  late final GeneratedColumn<String> recordName = GeneratedColumn<String>(
    'recordName',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'bookUrl',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BookReadingStatus?, String>
  status = GeneratedColumn<String>(
    'status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<BookReadingStatus?>($ReadingStatusesTable.$converterstatusn);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updatedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastChapterPromptedAtMeta =
      const VerificationMeta('lastChapterPromptedAt');
  @override
  late final GeneratedColumn<int> lastChapterPromptedAt = GeneratedColumn<int>(
    'lastChapterPromptedAt',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    recordName,
    bookUrl,
    status,
    updatedAt,
    lastChapterPromptedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_statuses';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingStatusRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('recordName')) {
      context.handle(
        _recordNameMeta,
        recordName.isAcceptableOrUnknown(data['recordName']!, _recordNameMeta),
      );
    } else if (isInserting) {
      context.missing(_recordNameMeta);
    }
    if (data.containsKey('bookUrl')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['bookUrl']!, _bookUrlMeta),
      );
    }
    if (data.containsKey('updatedAt')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updatedAt']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('lastChapterPromptedAt')) {
      context.handle(
        _lastChapterPromptedAtMeta,
        lastChapterPromptedAt.isAcceptableOrUnknown(
          data['lastChapterPromptedAt']!,
          _lastChapterPromptedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {recordName};
  @override
  ReadingStatusRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingStatusRow(
      recordName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recordName'],
      )!,
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookUrl'],
      ),
      status: $ReadingStatusesTable.$converterstatusn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        ),
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updatedAt'],
      )!,
      lastChapterPromptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lastChapterPromptedAt'],
      ),
    );
  }

  @override
  $ReadingStatusesTable createAlias(String alias) {
    return $ReadingStatusesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BookReadingStatus, String, String>
  $converterstatus = const EnumNameConverter<BookReadingStatus>(
    BookReadingStatus.values,
  );
  static JsonTypeConverter2<BookReadingStatus?, String?, String?>
  $converterstatusn = JsonTypeConverter2.asNullable($converterstatus);
}

class ReadingStatusRow extends DataClass
    implements Insertable<ReadingStatusRow> {
  final String recordName;
  final String? bookUrl;
  final BookReadingStatus? status;
  final int updatedAt;
  final int? lastChapterPromptedAt;
  const ReadingStatusRow({
    required this.recordName,
    this.bookUrl,
    this.status,
    required this.updatedAt,
    this.lastChapterPromptedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['recordName'] = Variable<String>(recordName);
    if (!nullToAbsent || bookUrl != null) {
      map['bookUrl'] = Variable<String>(bookUrl);
    }
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(
        $ReadingStatusesTable.$converterstatusn.toSql(status),
      );
    }
    map['updatedAt'] = Variable<int>(updatedAt);
    if (!nullToAbsent || lastChapterPromptedAt != null) {
      map['lastChapterPromptedAt'] = Variable<int>(lastChapterPromptedAt);
    }
    return map;
  }

  ReadingStatusesCompanion toCompanion(bool nullToAbsent) {
    return ReadingStatusesCompanion(
      recordName: Value(recordName),
      bookUrl: bookUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(bookUrl),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      updatedAt: Value(updatedAt),
      lastChapterPromptedAt: lastChapterPromptedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastChapterPromptedAt),
    );
  }

  factory ReadingStatusRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingStatusRow(
      recordName: serializer.fromJson<String>(json['recordName']),
      bookUrl: serializer.fromJson<String?>(json['bookUrl']),
      status: $ReadingStatusesTable.$converterstatusn.fromJson(
        serializer.fromJson<String?>(json['status']),
      ),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      lastChapterPromptedAt: serializer.fromJson<int?>(
        json['lastChapterPromptedAt'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recordName': serializer.toJson<String>(recordName),
      'bookUrl': serializer.toJson<String?>(bookUrl),
      'status': serializer.toJson<String?>(
        $ReadingStatusesTable.$converterstatusn.toJson(status),
      ),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'lastChapterPromptedAt': serializer.toJson<int?>(lastChapterPromptedAt),
    };
  }

  ReadingStatusRow copyWith({
    String? recordName,
    Value<String?> bookUrl = const Value.absent(),
    Value<BookReadingStatus?> status = const Value.absent(),
    int? updatedAt,
    Value<int?> lastChapterPromptedAt = const Value.absent(),
  }) => ReadingStatusRow(
    recordName: recordName ?? this.recordName,
    bookUrl: bookUrl.present ? bookUrl.value : this.bookUrl,
    status: status.present ? status.value : this.status,
    updatedAt: updatedAt ?? this.updatedAt,
    lastChapterPromptedAt: lastChapterPromptedAt.present
        ? lastChapterPromptedAt.value
        : this.lastChapterPromptedAt,
  );
  ReadingStatusRow copyWithCompanion(ReadingStatusesCompanion data) {
    return ReadingStatusRow(
      recordName: data.recordName.present
          ? data.recordName.value
          : this.recordName,
      bookUrl: data.bookUrl.present ? data.bookUrl.value : this.bookUrl,
      status: data.status.present ? data.status.value : this.status,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastChapterPromptedAt: data.lastChapterPromptedAt.present
          ? data.lastChapterPromptedAt.value
          : this.lastChapterPromptedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingStatusRow(')
          ..write('recordName: $recordName, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('status: $status, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastChapterPromptedAt: $lastChapterPromptedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    recordName,
    bookUrl,
    status,
    updatedAt,
    lastChapterPromptedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingStatusRow &&
          other.recordName == this.recordName &&
          other.bookUrl == this.bookUrl &&
          other.status == this.status &&
          other.updatedAt == this.updatedAt &&
          other.lastChapterPromptedAt == this.lastChapterPromptedAt);
}

class ReadingStatusesCompanion extends UpdateCompanion<ReadingStatusRow> {
  final Value<String> recordName;
  final Value<String?> bookUrl;
  final Value<BookReadingStatus?> status;
  final Value<int> updatedAt;
  final Value<int?> lastChapterPromptedAt;
  final Value<int> rowid;
  const ReadingStatusesCompanion({
    this.recordName = const Value.absent(),
    this.bookUrl = const Value.absent(),
    this.status = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastChapterPromptedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingStatusesCompanion.insert({
    required String recordName,
    this.bookUrl = const Value.absent(),
    this.status = const Value.absent(),
    required int updatedAt,
    this.lastChapterPromptedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : recordName = Value(recordName),
       updatedAt = Value(updatedAt);
  static Insertable<ReadingStatusRow> custom({
    Expression<String>? recordName,
    Expression<String>? bookUrl,
    Expression<String>? status,
    Expression<int>? updatedAt,
    Expression<int>? lastChapterPromptedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (recordName != null) 'recordName': recordName,
      if (bookUrl != null) 'bookUrl': bookUrl,
      if (status != null) 'status': status,
      if (updatedAt != null) 'updatedAt': updatedAt,
      if (lastChapterPromptedAt != null)
        'lastChapterPromptedAt': lastChapterPromptedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingStatusesCompanion copyWith({
    Value<String>? recordName,
    Value<String?>? bookUrl,
    Value<BookReadingStatus?>? status,
    Value<int>? updatedAt,
    Value<int?>? lastChapterPromptedAt,
    Value<int>? rowid,
  }) {
    return ReadingStatusesCompanion(
      recordName: recordName ?? this.recordName,
      bookUrl: bookUrl ?? this.bookUrl,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
      lastChapterPromptedAt:
          lastChapterPromptedAt ?? this.lastChapterPromptedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (recordName.present) {
      map['recordName'] = Variable<String>(recordName.value);
    }
    if (bookUrl.present) {
      map['bookUrl'] = Variable<String>(bookUrl.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ReadingStatusesTable.$converterstatusn.toSql(status.value),
      );
    }
    if (updatedAt.present) {
      map['updatedAt'] = Variable<int>(updatedAt.value);
    }
    if (lastChapterPromptedAt.present) {
      map['lastChapterPromptedAt'] = Variable<int>(lastChapterPromptedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingStatusesCompanion(')
          ..write('recordName: $recordName, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('status: $status, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastChapterPromptedAt: $lastChapterPromptedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecommendationFeedbackTable extends RecommendationFeedback
    with TableInfo<$RecommendationFeedbackTable, RecommendationFeedbackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecommendationFeedbackTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recordNameMeta = const VerificationMeta(
    'recordName',
  );
  @override
  late final GeneratedColumn<String> recordName = GeneratedColumn<String>(
    'recordName',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'bookUrl',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookNameMeta = const VerificationMeta(
    'bookName',
  );
  @override
  late final GeneratedColumn<String> bookName = GeneratedColumn<String>(
    'bookName',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<
    RecommendationFeedbackAction,
    String
  >
  action =
      GeneratedColumn<String>(
        'action',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RecommendationFeedbackAction>(
        $RecommendationFeedbackTable.$converteraction,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'createdAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    recordName,
    bookUrl,
    bookName,
    author,
    kind,
    action,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recommendation_feedback';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecommendationFeedbackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('recordName')) {
      context.handle(
        _recordNameMeta,
        recordName.isAcceptableOrUnknown(data['recordName']!, _recordNameMeta),
      );
    } else if (isInserting) {
      context.missing(_recordNameMeta);
    }
    if (data.containsKey('bookUrl')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['bookUrl']!, _bookUrlMeta),
      );
    }
    if (data.containsKey('bookName')) {
      context.handle(
        _bookNameMeta,
        bookName.isAcceptableOrUnknown(data['bookName']!, _bookNameMeta),
      );
    } else if (isInserting) {
      context.missing(_bookNameMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('createdAt')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {recordName, action};
  @override
  RecommendationFeedbackRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecommendationFeedbackRow(
      recordName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recordName'],
      )!,
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookUrl'],
      ),
      bookName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookName'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      ),
      action: $RecommendationFeedbackTable.$converteraction.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}action'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}createdAt'],
      )!,
    );
  }

  @override
  $RecommendationFeedbackTable createAlias(String alias) {
    return $RecommendationFeedbackTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RecommendationFeedbackAction, String, String>
  $converteraction = const EnumNameConverter<RecommendationFeedbackAction>(
    RecommendationFeedbackAction.values,
  );
}

class RecommendationFeedbackRow extends DataClass
    implements Insertable<RecommendationFeedbackRow> {
  final String recordName;
  final String? bookUrl;
  final String bookName;
  final String? author;
  final String? kind;
  final RecommendationFeedbackAction action;
  final int createdAt;
  const RecommendationFeedbackRow({
    required this.recordName,
    this.bookUrl,
    required this.bookName,
    this.author,
    this.kind,
    required this.action,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['recordName'] = Variable<String>(recordName);
    if (!nullToAbsent || bookUrl != null) {
      map['bookUrl'] = Variable<String>(bookUrl);
    }
    map['bookName'] = Variable<String>(bookName);
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    {
      map['action'] = Variable<String>(
        $RecommendationFeedbackTable.$converteraction.toSql(action),
      );
    }
    map['createdAt'] = Variable<int>(createdAt);
    return map;
  }

  RecommendationFeedbackCompanion toCompanion(bool nullToAbsent) {
    return RecommendationFeedbackCompanion(
      recordName: Value(recordName),
      bookUrl: bookUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(bookUrl),
      bookName: Value(bookName),
      author: author == null && nullToAbsent
          ? const Value.absent()
          : Value(author),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      action: Value(action),
      createdAt: Value(createdAt),
    );
  }

  factory RecommendationFeedbackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecommendationFeedbackRow(
      recordName: serializer.fromJson<String>(json['recordName']),
      bookUrl: serializer.fromJson<String?>(json['bookUrl']),
      bookName: serializer.fromJson<String>(json['bookName']),
      author: serializer.fromJson<String?>(json['author']),
      kind: serializer.fromJson<String?>(json['kind']),
      action: $RecommendationFeedbackTable.$converteraction.fromJson(
        serializer.fromJson<String>(json['action']),
      ),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recordName': serializer.toJson<String>(recordName),
      'bookUrl': serializer.toJson<String?>(bookUrl),
      'bookName': serializer.toJson<String>(bookName),
      'author': serializer.toJson<String?>(author),
      'kind': serializer.toJson<String?>(kind),
      'action': serializer.toJson<String>(
        $RecommendationFeedbackTable.$converteraction.toJson(action),
      ),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  RecommendationFeedbackRow copyWith({
    String? recordName,
    Value<String?> bookUrl = const Value.absent(),
    String? bookName,
    Value<String?> author = const Value.absent(),
    Value<String?> kind = const Value.absent(),
    RecommendationFeedbackAction? action,
    int? createdAt,
  }) => RecommendationFeedbackRow(
    recordName: recordName ?? this.recordName,
    bookUrl: bookUrl.present ? bookUrl.value : this.bookUrl,
    bookName: bookName ?? this.bookName,
    author: author.present ? author.value : this.author,
    kind: kind.present ? kind.value : this.kind,
    action: action ?? this.action,
    createdAt: createdAt ?? this.createdAt,
  );
  RecommendationFeedbackRow copyWithCompanion(
    RecommendationFeedbackCompanion data,
  ) {
    return RecommendationFeedbackRow(
      recordName: data.recordName.present
          ? data.recordName.value
          : this.recordName,
      bookUrl: data.bookUrl.present ? data.bookUrl.value : this.bookUrl,
      bookName: data.bookName.present ? data.bookName.value : this.bookName,
      author: data.author.present ? data.author.value : this.author,
      kind: data.kind.present ? data.kind.value : this.kind,
      action: data.action.present ? data.action.value : this.action,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecommendationFeedbackRow(')
          ..write('recordName: $recordName, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('bookName: $bookName, ')
          ..write('author: $author, ')
          ..write('kind: $kind, ')
          ..write('action: $action, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    recordName,
    bookUrl,
    bookName,
    author,
    kind,
    action,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecommendationFeedbackRow &&
          other.recordName == this.recordName &&
          other.bookUrl == this.bookUrl &&
          other.bookName == this.bookName &&
          other.author == this.author &&
          other.kind == this.kind &&
          other.action == this.action &&
          other.createdAt == this.createdAt);
}

class RecommendationFeedbackCompanion
    extends UpdateCompanion<RecommendationFeedbackRow> {
  final Value<String> recordName;
  final Value<String?> bookUrl;
  final Value<String> bookName;
  final Value<String?> author;
  final Value<String?> kind;
  final Value<RecommendationFeedbackAction> action;
  final Value<int> createdAt;
  final Value<int> rowid;
  const RecommendationFeedbackCompanion({
    this.recordName = const Value.absent(),
    this.bookUrl = const Value.absent(),
    this.bookName = const Value.absent(),
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    this.action = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecommendationFeedbackCompanion.insert({
    required String recordName,
    this.bookUrl = const Value.absent(),
    required String bookName,
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    required RecommendationFeedbackAction action,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : recordName = Value(recordName),
       bookName = Value(bookName),
       action = Value(action),
       createdAt = Value(createdAt);
  static Insertable<RecommendationFeedbackRow> custom({
    Expression<String>? recordName,
    Expression<String>? bookUrl,
    Expression<String>? bookName,
    Expression<String>? author,
    Expression<String>? kind,
    Expression<String>? action,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (recordName != null) 'recordName': recordName,
      if (bookUrl != null) 'bookUrl': bookUrl,
      if (bookName != null) 'bookName': bookName,
      if (author != null) 'author': author,
      if (kind != null) 'kind': kind,
      if (action != null) 'action': action,
      if (createdAt != null) 'createdAt': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecommendationFeedbackCompanion copyWith({
    Value<String>? recordName,
    Value<String?>? bookUrl,
    Value<String>? bookName,
    Value<String?>? author,
    Value<String?>? kind,
    Value<RecommendationFeedbackAction>? action,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return RecommendationFeedbackCompanion(
      recordName: recordName ?? this.recordName,
      bookUrl: bookUrl ?? this.bookUrl,
      bookName: bookName ?? this.bookName,
      author: author ?? this.author,
      kind: kind ?? this.kind,
      action: action ?? this.action,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (recordName.present) {
      map['recordName'] = Variable<String>(recordName.value);
    }
    if (bookUrl.present) {
      map['bookUrl'] = Variable<String>(bookUrl.value);
    }
    if (bookName.present) {
      map['bookName'] = Variable<String>(bookName.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(
        $RecommendationFeedbackTable.$converteraction.toSql(action.value),
      );
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecommendationFeedbackCompanion(')
          ..write('recordName: $recordName, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('bookName: $bookName, ')
          ..write('author: $author, ')
          ..write('kind: $kind, ')
          ..write('action: $action, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecommendationRunsTable extends RecommendationRuns
    with TableInfo<$RecommendationRunsTable, RecommendationRunRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecommendationRunsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'createdAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expiresAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileHashMeta = const VerificationMeta(
    'profileHash',
  );
  @override
  late final GeneratedColumn<String> profileHash = GeneratedColumn<String>(
    'profileHash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileJsonMeta = const VerificationMeta(
    'profileJson',
  );
  @override
  late final GeneratedColumn<String> profileJson = GeneratedColumn<String>(
    'profileJson',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seedsJsonMeta = const VerificationMeta(
    'seedsJson',
  );
  @override
  late final GeneratedColumn<String> seedsJson = GeneratedColumn<String>(
    'seedsJson',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _aiRerankEnabledMeta = const VerificationMeta(
    'aiRerankEnabled',
  );
  @override
  late final GeneratedColumn<bool> aiRerankEnabled = GeneratedColumn<bool>(
    'aiRerankEnabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("aiRerankEnabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _aiModelMeta = const VerificationMeta(
    'aiModel',
  );
  @override
  late final GeneratedColumn<String> aiModel = GeneratedColumn<String>(
    'aiModel',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiErrorMeta = const VerificationMeta(
    'aiError',
  );
  @override
  late final GeneratedColumn<String> aiError = GeneratedColumn<String>(
    'aiError',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    expiresAt,
    profileHash,
    profileJson,
    seedsJson,
    aiRerankEnabled,
    aiModel,
    aiError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recommendation_runs';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecommendationRunRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('createdAt')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('expiresAt')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expiresAt']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('profileHash')) {
      context.handle(
        _profileHashMeta,
        profileHash.isAcceptableOrUnknown(
          data['profileHash']!,
          _profileHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_profileHashMeta);
    }
    if (data.containsKey('profileJson')) {
      context.handle(
        _profileJsonMeta,
        profileJson.isAcceptableOrUnknown(
          data['profileJson']!,
          _profileJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_profileJsonMeta);
    }
    if (data.containsKey('seedsJson')) {
      context.handle(
        _seedsJsonMeta,
        seedsJson.isAcceptableOrUnknown(data['seedsJson']!, _seedsJsonMeta),
      );
    }
    if (data.containsKey('aiRerankEnabled')) {
      context.handle(
        _aiRerankEnabledMeta,
        aiRerankEnabled.isAcceptableOrUnknown(
          data['aiRerankEnabled']!,
          _aiRerankEnabledMeta,
        ),
      );
    }
    if (data.containsKey('aiModel')) {
      context.handle(
        _aiModelMeta,
        aiModel.isAcceptableOrUnknown(data['aiModel']!, _aiModelMeta),
      );
    }
    if (data.containsKey('aiError')) {
      context.handle(
        _aiErrorMeta,
        aiError.isAcceptableOrUnknown(data['aiError']!, _aiErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecommendationRunRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecommendationRunRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}createdAt'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expiresAt'],
      )!,
      profileHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profileHash'],
      )!,
      profileJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profileJson'],
      )!,
      seedsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seedsJson'],
      )!,
      aiRerankEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}aiRerankEnabled'],
      )!,
      aiModel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aiModel'],
      ),
      aiError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aiError'],
      ),
    );
  }

  @override
  $RecommendationRunsTable createAlias(String alias) {
    return $RecommendationRunsTable(attachedDatabase, alias);
  }
}

class RecommendationRunRow extends DataClass
    implements Insertable<RecommendationRunRow> {
  final String id;
  final int createdAt;
  final int expiresAt;
  final String profileHash;
  final String profileJson;
  final String seedsJson;
  final bool aiRerankEnabled;
  final String? aiModel;
  final String? aiError;
  const RecommendationRunRow({
    required this.id,
    required this.createdAt,
    required this.expiresAt,
    required this.profileHash,
    required this.profileJson,
    required this.seedsJson,
    required this.aiRerankEnabled,
    this.aiModel,
    this.aiError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['createdAt'] = Variable<int>(createdAt);
    map['expiresAt'] = Variable<int>(expiresAt);
    map['profileHash'] = Variable<String>(profileHash);
    map['profileJson'] = Variable<String>(profileJson);
    map['seedsJson'] = Variable<String>(seedsJson);
    map['aiRerankEnabled'] = Variable<bool>(aiRerankEnabled);
    if (!nullToAbsent || aiModel != null) {
      map['aiModel'] = Variable<String>(aiModel);
    }
    if (!nullToAbsent || aiError != null) {
      map['aiError'] = Variable<String>(aiError);
    }
    return map;
  }

  RecommendationRunsCompanion toCompanion(bool nullToAbsent) {
    return RecommendationRunsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      expiresAt: Value(expiresAt),
      profileHash: Value(profileHash),
      profileJson: Value(profileJson),
      seedsJson: Value(seedsJson),
      aiRerankEnabled: Value(aiRerankEnabled),
      aiModel: aiModel == null && nullToAbsent
          ? const Value.absent()
          : Value(aiModel),
      aiError: aiError == null && nullToAbsent
          ? const Value.absent()
          : Value(aiError),
    );
  }

  factory RecommendationRunRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecommendationRunRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      expiresAt: serializer.fromJson<int>(json['expiresAt']),
      profileHash: serializer.fromJson<String>(json['profileHash']),
      profileJson: serializer.fromJson<String>(json['profileJson']),
      seedsJson: serializer.fromJson<String>(json['seedsJson']),
      aiRerankEnabled: serializer.fromJson<bool>(json['aiRerankEnabled']),
      aiModel: serializer.fromJson<String?>(json['aiModel']),
      aiError: serializer.fromJson<String?>(json['aiError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'expiresAt': serializer.toJson<int>(expiresAt),
      'profileHash': serializer.toJson<String>(profileHash),
      'profileJson': serializer.toJson<String>(profileJson),
      'seedsJson': serializer.toJson<String>(seedsJson),
      'aiRerankEnabled': serializer.toJson<bool>(aiRerankEnabled),
      'aiModel': serializer.toJson<String?>(aiModel),
      'aiError': serializer.toJson<String?>(aiError),
    };
  }

  RecommendationRunRow copyWith({
    String? id,
    int? createdAt,
    int? expiresAt,
    String? profileHash,
    String? profileJson,
    String? seedsJson,
    bool? aiRerankEnabled,
    Value<String?> aiModel = const Value.absent(),
    Value<String?> aiError = const Value.absent(),
  }) => RecommendationRunRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    expiresAt: expiresAt ?? this.expiresAt,
    profileHash: profileHash ?? this.profileHash,
    profileJson: profileJson ?? this.profileJson,
    seedsJson: seedsJson ?? this.seedsJson,
    aiRerankEnabled: aiRerankEnabled ?? this.aiRerankEnabled,
    aiModel: aiModel.present ? aiModel.value : this.aiModel,
    aiError: aiError.present ? aiError.value : this.aiError,
  );
  RecommendationRunRow copyWithCompanion(RecommendationRunsCompanion data) {
    return RecommendationRunRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      profileHash: data.profileHash.present
          ? data.profileHash.value
          : this.profileHash,
      profileJson: data.profileJson.present
          ? data.profileJson.value
          : this.profileJson,
      seedsJson: data.seedsJson.present ? data.seedsJson.value : this.seedsJson,
      aiRerankEnabled: data.aiRerankEnabled.present
          ? data.aiRerankEnabled.value
          : this.aiRerankEnabled,
      aiModel: data.aiModel.present ? data.aiModel.value : this.aiModel,
      aiError: data.aiError.present ? data.aiError.value : this.aiError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecommendationRunRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('profileHash: $profileHash, ')
          ..write('profileJson: $profileJson, ')
          ..write('seedsJson: $seedsJson, ')
          ..write('aiRerankEnabled: $aiRerankEnabled, ')
          ..write('aiModel: $aiModel, ')
          ..write('aiError: $aiError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    expiresAt,
    profileHash,
    profileJson,
    seedsJson,
    aiRerankEnabled,
    aiModel,
    aiError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecommendationRunRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.expiresAt == this.expiresAt &&
          other.profileHash == this.profileHash &&
          other.profileJson == this.profileJson &&
          other.seedsJson == this.seedsJson &&
          other.aiRerankEnabled == this.aiRerankEnabled &&
          other.aiModel == this.aiModel &&
          other.aiError == this.aiError);
}

class RecommendationRunsCompanion
    extends UpdateCompanion<RecommendationRunRow> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> expiresAt;
  final Value<String> profileHash;
  final Value<String> profileJson;
  final Value<String> seedsJson;
  final Value<bool> aiRerankEnabled;
  final Value<String?> aiModel;
  final Value<String?> aiError;
  final Value<int> rowid;
  const RecommendationRunsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.profileHash = const Value.absent(),
    this.profileJson = const Value.absent(),
    this.seedsJson = const Value.absent(),
    this.aiRerankEnabled = const Value.absent(),
    this.aiModel = const Value.absent(),
    this.aiError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecommendationRunsCompanion.insert({
    required String id,
    required int createdAt,
    required int expiresAt,
    required String profileHash,
    required String profileJson,
    this.seedsJson = const Value.absent(),
    this.aiRerankEnabled = const Value.absent(),
    this.aiModel = const Value.absent(),
    this.aiError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       expiresAt = Value(expiresAt),
       profileHash = Value(profileHash),
       profileJson = Value(profileJson);
  static Insertable<RecommendationRunRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? expiresAt,
    Expression<String>? profileHash,
    Expression<String>? profileJson,
    Expression<String>? seedsJson,
    Expression<bool>? aiRerankEnabled,
    Expression<String>? aiModel,
    Expression<String>? aiError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'createdAt': createdAt,
      if (expiresAt != null) 'expiresAt': expiresAt,
      if (profileHash != null) 'profileHash': profileHash,
      if (profileJson != null) 'profileJson': profileJson,
      if (seedsJson != null) 'seedsJson': seedsJson,
      if (aiRerankEnabled != null) 'aiRerankEnabled': aiRerankEnabled,
      if (aiModel != null) 'aiModel': aiModel,
      if (aiError != null) 'aiError': aiError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecommendationRunsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? expiresAt,
    Value<String>? profileHash,
    Value<String>? profileJson,
    Value<String>? seedsJson,
    Value<bool>? aiRerankEnabled,
    Value<String?>? aiModel,
    Value<String?>? aiError,
    Value<int>? rowid,
  }) {
    return RecommendationRunsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      profileHash: profileHash ?? this.profileHash,
      profileJson: profileJson ?? this.profileJson,
      seedsJson: seedsJson ?? this.seedsJson,
      aiRerankEnabled: aiRerankEnabled ?? this.aiRerankEnabled,
      aiModel: aiModel ?? this.aiModel,
      aiError: aiError ?? this.aiError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<int>(createdAt.value);
    }
    if (expiresAt.present) {
      map['expiresAt'] = Variable<int>(expiresAt.value);
    }
    if (profileHash.present) {
      map['profileHash'] = Variable<String>(profileHash.value);
    }
    if (profileJson.present) {
      map['profileJson'] = Variable<String>(profileJson.value);
    }
    if (seedsJson.present) {
      map['seedsJson'] = Variable<String>(seedsJson.value);
    }
    if (aiRerankEnabled.present) {
      map['aiRerankEnabled'] = Variable<bool>(aiRerankEnabled.value);
    }
    if (aiModel.present) {
      map['aiModel'] = Variable<String>(aiModel.value);
    }
    if (aiError.present) {
      map['aiError'] = Variable<String>(aiError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecommendationRunsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('profileHash: $profileHash, ')
          ..write('profileJson: $profileJson, ')
          ..write('seedsJson: $seedsJson, ')
          ..write('aiRerankEnabled: $aiRerankEnabled, ')
          ..write('aiModel: $aiModel, ')
          ..write('aiError: $aiError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecommendationItemsTable extends RecommendationItems
    with TableInfo<$RecommendationItemsTable, RecommendationItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecommendationItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _runIdMeta = const VerificationMeta('runId');
  @override
  late final GeneratedColumn<String> runId = GeneratedColumn<String>(
    'runId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookKeyMeta = const VerificationMeta(
    'bookKey',
  );
  @override
  late final GeneratedColumn<String> bookKey = GeneratedColumn<String>(
    'bookKey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookTypeMeta = const VerificationMeta(
    'bookType',
  );
  @override
  late final GeneratedColumn<int> bookType = GeneratedColumn<int>(
    'bookType',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _coverUrlMeta = const VerificationMeta(
    'coverUrl',
  );
  @override
  late final GeneratedColumn<String> coverUrl = GeneratedColumn<String>(
    'coverUrl',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _introMeta = const VerificationMeta('intro');
  @override
  late final GeneratedColumn<String> intro = GeneratedColumn<String>(
    'intro',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wordCountMeta = const VerificationMeta(
    'wordCount',
  );
  @override
  late final GeneratedColumn<String> wordCount = GeneratedColumn<String>(
    'wordCount',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'bookUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originNameMeta = const VerificationMeta(
    'originName',
  );
  @override
  late final GeneratedColumn<String> originName = GeneratedColumn<String>(
    'originName',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originsJsonMeta = const VerificationMeta(
    'originsJson',
  );
  @override
  late final GeneratedColumn<String> originsJson = GeneratedColumn<String>(
    'originsJson',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _signalsJsonMeta = const VerificationMeta(
    'signalsJson',
  );
  @override
  late final GeneratedColumn<String> signalsJson = GeneratedColumn<String>(
    'signalsJson',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RecommendationProvenance, String>
  provenance =
      GeneratedColumn<String>(
        'provenance',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RecommendationProvenance>(
        $RecommendationItemsTable.$converterprovenance,
      );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  @override
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expiresAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    runId,
    bookKey,
    title,
    author,
    kind,
    bookType,
    coverUrl,
    intro,
    wordCount,
    bookUrl,
    origin,
    originName,
    originsJson,
    score,
    reason,
    signalsJson,
    provenance,
    rank,
    expiresAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recommendation_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecommendationItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('runId')) {
      context.handle(
        _runIdMeta,
        runId.isAcceptableOrUnknown(data['runId']!, _runIdMeta),
      );
    } else if (isInserting) {
      context.missing(_runIdMeta);
    }
    if (data.containsKey('bookKey')) {
      context.handle(
        _bookKeyMeta,
        bookKey.isAcceptableOrUnknown(data['bookKey']!, _bookKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_bookKeyMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('bookType')) {
      context.handle(
        _bookTypeMeta,
        bookType.isAcceptableOrUnknown(data['bookType']!, _bookTypeMeta),
      );
    }
    if (data.containsKey('coverUrl')) {
      context.handle(
        _coverUrlMeta,
        coverUrl.isAcceptableOrUnknown(data['coverUrl']!, _coverUrlMeta),
      );
    }
    if (data.containsKey('intro')) {
      context.handle(
        _introMeta,
        intro.isAcceptableOrUnknown(data['intro']!, _introMeta),
      );
    }
    if (data.containsKey('wordCount')) {
      context.handle(
        _wordCountMeta,
        wordCount.isAcceptableOrUnknown(data['wordCount']!, _wordCountMeta),
      );
    }
    if (data.containsKey('bookUrl')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['bookUrl']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('originName')) {
      context.handle(
        _originNameMeta,
        originName.isAcceptableOrUnknown(data['originName']!, _originNameMeta),
      );
    }
    if (data.containsKey('originsJson')) {
      context.handle(
        _originsJsonMeta,
        originsJson.isAcceptableOrUnknown(
          data['originsJson']!,
          _originsJsonMeta,
        ),
      );
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('signalsJson')) {
      context.handle(
        _signalsJsonMeta,
        signalsJson.isAcceptableOrUnknown(
          data['signalsJson']!,
          _signalsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_signalsJsonMeta);
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    if (data.containsKey('expiresAt')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expiresAt']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecommendationItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecommendationItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      runId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}runId'],
      )!,
      bookKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookKey'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      ),
      bookType: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bookType'],
      )!,
      coverUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coverUrl'],
      ),
      intro: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intro'],
      ),
      wordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wordCount'],
      ),
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookUrl'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      originName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}originName'],
      ),
      originsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}originsJson'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      signalsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signalsJson'],
      )!,
      provenance: $RecommendationItemsTable.$converterprovenance.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}provenance'],
        )!,
      ),
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expiresAt'],
      )!,
    );
  }

  @override
  $RecommendationItemsTable createAlias(String alias) {
    return $RecommendationItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RecommendationProvenance, String, String>
  $converterprovenance = const EnumNameConverter<RecommendationProvenance>(
    RecommendationProvenance.values,
  );
}

class RecommendationItemRow extends DataClass
    implements Insertable<RecommendationItemRow> {
  final int id;
  final String runId;
  final String bookKey;
  final String title;
  final String? author;
  final String? kind;
  final int bookType;
  final String? coverUrl;
  final String? intro;
  final String? wordCount;
  final String bookUrl;
  final String origin;
  final String? originName;
  final String originsJson;
  final double score;
  final String reason;
  final String signalsJson;
  final RecommendationProvenance provenance;
  final int rank;
  final int expiresAt;
  const RecommendationItemRow({
    required this.id,
    required this.runId,
    required this.bookKey,
    required this.title,
    this.author,
    this.kind,
    required this.bookType,
    this.coverUrl,
    this.intro,
    this.wordCount,
    required this.bookUrl,
    required this.origin,
    this.originName,
    required this.originsJson,
    required this.score,
    required this.reason,
    required this.signalsJson,
    required this.provenance,
    required this.rank,
    required this.expiresAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['runId'] = Variable<String>(runId);
    map['bookKey'] = Variable<String>(bookKey);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    map['bookType'] = Variable<int>(bookType);
    if (!nullToAbsent || coverUrl != null) {
      map['coverUrl'] = Variable<String>(coverUrl);
    }
    if (!nullToAbsent || intro != null) {
      map['intro'] = Variable<String>(intro);
    }
    if (!nullToAbsent || wordCount != null) {
      map['wordCount'] = Variable<String>(wordCount);
    }
    map['bookUrl'] = Variable<String>(bookUrl);
    map['origin'] = Variable<String>(origin);
    if (!nullToAbsent || originName != null) {
      map['originName'] = Variable<String>(originName);
    }
    map['originsJson'] = Variable<String>(originsJson);
    map['score'] = Variable<double>(score);
    map['reason'] = Variable<String>(reason);
    map['signalsJson'] = Variable<String>(signalsJson);
    {
      map['provenance'] = Variable<String>(
        $RecommendationItemsTable.$converterprovenance.toSql(provenance),
      );
    }
    map['rank'] = Variable<int>(rank);
    map['expiresAt'] = Variable<int>(expiresAt);
    return map;
  }

  RecommendationItemsCompanion toCompanion(bool nullToAbsent) {
    return RecommendationItemsCompanion(
      id: Value(id),
      runId: Value(runId),
      bookKey: Value(bookKey),
      title: Value(title),
      author: author == null && nullToAbsent
          ? const Value.absent()
          : Value(author),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      bookType: Value(bookType),
      coverUrl: coverUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(coverUrl),
      intro: intro == null && nullToAbsent
          ? const Value.absent()
          : Value(intro),
      wordCount: wordCount == null && nullToAbsent
          ? const Value.absent()
          : Value(wordCount),
      bookUrl: Value(bookUrl),
      origin: Value(origin),
      originName: originName == null && nullToAbsent
          ? const Value.absent()
          : Value(originName),
      originsJson: Value(originsJson),
      score: Value(score),
      reason: Value(reason),
      signalsJson: Value(signalsJson),
      provenance: Value(provenance),
      rank: Value(rank),
      expiresAt: Value(expiresAt),
    );
  }

  factory RecommendationItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecommendationItemRow(
      id: serializer.fromJson<int>(json['id']),
      runId: serializer.fromJson<String>(json['runId']),
      bookKey: serializer.fromJson<String>(json['bookKey']),
      title: serializer.fromJson<String>(json['title']),
      author: serializer.fromJson<String?>(json['author']),
      kind: serializer.fromJson<String?>(json['kind']),
      bookType: serializer.fromJson<int>(json['bookType']),
      coverUrl: serializer.fromJson<String?>(json['coverUrl']),
      intro: serializer.fromJson<String?>(json['intro']),
      wordCount: serializer.fromJson<String?>(json['wordCount']),
      bookUrl: serializer.fromJson<String>(json['bookUrl']),
      origin: serializer.fromJson<String>(json['origin']),
      originName: serializer.fromJson<String?>(json['originName']),
      originsJson: serializer.fromJson<String>(json['originsJson']),
      score: serializer.fromJson<double>(json['score']),
      reason: serializer.fromJson<String>(json['reason']),
      signalsJson: serializer.fromJson<String>(json['signalsJson']),
      provenance: $RecommendationItemsTable.$converterprovenance.fromJson(
        serializer.fromJson<String>(json['provenance']),
      ),
      rank: serializer.fromJson<int>(json['rank']),
      expiresAt: serializer.fromJson<int>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'runId': serializer.toJson<String>(runId),
      'bookKey': serializer.toJson<String>(bookKey),
      'title': serializer.toJson<String>(title),
      'author': serializer.toJson<String?>(author),
      'kind': serializer.toJson<String?>(kind),
      'bookType': serializer.toJson<int>(bookType),
      'coverUrl': serializer.toJson<String?>(coverUrl),
      'intro': serializer.toJson<String?>(intro),
      'wordCount': serializer.toJson<String?>(wordCount),
      'bookUrl': serializer.toJson<String>(bookUrl),
      'origin': serializer.toJson<String>(origin),
      'originName': serializer.toJson<String?>(originName),
      'originsJson': serializer.toJson<String>(originsJson),
      'score': serializer.toJson<double>(score),
      'reason': serializer.toJson<String>(reason),
      'signalsJson': serializer.toJson<String>(signalsJson),
      'provenance': serializer.toJson<String>(
        $RecommendationItemsTable.$converterprovenance.toJson(provenance),
      ),
      'rank': serializer.toJson<int>(rank),
      'expiresAt': serializer.toJson<int>(expiresAt),
    };
  }

  RecommendationItemRow copyWith({
    int? id,
    String? runId,
    String? bookKey,
    String? title,
    Value<String?> author = const Value.absent(),
    Value<String?> kind = const Value.absent(),
    int? bookType,
    Value<String?> coverUrl = const Value.absent(),
    Value<String?> intro = const Value.absent(),
    Value<String?> wordCount = const Value.absent(),
    String? bookUrl,
    String? origin,
    Value<String?> originName = const Value.absent(),
    String? originsJson,
    double? score,
    String? reason,
    String? signalsJson,
    RecommendationProvenance? provenance,
    int? rank,
    int? expiresAt,
  }) => RecommendationItemRow(
    id: id ?? this.id,
    runId: runId ?? this.runId,
    bookKey: bookKey ?? this.bookKey,
    title: title ?? this.title,
    author: author.present ? author.value : this.author,
    kind: kind.present ? kind.value : this.kind,
    bookType: bookType ?? this.bookType,
    coverUrl: coverUrl.present ? coverUrl.value : this.coverUrl,
    intro: intro.present ? intro.value : this.intro,
    wordCount: wordCount.present ? wordCount.value : this.wordCount,
    bookUrl: bookUrl ?? this.bookUrl,
    origin: origin ?? this.origin,
    originName: originName.present ? originName.value : this.originName,
    originsJson: originsJson ?? this.originsJson,
    score: score ?? this.score,
    reason: reason ?? this.reason,
    signalsJson: signalsJson ?? this.signalsJson,
    provenance: provenance ?? this.provenance,
    rank: rank ?? this.rank,
    expiresAt: expiresAt ?? this.expiresAt,
  );
  RecommendationItemRow copyWithCompanion(RecommendationItemsCompanion data) {
    return RecommendationItemRow(
      id: data.id.present ? data.id.value : this.id,
      runId: data.runId.present ? data.runId.value : this.runId,
      bookKey: data.bookKey.present ? data.bookKey.value : this.bookKey,
      title: data.title.present ? data.title.value : this.title,
      author: data.author.present ? data.author.value : this.author,
      kind: data.kind.present ? data.kind.value : this.kind,
      bookType: data.bookType.present ? data.bookType.value : this.bookType,
      coverUrl: data.coverUrl.present ? data.coverUrl.value : this.coverUrl,
      intro: data.intro.present ? data.intro.value : this.intro,
      wordCount: data.wordCount.present ? data.wordCount.value : this.wordCount,
      bookUrl: data.bookUrl.present ? data.bookUrl.value : this.bookUrl,
      origin: data.origin.present ? data.origin.value : this.origin,
      originName: data.originName.present
          ? data.originName.value
          : this.originName,
      originsJson: data.originsJson.present
          ? data.originsJson.value
          : this.originsJson,
      score: data.score.present ? data.score.value : this.score,
      reason: data.reason.present ? data.reason.value : this.reason,
      signalsJson: data.signalsJson.present
          ? data.signalsJson.value
          : this.signalsJson,
      provenance: data.provenance.present
          ? data.provenance.value
          : this.provenance,
      rank: data.rank.present ? data.rank.value : this.rank,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecommendationItemRow(')
          ..write('id: $id, ')
          ..write('runId: $runId, ')
          ..write('bookKey: $bookKey, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('kind: $kind, ')
          ..write('bookType: $bookType, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('intro: $intro, ')
          ..write('wordCount: $wordCount, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('origin: $origin, ')
          ..write('originName: $originName, ')
          ..write('originsJson: $originsJson, ')
          ..write('score: $score, ')
          ..write('reason: $reason, ')
          ..write('signalsJson: $signalsJson, ')
          ..write('provenance: $provenance, ')
          ..write('rank: $rank, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    runId,
    bookKey,
    title,
    author,
    kind,
    bookType,
    coverUrl,
    intro,
    wordCount,
    bookUrl,
    origin,
    originName,
    originsJson,
    score,
    reason,
    signalsJson,
    provenance,
    rank,
    expiresAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecommendationItemRow &&
          other.id == this.id &&
          other.runId == this.runId &&
          other.bookKey == this.bookKey &&
          other.title == this.title &&
          other.author == this.author &&
          other.kind == this.kind &&
          other.bookType == this.bookType &&
          other.coverUrl == this.coverUrl &&
          other.intro == this.intro &&
          other.wordCount == this.wordCount &&
          other.bookUrl == this.bookUrl &&
          other.origin == this.origin &&
          other.originName == this.originName &&
          other.originsJson == this.originsJson &&
          other.score == this.score &&
          other.reason == this.reason &&
          other.signalsJson == this.signalsJson &&
          other.provenance == this.provenance &&
          other.rank == this.rank &&
          other.expiresAt == this.expiresAt);
}

class RecommendationItemsCompanion
    extends UpdateCompanion<RecommendationItemRow> {
  final Value<int> id;
  final Value<String> runId;
  final Value<String> bookKey;
  final Value<String> title;
  final Value<String?> author;
  final Value<String?> kind;
  final Value<int> bookType;
  final Value<String?> coverUrl;
  final Value<String?> intro;
  final Value<String?> wordCount;
  final Value<String> bookUrl;
  final Value<String> origin;
  final Value<String?> originName;
  final Value<String> originsJson;
  final Value<double> score;
  final Value<String> reason;
  final Value<String> signalsJson;
  final Value<RecommendationProvenance> provenance;
  final Value<int> rank;
  final Value<int> expiresAt;
  const RecommendationItemsCompanion({
    this.id = const Value.absent(),
    this.runId = const Value.absent(),
    this.bookKey = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    this.bookType = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.intro = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.bookUrl = const Value.absent(),
    this.origin = const Value.absent(),
    this.originName = const Value.absent(),
    this.originsJson = const Value.absent(),
    this.score = const Value.absent(),
    this.reason = const Value.absent(),
    this.signalsJson = const Value.absent(),
    this.provenance = const Value.absent(),
    this.rank = const Value.absent(),
    this.expiresAt = const Value.absent(),
  });
  RecommendationItemsCompanion.insert({
    this.id = const Value.absent(),
    required String runId,
    required String bookKey,
    required String title,
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    this.bookType = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.intro = const Value.absent(),
    this.wordCount = const Value.absent(),
    required String bookUrl,
    required String origin,
    this.originName = const Value.absent(),
    this.originsJson = const Value.absent(),
    required double score,
    required String reason,
    required String signalsJson,
    required RecommendationProvenance provenance,
    required int rank,
    required int expiresAt,
  }) : runId = Value(runId),
       bookKey = Value(bookKey),
       title = Value(title),
       bookUrl = Value(bookUrl),
       origin = Value(origin),
       score = Value(score),
       reason = Value(reason),
       signalsJson = Value(signalsJson),
       provenance = Value(provenance),
       rank = Value(rank),
       expiresAt = Value(expiresAt);
  static Insertable<RecommendationItemRow> custom({
    Expression<int>? id,
    Expression<String>? runId,
    Expression<String>? bookKey,
    Expression<String>? title,
    Expression<String>? author,
    Expression<String>? kind,
    Expression<int>? bookType,
    Expression<String>? coverUrl,
    Expression<String>? intro,
    Expression<String>? wordCount,
    Expression<String>? bookUrl,
    Expression<String>? origin,
    Expression<String>? originName,
    Expression<String>? originsJson,
    Expression<double>? score,
    Expression<String>? reason,
    Expression<String>? signalsJson,
    Expression<String>? provenance,
    Expression<int>? rank,
    Expression<int>? expiresAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (runId != null) 'runId': runId,
      if (bookKey != null) 'bookKey': bookKey,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (kind != null) 'kind': kind,
      if (bookType != null) 'bookType': bookType,
      if (coverUrl != null) 'coverUrl': coverUrl,
      if (intro != null) 'intro': intro,
      if (wordCount != null) 'wordCount': wordCount,
      if (bookUrl != null) 'bookUrl': bookUrl,
      if (origin != null) 'origin': origin,
      if (originName != null) 'originName': originName,
      if (originsJson != null) 'originsJson': originsJson,
      if (score != null) 'score': score,
      if (reason != null) 'reason': reason,
      if (signalsJson != null) 'signalsJson': signalsJson,
      if (provenance != null) 'provenance': provenance,
      if (rank != null) 'rank': rank,
      if (expiresAt != null) 'expiresAt': expiresAt,
    });
  }

  RecommendationItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? runId,
    Value<String>? bookKey,
    Value<String>? title,
    Value<String?>? author,
    Value<String?>? kind,
    Value<int>? bookType,
    Value<String?>? coverUrl,
    Value<String?>? intro,
    Value<String?>? wordCount,
    Value<String>? bookUrl,
    Value<String>? origin,
    Value<String?>? originName,
    Value<String>? originsJson,
    Value<double>? score,
    Value<String>? reason,
    Value<String>? signalsJson,
    Value<RecommendationProvenance>? provenance,
    Value<int>? rank,
    Value<int>? expiresAt,
  }) {
    return RecommendationItemsCompanion(
      id: id ?? this.id,
      runId: runId ?? this.runId,
      bookKey: bookKey ?? this.bookKey,
      title: title ?? this.title,
      author: author ?? this.author,
      kind: kind ?? this.kind,
      bookType: bookType ?? this.bookType,
      coverUrl: coverUrl ?? this.coverUrl,
      intro: intro ?? this.intro,
      wordCount: wordCount ?? this.wordCount,
      bookUrl: bookUrl ?? this.bookUrl,
      origin: origin ?? this.origin,
      originName: originName ?? this.originName,
      originsJson: originsJson ?? this.originsJson,
      score: score ?? this.score,
      reason: reason ?? this.reason,
      signalsJson: signalsJson ?? this.signalsJson,
      provenance: provenance ?? this.provenance,
      rank: rank ?? this.rank,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (runId.present) {
      map['runId'] = Variable<String>(runId.value);
    }
    if (bookKey.present) {
      map['bookKey'] = Variable<String>(bookKey.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (bookType.present) {
      map['bookType'] = Variable<int>(bookType.value);
    }
    if (coverUrl.present) {
      map['coverUrl'] = Variable<String>(coverUrl.value);
    }
    if (intro.present) {
      map['intro'] = Variable<String>(intro.value);
    }
    if (wordCount.present) {
      map['wordCount'] = Variable<String>(wordCount.value);
    }
    if (bookUrl.present) {
      map['bookUrl'] = Variable<String>(bookUrl.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (originName.present) {
      map['originName'] = Variable<String>(originName.value);
    }
    if (originsJson.present) {
      map['originsJson'] = Variable<String>(originsJson.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (signalsJson.present) {
      map['signalsJson'] = Variable<String>(signalsJson.value);
    }
    if (provenance.present) {
      map['provenance'] = Variable<String>(
        $RecommendationItemsTable.$converterprovenance.toSql(provenance.value),
      );
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (expiresAt.present) {
      map['expiresAt'] = Variable<int>(expiresAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecommendationItemsCompanion(')
          ..write('id: $id, ')
          ..write('runId: $runId, ')
          ..write('bookKey: $bookKey, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('kind: $kind, ')
          ..write('bookType: $bookType, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('intro: $intro, ')
          ..write('wordCount: $wordCount, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('origin: $origin, ')
          ..write('originName: $originName, ')
          ..write('originsJson: $originsJson, ')
          ..write('score: $score, ')
          ..write('reason: $reason, ')
          ..write('signalsJson: $signalsJson, ')
          ..write('provenance: $provenance, ')
          ..write('rank: $rank, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }
}

class $ChapterQualityEntriesTable extends ChapterQualityEntries
    with TableInfo<$ChapterQualityEntriesTable, ChapterQualityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChapterQualityEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'bookUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIndexMeta = const VerificationMeta(
    'chapterIndex',
  );
  @override
  late final GeneratedColumn<int> chapterIndex = GeneratedColumn<int>(
    'chapterIndex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterUrlMeta = const VerificationMeta(
    'chapterUrl',
  );
  @override
  late final GeneratedColumn<String> chapterUrl = GeneratedColumn<String>(
    'chapterUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'contentHash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<String> confidence = GeneratedColumn<String>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _flagsJsonMeta = const VerificationMeta(
    'flagsJson',
  );
  @override
  late final GeneratedColumn<String> flagsJson = GeneratedColumn<String>(
    'flags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _reasonsJsonMeta = const VerificationMeta(
    'reasonsJson',
  );
  @override
  late final GeneratedColumn<String> reasonsJson = GeneratedColumn<String>(
    'reasons',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _metricsJsonMeta = const VerificationMeta(
    'metricsJson',
  );
  @override
  late final GeneratedColumn<String> metricsJson = GeneratedColumn<String>(
    'metrics',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _simhashMeta = const VerificationMeta(
    'simhash',
  );
  @override
  late final GeneratedColumn<String> simhash = GeneratedColumn<String>(
    'simhash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _repairedMeta = const VerificationMeta(
    'repaired',
  );
  @override
  late final GeneratedColumn<bool> repaired = GeneratedColumn<bool>(
    'repaired',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("repaired" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _displayedSourceOriginMeta =
      const VerificationMeta('displayedSourceOrigin');
  @override
  late final GeneratedColumn<String> displayedSourceOrigin =
      GeneratedColumn<String>(
        'displayedSourceOrigin',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _displayedSourceNameMeta =
      const VerificationMeta('displayedSourceName');
  @override
  late final GeneratedColumn<String> displayedSourceName =
      GeneratedColumn<String>(
        'displayedSourceName',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _displayedChapterUrlMeta =
      const VerificationMeta('displayedChapterUrl');
  @override
  late final GeneratedColumn<String> displayedChapterUrl =
      GeneratedColumn<String>(
        'displayedChapterUrl',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _displayedChapterIndexMeta =
      const VerificationMeta('displayedChapterIndex');
  @override
  late final GeneratedColumn<int> displayedChapterIndex = GeneratedColumn<int>(
    'displayedChapterIndex',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originalContentHashMeta =
      const VerificationMeta('originalContentHash');
  @override
  late final GeneratedColumn<String> originalContentHash =
      GeneratedColumn<String>(
        'originalContentHash',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _originalSourceOriginMeta =
      const VerificationMeta('originalSourceOrigin');
  @override
  late final GeneratedColumn<String> originalSourceOrigin =
      GeneratedColumn<String>(
        'originalSourceOrigin',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _originalSourceNameMeta =
      const VerificationMeta('originalSourceName');
  @override
  late final GeneratedColumn<String> originalSourceName =
      GeneratedColumn<String>(
        'originalSourceName',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _detectedAtMeta = const VerificationMeta(
    'detectedAt',
  );
  @override
  late final GeneratedColumn<int> detectedAt = GeneratedColumn<int>(
    'detectedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updatedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    origin,
    bookUrl,
    chapterIndex,
    chapterUrl,
    contentHash,
    kind,
    confidence,
    flagsJson,
    reasonsJson,
    metricsJson,
    simhash,
    repaired,
    displayedSourceOrigin,
    displayedSourceName,
    displayedChapterUrl,
    displayedChapterIndex,
    originalContentHash,
    originalSourceOrigin,
    originalSourceName,
    detectedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapter_quality_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChapterQualityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('bookUrl')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['bookUrl']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('chapterIndex')) {
      context.handle(
        _chapterIndexMeta,
        chapterIndex.isAcceptableOrUnknown(
          data['chapterIndex']!,
          _chapterIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chapterIndexMeta);
    }
    if (data.containsKey('chapterUrl')) {
      context.handle(
        _chapterUrlMeta,
        chapterUrl.isAcceptableOrUnknown(data['chapterUrl']!, _chapterUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterUrlMeta);
    }
    if (data.containsKey('contentHash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['contentHash']!,
          _contentHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentHashMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('flags')) {
      context.handle(
        _flagsJsonMeta,
        flagsJson.isAcceptableOrUnknown(data['flags']!, _flagsJsonMeta),
      );
    }
    if (data.containsKey('reasons')) {
      context.handle(
        _reasonsJsonMeta,
        reasonsJson.isAcceptableOrUnknown(data['reasons']!, _reasonsJsonMeta),
      );
    }
    if (data.containsKey('metrics')) {
      context.handle(
        _metricsJsonMeta,
        metricsJson.isAcceptableOrUnknown(data['metrics']!, _metricsJsonMeta),
      );
    }
    if (data.containsKey('simhash')) {
      context.handle(
        _simhashMeta,
        simhash.isAcceptableOrUnknown(data['simhash']!, _simhashMeta),
      );
    }
    if (data.containsKey('repaired')) {
      context.handle(
        _repairedMeta,
        repaired.isAcceptableOrUnknown(data['repaired']!, _repairedMeta),
      );
    }
    if (data.containsKey('displayedSourceOrigin')) {
      context.handle(
        _displayedSourceOriginMeta,
        displayedSourceOrigin.isAcceptableOrUnknown(
          data['displayedSourceOrigin']!,
          _displayedSourceOriginMeta,
        ),
      );
    }
    if (data.containsKey('displayedSourceName')) {
      context.handle(
        _displayedSourceNameMeta,
        displayedSourceName.isAcceptableOrUnknown(
          data['displayedSourceName']!,
          _displayedSourceNameMeta,
        ),
      );
    }
    if (data.containsKey('displayedChapterUrl')) {
      context.handle(
        _displayedChapterUrlMeta,
        displayedChapterUrl.isAcceptableOrUnknown(
          data['displayedChapterUrl']!,
          _displayedChapterUrlMeta,
        ),
      );
    }
    if (data.containsKey('displayedChapterIndex')) {
      context.handle(
        _displayedChapterIndexMeta,
        displayedChapterIndex.isAcceptableOrUnknown(
          data['displayedChapterIndex']!,
          _displayedChapterIndexMeta,
        ),
      );
    }
    if (data.containsKey('originalContentHash')) {
      context.handle(
        _originalContentHashMeta,
        originalContentHash.isAcceptableOrUnknown(
          data['originalContentHash']!,
          _originalContentHashMeta,
        ),
      );
    }
    if (data.containsKey('originalSourceOrigin')) {
      context.handle(
        _originalSourceOriginMeta,
        originalSourceOrigin.isAcceptableOrUnknown(
          data['originalSourceOrigin']!,
          _originalSourceOriginMeta,
        ),
      );
    }
    if (data.containsKey('originalSourceName')) {
      context.handle(
        _originalSourceNameMeta,
        originalSourceName.isAcceptableOrUnknown(
          data['originalSourceName']!,
          _originalSourceNameMeta,
        ),
      );
    }
    if (data.containsKey('detectedAt')) {
      context.handle(
        _detectedAtMeta,
        detectedAt.isAcceptableOrUnknown(data['detectedAt']!, _detectedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_detectedAtMeta);
    }
    if (data.containsKey('updatedAt')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updatedAt']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {origin, bookUrl, chapterIndex};
  @override
  ChapterQualityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChapterQualityRow(
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookUrl'],
      )!,
      chapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapterIndex'],
      )!,
      chapterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapterUrl'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contentHash'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confidence'],
      )!,
      flagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flags'],
      )!,
      reasonsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reasons'],
      )!,
      metricsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metrics'],
      )!,
      simhash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}simhash'],
      )!,
      repaired: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}repaired'],
      )!,
      displayedSourceOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}displayedSourceOrigin'],
      ),
      displayedSourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}displayedSourceName'],
      ),
      displayedChapterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}displayedChapterUrl'],
      ),
      displayedChapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}displayedChapterIndex'],
      ),
      originalContentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}originalContentHash'],
      ),
      originalSourceOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}originalSourceOrigin'],
      ),
      originalSourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}originalSourceName'],
      ),
      detectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}detectedAt'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updatedAt'],
      )!,
    );
  }

  @override
  $ChapterQualityEntriesTable createAlias(String alias) {
    return $ChapterQualityEntriesTable(attachedDatabase, alias);
  }
}

class ChapterQualityRow extends DataClass
    implements Insertable<ChapterQualityRow> {
  final String origin;
  final String bookUrl;
  final int chapterIndex;
  final String chapterUrl;
  final String contentHash;
  final String kind;
  final String confidence;
  final String flagsJson;
  final String reasonsJson;
  final String metricsJson;
  final String simhash;
  final bool repaired;
  final String? displayedSourceOrigin;
  final String? displayedSourceName;
  final String? displayedChapterUrl;
  final int? displayedChapterIndex;
  final String? originalContentHash;
  final String? originalSourceOrigin;
  final String? originalSourceName;
  final int detectedAt;
  final int updatedAt;
  const ChapterQualityRow({
    required this.origin,
    required this.bookUrl,
    required this.chapterIndex,
    required this.chapterUrl,
    required this.contentHash,
    required this.kind,
    required this.confidence,
    required this.flagsJson,
    required this.reasonsJson,
    required this.metricsJson,
    required this.simhash,
    required this.repaired,
    this.displayedSourceOrigin,
    this.displayedSourceName,
    this.displayedChapterUrl,
    this.displayedChapterIndex,
    this.originalContentHash,
    this.originalSourceOrigin,
    this.originalSourceName,
    required this.detectedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['origin'] = Variable<String>(origin);
    map['bookUrl'] = Variable<String>(bookUrl);
    map['chapterIndex'] = Variable<int>(chapterIndex);
    map['chapterUrl'] = Variable<String>(chapterUrl);
    map['contentHash'] = Variable<String>(contentHash);
    map['kind'] = Variable<String>(kind);
    map['confidence'] = Variable<String>(confidence);
    map['flags'] = Variable<String>(flagsJson);
    map['reasons'] = Variable<String>(reasonsJson);
    map['metrics'] = Variable<String>(metricsJson);
    map['simhash'] = Variable<String>(simhash);
    map['repaired'] = Variable<bool>(repaired);
    if (!nullToAbsent || displayedSourceOrigin != null) {
      map['displayedSourceOrigin'] = Variable<String>(displayedSourceOrigin);
    }
    if (!nullToAbsent || displayedSourceName != null) {
      map['displayedSourceName'] = Variable<String>(displayedSourceName);
    }
    if (!nullToAbsent || displayedChapterUrl != null) {
      map['displayedChapterUrl'] = Variable<String>(displayedChapterUrl);
    }
    if (!nullToAbsent || displayedChapterIndex != null) {
      map['displayedChapterIndex'] = Variable<int>(displayedChapterIndex);
    }
    if (!nullToAbsent || originalContentHash != null) {
      map['originalContentHash'] = Variable<String>(originalContentHash);
    }
    if (!nullToAbsent || originalSourceOrigin != null) {
      map['originalSourceOrigin'] = Variable<String>(originalSourceOrigin);
    }
    if (!nullToAbsent || originalSourceName != null) {
      map['originalSourceName'] = Variable<String>(originalSourceName);
    }
    map['detectedAt'] = Variable<int>(detectedAt);
    map['updatedAt'] = Variable<int>(updatedAt);
    return map;
  }

  ChapterQualityEntriesCompanion toCompanion(bool nullToAbsent) {
    return ChapterQualityEntriesCompanion(
      origin: Value(origin),
      bookUrl: Value(bookUrl),
      chapterIndex: Value(chapterIndex),
      chapterUrl: Value(chapterUrl),
      contentHash: Value(contentHash),
      kind: Value(kind),
      confidence: Value(confidence),
      flagsJson: Value(flagsJson),
      reasonsJson: Value(reasonsJson),
      metricsJson: Value(metricsJson),
      simhash: Value(simhash),
      repaired: Value(repaired),
      displayedSourceOrigin: displayedSourceOrigin == null && nullToAbsent
          ? const Value.absent()
          : Value(displayedSourceOrigin),
      displayedSourceName: displayedSourceName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayedSourceName),
      displayedChapterUrl: displayedChapterUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(displayedChapterUrl),
      displayedChapterIndex: displayedChapterIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(displayedChapterIndex),
      originalContentHash: originalContentHash == null && nullToAbsent
          ? const Value.absent()
          : Value(originalContentHash),
      originalSourceOrigin: originalSourceOrigin == null && nullToAbsent
          ? const Value.absent()
          : Value(originalSourceOrigin),
      originalSourceName: originalSourceName == null && nullToAbsent
          ? const Value.absent()
          : Value(originalSourceName),
      detectedAt: Value(detectedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ChapterQualityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChapterQualityRow(
      origin: serializer.fromJson<String>(json['origin']),
      bookUrl: serializer.fromJson<String>(json['bookUrl']),
      chapterIndex: serializer.fromJson<int>(json['chapterIndex']),
      chapterUrl: serializer.fromJson<String>(json['chapterUrl']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
      kind: serializer.fromJson<String>(json['kind']),
      confidence: serializer.fromJson<String>(json['confidence']),
      flagsJson: serializer.fromJson<String>(json['flagsJson']),
      reasonsJson: serializer.fromJson<String>(json['reasonsJson']),
      metricsJson: serializer.fromJson<String>(json['metricsJson']),
      simhash: serializer.fromJson<String>(json['simhash']),
      repaired: serializer.fromJson<bool>(json['repaired']),
      displayedSourceOrigin: serializer.fromJson<String?>(
        json['displayedSourceOrigin'],
      ),
      displayedSourceName: serializer.fromJson<String?>(
        json['displayedSourceName'],
      ),
      displayedChapterUrl: serializer.fromJson<String?>(
        json['displayedChapterUrl'],
      ),
      displayedChapterIndex: serializer.fromJson<int?>(
        json['displayedChapterIndex'],
      ),
      originalContentHash: serializer.fromJson<String?>(
        json['originalContentHash'],
      ),
      originalSourceOrigin: serializer.fromJson<String?>(
        json['originalSourceOrigin'],
      ),
      originalSourceName: serializer.fromJson<String?>(
        json['originalSourceName'],
      ),
      detectedAt: serializer.fromJson<int>(json['detectedAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'origin': serializer.toJson<String>(origin),
      'bookUrl': serializer.toJson<String>(bookUrl),
      'chapterIndex': serializer.toJson<int>(chapterIndex),
      'chapterUrl': serializer.toJson<String>(chapterUrl),
      'contentHash': serializer.toJson<String>(contentHash),
      'kind': serializer.toJson<String>(kind),
      'confidence': serializer.toJson<String>(confidence),
      'flagsJson': serializer.toJson<String>(flagsJson),
      'reasonsJson': serializer.toJson<String>(reasonsJson),
      'metricsJson': serializer.toJson<String>(metricsJson),
      'simhash': serializer.toJson<String>(simhash),
      'repaired': serializer.toJson<bool>(repaired),
      'displayedSourceOrigin': serializer.toJson<String?>(
        displayedSourceOrigin,
      ),
      'displayedSourceName': serializer.toJson<String?>(displayedSourceName),
      'displayedChapterUrl': serializer.toJson<String?>(displayedChapterUrl),
      'displayedChapterIndex': serializer.toJson<int?>(displayedChapterIndex),
      'originalContentHash': serializer.toJson<String?>(originalContentHash),
      'originalSourceOrigin': serializer.toJson<String?>(originalSourceOrigin),
      'originalSourceName': serializer.toJson<String?>(originalSourceName),
      'detectedAt': serializer.toJson<int>(detectedAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  ChapterQualityRow copyWith({
    String? origin,
    String? bookUrl,
    int? chapterIndex,
    String? chapterUrl,
    String? contentHash,
    String? kind,
    String? confidence,
    String? flagsJson,
    String? reasonsJson,
    String? metricsJson,
    String? simhash,
    bool? repaired,
    Value<String?> displayedSourceOrigin = const Value.absent(),
    Value<String?> displayedSourceName = const Value.absent(),
    Value<String?> displayedChapterUrl = const Value.absent(),
    Value<int?> displayedChapterIndex = const Value.absent(),
    Value<String?> originalContentHash = const Value.absent(),
    Value<String?> originalSourceOrigin = const Value.absent(),
    Value<String?> originalSourceName = const Value.absent(),
    int? detectedAt,
    int? updatedAt,
  }) => ChapterQualityRow(
    origin: origin ?? this.origin,
    bookUrl: bookUrl ?? this.bookUrl,
    chapterIndex: chapterIndex ?? this.chapterIndex,
    chapterUrl: chapterUrl ?? this.chapterUrl,
    contentHash: contentHash ?? this.contentHash,
    kind: kind ?? this.kind,
    confidence: confidence ?? this.confidence,
    flagsJson: flagsJson ?? this.flagsJson,
    reasonsJson: reasonsJson ?? this.reasonsJson,
    metricsJson: metricsJson ?? this.metricsJson,
    simhash: simhash ?? this.simhash,
    repaired: repaired ?? this.repaired,
    displayedSourceOrigin: displayedSourceOrigin.present
        ? displayedSourceOrigin.value
        : this.displayedSourceOrigin,
    displayedSourceName: displayedSourceName.present
        ? displayedSourceName.value
        : this.displayedSourceName,
    displayedChapterUrl: displayedChapterUrl.present
        ? displayedChapterUrl.value
        : this.displayedChapterUrl,
    displayedChapterIndex: displayedChapterIndex.present
        ? displayedChapterIndex.value
        : this.displayedChapterIndex,
    originalContentHash: originalContentHash.present
        ? originalContentHash.value
        : this.originalContentHash,
    originalSourceOrigin: originalSourceOrigin.present
        ? originalSourceOrigin.value
        : this.originalSourceOrigin,
    originalSourceName: originalSourceName.present
        ? originalSourceName.value
        : this.originalSourceName,
    detectedAt: detectedAt ?? this.detectedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ChapterQualityRow copyWithCompanion(ChapterQualityEntriesCompanion data) {
    return ChapterQualityRow(
      origin: data.origin.present ? data.origin.value : this.origin,
      bookUrl: data.bookUrl.present ? data.bookUrl.value : this.bookUrl,
      chapterIndex: data.chapterIndex.present
          ? data.chapterIndex.value
          : this.chapterIndex,
      chapterUrl: data.chapterUrl.present
          ? data.chapterUrl.value
          : this.chapterUrl,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      kind: data.kind.present ? data.kind.value : this.kind,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      flagsJson: data.flagsJson.present ? data.flagsJson.value : this.flagsJson,
      reasonsJson: data.reasonsJson.present
          ? data.reasonsJson.value
          : this.reasonsJson,
      metricsJson: data.metricsJson.present
          ? data.metricsJson.value
          : this.metricsJson,
      simhash: data.simhash.present ? data.simhash.value : this.simhash,
      repaired: data.repaired.present ? data.repaired.value : this.repaired,
      displayedSourceOrigin: data.displayedSourceOrigin.present
          ? data.displayedSourceOrigin.value
          : this.displayedSourceOrigin,
      displayedSourceName: data.displayedSourceName.present
          ? data.displayedSourceName.value
          : this.displayedSourceName,
      displayedChapterUrl: data.displayedChapterUrl.present
          ? data.displayedChapterUrl.value
          : this.displayedChapterUrl,
      displayedChapterIndex: data.displayedChapterIndex.present
          ? data.displayedChapterIndex.value
          : this.displayedChapterIndex,
      originalContentHash: data.originalContentHash.present
          ? data.originalContentHash.value
          : this.originalContentHash,
      originalSourceOrigin: data.originalSourceOrigin.present
          ? data.originalSourceOrigin.value
          : this.originalSourceOrigin,
      originalSourceName: data.originalSourceName.present
          ? data.originalSourceName.value
          : this.originalSourceName,
      detectedAt: data.detectedAt.present
          ? data.detectedAt.value
          : this.detectedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChapterQualityRow(')
          ..write('origin: $origin, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('contentHash: $contentHash, ')
          ..write('kind: $kind, ')
          ..write('confidence: $confidence, ')
          ..write('flagsJson: $flagsJson, ')
          ..write('reasonsJson: $reasonsJson, ')
          ..write('metricsJson: $metricsJson, ')
          ..write('simhash: $simhash, ')
          ..write('repaired: $repaired, ')
          ..write('displayedSourceOrigin: $displayedSourceOrigin, ')
          ..write('displayedSourceName: $displayedSourceName, ')
          ..write('displayedChapterUrl: $displayedChapterUrl, ')
          ..write('displayedChapterIndex: $displayedChapterIndex, ')
          ..write('originalContentHash: $originalContentHash, ')
          ..write('originalSourceOrigin: $originalSourceOrigin, ')
          ..write('originalSourceName: $originalSourceName, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    origin,
    bookUrl,
    chapterIndex,
    chapterUrl,
    contentHash,
    kind,
    confidence,
    flagsJson,
    reasonsJson,
    metricsJson,
    simhash,
    repaired,
    displayedSourceOrigin,
    displayedSourceName,
    displayedChapterUrl,
    displayedChapterIndex,
    originalContentHash,
    originalSourceOrigin,
    originalSourceName,
    detectedAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChapterQualityRow &&
          other.origin == this.origin &&
          other.bookUrl == this.bookUrl &&
          other.chapterIndex == this.chapterIndex &&
          other.chapterUrl == this.chapterUrl &&
          other.contentHash == this.contentHash &&
          other.kind == this.kind &&
          other.confidence == this.confidence &&
          other.flagsJson == this.flagsJson &&
          other.reasonsJson == this.reasonsJson &&
          other.metricsJson == this.metricsJson &&
          other.simhash == this.simhash &&
          other.repaired == this.repaired &&
          other.displayedSourceOrigin == this.displayedSourceOrigin &&
          other.displayedSourceName == this.displayedSourceName &&
          other.displayedChapterUrl == this.displayedChapterUrl &&
          other.displayedChapterIndex == this.displayedChapterIndex &&
          other.originalContentHash == this.originalContentHash &&
          other.originalSourceOrigin == this.originalSourceOrigin &&
          other.originalSourceName == this.originalSourceName &&
          other.detectedAt == this.detectedAt &&
          other.updatedAt == this.updatedAt);
}

class ChapterQualityEntriesCompanion
    extends UpdateCompanion<ChapterQualityRow> {
  final Value<String> origin;
  final Value<String> bookUrl;
  final Value<int> chapterIndex;
  final Value<String> chapterUrl;
  final Value<String> contentHash;
  final Value<String> kind;
  final Value<String> confidence;
  final Value<String> flagsJson;
  final Value<String> reasonsJson;
  final Value<String> metricsJson;
  final Value<String> simhash;
  final Value<bool> repaired;
  final Value<String?> displayedSourceOrigin;
  final Value<String?> displayedSourceName;
  final Value<String?> displayedChapterUrl;
  final Value<int?> displayedChapterIndex;
  final Value<String?> originalContentHash;
  final Value<String?> originalSourceOrigin;
  final Value<String?> originalSourceName;
  final Value<int> detectedAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ChapterQualityEntriesCompanion({
    this.origin = const Value.absent(),
    this.bookUrl = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.chapterUrl = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.kind = const Value.absent(),
    this.confidence = const Value.absent(),
    this.flagsJson = const Value.absent(),
    this.reasonsJson = const Value.absent(),
    this.metricsJson = const Value.absent(),
    this.simhash = const Value.absent(),
    this.repaired = const Value.absent(),
    this.displayedSourceOrigin = const Value.absent(),
    this.displayedSourceName = const Value.absent(),
    this.displayedChapterUrl = const Value.absent(),
    this.displayedChapterIndex = const Value.absent(),
    this.originalContentHash = const Value.absent(),
    this.originalSourceOrigin = const Value.absent(),
    this.originalSourceName = const Value.absent(),
    this.detectedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChapterQualityEntriesCompanion.insert({
    required String origin,
    required String bookUrl,
    required int chapterIndex,
    required String chapterUrl,
    required String contentHash,
    required String kind,
    required String confidence,
    this.flagsJson = const Value.absent(),
    this.reasonsJson = const Value.absent(),
    this.metricsJson = const Value.absent(),
    this.simhash = const Value.absent(),
    this.repaired = const Value.absent(),
    this.displayedSourceOrigin = const Value.absent(),
    this.displayedSourceName = const Value.absent(),
    this.displayedChapterUrl = const Value.absent(),
    this.displayedChapterIndex = const Value.absent(),
    this.originalContentHash = const Value.absent(),
    this.originalSourceOrigin = const Value.absent(),
    this.originalSourceName = const Value.absent(),
    required int detectedAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : origin = Value(origin),
       bookUrl = Value(bookUrl),
       chapterIndex = Value(chapterIndex),
       chapterUrl = Value(chapterUrl),
       contentHash = Value(contentHash),
       kind = Value(kind),
       confidence = Value(confidence),
       detectedAt = Value(detectedAt),
       updatedAt = Value(updatedAt);
  static Insertable<ChapterQualityRow> custom({
    Expression<String>? origin,
    Expression<String>? bookUrl,
    Expression<int>? chapterIndex,
    Expression<String>? chapterUrl,
    Expression<String>? contentHash,
    Expression<String>? kind,
    Expression<String>? confidence,
    Expression<String>? flagsJson,
    Expression<String>? reasonsJson,
    Expression<String>? metricsJson,
    Expression<String>? simhash,
    Expression<bool>? repaired,
    Expression<String>? displayedSourceOrigin,
    Expression<String>? displayedSourceName,
    Expression<String>? displayedChapterUrl,
    Expression<int>? displayedChapterIndex,
    Expression<String>? originalContentHash,
    Expression<String>? originalSourceOrigin,
    Expression<String>? originalSourceName,
    Expression<int>? detectedAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (origin != null) 'origin': origin,
      if (bookUrl != null) 'bookUrl': bookUrl,
      if (chapterIndex != null) 'chapterIndex': chapterIndex,
      if (chapterUrl != null) 'chapterUrl': chapterUrl,
      if (contentHash != null) 'contentHash': contentHash,
      if (kind != null) 'kind': kind,
      if (confidence != null) 'confidence': confidence,
      if (flagsJson != null) 'flags': flagsJson,
      if (reasonsJson != null) 'reasons': reasonsJson,
      if (metricsJson != null) 'metrics': metricsJson,
      if (simhash != null) 'simhash': simhash,
      if (repaired != null) 'repaired': repaired,
      if (displayedSourceOrigin != null)
        'displayedSourceOrigin': displayedSourceOrigin,
      if (displayedSourceName != null)
        'displayedSourceName': displayedSourceName,
      if (displayedChapterUrl != null)
        'displayedChapterUrl': displayedChapterUrl,
      if (displayedChapterIndex != null)
        'displayedChapterIndex': displayedChapterIndex,
      if (originalContentHash != null)
        'originalContentHash': originalContentHash,
      if (originalSourceOrigin != null)
        'originalSourceOrigin': originalSourceOrigin,
      if (originalSourceName != null) 'originalSourceName': originalSourceName,
      if (detectedAt != null) 'detectedAt': detectedAt,
      if (updatedAt != null) 'updatedAt': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChapterQualityEntriesCompanion copyWith({
    Value<String>? origin,
    Value<String>? bookUrl,
    Value<int>? chapterIndex,
    Value<String>? chapterUrl,
    Value<String>? contentHash,
    Value<String>? kind,
    Value<String>? confidence,
    Value<String>? flagsJson,
    Value<String>? reasonsJson,
    Value<String>? metricsJson,
    Value<String>? simhash,
    Value<bool>? repaired,
    Value<String?>? displayedSourceOrigin,
    Value<String?>? displayedSourceName,
    Value<String?>? displayedChapterUrl,
    Value<int?>? displayedChapterIndex,
    Value<String?>? originalContentHash,
    Value<String?>? originalSourceOrigin,
    Value<String?>? originalSourceName,
    Value<int>? detectedAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return ChapterQualityEntriesCompanion(
      origin: origin ?? this.origin,
      bookUrl: bookUrl ?? this.bookUrl,
      chapterIndex: chapterIndex ?? this.chapterIndex,
      chapterUrl: chapterUrl ?? this.chapterUrl,
      contentHash: contentHash ?? this.contentHash,
      kind: kind ?? this.kind,
      confidence: confidence ?? this.confidence,
      flagsJson: flagsJson ?? this.flagsJson,
      reasonsJson: reasonsJson ?? this.reasonsJson,
      metricsJson: metricsJson ?? this.metricsJson,
      simhash: simhash ?? this.simhash,
      repaired: repaired ?? this.repaired,
      displayedSourceOrigin:
          displayedSourceOrigin ?? this.displayedSourceOrigin,
      displayedSourceName: displayedSourceName ?? this.displayedSourceName,
      displayedChapterUrl: displayedChapterUrl ?? this.displayedChapterUrl,
      displayedChapterIndex:
          displayedChapterIndex ?? this.displayedChapterIndex,
      originalContentHash: originalContentHash ?? this.originalContentHash,
      originalSourceOrigin: originalSourceOrigin ?? this.originalSourceOrigin,
      originalSourceName: originalSourceName ?? this.originalSourceName,
      detectedAt: detectedAt ?? this.detectedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (bookUrl.present) {
      map['bookUrl'] = Variable<String>(bookUrl.value);
    }
    if (chapterIndex.present) {
      map['chapterIndex'] = Variable<int>(chapterIndex.value);
    }
    if (chapterUrl.present) {
      map['chapterUrl'] = Variable<String>(chapterUrl.value);
    }
    if (contentHash.present) {
      map['contentHash'] = Variable<String>(contentHash.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<String>(confidence.value);
    }
    if (flagsJson.present) {
      map['flags'] = Variable<String>(flagsJson.value);
    }
    if (reasonsJson.present) {
      map['reasons'] = Variable<String>(reasonsJson.value);
    }
    if (metricsJson.present) {
      map['metrics'] = Variable<String>(metricsJson.value);
    }
    if (simhash.present) {
      map['simhash'] = Variable<String>(simhash.value);
    }
    if (repaired.present) {
      map['repaired'] = Variable<bool>(repaired.value);
    }
    if (displayedSourceOrigin.present) {
      map['displayedSourceOrigin'] = Variable<String>(
        displayedSourceOrigin.value,
      );
    }
    if (displayedSourceName.present) {
      map['displayedSourceName'] = Variable<String>(displayedSourceName.value);
    }
    if (displayedChapterUrl.present) {
      map['displayedChapterUrl'] = Variable<String>(displayedChapterUrl.value);
    }
    if (displayedChapterIndex.present) {
      map['displayedChapterIndex'] = Variable<int>(displayedChapterIndex.value);
    }
    if (originalContentHash.present) {
      map['originalContentHash'] = Variable<String>(originalContentHash.value);
    }
    if (originalSourceOrigin.present) {
      map['originalSourceOrigin'] = Variable<String>(
        originalSourceOrigin.value,
      );
    }
    if (originalSourceName.present) {
      map['originalSourceName'] = Variable<String>(originalSourceName.value);
    }
    if (detectedAt.present) {
      map['detectedAt'] = Variable<int>(detectedAt.value);
    }
    if (updatedAt.present) {
      map['updatedAt'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChapterQualityEntriesCompanion(')
          ..write('origin: $origin, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('contentHash: $contentHash, ')
          ..write('kind: $kind, ')
          ..write('confidence: $confidence, ')
          ..write('flagsJson: $flagsJson, ')
          ..write('reasonsJson: $reasonsJson, ')
          ..write('metricsJson: $metricsJson, ')
          ..write('simhash: $simhash, ')
          ..write('repaired: $repaired, ')
          ..write('displayedSourceOrigin: $displayedSourceOrigin, ')
          ..write('displayedSourceName: $displayedSourceName, ')
          ..write('displayedChapterUrl: $displayedChapterUrl, ')
          ..write('displayedChapterIndex: $displayedChapterIndex, ')
          ..write('originalContentHash: $originalContentHash, ')
          ..write('originalSourceOrigin: $originalSourceOrigin, ')
          ..write('originalSourceName: $originalSourceName, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChapterContentVersionsTable extends ChapterContentVersions
    with TableInfo<$ChapterContentVersionsTable, ChapterContentVersionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChapterContentVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'bookUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIndexMeta = const VerificationMeta(
    'chapterIndex',
  );
  @override
  late final GeneratedColumn<int> chapterIndex = GeneratedColumn<int>(
    'chapterIndex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterUrlMeta = const VerificationMeta(
    'chapterUrl',
  );
  @override
  late final GeneratedColumn<String> chapterUrl = GeneratedColumn<String>(
    'chapterUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'contentHash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceOriginMeta = const VerificationMeta(
    'sourceOrigin',
  );
  @override
  late final GeneratedColumn<String> sourceOrigin = GeneratedColumn<String>(
    'sourceOrigin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceNameMeta = const VerificationMeta(
    'sourceName',
  );
  @override
  late final GeneratedColumn<String> sourceName = GeneratedColumn<String>(
    'sourceName',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceChapterUrlMeta = const VerificationMeta(
    'sourceChapterUrl',
  );
  @override
  late final GeneratedColumn<String> sourceChapterUrl = GeneratedColumn<String>(
    'sourceChapterUrl',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metadataJsonMeta = const VerificationMeta(
    'metadataJson',
  );
  @override
  late final GeneratedColumn<String> metadataJson = GeneratedColumn<String>(
    'metadata',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'createdAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    origin,
    bookUrl,
    chapterIndex,
    chapterUrl,
    role,
    content,
    contentHash,
    sourceOrigin,
    sourceName,
    sourceChapterUrl,
    metadataJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapter_content_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChapterContentVersionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('bookUrl')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['bookUrl']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('chapterIndex')) {
      context.handle(
        _chapterIndexMeta,
        chapterIndex.isAcceptableOrUnknown(
          data['chapterIndex']!,
          _chapterIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chapterIndexMeta);
    }
    if (data.containsKey('chapterUrl')) {
      context.handle(
        _chapterUrlMeta,
        chapterUrl.isAcceptableOrUnknown(data['chapterUrl']!, _chapterUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterUrlMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('contentHash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['contentHash']!,
          _contentHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentHashMeta);
    }
    if (data.containsKey('sourceOrigin')) {
      context.handle(
        _sourceOriginMeta,
        sourceOrigin.isAcceptableOrUnknown(
          data['sourceOrigin']!,
          _sourceOriginMeta,
        ),
      );
    }
    if (data.containsKey('sourceName')) {
      context.handle(
        _sourceNameMeta,
        sourceName.isAcceptableOrUnknown(data['sourceName']!, _sourceNameMeta),
      );
    }
    if (data.containsKey('sourceChapterUrl')) {
      context.handle(
        _sourceChapterUrlMeta,
        sourceChapterUrl.isAcceptableOrUnknown(
          data['sourceChapterUrl']!,
          _sourceChapterUrlMeta,
        ),
      );
    }
    if (data.containsKey('metadata')) {
      context.handle(
        _metadataJsonMeta,
        metadataJson.isAcceptableOrUnknown(
          data['metadata']!,
          _metadataJsonMeta,
        ),
      );
    }
    if (data.containsKey('createdAt')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChapterContentVersionRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChapterContentVersionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookUrl'],
      )!,
      chapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapterIndex'],
      )!,
      chapterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapterUrl'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contentHash'],
      )!,
      sourceOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sourceOrigin'],
      ),
      sourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sourceName'],
      ),
      sourceChapterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sourceChapterUrl'],
      ),
      metadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metadata'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}createdAt'],
      )!,
    );
  }

  @override
  $ChapterContentVersionsTable createAlias(String alias) {
    return $ChapterContentVersionsTable(attachedDatabase, alias);
  }
}

class ChapterContentVersionRow extends DataClass
    implements Insertable<ChapterContentVersionRow> {
  final String id;
  final String origin;
  final String bookUrl;
  final int chapterIndex;
  final String chapterUrl;
  final String role;
  final String content;
  final String contentHash;
  final String? sourceOrigin;
  final String? sourceName;
  final String? sourceChapterUrl;
  final String metadataJson;
  final int createdAt;
  const ChapterContentVersionRow({
    required this.id,
    required this.origin,
    required this.bookUrl,
    required this.chapterIndex,
    required this.chapterUrl,
    required this.role,
    required this.content,
    required this.contentHash,
    this.sourceOrigin,
    this.sourceName,
    this.sourceChapterUrl,
    required this.metadataJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['origin'] = Variable<String>(origin);
    map['bookUrl'] = Variable<String>(bookUrl);
    map['chapterIndex'] = Variable<int>(chapterIndex);
    map['chapterUrl'] = Variable<String>(chapterUrl);
    map['role'] = Variable<String>(role);
    map['content'] = Variable<String>(content);
    map['contentHash'] = Variable<String>(contentHash);
    if (!nullToAbsent || sourceOrigin != null) {
      map['sourceOrigin'] = Variable<String>(sourceOrigin);
    }
    if (!nullToAbsent || sourceName != null) {
      map['sourceName'] = Variable<String>(sourceName);
    }
    if (!nullToAbsent || sourceChapterUrl != null) {
      map['sourceChapterUrl'] = Variable<String>(sourceChapterUrl);
    }
    map['metadata'] = Variable<String>(metadataJson);
    map['createdAt'] = Variable<int>(createdAt);
    return map;
  }

  ChapterContentVersionsCompanion toCompanion(bool nullToAbsent) {
    return ChapterContentVersionsCompanion(
      id: Value(id),
      origin: Value(origin),
      bookUrl: Value(bookUrl),
      chapterIndex: Value(chapterIndex),
      chapterUrl: Value(chapterUrl),
      role: Value(role),
      content: Value(content),
      contentHash: Value(contentHash),
      sourceOrigin: sourceOrigin == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceOrigin),
      sourceName: sourceName == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceName),
      sourceChapterUrl: sourceChapterUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceChapterUrl),
      metadataJson: Value(metadataJson),
      createdAt: Value(createdAt),
    );
  }

  factory ChapterContentVersionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChapterContentVersionRow(
      id: serializer.fromJson<String>(json['id']),
      origin: serializer.fromJson<String>(json['origin']),
      bookUrl: serializer.fromJson<String>(json['bookUrl']),
      chapterIndex: serializer.fromJson<int>(json['chapterIndex']),
      chapterUrl: serializer.fromJson<String>(json['chapterUrl']),
      role: serializer.fromJson<String>(json['role']),
      content: serializer.fromJson<String>(json['content']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
      sourceOrigin: serializer.fromJson<String?>(json['sourceOrigin']),
      sourceName: serializer.fromJson<String?>(json['sourceName']),
      sourceChapterUrl: serializer.fromJson<String?>(json['sourceChapterUrl']),
      metadataJson: serializer.fromJson<String>(json['metadataJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'origin': serializer.toJson<String>(origin),
      'bookUrl': serializer.toJson<String>(bookUrl),
      'chapterIndex': serializer.toJson<int>(chapterIndex),
      'chapterUrl': serializer.toJson<String>(chapterUrl),
      'role': serializer.toJson<String>(role),
      'content': serializer.toJson<String>(content),
      'contentHash': serializer.toJson<String>(contentHash),
      'sourceOrigin': serializer.toJson<String?>(sourceOrigin),
      'sourceName': serializer.toJson<String?>(sourceName),
      'sourceChapterUrl': serializer.toJson<String?>(sourceChapterUrl),
      'metadataJson': serializer.toJson<String>(metadataJson),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  ChapterContentVersionRow copyWith({
    String? id,
    String? origin,
    String? bookUrl,
    int? chapterIndex,
    String? chapterUrl,
    String? role,
    String? content,
    String? contentHash,
    Value<String?> sourceOrigin = const Value.absent(),
    Value<String?> sourceName = const Value.absent(),
    Value<String?> sourceChapterUrl = const Value.absent(),
    String? metadataJson,
    int? createdAt,
  }) => ChapterContentVersionRow(
    id: id ?? this.id,
    origin: origin ?? this.origin,
    bookUrl: bookUrl ?? this.bookUrl,
    chapterIndex: chapterIndex ?? this.chapterIndex,
    chapterUrl: chapterUrl ?? this.chapterUrl,
    role: role ?? this.role,
    content: content ?? this.content,
    contentHash: contentHash ?? this.contentHash,
    sourceOrigin: sourceOrigin.present ? sourceOrigin.value : this.sourceOrigin,
    sourceName: sourceName.present ? sourceName.value : this.sourceName,
    sourceChapterUrl: sourceChapterUrl.present
        ? sourceChapterUrl.value
        : this.sourceChapterUrl,
    metadataJson: metadataJson ?? this.metadataJson,
    createdAt: createdAt ?? this.createdAt,
  );
  ChapterContentVersionRow copyWithCompanion(
    ChapterContentVersionsCompanion data,
  ) {
    return ChapterContentVersionRow(
      id: data.id.present ? data.id.value : this.id,
      origin: data.origin.present ? data.origin.value : this.origin,
      bookUrl: data.bookUrl.present ? data.bookUrl.value : this.bookUrl,
      chapterIndex: data.chapterIndex.present
          ? data.chapterIndex.value
          : this.chapterIndex,
      chapterUrl: data.chapterUrl.present
          ? data.chapterUrl.value
          : this.chapterUrl,
      role: data.role.present ? data.role.value : this.role,
      content: data.content.present ? data.content.value : this.content,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      sourceOrigin: data.sourceOrigin.present
          ? data.sourceOrigin.value
          : this.sourceOrigin,
      sourceName: data.sourceName.present
          ? data.sourceName.value
          : this.sourceName,
      sourceChapterUrl: data.sourceChapterUrl.present
          ? data.sourceChapterUrl.value
          : this.sourceChapterUrl,
      metadataJson: data.metadataJson.present
          ? data.metadataJson.value
          : this.metadataJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChapterContentVersionRow(')
          ..write('id: $id, ')
          ..write('origin: $origin, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('contentHash: $contentHash, ')
          ..write('sourceOrigin: $sourceOrigin, ')
          ..write('sourceName: $sourceName, ')
          ..write('sourceChapterUrl: $sourceChapterUrl, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    origin,
    bookUrl,
    chapterIndex,
    chapterUrl,
    role,
    content,
    contentHash,
    sourceOrigin,
    sourceName,
    sourceChapterUrl,
    metadataJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChapterContentVersionRow &&
          other.id == this.id &&
          other.origin == this.origin &&
          other.bookUrl == this.bookUrl &&
          other.chapterIndex == this.chapterIndex &&
          other.chapterUrl == this.chapterUrl &&
          other.role == this.role &&
          other.content == this.content &&
          other.contentHash == this.contentHash &&
          other.sourceOrigin == this.sourceOrigin &&
          other.sourceName == this.sourceName &&
          other.sourceChapterUrl == this.sourceChapterUrl &&
          other.metadataJson == this.metadataJson &&
          other.createdAt == this.createdAt);
}

class ChapterContentVersionsCompanion
    extends UpdateCompanion<ChapterContentVersionRow> {
  final Value<String> id;
  final Value<String> origin;
  final Value<String> bookUrl;
  final Value<int> chapterIndex;
  final Value<String> chapterUrl;
  final Value<String> role;
  final Value<String> content;
  final Value<String> contentHash;
  final Value<String?> sourceOrigin;
  final Value<String?> sourceName;
  final Value<String?> sourceChapterUrl;
  final Value<String> metadataJson;
  final Value<int> createdAt;
  final Value<int> rowid;
  const ChapterContentVersionsCompanion({
    this.id = const Value.absent(),
    this.origin = const Value.absent(),
    this.bookUrl = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.chapterUrl = const Value.absent(),
    this.role = const Value.absent(),
    this.content = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.sourceOrigin = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.sourceChapterUrl = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChapterContentVersionsCompanion.insert({
    required String id,
    required String origin,
    required String bookUrl,
    required int chapterIndex,
    required String chapterUrl,
    required String role,
    required String content,
    required String contentHash,
    this.sourceOrigin = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.sourceChapterUrl = const Value.absent(),
    this.metadataJson = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       origin = Value(origin),
       bookUrl = Value(bookUrl),
       chapterIndex = Value(chapterIndex),
       chapterUrl = Value(chapterUrl),
       role = Value(role),
       content = Value(content),
       contentHash = Value(contentHash),
       createdAt = Value(createdAt);
  static Insertable<ChapterContentVersionRow> custom({
    Expression<String>? id,
    Expression<String>? origin,
    Expression<String>? bookUrl,
    Expression<int>? chapterIndex,
    Expression<String>? chapterUrl,
    Expression<String>? role,
    Expression<String>? content,
    Expression<String>? contentHash,
    Expression<String>? sourceOrigin,
    Expression<String>? sourceName,
    Expression<String>? sourceChapterUrl,
    Expression<String>? metadataJson,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (origin != null) 'origin': origin,
      if (bookUrl != null) 'bookUrl': bookUrl,
      if (chapterIndex != null) 'chapterIndex': chapterIndex,
      if (chapterUrl != null) 'chapterUrl': chapterUrl,
      if (role != null) 'role': role,
      if (content != null) 'content': content,
      if (contentHash != null) 'contentHash': contentHash,
      if (sourceOrigin != null) 'sourceOrigin': sourceOrigin,
      if (sourceName != null) 'sourceName': sourceName,
      if (sourceChapterUrl != null) 'sourceChapterUrl': sourceChapterUrl,
      if (metadataJson != null) 'metadata': metadataJson,
      if (createdAt != null) 'createdAt': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChapterContentVersionsCompanion copyWith({
    Value<String>? id,
    Value<String>? origin,
    Value<String>? bookUrl,
    Value<int>? chapterIndex,
    Value<String>? chapterUrl,
    Value<String>? role,
    Value<String>? content,
    Value<String>? contentHash,
    Value<String?>? sourceOrigin,
    Value<String?>? sourceName,
    Value<String?>? sourceChapterUrl,
    Value<String>? metadataJson,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return ChapterContentVersionsCompanion(
      id: id ?? this.id,
      origin: origin ?? this.origin,
      bookUrl: bookUrl ?? this.bookUrl,
      chapterIndex: chapterIndex ?? this.chapterIndex,
      chapterUrl: chapterUrl ?? this.chapterUrl,
      role: role ?? this.role,
      content: content ?? this.content,
      contentHash: contentHash ?? this.contentHash,
      sourceOrigin: sourceOrigin ?? this.sourceOrigin,
      sourceName: sourceName ?? this.sourceName,
      sourceChapterUrl: sourceChapterUrl ?? this.sourceChapterUrl,
      metadataJson: metadataJson ?? this.metadataJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (bookUrl.present) {
      map['bookUrl'] = Variable<String>(bookUrl.value);
    }
    if (chapterIndex.present) {
      map['chapterIndex'] = Variable<int>(chapterIndex.value);
    }
    if (chapterUrl.present) {
      map['chapterUrl'] = Variable<String>(chapterUrl.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (contentHash.present) {
      map['contentHash'] = Variable<String>(contentHash.value);
    }
    if (sourceOrigin.present) {
      map['sourceOrigin'] = Variable<String>(sourceOrigin.value);
    }
    if (sourceName.present) {
      map['sourceName'] = Variable<String>(sourceName.value);
    }
    if (sourceChapterUrl.present) {
      map['sourceChapterUrl'] = Variable<String>(sourceChapterUrl.value);
    }
    if (metadataJson.present) {
      map['metadata'] = Variable<String>(metadataJson.value);
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChapterContentVersionsCompanion(')
          ..write('id: $id, ')
          ..write('origin: $origin, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('contentHash: $contentHash, ')
          ..write('sourceOrigin: $sourceOrigin, ')
          ..write('sourceName: $sourceName, ')
          ..write('sourceChapterUrl: $sourceChapterUrl, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChapterRawSnapshotsTable extends ChapterRawSnapshots
    with TableInfo<$ChapterRawSnapshotsTable, ChapterRawSnapshotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChapterRawSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'bookUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIndexMeta = const VerificationMeta(
    'chapterIndex',
  );
  @override
  late final GeneratedColumn<int> chapterIndex = GeneratedColumn<int>(
    'chapterIndex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterUrlMeta = const VerificationMeta(
    'chapterUrl',
  );
  @override
  late final GeneratedColumn<String> chapterUrl = GeneratedColumn<String>(
    'chapterUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceOriginMeta = const VerificationMeta(
    'sourceOrigin',
  );
  @override
  late final GeneratedColumn<String> sourceOrigin = GeneratedColumn<String>(
    'sourceOrigin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageUrlMeta = const VerificationMeta(
    'pageUrl',
  );
  @override
  late final GeneratedColumn<String> pageUrl = GeneratedColumn<String>(
    'pageUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentTypeMeta = const VerificationMeta(
    'contentType',
  );
  @override
  late final GeneratedColumn<String> contentType = GeneratedColumn<String>(
    'contentType',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('text/html'),
  );
  static const VerificationMeta _metadataJsonMeta = const VerificationMeta(
    'metadataJson',
  );
  @override
  late final GeneratedColumn<String> metadataJson = GeneratedColumn<String>(
    'metadata',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _capturedAtMeta = const VerificationMeta(
    'capturedAt',
  );
  @override
  late final GeneratedColumn<int> capturedAt = GeneratedColumn<int>(
    'capturedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expiresAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    origin,
    bookUrl,
    chapterIndex,
    chapterUrl,
    sourceOrigin,
    pageUrl,
    body,
    contentType,
    metadataJson,
    capturedAt,
    expiresAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapter_raw_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChapterRawSnapshotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('bookUrl')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['bookUrl']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('chapterIndex')) {
      context.handle(
        _chapterIndexMeta,
        chapterIndex.isAcceptableOrUnknown(
          data['chapterIndex']!,
          _chapterIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chapterIndexMeta);
    }
    if (data.containsKey('chapterUrl')) {
      context.handle(
        _chapterUrlMeta,
        chapterUrl.isAcceptableOrUnknown(data['chapterUrl']!, _chapterUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterUrlMeta);
    }
    if (data.containsKey('sourceOrigin')) {
      context.handle(
        _sourceOriginMeta,
        sourceOrigin.isAcceptableOrUnknown(
          data['sourceOrigin']!,
          _sourceOriginMeta,
        ),
      );
    }
    if (data.containsKey('pageUrl')) {
      context.handle(
        _pageUrlMeta,
        pageUrl.isAcceptableOrUnknown(data['pageUrl']!, _pageUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_pageUrlMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('contentType')) {
      context.handle(
        _contentTypeMeta,
        contentType.isAcceptableOrUnknown(
          data['contentType']!,
          _contentTypeMeta,
        ),
      );
    }
    if (data.containsKey('metadata')) {
      context.handle(
        _metadataJsonMeta,
        metadataJson.isAcceptableOrUnknown(
          data['metadata']!,
          _metadataJsonMeta,
        ),
      );
    }
    if (data.containsKey('capturedAt')) {
      context.handle(
        _capturedAtMeta,
        capturedAt.isAcceptableOrUnknown(data['capturedAt']!, _capturedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_capturedAtMeta);
    }
    if (data.containsKey('expiresAt')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expiresAt']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChapterRawSnapshotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChapterRawSnapshotRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookUrl'],
      )!,
      chapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapterIndex'],
      )!,
      chapterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapterUrl'],
      )!,
      sourceOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sourceOrigin'],
      ),
      pageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pageUrl'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      contentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contentType'],
      )!,
      metadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metadata'],
      )!,
      capturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}capturedAt'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expiresAt'],
      )!,
    );
  }

  @override
  $ChapterRawSnapshotsTable createAlias(String alias) {
    return $ChapterRawSnapshotsTable(attachedDatabase, alias);
  }
}

class ChapterRawSnapshotRow extends DataClass
    implements Insertable<ChapterRawSnapshotRow> {
  final String id;
  final String origin;
  final String bookUrl;
  final int chapterIndex;
  final String chapterUrl;
  final String? sourceOrigin;
  final String pageUrl;
  final String body;
  final String contentType;
  final String metadataJson;
  final int capturedAt;
  final int expiresAt;
  const ChapterRawSnapshotRow({
    required this.id,
    required this.origin,
    required this.bookUrl,
    required this.chapterIndex,
    required this.chapterUrl,
    this.sourceOrigin,
    required this.pageUrl,
    required this.body,
    required this.contentType,
    required this.metadataJson,
    required this.capturedAt,
    required this.expiresAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['origin'] = Variable<String>(origin);
    map['bookUrl'] = Variable<String>(bookUrl);
    map['chapterIndex'] = Variable<int>(chapterIndex);
    map['chapterUrl'] = Variable<String>(chapterUrl);
    if (!nullToAbsent || sourceOrigin != null) {
      map['sourceOrigin'] = Variable<String>(sourceOrigin);
    }
    map['pageUrl'] = Variable<String>(pageUrl);
    map['body'] = Variable<String>(body);
    map['contentType'] = Variable<String>(contentType);
    map['metadata'] = Variable<String>(metadataJson);
    map['capturedAt'] = Variable<int>(capturedAt);
    map['expiresAt'] = Variable<int>(expiresAt);
    return map;
  }

  ChapterRawSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return ChapterRawSnapshotsCompanion(
      id: Value(id),
      origin: Value(origin),
      bookUrl: Value(bookUrl),
      chapterIndex: Value(chapterIndex),
      chapterUrl: Value(chapterUrl),
      sourceOrigin: sourceOrigin == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceOrigin),
      pageUrl: Value(pageUrl),
      body: Value(body),
      contentType: Value(contentType),
      metadataJson: Value(metadataJson),
      capturedAt: Value(capturedAt),
      expiresAt: Value(expiresAt),
    );
  }

  factory ChapterRawSnapshotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChapterRawSnapshotRow(
      id: serializer.fromJson<String>(json['id']),
      origin: serializer.fromJson<String>(json['origin']),
      bookUrl: serializer.fromJson<String>(json['bookUrl']),
      chapterIndex: serializer.fromJson<int>(json['chapterIndex']),
      chapterUrl: serializer.fromJson<String>(json['chapterUrl']),
      sourceOrigin: serializer.fromJson<String?>(json['sourceOrigin']),
      pageUrl: serializer.fromJson<String>(json['pageUrl']),
      body: serializer.fromJson<String>(json['body']),
      contentType: serializer.fromJson<String>(json['contentType']),
      metadataJson: serializer.fromJson<String>(json['metadataJson']),
      capturedAt: serializer.fromJson<int>(json['capturedAt']),
      expiresAt: serializer.fromJson<int>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'origin': serializer.toJson<String>(origin),
      'bookUrl': serializer.toJson<String>(bookUrl),
      'chapterIndex': serializer.toJson<int>(chapterIndex),
      'chapterUrl': serializer.toJson<String>(chapterUrl),
      'sourceOrigin': serializer.toJson<String?>(sourceOrigin),
      'pageUrl': serializer.toJson<String>(pageUrl),
      'body': serializer.toJson<String>(body),
      'contentType': serializer.toJson<String>(contentType),
      'metadataJson': serializer.toJson<String>(metadataJson),
      'capturedAt': serializer.toJson<int>(capturedAt),
      'expiresAt': serializer.toJson<int>(expiresAt),
    };
  }

  ChapterRawSnapshotRow copyWith({
    String? id,
    String? origin,
    String? bookUrl,
    int? chapterIndex,
    String? chapterUrl,
    Value<String?> sourceOrigin = const Value.absent(),
    String? pageUrl,
    String? body,
    String? contentType,
    String? metadataJson,
    int? capturedAt,
    int? expiresAt,
  }) => ChapterRawSnapshotRow(
    id: id ?? this.id,
    origin: origin ?? this.origin,
    bookUrl: bookUrl ?? this.bookUrl,
    chapterIndex: chapterIndex ?? this.chapterIndex,
    chapterUrl: chapterUrl ?? this.chapterUrl,
    sourceOrigin: sourceOrigin.present ? sourceOrigin.value : this.sourceOrigin,
    pageUrl: pageUrl ?? this.pageUrl,
    body: body ?? this.body,
    contentType: contentType ?? this.contentType,
    metadataJson: metadataJson ?? this.metadataJson,
    capturedAt: capturedAt ?? this.capturedAt,
    expiresAt: expiresAt ?? this.expiresAt,
  );
  ChapterRawSnapshotRow copyWithCompanion(ChapterRawSnapshotsCompanion data) {
    return ChapterRawSnapshotRow(
      id: data.id.present ? data.id.value : this.id,
      origin: data.origin.present ? data.origin.value : this.origin,
      bookUrl: data.bookUrl.present ? data.bookUrl.value : this.bookUrl,
      chapterIndex: data.chapterIndex.present
          ? data.chapterIndex.value
          : this.chapterIndex,
      chapterUrl: data.chapterUrl.present
          ? data.chapterUrl.value
          : this.chapterUrl,
      sourceOrigin: data.sourceOrigin.present
          ? data.sourceOrigin.value
          : this.sourceOrigin,
      pageUrl: data.pageUrl.present ? data.pageUrl.value : this.pageUrl,
      body: data.body.present ? data.body.value : this.body,
      contentType: data.contentType.present
          ? data.contentType.value
          : this.contentType,
      metadataJson: data.metadataJson.present
          ? data.metadataJson.value
          : this.metadataJson,
      capturedAt: data.capturedAt.present
          ? data.capturedAt.value
          : this.capturedAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChapterRawSnapshotRow(')
          ..write('id: $id, ')
          ..write('origin: $origin, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('sourceOrigin: $sourceOrigin, ')
          ..write('pageUrl: $pageUrl, ')
          ..write('body: $body, ')
          ..write('contentType: $contentType, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    origin,
    bookUrl,
    chapterIndex,
    chapterUrl,
    sourceOrigin,
    pageUrl,
    body,
    contentType,
    metadataJson,
    capturedAt,
    expiresAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChapterRawSnapshotRow &&
          other.id == this.id &&
          other.origin == this.origin &&
          other.bookUrl == this.bookUrl &&
          other.chapterIndex == this.chapterIndex &&
          other.chapterUrl == this.chapterUrl &&
          other.sourceOrigin == this.sourceOrigin &&
          other.pageUrl == this.pageUrl &&
          other.body == this.body &&
          other.contentType == this.contentType &&
          other.metadataJson == this.metadataJson &&
          other.capturedAt == this.capturedAt &&
          other.expiresAt == this.expiresAt);
}

class ChapterRawSnapshotsCompanion
    extends UpdateCompanion<ChapterRawSnapshotRow> {
  final Value<String> id;
  final Value<String> origin;
  final Value<String> bookUrl;
  final Value<int> chapterIndex;
  final Value<String> chapterUrl;
  final Value<String?> sourceOrigin;
  final Value<String> pageUrl;
  final Value<String> body;
  final Value<String> contentType;
  final Value<String> metadataJson;
  final Value<int> capturedAt;
  final Value<int> expiresAt;
  final Value<int> rowid;
  const ChapterRawSnapshotsCompanion({
    this.id = const Value.absent(),
    this.origin = const Value.absent(),
    this.bookUrl = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.chapterUrl = const Value.absent(),
    this.sourceOrigin = const Value.absent(),
    this.pageUrl = const Value.absent(),
    this.body = const Value.absent(),
    this.contentType = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChapterRawSnapshotsCompanion.insert({
    required String id,
    required String origin,
    required String bookUrl,
    required int chapterIndex,
    required String chapterUrl,
    this.sourceOrigin = const Value.absent(),
    required String pageUrl,
    required String body,
    this.contentType = const Value.absent(),
    this.metadataJson = const Value.absent(),
    required int capturedAt,
    required int expiresAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       origin = Value(origin),
       bookUrl = Value(bookUrl),
       chapterIndex = Value(chapterIndex),
       chapterUrl = Value(chapterUrl),
       pageUrl = Value(pageUrl),
       body = Value(body),
       capturedAt = Value(capturedAt),
       expiresAt = Value(expiresAt);
  static Insertable<ChapterRawSnapshotRow> custom({
    Expression<String>? id,
    Expression<String>? origin,
    Expression<String>? bookUrl,
    Expression<int>? chapterIndex,
    Expression<String>? chapterUrl,
    Expression<String>? sourceOrigin,
    Expression<String>? pageUrl,
    Expression<String>? body,
    Expression<String>? contentType,
    Expression<String>? metadataJson,
    Expression<int>? capturedAt,
    Expression<int>? expiresAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (origin != null) 'origin': origin,
      if (bookUrl != null) 'bookUrl': bookUrl,
      if (chapterIndex != null) 'chapterIndex': chapterIndex,
      if (chapterUrl != null) 'chapterUrl': chapterUrl,
      if (sourceOrigin != null) 'sourceOrigin': sourceOrigin,
      if (pageUrl != null) 'pageUrl': pageUrl,
      if (body != null) 'body': body,
      if (contentType != null) 'contentType': contentType,
      if (metadataJson != null) 'metadata': metadataJson,
      if (capturedAt != null) 'capturedAt': capturedAt,
      if (expiresAt != null) 'expiresAt': expiresAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChapterRawSnapshotsCompanion copyWith({
    Value<String>? id,
    Value<String>? origin,
    Value<String>? bookUrl,
    Value<int>? chapterIndex,
    Value<String>? chapterUrl,
    Value<String?>? sourceOrigin,
    Value<String>? pageUrl,
    Value<String>? body,
    Value<String>? contentType,
    Value<String>? metadataJson,
    Value<int>? capturedAt,
    Value<int>? expiresAt,
    Value<int>? rowid,
  }) {
    return ChapterRawSnapshotsCompanion(
      id: id ?? this.id,
      origin: origin ?? this.origin,
      bookUrl: bookUrl ?? this.bookUrl,
      chapterIndex: chapterIndex ?? this.chapterIndex,
      chapterUrl: chapterUrl ?? this.chapterUrl,
      sourceOrigin: sourceOrigin ?? this.sourceOrigin,
      pageUrl: pageUrl ?? this.pageUrl,
      body: body ?? this.body,
      contentType: contentType ?? this.contentType,
      metadataJson: metadataJson ?? this.metadataJson,
      capturedAt: capturedAt ?? this.capturedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (bookUrl.present) {
      map['bookUrl'] = Variable<String>(bookUrl.value);
    }
    if (chapterIndex.present) {
      map['chapterIndex'] = Variable<int>(chapterIndex.value);
    }
    if (chapterUrl.present) {
      map['chapterUrl'] = Variable<String>(chapterUrl.value);
    }
    if (sourceOrigin.present) {
      map['sourceOrigin'] = Variable<String>(sourceOrigin.value);
    }
    if (pageUrl.present) {
      map['pageUrl'] = Variable<String>(pageUrl.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (contentType.present) {
      map['contentType'] = Variable<String>(contentType.value);
    }
    if (metadataJson.present) {
      map['metadata'] = Variable<String>(metadataJson.value);
    }
    if (capturedAt.present) {
      map['capturedAt'] = Variable<int>(capturedAt.value);
    }
    if (expiresAt.present) {
      map['expiresAt'] = Variable<int>(expiresAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChapterRawSnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('origin: $origin, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('sourceOrigin: $sourceOrigin, ')
          ..write('pageUrl: $pageUrl, ')
          ..write('body: $body, ')
          ..write('contentType: $contentType, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChapterVerificationCachesTable extends ChapterVerificationCaches
    with
        TableInfo<
          $ChapterVerificationCachesTable,
          ChapterVerificationCacheRow
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChapterVerificationCachesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cacheKey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'bookUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIndexMeta = const VerificationMeta(
    'chapterIndex',
  );
  @override
  late final GeneratedColumn<int> chapterIndex = GeneratedColumn<int>(
    'chapterIndex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultJsonMeta = const VerificationMeta(
    'resultJson',
  );
  @override
  late final GeneratedColumn<String> resultJson = GeneratedColumn<String>(
    'resultJson',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta(
    'checkedAt',
  );
  @override
  late final GeneratedColumn<int> checkedAt = GeneratedColumn<int>(
    'checkedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expiresAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    cacheKey,
    bookUrl,
    chapterIndex,
    resultJson,
    checkedAt,
    expiresAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapter_verification_caches';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChapterVerificationCacheRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cacheKey')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cacheKey']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('bookUrl')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['bookUrl']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('chapterIndex')) {
      context.handle(
        _chapterIndexMeta,
        chapterIndex.isAcceptableOrUnknown(
          data['chapterIndex']!,
          _chapterIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chapterIndexMeta);
    }
    if (data.containsKey('resultJson')) {
      context.handle(
        _resultJsonMeta,
        resultJson.isAcceptableOrUnknown(data['resultJson']!, _resultJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_resultJsonMeta);
    }
    if (data.containsKey('checkedAt')) {
      context.handle(
        _checkedAtMeta,
        checkedAt.isAcceptableOrUnknown(data['checkedAt']!, _checkedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_checkedAtMeta);
    }
    if (data.containsKey('expiresAt')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expiresAt']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  ChapterVerificationCacheRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChapterVerificationCacheRow(
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cacheKey'],
      )!,
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookUrl'],
      )!,
      chapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapterIndex'],
      )!,
      resultJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resultJson'],
      )!,
      checkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}checkedAt'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expiresAt'],
      )!,
    );
  }

  @override
  $ChapterVerificationCachesTable createAlias(String alias) {
    return $ChapterVerificationCachesTable(attachedDatabase, alias);
  }
}

class ChapterVerificationCacheRow extends DataClass
    implements Insertable<ChapterVerificationCacheRow> {
  final String cacheKey;
  final String bookUrl;
  final int chapterIndex;
  final String resultJson;
  final int checkedAt;
  final int expiresAt;
  const ChapterVerificationCacheRow({
    required this.cacheKey,
    required this.bookUrl,
    required this.chapterIndex,
    required this.resultJson,
    required this.checkedAt,
    required this.expiresAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cacheKey'] = Variable<String>(cacheKey);
    map['bookUrl'] = Variable<String>(bookUrl);
    map['chapterIndex'] = Variable<int>(chapterIndex);
    map['resultJson'] = Variable<String>(resultJson);
    map['checkedAt'] = Variable<int>(checkedAt);
    map['expiresAt'] = Variable<int>(expiresAt);
    return map;
  }

  ChapterVerificationCachesCompanion toCompanion(bool nullToAbsent) {
    return ChapterVerificationCachesCompanion(
      cacheKey: Value(cacheKey),
      bookUrl: Value(bookUrl),
      chapterIndex: Value(chapterIndex),
      resultJson: Value(resultJson),
      checkedAt: Value(checkedAt),
      expiresAt: Value(expiresAt),
    );
  }

  factory ChapterVerificationCacheRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChapterVerificationCacheRow(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      bookUrl: serializer.fromJson<String>(json['bookUrl']),
      chapterIndex: serializer.fromJson<int>(json['chapterIndex']),
      resultJson: serializer.fromJson<String>(json['resultJson']),
      checkedAt: serializer.fromJson<int>(json['checkedAt']),
      expiresAt: serializer.fromJson<int>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'bookUrl': serializer.toJson<String>(bookUrl),
      'chapterIndex': serializer.toJson<int>(chapterIndex),
      'resultJson': serializer.toJson<String>(resultJson),
      'checkedAt': serializer.toJson<int>(checkedAt),
      'expiresAt': serializer.toJson<int>(expiresAt),
    };
  }

  ChapterVerificationCacheRow copyWith({
    String? cacheKey,
    String? bookUrl,
    int? chapterIndex,
    String? resultJson,
    int? checkedAt,
    int? expiresAt,
  }) => ChapterVerificationCacheRow(
    cacheKey: cacheKey ?? this.cacheKey,
    bookUrl: bookUrl ?? this.bookUrl,
    chapterIndex: chapterIndex ?? this.chapterIndex,
    resultJson: resultJson ?? this.resultJson,
    checkedAt: checkedAt ?? this.checkedAt,
    expiresAt: expiresAt ?? this.expiresAt,
  );
  ChapterVerificationCacheRow copyWithCompanion(
    ChapterVerificationCachesCompanion data,
  ) {
    return ChapterVerificationCacheRow(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      bookUrl: data.bookUrl.present ? data.bookUrl.value : this.bookUrl,
      chapterIndex: data.chapterIndex.present
          ? data.chapterIndex.value
          : this.chapterIndex,
      resultJson: data.resultJson.present
          ? data.resultJson.value
          : this.resultJson,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChapterVerificationCacheRow(')
          ..write('cacheKey: $cacheKey, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('resultJson: $resultJson, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    cacheKey,
    bookUrl,
    chapterIndex,
    resultJson,
    checkedAt,
    expiresAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChapterVerificationCacheRow &&
          other.cacheKey == this.cacheKey &&
          other.bookUrl == this.bookUrl &&
          other.chapterIndex == this.chapterIndex &&
          other.resultJson == this.resultJson &&
          other.checkedAt == this.checkedAt &&
          other.expiresAt == this.expiresAt);
}

class ChapterVerificationCachesCompanion
    extends UpdateCompanion<ChapterVerificationCacheRow> {
  final Value<String> cacheKey;
  final Value<String> bookUrl;
  final Value<int> chapterIndex;
  final Value<String> resultJson;
  final Value<int> checkedAt;
  final Value<int> expiresAt;
  final Value<int> rowid;
  const ChapterVerificationCachesCompanion({
    this.cacheKey = const Value.absent(),
    this.bookUrl = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.resultJson = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChapterVerificationCachesCompanion.insert({
    required String cacheKey,
    required String bookUrl,
    required int chapterIndex,
    required String resultJson,
    required int checkedAt,
    required int expiresAt,
    this.rowid = const Value.absent(),
  }) : cacheKey = Value(cacheKey),
       bookUrl = Value(bookUrl),
       chapterIndex = Value(chapterIndex),
       resultJson = Value(resultJson),
       checkedAt = Value(checkedAt),
       expiresAt = Value(expiresAt);
  static Insertable<ChapterVerificationCacheRow> custom({
    Expression<String>? cacheKey,
    Expression<String>? bookUrl,
    Expression<int>? chapterIndex,
    Expression<String>? resultJson,
    Expression<int>? checkedAt,
    Expression<int>? expiresAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cacheKey': cacheKey,
      if (bookUrl != null) 'bookUrl': bookUrl,
      if (chapterIndex != null) 'chapterIndex': chapterIndex,
      if (resultJson != null) 'resultJson': resultJson,
      if (checkedAt != null) 'checkedAt': checkedAt,
      if (expiresAt != null) 'expiresAt': expiresAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChapterVerificationCachesCompanion copyWith({
    Value<String>? cacheKey,
    Value<String>? bookUrl,
    Value<int>? chapterIndex,
    Value<String>? resultJson,
    Value<int>? checkedAt,
    Value<int>? expiresAt,
    Value<int>? rowid,
  }) {
    return ChapterVerificationCachesCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      bookUrl: bookUrl ?? this.bookUrl,
      chapterIndex: chapterIndex ?? this.chapterIndex,
      resultJson: resultJson ?? this.resultJson,
      checkedAt: checkedAt ?? this.checkedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cacheKey'] = Variable<String>(cacheKey.value);
    }
    if (bookUrl.present) {
      map['bookUrl'] = Variable<String>(bookUrl.value);
    }
    if (chapterIndex.present) {
      map['chapterIndex'] = Variable<int>(chapterIndex.value);
    }
    if (resultJson.present) {
      map['resultJson'] = Variable<String>(resultJson.value);
    }
    if (checkedAt.present) {
      map['checkedAt'] = Variable<int>(checkedAt.value);
    }
    if (expiresAt.present) {
      map['expiresAt'] = Variable<int>(expiresAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChapterVerificationCachesCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('resultJson: $resultJson, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SourceQualityStatsTable extends SourceQualityStats
    with TableInfo<$SourceQualityStatsTable, SourceQualityStatRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SourceQualityStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceOriginMeta = const VerificationMeta(
    'sourceOrigin',
  );
  @override
  late final GeneratedColumn<String> sourceOrigin = GeneratedColumn<String>(
    'sourceOrigin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scopeBookUrlMeta = const VerificationMeta(
    'scopeBookUrl',
  );
  @override
  late final GeneratedColumn<String> scopeBookUrl = GeneratedColumn<String>(
    'scopeBookUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _mismatchCountMeta = const VerificationMeta(
    'mismatchCount',
  );
  @override
  late final GeneratedColumn<int> mismatchCount = GeneratedColumn<int>(
    'mismatchCount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _verifiedCountMeta = const VerificationMeta(
    'verifiedCount',
  );
  @override
  late final GeneratedColumn<int> verifiedCount = GeneratedColumn<int>(
    'verifiedCount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastMismatchAtMeta = const VerificationMeta(
    'lastMismatchAt',
  );
  @override
  late final GeneratedColumn<int> lastMismatchAt = GeneratedColumn<int>(
    'lastMismatchAt',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quarantinedUntilMeta = const VerificationMeta(
    'quarantinedUntil',
  );
  @override
  late final GeneratedColumn<int> quarantinedUntil = GeneratedColumn<int>(
    'quarantinedUntil',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('healthy'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updatedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sourceOrigin,
    scopeBookUrl,
    mismatchCount,
    verifiedCount,
    lastMismatchAt,
    quarantinedUntil,
    status,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'source_quality_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<SourceQualityStatRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sourceOrigin')) {
      context.handle(
        _sourceOriginMeta,
        sourceOrigin.isAcceptableOrUnknown(
          data['sourceOrigin']!,
          _sourceOriginMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceOriginMeta);
    }
    if (data.containsKey('scopeBookUrl')) {
      context.handle(
        _scopeBookUrlMeta,
        scopeBookUrl.isAcceptableOrUnknown(
          data['scopeBookUrl']!,
          _scopeBookUrlMeta,
        ),
      );
    }
    if (data.containsKey('mismatchCount')) {
      context.handle(
        _mismatchCountMeta,
        mismatchCount.isAcceptableOrUnknown(
          data['mismatchCount']!,
          _mismatchCountMeta,
        ),
      );
    }
    if (data.containsKey('verifiedCount')) {
      context.handle(
        _verifiedCountMeta,
        verifiedCount.isAcceptableOrUnknown(
          data['verifiedCount']!,
          _verifiedCountMeta,
        ),
      );
    }
    if (data.containsKey('lastMismatchAt')) {
      context.handle(
        _lastMismatchAtMeta,
        lastMismatchAt.isAcceptableOrUnknown(
          data['lastMismatchAt']!,
          _lastMismatchAtMeta,
        ),
      );
    }
    if (data.containsKey('quarantinedUntil')) {
      context.handle(
        _quarantinedUntilMeta,
        quarantinedUntil.isAcceptableOrUnknown(
          data['quarantinedUntil']!,
          _quarantinedUntilMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('updatedAt')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updatedAt']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceOrigin, scopeBookUrl};
  @override
  SourceQualityStatRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SourceQualityStatRow(
      sourceOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sourceOrigin'],
      )!,
      scopeBookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scopeBookUrl'],
      )!,
      mismatchCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mismatchCount'],
      )!,
      verifiedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}verifiedCount'],
      )!,
      lastMismatchAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lastMismatchAt'],
      ),
      quarantinedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quarantinedUntil'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updatedAt'],
      )!,
    );
  }

  @override
  $SourceQualityStatsTable createAlias(String alias) {
    return $SourceQualityStatsTable(attachedDatabase, alias);
  }
}

class SourceQualityStatRow extends DataClass
    implements Insertable<SourceQualityStatRow> {
  final String sourceOrigin;
  final String scopeBookUrl;
  final int mismatchCount;
  final int verifiedCount;
  final int? lastMismatchAt;
  final int? quarantinedUntil;
  final String status;
  final int updatedAt;
  const SourceQualityStatRow({
    required this.sourceOrigin,
    required this.scopeBookUrl,
    required this.mismatchCount,
    required this.verifiedCount,
    this.lastMismatchAt,
    this.quarantinedUntil,
    required this.status,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sourceOrigin'] = Variable<String>(sourceOrigin);
    map['scopeBookUrl'] = Variable<String>(scopeBookUrl);
    map['mismatchCount'] = Variable<int>(mismatchCount);
    map['verifiedCount'] = Variable<int>(verifiedCount);
    if (!nullToAbsent || lastMismatchAt != null) {
      map['lastMismatchAt'] = Variable<int>(lastMismatchAt);
    }
    if (!nullToAbsent || quarantinedUntil != null) {
      map['quarantinedUntil'] = Variable<int>(quarantinedUntil);
    }
    map['status'] = Variable<String>(status);
    map['updatedAt'] = Variable<int>(updatedAt);
    return map;
  }

  SourceQualityStatsCompanion toCompanion(bool nullToAbsent) {
    return SourceQualityStatsCompanion(
      sourceOrigin: Value(sourceOrigin),
      scopeBookUrl: Value(scopeBookUrl),
      mismatchCount: Value(mismatchCount),
      verifiedCount: Value(verifiedCount),
      lastMismatchAt: lastMismatchAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastMismatchAt),
      quarantinedUntil: quarantinedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(quarantinedUntil),
      status: Value(status),
      updatedAt: Value(updatedAt),
    );
  }

  factory SourceQualityStatRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SourceQualityStatRow(
      sourceOrigin: serializer.fromJson<String>(json['sourceOrigin']),
      scopeBookUrl: serializer.fromJson<String>(json['scopeBookUrl']),
      mismatchCount: serializer.fromJson<int>(json['mismatchCount']),
      verifiedCount: serializer.fromJson<int>(json['verifiedCount']),
      lastMismatchAt: serializer.fromJson<int?>(json['lastMismatchAt']),
      quarantinedUntil: serializer.fromJson<int?>(json['quarantinedUntil']),
      status: serializer.fromJson<String>(json['status']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sourceOrigin': serializer.toJson<String>(sourceOrigin),
      'scopeBookUrl': serializer.toJson<String>(scopeBookUrl),
      'mismatchCount': serializer.toJson<int>(mismatchCount),
      'verifiedCount': serializer.toJson<int>(verifiedCount),
      'lastMismatchAt': serializer.toJson<int?>(lastMismatchAt),
      'quarantinedUntil': serializer.toJson<int?>(quarantinedUntil),
      'status': serializer.toJson<String>(status),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  SourceQualityStatRow copyWith({
    String? sourceOrigin,
    String? scopeBookUrl,
    int? mismatchCount,
    int? verifiedCount,
    Value<int?> lastMismatchAt = const Value.absent(),
    Value<int?> quarantinedUntil = const Value.absent(),
    String? status,
    int? updatedAt,
  }) => SourceQualityStatRow(
    sourceOrigin: sourceOrigin ?? this.sourceOrigin,
    scopeBookUrl: scopeBookUrl ?? this.scopeBookUrl,
    mismatchCount: mismatchCount ?? this.mismatchCount,
    verifiedCount: verifiedCount ?? this.verifiedCount,
    lastMismatchAt: lastMismatchAt.present
        ? lastMismatchAt.value
        : this.lastMismatchAt,
    quarantinedUntil: quarantinedUntil.present
        ? quarantinedUntil.value
        : this.quarantinedUntil,
    status: status ?? this.status,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SourceQualityStatRow copyWithCompanion(SourceQualityStatsCompanion data) {
    return SourceQualityStatRow(
      sourceOrigin: data.sourceOrigin.present
          ? data.sourceOrigin.value
          : this.sourceOrigin,
      scopeBookUrl: data.scopeBookUrl.present
          ? data.scopeBookUrl.value
          : this.scopeBookUrl,
      mismatchCount: data.mismatchCount.present
          ? data.mismatchCount.value
          : this.mismatchCount,
      verifiedCount: data.verifiedCount.present
          ? data.verifiedCount.value
          : this.verifiedCount,
      lastMismatchAt: data.lastMismatchAt.present
          ? data.lastMismatchAt.value
          : this.lastMismatchAt,
      quarantinedUntil: data.quarantinedUntil.present
          ? data.quarantinedUntil.value
          : this.quarantinedUntil,
      status: data.status.present ? data.status.value : this.status,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SourceQualityStatRow(')
          ..write('sourceOrigin: $sourceOrigin, ')
          ..write('scopeBookUrl: $scopeBookUrl, ')
          ..write('mismatchCount: $mismatchCount, ')
          ..write('verifiedCount: $verifiedCount, ')
          ..write('lastMismatchAt: $lastMismatchAt, ')
          ..write('quarantinedUntil: $quarantinedUntil, ')
          ..write('status: $status, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sourceOrigin,
    scopeBookUrl,
    mismatchCount,
    verifiedCount,
    lastMismatchAt,
    quarantinedUntil,
    status,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SourceQualityStatRow &&
          other.sourceOrigin == this.sourceOrigin &&
          other.scopeBookUrl == this.scopeBookUrl &&
          other.mismatchCount == this.mismatchCount &&
          other.verifiedCount == this.verifiedCount &&
          other.lastMismatchAt == this.lastMismatchAt &&
          other.quarantinedUntil == this.quarantinedUntil &&
          other.status == this.status &&
          other.updatedAt == this.updatedAt);
}

class SourceQualityStatsCompanion
    extends UpdateCompanion<SourceQualityStatRow> {
  final Value<String> sourceOrigin;
  final Value<String> scopeBookUrl;
  final Value<int> mismatchCount;
  final Value<int> verifiedCount;
  final Value<int?> lastMismatchAt;
  final Value<int?> quarantinedUntil;
  final Value<String> status;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const SourceQualityStatsCompanion({
    this.sourceOrigin = const Value.absent(),
    this.scopeBookUrl = const Value.absent(),
    this.mismatchCount = const Value.absent(),
    this.verifiedCount = const Value.absent(),
    this.lastMismatchAt = const Value.absent(),
    this.quarantinedUntil = const Value.absent(),
    this.status = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SourceQualityStatsCompanion.insert({
    required String sourceOrigin,
    this.scopeBookUrl = const Value.absent(),
    this.mismatchCount = const Value.absent(),
    this.verifiedCount = const Value.absent(),
    this.lastMismatchAt = const Value.absent(),
    this.quarantinedUntil = const Value.absent(),
    this.status = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : sourceOrigin = Value(sourceOrigin),
       updatedAt = Value(updatedAt);
  static Insertable<SourceQualityStatRow> custom({
    Expression<String>? sourceOrigin,
    Expression<String>? scopeBookUrl,
    Expression<int>? mismatchCount,
    Expression<int>? verifiedCount,
    Expression<int>? lastMismatchAt,
    Expression<int>? quarantinedUntil,
    Expression<String>? status,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceOrigin != null) 'sourceOrigin': sourceOrigin,
      if (scopeBookUrl != null) 'scopeBookUrl': scopeBookUrl,
      if (mismatchCount != null) 'mismatchCount': mismatchCount,
      if (verifiedCount != null) 'verifiedCount': verifiedCount,
      if (lastMismatchAt != null) 'lastMismatchAt': lastMismatchAt,
      if (quarantinedUntil != null) 'quarantinedUntil': quarantinedUntil,
      if (status != null) 'status': status,
      if (updatedAt != null) 'updatedAt': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SourceQualityStatsCompanion copyWith({
    Value<String>? sourceOrigin,
    Value<String>? scopeBookUrl,
    Value<int>? mismatchCount,
    Value<int>? verifiedCount,
    Value<int?>? lastMismatchAt,
    Value<int?>? quarantinedUntil,
    Value<String>? status,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return SourceQualityStatsCompanion(
      sourceOrigin: sourceOrigin ?? this.sourceOrigin,
      scopeBookUrl: scopeBookUrl ?? this.scopeBookUrl,
      mismatchCount: mismatchCount ?? this.mismatchCount,
      verifiedCount: verifiedCount ?? this.verifiedCount,
      lastMismatchAt: lastMismatchAt ?? this.lastMismatchAt,
      quarantinedUntil: quarantinedUntil ?? this.quarantinedUntil,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceOrigin.present) {
      map['sourceOrigin'] = Variable<String>(sourceOrigin.value);
    }
    if (scopeBookUrl.present) {
      map['scopeBookUrl'] = Variable<String>(scopeBookUrl.value);
    }
    if (mismatchCount.present) {
      map['mismatchCount'] = Variable<int>(mismatchCount.value);
    }
    if (verifiedCount.present) {
      map['verifiedCount'] = Variable<int>(verifiedCount.value);
    }
    if (lastMismatchAt.present) {
      map['lastMismatchAt'] = Variable<int>(lastMismatchAt.value);
    }
    if (quarantinedUntil.present) {
      map['quarantinedUntil'] = Variable<int>(quarantinedUntil.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (updatedAt.present) {
      map['updatedAt'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourceQualityStatsCompanion(')
          ..write('sourceOrigin: $sourceOrigin, ')
          ..write('scopeBookUrl: $scopeBookUrl, ')
          ..write('mismatchCount: $mismatchCount, ')
          ..write('verifiedCount: $verifiedCount, ')
          ..write('lastMismatchAt: $lastMismatchAt, ')
          ..write('quarantinedUntil: $quarantinedUntil, ')
          ..write('status: $status, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookFingerprintsTable extends BookFingerprints
    with TableInfo<$BookFingerprintsTable, BookFingerprintRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookFingerprintsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'bookUrl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fingerprintJsonMeta = const VerificationMeta(
    'fingerprintJson',
  );
  @override
  late final GeneratedColumn<String> fingerprintJson = GeneratedColumn<String>(
    'fingerprintJson',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sampleChapterCountMeta =
      const VerificationMeta('sampleChapterCount');
  @override
  late final GeneratedColumn<int> sampleChapterCount = GeneratedColumn<int>(
    'sampleChapterCount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sampleHashMeta = const VerificationMeta(
    'sampleHash',
  );
  @override
  late final GeneratedColumn<String> sampleHash = GeneratedColumn<String>(
    'sampleHash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updatedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    origin,
    bookUrl,
    fingerprintJson,
    sampleChapterCount,
    sampleHash,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_fingerprints';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookFingerprintRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('bookUrl')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['bookUrl']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('fingerprintJson')) {
      context.handle(
        _fingerprintJsonMeta,
        fingerprintJson.isAcceptableOrUnknown(
          data['fingerprintJson']!,
          _fingerprintJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintJsonMeta);
    }
    if (data.containsKey('sampleChapterCount')) {
      context.handle(
        _sampleChapterCountMeta,
        sampleChapterCount.isAcceptableOrUnknown(
          data['sampleChapterCount']!,
          _sampleChapterCountMeta,
        ),
      );
    }
    if (data.containsKey('sampleHash')) {
      context.handle(
        _sampleHashMeta,
        sampleHash.isAcceptableOrUnknown(data['sampleHash']!, _sampleHashMeta),
      );
    }
    if (data.containsKey('updatedAt')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updatedAt']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {origin, bookUrl};
  @override
  BookFingerprintRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookFingerprintRow(
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookUrl'],
      )!,
      fingerprintJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprintJson'],
      )!,
      sampleChapterCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sampleChapterCount'],
      )!,
      sampleHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sampleHash'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updatedAt'],
      )!,
    );
  }

  @override
  $BookFingerprintsTable createAlias(String alias) {
    return $BookFingerprintsTable(attachedDatabase, alias);
  }
}

class BookFingerprintRow extends DataClass
    implements Insertable<BookFingerprintRow> {
  final String origin;
  final String bookUrl;
  final String fingerprintJson;
  final int sampleChapterCount;
  final String? sampleHash;
  final int updatedAt;
  const BookFingerprintRow({
    required this.origin,
    required this.bookUrl,
    required this.fingerprintJson,
    required this.sampleChapterCount,
    this.sampleHash,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['origin'] = Variable<String>(origin);
    map['bookUrl'] = Variable<String>(bookUrl);
    map['fingerprintJson'] = Variable<String>(fingerprintJson);
    map['sampleChapterCount'] = Variable<int>(sampleChapterCount);
    if (!nullToAbsent || sampleHash != null) {
      map['sampleHash'] = Variable<String>(sampleHash);
    }
    map['updatedAt'] = Variable<int>(updatedAt);
    return map;
  }

  BookFingerprintsCompanion toCompanion(bool nullToAbsent) {
    return BookFingerprintsCompanion(
      origin: Value(origin),
      bookUrl: Value(bookUrl),
      fingerprintJson: Value(fingerprintJson),
      sampleChapterCount: Value(sampleChapterCount),
      sampleHash: sampleHash == null && nullToAbsent
          ? const Value.absent()
          : Value(sampleHash),
      updatedAt: Value(updatedAt),
    );
  }

  factory BookFingerprintRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookFingerprintRow(
      origin: serializer.fromJson<String>(json['origin']),
      bookUrl: serializer.fromJson<String>(json['bookUrl']),
      fingerprintJson: serializer.fromJson<String>(json['fingerprintJson']),
      sampleChapterCount: serializer.fromJson<int>(json['sampleChapterCount']),
      sampleHash: serializer.fromJson<String?>(json['sampleHash']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'origin': serializer.toJson<String>(origin),
      'bookUrl': serializer.toJson<String>(bookUrl),
      'fingerprintJson': serializer.toJson<String>(fingerprintJson),
      'sampleChapterCount': serializer.toJson<int>(sampleChapterCount),
      'sampleHash': serializer.toJson<String?>(sampleHash),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  BookFingerprintRow copyWith({
    String? origin,
    String? bookUrl,
    String? fingerprintJson,
    int? sampleChapterCount,
    Value<String?> sampleHash = const Value.absent(),
    int? updatedAt,
  }) => BookFingerprintRow(
    origin: origin ?? this.origin,
    bookUrl: bookUrl ?? this.bookUrl,
    fingerprintJson: fingerprintJson ?? this.fingerprintJson,
    sampleChapterCount: sampleChapterCount ?? this.sampleChapterCount,
    sampleHash: sampleHash.present ? sampleHash.value : this.sampleHash,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BookFingerprintRow copyWithCompanion(BookFingerprintsCompanion data) {
    return BookFingerprintRow(
      origin: data.origin.present ? data.origin.value : this.origin,
      bookUrl: data.bookUrl.present ? data.bookUrl.value : this.bookUrl,
      fingerprintJson: data.fingerprintJson.present
          ? data.fingerprintJson.value
          : this.fingerprintJson,
      sampleChapterCount: data.sampleChapterCount.present
          ? data.sampleChapterCount.value
          : this.sampleChapterCount,
      sampleHash: data.sampleHash.present
          ? data.sampleHash.value
          : this.sampleHash,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookFingerprintRow(')
          ..write('origin: $origin, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('fingerprintJson: $fingerprintJson, ')
          ..write('sampleChapterCount: $sampleChapterCount, ')
          ..write('sampleHash: $sampleHash, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    origin,
    bookUrl,
    fingerprintJson,
    sampleChapterCount,
    sampleHash,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookFingerprintRow &&
          other.origin == this.origin &&
          other.bookUrl == this.bookUrl &&
          other.fingerprintJson == this.fingerprintJson &&
          other.sampleChapterCount == this.sampleChapterCount &&
          other.sampleHash == this.sampleHash &&
          other.updatedAt == this.updatedAt);
}

class BookFingerprintsCompanion extends UpdateCompanion<BookFingerprintRow> {
  final Value<String> origin;
  final Value<String> bookUrl;
  final Value<String> fingerprintJson;
  final Value<int> sampleChapterCount;
  final Value<String?> sampleHash;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const BookFingerprintsCompanion({
    this.origin = const Value.absent(),
    this.bookUrl = const Value.absent(),
    this.fingerprintJson = const Value.absent(),
    this.sampleChapterCount = const Value.absent(),
    this.sampleHash = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookFingerprintsCompanion.insert({
    required String origin,
    required String bookUrl,
    required String fingerprintJson,
    this.sampleChapterCount = const Value.absent(),
    this.sampleHash = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : origin = Value(origin),
       bookUrl = Value(bookUrl),
       fingerprintJson = Value(fingerprintJson),
       updatedAt = Value(updatedAt);
  static Insertable<BookFingerprintRow> custom({
    Expression<String>? origin,
    Expression<String>? bookUrl,
    Expression<String>? fingerprintJson,
    Expression<int>? sampleChapterCount,
    Expression<String>? sampleHash,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (origin != null) 'origin': origin,
      if (bookUrl != null) 'bookUrl': bookUrl,
      if (fingerprintJson != null) 'fingerprintJson': fingerprintJson,
      if (sampleChapterCount != null) 'sampleChapterCount': sampleChapterCount,
      if (sampleHash != null) 'sampleHash': sampleHash,
      if (updatedAt != null) 'updatedAt': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookFingerprintsCompanion copyWith({
    Value<String>? origin,
    Value<String>? bookUrl,
    Value<String>? fingerprintJson,
    Value<int>? sampleChapterCount,
    Value<String?>? sampleHash,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return BookFingerprintsCompanion(
      origin: origin ?? this.origin,
      bookUrl: bookUrl ?? this.bookUrl,
      fingerprintJson: fingerprintJson ?? this.fingerprintJson,
      sampleChapterCount: sampleChapterCount ?? this.sampleChapterCount,
      sampleHash: sampleHash ?? this.sampleHash,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (bookUrl.present) {
      map['bookUrl'] = Variable<String>(bookUrl.value);
    }
    if (fingerprintJson.present) {
      map['fingerprintJson'] = Variable<String>(fingerprintJson.value);
    }
    if (sampleChapterCount.present) {
      map['sampleChapterCount'] = Variable<int>(sampleChapterCount.value);
    }
    if (sampleHash.present) {
      map['sampleHash'] = Variable<String>(sampleHash.value);
    }
    if (updatedAt.present) {
      map['updatedAt'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookFingerprintsCompanion(')
          ..write('origin: $origin, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('fingerprintJson: $fingerprintJson, ')
          ..write('sampleChapterCount: $sampleChapterCount, ')
          ..write('sampleHash: $sampleHash, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookClassificationsTable extends BookClassifications
    with TableInfo<$BookClassificationsTable, BookClassificationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookClassificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookKeyMeta = const VerificationMeta(
    'bookKey',
  );
  @override
  late final GeneratedColumn<String> bookKey = GeneratedColumn<String>(
    'bookKey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'categoryId',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tagsJson',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('rule'),
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lockedMeta = const VerificationMeta('locked');
  @override
  late final GeneratedColumn<bool> locked = GeneratedColumn<bool>(
    'locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _taxonomyVersionMeta = const VerificationMeta(
    'taxonomyVersion',
  );
  @override
  late final GeneratedColumn<int> taxonomyVersion = GeneratedColumn<int>(
    'taxonomyVersion',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updatedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookKey,
    categoryId,
    tagsJson,
    source,
    confidence,
    locked,
    taxonomyVersion,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_classifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookClassificationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bookKey')) {
      context.handle(
        _bookKeyMeta,
        bookKey.isAcceptableOrUnknown(data['bookKey']!, _bookKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_bookKeyMeta);
    }
    if (data.containsKey('categoryId')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['categoryId']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('tagsJson')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tagsJson']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('locked')) {
      context.handle(
        _lockedMeta,
        locked.isAcceptableOrUnknown(data['locked']!, _lockedMeta),
      );
    }
    if (data.containsKey('taxonomyVersion')) {
      context.handle(
        _taxonomyVersionMeta,
        taxonomyVersion.isAcceptableOrUnknown(
          data['taxonomyVersion']!,
          _taxonomyVersionMeta,
        ),
      );
    }
    if (data.containsKey('updatedAt')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updatedAt']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookKey};
  @override
  BookClassificationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookClassificationRow(
      bookKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookKey'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoryId'],
      ),
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tagsJson'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      ),
      locked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}locked'],
      )!,
      taxonomyVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}taxonomyVersion'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updatedAt'],
      )!,
    );
  }

  @override
  $BookClassificationsTable createAlias(String alias) {
    return $BookClassificationsTable(attachedDatabase, alias);
  }
}

class BookClassificationRow extends DataClass
    implements Insertable<BookClassificationRow> {
  final String bookKey;
  final String? categoryId;
  final String tagsJson;
  final String source;
  final double? confidence;
  final bool locked;
  final int? taxonomyVersion;
  final int updatedAt;
  const BookClassificationRow({
    required this.bookKey,
    this.categoryId,
    required this.tagsJson,
    required this.source,
    this.confidence,
    required this.locked,
    this.taxonomyVersion,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bookKey'] = Variable<String>(bookKey);
    if (!nullToAbsent || categoryId != null) {
      map['categoryId'] = Variable<String>(categoryId);
    }
    map['tagsJson'] = Variable<String>(tagsJson);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || confidence != null) {
      map['confidence'] = Variable<double>(confidence);
    }
    map['locked'] = Variable<bool>(locked);
    if (!nullToAbsent || taxonomyVersion != null) {
      map['taxonomyVersion'] = Variable<int>(taxonomyVersion);
    }
    map['updatedAt'] = Variable<int>(updatedAt);
    return map;
  }

  BookClassificationsCompanion toCompanion(bool nullToAbsent) {
    return BookClassificationsCompanion(
      bookKey: Value(bookKey),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      tagsJson: Value(tagsJson),
      source: Value(source),
      confidence: confidence == null && nullToAbsent
          ? const Value.absent()
          : Value(confidence),
      locked: Value(locked),
      taxonomyVersion: taxonomyVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(taxonomyVersion),
      updatedAt: Value(updatedAt),
    );
  }

  factory BookClassificationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookClassificationRow(
      bookKey: serializer.fromJson<String>(json['bookKey']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      source: serializer.fromJson<String>(json['source']),
      confidence: serializer.fromJson<double?>(json['confidence']),
      locked: serializer.fromJson<bool>(json['locked']),
      taxonomyVersion: serializer.fromJson<int?>(json['taxonomyVersion']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookKey': serializer.toJson<String>(bookKey),
      'categoryId': serializer.toJson<String?>(categoryId),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'source': serializer.toJson<String>(source),
      'confidence': serializer.toJson<double?>(confidence),
      'locked': serializer.toJson<bool>(locked),
      'taxonomyVersion': serializer.toJson<int?>(taxonomyVersion),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  BookClassificationRow copyWith({
    String? bookKey,
    Value<String?> categoryId = const Value.absent(),
    String? tagsJson,
    String? source,
    Value<double?> confidence = const Value.absent(),
    bool? locked,
    Value<int?> taxonomyVersion = const Value.absent(),
    int? updatedAt,
  }) => BookClassificationRow(
    bookKey: bookKey ?? this.bookKey,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    tagsJson: tagsJson ?? this.tagsJson,
    source: source ?? this.source,
    confidence: confidence.present ? confidence.value : this.confidence,
    locked: locked ?? this.locked,
    taxonomyVersion: taxonomyVersion.present
        ? taxonomyVersion.value
        : this.taxonomyVersion,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BookClassificationRow copyWithCompanion(BookClassificationsCompanion data) {
    return BookClassificationRow(
      bookKey: data.bookKey.present ? data.bookKey.value : this.bookKey,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      source: data.source.present ? data.source.value : this.source,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      locked: data.locked.present ? data.locked.value : this.locked,
      taxonomyVersion: data.taxonomyVersion.present
          ? data.taxonomyVersion.value
          : this.taxonomyVersion,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookClassificationRow(')
          ..write('bookKey: $bookKey, ')
          ..write('categoryId: $categoryId, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('source: $source, ')
          ..write('confidence: $confidence, ')
          ..write('locked: $locked, ')
          ..write('taxonomyVersion: $taxonomyVersion, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookKey,
    categoryId,
    tagsJson,
    source,
    confidence,
    locked,
    taxonomyVersion,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookClassificationRow &&
          other.bookKey == this.bookKey &&
          other.categoryId == this.categoryId &&
          other.tagsJson == this.tagsJson &&
          other.source == this.source &&
          other.confidence == this.confidence &&
          other.locked == this.locked &&
          other.taxonomyVersion == this.taxonomyVersion &&
          other.updatedAt == this.updatedAt);
}

class BookClassificationsCompanion
    extends UpdateCompanion<BookClassificationRow> {
  final Value<String> bookKey;
  final Value<String?> categoryId;
  final Value<String> tagsJson;
  final Value<String> source;
  final Value<double?> confidence;
  final Value<bool> locked;
  final Value<int?> taxonomyVersion;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const BookClassificationsCompanion({
    this.bookKey = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.source = const Value.absent(),
    this.confidence = const Value.absent(),
    this.locked = const Value.absent(),
    this.taxonomyVersion = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookClassificationsCompanion.insert({
    required String bookKey,
    this.categoryId = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.source = const Value.absent(),
    this.confidence = const Value.absent(),
    this.locked = const Value.absent(),
    this.taxonomyVersion = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookKey = Value(bookKey);
  static Insertable<BookClassificationRow> custom({
    Expression<String>? bookKey,
    Expression<String>? categoryId,
    Expression<String>? tagsJson,
    Expression<String>? source,
    Expression<double>? confidence,
    Expression<bool>? locked,
    Expression<int>? taxonomyVersion,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookKey != null) 'bookKey': bookKey,
      if (categoryId != null) 'categoryId': categoryId,
      if (tagsJson != null) 'tagsJson': tagsJson,
      if (source != null) 'source': source,
      if (confidence != null) 'confidence': confidence,
      if (locked != null) 'locked': locked,
      if (taxonomyVersion != null) 'taxonomyVersion': taxonomyVersion,
      if (updatedAt != null) 'updatedAt': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookClassificationsCompanion copyWith({
    Value<String>? bookKey,
    Value<String?>? categoryId,
    Value<String>? tagsJson,
    Value<String>? source,
    Value<double?>? confidence,
    Value<bool>? locked,
    Value<int?>? taxonomyVersion,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return BookClassificationsCompanion(
      bookKey: bookKey ?? this.bookKey,
      categoryId: categoryId ?? this.categoryId,
      tagsJson: tagsJson ?? this.tagsJson,
      source: source ?? this.source,
      confidence: confidence ?? this.confidence,
      locked: locked ?? this.locked,
      taxonomyVersion: taxonomyVersion ?? this.taxonomyVersion,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookKey.present) {
      map['bookKey'] = Variable<String>(bookKey.value);
    }
    if (categoryId.present) {
      map['categoryId'] = Variable<String>(categoryId.value);
    }
    if (tagsJson.present) {
      map['tagsJson'] = Variable<String>(tagsJson.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (locked.present) {
      map['locked'] = Variable<bool>(locked.value);
    }
    if (taxonomyVersion.present) {
      map['taxonomyVersion'] = Variable<int>(taxonomyVersion.value);
    }
    if (updatedAt.present) {
      map['updatedAt'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookClassificationsCompanion(')
          ..write('bookKey: $bookKey, ')
          ..write('categoryId: $categoryId, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('source: $source, ')
          ..write('confidence: $confidence, ')
          ..write('locked: $locked, ')
          ..write('taxonomyVersion: $taxonomyVersion, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BooksTable books = $BooksTable(this);
  late final $ChaptersTable chapters = $ChaptersTable(this);
  late final $ReaderChapterContentsTable readerChapterContents =
      $ReaderChapterContentsTable(this);
  late final $BookSourcesTable bookSources = $BookSourcesTable(this);
  late final $BookGroupsTable bookGroups = $BookGroupsTable(this);
  late final $SearchHistoryTableTable searchHistoryTable =
      $SearchHistoryTableTable(this);
  late final $ReplaceRulesTable replaceRules = $ReplaceRulesTable(this);
  late final $CookiesTable cookies = $CookiesTable(this);
  late final $ReadRecordsTable readRecords = $ReadRecordsTable(this);
  late final $ReadDaysTable readDays = $ReadDaysTable(this);
  late final $CacheTableTable cacheTable = $CacheTableTable(this);
  late final $SearchBooksTable searchBooks = $SearchBooksTable(this);
  late final $DownloadTasksTable downloadTasks = $DownloadTasksTable(this);
  late final $SearchKeywordsTable searchKeywords = $SearchKeywordsTable(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $HighlightsTable highlights = $HighlightsTable(this);
  late final $AiFindRecordsTable aiFindRecords = $AiFindRecordsTable(this);
  late final $ReadingStatusesTable readingStatuses = $ReadingStatusesTable(
    this,
  );
  late final $RecommendationFeedbackTable recommendationFeedback =
      $RecommendationFeedbackTable(this);
  late final $RecommendationRunsTable recommendationRuns =
      $RecommendationRunsTable(this);
  late final $RecommendationItemsTable recommendationItems =
      $RecommendationItemsTable(this);
  late final $ChapterQualityEntriesTable chapterQualityEntries =
      $ChapterQualityEntriesTable(this);
  late final $ChapterContentVersionsTable chapterContentVersions =
      $ChapterContentVersionsTable(this);
  late final $ChapterRawSnapshotsTable chapterRawSnapshots =
      $ChapterRawSnapshotsTable(this);
  late final $ChapterVerificationCachesTable chapterVerificationCaches =
      $ChapterVerificationCachesTable(this);
  late final $SourceQualityStatsTable sourceQualityStats =
      $SourceQualityStatsTable(this);
  late final $BookFingerprintsTable bookFingerprints = $BookFingerprintsTable(
    this,
  );
  late final $BookClassificationsTable bookClassifications =
      $BookClassificationsTable(this);
  late final BookDao bookDao = BookDao(this as AppDatabase);
  late final ChapterDao chapterDao = ChapterDao(this as AppDatabase);
  late final BookSourceDao bookSourceDao = BookSourceDao(this as AppDatabase);
  late final BookGroupDao bookGroupDao = BookGroupDao(this as AppDatabase);
  late final ReplaceRuleDao replaceRuleDao = ReplaceRuleDao(
    this as AppDatabase,
  );
  late final SearchHistoryDao searchHistoryDao = SearchHistoryDao(
    this as AppDatabase,
  );
  late final CookieDao cookieDao = CookieDao(this as AppDatabase);
  late final ReadRecordDao readRecordDao = ReadRecordDao(this as AppDatabase);
  late final CacheDao cacheDao = CacheDao(this as AppDatabase);
  late final SearchBookDao searchBookDao = SearchBookDao(this as AppDatabase);
  late final DownloadDao downloadDao = DownloadDao(this as AppDatabase);
  late final SearchKeywordDao searchKeywordDao = SearchKeywordDao(
    this as AppDatabase,
  );
  late final ReaderChapterContentDao readerChapterContentDao =
      ReaderChapterContentDao(this as AppDatabase);
  late final BookmarkDao bookmarkDao = BookmarkDao(this as AppDatabase);
  late final HighlightDao highlightDao = HighlightDao(this as AppDatabase);
  late final AiFindDao aiFindDao = AiFindDao(this as AppDatabase);
  late final RecommendationDao recommendationDao = RecommendationDao(
    this as AppDatabase,
  );
  late final ContentQualityDao contentQualityDao = ContentQualityDao(
    this as AppDatabase,
  );
  late final BookClassificationDao bookClassificationDao =
      BookClassificationDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    books,
    chapters,
    readerChapterContents,
    bookSources,
    bookGroups,
    searchHistoryTable,
    replaceRules,
    cookies,
    readRecords,
    readDays,
    cacheTable,
    searchBooks,
    downloadTasks,
    searchKeywords,
    bookmarks,
    highlights,
    aiFindRecords,
    readingStatuses,
    recommendationFeedback,
    recommendationRuns,
    recommendationItems,
    chapterQualityEntries,
    chapterContentVersions,
    chapterRawSnapshots,
    chapterVerificationCaches,
    sourceQualityStats,
    bookFingerprints,
    bookClassifications,
  ];
}

typedef $$BooksTableCreateCompanionBuilder = BooksCompanion Function({
  required String bookUrl,
  Value<String> tocUrl,
  Value<String> origin,
  Value<String> originName,
  required String name,
  Value<String> author,
  Value<String?> kind,
  Value<String?> customTag,
  Value<String?> coverUrl,
  Value<String?> coverLocalPath,
  Value<String?> customCoverUrl,
  Value<String?> customCoverLocalPath,
  Value<String?> intro,
  Value<String?> customIntro,
  Value<String?> charset,
  Value<int> type,
  Value<int> group,
  Value<String?> latestChapterTitle,
  Value<int> latestChapterTime,
  Value<int> lastCheckTime,
  Value<int> lastCheckCount,
  Value<int> totalChapterNum,
  Value<String?> durChapterTitle,
  Value<int> chapterIndex,
  Value<int> charOffset,
  Value<double> visualOffsetPx,
  Value<String?> readerAnchorJson,
  Value<int> durChapterTime,
  Value<int> progressTime,
  Value<String?> wordCount,
  Value<int?> wordCountInt,
  Value<String?> shelfStatus,
  Value<bool> shelfStatusLocked,
  Value<int?> metadataEnrichedAt,
  Value<bool> canUpdate,
  Value<int> order,
  Value<int> originOrder,
  Value<String?> variable,
  Value<ReadConfig?> readConfig,
  Value<int> syncTime,
  Value<bool> isInBookshelf,
  Value<String?> fileFingerprint,
  Value<int> rowid,
});
typedef $$BooksTableUpdateCompanionBuilder = BooksCompanion Function({
  Value<String> bookUrl,
  Value<String> tocUrl,
  Value<String> origin,
  Value<String> originName,
  Value<String> name,
  Value<String> author,
  Value<String?> kind,
  Value<String?> customTag,
  Value<String?> coverUrl,
  Value<String?> coverLocalPath,
  Value<String?> customCoverUrl,
  Value<String?> customCoverLocalPath,
  Value<String?> intro,
  Value<String?> customIntro,
  Value<String?> charset,
  Value<int> type,
  Value<int> group,
  Value<String?> latestChapterTitle,
  Value<int> latestChapterTime,
  Value<int> lastCheckTime,
  Value<int> lastCheckCount,
  Value<int> totalChapterNum,
  Value<String?> durChapterTitle,
  Value<int> chapterIndex,
  Value<int> charOffset,
  Value<double> visualOffsetPx,
  Value<String?> readerAnchorJson,
  Value<int> durChapterTime,
  Value<int> progressTime,
  Value<String?> wordCount,
  Value<int?> wordCountInt,
  Value<String?> shelfStatus,
  Value<bool> shelfStatusLocked,
  Value<int?> metadataEnrichedAt,
  Value<bool> canUpdate,
  Value<int> order,
  Value<int> originOrder,
  Value<String?> variable,
  Value<ReadConfig?> readConfig,
  Value<int> syncTime,
  Value<bool> isInBookshelf,
  Value<String?> fileFingerprint,
  Value<int> rowid,
});

class $$BooksTableFilterComposer extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<String, String, String> get tocUrl =>
      $composableBuilder(
        column: $table.tocUrl,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<String, String, String> get origin =>
      $composableBuilder(
        column: $table.origin,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<String, String, String> get originName =>
      $composableBuilder(
        column: $table.originName,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<String, String, String> get author =>
      $composableBuilder(
        column: $table.author,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customTag => $composableBuilder(
    column: $table.customTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverLocalPath => $composableBuilder(
    column: $table.coverLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customCoverUrl => $composableBuilder(
    column: $table.customCoverUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customCoverLocalPath => $composableBuilder(
    column: $table.customCoverLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intro => $composableBuilder(
    column: $table.intro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customIntro => $composableBuilder(
    column: $table.customIntro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get charset => $composableBuilder(
    column: $table.charset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get group => $composableBuilder(
    column: $table.group,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latestChapterTitle => $composableBuilder(
    column: $table.latestChapterTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get latestChapterTime => $composableBuilder(
    column: $table.latestChapterTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastCheckTime => $composableBuilder(
    column: $table.lastCheckTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastCheckCount => $composableBuilder(
    column: $table.lastCheckCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalChapterNum => $composableBuilder(
    column: $table.totalChapterNum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get durChapterTitle => $composableBuilder(
    column: $table.durChapterTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get charOffset => $composableBuilder(
    column: $table.charOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get visualOffsetPx => $composableBuilder(
    column: $table.visualOffsetPx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get readerAnchorJson => $composableBuilder(
    column: $table.readerAnchorJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durChapterTime => $composableBuilder(
    column: $table.durChapterTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get progressTime => $composableBuilder(
    column: $table.progressTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordCountInt => $composableBuilder(
    column: $table.wordCountInt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shelfStatus => $composableBuilder(
    column: $table.shelfStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get shelfStatusLocked => $composableBuilder(
    column: $table.shelfStatusLocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get metadataEnrichedAt => $composableBuilder(
    column: $table.metadataEnrichedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get canUpdate => $composableBuilder(
    column: $table.canUpdate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get order => $composableBuilder(
    column: $table.order,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get originOrder => $composableBuilder(
    column: $table.originOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variable => $composableBuilder(
    column: $table.variable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ReadConfig?, ReadConfig, String>
  get readConfig => $composableBuilder(
    column: $table.readConfig,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get syncTime => $composableBuilder(
    column: $table.syncTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isInBookshelf => $composableBuilder(
    column: $table.isInBookshelf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileFingerprint => $composableBuilder(
    column: $table.fileFingerprint,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BooksTableOrderingComposer
    extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tocUrl => $composableBuilder(
    column: $table.tocUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originName => $composableBuilder(
    column: $table.originName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customTag => $composableBuilder(
    column: $table.customTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverLocalPath => $composableBuilder(
    column: $table.coverLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customCoverUrl => $composableBuilder(
    column: $table.customCoverUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customCoverLocalPath => $composableBuilder(
    column: $table.customCoverLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intro => $composableBuilder(
    column: $table.intro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customIntro => $composableBuilder(
    column: $table.customIntro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get charset => $composableBuilder(
    column: $table.charset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get group => $composableBuilder(
    column: $table.group,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latestChapterTitle => $composableBuilder(
    column: $table.latestChapterTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get latestChapterTime => $composableBuilder(
    column: $table.latestChapterTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastCheckTime => $composableBuilder(
    column: $table.lastCheckTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastCheckCount => $composableBuilder(
    column: $table.lastCheckCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalChapterNum => $composableBuilder(
    column: $table.totalChapterNum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get durChapterTitle => $composableBuilder(
    column: $table.durChapterTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get charOffset => $composableBuilder(
    column: $table.charOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get visualOffsetPx => $composableBuilder(
    column: $table.visualOffsetPx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get readerAnchorJson => $composableBuilder(
    column: $table.readerAnchorJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durChapterTime => $composableBuilder(
    column: $table.durChapterTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get progressTime => $composableBuilder(
    column: $table.progressTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordCountInt => $composableBuilder(
    column: $table.wordCountInt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shelfStatus => $composableBuilder(
    column: $table.shelfStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get shelfStatusLocked => $composableBuilder(
    column: $table.shelfStatusLocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get metadataEnrichedAt => $composableBuilder(
    column: $table.metadataEnrichedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get canUpdate => $composableBuilder(
    column: $table.canUpdate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get order => $composableBuilder(
    column: $table.order,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get originOrder => $composableBuilder(
    column: $table.originOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variable => $composableBuilder(
    column: $table.variable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get readConfig => $composableBuilder(
    column: $table.readConfig,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncTime => $composableBuilder(
    column: $table.syncTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isInBookshelf => $composableBuilder(
    column: $table.isInBookshelf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileFingerprint => $composableBuilder(
    column: $table.fileFingerprint,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookUrl =>
      $composableBuilder(column: $table.bookUrl, builder: (column) => column);

  GeneratedColumnWithTypeConverter<String, String> get tocUrl =>
      $composableBuilder(column: $table.tocUrl, builder: (column) => column);

  GeneratedColumnWithTypeConverter<String, String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumnWithTypeConverter<String, String> get originName =>
      $composableBuilder(
        column: $table.originName,
        builder: (column) => column,
      );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<String, String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get customTag =>
      $composableBuilder(column: $table.customTag, builder: (column) => column);

  GeneratedColumn<String> get coverUrl =>
      $composableBuilder(column: $table.coverUrl, builder: (column) => column);

  GeneratedColumn<String> get coverLocalPath => $composableBuilder(
    column: $table.coverLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customCoverUrl => $composableBuilder(
    column: $table.customCoverUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customCoverLocalPath => $composableBuilder(
    column: $table.customCoverLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get intro =>
      $composableBuilder(column: $table.intro, builder: (column) => column);

  GeneratedColumn<String> get customIntro => $composableBuilder(
    column: $table.customIntro,
    builder: (column) => column,
  );

  GeneratedColumn<String> get charset =>
      $composableBuilder(column: $table.charset, builder: (column) => column);

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get group =>
      $composableBuilder(column: $table.group, builder: (column) => column);

  GeneratedColumn<String> get latestChapterTitle => $composableBuilder(
    column: $table.latestChapterTitle,
    builder: (column) => column,
  );

  GeneratedColumn<int> get latestChapterTime => $composableBuilder(
    column: $table.latestChapterTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastCheckTime => $composableBuilder(
    column: $table.lastCheckTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastCheckCount => $composableBuilder(
    column: $table.lastCheckCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalChapterNum => $composableBuilder(
    column: $table.totalChapterNum,
    builder: (column) => column,
  );

  GeneratedColumn<String> get durChapterTitle => $composableBuilder(
    column: $table.durChapterTitle,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get charOffset => $composableBuilder(
    column: $table.charOffset,
    builder: (column) => column,
  );

  GeneratedColumn<double> get visualOffsetPx => $composableBuilder(
    column: $table.visualOffsetPx,
    builder: (column) => column,
  );

  GeneratedColumn<String> get readerAnchorJson => $composableBuilder(
    column: $table.readerAnchorJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durChapterTime => $composableBuilder(
    column: $table.durChapterTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get progressTime => $composableBuilder(
    column: $table.progressTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<int> get wordCountInt => $composableBuilder(
    column: $table.wordCountInt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shelfStatus => $composableBuilder(
    column: $table.shelfStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get shelfStatusLocked => $composableBuilder(
    column: $table.shelfStatusLocked,
    builder: (column) => column,
  );

  GeneratedColumn<int> get metadataEnrichedAt => $composableBuilder(
    column: $table.metadataEnrichedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get canUpdate =>
      $composableBuilder(column: $table.canUpdate, builder: (column) => column);

  GeneratedColumn<int> get order =>
      $composableBuilder(column: $table.order, builder: (column) => column);

  GeneratedColumn<int> get originOrder => $composableBuilder(
    column: $table.originOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get variable =>
      $composableBuilder(column: $table.variable, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ReadConfig?, String> get readConfig =>
      $composableBuilder(
        column: $table.readConfig,
        builder: (column) => column,
      );

  GeneratedColumn<int> get syncTime =>
      $composableBuilder(column: $table.syncTime, builder: (column) => column);

  GeneratedColumn<bool> get isInBookshelf => $composableBuilder(
    column: $table.isInBookshelf,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fileFingerprint => $composableBuilder(
    column: $table.fileFingerprint,
    builder: (column) => column,
  );
}

class $$BooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BooksTable,
          Book,
          $$BooksTableFilterComposer,
          $$BooksTableOrderingComposer,
          $$BooksTableAnnotationComposer,
          $$BooksTableCreateCompanionBuilder,
          $$BooksTableUpdateCompanionBuilder,
          (Book, BaseReferences<_$AppDatabase, $BooksTable, Book>),
          Book,
          PrefetchHooks Function()
        > {
  $$BooksTableTableManager(_$AppDatabase db, $BooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookUrl = const Value.absent(),
                Value<String> tocUrl = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String> originName = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<String?> customTag = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<String?> coverLocalPath = const Value.absent(),
                Value<String?> customCoverUrl = const Value.absent(),
                Value<String?> customCoverLocalPath = const Value.absent(),
                Value<String?> intro = const Value.absent(),
                Value<String?> customIntro = const Value.absent(),
                Value<String?> charset = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> group = const Value.absent(),
                Value<String?> latestChapterTitle = const Value.absent(),
                Value<int> latestChapterTime = const Value.absent(),
                Value<int> lastCheckTime = const Value.absent(),
                Value<int> lastCheckCount = const Value.absent(),
                Value<int> totalChapterNum = const Value.absent(),
                Value<String?> durChapterTitle = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<int> charOffset = const Value.absent(),
                Value<double> visualOffsetPx = const Value.absent(),
                Value<String?> readerAnchorJson = const Value.absent(),
                Value<int> durChapterTime = const Value.absent(),
                Value<int> progressTime = const Value.absent(),
                Value<String?> wordCount = const Value.absent(),
                Value<int?> wordCountInt = const Value.absent(),
                Value<String?> shelfStatus = const Value.absent(),
                Value<bool> shelfStatusLocked = const Value.absent(),
                Value<int?> metadataEnrichedAt = const Value.absent(),
                Value<bool> canUpdate = const Value.absent(),
                Value<int> order = const Value.absent(),
                Value<int> originOrder = const Value.absent(),
                Value<String?> variable = const Value.absent(),
                Value<ReadConfig?> readConfig = const Value.absent(),
                Value<int> syncTime = const Value.absent(),
                Value<bool> isInBookshelf = const Value.absent(),
                Value<String?> fileFingerprint = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BooksCompanion(
                bookUrl: bookUrl,
                tocUrl: tocUrl,
                origin: origin,
                originName: originName,
                name: name,
                author: author,
                kind: kind,
                customTag: customTag,
                coverUrl: coverUrl,
                coverLocalPath: coverLocalPath,
                customCoverUrl: customCoverUrl,
                customCoverLocalPath: customCoverLocalPath,
                intro: intro,
                customIntro: customIntro,
                charset: charset,
                type: type,
                group: group,
                latestChapterTitle: latestChapterTitle,
                latestChapterTime: latestChapterTime,
                lastCheckTime: lastCheckTime,
                lastCheckCount: lastCheckCount,
                totalChapterNum: totalChapterNum,
                durChapterTitle: durChapterTitle,
                chapterIndex: chapterIndex,
                charOffset: charOffset,
                visualOffsetPx: visualOffsetPx,
                readerAnchorJson: readerAnchorJson,
                durChapterTime: durChapterTime,
                progressTime: progressTime,
                wordCount: wordCount,
                wordCountInt: wordCountInt,
                shelfStatus: shelfStatus,
                shelfStatusLocked: shelfStatusLocked,
                metadataEnrichedAt: metadataEnrichedAt,
                canUpdate: canUpdate,
                order: order,
                originOrder: originOrder,
                variable: variable,
                readConfig: readConfig,
                syncTime: syncTime,
                isInBookshelf: isInBookshelf,
                fileFingerprint: fileFingerprint,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookUrl,
                Value<String> tocUrl = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String> originName = const Value.absent(),
                required String name,
                Value<String> author = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<String?> customTag = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<String?> coverLocalPath = const Value.absent(),
                Value<String?> customCoverUrl = const Value.absent(),
                Value<String?> customCoverLocalPath = const Value.absent(),
                Value<String?> intro = const Value.absent(),
                Value<String?> customIntro = const Value.absent(),
                Value<String?> charset = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> group = const Value.absent(),
                Value<String?> latestChapterTitle = const Value.absent(),
                Value<int> latestChapterTime = const Value.absent(),
                Value<int> lastCheckTime = const Value.absent(),
                Value<int> lastCheckCount = const Value.absent(),
                Value<int> totalChapterNum = const Value.absent(),
                Value<String?> durChapterTitle = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<int> charOffset = const Value.absent(),
                Value<double> visualOffsetPx = const Value.absent(),
                Value<String?> readerAnchorJson = const Value.absent(),
                Value<int> durChapterTime = const Value.absent(),
                Value<int> progressTime = const Value.absent(),
                Value<String?> wordCount = const Value.absent(),
                Value<int?> wordCountInt = const Value.absent(),
                Value<String?> shelfStatus = const Value.absent(),
                Value<bool> shelfStatusLocked = const Value.absent(),
                Value<int?> metadataEnrichedAt = const Value.absent(),
                Value<bool> canUpdate = const Value.absent(),
                Value<int> order = const Value.absent(),
                Value<int> originOrder = const Value.absent(),
                Value<String?> variable = const Value.absent(),
                Value<ReadConfig?> readConfig = const Value.absent(),
                Value<int> syncTime = const Value.absent(),
                Value<bool> isInBookshelf = const Value.absent(),
                Value<String?> fileFingerprint = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BooksCompanion.insert(
                bookUrl: bookUrl,
                tocUrl: tocUrl,
                origin: origin,
                originName: originName,
                name: name,
                author: author,
                kind: kind,
                customTag: customTag,
                coverUrl: coverUrl,
                coverLocalPath: coverLocalPath,
                customCoverUrl: customCoverUrl,
                customCoverLocalPath: customCoverLocalPath,
                intro: intro,
                customIntro: customIntro,
                charset: charset,
                type: type,
                group: group,
                latestChapterTitle: latestChapterTitle,
                latestChapterTime: latestChapterTime,
                lastCheckTime: lastCheckTime,
                lastCheckCount: lastCheckCount,
                totalChapterNum: totalChapterNum,
                durChapterTitle: durChapterTitle,
                chapterIndex: chapterIndex,
                charOffset: charOffset,
                visualOffsetPx: visualOffsetPx,
                readerAnchorJson: readerAnchorJson,
                durChapterTime: durChapterTime,
                progressTime: progressTime,
                wordCount: wordCount,
                wordCountInt: wordCountInt,
                shelfStatus: shelfStatus,
                shelfStatusLocked: shelfStatusLocked,
                metadataEnrichedAt: metadataEnrichedAt,
                canUpdate: canUpdate,
                order: order,
                originOrder: originOrder,
                variable: variable,
                readConfig: readConfig,
                syncTime: syncTime,
                isInBookshelf: isInBookshelf,
                fileFingerprint: fileFingerprint,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BooksTable, Book>(table),
                  BaseReferences<_$AppDatabase, $BooksTable, Book>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BooksTable,
      Book,
      $$BooksTableFilterComposer,
      $$BooksTableOrderingComposer,
      $$BooksTableAnnotationComposer,
      $$BooksTableCreateCompanionBuilder,
      $$BooksTableUpdateCompanionBuilder,
      (Book, BaseReferences<_$AppDatabase, $BooksTable, Book>),
      Book,
      PrefetchHooks Function()
    >;
typedef $$ChaptersTableCreateCompanionBuilder = ChaptersCompanion Function({
  required String url,
  required String title,
  Value<bool> isVolume,
  Value<String> baseUrl,
  required String bookUrl,
  required int index,
  Value<bool> isVip,
  Value<bool> isPay,
  Value<String?> resourceUrl,
  Value<String?> tag,
  Value<String?> wordCount,
  Value<int?> start,
  Value<int?> end,
  Value<String?> startFragmentId,
  Value<String?> endFragmentId,
  Value<String?> variable,
  Value<int> rowid,
});
typedef $$ChaptersTableUpdateCompanionBuilder = ChaptersCompanion Function({
  Value<String> url,
  Value<String> title,
  Value<bool> isVolume,
  Value<String> baseUrl,
  Value<String> bookUrl,
  Value<int> index,
  Value<bool> isVip,
  Value<bool> isPay,
  Value<String?> resourceUrl,
  Value<String?> tag,
  Value<String?> wordCount,
  Value<int?> start,
  Value<int?> end,
  Value<String?> startFragmentId,
  Value<String?> endFragmentId,
  Value<String?> variable,
  Value<int> rowid,
});

class $$ChaptersTableFilterComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVolume => $composableBuilder(
    column: $table.isVolume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<String, String, String> get baseUrl =>
      $composableBuilder(
        column: $table.baseUrl,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get index => $composableBuilder(
    column: $table.index,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVip => $composableBuilder(
    column: $table.isVip,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPay => $composableBuilder(
    column: $table.isPay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resourceUrl => $composableBuilder(
    column: $table.resourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get end => $composableBuilder(
    column: $table.end,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startFragmentId => $composableBuilder(
    column: $table.startFragmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endFragmentId => $composableBuilder(
    column: $table.endFragmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variable => $composableBuilder(
    column: $table.variable,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChaptersTableOrderingComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVolume => $composableBuilder(
    column: $table.isVolume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get index => $composableBuilder(
    column: $table.index,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVip => $composableBuilder(
    column: $table.isVip,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPay => $composableBuilder(
    column: $table.isPay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resourceUrl => $composableBuilder(
    column: $table.resourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get end => $composableBuilder(
    column: $table.end,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startFragmentId => $composableBuilder(
    column: $table.startFragmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endFragmentId => $composableBuilder(
    column: $table.endFragmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variable => $composableBuilder(
    column: $table.variable,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChaptersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<bool> get isVolume =>
      $composableBuilder(column: $table.isVolume, builder: (column) => column);

  GeneratedColumnWithTypeConverter<String, String> get baseUrl =>
      $composableBuilder(column: $table.baseUrl, builder: (column) => column);

  GeneratedColumn<String> get bookUrl =>
      $composableBuilder(column: $table.bookUrl, builder: (column) => column);

  GeneratedColumn<int> get index =>
      $composableBuilder(column: $table.index, builder: (column) => column);

  GeneratedColumn<bool> get isVip =>
      $composableBuilder(column: $table.isVip, builder: (column) => column);

  GeneratedColumn<bool> get isPay =>
      $composableBuilder(column: $table.isPay, builder: (column) => column);

  GeneratedColumn<String> get resourceUrl => $composableBuilder(
    column: $table.resourceUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<String> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<int> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<int> get end =>
      $composableBuilder(column: $table.end, builder: (column) => column);

  GeneratedColumn<String> get startFragmentId => $composableBuilder(
    column: $table.startFragmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endFragmentId => $composableBuilder(
    column: $table.endFragmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get variable =>
      $composableBuilder(column: $table.variable, builder: (column) => column);
}

class $$ChaptersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChaptersTable,
          BookChapter,
          $$ChaptersTableFilterComposer,
          $$ChaptersTableOrderingComposer,
          $$ChaptersTableAnnotationComposer,
          $$ChaptersTableCreateCompanionBuilder,
          $$ChaptersTableUpdateCompanionBuilder,
          (
            BookChapter,
            BaseReferences<_$AppDatabase, $ChaptersTable, BookChapter>,
          ),
          BookChapter,
          PrefetchHooks Function()
        > {
  $$ChaptersTableTableManager(_$AppDatabase db, $ChaptersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChaptersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> url = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<bool> isVolume = const Value.absent(),
                Value<String> baseUrl = const Value.absent(),
                Value<String> bookUrl = const Value.absent(),
                Value<int> index = const Value.absent(),
                Value<bool> isVip = const Value.absent(),
                Value<bool> isPay = const Value.absent(),
                Value<String?> resourceUrl = const Value.absent(),
                Value<String?> tag = const Value.absent(),
                Value<String?> wordCount = const Value.absent(),
                Value<int?> start = const Value.absent(),
                Value<int?> end = const Value.absent(),
                Value<String?> startFragmentId = const Value.absent(),
                Value<String?> endFragmentId = const Value.absent(),
                Value<String?> variable = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChaptersCompanion(
                url: url,
                title: title,
                isVolume: isVolume,
                baseUrl: baseUrl,
                bookUrl: bookUrl,
                index: index,
                isVip: isVip,
                isPay: isPay,
                resourceUrl: resourceUrl,
                tag: tag,
                wordCount: wordCount,
                start: start,
                end: end,
                startFragmentId: startFragmentId,
                endFragmentId: endFragmentId,
                variable: variable,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String url,
                required String title,
                Value<bool> isVolume = const Value.absent(),
                Value<String> baseUrl = const Value.absent(),
                required String bookUrl,
                required int index,
                Value<bool> isVip = const Value.absent(),
                Value<bool> isPay = const Value.absent(),
                Value<String?> resourceUrl = const Value.absent(),
                Value<String?> tag = const Value.absent(),
                Value<String?> wordCount = const Value.absent(),
                Value<int?> start = const Value.absent(),
                Value<int?> end = const Value.absent(),
                Value<String?> startFragmentId = const Value.absent(),
                Value<String?> endFragmentId = const Value.absent(),
                Value<String?> variable = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChaptersCompanion.insert(
                url: url,
                title: title,
                isVolume: isVolume,
                baseUrl: baseUrl,
                bookUrl: bookUrl,
                index: index,
                isVip: isVip,
                isPay: isPay,
                resourceUrl: resourceUrl,
                tag: tag,
                wordCount: wordCount,
                start: start,
                end: end,
                startFragmentId: startFragmentId,
                endFragmentId: endFragmentId,
                variable: variable,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChaptersTable, BookChapter>(table),
                  BaseReferences<_$AppDatabase, $ChaptersTable, BookChapter>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChaptersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChaptersTable,
      BookChapter,
      $$ChaptersTableFilterComposer,
      $$ChaptersTableOrderingComposer,
      $$ChaptersTableAnnotationComposer,
      $$ChaptersTableCreateCompanionBuilder,
      $$ChaptersTableUpdateCompanionBuilder,
      (BookChapter, BaseReferences<_$AppDatabase, $ChaptersTable, BookChapter>),
      BookChapter,
      PrefetchHooks Function()
    >;
typedef $$ReaderChapterContentsTableCreateCompanionBuilder =
    ReaderChapterContentsCompanion Function({
      required String contentKey,
      required String origin,
      required String bookUrl,
      required String chapterUrl,
      required int chapterIndex,
      Value<String?> content,
      Value<int> status,
      Value<String?> failureMessage,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$ReaderChapterContentsTableUpdateCompanionBuilder =
    ReaderChapterContentsCompanion Function({
      Value<String> contentKey,
      Value<String> origin,
      Value<String> bookUrl,
      Value<String> chapterUrl,
      Value<int> chapterIndex,
      Value<String?> content,
      Value<int> status,
      Value<String?> failureMessage,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$ReaderChapterContentsTableFilterComposer
    extends Composer<_$AppDatabase, $ReaderChapterContentsTable> {
  $$ReaderChapterContentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get contentKey => $composableBuilder(
    column: $table.contentKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get failureMessage => $composableBuilder(
    column: $table.failureMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReaderChapterContentsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReaderChapterContentsTable> {
  $$ReaderChapterContentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get contentKey => $composableBuilder(
    column: $table.contentKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failureMessage => $composableBuilder(
    column: $table.failureMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReaderChapterContentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReaderChapterContentsTable> {
  $$ReaderChapterContentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get contentKey => $composableBuilder(
    column: $table.contentKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get bookUrl =>
      $composableBuilder(column: $table.bookUrl, builder: (column) => column);

  GeneratedColumn<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get failureMessage => $composableBuilder(
    column: $table.failureMessage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ReaderChapterContentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReaderChapterContentsTable,
          ReaderChapterContent,
          $$ReaderChapterContentsTableFilterComposer,
          $$ReaderChapterContentsTableOrderingComposer,
          $$ReaderChapterContentsTableAnnotationComposer,
          $$ReaderChapterContentsTableCreateCompanionBuilder,
          $$ReaderChapterContentsTableUpdateCompanionBuilder,
          (
            ReaderChapterContent,
            BaseReferences<
              _$AppDatabase,
              $ReaderChapterContentsTable,
              ReaderChapterContent
            >,
          ),
          ReaderChapterContent,
          PrefetchHooks Function()
        > {
  $$ReaderChapterContentsTableTableManager(
    _$AppDatabase db,
    $ReaderChapterContentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReaderChapterContentsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ReaderChapterContentsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReaderChapterContentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> contentKey = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String> bookUrl = const Value.absent(),
                Value<String> chapterUrl = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<String?> content = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<String?> failureMessage = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReaderChapterContentsCompanion(
                contentKey: contentKey,
                origin: origin,
                bookUrl: bookUrl,
                chapterUrl: chapterUrl,
                chapterIndex: chapterIndex,
                content: content,
                status: status,
                failureMessage: failureMessage,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String contentKey,
                required String origin,
                required String bookUrl,
                required String chapterUrl,
                required int chapterIndex,
                Value<String?> content = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<String?> failureMessage = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReaderChapterContentsCompanion.insert(
                contentKey: contentKey,
                origin: origin,
                bookUrl: bookUrl,
                chapterUrl: chapterUrl,
                chapterIndex: chapterIndex,
                content: content,
                status: status,
                failureMessage: failureMessage,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ReaderChapterContentsTable,
                    ReaderChapterContent
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReaderChapterContentsTable,
                    ReaderChapterContent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReaderChapterContentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReaderChapterContentsTable,
      ReaderChapterContent,
      $$ReaderChapterContentsTableFilterComposer,
      $$ReaderChapterContentsTableOrderingComposer,
      $$ReaderChapterContentsTableAnnotationComposer,
      $$ReaderChapterContentsTableCreateCompanionBuilder,
      $$ReaderChapterContentsTableUpdateCompanionBuilder,
      (
        ReaderChapterContent,
        BaseReferences<
          _$AppDatabase,
          $ReaderChapterContentsTable,
          ReaderChapterContent
        >,
      ),
      ReaderChapterContent,
      PrefetchHooks Function()
    >;
typedef $$BookSourcesTableCreateCompanionBuilder =
    BookSourcesCompanion Function({
      required String bookSourceUrl,
      required String bookSourceName,
      Value<int> bookSourceType,
      Value<String?> bookSourceGroup,
      Value<String?> bookSourceComment,
      Value<String?> loginUrl,
      Value<String?> loginUi,
      Value<String?> loginCheckJs,
      Value<String?> coverDecodeJs,
      Value<String?> bookUrlPattern,
      Value<String?> header,
      Value<String?> variableComment,
      Value<int> customOrder,
      Value<int> weight,
      Value<bool> enabled,
      Value<bool> enabledExplore,
      Value<bool> enabledCookieJar,
      Value<int> lastUpdateTime,
      Value<int> respondTime,
      Value<int> lastCheckTime,
      Value<String?> jsLib,
      Value<String?> concurrentRate,
      Value<String?> exploreUrl,
      Value<String?> exploreScreen,
      Value<String?> searchUrl,
      Value<SearchRule?> ruleSearch,
      Value<ExploreRule?> ruleExplore,
      Value<BookInfoRule?> ruleBookInfo,
      Value<TocRule?> ruleToc,
      Value<ContentRule?> ruleContent,
      Value<ReviewRule?> ruleReview,
      Value<int> rowid,
    });
typedef $$BookSourcesTableUpdateCompanionBuilder =
    BookSourcesCompanion Function({
      Value<String> bookSourceUrl,
      Value<String> bookSourceName,
      Value<int> bookSourceType,
      Value<String?> bookSourceGroup,
      Value<String?> bookSourceComment,
      Value<String?> loginUrl,
      Value<String?> loginUi,
      Value<String?> loginCheckJs,
      Value<String?> coverDecodeJs,
      Value<String?> bookUrlPattern,
      Value<String?> header,
      Value<String?> variableComment,
      Value<int> customOrder,
      Value<int> weight,
      Value<bool> enabled,
      Value<bool> enabledExplore,
      Value<bool> enabledCookieJar,
      Value<int> lastUpdateTime,
      Value<int> respondTime,
      Value<int> lastCheckTime,
      Value<String?> jsLib,
      Value<String?> concurrentRate,
      Value<String?> exploreUrl,
      Value<String?> exploreScreen,
      Value<String?> searchUrl,
      Value<SearchRule?> ruleSearch,
      Value<ExploreRule?> ruleExplore,
      Value<BookInfoRule?> ruleBookInfo,
      Value<TocRule?> ruleToc,
      Value<ContentRule?> ruleContent,
      Value<ReviewRule?> ruleReview,
      Value<int> rowid,
    });

class $$BookSourcesTableFilterComposer
    extends Composer<_$AppDatabase, $BookSourcesTable> {
  $$BookSourcesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookSourceUrl => $composableBuilder(
    column: $table.bookSourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookSourceName => $composableBuilder(
    column: $table.bookSourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bookSourceType => $composableBuilder(
    column: $table.bookSourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookSourceGroup => $composableBuilder(
    column: $table.bookSourceGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookSourceComment => $composableBuilder(
    column: $table.bookSourceComment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loginUrl => $composableBuilder(
    column: $table.loginUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loginUi => $composableBuilder(
    column: $table.loginUi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loginCheckJs => $composableBuilder(
    column: $table.loginCheckJs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverDecodeJs => $composableBuilder(
    column: $table.coverDecodeJs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookUrlPattern => $composableBuilder(
    column: $table.bookUrlPattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get header => $composableBuilder(
    column: $table.header,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variableComment => $composableBuilder(
    column: $table.variableComment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get customOrder => $composableBuilder(
    column: $table.customOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabledExplore => $composableBuilder(
    column: $table.enabledExplore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabledCookieJar => $composableBuilder(
    column: $table.enabledCookieJar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastUpdateTime => $composableBuilder(
    column: $table.lastUpdateTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get respondTime => $composableBuilder(
    column: $table.respondTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastCheckTime => $composableBuilder(
    column: $table.lastCheckTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jsLib => $composableBuilder(
    column: $table.jsLib,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get concurrentRate => $composableBuilder(
    column: $table.concurrentRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exploreUrl => $composableBuilder(
    column: $table.exploreUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exploreScreen => $composableBuilder(
    column: $table.exploreScreen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchUrl => $composableBuilder(
    column: $table.searchUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SearchRule?, SearchRule, String>
  get ruleSearch => $composableBuilder(
    column: $table.ruleSearch,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ExploreRule?, ExploreRule, String>
  get ruleExplore => $composableBuilder(
    column: $table.ruleExplore,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<BookInfoRule?, BookInfoRule, String>
  get ruleBookInfo => $composableBuilder(
    column: $table.ruleBookInfo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<TocRule?, TocRule, String> get ruleToc =>
      $composableBuilder(
        column: $table.ruleToc,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<ContentRule?, ContentRule, String>
  get ruleContent => $composableBuilder(
    column: $table.ruleContent,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ReviewRule?, ReviewRule, String>
  get ruleReview => $composableBuilder(
    column: $table.ruleReview,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$BookSourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $BookSourcesTable> {
  $$BookSourcesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookSourceUrl => $composableBuilder(
    column: $table.bookSourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookSourceName => $composableBuilder(
    column: $table.bookSourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookSourceType => $composableBuilder(
    column: $table.bookSourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookSourceGroup => $composableBuilder(
    column: $table.bookSourceGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookSourceComment => $composableBuilder(
    column: $table.bookSourceComment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loginUrl => $composableBuilder(
    column: $table.loginUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loginUi => $composableBuilder(
    column: $table.loginUi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loginCheckJs => $composableBuilder(
    column: $table.loginCheckJs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverDecodeJs => $composableBuilder(
    column: $table.coverDecodeJs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookUrlPattern => $composableBuilder(
    column: $table.bookUrlPattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get header => $composableBuilder(
    column: $table.header,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variableComment => $composableBuilder(
    column: $table.variableComment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get customOrder => $composableBuilder(
    column: $table.customOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabledExplore => $composableBuilder(
    column: $table.enabledExplore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabledCookieJar => $composableBuilder(
    column: $table.enabledCookieJar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUpdateTime => $composableBuilder(
    column: $table.lastUpdateTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get respondTime => $composableBuilder(
    column: $table.respondTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastCheckTime => $composableBuilder(
    column: $table.lastCheckTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jsLib => $composableBuilder(
    column: $table.jsLib,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get concurrentRate => $composableBuilder(
    column: $table.concurrentRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exploreUrl => $composableBuilder(
    column: $table.exploreUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exploreScreen => $composableBuilder(
    column: $table.exploreScreen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchUrl => $composableBuilder(
    column: $table.searchUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleSearch => $composableBuilder(
    column: $table.ruleSearch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleExplore => $composableBuilder(
    column: $table.ruleExplore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleBookInfo => $composableBuilder(
    column: $table.ruleBookInfo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleToc => $composableBuilder(
    column: $table.ruleToc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleContent => $composableBuilder(
    column: $table.ruleContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleReview => $composableBuilder(
    column: $table.ruleReview,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookSourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookSourcesTable> {
  $$BookSourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookSourceUrl => $composableBuilder(
    column: $table.bookSourceUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bookSourceName => $composableBuilder(
    column: $table.bookSourceName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bookSourceType => $composableBuilder(
    column: $table.bookSourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bookSourceGroup => $composableBuilder(
    column: $table.bookSourceGroup,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bookSourceComment => $composableBuilder(
    column: $table.bookSourceComment,
    builder: (column) => column,
  );

  GeneratedColumn<String> get loginUrl =>
      $composableBuilder(column: $table.loginUrl, builder: (column) => column);

  GeneratedColumn<String> get loginUi =>
      $composableBuilder(column: $table.loginUi, builder: (column) => column);

  GeneratedColumn<String> get loginCheckJs => $composableBuilder(
    column: $table.loginCheckJs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverDecodeJs => $composableBuilder(
    column: $table.coverDecodeJs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bookUrlPattern => $composableBuilder(
    column: $table.bookUrlPattern,
    builder: (column) => column,
  );

  GeneratedColumn<String> get header =>
      $composableBuilder(column: $table.header, builder: (column) => column);

  GeneratedColumn<String> get variableComment => $composableBuilder(
    column: $table.variableComment,
    builder: (column) => column,
  );

  GeneratedColumn<int> get customOrder => $composableBuilder(
    column: $table.customOrder,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<bool> get enabledExplore => $composableBuilder(
    column: $table.enabledExplore,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabledCookieJar => $composableBuilder(
    column: $table.enabledCookieJar,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastUpdateTime => $composableBuilder(
    column: $table.lastUpdateTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get respondTime => $composableBuilder(
    column: $table.respondTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastCheckTime => $composableBuilder(
    column: $table.lastCheckTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jsLib =>
      $composableBuilder(column: $table.jsLib, builder: (column) => column);

  GeneratedColumn<String> get concurrentRate => $composableBuilder(
    column: $table.concurrentRate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exploreUrl => $composableBuilder(
    column: $table.exploreUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exploreScreen => $composableBuilder(
    column: $table.exploreScreen,
    builder: (column) => column,
  );

  GeneratedColumn<String> get searchUrl =>
      $composableBuilder(column: $table.searchUrl, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SearchRule?, String> get ruleSearch =>
      $composableBuilder(
        column: $table.ruleSearch,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<ExploreRule?, String> get ruleExplore =>
      $composableBuilder(
        column: $table.ruleExplore,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<BookInfoRule?, String> get ruleBookInfo =>
      $composableBuilder(
        column: $table.ruleBookInfo,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<TocRule?, String> get ruleToc =>
      $composableBuilder(column: $table.ruleToc, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ContentRule?, String> get ruleContent =>
      $composableBuilder(
        column: $table.ruleContent,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<ReviewRule?, String> get ruleReview =>
      $composableBuilder(
        column: $table.ruleReview,
        builder: (column) => column,
      );
}

class $$BookSourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookSourcesTable,
          BookSource,
          $$BookSourcesTableFilterComposer,
          $$BookSourcesTableOrderingComposer,
          $$BookSourcesTableAnnotationComposer,
          $$BookSourcesTableCreateCompanionBuilder,
          $$BookSourcesTableUpdateCompanionBuilder,
          (
            BookSource,
            BaseReferences<_$AppDatabase, $BookSourcesTable, BookSource>,
          ),
          BookSource,
          PrefetchHooks Function()
        > {
  $$BookSourcesTableTableManager(_$AppDatabase db, $BookSourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookSourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookSourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookSourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookSourceUrl = const Value.absent(),
                Value<String> bookSourceName = const Value.absent(),
                Value<int> bookSourceType = const Value.absent(),
                Value<String?> bookSourceGroup = const Value.absent(),
                Value<String?> bookSourceComment = const Value.absent(),
                Value<String?> loginUrl = const Value.absent(),
                Value<String?> loginUi = const Value.absent(),
                Value<String?> loginCheckJs = const Value.absent(),
                Value<String?> coverDecodeJs = const Value.absent(),
                Value<String?> bookUrlPattern = const Value.absent(),
                Value<String?> header = const Value.absent(),
                Value<String?> variableComment = const Value.absent(),
                Value<int> customOrder = const Value.absent(),
                Value<int> weight = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> enabledExplore = const Value.absent(),
                Value<bool> enabledCookieJar = const Value.absent(),
                Value<int> lastUpdateTime = const Value.absent(),
                Value<int> respondTime = const Value.absent(),
                Value<int> lastCheckTime = const Value.absent(),
                Value<String?> jsLib = const Value.absent(),
                Value<String?> concurrentRate = const Value.absent(),
                Value<String?> exploreUrl = const Value.absent(),
                Value<String?> exploreScreen = const Value.absent(),
                Value<String?> searchUrl = const Value.absent(),
                Value<SearchRule?> ruleSearch = const Value.absent(),
                Value<ExploreRule?> ruleExplore = const Value.absent(),
                Value<BookInfoRule?> ruleBookInfo = const Value.absent(),
                Value<TocRule?> ruleToc = const Value.absent(),
                Value<ContentRule?> ruleContent = const Value.absent(),
                Value<ReviewRule?> ruleReview = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookSourcesCompanion(
                bookSourceUrl: bookSourceUrl,
                bookSourceName: bookSourceName,
                bookSourceType: bookSourceType,
                bookSourceGroup: bookSourceGroup,
                bookSourceComment: bookSourceComment,
                loginUrl: loginUrl,
                loginUi: loginUi,
                loginCheckJs: loginCheckJs,
                coverDecodeJs: coverDecodeJs,
                bookUrlPattern: bookUrlPattern,
                header: header,
                variableComment: variableComment,
                customOrder: customOrder,
                weight: weight,
                enabled: enabled,
                enabledExplore: enabledExplore,
                enabledCookieJar: enabledCookieJar,
                lastUpdateTime: lastUpdateTime,
                respondTime: respondTime,
                lastCheckTime: lastCheckTime,
                jsLib: jsLib,
                concurrentRate: concurrentRate,
                exploreUrl: exploreUrl,
                exploreScreen: exploreScreen,
                searchUrl: searchUrl,
                ruleSearch: ruleSearch,
                ruleExplore: ruleExplore,
                ruleBookInfo: ruleBookInfo,
                ruleToc: ruleToc,
                ruleContent: ruleContent,
                ruleReview: ruleReview,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookSourceUrl,
                required String bookSourceName,
                Value<int> bookSourceType = const Value.absent(),
                Value<String?> bookSourceGroup = const Value.absent(),
                Value<String?> bookSourceComment = const Value.absent(),
                Value<String?> loginUrl = const Value.absent(),
                Value<String?> loginUi = const Value.absent(),
                Value<String?> loginCheckJs = const Value.absent(),
                Value<String?> coverDecodeJs = const Value.absent(),
                Value<String?> bookUrlPattern = const Value.absent(),
                Value<String?> header = const Value.absent(),
                Value<String?> variableComment = const Value.absent(),
                Value<int> customOrder = const Value.absent(),
                Value<int> weight = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> enabledExplore = const Value.absent(),
                Value<bool> enabledCookieJar = const Value.absent(),
                Value<int> lastUpdateTime = const Value.absent(),
                Value<int> respondTime = const Value.absent(),
                Value<int> lastCheckTime = const Value.absent(),
                Value<String?> jsLib = const Value.absent(),
                Value<String?> concurrentRate = const Value.absent(),
                Value<String?> exploreUrl = const Value.absent(),
                Value<String?> exploreScreen = const Value.absent(),
                Value<String?> searchUrl = const Value.absent(),
                Value<SearchRule?> ruleSearch = const Value.absent(),
                Value<ExploreRule?> ruleExplore = const Value.absent(),
                Value<BookInfoRule?> ruleBookInfo = const Value.absent(),
                Value<TocRule?> ruleToc = const Value.absent(),
                Value<ContentRule?> ruleContent = const Value.absent(),
                Value<ReviewRule?> ruleReview = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookSourcesCompanion.insert(
                bookSourceUrl: bookSourceUrl,
                bookSourceName: bookSourceName,
                bookSourceType: bookSourceType,
                bookSourceGroup: bookSourceGroup,
                bookSourceComment: bookSourceComment,
                loginUrl: loginUrl,
                loginUi: loginUi,
                loginCheckJs: loginCheckJs,
                coverDecodeJs: coverDecodeJs,
                bookUrlPattern: bookUrlPattern,
                header: header,
                variableComment: variableComment,
                customOrder: customOrder,
                weight: weight,
                enabled: enabled,
                enabledExplore: enabledExplore,
                enabledCookieJar: enabledCookieJar,
                lastUpdateTime: lastUpdateTime,
                respondTime: respondTime,
                lastCheckTime: lastCheckTime,
                jsLib: jsLib,
                concurrentRate: concurrentRate,
                exploreUrl: exploreUrl,
                exploreScreen: exploreScreen,
                searchUrl: searchUrl,
                ruleSearch: ruleSearch,
                ruleExplore: ruleExplore,
                ruleBookInfo: ruleBookInfo,
                ruleToc: ruleToc,
                ruleContent: ruleContent,
                ruleReview: ruleReview,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookSourcesTable, BookSource>(table),
                  BaseReferences<_$AppDatabase, $BookSourcesTable, BookSource>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookSourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookSourcesTable,
      BookSource,
      $$BookSourcesTableFilterComposer,
      $$BookSourcesTableOrderingComposer,
      $$BookSourcesTableAnnotationComposer,
      $$BookSourcesTableCreateCompanionBuilder,
      $$BookSourcesTableUpdateCompanionBuilder,
      (
        BookSource,
        BaseReferences<_$AppDatabase, $BookSourcesTable, BookSource>,
      ),
      BookSource,
      PrefetchHooks Function()
    >;
typedef $$BookGroupsTableCreateCompanionBuilder = BookGroupsCompanion Function({
  Value<int> groupId,
  required String groupName,
  Value<int> order,
  Value<bool> show,
  Value<String?> coverPath,
  Value<bool> enableRefresh,
  Value<int> bookSort,
  Value<String?> syncId,
});
typedef $$BookGroupsTableUpdateCompanionBuilder = BookGroupsCompanion Function({
  Value<int> groupId,
  Value<String> groupName,
  Value<int> order,
  Value<bool> show,
  Value<String?> coverPath,
  Value<bool> enableRefresh,
  Value<int> bookSort,
  Value<String?> syncId,
});

class $$BookGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $BookGroupsTable> {
  $$BookGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupName => $composableBuilder(
    column: $table.groupName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get order => $composableBuilder(
    column: $table.order,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get show => $composableBuilder(
    column: $table.show,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enableRefresh => $composableBuilder(
    column: $table.enableRefresh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bookSort => $composableBuilder(
    column: $table.bookSort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $BookGroupsTable> {
  $$BookGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupName => $composableBuilder(
    column: $table.groupName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get order => $composableBuilder(
    column: $table.order,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get show => $composableBuilder(
    column: $table.show,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enableRefresh => $composableBuilder(
    column: $table.enableRefresh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookSort => $composableBuilder(
    column: $table.bookSort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookGroupsTable> {
  $$BookGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get groupName =>
      $composableBuilder(column: $table.groupName, builder: (column) => column);

  GeneratedColumn<int> get order =>
      $composableBuilder(column: $table.order, builder: (column) => column);

  GeneratedColumn<bool> get show =>
      $composableBuilder(column: $table.show, builder: (column) => column);

  GeneratedColumn<String> get coverPath =>
      $composableBuilder(column: $table.coverPath, builder: (column) => column);

  GeneratedColumn<bool> get enableRefresh => $composableBuilder(
    column: $table.enableRefresh,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bookSort =>
      $composableBuilder(column: $table.bookSort, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);
}

class $$BookGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookGroupsTable,
          BookGroup,
          $$BookGroupsTableFilterComposer,
          $$BookGroupsTableOrderingComposer,
          $$BookGroupsTableAnnotationComposer,
          $$BookGroupsTableCreateCompanionBuilder,
          $$BookGroupsTableUpdateCompanionBuilder,
          (
            BookGroup,
            BaseReferences<_$AppDatabase, $BookGroupsTable, BookGroup>,
          ),
          BookGroup,
          PrefetchHooks Function()
        > {
  $$BookGroupsTableTableManager(_$AppDatabase db, $BookGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> groupId = const Value.absent(),
                Value<String> groupName = const Value.absent(),
                Value<int> order = const Value.absent(),
                Value<bool> show = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                Value<bool> enableRefresh = const Value.absent(),
                Value<int> bookSort = const Value.absent(),
                Value<String?> syncId = const Value.absent(),
              }) => BookGroupsCompanion(
                groupId: groupId,
                groupName: groupName,
                order: order,
                show: show,
                coverPath: coverPath,
                enableRefresh: enableRefresh,
                bookSort: bookSort,
                syncId: syncId,
              ),
          createCompanionCallback:
              ({
                Value<int> groupId = const Value.absent(),
                required String groupName,
                Value<int> order = const Value.absent(),
                Value<bool> show = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                Value<bool> enableRefresh = const Value.absent(),
                Value<int> bookSort = const Value.absent(),
                Value<String?> syncId = const Value.absent(),
              }) => BookGroupsCompanion.insert(
                groupId: groupId,
                groupName: groupName,
                order: order,
                show: show,
                coverPath: coverPath,
                enableRefresh: enableRefresh,
                bookSort: bookSort,
                syncId: syncId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookGroupsTable, BookGroup>(table),
                  BaseReferences<_$AppDatabase, $BookGroupsTable, BookGroup>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookGroupsTable,
      BookGroup,
      $$BookGroupsTableFilterComposer,
      $$BookGroupsTableOrderingComposer,
      $$BookGroupsTableAnnotationComposer,
      $$BookGroupsTableCreateCompanionBuilder,
      $$BookGroupsTableUpdateCompanionBuilder,
      (BookGroup, BaseReferences<_$AppDatabase, $BookGroupsTable, BookGroup>),
      BookGroup,
      PrefetchHooks Function()
    >;
typedef $$SearchHistoryTableTableCreateCompanionBuilder =
    SearchHistoryTableCompanion Function({
      Value<int> id,
      required String keyword,
      required int searchTime,
    });
typedef $$SearchHistoryTableTableUpdateCompanionBuilder =
    SearchHistoryTableCompanion Function({
      Value<int> id,
      Value<String> keyword,
      Value<int> searchTime,
    });

class $$SearchHistoryTableTableFilterComposer
    extends Composer<_$AppDatabase, $SearchHistoryTableTable> {
  $$SearchHistoryTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keyword => $composableBuilder(
    column: $table.keyword,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get searchTime => $composableBuilder(
    column: $table.searchTime,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SearchHistoryTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SearchHistoryTableTable> {
  $$SearchHistoryTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keyword => $composableBuilder(
    column: $table.keyword,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get searchTime => $composableBuilder(
    column: $table.searchTime,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SearchHistoryTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SearchHistoryTableTable> {
  $$SearchHistoryTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get keyword =>
      $composableBuilder(column: $table.keyword, builder: (column) => column);

  GeneratedColumn<int> get searchTime => $composableBuilder(
    column: $table.searchTime,
    builder: (column) => column,
  );
}

class $$SearchHistoryTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SearchHistoryTableTable,
          SearchHistoryRow,
          $$SearchHistoryTableTableFilterComposer,
          $$SearchHistoryTableTableOrderingComposer,
          $$SearchHistoryTableTableAnnotationComposer,
          $$SearchHistoryTableTableCreateCompanionBuilder,
          $$SearchHistoryTableTableUpdateCompanionBuilder,
          (
            SearchHistoryRow,
            BaseReferences<
              _$AppDatabase,
              $SearchHistoryTableTable,
              SearchHistoryRow
            >,
          ),
          SearchHistoryRow,
          PrefetchHooks Function()
        > {
  $$SearchHistoryTableTableTableManager(
    _$AppDatabase db,
    $SearchHistoryTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SearchHistoryTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SearchHistoryTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SearchHistoryTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> keyword = const Value.absent(),
                Value<int> searchTime = const Value.absent(),
              }) => SearchHistoryTableCompanion(
                id: id,
                keyword: keyword,
                searchTime: searchTime,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String keyword,
                required int searchTime,
              }) => SearchHistoryTableCompanion.insert(
                id: id,
                keyword: keyword,
                searchTime: searchTime,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SearchHistoryTableTable, SearchHistoryRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SearchHistoryTableTable,
                    SearchHistoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SearchHistoryTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SearchHistoryTableTable,
      SearchHistoryRow,
      $$SearchHistoryTableTableFilterComposer,
      $$SearchHistoryTableTableOrderingComposer,
      $$SearchHistoryTableTableAnnotationComposer,
      $$SearchHistoryTableTableCreateCompanionBuilder,
      $$SearchHistoryTableTableUpdateCompanionBuilder,
      (
        SearchHistoryRow,
        BaseReferences<
          _$AppDatabase,
          $SearchHistoryTableTable,
          SearchHistoryRow
        >,
      ),
      SearchHistoryRow,
      PrefetchHooks Function()
    >;
typedef $$ReplaceRulesTableCreateCompanionBuilder =
    ReplaceRulesCompanion Function({
      Value<int> id,
      Value<String> name,
      required String pattern,
      Value<String> replacement,
      Value<String?> scope,
      Value<bool> scopeTitle,
      Value<bool> scopeContent,
      Value<String?> excludeScope,
      Value<bool> isEnabled,
      Value<bool> isRegex,
      Value<int> timeoutMillisecond,
      Value<String?> group,
      Value<int> order,
    });
typedef $$ReplaceRulesTableUpdateCompanionBuilder =
    ReplaceRulesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> pattern,
      Value<String> replacement,
      Value<String?> scope,
      Value<bool> scopeTitle,
      Value<bool> scopeContent,
      Value<String?> excludeScope,
      Value<bool> isEnabled,
      Value<bool> isRegex,
      Value<int> timeoutMillisecond,
      Value<String?> group,
      Value<int> order,
    });

class $$ReplaceRulesTableFilterComposer
    extends Composer<_$AppDatabase, $ReplaceRulesTable> {
  $$ReplaceRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<String, String, String> get name =>
      $composableBuilder(
        column: $table.name,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<String, String, String> get replacement =>
      $composableBuilder(
        column: $table.replacement,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get scopeTitle => $composableBuilder(
    column: $table.scopeTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get scopeContent => $composableBuilder(
    column: $table.scopeContent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get excludeScope => $composableBuilder(
    column: $table.excludeScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRegex => $composableBuilder(
    column: $table.isRegex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeoutMillisecond => $composableBuilder(
    column: $table.timeoutMillisecond,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get group => $composableBuilder(
    column: $table.group,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get order => $composableBuilder(
    column: $table.order,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReplaceRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $ReplaceRulesTable> {
  $$ReplaceRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get replacement => $composableBuilder(
    column: $table.replacement,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get scopeTitle => $composableBuilder(
    column: $table.scopeTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get scopeContent => $composableBuilder(
    column: $table.scopeContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get excludeScope => $composableBuilder(
    column: $table.excludeScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRegex => $composableBuilder(
    column: $table.isRegex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeoutMillisecond => $composableBuilder(
    column: $table.timeoutMillisecond,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get group => $composableBuilder(
    column: $table.group,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get order => $composableBuilder(
    column: $table.order,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReplaceRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReplaceRulesTable> {
  $$ReplaceRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<String, String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get pattern =>
      $composableBuilder(column: $table.pattern, builder: (column) => column);

  GeneratedColumnWithTypeConverter<String, String> get replacement =>
      $composableBuilder(
        column: $table.replacement,
        builder: (column) => column,
      );

  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumn<bool> get scopeTitle => $composableBuilder(
    column: $table.scopeTitle,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get scopeContent => $composableBuilder(
    column: $table.scopeContent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get excludeScope => $composableBuilder(
    column: $table.excludeScope,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<bool> get isRegex =>
      $composableBuilder(column: $table.isRegex, builder: (column) => column);

  GeneratedColumn<int> get timeoutMillisecond => $composableBuilder(
    column: $table.timeoutMillisecond,
    builder: (column) => column,
  );

  GeneratedColumn<String> get group =>
      $composableBuilder(column: $table.group, builder: (column) => column);

  GeneratedColumn<int> get order =>
      $composableBuilder(column: $table.order, builder: (column) => column);
}

class $$ReplaceRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReplaceRulesTable,
          ReplaceRule,
          $$ReplaceRulesTableFilterComposer,
          $$ReplaceRulesTableOrderingComposer,
          $$ReplaceRulesTableAnnotationComposer,
          $$ReplaceRulesTableCreateCompanionBuilder,
          $$ReplaceRulesTableUpdateCompanionBuilder,
          (
            ReplaceRule,
            BaseReferences<_$AppDatabase, $ReplaceRulesTable, ReplaceRule>,
          ),
          ReplaceRule,
          PrefetchHooks Function()
        > {
  $$ReplaceRulesTableTableManager(_$AppDatabase db, $ReplaceRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReplaceRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReplaceRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReplaceRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> pattern = const Value.absent(),
                Value<String> replacement = const Value.absent(),
                Value<String?> scope = const Value.absent(),
                Value<bool> scopeTitle = const Value.absent(),
                Value<bool> scopeContent = const Value.absent(),
                Value<String?> excludeScope = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<bool> isRegex = const Value.absent(),
                Value<int> timeoutMillisecond = const Value.absent(),
                Value<String?> group = const Value.absent(),
                Value<int> order = const Value.absent(),
              }) => ReplaceRulesCompanion(
                id: id,
                name: name,
                pattern: pattern,
                replacement: replacement,
                scope: scope,
                scopeTitle: scopeTitle,
                scopeContent: scopeContent,
                excludeScope: excludeScope,
                isEnabled: isEnabled,
                isRegex: isRegex,
                timeoutMillisecond: timeoutMillisecond,
                group: group,
                order: order,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                required String pattern,
                Value<String> replacement = const Value.absent(),
                Value<String?> scope = const Value.absent(),
                Value<bool> scopeTitle = const Value.absent(),
                Value<bool> scopeContent = const Value.absent(),
                Value<String?> excludeScope = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<bool> isRegex = const Value.absent(),
                Value<int> timeoutMillisecond = const Value.absent(),
                Value<String?> group = const Value.absent(),
                Value<int> order = const Value.absent(),
              }) => ReplaceRulesCompanion.insert(
                id: id,
                name: name,
                pattern: pattern,
                replacement: replacement,
                scope: scope,
                scopeTitle: scopeTitle,
                scopeContent: scopeContent,
                excludeScope: excludeScope,
                isEnabled: isEnabled,
                isRegex: isRegex,
                timeoutMillisecond: timeoutMillisecond,
                group: group,
                order: order,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReplaceRulesTable, ReplaceRule>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReplaceRulesTable,
                    ReplaceRule
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReplaceRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReplaceRulesTable,
      ReplaceRule,
      $$ReplaceRulesTableFilterComposer,
      $$ReplaceRulesTableOrderingComposer,
      $$ReplaceRulesTableAnnotationComposer,
      $$ReplaceRulesTableCreateCompanionBuilder,
      $$ReplaceRulesTableUpdateCompanionBuilder,
      (
        ReplaceRule,
        BaseReferences<_$AppDatabase, $ReplaceRulesTable, ReplaceRule>,
      ),
      ReplaceRule,
      PrefetchHooks Function()
    >;
typedef $$CookiesTableCreateCompanionBuilder = CookiesCompanion Function({
  required String url,
  required String cookie,
  Value<int> rowid,
});
typedef $$CookiesTableUpdateCompanionBuilder = CookiesCompanion Function({
  Value<String> url,
  Value<String> cookie,
  Value<int> rowid,
});

class $$CookiesTableFilterComposer
    extends Composer<_$AppDatabase, $CookiesTable> {
  $$CookiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cookie => $composableBuilder(
    column: $table.cookie,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CookiesTableOrderingComposer
    extends Composer<_$AppDatabase, $CookiesTable> {
  $$CookiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cookie => $composableBuilder(
    column: $table.cookie,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CookiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CookiesTable> {
  $$CookiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get cookie =>
      $composableBuilder(column: $table.cookie, builder: (column) => column);
}

class $$CookiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CookiesTable,
          Cookie,
          $$CookiesTableFilterComposer,
          $$CookiesTableOrderingComposer,
          $$CookiesTableAnnotationComposer,
          $$CookiesTableCreateCompanionBuilder,
          $$CookiesTableUpdateCompanionBuilder,
          (Cookie, BaseReferences<_$AppDatabase, $CookiesTable, Cookie>),
          Cookie,
          PrefetchHooks Function()
        > {
  $$CookiesTableTableManager(_$AppDatabase db, $CookiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CookiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CookiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CookiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> url = const Value.absent(),
            Value<String> cookie = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => CookiesCompanion(url: url, cookie: cookie, rowid: rowid),
          createCompanionCallback: ({
            required String url,
            required String cookie,
            Value<int> rowid = const Value.absent(),
          }) => CookiesCompanion.insert(url: url, cookie: cookie, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CookiesTable, Cookie>(table),
                  BaseReferences<_$AppDatabase, $CookiesTable, Cookie>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CookiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CookiesTable,
      Cookie,
      $$CookiesTableFilterComposer,
      $$CookiesTableOrderingComposer,
      $$CookiesTableAnnotationComposer,
      $$CookiesTableCreateCompanionBuilder,
      $$CookiesTableUpdateCompanionBuilder,
      (Cookie, BaseReferences<_$AppDatabase, $CookiesTable, Cookie>),
      Cookie,
      PrefetchHooks Function()
    >;
typedef $$ReadRecordsTableCreateCompanionBuilder =
    ReadRecordsCompanion Function({
      Value<int> id,
      required String bookName,
      required String deviceId,
      Value<int> readTime,
      Value<int> lastRead,
    });
typedef $$ReadRecordsTableUpdateCompanionBuilder =
    ReadRecordsCompanion Function({
      Value<int> id,
      Value<String> bookName,
      Value<String> deviceId,
      Value<int> readTime,
      Value<int> lastRead,
    });

class $$ReadRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ReadRecordsTable> {
  $$ReadRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readTime => $composableBuilder(
    column: $table.readTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastRead => $composableBuilder(
    column: $table.lastRead,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadRecordsTable> {
  $$ReadRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readTime => $composableBuilder(
    column: $table.readTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastRead => $composableBuilder(
    column: $table.lastRead,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadRecordsTable> {
  $$ReadRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bookName =>
      $composableBuilder(column: $table.bookName, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get readTime =>
      $composableBuilder(column: $table.readTime, builder: (column) => column);

  GeneratedColumn<int> get lastRead =>
      $composableBuilder(column: $table.lastRead, builder: (column) => column);
}

class $$ReadRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadRecordsTable,
          ReadRecord,
          $$ReadRecordsTableFilterComposer,
          $$ReadRecordsTableOrderingComposer,
          $$ReadRecordsTableAnnotationComposer,
          $$ReadRecordsTableCreateCompanionBuilder,
          $$ReadRecordsTableUpdateCompanionBuilder,
          (
            ReadRecord,
            BaseReferences<_$AppDatabase, $ReadRecordsTable, ReadRecord>,
          ),
          ReadRecord,
          PrefetchHooks Function()
        > {
  $$ReadRecordsTableTableManager(_$AppDatabase db, $ReadRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> bookName = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> readTime = const Value.absent(),
                Value<int> lastRead = const Value.absent(),
              }) => ReadRecordsCompanion(
                id: id,
                bookName: bookName,
                deviceId: deviceId,
                readTime: readTime,
                lastRead: lastRead,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String bookName,
                required String deviceId,
                Value<int> readTime = const Value.absent(),
                Value<int> lastRead = const Value.absent(),
              }) => ReadRecordsCompanion.insert(
                id: id,
                bookName: bookName,
                deviceId: deviceId,
                readTime: readTime,
                lastRead: lastRead,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadRecordsTable, ReadRecord>(table),
                  BaseReferences<_$AppDatabase, $ReadRecordsTable, ReadRecord>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadRecordsTable,
      ReadRecord,
      $$ReadRecordsTableFilterComposer,
      $$ReadRecordsTableOrderingComposer,
      $$ReadRecordsTableAnnotationComposer,
      $$ReadRecordsTableCreateCompanionBuilder,
      $$ReadRecordsTableUpdateCompanionBuilder,
      (
        ReadRecord,
        BaseReferences<_$AppDatabase, $ReadRecordsTable, ReadRecord>,
      ),
      ReadRecord,
      PrefetchHooks Function()
    >;
typedef $$ReadDaysTableCreateCompanionBuilder = ReadDaysCompanion Function({
  required String bookName,
  required String day,
  Value<int> seconds,
  Value<int> rowid,
});
typedef $$ReadDaysTableUpdateCompanionBuilder = ReadDaysCompanion Function({
  Value<String> bookName,
  Value<String> day,
  Value<int> seconds,
  Value<int> rowid,
});

class $$ReadDaysTableFilterComposer
    extends Composer<_$AppDatabase, $ReadDaysTable> {
  $$ReadDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadDaysTable> {
  $$ReadDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadDaysTable> {
  $$ReadDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookName =>
      $composableBuilder(column: $table.bookName, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);
}

class $$ReadDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadDaysTable,
          ReadDay,
          $$ReadDaysTableFilterComposer,
          $$ReadDaysTableOrderingComposer,
          $$ReadDaysTableAnnotationComposer,
          $$ReadDaysTableCreateCompanionBuilder,
          $$ReadDaysTableUpdateCompanionBuilder,
          (ReadDay, BaseReferences<_$AppDatabase, $ReadDaysTable, ReadDay>),
          ReadDay,
          PrefetchHooks Function()
        > {
  $$ReadDaysTableTableManager(_$AppDatabase db, $ReadDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookName = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadDaysCompanion(
                bookName: bookName,
                day: day,
                seconds: seconds,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookName,
                required String day,
                Value<int> seconds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadDaysCompanion.insert(
                bookName: bookName,
                day: day,
                seconds: seconds,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadDaysTable, ReadDay>(table),
                  BaseReferences<_$AppDatabase, $ReadDaysTable, ReadDay>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadDaysTable,
      ReadDay,
      $$ReadDaysTableFilterComposer,
      $$ReadDaysTableOrderingComposer,
      $$ReadDaysTableAnnotationComposer,
      $$ReadDaysTableCreateCompanionBuilder,
      $$ReadDaysTableUpdateCompanionBuilder,
      (ReadDay, BaseReferences<_$AppDatabase, $ReadDaysTable, ReadDay>),
      ReadDay,
      PrefetchHooks Function()
    >;
typedef $$CacheTableTableCreateCompanionBuilder = CacheTableCompanion Function({
  required String key,
  Value<String?> value,
  Value<int> deadline,
  Value<int> rowid,
});
typedef $$CacheTableTableUpdateCompanionBuilder = CacheTableCompanion Function({
  Value<String> key,
  Value<String?> value,
  Value<int> deadline,
  Value<int> rowid,
});

class $$CacheTableTableFilterComposer
    extends Composer<_$AppDatabase, $CacheTableTable> {
  $$CacheTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CacheTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CacheTableTable> {
  $$CacheTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CacheTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CacheTableTable> {
  $$CacheTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get deadline =>
      $composableBuilder(column: $table.deadline, builder: (column) => column);
}

class $$CacheTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CacheTableTable,
          Cache,
          $$CacheTableTableFilterComposer,
          $$CacheTableTableOrderingComposer,
          $$CacheTableTableAnnotationComposer,
          $$CacheTableTableCreateCompanionBuilder,
          $$CacheTableTableUpdateCompanionBuilder,
          (Cache, BaseReferences<_$AppDatabase, $CacheTableTable, Cache>),
          Cache,
          PrefetchHooks Function()
        > {
  $$CacheTableTableTableManager(_$AppDatabase db, $CacheTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CacheTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CacheTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CacheTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String?> value = const Value.absent(),
                Value<int> deadline = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CacheTableCompanion(
                key: key,
                value: value,
                deadline: deadline,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                Value<String?> value = const Value.absent(),
                Value<int> deadline = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CacheTableCompanion.insert(
                key: key,
                value: value,
                deadline: deadline,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CacheTableTable, Cache>(table),
                  BaseReferences<_$AppDatabase, $CacheTableTable, Cache>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CacheTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CacheTableTable,
      Cache,
      $$CacheTableTableFilterComposer,
      $$CacheTableTableOrderingComposer,
      $$CacheTableTableAnnotationComposer,
      $$CacheTableTableCreateCompanionBuilder,
      $$CacheTableTableUpdateCompanionBuilder,
      (Cache, BaseReferences<_$AppDatabase, $CacheTableTable, Cache>),
      Cache,
      PrefetchHooks Function()
    >;
typedef $$SearchBooksTableCreateCompanionBuilder =
    SearchBooksCompanion Function({
      required String bookUrl,
      required String name,
      Value<String?> author,
      Value<String?> kind,
      Value<String?> coverUrl,
      Value<String?> intro,
      Value<String?> wordCount,
      Value<String?> latestChapterTitle,
      Value<String> origin,
      Value<String?> originName,
      Value<int> originOrder,
      Value<int> type,
      Value<int> addTime,
      Value<String?> variable,
      Value<String?> tocUrl,
      Value<int> rowid,
    });
typedef $$SearchBooksTableUpdateCompanionBuilder =
    SearchBooksCompanion Function({
      Value<String> bookUrl,
      Value<String> name,
      Value<String?> author,
      Value<String?> kind,
      Value<String?> coverUrl,
      Value<String?> intro,
      Value<String?> wordCount,
      Value<String?> latestChapterTitle,
      Value<String> origin,
      Value<String?> originName,
      Value<int> originOrder,
      Value<int> type,
      Value<int> addTime,
      Value<String?> variable,
      Value<String?> tocUrl,
      Value<int> rowid,
    });

class $$SearchBooksTableFilterComposer
    extends Composer<_$AppDatabase, $SearchBooksTable> {
  $$SearchBooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intro => $composableBuilder(
    column: $table.intro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latestChapterTitle => $composableBuilder(
    column: $table.latestChapterTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<String, String, String> get origin =>
      $composableBuilder(
        column: $table.origin,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get originName => $composableBuilder(
    column: $table.originName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get originOrder => $composableBuilder(
    column: $table.originOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get addTime => $composableBuilder(
    column: $table.addTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variable => $composableBuilder(
    column: $table.variable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tocUrl => $composableBuilder(
    column: $table.tocUrl,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SearchBooksTableOrderingComposer
    extends Composer<_$AppDatabase, $SearchBooksTable> {
  $$SearchBooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intro => $composableBuilder(
    column: $table.intro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latestChapterTitle => $composableBuilder(
    column: $table.latestChapterTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originName => $composableBuilder(
    column: $table.originName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get originOrder => $composableBuilder(
    column: $table.originOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addTime => $composableBuilder(
    column: $table.addTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variable => $composableBuilder(
    column: $table.variable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tocUrl => $composableBuilder(
    column: $table.tocUrl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SearchBooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $SearchBooksTable> {
  $$SearchBooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookUrl =>
      $composableBuilder(column: $table.bookUrl, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get coverUrl =>
      $composableBuilder(column: $table.coverUrl, builder: (column) => column);

  GeneratedColumn<String> get intro =>
      $composableBuilder(column: $table.intro, builder: (column) => column);

  GeneratedColumn<String> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<String> get latestChapterTitle => $composableBuilder(
    column: $table.latestChapterTitle,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<String, String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get originName => $composableBuilder(
    column: $table.originName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get originOrder => $composableBuilder(
    column: $table.originOrder,
    builder: (column) => column,
  );

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get addTime =>
      $composableBuilder(column: $table.addTime, builder: (column) => column);

  GeneratedColumn<String> get variable =>
      $composableBuilder(column: $table.variable, builder: (column) => column);

  GeneratedColumn<String> get tocUrl =>
      $composableBuilder(column: $table.tocUrl, builder: (column) => column);
}

class $$SearchBooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SearchBooksTable,
          SearchBook,
          $$SearchBooksTableFilterComposer,
          $$SearchBooksTableOrderingComposer,
          $$SearchBooksTableAnnotationComposer,
          $$SearchBooksTableCreateCompanionBuilder,
          $$SearchBooksTableUpdateCompanionBuilder,
          (
            SearchBook,
            BaseReferences<_$AppDatabase, $SearchBooksTable, SearchBook>,
          ),
          SearchBook,
          PrefetchHooks Function()
        > {
  $$SearchBooksTableTableManager(_$AppDatabase db, $SearchBooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SearchBooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SearchBooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SearchBooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookUrl = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<String?> intro = const Value.absent(),
                Value<String?> wordCount = const Value.absent(),
                Value<String?> latestChapterTitle = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String?> originName = const Value.absent(),
                Value<int> originOrder = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> addTime = const Value.absent(),
                Value<String?> variable = const Value.absent(),
                Value<String?> tocUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SearchBooksCompanion(
                bookUrl: bookUrl,
                name: name,
                author: author,
                kind: kind,
                coverUrl: coverUrl,
                intro: intro,
                wordCount: wordCount,
                latestChapterTitle: latestChapterTitle,
                origin: origin,
                originName: originName,
                originOrder: originOrder,
                type: type,
                addTime: addTime,
                variable: variable,
                tocUrl: tocUrl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookUrl,
                required String name,
                Value<String?> author = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<String?> intro = const Value.absent(),
                Value<String?> wordCount = const Value.absent(),
                Value<String?> latestChapterTitle = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String?> originName = const Value.absent(),
                Value<int> originOrder = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> addTime = const Value.absent(),
                Value<String?> variable = const Value.absent(),
                Value<String?> tocUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SearchBooksCompanion.insert(
                bookUrl: bookUrl,
                name: name,
                author: author,
                kind: kind,
                coverUrl: coverUrl,
                intro: intro,
                wordCount: wordCount,
                latestChapterTitle: latestChapterTitle,
                origin: origin,
                originName: originName,
                originOrder: originOrder,
                type: type,
                addTime: addTime,
                variable: variable,
                tocUrl: tocUrl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SearchBooksTable, SearchBook>(table),
                  BaseReferences<_$AppDatabase, $SearchBooksTable, SearchBook>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SearchBooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SearchBooksTable,
      SearchBook,
      $$SearchBooksTableFilterComposer,
      $$SearchBooksTableOrderingComposer,
      $$SearchBooksTableAnnotationComposer,
      $$SearchBooksTableCreateCompanionBuilder,
      $$SearchBooksTableUpdateCompanionBuilder,
      (
        SearchBook,
        BaseReferences<_$AppDatabase, $SearchBooksTable, SearchBook>,
      ),
      SearchBook,
      PrefetchHooks Function()
    >;
typedef $$DownloadTasksTableCreateCompanionBuilder =
    DownloadTasksCompanion Function({
      required String bookUrl,
      required String bookName,
      Value<String?> startChapterUrl,
      Value<String?> endChapterUrl,
      Value<int> currentChapterIndex,
      Value<int> totalCount,
      Value<int> status,
      Value<int> successCount,
      Value<int> errorCount,
      Value<int> lastUpdateTime,
      Value<int> sortOrder,
      Value<String?> lastErrorReason,
      Value<String?> lastErrorMessage,
      Value<int?> lastErrorChapterIndex,
      Value<int> rowid,
    });
typedef $$DownloadTasksTableUpdateCompanionBuilder =
    DownloadTasksCompanion Function({
      Value<String> bookUrl,
      Value<String> bookName,
      Value<String?> startChapterUrl,
      Value<String?> endChapterUrl,
      Value<int> currentChapterIndex,
      Value<int> totalCount,
      Value<int> status,
      Value<int> successCount,
      Value<int> errorCount,
      Value<int> lastUpdateTime,
      Value<int> sortOrder,
      Value<String?> lastErrorReason,
      Value<String?> lastErrorMessage,
      Value<int?> lastErrorChapterIndex,
      Value<int> rowid,
    });

class $$DownloadTasksTableFilterComposer
    extends Composer<_$AppDatabase, $DownloadTasksTable> {
  $$DownloadTasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startChapterUrl => $composableBuilder(
    column: $table.startChapterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endChapterUrl => $composableBuilder(
    column: $table.endChapterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentChapterIndex => $composableBuilder(
    column: $table.currentChapterIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCount => $composableBuilder(
    column: $table.totalCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get successCount => $composableBuilder(
    column: $table.successCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get errorCount => $composableBuilder(
    column: $table.errorCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastUpdateTime => $composableBuilder(
    column: $table.lastUpdateTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorReason => $composableBuilder(
    column: $table.lastErrorReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastErrorChapterIndex => $composableBuilder(
    column: $table.lastErrorChapterIndex,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DownloadTasksTableOrderingComposer
    extends Composer<_$AppDatabase, $DownloadTasksTable> {
  $$DownloadTasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startChapterUrl => $composableBuilder(
    column: $table.startChapterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endChapterUrl => $composableBuilder(
    column: $table.endChapterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentChapterIndex => $composableBuilder(
    column: $table.currentChapterIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCount => $composableBuilder(
    column: $table.totalCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get successCount => $composableBuilder(
    column: $table.successCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get errorCount => $composableBuilder(
    column: $table.errorCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUpdateTime => $composableBuilder(
    column: $table.lastUpdateTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorReason => $composableBuilder(
    column: $table.lastErrorReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastErrorChapterIndex => $composableBuilder(
    column: $table.lastErrorChapterIndex,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DownloadTasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DownloadTasksTable> {
  $$DownloadTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookUrl =>
      $composableBuilder(column: $table.bookUrl, builder: (column) => column);

  GeneratedColumn<String> get bookName =>
      $composableBuilder(column: $table.bookName, builder: (column) => column);

  GeneratedColumn<String> get startChapterUrl => $composableBuilder(
    column: $table.startChapterUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endChapterUrl => $composableBuilder(
    column: $table.endChapterUrl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentChapterIndex => $composableBuilder(
    column: $table.currentChapterIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalCount => $composableBuilder(
    column: $table.totalCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get successCount => $composableBuilder(
    column: $table.successCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get errorCount => $composableBuilder(
    column: $table.errorCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastUpdateTime => $composableBuilder(
    column: $table.lastUpdateTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get lastErrorReason => $composableBuilder(
    column: $table.lastErrorReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastErrorChapterIndex => $composableBuilder(
    column: $table.lastErrorChapterIndex,
    builder: (column) => column,
  );
}

class $$DownloadTasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DownloadTasksTable,
          DownloadTask,
          $$DownloadTasksTableFilterComposer,
          $$DownloadTasksTableOrderingComposer,
          $$DownloadTasksTableAnnotationComposer,
          $$DownloadTasksTableCreateCompanionBuilder,
          $$DownloadTasksTableUpdateCompanionBuilder,
          (
            DownloadTask,
            BaseReferences<_$AppDatabase, $DownloadTasksTable, DownloadTask>,
          ),
          DownloadTask,
          PrefetchHooks Function()
        > {
  $$DownloadTasksTableTableManager(_$AppDatabase db, $DownloadTasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookUrl = const Value.absent(),
                Value<String> bookName = const Value.absent(),
                Value<String?> startChapterUrl = const Value.absent(),
                Value<String?> endChapterUrl = const Value.absent(),
                Value<int> currentChapterIndex = const Value.absent(),
                Value<int> totalCount = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<int> successCount = const Value.absent(),
                Value<int> errorCount = const Value.absent(),
                Value<int> lastUpdateTime = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> lastErrorReason = const Value.absent(),
                Value<String?> lastErrorMessage = const Value.absent(),
                Value<int?> lastErrorChapterIndex = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadTasksCompanion(
                bookUrl: bookUrl,
                bookName: bookName,
                startChapterUrl: startChapterUrl,
                endChapterUrl: endChapterUrl,
                currentChapterIndex: currentChapterIndex,
                totalCount: totalCount,
                status: status,
                successCount: successCount,
                errorCount: errorCount,
                lastUpdateTime: lastUpdateTime,
                sortOrder: sortOrder,
                lastErrorReason: lastErrorReason,
                lastErrorMessage: lastErrorMessage,
                lastErrorChapterIndex: lastErrorChapterIndex,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookUrl,
                required String bookName,
                Value<String?> startChapterUrl = const Value.absent(),
                Value<String?> endChapterUrl = const Value.absent(),
                Value<int> currentChapterIndex = const Value.absent(),
                Value<int> totalCount = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<int> successCount = const Value.absent(),
                Value<int> errorCount = const Value.absent(),
                Value<int> lastUpdateTime = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> lastErrorReason = const Value.absent(),
                Value<String?> lastErrorMessage = const Value.absent(),
                Value<int?> lastErrorChapterIndex = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadTasksCompanion.insert(
                bookUrl: bookUrl,
                bookName: bookName,
                startChapterUrl: startChapterUrl,
                endChapterUrl: endChapterUrl,
                currentChapterIndex: currentChapterIndex,
                totalCount: totalCount,
                status: status,
                successCount: successCount,
                errorCount: errorCount,
                lastUpdateTime: lastUpdateTime,
                sortOrder: sortOrder,
                lastErrorReason: lastErrorReason,
                lastErrorMessage: lastErrorMessage,
                lastErrorChapterIndex: lastErrorChapterIndex,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DownloadTasksTable, DownloadTask>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DownloadTasksTable,
                    DownloadTask
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DownloadTasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DownloadTasksTable,
      DownloadTask,
      $$DownloadTasksTableFilterComposer,
      $$DownloadTasksTableOrderingComposer,
      $$DownloadTasksTableAnnotationComposer,
      $$DownloadTasksTableCreateCompanionBuilder,
      $$DownloadTasksTableUpdateCompanionBuilder,
      (
        DownloadTask,
        BaseReferences<_$AppDatabase, $DownloadTasksTable, DownloadTask>,
      ),
      DownloadTask,
      PrefetchHooks Function()
    >;
typedef $$SearchKeywordsTableCreateCompanionBuilder =
    SearchKeywordsCompanion Function({
      required String word,
      Value<int> usage,
      Value<int> lastUseTime,
      Value<int> rowid,
    });
typedef $$SearchKeywordsTableUpdateCompanionBuilder =
    SearchKeywordsCompanion Function({
      Value<String> word,
      Value<int> usage,
      Value<int> lastUseTime,
      Value<int> rowid,
    });

class $$SearchKeywordsTableFilterComposer
    extends Composer<_$AppDatabase, $SearchKeywordsTable> {
  $$SearchKeywordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usage => $composableBuilder(
    column: $table.usage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastUseTime => $composableBuilder(
    column: $table.lastUseTime,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SearchKeywordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SearchKeywordsTable> {
  $$SearchKeywordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usage => $composableBuilder(
    column: $table.usage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUseTime => $composableBuilder(
    column: $table.lastUseTime,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SearchKeywordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SearchKeywordsTable> {
  $$SearchKeywordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<int> get usage =>
      $composableBuilder(column: $table.usage, builder: (column) => column);

  GeneratedColumn<int> get lastUseTime => $composableBuilder(
    column: $table.lastUseTime,
    builder: (column) => column,
  );
}

class $$SearchKeywordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SearchKeywordsTable,
          SearchKeyword,
          $$SearchKeywordsTableFilterComposer,
          $$SearchKeywordsTableOrderingComposer,
          $$SearchKeywordsTableAnnotationComposer,
          $$SearchKeywordsTableCreateCompanionBuilder,
          $$SearchKeywordsTableUpdateCompanionBuilder,
          (
            SearchKeyword,
            BaseReferences<_$AppDatabase, $SearchKeywordsTable, SearchKeyword>,
          ),
          SearchKeyword,
          PrefetchHooks Function()
        > {
  $$SearchKeywordsTableTableManager(
    _$AppDatabase db,
    $SearchKeywordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SearchKeywordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SearchKeywordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SearchKeywordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> word = const Value.absent(),
                Value<int> usage = const Value.absent(),
                Value<int> lastUseTime = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SearchKeywordsCompanion(
                word: word,
                usage: usage,
                lastUseTime: lastUseTime,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String word,
                Value<int> usage = const Value.absent(),
                Value<int> lastUseTime = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SearchKeywordsCompanion.insert(
                word: word,
                usage: usage,
                lastUseTime: lastUseTime,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SearchKeywordsTable, SearchKeyword>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SearchKeywordsTable,
                    SearchKeyword
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SearchKeywordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SearchKeywordsTable,
      SearchKeyword,
      $$SearchKeywordsTableFilterComposer,
      $$SearchKeywordsTableOrderingComposer,
      $$SearchKeywordsTableAnnotationComposer,
      $$SearchKeywordsTableCreateCompanionBuilder,
      $$SearchKeywordsTableUpdateCompanionBuilder,
      (
        SearchKeyword,
        BaseReferences<_$AppDatabase, $SearchKeywordsTable, SearchKeyword>,
      ),
      SearchKeyword,
      PrefetchHooks Function()
    >;
typedef $$BookmarksTableCreateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  required String bookName,
  Value<String> bookAuthor,
  Value<int> chapterIndex,
  Value<String> chapterTitle,
  Value<int> charOffset,
  Value<String?> anchor,
  Value<String> excerpt,
  Value<bool?> tocReversed,
});
typedef $$BookmarksTableUpdateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  Value<String> bookName,
  Value<String> bookAuthor,
  Value<int> chapterIndex,
  Value<String> chapterTitle,
  Value<int> charOffset,
  Value<String?> anchor,
  Value<String> excerpt,
  Value<bool?> tocReversed,
});

class $$BookmarksTableFilterComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookAuthor => $composableBuilder(
    column: $table.bookAuthor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get charOffset => $composableBuilder(
    column: $table.charOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anchor => $composableBuilder(
    column: $table.anchor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get excerpt => $composableBuilder(
    column: $table.excerpt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get tocReversed => $composableBuilder(
    column: $table.tocReversed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookAuthor => $composableBuilder(
    column: $table.bookAuthor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get charOffset => $composableBuilder(
    column: $table.charOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anchor => $composableBuilder(
    column: $table.anchor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get excerpt => $composableBuilder(
    column: $table.excerpt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get tocReversed => $composableBuilder(
    column: $table.tocReversed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bookName =>
      $composableBuilder(column: $table.bookName, builder: (column) => column);

  GeneratedColumn<String> get bookAuthor => $composableBuilder(
    column: $table.bookAuthor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => column,
  );

  GeneratedColumn<int> get charOffset => $composableBuilder(
    column: $table.charOffset,
    builder: (column) => column,
  );

  GeneratedColumn<String> get anchor =>
      $composableBuilder(column: $table.anchor, builder: (column) => column);

  GeneratedColumn<String> get excerpt =>
      $composableBuilder(column: $table.excerpt, builder: (column) => column);

  GeneratedColumn<bool> get tocReversed => $composableBuilder(
    column: $table.tocReversed,
    builder: (column) => column,
  );
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookmarksTable,
          Bookmark,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (Bookmark, BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark>),
          Bookmark,
          PrefetchHooks Function()
        > {
  $$BookmarksTableTableManager(_$AppDatabase db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> bookName = const Value.absent(),
                Value<String> bookAuthor = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<String> chapterTitle = const Value.absent(),
                Value<int> charOffset = const Value.absent(),
                Value<String?> anchor = const Value.absent(),
                Value<String> excerpt = const Value.absent(),
                Value<bool?> tocReversed = const Value.absent(),
              }) => BookmarksCompanion(
                id: id,
                bookName: bookName,
                bookAuthor: bookAuthor,
                chapterIndex: chapterIndex,
                chapterTitle: chapterTitle,
                charOffset: charOffset,
                anchor: anchor,
                excerpt: excerpt,
                tocReversed: tocReversed,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String bookName,
                Value<String> bookAuthor = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<String> chapterTitle = const Value.absent(),
                Value<int> charOffset = const Value.absent(),
                Value<String?> anchor = const Value.absent(),
                Value<String> excerpt = const Value.absent(),
                Value<bool?> tocReversed = const Value.absent(),
              }) => BookmarksCompanion.insert(
                id: id,
                bookName: bookName,
                bookAuthor: bookAuthor,
                chapterIndex: chapterIndex,
                chapterTitle: chapterTitle,
                charOffset: charOffset,
                anchor: anchor,
                excerpt: excerpt,
                tocReversed: tocReversed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookmarksTable, Bookmark>(table),
                  BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookmarksTable,
      Bookmark,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (Bookmark, BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark>),
      Bookmark,
      PrefetchHooks Function()
    >;
typedef $$HighlightsTableCreateCompanionBuilder = HighlightsCompanion Function({
  Value<int> id,
  required String bookName,
  Value<String> bookAuthor,
  Value<int> chapterIndex,
  Value<String> chapterTitle,
  Value<int> charOffset,
  Value<String?> anchor,
  Value<String> quote,
  Value<HighlightColor> color,
  Value<HighlightStyle> style,
  Value<String> note,
  Value<bool?> tocReversed,
});
typedef $$HighlightsTableUpdateCompanionBuilder = HighlightsCompanion Function({
  Value<int> id,
  Value<String> bookName,
  Value<String> bookAuthor,
  Value<int> chapterIndex,
  Value<String> chapterTitle,
  Value<int> charOffset,
  Value<String?> anchor,
  Value<String> quote,
  Value<HighlightColor> color,
  Value<HighlightStyle> style,
  Value<String> note,
  Value<bool?> tocReversed,
});

class $$HighlightsTableFilterComposer
    extends Composer<_$AppDatabase, $HighlightsTable> {
  $$HighlightsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookAuthor => $composableBuilder(
    column: $table.bookAuthor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get charOffset => $composableBuilder(
    column: $table.charOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anchor => $composableBuilder(
    column: $table.anchor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quote => $composableBuilder(
    column: $table.quote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<HighlightColor, HighlightColor, String>
  get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<HighlightStyle, HighlightStyle, String>
  get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get tocReversed => $composableBuilder(
    column: $table.tocReversed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HighlightsTableOrderingComposer
    extends Composer<_$AppDatabase, $HighlightsTable> {
  $$HighlightsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookAuthor => $composableBuilder(
    column: $table.bookAuthor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get charOffset => $composableBuilder(
    column: $table.charOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anchor => $composableBuilder(
    column: $table.anchor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quote => $composableBuilder(
    column: $table.quote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get tocReversed => $composableBuilder(
    column: $table.tocReversed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HighlightsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HighlightsTable> {
  $$HighlightsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bookName =>
      $composableBuilder(column: $table.bookName, builder: (column) => column);

  GeneratedColumn<String> get bookAuthor => $composableBuilder(
    column: $table.bookAuthor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => column,
  );

  GeneratedColumn<int> get charOffset => $composableBuilder(
    column: $table.charOffset,
    builder: (column) => column,
  );

  GeneratedColumn<String> get anchor =>
      $composableBuilder(column: $table.anchor, builder: (column) => column);

  GeneratedColumn<String> get quote =>
      $composableBuilder(column: $table.quote, builder: (column) => column);

  GeneratedColumnWithTypeConverter<HighlightColor, String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumnWithTypeConverter<HighlightStyle, String> get style =>
      $composableBuilder(column: $table.style, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get tocReversed => $composableBuilder(
    column: $table.tocReversed,
    builder: (column) => column,
  );
}

class $$HighlightsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HighlightsTable,
          Highlight,
          $$HighlightsTableFilterComposer,
          $$HighlightsTableOrderingComposer,
          $$HighlightsTableAnnotationComposer,
          $$HighlightsTableCreateCompanionBuilder,
          $$HighlightsTableUpdateCompanionBuilder,
          (
            Highlight,
            BaseReferences<_$AppDatabase, $HighlightsTable, Highlight>,
          ),
          Highlight,
          PrefetchHooks Function()
        > {
  $$HighlightsTableTableManager(_$AppDatabase db, $HighlightsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HighlightsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HighlightsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HighlightsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> bookName = const Value.absent(),
                Value<String> bookAuthor = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<String> chapterTitle = const Value.absent(),
                Value<int> charOffset = const Value.absent(),
                Value<String?> anchor = const Value.absent(),
                Value<String> quote = const Value.absent(),
                Value<HighlightColor> color = const Value.absent(),
                Value<HighlightStyle> style = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<bool?> tocReversed = const Value.absent(),
              }) => HighlightsCompanion(
                id: id,
                bookName: bookName,
                bookAuthor: bookAuthor,
                chapterIndex: chapterIndex,
                chapterTitle: chapterTitle,
                charOffset: charOffset,
                anchor: anchor,
                quote: quote,
                color: color,
                style: style,
                note: note,
                tocReversed: tocReversed,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String bookName,
                Value<String> bookAuthor = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<String> chapterTitle = const Value.absent(),
                Value<int> charOffset = const Value.absent(),
                Value<String?> anchor = const Value.absent(),
                Value<String> quote = const Value.absent(),
                Value<HighlightColor> color = const Value.absent(),
                Value<HighlightStyle> style = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<bool?> tocReversed = const Value.absent(),
              }) => HighlightsCompanion.insert(
                id: id,
                bookName: bookName,
                bookAuthor: bookAuthor,
                chapterIndex: chapterIndex,
                chapterTitle: chapterTitle,
                charOffset: charOffset,
                anchor: anchor,
                quote: quote,
                color: color,
                style: style,
                note: note,
                tocReversed: tocReversed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HighlightsTable, Highlight>(table),
                  BaseReferences<_$AppDatabase, $HighlightsTable, Highlight>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HighlightsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HighlightsTable,
      Highlight,
      $$HighlightsTableFilterComposer,
      $$HighlightsTableOrderingComposer,
      $$HighlightsTableAnnotationComposer,
      $$HighlightsTableCreateCompanionBuilder,
      $$HighlightsTableUpdateCompanionBuilder,
      (Highlight, BaseReferences<_$AppDatabase, $HighlightsTable, Highlight>),
      Highlight,
      PrefetchHooks Function()
    >;
typedef $$AiFindRecordsTableCreateCompanionBuilder =
    AiFindRecordsCompanion Function({
      required String id,
      required String description,
      required String depth,
      required int createdAt,
      required AiFindOutcome outcome,
      Value<String> failure,
      Value<String> summary,
      Value<String> picksJson,
      Value<int> rounds,
      Value<int> tokens,
      Value<int> rowid,
    });
typedef $$AiFindRecordsTableUpdateCompanionBuilder =
    AiFindRecordsCompanion Function({
      Value<String> id,
      Value<String> description,
      Value<String> depth,
      Value<int> createdAt,
      Value<AiFindOutcome> outcome,
      Value<String> failure,
      Value<String> summary,
      Value<String> picksJson,
      Value<int> rounds,
      Value<int> tokens,
      Value<int> rowid,
    });

class $$AiFindRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $AiFindRecordsTable> {
  $$AiFindRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get depth => $composableBuilder(
    column: $table.depth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AiFindOutcome, AiFindOutcome, String>
  get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get failure => $composableBuilder(
    column: $table.failure,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get picksJson => $composableBuilder(
    column: $table.picksJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rounds => $composableBuilder(
    column: $table.rounds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tokens => $composableBuilder(
    column: $table.tokens,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AiFindRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $AiFindRecordsTable> {
  $$AiFindRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get depth => $composableBuilder(
    column: $table.depth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failure => $composableBuilder(
    column: $table.failure,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get picksJson => $composableBuilder(
    column: $table.picksJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rounds => $composableBuilder(
    column: $table.rounds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tokens => $composableBuilder(
    column: $table.tokens,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AiFindRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AiFindRecordsTable> {
  $$AiFindRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get depth =>
      $composableBuilder(column: $table.depth, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AiFindOutcome, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<String> get failure =>
      $composableBuilder(column: $table.failure, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get picksJson =>
      $composableBuilder(column: $table.picksJson, builder: (column) => column);

  GeneratedColumn<int> get rounds =>
      $composableBuilder(column: $table.rounds, builder: (column) => column);

  GeneratedColumn<int> get tokens =>
      $composableBuilder(column: $table.tokens, builder: (column) => column);
}

class $$AiFindRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AiFindRecordsTable,
          AiFindRecord,
          $$AiFindRecordsTableFilterComposer,
          $$AiFindRecordsTableOrderingComposer,
          $$AiFindRecordsTableAnnotationComposer,
          $$AiFindRecordsTableCreateCompanionBuilder,
          $$AiFindRecordsTableUpdateCompanionBuilder,
          (
            AiFindRecord,
            BaseReferences<_$AppDatabase, $AiFindRecordsTable, AiFindRecord>,
          ),
          AiFindRecord,
          PrefetchHooks Function()
        > {
  $$AiFindRecordsTableTableManager(_$AppDatabase db, $AiFindRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiFindRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiFindRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiFindRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> depth = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<AiFindOutcome> outcome = const Value.absent(),
                Value<String> failure = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> picksJson = const Value.absent(),
                Value<int> rounds = const Value.absent(),
                Value<int> tokens = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AiFindRecordsCompanion(
                id: id,
                description: description,
                depth: depth,
                createdAt: createdAt,
                outcome: outcome,
                failure: failure,
                summary: summary,
                picksJson: picksJson,
                rounds: rounds,
                tokens: tokens,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String description,
                required String depth,
                required int createdAt,
                required AiFindOutcome outcome,
                Value<String> failure = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> picksJson = const Value.absent(),
                Value<int> rounds = const Value.absent(),
                Value<int> tokens = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AiFindRecordsCompanion.insert(
                id: id,
                description: description,
                depth: depth,
                createdAt: createdAt,
                outcome: outcome,
                failure: failure,
                summary: summary,
                picksJson: picksJson,
                rounds: rounds,
                tokens: tokens,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AiFindRecordsTable, AiFindRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AiFindRecordsTable,
                    AiFindRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AiFindRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AiFindRecordsTable,
      AiFindRecord,
      $$AiFindRecordsTableFilterComposer,
      $$AiFindRecordsTableOrderingComposer,
      $$AiFindRecordsTableAnnotationComposer,
      $$AiFindRecordsTableCreateCompanionBuilder,
      $$AiFindRecordsTableUpdateCompanionBuilder,
      (
        AiFindRecord,
        BaseReferences<_$AppDatabase, $AiFindRecordsTable, AiFindRecord>,
      ),
      AiFindRecord,
      PrefetchHooks Function()
    >;
typedef $$ReadingStatusesTableCreateCompanionBuilder =
    ReadingStatusesCompanion Function({
      required String recordName,
      Value<String?> bookUrl,
      Value<BookReadingStatus?> status,
      required int updatedAt,
      Value<int?> lastChapterPromptedAt,
      Value<int> rowid,
    });
typedef $$ReadingStatusesTableUpdateCompanionBuilder =
    ReadingStatusesCompanion Function({
      Value<String> recordName,
      Value<String?> bookUrl,
      Value<BookReadingStatus?> status,
      Value<int> updatedAt,
      Value<int?> lastChapterPromptedAt,
      Value<int> rowid,
    });

class $$ReadingStatusesTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingStatusesTable> {
  $$ReadingStatusesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get recordName => $composableBuilder(
    column: $table.recordName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BookReadingStatus?, BookReadingStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastChapterPromptedAt => $composableBuilder(
    column: $table.lastChapterPromptedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingStatusesTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingStatusesTable> {
  $$ReadingStatusesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get recordName => $composableBuilder(
    column: $table.recordName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastChapterPromptedAt => $composableBuilder(
    column: $table.lastChapterPromptedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingStatusesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingStatusesTable> {
  $$ReadingStatusesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get recordName => $composableBuilder(
    column: $table.recordName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bookUrl =>
      $composableBuilder(column: $table.bookUrl, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BookReadingStatus?, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get lastChapterPromptedAt => $composableBuilder(
    column: $table.lastChapterPromptedAt,
    builder: (column) => column,
  );
}

class $$ReadingStatusesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingStatusesTable,
          ReadingStatusRow,
          $$ReadingStatusesTableFilterComposer,
          $$ReadingStatusesTableOrderingComposer,
          $$ReadingStatusesTableAnnotationComposer,
          $$ReadingStatusesTableCreateCompanionBuilder,
          $$ReadingStatusesTableUpdateCompanionBuilder,
          (
            ReadingStatusRow,
            BaseReferences<
              _$AppDatabase,
              $ReadingStatusesTable,
              ReadingStatusRow
            >,
          ),
          ReadingStatusRow,
          PrefetchHooks Function()
        > {
  $$ReadingStatusesTableTableManager(
    _$AppDatabase db,
    $ReadingStatusesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingStatusesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingStatusesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingStatusesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> recordName = const Value.absent(),
                Value<String?> bookUrl = const Value.absent(),
                Value<BookReadingStatus?> status = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> lastChapterPromptedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingStatusesCompanion(
                recordName: recordName,
                bookUrl: bookUrl,
                status: status,
                updatedAt: updatedAt,
                lastChapterPromptedAt: lastChapterPromptedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String recordName,
                Value<String?> bookUrl = const Value.absent(),
                Value<BookReadingStatus?> status = const Value.absent(),
                required int updatedAt,
                Value<int?> lastChapterPromptedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingStatusesCompanion.insert(
                recordName: recordName,
                bookUrl: bookUrl,
                status: status,
                updatedAt: updatedAt,
                lastChapterPromptedAt: lastChapterPromptedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingStatusesTable, ReadingStatusRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReadingStatusesTable,
                    ReadingStatusRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingStatusesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingStatusesTable,
      ReadingStatusRow,
      $$ReadingStatusesTableFilterComposer,
      $$ReadingStatusesTableOrderingComposer,
      $$ReadingStatusesTableAnnotationComposer,
      $$ReadingStatusesTableCreateCompanionBuilder,
      $$ReadingStatusesTableUpdateCompanionBuilder,
      (
        ReadingStatusRow,
        BaseReferences<_$AppDatabase, $ReadingStatusesTable, ReadingStatusRow>,
      ),
      ReadingStatusRow,
      PrefetchHooks Function()
    >;
typedef $$RecommendationFeedbackTableCreateCompanionBuilder =
    RecommendationFeedbackCompanion Function({
      required String recordName,
      Value<String?> bookUrl,
      required String bookName,
      Value<String?> author,
      Value<String?> kind,
      required RecommendationFeedbackAction action,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$RecommendationFeedbackTableUpdateCompanionBuilder =
    RecommendationFeedbackCompanion Function({
      Value<String> recordName,
      Value<String?> bookUrl,
      Value<String> bookName,
      Value<String?> author,
      Value<String?> kind,
      Value<RecommendationFeedbackAction> action,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$RecommendationFeedbackTableFilterComposer
    extends Composer<_$AppDatabase, $RecommendationFeedbackTable> {
  $$RecommendationFeedbackTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get recordName => $composableBuilder(
    column: $table.recordName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    RecommendationFeedbackAction,
    RecommendationFeedbackAction,
    String
  >
  get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecommendationFeedbackTableOrderingComposer
    extends Composer<_$AppDatabase, $RecommendationFeedbackTable> {
  $$RecommendationFeedbackTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get recordName => $composableBuilder(
    column: $table.recordName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecommendationFeedbackTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecommendationFeedbackTable> {
  $$RecommendationFeedbackTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get recordName => $composableBuilder(
    column: $table.recordName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bookUrl =>
      $composableBuilder(column: $table.bookUrl, builder: (column) => column);

  GeneratedColumn<String> get bookName =>
      $composableBuilder(column: $table.bookName, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecommendationFeedbackAction, String>
  get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RecommendationFeedbackTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecommendationFeedbackTable,
          RecommendationFeedbackRow,
          $$RecommendationFeedbackTableFilterComposer,
          $$RecommendationFeedbackTableOrderingComposer,
          $$RecommendationFeedbackTableAnnotationComposer,
          $$RecommendationFeedbackTableCreateCompanionBuilder,
          $$RecommendationFeedbackTableUpdateCompanionBuilder,
          (
            RecommendationFeedbackRow,
            BaseReferences<
              _$AppDatabase,
              $RecommendationFeedbackTable,
              RecommendationFeedbackRow
            >,
          ),
          RecommendationFeedbackRow,
          PrefetchHooks Function()
        > {
  $$RecommendationFeedbackTableTableManager(
    _$AppDatabase db,
    $RecommendationFeedbackTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecommendationFeedbackTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$RecommendationFeedbackTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RecommendationFeedbackTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> recordName = const Value.absent(),
                Value<String?> bookUrl = const Value.absent(),
                Value<String> bookName = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<RecommendationFeedbackAction> action =
                    const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecommendationFeedbackCompanion(
                recordName: recordName,
                bookUrl: bookUrl,
                bookName: bookName,
                author: author,
                kind: kind,
                action: action,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String recordName,
                Value<String?> bookUrl = const Value.absent(),
                required String bookName,
                Value<String?> author = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                required RecommendationFeedbackAction action,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => RecommendationFeedbackCompanion.insert(
                recordName: recordName,
                bookUrl: bookUrl,
                bookName: bookName,
                author: author,
                kind: kind,
                action: action,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $RecommendationFeedbackTable,
                    RecommendationFeedbackRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RecommendationFeedbackTable,
                    RecommendationFeedbackRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecommendationFeedbackTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecommendationFeedbackTable,
      RecommendationFeedbackRow,
      $$RecommendationFeedbackTableFilterComposer,
      $$RecommendationFeedbackTableOrderingComposer,
      $$RecommendationFeedbackTableAnnotationComposer,
      $$RecommendationFeedbackTableCreateCompanionBuilder,
      $$RecommendationFeedbackTableUpdateCompanionBuilder,
      (
        RecommendationFeedbackRow,
        BaseReferences<
          _$AppDatabase,
          $RecommendationFeedbackTable,
          RecommendationFeedbackRow
        >,
      ),
      RecommendationFeedbackRow,
      PrefetchHooks Function()
    >;
typedef $$RecommendationRunsTableCreateCompanionBuilder =
    RecommendationRunsCompanion Function({
      required String id,
      required int createdAt,
      required int expiresAt,
      required String profileHash,
      required String profileJson,
      Value<String> seedsJson,
      Value<bool> aiRerankEnabled,
      Value<String?> aiModel,
      Value<String?> aiError,
      Value<int> rowid,
    });
typedef $$RecommendationRunsTableUpdateCompanionBuilder =
    RecommendationRunsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> expiresAt,
      Value<String> profileHash,
      Value<String> profileJson,
      Value<String> seedsJson,
      Value<bool> aiRerankEnabled,
      Value<String?> aiModel,
      Value<String?> aiError,
      Value<int> rowid,
    });

class $$RecommendationRunsTableFilterComposer
    extends Composer<_$AppDatabase, $RecommendationRunsTable> {
  $$RecommendationRunsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profileHash => $composableBuilder(
    column: $table.profileHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profileJson => $composableBuilder(
    column: $table.profileJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seedsJson => $composableBuilder(
    column: $table.seedsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get aiRerankEnabled => $composableBuilder(
    column: $table.aiRerankEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiModel => $composableBuilder(
    column: $table.aiModel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiError => $composableBuilder(
    column: $table.aiError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecommendationRunsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecommendationRunsTable> {
  $$RecommendationRunsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profileHash => $composableBuilder(
    column: $table.profileHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profileJson => $composableBuilder(
    column: $table.profileJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seedsJson => $composableBuilder(
    column: $table.seedsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get aiRerankEnabled => $composableBuilder(
    column: $table.aiRerankEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiModel => $composableBuilder(
    column: $table.aiModel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiError => $composableBuilder(
    column: $table.aiError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecommendationRunsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecommendationRunsTable> {
  $$RecommendationRunsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<String> get profileHash => $composableBuilder(
    column: $table.profileHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get profileJson => $composableBuilder(
    column: $table.profileJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get seedsJson =>
      $composableBuilder(column: $table.seedsJson, builder: (column) => column);

  GeneratedColumn<bool> get aiRerankEnabled => $composableBuilder(
    column: $table.aiRerankEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiModel =>
      $composableBuilder(column: $table.aiModel, builder: (column) => column);

  GeneratedColumn<String> get aiError =>
      $composableBuilder(column: $table.aiError, builder: (column) => column);
}

class $$RecommendationRunsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecommendationRunsTable,
          RecommendationRunRow,
          $$RecommendationRunsTableFilterComposer,
          $$RecommendationRunsTableOrderingComposer,
          $$RecommendationRunsTableAnnotationComposer,
          $$RecommendationRunsTableCreateCompanionBuilder,
          $$RecommendationRunsTableUpdateCompanionBuilder,
          (
            RecommendationRunRow,
            BaseReferences<
              _$AppDatabase,
              $RecommendationRunsTable,
              RecommendationRunRow
            >,
          ),
          RecommendationRunRow,
          PrefetchHooks Function()
        > {
  $$RecommendationRunsTableTableManager(
    _$AppDatabase db,
    $RecommendationRunsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecommendationRunsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecommendationRunsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecommendationRunsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> expiresAt = const Value.absent(),
                Value<String> profileHash = const Value.absent(),
                Value<String> profileJson = const Value.absent(),
                Value<String> seedsJson = const Value.absent(),
                Value<bool> aiRerankEnabled = const Value.absent(),
                Value<String?> aiModel = const Value.absent(),
                Value<String?> aiError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecommendationRunsCompanion(
                id: id,
                createdAt: createdAt,
                expiresAt: expiresAt,
                profileHash: profileHash,
                profileJson: profileJson,
                seedsJson: seedsJson,
                aiRerankEnabled: aiRerankEnabled,
                aiModel: aiModel,
                aiError: aiError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int expiresAt,
                required String profileHash,
                required String profileJson,
                Value<String> seedsJson = const Value.absent(),
                Value<bool> aiRerankEnabled = const Value.absent(),
                Value<String?> aiModel = const Value.absent(),
                Value<String?> aiError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecommendationRunsCompanion.insert(
                id: id,
                createdAt: createdAt,
                expiresAt: expiresAt,
                profileHash: profileHash,
                profileJson: profileJson,
                seedsJson: seedsJson,
                aiRerankEnabled: aiRerankEnabled,
                aiModel: aiModel,
                aiError: aiError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecommendationRunsTable, RecommendationRunRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $RecommendationRunsTable,
                    RecommendationRunRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecommendationRunsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecommendationRunsTable,
      RecommendationRunRow,
      $$RecommendationRunsTableFilterComposer,
      $$RecommendationRunsTableOrderingComposer,
      $$RecommendationRunsTableAnnotationComposer,
      $$RecommendationRunsTableCreateCompanionBuilder,
      $$RecommendationRunsTableUpdateCompanionBuilder,
      (
        RecommendationRunRow,
        BaseReferences<
          _$AppDatabase,
          $RecommendationRunsTable,
          RecommendationRunRow
        >,
      ),
      RecommendationRunRow,
      PrefetchHooks Function()
    >;
typedef $$RecommendationItemsTableCreateCompanionBuilder =
    RecommendationItemsCompanion Function({
      Value<int> id,
      required String runId,
      required String bookKey,
      required String title,
      Value<String?> author,
      Value<String?> kind,
      Value<int> bookType,
      Value<String?> coverUrl,
      Value<String?> intro,
      Value<String?> wordCount,
      required String bookUrl,
      required String origin,
      Value<String?> originName,
      Value<String> originsJson,
      required double score,
      required String reason,
      required String signalsJson,
      required RecommendationProvenance provenance,
      required int rank,
      required int expiresAt,
    });
typedef $$RecommendationItemsTableUpdateCompanionBuilder =
    RecommendationItemsCompanion Function({
      Value<int> id,
      Value<String> runId,
      Value<String> bookKey,
      Value<String> title,
      Value<String?> author,
      Value<String?> kind,
      Value<int> bookType,
      Value<String?> coverUrl,
      Value<String?> intro,
      Value<String?> wordCount,
      Value<String> bookUrl,
      Value<String> origin,
      Value<String?> originName,
      Value<String> originsJson,
      Value<double> score,
      Value<String> reason,
      Value<String> signalsJson,
      Value<RecommendationProvenance> provenance,
      Value<int> rank,
      Value<int> expiresAt,
    });

class $$RecommendationItemsTableFilterComposer
    extends Composer<_$AppDatabase, $RecommendationItemsTable> {
  $$RecommendationItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get runId => $composableBuilder(
    column: $table.runId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookKey => $composableBuilder(
    column: $table.bookKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bookType => $composableBuilder(
    column: $table.bookType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intro => $composableBuilder(
    column: $table.intro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originName => $composableBuilder(
    column: $table.originName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originsJson => $composableBuilder(
    column: $table.originsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get signalsJson => $composableBuilder(
    column: $table.signalsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    RecommendationProvenance,
    RecommendationProvenance,
    String
  >
  get provenance => $composableBuilder(
    column: $table.provenance,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecommendationItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecommendationItemsTable> {
  $$RecommendationItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get runId => $composableBuilder(
    column: $table.runId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookKey => $composableBuilder(
    column: $table.bookKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookType => $composableBuilder(
    column: $table.bookType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intro => $composableBuilder(
    column: $table.intro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originName => $composableBuilder(
    column: $table.originName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originsJson => $composableBuilder(
    column: $table.originsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signalsJson => $composableBuilder(
    column: $table.signalsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provenance => $composableBuilder(
    column: $table.provenance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecommendationItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecommendationItemsTable> {
  $$RecommendationItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get runId =>
      $composableBuilder(column: $table.runId, builder: (column) => column);

  GeneratedColumn<String> get bookKey =>
      $composableBuilder(column: $table.bookKey, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get bookType =>
      $composableBuilder(column: $table.bookType, builder: (column) => column);

  GeneratedColumn<String> get coverUrl =>
      $composableBuilder(column: $table.coverUrl, builder: (column) => column);

  GeneratedColumn<String> get intro =>
      $composableBuilder(column: $table.intro, builder: (column) => column);

  GeneratedColumn<String> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<String> get bookUrl =>
      $composableBuilder(column: $table.bookUrl, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get originName => $composableBuilder(
    column: $table.originName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originsJson => $composableBuilder(
    column: $table.originsJson,
    builder: (column) => column,
  );

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get signalsJson => $composableBuilder(
    column: $table.signalsJson,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<RecommendationProvenance, String>
  get provenance => $composableBuilder(
    column: $table.provenance,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);
}

class $$RecommendationItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecommendationItemsTable,
          RecommendationItemRow,
          $$RecommendationItemsTableFilterComposer,
          $$RecommendationItemsTableOrderingComposer,
          $$RecommendationItemsTableAnnotationComposer,
          $$RecommendationItemsTableCreateCompanionBuilder,
          $$RecommendationItemsTableUpdateCompanionBuilder,
          (
            RecommendationItemRow,
            BaseReferences<
              _$AppDatabase,
              $RecommendationItemsTable,
              RecommendationItemRow
            >,
          ),
          RecommendationItemRow,
          PrefetchHooks Function()
        > {
  $$RecommendationItemsTableTableManager(
    _$AppDatabase db,
    $RecommendationItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecommendationItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecommendationItemsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RecommendationItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> runId = const Value.absent(),
                Value<String> bookKey = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<int> bookType = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<String?> intro = const Value.absent(),
                Value<String?> wordCount = const Value.absent(),
                Value<String> bookUrl = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String?> originName = const Value.absent(),
                Value<String> originsJson = const Value.absent(),
                Value<double> score = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String> signalsJson = const Value.absent(),
                Value<RecommendationProvenance> provenance =
                    const Value.absent(),
                Value<int> rank = const Value.absent(),
                Value<int> expiresAt = const Value.absent(),
              }) => RecommendationItemsCompanion(
                id: id,
                runId: runId,
                bookKey: bookKey,
                title: title,
                author: author,
                kind: kind,
                bookType: bookType,
                coverUrl: coverUrl,
                intro: intro,
                wordCount: wordCount,
                bookUrl: bookUrl,
                origin: origin,
                originName: originName,
                originsJson: originsJson,
                score: score,
                reason: reason,
                signalsJson: signalsJson,
                provenance: provenance,
                rank: rank,
                expiresAt: expiresAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String runId,
                required String bookKey,
                required String title,
                Value<String?> author = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<int> bookType = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<String?> intro = const Value.absent(),
                Value<String?> wordCount = const Value.absent(),
                required String bookUrl,
                required String origin,
                Value<String?> originName = const Value.absent(),
                Value<String> originsJson = const Value.absent(),
                required double score,
                required String reason,
                required String signalsJson,
                required RecommendationProvenance provenance,
                required int rank,
                required int expiresAt,
              }) => RecommendationItemsCompanion.insert(
                id: id,
                runId: runId,
                bookKey: bookKey,
                title: title,
                author: author,
                kind: kind,
                bookType: bookType,
                coverUrl: coverUrl,
                intro: intro,
                wordCount: wordCount,
                bookUrl: bookUrl,
                origin: origin,
                originName: originName,
                originsJson: originsJson,
                score: score,
                reason: reason,
                signalsJson: signalsJson,
                provenance: provenance,
                rank: rank,
                expiresAt: expiresAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecommendationItemsTable, RecommendationItemRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $RecommendationItemsTable,
                    RecommendationItemRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecommendationItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecommendationItemsTable,
      RecommendationItemRow,
      $$RecommendationItemsTableFilterComposer,
      $$RecommendationItemsTableOrderingComposer,
      $$RecommendationItemsTableAnnotationComposer,
      $$RecommendationItemsTableCreateCompanionBuilder,
      $$RecommendationItemsTableUpdateCompanionBuilder,
      (
        RecommendationItemRow,
        BaseReferences<
          _$AppDatabase,
          $RecommendationItemsTable,
          RecommendationItemRow
        >,
      ),
      RecommendationItemRow,
      PrefetchHooks Function()
    >;
typedef $$ChapterQualityEntriesTableCreateCompanionBuilder =
    ChapterQualityEntriesCompanion Function({
      required String origin,
      required String bookUrl,
      required int chapterIndex,
      required String chapterUrl,
      required String contentHash,
      required String kind,
      required String confidence,
      Value<String> flagsJson,
      Value<String> reasonsJson,
      Value<String> metricsJson,
      Value<String> simhash,
      Value<bool> repaired,
      Value<String?> displayedSourceOrigin,
      Value<String?> displayedSourceName,
      Value<String?> displayedChapterUrl,
      Value<int?> displayedChapterIndex,
      Value<String?> originalContentHash,
      Value<String?> originalSourceOrigin,
      Value<String?> originalSourceName,
      required int detectedAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$ChapterQualityEntriesTableUpdateCompanionBuilder =
    ChapterQualityEntriesCompanion Function({
      Value<String> origin,
      Value<String> bookUrl,
      Value<int> chapterIndex,
      Value<String> chapterUrl,
      Value<String> contentHash,
      Value<String> kind,
      Value<String> confidence,
      Value<String> flagsJson,
      Value<String> reasonsJson,
      Value<String> metricsJson,
      Value<String> simhash,
      Value<bool> repaired,
      Value<String?> displayedSourceOrigin,
      Value<String?> displayedSourceName,
      Value<String?> displayedChapterUrl,
      Value<int?> displayedChapterIndex,
      Value<String?> originalContentHash,
      Value<String?> originalSourceOrigin,
      Value<String?> originalSourceName,
      Value<int> detectedAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$ChapterQualityEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ChapterQualityEntriesTable> {
  $$ChapterQualityEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flagsJson => $composableBuilder(
    column: $table.flagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reasonsJson => $composableBuilder(
    column: $table.reasonsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metricsJson => $composableBuilder(
    column: $table.metricsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get simhash => $composableBuilder(
    column: $table.simhash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get repaired => $composableBuilder(
    column: $table.repaired,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayedSourceOrigin => $composableBuilder(
    column: $table.displayedSourceOrigin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayedSourceName => $composableBuilder(
    column: $table.displayedSourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayedChapterUrl => $composableBuilder(
    column: $table.displayedChapterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displayedChapterIndex => $composableBuilder(
    column: $table.displayedChapterIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalContentHash => $composableBuilder(
    column: $table.originalContentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalSourceOrigin => $composableBuilder(
    column: $table.originalSourceOrigin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalSourceName => $composableBuilder(
    column: $table.originalSourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChapterQualityEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChapterQualityEntriesTable> {
  $$ChapterQualityEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flagsJson => $composableBuilder(
    column: $table.flagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reasonsJson => $composableBuilder(
    column: $table.reasonsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metricsJson => $composableBuilder(
    column: $table.metricsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get simhash => $composableBuilder(
    column: $table.simhash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get repaired => $composableBuilder(
    column: $table.repaired,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayedSourceOrigin => $composableBuilder(
    column: $table.displayedSourceOrigin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayedSourceName => $composableBuilder(
    column: $table.displayedSourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayedChapterUrl => $composableBuilder(
    column: $table.displayedChapterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displayedChapterIndex => $composableBuilder(
    column: $table.displayedChapterIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalContentHash => $composableBuilder(
    column: $table.originalContentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalSourceOrigin => $composableBuilder(
    column: $table.originalSourceOrigin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalSourceName => $composableBuilder(
    column: $table.originalSourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChapterQualityEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChapterQualityEntriesTable> {
  $$ChapterQualityEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get bookUrl =>
      $composableBuilder(column: $table.bookUrl, builder: (column) => column);

  GeneratedColumn<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get flagsJson =>
      $composableBuilder(column: $table.flagsJson, builder: (column) => column);

  GeneratedColumn<String> get reasonsJson => $composableBuilder(
    column: $table.reasonsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metricsJson => $composableBuilder(
    column: $table.metricsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get simhash =>
      $composableBuilder(column: $table.simhash, builder: (column) => column);

  GeneratedColumn<bool> get repaired =>
      $composableBuilder(column: $table.repaired, builder: (column) => column);

  GeneratedColumn<String> get displayedSourceOrigin => $composableBuilder(
    column: $table.displayedSourceOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayedSourceName => $composableBuilder(
    column: $table.displayedSourceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayedChapterUrl => $composableBuilder(
    column: $table.displayedChapterUrl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get displayedChapterIndex => $composableBuilder(
    column: $table.displayedChapterIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalContentHash => $composableBuilder(
    column: $table.originalContentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalSourceOrigin => $composableBuilder(
    column: $table.originalSourceOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalSourceName => $composableBuilder(
    column: $table.originalSourceName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ChapterQualityEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChapterQualityEntriesTable,
          ChapterQualityRow,
          $$ChapterQualityEntriesTableFilterComposer,
          $$ChapterQualityEntriesTableOrderingComposer,
          $$ChapterQualityEntriesTableAnnotationComposer,
          $$ChapterQualityEntriesTableCreateCompanionBuilder,
          $$ChapterQualityEntriesTableUpdateCompanionBuilder,
          (
            ChapterQualityRow,
            BaseReferences<
              _$AppDatabase,
              $ChapterQualityEntriesTable,
              ChapterQualityRow
            >,
          ),
          ChapterQualityRow,
          PrefetchHooks Function()
        > {
  $$ChapterQualityEntriesTableTableManager(
    _$AppDatabase db,
    $ChapterQualityEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChapterQualityEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ChapterQualityEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ChapterQualityEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> origin = const Value.absent(),
                Value<String> bookUrl = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<String> chapterUrl = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> confidence = const Value.absent(),
                Value<String> flagsJson = const Value.absent(),
                Value<String> reasonsJson = const Value.absent(),
                Value<String> metricsJson = const Value.absent(),
                Value<String> simhash = const Value.absent(),
                Value<bool> repaired = const Value.absent(),
                Value<String?> displayedSourceOrigin = const Value.absent(),
                Value<String?> displayedSourceName = const Value.absent(),
                Value<String?> displayedChapterUrl = const Value.absent(),
                Value<int?> displayedChapterIndex = const Value.absent(),
                Value<String?> originalContentHash = const Value.absent(),
                Value<String?> originalSourceOrigin = const Value.absent(),
                Value<String?> originalSourceName = const Value.absent(),
                Value<int> detectedAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChapterQualityEntriesCompanion(
                origin: origin,
                bookUrl: bookUrl,
                chapterIndex: chapterIndex,
                chapterUrl: chapterUrl,
                contentHash: contentHash,
                kind: kind,
                confidence: confidence,
                flagsJson: flagsJson,
                reasonsJson: reasonsJson,
                metricsJson: metricsJson,
                simhash: simhash,
                repaired: repaired,
                displayedSourceOrigin: displayedSourceOrigin,
                displayedSourceName: displayedSourceName,
                displayedChapterUrl: displayedChapterUrl,
                displayedChapterIndex: displayedChapterIndex,
                originalContentHash: originalContentHash,
                originalSourceOrigin: originalSourceOrigin,
                originalSourceName: originalSourceName,
                detectedAt: detectedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String origin,
                required String bookUrl,
                required int chapterIndex,
                required String chapterUrl,
                required String contentHash,
                required String kind,
                required String confidence,
                Value<String> flagsJson = const Value.absent(),
                Value<String> reasonsJson = const Value.absent(),
                Value<String> metricsJson = const Value.absent(),
                Value<String> simhash = const Value.absent(),
                Value<bool> repaired = const Value.absent(),
                Value<String?> displayedSourceOrigin = const Value.absent(),
                Value<String?> displayedSourceName = const Value.absent(),
                Value<String?> displayedChapterUrl = const Value.absent(),
                Value<int?> displayedChapterIndex = const Value.absent(),
                Value<String?> originalContentHash = const Value.absent(),
                Value<String?> originalSourceOrigin = const Value.absent(),
                Value<String?> originalSourceName = const Value.absent(),
                required int detectedAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ChapterQualityEntriesCompanion.insert(
                origin: origin,
                bookUrl: bookUrl,
                chapterIndex: chapterIndex,
                chapterUrl: chapterUrl,
                contentHash: contentHash,
                kind: kind,
                confidence: confidence,
                flagsJson: flagsJson,
                reasonsJson: reasonsJson,
                metricsJson: metricsJson,
                simhash: simhash,
                repaired: repaired,
                displayedSourceOrigin: displayedSourceOrigin,
                displayedSourceName: displayedSourceName,
                displayedChapterUrl: displayedChapterUrl,
                displayedChapterIndex: displayedChapterIndex,
                originalContentHash: originalContentHash,
                originalSourceOrigin: originalSourceOrigin,
                originalSourceName: originalSourceName,
                detectedAt: detectedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChapterQualityEntriesTable, ChapterQualityRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ChapterQualityEntriesTable,
                    ChapterQualityRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChapterQualityEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChapterQualityEntriesTable,
      ChapterQualityRow,
      $$ChapterQualityEntriesTableFilterComposer,
      $$ChapterQualityEntriesTableOrderingComposer,
      $$ChapterQualityEntriesTableAnnotationComposer,
      $$ChapterQualityEntriesTableCreateCompanionBuilder,
      $$ChapterQualityEntriesTableUpdateCompanionBuilder,
      (
        ChapterQualityRow,
        BaseReferences<
          _$AppDatabase,
          $ChapterQualityEntriesTable,
          ChapterQualityRow
        >,
      ),
      ChapterQualityRow,
      PrefetchHooks Function()
    >;
typedef $$ChapterContentVersionsTableCreateCompanionBuilder =
    ChapterContentVersionsCompanion Function({
      required String id,
      required String origin,
      required String bookUrl,
      required int chapterIndex,
      required String chapterUrl,
      required String role,
      required String content,
      required String contentHash,
      Value<String?> sourceOrigin,
      Value<String?> sourceName,
      Value<String?> sourceChapterUrl,
      Value<String> metadataJson,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$ChapterContentVersionsTableUpdateCompanionBuilder =
    ChapterContentVersionsCompanion Function({
      Value<String> id,
      Value<String> origin,
      Value<String> bookUrl,
      Value<int> chapterIndex,
      Value<String> chapterUrl,
      Value<String> role,
      Value<String> content,
      Value<String> contentHash,
      Value<String?> sourceOrigin,
      Value<String?> sourceName,
      Value<String?> sourceChapterUrl,
      Value<String> metadataJson,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$ChapterContentVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $ChapterContentVersionsTable> {
  $$ChapterContentVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceOrigin => $composableBuilder(
    column: $table.sourceOrigin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceChapterUrl => $composableBuilder(
    column: $table.sourceChapterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChapterContentVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChapterContentVersionsTable> {
  $$ChapterContentVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceOrigin => $composableBuilder(
    column: $table.sourceOrigin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceChapterUrl => $composableBuilder(
    column: $table.sourceChapterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChapterContentVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChapterContentVersionsTable> {
  $$ChapterContentVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get bookUrl =>
      $composableBuilder(column: $table.bookUrl, builder: (column) => column);

  GeneratedColumn<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceOrigin => $composableBuilder(
    column: $table.sourceOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceChapterUrl => $composableBuilder(
    column: $table.sourceChapterUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ChapterContentVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChapterContentVersionsTable,
          ChapterContentVersionRow,
          $$ChapterContentVersionsTableFilterComposer,
          $$ChapterContentVersionsTableOrderingComposer,
          $$ChapterContentVersionsTableAnnotationComposer,
          $$ChapterContentVersionsTableCreateCompanionBuilder,
          $$ChapterContentVersionsTableUpdateCompanionBuilder,
          (
            ChapterContentVersionRow,
            BaseReferences<
              _$AppDatabase,
              $ChapterContentVersionsTable,
              ChapterContentVersionRow
            >,
          ),
          ChapterContentVersionRow,
          PrefetchHooks Function()
        > {
  $$ChapterContentVersionsTableTableManager(
    _$AppDatabase db,
    $ChapterContentVersionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChapterContentVersionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ChapterContentVersionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ChapterContentVersionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String> bookUrl = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<String> chapterUrl = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<String?> sourceOrigin = const Value.absent(),
                Value<String?> sourceName = const Value.absent(),
                Value<String?> sourceChapterUrl = const Value.absent(),
                Value<String> metadataJson = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChapterContentVersionsCompanion(
                id: id,
                origin: origin,
                bookUrl: bookUrl,
                chapterIndex: chapterIndex,
                chapterUrl: chapterUrl,
                role: role,
                content: content,
                contentHash: contentHash,
                sourceOrigin: sourceOrigin,
                sourceName: sourceName,
                sourceChapterUrl: sourceChapterUrl,
                metadataJson: metadataJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String origin,
                required String bookUrl,
                required int chapterIndex,
                required String chapterUrl,
                required String role,
                required String content,
                required String contentHash,
                Value<String?> sourceOrigin = const Value.absent(),
                Value<String?> sourceName = const Value.absent(),
                Value<String?> sourceChapterUrl = const Value.absent(),
                Value<String> metadataJson = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ChapterContentVersionsCompanion.insert(
                id: id,
                origin: origin,
                bookUrl: bookUrl,
                chapterIndex: chapterIndex,
                chapterUrl: chapterUrl,
                role: role,
                content: content,
                contentHash: contentHash,
                sourceOrigin: sourceOrigin,
                sourceName: sourceName,
                sourceChapterUrl: sourceChapterUrl,
                metadataJson: metadataJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ChapterContentVersionsTable,
                    ChapterContentVersionRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ChapterContentVersionsTable,
                    ChapterContentVersionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChapterContentVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChapterContentVersionsTable,
      ChapterContentVersionRow,
      $$ChapterContentVersionsTableFilterComposer,
      $$ChapterContentVersionsTableOrderingComposer,
      $$ChapterContentVersionsTableAnnotationComposer,
      $$ChapterContentVersionsTableCreateCompanionBuilder,
      $$ChapterContentVersionsTableUpdateCompanionBuilder,
      (
        ChapterContentVersionRow,
        BaseReferences<
          _$AppDatabase,
          $ChapterContentVersionsTable,
          ChapterContentVersionRow
        >,
      ),
      ChapterContentVersionRow,
      PrefetchHooks Function()
    >;
typedef $$ChapterRawSnapshotsTableCreateCompanionBuilder =
    ChapterRawSnapshotsCompanion Function({
      required String id,
      required String origin,
      required String bookUrl,
      required int chapterIndex,
      required String chapterUrl,
      Value<String?> sourceOrigin,
      required String pageUrl,
      required String body,
      Value<String> contentType,
      Value<String> metadataJson,
      required int capturedAt,
      required int expiresAt,
      Value<int> rowid,
    });
typedef $$ChapterRawSnapshotsTableUpdateCompanionBuilder =
    ChapterRawSnapshotsCompanion Function({
      Value<String> id,
      Value<String> origin,
      Value<String> bookUrl,
      Value<int> chapterIndex,
      Value<String> chapterUrl,
      Value<String?> sourceOrigin,
      Value<String> pageUrl,
      Value<String> body,
      Value<String> contentType,
      Value<String> metadataJson,
      Value<int> capturedAt,
      Value<int> expiresAt,
      Value<int> rowid,
    });

class $$ChapterRawSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $ChapterRawSnapshotsTable> {
  $$ChapterRawSnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceOrigin => $composableBuilder(
    column: $table.sourceOrigin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pageUrl => $composableBuilder(
    column: $table.pageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChapterRawSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChapterRawSnapshotsTable> {
  $$ChapterRawSnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceOrigin => $composableBuilder(
    column: $table.sourceOrigin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pageUrl => $composableBuilder(
    column: $table.pageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChapterRawSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChapterRawSnapshotsTable> {
  $$ChapterRawSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get bookUrl =>
      $composableBuilder(column: $table.bookUrl, builder: (column) => column);

  GeneratedColumn<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceOrigin => $composableBuilder(
    column: $table.sourceOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pageUrl =>
      $composableBuilder(column: $table.pageUrl, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);
}

class $$ChapterRawSnapshotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChapterRawSnapshotsTable,
          ChapterRawSnapshotRow,
          $$ChapterRawSnapshotsTableFilterComposer,
          $$ChapterRawSnapshotsTableOrderingComposer,
          $$ChapterRawSnapshotsTableAnnotationComposer,
          $$ChapterRawSnapshotsTableCreateCompanionBuilder,
          $$ChapterRawSnapshotsTableUpdateCompanionBuilder,
          (
            ChapterRawSnapshotRow,
            BaseReferences<
              _$AppDatabase,
              $ChapterRawSnapshotsTable,
              ChapterRawSnapshotRow
            >,
          ),
          ChapterRawSnapshotRow,
          PrefetchHooks Function()
        > {
  $$ChapterRawSnapshotsTableTableManager(
    _$AppDatabase db,
    $ChapterRawSnapshotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChapterRawSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChapterRawSnapshotsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ChapterRawSnapshotsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String> bookUrl = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<String> chapterUrl = const Value.absent(),
                Value<String?> sourceOrigin = const Value.absent(),
                Value<String> pageUrl = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> contentType = const Value.absent(),
                Value<String> metadataJson = const Value.absent(),
                Value<int> capturedAt = const Value.absent(),
                Value<int> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChapterRawSnapshotsCompanion(
                id: id,
                origin: origin,
                bookUrl: bookUrl,
                chapterIndex: chapterIndex,
                chapterUrl: chapterUrl,
                sourceOrigin: sourceOrigin,
                pageUrl: pageUrl,
                body: body,
                contentType: contentType,
                metadataJson: metadataJson,
                capturedAt: capturedAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String origin,
                required String bookUrl,
                required int chapterIndex,
                required String chapterUrl,
                Value<String?> sourceOrigin = const Value.absent(),
                required String pageUrl,
                required String body,
                Value<String> contentType = const Value.absent(),
                Value<String> metadataJson = const Value.absent(),
                required int capturedAt,
                required int expiresAt,
                Value<int> rowid = const Value.absent(),
              }) => ChapterRawSnapshotsCompanion.insert(
                id: id,
                origin: origin,
                bookUrl: bookUrl,
                chapterIndex: chapterIndex,
                chapterUrl: chapterUrl,
                sourceOrigin: sourceOrigin,
                pageUrl: pageUrl,
                body: body,
                contentType: contentType,
                metadataJson: metadataJson,
                capturedAt: capturedAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChapterRawSnapshotsTable, ChapterRawSnapshotRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ChapterRawSnapshotsTable,
                    ChapterRawSnapshotRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChapterRawSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChapterRawSnapshotsTable,
      ChapterRawSnapshotRow,
      $$ChapterRawSnapshotsTableFilterComposer,
      $$ChapterRawSnapshotsTableOrderingComposer,
      $$ChapterRawSnapshotsTableAnnotationComposer,
      $$ChapterRawSnapshotsTableCreateCompanionBuilder,
      $$ChapterRawSnapshotsTableUpdateCompanionBuilder,
      (
        ChapterRawSnapshotRow,
        BaseReferences<
          _$AppDatabase,
          $ChapterRawSnapshotsTable,
          ChapterRawSnapshotRow
        >,
      ),
      ChapterRawSnapshotRow,
      PrefetchHooks Function()
    >;
typedef $$ChapterVerificationCachesTableCreateCompanionBuilder =
    ChapterVerificationCachesCompanion Function({
      required String cacheKey,
      required String bookUrl,
      required int chapterIndex,
      required String resultJson,
      required int checkedAt,
      required int expiresAt,
      Value<int> rowid,
    });
typedef $$ChapterVerificationCachesTableUpdateCompanionBuilder =
    ChapterVerificationCachesCompanion Function({
      Value<String> cacheKey,
      Value<String> bookUrl,
      Value<int> chapterIndex,
      Value<String> resultJson,
      Value<int> checkedAt,
      Value<int> expiresAt,
      Value<int> rowid,
    });

class $$ChapterVerificationCachesTableFilterComposer
    extends Composer<_$AppDatabase, $ChapterVerificationCachesTable> {
  $$ChapterVerificationCachesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChapterVerificationCachesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChapterVerificationCachesTable> {
  $$ChapterVerificationCachesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChapterVerificationCachesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChapterVerificationCachesTable> {
  $$ChapterVerificationCachesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get bookUrl =>
      $composableBuilder(column: $table.bookUrl, builder: (column) => column);

  GeneratedColumn<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => column);

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);
}

class $$ChapterVerificationCachesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChapterVerificationCachesTable,
          ChapterVerificationCacheRow,
          $$ChapterVerificationCachesTableFilterComposer,
          $$ChapterVerificationCachesTableOrderingComposer,
          $$ChapterVerificationCachesTableAnnotationComposer,
          $$ChapterVerificationCachesTableCreateCompanionBuilder,
          $$ChapterVerificationCachesTableUpdateCompanionBuilder,
          (
            ChapterVerificationCacheRow,
            BaseReferences<
              _$AppDatabase,
              $ChapterVerificationCachesTable,
              ChapterVerificationCacheRow
            >,
          ),
          ChapterVerificationCacheRow,
          PrefetchHooks Function()
        > {
  $$ChapterVerificationCachesTableTableManager(
    _$AppDatabase db,
    $ChapterVerificationCachesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChapterVerificationCachesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ChapterVerificationCachesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ChapterVerificationCachesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> cacheKey = const Value.absent(),
                Value<String> bookUrl = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<String> resultJson = const Value.absent(),
                Value<int> checkedAt = const Value.absent(),
                Value<int> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChapterVerificationCachesCompanion(
                cacheKey: cacheKey,
                bookUrl: bookUrl,
                chapterIndex: chapterIndex,
                resultJson: resultJson,
                checkedAt: checkedAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cacheKey,
                required String bookUrl,
                required int chapterIndex,
                required String resultJson,
                required int checkedAt,
                required int expiresAt,
                Value<int> rowid = const Value.absent(),
              }) => ChapterVerificationCachesCompanion.insert(
                cacheKey: cacheKey,
                bookUrl: bookUrl,
                chapterIndex: chapterIndex,
                resultJson: resultJson,
                checkedAt: checkedAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ChapterVerificationCachesTable,
                    ChapterVerificationCacheRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ChapterVerificationCachesTable,
                    ChapterVerificationCacheRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChapterVerificationCachesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChapterVerificationCachesTable,
      ChapterVerificationCacheRow,
      $$ChapterVerificationCachesTableFilterComposer,
      $$ChapterVerificationCachesTableOrderingComposer,
      $$ChapterVerificationCachesTableAnnotationComposer,
      $$ChapterVerificationCachesTableCreateCompanionBuilder,
      $$ChapterVerificationCachesTableUpdateCompanionBuilder,
      (
        ChapterVerificationCacheRow,
        BaseReferences<
          _$AppDatabase,
          $ChapterVerificationCachesTable,
          ChapterVerificationCacheRow
        >,
      ),
      ChapterVerificationCacheRow,
      PrefetchHooks Function()
    >;
typedef $$SourceQualityStatsTableCreateCompanionBuilder =
    SourceQualityStatsCompanion Function({
      required String sourceOrigin,
      Value<String> scopeBookUrl,
      Value<int> mismatchCount,
      Value<int> verifiedCount,
      Value<int?> lastMismatchAt,
      Value<int?> quarantinedUntil,
      Value<String> status,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$SourceQualityStatsTableUpdateCompanionBuilder =
    SourceQualityStatsCompanion Function({
      Value<String> sourceOrigin,
      Value<String> scopeBookUrl,
      Value<int> mismatchCount,
      Value<int> verifiedCount,
      Value<int?> lastMismatchAt,
      Value<int?> quarantinedUntil,
      Value<String> status,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$SourceQualityStatsTableFilterComposer
    extends Composer<_$AppDatabase, $SourceQualityStatsTable> {
  $$SourceQualityStatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceOrigin => $composableBuilder(
    column: $table.sourceOrigin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scopeBookUrl => $composableBuilder(
    column: $table.scopeBookUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mismatchCount => $composableBuilder(
    column: $table.mismatchCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get verifiedCount => $composableBuilder(
    column: $table.verifiedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastMismatchAt => $composableBuilder(
    column: $table.lastMismatchAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quarantinedUntil => $composableBuilder(
    column: $table.quarantinedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SourceQualityStatsTableOrderingComposer
    extends Composer<_$AppDatabase, $SourceQualityStatsTable> {
  $$SourceQualityStatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceOrigin => $composableBuilder(
    column: $table.sourceOrigin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scopeBookUrl => $composableBuilder(
    column: $table.scopeBookUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mismatchCount => $composableBuilder(
    column: $table.mismatchCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get verifiedCount => $composableBuilder(
    column: $table.verifiedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastMismatchAt => $composableBuilder(
    column: $table.lastMismatchAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quarantinedUntil => $composableBuilder(
    column: $table.quarantinedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SourceQualityStatsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SourceQualityStatsTable> {
  $$SourceQualityStatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceOrigin => $composableBuilder(
    column: $table.sourceOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scopeBookUrl => $composableBuilder(
    column: $table.scopeBookUrl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get mismatchCount => $composableBuilder(
    column: $table.mismatchCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get verifiedCount => $composableBuilder(
    column: $table.verifiedCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastMismatchAt => $composableBuilder(
    column: $table.lastMismatchAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quarantinedUntil => $composableBuilder(
    column: $table.quarantinedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SourceQualityStatsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SourceQualityStatsTable,
          SourceQualityStatRow,
          $$SourceQualityStatsTableFilterComposer,
          $$SourceQualityStatsTableOrderingComposer,
          $$SourceQualityStatsTableAnnotationComposer,
          $$SourceQualityStatsTableCreateCompanionBuilder,
          $$SourceQualityStatsTableUpdateCompanionBuilder,
          (
            SourceQualityStatRow,
            BaseReferences<
              _$AppDatabase,
              $SourceQualityStatsTable,
              SourceQualityStatRow
            >,
          ),
          SourceQualityStatRow,
          PrefetchHooks Function()
        > {
  $$SourceQualityStatsTableTableManager(
    _$AppDatabase db,
    $SourceQualityStatsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SourceQualityStatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SourceQualityStatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SourceQualityStatsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> sourceOrigin = const Value.absent(),
                Value<String> scopeBookUrl = const Value.absent(),
                Value<int> mismatchCount = const Value.absent(),
                Value<int> verifiedCount = const Value.absent(),
                Value<int?> lastMismatchAt = const Value.absent(),
                Value<int?> quarantinedUntil = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourceQualityStatsCompanion(
                sourceOrigin: sourceOrigin,
                scopeBookUrl: scopeBookUrl,
                mismatchCount: mismatchCount,
                verifiedCount: verifiedCount,
                lastMismatchAt: lastMismatchAt,
                quarantinedUntil: quarantinedUntil,
                status: status,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceOrigin,
                Value<String> scopeBookUrl = const Value.absent(),
                Value<int> mismatchCount = const Value.absent(),
                Value<int> verifiedCount = const Value.absent(),
                Value<int?> lastMismatchAt = const Value.absent(),
                Value<int?> quarantinedUntil = const Value.absent(),
                Value<String> status = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SourceQualityStatsCompanion.insert(
                sourceOrigin: sourceOrigin,
                scopeBookUrl: scopeBookUrl,
                mismatchCount: mismatchCount,
                verifiedCount: verifiedCount,
                lastMismatchAt: lastMismatchAt,
                quarantinedUntil: quarantinedUntil,
                status: status,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SourceQualityStatsTable, SourceQualityStatRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SourceQualityStatsTable,
                    SourceQualityStatRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SourceQualityStatsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SourceQualityStatsTable,
      SourceQualityStatRow,
      $$SourceQualityStatsTableFilterComposer,
      $$SourceQualityStatsTableOrderingComposer,
      $$SourceQualityStatsTableAnnotationComposer,
      $$SourceQualityStatsTableCreateCompanionBuilder,
      $$SourceQualityStatsTableUpdateCompanionBuilder,
      (
        SourceQualityStatRow,
        BaseReferences<
          _$AppDatabase,
          $SourceQualityStatsTable,
          SourceQualityStatRow
        >,
      ),
      SourceQualityStatRow,
      PrefetchHooks Function()
    >;
typedef $$BookFingerprintsTableCreateCompanionBuilder =
    BookFingerprintsCompanion Function({
      required String origin,
      required String bookUrl,
      required String fingerprintJson,
      Value<int> sampleChapterCount,
      Value<String?> sampleHash,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$BookFingerprintsTableUpdateCompanionBuilder =
    BookFingerprintsCompanion Function({
      Value<String> origin,
      Value<String> bookUrl,
      Value<String> fingerprintJson,
      Value<int> sampleChapterCount,
      Value<String?> sampleHash,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$BookFingerprintsTableFilterComposer
    extends Composer<_$AppDatabase, $BookFingerprintsTable> {
  $$BookFingerprintsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprintJson => $composableBuilder(
    column: $table.fingerprintJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sampleChapterCount => $composableBuilder(
    column: $table.sampleChapterCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sampleHash => $composableBuilder(
    column: $table.sampleHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookFingerprintsTableOrderingComposer
    extends Composer<_$AppDatabase, $BookFingerprintsTable> {
  $$BookFingerprintsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprintJson => $composableBuilder(
    column: $table.fingerprintJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sampleChapterCount => $composableBuilder(
    column: $table.sampleChapterCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sampleHash => $composableBuilder(
    column: $table.sampleHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookFingerprintsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookFingerprintsTable> {
  $$BookFingerprintsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get bookUrl =>
      $composableBuilder(column: $table.bookUrl, builder: (column) => column);

  GeneratedColumn<String> get fingerprintJson => $composableBuilder(
    column: $table.fingerprintJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sampleChapterCount => $composableBuilder(
    column: $table.sampleChapterCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sampleHash => $composableBuilder(
    column: $table.sampleHash,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$BookFingerprintsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookFingerprintsTable,
          BookFingerprintRow,
          $$BookFingerprintsTableFilterComposer,
          $$BookFingerprintsTableOrderingComposer,
          $$BookFingerprintsTableAnnotationComposer,
          $$BookFingerprintsTableCreateCompanionBuilder,
          $$BookFingerprintsTableUpdateCompanionBuilder,
          (
            BookFingerprintRow,
            BaseReferences<
              _$AppDatabase,
              $BookFingerprintsTable,
              BookFingerprintRow
            >,
          ),
          BookFingerprintRow,
          PrefetchHooks Function()
        > {
  $$BookFingerprintsTableTableManager(
    _$AppDatabase db,
    $BookFingerprintsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookFingerprintsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookFingerprintsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookFingerprintsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> origin = const Value.absent(),
                Value<String> bookUrl = const Value.absent(),
                Value<String> fingerprintJson = const Value.absent(),
                Value<int> sampleChapterCount = const Value.absent(),
                Value<String?> sampleHash = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookFingerprintsCompanion(
                origin: origin,
                bookUrl: bookUrl,
                fingerprintJson: fingerprintJson,
                sampleChapterCount: sampleChapterCount,
                sampleHash: sampleHash,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String origin,
                required String bookUrl,
                required String fingerprintJson,
                Value<int> sampleChapterCount = const Value.absent(),
                Value<String?> sampleHash = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => BookFingerprintsCompanion.insert(
                origin: origin,
                bookUrl: bookUrl,
                fingerprintJson: fingerprintJson,
                sampleChapterCount: sampleChapterCount,
                sampleHash: sampleHash,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookFingerprintsTable, BookFingerprintRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $BookFingerprintsTable,
                    BookFingerprintRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookFingerprintsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookFingerprintsTable,
      BookFingerprintRow,
      $$BookFingerprintsTableFilterComposer,
      $$BookFingerprintsTableOrderingComposer,
      $$BookFingerprintsTableAnnotationComposer,
      $$BookFingerprintsTableCreateCompanionBuilder,
      $$BookFingerprintsTableUpdateCompanionBuilder,
      (
        BookFingerprintRow,
        BaseReferences<
          _$AppDatabase,
          $BookFingerprintsTable,
          BookFingerprintRow
        >,
      ),
      BookFingerprintRow,
      PrefetchHooks Function()
    >;
typedef $$BookClassificationsTableCreateCompanionBuilder =
    BookClassificationsCompanion Function({
      required String bookKey,
      Value<String?> categoryId,
      Value<String> tagsJson,
      Value<String> source,
      Value<double?> confidence,
      Value<bool> locked,
      Value<int?> taxonomyVersion,
      Value<int> updatedAt,
      Value<int> rowid,
    });
typedef $$BookClassificationsTableUpdateCompanionBuilder =
    BookClassificationsCompanion Function({
      Value<String> bookKey,
      Value<String?> categoryId,
      Value<String> tagsJson,
      Value<String> source,
      Value<double?> confidence,
      Value<bool> locked,
      Value<int?> taxonomyVersion,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$BookClassificationsTableFilterComposer
    extends Composer<_$AppDatabase, $BookClassificationsTable> {
  $$BookClassificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookKey => $composableBuilder(
    column: $table.bookKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get locked => $composableBuilder(
    column: $table.locked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get taxonomyVersion => $composableBuilder(
    column: $table.taxonomyVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookClassificationsTableOrderingComposer
    extends Composer<_$AppDatabase, $BookClassificationsTable> {
  $$BookClassificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookKey => $composableBuilder(
    column: $table.bookKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get locked => $composableBuilder(
    column: $table.locked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taxonomyVersion => $composableBuilder(
    column: $table.taxonomyVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookClassificationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookClassificationsTable> {
  $$BookClassificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookKey =>
      $composableBuilder(column: $table.bookKey, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get locked =>
      $composableBuilder(column: $table.locked, builder: (column) => column);

  GeneratedColumn<int> get taxonomyVersion => $composableBuilder(
    column: $table.taxonomyVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$BookClassificationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookClassificationsTable,
          BookClassificationRow,
          $$BookClassificationsTableFilterComposer,
          $$BookClassificationsTableOrderingComposer,
          $$BookClassificationsTableAnnotationComposer,
          $$BookClassificationsTableCreateCompanionBuilder,
          $$BookClassificationsTableUpdateCompanionBuilder,
          (
            BookClassificationRow,
            BaseReferences<
              _$AppDatabase,
              $BookClassificationsTable,
              BookClassificationRow
            >,
          ),
          BookClassificationRow,
          PrefetchHooks Function()
        > {
  $$BookClassificationsTableTableManager(
    _$AppDatabase db,
    $BookClassificationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookClassificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookClassificationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BookClassificationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> bookKey = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<double?> confidence = const Value.absent(),
                Value<bool> locked = const Value.absent(),
                Value<int?> taxonomyVersion = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookClassificationsCompanion(
                bookKey: bookKey,
                categoryId: categoryId,
                tagsJson: tagsJson,
                source: source,
                confidence: confidence,
                locked: locked,
                taxonomyVersion: taxonomyVersion,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookKey,
                Value<String?> categoryId = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<double?> confidence = const Value.absent(),
                Value<bool> locked = const Value.absent(),
                Value<int?> taxonomyVersion = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookClassificationsCompanion.insert(
                bookKey: bookKey,
                categoryId: categoryId,
                tagsJson: tagsJson,
                source: source,
                confidence: confidence,
                locked: locked,
                taxonomyVersion: taxonomyVersion,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookClassificationsTable, BookClassificationRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $BookClassificationsTable,
                    BookClassificationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookClassificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookClassificationsTable,
      BookClassificationRow,
      $$BookClassificationsTableFilterComposer,
      $$BookClassificationsTableOrderingComposer,
      $$BookClassificationsTableAnnotationComposer,
      $$BookClassificationsTableCreateCompanionBuilder,
      $$BookClassificationsTableUpdateCompanionBuilder,
      (
        BookClassificationRow,
        BaseReferences<
          _$AppDatabase,
          $BookClassificationsTable,
          BookClassificationRow
        >,
      ),
      BookClassificationRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BooksTableTableManager get books =>
      $$BooksTableTableManager(_db, _db.books);
  $$ChaptersTableTableManager get chapters =>
      $$ChaptersTableTableManager(_db, _db.chapters);
  $$ReaderChapterContentsTableTableManager get readerChapterContents =>
      $$ReaderChapterContentsTableTableManager(_db, _db.readerChapterContents);
  $$BookSourcesTableTableManager get bookSources =>
      $$BookSourcesTableTableManager(_db, _db.bookSources);
  $$BookGroupsTableTableManager get bookGroups =>
      $$BookGroupsTableTableManager(_db, _db.bookGroups);
  $$SearchHistoryTableTableTableManager get searchHistoryTable =>
      $$SearchHistoryTableTableTableManager(_db, _db.searchHistoryTable);
  $$ReplaceRulesTableTableManager get replaceRules =>
      $$ReplaceRulesTableTableManager(_db, _db.replaceRules);
  $$CookiesTableTableManager get cookies =>
      $$CookiesTableTableManager(_db, _db.cookies);
  $$ReadRecordsTableTableManager get readRecords =>
      $$ReadRecordsTableTableManager(_db, _db.readRecords);
  $$ReadDaysTableTableManager get readDays =>
      $$ReadDaysTableTableManager(_db, _db.readDays);
  $$CacheTableTableTableManager get cacheTable =>
      $$CacheTableTableTableManager(_db, _db.cacheTable);
  $$SearchBooksTableTableManager get searchBooks =>
      $$SearchBooksTableTableManager(_db, _db.searchBooks);
  $$DownloadTasksTableTableManager get downloadTasks =>
      $$DownloadTasksTableTableManager(_db, _db.downloadTasks);
  $$SearchKeywordsTableTableManager get searchKeywords =>
      $$SearchKeywordsTableTableManager(_db, _db.searchKeywords);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$HighlightsTableTableManager get highlights =>
      $$HighlightsTableTableManager(_db, _db.highlights);
  $$AiFindRecordsTableTableManager get aiFindRecords =>
      $$AiFindRecordsTableTableManager(_db, _db.aiFindRecords);
  $$ReadingStatusesTableTableManager get readingStatuses =>
      $$ReadingStatusesTableTableManager(_db, _db.readingStatuses);
  $$RecommendationFeedbackTableTableManager get recommendationFeedback =>
      $$RecommendationFeedbackTableTableManager(
        _db,
        _db.recommendationFeedback,
      );
  $$RecommendationRunsTableTableManager get recommendationRuns =>
      $$RecommendationRunsTableTableManager(_db, _db.recommendationRuns);
  $$RecommendationItemsTableTableManager get recommendationItems =>
      $$RecommendationItemsTableTableManager(_db, _db.recommendationItems);
  $$ChapterQualityEntriesTableTableManager get chapterQualityEntries =>
      $$ChapterQualityEntriesTableTableManager(_db, _db.chapterQualityEntries);
  $$ChapterContentVersionsTableTableManager get chapterContentVersions =>
      $$ChapterContentVersionsTableTableManager(
        _db,
        _db.chapterContentVersions,
      );
  $$ChapterRawSnapshotsTableTableManager get chapterRawSnapshots =>
      $$ChapterRawSnapshotsTableTableManager(_db, _db.chapterRawSnapshots);
  $$ChapterVerificationCachesTableTableManager get chapterVerificationCaches =>
      $$ChapterVerificationCachesTableTableManager(
        _db,
        _db.chapterVerificationCaches,
      );
  $$SourceQualityStatsTableTableManager get sourceQualityStats =>
      $$SourceQualityStatsTableTableManager(_db, _db.sourceQualityStats);
  $$BookFingerprintsTableTableManager get bookFingerprints =>
      $$BookFingerprintsTableTableManager(_db, _db.bookFingerprints);
  $$BookClassificationsTableTableManager get bookClassifications =>
      $$BookClassificationsTableTableManager(_db, _db.bookClassifications);
}
