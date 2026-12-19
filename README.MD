# MICRO ADE
MICRO-ADE was the working horse for many KIM-1 users, the small and powerful assembler/editor/disassembler written by Peter Jennings, Microware.
Manual and program are placed here with permission by Peter Jennings to the KIM Club (thank you Peter for this and for a great program!)
# Starting up the assembler

Starting up the assembler turns out to require steps that differ slightly from the manual. The procedure is therefore repeated below.

- After entering the X command and CR, PASS 1 appears, after which you must type: ØØ and CR.
- The computer responds with an invisible action: PASS 1, after which CR must be typed again (sometimes this takes a while, depending on the length of the program).
- Next comes the question PRINT ?, which must be followed by Y or N, or nothing, and CR.
- Then XREF?, to be answered with Y or N, or nothing, and CR.
- Then ID ?, which can be followed by an ID code, or nothing, and CR.
- After this the cursor is on an empty line; type ØØ and CR again, and PASS 2 starts and lists the program on the screen. If no listing was requested, a dot appears on the empty line, after which ØØ and CR must follow. The response is another dot, and you finish with CR.


```
TTC - MICRO-ADE COMMANDS
VERSION 8 OF THE THINK TANK COMPANY
```

# **`GENERAL ON KEY'S AND COMMANDS`** 

```
A COMMAND IS GIVEN BY A COMMAND LETTER(S), EVENTUALLY WITH ADDITIONAL
NUMBER(S)
```

```
SOMETIMES A BLANK (SPACE) IS REQUIRED BETWEEN LETTER AND NUMBER
NUMBERS TO BE SEPARATED BY A COMMA (,)
```

|`RETURN KEY`|`FINAL KEY FOR COMMANDS AND LINE-INPUT`|
|---|---|
|`DEL`|`DELETE LAST CHARACTER INPUT`|
|`CTRL U`|`DELETE WHOLE LINE INPUT`|
|`CTRL E`|`REPEAT CONTENT OF INPUT BUFFER`|
||`(CAN BE USED FOR MULTPLYING FILES)`|
|`CTRL C`|`FINAL KEY FOR TEXT-INPUT`|



# **`EDITOR COMMANDS`** 

|`A`|`ADD NEW LINES TO CURRENT FILE`|
|---|---|
|`C`|`CLEAR AND FORMAT THE WORKSPACE`|
|`L`|`LIST ALL LINES AT THE TERMINAL`|
|`L30`|`LIST LINE 30`|
|`L50,120`|`LIST LINES 50 THROUGH 120`|
|`LT`|`LIST ALL LINES WITHOUT LINE-NUMBERS`|
|`L50,120`|`LIST LINES 50 - 120 WITHOUT LINE-NUMBERS`|
||`(LINE-NUMBERS RETURN AFTER A DUMMY PASS 2)`|
|`I30`|`INSERT NEW LINES BEFORE LINE 30`|
|`D30`|`DELETE LINE 30`|
|`D50,120`|`DELETE LINES 50 THROUGH 120`|
|`F30`|`FIX LINE 30, PRINT IT AND PROMPT FOR EDIT`|
|`F50,120`|`FIX LINE 50, DELETE LINES 51 THROUGH 120`|
|`M30,50`|`MOVE LINE 50 TO IMMEDIATELY BEFORE LINE 30`|
|`M30,50,120`|`MOVE LINES 50 THROUGH 120 IMMEDIATELY`<br>`BEFORE LINE 30`|
|`N`|`NUMBER ALL LINES IN INCREMENTS OF 10`|
|`W30`|`WHERE. PRINT THE ABSOLUTE ADDRESS OF LINE 30`<br>`TOGETHER WITH THAT LINE`|
|`E`|`END. PRINT THE ABSOLUTE ADDRESS AND THE`<br>`NUMBER OF THE LAST LINE`|
|`K`|`RESET LINE BOUNDARIES`|
|`K50,120`|`SET LINE BOUNDARIES AROUND LINES 50 AND 120-1`|
|`V:XY::AB:`|`CHANGE WITHIN THE CURRENT FILE TEXTSTRING XY`<br>`INTO TEXTSTRING AB`|
|`VK %XY%%AB%`|`CHANGE WITHIN THE LINEBOUNDARIES TEXTSTRING`<br>`XY INTO TEXTSTRING AB`|
|`V *A***`|`DELETE ALL A-CHARACTERS FROM THE FILE`|
|**`CASSETTE COMMANDS`**||
|`G 01`|`GET FILE WITH ID=01 FROM CASSETTE`|
|`G 04,06`|`GET FILES WITH ID=04 THROUGH 06 AS ONE`<br>`CONTINUOUS FILE INTO THE BUFFER`|
|`G 00`|`GET THE NEXT FILE, IGNORE THE ID`|
|`H 01`|`EXTEND THE CURRENT FILE WITH FILE 01`|



```
H 04,06               EXTEND THE CURRENT FILE WITH FILES 04
                      THROUGH 06
H 00                  EXTEND THE CURRENT FILE WITH THE NEXT FILE
                      IGNORE THE ID
O 00                  EXTEND THE CURRENT FILE WITH THE NEXT FILE
                      IN TEXT-FORMAT, IGNORE THE ID
O 04,06               EXTEND THE CURRENT FILE WITH FILES WITH
                      ID=04 THROUGH 06 IN TEXTFORMAT
O FF                  EXTEND THE CURRENT FILE WITH THE NEXT
                      RECORDS IN TEXT-FORMAT
S                     SAVE A SOURCE FILE WITH THE LAST USED ID
S 03                  SAVE A SOURCE FILE WITH ID=03
SK 03                 SAVE A SOURCE FILE WITHIN THE LINE BOUNDARIES
                      WITH ID=03
SA 03                 SAVE A SOURCE FILE IN TEXTFORMAT WITH ID=03
S 03,A,B              SAVE A DATABLOCK FROM ADDRESS A TO ADDRESS B-1
                      WITH ID=03
R 01                  REPRODUCE A SOURCE FILE WITH ID=01
R 04,06               REPRODUCE A GROUP OF SOURCE FILES WITH
                      ID = 04,05,06
```

# **`OPERATING COMMANDS`** 

```
P                     SET OR RESET PAGE MODE (RESET BY CTRL [)
X                     EXECUTE THE ASSEMBLER
X A                   EXECUTE ADDRESS A
T                     PRINT THE SYMBOL TABLE IN ALPHABETICAL ORDER
T1                    PRINT THE SYMBOL TABLE IN ADDRESS ORDER
T2                    PRINT THE SYMBOL TABLE START AND END ADDRESS
T3,A                  SET THE SYMBOL TABLE END ADDRESS TO A
T4                    PRINT THE CROSS REFERENCE TABLE IN ALPHA ORDER
T5                    PRINT THE CROSS REFERENCE TABLE IN ADDRESS
                      ORDER
B A,B                 BLOCKMOVE 256 BYTES FROM ADDRESS A TO B
B A,B,N               BLOCKMOVE N BYTES FROM ADDRESS A TO B
Z A,B                 DISASSEMBLE CONTINUOUSLY FROM ADDRESS A TO B
Z A                   DISASSEMBLE 16 LINES FROM ADDRESS A
Z                     DISASSEMBLE 16 LINES FROM LAST USED ADDRESS
Q                     PRINT THE WORKSPACE AND THE NUMBER OF ENTRIES
                      IN THE SYMBOL- AND CROSS-REFERENCE TABLE
```

