;
;
;                       Micro- ADE
;
;                         for the
;
;                           6502
;
;
;                       ASSEMBLER
;
;                       DISASSEMBLER
;
;                       EDITOR
;
;
;
;                           By Peter R.Jennings
;
;
;
;          (C) Copyright, 1977. All Rights reserved.
;
;  Micro-ware Ltd
;
; Original version for KIM-1
;
; Original (C) by Peter Jennings 77.06.28
;
; MICRO-ADE 8K version for the Elektor JUNIOR
; "THE JUNIOR PROMOTING CY (W&J)"
;
; Source reconstructed from the binary Micro_Ade_Junior_extended_2000_.BIN,
; based on the verified source of the original 4K KIM-1 version (MICADE.ASM)
; and the reconstructed KIM-1 8K version (MICADE8K.ASM).
; $2000-$2FFF is the 4K version with patches, NOP filled where code
; was moved to the extensions at $3000-$3FA9.
; Unchanged lines keep the original comments; new code is disassembled,
; labels and comments are added.
;
; Junior adaptation:
;  - KIM-1 page $17 RAM and 6530 ports replaced by Junior page $1A and 6532
;  - KIM-1 ROM tape helpers replaced by routines at $3F38-$3FA9,
;    tape bit and character input via the TOS routines RDBIT, RDCH
;  - input via KEYIN to CINPUT $12AE, output to COUTPT $1334 (Junior GETCH, OUTCH)
;  - break via the TOS terminal break vector BRKT (to warm start)
;  - Junior addresses use the names of the TOS monitor listing (IOlist),
;    the unused KIM-1 equates of the 4K source are removed
;
; Memory map (see SOURCM .. XREFF):
;   symbol table $4000-$43FF, source $4400-$5BFF, XREF table $5C00-$5DFF,
;   object $5E00
;
; Assembled with TASM 32 bit or ptasm
; tasm -65 -b -fFF MADEJR8K.ASM MADEJR8K.BIN
; ptasm -65 MADEJR8K.ASM MADEJR8K.HEX
;
; Hans Otten, 2026
;
;
; *************************
; * MICRO ADE Text Editor *
; *************************
;
        .ORG    $2000        ;  77.06.28
;
; Constants (added for readability)
CR      .EQU    $0D          ; Carriage return
LF      .EQU    $0A          ; Linefeed
EOF     .EQU    $40          ; end of file symbol
PROMPT  .EQU    $2D          ; prompt -
ESC     .EQU    $1B          ; escape character
DEL     .EQU    $7F          ; delete (replace with something more applicable like 08)
BSL     .EQU    $5C          ; backslash (5C)
CTRLE   .EQU    $05          ; Control-E
BSP     .EQU    $5F          ; backspace (replace with 08)
;
;   PAGE ZERO SYMBOLS
;
BLO     .EQU    $10          ; WS pointer
BHI     .EQU    $11
OBLO    .EQU    $12          ; WS pointer temp
OBHI    .EQU    $13
LTH     .EQU    $14          ; Length of input buffer
NLO     .EQU    $15          ; Current Line number
NHI     .EQU    $16          ;
CTR     .EQU    $17          ; Number of input parameters
LO      .EQU    $18          ; Input temp
HI      .EQU    $19
LOPAR   .EQU    $1A          ; Command input parameters
HIPAR   .EQU    $1D
LABEL   .EQU    $20          ; Symbol temp label input
OPIN    .EQU    $26          ; Instruction input
INDX    .EQU    $27          ;
SAVID   .EQU    $27          ; ID temporary
SPCNT   .EQU    $28          ; Space count for disassembler
XCLO    .EQU    $29          ; Symbol table pointer for disassembler
XCHI    .EQU    $2A          ;
AD      .EQU    $29          ; Address mode input
ARGIN   .EQU    $2B          ; Argument input
AX      .EQU    $2B          ; temporary data
YCOM    .EQU    $31          ; Comment pointer
PLAB    .EQU    $32          ; packed label
POP     .EQU    $36          ; packed instruction
TMP3C   .EQU    $3C          ; Temporary data
PCLO    .EQU    $3D          ; Assembly address
PCHI    .EQU    $3E
SLO     .EQU    $3F          ; Symbol table pointer
SHI     .EQU    $40
ELO     .EQU    $41          ; End of symbol table
EHI     .EQU    $42
SXL     .EQU    $43          ; Temp symbol table pointer
SXH     .EQU    $44
ADM     .EQU    $45          ; Adderss mode
LENGTH  .EQU    $46          ; Instruction length
OP      .EQU    $47          ; Opcode (object byte 1)
PCALO   .EQU    $4A          ; object output pointer
PCAHI   .EQU    $4B
PASS    .EQU    $4C          ; pass flag
PRFLAG  .EQU    $4D          ; Print flag
SAVE    .EQU    $51          ; Save flag
PAGE    .EQU    $55          ; Page number
PGN     .EQU    $56          ; Line in pagemode
TITLE   .EQU    $57          ; Title
XLO     .EQU    $55          ; Table temp
XHI     .EQU    $56          ;
SAVIDB  .EQU    $5D          ; save ID in assembler
CNT     .EQU    $54          ; symbol table counter
SALX    .EQU    $60          ; START ADDRESS FOR CWRITE
SAHX    .EQU    $61
ID      .EQU    $62          ; ID FOR CWRITE
PMODE   .EQU    $63          ; Page mode flag
COUNTL  .EQU    $64          ; Line count

GANG    .EQU    $F0          ; CWRITE pulser
TIC     .EQU    $F1          ; CWRITE Timer
COUNT   .EQU    $F2          ; CWRITE counter
TMP     .EQU    $F3          ; Temporary storage
YTMP    .EQU    $F4
XTMP    .EQU    $F5
TRIB    .EQU    $FE          ; Cycle counter

BUFFER  .EQU    $0100        ; I/O BUFFER
;
; 8K version additions
;
BS      .EQU    $08          ; backspace
FORMF   .EQU    $0C          ; form feed
CTRLC   .EQU    $03          ; Control-C
CTRLU   .EQU    $15          ; Control-U
;
VDELIM  .EQU    $66          ; V command delimiter
VOLEN   .EQU    $67          ; V length old string
VNLEN   .EQU    $68          ; V length new string
VDIFF   .EQU    $69          ; V difference in length
VENDL   .EQU    $6A          ; V end of file
VENDH   .EQU    $6B
VCNT    .EQU    $6C          ; V shift count
XRNUMH  .EQU    $6D          ; XREF symbol number
XRNUML  .EQU    $6E
XP1L    .EQU    $6F          ; XREF pointer 1 (sort, print)
XP1H    .EQU    $70
XRPL    .EQU    $71          ; XREF pointer
XRPH    .EQU    $72
XRENDL  .EQU    $73          ; XREF end
XRENDH  .EQU    $74
DATE    .EQU    $75          ; date, 6 characters
TPAGE   .EQU    $7B          ; table page number (decimal)
TLINES  .EQU    $7C          ; table line counter
XRFLG   .EQU    $7D          ; XREF flag, 0 = XREF on
XRSAV   .EQU    $7E          ; save XRPL..XRENDH, 4 bytes
KFLAG   .EQU    $82          ; line boundaries, 0 = off
KLO1    .EQU    $83          ; lower line boundary
KHI1    .EQU    $84
KLO2    .EQU    $85          ; upper line boundary
KHI2    .EQU    $86
QSTRT   .EQU    $87          ; Q command: table start page
QEND    .EQU    $88          ; table end page
QCURL   .EQU    $89          ; current end
QCURH   .EQU    $8A
QCNT    .EQU    $8B          ; counter, entry length
QBCD    .EQU    $8C          ; free bytes in BCD, 3 bytes
QFREEH  .EQU    $8F          ; free bytes
QFREEL  .EQU    $90
TAPL    .EQU    $91          ; tape load address
TAPH    .EQU    $92
CLRSCR  .EQU    $93          ; clear screen mode, 0 = off
PAGFIL  .EQU    $94          ; page/file mode, 0 = off
SCRLEN  .EQU    $95          ; -lines per screen page
PRTLEN  .EQU    $96          ; -lines per printer page
LEDSEL  .EQU    $97          ; LED display select, 5 bytes
LDSRC   .EQU    $00          ; EPROM loader source pointer
LDDST   .EQU    $02          ; EPROM loader destination pointer
;
VOLD    .EQU    $0200        ; V old string
VNEW    .EQU    $0240        ; V new string
;
PACKB   .EQU    $65          ; packed byte
;
; Elektor JUNIOR, names as in the TOS monitor (IOlist)
;
VEB     .EQU    $1A00        ; Volatile Execution Block
XSAVE   .EQU    $1A04        ; X save in TRDCHT
CHKL    .EQU    $1A6E        ; CHECK SUM (CHK in TOS)
CHKH    .EQU    $1A6F
SA      .EQU    $1A70        ; START ADDRESS
EA      .EQU    $1A72        ; END ADDRESS
BRKT    .EQU    $1A7C        ; TERMINAL BREAK VECTOR
IRQL    .EQU    $1A7E        ; USER IRQ/BRK VECTOR
IRQH    .EQU    $1A7F
PAD     .EQU    $1A80        ; PORT A DATA REGISTER
PADD    .EQU    $1A81        ; PORT A DATA DIRECTION REGISTER
PBD     .EQU    $1A82        ; PORT B DATA REGISTER
PBDD    .EQU    $1A83        ; PORT B DATA DIRECTION REGISTER
TIMER   .EQU    $1AF4        ; 6532 timer
TIMST   .EQU    $1AF7        ; 6532 timer status
SEGTAB  .EQU    $1F0F        ; LED segment table
RDBIT   .EQU    $0BC2        ; READ BIT FROM TAPE
RDCH    .EQU    $0C36        ; READ CHAR FROM TAPE
CINPUT  .EQU    $12AE        ; GETCH, KEYBOARD INPUT ROUTINE
COUTPT  .EQU    $1334        ; OUTCH, TERMINAL OUTPUT ROUTINE
MAWS    .EQU    $2031        ; warm start
;
; Cold start entry for Micro ADE
;
EDITOR  JMP     COLD         ; cold start: init 8K variables
COLDE   NOP                  ; return from COLD
CLRWS   JSR     INITPM       ; C command: CLD, CRLF, pagemode off
        NOP
;
        LDY     #$63         ; print New?
        JSR     YSNO
        BNE     RESTRT       ; If no
        JSR     RESB
        LDA     #CR          ; format
        JSR     STORE        ; workspace
        JSR     STORN        ; to CR 00 00 EOF
        BEQ     INCCLR
        LDY     #$00
CLEAR   LDA     #EOF
        STA     (BLO),Y
INCCLR  JSR     INCBUF
        LDA     BHI
        CMP     SOURCF
        BNE     CLEAR
;
        LDY     #$69         ; Print Clear
        JSR     MESSY
;
; Warm start entry
;
RESTRT  JMP     RSTSTK       ; reset stack, CRLF
RESTRA  LDX     #$FF         ; reset Stack and modes
        TXS
        CLD
        CLI
;
        LDA     #ERROR&$FF   ; setup IRQ to error routine
        STA     IRQL
        LDA     #ERROR/256
        STA     IRQH
        JMP     PIAINI       ; init PIA port B (cassette control)
PIARET  NOP
        NOP
        NOP
        NOP
        NOP
;
        LDA     #PROMPT
        JSR     OUTCH
        JSR     BUFIN
;
; Routine to decode 1 to 3 hexadecimal input parameters
; and save them in LOPAR, HIPAR
;
        JSR     CLRPAR       ; clear parameters, check for V command
        BNE     GTPAR        ; V has text parameters
        JMP     NOTON        ; so skip number input
GTPAR   NOP
        NOP
        NOP
;
GTA     LDA     BUFFER,X
        CMP     #'A'         ; skip over command
        BMI     REGETA
        INX
        BNE     GTA
;
REGETA  DEX
REGET   LDA     #$00
        STA     LO
        STA     HI
        STA     PACKB
        NOP
;
NXT     INX
        LDA     BUFFER,X     ; buffer check
        CMP     #CR          ; for delimiters
        BEQ     COMMA
        CMP     #' '
        BEQ     NXT
        CMP     #','
        BEQ     COMMA
;
        JSR     PACKT        ; pack
        BNE     ERR
        LDA     LO           ; four digits into HI,LO
        LDY     #$04
ROT     ASL     A
        ROL     HI
        DEY
        BNE     ROT
        ORA     PACKB
        NOP
        STA     LO
        STY     PACKB
        NOP
        JMP     NXT
;
ERR     BRK                  ; ****<9E> command syntax
;
COMMA   LDY     CTR
        PHA
        LDA     LO           ; save LOPAR(y)
        STA     LOPAR,Y
        LDA     HI
        STA     HIPAR,Y      ; HIPAR(Y)
;
        PLA
        INC     CTR          ; end of input
        CMP     #CR
        BNE     REGET
;
        DEC     CTR
        BNE     NOTON
        LDA     LOPAR
        STA     LOPAR+1      ; if only 1 input both same duplicate
        LDA     HIPAR
        STA     HIPAR+1
NOTON   JMP     CMD8K        ; J K O Q U Y commands first
NOTON2  CMP     #'A'         ; Add?
        BNE     NOTA
;
; *** [Add] ***
;
        JSR     ADDEND       ; find EOF, renumber if needed
        JSR     DECBUF       ; adjust it
        JSR     DECBUF
        JSR     DECBUF
;
        LDA     #CR          ; change EOF to CR
        LDY     #$00
        STA     (BLO),Y
;
        JSR     CRLF
NEXTAD  JSR     PRNN         ; get input
        JSR     STORN
        JSR     LINE         ; save N and data
        CMP     #EOF
        BEQ     ENDAD
        JSR     NADJ         ; N = N + 10
        BCC     NEXTAD
ENDAD   JSR     STORE
        BEQ     RSTRTB
;
NOTA    CMP     #'L'
        BNE     NOTL
;
; ***[LIST] ***
;
LSFN    JSR     LISTT        ; L or LT command
RSTRTB  JMP     RESTRA
;
NOTL    CMP     #'I'
        BNE     NOTI
;
;  *** [Insert] ***
;
        JSR     FNDLN        ; Find line N
        SED
        LDA     NLO
        SEC
        SBC     #$10         ; N = N -10
        STA     NLO
        LDA     NHI
        SBC     #$00
        STA     NHI
;
AGN     LDA     #$01
        JSR     NADJA        ; N = N + 1
        LDA     NLO
        CMP     LOPAR
        BNE     INSRX
        BRK                  ; ****<1C> Insertion overflow
;
INSRX   JSR     PRNN
        LDA     NLO
        PHA
        LDA     NHI
        PHA
        JSR     SPACE        ; create space for new line
        PLA
        STA     NHI
        PLA
        STA     NLO
;
        JSR     STORN        ; Store new line
        JSR     LINE
        CMP     #EOF
        BNE     AGN
;
INSEND  LDA     #' '
        JSR     STORE
        LDA     #CR
        JSR     STORE

        LDA     NLO
        STA     LOPAR        ; delete last line entered
        STA     LOPAR+1
        LDA     NHI
        STA     HIPAR
        STA     HIPAR+1
        JMP     DELFN
;
NOTI    CMP     #'N'
        BNE     NOTNUM
;
; ***[Number]***
;
        JSR     NUMALL       ; N: number all lines
        JMP     RESTRA
NOTNUM  CMP     #'V'         ; V: change textstring?
        BNE     NOTV
;
; ***[Change textstring]***
;
        JSR     VCMD
        JMP     RESTRA
NOTV    CMP     #'H'         ; H: extend file?
        BNE     NOTH
;
; ***[Extend file]***
;
        JMP     HCMD
NOTH    NOP
        NOP
;
NOTN    CMP     #'D'
        BNE     NOTD
;
;  ***[DELETE]***
;
DELFN   JSR     DELETE
        JMP     RESTRA
;
NOTD    CMP     #'C'
        BNE     NOTC
;
; ***[Clear]***
;
        JMP     CLRWS
;
NOTC    CMP     #'F'
        BNE     NOTF
;
; ***[Fix]***
;
        JSR     LIST
        JSR     DELETE
        JMP     FINS         ; F: fix line, insert new text
;
NOTF    CMP     #'W'
        BNE     NOTW
;
; ***[WHERE]***
;
        JSR     FNDLN        ; Find N
WOUT    LDA     BHI
        LDX     BLO
        JSR     HEXSP        ; print address
        JMP     LSFN         ; list N

NOTW    CMP     #'S'
        BNE     NOTS
;
        JSR     SAVEX
        JMP     RESTRA
SAVEX   JMP     SCMD         ; S, SK, SA command
        NOP
        NOP
        NOP

SAVEY   JSR     FNDND
        LDA     #$00
        STA     LOPAR+1      ; setup parameters from workspace definition
        LDA     SOURCE
        STA     HIPAR+1
        LDA     BLO
        ADC     #$06
        STA     LOPAR+2
        LDA     BHI
        ADC     #$00
        STA     HIPAR+2
