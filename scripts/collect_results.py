import argparse
import os
import shutil
from pathlib import Path

import pandas as pd


def collect_metrics(results_dir: Path) -> Path:
	metrics_path = results_dir / "metrics.csv"
	if not metrics_path.exists():
		raise FileNotFoundError(f"Missing metrics file: {metrics_path}")

	df = pd.read_csv(metrics_path)
	if "experiment" in df.columns:
		df = df.drop_duplicates(subset=["experiment"], keep="last")
	sort_cols = [c for c in ["dataset", "model", "experiment"] if c in df.columns]
	if sort_cols:
		df = df.sort_values(sort_cols)

	summary_path = results_dir / "metrics_summary.csv"
	df.to_csv(summary_path, index=False)
	return summary_path


def collect_figures(results_dir: Path) -> Path:
	figures_dir = results_dir / "figures"
	figures_dir.mkdir(parents=True, exist_ok=True)

	for pattern in ["*_topk_contribution.png", "dependencies/*_dependency.png"]:
		for src in results_dir.glob(pattern):
			dst = figures_dir / src.name
			shutil.copy2(src, dst)
	return figures_dir


def main():
	parser = argparse.ArgumentParser(description="Collect coursework metrics and figures.")
	parser.add_argument("--results-dir", default="results", help="directory containing experiment outputs")
	args = parser.parse_args()

	results_dir = Path(args.results_dir)
	summary_path = collect_metrics(results_dir)
	figures_dir = collect_figures(results_dir)
	print(f"Saved metric summary: {summary_path}")
	print(f"Collected figures in: {figures_dir}")


if __name__ == "__main__":
	main()
