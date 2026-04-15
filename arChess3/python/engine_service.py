"""Integración con motor de ajedrez (Stockfish) para hints y modo IA."""

from __future__ import annotations

import argparse
from pathlib import Path

import chess
import chess.engine

from storage_service import read_config, read_game_state, write_hint


def board_from_state(board_str: str) -> chess.Board:
    if len(board_str) != 64:
        raise ValueError("board string must have length 64")
    rows = [board_str[i : i + 8] for i in range(0, 64, 8)]
    fen_rows = []
    for row in rows:
        empty = 0
        fen_row = ""
        for c in row:
            if c == ".":
                empty += 1
            else:
                if empty:
                    fen_row += str(empty)
                    empty = 0
                fen_row += c
        if empty:
            fen_row += str(empty)
        fen_rows.append(fen_row)
    return chess.Board("/".join(fen_rows) + " w - - 0 1")


def get_engine_path() -> str | None:
    cfg = read_config()
    return cfg.get("stockfishPath")


def request_engine_move(depth: int = 8) -> dict:
    state = read_game_state()
    game_id = state.get("gameId", "unknown")
    version = int(state.get("version", 0))
    board_str = state.get("board", "")
    turn = state.get("turn", "w")

    board = board_from_state(board_str)
    board.turn = chess.WHITE if turn == "w" else chess.BLACK

    engine_path = get_engine_path()
    if not engine_path or not Path(engine_path).exists():
        raise FileNotFoundError("Stockfish no configurado. Defina stockfishPath en data/config.json")

    with chess.engine.SimpleEngine.popen_uci(engine_path) as engine:
        info = engine.analyse(board, chess.engine.Limit(depth=depth), multipv=1)
        result = engine.play(board, chess.engine.Limit(depth=depth))

    score = info.get("score")
    score_cp = score.white().score(mate_score=100000) if score else 0
    pv = [mv.uci() for mv in info.get("pv", [])][:6]

    payload = {
        "gameId": game_id,
        "basedOnVersion": version,
        "bestMove": result.move.uci(),
        "scoreCp": score_cp,
        "depth": depth,
        "pv": pv,
    }
    write_hint(payload)
    return payload


def main() -> int:
    parser = argparse.ArgumentParser(description="arChess engine service")
    parser.add_argument("action", choices=["hint", "best-move"])
    parser.add_argument("--depth", type=int, default=8)
    args = parser.parse_args()

    payload = request_engine_move(depth=args.depth)
    print(f"ok: {payload['bestMove']} depth={payload['depth']} scoreCp={payload['scoreCp']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
