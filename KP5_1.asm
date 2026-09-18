; ============================================================
; Комп'ютерний практикум №5
; Переписати КП2 з використанням одного макроса
;
; Завдання КП2: ввести ціле число, виконати операцію -78,
; вивести результат. Захист від некоректного вводу.
; Діапазон вводу: [-32690..32767] (щоб результат не вийшов за межі)
;
; Макрос: PRINT_MSG <label>
;   Виводить рядок на екран через INT 21h, функція 9
;   Параметр: ім'я мітки рядка у сегменті даних
; ============================================================

; ============================================================
; ВИЗНАЧЕННЯ МАКРОСА
PRINT_MSG MACRO STR
    PUSH AX
    PUSH DX
    LEA  DX, STR
    MOV  AH, 9
    INT  21h
    POP  DX
    POP  AX
ENDM

; ============================================================
STSEG SEGMENT PARA STACK "STACK"
    DB 256 DUP ("STACK")
STSEG ENDS

DSEG SEGMENT PARA PUBLIC "DATA"
    ; --- інтерфейс ---
    MSG_TITLE  DB 13,10,'=== KP2 | Variant 26 ===',13,10
               DB 'Operation: Z = X - 78',13,10
               DB 'Input range: [-32690..32767]',13,10,'$'
    MSG_ENTER  DB 13,10,'Enter X: $'
    MSG_RESULT DB 13,10,'Result Z = $'
    MSG_ERR    DB 13,10,'ERROR: invalid input or out of range!$'
    MSG_CONT   DB 13,10,'Continue? (Y/N): $'

    INMES      DB 7, 0, 7 DUP (0)
    NEGFLAG    DB 0
    RESULT     DW 0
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
    JNC  CHECK_RANGE
    JMP  DO_ERROR

CHECK_RANGE:
    ; перевірка [-32690..32767]
    CMP  AX, -32690
    JGE  CHK_MAX
    JMP  DO_ERROR
CHK_MAX:
    CMP  AX, 32767
    JLE  CALC
    JMP  DO_ERROR

CALC:
    ; Z = X - 78
    SUB  AX, 78
    JO   DO_ERROR           ; переповнення після віднімання
    MOV  RESULT, AX

    PRINT_MSG MSG_RESULT
    MOV  AX, RESULT
    CALL PRINT_INT

    JMP  ASK_CONT

DO_ERROR:
    PRINT_MSG MSG_ERR
    PRINT_MSG MSG_ENTER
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
; INPUT_NUM -> AX, CF=0 успіх / CF=1 помилка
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
    CMP  BX, 32767
    JBE  IN_NEG_OK
    CMP  BX, 32768
    JA   IN_ERR
IN_NEG_OK:
    NEG  AX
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
; PRINT_INT — вивести AX як знакове десяткове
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
