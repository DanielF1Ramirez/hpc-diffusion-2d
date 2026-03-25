cmake_minimum_required(VERSION 3.16)

project(hpc-diffusion-2d LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

option(BUILD_OPENMP "Build the OpenMP executable target" ON)

add_executable(diffusion_sequential
    src/sequential/main.c
    src/sequential/difusion_lib.c
)
target_include_directories(diffusion_sequential PRIVATE src/sequential)
set_target_properties(diffusion_sequential PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin"
)

if(MSVC)
    target_compile_options(diffusion_sequential PRIVATE /W4)
else()
    target_compile_options(diffusion_sequential PRIVATE -Wall -Wextra)
endif()

if(BUILD_OPENMP)
    find_package(OpenMP REQUIRED)

    add_executable(diffusion_openmp
        src/openmp/main.c
        src/openmp/difusion_lib.c
    )
    target_include_directories(diffusion_openmp PRIVATE src/openmp)
    target_link_libraries(diffusion_openmp PRIVATE OpenMP::OpenMP_C)
    set_target_properties(diffusion_openmp PROPERTIES
        RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin"
    )

    if(MSVC)
        target_compile_options(diffusion_openmp PRIVATE /W4)
    else()
        target_compile_options(diffusion_openmp PRIVATE -Wall -Wextra)
    endif()
endif()
