; **********************************************************************
; Program Name:   Base Converter Calculator (BaseConverterCalculator.asm)
; Program Description: 32-bit Integer Base Converter Calculator
; Author: Shawn Ellinwood
; Course: CSC2025X00 – 
; Program Title: HW #9 – Base Converter Calculator
; Date: April 9th, 2025
; Date Last Modified: April 11th, 2025
; Revision Notes: 
; - Debugged Hexadecimal input method due to incorrect output when a space
;   was entered during input. Verified correct usage of ReadHex procedure.
; - Attempted to remove spaces or sanitize input before conversion, but 
;   Irvine32's ReadHex requires continuous (no-space) input by design.
; - Tested multiple scenarios including valid input, spaces, and invalid 
;   characters. Confirmed that spaces caused conversion failure.
; - Final solution was to update the prompt to instruct the user to enter
;   a Hexadecimal value with no spaces. After this change, the Hexadecimal
;   conversion worked correctly with no errors during input or output.
; **********************************************************************


INCLUDE C:\Irvine\Irvine32.inc            ; Include Irvine32 function declarations
INCLUDELIB C:\Irvine\Irvine32.lib         ; Link Irvine32 library

; **********************************************************************
; .data Section
; Description: Contains all static strings and memory variables used
;              in prompts, messages, and value storage.
; **********************************************************************

.data
menu BYTE 0Dh,0Ah,                         ; Newline before menu text
     "(1) Decimal",0Dh,0Ah,                ; Option 1: Decimal input
     "(2) Hexadecimal",0Dh,0Ah,            ; Option 2: Hexadecimal input
     "(3) Binary",0Dh,0Ah,                 ; Option 3: Binary input
     "(4) Exit",0Dh,0Ah,0                  ; Option 4: Exit program

promptChoice BYTE "Please choose one of the menu options: ",0
promptDec    BYTE "Please enter a 32-bit Decimal integer: ",0
promptHex    BYTE "Please enter a 32-bit Hexadecimal value (no spaces): ",0
promptBin    BYTE "Please enter a 32-bit Binary value: ",0
errMsg       BYTE 0Dh,0Ah,"Invalid input. Please try again.",0Dh,0Ah,0
msgResults   BYTE 0Dh,0Ah,"Conversion Results:",0Dh,0Ah,0
msgDec       BYTE "Decimal Value: ",0
msgHex       BYTE "Hexadecimal Value: ",0
msgBin       BYTE "Binary Value: ",0

inputBuffer  BYTE 128 DUP(0)              ; Buffer to hold binary input string
userInput    DWORD ?                      ; Holds numeric version of user input

; **********************************************************************
; .code Section
; Description: Contains main control flow and all procedures
; **********************************************************************

.code

; **********************************************************************
; Procedure Name: main
; Description: Manages the main loop of the program. Displays a menu,
;              takes user input, and directs program flow to the correct
;              input method (Decimal, Hex, or Binary) or exits.
; Inputs: None
; Outputs: Console output and branching behavior
; Memory Usage: userInput
; Register Usage: EAX, EDX
; **********************************************************************

main PROC

mainLoop:
    mov edx, OFFSET menu                  ; Load address of menu string
    call WriteString                      ; Print the main menu to console

    mov edx, OFFSET promptChoice          ; Load address of the prompt for menu choice
    call WriteString                      ; Display the prompt
    call ReadInt                          ; Read user's menu option into EAX

    cmp eax, 1                            ; Check if user chose Decimal
    je DecimalInput                       ; Jump to Decimal input if yes
    cmp eax, 2                            ; Check if Hexadecimal selected
    je HexInput                           ; Jump to Hex input procedure
    cmp eax, 3                            ; Check if Binary selected
    je BinInput                           ; Jump to Binary input procedure
    cmp eax, 4                            ; Check if Exit selected
    je ExitProgram                        ; Exit the program

    mov edx, OFFSET errMsg                ; Load address of error message
    call WriteString                      ; Display error for invalid input
    jmp mainLoop                          ; Repeat the loop

