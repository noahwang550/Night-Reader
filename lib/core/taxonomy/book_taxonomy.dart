import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../chinese/chinese_utils.dart';

/// 分類樹的一個節點；與 `shared/taxonomy/book_taxonomy.json` 及 PC 服務共用。
///
/// PC 的 JSON 用巢狀 `children`；載入時攤平成帶 `parentId`、`path`、`depth`
/// 的清單。分類值統一用完整路徑（例如 `玄幻/东方玄幻`），與 PC README 一致。
class TaxonomyCategory {
  const TaxonomyCategory({
    required this.id,
    required this.parentId,
    required this.name,
    required this.aliases,
    required this.mediaType,
    required this.sort,
    required this.path,
    required this.depth,
  });

  final String id;
  final String? parentId;
  final String name;
  final List<String> aliases;
  final String mediaType;
  final int sort;

  /// 完整分類路徑，也是夜讀儲存/同步/篩選用的分類值。
  final String path;
  final int depth;

  String get value => path;

  factory TaxonomyCategory.fromJson(
    Map<String, dynamic> json, {
    String? parentId,
    String? path,
    int depth = 0,
  }) {
    final rawAliases = json['aliases'];
    final name = (json['name'] ?? '').toString();
    final computedPath = path ?? name;
    return TaxonomyCategory(
      id: (json['id'] ?? '').toString(),
      parentId:
          parentId ??
          ((json['parentId'] as String?)?.trim().isEmpty == true
              ? null
              : (json['parentId'] as String?)?.trim()),
      name: name,
      aliases: rawAliases is List
          ? rawAliases
                .map((item) => item.toString().trim())
                .where((item) => item.isNotEmpty)
                .toList(growable: false)
          : [if (name.isNotEmpty) name],
      mediaType: (json['mediaType'] ?? 'novel').toString(),
      sort: switch (json['sort']) {
        int value => value,
        num value => value.toInt(),
        _ => 0,
      },
      path: computedPath,
      depth: depth,
    );
  }
}

/// 分類標籤；PC 的 JSON 是扁平字串，載入後 id 與 name 都是該名稱。
class TaxonomyTag {
  const TaxonomyTag({
    required this.id,
    required this.name,
    required this.aliases,
    required this.categoryId,
    required this.sort,
  });

  final String id;
  final String name;
  final List<String> aliases;
  final String? categoryId;
  final int sort;

  factory TaxonomyTag.fromJson(Map<String, dynamic> json, {int index = 0}) {
    final rawAliases = json['aliases'];
    final name = (json['name'] ?? '').toString();
    return TaxonomyTag(
      id: (json['id'] ?? name).toString(),
      name: name,
      aliases: rawAliases is List
          ? rawAliases
                .map((item) => item.toString().trim())
                .where((item) => item.isNotEmpty)
                .toList(growable: false)
          : [if (name.isNotEmpty) name],
      categoryId: (json['categoryId'] as String?)?.trim().isEmpty == true
          ? null
          : (json['categoryId'] as String?)?.trim(),
      sort: switch (json['sort']) {
        int value => value,
        num value => value.toInt(),
        _ => index * 10,
      },
    );
  }
}

/// 共用規則：keywords 命中時歸到 category（完整路徑）並附加 tags。
class TaxonomyRule {
  const TaxonomyRule({
    required this.id,
    required this.category,
    required this.keywords,
    required this.tags,
  });

  final String id;
  final String category;
  final List<String> keywords;
  final List<String> tags;

  factory TaxonomyRule.fromJson(Map<String, dynamic> json) {
    List<String> stringList(Object? raw) => raw is List
        ? raw
              .map((item) => item.toString().trim())
              .where((item) => item.isNotEmpty)
              .toList(growable: false)
        : const [];
    return TaxonomyRule(
      id: (json['id'] ?? '').toString(),
      category: (json['category'] ?? '').toString().trim(),
      keywords: stringList(json['keywords']),
      tags: stringList(json['tags']),
    );
  }
}

