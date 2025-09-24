; **********************************************************************;
; Program Name:   String Processor (StringProcessor.asm)                ;
; Program Description: Removes non-alphabetic characters from input.    ;
;    Step 3: Add a simple repeat loop.                                  ;
; Author:          Shawn Ellinwood                                      ;
; Course:          CSC2025-X00                                          ;
; Creation Date:   March 5th, 2025                                      ;
; Revision Date:   March 8th, 2025 (Step 3: Fixed Repeat Option)        ;
; **********************************************************************;

INCLUDE C:\Irvine\Irvine32.inc
INCLUDELIB C:\Irvine\Irvine32.lib

.data
; **********************************************************************;
; Data Section                                                          ;
; - Stores strings, buffers, and messages for input/output.             ;
; **********************************************************************;
bufferSize  EQU 101        ; Max input size (100 chars + null terminator)
prompt      BYTE "Please enter a one-line string (max 100 characters): ", 0
userInput   BYTE bufferSize DUP(0)   ; Buffer for user input
filteredString BYTE bufferSize DUP(0) ; Buffer for filtered output
newLine     BYTE 0Dh, 0Ah, 0         ; Newline sequence for formatting
inputTooLongMsg BYTE "Error: Input too long! Max 100 characters allowed.", 0Dh, 0Ah, 0
emptyInputMsg BYTE "Error: Input cannot be empty. Please enter a string.", 0Dh, 0Ah, 0
onlySpacesMsg BYTE "Error: Input cannot be only spaces. Please enter valid text.", 0Dh, 0Ah, 0
filteredMsg BYTE "Compressed String: ", 0
repeatPrompt BYTE "Would you like to enter another string (y/n)? ", 0
userResponse BYTE 2 DUP(0)  ; Buffer for y/n response

.code
; **********************************************************************;
; Procedure: main PROC                                                  ;
; - Controls program execution. Handles user input, validation,        ;
;   processing, output, and repeat loop.                               ;
; - Inputs: User enters a string (max 100 characters).                  ;
; - Outputs: Displays the compressed string with only letters.         ;
; - Registers Used: EAX (input length), EDX (output display),          ;
;   ECX (loop counter), ESI (string pointer).                          ;
; **********************************************************************;
main PROC
startLoop:
    mov edx, OFFSET prompt  ; Load and display user input prompt
    call WriteString  

    mov edx, OFFSET userInput  ; Set buffer address for input storage
    mov ecx, bufferSize - 1    ; Set max input length (100 chars + null terminator)
    call ReadString            ; Read user input from keyboard

    cmp eax, 0                 ; Check if input is empty
    jne check_spaces           ; If not empty, check for spaces

    mov edx, OFFSET emptyInputMsg  ; Print error for empty input
    call WriteString
    jmp startLoop              ; Restart input loop

check_spaces:
    mov ecx, eax          ; Store input length in ECX
    mov esi, OFFSET userInput
    call isOnlySpaces     ; Check if input is only spaces
    cmp eax, 1            ; If EAX == 1, input contains only spaces
    jne check_length

    mov edx, OFFSET onlySpacesMsg  ; Print error for spaces-only input
    call WriteString
    jmp startLoop           ; Restart input

check_length:
    cmp eax, bufferSize - 1  ; Check if input exceeds 100 characters
    jbe process_input        ; If within limit, process input

    mov edx, OFFSET inputTooLongMsg  ; Print error for long input
    call WriteString
    jmp startLoop

process_input:
    call filterAlpha   ; Call function to remove non-alphabetic characters

    ; Print newline for readability
    mov edx, OFFSET newLine
    call WriteString

    ; Display the filtered string
    mov edx, OFFSET filteredMsg
    call WriteString

    mov edx, OFFSET filteredString
    call WriteString

    ; Ask user if they want to enter another string
askAgain:
    mov edx, OFFSET newLine   ; Print a blank line for readability
    call WriteString
    mov edx, OFFSET repeatPrompt  ; Print repeat question
    call WriteString

    mov edx, OFFSET userResponse  ; Store user response
    mov ecx, 2                    ; Read single character + null terminator
    call ReadString

    mov al, BYTE PTR userResponse  ; Load first character of response
    cmp al, 'y'                    ; Check if user entered 'y'
    je startLoop                    ; If yes, restart program

    cmp al, 'n'                    ; Check if user entered 'n'
    je exitProgram                  ; If yes, exit program

    jmp askAgain                    ; Otherwise, ask again

exitProgram:
    INVOKE ExitProcess, 0
main ENDP

; **********************************************************************;
; Procedure: filterAlpha                                                ;
; - Removes non-alphabetic characters from userInput.                  ;
; - Inputs:                                                             ;
;    - `userInput` (original string entered by user).                   ;
; - Outputs:                                                            ;
;    - `filteredString` (string with only alphabetic characters).       ;
; - Registers Used:                                                     ;
;    - `ESI` (input string pointer).                                    ;
;    - `EDI` (output string pointer).                                   ;
;    - `ECX` (loop counter for scanning characters).                    ;
; **********************************************************************;
filterAlpha PROC
    push esi
    push edi
    push ecx

    mov esi, OFFSET userInput      ; Load input string
    mov edi, OFFSET filteredString ; Load output buffer
    mov ecx, bufferSize - 1        ; Max length

scanLoop:
    lodsb               ; Load next character from userInput into AL
    cmp al, 0           ; Check if it's the null terminator (end of string)
    je endFilter        ; If null, exit loop

    cmp al, 'A'         ; Compare if character is below 'A'
    jl skipChar         ; If below, ignore it
    cmp al, 'Z'         ; Compare if within 'A-Z'
    jle storeChar       ; If yes, store it

    cmp al, 'a'         ; Compare if character is below 'a'
    jl skipChar         ; If below, ignore it
    cmp al, 'z'         ; Compare if within 'a-z'
    jg skipChar         ; If above, ignore it

storeChar:
    stosb               ; Store valid alphabetic character in filteredString
    jmp scanLoop        ; Continue processing the next character

skipChar:
    jmp scanLoop        ; Skip non-letter character, move to next

endFilter:
    mov al, 0       ; Null-terminate filteredString
    stosb

    pop ecx
    pop edi
    pop esi
    ret
filterAlpha ENDP

; **********************************************************************;
; Procedure: isOnlySpaces                                               ;
; - Checks if input contains only spaces (no valid characters).         ;
; - Inputs: `userInput` string                                          ;
; - Outputs: `EAX = 1` (only spaces) or `EAX = 0` (contains letters)    ;
; - Registers Used: `ESI` (input pointer), `ECX` (loop counter)         ;
; **********************************************************************;
isOnlySpaces PROC
    push ecx
    push esi
    mov eax, 1

checkNext:
    cmp ecx, 0
    je done
    lodsb
    cmp al, ' '
    jne notOnlySpaces
    loop checkNext

notOnlySpaces:
    mov eax, 0

done:
    pop esi
    pop ecx
    ret
isOnlySpaces ENDP

END main