DecimalInput:
    mov edx, OFFSET promptDec             ; Load Decimal input prompt
    call WriteString                      ; Show prompt to user
    call ReadInt                          ; Read input as a 32-bit signed integer
    mov userInput, eax                    ; Store result in userInput
    call DisplayResults                   ; Show converted values
    jmp mainLoop                          ; Return to menu

HexInput:
    mov edx, OFFSET promptHex             ; Load Hexadecimal prompt
    call WriteString                      ; Show prompt to user
    call ReadHex                          ; Read hexadecimal input
    mov userInput, eax                    ; Store value in userInput
    call DisplayResults                   ; Show all format conversions
    jmp mainLoop                          ; Return to menu

BinInput:
    mov edx, OFFSET promptBin             ; Load Binary prompt
    call WriteString                      ; Show prompt to user
    call ReadBin                          ; Convert binary string to number
    mov userInput, eax                    ; Store binary-converted result
    call DisplayResults                   ; Show Decimal, Hex, Binary
    jmp mainLoop                          ; Return to main menu

ExitProgram:
    INVOKE ExitProcess, 0                 ; Exit cleanly

main ENDP

; **********************************************************************
; Procedure Name: DisplayResults
; Description: Displays userInput in Decimal, Hexadecimal, and Binary.
; Inputs: userInput (DWORD) from previous input
; Outputs: Console output of converted formats
; Memory Usage: None
; Register Usage: EAX, EDX
; **********************************************************************

DisplayResults PROC
    mov edx, OFFSET msgResults            ; Load "Conversion Results" heading
    call WriteString                      ; Print results heading

    mov edx, OFFSET msgDec                ; Load label for Decimal value
    call WriteString                      ; Print label
    mov eax, userInput                    ; Load value to display
    call WriteInt                         ; Display decimal
    call Crlf                             ; New line

    mov edx, OFFSET msgHex                ; Load Hex label
    call WriteString                      ; Print label
    mov eax, userInput                    ; Load same value
    call WriteHexGrouped                  ; Display grouped hex
    call Crlf                             ; New line

    mov edx, OFFSET msgBin                ; Load Binary label
    call WriteString                      ; Print label
    mov eax, userInput                    ; Load same value
    call WriteBinGrouped                  ; Display grouped binary
    call Crlf                             ; New line
    ret
DisplayResults ENDP

; **********************************************************************
; Procedure Name: ReadBin
; Description: Converts a binary string input into a 32-bit integer.
; Inputs: String entered by user (0s and 1s)
; Outputs: EAX = converted binary number
; Memory Usage: inputBuffer
; Register Usage: EAX, EBX, ESI
; **********************************************************************

ReadBin PROC
    xor ebx, ebx                          ; Clear EBX to accumulate value
    xor eax, eax                          ; Clear EAX

    mov edx, OFFSET inputBuffer           ; Set input buffer for ReadString
    mov ecx, SIZEOF inputBuffer           ; Set max size of input
    call ReadString                       ; Read input from user into buffer

    mov esi, OFFSET inputBuffer           ; ESI = start of input string

ParseLoop:
    mov al, [esi]                         ; Load current char into AL
    cmp al, 0                             ; Check for null terminator
    je FinishParse                        ; End loop if reached

    cmp al, '0'                           ; If character is '0'
    je StoreZero                          ; Jump to handle storing 0

    cmp al, '1'                           ; If character is '1'
    je StoreOne                           ; Jump to handle storing 1

    inc esi                               ; Invalid char, skip it
    jmp ParseLoop                         ; Continue parsing

StoreZero:
    shl ebx, 1                            ; Shift bits left to make room for next
    inc esi                               ; Move to next char
    jmp ParseLoop                         ; Loop again

StoreOne:
    shl ebx, 1                            ; Shift left
    or  bl, 1                             ; Set lowest bit to 1
    inc esi                               ; Move to next char
    jmp ParseLoop                         ; Loop again

FinishParse:
    mov eax, ebx                          ; Move the fully converted binary result from EBX to EAX for return
    ret                                   ; Return from ReadBin procedure
ReadBin ENDP                              ; End of ReadBin procedure

; **********************************************************************
; Procedure Name: WriteHexGrouped
; Description: Outputs a 32-bit value in Hex, grouped with a space
;              between the first 4 and last 4 digits (nibbles).
; Inputs: EAX = value to print
; Outputs: Console Hex output
; Memory Usage: None
; Register Usage: EAX, ECX, EDX
; **********************************************************************

