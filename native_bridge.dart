import 'dart:ffi' as ffi;
import 'dart:typed_data';
import 'package:ffi/ffi.dart';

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

class NativeBridge {
  NativeBridge._(this._library)
      : _applyFiltersAndNoise = _library.lookupFunction<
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
                int)>(
          'apply_filters_and_noise'),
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
                int)>(
          'detect_and_filter_contours');

  final ffi.DynamicLibrary _library;
  final void Function(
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
  final void Function(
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

  static NativeBridge open([String libraryName = 'libnative_opencv.so']) {
    final library = ffi.DynamicLibrary.open(libraryName);
    return NativeBridge._(library);
  }

  Uint8List applyFiltersAndNoise(
    Uint8List src,
    int width,
    int height, {
    NativeColorFormat format = NativeColorFormat.rgba,
    NativeBlurType blurType = NativeBlurType.none,
    int blurKernelSize = 3,
    double contrast = 1.0,
    double brightness = 0.0,
    bool addNoise = false,
    double noiseStdDev = 10.0,
    int morphRadius = 0,
    int morphIterations = 1,
  }) {
    final int channels = _channelsForFormat(format);
    final int expectedLength = width * height * channels;
    if (src.length != expectedLength) {
      throw ArgumentError('Source buffer length does not match width*height*channels.');
    }

    final srcPtr = malloc.allocate<ffi.Uint8>(expectedLength);
    final dstPtr = malloc.allocate<ffi.Uint8>(expectedLength);

    try {
      final srcBytes = srcPtr.asTypedList(expectedLength);
      srcBytes.setAll(0, src);

      _applyFiltersAndNoise(
        srcPtr,
        dstPtr,
        width,
        height,
        format.index,
        blurType.index,
        blurKernelSize,
        contrast,
        brightness,
        addNoise ? 1 : 0,
        noiseStdDev,
        morphRadius,
        morphIterations,
      );

      return Uint8List.fromList(dstPtr.asTypedList(expectedLength));
    } finally {
      malloc.free(srcPtr);
      malloc.free(dstPtr);
    }
  }

  Uint8List detectAndFilterContours(
    Uint8List src,
    int width,
    int height, {
    NativeColorFormat format = NativeColorFormat.rgba,
    int cannyThreshold1 = 50,
    int cannyThreshold2 = 150,
    int adaptiveBlockSize = 11,
    double adaptiveC = 2.0,
    double minContourArea = 100.0,
    double maxContourArea = 0.0,
    int drawThickness = 2,
  }) {
    final int channels = _channelsForFormat(format);
    final int expectedLength = width * height * channels;
    if (src.length != expectedLength) {
      throw ArgumentError('Source buffer length does not match width*height*channels.');
    }

    final srcPtr = malloc.allocate<ffi.Uint8>(expectedLength);
    final dstPtr = malloc.allocate<ffi.Uint8>(expectedLength);

    try {
      final srcBytes = srcPtr.asTypedList(expectedLength);
      srcBytes.setAll(0, src);

      _detectAndFilterContours(
        srcPtr,
        dstPtr,
        width,
        height,
        format.index,
        cannyThreshold1,
        cannyThreshold2,
        adaptiveBlockSize,
        adaptiveC,
        minContourArea,
        maxContourArea,
        drawThickness,
      );

      return Uint8List.fromList(dstPtr.asTypedList(expectedLength));
    } finally {
      malloc.free(srcPtr);
      malloc.free(dstPtr);
    }
  }

  static int _channelsForFormat(NativeColorFormat format) {
    switch (format) {
      case NativeColorFormat.bgr:
      case NativeColorFormat.rgb:
        return 3;
      case NativeColorFormat.bgra:
      case NativeColorFormat.rgba:
        return 4;
    }
  }
}
