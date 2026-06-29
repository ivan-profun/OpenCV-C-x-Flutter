import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

class ImagePreviewWidget extends StatelessWidget {
  final img.Image? originalImage;
  final img.Image? processedImage;
  final bool isProcessing;

  const ImagePreviewWidget({
    Key? key,
    required this.originalImage,
    required this.processedImage,
    required this.isProcessing,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Предпросмотр',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Stack(
              children: [
                if (processedImage != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: SizedBox(
                      width: double.infinity,
                      height: 300,
                      child: _buildImageWidget(processedImage!),
                    ),
                  )
                else if (originalImage != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: SizedBox(
                      width: double.infinity,
                      height: 300,
                      child: _buildImageWidget(originalImage!),
                    ),
                  ),
                if (isProcessing)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(0, 0, 0, 0.3),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Размер: ${originalImage?.width ?? 0}x${originalImage?.height ?? 0}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              if (processedImage != null)
                const Text(
                  '✓ Обработано',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImageWidget(img.Image image) {
    try {
      final pngBytes = Uint8List.fromList(img.encodePng(image));

      return Image.memory(
        pngBytes,
        fit: BoxFit.contain,
      );
    } catch (e) {
      return Container(
        color: Colors.grey.shade200,
        child: Center(
          child: Text('Ошибка отображения: $e'),
        ),
      );
    }
  }
}