/// 詳細分類樹、標籤、規則與狀態關鍵詞。App 與 PC 讀同一份 JSON。
class BookTaxonomy {
  BookTaxonomy({
    required this.version,
    required this.categories,
    required this.tags,
    this.rules = const [],
    this.statusKeywords = const {},
  }) : _byPath = {for (final c in categories) c.path: c},
       _byId = {for (final c in categories) c.id: c},
       _tagByName = {for (final t in tags) normalizeTaxonomyText(t.name): t},
       _tagById = {for (final t in tags) t.id: t},
       _childrenByParent = _buildChildren(categories),
       _termToCategories = _buildCategoryTerms(categories),
       _termToTags = _buildTagTerms(tags);

  static const String assetPath = 'shared/taxonomy/book_taxonomy.json';

  static BookTaxonomy empty() =>
      BookTaxonomy(version: 0, categories: const [], tags: const []);

  static BookTaxonomy? _cached;

  /// 讀共享分類表；解碼後留在記憶體，不跨 zone 共用未完成的 Future。
  static Future<BookTaxonomy> load() async {
    final cached = _cached;
    if (cached != null) return cached;
    final raw = await rootBundle.loadString(assetPath);
    return _cached = BookTaxonomy.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  static void clearCache() => _cached = null;

  final int version;
  final List<TaxonomyCategory> categories;
  final List<TaxonomyTag> tags;
  final List<TaxonomyRule> rules;
  final Map<String, List<String>> statusKeywords;
  final Map<String, TaxonomyCategory> _byPath;
  final Map<String, TaxonomyCategory> _byId;
  final Map<String, TaxonomyTag> _tagByName;
  final Map<String, TaxonomyTag> _tagById;
  final Map<String, List<TaxonomyCategory>> _childrenByParent;
  final Map<String, List<String>> _termToCategories;
  final Map<String, List<String>> _termToTags;

  /// 相容兩種格式：PC 的巢狀 `children`，以及舊測試用的扁平 `parentId`。
  factory BookTaxonomy.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> listOf(Object? raw) => raw is List
        ? raw.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList()
        : const [];

    final rawCategories = listOf(json['categories']);
    final categories = <TaxonomyCategory>[];
    final nested = rawCategories.any((c) => c['children'] is List);

    if (nested) {
      void walk(
        List<Map<String, dynamic>> nodes, {
        String? parentId,
        String? parentPath,
        int depth = 0,
      }) {
        for (var i = 0; i < nodes.length; i++) {
          final node = nodes[i];
          final name = (node['name'] ?? '').toString();
          if (name.isEmpty) continue;
          final path = parentPath == null ? name : '$parentPath/$name';
          final category = TaxonomyCategory.fromJson(
            node,
            parentId: parentId,
            path: path,
            depth: depth,
          );
          categories.add(
            TaxonomyCategory(
              id: category.id.isEmpty ? path : category.id,
              parentId: parentId,
              name: category.name,
              aliases: category.aliases,
              mediaType: category.mediaType,
              sort: switch (node['sort']) {
                int value => value,
                num value => value.toInt(),
                _ => i * 10,
              },
              path: path,
              depth: depth,
            ),
          );
          walk(
            listOf(node['children']),
            parentId: category.id.isEmpty ? path : category.id,
            parentPath: path,
            depth: depth + 1,
          );
        }
      }

      walk(rawCategories);
    } else {
      final rawById = <String, Map<String, dynamic>>{};
      for (final node in rawCategories) {
        final id = (node['id'] ?? '').toString();
        if (id.isNotEmpty) rawById[id] = node;
      }
      String pathOf(Map<String, dynamic> node, Set<String> seen) {
        final id = (node['id'] ?? '').toString();
        final name = (node['name'] ?? '').toString();
        final parentId = (node['parentId'] as String?)?.trim();
        if (parentId == null ||
            parentId.isEmpty ||
            !rawById.containsKey(parentId)) {
          return name;
        }
        if (!seen.add(id)) return name;
        return '${pathOf(rawById[parentId]!, seen)}/$name';
      }

      for (final node in rawCategories) {
        final name = (node['name'] ?? '').toString();
        if (name.isEmpty) continue;
        final parentId = (node['parentId'] as String?)?.trim();
        final path = pathOf(node, {});
        final category = TaxonomyCategory.fromJson(
          node,
          parentId: parentId == null || parentId.isEmpty ? null : parentId,
          path: path,
          depth: '/'.allMatches(path).length,
        );
        categories.add(category);
      }
    }

    final rawTags = json['tags'];
    final tags = <TaxonomyTag>[];
    if (rawTags is List) {
      for (var i = 0; i < rawTags.length; i++) {
        final raw = rawTags[i];
        if (raw is String) {
          final name = raw.trim();
          if (name.isEmpty) continue;
          tags.add(
            TaxonomyTag(
              id: name,
              name: name,
              aliases: [name],
              categoryId: null,
              sort: i * 10,
            ),
          );
        } else if (raw is Map) {
          final tag = TaxonomyTag.fromJson(
            Map<String, dynamic>.from(raw),
            index: i,
          );
          if (tag.name.isNotEmpty) tags.add(tag);
        }
      }
    }

    final rules = listOf(json['rules'])
        .map(TaxonomyRule.fromJson)
        .where((rule) => rule.category.isNotEmpty)
        .toList(growable: false);

    final statusKeywords = <String, List<String>>{};
    final rawStatus = json['status_keywords'];
    if (rawStatus is Map) {
      for (final entry in rawStatus.entries) {
        final raw = entry.value;
        if (raw is List) {
          statusKeywords[entry.key.toString()] = raw
              .map((item) => item.toString().trim())
              .where((item) => item.isNotEmpty)
              .toList(growable: false);
        }
      }
    }

    final version = switch (json['version']) {
      int value => value,
      num value => value.toInt(),
      String value => int.tryParse(value) ?? 0,
      _ => 0,
    };
    return BookTaxonomy(
      version: version,
      categories: categories,
      tags: tags,
      rules: rules,
      statusKeywords: statusKeywords,
    );
  }

