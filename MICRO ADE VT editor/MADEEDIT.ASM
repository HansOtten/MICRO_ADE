;
;
;                       Micro- ADE
;
;               with full screen editor, for the
;
;                           6502
;
;
;                       ASSEMBLER
;
;                       DISASSEMBLER
;
;                       FULL SCREEN EDITOR
;
;
;                           By Peter R.Jennings
;
;          (C) Copyright, 1977. All Rights reserved.
;
;  Micro-ware Ltd
;
; Original (C) by Peter Jennings 77.06.28
; 8K version by Sebro Woldringh for the KIM Club (The Think Tank Company)
;
; MADEEDIT: Micro-ADE 8K for the KIM-1 with KIMEDIT, the full screen
; editor (VT100, 80 x 24), in one source.
;
; Made from MICADE8K.ASM and KIMEDIT.ASM
; - the line editor (commands A D F I M N V W) is replaced by the
;   full screen editor, command E
; - the patches of the 8K version are worked into the program, no
;   more NOPs and jumps to extensions
; - the source in memory is plain text: lines end with CR, $00 after
;   the last line, no line numbers. Line numbers are counted, 1 is the
;   first line. On tape the file format of Micro-ADE is used
; - the error numbers are those of the manual. They are in a byte
;   after each BRK, so they do not change with the address
;
; Build: ptasm -65 -b MADEEDIT.ASM MADEEDIT.BIN
;
; Hans Otten, 2026
;
;*****************************************************************
;
; Settings
;
; Memory map. The pages are in the table at SOURCE
;   $2000         program, then the cut and paste buffer
;   $5000-$5FFF   symbol table, 512 symbols
;   $6000-$9FFF   source
;   $A000-$BFFF   cross reference table
;   $C000         object
;
ORIGIN  .EQU    $2000        ; start of the program
PGSYM   .EQU    $50          ; symbol table, first page
PGSRC   .EQU    $60          ; source, and end of symbol table + 1
PGXRF   .EQU    $A0          ; XREF table, and end of source + 1
PGOBJ   .EQU    $C0          ; object, and end of XREF table + 1
NULLS   .EQU    0            ; nulls after CR, 3 for a slow printer
LMAX    .EQU    120          ; longest line for the assembler
;
; Constants
CR      .EQU    $0D          ; Carriage return
LF      .EQU    $0A          ; Linefeed
EOF     .EQU    $40          ; end of file symbol on tape
PROMPT  .EQU    $2D          ; prompt -
ESC     .EQU    $1B          ; escape character
DEL     .EQU    $7F          ; delete
CTRLE   .EQU    $05          ; Control-E
BS      .EQU    $08          ; backspace
FORMF   .EQU    $0C          ; form feed
CTRLC   .EQU    $03          ; Control-C
CTRLU   .EQU    $15          ; Control-U
;
;   PAGE ZERO SYMBOLS
;
BLO     .EQU    $10          ; WS pointer
BHI     .EQU    $11
RDLO    .EQU    $12          ; tape read: store pointer
RDHI    .EQU    $13
LTFLG   .EQU    $14          ; 'T' = list without line numbers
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
;   PAGE 17 DATA for KIM CREAD/CWRITE
;
SAL     .EQU    $17F5        ; Tape start address
SAH     .EQU    $17F6
EAL     .EQU    $17F7        ; Tape end address
EAH     .EQU    $17F8
SAVX    .EQU    $17E9        ; PACKT temporary
;
; KIM ROM and PIA addresses
;
SAD     .EQU    $1740        ; PIA data port A
PADD    .EQU    $1741        ; PIA A data direction
SBD     .EQU    $1742        ; PIA location port B data
PBDD    .EQU    $1743        ; PIA B data direction
TIMERD  .EQU    $1744        ; timer start
TIMER   .EQU    $1747        ; timer status
SAD2    .EQU    $1700        ; expansion port PIA A data
PADD2   .EQU    $1701        ; expansion port PIA A data direction
SBD2    .EQU    $1702        ; expansion port PIA B data
PBDD2   .EQU    $1703        ; expansion port PIA B data direction
;
CHKL    .EQU    $17E7        ; checksum lo hi
CHKH    .EQU    $17E8        ; checksum hi
VEB     .EQU    $17EC        ; Volatile Execution Block
INTVEB  .EQU    $1932        ; Init VEB subroutine
CHKT    .EQU    $194C        ; Checksum routine
INCVEB  .EQU    $19EA        ; Increment VEB subroutine
RDBYT   .EQU    $19F3        ; Read Byte subroutine
RDCHT   .EQU    $1A24        ; Read char routine
RDBIT   .EQU    $1A41        ; Read bit subroutine
INIT    .EQU    $1E8C        ; Reset PIA ports
;
; KIM vectors
;
IRQVEC  .EQU    $17FE        ; KIM-1 IRQ/BRK vector
;
; 8K version additions
;
TXP     .EQU    $66          ; pointer: message, command, error number
ERRCOD  .EQU    $68          ; error number
MEMF    .EQU    $69          ; assemble text in memory: 0 no, 1 done, 2 to do
RDTXT   .EQU    $6A          ; tape read: 0 = source file, 1 = text record
SKIPN   .EQU    $6B          ; tape read: place in the line
RDOVF   .EQU    $6C          ; tape read: <>0 = no room, or text length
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
;
VEBRTS  .EQU    $193E        ; INTVEB, keep address
PACKT   .EQU    $1A00        ; KIM-1 pack ASCII in byte
OUTCHK  .EQU    $1EA0        ; KIM-1 TTY output
SEGTAB  .EQU    $1FE7        ; KIM-1 LED segment table
;
        .ORG    ORIGIN
;
EDITOR  JMP     COLD         ; cold start
WARM    JMP     RESTRT       ; warm start, keeps source and tables
;
; I/O hooks, change these for other I/O
;
KEYBRD  JMP     KIMIN        ; read a character, no echo, keeps X, Y
OUTPUT  JMP     OUTCHK       ; terminal/printer output of Micro-ADE
SCREEN  JMP     KIMOUT       ; output of the editor, keeps A, X, Y
;
; Memory, page numbers
;
SOURCE  .BYTE   PGSRC        ; source area of memory starts here
SOURCF  .BYTE   PGXRF        ; and ends just below here
SYMBOL  .BYTE   PGSYM        ; symbol table starts here
ENDSYM  .BYTE   PGSRC        ; and ends just below here
OBJECT  .BYTE   PGOBJ        ; the object will be assembled to here
XREF    .BYTE   PGXRF        ; XREF table starts here
XREFF   .BYTE   PGOBJ        ; and ends just below here
;
; *************************
; * Commands              *
; *************************
;
; cold start
;
COLD    LDX     #$FF
        TXS
        CLD
        LDA     #$EA         ; 22 lines a screen
        STA     SCRLEN
        LDA     #$C8         ; 56 lines a printer page
        STA     PRTLEN
        LDA     #$00
        STA     CLRSCR       ; clear screen off
        STA     PAGFIL       ; page/file off
        STA     ID
        STA     XRENDL       ; empty symbol and XREF table
        STA     ELO
        STA     KFLAG
        LDA     XREF
        STA     XRENDH
        LDA     SYMBOL
        STA     EHI
        JSR     GETDAT       ; ask date
        JSR     CCMD         ; ask NEW?
;
; warm start
;
RESTRT  LDX     #$FF         ; reset stack
        TXS
        CLD
        JSR     CRLF
RESTRA  LDX     #$FF         ; reset Stack and modes
        TXS
        CLD
        CLI
;
        JSR     SETIRQ
        LDA     #$0D         ; PB0, PB2, PB3 of the 6530-002 are outputs
        STA     PBDD2        ; all high = cassette motors off
        STA     SBD2
;
        LDA     #PROMPT
        JSR     OUTCH
        JSR     BUFIN
        LDA     BUFFER
        CMP     #CR
        BEQ     RESTRA       ; only Return
;
; Routine to decode 1 to 3 hexadecimal input parameters
; and save them in LOPAR, HIPAR
;
        LDA     #$00
        LDX     #$05
CLRPAR  STA     LOPAR,X
        DEX
        BPL     CLRPAR
        STA     CTR
        INX                  ; X = 0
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
        STA     SAVX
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
        ORA     SAVX
        STA     LO
        STY     SAVX
        JMP     NXT
;
ERR     BRK     ; ****<9E> command syntax
        .BYTE   $9E
;
COMMA   LDY     CTR
        CPY     #$03
        BCS     ERR          ; more than 3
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
;
; look up the command and execute it
;
NOTON   LDX     #CMDEND-CMDTAB-3
        LDA     BUFFER
CMDL    CMP     CMDTAB,X
        BEQ     CMDF
        DEX
        DEX
        DEX
        BPL     CMDL
        BRK                  ; *****<68> command error
        .BYTE   $68
CMDF    LDA     CMDTAB+1,X
        STA     TXP
        LDA     CMDTAB+2,X
        STA     TXP+1
        JSR     CMDJ
        JMP     RESTRA
CMDJ    JMP     (TXP)
;
CMDTAB  .BYTE   'B'          ; block move
        .WORD   BCMD
        .BYTE   'C'          ; clear source
        .WORD   CCMD
        .BYTE   'E'          ; full screen editor
        .WORD   ECMD
        .BYTE   'G'          ; get file from cassette
        .WORD   GCMD
        .BYTE   'H'          ; extend source with file from cassette
        .WORD   HCMD
        .BYTE   'J'          ; clear screen mode on/off
        .WORD   JCMD
        .BYTE   'K'          ; line boundaries for SK
        .WORD   KCMD
        .BYTE   'L'          ; list
        .WORD   LCMD
        .BYTE   'O'          ; extend source with file in text format
        .WORD   OCMD
        .BYTE   'P'          ; page mode on/off
        .WORD   PCMD
        .BYTE   'Q'          ; print workspace and tables
        .WORD   QCMD
        .BYTE   'R'          ; reproduce files
        .WORD   RCMD
        .BYTE   'S'          ; save on cassette
        .WORD   SCMD
        .BYTE   'T'          ; tables
        .WORD   TCMD
        .BYTE   'U'          ; page/file mode on/off
        .WORD   UCMD
        .BYTE   'X'          ; assemble, execute
        .WORD   XCMD
        .BYTE   'Y'          ; lines per page
        .WORD   YCMD
        .BYTE   'Z'          ; disassemble
        .WORD   ZCMD
CMDEND
;
; ***[EDIT]***  E, or E line number
;
ECMD    LDA     LOPAR        ; line number to go to
        STA     EDLIN
        LDA     HIPAR
        STA     EDLIN+1
        LDA     SOURCE       ; the areas can be changed by the user
        STA     TXTB+1
        LDA     SOURCF
        STA     TXTE+1
        LDA     SYMBOL
        STA     CLPE+1
        LDA     #$00
        STA     TXTB
        STA     TXTE
        STA     CLPE
        LDA     #$01         ; edit text in memory
        JMP     EDITS
;
; ***[CLEAR]***
;
CCMD    JSR     PRIMM
        .TEXT   "NEW? "
        .BYTE   0
        JSR     YSNOB
        BNE     CCMD1        ; If no
        LDA     SOURCE
        STA     BHI
        LDA     #$00
        STA     BLO
        TAY
        STA     (BLO),Y      ; empty text
        JSR     PRIMM
        .TEXT   "CLEAR"
        .BYTE   0
        JMP     CRLF
CCMD1   RTS
;
; ***[LIST]***  L, LT without line numbers
;
LCMD    LDA     BUFFER+1
        STA     LTFLG
        LDA     HIPAR
        ORA     LOPAR        ; argument?
        BNE     LCMD1
        LDA     #$99
        STA     HIPAR+1
        STA     LOPAR+1
LCMD1   JSR     FNDLN
        BMI     LCMD4
LCMD2   LDA     LOPAR+1
        CMP     NLO          ; all done?
        LDA     HIPAR+1
        SBC     NHI
        BCC     LCMD4
        JSR     BUFOUT       ; fill buffer
        BMI     LCMD4
        LDA     LTFLG
        CMP     #'T'
        BEQ     LCMD3
        JSR     NOUT         ; print N
        LDA     #':'
        JSR     OUTCH
        JSR     OUTSP
LCMD3   JSR     PRBUF        ; print buffer
        JSR     NINC
        JMP     LCMD2
LCMD4   RTS
;
; ***[EXECUTE]***
;
XCMD    LDA     HIPAR
        ORA     LOPAR
        BNE     GETADS
        JMP     ASMBLR       ; X: assembler
GETADS  LDA     HIPAR
        STA     LOPAR+1
        JSR     GETAD1
        JMP     CRLF         ; the program returned with RTS
GETAD1  JMP     (LOPAR)      ; X address: execute
;
; ***[DISASSEMBLER]***
;
ZCMD    LDX     CTR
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
        JMP     RESTRT
CHK     LDA     PCLO
        CMP     LOPAR+1
        LDA     PCHI
        SBC     HIPAR+1
        BCC     TWX          ; end address
        JMP     CRLF
;
; ***[BLOCKMOVE]***
;
BCMD    LDY     LOPAR+2      ; rearrange parameters
        LDX     LOPAR+1
        LDA     HIPAR
        STX     HIPAR
        STA     LOPAR+1
        LDX     HIPAR+2      ; pages of 256 bytes
        BEQ     BCMD3
BCMD1   STY     TMP3C        ; move whole pages first
        LDY     #$00
BCMD2   LDA     (LOPAR),Y
        STA     (HIPAR),Y
        INY
        BNE     BCMD2
        INC     LOPAR+1
        INC     HIPAR+1
        LDY     TMP3C
        DEX
        BNE     BCMD1
        TYA                  ; and the rest
        BEQ     BCMD5
BCMD3   LDX     #$00         ; count 0 = 256 bytes
BCMD4   DEY
        LDA     (LOPAR),Y    ; move block
        STA     (HIPAR),Y
        TYA
        BNE     BCMD4
BCMD5   RTS
;
; K command: set or reset line boundaries
;
KCMD    LDA     CTR
        BNE     KCMD1
        STA     KFLAG        ; K: reset
        RTS
KCMD1   CMP     #$01         ; 2 parameters?
        BEQ     KCMD2
        JMP     ERR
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
; J command: clear screen mode on/off
;
JCMD    LDA     CLRSCR
        EOR     #$FF
        STA     CLRSCR
        PHA
        JSR     PRIMM
        .TEXT   "CLR-SCR = O"
        .BYTE   0
        JMP     ONOFF
;
; U command: page/file mode on/off
;
UCMD    LDA     PAGFIL
        EOR     #$FF
        STA     PAGFIL
        PHA
        JSR     PRIMM
        .TEXT   "PAGE/FILE = O"
        .BYTE   0
        JMP     ONOFF
;
; P command: toggle page mode, show status
;
PCMD    LDA     SCRLEN       ; reset counter
        STA     COUNTL
        LDA     PMODE        ; 0 = on
        PHA
        EOR     #$FF
        STA     PMODE
        JSR     PRIMM
        .TEXT   "PMODE = O"
        .BYTE   0
ONOFF   PLA
        BEQ     ONOFF1
        LDA     #'N'
        BNE     ONOFF2
ONOFF1  LDA     #'F'
        JSR     OUTCH
        LDA     #'F'
ONOFF2  JSR     OUTCH
        JMP     CRLF
;
; Q command: print workspace and tables
;
QCMD    JSR     FNDND        ; find end of source
        JSR     PRIMM
        .TEXT   "SOURCE "
        .BYTE   0
        LDA     SOURCE
        STA     QSTRT
        LDA     SOURCF
        STA     QEND
        LDX     BLO
        LDY     BHI
        INX                  ; include the $00
        BNE     QCMD1
        INY
