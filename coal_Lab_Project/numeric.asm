; ============================================================
;  numeric.asm  -  Numeric Processing Module
;  Sum, Average, Min, Max, Bubble Sort of 5 integers
;  Assemble: ml /c numeric.asm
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
EXTRN ReadByte:NEAR
EXTRN numArray:WORD
EXTRN sumResult:WORD, avgResult:WORD
EXTRN minResult:WORD, maxResult:WORD
EXTRN numTitle:BYTE, numPrompt:BYTE, numInpPr:BYTE
EXTRN sumMsg:BYTE, avgMsg:BYTE, minMsg:BYTE, maxMsg:BYTE
EXTRN sortMsg:BYTE, numDone:BYTE, divider:BYTE

; ---- Export this module's procedure -----------------------

PUBLIC NumericModule

; ===========================================================
.CODE
; ===========================================================

NumericModule PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    NEWLINE
    PRINT_STR numTitle
    NEWLINE
    PRINT_STR numPrompt
    NEWLINE

    ; --- Read 5 integers ---
    MOV  SI, 0
    MOV  CX, 5

NmInputLoop:
    PRINT_STR numInpPr
    CALL ReadByte
    MOV  numArray[SI], AX
    ADD  SI, 2
    NEWLINE
    LOOP NmInputLoop

    ; --- Sum ---
    MOV  AX, 0
    MOV  SI, 0
    MOV  CX, 5

NmSumLoop:
    ADD  AX, numArray[SI]
    ADD  SI, 2
    LOOP NmSumLoop
    MOV  sumResult, AX

    ; --- Average ---
    MOV  DX, 0
    MOV  BX, 5
    DIV  BX
    MOV  avgResult, AX

    ; --- Min and Max ---
    MOV  AX, numArray[0]
    MOV  BX, AX
    MOV  SI, 2
    MOV  CX, 4

NmMinMaxLoop:
    MOV  DX, numArray[SI]
    CMP  DX, AX
    JAE  NmNoMin
    MOV  AX, DX
NmNoMin:
    CMP  DX, BX
    JBE  NmNoMax
    MOV  BX, DX
NmNoMax:
    ADD  SI, 2
    LOOP NmMinMaxLoop
    MOV  minResult, AX
    MOV  maxResult, BX

    ; --- Bubble Sort (ascending) ---
    MOV  CX, 4

NmOuterSort:
    PUSH CX
    MOV  SI, 0
    MOV  BX, CX

NmInnerSort:
    MOV  AX, numArray[SI]
    MOV  DX, numArray[SI+2]
    CMP  AX, DX
    JBE  NmNoSwap
    MOV  numArray[SI], DX
    MOV  numArray[SI+2], AX
NmNoSwap:
    ADD  SI, 2
    DEC  BX
    JNZ  NmInnerSort
    POP  CX
    LOOP NmOuterSort

    ; --- Display results ---
    NEWLINE
    PRINT_STR divider
    NEWLINE

    PRINT_STR sumMsg
    MOV  AX, sumResult
    CALL PrintNum
    NEWLINE

    PRINT_STR avgMsg
    MOV  AX, avgResult
    CALL PrintNum
    NEWLINE

    PRINT_STR minMsg
    MOV  AX, minResult
    CALL PrintNum
    NEWLINE

    PRINT_STR maxMsg
    MOV  AX, maxResult
    CALL PrintNum
    NEWLINE

    PRINT_STR sortMsg
    MOV  SI, 0
    MOV  CX, 5

NmPrintSort:
    MOV  AX, numArray[SI]
    CALL PrintNum
    MOV  DL, ' '
    PRINT_CHAR
    ADD  SI, 2
    LOOP NmPrintSort
    NEWLINE

    PRINT_STR numDone
    NEWLINE

    POP  SI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
NumericModule ENDP

END
