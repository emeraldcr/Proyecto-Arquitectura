INCLUDE Irvine32.inc
INCLUDE constants.inc
INCLUDE macros.inc

EXTERN boardArray:BYTE
EXTERN IsWhitePiece:PROC
EXTERN IsBlackPiece:PROC

.code

FindKing PROC USES ecx esi,
    kingChar:BYTE,
    pIndex:PTR DWORD
    mov esi, OFFSET boardArray
    mov ecx, 0
SearchLoop:
    cmp ecx, BOARD_SIZE
    jge NotFound
    mov al, [esi + ecx]
    cmp al, kingChar
    jne Next
    mov eax, pIndex
    mov [eax], ecx
    mov eax, 1
    ret
Next:
    inc ecx
    jmp SearchLoop
NotFound:
    xor eax, eax
    ret
FindKing ENDP

IsAttackedByKnight PROC USES eax ebx ecx edx esi edi,
    row:DWORD,
    col:DWORD,
    byTurn:DWORD
    LOCAL i:DWORD
    LOCAL dr[8]:SDWORD
    LOCAL dc[8]:SDWORD

    mov dr[0*4], -2
    mov dc[0*4], -1
    mov dr[1*4], -2
    mov dc[1*4], 1
    mov dr[2*4], -1
    mov dc[2*4], -2
    mov dr[3*4], -1
    mov dc[3*4], 2
    mov dr[4*4], 1
    mov dc[4*4], -2
    mov dr[5*4], 1
    mov dc[5*4], 2
    mov dr[6*4], 2
    mov dc[6*4], -1
    mov dr[7*4], 2
    mov dc[7*4], 1

    mov i, 0
KLoop:
    cmp i, 8
    jge No
    mov eax, row
    add eax, dr[i*4]
    mov ebx, col
    add ebx, dc[i*4]
    cmp eax, 0
    jl Next
    cmp eax, 7
    jg Next
    cmp ebx, 0
    jl Next
    cmp ebx, 7
    jg Next
    mov ecx, eax
    mov edx, ebx
    imul ecx, 8
    add ecx, edx
    mov al, boardArray[ecx]
    cmp byTurn, WHITE_TURN
    jne CheckBlackN
    cmp al, WHITE_KNIGHT
    je Yes
    jmp Next
CheckBlackN:
    cmp al, BLACK_KNIGHT
    je Yes
Next:
    inc i
    jmp KLoop
Yes:
    mov eax, 1
    ret
No:
    xor eax, eax
    ret
IsAttackedByKnight ENDP

IsAttackedByPawn PROC,
    row:DWORD,
    col:DWORD,
    byTurn:DWORD
    ; byTurn = color atacante
    mov eax, row
    mov ebx, col
    cmp byTurn, WHITE_TURN
    jne BlackPawnAtk
    ; peón blanco ataca hacia arriba (row-1)
    dec eax
    cmp eax, 0
    jl No
    mov ecx, ebx
    dec ecx
    cmp ecx, 0
    jl RightW
    mov edx, eax
    imul edx, 8
    add edx, ecx
    cmp boardArray[edx], WHITE_PAWN
    je Yes
RightW:
    mov ecx, ebx
    inc ecx
    cmp ecx, 7
    jg No
    mov edx, eax
    imul edx, 8
    add edx, ecx
    cmp boardArray[edx], WHITE_PAWN
    je Yes
    jmp No

BlackPawnAtk:
    ; peón negro ataca hacia abajo (row+1)
    inc eax
    cmp eax, 7
    jg No
    mov ecx, ebx
    dec ecx
    cmp ecx, 0
    jl RightB
    mov edx, eax
    imul edx, 8
    add edx, ecx
    cmp boardArray[edx], BLACK_PAWN
    je Yes
RightB:
    mov ecx, ebx
    inc ecx
    cmp ecx, 7
    jg No
    mov edx, eax
    imul edx, 8
    add edx, ecx
    cmp boardArray[edx], BLACK_PAWN
    je Yes
No:
    xor eax, eax
    ret
Yes:
    mov eax, 1
    ret
IsAttackedByPawn ENDP

DetectCheckForTurn PROC,
    turn:DWORD
    LOCAL kingIdx:DWORD, row:DWORD, col:DWORD, enemyTurn:DWORD

    cmp turn, WHITE_TURN
    jne FindBlackKing
    INVOKE FindKing, WHITE_KING, ADDR kingIdx
    mov enemyTurn, BLACK_TURN
    jmp Found
FindBlackKing:
    INVOKE FindKing, BLACK_KING, ADDR kingIdx
    mov enemyTurn, WHITE_TURN
Found:
    cmp eax, 1
    jne NoCheck

    mov eax, kingIdx
    xor edx, edx
    mov ecx, 8
    div ecx
    mov row, eax
    mov col, edx

    INVOKE IsAttackedByKnight, row, col, enemyTurn
    cmp eax, 1
    je InCheck

    INVOKE IsAttackedByPawn, row, col, enemyTurn
    cmp eax, 1
    je InCheck

    ; TODO: agregar rayos para torre/alfil/reina y adyacencia de rey enemigo.
NoCheck:
    xor eax, eax
    ret
InCheck:
    mov eax, 1
    ret
DetectCheckForTurn ENDP

DetectCheckMateForTurn PROC,
    turn:DWORD
    ; Versión mínima: reporta no-mate. Expandir con generación de legales.
    xor eax, eax
    ret
DetectCheckMateForTurn ENDP

END