QCMD1   JSR     QLINE
        JSR     PRIMM
        .TEXT   "SYMBOL "
        .BYTE   0
        LDA     SYMBOL
        STA     QSTRT
        LDA     ENDSYM
        STA     QEND
        LDX     ELO
        LDY     EHI
        JSR     QLINE
        LDA     #$08         ; 8 bytes per symbol
        JSR     QPLACE
        JSR     PRIMM
        .TEXT   "XREF   "
        .BYTE   0
        LDA     XREF
        STA     QSTRT
        LDA     XREFF
        STA     QEND
        LDX     XRENDL
        LDY     XRENDH
        JSR     QLINE
        LDA     #$05         ; 5 bytes per entry
        JMP     QPLACE
;
; print TABLE: STRT ss END ee CURR-MAX nnnn FREE
;
QLINE   STX     QCURL
        STY     QCURH
        JSR     PRIMM
        .TEXT   "TABLE: STRT "
        .BYTE   0
        LDA     QSTRT
        LDX     #$00
        JSR     HEXSP
        JSR     PRIMM
        .TEXT   "END "
        .BYTE   0
        LDA     QEND
        LDX     #$00
        JSR     HEXSP
        JSR     PRIMM
        .TEXT   "CURR-MAX "
        .BYTE   0
        LDA     QCURH
        LDX     QCURL
        JSR     HEXSP
        JSR     PRIMM
        .TEXT   "FREE "
        .BYTE   0
        SEC
        LDA     #$00
        SBC     QCURL
        STA     QFREEL
        LDA     QEND
        SBC     QCURH
        STA     QFREEH
;
; convert QFREE to BCD in QBCD
;
        LDA     #$00
        STA     QBCD
        STA     QBCD+1
        STA     QBCD+2
        LDX     #$10
        SED
QLINE1  ASL     QFREEL       ; next bit
        ROL     QFREEH
        LDY     #$02
QLINE2  LDA     QBCD,Y       ; QBCD = 2 * QBCD + bit
        ADC     QBCD,Y
        STA     QBCD,Y
        DEY
        BPL     QLINE2
        DEX
        BNE     QLINE1
        CLD
        LDA     QBCD
        JSR     HEXOUT
        LDA     QBCD+1
        LDX     QBCD+2
        JSR     HEXAX
        JMP     CRLF
;
; print STILL PLACE FOR nnnn ENTRIES
;
QPLACE  STA     QCNT
        LDX     #$0E
        JSR     OUTSPX
        JSR     PRIMM
        .TEXT   "STILL PLACE FOR "
        .BYTE   0
        LDA     #$00
        STA     QFREEH
        STA     QFREEL
        SED
QPLACE3 SEC     ; free / entry length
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
        JSR     PRIMM
        .TEXT   "ENTRIES"
        .BYTE   0
        JMP     CRLF
;
; T command: T, T1..T5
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
; *************************
; * Cassette commands     *
; *************************
;
; ***[GET FILE]***
;
GCMD    JSR     SETLAD       ; load address = start of source
;
; read files LOPAR up to LOPAR+1 to TAPL, TAPH
;
GETF    LDA     LOPAR
        STA     ID
GETF1   JSR     READ
        LDA     RDLO         ; next file behind it
        STA     TAPL
        LDA     RDHI
        STA     TAPH
        LDA     ID
        CMP     LOPAR+1      ; more files?
        BCS     GETF2
        INC     ID
        BCC     GETF1
GETF2   RTS
;
SETLAD  LDA     #$00
        STA     TAPL
        LDA     SOURCE
        STA     TAPH
        RTS
;
; H command: extend source with next file(s) from tape
;
HCMD    JSR     APPND
        JMP     GETF
;
; TAPL, TAPH = end of the source. The last line gets a CR if needed
;
APPND   JSR     FNDND
        LDA     TMP3C        ; last character
        CMP     #CR
        BEQ     APPND1
        LDA     #CR
        STA     (BLO),Y      ; over the $00
        JSR     INCBUF
        LDA     BHI
        CMP     SOURCF
        BEQ     APPND1       ; full
        TYA
        STA     (BLO),Y      ; new end
APPND1  LDA     BLO
        STA     TAPL
        LDA     BHI
        STA     TAPH
        RTS
;
; ***[REPRODUCE]***
;
RCMD    LDA     LOPAR
        STA     ID
RCMD1   JSR     RDSRC        ; copy file
        JSR     SVSRC
        LDA     ID
        CMP     LOPAR+1      ; last ID
        BCS     GETF2
        INC     ID
        BCC     RCMD1
;
; O command: extend source with files in text format
;
OCMD    JSR     APPND
        LDA     LOPAR
        STA     ID
OCMD1   LDA     ID           ; O FF: next records
        CMP     #$FF
        BEQ     OCMD3
OCMD2   JSR     RDREC        ; find header ;ID
        LDA     BUFFER
        CMP     #$3B
        BNE     OCMD2
        LDA     ID
        BEQ     OCMD3
        CMP     BUFFER+1
        BNE     OCMD2
OCMD3   JSR     RDREC
        LDA     BUFFER
        CMP     #FORMF       ; form feed is end of file
        BEQ     OCMD7
        LDX     #$00         ; store buffer as new line
OCMD4   LDY     TAPH
        INY                  ; one page free for the end
        CPY     SOURCF
        BCC     OCMD5
        BRK                  ; ****<3B> Source overflow
        .BYTE   $3B
OCMD5   LDY     #$00
        CPX     RDOVF        ; no CR in the record?
        LDA     #CR
        BCS     OCMD6
        LDA     BUFFER,X
OCMD6   STA     (TAPL),Y
        INC     TAPL
        BNE     OCMD8
        INC     TAPH
OCMD8   INX
        CMP     #CR
        BNE     OCMD4
        TYA
        STA     (TAPL),Y     ; new end
        BEQ     OCMD3
OCMD7   LDA     ID
        CMP     LOPAR+1      ; more files?
        BCS     OCMD9
        INC     ID
        BCC     OCMD1
OCMD9   RTS
;
; S command: S, S ID, S ID,A,B, SK, SA
;
SCMD    LDA     LOPAR        ; no ID: last used ID
        BEQ     SCMD1
        STA     ID
SCMD1   LDX     CTR          ; datablock?
        CPX     #$02
        BNE     SCMD2
        LDA     LOPAR+1      ; set up save parameters
        STA     SAL
        STA     SALX
        LDA     LOPAR+2
        STA     EAL
        LDA     HIPAR+1
        STA     SAH
        STA     SAHX
        LDA     HIPAR+2
        STA     EAH
        JMP     WRITE
SCMD2   LDA     BUFFER+1
        CMP     #'K'
        BEQ     SKCMD
        CMP     #'A'
        BNE     SVSRC
        JMP     SACMD
;
; save the source in the format of Micro-ADE:
;   CR nn nn text, for each line, nn nn is the line number
;   CR nn nn and 7 x @ at the end
;
SVSRC   JSR     RESB
SVSRC1  LDA     #$00         ; header has the source address
        STA     SALX
        LDA     SOURCE
        STA     SAHX
        JSR     WRBEG
SVSRC2  LDA     #CR          ; next line
        JSR     OUTBTC
        JSR     NADJ         ; N = N + 10
        LDA     NHI
        JSR     OUTBTC
        LDA     NLO
        JSR     OUTBTC
        JSR     LOAD
        BMI     SVSRC5       ; end
        CMP     #EOF         ; @ here means end of file
        BNE     SVSRC4
        LDA     #' '         ; so put a space before it
        JSR     OUTBTC
        LDA     #EOF
        BNE     SVSRC4
SVSRC3  JSR     LOAD
        BMI     SVSRC2       ; last line has no CR
SVSRC4  CMP     #CR
        BEQ     SVSRC2
        JSR     OUTBTC
        JMP     SVSRC3
SVSRC5  LDA     #$07
        STA     TMP3C
SVSRC6  LDA     #EOF
        JSR     OUTBTC
        DEC     TMP3C
        BNE     SVSRC6
        JMP     WREND
;
; SK: save the lines between the boundaries
;
SKCMD   LDA     KFLAG        ; boundaries set?
        BNE     SKCMD1
        BRK                  ; ****<14> no line boundaries
        .BYTE   $14
SKCMD1  JSR     SKFND        ; find first line
        BPL     SKCMD2
        BRK                  ; ****<2A> no such line
        .BYTE   $2A
SKCMD2  LDA     KLO2         ; find last line
        STA     LOPAR
        LDA     KHI2
        STA     HIPAR
        JSR     FNDLN
        JSR     INCBUF
        LDY     #$00
        LDA     (BLO),Y      ; temporary end of file
        PHA
        LDA     BLO
        PHA
        LDA     BHI
        PHA
        TYA
        STA     (BLO),Y
        JSR     SKFND
        LDA     #$00
        STA     NLO
        STA     NHI
        JSR     SVSRC1       ; write to tape
        PLA
        STA     BHI
        PLA
        STA     BLO
        PLA                  ; restore file
        LDY     #$00
        STA     (BLO),Y
        RTS
SKFND   LDA     KLO1
        STA     LOPAR
        LDA     KHI1
        STA     HIPAR
        JMP     FNDLN
;
; SA: save source file in text format
;
SACMD   LDA     #$3B         ; header record ;ID
        STA     BUFFER
        LDA     ID
        STA     BUFFER+1
        LDX     #$02
        JSR     TWRITE       ; write header
        JSR     RESB
SACMD1  JSR     BUFOUT       ; line in buffer
        BMI     SACMD2       ; end of file?
        INX                  ; write line and CR as record
        JSR     TWRITE
        JMP     SACMD1
SACMD2  LDA     #FORMF       ; end record form feed
        STA     BUFFER
        LDX     #$01
;
; write a text record: X characters from BUFFER
;
TWRITE  STX     EAL
        LDA     #BUFFER&$FF
        STA     SAL
        LDA     #BUFFER/256
        STA     SAH
        STA     EAH
        LDA     #$FE         ; PB0 cassette motor on
        AND     SBD2
        STA     SBD2
        JSR     DELAY
        LDX     #$40         ; 64 sync characters
        JSR     WRSYNC
        JMP     DUMPTA
;
; *** KIM Cassette Write Subroutine ***
;
; adapted from Supertape by Jim Butterfield
; as published by in KIM-1 USer Notes (V T, N 2)
;
; WRITE   from SAL, SAH up to EAL, EAH - 1
; WRBEG   motor on, sync, header with ID, SALX, SAHX
; WREND   checksum, motor off
;
WRITE   JSR     WRBEG
DUMPTA  JSR     VEB          ; get a byte of memory
        JSR     OUTBTC       ; send and checksum it
        JSR     INCVEB       ; point to next byte
        LDA     VEB+1        ; check for end  against EAL
        CMP     EAL
        LDA     VEB+2        ; and EAH
        SBC     EAH
        BCC     DUMPTA       ; again if not end
;
WREND   LDA     #$2F         ; end end of data character
        JSR     OUTCHT       ; as char
;
        LDA     CHKL         ; send checksum lo and hi
        JSR     OUTBT
        LDA     CHKH
        JSR     OUTBT
        LDX     #$02         ; send 2 EOT characters
        LDA     #$04
        JSR     HIC
;
        JSR     DELAY        ; wait for last bits
        LDA     #$08         ; turn off cassette #2
        ORA     SBD2
        STA     SBD2
        JMP     INIT         ; reset all ports
;
WRBEG   LDA     #$F7         ; turn on cassette #2
        AND     SBD2
        STA     SBD2
        JSR     DELAY        ; wait until up to speed
        LDX     #$F0         ; send 240 sync pulses (optimal recorder start/stop time)
        JSR     WRSYNC
        LDA     ID           ; get ID
        JSR     OUTBT        ; and send as byte
        LDA     SALX         ; send execution address
        JSR     OUTBTC       ; with checksum calculation
        LDA     SAHX         ; hi part too
        JMP     OUTBTC
;
; X sync characters and the start of data character
;
WRSYNC  LDA     #$AD         ; setup VEB for save
        STA     VEB          ;
        JSR     INTVEB       ; clears the checksum
        LDA     #$27         ; set flag for SBD later
        STA     GANG         ;
        LDA     #$BF         ; turn on output to cassette
        STA     PBDD         ;
        LDA     #$16         ; sync character
        JSR     HIC          ; output X times
        LDA     #$2A         ; send start of data character
        JMP     OUTCHT       ;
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
OUTBTC  JSR     CHKT
;
; subroutine to send byte as two ASCII chars
;
OUTBT   PHA     ; save byte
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
ZONA    BIT     TIMER        ; wait for end of cycle
        BPL     ZONA         ; in tight loop
;
        LDA     TIMG,Y       ; setup timer
        STA     TIMERD       ; change state of output port
;
        LDA     GANG         ;
        EOR     #$80
        STA     SBD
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
; *** Cassette read ***
;
; RDSRC   source file with ID (00 = any) to the source area
; READ    source file to TAPL, TAPH. RDLO, RDHI is the end
; RDREC   text record to BUFFER, length in RDOVF
;
; The line numbers in a source file are not stored
;
RDSRC   JSR     SETLAD
READ    LDA     #$FB         ; turn on cassette #1
        LDX     #$00
        BEQ     READ1
RDREC   LDA     #$FD         ; PB1 cassette motor on
        LDX     #$01
READ1   STX     RDTXT
        AND     SBD2
        STA     SBD2
        JSR     SETIRQ       ; errors return to the prompt
READ2   JSR     LEDSET       ; setup LED display with ID
        CLD                  ; just to be sure
;
SYNCA   LDA     TAPL         ; (again) from the start
        STA     RDLO
        LDA     TAPH
        STA     RDHI
        LDA     #$00
        STA     RDOVF
        LDA     #$80         ; wait for first CR
        STA     SKIPN
        JSR     VEBRTS       ; in KIM ROM, clears the checksum
;
        LDA     #$13         ; turn on input port from cassette
        STA     SBD          ;
;
SYNC    JSR     RDBIT        ; start reading a bit at a time
;
        LSR     TMP          ; shift into TMP
        ORA     TMP          ; and save it
        STA     TMP          ; and save it
        STA     SAD          ; place it on the LED
;
TST     CMP     #$16         ; is it a sync character?
        BNE     SYNC         ; if not keep trying
;
        JSR     RDCHT        ; in sync, read a character
        STA     SAD          ; display it on LED
        CMP     #$2A         ; is it the start of data?
        BNE     TST          ; if not loop again
;
        LDA     RDTXT        ; a record has no ID and address
        BNE     LOADIT
;
        JSR     RDBYT        ; read the tape ID
        CMP     ID           ; right ID?
        BEQ     RDID1
        TAY
        LDA     ID           ; ID 00 = any
        BEQ     RDID1
        TYA
        BEQ     RDID1        ; so is 00 on tape
        JSR     HEXOSP       ; print wrong ID
        JMP     READ2
;
RDID1   JSR     RDBYT        ; read the start address
        JSR     CHKT         ; include it in checksum
        JSR     RDBYT        ; address from tape is ignored
        JSR     CHKT
;
LOADIT  LDX     #$02         ; start to laod data as
READIT  JSR     RDCHT        ; ASCII characters
        CMP     #$2F         ; end of data symbol
        BEQ     ENDRD        ; so wind it up
;
        JSR     PACKT        ; pack the ASCII into hex
        BNE     RDERR        ; error in character read
        DEX                  ; count to two
        BNE     READIT       ; read second half
;
        JSR     CHKT         ; include in checksum
        JSR     RDSTO        ; store it
        JSR     LEDOUT       ; show ID on LED
        JMP     LOADIT
;
ENDRD   JSR     RDBYT        ; read checksum from tape
        CMP     CHKL         ; compare to calculated
        BNE     RDERR        ; and start over if wrong
        JSR     RDBYT        ; get second half of sum
        CMP     CHKH         ; and do the same with it
        BNE     RDERR
        JSR     RDOFF
        LDA     RDTXT
        BNE     RDRET
        LDY     RDHI         ; end of the text
        CPY     SOURCF
        BCC     ENDRD1
        DEC     RDHI         ; full, RDLO = 0
        DEC     RDLO
        STY     RDOVF
ENDRD1  LDY     #$00
        TYA
        STA     (RDLO),Y
        LDA     RDOVF
        BEQ     RDRET
        BRK                  ; ****<3B> Source overflow
        .BYTE   $3B
