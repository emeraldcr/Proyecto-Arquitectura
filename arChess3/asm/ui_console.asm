INCLUDE Irvine32.inc
INCLUDE constants.inc
INCLUDE macros.inc

EXTERN boardArray:BYTE

.data
bannerMsg      BYTE "=== arChess 3.0 (MASM Client) ===",0
turnWhiteMsg   BYTE "Turno: Blancas",0
turnBlackMsg   BYTE "Turno: Negras",0
promptMoveMsg  BYTE "Ingrese movimiento UCI (e2e4) o comando (hint, save, quit): ",0
invalidMsg     BYTE "Movimiento invalido.",0
okMsg          BYTE "Movimiento aplicado.",0
checkMsg       BYTE "JAQUE detectado.",0
mateMsg        BYTE "JAQUE MATE. Fin de partida.",0

fileHeaderMsg  BYTE "    a b c d e f g h",0

.code

DrawBanner PROC
    mSetColor COLOR_TEXT_OK
    mWriteString bannerMsg
    mNewLine
    mSetColor white + (black * 16)
    ret
DrawBanner ENDP

DrawBoard PROC USES eax ebx ecx edx esi
    mWriteString fileHeaderMsg
    mNewLine

    mov ebx, 0                 ; row
RowLoop:
    cmp ebx, 8
    jge EndDraw

    mov eax, 8
    sub eax, ebx
    call WriteDec
    mov al, ' '
    call WriteChar
    mov al, ' '
    call WriteChar

    mov ecx, 0                 ; col
ColLoop:
    cmp ecx, 8
    jge EndCol

    mov eax, ebx
    imul eax, 8
    add eax, ecx
    movzx edx, boardArray[eax]

    ; color alterno simple
    mov eax, ebx
    add eax, ecx
    and eax, 1
    cmp eax, 0
    jne DarkSquare
    mSetColor COLOR_LIGHT
    jmp PrintPiece
DarkSquare:
    mSetColor COLOR_DARK

PrintPiece:
    mov al, dl
    call WriteChar
    mov al, ' '
    call WriteChar

    inc ecx
    jmp ColLoop

EndCol:
    mSetColor white + (black * 16)
    mov al, ' '
    call WriteChar
    mov eax, 8
    sub eax, ebx
    call WriteDec
    mNewLine
    inc ebx
    jmp RowLoop

EndDraw:
    mWriteString fileHeaderMsg
    mNewLine
    ret
DrawBoard ENDP

ShowTurn PROC,
    turn:DWORD
    mov eax, turn
    cmp al, WHITE_TURN
    jne ShowBlack
    mSetColor COLOR_TEXT_OK
    mWriteString turnWhiteMsg
    mNewLine
    ret
ShowBlack:
    mSetColor COLOR_TEXT_OK
    mWriteString turnBlackMsg
    mNewLine
    ret
ShowTurn ENDP

PromptMove PROC,
    pBuffer:PTR BYTE,
    maxLen:DWORD
    mSetColor white + (black * 16)
    mWriteString promptMoveMsg
    mov edx, pBuffer
    mov ecx, maxLen
    call ReadString
    ret
PromptMove ENDP

ShowInvalid PROC
    mSetColor COLOR_TEXT_ERR
    mWriteString invalidMsg
    mNewLine
    mSetColor white + (black * 16)
    ret
ShowInvalid ENDP

ShowOk PROC
    mSetColor COLOR_TEXT_OK
    mWriteString okMsg
    mNewLine
    mSetColor white + (black * 16)
    ret
ShowOk ENDP

ShowCheck PROC
    mSetColor lightMagenta + (black * 16)
    mWriteString checkMsg
    mNewLine
    mSetColor white + (black * 16)
    ret
ShowCheck ENDP

ShowMate PROC
    mSetColor lightRed + (black * 16)
    mWriteString mateMsg
    mNewLine
    mSetColor white + (black * 16)
    ret
ShowMate ENDP

END
