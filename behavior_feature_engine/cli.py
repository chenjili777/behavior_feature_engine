from __future__ import annotations

import argparse
from pathlib import Path

from .config import ConfigError, load_json
from .sql_compiler import FeatureSqlCompiler


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Compile automated behavior tracking feature SQL."
    )
    parser.add_argument(
        "--registry",
        default="configs/event_registry.json",
        help="Path to event registry JSON.",
    )
    parser.add_argument(
        "--spec",
        default="configs/feature_spec.json",
        help="Path to feature spec JSON.",
    )

    subparsers = parser.add_subparsers(dest="command", required=True)

    check = subparsers.add_parser("check-config", help="Validate registry and spec.")
    check.set_defaults(func=cmd_check_config)

    compile_cmd = subparsers.add_parser(
        "compile", help="Compile DDL, feature SQL, quality SQL, and lineage JSON."
    )
    compile_cmd.add_argument("--run-date", required=True, help="YYYYMMDD or YYYY-MM-DD.")
    compile_cmd.add_argument(
        "--grain", choices=["daily", "hourly"], default="daily", help="Run grain."
    )
    compile_cmd.add_argument(
        "--run-hour", type=int, default=None, help="0-23, required when grain=hourly."
    )
    compile_cmd.add_argument(
        "--out-dir", default="build/sql", help="Directory for generated artifacts."
    )
    compile_cmd.set_defaults(func=cmd_compile)
    return parser


def load_compiler(args: argparse.Namespace) -> FeatureSqlCompiler:
    registry = load_json(args.registry)
    spec = load_json(args.spec)
    return FeatureSqlCompiler(registry, spec)


def cmd_check_config(args: argparse.Namespace) -> int:
    load_compiler(args)
    print("OK: registry and feature spec are valid.")
    return 0


def cmd_compile(args: argparse.Namespace) -> int:
    compiler = load_compiler(args)
    paths = compiler.write_artifacts(
        out_dir=Path(args.out_dir),
        run_date=args.run_date,
        grain=args.grain,
        run_hour=args.run_hour,
    )
    for name, path in paths.items():
        print(f"{name}: {path}")
    return 0


def main() -> int:
    parser = build_parser()
    args = parser.parse_args()
    try:
        return args.func(args)
    except ConfigError as exc:
        parser.exit(2, f"config error: {exc}\n")


if __name__ == "__main__":
    raise SystemExit(main())