  static Map<String, List<TaxonomyCategory>> _buildChildren(
    List<TaxonomyCategory> categories,
  ) {
    final out = <String, List<TaxonomyCategory>>{};
    for (final category in categories) {
      final parent = category.parentId;
      if (parent == null) continue;
      out.putIfAbsent(parent, () => []).add(category);
    }
    for (final children in out.values) {
      children.sort(
        (a, b) => a.sort != b.sort
            ? a.sort.compareTo(b.sort)
            : a.name.compareTo(b.name),
      );
    }
    return out;
  }

  static Map<String, List<String>> _buildCategoryTerms(
    List<TaxonomyCategory> categories,
  ) {
    final out = <String, List<String>>{};
    void add(String term, String value) {
      final key = normalizeTaxonomyText(term);
      if (key.isEmpty) return;
      final values = out.putIfAbsent(key, () => []);
      if (!values.contains(value)) values.add(value);
    }

    for (final category in categories) {
      add(category.path, category.path);
      add(category.id, category.path);
      add(category.name, category.path);
      for (final alias in category.aliases) {
        add(alias, category.path);
      }
    }
    return out;
  }

  static Map<String, List<String>> _buildTagTerms(List<TaxonomyTag> tags) {
    final out = <String, List<String>>{};
    void add(String term, String value) {
      final key = normalizeTaxonomyText(term);
      if (key.isEmpty) return;
      final values = out.putIfAbsent(key, () => []);
      if (!values.contains(value)) values.add(value);
    }

    for (final tag in tags) {
      add(tag.id, tag.name);
      add(tag.name, tag.name);
      for (final alias in tag.aliases) {
        add(alias, tag.name);
      }
    }
    return out;
  }

  List<TaxonomyCategory> roots() =>
      categories.where((c) => c.parentId == null).toList()..sort(
        (a, b) => a.sort != b.sort
            ? a.sort.compareTo(b.sort)
            : a.name.compareTo(b.name),
      );

  /// [parent] 可以是分類 id、完整路徑或 null（一級分類）。
  List<TaxonomyCategory> childrenOf(String? parent) {
    if (parent == null) return roots();
    final category = categoryById(parent);
    return _childrenByParent[category?.id ?? parent] ?? const [];
  }

