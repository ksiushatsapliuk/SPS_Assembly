; ============================================================
; Комп'ютерний практикум №5, варіант 26 — Завдання 3
; Переписати КП4 завдання 1 з використанням макросів
; та мітками в тілі макросу (передаються як параметри)
;
; Програма: одновимірний масив [-1638..1638], розмір [1..20]
;   - введення розміру та елементів
;   - сума елементів
;   - пошук максимального елемента
;   - сортування бульбашкою
;   - вивід відсортованого масиву
;
; Макроси:
;   PRINT_MSG STR              - вивід рядка на екран
;   PRINT_NUM REG              - вивід числа з регістру/змінної
;   INPUT_CHECKED MIN,MAX,LBL  - ввід з перевіркою діапазону,
;                                мітки передаються як параметр LBL
;                                щоб уникнути дублювання (замість LOCAL)
;   SWAP_IF_GREATER LBL        - обмін ARR[SI]/ARR[SI+2] якщо потрібно,
;                                мітка NO_SWAP передається як параметр
; ============================================================

; ============================================================
; МАКРОСИ (визначені до сегментів)
; ============================================================

PRINT_MSG MACRO STR
    ;; Print string STR (ending with $) to screen via INT 21h fn 9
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
    ;; Print signed 16-bit integer from REG to screen
    ;; Calls PRINT_INT procedure
    MOV  AX, REG
    CALL PRINT_INT
ENDM

; ----------------------------------------------------------
INPUT_CHECKED MACRO MIN_VAL, MAX_VAL, LBL
    ;; Read and validate integer in [MIN_VAL..MAX_VAL]
    ;; Result in AX. Repeats on error.
    ;; LBL: unique label prefix passed by caller to avoid duplicates
    ;; e.g. INPUT_CHECKED 1, 20, SZ  -> labels: SZ_TRY, SZ_OK, SZ_ERR
LBL&_TRY:
    CALL INPUT_NUM
    JC   LBL&_ERR
    CMP  AX, MIN_VAL
    JL   LBL&_ERR
    CMP  AX, MAX_VAL
    JLE  LBL&_OK
LBL&_ERR:
    PRINT_MSG MSG_ERR
    JMP  LBL&_TRY
LBL&_OK:
ENDM

; ----------------------------------------------------------
SWAP_IF_GREATER MACRO LBL
    ;; Compare ARR[SI] and ARR[SI+2]
    ;; Swap if ARR[SI] > ARR[SI+2] (ascending sort)
    ;; LBL: unique label passed by caller to avoid duplicates
    MOV  AX, ARR[SI]
    MOV  BX, ARR[SI+2]
    CMP  AX, BX
    JLE  LBL
    MOV  ARR[SI],   BX
    MOV  ARR[SI+2], AX
LBL:
ENDM

; ============================================================
STSEG SEGMENT PARA STACK "STACK"
    DB 256 DUP ("STACK")
STSEG ENDS

DSEG SEGMENT PARA PUBLIC "DATA"
    MSG_TITLE  DB 13,10,'=== KP4 Task 1 | Variant 26 ===',13,10
               DB 'This program works with a 1D integer array.',13,10
               DB 'It will:',13,10
               DB '  1) Read array size [1..20]',13,10
               DB '  2) Read elements [-1638..1638]',13,10
               DB '     (range ensures sum fits 16-bit: 20x1638=32760)',13,10
               DB '  3) Compute and display the sum',13,10
               DB '  4) Find and display the maximum element',13,10
               DB '  5) Sort ascending (bubble sort) and display',13,10,'$'
    MSG_SZ     DB 13,10,'Enter array size [1..20]: $'
    MSG_EL     DB 13,10,'Enter element [$'
    MSG_EL2    DB '] [-1638..1638]: $'
    MSG_SUM    DB 13,10,'Sum = $'
    MSG_MAX    DB 13,10,'Max = $'
    MSG_SRT    DB 13,10,'Sorted array: $'
    MSG_ERR    DB 13,10,'ERROR: invalid input!$'
    MSG_CONT   DB 13,10,'Continue? (Y/N): $'
    MSG_SP     DB ' $'
    MSG_NL     DB 13,10,'$'

    INMES      DB 7, 0, 7 DUP (0)
    NEGFLAG    DB 0
    ARR_SZ     DW 0
    IDX        DW 0
    ARR        DW 20 DUP (0)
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
    ; --- введення розміру через макрос ---
    PRINT_MSG MSG_SZ
    INPUT_CHECKED 1, 20, SZ     ; мітки: SZ_TRY, SZ_ERR, SZ_OK
    MOV  ARR_SZ, AX
    MOV  IDX, 0

    ; --- введення елементів ---
INPUT_LOOP:
    MOV  AX, IDX
    CMP  AX, ARR_SZ
    JL   DO_INPUT
    JMP  INPUT_DONE

DO_INPUT:
    PRINT_MSG MSG_EL
    MOV  AX, IDX
    INC  AX
    CALL PRINT_INT
    PRINT_MSG MSG_EL2

    ; ввід елемента через макрос, мітки EL_TRY, EL_ERR, EL_OK
    INPUT_CHECKED -1638, 1638, EL

    ; зберегти ARR[IDX] = AX
    MOV  BX, IDX
    SHL  BX, 1
    MOV  ARR[BX], AX
    INC  IDX
    JMP  INPUT_LOOP

INPUT_DONE:

    ; --- сума ---
    XOR  BX, BX
    MOV  CX, ARR_SZ
    MOV  SI, 0
SUM_LOOP:
    MOV  AX, ARR[SI]
    ADD  BX, AX
    ADD  SI, 2
    LOOP SUM_LOOP

    PRINT_MSG MSG_SUM
    PRINT_NUM BX

    ; --- максимум ---
    MOV  CX, ARR_SZ
    MOV  SI, 0
    MOV  BX, ARR[0]
MAX_LOOP:
    MOV  AX, ARR[SI]
    CMP  AX, BX
    JLE  MAX_NEXT
    MOV  BX, AX
MAX_NEXT:
    ADD  SI, 2
    LOOP MAX_LOOP

    PRINT_MSG MSG_MAX
    PRINT_NUM BX

    ; --- сортування бульбашкою ---
    ; SWAP_IF_GREATER викликається у внутрішньому циклі.
    ; Мітка передається як параметр: NS1 для кожного виклику.
    ; Але макрос викликається в циклі -> одна й та сама мітка NS1
    ; з'являється лише ОДИН РАЗ в коді (макрос розгортається один раз),
    ; тому дублювання немає.
    MOV  AX, ARR_SZ
    CMP  AX, 1
    JLE  SKIP_SORT

    MOV  CX, ARR_SZ
    DEC  CX

OUTER:
    PUSH CX
    MOV  SI, 0
    MOV  CX, ARR_SZ
    DEC  CX
INNER:
    SWAP_IF_GREATER NS1     ; макрос з міткою NS1 в тілі
    ADD  SI, 2
    LOOP INNER
    POP  CX
    LOOP OUTER

SKIP_SORT:

    ; --- вивід відсортованого ---
    PRINT_MSG MSG_SRT
    MOV  CX, ARR_SZ
    MOV  SI, 0
PRINT_LOOP:
    PRINT_NUM ARR[SI]
    PRINT_MSG MSG_SP
    ADD  SI, 2
    LOOP PRINT_LOOP

    PRINT_MSG MSG_NL

    ; --- продовжити? ---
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
    TEST AX, AX'1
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