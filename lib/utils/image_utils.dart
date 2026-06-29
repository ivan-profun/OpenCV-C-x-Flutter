import 'package:image/image.dart' as img;
import 'dart:typed_data';

/// Утилиты для работы с изображениями
class ImageUtils {
  /// Извлекает канал красного из пикселя
  static int getRedFromPixel(img.Color pixel) => pixel.r.toInt();

  /// Извлекает канал зелёного из пикселя
  static int getGreenFromPixel(img.Color pixel) => pixel.g.toInt();

  /// Извлекает канал синего из пикселя
  static int getBlueFromPixel(img.Color pixel) => pixel.b.toInt();

  /// Извлекает канал альфа из пикселя
  static int getAlphaFromPixel(img.Color pixel) => pixel.a.toInt();
  /// Конвертирует CameraImage в img.Image
  /// (примерная реализация для использования с camera plugin)
  static img.Image cameraImageToImage({
    required int width,
    required int height,
    required Uint8List nv21Bytes,
  }) {
    return img.Image(width: width, height: height);
  }

  /// Масштабирует изображение с сохранением пропорций
  static img.Image scaleImage(
    img.Image source, {
    required int maxWidth,
    required int maxHeight,
  }) {
    final aspectRatio = source.width / source.height;

    int newWidth = maxWidth;
    int newHeight = (maxWidth / aspectRatio).toInt();

    if (newHeight > maxHeight) {
      newHeight = maxHeight;
      newWidth = (maxHeight * aspectRatio).toInt();
    }

    return img.copyResize(
      source,
      width: newWidth,
      height: newHeight,
      interpolation: img.Interpolation.linear,
    );
  }

  /// Кропит изображение к квадрату
  static img.Image cropToSquare(img.Image source) {
    final size = source.width < source.height ? source.width : source.height;
    final x = (source.width - size) ~/ 2;
    final y = (source.height - size) ~/ 2;

    return img.copyCrop(
      source,
      x: x,
      y: y,
      width: size,
      height: size,
    );
  }

  /// Ротирует изображение на 90 градусов
  static img.Image rotateImage(img.Image source, {required int degrees}) {
    if (degrees == 90) {
      return img.copyRotate(source, angle: 90);
    } else if (degrees == 180) {
      return img.copyRotate(source, angle: 180);
    } else if (degrees == 270) {
      return img.copyRotate(source, angle: 270);
    }
    return source;
  }

  /// Конвертирует изображение в оттенки серого
  static img.Image toGrayscale(img.Image source) {
    return img.grayscale(source);
  }

  /// Применяет вертикальное зеркалирование
  static img.Image flipVertical(img.Image source) {
    return img.flipVertical(source);
  }

  /// Применяет горизонтальное зеркалирование
  static img.Image flipHorizontal(img.Image source) {
    return img.flipHorizontal(source);
  }

  /// Получает размер изображения в килобайтах
  static double getImageSizeKb(img.Image image) {
    return (image.width * image.height * 4) / 1024.0;
  }

  /// Создаёт копию изображения
  static img.Image copyImage(img.Image source) {
    return img.Image.from(source);
  }

  /// Берёт гистограмму по каналам
  static Map<String, List<int>> getHistogram(img.Image image) {
    final histR = List<int>.filled(256, 0);
    final histG = List<int>.filled(256, 0);
    final histB = List<int>.filled(256, 0);

    for (int i = 0; i < image.length; i++) {
      final pixel = image.getPixel(i % image.width, i ~/ image.width);
      histR[getRedFromPixel(pixel)]++;
      histG[getGreenFromPixel(pixel)]++;
      histB[getBlueFromPixel(pixel)]++;
    }

    return {
      'red': histR,
      'green': histG,
      'blue': histB,
    };
  }
}
