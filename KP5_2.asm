; ============================================================
; Комп'ютерний практикум №5, варіант 26 — Завдання 2
; Переписати КП3 з використанням макросів та передачею параметрів
;
; Завдання КП3 варіант 26:
;   (x^3+2x^2)/x   якщо x < 0   => x^2 + 2x
;   Z = x^4         якщо 0<=x<5
;   (x^2-8x+6)/x^2 якщо x>=5   => ціла частина + остача/знаменник
;   Діапазон вводу: [-181..181]
;
; Макроси:
;   PRINT_MSG STR       — вивід рядка (параметр: мітка)
;   INPUT_VAL LABEL     — ввести число, результат в AX, CF=1 помилка
;   PRINT_LABEL STR     — вивід рядка-мітки (псевдонім для зручності)
;   CALC_NEG            — обчислення гілки x<0
;   CALC_ZERO           — обчислення гілки 0<=x<5
;   PRINT_DIVRES Q,R,D  — вивід результату ділення: Q remainder R/D
; ============================================================

; ============================================================
; МАКРОСИ
; ============================================================

PRINT_MSG MACRO STR
    ;; Macro: print string STR$ to screen
    PUSH AX
    PUSH DX
    LEA  DX, STR
    MOV  AH, 9
    INT  21h
    POP  DX
    POP  AX
ENDM

; ----------------------------------------------------------
PRINT_NUM MACRO REG
    ;; Macro: print signed integer from REG (must be AX-compatible)
    ;; Calls PRINT_INT procedure
    MOV  AX, REG
    CALL PRINT_INT
ENDM

; ----------------------------------------------------------
DO_ERROR_MSG MACRO
    ;; Macro: show error and re-prompt
    PRINT_MSG MSG_ERR
    PRINT_MSG MSG_ENTER
ENDM

; ----------------------------------------------------------
CHECK_OVF MACRO
    ;; Macro: set ZF based on IMUL overflow check
    ;; ZF=1 -> no overflow; ZF=0 -> overflow
    ;; After macro: use JE to skip error, or JNE to jump to error
    PUSH CX
    MOV  CX, AX
    SAR  CX, 15
    CMP  DX, CX
    POP  CX
ENDM

; ============================================================
STSEG SEGMENT PARA STACK "STACK"
    DB 256 DUP ("STACK")
STSEG ENDS

DSEG SEGMENT PARA PUBLIC "DATA"
    MSG_TITLE  DB 13,10,'=== KP3 | Variant 26 ===',13,10
               DB 'Computes Z for entered X:',13,10
               DB '  x < 0        : Z = x^2 + 2x',13,10
               DB '  0 <= x < 5   : Z = x^4',13,10
               DB '  x >= 5       : Z = (x^2-8x+6)/x^2',13,10
               DB '                 (shown as: Z = Q remainder R/D)',13,10
               DB 'Input range: [-181..181]',13,10,'$'
    MSG_ENTER  DB 13,10,'Enter x [-181..181]: $'
    MSG_RESULT DB 13,10,'Z = $'
    MSG_REM    DB ' remainder $'
    MSG_SLASH  DB '/$'
    MSG_ERR    DB 13,10,'ERROR: invalid input or out of range!$'
    MSG_CONT   DB 13,10,'Continue? (Y/N): $'

    INMES      DB 7, 0, 7 DUP (0)
    NEGFLAG    DB 0
    XVAL       DW 0
    ZVAL       DW 0
    REMVAL     DW 0
    DENVAL     DW 0
DSEG ENDS

CSEG SEGMENT PARA PUBLIC "CODE"
MAIN PROC FAR
    ASSUME CS:CSEG, DS:DSEG, SS:STSEG
    PUSH DS
    XOR  AX, AX
    PUSH AX
    MOV  AX, DSEG
    MOV  DS, AX

    PRINT_MSG MSG_TITLE

MAIN_LOOP:
    PRINT_MSG MSG_ENTER

INPUT_AGAIN:
    CALL INPUT_NUM
    JNC  RANGE_OK
    JMP  DO_ERR

RANGE_OK:
    CMP  AX, -181
    JGE  CHK_MAX
    JMP  DO_ERR
CHK_MAX:
    CMP  AX, 181
    JLE  IN_RANGE
    JMP  DO_ERR

IN_RANGE:
    MOV  XVAL, AX
    CMP  AX, 0
    JL   BRANCH_NEG
    CMP  AX, 5
    JL   BRANCH_ZERO
    JMP  BRANCH_POS

; --- ГІЛКА 1: x < 0 => Z = x^2 + 2x ---
BRANCH_NEG:
    ; x^2
    MOV  AX, XVAL
    MOV  BX, AX
    IMUL BX              ; DX:AX = x^2
    TEST DX, DX
    JZ   NEG_X2_OK
    JMP  BRANCH_ERR
NEG_X2_OK:
    MOV  BX, AX          ; BX = x^2

    ; 2x — використовуємо макрос CHECK_OVF
    MOV  AX, XVAL
    MOV  CX, 2
    IMUL CX              ; DX:AX = 2x
    CHECK_OVF            ; перевірка переповнення через макрос
    JE   NEG_2X_FINE
    JMP  BRANCH_ERR
NEG_2X_FINE:

    ; Z = x^2 + 2x
    ADD  BX, AX
    JNO  NEG_OK
    JMP  BRANCH_ERR
NEG_OK:
    MOV  ZVAL, BX
    PRINT_MSG MSG_RESULT
    PRINT_NUM ZVAL
    JMP  ASK_CONT