;
SAVA    LDA     LOPAR+1      ; set up save parameters
        STA     SA
        LDA     LOPAR+2
        STA     EA
        LDA     HIPAR+1
        STA     SA+1
        LDA     HIPAR+2
        STA     EA+1
        LDA     HIPAR+1
        LDX     LOPAR+1
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
;
        DEC     ID
        LDA     LOPAR
        BEQ     WRITEA
        STA     ID
;
WRITEA  LDA     SA
        STA     SALX         ; call CWRITE
        LDA     SA+1
        STA     SAHX
        JMP     WRITE
;
NOTS    CMP     #'M'
        BEQ     MOVE
        JMP     NOTM
;
; ***[MOVE]***
;
MOVE    LDA     LOPAR
        STA     LO           ; Find 'TO' line
        LDA     HIPAR
        STA     HI
        JSR     FNDLN
        BNE     ERRM
        LDA     LOPAR+1
        STA     LOPAR
        LDA     HIPAR+1
        STA     HIPAR
;
REMOVEA LDA     BLO
        STA     OBLO         ; Save "TO' address
        LDA     BHI
        STA     OBHI
;
        JSR     FNDLN        ; FInd "FROM" line
;
        BEQ     OKLN
ERRM    BRK                  ; ******<26> Illegal line
;
OKLN    LDA     NLO
        CMP     LOPAR        ; Correct line?
        BNE     NXTL
        LDA     NHI
        CMP     HIPAR
        BNE     NXTL
;
        JSR     INCBUF       ; load buffer
        JSR     INCBUF
        JSR     BUFOUT
;
        TXA
        TAY
        DEY
        LDA     OBLO         ; create space for line
        STA     BLO
        LDA     OBHI
        STA     BHI
        JSR     SPACE
;
        LDA     #$00
        JSR     STORE        ; Insert line
        JSR     STORE
        JSR     LINE
;
NXTL    LDX     CTR
        CPX     #$02
        BNE     DUN
;
        LDA     #$01
        CLC
        SED
        ADC     LOPAR        ; reset to search for next line
        STA     LOPAR
        LDA     HIPAR
        ADC     #$00
        STA     HIPAR
        CLD
        LDA     LOPAR+2
        CMP     LOPAR
        LDA     HIPAR+2
        SBC     HIPAR
        BCS     REMOVE
;
DUN     LDX     #$FB
SHFT    LDA     HIPAR+3,X
        STA     HIPAR+2,X
        INX
        BNE     SHFT
        DEC     CTR
        BNE     TWO
        LDA     LOPAR
        STA     LOPAR+1
        LDA     HIPAR
        STA     HIPAR+1
TWO     JMP     DELFN
;
REMOVE  LDA     LOPAR
        PHA
        LDA     HIPAR        ; get baclk "TO" line
        PHA
        LDA     LO
        STA     LOPAR
        LDA     HI
        STA     HIPAR
        JSR     FNDLN
        PLA
        STA     HIPAR
        PLA
        STA     LOPAR
        JMP     REMOVEA      ; start over
;
NOTM    CMP     #'X'
        BNE     NOTX
;
; ***[EXECUTE]***
;
        LDA     HIPAR
        ORA     LOPAR
        BNE     GETADS
        JMP     ASMBLR       ; assembler (was label MAIN)

GETADS  LDA     HIPAR
        STA     LOPAR+1
        JMP     (LOPAR)      ; execute

NOTX    CMP     #'P'
        BNE     NOTP
;
; ***[PAGE MODE]***
;
        JSR     PCMD         ; P: toggle page mode
        JMP     RESTRT
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
;
NOTP    CMP     #'G'
        BNE     NOTG
                             ;
; ***[GET FILE]***
;
        JSR     GETID1       ; ID = LOPAR, load address = SOURCE
        NOP
GETRD   JSR     READ         ; CREAD
;
        JSR     GETNXT       ; next ID, more files?
        NOP
        NOP
        NOP
        BCS     GETRD
        BCC     RSTRTA
;
NOTG    CMP     #'E'
        BNE     NOTE
;
; ***[END]***
;
        JSR     FNDND
        LDA     BHI
        LDX     BLO
        JSR     HEXSP        ; print address
        JSR     NOUTCR       ; print N and CRLF
RSTRTA  JMP     RESTRA
;
NOTE    CMP     #'Z'
        BNE     NOTZ
;
; ***[DISASSEMBLER]***
;
        LDX     CTR
        BNE     TWIN         ; (2 pars)
;
        LDA     LOPAR
        ORA     HIPAR
        BEQ     CONT         ; (0 pars)
;
TWIN    LDA     LOPAR
        STA     PCLO         ; set PC
        LDA     HIPAR
        STA     PCHI
;
CONT    LDA     #$F0
        STA     LO
TWX     JSR     DSMBLR
        LDX     CTR          ; end of page?
        BNE     CHK
        INC     LO
        BMI     TWX
        JSR     INCH
        CMP     #CR
        BNE     CONT

RSTRTC  BEQ     RSTRTA
CHK     LDA     PCLO
        CMP     LOPAR+1
        LDA     PCHI
        SBC     HIPAR+1
        BCC     TWX          ; end address
        BCS     RSTRTA
;
NOTZ    CMP     #'T'
        BNE     NOTT
;
; ***[TABLE]***
;
        JMP     TCMD         ; T command with XREF
;
NOTT    CMP     #'R'
        BNE     NOTR
;
; ***[REPRODUCE]***
;
        LDA     LOPAR+1
        STA     SAVID
RDTWO   JSR     GETID1       ; ID = LOPAR, load address = SOURCE
        NOP
        JSR     READ         ; copy file
        JSR     SAVEY
;
        INC     LOPAR
        LDA     SAVID        ; last ID
        CMP     LOPAR
        BCS     RDTWO
        BCC     RSTRTA
;
NOTR    CMP     #'B'
        BNE     NOTB
;
; ***[BLOCKMOVE]***
;
        LDY     LOPAR+2      ; rearrange parameters
        LDX     LOPAR+1
        LDA     HIPAR
        STX     HIPAR
        STA     LOPAR+1
JLP     DEY
        LDA     ($1A),Y      ; move block
        STA     (HIPAR),Y
        TYA
        BNE     JLP
        BEQ     RSTRTC
;
NOTB    BRK                  ; *****<68> command error
;
;        ******************
;     ***EDITOR SUBROUTINES***
;        ******************
;
; List 1 or more lines given by LOPAR, HIPAR
;
;
LIST    JSR     FNDLN
        LDA     HIPAR
        ORA     LOPAR        ; argument?
        BNE     PARAMS
;
        LDA     #$99
        STA     HIPAR+1
        STA     LOPAR+1
;
PARAMS  JSR     LOAD
        STA     NHI
        JSR     LOAD
        STA     NLO
;
        LDA     LOPAR+1
        CMP     NLO          ; all done?
        LDA     HIPAR+1
        SBC     NHI
        BCC     RETL
;
        JMP     LSTNUM       ; print N (not with LT)
LSTCOL  LDA     #':'
        JSR     OUTCH
        JSR     OUTSP
LSTTXT  JSR     BUFOUT       ; fill buffer
        PHA
        JSR     PRBUF        ; print buffer
        PLA
        BPL     PARAMS
RETL    RTS
;
; Delete routine
;
DELETE  JSR     FNDLN        ; find end of line
        BPL     ADL
        RTS
;
DLN     LDY     #$02
GETY    INY
        LDA     (BLO),Y      ; count line length
        CMP     #CR
        BEQ     CLOSE
        CMP     #EOF
        BNE     GETY
        RTS
;
CLOSE   STY     LTH
        LDA     BLO
        STA     OBLO
        LDA     BHI
        STA     OBHI
;
LOOP    LDY     $14
        LDA     (BLO),Y      ; close line to EOF
        LDY     #$00
        STA     (BLO),Y
        JSR     INCBUF
        LDA     SOURCF
        CMP     BHI
        BNE     LOOP
;
        LDA     OBLO
        STA     BLO
        LDA     OBHI
        STA     BHI
;
ADL     LDY     #$02
        LDA     LOPAR+1
        CMP     (BLO),Y
        DEY
        LDA     HIPAR+1
        SBC     (BLO),Y
        BCS     DLN
        RTS
;
; Decrement pointer BLO, BHI
;
DECBUF  LDA     BLO
        SEC
        SBC     #$01
        STA     BLO
        LDA     BHI
        SBC     #$00
        STA     BHI
        RTS
;
; Reset pointer to start of workspace
;
RESB    LDA     #$FF
        STA     BLO
        LDA     SOURCM
        STA     BHI
        LDA     #$00
        STA     NLO
        STA     NHI
        RTS
;
; Print error message
;
ERROR   PLA                  ; Get return address
        PLA
        JSR     ERRPRT
        JMP     RESTRT
                             ;
ERRPRT  PHA
        JSR     CRLF
        LDY     #LF
STAR    LDA     #'*'         ; Print ******<
        JSR     OUTCH
        DEY
        BPL     STAR
        LDA     #'<'
        JSR     OUTCH
        PLA
        JSR     HEXOUT
        LDA     #'>'
        JMP     OUTCH
;
; Store NLO, NHI
;
STORN   LDA     NHI
        JSR     STORE
        LDA     NLO
;
; Store one byte, check for overflow
;
STORE   JSR     INCBUF
        LDY     SOURCF
        CPY     BHI
        BNE     OKS
        BRK                  ; ****<3B> Source overflow
;
OKS     LDY     #$00
        STA     (BLO),Y
        RTS
;
; N=N+ 10
;
NADJ    LDA     #$10
NADJA   CLC
        SED
        ADC     NLO          ; 16 bit decimal add
        STA     NLO
        LDA     NHI
        ADC     #$00
        STA     NHI
        CLD
        RTS
;
; Find line N
;
FNDLN   JSR     RESB         ; reset pointer
;
LODE    JSR     LOAD         ; look for CR
        BMI     ENDF
        CMP     #CR
        BNE     LODE
                             ;
        JSR     LOAD
        STA     NHI          ; Get N
        JSR     LOAD
        STA     NLO
        CMP     LOPAR        ; compare LOPAR, HIPAR
        LDA     NHI
        SBC     HIPAR
        BCC     LODE
ENDO    JSR     DECBUF       ; adjust BLO, BHI
        JSR     DECBUF
        LDA     #$00
ENDF    RTS
;
; Store buffer in workspace
;
LINE    LDX     #$00
STR     LDA     BUFFER,X
        CMP     #$40
        BEQ     ENDLN
        JSR     STORE
        INX
        CMP     #CR          ; end of line
        BNE     STR
ENDLN   RTS
;
; Prompt "N:" and input to buffer
;
PRNN    JSR     NOUT
        LDA     #':'
        JSR     OUTCH
        JSR     OUTSP
        JMP     BUFIN
;
; Find EOF record
;
FNDND   JSR     RESB
LD      JSR     LOAD         ; look for first EOF character
LDNXT   CMP     #CR
        BNE     LD
        JSR     LOAD
        STA     NHI
        JSR     LOAD
        STA     NLO
        JSR     LOAD         ; Get N
        CMP     #EOF
        BNE     LDNXT
        RTS
;
; Create a space Y+3 characters long from BLO, BHI
;
SPACE   INY
        INY
        INY
        STY     LTH
        LDA     BLO          ; save BLO, BHI
        STA     OBLO
        LDA     BHI
        STA     OBHI
        JSR     FNDND

SPACEIT LDY     #$00
        LDA     (BLO),Y
        LDY     $14
        STA     (BLO),Y
        JSR     DECBUF
        CMP     SOURCM
        BNE     NOERS
        BRK                  ; *****<D4> Moving below source!

NOERS   CMP     OBHI
        BNE     SPACEIT
        LDA     BLO
        CMP     OBLO
        BNE     SPACEIT
        RTS
;
; Fill buffer with current line
;
BUFOUT  LDX     #$00
LDX     JSR     LOAD
        STA     BUFFER,X
        INX
        CPX     #$40         ; limit of 64 characters
        BPL     OVFLOW
;
        CMP     #CR
        BEQ     ENDOT
        CMP     #EOF
        BNE     LDX
;
OVFLOW  LDA     #CR
        STA     BUFFER,X     ; ret n=1 of overflow
        LDA     #$FF
ENDOT   RTS
;
; Load from workspace checking for EOF
;
LOAD    JSR     INCBUF
        LDY     SOURCF
        CPY     BHI
        BNE     NOEND
        LDA     #$FF         ; ret n=1 if EOF reached
        RTS
;
NOEND   LDY     #$00
        LDA     (BLO),Y
        RTS
;
; Increment BLO, BHI
;

INCBUF  INC     BLO
        BNE     RETI
        INC     BHI
RETI    RTS
;
; Symbol table routine
;
;
; subroutines for the XREF table
; set XP1 to start, XRP to start+5 (5 byte entries)
;
XRINIT  LDA     #$00         ; XP1 = XREF table start
        STA     XP1L
        STA     CNT
        LDA     #$05
        STA     XRPL
        LDA     XREF
        STA     XP1H
        STA     XRPH
        RTS
XRADV   LDX     #$00         ; XP1 = XP1 + 5
XRADVX  LDA     #$05         ; XREF entry length
        CLC
        ADC     XP1L,X
        STA     XP1L,X
        LDA     XP1H,X
        ADC     #$00
        STA     XP1H,X
        LDA     XP1L,X       ; compare with XREF end
        CMP     XRENDL
        LDA     XP1H,X
        SBC     XRENDH
        RTS
;
; init editor: clear decimal, CRLF, pagemode off
;
INITPM  CLD
        JSR     CRLF
        LDA     #$FF
        STA     PMODE
        RTS
;
; ask the date for the page header
;
GETDAT  JSR     INITPM
        LDY     #$00
GETDAT1 LDA     DATMSG,Y     ; print ENTER DATE
        JSR     OUTCH
        INY
        CPY     #$14
        BNE     GETDAT1
        JSR     BUFIN        ; get date
        LDX     #$00
GETDAT2 LDA     BUFFER,X     ; and save 6 characters
        STA     DATE,X
        INX
        CPX     #$06
        BNE     GETDAT2
        RTS
DATMSG  .TEXT   "ENTER DATE (DDMMYY) "
;
; end of assembly
;
ASMEND  LDA     PRFLAG       ; print flag on?
        BNE     ASMEND2
ASMEND1 JSR     FFEED        ; new page
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        JSR     CR3          ; skip 3 lines
ASMEND2 JMP     RESTRT
;
; print 3 x CRLF
;
CR3     LDY     #$03
CR31    JSR     CRLF
        DEY
        BNE     CR31
        RTS
;
; print hex byte and a space
;
HEXOSP  JSR     HEXOUT
        JSR     OUTSP
        RTS
XRFMSG  .TEXT   "XREF?"
;
; Routine to print 4 spaces and symbol address
;
PRSYM   LDY     #$04
PRX     JSR     OUTSP
        DEY
        BNE     PRX
;
; Routine to print symbol
;
DPSYM   LDY     #$00
LOD     LDA     (SLO),Y
        STA     LABEL,Y
        INY
        CPY     #$04         ; unpack 4 bytes into 5 bits ASCII
        BNE     LOD          ; for 6 char symbol
        LDY     #$06
        LDX     #$06
UNPA    LDA     #$00
ROTT    ASL     LABEL+3
        ROL     LABEL+2
        ROL     LABEL+1
        ROL     LABEL
        ROL     A
        AND     #HIPAR+2
        DEX
        BNE     ROTT
        CLC
        ADC     #$40
        CMP     #$40         ; 40 = space
        BNE     NOSP
        LDA     #$20
NOSP    JSR     OUTCH
        LDX     #$05
        CPY     #$04         ; fill blank ts to end of characters
        BNE     UNPX
        LDX     #$06
UNPX    DEY
        BNE     UNPA
        JMP     OUTSP
;
; reset SLO. XLO
;
SETSY   LDA     #$00
        STA     SLO
        STA     CNT
        LDA     #$08
        STA     XLO
        LDA     SYMBOL
        STA     SHI
        STA     XHI
        RTS
;
; Assembler  77.06.28
; ***********************
; * MICRO-ADE Assembler *
; * (C) COPYRIGHT 1977  *
; * MICRO-WARE LIMITED  *
; * CANADA              *
; ***********************

ASMBLR  JMP     ASMINI       ; reset symbol table and XREF
ASMBL2  NOP
        LDA     SYMBOL
        STA     EHI
;
; Entry without Symbol table reset
;
        JSR     MESSY
        LDA     #$FF         ; set Pass 1
        STA     PASS
IDAS    LDY     #$5E
GETID   NOP
        NOP
        NOP
        INC     LOPAR+2
        LDA     HIPAR+2      ; Auto ID
        CMP     LOPAR+2
;
        BCC     GETIT
        LDA     LOPAR+2
        STA     ID
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        JMP     NOERID
;
GETIT   JSR     ASMINP       ; input ID (with prompt)
        LDA     BUFFER       ; input
        CMP     #CR
        BNE     NENDID
        JMP     ENDID
