; Комп'ютерний практикум №3, варіант 26
; (x^3+2x^2)/x   якщо x < 0   => x^2+2x
; Z = x^4        якщо 0<=x<5
; (x^2-8x+6)/x^2 якщо x>=5   => ціла + остача/знаменник
; Діапазон: [-181..181]

STSEG SEGMENT PARA STACK "STACK"
          DB 256 DUP ("STACK")
STSEG ENDS

DSEG SEGMENT PARA PUBLIC "DATA"
    MSG_ENTER  DB 13,10,'Enter x [-181..181] -> $'
    MSG_RESULT DB 13,10,'Z = $'
    MSG_ERROR  DB 13,10,'ERROR: invalid input or out of range!$'
    MSG_CONT   DB 13,10,'Continue? (Y/N): $'
    MSG_REM    DB ' remainder $'
    MSG_SLASH  DB '/$'

    INMES      DB 7, 0, 7 DUP (0)

    XVAL       DW 0 ; змінна для збереження x
    ZVAL       DW 0 ; змінна для результату Z
    REMVAL     DW 0 ; змінна для остачі ділення
    DENVAL     DW 0 ; змінна для знаменника
    NEGFLAG    DB 0 
DSEG ENDS

CSEG SEGMENT PARA PUBLIC "CODE"

MAIN PROC FAR
                  ASSUME CS:CSEG, DS:DSEG, SS:STSEG

                  PUSH   DS
                  XOR    AX, AX
                  PUSH   AX

                  MOV    AX, DSEG
                  MOV    DS, AX

    MAIN_LOOP:
                  LEA    DX, MSG_ENTER
                  MOV    AH, 9
                  INT    21h

    INPUT_AGAIN:
                  MOV    INMES,   7
                  MOV    INMES+1, 0

                  LEA    DX, INMES
                  MOV    AH, 10
                  INT    21h

                  CALL   STRING_TO_NUM
                  JNC    RANGE_OK
                  JMP    DO_ERROR

    RANGE_OK:
                  CMP    AX, -181
                  JGE    CHK_MAX
                  JMP    DO_ERROR
    CHK_MAX:
                  CMP    AX, 181
                  JLE    IN_RANGE
                  JMP    DO_ERROR

    IN_RANGE:
                  MOV    XVAL, AX   ; зберегти x
                  CMP    AX, 0      ; перевірка x < 0
                  JL     BRANCH_NEG ; якщо x < 0 - гілка 1
                  CMP    AX, 5      ; перевірка x < 5
                  JL     BRANCH_ZERO ; якщо 0 ≤ x < 5 - гілка 2
                  JMP    BRANCH_POS ; інакше x ≥ 5 - гілка 3

    ;--- ГІЛКА 1: x < 0 => Z = x^2 + 2x ---
    BRANCH_NEG:
                  MOV    AX, XVAL
                  MOV    BX, AX
                  IMUL   BX
                  TEST   DX, DX
                  JZ     NEG_X2_OK
                  JMP    DO_ERROR
    NEG_X2_OK:
                  MOV    BX, AX

                  MOV    AX, XVAL
                  MOV    CX, 2
                  IMUL   CX
                  MOV    CX, AX
                  SAR    CX, 15
                  CMP    DX, CX
                  JE     NEG_2X_OK
                  JMP    DO_ERROR
    NEG_2X_OK:
                  ADD    BX, AX
                  JNO    NEG_OK
                  JMP    DO_ERROR
    NEG_OK:
                  MOV    ZVAL, BX
                  LEA    DX, MSG_RESULT
                  MOV    AH, 9
                  INT    21h
                  MOV    AX, ZVAL
                  CALL   PRINT_INT
                  JMP    ASK_CONTINUE

    ;--- ГІЛКА 2: 0<=x<5 => Z = x^4 ---
    BRANCH_ZERO:
                  MOV    AX, XVAL
                  CMP    AX, 0
                  JNE    CALC_X4
                  MOV    ZVAL, 0
                  JMP    PRINT_SIMPLE
    CALC_X4:
                  MOV    BX, AX
                  MUL    BX
                  MUL    AX
                  TEST   DX, DX
                  JZ     X4_OK
                  JMP    DO_ERROR
    X4_OK:
                  CMP    AX, 32767
                  JBE    X4_SAVE
                  JMP    DO_ERROR
    X4_SAVE:
                  MOV    ZVAL, AX
    PRINT_SIMPLE:
                  LEA    DX, MSG_RESULT
                  MOV    AH, 9
                  INT    21h
                  MOV    AX, ZVAL
                  CALL   PRINT_INT
                  JMP    ASK_CONTINUE

    ;--- ГІЛКА 3: x>=5 => Z = (x^2-8x+6)/x^2 ---
    BRANCH_POS:
                  MOV    AX, XVAL
                  MOV    BX, AX
                  IMUL   BX
                  TEST   DX, DX
                  JZ     POS_X2_OK
                  JMP    DO_ERROR
    POS_X2_OK:
                  MOV    BX, AX

                  MOV    AX, XVAL
                  MOV    CX, 8
                  IMUL   CX
                  MOV    CX, AX
                  SAR    CX, 15
                  CMP    DX, CX
                  JE     POS_8X_OK
                  JMP    DO_ERROR
    POS_8X_OK:
                  SUB    BX, AX
                  JNO    POS_SUB_OK
                  JMP    DO_ERROR
    POS_SUB_OK:
                  ADD    BX, 6
                  JNO    POS_ADD_OK
                  JMP    DO_ERROR
    POS_ADD_OK:
                  MOV    AX, XVAL
                  MOV    CX, AX
                  IMUL   CX
                  TEST   DX, DX
                  JZ     POS_DEN_OK
                  JMP    DO_ERROR
    POS_DEN_OK:
                  MOV    CX, AX
                  MOV    AX, BX
                  CWD
                  IDIV   CX
                  MOV    ZVAL,   AX
                  MOV    REMVAL, DX
                  MOV    DENVAL, CX

                  LEA    DX, MSG_RESULT
                  MOV    AH, 9
                  INT    21h
                  MOV    AX, ZVAL
                  CALL   PRINT_INT

                  LEA    DX, MSG_REM
                  MOV    AH, 9
                  INT    21h
                  MOV    AX, REMVAL
                  CALL   PRINT_INT

                  LEA    DX, MSG_SLASH
                  MOV    AH, 9
                  INT    21h
                  MOV    AX, DENVAL
                  CALL   PRINT_INT
                  JMP    ASK_CONTINUE

    DO_ERROR:
                  LEA    DX, MSG_ERROR
                  MOV    AH, 9
                  INT    21h
                  LEA    DX, MSG_ENTER
                  MOV    AH, 9
                  INT    21h
                  JMP    INPUT_AGAIN

    ASK_CONTINUE:
                  LEA    DX, MSG_CONT
                  MOV    AH, 9
                  INT    21h
                  MOV    AH, 1
                  INT    21h
                  CMP    AL, 'Y'
                  JE     DO_AGAIN
                  CMP    AL, 'y'
                  JNE    DO_EXIT
    DO_AGAIN:
                  JMP    MAIN_LOOP
    DO_EXIT:
                  RET

