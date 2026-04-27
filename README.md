# hpc-diffusion-2d

`hpc-diffusion-2d` is a portfolio-ready scientific computing repository for a 2D heat diffusion simulation implemented in C. It exposes two explicit execution paths:

- `src/sequential`: sequential baseline solver
- `src/openmp`: OpenMP-enabled solver

The repository is designed around reproducible compilation, lightweight correctness checks, and summary-only benchmark reporting.

## Technical Goal

The project models temperature diffusion on a 2D plate with an explicit finite-difference scheme. Its main purpose is to present:

- a numerically clear sequential reference implementation,
- an OpenMP parallel implementation built from the same problem definition,
- a small but reproducible validation and benchmarking workflow,
- a repository structure suitable for GitHub publication and technical review.

## Repository Structure

- `src/sequential/`: sequential executable and solver support code
- `src/openmp/`: OpenMP executable and solver support code
- `scripts/`: build, smoke validation, benchmark, and reporting helpers
- `tests/`: deterministic correctness check
- `results/`: output policy plus generated benchmark/report locations
- `data/`: policy and space for small reproducible inputs if they are added later
- `docs/`: project context and release-state notes
- `.github/workflows/`: CI workflow
- `include/`: reserved for shared public headers if a common API is introduced later
- `src/common/`: reserved for shared implementation code only when duplication is intentionally removed
- `notebooks/experiments/`: optional exploratory analysis area; not required by the build

## Requirements

Core toolchain:

- CMake 3.16+
- C compiler with C11 support
- OpenMP-capable toolchain for the parallel target
- POSIX shell (`sh`) for helper scripts
- Python 3 for report generation

Windows note:

- The shell scripts are intended to run from Git Bash, MSYS2, WSL, or another POSIX-compatible shell environment.
- If your Python launcher on Windows is `python` or `py -3` instead of `python3`, use the equivalent command when generating the report.

## Build

Official build flow:

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DBUILD_OPENMP=ON
cmake --build build --config Release
```

Expected binaries are written under `build/bin`:

- `diffusion_sequential`
- `diffusion_openmp`

Wrapper command:

```bash
sh scripts/build.sh
```

Optional build directory:

```bash
sh scripts/build.sh build-custom
```

## Validation

### Smoke validation

Runs both executables with a tiny deterministic input and checks that the expected CSV snapshots are produced.

```bash
sh scripts/smoke_test.sh
```

Optional custom build directory:

```bash
sh scripts/smoke_test.sh build-custom
```

Temporary files are removed automatically from `results/.smoke_validation/`.

### Deterministic correctness

Builds both targets through CMake in an isolated build directory, runs a tiny deterministic case, compares selected sequential/OpenMP snapshots byte-for-byte, and validates expected tiny-grid values.

```bash
sh tests/deterministic_correctness.sh
```

Optional custom build directory:

```bash
sh tests/deterministic_correctness.sh build-test-correctness
```

Temporary files are removed automatically from `results/.test_validation/`.

## Lightweight Benchmark and Report

The benchmark flow is intentionally small and reproducible. It is useful for repository validation and basic comparison, not for final large-scale performance claims.

Run the benchmark scaffold:

```bash
sh scripts/run_benchmarks.sh
```

Optional custom output and build directories:

```bash
sh scripts/run_benchmarks.sh results/benchmarks build-bench
```

Generated summary files:

- `results/benchmarks/benchmark_summary.csv`
- `results/benchmarks/benchmark_summary.md`

Generate a markdown report from the summary CSV:

```bash
python3 scripts/plot_results.py
```

Default report output:

- `results/figures/benchmark_report.md`

## Make Targets

For environments that use `make`, the repository provides a small forwarding `Makefile`:

- `make build`
- `make smoke`
- `make test`
- `make benchmark`
- `make report`
- `make clean`

The `Makefile` is a convenience layer over the existing scripts. CMake remains the primary build interface.

## CI

Workflow file:

- `.github/workflows/ci.yml`

On `push` to `main` and on `pull_request`, CI validates:

- build with CMake,
- smoke validation,
- deterministic correctness,
- lightweight benchmark generation,
- markdown report generation.

## Artifact Policy

- Do not commit large raw matrix dumps or temporary build folders.
- Keep benchmark outputs lightweight and reproducible.
- Generated benchmark summaries and report outputs are treated as derived artifacts unless explicitly needed for release documentation.
- See `results/README.md` for output storage policy.

## Current Scope and Limits

- The project is a focused HPC portfolio repository, not a general-purpose simulation package.
- Validation currently emphasizes reproducibility and cross-path consistency rather than broad numerical test coverage.
- Benchmark outputs are intentionally minimal and should not be presented as final performance claims without additional experimental design.
