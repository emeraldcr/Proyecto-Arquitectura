; arChess 3.0 - constants.inc
; Constantes globales del cliente MASM

BOARD_SIZE           EQU 64
MOVE_STR_LEN         EQU 5          ; "e2e4" + null
MAX_INPUT_LEN        EQU 64
TOKEN_MAX_LEN        EQU 64

WHITE_TURN           EQU 'w'
BLACK_TURN           EQU 'b'

EMPTY_SQ             EQU '.'

WHITE_PAWN           EQU 'P'
WHITE_ROOK           EQU 'R'
WHITE_KNIGHT         EQU 'N'
WHITE_BISHOP         EQU 'B'
WHITE_QUEEN          EQU 'Q'
WHITE_KING           EQU 'K'

BLACK_PAWN           EQU 'p'
BLACK_ROOK           EQU 'r'
BLACK_KNIGHT         EQU 'n'
BLACK_BISHOP         EQU 'b'
BLACK_QUEEN          EQU 'q'
BLACK_KING           EQU 'k'

COLOR_LIGHT          EQU yellow + (blue * 16)
COLOR_DARK           EQU white + (black * 16)
COLOR_TEXT_OK        EQU lightGreen + (black * 16)
COLOR_TEXT_ERR       EQU lightRed + (black * 16)

STATUS_ONGOING       EQU 0
STATUS_CHECK         EQU 1
STATUS_CHECKMATE     EQU 2
STATUS_DRAW          EQU 3

JSON_STATE_PATH      TEXTEQU <"..\\data\\game_state.json"> 
JSON_HINT_PATH       TEXTEQU <"..\\data\\hint.json">
LOG_MOVES_PATH       TEXTEQU <"..\\data\\moves.log">
CONFIG_PATH          TEXTEQU <"..\\data\\config.json">

PY_SYNC_CMD          TEXTEQU <"python ..\\python\\sync_service.py">
PY_ENGINE_CMD        TEXTEQU <"python ..\\python\\engine_service.py">

