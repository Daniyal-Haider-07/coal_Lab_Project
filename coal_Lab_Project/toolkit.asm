; ============================================================
;  Menu-Driven Assembly Language Data Processing & Security Toolkit
;  Course: CSC205L - Computer Organization and Assembly Language Lab
;  University of Engineering and Technology, New Campus, Lahore
; ============================================================
; Tools Required:
;   Assembler : MASM (Microsoft Macro Assembler) or TASM
;   Linker    : LINK / TLINK
;   OS        : DOS / DOSBox (for INT 21h services)
;   Command   : ml /c /Zi toolkit.asm
;               link toolkit.obj
; ============================================================

.MODEL SMALL
.STACK 200h

; ============================================================
;  MACROS
; ============================================================

; Print a '$'-terminated string stored at label
PRINT_STR MACRO label
    LEA  DX, label
    MOV  AH, 09h
    INT  21h
ENDM

; Print a newline (CR + LF)
NEWLINE MACRO
    MOV  AH, 02h
    MOV  DL, 0Dh
    INT  21h
    MOV  DL, 0Ah
    INT  21h
ENDM

; Print a single character in DL
PRINT_CHAR MACRO
    MOV  AH, 02h
    INT  21h
ENDM

; ============================================================
;  DATA SEGMENT
; ============================================================
.DATA

; --- Menu strings ---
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

; --- Numeric Module ---
numTitle    DB  "  === NUMERIC PROCESSING MODULE ===$"
numPrompt   DB  "  Enter 5 integers (press Enter after each):$"
numInpPr    DB  "  Value: $"
sumMsg      DB  "  Sum     : $"
avgMsg      DB  "  Average : $"
minMsg      DB  "  Min     : $"
maxMsg      DB  "  Max     : $"
sortMsg     DB  "  Sorted  : $"
numDone     DB  "  Numeric module done.$"

; --- String Module ---
strTitle    DB  "  === STRING PROCESSING MODULE ===$"
strPrompt   DB  "  Enter a string (max 60 chars): $"
lenMsg      DB  "  Length   : $"
revMsg      DB  "  Reversed : $"
caseMsg     DB  "  Uppercase: $"
paliMsg     DB  "  Palindrome check: $"
isPali      DB  "YES$"
notPali     DB  "NO $"

; --- Bit/Security Module ---
bitTitle    DB  "  === BIT-LEVEL / SECURITY MODULE ===$"
xorKey      DB  "  XOR Key (hex byte, e.g. 3A): $"
xorEncMsg   DB  "  XOR Encoded (hex): $"
xorDecMsg   DB  "  XOR Decoded       : $"
bitCntMsg   DB  "  Bit count of key  : $"
parMsg      DB  "  Parity of key     : $"
evenPar     DB  "EVEN$"
oddPar      DB  "ODD $"

; --- Report ---
repTitle    DB  "  === SUMMARY REPORT ===$"
repNum      DB  "  Numeric: Sum, Avg, Min, Max computed.$"
repStr      DB  "  String : Length, Case, Reverse, Palindrome.$"
repBit      DB  "  Bit    : XOR encode/decode, bit-count, parity.$"

; --- Data buffers ---
numArray    DW  5 DUP(0)        ; stores 5 integers
strBuffer   DB  62, 0, 60 DUP(0)  ; DOS buffered input (max 60)
inputBuf    DB  10, 0, 10 DUP(0)  ; small input buffer

; --- Computed results ---
sumResult   DW  0
avgResult   DW  0
minResult   DW  0
maxResult   DW  0
xorKeyByte  DB  0
strLen      DW  0

; ============================================================
;  CODE SEGMENT
; ============================================================
.CODE

; ============================================================
;  PROCEDURE: PrintNum
;  Prints a 16-bit unsigned integer in AX
; ============================================================
PrintNum PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV  BX, 10
    MOV  CX, 0          ; digit counter

@@divide:
    MOV  DX, 0
    DIV  BX             ; AX = quotient, DX = remainder
    PUSH DX             ; save digit
    INC  CX
    CMP  AX, 0
    JNE  @@divide

@@print:
    POP  DX
    ADD  DL, '0'
    PRINT_CHAR
    LOOP @@print

    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
PrintNum ENDP

; ============================================================
;  PROCEDURE: PrintHexByte
;  Prints byte in AL as 2-digit hex
; ============================================================
PrintHexByte PROC NEAR
    PUSH AX
    PUSH CX
    PUSH DX

    MOV  CX, 2
@@hexLoop:
    ROL  AL, 4
    MOV  DL, AL
    AND  DL, 0Fh
    ADD  DL, '0'
    CMP  DL, '9'+1
    JB   @@noAlpha
    ADD  DL, 7          ; 'A'-'9'-1
@@noAlpha:
    PRINT_CHAR
    LOOP @@hexLoop

    POP  DX
    POP  CX
    POP  AX
    RET
PrintHexByte ENDP

; ============================================================
;  PROCEDURE: ReadByte
;  Reads a signed 16-bit decimal integer from keyboard -> AX
;  Accepts digits 0-9 only (positive integers for simplicity)
; ============================================================
ReadByte PROC NEAR
    PUSH BX
    PUSH CX
    PUSH DX

    MOV  AX, 0
