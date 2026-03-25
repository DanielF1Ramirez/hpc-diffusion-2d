# hpc-diffusion-2d

2D diffusion HPC project with separate sequential and OpenMP implementations.

## Build (Step 2 baseline)

### Requirements
- CMake 3.16+
- C compiler (GCC/Clang/MSVC)
- OpenMP support (for the OpenMP target)

### Configure and build
```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DBUILD_OPENMP=ON
cmake --build build --config Release
```

Build outputs are generated in `build/bin`:
- `diffusion_sequential`
- `diffusion_openmp` (when `BUILD_OPENMP=ON`)

### Reproducible helper script
```bash
sh scripts/build.sh
```
