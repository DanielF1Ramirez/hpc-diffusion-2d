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

## Smoke Validation (Step 3 baseline)

Run a fast local smoke check (tiny 2x2 input, no benchmark workload):

```bash
sh scripts/smoke_test.sh
```

Optional: pass a custom build directory if binaries are not in `build/bin`.

```bash
sh scripts/smoke_test.sh build-custom
```

The smoke script:
- runs both sequential and OpenMP executables,
- verifies expected output files are produced,
- removes temporary validation files under `results/.smoke_validation`.

## Lightweight Benchmark Scaffold (Step 4 baseline)

Run a tiny benchmark scaffold that keeps runtime and output size minimal:

```bash
sh scripts/run_benchmarks.sh
```

Optional:
- custom output directory: `sh scripts/run_benchmarks.sh results/benchmarks`
- custom build directory: `sh scripts/run_benchmarks.sh results/benchmarks build-bench`

Artifacts generated:
- `results/benchmarks/benchmark_summary.csv`
- `results/benchmarks/benchmark_summary.md`

Notes:
- this workflow compiles sequential and OpenMP paths separately,
- it uses tiny deterministic input (`w=2, h=2, dx=1, dy=1`),
- it is intended as reproducible scaffolding, not final performance reporting.

## CI (Step 5 baseline)

GitHub Actions workflow: `.github/workflows/ci.yml`

The workflow runs on push and pull request, and performs:
- reproducible build with `sh scripts/build.sh build-ci`,
- fast smoke validation with `sh scripts/smoke_test.sh build-ci`.
