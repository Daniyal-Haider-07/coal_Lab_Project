============================================================
  Multi-Module Assembly Project  -  Build Instructions
============================================================

FILES
-----
  main.asm     - Entry point, ALL shared data, utility procs
                 (PrintNum, PrintHexByte, ReadByte, ReadHexByte,
                  HexCharToNibble, CountBits, ShowMenu, DisplayReport)
  numeric.asm  - Numeric Processing Module (NumericModule)
  strings.asm  - String Processing Module  (StringModule)
  bitsec.asm   - Bit/Security Module       (BitSecModule)

HOW MODULES CONNECT
-------------------
  - All data lives in main.asm, declared PUBLIC
  - Other modules declare that data with EXTRN
  - Each module exports its one procedure with PUBLIC
  - main.asm declares those procedures with EXTRN

ASSEMBLE & LINK (MASM)
----------------------
  ml /c main.asm
  ml /c numeric.asm
  ml /c strings.asm
  ml /c bitsec.asm
  link main.obj + numeric.obj + strings.obj + bitsec.obj, toolkit.exe;

ASSEMBLE & LINK (TASM)
----------------------
  tasm main.asm
  tasm numeric.asm
  tasm strings.asm
  tasm bitsec.asm
  tlink main.obj + numeric.obj + strings.obj + bitsec.obj, toolkit.exe

RUN
---
  toolkit.exe
============================================================
