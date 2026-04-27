SHELL := /bin/sh

.PHONY: build smoke test benchmark report clean

BUILD_DIR ?= build
BENCH_DIR ?= results/benchmarks
PYTHON ?= python3

build:
	sh scripts/build.sh $(BUILD_DIR)

smoke:
	sh scripts/smoke_test.sh $(BUILD_DIR)

test:
	sh tests/deterministic_correctness.sh build-test-correctness

benchmark:
	sh scripts/run_benchmarks.sh $(BENCH_DIR) build-bench

report:
	$(PYTHON) scripts/plot_results.py --input $(BENCH_DIR)/benchmark_summary.csv --output results/figures/benchmark_report.md

clean:
	rm -rf build build-* results/.smoke_validation results/.test_validation results/.benchmark_tmp
