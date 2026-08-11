#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

RUN_DATE="${RUN_DATE:-}"
GRAIN="${GRAIN:-daily}"
RUN_HOUR="${RUN_HOUR:-}"
OUT_DIR="${OUT_DIR:-build/sql}"

if [[ -z "$RUN_DATE" ]]; then
  echo "RUN_DATE is required, for example RUN_DATE=20260810" >&2
  exit 2
fi

python3 -m behavior_feature_engine.cli \
  --registry configs/event_registry.json \
  --spec configs/feature_spec.json \
  check-config

if [[ "$GRAIN" == "hourly" ]]; then
  if [[ -z "$RUN_HOUR" ]]; then
    echo "RUN_HOUR is required when GRAIN=hourly" >&2
    exit 2
  fi
  python3 -m behavior_feature_engine.cli \
    --registry configs/event_registry.json \
    --spec configs/feature_spec.json \
    compile \
    --run-date "$RUN_DATE" \
    --grain hourly \
    --run-hour "$RUN_HOUR" \
    --out-dir "$OUT_DIR"
else
  python3 -m behavior_feature_engine.cli \
    --registry configs/event_registry.json \
    --spec configs/feature_spec.json \
    compile \
    --run-date "$RUN_DATE" \
    --grain daily \
    --out-dir "$OUT_DIR"
fi

