# Contributing

Thank you for contributing to `hpc-diffusion-2d`.

## Contribution Principles

- Keep changes small, focused, and reviewable.
- Preserve numerical intent and scientific clarity.
- Keep sequential and OpenMP paths clearly separated unless shared code is intentionally introduced.
- Avoid broad refactors unless they are required to fix a verified issue.
- Do not commit heavy generated artifacts, caches, or local build outputs.

## Local Workflow

1. Create a branch from `main`.
2. Implement one logical change at a time.
3. Run the relevant local validation commands:
   - `sh scripts/build.sh`
   - `sh scripts/smoke_test.sh`
   - `sh tests/deterministic_correctness.sh`
   - `sh scripts/run_benchmarks.sh`
   - `python3 scripts/plot_results.py`
4. Update documentation whenever commands, behavior, or repository structure change.
5. Open a pull request with:
   - a concise change summary,
   - validation commands executed,
   - environment/toolchain notes,
   - any remaining limitations or unverified areas.

## Commit Guidance

- Use clear commit messages in English.
- Prefer one logical change per commit.
- Keep repository history easy to review by avoiding mixed-scope commits.

## Pull Request Checklist

- [ ] Scope is limited to the stated objective.
- [ ] Sequential and OpenMP behavior remain aligned where intended.
- [ ] Validation commands were executed and documented.
- [ ] Documentation was updated when needed.
- [ ] No generated artifacts or temporary files were committed.

## Reporting Issues

When reporting bugs or regressions, include:

- platform and compiler information,
- exact command used,
- observed behavior,
- expected behavior,
- minimal reproduction steps.
