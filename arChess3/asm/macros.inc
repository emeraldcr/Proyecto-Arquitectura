; arChess 3.0 - macros.inc

mWriteString MACRO strLabel
    mov edx, OFFSET strLabel
    call WriteString
ENDM

mNewLine MACRO
    call Crlf
ENDM

mSetColor MACRO colorVal
    mov eax, colorVal
    call SetTextColor
ENDM

; Convierte fila/columna a índice lineal en EAX
; input: row en EBX (0..7), col en ECX (0..7)
mRowColToIndex MACRO
    mov eax, ebx
    imul eax, 8
    add eax, ecx
ENDM

; Valida rango 0..7 para EBX y ECX, salta a etiqueta si inválido
mValidateSquare MACRO failLabel
    cmp ebx, 0
    jl failLabel
    cmp ebx, 7
    jg failLabel
    cmp ecx, 0
    jl failLabel
    cmp ecx, 7
    jg failLabel
ENDM

