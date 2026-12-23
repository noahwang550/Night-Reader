import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:night_reader/core/diagnostics/app_log_service.dart';
import 'package:night_reader/core/storage/source_cover_loader.dart';

/// 書源的網路封面（[SourceCoverLoader]）：照書的書源 [origin] 抓 [url]。
@immutable
class SourceCoverImage extends ImageProvider<SourceCoverImage> {
  const SourceCoverImage(this.url, this.origin);

  final String url;
  final String origin;

  @override
  Future<SourceCoverImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<SourceCoverImage>(this);

  @override
  ImageStreamCompleter loadImage(
    SourceCoverImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(
    codec: _load(decode),
    scale: 1,
    debugLabel: url,
  );

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    final bytes = await SourceCoverLoader.load(url, origin);
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      return await decode(buffer).timeout(SourceCoverLoader.fetchTimeout);
    } on TimeoutException {
      final uri = Uri.tryParse(url);
      final host = uri?.host ?? '';
      AppLog.w(
        '封面解碼逾時（${SourceCoverLoader.fetchTimeout.inSeconds} 秒）：'
        'host=${host.isEmpty ? '無' : host}',
      );
      rethrow;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is SourceCoverImage && other.url == url && other.origin == origin;

  @override
  int get hashCode => Object.hash(url, origin);
}