; --- ГІЛКА 2: 0<=x<5 => Z = x^4 ---
BRANCH_ZERO:
    MOV  AX, XVAL
    CMP  AX, 0
    JNE  CALC_X4
    MOV  ZVAL, 0
    JMP  PRINT_ZERO
CALC_X4:
    MOV  BX, AX
    MUL  BX              ; AX = x^2
    MUL  AX              ; AX = x^4
    TEST DX, DX
    JZ   X4_OK
    JMP  BRANCH_ERR
X4_OK:
    CMP  AX, 32767
    JBE  X4_SAVE
    JMP  BRANCH_ERR
X4_SAVE:
    MOV  ZVAL, AX
PRINT_ZERO:
    PRINT_MSG MSG_RESULT
    PRINT_NUM ZVAL
    JMP  ASK_CONT

; --- ГІЛКА 3: x>=5 => Z = (x^2-8x+6)/x^2 ---
BRANCH_POS:
    ; числівник: x^2
    MOV  AX, XVAL
    MOV  BX, AX
    IMUL BX
    TEST DX, DX
    JZ   POS_X2_OK
    JMP  BRANCH_ERR
POS_X2_OK:
    MOV  BX, AX          ; BX = x^2

    ; 8x — перевірка через макрос CHECK_OVF
    MOV  AX, XVAL
    MOV  CX, 8
    IMUL CX
    CHECK_OVF
    JNE  BRANCH_ERR

    ; x^2 - 8x + 6
    SUB  BX, AX
    JNO  POS_SUB_OK
    JMP  BRANCH_ERR
POS_SUB_OK:
    ADD  BX, 6
    JNO  POS_ADD_OK
    JMP  BRANCH_ERR
POS_ADD_OK:
    ; знаменник: x^2
    MOV  AX, XVAL
    MOV  CX, AX
    IMUL CX
    TEST DX, DX
    JZ   POS_DEN_OK
    JMP  BRANCH_ERR
POS_DEN_OK:
    MOV  CX, AX          ; CX = знаменник

    MOV  AX, BX
    CWD
    IDIV CX
    MOV  ZVAL,   AX
    MOV  REMVAL, DX
    MOV  DENVAL, CX

    ; вивід: Z = Q remainder R/D
    PRINT_MSG MSG_RESULT
    PRINT_NUM ZVAL
    PRINT_MSG MSG_REM
    PRINT_NUM REMVAL
    PRINT_MSG MSG_SLASH
    PRINT_NUM DENVAL
    JMP  ASK_CONT

BRANCH_ERR:
DO_ERR:
    DO_ERROR_MSG
    JMP  INPUT_AGAIN

ASK_CONT:
    PRINT_MSG MSG_CONT
    MOV  AH, 1
    INT  21h
    CMP  AL, 'Y'
    JE   DO_AGAIN
    CMP  AL, 'y'
    JNE  DO_EXIT
DO_AGAIN:
    JMP  MAIN_LOOP
DO_EXIT:
    RET
MAIN ENDP

; ============================================================
INPUT_NUM PROC NEAR
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV  INMES,   7
    MOV  INMES+1, 0
    LEA  DX, INMES
    MOV  AH, 10
    INT  21h

    XOR  CX, CX
    MOV  CL, INMES+1
    CMP  CL, 0
    JNE  IN_START
    STC
    JMP  IN_END

IN_START:
    LEA  SI, INMES+2
    XOR  BX, BX
    MOV  NEGFLAG, 0

    MOV  AL, [SI]
    CMP  AL, '-'
    JNE  IN_CHKPLUS
    MOV  NEGFLAG, 1
    INC  SI
    DEC  CL
    JMP  IN_DIGITS
IN_CHKPLUS:
    CMP  AL, '+'
    JNE  IN_DIGITS
    INC  SI
    DEC  CL
IN_DIGITS:
    CMP  CL, 0
    JNE  IN_LOOP
    STC
    JMP  IN_END

IN_LOOP:
    MOV  AL, [SI]
    CMP  AL, ' '
    JE   IN_ERR
    CMP  AL, '0'
    JB   IN_ERR
    CMP  AL, '9'
    JA   IN_ERR
    SUB  AL, '0'
    CMP  BX, 3276
    JA   IN_ERR
    PUSH AX
    MOV  AX, BX
    MOV  DX, 10
    MUL  DX
    MOV  BX, AX
    POP  AX
    XOR  AH, AH
    ADD  BX, AX
    JC   IN_ERR
    INC  SI
    DEC  CL
    JNZ  IN_LOOP

    MOV  AX, BX
    CMP  NEGFLAG, 1
    JNE  IN_POS
    NEG  AX
    JO   IN_ERR
    CLC
    JMP  IN_END
IN_POS:
    CMP  AX, 32767
    JA   IN_ERR
    CLC
    JMP  IN_END
IN_ERR:
    STC
IN_END:
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    RET
INPUT_NUM ENDP

; ============================================================
PRINT_INT PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    XOR  CX, CX
    OR   AX, AX
    JNS  PI_POS
    PUSH AX
    MOV  AL, '-'
    INT  29h
    POP  AX
    NEG  AX
PI_POS:
    MOV  BX, 10
PI_DIV:
    XOR  DX, DX
    DIV  BX
    ADD  DL, '0'
    PUSH DX
    INC  CX
    TEST AX, AX
    JNZ  PI_DIV
PI_PRINT:
    POP  AX
    INT  29h
    LOOP PI_PRINT
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
PRINT_INT ENDP

CSEG ENDS
END MAIN