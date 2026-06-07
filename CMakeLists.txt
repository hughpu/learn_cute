cmake_minimum_required(VERSION 3.24)

project(learn_cute LANGUAGES CXX CUDA)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(CMAKE_CUDA_STANDARD 17)
set(CMAKE_CUDA_STANDARD_REQUIRED ON)
set(CMAKE_CUDA_EXTENSIONS OFF)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
set(CMAKE_CUDA_ARCHITECTURES 89 CACHE STRING "CUDA architectures to build for")

include(GNUInstallDirs)

add_library(learn_cute INTERFACE)

target_include_directories(learn_cute
    INTERFACE
        $<BUILD_INTERFACE:${PROJECT_SOURCE_DIR}/include>
        $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
)

target_compile_options(learn_cute
    INTERFACE
        $<$<COMPILE_LANGUAGE:CUDA>:--expt-relaxed-constexpr>
        $<$<COMPILE_LANGUAGE:CUDA>:--expt-extended-lambda>
)

set(CUTE_INCLUDE_DIR "" CACHE PATH "Path to CUTLASS include directory containing cute/tensor.hpp")
if(CUTE_INCLUDE_DIR)
    if(NOT EXISTS "${CUTE_INCLUDE_DIR}/cute/tensor.hpp")
        message(FATAL_ERROR "CUTE_INCLUDE_DIR must point to a directory containing cute/tensor.hpp")
    endif()

    target_include_directories(learn_cute INTERFACE "${CUTE_INCLUDE_DIR}")
endif()

add_executable(learn_cute_smoke src/main.cu)
target_link_libraries(learn_cute_smoke PRIVATE learn_cute)
set_target_properties(learn_cute_smoke
    PROPERTIES
        CUDA_ARCHITECTURES "${CMAKE_CUDA_ARCHITECTURES}"
)

