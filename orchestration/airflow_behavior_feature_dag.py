"""
Optional Airflow DAG template.

Replace DW_EXECUTOR with your warehouse command, for example a Hive/Spark SQL
wrapper. This file is intentionally a template and is not required for local
compilation.
"""

from __future__ import annotations

import os
from datetime import datetime, timedelta

from airflow import DAG
from airflow.operators.bash import BashOperator


PROJECT_DIR = os.environ.get(
    "BEHAVIOR_FEATURE_PROJECT_DIR",
    "/opt/behavior-feature-automation",
)


with DAG(
    dag_id="behavior_feature_auto_daily",
    start_date=datetime(2026, 8, 1),
    schedule="30 3 * * *",
    catchup=True,
    default_args={"retries": 1, "retry_delay": timedelta(minutes=10)},
    tags=["behavior", "features", "gio"],
) as dag:
    compile_sql = BashOperator(
        task_id="compile_sql",
        bash_command=(
            f"cd {PROJECT_DIR} && "
            "RUN_DATE='{{ ds_nodash }}' GRAIN=daily "
            "./scripts/compile_features.sh"
        ),
    )

    run_feature_sql = BashOperator(
        task_id="run_feature_sql",
        bash_command=(
            "echo 'Replace this with your warehouse executor for "
            "build/sql/generate_behavior_features_daily_{{ ds_nodash }}.sql'"
        ),
    )

    run_quality_sql = BashOperator(
        task_id="run_quality_sql",
        bash_command=(
            "echo 'Replace this with your warehouse executor for "
            "build/sql/check_behavior_features_daily_{{ ds_nodash }}.sql'"
        ),
    )

    compile_sql >> run_feature_sql >> run_quality_sql
