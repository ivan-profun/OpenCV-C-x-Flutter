#pragma once

#include <cstdint>

#if defined(__ANDROID__) || defined(__GNUC__)
#define EXPORT_API extern "C" __attribute__((visibility("default"))) __attribute__((used))
#else
#define EXPORT_API extern "C"
#endif

#ifdef __cplusplus
extern "C" {
#endif

enum NativeColorFormat {
    NATIVE_COLOR_FORMAT_BGR = 0,
    NATIVE_COLOR_FORMAT_RGB = 1,
    NATIVE_COLOR_FORMAT_BGRA = 2,
    NATIVE_COLOR_FORMAT_RGBA = 3
};

enum NativeBlurType {
    NATIVE_BLUR_TYPE_NONE = 0,
    NATIVE_BLUR_TYPE_BOX = 1,
    NATIVE_BLUR_TYPE_GAUSSIAN = 2,
    NATIVE_BLUR_TYPE_BILATERAL = 3
};

EXPORT_API void apply_filters_and_noise(
    uint8_t* src,
    uint8_t* dst,
    int width,
    int height,
    int srcFormat,
    int blurType,
    int blurKernelSize,
    double contrast,
    double brightness,
    uint8_t addNoise,
    double noiseStdDev,
    int morphRadius,
    int morphIterations);

EXPORT_API void detect_and_filter_contours(
    uint8_t* src,
    uint8_t* dst,
    int width,
    int height,
    int srcFormat,
    int cannyThreshold1,
    int cannyThreshold2,
    int adaptiveBlockSize,
    double adaptiveC,
    double minContourArea,
    double maxContourArea,
    int drawThickness);

#ifdef __cplusplus
}
#endif
