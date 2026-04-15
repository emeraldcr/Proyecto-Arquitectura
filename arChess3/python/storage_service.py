"""Servicios de persistencia JSON y logs para arChess 3.0."""

from __future__ import annotations

import json
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

BASE_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = BASE_DIR / "data"
GAME_STATE_PATH = DATA_DIR / "game_state.json"
HINT_PATH = DATA_DIR / "hint.json"
MOVES_LOG_PATH = DATA_DIR / "moves.log"
CONFIG_PATH = DATA_DIR / "config.json"


@dataclass
class StateWriteResult:
    ok: bool
    message: str
    new_version: int | None = None


def utc_now_iso() -> str:
    return datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")


def ensure_data_dir() -> None:
    DATA_DIR.mkdir(parents=True, exist_ok=True)


def read_json(path: Path) -> dict[str, Any]:
    if not path.exists():
        return {}
    with path.open("r", encoding="utf-8") as f:
        return json.load(f)


def write_json(path: Path, payload: dict[str, Any]) -> None:
    with path.open("w", encoding="utf-8") as f:
        json.dump(payload, f, indent=2, ensure_ascii=False)
        f.write("\n")


def read_game_state() -> dict[str, Any]:
    return read_json(GAME_STATE_PATH)


def write_game_state(new_state: dict[str, Any], expected_version: int | None = None) -> StateWriteResult:
    ensure_data_dir()
    current = read_game_state()
    current_version = int(current.get("version", 0))

    if expected_version is not None and current_version != expected_version:
        return StateWriteResult(
            ok=False,
            message=f"Version conflict: current={current_version}, expected={expected_version}",
            new_version=current_version,
        )

    next_version = current_version + 1
    new_state["version"] = next_version
    new_state["updatedAt"] = utc_now_iso()
    write_json(GAME_STATE_PATH, new_state)
    return StateWriteResult(ok=True, message="state updated", new_version=next_version)


def append_move_log(move: str, turn: str, ply_number: int) -> None:
    ensure_data_dir()
    if turn == "w":
        line = f"{(ply_number // 2) + 1}. {move}\n"
    else:
        line = f"... {move}\n"
    with MOVES_LOG_PATH.open("a", encoding="utf-8") as f:
        f.write(line)


def read_config() -> dict[str, Any]:
    return read_json(CONFIG_PATH)


def write_hint(payload: dict[str, Any]) -> None:
    ensure_data_dir()
    write_json(HINT_PATH, payload)
