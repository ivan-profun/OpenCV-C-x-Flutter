cmake_minimum_required(VERSION 3.18)
project(native_opencv LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(OpenCV_DIR "C:\\tools\\OpenCV\\OpenCV-android-sdk\\sdk\\native\\jni")
find_package(OpenCV REQUIRED core imgproc imgcodecs videoio)

add_library(native_opencv SHARED
    native_processing.cpp
)

target_include_directories(native_opencv PRIVATE ${OpenCV_INCLUDE_DIRS})

target_compile_options(native_opencv PRIVATE
    -O3
    -ffast-math
)

target_link_libraries(native_opencv PRIVATE
    ${OpenCV_LIBS}
)

if(ANDROID)
    find_library(JNIGRAPHICS_LIB jnigraphics)
    if(JNIGRAPHICS_LIB)
        target_link_libraries(native_opencv PRIVATE ${JNIGRAPHICS_LIB})
    endif()
endif()
