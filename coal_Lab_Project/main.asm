; ============================================================
;  main.asm  -  Entry Point + Shared Data + Utility Procs
;  Assemble & Link:
;    ml /c main.asm
;    ml /c numeric.asm
;    ml /c strings.asm
;    ml /c bitsec.asm
;    link main.obj + numeric.obj + strings.obj + bitsec.obj
; ============================================================

.MODEL SMALL
.STACK 200h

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

; ---- Declare procedures defined in other modules -----------

EXTRN NumericModule:NEAR
EXTRN StringModule:NEAR
EXTRN BitSecModule:NEAR

; ---- Make data and utility procs visible to other modules --

PUBLIC numArray, strBuffer, strLen
PUBLIC sumResult, avgResult, minResult, maxResult, xorKeyByte
PUBLIC PrintNum, PrintHexByte, ReadByte, ReadHexByte
PUBLIC HexCharToNibble, CountBits

; ---- Shared strings (used only in main) --------------------

PUBLIC banner, divider
PUBLIC sumMsg, avgMsg, minMsg, maxMsg, sortMsg, numDone
PUBLIC numTitle, numPrompt, numInpPr
PUBLIC strTitle, strPrompt, lenMsg, revMsg, caseMsg, paliMsg, isPali, notPali
PUBLIC bitTitle, xorKey, xorEncMsg, xorDecMsg, bitCntMsg, parMsg, evenPar, oddPar
PUBLIC repTitle, repNum, repStr, repBit

; ===========================================================
.DATA
; ===========================================================

; --- Menu ---
banner      DB  "============================================$"
menuTitle   DB  "   ASSEMBLY DATA PROCESSING & SECURITY KIT $"
menu1       DB  "  [1] Numeric Processing Module             $"
menu2       DB  "  [2] String Processing Module              $"
menu3       DB  "  [3] Bit-Level / Security Module           $"
menu4       DB  "  [4] Display Report                        $"
menu5       DB  "  [5] Exit                                  $"
menuPrompt  DB  "  Enter choice (1-5): $"
invalidMsg  DB  "  [!] Invalid input. Try again.$"
exitMsg     DB  "  Goodbye! Exiting toolkit...$"
divider     DB  "--------------------------------------------$"

; --- Numeric module strings ---
numTitle    DB  "  === NUMERIC PROCESSING MODULE ===$"
numPrompt   DB  "  Enter 5 integers (press Enter after each):$"
numInpPr    DB  "  Value: $"
sumMsg      DB  "  Sum     : $"
avgMsg      DB  "  Average : $"
minMsg      DB  "  Min     : $"
maxMsg      DB  "  Max     : $"
sortMsg     DB  "  Sorted  : $"
numDone     DB  "  Numeric module done.$"

; --- String module strings ---
strTitle    DB  "  === STRING PROCESSING MODULE ===$"
strPrompt   DB  "  Enter a string (max 60 chars): $"
lenMsg      DB  "  Length   : $"
revMsg      DB  "  Reversed : $"
caseMsg     DB  "  Uppercase: $"
paliMsg     DB  "  Palindrome check: $"
isPali      DB  "YES$"
notPali     DB  "NO $"

; --- Bit/Security module strings ---
bitTitle    DB  "  === BIT-LEVEL / SECURITY MODULE ===$"
xorKey      DB  "  XOR Key (hex byte, e.g. 3A): $"
xorEncMsg   DB  "  XOR Encoded (hex): $"
xorDecMsg   DB  "  XOR Decoded       : $"
bitCntMsg   DB  "  Bit count of key  : $"
parMsg      DB  "  Parity of key     : $"
evenPar     DB  "EVEN$"
oddPar      DB  "ODD $"

; --- Report strings ---
repTitle    DB  "  === SUMMARY REPORT ===$"
repNum      DB  "  Numeric: Sum, Avg, Min, Max computed.$"
repStr      DB  "  String : Length, Case, Reverse, Palindrome.$"
repBit      DB  "  Bit    : XOR encode/decode, bit-count, parity.$"

; --- Shared data buffers ---
numArray    DW  5 DUP(0)
strBuffer   DB  62, 0, 60 DUP(0)

; --- Shared result variables ---
sumResult   DW  0
avgResult   DW  0
minResult   DW  0
maxResult   DW  0
xorKeyByte  DB  0
strLen      DW  0

; ===========================================================
.CODE
; ===========================================================

; -----------------------------------------------------------
;  PrintNum  -  Print 16-bit unsigned integer in AX
; -----------------------------------------------------------
PrintNum PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV  BX, 10
    MOV  CX, 0

PnDivide:
    MOV  DX, 0
    DIV  BX
    PUSH DX
    INC  CX
    CMP  AX, 0
    JNE  PnDivide

PnPrint:
    POP  DX
    ADD  DL, '0'
    PRINT_CHAR
    LOOP PnPrint

    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
PrintNum ENDP

; -----------------------------------------------------------
;  PrintHexByte  -  Print byte in AL as 2 hex digits
; -----------------------------------------------------------
PrintHexByte PROC NEAR
    PUSH AX
    PUSH CX
    PUSH DX

    MOV  CX, 2

