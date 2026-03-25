#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "${SCRIPT_DIR}/.." && pwd)
OUTPUT_DIR_INPUT="${1:-${REPO_ROOT}/results/benchmarks}"
BUILD_DIR_INPUT="${2:-${REPO_ROOT}/build-bench}"

case "${OUTPUT_DIR_INPUT}" in
    /*|[A-Za-z]:/*) OUTPUT_DIR="${OUTPUT_DIR_INPUT}" ;;
    *) OUTPUT_DIR="${REPO_ROOT}/${OUTPUT_DIR_INPUT}" ;;
esac

case "${BUILD_DIR_INPUT}" in
    /*|[A-Za-z]:/*) BUILD_DIR="${BUILD_DIR_INPUT}" ;;
    *) BUILD_DIR="${REPO_ROOT}/${BUILD_DIR_INPUT}" ;;
esac

if ! command -v gcc >/dev/null 2>&1; then
    echo "Error: gcc was not found in PATH." >&2
    exit 1
fi

BIN_DIR="${BUILD_DIR}/bin"
RUN_DIR="${REPO_ROOT}/results/.benchmark_tmp"

mkdir -p "${BIN_DIR}" "${OUTPUT_DIR}"
rm -rf "${RUN_DIR}"
mkdir -p "${RUN_DIR}"

cleanup() {
    rm -rf "${RUN_DIR}"
}
trap cleanup EXIT INT TERM

# Build both targets explicitly to preserve separate code paths.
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
    echo "Error: failed to locate built benchmark executables." >&2
    exit 1
fi

# Tiny deterministic input keeps this script as a smoke benchmark scaffold.
INPUT_PAYLOAD="2\n2\n1\n1\n"

(cd "${RUN_DIR}" && printf "${INPUT_PAYLOAD}" | "${SEQ_EXE}" > sequential.log)
(cd "${RUN_DIR}" && printf "${INPUT_PAYLOAD}" | OMP_NUM_THREADS="${OMP_NUM_THREADS:-2}" "${OMP_EXE}" > openmp.log)

seq_time=$(sed -n 's/^Execution time: \([0-9][0-9.]*\) seconds$/\1/p' "${RUN_DIR}/sequential.log" | tail -n 1)
omp_time=$(sed -n 's/^Execution time: \([0-9][0-9.]*\) seconds$/\1/p' "${RUN_DIR}/openmp.log" | tail -n 1)

if [ -z "${seq_time}" ] || [ -z "${omp_time}" ]; then
    echo "Error: failed to parse execution times from benchmark logs." >&2
    exit 1
fi

summary_csv="${OUTPUT_DIR}/benchmark_summary.csv"
summary_md="${OUTPUT_DIR}/benchmark_summary.md"
generated_at=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

cat > "${summary_csv}" <<EOF
implementation,time_seconds,w,h,dx,dy
sequential,${seq_time},2,2,1,1
openmp,${omp_time},2,2,1,1
EOF

cat > "${summary_md}" <<EOF
# Benchmark Summary

Generated at (UTC): ${generated_at}

Input used: \`w=2, h=2, dx=1, dy=1\`

| Implementation | Time (s) |
|---|---|
| Sequential | ${seq_time} |
| OpenMP | ${omp_time} |

This summary is a lightweight reproducible scaffold, not a performance claim.
EOF

echo "Benchmark summary written to:"
echo "  ${summary_csv}"
echo "  ${summary_md}"
