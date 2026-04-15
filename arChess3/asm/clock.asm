INCLUDE Irvine32.inc
INCLUDE constants.inc

.data
whiteTimeSec DWORD 900
blackTimeSec DWORD 900
lastTickMs   DWORD 0

.code

InitClock PROC,
    initialSec:DWORD
    mov eax, initialSec
    mov whiteTimeSec, eax
    mov blackTimeSec, eax
    call GetMseconds
    mov lastTickMs, eax
    ret
InitClock ENDP

UpdateClocksAfterMove PROC
    ; Deducción simple: descuenta segundos reales transcurridos al jugador que acaba de mover.
    ; TODO: integrar con turno anterior para descontar color correcto.
    call GetMseconds
    mov edx, lastTickMs
    mov lastTickMs, eax
    sub eax, edx
    cmp eax, 1000
    jb EndUpdate
    xor edx, edx
    mov ecx, 1000
    div ecx
    ; por simplicidad descuenta a blancas en esta versión base
    sub whiteTimeSec, eax
EndUpdate:
    ret
UpdateClocksAfterMove ENDP

GetWhiteTime PROC
    mov eax, whiteTimeSec
    ret
GetWhiteTime ENDP

GetBlackTime PROC
    mov eax, blackTimeSec
    ret
GetBlackTime ENDP

END
