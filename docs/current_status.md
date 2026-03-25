# Current Status

## Snapshot
- Last updated: 2026-03-25
- Branch state: `main` clean after latest commit.
- Project phase: baseline implementation + reproducible local workflows + initial CI scaffold.

## Completed Work
- Migrated solver code into separated paths:
  - `src/sequential/` (baseline)
  - `src/openmp/` (OpenMP version from the mature parallel source)
- Added reproducible build setup:
  - `CMakeLists.txt`
  - `scripts/build.sh`
- Added lightweight runtime validation:
  - `scripts/smoke_test.sh`
  - `tests/deterministic_correctness.sh` (cross-path output consistency on tiny deterministic input)
- Added lightweight benchmark/report scaffold:
  - `scripts/run_benchmarks.sh`
  - `results/README.md` policy
- Added CI scaffold:
  - `.github/workflows/ci.yml` (build + smoke)
- Finalized top-level documentation:
  - `README.md`
  - `CONTRIBUTING.md`
- Added output hygiene:
  - `.gitignore` excludes build artifacts, raw CSV dumps, and temporary validation folders.

## Stable Files And Modules
- Solver modules:
  - `src/sequential/main.c`, `src/sequential/difusion_lib.c`, `src/sequential/difusion_lib.h`
  - `src/openmp/main.c`, `src/openmp/difusion_lib.c`, `src/openmp/difusion_lib.h`
- Build/automation modules:
  - `CMakeLists.txt`, `scripts/build.sh`
  - `scripts/smoke_test.sh`, `scripts/run_benchmarks.sh`
  - `tests/deterministic_correctness.sh`
  - `.github/workflows/ci.yml`
- Documentation/modules considered stable for handoff:
  - `README.md`, `CONTRIBUTING.md`, `results/README.md`, `docs/project_context.md`

## Remaining Gaps
- CI does not yet execute deterministic correctness tests (`tests/deterministic_correctness.sh`).
- `Makefile` remains empty (CMake/script path is primary).
- `scripts/plot_results.py` is still a placeholder.
- `data/README.md` is still empty.
- No expanded correctness suite beyond tiny deterministic checks.

## Deferred Technical Decisions
- Whether CI should include deterministic correctness by default on every PR/push or only on selected triggers.
- Whether benchmark summaries should be committed as artifacts or generated only transiently in CI/local runs.
- Whether to keep `gcc`-based helper scripts as primary runtime path or align everything strictly to CMake targets.
- Whether to maintain both CMake and Makefile interfaces long term.

## Exact Next Recommended Step
- Update `.github/workflows/ci.yml` to run `sh tests/deterministic_correctness.sh` immediately after smoke validation in the same `build-ci` pipeline, and fail the workflow on mismatch.
