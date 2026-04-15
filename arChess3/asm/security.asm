INCLUDE Irvine32.inc
INCLUDE constants.inc

.data
sessionToken    BYTE TOKEN_MAX_LEN DUP(0)
localPlayerTurn BYTE WHITE_TURN
xorKey          BYTE 5Ah

.code

SetSessionToken PROC USES esi edi,
    pToken:PTR BYTE
    mov esi, pToken
    mov edi, OFFSET sessionToken
CopyLoop:
    mov al, [esi]
    mov [edi], al
    inc esi
    inc edi
    cmp al, 0
    jne CopyLoop
    ret
SetSessionToken ENDP

SetLocalPlayerTurn PROC,
    turn:DWORD
    mov eax, turn
    mov localPlayerTurn, al
    ret
SetLocalPlayerTurn ENDP

ValidateSessionTurn PROC,
    currentTurn:DWORD
    mov eax, currentTurn
    cmp al, localPlayerTurn
    jne Deny
    mov eax, 1
    ret
Deny:
    xor eax, eax
    ret
ValidateSessionTurn ENDP

; XOR in-place básico para buffers
XorBuffer PROC USES esi,
    pBuf:PTR BYTE,
    len:DWORD
    mov esi, pBuf
    mov ecx, len
LoopX:
    cmp ecx, 0
    je Done
    mov al, [esi]
    xor al, xorKey
    mov [esi], al
    inc esi
    dec ecx
    jmp LoopX
Done:
    ret
XorBuffer ENDP

END
