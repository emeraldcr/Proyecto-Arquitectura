INCLUDE Irvine32.inc
INCLUDE constants.inc
INCLUDE macros.inc

.data
initialBoard BYTE "rnbqkbnrpppppppp................................PPPPPPPPRNBQKBNR",0
boardArray    BYTE BOARD_SIZE DUP(EMPTY_SQ)

.code

InitBoard PROC
    push esi
    push edi
    mov esi, OFFSET initialBoard
    mov edi, OFFSET boardArray
    mov ecx, BOARD_SIZE
    rep movsb
    pop edi
    pop esi
    ret
InitBoard ENDP

GetSquare PROC USES ebx ecx,
    row:DWORD,
    col:DWORD
    mov ebx, row
    mov ecx, col
    mRowColToIndex
    movzx eax, boardArray[eax]
    ret
GetSquare ENDP

SetSquare PROC USES ebx ecx edx,
    row:DWORD,
    col:DWORD,
    value:DWORD
    mov ebx, row
    mov ecx, col
    mRowColToIndex
    mov edx, value
    mov boardArray[eax], dl
    ret
SetSquare ENDP

LoadBoardFromBuffer PROC USES esi edi,
    pBoardStr:PTR BYTE
    mov esi, pBoardStr
    mov edi, OFFSET boardArray
    mov ecx, BOARD_SIZE
    rep movsb
    ret
LoadBoardFromBuffer ENDP

ExportBoardToBuffer PROC USES esi edi,
    pOut:PTR BYTE
    mov esi, OFFSET boardArray
    mov edi, pOut
    mov ecx, BOARD_SIZE
    rep movsb
    mov BYTE PTR [edi], 0
    ret
ExportBoardToBuffer ENDP

IsWhitePiece PROC,
    piece:DWORD
    mov eax, piece
    cmp al, 'A'
    jb NotWhite
    cmp al, 'Z'
    ja NotWhite
    mov eax, 1
    ret
NotWhite:
    xor eax, eax
    ret
IsWhitePiece ENDP

IsBlackPiece PROC,
    piece:DWORD
    mov eax, piece
    cmp al, 'a'
    jb NotBlack
    cmp al, 'z'
    ja NotBlack
    mov eax, 1
    ret
NotBlack:
    xor eax, eax
    ret
IsBlackPiece ENDP

END
