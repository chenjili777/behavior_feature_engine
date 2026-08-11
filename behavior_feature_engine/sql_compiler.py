from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timedelta
from pathlib import Path
from typing import Any

from .config import (
    ConfigError,
    find_event,
    find_events_by_semantic_group,
    normalize_run_date,
    parse_run_date,
    sanitize_identifier,
    sql_string,
    validate_feature_spec,
    validate_registry,
)


@dataclass(frozen=True)
class CompileContext:
    run_date: str
    grain: str
    feature_end: datetime
    feature_end_sql: str
    min_partition_date: str
    run_hour: int | None


@dataclass(frozen=True)
class Window:
    name: str
    days: int
    start_date: str
    start_ts: str
    start_hour: int


@dataclass(frozen=True)
class FeatureColumn:
    name: str
    source_alias: str
    sql_type: str
    default_sql: str | None = None
    description: str = ""


@dataclass(frozen=True)
class SqlPlan:
    ctes: list[str]
    joins: list[str]
    columns: list[FeatureColumn]
    entity_sources: list[str]


class FeatureSqlCompiler:
    """Compile registry and feature spec into incremental Hive/Spark SQL."""

    def __init__(self, registry: dict[str, Any], spec: dict[str, Any]) -> None:
        validate_registry(registry)
        validate_feature_spec(spec)
        self.registry = registry
        self.spec = spec

    def compile_all(
        self, run_date: str, grain: str = "daily", run_hour: int | None = None
    ) -> dict[str, str]:
        ctx = self._build_context(run_date, grain, run_hour)
        plan = self._build_plan(ctx)
        return {
            "ddl_sql": self.compile_ddl(plan),
            "feature_sql": self.compile_feature_sql(ctx, plan),
            "quality_sql": self.compile_quality_sql(ctx, plan),
            "lineage_json": self.compile_lineage_json(ctx, plan),
        }

    def compile_ddl(self, plan: SqlPlan) -> str:
        output = self.spec["output"]
        output_table = output["feature_table"]
        entity_col = output.get("entity_column", "mid")
        lines = [
            f"create table if not exists {output_table} (",
            f"  {entity_col} string comment '特征实体ID，默认对应APP mid',",
            "  feature_time timestamp comment '特征计算截止时间，所有行为必须早于该时间',",
        ]
        for index, column in enumerate(plan.columns):
            comma = "," if index < len(plan.columns) - 1 else ""
            comment = column.description or column.name
            lines.append(
                f"  {column.name} {column.sql_type} comment {sql_string(comment)}{comma}"
            )
        lines.extend(
            [
                ")",
                "partitioned by (data_date string)",
                "stored as parquet",
                ";",
            ]
        )
        return "\n".join(lines)

    def compile_feature_sql(self, ctx: CompileContext, plan: SqlPlan) -> str:
        output = self.spec["output"]
        output_table = output["feature_table"]
        entity_col = output.get("entity_column", "mid")

        ctes = ",\n\n".join(plan.ctes)
        entity_unions = "\n  union\n  ".join(plan.entity_sources)
        joins = "\n".join(plan.joins)

        select_columns = [
            f"  b.entity_id as {entity_col}",
            f"  cast({sql_string(ctx.feature_end_sql)} as timestamp) as feature_time",
        ]
        for column in plan.columns:
            source = f"{column.source_alias}.{column.name}"
            if column.default_sql is None:
                expr = source
            else:
                expr = f"coalesce({source}, {column.default_sql})"
            select_columns.append(f"  {expr} as {column.name}")

        select_sql = ",\n".join(select_columns)
        return f"""insert overwrite table {output_table} partition (data_date={sql_string(ctx.run_date)})
with
{ctes},

entity_base as (
  {entity_unions}
)
select
{select_sql}
from entity_base b
{joins}
;"""

    def compile_quality_sql(self, ctx: CompileContext, plan: SqlPlan) -> str:
        output = self.spec["output"]
        output_table = output["feature_table"]
        entity_col = output.get("entity_column", "mid")

        selected = plan.columns[: self.spec.get("quality", {}).get("max_columns", 80)]
        metrics = [
            "  data_date",
            "  count(1) as row_cnt",
            f"  count(distinct {entity_col}) as entity_cnt",
            f"  sum(case when {entity_col} is null then 1 else 0 end) as entity_null_cnt",
        ]
        for column in selected:
            metrics.append(
                f"  sum(case when {column.name} is null then 1 else 0 end) "
                f"as {column.name}_null_cnt"
            )
            if column.sql_type in ("bigint", "double"):
                metrics.append(
                    f"  sum(case when {column.name} = 0 then 1 else 0 end) "
                    f"as {column.name}_zero_cnt"
                )
                metrics.append(f"  avg(cast({column.name} as double)) as {column.name}_avg")

        metric_sql = ",\n".join(metrics)
        return f"""select
{metric_sql}
from {output_table}
where data_date = {sql_string(ctx.run_date)}
group by data_date
;"""

    def compile_lineage_json(self, ctx: CompileContext, plan: SqlPlan) -> str:
        import json

        sources = self.registry["sources"]
        payload = {
            "run_date": ctx.run_date,
            "grain": ctx.grain,
            "run_hour": ctx.run_hour,
            "feature_end": ctx.feature_end_sql,
            "output_table": self.spec["output"]["feature_table"],
            "source_tables": {
                name: source.get("table") for name, source in sources.items()
            },
            "feature_count": len(plan.columns),
            "features": [
                {
                    "name": column.name,
                    "type": column.sql_type,
                    "source_alias": column.source_alias,
                    "description": column.description,
                }
                for column in plan.columns
            ],
        }
        return json.dumps(payload, ensure_ascii=False, indent=2)

    def write_artifacts(
        self,
        out_dir: str | Path,
        run_date: str,
        grain: str = "daily",
        run_hour: int | None = None,
    ) -> dict[str, Path]:
        artifacts = self.compile_all(run_date, grain, run_hour)
        output_dir = Path(out_dir)
        output_dir.mkdir(parents=True, exist_ok=True)

        stamp = normalize_run_date(run_date)
        suffix = f"{grain}_{stamp}" + (f"_{run_hour:02d}" if run_hour is not None else "")
        paths = {
            "ddl_sql": output_dir / f"create_behavior_features_{suffix}.sql",
            "feature_sql": output_dir / f"generate_behavior_features_{suffix}.sql",
            "quality_sql": output_dir / f"check_behavior_features_{suffix}.sql",
            "lineage_json": output_dir / f"behavior_features_lineage_{suffix}.json",
        }
        for key, path in paths.items():
            path.write_text(artifacts[key] + "\n", encoding="utf-8")
        return paths

    def _build_context(
        self, run_date: str, grain: str, run_hour: int | None
    ) -> CompileContext:
        grain = grain.lower()
        if grain not in {"daily", "hourly"}:
            raise ConfigError("grain must be daily or hourly")
        normalized = normalize_run_date(run_date)
        run_dt = parse_run_date(normalized)

        if grain == "daily":
            feature_end = run_dt + timedelta(days=1)
            normalized_hour = None
        else:
            if run_hour is None or run_hour < 0 or run_hour > 23:
                raise ConfigError("hourly grain requires --run-hour between 0 and 23")
            feature_end = run_dt + timedelta(hours=run_hour + 1)
            normalized_hour = run_hour

        max_days = max(window["days"] for window in self.spec["windows"])
        min_partition_date = (feature_end - timedelta(days=max_days)).strftime("%Y%m%d")
        return CompileContext(
            run_date=normalized,
            grain=grain,
            feature_end=feature_end,
            feature_end_sql=feature_end.strftime("%Y-%m-%d %H:%M:%S"),
            min_partition_date=min_partition_date,
            run_hour=normalized_hour,
        )

    def _build_plan(self, ctx: CompileContext) -> SqlPlan:
        ctes: list[str] = [self._source_events_cte(ctx)]
        entity_sources = ["select entity_id from source_events"]
        joins: list[str] = []
        columns: list[FeatureColumn] = []

        event_cte, event_columns = self._event_feature_cte(ctx)
        if event_columns:
            ctes.append(event_cte)
            joins.append("left join event_features e on b.entity_id = e.entity_id")
            columns.extend(event_columns)

        combo_ctes, combo_columns = self._combined_feature_ctes(ctx)
        ctes.extend(combo_ctes)
        for alias in sorted({column.source_alias for column in combo_columns}):
            joins.append(f"left join {alias} {alias} on b.entity_id = {alias}.entity_id")
        columns.extend(combo_columns)

        page_source_cte, page_feature_cte, page_columns = self._page_feature_ctes(ctx)
        if page_columns:
            ctes.append(page_source_cte)
            ctes.append(page_feature_cte)
            joins.append("left join page_features p on b.entity_id = p.entity_id")
            entity_sources.append("select entity_id from page_duration_source")
            columns.extend(page_columns)

        if len(columns) != len({column.name for column in columns}):
            duplicates = [
                column.name
                for column in columns
                if sum(1 for item in columns if item.name == column.name) > 1
            ]
            raise ConfigError(f"Duplicate feature column names: {sorted(set(duplicates))}")

        return SqlPlan(
            ctes=ctes, joins=joins, columns=columns, entity_sources=entity_sources
        )

    def _source_events_cte(self, ctx: CompileContext) -> str:
        source = self.registry["sources"]["canonical_events"]
        table = source["table"]
        columns = source["columns"]

        def col(name: str, default: str) -> str:
            return columns.get(name) or default

        partition_col = col("data_date", "data_date")
        entity_col = col("entity_id", "mid")
        event_time_col = col("event_time", "time")
        event_name_col = col("event_name", "event_name")
        extra_filters = source.get("where", [])
        if not isinstance(extra_filters, list):
            raise ConfigError("sources.canonical_events.where must be a list when set")
        extra_filter_sql = "".join(f"\n    and {condition}" for condition in extra_filters)

        optional_columns = {
            "session_id": "cast(null as string)",
            "page_code": "cast(null as string)",
            "content_id": "cast(null as string)",
            "item_id": "cast(null as string)",
            "order_id": "cast(null as string)",
            "duration_sec": "cast(null as double)",
            "scroll_depth": "cast(null as double)",
            "idle_duration_sec": "cast(null as double)",
            "amount": "cast(null as double)",
            "app_version": "cast(null as string)",
            "channel": "cast(null as string)",
        }

        optional_select = []
        for alias, default in optional_columns.items():
            expr = columns.get(alias, default)
            cast_type = "double" if "double" in default else "string"
            optional_select.append(f"    cast({expr} as {cast_type}) as {alias}")

        optional_sql = ",\n".join(optional_select)
        return f"""source_events as (
  select
    cast({entity_col} as string) as entity_id,
    cast({event_time_col} as timestamp) as event_time,
    cast({event_name_col} as string) as event_name,
    cast({partition_col} as string) as data_date,
{optional_sql},
    concat(
      cast({entity_col} as string),
      '|',
      cast({event_time_col} as string),
      '|',
      coalesce(cast({event_name_col} as string), ''),
      '|',
      coalesce(cast({columns.get("session_id", "''")} as string), '')
    ) as hit_id
  from {table}
  where cast({partition_col} as string) between {sql_string(ctx.min_partition_date)} and {sql_string(ctx.run_date)}
    and cast({event_time_col} as timestamp) < cast({sql_string(ctx.feature_end_sql)} as timestamp)
    and {entity_col} is not null{extra_filter_sql}
)"""

    def _event_feature_cte(
        self, ctx: CompileContext
    ) -> tuple[str, list[FeatureColumn]]:
        feature_blocks = []
        feature_blocks.extend(self.spec.get("normal_features", []))
        feature_blocks.extend(self.spec.get("special_features", []))

        expressions: list[str] = []
        columns: list[FeatureColumn] = []
        for feature in feature_blocks:
            if not feature.get("enabled", True):
                continue
            condition = self._condition_for_feature(feature)
            base_name = sanitize_identifier(feature["name"])
            windows = self._windows(feature.get("windows"), ctx)
            for window in windows:
                time_condition = self._event_time_condition(window, ctx)
                for aggregation in feature.get("aggregations", ["count"]):
                    suffix, expression, sql_type, default_sql = self._event_aggregation(
                        aggregation, condition, time_condition, ctx
                    )
                    column_name = f"bf_user_{base_name}_{suffix}_{window.name}"
                    expressions.append(f"    {expression} as {column_name}")
                    columns.append(
                        FeatureColumn(
                            name=column_name,
                            source_alias="e",
                            sql_type=sql_type,
                            default_sql=default_sql,
                            description=feature.get("description", ""),
                        )
                    )

        if not expressions:
            return "", []

        return (
            "event_features as (\n"
            "  select\n"
            "    entity_id,\n"
            + ",\n".join(expressions)
            + "\n  from source_events\n"
            "  group by entity_id\n"
            ")",
            columns,
        )

    def _combined_feature_ctes(
        self, ctx: CompileContext
    ) -> tuple[list[str], list[FeatureColumn]]:
        ctes: list[str] = []
        columns: list[FeatureColumn] = []
        for index, combo in enumerate(self.spec.get("combined_features", []), start=1):
            if not combo.get("enabled", True):
                continue
            alias = f"c{index}"
            base_name = sanitize_identifier(combo["name"])
            first_condition = self._event_condition(find_event(self.registry, combo["first_event"]))
            relation_event = combo.get("second_event") or combo.get("without_event")
            if not relation_event:
                raise ConfigError(f"combined feature requires second_event or without_event: {base_name}")
            second_condition = self._event_condition(
                find_event(self.registry, relation_event), table_alias="b"
            )
            within_seconds = int(combo.get("within_seconds", 60))
            same_session = combo.get("same_session", True)
            is_without = "without_event" in combo
            session_condition = (
                "and coalesce(f.session_id, '') = coalesce(b.session_id, '')"
                if same_session
                else ""
            )
            first_cte = f"""{alias}_first as (
  select entity_id, hit_id, event_time, data_date, session_id
  from source_events
  where {first_condition}
)"""
            hit_cte = f"""{alias}_hits as (
  select f.entity_id, f.hit_id, f.data_date
  from {alias}_first f
  join source_events b
    on f.entity_id = b.entity_id
   {session_condition}
   and unix_timestamp(b.event_time) > unix_timestamp(f.event_time)
   and unix_timestamp(b.event_time) <= unix_timestamp(f.event_time) + {within_seconds}
   and {second_condition}
  group by f.entity_id, f.hit_id, f.data_date
)"""

            expressions: list[str] = []
            windows = self._windows(combo.get("windows"), ctx)
            for window in windows:
                window_condition = self._partition_window_condition("f", window, ctx)
                numerator = (
                    f"count(distinct case when {window_condition} then f.hit_id end) "
                    f"- count(distinct case when {window_condition} then h.hit_id end)"
                    if is_without
                    else f"count(distinct case when {window_condition} then h.hit_id end)"
                )
                denominator = f"count(distinct case when {window_condition} then f.hit_id end)"
                for aggregation in combo.get("aggregations", ["count", "rate"]):
                    metric = aggregation.lower()
                    if metric == "count":
                        suffix = "cnt"
                        expression = numerator
                        sql_type = "bigint"
                        default = "0"
                    elif metric == "rate":
                        suffix = "rate"
                        expression = (
                            f"case when {denominator} = 0 then null "
                            f"else cast(({numerator}) as double) / {denominator} end"
                        )
                        sql_type = "double"
                        default = None
                    else:
                        raise ConfigError(
                            f"Unsupported combined aggregation {aggregation}: {base_name}"
                        )
                    column_name = f"bf_user_{base_name}_{suffix}_{window.name}"
                    expressions.append(f"    {expression} as {column_name}")
                    columns.append(
                        FeatureColumn(
                            name=column_name,
                            source_alias=alias,
                            sql_type=sql_type,
                            default_sql=default,
                            description=combo.get("description", ""),
                        )
                    )

            feature_cte = (
                f"{alias} as (\n"
                "  select\n"
                "    f.entity_id,\n"
                + ",\n".join(expressions)
                + f"\n  from {alias}_first f\n"
                + f"  left join {alias}_hits h on f.entity_id = h.entity_id and f.hit_id = h.hit_id\n"
                "  group by f.entity_id\n"
                ")"
            )
            ctes.extend([first_cte, hit_cte, feature_cte])
        return ctes, columns

    def _page_feature_ctes(
        self, ctx: CompileContext
    ) -> tuple[str, str, list[FeatureColumn]]:
        page_features = [
            feature
            for feature in self.spec.get("page_duration_features", [])
            if feature.get("enabled", True)
        ]
        if not page_features:
            return "", "", []

        source = self.registry["sources"]["page_duration_hourly"]
        table = source["table"]
        source_columns = source["columns"]
        partition_col = source_columns.get("data_date", "data_date")
        entity_col = source_columns.get("entity_id", "mid")
        hour_col = source_columns.get("login_hour", "login_hour")

        metric_fields = sorted(
            {
                metric["source_field"]
                for feature in page_features
                for metric in feature.get("metrics", [])
            }
        )
        metric_selects = [
            f"    cast({field} as double) as {field}" for field in metric_fields
        ]
        if not metric_selects:
            raise ConfigError("page_duration_features requires at least one metric")
        metric_select_sql = ",\n".join(metric_selects)

        hour_filter = ""
        if ctx.grain == "hourly":
            hour_filter = (
                f"\n    and (cast({partition_col} as string) < {sql_string(ctx.run_date)} "
                f"or cast({hour_col} as int) <= {ctx.run_hour})"
            )

        page_source_cte = f"""page_duration_source as (
  select
    cast({entity_col} as string) as entity_id,
    cast({partition_col} as string) as data_date,
    cast({hour_col} as int) as login_hour,
{metric_select_sql}
  from {table}
  where cast({partition_col} as string) between {sql_string(ctx.min_partition_date)} and {sql_string(ctx.run_date)}{hour_filter}
    and {entity_col} is not null
)"""

        expressions: list[str] = []
        columns: list[FeatureColumn] = []
        for feature in page_features:
            base_name = sanitize_identifier(feature["name"])
            windows = self._windows(feature.get("windows"), ctx)
            for window in windows:
                condition = self._page_window_condition(window, ctx)
                for metric in feature.get("metrics", []):
                    source_field = metric["source_field"]
                    agg = metric.get("aggregation", "sum").lower()
                    suffix = sanitize_identifier(metric.get("suffix", f"{source_field}_{agg}"))
                    if agg == "sum":
                        expression = (
                            f"sum(case when {condition} then coalesce({source_field}, 0.0) else 0.0 end)"
                        )
                        sql_type = "double"
                        default = "0.0"
                    elif agg == "avg":
                        expression = f"avg(case when {condition} then {source_field} end)"
                        sql_type = "double"
                        default = None
                    elif agg == "max":
                        expression = f"max(case when {condition} then {source_field} end)"
                        sql_type = "double"
                        default = None
                    else:
                        raise ConfigError(f"Unsupported page metric aggregation: {agg}")
                    column_name = f"bf_user_{base_name}_{suffix}_{window.name}"
                    expressions.append(f"    {expression} as {column_name}")
                    columns.append(
                        FeatureColumn(
                            name=column_name,
                            source_alias="p",
                            sql_type=sql_type,
                            default_sql=default,
                            description=feature.get("description", ""),
                        )
                    )

        page_feature_cte = (
            "page_features as (\n"
            "  select\n"
            "    entity_id,\n"
            + ",\n".join(expressions)
            + "\n  from page_duration_source\n"
            "  group by entity_id\n"
            ")"
        )
        return page_source_cte, page_feature_cte, columns

    def _condition_for_feature(self, feature: dict[str, Any]) -> str:
        if "event" in feature:
            return self._event_condition(find_event(self.registry, feature["event"]))
        if "events" in feature:
            return "(" + " or ".join(
                self._event_condition(find_event(self.registry, name))
                for name in feature["events"]
            ) + ")"
        if "semantic_group" in feature:
            events = find_events_by_semantic_group(self.registry, feature["semantic_group"])
            return "(" + " or ".join(self._event_condition(event) for event in events) + ")"
        raise ConfigError(f"Feature requires event, events, or semantic_group: {feature}")

    def _event_condition(
        self, event: dict[str, Any], table_alias: str | None = None
    ) -> str:
        event_name_col = f"{table_alias}.event_name" if table_alias else "event_name"
        aliases = event.get("aliases") or [event["name"]]
        conditions = []
        for alias in aliases:
            if "*" in alias:
                conditions.append(
                    f"{event_name_col} like "
                    + sql_string(alias.replace("%", "\\%").replace("*", "%"))
                )
            else:
                conditions.append(f"{event_name_col} = {sql_string(alias)}")
        return "(" + " or ".join(conditions) + ")"

    def _event_aggregation(
        self,
        aggregation: str,
        condition: str,
        time_condition: str,
        ctx: CompileContext,
    ) -> tuple[str, str, str, str | None]:
        full_condition = f"({condition} and {time_condition})"
        agg = aggregation.lower()
        if agg == "count":
            return (
                "cnt",
                f"sum(case when {full_condition} then 1 else 0 end)",
                "bigint",
                "0",
            )
        if agg == "active_days":
            return (
                "active_days",
                f"count(distinct case when {full_condition} then data_date end)",
                "bigint",
                "0",
            )
        if agg == "recency_hours":
            return (
                "recency_hours",
                f"min(case when {full_condition} then "
                f"(unix_timestamp(cast({sql_string(ctx.feature_end_sql)} as timestamp)) "
                f"- unix_timestamp(event_time)) / 3600.0 end)",
                "double",
                None,
            )
        for prefix in ("distinct:", "sum:", "avg:", "max:", "min:"):
            if agg.startswith(prefix):
                field = sanitize_identifier(agg.split(":", 1)[1])
                op = prefix[:-1]
                suffix = f"{field}_{'cnt' if op == 'distinct' else op}"
                if op == "distinct":
                    expression = (
                        f"count(distinct case when {full_condition} then cast({field} as string) end)"
                    )
                    return suffix, expression, "bigint", "0"
                if op == "sum":
                    expression = (
                        f"sum(case when {full_condition} then coalesce(cast({field} as double), 0.0) "
                        "else 0.0 end)"
                    )
                    return suffix, expression, "double", "0.0"
                expression = f"{op}(case when {full_condition} then cast({field} as double) end)"
                return suffix, expression, "double", None
        raise ConfigError(f"Unsupported event aggregation: {aggregation}")

    def _windows(self, names: list[str] | None, ctx: CompileContext) -> list[Window]:
        configured = self.spec["windows"]
        if names:
            selected = [window for window in configured if window["name"] in set(names)]
            missing = set(names) - {window["name"] for window in selected}
            if missing:
                raise ConfigError(f"Unknown window names: {sorted(missing)}")
        else:
            selected = configured

        windows: list[Window] = []
        for window in selected:
            start = ctx.feature_end - timedelta(days=window["days"])
            window_name = sanitize_identifier(window["name"])
            if str(window["name"]).strip()[:1].isdigit() and window_name.startswith("f_"):
                window_name = window_name[2:]
            windows.append(
                Window(
                    name=window_name,
                    days=window["days"],
                    start_date=start.strftime("%Y%m%d"),
                    start_ts=start.strftime("%Y-%m-%d %H:%M:%S"),
                    start_hour=start.hour,
                )
            )
        return windows

    def _event_time_condition(self, window: Window, ctx: CompileContext) -> str:
        return (
            f"data_date between {sql_string(window.start_date)} and {sql_string(ctx.run_date)} "
            f"and event_time >= cast({sql_string(window.start_ts)} as timestamp) "
            f"and event_time < cast({sql_string(ctx.feature_end_sql)} as timestamp)"
        )

    def _partition_window_condition(
        self, alias: str, window: Window, ctx: CompileContext
    ) -> str:
        return (
            f"{alias}.data_date between {sql_string(window.start_date)} and {sql_string(ctx.run_date)} "
            f"and {alias}.event_time >= cast({sql_string(window.start_ts)} as timestamp) "
            f"and {alias}.event_time < cast({sql_string(ctx.feature_end_sql)} as timestamp)"
        )

    def _page_window_condition(self, window: Window, ctx: CompileContext) -> str:
        if ctx.grain == "daily":
            return (
                f"data_date between {sql_string(window.start_date)} and {sql_string(ctx.run_date)}"
            )
        return (
            f"data_date between {sql_string(window.start_date)} and {sql_string(ctx.run_date)} "
            f"and (data_date > {sql_string(window.start_date)} or login_hour >= {window.start_hour}) "
            f"and (data_date < {sql_string(ctx.run_date)} or login_hour <= {ctx.run_hour})"
        )
