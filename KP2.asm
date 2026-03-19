; Комп'ютерний практикум №2, варіант 26
; Завдання: -78
; Діапазон: від -32690 до 32767

STSEG SEGMENT PARA STACK "STACK"
          DB 256 DUP ("STACK")
STSEG ENDS

DSEG SEGMENT PARA PUBLIC "DATA"
    ; повідомлення
    MSG1    DB 13, 10, 'Enter number [-32690..32767] -> $'
    MSG2    DB 13, 10, 'Result: $'
    MSG3    DB 13, 10, 'ERROR: Invalid input or out of range [-32690..32767]!$'
    MSG5    DB 13, 10, 'Continue? (Y/N): $'

    ; буфер для введення
    INMES   DB 7, ?, 7 DUP (" $")

    ; змінні
    DIGIT   DW 0
    NEGFLAG DB 0
DSEG ENDS

CSEG SEGMENT PARA PUBLIC "CODE"
MAIN PROC FAR
                     ASSUME CS:CSEG, DS:DSEG, SS:STSEG

                     PUSH   DS
                     XOR    AX, AX
                     PUSH   AX

                     MOV    AX, DSEG
                     MOV    DS, AX

    ; ГОЛОВНИЙ ЦИКЛ
    MAIN_LOOP:
                     ; виведення запрошення
                     LEA    DX, MSG1
                     MOV    AH, 9
                     INT    21h

    INPUT_AGAIN:
                     ; введення рядка
                     LEA    DX, INMES
                     MOV    AH, 10
                     INT    21h

                     ; виклик процедури перетворення (з перевіркою меж)
                     CALL   STRING_TO_NUM

                     ; перевірка на помилку (CF=1)
                     ; помилка може бути: некоректні символи АБО вихід за межі
                     JC     ERROR_INPUT

                     ; виконання операції -78
                     SUB    AX, 78
                     MOV    DIGIT, AX

                     ; виведення результату
                     LEA    DX, MSG2
                     MOV    AH, 9
                     INT    21h

                     CALL   NUM_TO_STRING

                     JMP    ASK_CONTINUE

    ERROR_INPUT:
                     ; виведення повідомлення про помилку
                     LEA    DX, MSG3
                     MOV    AH, 9
                     INT    21h

                     ; виведення запрошення знову
                     LEA    DX, MSG1
                     MOV    AH, 9
                     INT    21h

                     JMP    INPUT_AGAIN

    ASK_CONTINUE:
                     ; запит про продовження
                     LEA    DX, MSG5
                     MOV    AH, 9
                     INT    21h

                     ; читання символу
                     MOV    AH, 1
                     INT    21h

                     ; перевірка Y або y
                     CMP    AL, 'Y'
                     JE     MAIN_LOOP
                     CMP    AL, 'y'
                     JE     MAIN_LOOP

                     RET
MAIN ENDP

; Процедура перетворення рядка в число
STRING_TO_NUM PROC
                     PUSH   BX
                     PUSH   CX
                     PUSH   DX
                     PUSH   SI

                     ; ініціалізація
                     XOR    CX, CX
                     MOV    CL, INMES+1                   ; кількість символів
                     CMP    CL, 0
                     JE     ERROR_CONV                    ; порожній ввід

                     LEA    SI, INMES+2                   ; адреса першого символу
                     XOR    BX, BX                        ; BX = 0 (накопичувач)
                     MOV    NEGFLAG, 0

                     ; перевірка першого символу на знак
                     MOV    AL, [SI]
                     CMP    AL, '-'
                     JNE    CHECK_PLUS
                     MOV    NEGFLAG, 1
                     INC    SI
                     DEC    CL
                     JMP    START_CONV

    CHECK_PLUS:
                     CMP    AL, '+'
                     JNE    START_CONV
                     INC    SI
                     DEC    CL

    START_CONV:
                     CMP    CL, 0
                     JE     ERROR_CONV

    ; цикл перетворення символів
    CONV_LOOP:
                     MOV    AL, [SI]

                     ; перевірка на пробіл
                     CMP    AL, ' '
                     JE     ERROR_CONV

                     ; перевірка чи це цифра
                     CMP    AL, '0'
                     JB     ERROR_CONV
                     CMP    AL, '9'
                     JA     ERROR_CONV

                     ; символ -> число
                     SUB    AL, '0'

                     ; попередня перевірка перед множенням:
                     ; якщо BX > 3276, то BX*10 > 32760 — вийдемо за межі
                     CMP    BX, 3276
                     JA     ERROR_CONV

                     ; DIGIT = DIGIT * 10
                     PUSH   AX
                     MOV    AX, BX
                     MOV    DX, 10
                     MUL    DX                            ; DX:AX, DX=0 гарантовано бо BX<=3276
                     MOV    BX, AX
                     POP    AX

                     ; додавання цифри
                     XOR    AH, AH
                     ADD    BX, AX
                     JC     ERROR_CONV                    ; carry — страховка

                     INC    SI
                     DEC    CL
                     JNZ    CONV_LOOP

                     ; застосування знаку та фінальна перевірка
                     MOV    AX, BX
                     CMP    NEGFLAG, 1
                     JNE    CHECK_RANGE_POS

                     ; від'ємне: беззнакове значення в BX <= 32690
                     CMP    AX, 32690
                     JA     ERROR_CONV
                     NEG    AX
                     JMP    SUCCESS_CONV

    CHECK_RANGE_POS:
                     ; додатне: <= 32767
                     CMP    AX, 32767
                     JA     ERROR_CONV

    SUCCESS_CONV:
                     CLC                                  ; CF = 0 (ок)
                     JMP    END_CONV

    ERROR_CONV:
                     STC                                  ; CF = 1 (помилка)

    END_CONV:
                     POP    SI
                     POP    DX
                     POP    CX
                     POP    BX
                     RET
STRING_TO_NUM ENDP

; Процедура перетворення числа в рядок
; Вхід: DIGIT = число
NUM_TO_STRING PROC
                     PUSH   AX
                     PUSH   BX
                     PUSH   CX
                     PUSH   DX

                     MOV    AX, DIGIT
                     XOR    CX, CX                        ; лічильник цифр

                     ; перевірка знаку
                     OR     AX, AX
                     JNS    POSITIVE

                     ; виведення мінусу для від'ємного числа
                     PUSH   AX
                     MOV    AL, '-'
                     INT    29h
                     POP    AX
                     NEG    AX                            ; перетворюємо в додатне для ділення

    POSITIVE:
                     MOV    BX, 10

    ; ділення числа на 10
    DIVIDE_LOOP:
                     XOR    DX, DX
                     DIV    BX                            ; AX = AX / 10, DX = остача

                     ; число -> Символ
                     ADD    DL, '0'

                     ; запис символу в стек
                     PUSH   DX
                     INC    CX

                     ; число = 0?
                     TEST   AX, AX
                     JNZ    DIVIDE_LOOP

    ; виведення символів зі стеку
    PRINT_LOOP:
                     POP    AX
                     INT    29h
                     LOOP   PRINT_LOOP

                     POP    DX
                     POP    CX
                     POP    BX
                     POP    AX
                     RET
NUM_TO_STRING ENDP

CSEG ENDS
END MAIN