; Комп'ютерний практикум №4 - Завдання 2
; Двовимірний масив (до 5x5)
;   - введення розміру рядків [1..5] і стовпців [1..5]
;   - введення елементів [-1638..1638]
;   - пошук та вивід координат всіх входжень заданого елемента

STSEG SEGMENT PARA STACK "STACK"
          DB 256 DUP ("STACK")
STSEG ENDS

DSEG SEGMENT PARA PUBLIC "DATA"
    MSG_ROWS   DB 13,10,'Enter rows [1..5]: $'
    MSG_COLS   DB 13,10,'Enter cols [1..5]: $'
    MSG_EL     DB 13,10,'Enter element [$'
    MSG_EL_CM  DB ',$'
    MSG_EL2    DB '] [-32768..32767]: $'
    MSG_SEARCH DB 13,10,'Enter search value [-32768..32767]: $'
    MSG_FOUND  DB 13,10,'Found at:$'
    MSG_AT1    DB ' [$'
    MSG_AT2    DB ',$'
    MSG_AT3    DB ']$'
    MSG_NFOUND DB 13,10,'Not found.$'
    MSG_ERR    DB 13,10,'ERROR: invalid input!$'
    MSG_CONT   DB 13,10,'Continue? (Y/N): $'
    MSG_NL     DB 13,10,'$'

    INMES      DB 7, 0, 7 DUP (0)
    NEGFLAG    DB 0
    FOUND      DB 0                                                ; прапор "знайдено хоч раз"
    ROWS       DW 0
    COLS       DW 0
    SRCHVAL    DW 0
    MAT        DW 25 DUP (0)                                       ; 5x5 max, рядками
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

                   ; введення рядків
                   LEA    DX, MSG_ROWS
                   MOV    AH, 9
                   INT    21h

    ROWS_AGAIN:
                   CALL   INPUT_NUM
                   JC     ROWS_ERR
                   CMP    AX, 1
                   JL     ROWS_ERR
                   CMP    AX, 5
                   JLE    ROWS_OK
    ROWS_ERR:
                   LEA    DX, MSG_ERR
                   MOV    AH, 9
                   INT    21h
                   LEA    DX, MSG_ROWS
                   MOV    AH, 9
                   INT    21h
                   JMP    ROWS_AGAIN
    ROWS_OK:
                   MOV    ROWS, AX

                   ; введення стовпців
                   LEA    DX, MSG_COLS
                   MOV    AH, 9
                   INT    21h

    COLS_AGAIN:
                   CALL   INPUT_NUM
                   JC     COLS_ERR
                   CMP    AX, 1
                   JL     COLS_ERR
                   CMP    AX, 5
                   JLE    COLS_OK
    COLS_ERR:
                   LEA    DX, MSG_ERR
                   MOV    AH, 9
                   INT    21h
                   LEA    DX, MSG_COLS
                   MOV    AH, 9
                   INT    21h
                   JMP    COLS_AGAIN
    COLS_OK:
                   MOV    COLS, AX

                   ; введення елементів
                   XOR    BX, BX                        ; BX = рядок i (0-based)

    ROW_LOOP:
                   CMP    BX, ROWS
                   JL     ROW_CONT
                   JMP    INPUT_DONE
    ROW_CONT:
                   XOR    SI, SI                        ; SI = стовпець j (0-based)

    COL_LOOP:
                   CMP    SI, COLS
                   JL     COL_CONT
                   JMP    NEXT_ROW
    COL_CONT:
                   PUSH   BX
                   PUSH   SI

                   ; "Enter element [i+1,j+1]:"
                   LEA    DX, MSG_EL
                   MOV    AH, 9
                   INT    21h
                   MOV    AX, BX
                   INC    AX
                   CALL   PRINT_INT
                   LEA    DX, MSG_EL_CM
                   MOV    AH, 9
                   INT    21h
                   MOV    AX, SI
                   INC    AX
                   CALL   PRINT_INT
                   LEA    DX, MSG_EL2
                   MOV    AH, 9
                   INT    21h

    EL_AGAIN:
                   CALL   INPUT_NUM
                   JC     EL_ERR
                   CMP    AX, -32768
                   JL     EL_ERR
                   CMP    AX, 32767
                   JLE    EL_OK
    EL_ERR:
                   LEA    DX, MSG_ERR
                   MOV    AH, 9
                   INT    21h
                   LEA    DX, MSG_EL
                   MOV    AH, 9
                   INT    21h
                   POP    SI
                   POP    BX
                   PUSH   BX
                   PUSH   SI
                   MOV    AX, BX
                   INC    AX
                   CALL   PRINT_INT
                   LEA    DX, MSG_EL_CM
                   MOV    AH, 9
                   INT    21h
                   MOV    AX, SI
                   INC    AX
                   CALL   PRINT_INT
                   LEA    DX, MSG_EL2
                   MOV    AH, 9
                   INT    21h
                   JMP    EL_AGAIN

    EL_OK:
                   POP    SI
                   POP    BX
                   ; індекс у MAT = (BX * COLS + SI) * 2
                   PUSH   AX
                   MOV    AX, BX
                   MUL    COLS                          ; AX = i * COLS
                   ADD    AX, SI                        ; AX = i*COLS + j
                   SHL    AX, 1                         ; AX = байтовий індекс
                   MOV    DI, AX
                   POP    AX
                   MOV    MAT[DI], AX

                   INC    SI
                   JMP    COL_LOOP

    NEXT_ROW:
                   INC    BX
                   JMP    ROW_LOOP

    INPUT_DONE:

                   ; введення елемента для пошуку
                   LEA    DX, MSG_SEARCH
                   MOV    AH, 9
                   INT    21h

    SRCH_AGAIN:
                   CALL   INPUT_NUM
                   JC     SRCH_ERR
                   CMP    AX, -32768
                   JL     SRCH_ERR
                   CMP    AX, 32767
                   JLE    SRCH_OK
    SRCH_ERR:
                   LEA    DX, MSG_ERR
                   MOV    AH, 9
                   INT    21h
                   LEA    DX, MSG_SEARCH
                   MOV    AH, 9
                   INT    21h
                   JMP    SRCH_AGAIN
    SRCH_OK:
                   MOV    SRCHVAL, AX
                   MOV    FOUND, 0

                   ; пошук
                   XOR    BX, BX                        ; рядок i

    SRCH_ROW:
                   CMP    BX, ROWS
                   JL     SRCH_ROW_GO
                   JMP    SRCH_DONE
    SRCH_ROW_GO:
                   XOR    SI, SI                        ; стовпець j

    SRCH_COL:
                   CMP    SI, COLS
                   JL     SRCH_COL_GO
                   JMP    SRCH_NEXT_ROW
    SRCH_COL_GO:

                   ; обчислити індекс
                   PUSH   BX
                   PUSH   SI
                   MOV    AX, BX
                   MUL    COLS
                   ADD    AX, SI
                   SHL    AX, 1
                   MOV    DI, AX
                   POP    SI
                   POP    BX

                   MOV    AX, MAT[DI]
                   CMP    AX, SRCHVAL
                   JNE    SRCH_SKIP

                   ; знайдено
                   CMP    FOUND, 0
                   JNE    SRCH_PRINT                    ; заголовок вже виведено
                   ; перший раз — вивести заголовок
                   LEA    DX, MSG_FOUND
                   MOV    AH, 9
                   INT    21h
                   MOV    FOUND, 1

    SRCH_PRINT:
                   LEA    DX, MSG_AT1
                   MOV    AH, 9
                   INT    21h
                   MOV    AX, BX
                   INC    AX
                   CALL   PRINT_INT
                   LEA    DX, MSG_AT2
                   MOV    AH, 9
                   INT    21h
                   MOV    AX, SI
                   INC    AX
                   CALL   PRINT_INT
                   LEA    DX, MSG_AT3
                   MOV    AH, 9
                   INT    21h

    SRCH_SKIP:
                   INC    SI
                   JMP    SRCH_COL

    SRCH_NEXT_ROW:
                   INC    BX
                   JMP    SRCH_ROW

    SRCH_DONE:
                   CMP    FOUND, 1
                   JE     SRCH_NL
                   LEA    DX, MSG_NFOUND
                   MOV    AH, 9
                   INT    21h
                   JMP    ASK_CONT
    SRCH_NL:
                   LEA    DX, MSG_NL
                   MOV    AH, 9
                   INT    21h

    ; продовжити?
    ASK_CONT:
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
                   ; від'ємне: беззнакове значення <= 32768
                   CMP    BX, 32767
                   JBE    IN_NEG_OK                     ; <= 32767 -> точно OK
                   CMP    BX, 32768                     ; беззнакове порівняння
                   JA     IN_ERR                        ; > 32768 -> помилка
    IN_NEG_OK:
                   NEG    AX
                   CLC
                   JMP    IN_END
    IN_POS:
                   CMP    AX, 32767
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
