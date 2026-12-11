; Григорьев Петр Евгеньевич, А-08-23, 4, 1

$MOD51

CS_EN     BIT 0B4h   ; 
BUF_BASE  EQU 6000h  ; 
BUF_END   EQU 65A8h  ; 
HEAD_L    DATA 40h   ; 
HEAD_H    DATA 41h   ; 
TAIL_L    DATA 42h   ; 
TAIL_H    DATA 43h   ;
BUF_EMPTY BIT 04h    ; 
BUF_FULL  BIT 0Ch    ; 

CSEG AT 0h
        SJMP START
ORG 03h
        NOP
        RETI
ORG 0Bh
        NOP
        RETI
ORG 13h
        NOP
        RETI
ORG 1Bh
        NOP
        RETI
ORG 23h
        NOP
        RETI
ORG 2Bh
        NOP
        RETI
ORG 30h
START:
        MOV IE,#00h
        MOV SP,#07h
        MOV PSW,#00h
        MOV TCON,#00h
        MOV TMOD,#11h
        SETB CS_EN
        SETB P3.2
        SETB P3.3
        MOV IP,#00h
        MOV HEAD_L,#LOW BUF_BASE
        MOV HEAD_H,#HIGH BUF_BASE
        MOV TAIL_L,#LOW BUF_BASE
        MOV TAIL_H,#HIGH BUF_BASE
        SETB BUF_EMPTY
        CLR BUF_FULL
        CALL BUF_READ ; %proc%
        JMP $ ; %stop%

BUF_READ:
        MOV DPL,TAIL_L
        MOV DPH,TAIL_H
        SETB CS_EN
        MOVX A,@DPTR
        INC DPTR
        CALL WRAP_DPTR
        MOV TAIL_L,DPL
        MOV TAIL_H,DPH
        CLR BUF_FULL
        PUSH ACC
        MOV A,DPL
        CJNE A,HEAD_L,READ_NONEMPTY
        MOV A,DPH
        CJNE A,HEAD_H,READ_NONEMPTY
        SETB BUF_EMPTY
        SJMP READ_RESTORE
READ_NONEMPTY:
        CLR BUF_EMPTY
READ_RESTORE:
        POP ACC
        RET

WRAP_DPTR:
        PUSH ACC
        PUSH PSW
        MOV A,DPH
        CJNE A,#HIGH BUF_END,WRAP_EXIT
        MOV A,DPL
        CJNE A,#LOW BUF_END,WRAP_EXIT
        MOV DPTR,#BUF_BASE
WRAP_EXIT:
        POP PSW
        POP ACC
        RET
END
