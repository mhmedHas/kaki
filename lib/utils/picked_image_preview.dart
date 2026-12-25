import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class PickedImagePreview extends StatelessWidget {
  const PickedImagePreview({super.key, required this.image, this.fit = BoxFit.cover});

  final XFile image;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
        future: image.readAsBytes(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return Image.memory(snapshot.data!, fit: fit);
        },
      );
}
