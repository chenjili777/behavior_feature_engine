from __future__ import annotations

import json
import unittest
from pathlib import Path

from behavior_feature_engine.sql_compiler import FeatureSqlCompiler


ROOT = Path(__file__).resolve().parents[1]


class CompileSmokeTest(unittest.TestCase):
    def test_daily_compile_outputs_expected_artifacts(self) -> None:
        registry = json.loads((ROOT / "configs/event_registry.json").read_text())
        spec = json.loads((ROOT / "configs/feature_spec.json").read_text())
        compiler = FeatureSqlCompiler(registry, spec)

        artifacts = compiler.compile_all("20260810", grain="daily")

        self.assertIn("create table if not exists", artifacts["ddl_sql"])
        self.assertIn("insert overwrite table", artifacts["feature_sql"])
        self.assertIn("bf_user_content_click_then_exit_rate_7d", artifacts["feature_sql"])
        self.assertIn("bf_user_confirmloan_page_quit_cnt_30d", artifacts["feature_sql"])

        lineage = json.loads(artifacts["lineage_json"])
        self.assertGreater(lineage["feature_count"], 100)
        self.assertEqual(lineage["grain"], "daily")

    def test_hourly_compile_requires_run_hour(self) -> None:
        registry = json.loads((ROOT / "configs/event_registry.json").read_text())
        spec = json.loads((ROOT / "configs/feature_spec.json").read_text())
        compiler = FeatureSqlCompiler(registry, spec)

        artifacts = compiler.compile_all("20260810", grain="hourly", run_hour=13)

        self.assertIn("2026-08-10 14:00:00", artifacts["feature_sql"])
        self.assertIn("login_hour <= 13", artifacts["feature_sql"])


if __name__ == "__main__":
    unittest.main()