;
NENDID  LDX     BUFFER+1
        JSR     PACKX        ; pack ID
        BNE     ERID1
        STA     LOPAR+2
        STA     ID
        LDA     BUFFER+2
        CMP     #','
        BNE     NOERID       ; more than 1
        LDA     BUFFER+3
        LDX     BUFFER+4
        JSR     PACKX        ; PAack ID 2
        STA     HIPAR+2
        BEQ     NOERID
;
ERID1   LDY     #$67         ; print "?"
        BNE     GETID
                             ;
NOERID  LDA     ID
        BEQ     OKRD
        JSR     RDSRC        ; set load address and read file
;
OKRD    JSR     RESB         ; reset BLO
        JSR     INCBUF
        LDA     #$FF
        STA     PCALO        ; object output reset
        LDA     OBJECT
        SEC
        SBC     #$01
        STA     PCAHI
;
; Entry to continue from break
;
ERRTRY  LDX     #$FF         ; Reset stack and IRQ
        CLI
        TXS
        LDA     #ERRORA&$FF
        STA     IRQL
        LDA     #ERRORA/256
        STA     IRQH
;
        JSR     LOAD         ; Get N of line
        STA     NHI
        JSR     LOAD
        STA     NLO
        JSR     BUFOUT       ; Put line on buffer
;
        BMI     ASMBLD
        JMP     EJCHK        ; .EJECT pseudo op?
;
NOEJCT  JSR     DECODE       ; decode op
        STA     OP
        JSR     ADJLTH
;
        JSR     SPECOP       ; check for pseudo-op
        LDX     PASS
        BNE     ONEX
        JSR     GETARG       ; interpret argument
;
        JSR     ADMCHK       ; check address mode, relative address
;
        JSR     PRINT        ; print line
        BEQ     DNX
;
ONEX    JSR     ADDSYM       ; add symbol to table
;
DNX     JSR     PCADJ        ; adjust PC

        JMP     ERRTRY
;
ASMBLD  LDX     PASS         ; pass 2 = 0
        BNE     IDXS
;
        JMP     ASMDON       ; fill page at end of assembly
        NOP
SAVNXT  INC     SAVIDB       ; Save object code
        LDA     SAVIDB
        STA     ID
        STX     SA
        LDA     OBJECT
        STA     SA+1
        LDA     PCALO
        ADC     #$00
        STA     EA
        LDA     PCAHI
        ADC     #$00
        STA     EA+1
        JSR     WRITE
;
        LDA     PCLO         ; reset object parameters
        STA     SALX
        LDA     PCHI
        STA     SAHX
;
IDXS    JMP     IDAS         ; get next tape
;
ENDID   LDA     PASS
        BEQ     ENDB
;
; Entry for Pass 2
;
        LDA     #$00         ; pass = 2 (00)
        STA     PASS
;
        LDA     #$00
        STA     PAGE
        STA     PGN
;
        LDY     #$08         ; print "PRINT:"
        JSR     YSNO
        BNE     NOPRT        ; set print flag
        LDA     #$00
NOPRT   STA     PRFLAG
;
ERISD   JSR     ASKXRF       ; ask XREF?
        LDY     #$27         ; print SAVE ID=
        JSR     BUFIN        ; input ID
        LDA     BUFFER
        CMP     #CR
        BEQ     NVSE
        LDX     BUFFER+1
        JSR     PACKX        ; pack ID
        BNE     ERISD
        STA     SAVIDB
        DEC     SAVIDB
        LDA     #$00         ; set save flag
NVSE    STA     SAVE
        JMP     IDAS         ; assemble
;
ENDB    JMP     ASMEND       ; end of assembly
;
;     *********************
; *** ASSEMBLER SUBROUTINES***
;     *********************
; Pseudo operation decode
;

SPECOP  LDA     OP
        CMP     #$0C         ; 'ORG'
        BNE     NTPC

        LDX     #$05
MVTIT   LDA     LABEL,X      ; setup title
        STA     TITLE,X
        DEX
        BPL     MVTIT
;
        JSR     GETAR8       ; decode argument, keep XREF pointer
;
        LDA     OP+2         ; setup PC and save for assembly
        STA     SAHX
        STA     PCHI
        LDA     OP+1
        STA     SALX
        STA     PCLO
;
LTHX    LDA     #$FF         ; length = 0
        STA     LENGTH
        RTS
;
NTPC    CMP     #$80         ; comment line
        BEQ     LTHX
;
        CMP     #$FA         ; * operation
        BEQ     LTHX
;
        CMP     #$4C         ; skip some sepecila ops
        BEQ     RTO
        CMP     #$6C
        BEQ     RTO
;
        AND     #$0C         ; optimizable codes?
        CMP     #$0C
        BNE     RTO
;
        LDA     ARGIN        ; check for $XXXX args
        CMP     #$24
        BNE     NOTDOL
;
        LDA     ARGIN+1
        ORA     ARGIN+2
        CMP     #$30
        BEQ     REDUCE
        BNE     RTO
;
NOTDOL  LDA     #$38         ; lookup symbolic argument
        STA     SXL
        JSR     FNDSBL
        BNE     RTO
;
        INY
        LDA     (SLO),Y      ; zero-page?
        BNE     RTO
;
REDUCE  LDA     OP
        AND     #$F7         ; optimize
        STA     OP
        DEC     LENGTH
RTO     RTS
;
; Routine to print hex byte
;
HEXR    LDX     PRFLAG
        BNE     RTO
HEXX    JMP     HEXOUT
;
; print routines with print flag
;
CRLFA   LDA     #CR          ; CR and LF
        BNE     OUTCHA
;
OUTSPA  LDA     #' '         ; space
;
OUTCHA  LDX     PRFLAG
        BNE     RTO
;
OUTX    JMP     OUTCH
;
; print messg(Y) and check for "YES" response
;
YSNO    JSR     MESSY
YSNOB   JSR     BUFIN
        LDA     BUFFER
        CMP     #'Y'
        RTS
;
; print messg(Y)
;
;
MESSY   LDA     MESSG,Y
        INY
        CMP     #EOF
        BEQ     ENDM
        JSR     OUTX
        BNE     MESSY
ENDM    RTS
;
; Get one word from buffer
;
GET     LDA     BUFFER,Y
        CMP     #CR          ; end?
        BNE     ST
        DEY
        LDA     #' '         ; fill blanks
ST      STA     LABEL,X
        INX
        INY
        CMP     #' '         ; copy to delimiter (space)
        BNE     GET
        RTS
;
; 16 bit Add
;
DADS    LDX     #$00
DADX    LDA     #$08         ; 8 bytes per symbol: name, value, XREF number
DADA    CLC
DADA1   ADC     SLO,X
        STA     SLO,X
        LDA     SHI,X
        ADC     #$00
        STA     SHI,X
        LDA     SLO,X
        CMP     ELO
        LDA     SHI,X
        SBC     EHI
        RTS
;
; Interpret input syntax
;
INTRP   LDX     #$1C
        LDA     #' '         ; clear input temporaries
LOOPC   STA     LABEL,X
        DEX
        BPL     LOOPC
;
        LDY     #$00
        INX                  ; get label
        JSR     GET
;
        LDX     #$06
        JSR     GET          ; get OP/AD
        CPX     #$0A
        BNE     NOT8
        STA     LABEL,X
;
NOT8    LDX     #$0B         ; get argument comment pointer
        JSR     GET
        STY     YCOM
;
        LDY     #$00
        LDX     #$00
        JSR     PACKYX
        LDY     #$03
        LDX     #$02
        JSR     PACKYX
        LDY     #$06
        LDX     #$04
        JSR     PACKYX       ; pack op
        LDY     #$0B
        LDX     #$06
        JSR     PACKYX       ; pack arg
        LDY     #$0E
        LDX     #$08
;
; routine to pack 3 chars in 2 bytes
;
PACKYX  LDA     LABEL,Y      ; In(y, Y=1, Y+2)
        STA     PLAB,X       ; Out (X, X+1)
        LDA     LABEL+2,Y
        AND     #$1F
        STA     TMP3C
        LDA     LABEL+1,Y
        ASL     A
        ASL     A            ; 0AAAAABB
        ASL     A            ; BBBCCCCC
        ASL     A
        ROL     PLAB,X
        ROL     A
        ROL     PLAB,X
        ORA     TMP3C
        STA     PLAB+1,X
        RTS
;
; Lookup symbol in table
;
FNDSBL  LDA     #$F8
        STA     SLO          ; reset SLO, SHI
        LDA     SYMBOL
        SEC
        SBC     #$01
        STA     SHI
;
EACH    LDY     #$00
CHECK   LDA     (SLO),Y      ; look for match
        CMP     (SXL),Y
        BNE     NOMTCH
        INY
        CPY     #$04
        BNE     CHECK
        RTS                  ; symbol found
;
NOMTCH  JSR     DADS
        BCC     EACH
        LDA     #$FF
        RTS                  ; symbol not found
;
; Add symbol to table
;
ADDSYM  LDA     LABEL
        CMP     #' '         ; skip blank
        BNE     NOTBL
        RTS
;
NOTBL   LDA     #$32
        STA     SXL
        LDA     #$00         ; check for duplicate
        STA     SXH
        JSR     FNDSBL
        BNE     OK
        BRK                  ; ***<6F> Duplicate symbol
;
OK      LDY     #$00
LODA    LDA     (SXL),Y      ; add to table
        STA     (ELO),Y
        INY
        CPY     #$04
        BNE     LODA
;
        LDX     OP           ; * operation
        CPX     #$FA
        BNE     ORDAD
        JSR     GETAR8       ; decode argument, keep XREF pointer
        LDA     OP+1         ; use argument
        LDY     #$04
        STA     (ELO),Y
        LDA     OP+2
        INY
        BNE     ADTABL
;
ORDAD   LDA     PCLO
        STA     (ELO),Y
        INY
        LDA     PCHI
ADTABL  JMP     XRSYM        ; store XREF number of symbol
ADTAB2  NOP
        JSR     DADX
        LDA     EHI
        CMP     ENDSYM
        BNE     RETA
        BRK                  ; ***<A4> Table overflow
;
RETA    RTS
;
; Error routine
;
ERRORA  PLA
        PLA
        JMP     ERRA
ERRA2   JSR     PRERRL
        LDA     #$00
        STA     OP           ; clear object code
        STA     OP+1
        STA     OP+2
        JMP     CLROP
CLROP2  NOP
        LDA     PRFLAG
        PHA
        LDA     #$00         ; print line
        STA     PRFLAG
        LDX     PASS
        BNE     PASONE
        JSR     PRINT
        BEQ     PASTWO
PASONE  JSR     PRBUFA
PASTWO  PLA
        STA     PRFLAG
        JSR     PCADJ
        JMP     ERRTRY       ; continue assembly
;
; decode op-code/address mode
;
DECODE  LDX     #$09
NEXT    LDA     AD
        CMP     TABLL,X
        BEQ     LEFT
NEXTX   DEX
        BPL     NEXT
        BRK                  ; ***<E2> ADDRES MODE NOT FOUND
;
LEFT    LDA     AD+1
        CMP     TABLR,X
        BNE     NEXTX
        STX     ADM          ; ADM = index to TABLL,R
;
        CPX     #$00
        BNE     NOTIM
        LDY     #$37         ; in limit
        BNE     YIN
;
NOTIM   LDY     #$3F
YIN     LDA     POP          ; get instruction
        CMP     MNL,Y
        BNE     NEXTYD       ; get instruction code from MNL, MNR
        LDA     POP+1
        CMP     MNR,Y
        BEQ     HERE
NEXTYD  DEY
        BPL     YIN
        BRK                  ; ***<07> unrec instruction
HERE    TYA
        CMP     #$35         ; check for errors
        BNE     ORDIN
        CPX     #$06
        BEQ     VERIF
;
ORDIN   CMP     #PCLO
        BNE     ORDB
        CPX     #$07
        BEQ     VERIF        ; (LDXY)
;
ORDB    CMP     LOM,X
        BCC     ERRI
        CMP     HIM,X
        BCC     VERIF
ERRI    BRK                  ; ***<23> illegal address mode
;
VERIF   CPY     #$30
        BPL     TTWO
        LDA     FMTA,X       ; decode oplength
        BNE     XX
TTWO    LDA     FMTB,X
XX      STA     TMP3C
        AND     #$07
        STA     LENGTH
;
        TYA
        LDX     #$03
ROTA    ROL     TMP3C
        ROL     A
        DEX                  ; encode opcode
        BNE     ROTA
        BCC     OUTA
        ROL     TMP3C
        ROL     A
        BCS     SETB
        BPL     OUTB
SETB    ROL     TMP3C
        ROL     A
        BCC     OKC
        AND     #$FD
OKC     RTS
OUTA    AND     #$F8
        RTS
OUTB    AND     #$70
        ORA     #$8A
        RTS
;
; routine to fix odd lengths
;
ADJLTH  LDX     LENGTH
        CPX     #$03         ; (6 is dummy length)
        BMI     NOT6
        LDA     OP
        CMP     #$20         ; JSR
        BEQ     ABS
        AND     #$1F
        CMP     #$10
        BNE     NTREL        ; relative op
        LDX     #$01
        BNE     STOREA
NTREL   AND     #$0F
        CMP     #$0B         ; >XB
        BPL     ABS
        LDX     #$00
        BEQ     STOREA
ABS     LDX     #$02
STOREA  STX     LENGTH
NOT6    RTS
;
; Adjust PC
;
PCADJ   LDA     LENGTH
        BMI     RETPCA
        SEC                  ; PC = PC + length + 1
        ADC     PCLO
        STA     PCLO
        LDA     PCHI
        ADC     #$00
        STA     PCHI
RETPCA  RTS
;
; get hex value for argument
;
GETARG  LDA     ARGIN
        CMP     #' '
        BEQ     RETPCA       ; No arg
        CMP     #'$'
        BEQ     GHEX         ; hex arg
        CMP     #'''
        BEQ     ASCI         ; ascii arg
        LDA     #$38
        STA     SXL          ; symbolic arg
        LDA     #$00
        STA     $44
        JSR     FNDSBL       ; look it up
        BEQ     OKSA
        BRK                  ; ***<A8> undefined symbol
;
OKSA    LDA     (SLO),Y
        STA     OP+1
        INY
        JMP     ZPCHK        ; check for zero page
        NOP
OKSA1   JMP     XRREF        ; add reference to XREF table
OKSA2   NOP
        NOP
OKSA3   CMP     #'/'
        BEQ     ONE
        CMP     #'+'
        BEQ     POFF
        CMP     #'-'
        BNE     RETPCA
        DEC     OP+2
POFF    AND     #$02
        PHA
        INY
        JMP     OFFCHK       ; check offset syntax
        NOP
        NOP
        NOP
        NOP
POFF1   JSR     PACKX
        PLP
        BEQ     PLUSO
        EOR     #$FF
        SEC
PLUSO   LDX     #$09
        JMP     DADA+1
ASCI    LDA     ARGIN+1      ; 16 bit calculation
        STA     OP+2         ; ASCII data
        BNE     ONE
;
GHEX    LDA     ARGIN+1      ; hex data
        LDX     ARGIN+2
        JSR     PACKX
        STA     OP+2
        LDA     ARGIN+3
        LDX     ARGIN+4
        JSR     PACKX
        BEQ     TWOA
ONE     LDA     OP+2
TWOA    STA     OP+1
        RTS
;
; routine to print listing
;
PRINT   INC     PGN
        BMI     OKPAG
        JSR     NEWPAG       ; new page
        NOP
        NOP
        NOP
        NOP
        NOP
;
        LDY     #$00
TIT     LDA     TITLE,Y      ; title
        JSR     OUTCHA
        INY
        CPY     #$06
        BNE     TIT
;
PRHDR   JSR     HEADER       ; print header with date
        NOP
        NOP
        NOP
        NOP
        BEQ     DUMMES
        JSR     OUTCHA
        INY
        BNE     PRHDR+2      ; (not reached)
;
DUMMES  LDA     PAGE         ; page number
        SED
        CLC
        ADC     #$01
        STA     PAGE
        CLD
        JSR     HEXR
        LDY     #$02         ; skip 2 lines
CRA     JSR     CRLFA
        DEY
        BNE     CRA
        LDA     PRTLEN       ; lines per printer page
        STA     PGN
;
OKPAG   JSR     CRLFA
        LDA     NHI
        JSR     HEXR         ; print line number
        LDA     NLO
        JSR     HEXR
        LDA     #$3A
        JSR     OUTCHA
        JSR     OUTSPA
;
        LDA     OPIN
        CMP     #' '
        BNE     NOCOMN
;
        LDY     #$0E
OUTS    JSR     OUTSPA       ; comment line
        DEY
        BPL     OUTS
        BMI     COMNT
;
NOCOMN  JMP     PRTPC        ; print PC or value
        NOP
        NOP
PRTPC2  LDA     PCLO
        JSR     HEXR
        JSR     OUTSPA
;
        LDA     OP
        LDX     LENGTH       ; object
        JSR     OUTSTR
        LDA     OP+1
        LDX     LENGTH
        DEX
        JSR     OUTSTR
        LDA     OP+2
        LDX     LENGTH
        DEX
        DEX
        JSR     OUTSTR
