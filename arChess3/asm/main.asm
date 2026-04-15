INCLUDE Irvine32.inc
INCLUDE constants.inc
INCLUDE macros.inc

EXTERN InitBoard:PROC
EXTERN DrawBanner:PROC
EXTERN DrawBoard:PROC
EXTERN ShowTurn:PROC
EXTERN PromptMove:PROC
EXTERN ShowInvalid:PROC
EXTERN ShowOk:PROC
EXTERN ShowCheck:PROC
EXTERN ShowMate:PROC
EXTERN ValidateMoveUCI:PROC
EXTERN ExecuteMoveUCI:PROC
EXTERN DetectCheckForTurn:PROC
EXTERN DetectCheckMateForTurn:PROC
EXTERN SyncLoadState:PROC
EXTERN SyncSaveState:PROC
EXTERN AppendMoveLog:PROC
EXTERN RequestHint:PROC
EXTERN UpdateClocksAfterMove:PROC
EXTERN ValidateSessionTurn:PROC

.data
inputBuffer      BYTE MAX_INPUT_LEN DUP(0)
lastMove         BYTE MOVE_STR_LEN DUP(0)
currentTurn      BYTE WHITE_TURN
gameStatus       DWORD STATUS_ONGOING
runningFlag      BYTE 1

cmdQuit          BYTE "quit",0
cmdSave          BYTE "save",0
cmdHint          BYTE "hint",0

.code

main PROC
    call Clrscr
    call DrawBanner

    ; Intentar cargar estado externo; si falla, inicializa tablero nuevo.
    call SyncLoadState
    cmp eax, 1
    je LoadedOk
    call InitBoard
LoadedOk:

GameLoop:
    cmp runningFlag, 1
    jne ExitGame

    call DrawBoard
    movzx eax, currentTurn
    INVOKE ShowTurn, eax

    INVOKE PromptMove, ADDR inputBuffer, MAX_INPUT_LEN

    ; comandos simples
    INVOKE Str_compare, ADDR inputBuffer, ADDR cmdQuit
    cmp eax, 0
    jne CheckSave
    mov runningFlag, 0
    jmp GameLoop

CheckSave:
    INVOKE Str_compare, ADDR inputBuffer, ADDR cmdSave
    cmp eax, 0
    jne CheckHint
    call SyncSaveState
    jmp GameLoop

CheckHint:
    INVOKE Str_compare, ADDR inputBuffer, ADDR cmdHint
    cmp eax, 0
    jne ValidatePath
    call RequestHint
    jmp GameLoop

ValidatePath:
    ; Seguridad: validar que jugador actual tenga permiso de mover
    movzx eax, currentTurn
    INVOKE ValidateSessionTurn, eax
    cmp eax, 1
    jne InvalidMove

    INVOKE ValidateMoveUCI, ADDR inputBuffer, currentTurn
    cmp eax, 1
    jne InvalidMove

    INVOKE ExecuteMoveUCI, ADDR inputBuffer
    cmp eax, 1
    jne InvalidMove

    ; Copiar lastMove
    lea esi, inputBuffer
    lea edi, lastMove
    mov ecx, MOVE_STR_LEN
    rep movsb

    INVOKE AppendMoveLog, ADDR lastMove
    call SyncSaveState
    call UpdateClocksAfterMove

    ; Cambiar turno
    cmp currentTurn, WHITE_TURN
    jne SetWhite
    mov currentTurn, BLACK_TURN
    jmp PostTurn
SetWhite:
    mov currentTurn, WHITE_TURN

PostTurn:
    movzx eax, currentTurn
    INVOKE DetectCheckForTurn, eax
    cmp eax, 1
    jne MateCheck
    call ShowCheck

MateCheck:
    movzx eax, currentTurn
    INVOKE DetectCheckMateForTurn, eax
    cmp eax, 1
    jne GoodMove
    mov gameStatus, STATUS_CHECKMATE
    call ShowMate
    mov runningFlag, 0
    jmp GameLoop

GoodMove:
    call ShowOk
    jmp GameLoop

InvalidMove:
    call ShowInvalid
    jmp GameLoop

ExitGame:
    exit
main ENDP

END main
