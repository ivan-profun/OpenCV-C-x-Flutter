# PowerShell скрипт для проверки готовности к сборке проекта на Windows

Write-Host "=== Pre-build Verification Checklist (Windows) ===" -ForegroundColor Cyan
Write-Host ""

$errorCount = 0

# Проверка Flutter
Write-Host "[1/10] Проверка Flutter..." -ForegroundColor Yellow
$flutter = Get-Command flutter -ErrorAction SilentlyContinue
if ($null -eq $flutter) {
    Write-Host "❌ Flutter не установлен" -ForegroundColor Red
    $errorCount++
} else {
    $flutterVersion = flutter --version | Select-Object -First 1
    Write-Host "✓ $flutterVersion" -ForegroundColor Green
}

# Проверка Dart
Write-Host "[2/10] Проверка Dart..." -ForegroundColor Yellow
$dart = Get-Command dart -ErrorAction SilentlyContinue
if ($null -eq $dart) {
    Write-Host "❌ Dart не установлен" -ForegroundColor Red
    $errorCount++
} else {
    $dartVersion = dart --version
    Write-Host "✓ $dartVersion" -ForegroundColor Green
}

# Проверка Android SDK
Write-Host "[3/10] Проверка Android SDK..." -ForegroundColor Yellow
$androidSdk = $env:ANDROID_SDK_ROOT
if ([string]::IsNullOrEmpty($androidSdk)) {
    Write-Host "❌ ANDROID_SDK_ROOT не установлена" -ForegroundColor Red
    $errorCount++
} else {
    Write-Host "✓ ANDROID_SDK_ROOT=$androidSdk" -ForegroundColor Green
}

# Проверка Android NDK
Write-Host "[4/10] Проверка Android NDK..." -ForegroundColor Yellow
$androidNdk = $env:ANDROID_NDK_ROOT
if ([string]::IsNullOrEmpty($androidNdk)) {
    Write-Host "❌ ANDROID_NDK_ROOT не установлена" -ForegroundColor Red
    $errorCount++
} else {
    Write-Host "✓ ANDROID_NDK_ROOT=$androidNdk" -ForegroundColor Green
}

# Проверка OpenCV Android SDK
Write-Host "[5/10] Проверка OpenCV Android SDK..." -ForegroundColor Yellow
$opencvSdk = $env:OPENCV_ANDROID_SDK
if ([string]::IsNullOrEmpty($opencvSdk)) {
    Write-Host "❌ OPENCV_ANDROID_SDK не установлена" -ForegroundColor Red
    $errorCount++
} else {
    if (Test-Path $opencvSdk) {
        Write-Host "✓ OPENCV_ANDROID_SDK=$opencvSdk" -ForegroundColor Green
    } else {
        Write-Host "❌ OPENCV_ANDROID_SDK не существует: $opencvSdk" -ForegroundColor Red
        $errorCount++
    }
}

# Проверка CMake
Write-Host "[6/10] Проверка CMake..." -ForegroundColor Yellow
$cmake = Get-Command cmake -ErrorAction SilentlyContinue
if ($null -eq $cmake) {
    Write-Host "❌ CMake не установлен" -ForegroundColor Red
    $errorCount++
} else {
    $cmakeVersion = cmake --version | Select-Object -First 1
    Write-Host "✓ $cmakeVersion" -ForegroundColor Green
}

# Проверка Gradle (в Android проекте)
Write-Host "[7/10] Проверка Gradle..." -ForegroundColor Yellow
$gradleFile = "android/app/build.gradle"
if (-not (Test-Path $gradleFile)) {
    Write-Host "❌ build.gradle не найден" -ForegroundColor Red
    $errorCount++
} else {
    Write-Host "✓ build.gradle существует" -ForegroundColor Green
}

# Проверка исходных файлов C++
Write-Host "[8/10] Проверка C++ файлов..." -ForegroundColor Yellow
$cppFiles = @("native_processing.h", "native_processing.cpp", "CMakeLists.txt")
$cppFilesOk = $true
foreach ($file in $cppFiles) {
    if (-not (Test-Path $file)) {
        Write-Host "❌ $file не найден" -ForegroundColor Red
        $cppFilesOk = $false
        $errorCount++
    }
}
if ($cppFilesOk) {
    Write-Host "✓ Все C++ файлы присутствуют" -ForegroundColor Green
}

# Проверка Flutter файлов
Write-Host "[9/10] Проверка Flutter файлов..." -ForegroundColor Yellow
$flutterFiles = @("pubspec.yaml", "lib/main.dart", "lib/providers/processing_provider.dart", "lib/services/native_service.dart")
$flutterFilesOk = $true
foreach ($file in $flutterFiles) {
    if (-not (Test-Path $file)) {
        Write-Host "❌ $file не найден" -ForegroundColor Red
        $flutterFilesOk = $false
        $errorCount++
    }
}
if ($flutterFilesOk) {
    Write-Host "✓ Все Flutter файлы присутствуют" -ForegroundColor Green
}

# Проверка CMakeLists.txt в android
Write-Host "[10/10] Проверка Android CMakeLists.txt..." -ForegroundColor Yellow
$androidCmake = "android/app/CMakeLists.txt"
if (-not (Test-Path $androidCmake)) {
    Write-Host "❌ android/app/CMakeLists.txt не найден" -ForegroundColor Red
    $errorCount++
} else {
    Write-Host "✓ Android CMakeLists.txt существует" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan

if ($errorCount -eq 0) {
    Write-Host "✅ Все проверки пройдены! Готово к сборке." -ForegroundColor Green
    Write-Host ""
    Write-Host "Выберите способ сборки:" -ForegroundColor Cyan
    Write-Host "1. Android Studio (рекомендуется для Windows)"
    Write-Host "2. VS Code"
    Write-Host "3. Командная строка (flutter build apk)"
    Write-Host ""
    exit 0
} else {
    Write-Host "❌ Найдено ошибок: $errorCount" -ForegroundColor Red
    Write-Host ""
    Write-Host "Прочитайте WINDOWS_BUILD_GUIDE.md для решения проблем" -ForegroundColor Yellow
    exit 1
}
