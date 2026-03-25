#!/usr/bin/env python3
"""Generate a lightweight markdown benchmark report from summary CSV data."""

from __future__ import annotations

import argparse
import csv
import datetime as dt
from pathlib import Path
from typing import Dict, List


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Generate a benchmark markdown report from benchmark_summary.csv."
    )
    parser.add_argument(
        "--input",
        default="results/benchmarks/benchmark_summary.csv",
        help="Path to benchmark summary CSV input.",
    )
    parser.add_argument(
        "--output",
        default="results/figures/benchmark_report.md",
        help="Path to markdown report output.",
    )
    return parser.parse_args()


def load_rows(csv_path: Path) -> List[Dict[str, str]]:
    if not csv_path.exists():
        raise FileNotFoundError(f"Benchmark summary not found: {csv_path}")

    with csv_path.open("r", encoding="utf-8", newline="") as handle:
        reader = csv.DictReader(handle)
        rows = list(reader)

    required = {"implementation", "time_seconds", "w", "h", "dx", "dy"}
    if not rows:
        raise ValueError(f"No benchmark rows found in {csv_path}")
    if not required.issubset(rows[0].keys()):
        missing = sorted(required.difference(rows[0].keys()))
        raise ValueError(f"Missing required benchmark columns: {', '.join(missing)}")

    return rows


def build_report(rows: List[Dict[str, str]], source_path: Path) -> str:
    def row_time(row: Dict[str, str]) -> float:
        return float(row["time_seconds"])

    rows_sorted = sorted(rows, key=row_time)
    fastest = rows_sorted[0]
    timestamp = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")

    lines = [
        "# Benchmark Report",
        "",
        f"Generated at (UTC): {timestamp}",
        f"Source CSV: `{source_path.as_posix()}`",
        "",
        "| Implementation | Time (s) | w | h | dx | dy |",
        "|---|---:|---:|---:|---:|---:|",
    ]

    for row in rows_sorted:
        lines.append(
            "| {implementation} | {time_seconds} | {w} | {h} | {dx} | {dy} |".format(
                **row
            )
        )

    lines.extend(
        [
            "",
            f"Fastest implementation in this run: `{fastest['implementation']}` ({fastest['time_seconds']} s).",
            "",
            "This report is a lightweight reproducible summary, not a final performance claim.",
            "",
        ]
    )
    return "\n".join(lines)


def main() -> int:
    args = parse_args()
    input_path = Path(args.input)
    output_path = Path(args.output)

    rows = load_rows(input_path)
    report_text = build_report(rows, input_path)

    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text(report_text, encoding="utf-8")

    print(f"Report written to: {output_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
