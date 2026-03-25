#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "${SCRIPT_DIR}/.." && pwd)
BUILD_DIR_INPUT="${1:-build}"

case "${BUILD_DIR_INPUT}" in
    /*|[A-Za-z]:/*) BUILD_DIR="${BUILD_DIR_INPUT}" ;;
    *) BUILD_DIR="${REPO_ROOT}/${BUILD_DIR_INPUT}" ;;
esac

BIN_DIR="${BUILD_DIR}/bin"

resolve_exe() {
    base_name="$1"

    if [ -x "${BIN_DIR}/${base_name}" ]; then
        printf "%s\n" "${BIN_DIR}/${base_name}"
        return 0
    fi

    if [ -x "${BIN_DIR}/${base_name}.exe" ]; then
        printf "%s\n" "${BIN_DIR}/${base_name}.exe"
        return 0
    fi

    return 1
}

SEQ_EXE="$(resolve_exe diffusion_sequential || true)"
OMP_EXE="$(resolve_exe diffusion_openmp || true)"

if [ -z "${SEQ_EXE}" ] || [ -z "${OMP_EXE}" ]; then
    echo "Error: expected executables were not found in ${BIN_DIR}" >&2
    echo "Build first (for example): sh scripts/build.sh" >&2
    exit 1
fi

RUN_DIR="${REPO_ROOT}/results/.smoke_validation"
rm -rf "${RUN_DIR}"
mkdir -p "${RUN_DIR}"

cleanup() {
    rm -rf "${RUN_DIR}"
}
trap cleanup EXIT INT TERM

# Tiny input keeps the smoke run fast and output files very small.
(cd "${RUN_DIR}" && printf "2\n2\n1\n1\n" | "${SEQ_EXE}" >/dev/null)
[ -f "${RUN_DIR}/diffusion_step_000.csv" ] || {
    echo "Error: missing sequential output diffusion_step_000.csv" >&2
    exit 1
}
[ -f "${RUN_DIR}/diffusion_step_100.csv" ] || {
    echo "Error: missing sequential output diffusion_step_100.csv" >&2
    exit 1
}

(cd "${RUN_DIR}" && export OMP_NUM_THREADS="${OMP_NUM_THREADS:-2}" && printf "2\n2\n1\n1\n" | "${OMP_EXE}" >/dev/null)
[ -f "${RUN_DIR}/difusion_paralela_step_0000.csv" ] || {
    echo "Error: missing OpenMP output difusion_paralela_step_0000.csv" >&2
    exit 1
}
[ -f "${RUN_DIR}/difusion_paralela_step_0100.csv" ] || {
    echo "Error: missing OpenMP output difusion_paralela_step_0100.csv" >&2
    exit 1
}

echo "Smoke validation passed for sequential and OpenMP targets."