;
PRBUFA  JSR     OUTSPA
        LDY     #$00
OUTP    CPY     #$06
        BEQ     SPCE
        CPY     #$0B
        BNE     NOSPA
SPCE    JSR     OUTSPA       ; format label, op & arg
NOSPA   LDA     LABEL,Y
        JSR     OUTCHA
        INY
        CPY     #$11
        BNE     OUTP
        JSR     OUTSPA
COMNT   LDY     YCOM         ; comment
;
LDY     LDA     BUFFER,Y
        CMP     #CR
        BEQ     RETX
        JSR     OUTCHA
        INY
        BNE     LDY
RETX    RTS
;
; routine to print objectcode or space
;
OUTSTR  BMI     DONE
        LDY     #$00
        INC     PCALO
        BNE     XOT
        INC     PCAHI
XOT     STA     (PCALO),Y
        JSR     HEXR
        JMP     OUTSPA
DONE    JSR     OUTSPA
        JSR     OUTSPA
        JMP     OUTSPA
;
; relative branch calculation
;
RELAD   LDA     OP
        CMP     #$DA
        BEQ     EQU          ; = pseudo op
        AND     #$1F
        CMP     #$10         ; rel op
        BNE     RETREL
;
        LDA     OP+1
        SEC
        SBC     #$02         ; calculate offset
        PHA
        LDA     OP+2
        SBC     #$00
        STA     OP+2
        JMP     RELCHK       ; check range over page boundary
RELAD1  NOP
        STA     OP+1
        LDA     OP+2
        SBC     PCHI
RELAD2  LDA     OP+1
        BCS     PLUS
        BMI     RETREL
;
EREL    BRK                  ; ***<F6> range error
;
PLUS    BMI     EREL
RETREL  RTS
EQU     LDA     OP+1
        STA     OP
        RTS
;
; Pasck ascii to hex
;
PACKX   JSR     PACKT        ; input in A & X
        BNE     ERP
        TXA
        JSR     PACKT
ERP     RTS
;
; Table for assembler
;
; Left hand mnemonic
;
MNL
        .BYTE   $0A          ; BRK
        .BYTE   $41          ; PHP
        .BYTE   $0A          ; BPL
        .BYTE   $0D          ; CLC
        .BYTE   $2A          ; JSR
        .BYTE   $41          ; PLP
        .BYTE   $09          ; BMI
        .BYTE   $4C          ; SEC
        .BYTE   $4A          ; RTI
        .BYTE   $41          ; PHA
        .BYTE   $0A          ; BVC
        .BYTE   $0D          ; CLI
        .BYTE   $4A          ; RTS
        .BYTE   $41          ; PLA
        .BYTE   $0A          ; BVS
        .BYTE   $4C          ; SEI
        .BYTE   $80
        .BYTE   $10          ; DEY
        .BYTE   $08          ; BCC
        .BYTE   $53          ; TYA
        .BYTE   $30          ; LDY
        .BYTE   $50          ; TAY
        .BYTE   $08          ; BCC
        .BYTE   $0D          ; CLV
        .BYTE   $0E          ; CPY
        .BYTE   $25          ; INY
        .BYTE   $09          ; BNE
        .BYTE   $0D          ; CLD
        .BYTE   $0E          ; CPX
        .BYTE   $25          ; INY
        .BYTE   $08          ; BEQ
        .BYTE   $4C          ; SED
        .BYTE   $53          ; TXA
        .BYTE   $53          ; TXS
        .BYTE   $50          ; TAX
        .BYTE   $52          ; TSX
        .BYTE   $10          ; DEX
        .BYTE   $F4          ; *
        .BYTE   $39          ; NOP
        .BYTE   $A8          ; =
        .BYTE   $3E          ; ORA
        .BYTE   $05          ; AND
        .BYTE   $15          ; EOR
        .BYTE   $04          ; ADC
        .BYTE   $4E          ; STA
        .BYTE   $30          ; LDA
        .BYTE   $0D          ; CMP
        .BYTE   $4C          ; SBC
        .BYTE   $06          ; ASL
        .BYTE   $49          ; ROL
        .BYTE   $32          ; LSR
        .BYTE   $49          ; ROR
        .BYTE   $4E          ; STX
        .BYTE   $30          ; LDX
        .BYTE   $10          ; DEC
        .BYTE   $25          ; INC
        .BYTE   $3E          ; ORG
        .BYTE   $09          ; BIT
        .BYTE   $29          ; JMP
        .BYTE   $29          ; JMI
        .BYTE   $4E          ; STY
        .BYTE   $30          ; LDY
        .BYTE   $0E          ; CPY
        .BYTE   $0E          ; CPX
;
; Right half mnemonic
;
MNR
        .BYTE   $4B          ; BRK
        .BYTE   $10          ; PHP
        .BYTE   $0C          ; BPL
        .BYTE   $83          ; CLC
        .BYTE   $72          ; JSR
        .BYTE   $90          ; PLP
        .BYTE   $A9          ; BMI
        .BYTE   $A3          ; SEC
        .BYTE   $89          ; RTI
        .BYTE   $01          ; PHA
        .BYTE   $C3          ; BVC
        .BYTE   $89          ; CLI
        .BYTE   $93          ; RTS
        .BYTE   $81          ; PLA
        .BYTE   $D3          ; BVS
        .BYTE   $A9          ; SEI
        .BYTE   $00
        .BYTE   $B9          ; DEY
        .BYTE   $63          ; BCC
        .BYTE   $21          ; TYA
        .BYTE   $99          ; LDY
        .BYTE   $39          ; TAY
        .BYTE   $73          ; BCC
        .BYTE   $96          ; CLV
        .BYTE   $19          ; CPY
        .BYTE   $D9          ; INY
        .BYTE   $C5          ; BNE
        .BYTE   $84          ; CLD
        .BYTE   $18          ; CPX
        .BYTE   $D8          ; INY
        .BYTE   $B1          ; BEQ
        .BYTE   $A4          ; SED
        .BYTE   $01          ; TXA
        .BYTE   $13          ; TXS
        .BYTE   $38          ; TAX
        .BYTE   $78          ; TSX
        .BYTE   $B8          ; DEX
        .BYTE   $00          ; *
        .BYTE   $F0          ; NOP
        .BYTE   $00          ; =
        .BYTE   $41          ; ORA
        .BYTE   $C4          ; AND
        .BYTE   $F2          ; EOR
        .BYTE   $83          ; ADC
        .BYTE   $81          ; STA
        .BYTE   $81          ; LDA
        .BYTE   $B0          ; CMP
        .BYTE   $43          ; SBC
        .BYTE   $6C          ; ASL
        .BYTE   $EC          ; ROL
        .BYTE   $72          ; LSR
        .BYTE   $F2          ; ROR
        .BYTE   $98          ; STX
        .BYTE   $98          ; LDX
        .BYTE   $A3          ; DEC
        .BYTE   $C3          ; INC
        .BYTE   $47          ; ORG
        .BYTE   $34          ; BIT
        .BYTE   $B0          ; JMP
        .BYTE   $A9          ; JMI
        .BYTE   $99          ; STY
        .BYTE   $99          ; LDY
        .BYTE   $19          ; CPY
        .BYTE   $18          ; CPX
;
; Mode formats
;
FMTA
        .BYTE   $49
        .BYTE   $29
        .BYTE   $48
        .BYTE   $6E
        .BYTE   $89
        .BYTE   $A9
        .BYTE   $CA
        .BYTE   $EA
        .BYTE   $A9
        .BYTE   $09
;
; FORMAT B
;
FMTB
        .BYTE   $11
        .BYTE   $31
        .BYTE   $50
        .BYTE   $76
        .BYTE   $91
        .BYTE   $B1
        .BYTE   $F2
        .BYTE   $F2
        .BYTE   $B1
        .BYTE   $11
;
; Left Address mode
;
TABLL
        .BYTE   $49          ; IM
        .BYTE   $5A          ; Z
        .BYTE   $41          ; A
        .BYTE   $20
        .BYTE   $49          ; IY
        .BYTE   $5A          ; ZX
        .BYTE   $41          ; AY
        .BYTE   $41          ; AX
        .BYTE   $5A          ; ZY
        .BYTE   $49          ; IX
;
; Right addresss mode
;
TABLR
        .BYTE   $4D
        .BYTE   $20
        .BYTE   $20
        .BYTE   $20
        .BYTE   $59
        .BYTE   $58
        .BYTE   $59
        .BYTE   $58
        .BYTE   $59
        .BYTE   $58
;
; Low range
;
LOM
        .BYTE   $14
        .BYTE   $28
        .BYTE   $30
        .BYTE   $00
        .BYTE   $28
        .BYTE   $28
        .BYTE   $28
        .BYTE   $28
        .BYTE   $34
        .BYTE   $28
; Hi range
HIM
        .BYTE   $36
        .BYTE   $40
        .BYTE   $34
        .BYTE   $40
        .BYTE   $30
        .BYTE   $3E
        .BYTE   $30
        .BYTE   $39
        .BYTE   $36
        .BYTE   $30
;
; Disassembler special table
;
TABL
        .BYTE   $38
        .BYTE   $30
        .BYTE   $28
;
; DSMBL Mode table
;
MODE
        .BYTE   $40
        .BYTE   $02
        .BYTE   $43
        .BYTE   $04
        .BYTE   $40
        .BYTE   $06
        .BYTE   $40
        .BYTE   $08
        .BYTE   $40
        .BYTE   $22
        .BYTE   $43
        .BYTE   $44
        .BYTE   $40
        .BYTE   $06
        .BYTE   $40
        .BYTE   $08
        .BYTE   $40
        .BYTE   $02
        .BYTE   $43
        .BYTE   $44
        .BYTE   $40
        .BYTE   $06
        .BYTE   $40
        .BYTE   $08
        .BYTE   $40
        .BYTE   $02
        .BYTE   $43
        .BYTE   $44
        .BYTE   $40
        .BYTE   $06
        .BYTE   $40
        .BYTE   $08
        .BYTE   $00
        .BYTE   $22
        .BYTE   $44
        .BYTE   $44
        .BYTE   $40
        .BYTE   $69
        .BYTE   $44
        .BYTE   $00
        .BYTE   $11
        .BYTE   $22
        .BYTE   $44
        .BYTE   $44
        .BYTE   $40
        .BYTE   $69
        .BYTE   $44
        .BYTE   $87
        .BYTE   $10
        .BYTE   $22
        .BYTE   $44
        .BYTE   $44
        .BYTE   $40
        .BYTE   $06
        .BYTE   $40
        .BYTE   $08
        .BYTE   $10
        .BYTE   $22
        .BYTE   $44
        .BYTE   $44
        .BYTE   $40
        .BYTE   $06
        .BYTE   $40
        .BYTE   $08
        .BYTE   $A2
        .BYTE   $14
        .BYTE   $56
        .BYTE   $78
;
; Message
;
MESSG   .TEXT   " PASS 1"
        .BYTE   EOF
        .TEXT   " PASS 2 PRINT? "
        .BYTE   EOF
        .TEXT   " SAVE ID= "
        .BYTE   EOF
        .TEXT   "    THE JUNIOR PROMOTING CY (W&J)"
        .BYTE   EOF
        .TEXT   "PAGE "
        .BYTE   EOF
        .BYTE   $10
        .TEXT   "    SYMBOL TABLE "
        .BYTE   EOF
        .TEXT   " ID="
        .BYTE   EOF
        .BYTE   $10
        .TEXT   "NEW?"
        .BYTE   EOF
        .TEXT   "CLEAR "
        .BYTE   EOF
;
;        .byte CR
;        .text "PASS 1"
;        .text @
;        .byte CR
;        .text "PASS 2"
;        .byte CR
;        .text "PRINT? "
;        .text @
;        .byte CR
;        .text "SAVE ID= "
;        .text @
;        .text "    MICRO-WARE ASSEMBLER 65XX-1.0 PAGE "
;        .text @
;        .byte CR
;        .text "    SYMBOL TABLE "
;        .text @
;        .byte CR
;        .text "ID="
;        .text @
;        .byte CR
;        .text "NEW?"
;        .text @
;        .byte CR
;        .text "CLEAR"
;        .text @
;
; ****************************
; * MICRO-ADE Disassembler*(C)*
; ****************************
;
DSMBLR  JSR     CRLF         ; CRLF
        LDA     PCHI
        LDX     PCLO
        JSR     HEXAX        ; print PC
;
        LDX     #$00
        LDA     (PCLO,X)     ; get OP
        TAY
        LSR     A
        BCC     EVEN
        LSR     A
        BCS     ERRZ
        CMP     #$22         ; hash mode
        BEQ     ERRZ
        AND     #$07         ; table index
        ORA     #$80
EVEN    LSR     A
        TAX
        LDA     MODE,X
;
        BCS     RIGHT
        LSR     A
        LSR     A
        LSR     A
        LSR     A            ; decode addres mode index
RIGHT   AND     #$0F
        BNE     GETFMT
ERRZ    LDA     #$04
        LDY     #$80         ; (error)
GETFMT  TAX
        STA     INDX
;
        STY     OP
        DEX
        JSR     TTWO
        JSR     ADJLTH       ; obtain length
;
        TYA
        AND     #$8F
        TAX
        TYA
        LDY     #$00         ; format mnemonic table index
        STY     AX
        LSR     A
        ROL     AX
        LSR     A
        ROL     AX
        LSR     A
        ROL     AX
        BEQ     ZUT
        LSR     A
        LDY     #$20
        CPX     #$8A
        BEQ     Y
        LSR     A
        LSR     ARGIN
        LDX     ARGIN
        LDY     TABL,X
Y       AND     #$07

ZUT     STY     AX
        ORA     AX
        STA     AX
        LDY     #$00
        JSR     OUTSP

LOOPD   LDA     (PCLO),Y
        JSR     HEXOUT       ; print opcode
        LDX     #$01
LPX     JSR     OUTSPX
        CPY     LENGTH
        INY
        BCC     LOOPD
;
        LDX     #03
        CPY     #04
        BCC     LPX
        LDX     PCLO         ; print label
        LDY     PCHI
        LDA     #$06
        STA     SPCNT
        JSR     PSYMXY
;
        LDY     AX
        LDA     MNL,Y
        STA     AX
        LSR     A            ; print mnemonic
        LSR     A
        JSR     ZUTP
        LDA     MNR,Y
        ROL     A
        ROL     AX
        ROL     A
        ROL     AX
        ROL     A
        ROL     AX
        LDA     AX
        JSR     ZUTP
        LDA     MNR,Y
        JSR     ZUTP
;
        LDX     INDX         ; print address mode
        LDA     TABLL-1,X
        JSR     OUTCH
        LDA     TABLR-1,X
        JSR     OUTCH
        JSR     OUTSP
        LDX     LENGTH
        DEX
        BMI     NONE
        BNE     TWZ
;
        LDY     #$01
        LDA     OP
        AND     #$1F
        CMP     #$10
        BNE     ZTREL
;
        LDA     (PCLO),Y
        PHA
        SEC
        ADC     #$01
        ADC     PCLO
        TAX
        LDA     PCHI
        ADC     #$00
        TAY
        PLA
        BPL     ZNE
        DEY
        JMP     ZNE
;
ZTREL   LDA     (PCLO),Y
        TAX
        DEY
        BEQ     ZNE
;
TWZ     LDY     #$01
        LDA     (PCLO),Y
        TAX
        INY
        LDA     (PCLO),Y
        TAY
;
ZNE     LDA     #$00
        STA     SPCNT        ; print argument
        JSR     PSYMXY
NONE    JSR     PCADJ
        RTS
;
; routine to print X spaces
;
OUTSPX  JSR     OUTSP
        DEX
        BNE     OUTSPX
        RTS
;
ZUTP    AND     #$1F
        ORA     #$40
        JMP     OUTCH
;
; Print symbol of $XY
;
PSYMXY  STX     XCLO
        STY     XCHI
        JSR     SETSY
;
SRCH    LDY     #$04
        LDA     (SLO),Y
        CMP     XCLO
        BNE     INC          ; search table
        INY
        LDA     (SLO),Y
        CMP     $2A
        BNE     INC
        JMP     DPSYM        ; print table
;
INC     JSR     DADS
        BCC     SRCH
;
        LDY     SPCNT
        BNE     BLNK         ; no symbol in table, use $XY
        LDA     #'$'
        JSR     OUTCH
        LDA     XCHI
        LDX     XCLO
        JSR     HEXAX
        JSR     OUTSP
;
BLNK    JSR     OUTSP
        DEY                  ; fill blanks
        BPL     BLNK
        RTS
;
; Filler? Contents of memory at merge objects?
; Unused but present in dump, kept here to let the binary be byte correct
;
        .BYTE   $26
        .BYTE   $FF
        .BYTE   $E3          ;11100011
        .BYTE   $FF          ;11111111
        .BYTE   $EB          ;11101011
;
; *****************************
; * Input and Output Routines *
; * For the MCRO-ADE system   *
; *****************************
; IO org $2DC5 77.06.24
;