  /// 用 id 或完整路徑找分類；重複 id 時取第一個（正式資料用路徑為主鍵）。
  TaxonomyCategory? categoryById(String? idOrPath) {
    if (idOrPath == null) return null;
    final exact = _byPath[idOrPath] ?? _byId[idOrPath];
    if (exact != null) return exact;
    final normalized = normalizeTaxonomyText(idOrPath);
    for (final category in categories) {
      if (normalizeTaxonomyText(category.path) == normalized ||
          normalizeTaxonomyText(category.id) == normalized ||
          normalizeTaxonomyText(category.name) == normalized) {
        return category;
      }
    }
    return null;
  }

  TaxonomyTag? tagById(String? id) {
    if (id == null) return null;
    return _tagById[id] ?? _tagByName[normalizeTaxonomyText(id)];
  }

  TaxonomyTag? tagByNameOrAlias(String value) {
    final resolved = resolveTagToken(value);
    return resolved == null ? null : tagById(resolved);
  }

  /// 正規化分類值（完整路徑）；認不出來時丟回原字串讓舊資料仍可顯示。
  String? resolveCategoryValue(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return categoryById(raw.trim())?.path;
  }

  /// 這個分類與所有子孫分類的完整路徑；用來做上層分類的篩選。
  List<String> categoryAndDescendantIds(String idOrPath) {
    final category = categoryById(idOrPath);
    final rootPath = category?.path ?? idOrPath;
    final out = <String>[rootPath];
    void walk(String current) {
      final parent = categoryById(current);
      for (final child
          in _childrenByParent[parent?.id ?? current] ??
              _childrenByParent[parent?.path ?? current] ??
              const <TaxonomyCategory>[]) {
        out.add(child.path);
        walk(child.path);
      }
    }

    walk(rootPath);
    return out;
  }

  /// 從根到這個分類的名稱路徑，例如 `['玄幻', '东方玄幻']`。
  List<String> categoryPathNames(String? idOrPath) {
    final category = categoryById(idOrPath);
    if (category == null) {
      if (idOrPath == null || !idOrPath.contains('/')) return const [];
      return idOrPath
          .split('/')
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty)
          .toList(growable: false);
    }
    final names = <String>[];
    var current = category;
    var guard = 0;
    while (guard++ < 16) {
      names.insert(0, current.name);
      final parentId = current.parentId;
      if (parentId == null) break;
      final parent = _byId[parentId];
      if (parent == null) break;
      current = parent;
    }
    return names;
  }

  /// 把輸入詞解析成完整分類路徑。
  String? resolveCategoryToken(String raw) {
    final key = normalizeTaxonomyText(raw);
    if (key.isEmpty) return null;
    final values = _termToCategories[key];
    if (values == null || values.isEmpty) return null;
    if (values.length == 1) return values.first;
    return (values.toList()..sort((a, b) {
          final depth = depthOf(b).compareTo(depthOf(a));
          if (depth != 0) return depth;
          return a.compareTo(b);
        }))
        .first;
  }

  /// 把輸入詞解析成標籤名稱；PC 檔案的標籤本身就是顯示字串。
  String? resolveTagToken(String raw) {
    final key = normalizeTaxonomyText(raw);
    if (key.isEmpty) return null;
    return _termToTags[key]?.firstOrNull;
  }

  Iterable<MapEntry<String, List<String>>> get categoryTermEntries =>
      _termToCategories.entries;

  Iterable<MapEntry<String, List<String>>> get tagTermEntries =>
      _termToTags.entries;

  int depthOf(String? idOrPath) => categoryById(idOrPath)?.depth ?? 0;

  String categoryPathOf(TaxonomyCategory category) => category.path;
}

/// 分類比對用的正規化：轉簡體（字典已載入時）、去空白與常見分隔符、轉小寫。
String normalizeTaxonomyText(String value) {
  var text = value.trim();
  if (text.isEmpty) return '';
  if (ChineseUtils.isInitialized) {
    text = ChineseUtils.t2s(text);
  } else {
    text = _fallbackT2s(text);
  }
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    if (_taxonomySeparators.hasMatch(char)) continue;
    buffer.write(char.toLowerCase());
  }
  return buffer.toString();
}

final RegExp _taxonomySeparators = RegExp(
  r'''[\s\u3000,，、。｜|/／·•:：;；\-—_()（）\[\]【】《》<>"“”'‘’!?！？]''',
);

