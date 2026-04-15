"""Servicio puente para sincronización por archivo/versionado entre clientes."""

from __future__ import annotations

import argparse
import json
from pathlib import Path

from storage_service import (
    append_move_log,
    read_game_state,
    utc_now_iso,
    write_game_state,
)

BASE_DIR = Path(__file__).resolve().parent.parent
ASM_DIR = BASE_DIR / "asm"
SYNC_CACHE_PATH = ASM_DIR / "sync_cache.json"


def default_state() -> dict:
    return {
        "gameId": "abc123",
        "version": 0,
        "turn": "w",
        "board": "rnbqkbnrpppppppp................................PPPPPPPPRNBQKBNR",
        "lastMove": "",
        "updatedAt": utc_now_iso(),
        "status": "ongoing",
        "whiteTimeSec": 900,
        "blackTimeSec": 900,
        "sessionToken": "TOKEN123",
    }


def action_load() -> int:
    state = read_game_state()
    if not state:
        state = default_state()
        result = write_game_state(state, expected_version=0)
        if not result.ok:
            print(result.message)
            return 1
        state = read_game_state()

    SYNC_CACHE_PATH.write_text(json.dumps(state, indent=2), encoding="utf-8")
    print(f"loaded version={state.get('version', 0)}")
    return 0


def action_save() -> int:
    if not SYNC_CACHE_PATH.exists():
        print("sync_cache.json no existe; ejecute load primero")
        return 1

    cache_state = json.loads(SYNC_CACHE_PATH.read_text(encoding="utf-8"))
    expected_version = int(cache_state.get("version", 0))
    result = write_game_state(cache_state, expected_version=expected_version)
    if not result.ok:
        print(result.message)
        return 2

    cache_state["version"] = result.new_version
    cache_state["updatedAt"] = utc_now_iso()
    SYNC_CACHE_PATH.write_text(json.dumps(cache_state, indent=2), encoding="utf-8")
    print(f"saved version={result.new_version}")
    return 0


def action_append_log() -> int:
    state = read_game_state()
    move = state.get("lastMove", "")
    turn = state.get("turn", "w")
    ply = int(state.get("version", 1))
    if not move:
        print("lastMove vacío; no se agrega log")
        return 0
    append_move_log(move, turn, ply)
    print(f"logged {move}")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="arChess sync service")
    parser.add_argument("action", choices=["load", "save", "append-log"])
    args = parser.parse_args()

    if args.action == "load":
        return action_load()
    if args.action == "save":
        return action_save()
    if args.action == "append-log":
        return action_append_log()
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