NOUT    LDA     NHI          ; Get HI N
        LDX     NLO          ; get Lo N .. print them
;
; sub to print 2 hex bytes
; first byte in A, second byte in X
;
HEXAX   JSR     HEXOUT       ; print accumulator
        TXA                  ; get byte in X .. print it
;
; subroutine to print 2 hex bytes
;
HEXOUT  PHA                  ; save input
        LSR     A            ; get upper nybble
        LSR     A
        LSR     A
        LSR     A
        JSR     HEX          ; print upper nybble
        PLA                  ; get input back
        AND     #$0F         ; get lower nybble
;
; subroutine to print 1 hex byte in A
;
HEX     CMP     #$0A         ; letter or number
        CLC                  ; calculate ASCII
        BMI     HEXA         ; if it is a number
        ADC     #$07         ; add 7 to letter
HEXA    ADC     #$30         ; add 30 to both
        BNE     OUTCH        ; then print it
;
; Subroutine to print a backspace
; if your terminal can't change to 5F to another character
; another character to indicate deletes
;
BACKSP  LDA     #BS          ; backspace character
        BNE     OUTCH        ; print it
;
; subroutine to print carriage return and linefeed
;
CRLF    LDA     #CR          ; get CR character
        BNE     OUTCH        ; and print it
;
; subroutine to print 2 hex bytes followed by a space
;
HEXSP   JSR     HEXAX        ; print 2 hex bytes
;
; subroutine to print a space
;
OUTSP   LDA     #$20         ; load space in A
;
; subroutine to print an ASCII character in A
;
OUTCH   STY     YTMP         ; hide Y
        STX     XTMP         ; and X
        CMP     #CR          ; is this a CR?
        BNE     NOCR         ; skip LF
;
        LDX     PMODE        ; check pagemode flag
        BNE     NOPG         ; skip if not on
        INC     COUNTL       ; add 1 to lines printed
        BNE     NOPG         ; skip if not end of screen
;
        JSR     INCH
        CMP     #ESC         ; was escape key entered?
        BNE     ON           ; if not continue in page mode
        LDA     #$FF
        STA     PMODE        ; turn off pagemode
;
ON      LDX     SCRLEN       ; reset linecounter to - screen length
        STX     COUNTL
;
NOPG    LDA     #CR          ; print CR
        JSR     CRPAD        ; with 3 nulls
        LDA     #LF          ; print linefeed
NOCR    JSR     OUTPUT       ; so print it
;
; routine to test for break during I/O
;
;
; break: terminal break vector BRKT to warm start
;
BRKTST  LDA     #MAWS/256    ; BRKT to warm start
        STA     BRKT+1
        LDA     #MAWS&$FF
        STA     BRKT
BRKRET  LDX     XTMP         ; seek hidden X and Y
        LDY     YTMP
        RTS
        NOP
        NOP
        NOP
;
; routine to input an ASCII character
; returns it in accumulator
;
INCH    STX     XTMP         ; hide X and Y
        STY     YTMP
        JSR     INPUT        ; call user input routine
        AND     #$7F         ; strip parity bit
        CMP     #CR          ; was input a Return?
        BNE     NOCRIN       ; if not its OK
        LDA     #LF          ; print LF with CR input
        JSR     OUTPUT       ; skip this of AUTO LF on terminal
        LDA     #CR          ; replace CR for RTS
NOCRIN  BNE     BRKRET       ; return, no break test
;
; subroutine to fill buffer from keyboard input
;
BUFIN   LDY     #$00         ; reset buffer counter
INB     JSR     INCH         ; get character input
        JMP     DELKEY       ; BS or DEL?
        NOP
DELCH   JSR     BACKSP       ; print a backspace
BSCH    DEY                  ; backup in buffer
        BPL     INB          ; and get it right this time
        BRK                  ; error, backed up too far!
;
ONIN    CMP     #BSL         ; backslash will delete whole line
        BNE     OKB
        JSR     CRLF         ; print CRLF
        JMP     BUFIN        ; and start all over
;
OKB     CMP     #CTRLE       ; was it CTRL-E?
        BEQ     OVR          ; yes goto OVR function
        STA     BUFFER,Y     ; just an ordinary character to RETPC
        CMP     #CR          ; was this the end?
        BEQ     ENDBU        ; yes so get out of here
        INY                  ; increment pointer
        CPY     #$3A         ; allow only 58 cars + 6 prompt = 64
        BMI     INB          ; still some room for more
        LDA     #CR          ; force CR to end of line
        BNE     OKB          ; print it and put in buffer
ENDBU   RTS                  ; all done
;
OVR     JSR     BACKSP       ; cancel the CTL character (this may be
                             ; necessary on some terminals)
OVX     LDA     BUFFER,Y     ; get character in buffer
        CMP     #CR          ; is it the end?
        BEQ     INB          ; if so get new addition
        JSR     OUTCH        ; show what it is
        INY                  ; on to next character
        CPY     #$3A         ; but don't get carried ways! BUF max 64
        BNE     OVX          ; keep going
        BEQ     INB          ; let him fix it up
;
; subroutine to print the buffer
;
PRBUF   LDY     #$00         ; reset the pointer
PRNTB   LDA     BUFFER,Y     ; get a character
        PHA                  ; hide it temporarily
        JSR     OUTCH        ; print it
        PLA                  ; seek it back
        INY                  ; point to next character
        CMP     #CR          ; was that the end of the buffer
        BNE     PRNTB        ; no there must be more
        RTS                  ; yes so return
;
;      ************************
; **** User specified addresses *****
;      ************************
;
PACKT   JMP     TPACK        ; pack ASCII in byte
READ    JMP     CREAD        ; Cassette read routine
WRITE   JMP     CWRITE       ; Cassette write routine
;
; I/O hooks: INPUT = keyboard, OUTPUT = terminal/printer output
;
INPUT   JMP     KEYIN        ; keyboard input routine
OUTPUT  JMP     COUTPT       ; Junior OUTCH
SOURCM  .BYTE   $43          ; SOURCF -1
SOURCE  .BYTE   $44          ; SOURCF area of memory starts here
SOURCF  .BYTE   $5C          ; and ends just below here
SYMBOL  .BYTE   $40          ; Symbol table starts here
ENDSYM
SYMF    .BYTE   $44          ; and just below here
OBJECT  .BYTE   $5E          ; The object will be assembled to here
XREF    .BYTE   $5C          ; XREF table starts here
XREFF   .BYTE   $5E          ; and ends just below here
        NOP
ERID    JSR     HEXOSP       ; print wrong ID
CREAD   JMP     CRDON        ; turn on cassette #1
CREAD2  JSR     LEDSET       ; setup LED display with ID
        NOP
        NOP
        NOP
        LDA     #$7F         ; tape output port
        STA     PBDD
SYNCA   CLD                  ; set up VEB to save data
        JSR     VEBSET
        NOP
        JSR     TVBRTS       ; keep address
        LDA     #$33         ; turn on input port from cassette
        STA     PBD
SYNC    JSR     RDBIT       ; read a bit
        ROR     TMP          ; shift into TMP
        NOP
        NOP
        LDA     TMP
        STA     PAD         ; display it on LED
;
TST     CMP     #$16         ; is it a sync character?
        BNE     SYNC         ; if not keep trying
;
        JSR     TRDCHT       ; in sync, read a character
        STA     PAD         ; display it on LED
        CMP     #$2A         ; is it the start of data?
        BNE     TST          ; if not loop again
;
        JSR     RDID         ; read the tape ID, ID 00 = any
        NOP
        NOP
        BNE     ERID         ; print it if wrong
        JSR     TRDBYT
        JSR     TCHKT
        NOP                  ; start address from tape is ignored
        NOP
        NOP
        JSR     TRDBYT
        JSR     TCHKT
        NOP
        NOP
        NOP
;
LOADIT  LDX     #$02         ; start to laod data as
READIT  JSR     TRDCHT
        CMP     #$2F         ; end of data symbol
        BEQ     ENDRD        ; so wind it up
;
        JSR     PACKT        ; pack the ASCII into hex
        BNE     SYNCA        ; error in character read
        DEX                  ; count to two
        BNE     READIT       ; read second half
;
        JSR     TCHKT        ; include in checksum
        JSR     VEB         ; RETPC via VEB
        JSR     TINCVB       ; increment RETPC address
        JMP     LEDOUT       ; show ID on LED, load next byte
ENDRD   JSR     TRDBYT
        CMP     CHKL
        BNE     SYNCA        ; and start over if wrong
        JSR     TRDBYT
        CMP     CHKH
        BNE     SYNCA
        JMP     CRDOFF       ; turn off cassette #1
CRDND   JSR     NUMALL       ; renumber lines
        NOP
        NOP
        JMP     TINIT        ; reset ports
CWRITE  JMP     CWRON        ; turn on cassette #2
CWRIT2  LDA     PBDD        ; PB7 output for tape
        ORA     #$80
        STA     PBDD
        NOP
        NOP
        LDA     #$AD         ; setup VEB for save
        STA     VEB
        JSR     TINTVB
        LDA     #$47         ; flag for PBD later
        STA     GANG
;
        LDX     #$F0         ; send 240 sync pulses (optimal recorder start/stop time)
;
        LDA     #$16         ; sync character
        JSR     HIC          ; output X times
;
        LDA     #$2A         ; send start of data character
        JSR     OUTCHT       ;
;
        LDA     ID           ; get ID
        JSR     OUTBT        ; and send as byte
;
        LDA     SALX         ; send execution address
        JSR     OUTBTC       ; with checksum calculation
        LDA     SAHX         ; hi part too
        JSR     OUTBTC
;
DUMPTA  JSR     VEB
        JSR     OUTBTC       ; send and checksum it
        JSR     TINCVB
        LDA     VEB+1
        CMP     EA
        LDA     VEB+2
        SBC     EA+1
        BCC     DUMPTA       ; again if not end
;
        LDA     #$2F         ; end end of data character
        JSR     OUTCHT       ; as char
;
        LDA     CHKL
        JSR     OUTBT
        LDA     CHKH
        JSR     OUTBT
        LDX     #$02         ; send 2 EOT characters
        LDA     #$04
        JSR     HIC
;
        JMP     CWROFF       ; turn off cassette #2
CWREND  NOP
        NOP
        NOP
        NOP
        NOP
        RTS
        NOP
        NOP
;
; subroutine to send X characters to tape
;
HIC     STX     TIC
HICA    PHA
        JSR     OUTCHT       ; send the character
        PLA                  ; and get it back
        DEC     TIC          ; to send again
        BNE     HICA         ; until count = 0
        RTS
;
OUTBTC  JSR     TCHKT
;
; subroutine to send byte as two ASCII chars
;
OUTBT   PHA                  ; save byte
        LSR     A            ; get upper nybble
        LSR     A
        LSR     A
        LSR     A
        JSR     HEXT         ; and send it
        PLA                  ; return byte and sent lower nybble
;
;  subroutine to send one HEX char as ASCII
;
HEXT    AND     #$0F         ; cleanup data (lower nybble)
        CMP     #$0A         ; change to ASCII
        CLC
        BMI     HEXAT
        ADC     #$07         ; 37 to A..F
HEXAT   ADC     #$30         ; 30 to 0..9
;
; subroutine to send one 8 bit byte
;
OUTCHT  LDY     #$08         ; eight bit count
        STY     COUNT
TRY     LDY     #$02         ; start at 3600 Hz
        STY     TRIB         ;
ZON     LDX     NPUL,Y       ; number if half cycles
        PHA                  ; save char
ZONA    BIT     TIMST
        BPL     ZONA         ; in tight loop
;
        LDA     TIMG,Y       ; setup timer
        STA     TIMER
;
        LDA     GANG         ;
        EOR     #$80
        STA     PBD
;
        STA     GANG         ; save state
        DEX                  ; done all cycles?
        BNE     ZONA
;
        PLA                  ; retrieve byte
        DEC     TRIB         ; one more gone
        BEQ     SETZ         ; the last one too
        BMI     ROUT         ; even the last one went
;
        LSR     A            ; another bit to the carry
        BCC     ZON          ; if it is not set
SETZ    LDY     #$00         ; switch to 2400 Hz
        BEQ     ZON          ; always
;
ROUT    DEC     COUNT        ; one bit sent
        BNE     TRY          ; but more to go
        RTS                  ; All over, go home
;
; Timing table
;
NPUL    .BYTE   $02          ;00000010
TIMG    .BYTE   $C3          ;11000011
        .BYTE   $03          ;00000011
        .BYTE   $7E
; If your recorder cannot handle this speed
; you can slow down by changing NPUL and NPUL2
; to one of the following        03       04
;                                06       09
; This is the KIM ROM speed      0C       12
;
        .ORG    $3000
;
; ***********************************
; * MICRO-ADE 8K extensions $3000   *
; ***********************************
;
; keyboard input with CTRL-C (end of text input)
; and CTRL-U (delete line) translation
;
KEYIN   JSR     CINPUT       ; Junior GETCH
        CMP     #CTRLC       ; CTRL-C
        BNE     KEYIN1
        LDA     #EOF         ; becomes EOF
KEYIN1  CMP     #CTRLU       ; CTRL-U
        BNE     KEYIN2
        LDA     #BSL         ; becomes backslash
KEYIN2  RTS
;
; assembler print line: value for * (equate) lines
;
PRTPC   LDA     OP           ; * operation?
        CMP     #$FA
        BEQ     PRTPC1
        LDA     PCHI         ; no, print PC
        JSR     HEXR
        JMP     PRTPC2
PRTPC1  LDY     #$08         ; print value instead of PC
PRTPC3  JSR     OUTSPA
        DEY
        BNE     PRTPC3
        LDA     OP+1
        JSR     HEXR
        JSR     OUTSPA
        LDA     OP+2
        JSR     HEXR
        JSR     OUTSPA
        JMP     PRBUFA
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
;
; init port B of the Junior 6532: PB5, PB6 outputs (cassette motors)
;
PIAINI  LDA     #$60         ; PB5, PB6 output
        ORA     PBDD
        STA     PBDD
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        JMP     PIARET
;
; cassette motor control with startup delay
;
CWRON   LDA     #$DF         ; turn on cassette PB5 (write)
        AND     PBD
        STA     PBD
        JSR     DELAY        ; wait until up to speed
        JMP     CWRIT2
CWROFF  JSR     DELAY        ; wait for last bits
        LDA     #$20         ; turn off cassette PB5
        ORA     PBD
        STA     PBD
        JMP     CWREND
CRDON   LDA     #$DF         ; turn on cassette PB5 (read)
        AND     PBD
        STA     PBD
        JMP     CREAD2
CRDOFF  LDA     #EOF         ; turn off cassette PB6
        ORA     PBD
        STA     PBD
        JMP     CRDND
;
; delay, about 1 second
;
DELAY   PHA
        TXA
        PHA
        TYA
        PHA
        LDA     #$04
DELAY1  LDY     #$00
DELAY2  LDX     #$00
DELAY3  DEX
        BNE     DELAY3
        DEY
        BNE     DELAY2
        SEC
        SBC     #$01
        BNE     DELAY1
        PLA
        TAY
        PLA
        TAX
        PLA
        RTS
;
; N command: number all lines in increments of 10
;
NUMALL  JSR     RESB
NUMALL1 JSR     LOAD         ; check for end
        BMI     NUMALL2
        CMP     #EOF
        BEQ     NUMALL2
        CMP     #CR
        BNE     NUMALL1
        JSR     NADJ         ; Store N, N + 10
        JSR     STORN
        JMP     NUMALL1
NUMALL2 RTS
;
; G and R: ID and load address
;
GETID1  LDA     LOPAR        ; ID = LOPAR
        STA     ID
SETLAD  LDA     #$00         ; load address = SOURCE
        STA     VEB+1
        LDA     SOURCE
        STA     VEB+2
        RTS
GETNXT  INC     ID           ; next ID
        LDA     LOPAR+1      ; more files?
        CMP     ID
        BCS     GETNXT1
        CLC
        RTS
GETNXT1 SEC                  ; load next file over the
        LDA     VEB+1
        SBC     #$0A         ; end of file marker
        STA     VEB+1
        LDA     VEB+2
        SBC     #$00
        STA     VEB+2
        SEC
        RTS
RDSRC   JSR     SETLAD       ; set load address and read
        JMP     READ
        NOP
        NOP
;
; L and LT command, list with or without line numbers
;
LISTT   LDA     PRFLAG       ; list without numbers active?
        CMP     #'T'
        BEQ     LISTT1
        LDA     BUFFER+1     ; LT?
        CMP     #'T'
        BEQ     LISTT2
LISTT1  JSR     LIST
        RTS
LISTT2  STA     PRFLAG       ; set T flag
        BEQ     LISTT1
;
; print line number unless LT
;
LSTNUM  LDA     PRFLAG
        CMP     #'T'
        BEQ     LSTNUM1
        JSR     NOUT
        JMP     LSTCOL
LSTNUM1 LDX     #$06         ; print 6 spaces instead
LSTNUM2 JSR     OUTSP
        DEX
        BNE     LSTNUM2
        JMP     LSTTXT
        NOP
        NOP
        NOP
        NOP
