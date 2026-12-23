import 'dart:async';

import 'package:flutter/material.dart';

import 'package:night_reader/core/recommendation/recommendation_settings.dart';
import 'package:night_reader/shared/widgets/lists/grouped_list.dart';
import 'package:night_reader/shared/widgets/popups/app_dialogs.dart';
import 'package:night_reader/shared/widgets/skeleton/grouped_list_skeleton.dart';

/// AI 重排的開關：預設關；每次開啟都要先明確同意會送出哪些資料。
class RecommendationAiRerankTile extends StatefulWidget
    implements GroupedSkeletonItem {
  const RecommendationAiRerankTile({super.key, this.settings});

  final RecommendationSettings? settings;

  @override
  GroupedItemShape skeletonShape(
    BuildContext context, {
    required double width,
  }) => GroupedSwitchRow(
    title: '推薦 AI 重排',
    value: false,
    onChanged: (_) {},
  ).skeletonShape(context, width: width);

  @override
  State<RecommendationAiRerankTile> createState() =>
      _RecommendationAiRerankTileState();
}

class _RecommendationAiRerankTileState
    extends State<RecommendationAiRerankTile> {
  late final RecommendationSettings _settings =
      widget.settings ?? RecommendationSettings();
  bool _enabled = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final value = await _settings.aiRerankEnabled();
    if (!mounted) return;
    setState(() {
      _enabled = value;
      _loaded = true;
    });
  }

  Future<void> _onChanged(bool value) async {
    if (!value) {
      await _settings.setAiRerank(enabled: false, consent: false);
      if (!mounted) return;
      setState(() => _enabled = false);
      return;
    }
    final agreed = await showAppAlert<bool>(
      context: context,
      title: '開啟 AI 重排？',
      message:
          '開啟後，重新整理推薦時會請你設定的 AI 服務排序候選書。'
          '送出的是精簡閱讀偏好（作者、題材、關鍵詞與權重、讀了幾本）'
          '和最多 20 本候選書的書名、作者、題材、短簡介與書源數。'
          '不會送完整閱讀歷史、章節正文、Cookie、書源金鑰或登入資料；'
          'AI 只能重排清單裡的候選，不能新增書。之後可在這裡隨時關閉。',
      actions: const [
        AppAlertAction(label: '取消', value: false),
        AppAlertAction(label: '同意並開啟', value: true, isDefault: true),
      ],
    );
    final allow = agreed == true;
    await _settings.setAiRerank(enabled: allow, consent: allow);
    if (!mounted) return;
    setState(() => _enabled = allow);
  }

  @override
  Widget build(BuildContext context) {
    return GroupedSwitchRow(
      title: '推薦 AI 重排',
      value: _enabled,
      enabled: _loaded,
      onChanged: (value) => unawaited(_onChanged(value)),
    );
  }
}
