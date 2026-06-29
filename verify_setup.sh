#!/bin/bash

# Скрипт для проверки готовности к сборке проекта

set -e

echo "=== Pre-build Verification Checklist ==="
echo ""

ERROR_COUNT=0

# Проверка Flutter
echo "[1/10] Проверка Flutter..."
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter не установлен"
    ((ERROR_COUNT++))
else
    FLUTTER_VERSION=$(flutter --version | head -n1)
    echo "✓ $FLUTTER_VERSION"
fi

# Проверка Dart
echo "[2/10] Проверка Dart..."
if ! command -v dart &> /dev/null; then
    echo "❌ Dart не установлен"
    ((ERROR_COUNT++))
else
    DART_VERSION=$(dart --version)
    echo "✓ $DART_VERSION"
fi

# Проверка Android SDK
echo "[3/10] Проверка Android SDK..."
if [ -z "$ANDROID_SDK_ROOT" ]; then
    echo "❌ ANDROID_SDK_ROOT не установлена"
    ((ERROR_COUNT++))
else
    echo "✓ ANDROID_SDK_ROOT=$ANDROID_SDK_ROOT"
fi

# Проверка Android NDK
echo "[4/10] Проверка Android NDK..."
if [ -z "$ANDROID_NDK_ROOT" ]; then
    echo "❌ ANDROID_NDK_ROOT не установлена"
    ((ERROR_COUNT++))
else
    echo "✓ ANDROID_NDK_ROOT=$ANDROID_NDK_ROOT"
fi

# Проверка OpenCV Android SDK
echo "[5/10] Проверка OpenCV Android SDK..."
if [ -z "$OPENCV_ANDROID_SDK" ]; then
    echo "❌ OPENCV_ANDROID_SDK не установлена"
    ((ERROR_COUNT++))
else
    if [ -d "$OPENCV_ANDROID_SDK" ]; then
        echo "✓ OPENCV_ANDROID_SDK=$OPENCV_ANDROID_SDK"
    else
        echo "❌ OPENCV_ANDROID_SDK не существует: $OPENCV_ANDROID_SDK"
        ((ERROR_COUNT++))
    fi
fi

# Проверка CMake
echo "[6/10] Проверка CMake..."
if ! command -v cmake &> /dev/null; then
    echo "❌ CMake не установлен"
    ((ERROR_COUNT++))
else
    CMAKE_VERSION=$(cmake --version | head -n1)
    echo "✓ $CMAKE_VERSION"
fi

# Проверка Gradle (в Android проекте)
echo "[7/10] Проверка Gradle..."
if [ ! -f "android/app/build.gradle" ]; then
    echo "❌ build.gradle не найден"
    ((ERROR_COUNT++))
else
    echo "✓ build.gradle существует"
fi

# Проверка исходных файлов C++
echo "[8/10] Проверка C++ файлов..."
FILES_OK=true
for FILE in native_processing.h native_processing.cpp CMakeLists.txt; do
    if [ ! -f "$FILE" ]; then
        echo "❌ $FILE не найден"
        FILES_OK=false
        ((ERROR_COUNT++))
    fi
done
if [ "$FILES_OK" = true ]; then
    echo "✓ Все C++ файлы присутствуют"
fi

# Проверка Flutter файлов
echo "[9/10] Проверка Flutter файлов..."
FLUTTER_FILES_OK=true
for FILE in pubspec.yaml lib/main.dart lib/providers/processing_provider.dart lib/services/native_service.dart; do
    if [ ! -f "$FILE" ]; then
        echo "❌ $FILE не найден"
        FLUTTER_FILES_OK=false
        ((ERROR_COUNT++))
    fi
done
if [ "$FLUTTER_FILES_OK" = true ]; then
    echo "✓ Все Flutter файлы присутствуют"
fi

# Проверка зависимостей
echo "[10/10] Проверка зависимостей в pubspec.yaml..."
if grep -q "image_picker" pubspec.yaml && \
   grep -q "provider" pubspec.yaml && \
   grep -q "ffi" pubspec.yaml; then
    echo "✓ Все зависимости декларированы"
else
    echo "❌ Отсутствуют необходимые зависимости"
    ((ERROR_COUNT++))
fi

echo ""
echo "=== Результаты проверки ==="

if [ $ERROR_COUNT -eq 0 ]; then
    echo "✓ Все проверки пройдены! Готово к сборке."
    echo ""
    echo "Команда для запуска сборки:"
    echo "  flutter pub get"
    echo "  flutter run -v"
    exit 0
else
    echo "❌ Обнаружено $ERROR_COUNT проблем. Исправьте их перед сборкой."
    echo ""
    echo "Список действий:"
    echo "  1. Установите Flutter: https://flutter.dev/docs/get-started/install"
    echo "  2. Настройте Android SDK/NDK через Android Studio"
    echo "  3. Скачайте OpenCV Android SDK: https://opencv.org/releases/"
    echo "  4. Установите переменные окружения:"
    echo "       export ANDROID_SDK_ROOT=/path/to/sdk"
    echo "       export ANDROID_NDK_ROOT=/path/to/ndk"
    echo "       export OPENCV_ANDROID_SDK=/path/to/opencv"
    exit 1
fi