;
; print N and CRLF
;
NOUTCR  JSR     NOUT
        JSR     CRLF
        RTS
;
; clear old parameters, check for V command
;
CLRPAR  LDA     #$00
        LDX     #$06
CLRPAR1 STA     HI,X
        DEX
        BNE     CLRPAR1
        STA     CTR
        LDA     BUFFER
        CMP     #'V'
        RTS
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
;
; V command: parse :XY::AB:, any character as delimiter
;
VPARSE  LDX     #$00
VPARS1  INX                  ; skip blanks
        CPX     #$40
        BNE     VPARS2
VERR    BRK                  ; error in V command
VPARS2  LDA     BUFFER,X
        CMP     #' '
        BEQ     VPARS1
        CMP     #CR
        BEQ     VERR
        STA     VDELIM       ; save delimiter
        LDY     #$00
VOLDS   INX
        CPX     #$40
        BEQ     VERR
        LDA     BUFFER,X
        CMP     VDELIM
        BEQ     VOLDE
        CMP     #CR
        BEQ     VERR
        STA     VOLD,Y       ; store old string
        INY
        BNE     VOLDS
VOLDE   LDA     #$00         ; end old string
        JMP     VPAR2
VDEAD   STY     VOLEN        ; (not reached)
VPAR3   INX                  ; find delimiter of new string
        CPX     #$40
        BEQ     VERR
        LDA     BUFFER,X
        CMP     #CR
        BEQ     VERR
        CMP     VDELIM
        BNE     VPAR3
        LDY     #$00
VNEWS   INX
        CPX     #$40
        BEQ     VERR
        LDA     BUFFER,X
        CMP     VDELIM
        BEQ     VNEWE
        CMP     #CR
        BEQ     VERR
        STA     VNEW,Y       ; store new string
        INY
        BNE     VNEWS
VNEWE   LDA     #$00         ; end new string
        STA     VNEW,Y
        STY     VNLEN        ; length new string
VCHK    LDA     VOLD         ; old string empty?
        BEQ     VERR
        LDY     #$FF
VCHK1   INY                  ; strings the same?
        LDA     VOLD,Y
        BEQ     VCHK2
        CMP     VNEW,Y
        BEQ     VCHK1
        BNE     VCHK2
        BRK                  ; yes, error
VCHK2   SEC                  ; difference in length
        LDA     VNLEN
        SBC     VOLEN
        STA     VDIFF
        JSR     FNDND        ; find end of file
        LDA     BLO
        STA     VENDL
        LDA     BHI
        STA     VENDH
        JSR     RESB         ; start of file
        JSR     LOAD
VLINE   JSR     LOAD         ; get line number
        STA     HIPAR
        STA     HIPAR+1
        JSR     LOAD
        STA     LOPAR
        STA     LOPAR+1
        JMP     VNEXT        ; look in line
VLINE2  CMP     #EOF         ; end of file?
        BEQ     VLINE21
        JSR     VKCHK        ; within line boundaries?
        BCC     VLINE
        JSR     VREPL        ; replace string
        LDA     BLO
        PHA
        LDA     BHI
        PHA
        JSR     LIST         ; list changed line
        PLA
        TAY
        CLC                  ; skip new string
        PLA
        ADC     VNLEN
        STA     BLO
        TYA
        ADC     #$00
        STA     BHI
        JMP     VSKIP
VLINE21 RTS
;
; replace old string by new string
;
VREPL   JSR     VSHIFT       ; make room
        LDY     #$00
VREPL1  LDA     VNEW,Y       ; copy new string
        BEQ     VREPL2
        STA     (BLO),Y
        INY
        BNE     VREPL1
VREPL2  RTS
;
; find old string in line, carry set if found
;
VFIND   LDY     #$00
VFIND1  LDA     VOLD,Y
        BEQ     VFIND3
        CMP     (BLO),Y
        BNE     VFIND2
        INY
        BNE     VFIND1
VFIND2  JSR     LOAD         ; try next position
        CMP     #CR
        BNE     VFIND
        CLC                  ; not in this line
        RTS
VFIND3  SEC
        RTS
;
; shift rest of file VDIFF bytes
;
VSHIFT  LDA     VDIFF
        BNE     VSHIFT1
        RTS
VSHIFT1 STA     VCNT
        LDA     BLO
        PHA
        LDA     BHI
        PHA
        LDA     VENDL
        PHA
        LDA     VENDH
        PHA
        LDA     VDIFF
        BMI     VSHIFT3      ; shorter or longer?
        LDA     BLO
        LDX     VENDL
        STX     BLO
        STA     VENDL
        LDA     BHI
        LDX     VENDH
        STX     BHI
        STA     VENDH
        LDY     VCNT
        LDX     #$00
VSHIFT2 LDA     (BLO,X)      ; longer: move up from end
        STA     (BLO),Y
        JSR     DECBUF
        LDA     BLO
        CMP     VENDL
        BNE     VSHIFT2
        LDA     BHI
        CMP     VENDH
        BNE     VSHIFT2
        BEQ     VSHIFT5
VSHIFT3 LDA     VDIFF        ; shorter: move down
        EOR     #$FF
        CLC
        ADC     #$01
        STA     VCNT
        TAY
        LDX     #$00
VSHIFT4 LDA     (BLO),Y
        STA     (BLO,X)
        JSR     INCBUF
        LDA     BLO
        CMP     VENDL
        BNE     VSHIFT4
        LDA     BHI
        CMP     VENDH
        BNE     VSHIFT4
VSHIFT5 PLA                  ; adjust end of file
        STA     VENDH
        PLA
        STA     VENDL
        PLA
        STA     BHI
        PLA
        STA     BLO
        LDA     VDIFF
        BMI     VSHIFT6
        CLC
        LDA     VENDL
        ADC     VCNT
        STA     VENDL
        LDA     VENDH
        ADC     #$00
        STA     VENDH
        RTS
VSHIFT6 SEC
        LDA     VENDL
        SBC     VCNT
        STA     VENDL
        LDA     VENDH
        SBC     #$00
        STA     VENDH
        RTS
        NOP
        NOP
        NOP
        NOP
        NOP
;
; A command: find end, number lines if not yet done
;
ADDEND  JSR     FNDND
        LDA     NLO          ; N = 0?
        ORA     NHI
        BNE     ADDEND1
        JSR     NUMALL
        JSR     FNDND
ADDEND1 RTS
;
; H command: extend file with next file(s) from tape
;
HCMD    JSR     FNDND
HCMD1   JSR     DECBUF       ; back to last line
        JSR     NOEND
        CMP     #CR
        BNE     HCMD1
        LDA     BLO          ; load address
        STA     VEB+1
        LDA     BHI
        STA     VEB+2
        LDA     LOPAR        ; ID = LOPAR
        STA     ID
        JMP     GETRD
        NOP
        NOP
;
; read ID from tape, ID 00 loads any file
;
RDID    JSR     TRDBYT
        CMP     ID           ; right ID?
        BEQ     RDID1
        TAY
        LDA     ID           ; ID 00?
        BEQ     RDID1
        TYA
RDID1   RTS
        NOP
        NOP
;
; V command, next line
;
VNEXT   JSR     LOAD
VNEXT1  CMP     #CR
        BNE     VNEXT2
        JMP     VLINE
VNEXT2  JMP     VLINE2
        NOP
        NOP
        NOP
;
; relative branch wrapping around $FFFF/$0000
;
RELCHK  LDA     OP+2
        EOR     #$FF
        ORA     PCHI
        BEQ     RELCHK1
        LDA     PCHI
        EOR     #$FF
        ORA     OP+2
        BEQ     RELCHK1
        PLA                  ; normal case
        SEC
        SBC     PCLO
        JMP     RELAD1
RELCHK1 INC     OP+2         ; wrap around
        INC     PCHI
        PLA
        SEC
        SBC     PCLO
        STA     OP+1
        LDA     OP+2
        SBC     PCHI
        DEC     OP+2
        DEC     PCHI
        JMP     RELAD2
        NOP
        NOP
        NOP
        NOP
;
; check address mode against instruction
;
ADMCHK  JSR     MODCHK
        JSR     RELAD
        RTS
        NOP
        NOP
        NOP
MODCHK  LDA     OP           ; BRK?
        BEQ     MODCHK2
        CMP     #$80         ; comment line?
        BEQ     MODCHK3
        CMP     #$40         ; RTI
        BEQ     MODCHK2
        CMP     #$60         ; RTS
        BEQ     MODCHK2
        CMP     #$DA         ; = pseudo op
        BEQ     MODCHK1
        CMP     #$FA         ; * operation
        BEQ     MODCHK1
        AND     #$0F         ; implied instructions
        CMP     #BS          ; single byte instructions
        BEQ     MODCHK2
        CMP     #LF
        BEQ     MODCHK2
MODCHK1 LDA     ARGIN        ; argument needed
        CMP     #' '
        BNE     MODCHK3
        BRK                  ; error, argument missing
MODCHK2 LDA     ARGIN        ; no argument allowed
        CMP     #' '
        BEQ     MODCHK3
        BRK                  ; error, argument not allowed
MODCHK3 RTS
        NOP
        NOP
        NOP
        NOP
        NOP
VSKIP   JSR     NOEND
        JMP     VNEXT1
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
;
; assembler start: reset symbol table and XREF
;
ASMINI  LDY     #$00
        STY     XRFLG
        STY     ELO
        STY     XRNUMH
        STY     XRNUML
        STY     XRPL
        LDA     XREF         ; XREF pointer = XREF start
        STA     XRPH
        JMP     ASMBL2
;
; print prompt . when assembling
;
ASMINP  LDA     PASS
        BNE     ASMINP1
        LDA     PRFLAG
        BEQ     ASMINP1
        LDA     #'.'
        JSR     OUTCH
ASMINP1 JSR     BUFIN
        RTS
;
; GETARG, keep XREF pointer
;
GETAR8  JSR     XRSAVE
        JSR     GETARG
        JSR     XRREST
XRSAVE  PHA
        LDA     XRPL
        STA     XRSAV
        LDA     XRPH
        STA     XRSAV+1
        LDA     XRENDL
        STA     XRSAV+2
        LDA     XRENDH
        STA     XRSAV+3
        PLA
        RTS
XRREST  PHA
        LDA     XRSAV+3
        STA     XRENDH
        LDA     XRSAV+2
        STA     XRENDL
        LDA     XRSAV+1
        STA     XRPH
        LDA     XRSAV
        STA     XRPL
        PLA
        RTS
;
; 3 x CRLF when print on
;
CR3NP   LDA     PRFLAG
        BNE     CR3NP1
        JSR     CR3
CR3NP1  RTS
;
; print CR followed by 3 nulls
;
CRPAD   JSR     OUTPUT
        LDA     #$03
        STA     XRSAV
CRPAD1  LDA     #$00
        JSR     OUTPUT
        DEC     XRSAV
        BNE     CRPAD1
        RTS
;
; store symbol number in symbol table and XREF
;
XRSYM   LDX     #$00
        STA     (ELO),Y
        INY
        LDA     XRNUMH
        STA     (ELO),Y
        ORA     #$80         ; mark definition
        STA     (XRPL,X)
        JSR     XRINC
        INY
        LDA     XRNUML
        STA     (ELO),Y
        STA     (XRPL,X)
        JSR     XRSTOR
        CLC                  ; next symbol number
        LDA     XRNUML
        ADC     #$01
        STA     XRNUML
        LDA     XRNUMH
        ADC     #$00
        STA     XRNUMH
        LDX     #$02
        JMP     ADTAB2
;
; store ID and line number in XREF entry
;
XRSTOR  JSR     XRINC
        LDA     ID
        STA     (XRPL,X)
        JSR     XRINC
        LDA     NHI
        STA     (XRPL,X)
        JSR     XRINC
        LDA     NLO
        STA     (XRPL,X)
        JSR     XRINC
        LDA     XRPL
        STA     XRENDL
        LDA     XRPH
        STA     XRENDH
        RTS
;
; increment XREF pointer, stop at end of table
;
XRINC   INC     XRPL
        BNE     XRINC1
        INC     XRPH
        LDA     XRPH
        CMP     XREFF        ; end of XREF table?
        BNE     XRINC1
        DEC     XRPL
        DEC     XRPH
XRINC1  RTS
;
; reference to symbol in XREF
;
XRREF   LDA     XRFLG        ; XREF wanted?
        BNE     XRREF2
        LDX     #$00
        INY
        LDA     (SLO),Y
        STA     (XRPL,X)
        JSR     XRINC
        INY
        LDA     (SLO),Y
        STA     (XRPL,X)
        JSR     XRSTOR
XRREF2  LDY     YCOM
        JMP     LOHI
XRDEAD  JMP     OKSA2        ; (not reached)
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
;
; P command: toggle page mode, show status
;
PCMD    LDA     PMODE
        EOR     #$FF
        STA     PMODE
        LDA     SCRLEN       ; reset counter
        STA     COUNTL
        LDX     #$00
PCMD1   LDA     PMMSG,X      ; print PMODE = O
        JSR     OUTCH
        INX
        CPX     #$09
        BNE     PCMD1
        LDA     PMODE
        BNE     PCMD2
        LDA     #'N'         ; N
        BNE     PCMD3
PCMD2   LDA     #'F'         ; FF
        JSR     OUTCH
        LDA     #'F'
PCMD3   JSR     OUTCH
        RTS
PMMSG   .TEXT   "PMODE = O"
;
; new page on printer: form feed or fill page
;
FFEED   LDA     CLRSCR       ; clear screen mode?
        BEQ     FFEED2
        JSR     CRLF
        LDA     #FORMF       ; form feed
        JSR     OUTCHA
        JSR     WAIT
FFEED1  RTS
FFEED2  INC     PGN          ; fill page with CRLF
        BPL     FFEED1
        JSR     CRLF
        JMP     FFEED2
;
; assembler error: print error, keep instruction length
;
; for errors <A8> and <F6>
;
ERRA    PHA                  ; save error code
        JSR     ERRPRT
        JMP     ERRA2
CLROP   PLA                  ; error code
        CMP     #$A8         ; <A8> undefined symbol
        BEQ     CLROP1
        CMP     #$F6         ; <F6> range error
        BEQ     CLROP1
        LDA     #$02         ; others: 3 byte instruction
        STA     LENGTH
CLROP1  JMP     CLROP2
;
; BS ($08) and DEL ($7F) in buffer input
;
DELKEY  CMP     #$5F         ; BS?
        BEQ     DELKEY1
        CMP     #DEL         ; DEL?
        BEQ     DELKEY2
        JMP     ONIN
DELKEY1 JMP     BSCH         ; BS, terminal moved cursor
DELKEY2 JMP     DELCH        ; DEL, print backspace
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP
;
; print page header with date
;
HEADER  LDA     PRFLAG       ; print on?
        BNE     HEADER5
        LDY     #$23         ; header text
HEADER1 LDA     MESSG,Y
        CMP     #EOF
        BEQ     HEADER2
        JSR     OUTCH
        INY
        BNE     HEADER1
HEADER2 JSR     OUTSP
        JSR     OUTSP
        LDX     #$00         ; date
HEADER3 LDA     DATE,X
        JSR     OUTCH
        INX
        CPX     #$06
        BNE     HEADER3
        JSR     OUTSP
        JSR     OUTSP
HEADER4 INY
        LDA     MESSG,Y
        CMP     #EOF
        BEQ     HEADER5
        JSR     OUTCH
        JMP     HEADER4
HEADER5 LDA     #$00
        RTS
;
; T command with T1..T5
;
TCMD    LDX     LOPAR
        CPX     #$02
        BEQ     TCMD1        ; T2
        CPX     #$03         ; T3
        BNE     TCMD3
TCMD1   JSR     SYMHDR
        LDX     LOPAR
        CPX     #$02
        BEQ     TCMD2
        LDA     LOPAR+1      ; set ELO, EHI
        STA     ELO
        LDA     HIPAR+1
        STA     EHI
        JSR     CRLF
        LDX     #$02
        STX     LOPAR
        BNE     TCMD1
TCMD2   JMP     RESTRT
TCMD3   LDA     #$00         ; page number 0
        STA     TPAGE
        STA     TLINES
        JSR     SSORT        ; sort symbol table
        LDX     LOPAR
        CPX     #$03         ; T4 or T5?
        BMI     TCMD4
        JSR     XSORT        ; sort XREF
        JSR     XPRINT       ; print with XREF
        JMP     TCMD5
TCMD4   JSR     SPRINT       ; print symbol table
TCMD5   LDA     TLINES
        STA     PGN
        JMP     ASMEND1
;
; sort symbol table, T and T4 alphabetical, T1 and T5 address
;
SSORT   JSR     SETSY
SSORT1  LDA     LOPAR
        LSR     A
        BCS     SSORT3
        LDY     #$00
SSORT2  LDA     (XLO),Y      ; compare for alpha sort
        CMP     (SLO),Y
        BCC     SSORT4
        BNE     SSORT6
        INY
        CPY     #$04
        BNE     SSORT2
        BEQ     SSORT6
