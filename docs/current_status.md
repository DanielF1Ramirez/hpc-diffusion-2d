# Current Status

## Snapshot
- Last updated: 2026-03-25
- Branch state: local tree contains review-stage updates not yet committed.
- Project phase: publication-ready baseline with reproducible build, smoke checks, deterministic cross-path check, lightweight benchmarking/reporting, and CI.

## Completed Work
- Solver migration and separation:
  - `src/sequential/*` baseline.
  - `src/openmp/*` OpenMP path.
- Reproducible build and validation:
  - `CMakeLists.txt`, `scripts/build.sh`
  - `scripts/smoke_test.sh`
  - `tests/deterministic_correctness.sh`
- Lightweight benchmark/report flow:
  - `scripts/run_benchmarks.sh`
  - `scripts/plot_results.py` (CSV summary -> markdown report)
  - `results/README.md` and `data/README.md` policies.
- CI baseline:
  - `.github/workflows/ci.yml` runs build + smoke + deterministic correctness.
- Publication docs:
  - `README.md`, `CONTRIBUTING.md` (README CI commands aligned with workflow).
- Artifact hygiene:
  - `.gitignore` excludes build outputs, temporary validation folders, raw CSV dumps, and Python cache files.

## Stable Modules
- Core simulation modules: `src/sequential/*`, `src/openmp/*`
- Build/validation scripts: `scripts/build.sh`, `scripts/smoke_test.sh`, `tests/deterministic_correctness.sh`
- Benchmark/report scripts: `scripts/run_benchmarks.sh`, `scripts/plot_results.py`
- CI: `.github/workflows/ci.yml`
- Docs baseline: `README.md`, `CONTRIBUTING.md`, `results/README.md`, `docs/project_context.md`

## Remaining Gaps
- Critical gaps before publish: none identified.
- Optional improvements:
  - Add a non-empty `Makefile` wrapper for teams that require `make` entry points.
  - Extend correctness tests beyond tiny deterministic input.
  - Optionally emit a real figure (PNG/SVG) from `scripts/plot_results.py` if dependencies are accepted later.

## Latest Fast Validation
- `python -m py_compile scripts/plot_results.py`: passed.
- `sh -n scripts/run_benchmarks.sh`: passed.
- `sh scripts/run_benchmarks.sh`: passed (tiny deterministic run).
- `python scripts/plot_results.py --input results/benchmarks/benchmark_summary.csv --output results/.benchmark_tmp/benchmark_report.md`: passed.

## Deferred Technical Decisions
- Keep script-first (`gcc` + shell) validation flow vs strict CMake-only execution path.
- Keep benchmark summary files git-ignored vs commit selected summaries per release tag.
- Maintain empty `Makefile` vs minimal forwarding implementation to CMake targets.

## Exact Next Recommended Step
- Run one final GitHub-side CI verification on a push/PR and then publish the repository.