RDRET   RTS
;
RDERR   LDA     RDTXT        ; source: try the next copy
        BNE     RDERR1
        JMP     SYNCA
RDERR1  JSR     RDOFF        ; text: a line is lost
        BRK                  ; ****<C5> Tape read error
        .BYTE   $C5
;
RDOFF   LDA     #$06         ; turn off cassette #1
        ORA     SBD2
        STA     SBD2
        JMP     INIT         ; reset all ports
;
; store byte A from tape
; SKIPN: $80 = before the first CR, 3 and 2 = line number, 1 = first
;        character of a line, 0 = rest of the line, $40 = after the end
;
RDSTO   LDX     RDTXT
        BNE     RDSTO6
        LDX     SKIPN
        BEQ     RDSTO3
        BMI     RDSTO2
        CPX     #$40
        BEQ     RDRET
        DEC     SKIPN
        DEX
        BNE     RDRET        ; line number
        CMP     #EOF         ; end of file?
        BNE     RDSTO3
        STA     SKIPN        ; $40
        RTS
RDSTO2  CMP     #CR
        BNE     RDRET
        LDX     #$03
        STX     SKIPN
        RTS
RDSTO3  AND     #$7F
        BEQ     RDRET
        CMP     #CR
        BNE     RDSTO4
        LDX     #$03
        STX     SKIPN
RDSTO4  LDY     RDHI
        CPY     SOURCF
        BCS     RDSTO5
        LDY     #$00
        STA     (RDLO),Y
        INC     RDLO
        BNE     RDRET
        INC     RDHI
        RTS
RDSTO5  STY     RDOVF        ; no room
        RTS
RDSTO6  LDX     RDOVF        ; text record
        CPX     #LMAX+1
        BCS     RDRET
        STA     BUFFER,X
        INC     RDOVF
        RTS
;
; setup LED display with ID
;
LEDSET  LDA     ID           ; low digit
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
        STA     SAD
        RTS
;
; multiplex LED display during load
;
LEDOUT  LDX     LEDSEL
        LDA     #$00
        STA     SAD
        LDA     LEDSEL-$10,X
        STX     SBD
        STA     SAD
        INX
        LDA     LEDSEL-$10,X
        STA     LEDSEL
        RTS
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
; *************************
; * Subroutines           *
; *************************
;
; BRK in the editor or in a user program: print error number
;
ERROR   JSR     GETERR
        JSR     ERRPRT
        JMP     RESTRT
;
SETIRQ  LDA     #ERROR&$FF   ; setup IRQ to error routine
        STA     IRQVEC
        LDA     #ERROR/256
        STA     IRQVEC+1
        RTS
;
; A = error number, the byte after the BRK
;
GETERR  TSX     ; stack: 2 return address, 1 status,
        LDA     $0104,X      ;        2 address of BRK + 2
        STA     TXP
        LDA     $0105,X
        STA     TXP+1
        LDA     TXP
        BNE     GETERR1
        DEC     TXP+1
GETERR1 DEC     TXP
        LDY     #$00
        LDA     (TXP),Y
        STA     ERRCOD
        RTS
;
ERRPRT  PHA
        CLD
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
; print the text after the JSR, up to a $00. Changes A, Y
;
PRIMM   PLA
        STA     TXP
        PLA
        STA     TXP+1
        LDY     #$00
PRIMM1  INC     TXP
        BNE     PRIMM2
        INC     TXP+1
PRIMM2  LDA     (TXP),Y
        BEQ     PRIMM3
        JSR     OUTCH
        JMP     PRIMM1
PRIMM3  LDA     TXP+1
        PHA
        LDA     TXP
        PHA
        RTS
;
; Reset pointer to start of workspace, N = 0
;
RESB    LDA     #$FF
        STA     BLO
        LDX     SOURCE
        DEX
        STX     BHI
        LDA     #$00
        STA     NLO
        STA     NHI
        RTS
;
; N = N + 10 for tape, N = N + 1 for the rest
;
NADJ    LDA     #$10
        BNE     NADJA
NINC    LDA     #$01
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
; Find line LOPAR, HIPAR. N = its number, the pointer is before it
; returns n=1 if there are not so many lines
;
FNDLN   JSR     RESB         ; reset pointer
FNDLN1  JSR     NINC
        LDA     NLO
        CMP     LOPAR        ; compare LOPAR, HIPAR
        LDA     NHI
        SBC     HIPAR
        BCS     FNDLN3
FNDLN2  JSR     LOAD         ; look for CR
        BMI     FNDLN4
        CMP     #CR
        BNE     FNDLN2
        BEQ     FNDLN1
FNDLN3  LDA     #$00
FNDLN4  RTS
;
; Find the $00 after the source, last character in TMP3C, Y = 0
;
FNDND   JSR     RESB
        LDA     #CR
FNDND1  STA     TMP3C
        JSR     LOAD
        BPL     FNDND1
        LDY     #$00
        BEQ     INCBUF       ; always
;
; Fill buffer with next line, X = length without the CR
; Characters after the first LMAX are skipped
; returns n=1 if there are no more lines
;
BUFOUT  LDX     #$00
BUFOU1  JSR     LOAD
        BMI     BUFOU3
        CMP     #CR
        BEQ     BUFOU2
        CPX     #LMAX
        BCS     BUFOU1
        STA     BUFFER,X
        INX
        BNE     BUFOU1
BUFOU3  CPX     #$00         ; last line without CR?
        BEQ     BUFOU4
BUFOU2  LDA     #CR
        STA     BUFFER,X
        RTS
BUFOU4  LDA     #$FF
        RTS
;
; Load next character from workspace
; returns n=1 at the end, the pointer stays before the $00
;
LOAD    JSR     INCBUF
        LDY     SOURCF
        CPY     BHI
        BEQ     LOAD1
        LDY     #$00
        LDA     (BLO),Y
        BEQ     LOAD1
        AND     #$7F
        RTS
LOAD1   LDA     BLO          ; one back
        BNE     LOAD2
        DEC     BHI
LOAD2   DEC     BLO
        LDA     #$FF
        RTS
;
; Increment BLO, BHI
;
INCBUF  INC     BLO
        BNE     RETI
        INC     BHI
RETI    RTS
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
XRADVA  CLC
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
; ask the date for the page header
;
GETDAT  JSR     CRLF
        LDA     #$FF         ; pagemode off
        STA     PMODE
        JSR     PRIMM
        .TEXT   "ENTER DATE (DDMMYY) "
        .BYTE   0
        JSR     BUFIN        ; get date
        LDX     #$00
        LDY     #$00
GETDAT1 LDA     BUFFER,Y     ; and save 6 characters
        CMP     #CR
        BNE     GETDAT2
        LDA     #' '         ; less: spaces
        DEY
GETDAT2 STA     DATE,X
        INY
        INX
        CPX     #$06
        BNE     GETDAT1
        RTS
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
        AND     #$1F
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
;
; reset symbol table and XREF
;
ASMBLR  LDA     #$00
        STA     XRFLG
        STA     ELO
        STA     XRNUMH
        STA     XRNUML
        STA     XRPL
        STA     XRENDL
        STA     MEMF
        LDA     XREF         ; XREF pointer = XREF start
        STA     XRPH
        STA     XRENDH
        LDA     SYMBOL
        STA     EHI
;
        JSR     PRIMM
        .TEXT   " PASS 1 "
        .BYTE   0
        LDA     #$FF         ; set Pass 1
        STA     PASS
;
; next file: text in memory, next of a group of ID's, or ask for ID's
;
IDAS    LDA     MEMF
        BEQ     GETID
        CMP     #$02
        BCC     GETIT2       ; memory is done
MEMSRC  LDA     #$01
        STA     MEMF
        LDA     #$00         ; ID 00 = text in memory
        STA     ID
        BEQ     NOERID
;
GETID   INC     LOPAR+2
        LDA     HIPAR+2      ; Auto ID
        CMP     LOPAR+2
        BCC     GETIT
        LDA     LOPAR+2
        STA     ID
        JMP     NOERID
;
GETIT   LDA     PASS         ; prompt . when nothing is printed
        BNE     GETIT1
        LDA     PRFLAG
        BEQ     GETIT1
        LDA     #'.'
        JSR     OUTCH
GETIT1  JSR     BUFIN        ; input ID
        LDA     BUFFER       ; input
        CMP     #CR
        BNE     NENDID
        LDA     PASS         ; Return, end of this pass
        BEQ     GETIT2
        LDA     CTR          ; but as first answer in pass 1:
        BEQ     MEMSRC       ; assemble the text in memory
GETIT2  JMP     ENDID
;
NENDID  LDX     BUFFER+1
        JSR     PACKX        ; pack ID
        BNE     ERID1
        STA     LOPAR+2
        STA     ID
        STA     HIPAR+2
        LDA     BUFFER+2
        CMP     #','
        BNE     NOERID       ; more than 1
        LDA     BUFFER+3
        LDX     BUFFER+4
        JSR     PACKX        ; PAack ID 2
        STA     HIPAR+2
        BEQ     NOERID
;
ERID1   LDA     #'?'
        JSR     OUTCH
        JMP     GETIT
;
NOERID  LDA     #$01         ; not the first any more
        STA     CTR
        LDA     ID
        BEQ     OKRD
        JSR     RDSRC        ; set load address and read file
;
OKRD    JSR     RESB         ; reset BLO
        LDA     #$FF
        STA     PCALO        ; object output reset
        LDX     OBJECT
        DEX
        STX     PCAHI
;
; Entry to continue from break
;
ERRTRY  LDX     #$FF         ; Reset stack and IRQ
        CLI
        TXS
        LDA     #ERRORA&$FF
        STA     IRQVEC
        LDA     #ERRORA/256
        STA     IRQVEC+1
;
        JSR     NINC         ; Get N of line
        JSR     BUFOUT       ; Put line on buffer
        BMI     ASMBLD
        JSR     EJCHK        ; .EJECT pseudo op?
;
        JSR     INTRP
        JSR     DECODE       ; decode op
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
; end of a file
;
ASMBLD  LDX     PASS         ; pass 2 = 0
        BNE     IDXS
;
        LDA     PAGFIL       ; page/file: fill page
        BEQ     ASMDO3
        LDA     CLRSCR
        BEQ     ASMDO1
        LDA     #$FF
        STA     PGN
        BNE     ASMDO3
ASMDO1  LDA     LOPAR+2      ; not after the last one
        CMP     HIPAR+2
        BCS     ASMDO3
ASMDO2  LDA     PGN
        CMP     #$FF
        BEQ     ASMDO3
        JSR     CRLFA
        INC     PGN
        BNE     ASMDO2
ASMDO3  LDA     SAVE
        BNE     IDXS
;
        INC     SAVIDB       ; Save object code
        LDA     SAVIDB
        STA     ID
        LDA     #$00
        STA     SAL
        LDA     OBJECT
        STA     SAH
        SEC                  ; PCA is the last byte
        LDA     PCALO
        ADC     #$00
        STA     EAL
        LDA     PCAHI
        ADC     #$00
        STA     EAH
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
        BNE     PASS2
;
; end of assembly
;
        LDA     XRFLG        ; XREF: print the table, as command T4
        BNE     ASMEND0
        LDA     PRFLAG       ; first fill the page for a printer
        ORA     CLRSCR
        BNE     ASMENDX
        JSR     FFEED
ASMENDX LDA     #$04
        STA     LOPAR
        JMP     TCMD
ASMEND0 LDA     PRFLAG       ; print flag on?
        BNE     ASMEND2
ASMEND1 LDA     CLRSCR       ; only for a printer (J or U on):
        ORA     PAGFIL
        BEQ     ASMEND2
        JSR     FFEED        ; new page
        JSR     CR3          ; skip 3 lines
ASMEND2 JMP     RESTRT
;
; Entry for Pass 2
;
PASS2   LDA     #$00         ; pass = 2 (00)
        STA     PASS
        STA     PAGE
        STA     PGN
        STA     LOPAR+2      ; ask for ID's again
        STA     HIPAR+2
        ASL     MEMF         ; or use the text in memory again
        BEQ     PASS2A
        JSR     CRLF         ; behind the last error
PASS2A  JSR     PRIMM
        .TEXT   " PASS 2 PRINT? "
        .BYTE   0
        JSR     YSNOB
        BNE     NOPRT        ; set print flag
        LDA     #$00
NOPRT   STA     PRFLAG
;
ERISD   JSR     PRIMM
        .TEXT   " XREF? "
        .BYTE   0
        JSR     YSNOB        ; answer Y?
        BNE     ASKXRF
        LDA     #$00
ASKXRF  STA     XRFLG        ; XREF flag, 0 is XREF on
        JSR     PRIMM
        .TEXT   " SAVE ID= "
        .BYTE   0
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
; get an answer, z=1 if it is Y
;
YSNOB   JSR     BUFIN
        LDA     BUFFER
        CMP     #'Y'
        RTS
;
; Get one word from buffer
;
GET     LDA     BUFFER,Y
        CMP     #CR          ; end?
        BNE     ST
        DEY
        LDA     #' '         ; fill blanks
ST      CPX     #$1D         ; long word: do not write behind it
        BCS     ST1
        STA     LABEL,X
        INX
ST1     INY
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
FNDSBL  LDA     #$00
        STA     SXH
        STA     SLO          ; reset SLO, SHI
        LDA     SYMBOL
        STA     SHI
        JSR     TSTSYM       ; empty table?
        BCS     NOTFND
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
NOTFND  LDA     #$FF
        RTS                  ; symbol not found
;
; carry clear if the table of X (0: SLO, $16: XLO) is not at the end
;
TSTSYM  LDX     #$00
TSTSYX  LDA     #$00
        JMP     DADA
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
        JSR     FNDSBL       ; check for duplicate
        BNE     OK
        BRK                  ; ***<6F> Duplicate symbol
        .BYTE   $6F
;
OK      LDA     EHI          ; the source is behind the table
        CMP     ENDSYM
        BCC     OK1
        BRK                  ; ***<A4> Table overflow
        .BYTE   $A4
OK1     LDY     #$00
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
;
; store symbol number in symbol table and XREF
;
ADTABL  LDX     #$00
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
        JMP     DADX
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
; Error routine: print error, the line, and continue
;
ERRORA  JSR     GETERR
        JSR     ERRPRT
        JSR     OUTSP
        LDA     ID
        JSR     HEXOUT
        LDA     #'-'
        JSR     OUTCH
        JSR     NOUT
        INC     PGN
        LDA     #$00
        STA     OP           ; clear object code
        STA     OP+1
        STA     OP+2
        LDA     ERRCOD
        CMP     #$A8         ; <A8> undefined symbol
        BEQ     ERRA1        ; keeps the instruction length
        CMP     #$F6         ; <F6> range error
        BEQ     ERRA1
        LDA     #$02         ; others: 3 byte instruction
        STA     LENGTH
ERRA1   LDA     PRFLAG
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
        .BYTE   $E2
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
        .BYTE   $07
HERE    TYA
        CMP     #$35         ; check for errors
        BNE     ORDIN
        CPX     #$06
        BEQ     VERIF
;
ORDIN   CMP     #$3D
        BNE     ORDB
        CPX     #$07
        BEQ     VERIF        ; (LDXY)
;
ORDB    CMP     LOM,X
        BCC     ERRI
        CMP     HIM,X
        BCC     VERIF
ERRI    BRK     ; ***<23> illegal address mode
        .BYTE   $23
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
; get hex value for argument
;
GETARG  LDA     ARGIN
        CMP     #' '
        BEQ     RETPCA       ; No arg
        CMP     #'$'
        BNE     GETAR1
        JMP     GHEX         ; hex arg
GETAR1  CMP     #'''
        BNE     GETAR2
        JMP     ASCI         ; ascii arg
GETAR2  LDA     #$38
        STA     SXL          ; symbolic arg
        JSR     FNDSBL       ; look it up
        BEQ     OKSA
        BRK                  ; ***<A8> undefined symbol
        .BYTE   $A8
