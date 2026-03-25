#!/usr/bin/env sh
set -eu

BUILD_DIR="${1:-build}"

cmake -S . -B "${BUILD_DIR}" -DCMAKE_BUILD_TYPE=Release -DBUILD_OPENMP=ON
cmake --build "${BUILD_DIR}" --config Release
