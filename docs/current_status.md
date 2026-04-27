# Release Status

## Snapshot

- Repository: `hpc-diffusion-2d`
- State: professional publication baseline
- Focus: reproducible build, lightweight validation, deterministic cross-path checking, and minimal benchmark/report support

## Implemented Components

- Sequential solver in `src/sequential/`
- OpenMP solver in `src/openmp/`
- CMake build definition in `CMakeLists.txt`
- Build helper in `scripts/build.sh`
- Smoke validation in `scripts/smoke_test.sh`
- Deterministic correctness check in `tests/deterministic_correctness.sh`
- Lightweight benchmark scaffold in `scripts/run_benchmarks.sh`
- Markdown reporting helper in `scripts/plot_results.py`
- GitHub Actions workflow in `.github/workflows/ci.yml`

## Validation Model

The repository is intentionally validated through fast, reproducible commands:

- build both targets,
- execute a tiny smoke case,
- compare deterministic sequential/OpenMP outputs,
- generate lightweight benchmark summaries,
- render a markdown report from benchmark CSV data.

## Known Limits

- Benchmark data is intentionally small and not suitable as a final performance claim.
- Test coverage is focused on deterministic correctness and workflow stability rather than a large matrix of numerical cases.
- Reserved directories such as `include/` and `src/common/` are documented for future extensibility, but they are not required by the current build.

## Publication Checklist

The repository is considered ready for professional delivery when:

- the documented commands run successfully in a POSIX-compatible shell environment,
- CI remains aligned with the documented workflow,
- no generated artifacts are tracked,
- documentation reflects the real repository structure and limits.
