INCLUDE Irvine32.inc
INCLUDE constants.inc
INCLUDE macros.inc

EXTERN boardArray:BYTE
EXTERN IsWhitePiece:PROC
EXTERN IsBlackPiece:PROC

.code

; Convierte char de archivo/rango a índices 0..7
; entrada: AL='a'..'h' o '1'..'8'
; salida: EAX índice o FFFFFFFF si inválido
FileToCol PROC
    movzx eax, al
    cmp al, 'a'
    jb Invalid
    cmp al, 'h'
    ja Invalid
    sub eax, 'a'
    ret
Invalid:
    mov eax, -1
    ret
FileToCol ENDP

RankToRow PROC
    movzx eax, al
    cmp al, '1'
    jb Invalid
    cmp al, '8'
    ja Invalid
    sub eax, '0'
    mov ecx, 8
    sub ecx, eax
    mov eax, ecx
    ret
Invalid:
    mov eax, -1
    ret
RankToRow ENDP

ParseUci PROC USES esi,
    pMove:PTR BYTE,
    pSrcRow:PTR DWORD,
    pSrcCol:PTR DWORD,
    pDstRow:PTR DWORD,
    pDstCol:PTR DWORD
    mov esi, pMove

    mov al, [esi]
    call FileToCol
    cmp eax, -1
    je Bad
    mov edi, pSrcCol
    mov [edi], eax

    mov al, [esi+1]
    call RankToRow
    cmp eax, -1
    je Bad
    mov edi, pSrcRow
    mov [edi], eax

    mov al, [esi+2]
    call FileToCol
    cmp eax, -1
    je Bad
    mov edi, pDstCol
    mov [edi], eax

    mov al, [esi+3]
    call RankToRow
    cmp eax, -1
    je Bad
    mov edi, pDstRow
    mov [edi], eax

    mov eax, 1
    ret
Bad:
    xor eax, eax
    ret
ParseUci ENDP

; Validación mínima funcional (sin enroque, sin al paso, sin promoción)
ValidateMoveUCI PROC USES ebx ecx edx esi edi,
    pMove:PTR BYTE,
    turn:BYTE
    LOCAL srcRow:DWORD, srcCol:DWORD, dstRow:DWORD, dstCol:DWORD
    LOCAL srcIdx:DWORD, dstIdx:DWORD
    LOCAL piece:BYTE, target:BYTE

    INVOKE ParseUci, pMove, ADDR srcRow, ADDR srcCol, ADDR dstRow, ADDR dstCol
    cmp eax, 1
    jne Invalid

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
    mov al, [esi + dstIdx]
    mov target, al

    cmp piece, EMPTY_SQ
    je Invalid

    ; Verificar color por turno
    movzx eax, piece
    cmp turn, WHITE_TURN
    jne CheckBlackTurn
    INVOKE IsWhitePiece, eax
    cmp eax, 1
    jne Invalid
    jmp SameColorCheck

CheckBlackTurn:
    INVOKE IsBlackPiece, eax
    cmp eax, 1
    jne Invalid

SameColorCheck:
    ; no capturar pieza propia
    movzx eax, target
    cmp target, EMPTY_SQ
    je PieceRules

    cmp turn, WHITE_TURN
    jne BlackOwnCapture
    INVOKE IsWhitePiece, eax
    cmp eax, 1
    je Invalid
    jmp PieceRules

BlackOwnCapture:
    INVOKE IsBlackPiece, eax
    cmp eax, 1
    je Invalid

PieceRules:
    ; Reglas mínimas por pieza (sin bloqueo detallado para todas)
    mov al, piece
    cmp al, WHITE_PAWN
    je PawnRuleWhite
    cmp al, BLACK_PAWN
    je PawnRuleBlack
    cmp al, WHITE_KNIGHT
    je KnightRule
    cmp al, BLACK_KNIGHT
    je KnightRule
    cmp al, WHITE_KING
    je KingRule
    cmp al, BLACK_KING
    je KingRule

    ; Torre/Alfil/Reina: validación básica por dirección (TODO: bloqueo intermedio completo)
    cmp al, WHITE_ROOK
    je SlidingBasic
    cmp al, BLACK_ROOK
    je SlidingBasic
    cmp al, WHITE_BISHOP
    je SlidingBasic
    cmp al, BLACK_BISHOP
    je SlidingBasic
    cmp al, WHITE_QUEEN
    je SlidingBasic
    cmp al, BLACK_QUEEN
    je SlidingBasic
    jmp Invalid

PawnRuleWhite:
    ; blancas avanzan hacia filas decrecientes
    mov eax, srcRow
    sub eax, dstRow
    cmp eax, 1
    je WhitePawnOne
    cmp eax, 2
    jne Invalid
    cmp srcRow, 6
    jne Invalid
    cmp srcCol, dstCol
    jne Invalid
    cmp target, EMPTY_SQ
    jne Invalid
    jmp Valid
WhitePawnOne:
    mov eax, srcCol
    sub eax, dstCol
    cmp eax, 0
    je WhitePawnForward
    cmp eax, 1
    je WhitePawnCapture
    cmp eax, -1
    je WhitePawnCapture
    jmp Invalid
WhitePawnForward:
    cmp target, EMPTY_SQ
    jne Invalid
    jmp Valid
WhitePawnCapture:
    cmp target, EMPTY_SQ
    je Invalid
    jmp Valid

PawnRuleBlack:
    mov eax, dstRow
    sub eax, srcRow
    cmp eax, 1
    je BlackPawnOne
    cmp eax, 2
    jne Invalid
    cmp srcRow, 1
    jne Invalid
    cmp srcCol, dstCol
    jne Invalid
    cmp target, EMPTY_SQ
    jne Invalid
    jmp Valid
BlackPawnOne:
    mov eax, srcCol
    sub eax, dstCol
    cmp eax, 0
    je BlackPawnForward
    cmp eax, 1
    je BlackPawnCapture
    cmp eax, -1
    je BlackPawnCapture
    jmp Invalid
BlackPawnForward:
    cmp target, EMPTY_SQ
    jne Invalid
    jmp Valid
BlackPawnCapture:
    cmp target, EMPTY_SQ
    je Invalid
    jmp Valid

KnightRule:
    mov eax, srcRow
    sub eax, dstRow
    call Abs32
    mov ebx, eax
    mov eax, srcCol
    sub eax, dstCol
    call Abs32
    mov ecx, eax
    cmp ebx, 2
    jne KChk2
    cmp ecx, 1
    je Valid
KChk2:
    cmp ebx, 1
    jne Invalid
    cmp ecx, 2
    jne Invalid
    jmp Valid

KingRule:
    mov eax, srcRow
    sub eax, dstRow
    call Abs32
    cmp eax, 1
    jg Invalid
    mov eax, srcCol
    sub eax, dstCol
    call Abs32
    cmp eax, 1
    jg Invalid
    jmp Valid

SlidingBasic:
    ; TODO: validar bloqueos intermedios por tipo de pieza con detalle completo.
    ; Esta validación garantiza movimiento no-nulo.
    mov eax, srcRow
    cmp eax, dstRow
    jne NotSameBoth
    mov eax, srcCol
    cmp eax, dstCol
    je Invalid
NotSameBoth:
    jmp Valid

Abs32:
    cmp eax, 0
    jge AbsDone
    neg eax
AbsDone:
    ret

Valid:
    mov eax, 1
    ret
Invalid:
    xor eax, eax
    ret
ValidateMoveUCI ENDP

END