PhbLoop:
    ROL  AL, 4
    MOV  DL, AL
    AND  DL, 0Fh
    ADD  DL, '0'
    CMP  DL, '9'+1
    JB   PhbNoAlpha
    ADD  DL, 7
PhbNoAlpha:
    PRINT_CHAR
    LOOP PhbLoop

    POP  DX
    POP  CX
    POP  AX
    RET
PrintHexByte ENDP

; -----------------------------------------------------------
;  HexCharToNibble  -  Convert hex char in AL to nibble
; -----------------------------------------------------------
HexCharToNibble PROC NEAR
    CMP  AL, '9'
    JBE  HctnIsDigit
    AND  AL, 0DFh
    SUB  AL, 7
HctnIsDigit:
    SUB  AL, '0'
    RET
HexCharToNibble ENDP

; -----------------------------------------------------------
;  ReadHexByte  -  Read 2 hex chars from keyboard -> AL
; -----------------------------------------------------------
ReadHexByte PROC NEAR
    PUSH BX

    MOV  AH, 01h
    INT  21h
    CALL HexCharToNibble
    MOV  BL, AL
    SHL  BL, 4

    MOV  AH, 01h
    INT  21h
    CALL HexCharToNibble
    OR   BL, AL
    MOV  AL, BL

    POP  BX
    RET
ReadHexByte ENDP

; -----------------------------------------------------------
;  ReadByte  -  Read decimal integer from keyboard -> AX
; -----------------------------------------------------------
ReadByte PROC NEAR
    PUSH BX
    PUSH CX
    PUSH DX

    MOV  AX, 0

RbLoop:
    MOV  AH, 01h
    INT  21h
    CMP  AL, 0Dh
    JE   RbDone
    CMP  AL, '0'
    JB   RbLoop
    CMP  AL, '9'
    JA   RbLoop
    SUB  AL, '0'
    MOV  BL, AL
    MOV  AH, 0
    XCHG AX, BX
    MOV  CX, 10
    MUL  CX
    ADD  AX, BX
    JMP  RbLoop

RbDone:
    POP  DX
    POP  CX
    POP  BX
    RET
ReadByte ENDP

; -----------------------------------------------------------
;  CountBits  -  Count set bits in AL, result in CL
; -----------------------------------------------------------
CountBits PROC NEAR
    PUSH AX

    MOV  CL, 0
    MOV  CH, 8

CbLoop:
    SHR  AL, 1
    JNC  CbNoSet
    INC  CL
CbNoSet:
    DEC  CH
    JNZ  CbLoop

    POP  AX
    RET
CountBits ENDP

; -----------------------------------------------------------
;  ShowMenu  -  Display the main menu
; -----------------------------------------------------------
ShowMenu PROC NEAR
    NEWLINE
    PRINT_STR banner
    NEWLINE
    PRINT_STR menuTitle
    NEWLINE
    PRINT_STR banner
    NEWLINE
    PRINT_STR menu1
    NEWLINE
    PRINT_STR menu2
    NEWLINE
    PRINT_STR menu3
    NEWLINE
    PRINT_STR menu4
    NEWLINE
    PRINT_STR menu5
    NEWLINE
    PRINT_STR banner
    NEWLINE
    RET
ShowMenu ENDP

; -----------------------------------------------------------
;  DisplayReport  -  Print summary of all modules
; -----------------------------------------------------------
DisplayReport PROC NEAR
    NEWLINE
    PRINT_STR repTitle
    NEWLINE
    PRINT_STR divider
    NEWLINE
    PRINT_STR repNum
    NEWLINE
    PRINT_STR repStr
    NEWLINE
    PRINT_STR repBit
    NEWLINE
    RET
DisplayReport ENDP

; -----------------------------------------------------------
;  MAIN  -  Program entry, menu loop
; -----------------------------------------------------------
MAIN PROC FAR

    MOV  AX, @DATA
    MOV  DS, AX

MenuLoop:
    CALL ShowMenu
    PRINT_STR menuPrompt

    MOV  AH, 01h
    INT  21h
    MOV  BL, AL
    NEWLINE

    CMP  BL, '1'
    JE   DoNumeric
    CMP  BL, '2'
    JE   DoString
    CMP  BL, '3'
    JE   DoBit
    CMP  BL, '4'
    JE   DoReport
    CMP  BL, '5'
    JE   DoExit

    PRINT_STR invalidMsg
    NEWLINE
    JMP  MenuLoop

DoNumeric:
    CALL NumericModule
    JMP  MenuLoop

DoString:
    CALL StringModule
    JMP  MenuLoop

DoBit:
    CALL BitSecModule
    JMP  MenuLoop

DoReport:
    CALL DisplayReport
    JMP  MenuLoop

DoExit:
    PRINT_STR exitMsg
    NEWLINE
    MOV  AH, 4Ch
    MOV  AL, 0
    INT  21h

MAIN ENDP
END MAIN
