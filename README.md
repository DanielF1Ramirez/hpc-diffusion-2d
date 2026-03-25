# hpc-diffusion-2d

Professional HPC-focused repository for a 2D diffusion simulation with two explicit execution paths:
- sequential baseline (`src/sequential`)
- OpenMP parallel implementation (`src/openmp`)

The project emphasizes reproducible builds, lightweight validation, and summary-only benchmark reporting.

## Problem Scope

This repository models temperature diffusion in a 2D plate with an explicit finite-difference time-stepping scheme.
It is organized to support:
- numerical clarity,
- sequential vs OpenMP comparison,
- reproducible local and CI validation.

## Repository Layout

- `src/sequential/`: sequential baseline solver
- `src/openmp/`: OpenMP-enabled solver
- `src/common/`: shared code location (currently minimal)
- `scripts/`: build, smoke validation, and lightweight benchmark scaffolding
- `results/`: summary artifacts and results policy
- `docs/`: project context and migration status
- `.github/workflows/`: CI scaffold

## Build

### Requirements
- CMake 3.16+
- C compiler (GCC/Clang/MSVC)
- OpenMP runtime/toolchain support (for OpenMP target)
- POSIX shell for helper scripts (`sh`)

### CMake commands
```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DBUILD_OPENMP=ON
cmake --build build --config Release
```

Expected binaries in `build/bin`:
- `diffusion_sequential`
- `diffusion_openmp` (when `BUILD_OPENMP=ON`)

### Reproducible helper
```bash
sh scripts/build.sh
```

## Fast Validation

Run smoke validation with tiny deterministic input:
```bash
sh scripts/smoke_test.sh
```

Optional custom build directory:
```bash
sh scripts/smoke_test.sh build-custom
```

Smoke validation:
- executes sequential and OpenMP binaries,
- checks expected output file presence,
- removes temporary artifacts under `results/.smoke_validation`.

Run deterministic cross-path correctness check (tiny input, direct sequential vs OpenMP file comparison):
```bash
sh tests/deterministic_correctness.sh
```

Deterministic test:
- builds both paths with `gcc`,
- compares selected sequential/OpenMP snapshots byte-for-byte,
- validates expected tiny-grid values,
- removes temporary artifacts under `results/.test_validation`.

## Lightweight Benchmark Scaffold

Run:
```bash
sh scripts/run_benchmarks.sh
```

Optional:
- custom output directory: `sh scripts/run_benchmarks.sh results/benchmarks`
- custom build directory: `sh scripts/run_benchmarks.sh results/benchmarks build-bench`

Generated summary artifacts:
- `results/benchmarks/benchmark_summary.csv`
- `results/benchmarks/benchmark_summary.md`

This scaffold is intentionally minimal and reproducible. It is not intended as final large-scale performance reporting.

Generate a lightweight report from benchmark summary data:
```bash
python scripts/plot_results.py
```

Default report output:
- `results/figures/benchmark_report.md`

## CI

Workflow: `.github/workflows/ci.yml`

On `push` and `pull_request`, CI runs:
- `sh scripts/build.sh build-ci`
- `sh scripts/smoke_test.sh build-ci`
- `sh tests/deterministic_correctness.sh build-ci`

## Artifact Policy

- Avoid committing heavy raw outputs (large CSV dumps, binaries, temporary build folders).
- Keep only lightweight reproducible summaries for benchmark reporting.
- See `results/README.md` for result-storage policy.
