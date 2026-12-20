## MICRO ADE
MICRO-ADE was the working horse for many KIM-1 users, the small but powerful assembler/editor/disassembler written by Peter Jennings, Microware.  
Full support of two cassette audio recorders to write and develop large programs. 

Manual and program are placed here with permission by Peter Jennings to the KIM Club (thank you Peter for this and for a great program!)

# Versions of MICRO ADE

The original program fits in 4K at $2000. 
It came with manual and full source. The source has been typed in and converted to MOS Technology standard syntax, checked against the original dumps.
The manuals are available here as scans, the program as binary papertape.    

# MICRO ADE 8K
The KIM Club in the Netherlands (Sebro Woldringh) extended the program with many additions and it grew to 8K. 
Here source, short manual and binary papertape.

![screenshot](screenshots/kimmicroadecas.jpg)

![screenshot](screenshots/screenshot1.jpg)

![screenshot](screenshots/firstrun.jpg)

![screenshot](screenshots/TEST02.jpg)
Code assembled at 0200 

# Starting up the assembler

Starting up the assembler turns out to require steps that differ slightly from the manual. The procedure is therefore repeated below.

- After entering the X command and CR, PASS 1 appears, after which you must type: ØØ and CR.
- The computer responds with an invisible action: PASS 1, after which CR must be typed again (sometimes this takes a while, depending on the length of the program).
- Next comes the question PRINT ?, which must be followed by Y or N, or nothing, and CR.
- Then XREF?, to be answered with Y or N, or nothing, and CR.
- Then ID ?, which can be followed by an ID code, or nothing, and CR.
- After this the cursor is on an empty line; type ØØ and CR again, and PASS 2 starts and lists the program on the screen. If no listing was requested, a dot appears on the empty line, after which ØØ and CR must follow. The response is another dot, and you finish with CR.

