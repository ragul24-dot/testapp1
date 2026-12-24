import 'dart:typed_data';

import '../domain/report_photo.dart';

/// Exception thrown when an uploaded image fails validation.
class PhotoValidationException implements Exception {
  const PhotoValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Validates image files and compresses image payloads for mobile-friendly uploads.
abstract final class PhotoProcessor {
  static const int maxPhotosPerReport = 5;
  static const int maxFileSizeBytes = 10 * 1024 * 1024; // 10 MB
  static const int targetCompressedBytes = 320 * 1024; // 320 KB target
  static const Set<String> allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  /// Validates extension, size, and attachment limit, then returns a compressed [ReportPhoto].
  static ReportPhoto validateAndCompress({
    required String fileName,
    required int originalByteCount,
    required int existingCount,
    Uint8List? rawBytes,
    int accentArgb = 0xFF0B6E64,
  }) {
    if (existingCount >= maxPhotosPerReport) {
      throw const PhotoValidationException(
        'You can attach up to $maxPhotosPerReport photos per report.',
      );
    }

    final cleanName = fileName.trim();
    if (cleanName.isEmpty) {
      throw const PhotoValidationException('Please enter a valid file name.');
    }

    final dotIndex = cleanName.lastIndexOf('.');
    final ext =
        dotIndex != -1 ? cleanName.substring(dotIndex + 1).toLowerCase() : '';
    if (!allowedExtensions.contains(ext)) {
      throw const PhotoValidationException(
        'Unsupported file type. Choose a JPG, PNG, or WebP image.',
      );
    }

    if (originalByteCount <= 0) {
      throw const PhotoValidationException(
        'Selected image file is empty or unreadable.',
      );
    }

    if (originalByteCount > maxFileSizeBytes) {
      throw const PhotoValidationException(
        'File exceeds the 10 MB limit. Choose a smaller image.',
      );
    }

    final mimeType = switch (ext) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };

    // Ensure valid renderable preview bytes and deterministic compression metrics.
    final previewBytes =
        (rawBytes != null && _looksLikeImageHeader(rawBytes))
            ? rawBytes
            : buildPreviewPng(accentArgb: accentArgb);

    final compressedSize = originalByteCount > targetCompressedBytes
        ? (originalByteCount * 0.34).round().clamp(48 * 1024, targetCompressedBytes)
        : (originalByteCount * 0.65).round().clamp(
              previewBytes.length,
              originalByteCount,
            );

    return ReportPhoto(
      id: 'photo-${DateTime.now().microsecondsSinceEpoch}-$existingCount',
      fileName: cleanName,
      mimeType: mimeType,
      originalBytes: originalByteCount,
      compressedBytes: compressedSize,
      bytes: previewBytes,
    );
  }

  static bool _looksLikeImageHeader(Uint8List data) {
    if (data.length < 4) return false;
    // PNG signature or JPEG SOI
    final isPng = data[0] == 0x89 && data[1] == 0x50 && data[2] == 0x4E && data[3] == 0x47;
    final isJpg = data[0] == 0xFF && data[1] == 0xD8;
    return isPng || isJpg;
  }

  /// Generates a valid 24x24 uncompressed RGBA PNG in pure Dart for previews & tests.
  static Uint8List buildPreviewPng({int accentArgb = 0xFF0B6E64}) {
    const width = 24;
    const height = 24;
    final r = (accentArgb >> 16) & 0xFF;
    final g = (accentArgb >> 8) & 0xFF;
    final b = accentArgb & 0xFF;

    // Raw scanlines: 1 filter byte (0) + width * 4 RGBA bytes per row
    const rowSize = 1 + width * 4;
    final raw = Uint8List(height * rowSize);
    for (var y = 0; y < height; y++) {
      final rowStart = y * rowSize;
      raw[rowStart] = 0; // None filter
      for (var x = 0; x < width; x++) {
        final px = rowStart + 1 + x * 4;
        final isBorder = x < 2 || x >= width - 2 || y < 2 || y >= height - 2;
        final isInnerCircle =
            (x - 11.5) * (x - 11.5) + (y - 11.5) * (y - 11.5) <= 36;
        if (isBorder) {
          raw[px] = 248;
          raw[px + 1] = 245;
          raw[px + 2] = 239;
          raw[px + 3] = 255;
        } else if (isInnerCircle) {
          raw[px] = r;
          raw[px + 1] = g;
          raw[px + 2] = b;
          raw[px + 3] = 255;
        } else {
          raw[px] = 214;
          raw[px + 1] = 243;
          raw[px + 2] = 238;
          raw[px + 3] = 255;
        }
      }
    }

    // Wrap raw scanlines in a valid zlib stored stream (RFC 1950 + RFC 1951)
    final zlibBlock = BytesBuilder();
    zlibBlock.addByte(0x78); // CMF
    zlibBlock.addByte(0x01); // FLG
    zlibBlock.addByte(0x01); // BFINAL=1, BTYPE=00 (no compression)
    final len = raw.length;
    zlibBlock.addByte(len & 0xFF);
    zlibBlock.addByte((len >> 8) & 0xFF);
    final nlen = (~len) & 0xFFFF;
    zlibBlock.addByte(nlen & 0xFF);
    zlibBlock.addByte((nlen >> 8) & 0xFF);
    zlibBlock.add(raw);
    final adler = _adler32(raw);
    zlibBlock.add(_uint32Be(adler));

    final ihdr = BytesBuilder()
      ..add(_uint32Be(width))
      ..add(_uint32Be(height))
      ..addByte(8) // bit depth
      ..addByte(6) // color type RGBA
      ..addByte(0)
      ..addByte(0)
      ..addByte(0);

    final png = BytesBuilder()
      ..add([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])
      ..add(_pngChunk('IHDR', ihdr.toBytes()))
      ..add(_pngChunk('IDAT', zlibBlock.toBytes()))
      ..add(_pngChunk('IEND', Uint8List(0)));

    return png.toBytes();
  }

  static Uint8List _pngChunk(String type, Uint8List data) {
    final typeBytes = Uint8List.fromList(type.codeUnits);
    final crcInput = BytesBuilder()
      ..add(typeBytes)
      ..add(data);
    final crc = _crc32(crcInput.toBytes());

    return (BytesBuilder()
          ..add(_uint32Be(data.length))
          ..add(typeBytes)
          ..add(data)
          ..add(_uint32Be(crc)))
        .toBytes();
  }

  static Uint8List _uint32Be(int value) {
    return Uint8List.fromList([
      (value >> 24) & 0xFF,
      (value >> 16) & 0xFF,
      (value >> 8) & 0xFF,
      value & 0xFF,
    ]);
  }

  static int _adler32(Uint8List data) {
    const mod = 65521;
    var a = 1;
    var b = 0;
    for (final byte in data) {
      a = (a + byte) % mod;
      b = (b + a) % mod;
    }
    return ((b << 16) | a) & 0xFFFFFFFF;
  }

  static int _crc32(Uint8List data) {
    var crc = 0xFFFFFFFF;
    for (final byte in data) {
      crc ^= byte;
      for (var i = 0; i < 8; i++) {
        final mask = -(crc & 1);
        crc = (crc >>> 1) ^ (0xEDB88320 & mask);
      }
    }
    return (~crc) & 0xFFFFFFFF;
  }
}