WriteHexGrouped PROC
    push eax                              ; Save EAX on stack to preserve original value
    push ecx                              ; Save ECX on stack to preserve loop counter
    push edx                              ; Save EDX on stack to preserve working copy of input

    mov edx, eax                          ; Copy input value from EAX to EDX for manipulation
    mov ecx, 8                            ; Initialize loop counter to 8 hex digits (32 bits / 4)

print_hex_loop:
    mov eax, edx                          ; Copy working value from EDX to EAX for bit manipulation
    shr eax, 28                           ; Shift right 28 bits to isolate the highest nibble (4 bits)
    and al, 0Fh                           ; Mask all but the lowest 4 bits (nibble)

    add al, '0'                           ; Convert numeric value 0-9 to ASCII character
    cmp al, '9'                           ; Check if value is between 0 and 9
    jbe print_hex_char                    ; If yes, skip A-F adjustment
    add al, 7                             ; If value is 10-15, convert to 'A'-'F' ASCII range

print_hex_char:
    call WriteChar                        ; Output the current Hex character to the console

    shl edx, 4                            ; Shift left 4 bits to prepare next nibble for output
    dec ecx                               ; Decrement loop counter (one digit printed)

    cmp ecx, 4                            ; Check if 4 digits have been printed so far
    jne skip_space                        ; If not, skip inserting a space

    mov al, ' '                           ; Prepare a space character to group Hex output
    call WriteChar                        ; Output the space to the console

skip_space:
    cmp ecx, 0                            ; Check if there are more Hex digits to print
    jne print_hex_loop                    ; If yes, loop again to print next nibble

    pop edx                               ; Restore original EDX value from stack
    pop ecx                               ; Restore original ECX value from stack
    pop eax                               ; Restore original EAX value from stack
    ret                                   ; Return from procedure

WriteHexGrouped ENDP                      ; End of WriteHexGrouped procedure

; **********************************************************************
; Procedure Name: WriteBinGrouped
; Description: Outputs 32-bit integer in Binary format, grouped into
;              sets of 4 bits with spaces in between for clarity.
; Inputs: EAX = value to print
; Outputs: Console Binary output
; Memory Usage: None
; Register Usage: EAX, ECX, EDX, EBX
; **********************************************************************

WriteBinGrouped PROC
    push eax                              ; Save EAX on stack to preserve input value
    push ecx                              ; Save ECX on stack to preserve loop counter
    push edx                              ; Save EDX on stack to preserve working copy of input

    mov edx, eax                          ; Copy input value from EAX to EDX for bit manipulation
    mov ecx, 31                           ; Set loop counter to 31 (processing bits 31 down to 0)

print_bin_loop:
    mov eax, edx                          ; Copy working value from EDX to EAX for shifting
    shr eax, cl                           ; Shift right by ECX bits to bring desired bit to position 0
    and al, 1                             ; Mask off all bits except lowest bit (bit 0)
    add al, '0'                           ; Convert numeric 0 or 1 to ASCII character
    call WriteChar                        ; Output current binary digit to the console

    mov ebx, ecx                          ; Copy current bit index to EBX for space check
    and ebx, 3                            ; Perform modulus 4 (EBX = ECX mod 4) to check grouping
    cmp ebx, 0                            ; If result is 0, it's time to insert a space
    jne skip_space_bin                    ; If not 0, skip space insertion

    cmp ecx, 31                           ; Avoid inserting a space before the first bit
    je skip_space_bin                     ; Skip space if this is the first digit

    mov al, ' '                           ; Load a space character into AL
    call WriteChar                        ; Output the space to the console

skip_space_bin:
    dec ecx                               ; Decrement bit index (move to next bit to the right)
    jnl print_bin_loop                    ; If ECX >= 0, loop again to print next bit

    pop edx                               ; Restore original EDX value from stack
    pop ecx                               ; Restore original ECX value from stack
    pop eax                               ; Restore original EAX value from stack
    ret                                   ; Return from procedure

WriteBinGrouped ENDP                      ; End of WriteBinGrouped procedure

END main                                  ; Marks the end of the program source file