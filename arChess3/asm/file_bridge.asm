INCLUDE Irvine32.inc
INCLUDE constants.inc

WinExec PROTO,
    lpCmdLine:PTR BYTE,
    uCmdShow:DWORD

.data
cmdLoadState BYTE PY_SYNC_CMD, " load",0
cmdSaveState BYTE PY_SYNC_CMD, " save",0
cmdAppendLog BYTE PY_SYNC_CMD, " append-log",0
cmdHint      BYTE PY_ENGINE_CMD, " hint",0

.code

RunCommand PROC,
    pCmd:PTR BYTE
    INVOKE WinExec, pCmd, 0
    cmp eax, 31
    jbe Fail
    mov eax, 1
    ret
Fail:
    xor eax, eax
    ret
RunCommand ENDP

SyncLoadState PROC
    INVOKE RunCommand, ADDR cmdLoadState
    ret
SyncLoadState ENDP

SyncSaveState PROC
    INVOKE RunCommand, ADDR cmdSaveState
    ret
SyncSaveState ENDP

AppendMoveLog PROC,
    pMove:PTR BYTE
    ; TODO: pasar move por archivo temporal/argumento seguro.
    ; Por ahora solo sincroniza append en Python leyendo game_state.json:lastMove.
    INVOKE RunCommand, ADDR cmdAppendLog
    ret
AppendMoveLog ENDP

RequestHint PROC
    INVOKE RunCommand, ADDR cmdHint
    ret
RequestHint ENDP

END