const Map<String, String> _t2s = {
  '俠': '侠',
  '歷': '历',
  '懸': '悬',
  '遊': '游',
  '戲': '戏',
  '體': '体',
  '軍': '军',
  '諸': '诸',
  '輕': '轻',
  '說': '说',
  '劍': '剑',
  '東': '东',
  '異': '异',
  '陸': '陆',
  '戰': '战',
  '國': '国',
  '現': '现',
  '時': '时',
  '機': '机',
  '裝': '装',
  '網': '网',
  '電': '电',
  '競': '竞',
  '籃': '篮',
  '龍': '龙',
  '傳': '传',
  '靈': '灵',
  '醫': '医',
  '娛': '娱',
  '樂': '乐',
  '綜': '综',
  '戀': '恋',
  '愛': '爱',
  '雙': '双',
  '強': '强',
  '師': '师',
  '團': '团',
  '寵': '宠',
  '復': '复',
  '馬': '马',
  '鬥': '斗',
  '藝': '艺',
  '術': '术',
  '鑑': '鉴',
  '寶': '宝',
  '賽': '赛',
  '車': '车',
  '謎': '谜',
  '偵': '侦',
  '驚': '惊',
  '盜': '盗',
  '規': '规',
  '則': '则',
  '詭': '诡',
  '變': '变',
  '種': '种',
  '產': '产',
  '業': '业',
  '鄉': '乡',
  '實': '实',
  '紀': '纪',
  '錄': '录',
  '動': '动',
  '韓': '韩',
  '華': '华',
  '風': '风',
  '雲': '云',
  '陰': '阴',
  '陽': '阳',
  '後': '后',
  '宮': '宫',
  '總': '总',
  '煉': '炼',
  '陣': '阵',
  '門': '门',
  '虛': '虚',
  '無': '无',
  '極': '极',
  '築': '筑',
  '爭': '争',
  '亞': '亚',
  '歐': '欧',
  '視': '视',
  '頻': '频',
  '眾': '众',
  '轉': '转',
  '長': '长',
  '間': '间',
  '諜': '谍',
  '鬧': '闹',
  '熱': '热',
  '鬆': '松',
  '權': '权',
  '謀': '谋',
  '廢': '废',
  '級': '级',
  '簽': '签',
  '穩': '稳',
  '殘': '残',
  '療': '疗',
  '癒': '愈',
  '劇': '剧',
  '淚': '泪',
  '園': '园',
  '營': '营',
  '屍': '尸',
  '喪': '丧',
  '養': '养',
  '藥': '药',
  '龐': '庞',
  '際': '际',
  '學': '学',
  '農': '农',
  '隨': '随',
  '筆': '笔',
  '書': '书',
  '發': '发',
  '樓': '楼',
  '圓': '圆',
  '場': '场',
  '統': '统',
  '處': '处',
  '號': '号',
  '職': '职',
  '談': '谈',
  '讀': '读',
  '寫': '写',
  '購': '购',
  '買': '买',
  '賣': '卖',
  '錢': '钱',
  '銀': '银',
  '鐵': '铁',
  '鋼': '钢',
  '飛': '飞',
  '鳥': '鸟',
  '魚': '鱼',
  '蟲': '虫',
  '獸': '兽',
  '貓': '猫',
  '歲': '岁',
  '萬': '万',
  '億': '亿',
  '與': '与',
  '為': '为',
  '對': '对',
  '於': '于',
  '開': '开',
  '關': '关',
  '這': '这',
  '個': '个',
  '們': '们',
  '來': '来',
  '給': '给',
  '讓': '让',
  '從': '从',
  '還': '还',
  '過': '过',
  '進': '进',
  '遠': '远',
  '內': '内',
  '裡': '里',
  '裏': '里',
  '頭': '头',
  '臉': '脸',
  '聲': '声',
  '語': '语',
  '詞': '词',
  '詩': '诗',
  '畫': '画',
  '圖': '图',
  '槍': '枪',
  '彈': '弹',
  '鎧': '铠',
  '艦': '舰',
  '館': '馆',
  '層': '层',
  '燈': '灯',
  '霧': '雾',
  '週': '周',
};

String _fallbackT2s(String text) {
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_t2s[char] ?? char);
  }
  return buffer.toString();
}
