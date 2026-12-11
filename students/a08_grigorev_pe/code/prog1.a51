; Григорьев Петр Евгеньевич, А-08-23, 4, 1

$MOD51

CS_EN     BIT 0B4h   ; 
KBD_ADDR  EQU 0C000h ; 
COL_COUNT EQU 4      ; 
ROW_COUNT EQU 3      ; 
ROW_MASK  EQU 07h    ; 

CSEG AT 0h
        SJMP START
ORG 03h
        CALL SCAN_KBD ; %proc%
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
        MOV TCON,#05h
        SETB IT1
        MOV TMOD,#11h
        SETB CS_EN
        SETB P3.2
        SETB P3.3
        MOV IP,#00h
        MOV DPTR,#KBD_ADDR
        CLR A
        SETB CS_EN
        MOVX @DPTR,A
        SETB IT0
        CLR IE0
        SETB EX0
        SETB EA
        JMP $ ; %stop%

SCAN_KBD:
        PUSH PSW
        PUSH DPL
        PUSH DPH
        PUSH 00h
        PUSH 01h
        PUSH 02h
        PUSH 03h
        PUSH 04h
        PUSH 05h
        PUSH 06h
        PUSH 07h
        MOV R0,#00h
        MOV R1,#00h
        MOV R2,#0FFh
        MOV R3,#0FEh
        MOV R4,#COL_COUNT
        MOV DPTR,#KBD_ADDR
KBD_COL:
        MOV A,R3
        SETB CS_EN
        MOVX @DPTR,A
        CALL DEBOUNCE
        SETB CS_EN
        MOVX A,@DPTR
        ANL A,#ROW_MASK
        MOV R5,#ROW_COUNT
KBD_ROW:
        RRC A
        JC KBD_NEXT_ROW
        INC R0
        MOV 02h,01h
KBD_NEXT_ROW:
        INC R1
        DJNZ R5,KBD_ROW
        MOV A,R3
        RL A
        MOV R3,A
        DJNZ R4,KBD_COL
        CLR A
        SETB CS_EN
        MOVX @DPTR,A
        CLR IE0
        MOV A,R0
        CJNE A,#01h,KBD_BAD
        MOV A,R2
        MOV DPTR,#KEY_TABLE
        MOVC A,@A+DPTR
        SJMP KBD_RESTORE
KBD_BAD:
        MOV A,#0FFh
KBD_RESTORE:
        POP 07h
        POP 06h
        POP 05h
        POP 04h
        POP 03h
        POP 02h
        POP 01h
        POP 00h
        POP DPH
        POP DPL
        POP PSW
        RET

DEBOUNCE:
        MOV R6,#13
DELAY_OUTER:
        MOV R7,#252
DELAY_INNER:
        DJNZ R7,DELAY_INNER
        DJNZ R6,DELAY_OUTER
        RET

KEY_TABLE:
        DB 1,4,7,2,5,8,3,6,9,10,11,0
END