MAIN ENDP

;=============================================================
STRING_TO_NUM PROC NEAR
                  PUSH   BX
                  PUSH   CX
                  PUSH   DX
                  PUSH   SI

                  XOR    CX, CX
                  MOV    CL, INMES+1
                  CMP    CL, 0
                  JNE    STN_START
                  STC
                  JMP    STN_END

    STN_START:
                  LEA    SI, INMES+2
                  XOR    BX, BX
                  MOV    NEGFLAG, 0

                  MOV    AL, [SI]
                  CMP    AL, '-'
                  JNE    STN_CHKPLUS
                  MOV    NEGFLAG, 1
                  INC    SI
                  DEC    CL
                  JMP    STN_DIGITS
    STN_CHKPLUS:
                  CMP    AL, '+'
                  JNE    STN_DIGITS
                  INC    SI
                  DEC    CL
    STN_DIGITS:
                  CMP    CL, 0
                  JNE    STN_LOOP
                  STC
                  JMP    STN_END

    STN_LOOP:
                  MOV    AL, [SI]
                  CMP    AL, ' '
                  JE     STN_ERR
                  CMP    AL, '0'
                  JB     STN_ERR
                  CMP    AL, '9'
                  JA     STN_ERR
                  SUB    AL, '0'

                  CMP    BX, 3276
                  JA     STN_ERR

                  PUSH   AX
                  MOV    AX, BX
                  MOV    DX, 10
                  MUL    DX
                  MOV    BX, AX
                  POP    AX

                  XOR    AH, AH
                  ADD    BX, AX
                  JC     STN_ERR

                  INC    SI
                  DEC    CL
                  JNZ    STN_LOOP

                  ; застосування знаку
                  MOV    AX, BX
                  CMP    NEGFLAG, 1
                  JNE    STN_POS

                  ; від'ємне: перевірка AX <= 181 (наш діапазон)
                  ; CMP AX, 32768 викликає варнінг — замінюємо на перевірку OF після NEG
                  ; просто негуємо і перевіряємо переповнення
                  NEG    AX
                  JO     STN_ERR                       ; переповнення (було 0, стало -32768 — нормально, але >181 відсіється вище)
                  CLC
                  JMP    STN_END

    STN_POS:
                  CMP    AX, 32767
                  JA     STN_ERR
                  CLC
                  JMP    STN_END

    STN_ERR:
                  STC

    STN_END:
                  POP    SI
                  POP    DX
                  POP    CX
                  POP    BX
                  RET
STRING_TO_NUM ENDP

;=============================================================
PRINT_INT PROC NEAR
                  PUSH   AX
                  PUSH   BX
                  PUSH   CX
                  PUSH   DX

                  XOR    CX, CX
                  OR     AX, AX
                  JNS    PI_POS
                  PUSH   AX
                  MOV    AL, '-'
                  INT    29h
                  POP    AX
                  NEG    AX
    PI_POS:
                  MOV    BX, 10
    PI_DIV:
                  XOR    DX, DX
                  DIV    BX
                  ADD    DL, '0'
                  PUSH   DX
                  INC    CX
                  TEST   AX, AX
                  JNZ    PI_DIV
    PI_PRINT:
                  POP    AX
                  INT    29h
                  LOOP   PI_PRINT

                  POP    DX
                  POP    CX
                  POP    BX
                  POP    AX
                  RET
PRINT_INT ENDP

CSEG ENDS
END MAIN