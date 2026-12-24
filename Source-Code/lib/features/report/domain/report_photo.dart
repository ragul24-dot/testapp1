import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// Represents a validated and compressed photo attached to a Findora report.
@immutable
class ReportPhoto {
  const ReportPhoto({
    required this.id,
    required this.fileName,
    required this.mimeType,
    required this.originalBytes,
    required this.compressedBytes,
    this.bytes,
  });

  final String id;
  final String fileName;
  final String mimeType;
  final int originalBytes;
  final int compressedBytes;
  final Uint8List? bytes;

  int get compressionSavedPercent {
    if (originalBytes <= 0 || compressedBytes >= originalBytes) return 0;
    return (((originalBytes - compressedBytes) / originalBytes) * 100).round();
  }

  String get formattedOriginalSize => formatByteSize(originalBytes);
  String get formattedCompressedSize => formatByteSize(compressedBytes);

  static String formatByteSize(int byteCount) {
    if (byteCount < 1024) return '$byteCount B';
    if (byteCount < 1024 * 1024) {
      return '${(byteCount / 1024).toStringAsFixed(0)} KB';
    }
    return '${(byteCount / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
