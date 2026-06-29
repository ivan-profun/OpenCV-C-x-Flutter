#!/bin/bash

# Скрипт для сборки проекта под Android

set -e

echo "=== OpenCV Native Processing Build Script ==="

# Проверка переменных окружения
if [ -z "$ANDROID_SDK_ROOT" ]; then
    echo "ERROR: ANDROID_SDK_ROOT не установлена"
    exit 1
fi

if [ -z "$ANDROID_NDK_ROOT" ]; then
    echo "ERROR: ANDROID_NDK_ROOT не установлена"
    exit 1
fi

if [ -z "$OPENCV_ANDROID_SDK" ]; then
    echo "ERROR: OPENCV_ANDROID_SDK не установлена"
    exit 1
fi

echo "Android SDK: $ANDROID_SDK_ROOT"
echo "Android NDK: $ANDROID_NDK_ROOT"
echo "OpenCV SDK: $OPENCV_ANDROID_SDK"

# Получение пути к скрипту
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$SCRIPT_DIR/.."

echo "Project root: $PROJECT_ROOT"

# Переход в директорию проекта
cd "$PROJECT_ROOT"

# Очистка старых артефактов
echo "Cleaning previous builds..."
rm -rf build
rm -rf android/app/build

# Загрузка зависимостей
echo "Getting Flutter dependencies..."
flutter pub get

# Сборка нативной библиотеки (Gradle вызовет CMake)
echo "Building native library..."
cd android/app

if [ "$1" == "debug" ]; then
    ./gradlew assembleDebug
else
    ./gradlew assembleRelease
fi

echo "=== Build completed successfully ==="
