import 'package:flutter/material.dart';

/// Предопределённые наборы параметров для быстрого начала
class PresetFilters {
  /// Увеличение контрастности
  static const highContrast = {
    'contrast': 1.5,
    'brightness': 0.0,
    'blurType': 0,
  };

  /// Яркое изображение
  static const bright = {
    'contrast': 1.0,
    'brightness': 30.0,
    'blurType': 0,
  };

  /// Тёмное изображение
  static const dark = {
    'contrast': 1.2,
    'brightness': -30.0,
    'blurType': 0,
  };

  /// Размытость
  static const blurred = {
    'contrast': 1.0,
    'brightness': 0.0,
    'blurType': 2, // Gaussian
    'blurKernelSize': 15,
  };

  /// Мягкое размытие (Bilateral)
  static const smooth = {
    'contrast': 1.0,
    'brightness': 0.0,
    'blurType': 3, // Bilateral
    'blurKernelSize': 9,
  };

  /// Классический чёрно-белый с контрастом
  static const classicBW = {
    'contrast': 1.8,
    'brightness': -10.0,
    'blurType': 0,
  };

  /// Экспресс-контуры (для быстрого анализа)
  static const quickContours = {
    'cannyThreshold1': 30,
    'cannyThreshold2': 100,
    'adaptiveBlockSize': 11,
    'adaptiveC': 2.0,
    'minContourArea': 50.0,
    'maxContourArea': 0.0,
    'drawThickness': 2,
  };

  /// Точные контуры (для деталей)
  static const preciseContours = {
    'cannyThreshold1': 50,
    'cannyThreshold2': 150,
    'adaptiveBlockSize': 7,
    'adaptiveC': 3.0,
    'minContourArea': 200.0,
    'maxContourArea': 0.0,
    'drawThickness': 1,
  };

  /// Список всех доступных пресетов
  static const Map<String, Map<String, dynamic>> filterPresets = {
    'Высокий контраст': highContrast,
    'Яркое': bright,
    'Тёмное': dark,
    'Размытое': blurred,
    'Гладкое': smooth,
    'Чёрно-белое': classicBW,
  };

  static const Map<String, Map<String, dynamic>> contourPresets = {
    'Быстрое': quickContours,
    'Точное': preciseContours,
  };
}

/// Палитра цветов приложения
class AppColors {
  static const primary = Color(0xFF2196F3);
  static const secondary = Color(0xFF03DAC6);
  static const accent = Color(0xFFFF6F00);
  static const success = Color(0xFF4CAF50);
  static const warning = Color(0xFFFFC107);
  static const error = Color(0xFFF44336);
  static const surface = Color(0xFFFAFAFA);
  static const background = Color(0xFFFFFFFF);
}

/// Текстовые стили
class AppTextStyles {
  static const heading = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static const subheading = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );

  static const bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );

  static const bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
  );

  static const bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: Colors.grey,
  );

  static const caption = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w400,
    color: Colors.grey,
  );
}

/// Константы для размеров
class AppSizes {
  static const paddingXSmall = 4.0;
  static const paddingSmall = 8.0;
  static const paddingMedium = 16.0;
  static const paddingLarge = 24.0;
  static const paddingXLarge = 32.0;

  static const radiusSmall = 4.0;
  static const radiusMedium = 8.0;
  static const radiusLarge = 16.0;

  static const iconSmall = 16.0;
  static const iconMedium = 24.0;
  static const iconLarge = 32.0;

  static const buttonHeightSmall = 36.0;
  static const buttonHeightMedium = 48.0;
  static const buttonHeightLarge = 56.0;
}