SSORT3  LDY     #$04         ; prepare for address sort
        LDA     (XLO),Y
        CMP     (SLO),Y
        INY
        LDA     (XLO),Y
        SBC     (SLO),Y
        BCS     SSORT6
SSORT4  LDY     #$07         ; exchange symbols (8 bytes)
SSORT5  LDA     (SLO),Y
        PHA
        LDA     (XLO),Y
        STA     (SLO),Y
        PLA
        STA     (XLO),Y
        DEY
        BPL     SSORT5
        LDA     #$01
        STA     CNT
SSORT6  JSR     DADS         ; S=S+8
        LDX     #$16
        JSR     DADX         ; X=X+8
        BCC     SSORT1
        LDX     CNT          ; Finished?
        BNE     SSORT
        RTS
;
; sort XREF table on symbol number, ID and line number
;
XSORT   JSR     XRINIT
XSORT1  LDY     #$00
XSORT2  LDA     (XRPL),Y
        CMP     (XP1L),Y
        BCC     XSORT3
        BNE     XSORT5
        INY
        CPY     #$05
        BNE     XSORT2
        BEQ     XSORT5
XSORT3  LDY     #$04         ; exchange entries (5 bytes)
XSORT4  LDA     (XP1L),Y
        PHA
        LDA     (XRPL),Y
        STA     (XP1L),Y
        PLA
        STA     (XRPL),Y
        DEY
        BPL     XSORT4
        LDA     #$01
        STA     CNT
XSORT5  JSR     XRADV
        LDX     #$02
        JSR     XRADVX
        BCC     XSORT1
        LDX     CNT
        BNE     XSORT
        RTS
;
; print symbol table with cross references
;
XPRINT  JSR     SETSY
        JSR     THEAD
XPRINT1 JSR     PRSYM        ; print symbol
        LDY     #$04         ; and value
        LDA     (SLO),Y
        TAX
        INY
        LDA     (SLO),Y
        JSR     HEXAX
        JSR     XRINIT
        INY                  ; symbol number
        LDA     (SLO),Y
        ORA     #$80
        STA     XRNUMH
        INY
        LDA     (SLO),Y
        STA     XRNUML
        JSR     XFIND        ; find definition
        JSR     XPRREF       ; print it
        JSR     XRINIT
        LDA     XRNUMH       ; references
        AND     #$7F
        STA     XRNUMH
        JSR     XFIND
        BEQ     XPRINT2
        JSR     TNEWLN
        JSR     DADS
        BCC     XPRINT1
        BCS     XPRINT7
XPRINT2 LDA     #$FB         ; 4 references a line
        STA     CNT
XPRINT3 INC     CNT
        BMI     XPRINT5
        JSR     TNEWLN
        LDY     #$18         ; indent
XPRINT4 JSR     OUTSP
        DEY
        BNE     XPRINT4
        BEQ     XPRINT2
XPRINT5 JSR     XPRREF
        JSR     XRADV
        BCS     XPRINT6
        JSR     XFIND
        BEQ     XPRINT3
XPRINT6 JSR     TNEWLN
        JSR     DADS
        BCC     XPRINT1
XPRINT7 RTS
;
; find XREF entry with symbol number XRNUMH, XRNUML
;
XFIND   LDY     #$01
        LDA     (XP1L),Y
        CMP     XRNUML
        DEY
        LDA     (XP1L),Y
        SBC     XRNUMH
        BCS     XFIND1
        JSR     XRADV
        BCC     XFIND
        BCS     XFIND2
XFIND1  LDY     #$00
        LDA     XRNUMH
        CMP     (XP1L),Y
        BNE     XFIND2
        LDA     XRNUML
        INY
        CMP     (XP1L),Y
        BNE     XFIND2
        LDA     #$00
        RTS
XFIND2  LDA     #$FF
        RTS
;
; print XREF entry ID-line number
;
XPRREF  JSR     OUTSP
        JSR     OUTSP
        LDY     #$02
        LDA     (XP1L),Y
        JSR     HEXOUT
        LDA     #'-'
        JSR     OUTCH
        INY
        LDA     (XP1L),Y
        PHA
        INY
        LDA     (XP1L),Y
        TAX
        PLA
        JSR     HEXAX
        RTS
;
; print symbol table without XREF
;
SPRINT  JSR     SETSY
        JSR     THEAD
SPRINT1 LDA     #$FB         ; 4 symbols a line
        STA     CNT
SPRINT2 INC     CNT
        BMI     SPRINT3
        JSR     TNEWLN
        JMP     SPRINT1
SPRINT3 JSR     PRSYM
        LDY     #$04
        LDA     (SLO),Y
        TAX
        INY
        LDA     (SLO),Y
        JSR     HEXAX
        JSR     DADS
        BCC     SPRINT2
        RTS
;
; next line, new page when full
;
TNEWLN  INC     TLINES
        BMI     TNEWLN1
        JSR     THEAD
        RTS
TNEWLN1 JSR     CRLF
        RTS
;
; table page header
;
THEAD   JSR     NEWPGT
        JSR     SYMHDR
        JSR     PGHDR
        LDA     PRTLEN
        STA     TLINES
        RTS
;
; print SYMBOL TABLE start end
;
SYMHDR  LDY     #$4B
        JSR     MESSY
        LDA     SYMBOL
        LDX     #$00
        JSR     HEXSP
        LDA     EHI
        LDX     ELO
        JSR     HEXAX
        RTS
;
; print date and page number
;
PGHDR   JSR     OUTSP
        JSR     OUTSP
        LDX     #$00
PGHDR1  LDA     DATE,X
        JSR     OUTCH
        INX
        CPX     #$06
        BNE     PGHDR1
        JSR     OUTSP
        LDY     #$45         ; PAGE
PGHDR2  LDA     MESSG,Y
        CMP     #EOF
        BEQ     PGHDR3
        JSR     OUTCH
        INY
        BNE     PGHDR2
PGHDR3  JSR     OUTSP
        LDA     TPAGE        ; page number + 1 decimal
        SED
        CLC
        ADC     #$01
        CLD
        STA     TPAGE
        JSR     HEXOUT
        JSR     CR3
        RTS
;
; ask XREF?
;
ASKXRF  JSR     OUTSP
        LDY     #$00
ASKXRF1 LDA     XRFMSG,Y
        JSR     OUTCH
        INY
        CPY     #$05
        BNE     ASKXRF1
        JSR     OUTSP
        JSR     YSNOB        ; answer Y?
        BNE     ASKXRF2
        LDA     #$00
ASKXRF2 STA     XRFLG        ; XREF flag, 0 is XREF on
        LDY     #$18
        JSR     MESSY
        RTS
;
; init XREF and symbol table pointers, ask date
;
INIXRF  LDA     #$00
        STA     XRENDL
        STA     ELO
        STA     KFLAG
        LDA     XREF
        STA     XRENDH
        LDA     SYMBOL
        STA     EHI
        JSR     GETDAT
        RTS
;
; print ID-line of error
;
PRERRL  JSR     OUTSP
        LDA     ID
        JSR     HEXOUT
        LDA     #'-'
        JSR     OUTCH
        JSR     NOUT
        INC     PGN
        RTS
;
; 8K commands J K O Q U Y
;
CMD8K   LDA     BUFFER       ; J: clear screen mode on/off
        CMP     #'J'
        BNE     CMD8K1
        JSR     JCMD
        JMP     RESTRT
CMD8K1  CMP     #'K'         ; K: line boundaries
        BNE     CMD8K2
        JSR     KCMD
        JMP     RESTRA
CMD8K2  CMP     #'O'         ; O: read file in text format
        BNE     CMD8K3
        JSR     OCMD
        JMP     RESTRA
CMD8K3  CMP     #'Q'         ; Q: workspace and tables
        BNE     CMD8K4
        JSR     QCMD
        JMP     RESTRA
CMD8K4  CMP     #'U'         ; U: page/file mode on/off
        BNE     CMD8K5
        JSR     UCMD
        JMP     RESTRT
CMD8K5  CMP     #'Y'         ; Y: screen and printer lines
        BNE     CMD8K6
        JSR     YCMD
        JMP     RESTRT
CMD8K6  JMP     NOTON2       ; other commands
;
; K command: set or reset line boundaries
;
KCMD    LDA     CTR
        BNE     KCMD1
        STA     KFLAG        ; K: reset
        RTS
KCMD1   CMP     #$01         ; 2 parameters?
        BEQ     KCMD2
        BRK
KCMD2   STA     KFLAG        ; set boundaries
        LDA     LOPAR
        STA     KLO1
        LDA     HIPAR
        STA     KHI1
        LDA     LOPAR+1
        STA     KLO2
        LDA     HIPAR+1
        STA     KHI2
        RTS
;
; S command: S, S ID, S ID,A,B, SK, SA
;
SCMD    LDA     BUFFER+1     ; SA?
        CMP     #'A'
        BNE     SCMD1
        JMP     SACMD
SCMD1   LDX     CTR          ; datablock?
        CPX     #$02
        BNE     SCMD2
        JMP     SAVA
SCMD2   LDA     BUFFER+1     ; SK?
        CMP     #'K'
        BEQ     SCMD3
        JMP     SAVEY
SCMD3   LDA     KFLAG        ; boundaries set?
        BNE     SCMD4
        BRK
SCMD4   DEC     ID           ; last used ID
        LDA     LOPAR
        BEQ     SCMD5
        STA     ID
SCMD5   LDA     KLO1         ; find first line
        STA     LOPAR
        LDA     KHI1
        STA     HIPAR
        JSR     FNDLN
        BPL     SCMD6
        BRK
SCMD6   LDA     BLO          ; start address
        STA     SA
        LDA     BHI
        STA     SA+1
        LDA     KLO2         ; find last line
        STA     LOPAR
        LDA     KHI2
        STA     HIPAR
        JSR     FNDLN
        BPL     SCMD7
        JSR     FNDND
SCMD7   LDA     BLO          ; end address
        CLC
        ADC     #$06
        STA     EA
        LDA     BHI
        ADC     #$00
        STA     EA+1
        LDY     #$03         ; temporary end of file
        LDA     (BLO),Y
        PHA
        LDA     #EOF
        STA     (BLO),Y
SCMD8   INY
        CPY     #$07
        BEQ     SCMD9
        LDA     (BLO),Y
        PHA
        LDA     #$00
        STA     (BLO),Y
        BEQ     SCMD8
SCMD9   LDA     BLO          ; write to tape
        PHA
        LDA     BHI
        PHA
        JSR     WRITEA
        PLA
        STA     BHI
        PLA
        STA     BLO
        LDY     #$07         ; restore file
SCMD10  DEY
        CPY     #$02
        BEQ     SCMD11
        PLA
        STA     (BLO),Y
        JMP     SCMD10
SCMD11  RTS
;
; SA: save source file in text format
;
SACMD   LDA     CTR
        BEQ     SACMD1
        BRK
SACMD1  DEC     ID
        LDA     LOPAR
        BEQ     SACMD2
        STA     ID
SACMD2  LDA     #$3B         ; header record ;ID
        STA     BUFFER
        LDA     ID
        STA     BUFFER+1
        LDA     #$00
        STA     SA
        LDA     #$01
        STA     SA+1
        CLC
        LDA     #$00
        ADC     #$02
        STA     EA
        LDA     #$01
        ADC     #$00
        STA     EA+1
        JSR     TWRITE       ; write header
        JSR     RESB
        JSR     LOAD
SACMD3  JSR     LOAD         ; skip line number
        JSR     LOAD
        JSR     BUFOUT       ; line in buffer
        CMP     #$FF         ; end of file?
        BNE     SACMD4
        CPX     #$40
        BNE     SACMD5
        INX
SACMD4  CLC                  ; write line as record
        TXA
        ADC     #$00
        STA     EA
        LDA     #$01
        ADC     #$00
        STA     EA+1
        JSR     TWRITE
        JMP     SACMD3
SACMD5  LDA     #FORMF       ; end record form feed
        STA     BUFFER
        CLC
        LDA     #$00
        ADC     #$01
        STA     EA
        LDA     #$01
        ADC     #$00
        STA     EA+1
        JSR     TWRITE
        RTS
;
; write a text record from SAL to EAL
;
TWRITE  LDA     #$DF         ; PB0 cassette motor on
        AND     PBD
        STA     PBD
        JSR     DELAY
        LDA     #$AD         ; setup VEB for save
        STA     VEB
        JSR     TINTVB
        LDA     #$27         ; flag for SBD
        STA     GANG
        LDA     #$BF         ; output to cassette
        STA     PBDD
        LDX     #$40         ; 64 sync characters
        LDA     #$16
        JSR     HIC
        LDA     #$2A
        JSR     OUTCHT
        JMP     DUMPTA
;
; Q command: print workspace and tables
;
QCMD    JSR     CRLF
        LDA     SOURCE
        STA     QSTRT
        LDA     SOURCF
        STA     QEND
        JSR     FNDND        ; find end of source
        CLC
        LDA     BLO
        ADC     #$06
        STA     QCURL
        LDA     BHI
        ADC     #$00
        STA     QCURH
        LDX     #$00
QCMD1   LDA     QSRCM,X      ; S0URCE
        JSR     OUTCH
        INX
        CPX     #$07
        BNE     QCMD1
        JSR     QLINE
        LDA     SYMBOL
        STA     QSTRT
        LDA     SYMF
        STA     QEND
        LDA     ELO
        STA     QCURL
        LDA     EHI
        STA     QCURH
        LDX     #$00
QCMD2   LDA     QSYMM,X      ; SYMBOL
        JSR     OUTCH
        INX
        CPX     #$07
        BNE     QCMD2
        JSR     QLINE
        LDA     #$08         ; 8 bytes per symbol
        STA     QCNT
        JSR     QPLACE
        LDA     XREF
        STA     QSTRT
        LDA     XREFF
        STA     QEND
        LDA     XRENDL
        STA     QCURL
        LDA     XRENDH
        STA     QCURH
        LDX     #$00
QCMD3   LDA     QXRFM,X      ; XREF
        JSR     OUTCH
        INX
        CPX     #$07
        BNE     QCMD3
        JSR     QLINE
        LDA     #$05         ; 5 bytes per entry
        STA     QCNT
        JSR     QPLACE
        JMP     RESTRA
QSRCM   .TEXT   "S0URCE "
QSYMM   .TEXT   "SYMBOL "
QXRFM   .TEXT   "XREF   "
QTABM   .TEXT   "TABLE: STRT "
QENDM   .TEXT   "END "
QCURM   .TEXT   "CURR-MAX "
QFREM   .TEXT   "FREE "
QSTILM  .TEXT   "STILL PLACE FOR "
QENTM   .TEXT   "ENTRIES"
;
; print TABLE: STRT ss END ee CURR-MAX nnnn FREE
;
QLINE   LDX     #$00
QLINE1  LDA     QTABM,X
        JSR     OUTCH
        INX
        CPX     #$0C
        BNE     QLINE1
        LDA     QSTRT
        LDX     #$00
        JSR     HEXSP
        LDX     #$00
QLINE2  LDA     QENDM,X
        JSR     OUTCH
        INX
        CPX     #$04
        BNE     QLINE2
        LDA     QEND
        LDX     #$00
        JSR     HEXSP
        LDX     #$00
QLINE3  LDA     QCURM,X
        JSR     OUTCH
        INX
        CPX     #$09
        BNE     QLINE3
        LDA     QCURH
        LDX     QCURL
        JSR     HEXSP
        LDX     #$00
QLINE4  LDA     QFREM,X
        JSR     OUTCH
        INX
        CPX     #$05
        BNE     QLINE4
        SEC
        LDA     #$00
        SBC     QCURL
        STA     QFREEL
        LDA     QEND
        SBC     QCURH
        STA     QFREEH
        JSR     BINBCD
        LDA     QBCD
        JSR     HEXOUT
        LDA     QBCD+1
        LDX     QBCD+2
        JSR     HEXSP
        JSR     CRLF
        RTS
;
; convert QFREE to BCD in QBCD
;
BINBCD  LDA     #$00
        LDX     #$02
BINBCD1 STA     QBCD,X
        DEX
        BPL     BINBCD1
        LDA     QFREEL
        AND     #$0F
        STA     QCNT
BINBCD2 DEC     QCNT
        BMI     BINBCD3
        SED
        CLC
        LDA     QBCD+2
        ADC     #$01
        STA     QBCD+2
        CLD
        BNE     BINBCD2
BINBCD3 LDA     QFREEL
        AND     #$F0
        LSR     A
        LSR     A
        LSR     A
        LSR     A
        STA     QCNT
BINBCD4 DEC     QCNT
        BMI     BINBCD5
        SED
        CLC
        LDA     QBCD+2
        ADC     #$16
        STA     QBCD+2
        LDA     QBCD+1
        ADC     #$00
        STA     QBCD+1
        CLD
        JMP     BINBCD4
BINBCD5 LDA     QFREEH
        AND     #$0F
        STA     QCNT
