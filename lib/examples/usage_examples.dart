/// Примеры использования Flutter приложения для обработки изображений

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import '../providers/processing_provider.dart';
import '../services/native_service.dart';
import '../utils/image_utils.dart';
import '../constants/app_constants.dart';

/// Пример 1: Базовая обработка фильтров
example1_BasicFilters() async {
  final imagePicker = ImagePicker();
  final pickedFile = await imagePicker.pickImage(source: ImageSource.gallery);

  if (pickedFile != null) {
    final bytes = await pickedFile.readAsBytes();
    final image = img.decodeImage(bytes);

    if (image != null) {
      final nativeService = NativeService();
      
      // Применение фильтра с высоким контрастом
      final result = await nativeService.applyFilters(
        image,
        FilterParams(
          contrast: 1.5,
          brightness: 10.0,
          blurType: 0,
          morphRadius: 0,
        ),
      );

      print('Изображение обработано: ${result.width}x${result.height}');
    }
  }
}

/// Пример 2: Последовательная обработка (pipeline)
example2_ProcessingPipeline() async {
  final imagePicker = ImagePicker();
  final pickedFile = await imagePicker.pickImage(source: ImageSource.gallery);

  if (pickedFile != null) {
    final bytes = await pickedFile.readAsBytes();
    var image = img.decodeImage(bytes);

    if (image != null) {
      final nativeService = NativeService();

      // Шаг 1: Масштабирование
      image = ImageUtils.scaleImage(
        image,
        maxWidth: 800,
        maxHeight: 800,
      );

      // Шаг 2: Применение размытия
      var blurred = await nativeService.applyFilters(
        image,
        FilterParams(
          blurType: 2, // Gaussian
          blurKernelSize: 5,
        ),
      );

      // Шаг 3: Детектирование контуров
      var contours = await nativeService.detectContours(
        blurred,
        ContourParams(
          cannyThreshold1: 50,
          cannyThreshold2: 150,
          minContourArea: 100.0,
        ),
      );

      print('Pipeline завершён, размер: ${contours.width}x${contours.height}');
    }
  }
}

/// Пример 3: Использование пресетов
example3_UsingPresets(ProcessingProvider provider, img.Image image) async {
  // Применение предустановки "Высокий контраст"
  final preset = PresetFilters.highContrast;
  
  final params = FilterParams(
    contrast: (preset['contrast'] as num?)?.toDouble() ?? 1.0,
    brightness: (preset['brightness'] as num?)?.toDouble() ?? 0.0,
    blurType: (preset['blurType'] as num?)?.toInt() ?? 0,
  );

  provider.updateFilterParams(params);
  provider.setOriginalImage(image);
  await provider.applyFilters();

  print('Пресет применён');
}

/// Пример 4: Работа с гистограммой
example4_Histogram(img.Image image) {
  final histogram = ImageUtils.getHistogram(image);
  
  print('Гистограмма красного канала: min=${histogram['red']!.first}, max=${histogram['red']!.last}');
  print('Гистограмма зелёного канала: min=${histogram['green']!.first}, max=${histogram['green']!.last}');
  print('Гистограмма синего канала: min=${histogram['blue']!.first}, max=${histogram['blue']!.last}');
}

/// Пример 5: Кроп и ротация перед обработкой
example5_CropAndRotate() async {
  final imagePicker = ImagePicker();
  final pickedFile = await imagePicker.pickImage(source: ImageSource.gallery);

  if (pickedFile != null) {
    final bytes = await pickedFile.readAsBytes();
    var image = img.decodeImage(bytes);

    if (image != null) {
      // Кроп к квадрату
      image = ImageUtils.cropToSquare(image);
      
      // Ротация на 90 градусов
      image = ImageUtils.rotateImage(image, degrees: 90);
      
      // Масштабирование до 512x512
      image = ImageUtils.scaleImage(
        image,
        maxWidth: 512,
        maxHeight: 512,
      );

      print('Подготовленное изображение: ${image.width}x${image.height}');
    }
  }
}

