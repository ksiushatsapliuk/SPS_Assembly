; Комп'ютерний практикум №4 - Завдання 1
; Одновимірний масив цілих чисел [-1638..1638]
;   - введення розміру [1..20]
;   - введення елементів
;   - сума елементів (макс 20*(+-)1638=(+-)32760, вміщується в 16-біт)
;   - пошук максимального елемента
;   - сортування за зростанням (бульбашка)

STSEG SEGMENT PARA STACK "STACK"
          DB 256 DUP ("STACK")
STSEG ENDS

DSEG SEGMENT PARA PUBLIC "DATA"
    MSG_SZ   DB 13,10,'Enter array size [1..20]: $'
    MSG_EL   DB 13,10,'Enter element [$'
    MSG_EL2  DB '] [-1638..1638]: $'
    MSG_SUM  DB 13,10,'Sum = $'
    MSG_MAX  DB 13,10,'Max = $'
    MSG_SRT  DB 13,10,'Sorted: $'
    MSG_ERR  DB 13,10,'ERROR: invalid input!$'
    MSG_CONT DB 13,10,'Continue? (Y/N): $'
    MSG_SP   DB ' $'
    MSG_NL   DB 13,10,'$'

    INMES    DB 7, 0, 7 DUP (0)
    NEGFLAG  DB 0
    ARR_SZ   DW 0
    IDX      DW 0                                      ; поточний індекс введення (в елементах, 0-based)
    ARR      DW 20 DUP (0)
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

               ; введення розміру
               LEA    DX, MSG_SZ
               MOV    AH, 9
               INT    21h

    SZ_AGAIN:
               CALL   INPUT_NUM
               JC     SZ_ERR
               CMP    AX, 1
               JL     SZ_ERR
               CMP    AX, 20
               JLE    SZ_OK
    SZ_ERR:
               LEA    DX, MSG_ERR
               MOV    AH, 9
               INT    21h
               LEA    DX, MSG_SZ
               MOV    AH, 9
               INT    21h
               JMP    SZ_AGAIN
    SZ_OK:
               MOV    ARR_SZ, AX
               MOV    IDX, 0                        ; починаємо з елемента 0

    ; введення елементів (без стеку для SI/CX)
    INPUT_LOOP:
               ; перевірка чи всі введені
               MOV    AX, IDX
               CMP    AX, ARR_SZ
               JL     DO_INPUT
               JMP    INPUT_DONE

    DO_INPUT:
               ; вивід "Enter element [N]:"
               LEA    DX, MSG_EL
               MOV    AH, 9
               INT    21h
               MOV    AX, IDX
               INC    AX                        
               CALL   PRINT_INT
               LEA    DX, MSG_EL2
               MOV    AH, 9
               INT    21h

    EL_AGAIN:
               CALL   INPUT_NUM
               JC     EL_ERR
               CMP    AX, -1638
               JL     EL_ERR
               CMP    AX, 1638
               JLE    EL_OK
    EL_ERR:
               LEA    DX, MSG_ERR
               MOV    AH, 9
               INT    21h
               LEA    DX, MSG_EL
               MOV    AH, 9
               INT    21h
               MOV    AX, IDX
               INC    AX
               CALL   PRINT_INT
               LEA    DX, MSG_EL2
               MOV    AH, 9
               INT    21h
               JMP    EL_AGAIN

    EL_OK:
               ; зберегти ARR[IDX] = AX
               MOV    BX, IDX
               SHL    BX, 1                         ; байтовий індекс = IDX * 2
               MOV    ARR[BX], AX
               INC    IDX
               JMP    INPUT_LOOP

    INPUT_DONE:

               ; сума
               XOR    BX, BX                        ; BX = сума
               MOV    CX, ARR_SZ
               MOV    SI, 0
    SUM_LOOP:
               MOV    AX, ARR[SI]
               ADD    BX, AX
               ADD    SI, 2
               LOOP   SUM_LOOP

               LEA    DX, MSG_SUM
               MOV    AH, 9
               INT    21h
               MOV    AX, BX
               CALL   PRINT_INT

               ; максимум
               MOV    CX, ARR_SZ
               MOV    SI, 0
               MOV    BX, ARR[0]                    ; BX = поточний макс
    MAX_LOOP:
               MOV    AX, ARR[SI]
               CMP    AX, BX
               JLE    MAX_NEXT
               MOV    BX, AX
    MAX_NEXT:
               ADD    SI, 2
               LOOP   MAX_LOOP

               LEA    DX, MSG_MAX
               MOV    AH, 9
               INT    21h
               MOV    AX, BX
               CALL   PRINT_INT

               ; сортування бульбашкою
               ; якщо розмір <= 1 — пропускаємо
               MOV    AX, ARR_SZ
               CMP    AX, 1
               JLE    SKIP_SORT

               ; зовнішній цикл: N-1 проходів
               MOV    CX, ARR_SZ
               DEC    CX                            ; CX = N-1

    OUTER:
               PUSH   CX                            ; зберігаємо лічильник зовнішнього циклу
               MOV    SI, 0
               MOV    CX, ARR_SZ
               DEC    CX                            ; внутрішній: N-1 порівнянь

    INNER:
               MOV    AX, ARR[SI]
               MOV    BX, ARR[SI+2]
               CMP    AX, BX
               JLE    NO_SWAP
               MOV    ARR[SI],   BX
               MOV    ARR[SI+2], AX
    NO_SWAP:
               ADD    SI, 2
               LOOP   INNER

               POP    CX
               LOOP   OUTER

    SKIP_SORT:

               ; вивід відсортованого
               LEA    DX, MSG_SRT
               MOV    AH, 9
               INT    21h

               MOV    CX, ARR_SZ
               MOV    SI, 0
    PRINT_LOOP:
               MOV    AX, ARR[SI]
               CALL   PRINT_INT
               LEA    DX, MSG_SP
               MOV    AH, 9
               INT    21h
               ADD    SI, 2
               LOOP   PRINT_LOOP

               LEA    DX, MSG_NL
               MOV    AH, 9
               INT    21h

               ; продовжити?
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


