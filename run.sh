#!/bin/bash

# Быстрый запуск Flutter приложения

set -e

echo "=== Starting Native OpenCV App ==="

# Проверка установки Flutter
if ! command -v flutter &> /dev/null; then
    echo "ERROR: Flutter not found. Please install Flutter first."
    exit 1
fi

# Проверка наличия подключенного устройства или эмулятора
echo "Checking for connected devices..."
flutter devices

echo ""
echo "Getting dependencies..."
flutter pub get

echo ""
echo "Running app..."
flutter run -v

echo ""
echo "=== App started successfully ==="
