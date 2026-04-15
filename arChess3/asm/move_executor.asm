INCLUDE Irvine32.inc
INCLUDE constants.inc
INCLUDE macros.inc

EXTERN boardArray:BYTE
EXTERN ParseUci:PROC

.code

ExecuteMoveUCI PROC USES ebx ecx edx esi edi,
    pMove:PTR BYTE
    LOCAL srcRow:DWORD, srcCol:DWORD, dstRow:DWORD, dstCol:DWORD
    LOCAL srcIdx:DWORD, dstIdx:DWORD
    LOCAL piece:BYTE

    INVOKE ParseUci, pMove, ADDR srcRow, ADDR srcCol, ADDR dstRow, ADDR dstCol
    cmp eax, 1
    jne Fail

    mov ebx, srcRow
    mov ecx, srcCol
    mRowColToIndex
    mov srcIdx, eax

    mov ebx, dstRow
    mov ecx, dstCol
    mRowColToIndex
    mov dstIdx, eax

    mov esi, OFFSET boardArray
    mov al, [esi + srcIdx]
    mov piece, al

    cmp piece, EMPTY_SQ
    je Fail

    ; mover pieza y limpiar origen
    mov al, piece
    mov [esi + dstIdx], al
    mov BYTE PTR [esi + srcIdx], EMPTY_SQ

    mov eax, 1
    ret

Fail:
    xor eax, eax
    ret
ExecuteMoveUCI ENDP

END
