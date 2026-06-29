import 'dart:ffi' as ffi;
import 'dart:typed_data';
import 'package:ffi/ffi.dart';
import 'package:image/image.dart' as img;
import '../providers/processing_provider.dart';
import '../utils/image_utils.dart';

enum NativeColorFormat {
  bgr,
  rgb,
  bgra,
  rgba,
}

enum NativeBlurType {
  none,
  box,
  gaussian,
  bilateral,
}

class NativeService {
  late ffi.DynamicLibrary _library;
  late void Function(
      ffi.Pointer<ffi.Uint8>,
      ffi.Pointer<ffi.Uint8>,
      int,
      int,
      int,
      int,
      int,
      double,
      double,
      int,
      double,
      int,
      int) _applyFiltersAndNoise;
  late void Function(
      ffi.Pointer<ffi.Uint8>,
      ffi.Pointer<ffi.Uint8>,
      int,
      int,
      int,
      int,
      int,
      int,
      double,
      double,
      double,
      int) _detectAndFilterContours;

  NativeService() {
    _initializeLibrary();
  }

  void _initializeLibrary() {
    try {
      _library = ffi.DynamicLibrary.open('libnative_opencv.so');
      _applyFiltersAndNoise = _library.lookupFunction<
          ffi.Void Function(
              ffi.Pointer<ffi.Uint8>,
              ffi.Pointer<ffi.Uint8>,
              ffi.Int32,
              ffi.Int32,
              ffi.Int32,
              ffi.Int32,
              ffi.Int32,
              ffi.Double,
              ffi.Double,
              ffi.Uint8,
              ffi.Double,
              ffi.Int32,
              ffi.Int32),
          void Function(
              ffi.Pointer<ffi.Uint8>,
              ffi.Pointer<ffi.Uint8>,
              int,
              int,
              int,
              int,
              int,
              double,
              double,
              int,
              double,
              int,
              int)>('apply_filters_and_noise');

      _detectAndFilterContours = _library.lookupFunction<
          ffi.Void Function(
              ffi.Pointer<ffi.Uint8>,
              ffi.Pointer<ffi.Uint8>,
              ffi.Int32,
              ffi.Int32,
              ffi.Int32,
              ffi.Int32,
              ffi.Int32,
              ffi.Int32,
              ffi.Double,
              ffi.Double,
              ffi.Double,
              ffi.Int32),
          void Function(
              ffi.Pointer<ffi.Uint8>,
              ffi.Pointer<ffi.Uint8>,
              int,
              int,
              int,
              int,
              int,
              int,
              double,
              double,
              double,
              int)>('detect_and_filter_contours');
    } catch (e) {
      throw Exception('Ошибка при инициализации нативной библиотеки: $e');
    }
  }

  Future<img.Image> applyFilters(
    img.Image source,
    FilterParams params,
  ) async {
    final width = source.width;
    final height = source.height;

    final rgbaData = _imageToRgbaBytes(source);
    final expectedLength = width * height * 4;

    if (rgbaData.length != expectedLength) {
      throw Exception(
          'Ошибка конвертации изображения: неверная длина буфера');
    }

    final srcPtr = malloc.allocate<ffi.Uint8>(expectedLength);
    final dstPtr = malloc.allocate<ffi.Uint8>(expectedLength);

    try {
      srcPtr.asTypedList(expectedLength).setAll(0, rgbaData);

      _applyFiltersAndNoise(
        srcPtr,
        dstPtr,
        width,
        height,
        NativeColorFormat.rgba.index,
        params.blurType,
        params.blurKernelSize,
        params.contrast,
        params.brightness,
        params.addNoise ? 1 : 0,
        params.noiseStdDev,
        params.morphRadius,
        params.morphIterations,
      );

      final resultBytes = dstPtr.asTypedList(expectedLength);
      return _rgbaBytesToImage(resultBytes, width, height);
    } finally {
      malloc.free(srcPtr);
      malloc.free(dstPtr);
    }
  }

  Future<img.Image> detectContours(
    img.Image source,
    ContourParams params,
  ) async {
    final width = source.width;
    final height = source.height;

    final rgbaData = _imageToRgbaBytes(source);
    final expectedLength = width * height * 4;

    if (rgbaData.length != expectedLength) {
      throw Exception(
          'Ошибка конвертации изображения: неверная длина буфера');
    }

    final srcPtr = malloc.allocate<ffi.Uint8>(expectedLength);
    final dstPtr = malloc.allocate<ffi.Uint8>(expectedLength);

    try {
      srcPtr.asTypedList(expectedLength).setAll(0, rgbaData);

      _detectAndFilterContours(
        srcPtr,
        dstPtr,
        width,
        height,
        NativeColorFormat.rgba.index,
        params.cannyThreshold1,
        params.cannyThreshold2,
        params.adaptiveBlockSize,
        params.adaptiveC,
        params.minContourArea,
        params.maxContourArea,
        params.drawThickness,
      );

      final resultBytes = dstPtr.asTypedList(expectedLength);
      return _rgbaBytesToImage(resultBytes, width, height);
    } finally {
      malloc.free(srcPtr);
      malloc.free(dstPtr);
    }
  }

  Uint8List _imageToRgbaBytes(img.Image image) {
    final bytes = Uint8List(image.width * image.height * 4);
    int offset = 0;

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixelSafe(x, y);
        final r = ImageUtils.getRedFromPixel(pixel);
        final g = ImageUtils.getGreenFromPixel(pixel);
        final b = ImageUtils.getBlueFromPixel(pixel);
        final a = ImageUtils.getAlphaFromPixel(pixel);

        bytes[offset++] = r;
        bytes[offset++] = g;
        bytes[offset++] = b;
        bytes[offset++] = a;
      }
    }

    return bytes;
  }

  img.Image _rgbaBytesToImage(
    Uint8List bytes,
    int width,
    int height,
  ) {
    final image = img.Image(width: width, height: height);
    int offset = 0;

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final r = bytes[offset++];
        final g = bytes[offset++];
        final b = bytes[offset++];
        final a = bytes[offset++];

        image.setPixelRgba(x, y, r, g, b, a);
      }
    }

    return image;
  }
}
