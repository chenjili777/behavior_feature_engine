from __future__ import annotations

import json
import re
from datetime import datetime
from pathlib import Path
from typing import Any


class ConfigError(ValueError):
    """Raised when registry or feature spec configuration is invalid."""


def load_json(path: str | Path) -> dict[str, Any]:
    config_path = Path(path)
    try:
        return json.loads(config_path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        raise ConfigError(f"Invalid JSON config: {config_path}: {exc}") from exc


def normalize_run_date(value: str) -> str:
    raw = value.strip()
    for fmt in ("%Y%m%d", "%Y-%m-%d"):
        try:
            return datetime.strptime(raw, fmt).strftime("%Y%m%d")
        except ValueError:
            pass
    raise ConfigError("run_date must be YYYYMMDD or YYYY-MM-DD")


def parse_run_date(value: str) -> datetime:
    return datetime.strptime(normalize_run_date(value), "%Y%m%d")


def sanitize_identifier(value: str) -> str:
    value = value.strip().lower()
    value = re.sub(r"[^0-9a-zA-Z_]+", "_", value)
    value = re.sub(r"_+", "_", value).strip("_")
    if not value:
        raise ConfigError("Identifier cannot be empty after sanitizing")
    if value[0].isdigit():
        value = f"f_{value}"
    return value


def sql_string(value: str) -> str:
    return "'" + value.replace("'", "''") + "'"


def require_mapping(config: dict[str, Any], key: str) -> dict[str, Any]:
    value = config.get(key)
    if not isinstance(value, dict):
        raise ConfigError(f"Missing object config: {key}")
    return value


def require_list(config: dict[str, Any], key: str) -> list[Any]:
    value = config.get(key)
    if not isinstance(value, list):
        raise ConfigError(f"Missing list config: {key}")
    return value


def all_events(registry: dict[str, Any]) -> list[dict[str, Any]]:
    normal = registry.get("normal_events", [])
    special = registry.get("special_events", [])
    if not isinstance(normal, list) or not isinstance(special, list):
        raise ConfigError("normal_events and special_events must be lists")
    return normal + special


def find_event(registry: dict[str, Any], name: str) -> dict[str, Any]:
    for event in all_events(registry):
        if event.get("name") == name:
            return event
    raise ConfigError(f"Unknown event in feature spec: {name}")


def find_events_by_semantic_group(
    registry: dict[str, Any], semantic_group: str
) -> list[dict[str, Any]]:
    matched = [
        event
        for event in registry.get("special_events", [])
        if event.get("semantic_group") == semantic_group
    ]
    if not matched:
        raise ConfigError(f"Unknown semantic_group in feature spec: {semantic_group}")
    return matched


def validate_registry(registry: dict[str, Any]) -> None:
    require_mapping(registry, "sources")
    seen: set[str] = set()
    for event in all_events(registry):
        name = event.get("name")
        if not isinstance(name, str) or not name:
            raise ConfigError("Every event must have a non-empty name")
        if name in seen:
            raise ConfigError(f"Duplicate event name: {name}")
        seen.add(name)

        aliases = event.get("aliases", [])
        if not isinstance(aliases, list):
            raise ConfigError(f"aliases must be a list for event: {name}")


def validate_feature_spec(spec: dict[str, Any]) -> None:
    require_mapping(spec, "output")
    windows = require_list(spec, "windows")
    if not windows:
        raise ConfigError("windows cannot be empty")
    for window in windows:
        if not isinstance(window, dict):
            raise ConfigError("Each window must be an object")
        if not window.get("name") or not isinstance(window.get("days"), int):
            raise ConfigError("Each window must contain name and integer days")