/// Пример 6: Детектирование конкретных объектов
example6_ObjectDetection() async {
  final imagePicker = ImagePicker();
  final pickedFile = await imagePicker.pickImage(source: ImageSource.gallery);

  if (pickedFile != null) {
    final bytes = await pickedFile.readAsBytes();
    final image = img.decodeImage(bytes);

    if (image != null) {
      final nativeService = NativeService();

      // Детектирование больших контуров (например, лица)
      final result = await nativeService.detectContours(
        image,
        ContourParams(
          cannyThreshold1: 50,
          cannyThreshold2: 150,
          minContourArea: 5000.0, // Минимум 5000 пикселей
          maxContourArea: 100000.0, // Максимум 100000 пикселей
          adaptiveBlockSize: 15,
          drawThickness: 3,
        ),
      );

      print('Обнаружены объекты');
    }
  }
}

/// Пример 7: Оптимизированная обработка для мобильного устройства
example7_MobileOptimized() async {
  final imagePicker = ImagePicker();
  final pickedFile = await imagePicker.pickImage(
    source: ImageSource.camera,
    maxWidth: 1280,
    maxHeight: 720,
  );

  if (pickedFile != null) {
    final bytes = await pickedFile.readAsBytes();
    var image = img.decodeImage(bytes);

    if (image != null) {
      // Оптимизация для мобильного устройства
      if (image.width > 800) {
        image = ImageUtils.scaleImage(
          image,
          maxWidth: 800,
          maxHeight: 600,
        );
      }

      print('Размер для обработки: ${ImageUtils.getImageSizeKb(image).toStringAsFixed(2)} KB');

      final nativeService = NativeService();
      
      // Быстрая обработка
      final result = await nativeService.applyFilters(
        image,
        FilterParams(
          blurType: 1, // Box blur быстрее
          blurKernelSize: 3,
          morphRadius: 0, // Без морфологии для скорости
        ),
      );

      print('Обработка завершена');
    }
  }
}

/// Пример 8: Обработка серии изображений
example8_BatchProcessing() async {
  final imagePicker = ImagePicker();
  final results = await imagePicker.pickMultipleMedia();

  if (results.isNotEmpty) {
    final nativeService = NativeService();
    
    for (var pickedFile in results) {
      if (pickedFile.path.endsWith('.jpg') || pickedFile.path.endsWith('.png')) {
        final bytes = await pickedFile.readAsBytes();
        final image = img.decodeImage(bytes);

        if (image != null) {
          final processed = await nativeService.applyFilters(
            image,
            FilterParams(
              contrast: 1.2,
              brightness: 5.0,
            ),
          );

          print('Обработано: ${pickedFile.path}');
        }
      }
    }
  }
}

/// Пример 9: Сравнение различных параметров
example9_CompareParameters() async {
  final imagePicker = ImagePicker();
  final pickedFile = await imagePicker.pickImage(source: ImageSource.gallery);

  if (pickedFile != null) {
    final bytes = await pickedFile.readAsBytes();
    final image = img.decodeImage(bytes);

    if (image != null) {
      final nativeService = NativeService();

      // Сравнение разных уровней размытия
      final blurLevels = [1, 3, 5, 7, 9];

      for (int kernel in blurLevels) {
        final result = await nativeService.applyFilters(
          image,
          FilterParams(
            blurType: 2, // Gaussian
            blurKernelSize: kernel,
          ),
        );

        print('Обработано с ядром $kernel');
      }
    }
  }
}

/// Пример 10: Ошибки и обработка исключений
example10_ErrorHandling() async {
  try {
    final imagePicker = ImagePicker();
    final pickedFile = await imagePicker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        throw Exception('Не удалось декодировать изображение');
      }

      if (image.width > 4096 || image.height > 4096) {
        throw Exception('Изображение слишком большое');
      }

      final nativeService = NativeService();
      final result = await nativeService.applyFilters(
        image,
        FilterParams(),
      );

      if (result.width == 0 || result.height == 0) {
        throw Exception('Ошибка обработки: результат пустой');
      }

      print('Успешно обработано');
    }
  } catch (e) {
    print('Ошибка: $e');
  }
}