@@rdLoop:
    MOV  AH, 01h
    INT  21h            ; read char into AL with echo
    CMP  AL, 0Dh        ; Enter key?
    JE   @@rdDone
    CMP  AL, '0'
    JB   @@rdLoop
    CMP  AL, '9'
    JA   @@rdLoop
    SUB  AL, '0'
    MOV  BL, AL
    MOV  AH, 0
    XCHG AX, BX
    MOV  CX, 10
    MUL  CX             ; AX = AX*10
    ADD  AX, BX
    JMP  @@rdLoop
@@rdDone:
    POP  DX
    POP  CX
    POP  BX
    RET
ReadByte ENDP

; ============================================================
;  PROCEDURE: ReadHexByte
;  Reads 2 hex chars from keyboard -> AL
; ============================================================
ReadHexByte PROC NEAR
    PUSH BX

    ; first nibble
    MOV  AH, 01h
    INT  21h
    CALL HexCharToNibble
    MOV  BL, AL
    SHL  BL, 4

    ; second nibble
    MOV  AH, 01h
    INT  21h
    CALL HexCharToNibble
    OR   BL, AL
    MOV  AL, BL

    POP  BX
    RET
ReadHexByte ENDP

; ============================================================
;  PROCEDURE: HexCharToNibble
;  Converts hex char in AL ('0'-'9','A'-'F') to nibble
; ============================================================
HexCharToNibble PROC NEAR
    CMP  AL, '9'
    JBE  @@digit
    AND  AL, 0DFh       ; uppercase
    SUB  AL, 7
@@digit:
    SUB  AL, '0'
    RET
HexCharToNibble ENDP

; ============================================================
;  PROCEDURE: CountBits
;  Counts set bits in AL -> returns count in CL
; ============================================================
CountBits PROC NEAR
    PUSH AX
    MOV  CL, 0
    MOV  CH, 8
@@bitLoop:
    SHR  AL, 1
    JNC  @@noSet
    INC  CL
@@noSet:
    DEC  CH
    JNZ  @@bitLoop
    POP  AX
    RET
CountBits ENDP

; ============================================================
;  PROCEDURE: NumericModule
; ============================================================
NumericModule PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH SI

    NEWLINE
    PRINT_STR numTitle
    NEWLINE
    PRINT_STR numPrompt
    NEWLINE

    ; --- Input 5 integers ---
    MOV  SI, 0
    MOV  CX, 5
@@inputLoop:
    PRINT_STR numInpPr
    CALL ReadByte
    MOV  numArray[SI], AX
    ADD  SI, 2
    NEWLINE
    LOOP @@inputLoop

    ; --- Sum ---
    MOV  AX, 0
    MOV  SI, 0
    MOV  CX, 5
@@sumLoop:
    ADD  AX, numArray[SI]
    ADD  SI, 2
    LOOP @@sumLoop
    MOV  sumResult, AX

    ; --- Average ---
    MOV  DX, 0
    MOV  BX, 5
    DIV  BX
    MOV  avgResult, AX

    ; --- Min & Max ---
    MOV  AX, numArray[0]
    MOV  BX, AX
    MOV  SI, 2
    MOV  CX, 4
@@minMaxLoop:
    MOV  DX, numArray[SI]
    CMP  DX, AX
    JAE  @@noMin
    MOV  AX, DX
@@noMin:
    CMP  DX, BX
    JBE  @@noMax
    MOV  BX, DX
@@noMax:
    ADD  SI, 2
    LOOP @@minMaxLoop
    MOV  minResult, AX
    MOV  maxResult, BX

    ; --- Bubble Sort (ascending) ---
    MOV  CX, 4          ; outer loop n-1 passes
@@outerSort:
    PUSH CX
    MOV  SI, 0
    MOV  BX, CX         ; inner count
@@innerSort:
    MOV  AX, numArray[SI]
    MOV  DX, numArray[SI+2]
    CMP  AX, DX
    JBE  @@noSwap
    MOV  numArray[SI], DX
    MOV  numArray[SI+2], AX
@@noSwap:
    ADD  SI, 2
    DEC  BX
    JNZ  @@innerSort
    POP  CX
    LOOP @@outerSort

    ; --- Display Results ---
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
@@printSort:
    MOV  AX, numArray[SI]
    CALL PrintNum
    MOV  DL, ' '
    PRINT_CHAR
    ADD  SI, 2
    LOOP @@printSort
    NEWLINE

    PRINT_STR numDone
    NEWLINE

    POP  SI
    POP  CX
    POP  BX
    POP  AX
    RET
NumericModule ENDP

; ============================================================
;  PROCEDURE: StringModule
; ============================================================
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

    ; --- Buffered input ---
    LEA  DX, strBuffer
    MOV  AH, 0Ah
    INT  21h
    NEWLINE

    MOV  BL, strBuffer+1   ; actual chars typed
    MOV  BH, 0
    MOV  strLen, BX

    ; --- Print Length ---
    PRINT_STR lenMsg
    MOV  AX, strLen
    CALL PrintNum
    NEWLINE

    ; --- Uppercase conversion (in place) ---
    LEA  SI, strBuffer+2
    MOV  CX, strLen
