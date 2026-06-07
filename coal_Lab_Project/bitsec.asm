; ============================================================
;  bitsec.asm  -  Bit-Level / Security Module
;  XOR Encode/Decode, Bit Count, Parity Check
;  Assemble: ml /c bitsec.asm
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
EXTRN PrintHexByte:NEAR
EXTRN ReadHexByte:NEAR
EXTRN CountBits:NEAR
EXTRN strBuffer:BYTE, xorKeyByte:BYTE
EXTRN bitTitle:BYTE, xorKey:BYTE, xorEncMsg:BYTE, xorDecMsg:BYTE
EXTRN bitCntMsg:BYTE, parMsg:BYTE, evenPar:BYTE, oddPar:BYTE

; ---- Export this module's procedure -----------------------

PUBLIC BitSecModule

; ===========================================================
.CODE
; ===========================================================

BitSecModule PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH SI

    NEWLINE
    PRINT_STR bitTitle
    NEWLINE

    ; --- Read XOR key ---
    PRINT_STR xorKey
    CALL ReadHexByte
    MOV  xorKeyByte, AL
    NEWLINE

    ; --- XOR Encode ---
    PRINT_STR xorEncMsg
    LEA  SI, strBuffer+2
    MOV  BL, strBuffer+1
    MOV  BH, 0
    MOV  CX, BX
    CMP  CX, 0
    JE   BsSkipEnc

BsEncLoop:
    MOV  AL, [SI]
    XOR  AL, xorKeyByte
    CALL PrintHexByte
    MOV  DL, ' '
    PRINT_CHAR
    INC  SI
    LOOP BsEncLoop

BsSkipEnc:
    NEWLINE

    ; --- XOR Decode (XOR the same key again restores original) ---
    PRINT_STR xorDecMsg
    LEA  SI, strBuffer+2
    MOV  CX, BX

BsDecLoop:
    MOV  AL, [SI]
    XOR  AL, xorKeyByte
    XOR  AL, xorKeyByte
    MOV  DL, AL
    PRINT_CHAR
    INC  SI
    LOOP BsDecLoop
    NEWLINE

    ; --- Bit count ---
    MOV  AL, xorKeyByte
    CALL CountBits
    PRINT_STR bitCntMsg
    MOV  AL, CL
    MOV  AH, 0
    CALL PrintNum
    NEWLINE

    ; --- Parity ---
    PRINT_STR parMsg
    TEST CL, 1
    JNZ  BsOddParity
    PRINT_STR evenPar
    JMP  BsParDone
BsOddParity:
    PRINT_STR oddPar
BsParDone:
    NEWLINE

    POP  SI
    POP  CX
    POP  BX
    POP  AX
    RET
BitSecModule ENDP

END
