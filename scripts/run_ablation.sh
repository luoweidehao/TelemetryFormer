#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

for threshold in 0.5 0.7; do
  python main.py \
    --model TelemetryFormer \
    --dataset synthetic \
    --retrain \
    --epochs "${EPOCHS:-1}" \
    --no-cuda \
    --no-plots \
    --save-name "ablation_dependency_t${threshold/./}_synthetic" \
    --graph-threshold "$threshold" \
    --graph-topk 0 \
    --save-graph
done