@@caseLoop:
    MOV  AL, [SI]
    CMP  AL, 'a'
    JB   @@notLow
    CMP  AL, 'z'
    JA   @@notLow
    AND  AL, 0DFh       ; clear bit 5 -> uppercase
    MOV  [SI], AL
@@notLow:
    INC  SI
    LOOP @@caseLoop

    PRINT_STR caseMsg
    LEA  SI, strBuffer+2
    MOV  CX, strLen
@@printCase:
    MOV  DL, [SI]
    PRINT_CHAR
    INC  SI
    LOOP @@printCase
    NEWLINE

    ; --- Reverse & print ---
    PRINT_STR revMsg
    LEA  SI, strBuffer+2
    MOV  CX, strLen
    ADD  SI, CX
    DEC  SI             ; point to last char
@@printRev:
    MOV  DL, [SI]
    PRINT_CHAR
    DEC  SI
    LOOP @@printRev
    NEWLINE

    ; --- Palindrome check (compare original uppercase vs reversed) ---
    LEA  SI, strBuffer+2
    LEA  DI, strBuffer+2
    MOV  CX, strLen
    ADD  DI, CX
    DEC  DI
    MOV  AX, CX
    SHR  AX, 1          ; half-length for comparison
    MOV  CX, AX
    MOV  BL, 1          ; assume palindrome

@@paliLoop:
    MOV  AL, [SI]
    CMP  AL, [DI]
    JE   @@paliMatch
    MOV  BL, 0
    JMP  @@paliDone
@@paliMatch:
    INC  SI
    DEC  DI
    LOOP @@paliLoop

@@paliDone:
    PRINT_STR paliMsg
    CMP  BL, 1
    JNE  @@notPalin
    PRINT_STR isPali
    JMP  @@paliEnd
@@notPalin:
    PRINT_STR notPali
@@paliEnd:
    NEWLINE

    POP  DI
    POP  SI
    POP  CX
    POP  BX
    POP  AX
    RET
StringModule ENDP

; ============================================================
;  PROCEDURE: BitSecurityModule
; ============================================================
BitSecurityModule PROC NEAR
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

    ; --- XOR Encode the string buffer ---
    PRINT_STR xorEncMsg
    LEA  SI, strBuffer+2
    MOV  BL, strBuffer+1
    MOV  BH, 0
    MOV  CX, BX
    CMP  CX, 0
    JE   @@skipEnc

@@encLoop:
    MOV  AL, [SI]
    XOR  AL, xorKeyByte
    CALL PrintHexByte
    MOV  DL, ' '
    PRINT_CHAR
    INC  SI
    LOOP @@encLoop

@@skipEnc:
    NEWLINE

    ; --- XOR Decode (XOR again restores original) ---
    PRINT_STR xorDecMsg
    LEA  SI, strBuffer+2
    MOV  CX, BX
@@decLoop:
    MOV  AL, [SI]
    XOR  AL, xorKeyByte     ; XOR twice = original
    XOR  AL, xorKeyByte
    MOV  DL, AL
    PRINT_CHAR
    INC  SI
    LOOP @@decLoop
    NEWLINE

    ; --- Bit Count ---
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
    JNZ  @@oddParity
    PRINT_STR evenPar
    JMP  @@parDone
@@oddParity:
    PRINT_STR oddPar
@@parDone:
    NEWLINE

    POP  SI
    POP  CX
    POP  BX
    POP  AX
    RET
BitSecurityModule ENDP

; ============================================================
;  PROCEDURE: DisplayReport
; ============================================================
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

; ============================================================
;  PROCEDURE: ShowMenu
; ============================================================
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

; ============================================================
;  MAIN ENTRY POINT
; ============================================================
MAIN PROC FAR
    ; Initialize data segment
    MOV  AX, @DATA
    MOV  DS, AX

@@menuLoop:
    CALL ShowMenu
    PRINT_STR menuPrompt

    ; Read single char choice
    MOV  AH, 01h
    INT  21h
    MOV  BL, AL        ; save choice
    NEWLINE

    CMP  BL, '1'
    JE   @@doNumeric
    CMP  BL, '2'
    JE   @@doString
    CMP  BL, '3'
    JE   @@doBit
    CMP  BL, '4'
    JE   @@doReport
    CMP  BL, '5'
    JE   @@doExit

    ; Invalid
    PRINT_STR invalidMsg
    NEWLINE
    JMP  @@menuLoop

@@doNumeric:
    CALL NumericModule
    JMP  @@menuLoop

@@doString:
    CALL StringModule
    JMP  @@menuLoop

@@doBit:
    CALL BitSecurityModule
    JMP  @@menuLoop

@@doReport:
    CALL DisplayReport
    JMP  @@menuLoop

@@doExit:
    PRINT_STR exitMsg
    NEWLINE

    ; DOS terminate
    MOV  AH, 4Ch
    MOV  AL, 0
    INT  21h

MAIN ENDP
END MAIN