; INPUT_NUM -> AX, CF=0 успіх / CF=1 помилка
INPUT_NUM PROC NEAR
               PUSH   BX
               PUSH   CX
               PUSH   DX
               PUSH   SI

               MOV    INMES,   7
               MOV    INMES+1, 0
               LEA    DX, INMES
               MOV    AH, 10
               INT    21h

               XOR    CX, CX
               MOV    CL, INMES+1
               CMP    CL, 0
               JNE    IN_START
               STC
               JMP    IN_END

    IN_START:
               LEA    SI, INMES+2
               XOR    BX, BX
               MOV    NEGFLAG, 0

               MOV    AL, [SI]
               CMP    AL, '-'
               JNE    IN_CHKPLUS
               MOV    NEGFLAG, 1
               INC    SI
               DEC    CL
               JMP    IN_DIGITS
    IN_CHKPLUS:
               CMP    AL, '+'
               JNE    IN_DIGITS
               INC    SI
               DEC    CL
    IN_DIGITS:
               CMP    CL, 0
               JNE    IN_LOOP
               STC
               JMP    IN_END

    IN_LOOP:
               MOV    AL, [SI]
               CMP    AL, ' '
               JE     IN_ERR
               CMP    AL, '0'
               JB     IN_ERR
               CMP    AL, '9'
               JA     IN_ERR
               SUB    AL, '0'
               CMP    BX, 3276
               JA     IN_ERR
               PUSH   AX
               MOV    AX, BX
               MOV    DX, 10
               MUL    DX
               MOV    BX, AX
               POP    AX
               XOR    AH, AH
               ADD    BX, AX
               JC     IN_ERR
               INC    SI
               DEC    CL
               JNZ    IN_LOOP

               MOV    AX, BX
               CMP    NEGFLAG, 1
               JNE    IN_POS
               CMP    AX, 1638
               JA     IN_ERR
               NEG    AX
               CLC
               JMP    IN_END
    IN_POS:
               CMP    AX, 1638
               JA     IN_ERR
               CLC
               JMP    IN_END
    IN_ERR:
               STC
    IN_END:
               POP    SI
               POP    DX
               POP    CX
               POP    BX
               RET
INPUT_NUM ENDP


; PRINT_INT — вивести AX як знакове десяткове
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