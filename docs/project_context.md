# Project Context

## Repository name
hpc-diffusion-2d

## Source material
Reference source folders:
- `~/OneDrive/Documentos/ProyectosGitHub/HPC/Secuencial`
- `~/OneDrive/Documentos/ProyectosGitHub/HPC/Paralelo`
- `~/OneDrive/Documentos/ProyectosGitHub/HPC/Paralelo2.0`

## Project summary
This repository professionalizes a numerical diffusion simulation project that compares a sequential implementation with OpenMP-based parallel versions.

## Expected repository purpose
The repository should present:
- the mathematical problem
- the numerical approach
- the sequential baseline
- the OpenMP parallelization strategy
- benchmark-oriented results

## Expected repository structure
- `docs/`
- `src/sequential/`
- `src/openmp/`
- `src/common/`
- `include/`
- `scripts/`
- `results/`
- `tests/`

## Migration priorities
1. Use the most mature parallel version as the main OpenMP implementation.
2. Keep the sequential version as the baseline.
3. Remove heavy CSV outputs and binaries from version control.
4. Add build and benchmark scripts.
5. Document speedup, efficiency, and numerical behavior.

## Working constraints
- Do not commit large generated result files.
- Prefer summarized benchmark outputs and figures.
- Keep the repository buildable with simple commands.

## Completion target
A portfolio-ready HPC repository showing clear scientific computing structure, reproducible compilation, and benchmark reporting.
