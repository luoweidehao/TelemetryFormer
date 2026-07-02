#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

python main.py \
  --model TelemetryFormer \
  --dataset "${DATASET:-synthetic}" \
  --retrain \
  --epochs "${EPOCHS:-1}" \
  --no-cuda \
  --no-plots \
  --save-name "${SAVE_NAME:-telemetryformer_${DATASET:-synthetic}}" \
  --graph-threshold "${GRAPH_THRESHOLD:-0.5}" \
  --graph-topk "${GRAPH_TOPK:-5}" \
  --graph-alpha "${GRAPH_ALPHA:-0.3}" \
  --save-graph
