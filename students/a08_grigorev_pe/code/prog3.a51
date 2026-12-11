; Григорьев Петр Евгеньевич, А-08-23, 4, 1

$MOD51

CS_EN     BIT 0B4h   ; 
Y1_STB    BIT 094h   ; 
T1_COUNT  EQU 4      ; 
T1_LOAD   EQU 0AC70h ;

CSEG AT 0h
        SJMP START
ORG 03h
        NOP
        RETI
ORG 0Bh
        LJMP TIMER0_ISR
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
        MOV IE,#82h
        MOV SP,#07h
        MOV PSW,#00h
        MOV TCON,#00h
        MOV TMOD,#11h
        SETB CS_EN
        SETB P3.2
        SETB P3.3
        MOV IP,#00h
        SETB Y1_STB
        MOV R0,#T1_COUNT
        CALL MAKE_Y1 ; %proc%
        JMP $ ; %stop%

MAKE_Y1:
        MOV R0,#T1_COUNT
        CLR TR0
        CLR TF0
        MOV TH0,#HIGH T1_LOAD
        MOV TL0,#LOW T1_LOAD
        SETB ET0
        SETB EA
        CLR Y1_STB
        SETB TR0
        RET

TIMER0_ISR:
        DJNZ R0,T0_RETURN
        CLR TR0
        SETB Y1_STB
T0_RETURN:
        RETI
END
