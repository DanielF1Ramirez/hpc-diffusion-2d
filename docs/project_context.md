# Project Context

## Repository Identity

`hpc-diffusion-2d` is a scientific computing repository centered on a 2D heat diffusion simulation in C.

## Project Goal

The repository exists to present a clear sequential baseline and an OpenMP parallel implementation for the same diffusion problem, together with a small validation and benchmarking workflow suitable for technical review.

## Technical Scope

The current repository scope is intentionally narrow:

- explicit finite-difference diffusion update,
- two execution paths for comparison,
- reproducible compilation,
- lightweight benchmark summary generation,
- GitHub-ready documentation and CI.

## Design Intent

The codebase favors:

- numerical readability over abstraction-heavy design,
- explicit separation between sequential and OpenMP implementations,
- small reproducible scripts instead of complex orchestration,
- summary-only outputs instead of heavy raw result storage.

## Reserved Structure

Some directories are intentionally retained for future extension:

- `include/` for shared public headers if a common interface is introduced,
- `src/common/` for shared implementation code if duplication is later reduced,
- `notebooks/experiments/` for optional exploratory analysis outside the build,
- `data/sample/` for small reproducible sample inputs if external data becomes necessary.

These directories are not required for the current build or validation flow.
