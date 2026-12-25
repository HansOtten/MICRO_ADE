# MICRO ADE with a full screeen editor for VT100 terminals

Micro-ADE 8K for the KIM-1 with the full screen editor KIMEDIT, in one program.

You get the assembler, disassembler, tables, cassette commands and the `-` prompt of Micro-ADE. The line editor is gone: you write the source on a VT100 screen of 80 x 24.

| File | What it is |
|---|---|
| `MADEEDIT.BIN` | the program, load at `$2000` |
| `MADEEDIT.ASM` | the source, one file |

[![Watch the video](https://img.youtube.com/vi/2j31Yd3E4R8/hqdefault.jpg)](https://youtu.be/2j31Yd3E4R8)  
Click on the image above to watch a demo on youtube. 

## Start

1. Load `MADEEDIT.BIN` at `$2000` and type `2000 G`.
2. Type the date (it is printed on the listing) or only Return.
3. `NEW?` Answer `Y` for an empty source, or Return to keep the source in memory.

`2003 G` is the warm start. It keeps the source, the symbols and the settings.

## A first program

Type `E` at the prompt and enter this. Lines without a label start with one space:

```
 ORG $0200
START LDXIM $00
LOOP LDAAX TEXT
 BEQ DONE
 JSR OUTCH
 INX
 BNE LOOP
DONE RTS
TEXT = 'H
 = 'I
 = $00
OUTCH * $1EA0
```

`^Q` goes back to the prompt. Now type `X` to assemble, and answer the questions:

```
-X
 PASS 1                 Return: assemble the source in memory
 PASS 2 PRINT? Y        Y prints the listing
 XREF? N                Y prints the symbols and where they are used
 SAVE ID=               Return: do not save the object on cassette
```

The listing:

```
0001: 0200                  ORG   $0200
0002: 0200 A2 00     START  LDXIM $00
0003: 0202 BD 0E 02  LOOP   LDAAX TEXT
0004: 0205 F0 06            BEQ   DONE
0005: 0207 20 A0 1E         JSR   OUTCH
0006: 020A E8               INX
0007: 020B D0 F5            BNE   LOOP
0008: 020D 60        DONE   RTS
0009: 020E 48        TEXT   =     'H
0010: 020F 49               =     'I
0011: 0210 00               =     $00
0012:         A0 1E  OUTCH  *     $1EA0
```

The object code is at `$C000`, whatever the `ORG` is. Move it to its place and start it:

```
-B C000,200
-X 200
HI
```

**Errors** look like `***********<A8> 00-0004`: error A8, file 00 (memory), line 4. Type `E 4` and the editor starts at that line.

## Spaces matter

Micro-ADE wants **exactly one space** between label, instruction, argument and comment. The listing puts them in columns.

- A line that starts with three or more spaces is a comment. So don't indent your instructions: they would be skipped without an error.
- Two spaces before the instruction give error `A8`.
- That is why Tab gives one space in this editor.
- The source must be in upper case. Commands may be in lower case.

## Editor keys

| Key | What it does |
|---|---|
| arrows or `^E ^X ^S ^D` | up, down, left, right |
| Home, End or `^A ^Z` | begin, end of the line |
| PgUp, PgDn or `^U ^P` | page up, down |
| `^T ^Y` | begin, end of the text |
| Backspace, Del | delete before, under the cursor |
| Ins or `^J` | insert or overwrite |
| `^B` | mark: select with the cursor keys |
| `^C ^K ^V` | copy, cut, paste |
| `^F ^G ^R` | find, find next, replace |
| `^L` | go to a line; only Return draws the screen again |
| `^N` | new text |
| `^W` | save: store the text in the source buffer, without a question |
| `^O` | load a text from another place in memory |
| `^Q` | back to Micro-ADE |

A line can have 120 characters.

## Commands

Numbers are hexadecimal, line numbers decimal.

| Command | What it does |
|---|---|
| `E`, `E 30` | full screen editor, start at line 30 |
| `C` | clear the source |
| `L`, `L 30`, `L 50,120` | list |
| `LT` | list without line numbers |
| `X` | assemble |
| `X 200` | execute from address 200. `X 1C4F` goes to the KIM monitor |
| `T`, `T1` | symbol table, by name or by address |
| `T2`, `T3,A` | print, or set to A, the end of the symbol table |
| `T4`, `T5` | cross reference table, by name or by address. Answer `Y` at `XREF?` first |
| `Q` | how full the source and the tables are |
| `B A,B,N` | move N bytes from A to B, 100 (hex) without N |
| `Z`, `Z A`, `Z A,B` | disassemble. After 16 lines: Return stops, another key goes on |
| `P` | page mode: wait after each screen. ESC stops waiting |
| `Y 16,38` | lines per screen and per printer page (hex) |
| `J` | form feed (clear screen) before each page on/off. Off at the start |
| `U` | for a printer: fill pages with empty lines, new page for each file. Off at the start |

While you type a command: Backspace or DEL, `^U` deletes all, `^C` stops. `^C` also stops at the questions of `X`.

### Cassette

| Command | What it does |
|---|---|
| `G 01`, `G 04,06`, `G 00` | get file 01, files 04 to 06, the next file |
| `H 01`, `H 04,06`, `H 00` | the same, behind the source in memory |
| `S 03`, `S` | save the source with ID 03, with the last ID |
| `K 50,120` then `SK 03` | save lines 50 up to, not including, 120. `K` resets |
| `S 03,A,B` | save memory A up to, not including, B |
| `SA 03`, `O 03` | save, load the source in text format |
| `R 04,06` | copy files 04 to 06 |

The files are the same as those of the original Micro-ADE 8K: each can read the tapes of the other.

To assemble files from cassette, answer `PASS 1` with the ID's, `01` or `01,04`, and Return when there are no more. Do the same after `SAVE ID=` for pass 2. The files are loaded over the source in memory.

## The source without cassette

The source is plain text from `$6000`: lines end with CR (`$0D`) and after the last line comes a `$00`. `Q` prints the end address behind `CURR-MAX`, so you can save that part of memory as a binary file in the simulator. `^W` in the editor prints both addresses, for example `Saved 6000-6017`. `^Q` stores the text too.

A text file from a PC, with CR or CR LF, can be used too. Load it with a `$00` behind it, for example at `$C000`, then use `^O` in the editor. That also removes the line feeds.

## Memory

| Address | Use |
|---|---|
| `$2000`-`$4A1C` | program |
| `$4A1D`-`$4FFF` | cut and paste |
| `$5000`-`$5FFF` | symbol table, 512 symbols |
| `$6000`-`$9FFF` | source, 16K |
| `$A000`-`$BFFF` | cross reference table |
| `$C000`- | object |

Page zero: `$10`-`$9B`, `$D4`-`$E5` (saved and restored) and the KIM-1's own `$F0`-`$FF`.

The page numbers are at the top of the source, and in memory in the 7 bytes from `SOURCE`, `$200F`. The jumps for other I/O are at `$2006` (keyboard), `$2009` (output of Micro-ADE, also for a printer) and `$200C` (screen of the editor).

## Error numbers

These are the numbers of Micro-ADE itself.

| Error | Meaning |
|---|---|
| `68` | unknown command |
| `9E` | wrong number in a command |
| `14`, `2A` | `SK`: no boundaries set, first line does not exist |
| `3B` | source too large |
| `C5` | read error in a text format file (new) |
| `07` | unknown instruction |
| `E2`, `23` | unknown address mode, not possible with this instruction |
| `74`, `7B` | argument missing, argument not allowed |
| `A8` | undefined symbol |
| `6F` | symbol defined twice |
| `A4` | symbol table full |
| `B6` | symbol is not in page zero |
| `C1` | offset needs two digits, as in `+01` |
| `F6` | branch too far |

## Build

With [PTASM](https://github.com/HansOtten/ptasm):

```
ptasm -65 -x3 -g1 -s -l MADEEDIT.ASM MADEEDIT.PAP
```

## Where it comes from

- **Micro-ADE** was written by Peter Jennings, Micro-Ware, 1977. The 8K version is by Sebro Woldringh for the KIM Club.
- **KIMEDIT** is a general full screen editor for KIM-1 programs.
