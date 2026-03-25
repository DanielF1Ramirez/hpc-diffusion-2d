# Contributing

Thank you for contributing to `hpc-diffusion-2d`.

## Contribution Principles

- Keep changes small, focused, and reviewable.
- Preserve numerical intent and scientific clarity.
- Keep sequential and OpenMP paths clearly separated.
- Avoid broad refactors unless strictly required.
- Do not commit heavy generated artifacts.

## Development Workflow

1. Create a branch from `main`.
2. Implement a narrowly scoped change.
3. Run fast local validation only:
   - `sh scripts/build.sh` (or equivalent compiler checks),
   - `sh scripts/smoke_test.sh`.
4. Update documentation when behavior or commands change.
5. Open a pull request with:
   - concise summary,
   - validation commands executed,
   - known limitations/unverified areas.

## Commit Guidance

- Use clear commit messages in English.
- Prefer one logical change per commit.
- Keep generated files out of commits unless intentionally required and lightweight.

## Pull Request Checklist

- [ ] Scope is limited to the stated objective.
- [ ] Sequential and OpenMP paths remain distinct.
- [ ] Fast validations were executed and reported.
- [ ] Docs were updated when needed.
- [ ] No heavy outputs or temporary artifacts were committed.

## Reporting Issues

When reporting bugs or regressions, include:
- platform/toolchain information,
- exact command used,
- observed vs expected behavior,
- minimal reproduction steps.
