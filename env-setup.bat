@REM Установка переменных окружения для сборки под Android (Windows)
@REM Отредактируйте пути под вашу систему и запустите этот файл

@echo off
echo.
echo === Установка переменных окружения ===
echo.

REM Проверьте эти пути перед выполнением!

REM Путь к Android SDK (узнайте в Android Studio: File -> Settings -> Android SDK)
set ANDROID_SDK_ROOT=C:\Users\levpa\AppData\Local\Android\Sdk

REM Путь к Android NDK (обычно внутри Android SDK: android\sdk\ndk\25.1.8937393)
set ANDROID_NDK_ROOT=C:\Users\levpa\AppData\Local\Android\Sdk\ndk\28.2.13676358

REM Путь к OpenCV Android SDK (распакованный архив)
set OPENCV_ANDROID_SDK=C:\tools\OpenCV\OpenCV-android-sdk

echo ANDROID_SDK_ROOT=%ANDROID_SDK_ROOT%
echo ANDROID_NDK_ROOT=%ANDROID_NDK_ROOT%
echo OPENCV_ANDROID_SDK=%OPENCV_ANDROID_SDK%
echo.
echo === Переменные установлены ===
echo.
echo Теперь выполните:
echo   flutter pub get
echo   flutter run
echo.
pause