;
OKSA    LDA     (SLO),Y
        STA     OP+1
        INY
;
; error when a zero page only addressing mode
; has an operand above $00FF
;
ZPCHK   LDA     (SLO),Y
        STA     OP+2
        BEQ     XRREF
        LDA     OP
        AND     #$0F
        BEQ     XRREF
        CMP     #$01
        BEQ     ZPCHK1
        CMP     #$07
        BPL     XRREF
        CMP     #$04
        BMI     XRREF
ZPCHK1  BRK     ; ***<B6> not in zero page
        .BYTE   $B6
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
;
; operators < and > after a symbol
;
        LDA     BUFFER,Y
        CMP     #'<'
        BNE     LOHI3
        LDA     #'-'
LOHI1   PHA
        LDA     OP+2
        STA     OP+1
        LDA     #$00
        STA     OP+2
        PLA
        JMP     OKSA3
LOHI3   CMP     #'>'
        BNE     OKSA3
        LDA     #'+'
        BNE     LOHI1
OKSA3   CMP     #'/'
        BEQ     ONE
        CMP     #'+'
        BEQ     POFF
        CMP     #'-'
        BEQ     PMIN
        RTS
PMIN    DEC     OP+2
POFF    AND     #$02
        PHA
        INY
        LDA     BUFFER,Y     ; check offset syntax: no blank allowed
        CMP     #' '
        BNE     OFFCH2
OFFCH1  BRK     ; ***<C1> offset must have 2 digits
        .BYTE   $C1
OFFCH2  INY
        LDX     BUFFER,Y
        CPX     #$20
        BEQ     OFFCH1
        JSR     PACKX
        PLP
        BEQ     PLUSO
        EOR     #$FF
        SEC
PLUSO   LDX     #$09
        JMP     DADA1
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
;
        LDY     #$00
TIT     LDA     TITLE,Y      ; title
        JSR     OUTCHA
        INY
        CPY     #$06
        BNE     TIT
;
        JSR     HEADER       ; print header with date
        LDA     PAGE         ; page number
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
NOCOMN  LDA     OP           ; * operation?
        CMP     #$FA
        BEQ     PRTPC1
        LDA     PCHI         ; no, print PC
        JSR     HEXR
        LDA     PCLO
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
; value instead of PC for * (equate) lines
;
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
;
; relative branch wrapping around $FFFF/$0000
;
        LDA     OP+2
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
        STA     OP+1
        LDA     OP+2
        SBC     PCHI
        JMP     RELAD2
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
RELAD2  LDA     OP+1
        BCS     PLUS
        BMI     RETREL
;
EREL    BRK     ; ***<F6> range error
        .BYTE   $F6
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
; check address mode against instruction
;
ADMCHK  JSR     MODCHK
        JMP     RELAD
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
        BRK                  ; ***<74> argument missing
        .BYTE   $74
MODCHK2 LDA     ARGIN        ; no argument allowed
        CMP     #' '
        BEQ     MODCHK3
        BRK                  ; ***<7B> argument not allowed
        .BYTE   $7B
MODCHK3 RTS
;
; EJECT pseudo op: new page
;
EJCHK   LDX     #$04         ; EJECT?
EJCHK1  LDA     BUFFER,X
        CMP     EJMSG,X
        BNE     EJCH5
        DEX
        BPL     EJCHK1
        LDA     PASS
        BNE     EJCH4
        LDA     PGN
        CMP     #$FF
        PHP
        LDA     #$20
        STA     OPIN
        LDA     #$00
        STA     YCOM
        JSR     PRINT
        PLP
        BEQ     EJCH4
        LDA     CLRSCR
        BNE     EJCH1
        LDA     PAGFIL       ; fill the page for a printer?
        BNE     EJCH2
EJCH1   LDA     #$FF         ; next line starts a new page
        STA     PGN
        BNE     EJCH4
EJCH2   LDA     PGN
        CMP     #$FF
        BEQ     EJCH4
        JSR     CRLFA
        INC     PGN
        BNE     EJCH2
EJCH4   JMP     ERRTRY
EJCH5   RTS
EJMSG   .TEXT   "EJECT"
;
; *************************
; * Pages and tables      *
; *************************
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
        RTS
NEWPAG1 LDA     PRFLAG       ; 3 x CRLF when print on
        BNE     NEWPAG2
        JSR     CR3
NEWPAG2 RTS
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
; new page on printer: form feed or fill page
;
FFEED   LDA     CLRSCR       ; clear screen mode?
        BEQ     FFEED2
        JSR     CRLF
        LDA     #FORMF       ; form feed
        JSR     OUTCHA
        JSR     WAIT
FFEED1  RTS
FFEED2  LDA     PAGFIL       ; page mode for a printer?
        BEQ     FFEED1
FFEED3  INC     PGN          ; fill page with CRLF
        BPL     FFEED1
        JSR     CRLF
        JMP     FFEED3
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
; print page header with date
;
HEADER  LDA     PRFLAG       ; print on?
        BNE     HEADER1
        JSR     PRIMM
        .TEXT   "    MICRO-WARE ASSEMBLER 65XX-1.0"
        .BYTE   0
        JSR     PDATE
        JMP     PPAGE
HEADER1 RTS
;
; print date
;
PDATE   JSR     OUTSP
        JSR     OUTSP
        LDX     #$00
PDATE1  LDA     DATE,X
        JSR     OUTCH
        INX
        CPX     #$06
        BNE     PDATE1
        JSR     OUTSP
        JMP     OUTSP
PPAGE   JSR     PRIMM
        .TEXT   "PAGE "
        .BYTE   0
        RTS
;
; sort symbol table, T and T4 alphabetical, T1 and T5 address
;
SSORT   JSR     SETSY
        LDX     #$16
        JSR     TSTSYX       ; less than 2 symbols?
        BCS     SSORT7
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
SSORT7  RTS
;
; sort XREF table on symbol number, ID and line number
;
XSORT   JSR     XRINIT
        LDX     #$02
        LDA     #$00
        JSR     XRADVA       ; less than 2 entries?
        BCS     XSORT6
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
XSORT6  RTS
;
; print symbol table with cross references
;
XPRINT  JSR     SETSY
        JSR     THEAD
        JSR     TSTSYM       ; empty table?
        BCS     XPRINT7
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
        JMP     HEXAX
;
; print symbol table without XREF
;
SPRINT  JSR     SETSY
        JSR     THEAD
        JSR     TSTSYM       ; empty table?
        BCS     SPRINT4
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
SPRINT4 RTS
;
; next line, new page when full
;
TNEWLN  INC     TLINES
        BMI     TNEWLN1
        JMP     THEAD
TNEWLN1 JMP     CRLF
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
SYMHDR  JSR     PRIMM
        .BYTE   CR
        .TEXT   "    SYMBOL TABLE "
        .BYTE   0
        LDA     SYMBOL
        LDX     #$00
        JSR     HEXSP
        LDA     EHI
        LDX     ELO
        JMP     HEXAX
;
; print date and page number
;
PGHDR   JSR     PDATE
        JSR     PPAGE
        LDA     TPAGE        ; page number + 1 decimal
        SED
        CLC
        ADC     #$01
        CLD
        STA     TPAGE
        JSR     HEXOUT
        JMP     CR3
;
; *************************
; * Tables for assembler  *
; *************************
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
NONE    JMP     PCADJ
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
        JSR     TSTSYM       ; empty table?
        BCS     NOSYM
;
SRCH    LDY     #$04
        LDA     (SLO),Y
        CMP     XCLO
        BNE     INC          ; search table
        INY
        LDA     (SLO),Y
        CMP     XCHI
        BNE     INC
        JMP     DPSYM        ; print table
;
INC     JSR     DADS
        BCC     SRCH
;
NOSYM   LDY     SPCNT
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
; *****************************
; * Input and Output Routines *
; * For the MCRO-ADE system   *
; *****************************
;
; print line number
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
HEXOUT  PHA     ; save input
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
        JSR     INCH         ; wait for a key
        CMP     #ESC         ; was escape key entered?
        BNE     ON           ; if not continue in page mode
        LDA     #$FF
        STA     PMODE        ; turn off pagemode
;
ON      LDX     SCRLEN       ; reset linecounter to - screen length
        STX     COUNTL
;
NOPG    LDA     #CR          ; print CR
        JSR     OUTPUT
#IF NULLS > 0
        LDX     #NULLS       ; print nulls after it
        STX     XRSAV
CRPAD   LDA     #$00
        JSR     OUTPUT
        DEC     XRSAV
        BNE     CRPAD
#ENDIF
        LDA     #LF          ; print linefeed
NOCR    JSR     OUTPUT       ; so print it
;
; routine to test for break during I/O
;
BRKTST  BIT     SAD          ; test input port of 6530
        BPL     BREAK        ; if PB7 is 0
        LDX     XTMP         ; seek hidden X and Y
        LDY     YTMP
        RTS
;
BREAK   BIT     SAD          ; wait until key is released
        BPL     BREAK
        JMP     RESTRT       ; then go to editor
;
; routine to input an ASCII character, no echo
; returns it in accumulator
;
INCH    JSR     KEYBRD       ; keeps X and Y
        AND     #$7F         ; strip parity bit
        RTS
;
; subroutine to fill buffer from keyboard input
; lower case becomes upper case
;   Return      ready
;   BS, DEL     delete last character
;   CTRL-U      delete all
;   CTRL-E      the rest of the previous contents again
;   CTRL-C      stop, back to the prompt
;
BUFIN   LDY     #$00         ; reset buffer counter
INB     JSR     INCH         ; get character input
        CMP     #CR          ; was this the end?
        BEQ     ENDBU
        CMP     #CTRLC
        BNE     INB1
        JMP     RESTRT
INB1    CMP     #CTRLE       ; was it CTRL-E?
        BEQ     OVX          ; yes goto OVR function
        CMP     #BS
        BEQ     DELCH
        CMP     #DEL
        BEQ     DELCH
        CMP     #CTRLU
        BEQ     DELLN
        CMP     #' '
        BCC     INB          ; other control characters
        CMP     #'a'
        BCC     INB2
        CMP     #'z'+1
        BCS     INB2
        SBC     #$1F         ; C = 0: to upper case
INB2    CPY     #$3A         ; allow only 58 characters
        BCS     INB
        STA     BUFFER,Y     ; just an ordinary character
        INY                  ; increment pointer
        JSR     OUTCH        ; print it
        JMP     INB
ENDBU   STA     BUFFER,Y
        JMP     CRLF
;
DELCH   JSR     DELONE
        JMP     INB
DELLN   JSR     DELONE
        BPL     DELLN
        BMI     BUFIN        ; always
;
; delete last character, n=1 if there is none
;
DELONE  DEY
        BMI     DELON1
        LDA     #BS
        JSR     OUTCH
        JSR     OUTSP
        LDA     #BS
        JSR     OUTCH
        TYA
        RTS
DELON1  INY
        LDA     #$FF
        RTS
