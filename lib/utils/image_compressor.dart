import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Compresses a picked image for upload. Web keeps the browser-provided bytes;
/// native platforms use the existing JPEG compressor.
Future<Uint8List?> compressImage(XFile file) async {
  if (kIsWeb) return file.readAsBytes();

  final dir = await getTemporaryDirectory();
  final targetPath = p.join(
    dir.path,
    'compressed_${DateTime.now().millisecondsSinceEpoch}.jpg',
  );
  final result = await FlutterImageCompress.compressAndGetFile(
    file.path,
    targetPath,
    quality: 60,
    minWidth: 1280,
    minHeight: 1280,
    format: CompressFormat.jpeg,
    keepExif: false,
  );
  return result?.readAsBytes();
}
