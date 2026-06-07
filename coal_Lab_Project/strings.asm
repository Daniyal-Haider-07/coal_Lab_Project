; ============================================================
;  strings.asm  -  String Processing Module
;  Length, Uppercase, Reverse, Palindrome Check
;  Assemble: ml /c strings.asm
; ============================================================

.MODEL SMALL

; ---- Macros ------------------------------------------------

PRINT_STR MACRO lbl
    LEA  DX, lbl
    MOV  AH, 09h
    INT  21h
ENDM

NEWLINE MACRO
    MOV  AH, 02h
    MOV  DL, 0Dh
    INT  21h
    MOV  DL, 0Ah
    INT  21h
ENDM

PRINT_CHAR MACRO
    MOV  AH, 02h
    INT  21h
ENDM

; ---- Utility procs and data defined in main.asm ------------

EXTRN PrintNum:NEAR
EXTRN strBuffer:BYTE, strLen:WORD
EXTRN strTitle:BYTE, strPrompt:BYTE, lenMsg:BYTE
EXTRN revMsg:BYTE, caseMsg:BYTE
EXTRN paliMsg:BYTE, isPali:BYTE, notPali:BYTE

; ---- Export this module's procedure -----------------------

PUBLIC StringModule

; ===========================================================
.CODE
; ===========================================================

StringModule PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH SI
    PUSH DI

    NEWLINE
    PRINT_STR strTitle
    NEWLINE
    PRINT_STR strPrompt

    ; --- Buffered keyboard input ---
    LEA  DX, strBuffer
    MOV  AH, 0Ah
    INT  21h
    NEWLINE

    MOV  BL, strBuffer+1
    MOV  BH, 0
    MOV  strLen, BX

    ; --- Print length ---
    PRINT_STR lenMsg
    MOV  AX, strLen
    CALL PrintNum
    NEWLINE

    ; --- Convert to uppercase in place ---
    LEA  SI, strBuffer+2
    MOV  CX, strLen

SmCaseLoop:
    MOV  AL, [SI]
    CMP  AL, 'a'
    JB   SmNotLow
    CMP  AL, 'z'
    JA   SmNotLow
    AND  AL, 0DFh
    MOV  [SI], AL
SmNotLow:
    INC  SI
    LOOP SmCaseLoop

    ; --- Print uppercase string ---
    PRINT_STR caseMsg
    LEA  SI, strBuffer+2
    MOV  CX, strLen

SmPrintCase:
    MOV  DL, [SI]
    PRINT_CHAR
    INC  SI
    LOOP SmPrintCase
    NEWLINE

    ; --- Print reversed string ---
    PRINT_STR revMsg
    LEA  SI, strBuffer+2
    MOV  CX, strLen
    ADD  SI, CX
    DEC  SI

SmPrintRev:
    MOV  DL, [SI]
    PRINT_CHAR
    DEC  SI
    LOOP SmPrintRev
    NEWLINE

    ; --- Palindrome check ---
    LEA  SI, strBuffer+2
    LEA  DI, strBuffer+2
    MOV  CX, strLen
    ADD  DI, CX
    DEC  DI
    MOV  AX, CX
    SHR  AX, 1
    MOV  CX, AX
    MOV  BL, 1

SmPaliLoop:
    MOV  AL, [SI]
    CMP  AL, [DI]
    JE   SmPaliMatch
    MOV  BL, 0
    JMP  SmPaliDone
SmPaliMatch:
    INC  SI
    DEC  DI
    LOOP SmPaliLoop

SmPaliDone:
    PRINT_STR paliMsg
    CMP  BL, 1
    JNE  SmNotPalin
    PRINT_STR isPali
    JMP  SmPaliEnd
SmNotPalin:
    PRINT_STR notPali
SmPaliEnd:
    NEWLINE

    POP  DI
    POP  SI
    POP  CX
    POP  BX
    POP  AX
    RET
StringModule ENDP

END
