#include "native_processing.h"
#include <opencv2/core.hpp>
#include <opencv2/imgproc.hpp>
#include <opencv2/imgcodecs.hpp>
#include <cstring>

using namespace cv;

namespace {

inline bool is_valid_image(int width, int height, int channels, const uint8_t* buffer) {
    return width > 0 && height > 0 && channels >= 3 && channels <= 4 && buffer != nullptr;
}

inline int get_opencv_type(int channels) {
    return channels == 4 ? CV_8UC4 : CV_8UC3;
}

inline bool convert_to_bgr(const Mat& src, Mat& dst, int srcFormat, Mat& alphaChannel) {
    alphaChannel.release();
    switch (srcFormat) {
        case NATIVE_COLOR_FORMAT_RGBA:
            cvtColor(src, dst, COLOR_RGBA2BGR);
            cvtColor(src, alphaChannel, COLOR_RGBA2GRAY);
            return true;
        case NATIVE_COLOR_FORMAT_BGRA:
            cvtColor(src, dst, COLOR_BGRA2BGR);
            cvtColor(src, alphaChannel, COLOR_BGRA2GRAY);
            return true;
        case NATIVE_COLOR_FORMAT_RGB:
            cvtColor(src, dst, COLOR_RGB2BGR);
            return true;
        case NATIVE_COLOR_FORMAT_BGR:
            dst = src;
            return true;
        default:
            return false;
    }
}

inline bool convert_from_bgr(const Mat& srcBgr, Mat& dst, int dstFormat, const Mat& alphaChannel) {
    switch (dstFormat) {
        case NATIVE_COLOR_FORMAT_RGBA: {
            cvtColor(srcBgr, dst, COLOR_BGR2RGBA);
            if (!alphaChannel.empty() && dst.channels() == 4 && alphaChannel.type() == CV_8UC1) {
                std::vector<Mat> channels;
                split(dst, channels);
                channels[3] = alphaChannel;
                merge(channels, dst);
            }
            return true;
        }
        case NATIVE_COLOR_FORMAT_BGRA: {
            cvtColor(srcBgr, dst, COLOR_BGR2BGRA);
            if (!alphaChannel.empty() && dst.channels() == 4 && alphaChannel.type() == CV_8UC1) {
                std::vector<Mat> channels;
                split(dst, channels);
                channels[3] = alphaChannel;
                merge(channels, dst);
            }
            return true;
        }
        case NATIVE_COLOR_FORMAT_RGB:
            cvtColor(srcBgr, dst, COLOR_BGR2RGB);
            return true;
        case NATIVE_COLOR_FORMAT_BGR:
            dst = srcBgr;
            return true;
        default:
            return false;
    }
}

inline void apply_blur(Mat& image, int blurType, int blurKernelSize) {
    if (blurType == NATIVE_BLUR_TYPE_BOX) {
        if (blurKernelSize > 1) {
            blur(image, image, Size(blurKernelSize, blurKernelSize));
        }
    } else if (blurType == NATIVE_BLUR_TYPE_GAUSSIAN) {
        int kernel = blurKernelSize | 1;
        GaussianBlur(image, image, Size(kernel, kernel), 0, 0, BORDER_DEFAULT);
    } else if (blurType == NATIVE_BLUR_TYPE_BILATERAL) {
        int kernel = blurKernelSize | 1;
        Mat filtered;
        bilateralFilter(image, filtered, kernel, kernel * 2.0, kernel / 2.0, BORDER_DEFAULT);
        filtered.copyTo(image);
    }
}

inline void apply_noise(Mat& image, double noiseStdDev) {
    if (noiseStdDev <= 0.0) {
        return;
    }
    Mat noise(image.size(), image.type());
    randn(noise, Scalar::all(0), Scalar::all(noiseStdDev));
    image += noise;
}

inline void apply_morphology(Mat& image, int radius, int iterations) {
    if (radius <= 0 || iterations <= 0) {
        return;
    }
    int kernelSize = std::max(1, radius * 2 + 1);
    Mat kernel = getStructuringElement(MORPH_ELLIPSE, Size(kernelSize, kernelSize));
    morphologyEx(image, image, MORPH_OPEN, kernel, Point(-1, -1), iterations, BORDER_CONSTANT, morphologyDefaultBorderValue());
}

inline void draw_filtered_contours(Mat& output, const std::vector<std::vector<Point>>& contours, double minArea, double maxArea, int thickness) {
    const Scalar contourColor(0, 255, 0);
    for (const auto& contour : contours) {
        double area = contourArea(contour);
        if (area < minArea) {
            continue;
        }
        if (maxArea > 0.0 && area > maxArea) {
            continue;
        }
        drawContours(output, std::vector<std::vector<Point>>{contour}, -1, contourColor, thickness, LINE_AA);
    }
}

} // namespace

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
    int morphIterations) {

    if (!is_valid_image(width, height, srcFormat == NATIVE_COLOR_FORMAT_BGRA || srcFormat == NATIVE_COLOR_FORMAT_RGBA ? 4 : 3, src) || dst == nullptr) {
        return;
    }

    const int channels = (srcFormat == NATIVE_COLOR_FORMAT_BGRA || srcFormat == NATIVE_COLOR_FORMAT_RGBA) ? 4 : 3;
    Mat srcMat(height, width, get_opencv_type(channels), src);
    Mat dstMat(height, width, get_opencv_type(channels), dst);

    Mat workingBgr;
    Mat alphaChannel;
    if (!convert_to_bgr(srcMat, workingBgr, srcFormat, alphaChannel)) {
        return;
    }

    if (contrast != 1.0 || brightness != 0.0) {
        workingBgr.convertTo(workingBgr, workingBgr.type(), contrast, brightness);
    }

    apply_blur(workingBgr, blurType, blurKernelSize);

    if (addNoise != 0) {
        apply_noise(workingBgr, noiseStdDev);
    }

    apply_morphology(workingBgr, morphRadius, morphIterations);

    Mat outputMat;
    if (!convert_from_bgr(workingBgr, outputMat, srcFormat, alphaChannel)) {
        return;
    }

    if (outputMat.data != dstMat.data) {
        outputMat.copyTo(dstMat);
    }
}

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
    int drawThickness) {

    if (!is_valid_image(width, height, srcFormat == NATIVE_COLOR_FORMAT_BGRA || srcFormat == NATIVE_COLOR_FORMAT_RGBA ? 4 : 3, src) || dst == nullptr) {
        return;
    }

    const int channels = (srcFormat == NATIVE_COLOR_FORMAT_BGRA || srcFormat == NATIVE_COLOR_FORMAT_RGBA) ? 4 : 3;
    Mat srcMat(height, width, get_opencv_type(channels), src);
    Mat dstMat(height, width, get_opencv_type(channels), dst);

    Mat workingBgr;
    Mat alphaChannel;
    if (!convert_to_bgr(srcMat, workingBgr, srcFormat, alphaChannel)) {
        return;
    }

    Mat gray;
    cvtColor(workingBgr, gray, COLOR_BGR2GRAY);

    if (adaptiveBlockSize <= 1 || adaptiveBlockSize % 2 == 0) {
        adaptiveBlockSize = 11;
    }
    adaptiveThreshold(gray, gray, 255, ADAPTIVE_THRESH_MEAN_C, THRESH_BINARY, adaptiveBlockSize, adaptiveC);

    Mat edges;
    Canny(gray, edges, static_cast<double>(cannyThreshold1), static_cast<double>(cannyThreshold2));

    std::vector<std::vector<Point>> contours;
    findContours(edges, contours, RETR_EXTERNAL, CHAIN_APPROX_SIMPLE);

    Mat contourOutput = workingBgr.clone();
    draw_filtered_contours(contourOutput, contours, minContourArea, maxContourArea, std::max(1, drawThickness));

    Mat outputMat;
    if (!convert_from_bgr(contourOutput, outputMat, srcFormat, alphaChannel)) {
        return;
    }

    if (outputMat.data != dstMat.data) {
        outputMat.copyTo(dstMat);
    }
}
