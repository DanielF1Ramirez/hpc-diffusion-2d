#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "${SCRIPT_DIR}/.." && pwd)
BUILD_DIR_INPUT="${1:-${REPO_ROOT}/build-test-correctness}"

case "${BUILD_DIR_INPUT}" in
    /*|[A-Za-z]:/*) BUILD_DIR="${BUILD_DIR_INPUT}" ;;
    *) BUILD_DIR="${REPO_ROOT}/${BUILD_DIR_INPUT}" ;;
esac

if ! command -v gcc >/dev/null 2>&1; then
    echo "Error: gcc was not found in PATH." >&2
    exit 1
fi

BIN_DIR="${BUILD_DIR}/bin"
RUN_DIR="${REPO_ROOT}/results/.test_validation"

cleanup() {
    rm -rf "${RUN_DIR}" "${BUILD_DIR}"
}
trap cleanup EXIT INT TERM

mkdir -p "${BIN_DIR}" "${RUN_DIR}/seq" "${RUN_DIR}/omp"

gcc -std=c11 -O2 -Wall -Wextra \
    "${REPO_ROOT}/src/sequential/main.c" \
    "${REPO_ROOT}/src/sequential/difusion_lib.c" \
    -o "${BIN_DIR}/diffusion_sequential.exe"

gcc -std=c11 -O2 -Wall -Wextra -fopenmp \
    "${REPO_ROOT}/src/openmp/main.c" \
    "${REPO_ROOT}/src/openmp/difusion_lib.c" \
    -o "${BIN_DIR}/diffusion_openmp.exe"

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
    echo "Error: failed to locate built test executables." >&2
    exit 1
fi

INPUT_PAYLOAD="2\n2\n1\n1\n"

(cd "${RUN_DIR}/seq" && printf "${INPUT_PAYLOAD}" | "${SEQ_EXE}" >/dev/null)
(cd "${RUN_DIR}/omp" && printf "${INPUT_PAYLOAD}" | OMP_NUM_THREADS="${OMP_NUM_THREADS:-2}" "${OMP_EXE}" >/dev/null)

SEQ_STEP0="${RUN_DIR}/seq/diffusion_step_000.csv"
SEQ_STEP100="${RUN_DIR}/seq/diffusion_step_100.csv"
OMP_STEP0="${RUN_DIR}/omp/difusion_paralela_step_0000.csv"
OMP_STEP100="${RUN_DIR}/omp/difusion_paralela_step_0100.csv"

[ -f "${SEQ_STEP0}" ] || { echo "Error: missing ${SEQ_STEP0}" >&2; exit 1; }
[ -f "${SEQ_STEP100}" ] || { echo "Error: missing ${SEQ_STEP100}" >&2; exit 1; }
[ -f "${OMP_STEP0}" ] || { echo "Error: missing ${OMP_STEP0}" >&2; exit 1; }
[ -f "${OMP_STEP100}" ] || { echo "Error: missing ${OMP_STEP100}" >&2; exit 1; }

cmp -s "${SEQ_STEP0}" "${OMP_STEP0}" || {
    echo "Error: sequential/openmp mismatch at initial saved snapshot." >&2
    exit 1
}

cmp -s "${SEQ_STEP100}" "${OMP_STEP100}" || {
    echo "Error: sequential/openmp mismatch at final saved snapshot." >&2
    exit 1
}

assert_uniform_hot() {
    file_path="$1"
    awk -F',' '
        BEGIN { rows = 0 }
        NF > 0 {
            rows++
            for (i = 1; i <= NF; i++) {
                if ($i != "700.000000") {
                    exit 1
                }
            }
        }
        END {
            if (rows != 2) {
                exit 1
            }
        }
    ' "${file_path}" || {
        echo "Error: unexpected deterministic values in ${file_path}" >&2
        exit 1
    }
}

assert_uniform_hot "${SEQ_STEP100}"
assert_uniform_hot "${OMP_STEP100}"

echo "Deterministic correctness test passed for sequential and OpenMP paths."
