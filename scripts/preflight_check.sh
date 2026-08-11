#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "==> Check JSON configs"
python3 -m json.tool configs/event_registry.json >/tmp/behavior_feature_event_registry.json
python3 -m json.tool configs/feature_spec.json >/tmp/behavior_feature_feature_spec.json

echo "==> Validate feature config"
python3 -m behavior_feature_engine.cli \
  --registry configs/event_registry.json \
  --spec configs/feature_spec.json \
  check-config

echo "==> Run tests"
python3 -m unittest discover -s tests -v

echo "==> Compile daily sample"
python3 -m behavior_feature_engine.cli \
  --registry configs/event_registry.json \
  --spec configs/feature_spec.json \
  compile \
  --run-date 20260810 \
  --grain daily \
  --out-dir build/sql

echo "==> Compile hourly sample"
python3 -m behavior_feature_engine.cli \
  --registry configs/event_registry.json \
  --spec configs/feature_spec.json \
  compile \
  --run-date 20260810 \
  --grain hourly \
  --run-hour 13 \
  --out-dir build/sql

echo "==> OK"

