import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import '../services/native_service.dart';

class FilterParams {
  double contrast;
  double brightness;
  int blurType; // 0=none, 1=box, 2=gaussian, 3=bilateral
  int blurKernelSize;
  bool addNoise;
  double noiseStdDev;
  int morphRadius;
  int morphIterations;

  FilterParams({
    this.contrast = 1.0,
    this.brightness = 0.0,
    this.blurType = 0,
    this.blurKernelSize = 3,
    this.addNoise = false,
    this.noiseStdDev = 10.0,
    this.morphRadius = 0,
    this.morphIterations = 1,
  });

  FilterParams copy() => FilterParams(
        contrast: contrast,
        brightness: brightness,
        blurType: blurType,
        blurKernelSize: blurKernelSize,
        addNoise: addNoise,
        noiseStdDev: noiseStdDev,
        morphRadius: morphRadius,
        morphIterations: morphIterations,
      );
}

class ContourParams {
  int cannyThreshold1;
  int cannyThreshold2;
  int adaptiveBlockSize;
  double adaptiveC;
  double minContourArea;
  double maxContourArea;
  int drawThickness;

  ContourParams({
    this.cannyThreshold1 = 50,
    this.cannyThreshold2 = 150,
    this.adaptiveBlockSize = 11,
    this.adaptiveC = 2.0,
    this.minContourArea = 100.0,
    this.maxContourArea = 0.0,
    this.drawThickness = 2,
  });

  ContourParams copy() => ContourParams(
        cannyThreshold1: cannyThreshold1,
        cannyThreshold2: cannyThreshold2,
        adaptiveBlockSize: adaptiveBlockSize,
        adaptiveC: adaptiveC,
        minContourArea: minContourArea,
        maxContourArea: maxContourArea,
        drawThickness: drawThickness,
      );
}

class ProcessingProvider extends ChangeNotifier {
  img.Image? _originalImage;
  img.Image? _processedImage;
  FilterParams _filterParams = FilterParams();
  ContourParams _contourParams = ContourParams();
  bool _isProcessing = false;
  String _errorMessage = '';

  final NativeService _nativeService = NativeService();

  img.Image? get originalImage => _originalImage;
  img.Image? get processedImage => _processedImage;
  FilterParams get filterParams => _filterParams;
  ContourParams get contourParams => _contourParams;
  bool get isProcessing => _isProcessing;
  String get errorMessage => _errorMessage;

  void setOriginalImage(img.Image image) {
    _originalImage = image;
    _processedImage = null;
    _errorMessage = '';
    notifyListeners();
  }

  void updateFilterParams(FilterParams params) {
    _filterParams = params.copy();
    notifyListeners();
  }

  void updateContourParams(ContourParams params) {
    _contourParams = params.copy();
    notifyListeners();
  }

  Future<void> applyFilters() async {
    if (_originalImage == null) {
      _errorMessage = 'Пожалуйста, загрузите изображение сначала';
      notifyListeners();
      return;
    }

    _isProcessing = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _processedImage = await _nativeService.applyFilters(
        _originalImage!,
        _filterParams,
      );
    } catch (e) {
      _errorMessage = 'Ошибка при обработке: $e';
      _processedImage = null;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<void> detectContours() async {
    if (_originalImage == null) {
      _errorMessage = 'Пожалуйста, загрузите изображение сначала';
      notifyListeners();
      return;
    }

    _isProcessing = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _processedImage = await _nativeService.detectContours(
        _originalImage!,
        _contourParams,
      );
    } catch (e) {
      _errorMessage = 'Ошибка при детектировании контуров: $e';
      _processedImage = null;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  void resetProcessing() {
    _processedImage = null;
    _errorMessage = '';
    notifyListeners();
  }
}