;
OVX     LDA     BUFFER,Y     ; get character in buffer
        CMP     #' '         ; is it the end?
        BCC     INB          ; if so get new addition
        JSR     OUTCH        ; show what it is
        INY                  ; on to next character
        CPY     #$3A         ; but don't get carried ways!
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
;*****************************************************************
;
;  KIMEDIT - full screen text editor for the KIM-1, VT100, 80 x 24
;
;  EDITS   JSR with A = 0: new text, A = 1: text in the area.
;          Returns after ^Q, TXTEN is the address of the end.
;          Page zero used by the editor is saved and restored.
;          EDLIN <> 0: start at this line, BCD
;
;  This is KIMEDIT.ASM without the start from the monitor. CNT, TMP,
;  CLEAR and PAGE have an E before the name here. Tab, ^W, EDLIN
;  and MAXCOL are different
;
;  The text: ASCII, each line ends with CR ($0D), after the last
;  character there is a $00. It starts at TXTB. While editing the
;  text has a gap at the cursor, after ^Q it is in one piece.
;
;  Keys (change them in KEYTAB)
;    arrows  ^E ^X ^S ^D   up, down, left, right
;    Home End      ^A ^Z   begin, end of line
;    PgUp PgDn     ^U ^P   page up, down
;    Ctrl-Home Ctrl-End ^T ^Y   begin, end of the text
;    Backspace     ^H      delete before the cursor
;    Del                   delete under the cursor
;    Ins           ^J      insert or overwrite, INS or OVR is on the
;                          last row. Return and paste always insert
;    Tab                   one space, the field separator of Micro-ADE
;    ^B            mark: start selecting with the cursor keys, again:
;                  stop. Shift with a cursor key also selects
;    ^C ^K ^V      copy, cut, paste
;    ^F ^G ^R      find, find next, replace
;    ^N            new text
;    ^W            save: store the text in the source buffer
;    ^O            load (open) a text from another place in memory
;    ^L            go to a line, asks for the number. Only Return: draw
;                  the screen
;    ^Q            quit
;  The cursor keys may send VT100 codes (ESC [ A) or the WordStar
;  codes ^E ^X ^S ^D, like the console of the KIM-1 Simulator.
;  Lines can be 120 characters, the screen moves sideways.
;  In a question Return is ready, ^C stops.
;
;*****************************************************************
;
INSLIN  .EQU    0            ;how Return moves the rows below down
                             ;0: print them again, always works, slow
                             ;1: ESC [1L, all newer terminals
                             ;2: ESC M, a real VT100
EDZP    .EQU    $D4          ;page zero, 18 bytes, is restored
;
;  KIM-1
;
;                            bit 0 of SBD = 0 suppresses the echo
KIMGET  .EQU    $1E5A        ;read a character
KIMPUT  .EQU    $1EA0        ;print a character
;
;  Page zero
;
GAPLO   .EQU    EDZP         ;cursor: first free byte of the gap
GAPHI   .EQU    EDZP+2       ;first character after the gap
PTR     .EQU    EDZP+4       ;address of a character
LPTR    .EQU    EDZP+6       ;its address as if the gap is not there
SELLO   .EQU    EDZP+8       ;selection, as LPTR
SELHI   .EQU    EDZP+10      ;selection end + 1
ETMP    .EQU    EDZP+12
ECNT    .EQU    EDZP+14
DST     .EQU    EDZP+16
ZPLEN   .EQU    18
;
TXROWS  .EQU    23           ;lines of text on the screen
WIDTH   .EQU    79           ;columns used
MAXCOL  .EQU    LMAX         ;longest line that can be typed
INMAX   .EQU    30           ;longest answer to a question
;
;  Key codes of GETKEY, above ASCII
;
KUP     .EQU    $80
KDOWN   .EQU    $81
KRIGHT  .EQU    $82
KLEFT   .EQU    $83
KHOME   .EQU    $84
KEND    .EQU    $85
KPGUP   .EQU    $86
KPGDN   .EQU    $87
KDEL    .EQU    $88
KTOP    .EQU    $89
KBOT    .EQU    $8A
KINS    .EQU    $8B
;
KGET    .EQU    KEYBRD       ;read a character, no echo, keeps X, Y
KPUT    .EQU    SCREEN       ;print a character, keeps A, X, Y
;
;  Set by the E command. The first 6 words are also the table of
;  CHKADR
;
CHKTAB  .WORD   ORIGIN,EDLAST ;the program itself, do not change
TXTB    .WORD   PGSRC*256    ;text area
TXTE    .WORD   PGXRF*256
CLPB    .WORD   EDLAST       ;cut and paste area
CLPE    .WORD   PGSYM*256
TXTEN   .WORD   PGSRC*256    ;out: address of the $00 after the text
EDLIN   .WORD   $0000        ;in: line number to start at, 0 = begin
;
; --------------------------------------------------------------
;  KIMIN   read a character in A without echo
;  KIMOUT  print A
;  The routines of the KIM change Y
; --------------------------------------------------------------
KIMIN   TYA
        PHA
        TXA
        PHA
        LDA     SBD          ;echo off
        AND     #$FE
        STA     SBD
        JSR     KIMGET
        AND     #$7F
        STA     IOSAV
        LDA     SBD          ;echo on
        ORA     #$01
        STA     SBD
        JMP     IORET
KIMOUT  STA     IOSAV
        TYA
        PHA
        TXA
        PHA
        LDA     IOSAV
        JSR     KIMPUT
IORET   PLA
        TAX
        PLA
        TAY
        LDA     IOSAV
        RTS
;
; --------------------------------------------------------------
;  EDITS   the editor. A = 0: new text, else the text in memory
; --------------------------------------------------------------
EDITS   CLD
        PHA
        LDX     #ZPLEN-1     ;save page zero
EDSAV   LDA     EDZP,X
        STA     ZPSAV,X
        DEX
        BPL     EDSAV
        LDA     #$00         ;clear the variables
        LDX     #VAREND-VARS-1
EDCLR   STA     VARS,X
        DEX
        BPL     EDCLR
        JSR     ECLEAR        ;empty text
        JSR     SCRINI
        PLA
        BEQ     EDMAIN
        JSR     OPNOLD       ;text in memory
        BCC     EDGO
        LDA     #MNONE&$FF
        LDX     #MNONE/256
        JSR     MSGOUT
        JMP     EDMAIN
EDGO    LDA     EDLIN        ;go to a line?
        STA     ECNT
        LDA     EDLIN+1
        STA     ECNT+1
        ORA     ECNT
        BEQ     EDMAIN
        JSR     CLING
EDMAIN  JSR     UPDATE       ;screen up to date
        LDA     KEY
        STA     LASTK
        JSR     GETKEY
        STA     KEY
        LDA     MSGF         ;a message is replaced after a key
        BEQ     EDM1
        LDA     #$02
        STA     MSGF
EDM1    LDA     ROW
        STA     OLDROW
        LDA     ROW+1
        STA     OLDROW+1
        JSR     DOKEY
        LDA     QUITF
        BEQ     EDMAIN
;
        JSR     TOBOT        ;close the gap
        LDY     #$00
        TYA
        STA     (GAPLO),Y
        LDA     GAPLO
        STA     TXTEN
        LDA     GAPLO+1
        STA     TXTEN+1
        LDA     #SEXIT&$FF   ;normal screen
        LDX     #SEXIT/256
        JSR     PRSTR
        LDX     #ZPLEN-1     ;restore page zero
EDRES   LDA     ZPSAV,X
        STA     EDZP,X
        DEX
        BPL     EDRES
        RTS
;
; --------------------------------------------------------------
;  DOKEY   execute KEY
; --------------------------------------------------------------
DOKEY   LDA     KEY
        BMI     DOK1
        CMP     #$7F
        BEQ     DOK1
        CMP     #$20
        BCC     DOK1
        JMP     INSCH        ;a character
DOK1    LDX     #$00
DOK2    LDY     KEYTAB,X
        BEQ     DOK4         ;end of the table
        TYA
        CMP     KEY
        BEQ     DOK3
        INX
        INX
        INX
        BNE     DOK2
DOK3    LDA     KEYTAB+1,X
        STA     ETMP
        LDA     KEYTAB+2,X
        STA     ETMP+1
        JMP     (ETMP)
DOK4    RTS
;
;  key, routine
;
KEYTAB  .BYTE   KUP
        .WORD   CUP
        .BYTE   $05          ;^E
        .WORD   CUP
        .BYTE   KDOWN
        .WORD   CDOWN
        .BYTE   $18          ;^X
        .WORD   CDOWN
        .BYTE   KLEFT
        .WORD   CLEFT
        .BYTE   $13          ;^S
        .WORD   CLEFT
        .BYTE   KRIGHT
        .WORD   CRIGHT
        .BYTE   $04          ;^D
        .WORD   CRIGHT
        .BYTE   KHOME
        .WORD   CHOME
        .BYTE   $01          ;^A
        .WORD   CHOME
        .BYTE   KEND
        .WORD   CEND
        .BYTE   $1A          ;^Z
        .WORD   CEND
        .BYTE   KPGUP
        .WORD   CPGUP
        .BYTE   $15          ;^U
        .WORD   CPGUP
        .BYTE   KPGDN
        .WORD   CPGDN
        .BYTE   $10          ;^P
        .WORD   CPGDN
        .BYTE   KTOP
        .WORD   CTOP
        .BYTE   $14          ;^T
        .WORD   CTOP
        .BYTE   KBOT
        .WORD   CBOT
        .BYTE   $19          ;^Y
        .WORD   CBOT
        .BYTE   $08          ;^H
        .WORD   CBS
        .BYTE   $7F          ;Backspace on many terminals
        .WORD   CBS
        .BYTE   KDEL
        .WORD   CDEL
        .BYTE   KINS
        .WORD   COVER
        .BYTE   $0A          ;^J
        .WORD   COVER
        .BYTE   $0D          ;Return
        .WORD   CENTER
        .BYTE   $09          ;Tab
        .WORD   CTAB
        .BYTE   $02          ;^B
        .WORD   CMARK
        .BYTE   $03          ;^C
        .WORD   CCOPY
        .BYTE   $0B          ;^K
        .WORD   CCUT
        .BYTE   $16          ;^V
        .WORD   CPASTE
        .BYTE   $06          ;^F
        .WORD   CFIND
        .BYTE   $07          ;^G
        .WORD   CNEXT
        .BYTE   $12          ;^R
        .WORD   CREPL
        .BYTE   $0E          ;^N
        .WORD   CNEW
        .BYTE   $17          ;^W
        .WORD   CSAVE
        .BYTE   $0F          ;^O
        .WORD   CLOAD
        .BYTE   $0C          ;^L
        .WORD   CLINE
        .BYTE   $11          ;^Q
        .WORD   CQUIT
        .BYTE   $00          ;end, room for 85 keys
;
; --------------------------------------------------------------
;  GETKEY  read a key in A. Cursor keys are ESC [ or ESC O, up to
;          two numbers and a letter or ~. SHIFT <> 0 with Shift
; --------------------------------------------------------------
GETKEY  LDA     #$00
        STA     SHIFT
        STA     PAR1
        STA     PAR2
        JSR     KGET
        CMP     #$1B
        BEQ     GETK0
        RTS
GETK0   JSR     KGET
        CMP     #'['
        BEQ     GETK1
        CMP     #'O'
        BNE     GETKEY       ;unknown, ignore
GETK1   JSR     KGET
        CMP     #$3B         ;second number
        BNE     GETK2
        LDA     PAR2
        STA     PAR1
        LDA     #$00
        STA     PAR2
        INC     SHIFT        ;two numbers
        BNE     GETK1
GETK2   CMP     #'0'
        BCC     GETKEY
        CMP     #':'
        BCS     GETK3
        AND     #$0F
        LDX     PAR2
        BEQ     GETKD
        LDA     #$09         ;two digits: function keys, not used
GETKD   STA     PAR2
        BPL     GETK1
GETK3   STA     KEY
        LDX     SHIFT        ;one number: PAR2 to PAR1
        BNE     GETK4
        LDA     PAR2
        STA     PAR1
        STX     PAR2
GETK4   LDA     PAR2         ;2 = Shift, 5 = Ctrl, 6 = both
        LDY     #$00
        CMP     #$02
        BEQ     GETK5
        CMP     #$06
        BNE     GETK6
GETK5   INY
GETK6   STY     SHIFT
        LDX     #GETKTE-GETKTB-2
        LDA     KEY
        CMP     #'~'
        BNE     GETK7
        LDA     PAR1         ;ESC [ number ~
GETK7   CMP     GETKTB,X
        BEQ     GETK8
        DEX
        DEX
        BPL     GETK7
        JMP     GETKEY       ;unknown, ignore
GETK8   LDA     PAR2
        CMP     #$05         ;Ctrl
        LDA     GETKTB+1,X
        BCC     GETK9
        CMP     #KHOME
        BEQ     GETKC
        CMP     #KEND
        BNE     GETK9
GETKC   CLC     ;KHOME, KEND to KTOP, KBOT
        ADC     #KTOP-KHOME
GETK9   RTS
GETKTB  .BYTE   'A',KUP,'B',KDOWN,'C',KRIGHT,'D',KLEFT
        .BYTE   'H',KHOME,'F',KEND
        .BYTE   1,KHOME,7,KHOME,4,KEND,8,KEND
        .BYTE   2,KINS,3,KDEL,5,KPGUP,6,KPGDN
GETKTE
;
; --------------------------------------------------------------
;  Text. The cursor is at the gap, so moving the cursor moves
;  characters over the gap.
;
;  FWD     move over the next character, in A. C=1 at the end
;  BACK    move back over a character, in A. C=1 at the begin
;  Both keep X and count lines in ROW
; --------------------------------------------------------------
FWD     JSR     ATEND
        BCS     FWD3
        LDY     #$00
        LDA     (GAPHI),Y
        STA     (GAPLO),Y
        INC     GAPHI
        BNE     FWD1
        INC     GAPHI+1
FWD1    JSR     INCLO
        CMP     #$0D
        BNE     FWD2
        INC     ROW
        BNE     FWD2
        INC     ROW+1
FWD2    CLC
FWD3    RTS
;
BACK    JSR     DELLO
        BCS     BACK2
        PHA
        LDA     GAPHI
        BNE     BACK1
        DEC     GAPHI+1
BACK1   DEC     GAPHI
        PLA
        STA     (GAPHI),Y
BACK2   RTS
;
;  DELLO   delete the character before the cursor, returns it in
;          A, Y = 0. C=1 at the begin
DELLO   LDA     GAPLO
        CMP     TXTB
        BNE     DELL1
        LDA     GAPLO+1
        CMP     TXTB+1
        BEQ     DELL4        ;C=1
DELL1   LDA     GAPLO
        BNE     DELL2
        DEC     GAPLO+1
DELL2   DEC     GAPLO
        LDY     #$00
        LDA     (GAPLO),Y
        CMP     #$0D
        BNE     DELL3
        PHA
        LDA     ROW
        BNE     DELL5
        DEC     ROW+1
DELL5   DEC     ROW
        PLA
DELL3   CLC
DELL4   RTS
;
INCLO   INC     GAPLO
        BNE     INCLO1
        INC     GAPLO+1
INCLO1  RTS
;
;  PUTTXT  insert A before the cursor. C=1 if the text is full.
;          One byte stays free for the $00 at the end. Keeps X
PUTTXT  PHA
        SEC
        LDA     GAPHI
        SBC     GAPLO
        TAY
        LDA     GAPHI+1
        SBC     GAPLO+1
        BNE     PUTT1
        CPY     #$02
        BCS     PUTT1
        PLA
        SEC
        RTS
PUTT1   PLA
        LDY     #$00
        STA     (GAPLO),Y
        JSR     INCLO
        CMP     #$0D
        BNE     PUTT2
        INC     ROW
        BNE     PUTT2
        INC     ROW+1
PUTT2   CLC
        RTS
;
;  ATEND   C=1 if the cursor is at the end of the text
;  ATEOL   C=1 if it is at the end of a line. Both keep X
ATEND   LDA     GAPHI
        CMP     TXTE
        BNE     ATEND1
        LDA     GAPHI+1
        CMP     TXTE+1
        BEQ     ATEND2       ;C=1
ATEND1  CLC
ATEND2  RTS
ATEOL   JSR     ATEND
        BCS     ATEOL1
        LDY     #$00
        LDA     (GAPHI),Y
        CMP     #$0D
        BEQ     ATEOL1       ;C=1
        CLC
ATEOL1  RTS
;
;  TOTOP, TOBOT, TOPOS  move the cursor to the begin, to the end or
;          to position SAVPOS (as LPTR). Faster than FWD and BACK
TOPOS   LDA     GAPLO
        CMP     SAVPOS
        LDA     GAPLO+1
        SBC     SAVPOS+1
        BCC     TOPOS1       ;forward
        LDA     SAVPOS
        LDX     SAVPOS+1
        JMP     MOVBCK
TOPOS1  LDA     SAVPOS       ;add the gap
        ADC     GAPHI        ;C = 0
        TAY
        LDA     SAVPOS+1
        ADC     GAPHI+1
        TAX
        TYA
        SEC
        SBC     GAPLO
        TAY
        TXA
        SBC     GAPLO+1
        TAX
        TYA
        JMP     MOVFWD
TOBOT   LDA     TXTE
        LDX     TXTE+1
;
;  MOVFWD  forward until GAPHI = A, X
MOVFWD  STA     LIMIT
        STX     LIMIT+1
        LDY     #$00
MOVF1   LDA     GAPHI
        CMP     LIMIT
        BNE     MOVF2
        LDA     GAPHI+1
        CMP     LIMIT+1
        BEQ     MOVF9
MOVF2   LDA     (GAPHI),Y
        STA     (GAPLO),Y
        CMP     #$0D
        BEQ     MOVF5
MOVF3   INC     GAPHI
        BNE     MOVF4
        INC     GAPHI+1
MOVF4   INC     GAPLO
        BNE     MOVF1
        INC     GAPLO+1
        BNE     MOVF1
MOVF5   INC     ROW
        BNE     MOVF3
        INC     ROW+1
        JMP     MOVF3
MOVF9   RTS
;
TOTOP   LDA     TXTB
        LDX     TXTB+1
;
;  MOVBCK  back until GAPLO = A, X
MOVBCK  STA     LIMIT
        STX     LIMIT+1
        LDY     #$00
MOVB1   LDA     GAPLO
        CMP     LIMIT
        BNE     MOVB2
        LDA     GAPLO+1
        CMP     LIMIT+1
        BEQ     MOVF9
        LDA     GAPLO
MOVB2   TAX     ;low byte
        BNE     MOVB3
        DEC     GAPLO+1
MOVB3   DEC     GAPLO
        LDA     GAPHI
        BNE     MOVB4
        DEC     GAPHI+1
MOVB4   DEC     GAPHI
        LDA     (GAPLO),Y
        STA     (GAPHI),Y
        CMP     #$0D
        BNE     MOVB1
        LDA     ROW
        BNE     MOVB5
        DEC     ROW+1
MOVB5   DEC     ROW
        JMP     MOVB1
;
;  ECLEAR   make the text empty
ECLEAR  LDA     TXTB
        STA     GAPLO
        LDA     TXTB+1
        STA     GAPLO+1
        LDA     TXTE
        STA     GAPHI
        LDA     TXTE+1
        STA     GAPHI+1
        LDA     #$00
        STA     ROW
        STA     ROW+1
        STA     MARKON
        LDA     #$01
        STA     FULL
        RTS
;
;  OPNOLD  find the $00 after the text in the text area, cursor
;          to the begin. C=1 and an empty text if there is none
OPNOLD  LDA     TXTB
        STA     PTR
        LDA     TXTB+1
        STA     PTR+1
        LDY     #$00
OPN1    LDA     PTR
        CMP     TXTE
        BNE     OPN2
        LDA     PTR+1
        CMP     TXTE+1
        BEQ     OPN4         ;C=1
OPN2    LDA     (PTR),Y
        BEQ     OPN3
        JSR     INCPTR
        JMP     OPN1
OPN3    LDA     PTR
        STA     GAPLO
        LDA     PTR+1
        STA     GAPLO+1
        JSR     TOTOP
        LDA     #$00
        STA     ROW
        STA     ROW+1
        CLC
OPN4    RTS
;
INCPTR  INC     PTR
        BNE     INCP1
        INC     PTR+1
INCP1   RTS
;
;  GETP    next character of the text at PTR in A, skips the gap.
;          C=1 at the end of the text. Keeps X
GETP    LDA     PTR
        CMP     GAPLO
        BNE     GETP1
        LDA     PTR+1
        CMP     GAPLO+1
        BNE     GETP1
        LDA     GAPHI
        STA     PTR
        LDA     GAPHI+1
        STA     PTR+1
GETP1   LDA     PTR
        CMP     TXTE
        BNE     GETP2
        LDA     PTR+1
        CMP     TXTE+1
        BEQ     GETP3        ;C=1
GETP2   LDY     #$00
        LDA     (PTR),Y
        JSR     INCPTR
        INC     LPTR
        BNE     GETP4
        INC     LPTR+1
GETP4   CLC
GETP3   RTS
;
;  PTRCUR  PTR, LPTR = cursor
PTRCUR  LDA     GAPLO
        STA     PTR
        STA     LPTR
        LDA     GAPLO+1
        STA     PTR+1
        STA     LPTR+1
        RTS
;
;  PTRBCK  PTR, LPTR one back, before the gap only. Character in A,
;          C=1 at the begin. Keeps X
PTRBCK  LDA     PTR
        CMP     TXTB
        BNE     PTRB1
        LDA     PTR+1
        CMP     TXTB+1
        BEQ     PTRB3        ;C=1
PTRB1   LDA     PTR
        BNE     PTRB2
        DEC     PTR+1
        DEC     LPTR+1
PTRB2   DEC     PTR
        DEC     LPTR
        LDY     #$00
        LDA     (PTR),Y
        CLC
PTRB3   RTS
;
;  CALCOL  COL = column of the cursor (at most MAXCOL)
;          PTR = begin of the line. C=1 if it is the first line
CALCOL  JSR     PTRCUR
        LDX     #$00
CALC1   JSR     PTRBCK
        BCS     CALC3
        CMP     #$0D
        BEQ     CALC2
        CPX     #MAXCOL
        BEQ     CALC1
        INX
        BNE     CALC1
CALC2   JSR     INCPTR
        CLC
CALC3   STX     COL
        RTS
;
;  LINABV  A = number of lines above the cursor line, at most A
LINABV  STA     ECNT
        JSR     PTRCUR
        LDX     #$00
LINA1   CPX     ECNT
        BEQ     LINA2
        JSR     PTRBCK
        BCS     LINA2
        CMP     #$0D
        BNE     LINA1
        INX
        BNE     LINA1
LINA2   TXA
        RTS
;
; --------------------------------------------------------------
;  Screen
;
;  PRSTR   print the string at A (low), X (high), ended by $00
;          $01-$04 in it print an address: TXTB, TXTEN, SAVADR,
;          SAVEND
; --------------------------------------------------------------
PRSTR   STA     PRSLD+1      ;no page zero: also used after EDRES
        STX     PRSLD+2
        TYA
        PHA
        LDY     #$00
PRSLD   LDA     $FFFF,Y
        BEQ     PRS9
        CMP     #$05
        BCC     PRS2
        JSR     KPUT
PRS1    INY
        BNE     PRSLD
PRS9    PLA
        TAY
        RTS
PRS2    ASL     A            ;address
        TAX
        LDA     PRSADR-2,X
        STA     PRSHI+1
        LDA     PRSADR-1,X
        STA     PRSHI+2
        LDX     #$01
        JSR     PRSHI
        DEX
        JSR     PRSHI
        JMP     PRS1
PRSHI   LDA     $FFFF,X
PRBYT   PHA     ;print A as two hex digits
        LSR     A
        LSR     A
        LSR     A
        LSR     A
        JSR     PRSNIB
        PLA
        AND     #$0F
PRSNIB  CMP     #$0A
        BCC     PRSN1
        ADC     #$06         ;C = 1
PRSN1   ADC     #$30
        JMP     KPUT
PRSADR  .WORD   TXTB,TXTEN,SAVADR,SAVEND
;
;  ESCAP   print ESC [
ESCAP   LDA     #$1B
        JSR     KPUT
        LDA     #'['
        JMP     KPUT
;
;  ESCK    clear up to the end of the line
ESCK    JSR     ESCAP
        LDA     #'K'
        JMP     KPUT
;
;  GOTO    cursor to row A, column X (from 0)
GOTO    PHA
        JSR     ESCAP
        PLA
        JSR     DECOUT
        LDA     #$3B
        JSR     KPUT
        TXA
        JSR     DECOUT
        LDA     #'H'
        JMP     KPUT
;
;  DECOUT  print A+1 decimal, 1-99. Keeps X
DECOUT  CLC
        ADC     #$01
        LDY     #'0'-1
        SEC
DECO1   INY
        SBC     #10
        BCS     DECO1
        ADC     #10+'0'
        CPY     #'0'
        BEQ     DECO2
        PHA
        TYA
        JSR     KPUT
        PLA
DECO2   JMP     KPUT
;
;  GOCUR   screen cursor to the text cursor
GOCUR   SEC
        LDA     COL
        SBC     LEFTC
        TAX
        LDA     ROW
        JMP     GOTO
;
;  REGION  scroll the rows A-TXROWS only. NOREG all text rows
REGION  PHA
        JSR     ESCAP
        PLA
        JSR     DECOUT
        LDA     #SREG&$FF
        LDX     #SREG/256
        JMP     PRSTR
NOREG   LDA     #$00
        BEQ     REGION
;
;  SETREV  reverse video on (A<>0) or off, if it is not already.
;          Keeps X
SETREV  CMP     REVON
        BEQ     SETR2
        STA     REVON
        JSR     ESCAP
        LDA     REVON
        BEQ     SETR1
        LDA     #'7'
        JSR     KPUT
SETR1   LDA     #'m'
        JMP     KPUT
SETR2   RTS
;
;  SCRINI  prepare the screen
SCRINI  LDA     #SINIT&$FF
        LDX     #SINIT/256
        JSR     PRSTR
        LDA     #$00
        STA     REVON
        JSR     NOREG
;
;  STATUS  help on the last row
STATUS  LDX     #$02         ;INS or OVR in the text
        LDA     OVERF
        BEQ     STAT1
        LDX     #$05
STAT1   LDY     #$02
STAT2   LDA     MINSOV,X
        STA     MHELPM,Y
        DEX
        DEY
        BPL     STAT2
        LDA     #MHELP&$FF
        LDX     #MHELP/256
        JSR     MSGOUT
        LDA     #$00
        STA     MSGF
        RTS
;
;  MSGOUT  print string A, X on the last row
MSGOUT  PHA
        TXA
        PHA
        LDA     #TXROWS
        LDX     #$00
        JSR     GOTO
        LDA     #$01
        STA     MSGF
        JSR     SETREV
        PLA
        TAX
        PLA
        JSR     PRSTR
        LDA     #$00
        STA     NOGO
        JSR     SETREV
        JMP     ESCK
;
;  SETSEL  SELLO, SELHI = selection. Nothing: both 0
SETSEL  LDA     #$00
        STA     SELLO
        STA     SELLO+1
        STA     SELHI
        STA     SELHI+1
        LDA     MARKON
        BEQ     SETS2
        LDA     MARK         ;MARK before the cursor?
        CMP     GAPLO
        LDA     MARK+1
        SBC     GAPLO+1
        BCS     SETS1
        LDA     MARK
        STA     SELLO
        LDA     MARK+1
        STA     SELLO+1
        LDA     GAPLO
        STA     SELHI
        LDA     GAPLO+1
        STA     SELHI+1
        RTS
SETS1   LDA     GAPLO
        STA     SELLO
        LDA     GAPLO+1
        STA     SELLO+1
        LDA     MARK
        STA     SELHI
        LDA     MARK+1
        STA     SELHI+1
SETS2   RTS
;
;  INSEL   A = 1 if LPTR is in the selection, else 0. Keeps X
INSEL   LDA     LPTR
        CMP     SELLO
        LDA     LPTR+1
        SBC     SELLO+1
        BCC     INSEL1       ;before it
        LDA     LPTR
        CMP     SELHI
        LDA     LPTR+1
        SBC     SELHI+1
        BCS     INSEL1       ;after it
        LDA     #$01
        RTS
INSEL1  LDA     #$00
        RTS
;
;  DRWLIN  print the line at PTR, from its begin, on the screen row
;          of the cursor
;  DRWRST  X = column of PTR: print the rest of the line. C=1 if
;          nothing was printed
DRWLIN  LDX     #$00
DRWRST  LDA     #$00
        STA     DRAWN
DRWL1   JSR     INSEL
        STA     ETMP
        JSR     GETP
        BCS     DRWL8        ;end of the text
        STA     ETMP+1
        CPX     #$FF         ;more than 255 columns
        BEQ     DRWL3
        TXA                  ;in the window?
        SEC
        SBC     LEFTC
        BCC     DRWL3
        CMP     #WIDTH
        BCS     DRWL3
        LDA     ETMP
        JSR     SETREV
        LDA     ETMP+1
        CMP     #$0D
        BEQ     DRWL4
        CMP     #$20         ;control characters as a dot
        BCC     DRWL5
        CMP     #$7F
        BCC     DRWL6
DRWL5   LDA     #'.'
DRWL6   JSR     KPUT
        STA     DRAWN
DRWL3   LDA     ETMP+1
        CMP     #$0D
        BEQ     DRWL8
        CPX     #$FF
        BEQ     DRWL1
        INX
        BNE     DRWL1
DRWL4   LDA     ETMP          ;selected CR: reverse space
        BEQ     DRWL8
        LDA     #' '
        JSR     KPUT
        STA     DRAWN
DRWL8   LDA     #$00
        JSR     SETREV
        JSR     ESCK
        CLC
        LDA     DRAWN
        BNE     DRWL9
        SEC
DRWL9   RTS
;
;  SEEK    PTR = begin of the line on screen row A
SEEK    STA     ETMP
        JSR     PTRCUR
        LDA     ROW
        SEC
        SBC     ETMP
        BCC     SEEK3        ;below the cursor
        TAX
        INX                  ;number of CRs to find
SEEK1   JSR     PTRBCK
        BCS     SEEK9
        CMP     #$0D
        BNE     SEEK1
        DEX
        BNE     SEEK1
        JSR     INCPTR
        INC     LPTR
        BNE     SEEK9
        INC     LPTR+1
SEEK9   RTS
SEEK3   EOR     #$FF         ;ETMP - ROW
        TAX
        INX
SEEK4   JSR     GETP
        BCS     SEEK9
        CMP     #$0D
        BNE     SEEK4
        DEX
        BNE     SEEK4
        RTS
;
;  DRWROW  print the screen rows A up to and including X
DRWROW  STA     DROW
        STX     DLAST
        JSR     SETSEL
        LDA     DROW
        JSR     SEEK
        LDA     DROW
        LDX     #$00
        JSR     GOTO
DRWR1   JSR     DRWLIN
        LDA     DROW
        CMP     DLAST
        BCS     DRWR2
        INC     DROW
        LDA     #$0D         ;next row
        JSR     KPUT
        LDA     #$0A
        JSR     KPUT
        BNE     DRWR1
DRWR2   LDA     #$00
        STA     NOGO
        RTS
;
;  CLIP    signed row A (low), X (high) to a row on the screen in A
CLIP    CPX     #$00
        BMI     CLIP1
        BNE     CLIP2
        CMP     #TXROWS
        BCC     CLIP3
CLIP2   LDA     #TXROWS-1
CLIP3   RTS
CLIP1   LDA     #$00
        RTS
;
;  DRWRNG  print the rows between row A, X (signed) and the cursor
DRWRNG  JSR     CLIP
        PHA
        LDA     ROW
        LDX     ROW+1
        JSR     CLIP
        STA     ETMP
        PLA
        CMP     ETMP
        BCS     DRWN1
        LDX     ETMP
        JMP     DRWROW
DRWN1   TAX
        LDA     ETMP
        JMP     DRWROW
;
;  SETROW  the cursor line comes on row A: ROW, MROW and OLDROW
;          change with the screen
SETROW  SEC
        SBC     ROW
        STA     ETMP
        LDA     #$00
        SBC     ROW+1
        STA     ETMP+1
        LDX     #$04
SETRW1  CLC
        LDA     ROW,X
        ADC     ETMP
        STA     ROW,X
        LDA     ROW+1,X
        ADC     ETMP+1
        STA     ROW+1,X
        DEX
        DEX
        BPL     SETRW1
        RTS
;
; --------------------------------------------------------------
;  UPDATE  bring the screen up to date after a command
;    FULL   <>0: all rows
;    BELOW  <>0: from the cursor row to the end
;    LINEF  <>0: the cursor row
;    MARKON <>0: the rows between the old and the new cursor row
;    NOGO   <>0: the screen cursor is already right
; --------------------------------------------------------------
UPDATE  JSR     CALCOL
        LDA     COL          ;in the window?
        SEC
        SBC     LEFTC
        BCC     UPD1
        CMP     #WIDTH
        BCC     UPD3
UPD1    LDA     COL          ;no, other LEFTC
        CMP     #WIDTH
        BCS     UPD2
        LDA     #40          ;gives 0
UPD2    SEC
        SBC     #40
        STA     LEFTC
        LDA     #$01
        STA     FULL
UPD3    LDA     ROW+1        ;row on the screen?
        BMI     UPD5
        BNE     UPD6
        LDA     ROW
        CMP     #TXROWS
        BCC     UPD7
        BNE     UPD6
        LDA     FULL
        BNE     UPD6
        LDA     #TXROWS-1    ;one below: scroll up
        LDX     #$00
        JSR     GOTO
        LDA     #$0A         ;LF: the console of the KIM-1 Simulator
        JSR     KPUT         ;ignores the region in ESC D
        LDA     #TXROWS-1
UPD4    STA     TMP1
        JSR     SETROW
        LDA     TMP1
        TAX
        JSR     DRWROW
        JMP     UPD8
UPD5    AND     ROW          ;one above: scroll down
        CMP     #$FF
        BNE     UPD6
        LDA     FULL
        BNE     UPD6
        LDX     #$00
        JSR     GOTO0
        LDA     #'M'
        JSR     ESCCH
        LDA     #$00
        BEQ     UPD4
UPD6    LDA     #TXROWS/2    ;far away: cursor in the middle
        BNE     UPD6A
UPD7    LDA     FULL
        BEQ     UPD8
        LDA     ROW
UPD6A   JSR     LINABV
        JSR     SETROW
        LDA     #$00
        LDX     #TXROWS-1
        BNE     UPD10
UPD8    LDA     BELOW
        BEQ     UPD9
        LDA     ROW
        LDX     #TXROWS-1
        BNE     UPD10
UPD9    LDA     MARKON
        BEQ     UPD9A
        LDA     SELDON       ;already done by CLEFT, CRIGHT?
        BNE     UPD11
        LDA     OLDROW
        LDX     OLDROW+1
        JSR     DRWRNG
        JMP     UPD11
UPD9A   LDA     LINEF
        BEQ     UPD11
        LDA     ROW
        TAX
UPD10   JSR     DRWROW
UPD11   LDA     KEEPG        ;column for up and down
        BNE     UPD12
        LDA     COL
        STA     GOAL
UPD12   LDA     MSGF         ;help back
        CMP     #$02
        BNE     UPD13
        JSR     STATUS
UPD13   LDA     NOGO
        BNE     UPD14
        JSR     GOCUR
UPD14   LDA     #$00
        STA     FULL
        STA     BELOW
        STA     LINEF
        STA     SELDON
        STA     KEEPG
        STA     NOGO
        RTS
;
GOTO0   LDA     #$00
        JMP     GOTO
;
;  ESCCH   print ESC and A
ESCCH   PHA
        LDA     #$1B
        JSR     KPUT
        PLA
        JMP     KPUT
;
BEEP    LDA     #$07
        JMP     KPUT
;
; --------------------------------------------------------------
;  Commands that move the cursor
;
;  PREMOV  Shift starts a selection. A cursor key without Shift
;          ends a selection that was made with Shift
; --------------------------------------------------------------
PREMOV  LDA     SHIFT
        BEQ     PREM1
        LDA     MARKON
        BNE     PREM2
        LDA     #$01
        STA     SHSEL
        JMP     SETMRK
PREM1   LDA     MARKON
        BEQ     PREM2
        LDA     SHSEL
        BEQ     PREM2
        JMP     DROPSL
PREM2   RTS
;
SETMRK  LDA     GAPLO
        STA     MARK
        LDA     GAPLO+1
        STA     MARK+1
        LDA     ROW
        STA     MROW
        LDA     ROW+1
        STA     MROW+1
        LDA     #$01
        STA     MARKON
        RTS
;
;  DROPSL  end the selection, print its rows normal
DROPSL  LDA     MARKON
        BEQ     DROPS1
        LDA     #$00
        STA     MARKON
        LDA     MROW
        LDX     MROW+1
        JSR     DRWRNG
        JMP     GOCUR
DROPS1  RTS
;
CLEFT   JSR     PREMOV
        JSR     BACK
        BCS     CLEFT9
        CMP     #$0D
        BEQ     CLEFT9
        LDX     MARKON       ;selecting: print this character again
        BEQ     CLEFT9
        LDA     COL
        CMP     #MAXCOL
        BCS     CLEFT9
        CMP     LEFTC
        BEQ     CLEFT9       ;C=1 or equal: window moves
        JSR     SETSEL
        JSR     PTRCUR
        DEC     COL          ;no backspace: some terminals erase
        JSR     GOCUR
        JSR     ONECHR
        JSR     GOCUR
CLEFT8  LDA     #$01
        STA     SELDON
        STA     NOGO
CLEFT9  RTS
;
CRIGHT  LDA     COL
        STA     TMP1
        JSR     PREMOV
        JSR     FWD
        BCS     CLEFT9
        CMP     #$0D
        BEQ     CLEFT9
        LDX     MARKON
        BEQ     CLEFT9
        LDA     TMP1
        CMP     #MAXCOL-1
        BCS     CLEFT9
        SEC
        SBC     LEFTC
        CMP     #WIDTH-1
        BCS     CLEFT9       ;window moves
        JSR     SETSEL
        JSR     PTRCUR
        JSR     PTRBCK
        JSR     ONECHR
        JMP     CLEFT8
;
;  ONECHR  print the character at PTR as it is in the selection
ONECHR  JSR     INSEL
        JSR     SETREV
        JSR     GETP
        CMP     #$20
        BCC     ONEC1
        CMP     #$7F
        BCC     ONEC2
ONEC1   LDA     #'.'
ONEC2   JSR     KPUT
        LDA     #$00
        JMP     SETREV
;
CHOME   JSR     PREMOV
CHOME1  JSR     BACK
        BCS     CHOME2
        CMP     #$0D
        BNE     CHOME1
        JMP     FWD
CHOME2  RTS
;
CEND    JSR     PREMOV
CEND1   JSR     ATEOL
        BCS     CHOME2
        JSR     FWD
        JMP     CEND1
;
CTOP    JSR     PREMOV
        JMP     TOTOP
CBOT    JSR     PREMOV
        JMP     TOBOT
;
CUP     JSR     PREMOV
        INC     KEEPG
;
;  UP1     one line up. C=1 if this is the first line
UP1     JSR     CALCOL
        BCS     UP1D
UP1A    JSR     BACK
        CMP     #$0D
        BNE     UP1A
        JSR     CALCOL       ;PTR = begin of the line above
        CLC
        LDA     PTR
        ADC     GOAL
        TAY
        LDA     PTR+1
        ADC     #$00
        TAX
        TYA                  ;line shorter than GOAL?
        CMP     GAPLO
        TXA
        SBC     GAPLO+1
        BCS     UP1C
        TYA
        JSR     MOVBCK
UP1C    CLC
UP1D    RTS
;
CDOWN   JSR     PREMOV
        INC     KEEPG
;
;  DN1     one line down. C=1 if this is the last line
DN1     LDA     GAPHI
        STA     PTR
        LDA     GAPHI+1
        STA     PTR+1
DN1A    JSR     GETP1        ;is there a CR?
        BCS     DN1E
        CMP     #$0D
        BNE     DN1A
DN1B    JSR     FWD
        CMP     #$0D
        BNE     DN1B
        LDX     #$00
DN1C    CPX     GOAL
        BCS     DN1D
        JSR     ATEOL
        BCS     DN1D
        JSR     FWD
        INX
        BNE     DN1C
DN1D    CLC
DN1E    RTS
;
CPGUP   LDA     #$00
        BEQ     EPAGE
CPGDN   LDA     #$01
EPAGE   STA     PGDIR
        JSR     PREMOV
        INC     KEEPG
        LDA     ROW          ;the cursor stays on this row
        STA     PGROW
        LDA     #TXROWS-1
        STA     PGCNT
PAGE1   LDA     PGDIR
        BNE     PAGE2
        JSR     UP1
        JMP     PAGE3
PAGE2   JSR     DN1
PAGE3   BCS     PAGE4
        DEC     PGCNT
        BNE     PAGE1
PAGE4   LDA     PGCNT
        CMP     #TXROWS-1
        BEQ     PAGE5        ;did not move
        LDA     PGROW
        JSR     SETROW
        LDA     #$01
        STA     FULL
PAGE5   RTS
;
CDRAW   JSR     SCRINI
        LDA     #$01
        STA     FULL
        RTS
;
;  CLINE   go to a line, 1 is the first. Only Return: CDRAW
CLINE   JSR     DROPSL
        LDA     #MLINE&$FF
        LDX     #MLINE/256
        JSR     ASK
        BCS     PAGE5
        LDX     INLEN
        BEQ     CDRAW
        CPX     #$05         ;at most 4 digits
        BCS     CLIN9
        LDX     #$00
        STX     ECNT
        STX     ECNT+1
CLIN1   LDA     INBUF,X      ;ECNT = number, BCD
        SEC
        SBC     #'0'
        CMP     #10
        BCS     CLIN9
        LDY     #$04
CLIN2   ASL     ECNT
        ROL     ECNT+1
        DEY
        BNE     CLIN2
        ORA     ECNT
        STA     ECNT
        INX
        CPX     INLEN
        BNE     CLIN1
CLING   LDA     GAPLO        ;go to line ECNT
        STA     SAVPOS
        LDA     GAPLO+1
        STA     SAVPOS+1
        JSR     TOTOP
        JSR     CLIND        ;line 0 is also the first
        BCC     CLIN8
CLIN3   JSR     CLIND
        BCC     CLIN8
CLIN4   JSR     FWD          ;to the next line
        BCS     CLIN7
        CMP     #$0D
        BNE     CLIN4
        BEQ     CLIN3
CLIN7   JSR     TOPOS        ;no such line, back
CLIN9   JMP     CNEXT9
;
;  CLIND   ECNT = ECNT - 1, BCD. C=0 if it was 0
CLIND   SED
        SEC
        LDA     ECNT
        SBC     #$01
        STA     ECNT
        LDA     ECNT+1
        SBC     #$00
        STA     ECNT+1
        CLD
CLIN8   RTS
;
CQUIT   LDA     #$01
        STA     QUITF
        RTS
;
; --------------------------------------------------------------
;  Commands that change the text
; --------------------------------------------------------------
INSCH   JSR     DROPSL
        LDA     COL
        CMP     #MAXCOL
        BCS     INSCH8
        LDA     OVERF        ;overwrite: remove the next character
        BEQ     INSCH1
        JSR     ATEOL
        BCS     INSCH1       ;not at the end of the line
        INC     GAPHI
        BNE     INSCH1
        INC     GAPHI+1
INSCH1  LDA     KEY
        JSR     PUTTXT
        BCS     INSFUL
        SEC
        LDA     COL
        SBC     LEFTC
        INC     COL
        CMP     #WIDTH-1
        BCS     INSCH9       ;the window moves
        LDA     KEY
        JSR     KPUT
        LDA     OVERF
        BNE     INSCH7
        JSR     ATEOL
        BCS     INSCH7       ;at the end of the line
;
;  RESTLN  print the text behind the cursor again
RESTLN  LDA     COL
        CMP     #MAXCOL
        BCC     RESTL1
        JMP     JOIN2        ;column not known: the whole line
RESTL1  JSR     SETSEL
        JSR     PTRCUR
        LDX     COL
        JSR     DRWRST
        BCS     INSCH7
        JSR     GOCUR        ;back to the cursor
INSCH7  LDA     #$01
        STA     NOGO
INSCH9  RTS
INSCH8  JMP     BEEP
INSFUL  LDA     #MFULL&$FF
        LDX     #MFULL/256
ERRMSG  JSR     MSGOUT
        JMP     BEEP
;
;  COVER   insert or overwrite. A LF after a CR is ignored, that
;          comes from pasted text
COVER   LDA     KEY
        CMP     #$0A
        BNE     COVER1
        LDA     LASTK
        CMP     #$0D
        BEQ     COVER2
COVER1  LDA     OVERF
        EOR     #$01
        STA     OVERF
        JMP     STATUS
COVER2  RTS
;
CTAB    LDA     #' '         ;Tab is a space
        STA     KEY
        JMP     INSCH
;
CENTER  JSR     DROPSL
        LDA     #$0D
        JSR     PUTTXT
        BCS     INSFUL
        JSR     ESCK
        LDA     LEFTC
        BNE     CENT2        ;the window moves
        LDA     ROW
        CMP     #TXROWS
        BCS     CENT2        ;UPDATE scrolls
        CMP     #TXROWS-1
        BCS     CENT1        ;last row
#IF INSLIN == 0
        LDA     #$01         ;print from the cursor row
        STA     BELOW
        BNE     CENT2        ;always
#ENDIF
#IF INSLIN == 1
        LDX     #$00         ;move the rows below one down
        JSR     GOTO
        LDA     #SINSL&$FF
        LDX     #SINSL/256
        JSR     PRSTR
#ENDIF
#IF INSLIN == 2
        JSR     REGION       ;move the rows below one down
        LDA     ROW
        LDX     #$00
        JSR     GOTO
        LDA     #'M'
        JSR     ESCCH
        JSR     NOREG
#ENDIF
CENT1   LDA     #$01
        STA     LINEF
CENT2   LDA     #$00
        STA     NOGO
        RTS
;
CBS     LDA     MARKON
        BNE     DELSEL
        JSR     DELLO
        BCS     CBS9
        CMP     #$0D
        BEQ     JOIN
        LDA     COL
        CMP     #MAXCOL
        BCC     CBS1
        JMP     JOIN2        ;print the whole line
CBS1    LDA     LEFTC
        CMP     COL
        BCS     CBS8         ;the window moves
        DEC     COL
        LDA     #$08
        JSR     KPUT
        JMP     RESTLN
CBS9    JMP     BEEP
CBS8    RTS
;
CDEL    LDA     MARKON
        BNE     DELSEL
        JSR     ATEND
        BCS     CBS9
        LDY     #$00
        LDA     (GAPHI),Y
        INC     GAPHI
        BNE     CDEL1
        INC     GAPHI+1
CDEL1   CMP     #$0D
        BEQ     JOIN
        JMP     RESTLN
;
;  JOIN    two lines became one: move the rows below one up
JOIN    LDA     ROW+1
        BMI     JOIN3        ;above the screen
        LDX     ROW
        INX
        CPX     #TXROWS
        BCS     JOIN2        ;no rows below
        CPX     #TXROWS-1
        BCS     JOIN1
        TXA
        JSR     REGION
        LDA     #TXROWS-1
        LDX     #$00
        JSR     GOTO
        LDA     #$0A
        JSR     KPUT
        JSR     NOREG
JOIN1   LDA     #TXROWS-1
        TAX
        JSR     DRWROW
JOIN2   LDA     #$01
        STA     LINEF
        RTS
JOIN3   LDA     #$01
        STA     FULL
        RTS
;
;  DELSEL  delete the selection
DELSEL  JSR     SETSEL
        LDA     #$00
        STA     MARKON
        LDA     SELHI        ;cursor to the end of it
        STA     SAVPOS
        LDA     SELHI+1
        STA     SAVPOS+1
        JSR     TOPOS
DELS1   LDA     GAPLO
        CMP     SELLO
        BNE     DELS2
        LDA     GAPLO+1
        CMP     SELLO+1
        BEQ     DELS3
DELS2   JSR     DELLO
        JMP     DELS1
DELS3   LDA     #$01
        STA     BELOW
        RTS
;
CMARK   LDA     MARKON
        BNE     CMARK1
        STA     SHSEL
        JSR     SETMRK
        LDA     #MMARK&$FF
        LDX     #MMARK/256
        JMP     MSGOUT
CMARK1  JMP     DROPSL
;
;  CCOPY   copy the selection to the cut and paste area
;  CCUT    and delete it
CCOPY   JSR     COPY
        BCS     CCOP1
        JSR     DROPSL
        LDA     #MCOPY&$FF
        LDX     #MCOPY/256
        JMP     MSGOUT
CCUT    JSR     COPY
        BCC     DELSEL
CCOP1   RTS
;
;  COPY    C=1 and a message if it is not possible
COPY    LDA     #MNOSEL&$FF
        LDX     #MNOSEL/256
        LDY     MARKON
        BEQ     COPY9
        JSR     SETSEL
        SEC                  ;length
        LDA     SELHI
        SBC     SELLO
        STA     ECNT
        LDA     SELHI+1
        SBC     SELLO+1
        STA     ECNT+1
        SEC                  ;room
        LDA     CLPE
        SBC     CLPB
        STA     ETMP
        LDA     CLPE+1
        SBC     CLPB+1
        STA     ETMP+1
        LDA     ETMP
        CMP     ECNT
        LDA     ETMP+1
        SBC     ECNT+1
        BCS     COPY1
        LDA     #MLARGE&$FF
        LDX     #MLARGE/256
COPY9   JSR     ERRMSG
        SEC
        RTS
COPY1   LDA     ECNT
        STA     CLPLEN
        LDA     ECNT+1
        STA     CLPLEN+1
        LDA     CLPB
        STA     DST
        LDA     CLPB+1
        STA     DST+1
        JSR     PTRSEL       ;PTR = begin of the selection
COPY2   LDA     LPTR
        CMP     SELHI
        BNE     COPY3
        LDA     LPTR+1
        CMP     SELHI+1
        BEQ     COPY4
COPY3   JSR     GETP
        BCS     COPY4
        STA     (DST),Y
        INC     DST
        BNE     COPY2
        INC     DST+1
        BNE     COPY2
COPY4   CLC
        RTS
;
;  PTRSEL  PTR, LPTR = SELLO
PTRSEL  LDA     SELLO
        STA     PTR
        STA     LPTR
        LDA     SELLO+1
        STA     PTR+1
        STA     LPTR+1
        LDA     SELLO        ;behind the cursor: add the gap
        CMP     GAPLO
        LDA     SELLO+1
        SBC     GAPLO+1
        BCC     PTRS1
        CLC
        LDA     PTR
        ADC     GAPHI
        TAX
        LDA     PTR+1
        ADC     GAPHI+1
        TAY
        SEC
        TXA
        SBC     GAPLO
        STA     PTR
        TYA
        SBC     GAPLO+1
        STA     PTR+1
PTRS1   RTS
;
;  CPASTE  insert the cut and paste area at the cursor
CPASTE  JSR     DROPSL
        LDA     CLPLEN
        STA     ECNT
        ORA     CLPLEN+1
        BEQ     CPAS5        ;empty
        LDA     CLPLEN+1
        STA     ECNT+1
        JSR     ROOM
        BCS     CPAS6
        LDA     CLPB
        STA     DST
        LDA     CLPB+1
        STA     DST+1
        LDA     ROW          ;first changed row
        STA     PGROW
CPAS1   LDY     #$00
        LDA     (DST),Y
        JSR     PUTTXT
        INC     DST
        BNE     CPAS2
        INC     DST+1
CPAS2   LDA     ECNT
        BNE     CPAS3
        DEC     ECNT+1
CPAS3   DEC     ECNT
        LDA     ECNT
        ORA     ECNT+1
        BNE     CPAS1
        LDA     ROW+1        ;still on the screen?
        BNE     CPAS4
        LDA     ROW
        CMP     #TXROWS
        BCS     CPAS4
        LDA     PGROW        ;print from the first changed row
        LDX     #TXROWS-1
        JMP     DRWROW
CPAS4   LDA     #$01
        STA     FULL
        RTS
CPAS5   JMP     BEEP
CPAS6   JMP     INSFUL
;
;  ROOM    C=1 if there is no room for ECNT characters and the $00
ROOM    SEC
        LDA     GAPHI
        SBC     GAPLO
        STA     ETMP
        LDA     GAPHI+1
        SBC     GAPLO+1
        STA     ETMP+1
        LDA     ECNT
        CMP     ETMP
        LDA     ECNT+1
        SBC     ETMP+1
        RTS
;
CNEW    LDA     #MNEW&$FF
        LDX     #MNEW/256
        JSR     MSGOUT
        JSR     GETKEY
        LDX     #$02
        STX     MSGF
        AND     #$DF
        CMP     #'Y'
        BNE     CNEW1
        JMP     ECLEAR
CNEW1   RTS
;
; --------------------------------------------------------------
;  Find and replace
; --------------------------------------------------------------
CFIND   JSR     DROPSL
        JSR     ASKFND
        BCS     CNEW1
        LDX     #$00         ;something new: from the cursor
        LDA     INLEN
        BNE     CNEXT1
CNEXT   JSR     DROPSL       ;the same as before:
        LDX     #$01         ;from the next character
CNEXT1  LDA     FNDLEN
        BEQ     CNEXT9
        LDA     GAPLO
        STA     SAVPOS
        LDA     GAPLO+1
        STA     SAVPOS+1
        JSR     SEARCH
        BCC     CNEW1
        JSR     TOTOP        ;not found: again from the begin
        LDX     #$00
        JSR     SEARCH
        BCC     CNEW1
        JSR     TOPOS        ;not found, back
CNEXT9  LDA     #MNOFND&$FF
        LDX     #MNOFND/256
        JMP     ERRMSG
;
;  ASKFND  ask what to find. Return only: the same as before
ASKFND  LDA     #MFIND&$FF
        LDX     #MFIND/256
        JSR     ASK
        BCS     ASKF2
        LDX     INLEN
        BEQ     ASKF2        ;C=0
        STX     FNDLEN
ASKF1   LDA     INBUF-1,X
        STA     FNDBUF-1,X
        DEX
        BNE     ASKF1
        CLC
ASKF2   RTS
;
;  SEARCH  search from X characters after the cursor to the end of
;          the text. C=0: found, the cursor is there
SEARCH  TXA
        CLC
        ADC     GAPHI
        STA     PTR
        LDA     #$00
        ADC     GAPHI+1
        STA     PTR+1
        SEC                  ;last possible place
        LDA     TXTE
        SBC     FNDLEN
        STA     ETMP
        LDA     TXTE+1
        SBC     #$00
        STA     ETMP+1
SEAR1   LDA     ETMP
        CMP     PTR
        LDA     ETMP+1
        SBC     PTR+1
        BCC     SEAR5        ;not found
        LDY     #$00
SEAR2   LDA     (PTR),Y
        CMP     FNDBUF,Y
        BNE     SEAR3
        INY
        CPY     FNDLEN
        BNE     SEAR2
        LDA     PTR          ;found, move the cursor
        LDX     PTR+1
        JSR     MOVFWD
        CLC
        RTS
SEAR3   JSR     INCPTR
        JMP     SEAR1
SEAR5   SEC
        RTS
;
;  CREPL   replace from the cursor to the end of the text
CREPL   JSR     DROPSL
        JSR     ASKFND
        BCS     ASKF2
        LDA     FNDLEN
        BNE     CREP0
        JMP     CNEXT9
CREP0   LDA     #MREPL&$FF
        LDX     #MREPL/256
        JSR     ASK
        BCS     ASKF2
        LDA     #$00
        STA     RALL
CREP1   LDX     #$00
CREP2   JSR     SEARCH
        BCS     CREP9        ;no more
        LDA     RALL
        BNE     CREP4
        STA     MSGF         ;A = 0
        JSR     UPDATE       ;show it
        LDA     #MASK&$FF
        LDX     #MASK/256
        JSR     MSGOUT
        JSR     GOCUR
        JSR     GETKEY
        AND     #$DF
        CMP     #'N'
        BNE     CREP3
        LDX     #$01
        BNE     CREP2
CREP3   CMP     #'Y'
        BEQ     CREP4
        CMP     #'A'
        BNE     CREP9
        STA     RALL
CREP4   LDA     INLEN        ;room?
        STA     ECNT
        LDA     #$00
        STA     ECNT+1
        JSR     ROOM
        BCS     CREP8
        LDA     FNDLEN       ;remove the old text
        CLC
        ADC     GAPHI
        STA     GAPHI
        BCC     CREP5
        INC     GAPHI+1
CREP5   LDX     #$00         ;insert the new text
CREP6   CPX     INLEN
        BEQ     CREP7
        LDA     INBUF,X
        JSR     PUTTXT
        INX
        BNE     CREP6
CREP7   LDA     #$01
        LDX     RALL
        BEQ     CREP7A
        STA     FULL
        BNE     CREP1
CREP7A  LDA     ROW          ;print this line
        TAX
        JSR     DRWROW
        JMP     CREP1
CREP8   JMP     INSFUL
CREP9   LDA     #MDONE&$FF
        LDX     #MDONE/256
        JMP     MSGOUT
;
; --------------------------------------------------------------
;  ASK     print question A, X and read the answer in INBUF, INLEN.
;          C=1 if ^C was typed
; --------------------------------------------------------------
ASK     JSR     MSGOUT
        LDA     #$00
        STA     INLEN
        JSR     ASKPOS
ASK1    JSR     GETKEY
        LDX     #$02
        STX     MSGF
        LDX     INLEN
        CMP     #$0D
        BEQ     ASK8         ;ready
        CMP     #$03
        BEQ     ASK9         ;C=1
        CMP     #$08
        BEQ     ASK3
        CMP     #$7F
        BEQ     ASK3
        BCS     ASK1         ;cursor keys
        CMP     #$20
        BCC     ASK1
        CPX     #INMAX
        BCS     ASK2
        STA     INBUF,X
        INC     INLEN
        JSR     KPUT
        JMP     ASK1
ASK2    JSR     BEEP
        JMP     ASK1
ASK3    TXA     ;backspace
        BEQ     ASK2
        DEC     INLEN
        LDA     #SBSP&$FF
        LDX     #SBSP/256
        JSR     PRSTR
        JMP     ASK1
ASK8    CLC
ASK9    RTS
;
;  ASKPOS  the answer starts in column 45
ASKPOS  LDA     #TXROWS
        LDX     #44
        JMP     GOTO
;
; --------------------------------------------------------------
;  Save: store the text in the source buffer. Load from memory
; --------------------------------------------------------------
CSAVE   JSR     DROPSL
        LDA     GAPLO        ;remember the cursor
        STA     SAVPOS
        LDA     GAPLO+1
        STA     SAVPOS+1
        JSR     TOBOT        ;close the gap: the text is in one piece
        LDY     #$00
        TYA
        STA     (GAPLO),Y
        LDA     GAPLO
        STA     SAVEND
        LDA     GAPLO+1
        STA     SAVEND+1
        SEC                  ;length of the text after the cursor
        SBC     SAVPOS+1
        TAX
        LDA     GAPLO
        SEC
        SBC     SAVPOS
        STA     ECNT
        BCS     CSAV1
        DEX
CSAV1   STX     ECNT+1
        JSR     ROOM         ;does it fit in the gap?
        BCS     CSAV2        ;no: the cursor stays at the end
        JSR     TOPOS        ;back, the stored text is not changed
CSAV2   LDA     #MSAVED&$FF
        LDX     #MSAVED/256
        JMP     MSGOUT
CSAV8   LDA     #MBADAD&$FF
        LDX     #MBADAD/256
        JMP     ERRMSG
CSAV9   RTS
;
;  CHKADR  C=1 if SAVADR up to SAVEND is in page 0 or 1, or is used
;          by the editor
CHKADR  LDA     SAVADR+1
        CMP     #$02
        BCC     CHKA9
        LDX     #$08         ;editor, text, cut and paste
CHKA1   LDA     SAVEND       ;ends before it?
        CMP     CHKTAB,X
        LDA     SAVEND+1
        SBC     CHKTAB+1,X
        BCC     CHKA2
        LDA     SAVADR       ;begins after it?
        CMP     CHKTAB+2,X
        LDA     SAVADR+1
        SBC     CHKTAB+3,X
        BCC     CHKA9
CHKA2   TXA
        SEC
        SBC     #$04
        TAX
        BPL     CHKA1
        LDA     SAVADR
        STA     DST
        LDA     SAVADR+1
        STA     DST+1
        CLC
        RTS
CHKA9   SEC
        RTS
;
CLOAD   JSR     DROPSL
        LDA     #MLOAD&$FF
        LDX     #MLOAD/256
        JSR     ASKADR
        BCS     CSAV9
        LDA     SAVADR       ;search the $00
        STA     PTR
        LDA     SAVADR+1
        STA     PTR+1
        SEC                  ;largest length
        LDA     TXTE
        SBC     TXTB
        STA     ECNT
        LDA     TXTE+1
        SBC     TXTB+1
        STA     ECNT+1
CLOA1   LDY     #$00
        LDA     (PTR),Y
        BEQ     CLOA3
        JSR     INCPTR
        LDA     ECNT
        BNE     CLOA2
        DEC     ECNT+1
CLOA2   DEC     ECNT
        LDA     ECNT
        ORA     ECNT+1
        BNE     CLOA1
        LDA     #MNOTXT&$FF  ;no $00, or too large
        LDX     #MNOTXT/256
        JMP     ERRMSG
CLOA3   LDA     PTR
        STA     SAVEND
        LDA     PTR+1
        STA     SAVEND+1
        JSR     CHKADR
        BCC     CLOA7
        JMP     CSAV8
CLOA7   JSR     ECLEAR
CLOA4   LDY     #$00
        LDA     (DST),Y
        BEQ     CLOA6
        CMP     #$0A         ;no line feeds
        BEQ     CLOA5
        JSR     PUTTXT
CLOA5   INC     DST
        BNE     CLOA4
        INC     DST+1
        BNE     CLOA4
CLOA6   JSR     TOTOP
        LDA     #MLOADD&$FF
        LDX     #MLOADD/256
        JMP     MSGOUT
;
;  ASKADR  print question A, X and read a hex address in SAVADR.
;          Return only: the same as before. C=1: stop
ASKADR  JSR     ASK
        BCS     ASKA9
        LDX     #$00
        LDA     INLEN
        BEQ     ASKA8        ;the same address
        STX     DST
        STX     DST+1
ASKA1   LDA     INBUF,X
        CMP     #'$'         ;$ is allowed
        BEQ     ASKA4
        CMP     #'a'
        BCC     ASKA2
        AND     #$DF
ASKA2   SEC
        SBC     #'0'
        CMP     #10
        BCC     ASKA3
        SBC     #7
        CMP     #10
        BCC     ASKA7
        CMP     #16
        BCS     ASKA7
ASKA3   LDY     #$04
ASKA5   ASL     DST
        ROL     DST+1
        DEY
        BNE     ASKA5
        ORA     DST
        STA     DST
ASKA4   INX
        CPX     INLEN
        BNE     ASKA1
        LDA     DST
        STA     SAVADR
        LDA     DST+1
        STA     SAVADR+1
ASKA8   LDA     SAVADR+1     ;none given yet
        BEQ     ASKA7
        CLC
        RTS
ASKA7   LDA     #MBADAD&$FF
        LDX     #MBADAD/256
        JSR     ERRMSG
        SEC
ASKA9   RTS
;
; --------------------------------------------------------------
;  Strings
; --------------------------------------------------------------
SINIT   .BYTE   $1B,'[','m',$1B,'[','2','J',$00
SEXIT   .BYTE   $1B,'[','r',$1B,'[','2','4',$3B,'1','H',$0D,$0A,$00
SREG    .BYTE   $3B,'2','3','r',$00
SINSL   .BYTE   $1B,'[','1','L',$00
SBSP    .BYTE   $08,' ',$08,$00
MHELP   .TEXT   "^W Save ^O Load ^F Find ^R Repl ^B Mark ^C Copy "
        .TEXT   "^K Cut ^V Paste ^Q Quit "
MHELPM  .TEXT   "INS"
        .BYTE   $00
MINSOV  .TEXT   "INSOVR"
MNONE   .TEXT   "No text found, this is a new text"
        .BYTE   $00
MFULL   .TEXT   "Memory full"
        .BYTE   $00
MMARK   .TEXT   "Mark set, select with the cursor keys"
        .BYTE   $00
MCOPY   .TEXT   "Copied"
        .BYTE   $00
MNOSEL  .TEXT   "Nothing selected, use ^B"
        .BYTE   $00
MLARGE  .TEXT   "Selection too large"
        .BYTE   $00
MNEW    .TEXT   "Delete the text? Y/N"
        .BYTE   $00
MNOFND  .TEXT   "Not found"
        .BYTE   $00
MFIND   .TEXT   "Find (Return = same as before):"
        .BYTE   $00
MLINE   .TEXT   "Go to line (Return = draw the screen):"
        .BYTE   $00
MREPL   .TEXT   "Replace by:"
        .BYTE   $00
MASK    .TEXT   "Replace? Y = yes  N = no  A = all  Q = stop"
        .BYTE   $00
MDONE   .TEXT   "Ready"
        .BYTE   $00
MLOAD   .TEXT   "Load from address (Return = "
        .BYTE   $03
        .TEXT   "):"
        .BYTE   $00
MSAVED  .TEXT   "Saved "
        .BYTE   $01,'-',$04,$00
MLOADD  .TEXT   "Loaded "
        .BYTE   $03,'-',$04,$00
MBADAD  .TEXT   "This address is not possible"
        .BYTE   $00
MNOTXT  .TEXT   "No text there, or too large"
        .BYTE   $00
;
; --------------------------------------------------------------
;  Variables
; --------------------------------------------------------------
SAVADR  .WORD   $0000        ;last address of save and load
;
VARS                         ;cleared at the start
ROW     .BLOCK  2            ;screen row of the cursor, signed
MROW    .BLOCK  2            ;row of the mark    (in this order,
OLDROW  .BLOCK  2            ;row before the key  see SETROW)
COL     .BLOCK  1            ;column of the cursor in the line
LEFTC   .BLOCK  1            ;first column on the screen
GOAL    .BLOCK  1            ;column for up and down
KEEPG   .BLOCK  1            ;<>0: keep GOAL
FULL    .BLOCK  1            ;see UPDATE
BELOW   .BLOCK  1
LINEF   .BLOCK  1
NOGO    .BLOCK  1
SELDON  .BLOCK  1
MARKON  .BLOCK  1            ;<>0: there is a selection
SHSEL   .BLOCK  1            ;<>0: made with Shift
MARK    .BLOCK  2            ;the other end of it, as LPTR
MSGF    .BLOCK  1            ;1 message on the last row, 2 remove it
QUITF   .BLOCK  1
REVON   .BLOCK  1            ;<>0: screen is in reverse video
KEY     .BLOCK  1            ;the key
LASTK   .BLOCK  1            ;the key before it
OVERF   .BLOCK  1            ;1: overwrite
SHIFT   .BLOCK  1            ;<>0: with Shift
PAR1    .BLOCK  1            ;numbers in a cursor key
PAR2    .BLOCK  1
DRAWN   .BLOCK  1
DROW    .BLOCK  1
DLAST   .BLOCK  1
PGROW   .BLOCK  1
PGCNT   .BLOCK  1
PGDIR   .BLOCK  1
TMP1    .BLOCK  1
RALL    .BLOCK  1            ;<>0: replace all
FNDLEN  .BLOCK  1            ;length of FNDBUF
INLEN   .BLOCK  1            ;length of INBUF
CLPLEN  .BLOCK  2            ;length of the cut text
SAVPOS  .BLOCK  2            ;a position, as LPTR
LIMIT   .BLOCK  2            ;MOVFWD, MOVBCK
SAVEND  .BLOCK  2
VAREND
IOSAV   .BLOCK  1
ZPSAV   .BLOCK  ZPLEN
FNDBUF  .BLOCK  INMAX
INBUF   .BLOCK  INMAX
EDLAST                       ;end of the program + 1, cut and paste
        .END