BINBCD6 DEC     QCNT
        BMI     BINBCD7
        SED
        CLC
        LDA     QBCD+2
        ADC     #$56
        STA     QBCD+2
        LDA     QBCD+1
        ADC     #$02
        STA     QBCD+1
        CLD
        BNE     BINBCD6
BINBCD7 LDA     QFREEH
        AND     #$F0
        LSR     A
        LSR     A
        LSR     A
        LSR     A
        STA     QCNT
BINBCD8 DEC     QCNT
        BMI     BINBCD9
        SED
        LDA     QBCD+2
        ADC     #$96
        STA     QBCD+2
        LDA     QBCD+1
        ADC     #$40
        STA     QBCD+1
        LDA     QBCD
        ADC     #$00
        STA     QBCD
        CLD
        JMP     BINBCD8
BINBCD9 RTS
;
; print STILL PLACE FOR nnnn ENTRIES
;
QPLACE  LDX     #$00
QPLACE1 JSR     OUTSP
        INX
        CPX     #$0E
        BNE     QPLACE1
        LDX     #$00
QPLACE2 LDA     QSTILM,X
        JSR     OUTCH
        INX
        CPX     #$10
        BNE     QPLACE2
        LDA     #$00
        STA     QFREEH
        STA     QFREEL
        SED
QPLACE3 SEC                  ; free / entry length
        LDA     QBCD+2
        SBC     QCNT
        STA     QBCD+2
        LDA     QBCD+1
        SBC     #$00
        STA     QBCD+1
        LDA     QBCD
        SBC     #$00
        STA     QBCD
        BCC     QPLACE4
        CLC
        LDA     QFREEL
        ADC     #$01
        STA     QFREEL
        LDA     QFREEH
        ADC     #$00
        STA     QFREEH
        JMP     QPLACE3
QPLACE4 CLD
        LDA     QFREEH
        LDX     QFREEL
        JSR     HEXSP
        LDX     #$00
QPLACE5 LDA     QENTM,X
        JSR     OUTCH
        INX
        CPX     #$07
        BNE     QPLACE5
        JSR     CRLF
        RTS
;
; V and VK command: change textstring
;
VCMD    LDX     #$01
        LDA     BUFFER,X
        CMP     #'K'         ; VK?
        BEQ     VCMD1
        JMP     VPARSE
VCMD1   LDA     KFLAG        ; boundaries set?
        BNE     VCMD2
        BRK
VCMD2   LDA     #$FF         ; VK mode
        STA     KFLAG
        JSR     VPARS1
        LDA     #$01         ; K mode back
        STA     KFLAG
        RTS
;
; V command parse, continued
;
VPAR2   STA     VOLD,Y
        STY     VOLEN
        INX
        LDA     BUFFER,X
        CMP     #CR
        BNE     VPAR23       ; only one string?
        LDY     #$00         ; new string = old string
VPAR21  LDA     VOLD,Y
        STA     VNEW,Y
        BEQ     VPAR22
        INY
        BNE     VPAR21
VPAR22  LDA     VOLEN
        STA     VNLEN
        JMP     VCHK
VPAR23  DEX
        JMP     VPAR3
;
; VK: line within boundaries? carry clear if not
;
VKCHK   LDA     KFLAG
        BPL     VKCHK3
        SED
        SEC
        LDA     LOPAR
        SBC     KLO1
        LDA     HIPAR
        SBC     KHI1
        BCS     VKCHK2
VKCHK1  CLD
        JSR     LOAD
        CMP     #CR
        BNE     VKCHK1
        CLC
        RTS
VKCHK2  SEC
        LDA     LOPAR
        SBC     KLO2
        LDA     HIPAR
        SBC     KHI2
        BCS     VKCHK1
VKCHK3  CLD
        JMP     VFIND
;
; O command: extend file with files in text format
;
OCMD    LDA     LOPAR
        STA     ID
        JSR     FNDND
        SEC
        LDA     BLO
        SBC     #$03
        STA     LOPAR
        LDA     BHI
        SBC     #$00
        STA     LOPAR+1
        LDA     ID           ; O FF: next records
        CMP     #$FF
        BEQ     OCMD2
OCMD1   JSR     TREAD        ; find header ;ID
        LDA     BUFFER
        CMP     #$3B
        BNE     OCMD1
        LDA     ID
        BEQ     OCMD2
        CMP     BUFFER+1
        BNE     OCMD1
OCMD2   JSR     TROOM        ; room left?
        BCC     OCMD3
        JSR     TREAD
        LDA     BUFFER
        CMP     #FORMF       ; form feed is end of file
        BEQ     OCMD3
        JSR     TSTORE
        JMP     OCMD2
OCMD3   LDY     #$00         ; new end of file
        LDA     #CR
        STA     (LOPAR),Y
        LDA     #EOF
OCMD4   INY
        STA     (LOPAR),Y
        CPY     #$04
        BNE     OCMD4
        LDA     #$00
        STA     (LOPAR),Y
        JSR     NUMALL       ; renumber
        RTS
;
; read a text record into the buffer
;
TREAD   LDA     #$BF         ; turn on cassette PB6
        AND     PBD
        STA     PBD
        LDA     #$7F
        STA     PADD
        CLD
        LDA     #$8D
        STA     VEB
        JSR     TINTVB
        LDA     #$13
        STA     PBD
        LDA     #$00         ; load at BUFFER
        STA     VEB+1
        LDA     #$01
        STA     VEB+2
TREAD1  JSR     RDBIT
        ROR     TMP
        NOP
        NOP
        LDA     TMP
        STA     PAD
TREAD2  CMP     #$16
        BNE     TREAD1
        JSR     TRDCHT
        STA     PAD
        CMP     #$2A
        BNE     TREAD2
        JMP     LOADIT       ; read record
;
; store buffer as new line
;
TSTORE  LDY     #$00
        LDA     #CR          ; CR and line number
TSTORE1 STA     (LOPAR),Y
        INY
        CPY     #$03
        BNE     TSTORE1
        CLC
        LDA     LOPAR
        ADC     #$03
        STA     LOPAR
        LDA     LOPAR+1
        ADC     #$00
        STA     LOPAR+1
        LDY     #$00
TSTORE2 LDA     BUFFER,Y
        CMP     #CR
        BEQ     TSTORE3
        STA     (LOPAR),Y
        INY
        BNE     TSTORE2
TSTORE3 TYA
        CLC
        ADC     LOPAR
        STA     LOPAR
        LDA     LOPAR+1
        ADC     #$00
        STA     LOPAR+1
        RTS
;
; check room in source area
;
TROOM   SEC
        LDA     SOURCF
        SBC     LOPAR+1
        SBC     #$02
        RTS
;
; F command: insert after fixed line
;
FINS    JSR     PRNN
        LDA     NLO
        PHA
        LDA     NHI
        PHA
        JSR     SPACE
        PLA
        STA     NHI
        PLA
        STA     NLO
        JSR     STORN
        JSR     LINE
        CMP     #EOF
        BNE     FINS1
        JMP     INSEND
FINS1   JMP     RESTRA
;
; error when a zero page only addressing mode
;
; has an operand above $00FF
;
ZPCHK   LDA     (SLO),Y
        STA     OP+2
        BEQ     ZPCHK2
        LDA     OP
        AND     #$0F
        BEQ     ZPCHK2
        CMP     #$01
        BEQ     ZPCHK1
        CMP     #$07
        BPL     ZPCHK2
        CMP     #$04
        BMI     ZPCHK2
ZPCHK1  BRK
ZPCHK2  JMP     OKSA1
;
; check offset syntax: no blank allowed
;
OFFCHK  LDA     BUFFER,Y
        CMP     #' '
        BNE     OFFCHK2
OFFCHK1 BRK
OFFCHK2 INY
        LDX     BUFFER,Y
        CPX     #$20
        BEQ     OFFCHK1
        JMP     POFF1
;
; operators < and > after a symbol
;
LOHI    LDA     BUFFER,Y
        CMP     #'<'
        BNE     LOHI3
        LDA     #'-'
LOHI1   PHA
        LDA     OP+2
        STA     OP+1
        LDA     #$00
        STA     OP+2
        PLA
LOHI2   JMP     OKSA3
LOHI3   CMP     #'>'
        BNE     LOHI2
        LDA     #'+'
        BNE     LOHI1
;
; cold start
;
COLD    LDX     #$FF
        TXS
        LDA     #$00
        PHA
        PLP
        LDA     #$00         ; clear screen off
        STA     CLRSCR
        LDA     #$00         ; page/file off
        STA     PAGFIL
        LDA     #$E8         ; 24 lines a screen
        STA     SCRLEN
        LDA     #$C4         ; 60 lines a printer page
        STA     PRTLEN
        JSR     INIXRF
        JMP     COLDE
;
; warm start, reset stack
;
RSTSTK  LDX     #$FF
        TXS
        LDA     #$00
        PHA
        PLP
        JSR     CRLF
        JMP     RESTRA
;
; save load address, setup LED display with ID
;
LEDSET  LDA     VEB+1
        STA     TAPL
        LDA     VEB+2
        STA     TAPH
        LDA     ID           ; low digit
        AND     #$0F
        TAX
        LDA     SEGTAB,X
        STA     LEDSEL+3
        LDA     ID           ; high digit
        LSR     A
        LSR     A
        LSR     A
        LSR     A
        TAX
        LDA     SEGTAB,X
        STA     LEDSEL+1
        LDA     #$11
        STA     LEDSEL+4
        STA     LEDSEL
        LDA     #$13
        STA     LEDSEL+2
        LDA     #$7F         ; LED display on
        STA     PADD
        LDA     #$00
        STA     PAD
        RTS
;
; restore load address in VEB
;
VEBSET  LDA     TAPL
        STA     VEB+1
        LDA     TAPH
        STA     VEB+2
        LDA     #$8D
        STA     VEB
        RTS
;
; J command: clear screen mode on/off
;
JCMD    LDA     CLRSCR
        EOR     #$FF
        STA     CLRSCR
        LDX     #$00
JCMD1   LDA     CLRMSG,X
        JSR     OUTCH
        INX
        CPX     #$0B
        BNE     JCMD1
        LDA     CLRSCR
        BEQ     JCMD2
        LDA     #'N'
        BNE     JCMD3
JCMD2   LDA     #'F'
        JSR     OUTCH
        LDA     #'F'
JCMD3   JSR     OUTCH
        RTS
CLRMSG  .TEXT   "CLR-SCR = O"
;
; U command: page/file mode on/off
;
UCMD    LDA     PAGFIL
        EOR     #$FF
        STA     PAGFIL
        LDX     #$00
UCMD1   LDA     PFMSG,X
        JSR     OUTCH
        INX
        CPX     #$0D
        BNE     UCMD1
        LDA     PAGFIL
        BEQ     UCMD2
        LDA     #'N'
        BNE     UCMD3
UCMD2   LDA     #'F'
        JSR     OUTCH
        LDA     #'F'
UCMD3   JSR     OUTCH
        RTS
PFMSG   .TEXT   "PAGE/FILE = O"
;
; new page: form feed or 3 lines
;
NEWPAG  LDA     CLRSCR
        BEQ     NEWPAG1
        JSR     CRLFA
        LDA     #FORMF
        JSR     OUTCHA
        JSR     WAIT
        JSR     CRLFA
        JMP     NEWPAG2
NEWPAG1 JSR     CR3NP
NEWPAG2 RTS
;
; end of file: fill page
;
ASMDON  LDA     PAGFIL
        BEQ     ASMDON3
        LDA     CLRSCR
        BEQ     ASMDON1
        LDA     #$FF
        STA     PGN
        BNE     ASMDON3
ASMDON1 SEC
        LDA     HIPAR+2
        SBC     LOPAR+2
        SBC     #$01
        BCC     ASMDON3
ASMDON2 LDA     PGN
        CMP     #$FF
        BEQ     ASMDON3
        JSR     CRLFA
        INC     PGN
        BNE     ASMDON2
ASMDON3 LDA     SAVE
        BNE     ASMDON4
        JMP     SAVNXT
ASMDON4 JMP     IDXS
;
; .EJECT pseudo op: new page
;
EJCHK   LDX     #$04         ; EJECT?
EJCHK1  LDA     BUFFER,X
        CMP     EJMSG,X
        BNE     EJCHK5
        DEX
        BPL     EJCHK1
        LDA     PASS
        BNE     EJCHK4
        LDA     PGN
        CMP     #$FF
        PHP
        LDA     #$20
        STA     OPIN
        LDA     #$00
        STA     YCOM
        JSR     PRINT
        LDA     PAGFIL
        BEQ     EJCHK3
        PLP
        BEQ     EJCHK4
        LDA     CLRSCR
        BEQ     EJCHK2
        LDA     #$FF
        STA     PGN
        BNE     EJCHK4
EJCHK2  LDA     PGN
        CMP     #$FF
        BEQ     EJCHK4
        JSR     CRLFA
        INC     PGN
        BNE     EJCHK2
EJCHK3  PLP
EJCHK4  JMP     ERRTRY
EJCHK5  JSR     INTRP
        JMP     NOEJCT
EJMSG   .TEXT   "EJECT"
;
; multiplex LED display during load
;
LEDOUT  LDX     LEDSEL
        LDA     #$00
        STA     PAD
        LDA     LEDSEL-$10,X
        JSR     LEDDIG
        STA     PAD
        INX
        LDA     LEDSEL-$10,X
        STA     LEDSEL
        JMP     LOADIT
;
; wait after form feed
;
WAIT    TXA
        PHA
        LDX     #$20
WAIT1   DEX
        BEQ     WAIT3
        LDA     #$00
WAIT2   SEC
        SBC     #$01
        BNE     WAIT2
        BEQ     WAIT1
WAIT3   PLA
        TAX
        RTS
;
; Y command: Y screen,printer lines per page
;
YCMD    LDA     LOPAR
        BEQ     YCMD1
        EOR     #$FF
        STA     SCRLEN
        INC     SCRLEN
YCMD1   LDA     LOPAR+1
        BEQ     YCMD2
        EOR     #$FF
        STA     PRTLEN
        INC     PRTLEN
YCMD2   RTS
;
; new page for table print
;
NEWPGT  LDA     PRFLAG
        PHA
        LDA     #$00
        STA     PRFLAG
        JSR     NEWPAG
        PLA
        STA     PRFLAG
        RTS
;
; select LED digit, keep PB5 high
;
LEDDIG  PHA
        TXA
        ORA     #$20
        STA     PBD
        PLA
        RTS
;
        .ORG    $3F00
;
; EPROM loader: copy $E000-$FFFF to $2000-$3FFF
;
LOADER  LDA     #$00
        PHA
        PLP
        LDX     #$FF
        TXS
        LDA     #$00         ; source $E000
        STA     LDSRC
        LDA     #$E0
        STA     LDSRC+1
        LDA     #$00         ; destination $2000
        STA     LDDST
        LDA     #$20
        STA     LDDST+1
        LDX     #$00
LOADER1 LDA     (LDSRC,X)
        STA     (LDDST,X)
        INC     LDDST
        BNE     LOADER2
        INC     LDDST+1
LOADER2 INC     LDSRC
        BNE     LOADER3
        INC     LDSRC+1
LOADER3 LDA     #$00
        CMP     LDSRC
        BNE     LOADER1
        LDA     #$00
        CMP     LDSRC+1
        BNE     LOADER1
        JMP     EDITOR       ; cold start
;
; ************************************************
; * replacements for the KIM-1 ROM tape routines *
; ************************************************
;
; pack ASCII hex digit in PACKB, Y = 0 if hex digit
;
TPACK   CMP     #'G'         ; 'G' or above?
        BCS     TPACK9
        CMP     #'0'         ; below '0'?
        BCC     TPACK9
        CMP     #$40         ; digit?
        BCC     TPACK1
        ADC     #$08         ; A..F
TPACK1  AND     #$0F
        TAY
        LDA     PACKB        ; shift in digit
        ASL     A
        ASL     A
        ASL     A
        ASL     A
        STY     PACKB
        ORA     PACKB
        STA     PACKB
        LDY     #$00
TPACK9  RTS
;
; init VEB with SAL, SAH, clear checksum
;
TINTVB  LDA     SA
        STA     VEB+1
        LDA     SA+1
        STA     VEB+2
TVBRTS  LDA     #$60         ; RTS in VEB
        STA     VEB+3
        LDA     #$00
        STA     CHKL
        STA     CHKH
        RTS
;
; increment VEB address
;
TINCVB  INC     VEB+1
        BNE     TINCVB1
        INC     VEB+2
TINCVB1 RTS
;
; add A to checksum
;
TCHKT   TAY
        CLC
        ADC     CHKL
        STA     CHKL
        LDA     CHKH
        ADC     #$00
        STA     CHKH
        TYA
        RTS
;
; read character from tape
;
TRDCHT  STX     XSAVE
        JSR     RDCH
        LDX     XSAVE
        RTS
;
; read byte (2 ASCII hex digits) from tape
;
TRDBYT  JSR     TRDCHT
        JSR     TPACK
        JSR     TRDCHT
        JSR     TPACK
        RTS
;
; reset port A
;
TINIT   LDA     #$FF
        STA     PAD
        RTS
        .END
