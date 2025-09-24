; **********************************************************************;
; Program Name:   String Letter Count (StringLetterCount.asm)          ;
; Program Description: Removes non-alphabetic characters from input    ;
;    and builds a case-insensitive letter frequency table (A–Z).       ;
; Author:          Shawn Ellinwood                                      ;
; Course:          CSC2025-X00 – Assembly Language                      ;
; Program Title:   Homework 7 – String Compression and Frequency Table ;
; Creation Date:   March 19th, 2025                                     ;
; Revision Date:   March 20th, 2025 (Step 4: Fixed display output loop) ;
; **********************************************************************;


INCLUDE C:\Irvine\Irvine32.inc
INCLUDELIB C:\Irvine\Irvine32.lib

.data
; ---------------------- CONSTANTS & STRINGS --------------------------
bufferSize      EQU 101                            ; Max input length (100 chars + null terminator)
prompt          BYTE "Please enter a one-line string (max 100 characters): ", 0
repeatPrompt    BYTE "Would you like to enter another string (y/n)? ", 0
filteredMsg     BYTE "Compressed String: ", 0
inputTooLongMsg BYTE "Error: Input too long! Max 100 characters allowed.", 0Dh, 0Ah, 0
emptyInputMsg   BYTE "Error: Input cannot be empty. Please enter a string.", 0Dh, 0Ah, 0
onlySpacesMsg   BYTE "Error: Input cannot be only spaces. Please enter valid text.", 0Dh, 0Ah, 0
headerLine      BYTE "A  B  C  D  E  F  G  H  I  J  K  L  M  N  O  P  Q  R  S  T  U  V  W  X  Y  Z", 0
space           BYTE "  ", 0                       ; Two spaces for clean formatting
newLine         BYTE 0Dh, 0Ah, 0                   ; Carriage return and line feed

; ---------------------- BUFFERS & ARRAYS ----------------------------
userInput       BYTE bufferSize DUP(0)             ; Raw user input buffer
filteredString  BYTE bufferSize DUP(0)             ; Compressed version with only letters
userResponse    BYTE 2 DUP(0)                      ; Stores user's 'y/n' answer
letterFreqs     WORD 26 DUP(0)                     ; Letter frequency array (a–z)

.code
main PROC
startLoop:
    mov edx, OFFSET prompt          ; Load address of user prompt message
    call WriteString                ; Display the prompt to the user

    mov edx, OFFSET userInput       ; Set EDX to point to input buffer
    mov ecx, bufferSize - 1         ; Allow up to 100 characters
    call ReadString                 ; Read string input from user

    cmp eax, 0                      ; Check if the user entered nothing
    jne check_spaces                ; If not empty, continue to check spaces
    mov edx, OFFSET emptyInputMsg   ; Load error message for empty input
    call WriteString                ; Display the error message
    jmp startLoop                   ; Restart input loop

check_spaces:
    mov ecx, eax                    ; Copy input length to ECX
    mov esi, OFFSET userInput       ; Load pointer to user input
    call isOnlySpaces               ; Call procedure to check for all spaces
    cmp eax, 1                      ; If return = 1, input has only spaces
    jne check_length                ; If not, continue to check length
    mov edx, OFFSET onlySpacesMsg   ; Load error message for space-only input
    call WriteString                ; Display error
    jmp startLoop                   ; Restart input loop

check_length:
    cmp eax, bufferSize - 1         ; Is input too long?
    jbe process_input               ; If not too long, continue
    mov edx, OFFSET inputTooLongMsg ; Load error message for long input
    call WriteString                ; Display error
    jmp startLoop                   ; Restart input loop

process_input:
    call filterAlpha                ; Remove non-alphabetic characters

    mov edx, OFFSET newLine         ; Load newline for spacing
    call WriteString                ; Print newline

    mov edx, OFFSET filteredMsg     ; Load "Compressed String: " label
    call WriteString                ; Display label

    mov edx, OFFSET filteredString  ; Load address of filtered string
    call WriteString                ; Display the compressed string

    call countLetterFrequencies     ; Count each letter in filtered string
    call displayLetterFrequencies   ; Display letter frequency table

askAgain:
    mov edx, OFFSET newLine         ; Print a newline for clarity
    call WriteString

    mov edx, OFFSET repeatPrompt    ; Load repeat question message
    call WriteString                ; Display the message

    mov edx, OFFSET userResponse    ; Set buffer to store user answer
    mov ecx, 2                      ; Allow one character + null terminator
    call ReadString                 ; Get user's response

    mov al, userResponse            ; Load first character of response
    or al, 20h                      ; Convert to lowercase (makes 'Y' into 'y')
    cmp al, 'y'                     ; Compare to 'y'
    je startLoop                    ; If 'y', repeat program

    cmp al, 'n'                     ; Compare to 'n'
    je exitProgram                  ; If 'n', exit program

    jmp askAgain                    ; Otherwise, ask again

exitProgram:
    INVOKE ExitProcess, 0          ; Exit program
main ENDP

; **********************************************************************;
; Procedure: filterAlpha                                                ;
; - Removes non-alphabetic characters from userInput.                  ;
; - Inputs: userInput (string entered by user)                         ;
; - Outputs: filteredString (contains only A–Z, a–z)                   ;
; - Registers Used: AL, ESI (input), EDI (output), ECX                 ;
; - Logic: Loops through userInput, checks if each char is a letter,  ;
;   and copies only letters to filteredString.                         ;
; **********************************************************************;

filterAlpha PROC
    push esi                        ; Save ESI (input pointer)
    push edi                        ; Save EDI (output pointer)
    push ecx                        ; Save ECX (loop counter)

    mov esi, OFFSET userInput       ; ESI points to original input string
    mov edi, OFFSET filteredString  ; EDI points to destination buffer
    mov ecx, bufferSize - 1         ; Max input size for scanning loop

scanLoop:
    lodsb                           ; Load next byte from userInput into AL
    cmp al, 0                       ; Check for null terminator
    je endFilter                    ; End of string, exit loop

    cmp al, 'A'                     ; Check if character is below 'A'
    jl skipChar                     ; If less than 'A', skip character
    cmp al, 'Z'                     ; If A–Z, keep it
    jle storeChar                   ; Valid uppercase letter

    cmp al, 'a'                     ; Check if character is below 'a'
    jl skipChar                     ; If below 'a', skip
    cmp al, 'z'                     ; Check if character is greater than 'z'
    jg skipChar                     ; If above 'z', skip

storeChar:
    stosb                           ; Store valid character in filteredString
    jmp scanLoop                    ; Continue loop

skipChar:
    jmp scanLoop                    ; Skip current char, continue

endFilter:
    mov al, 0                       ; Null-terminate filteredString
    stosb

    pop ecx                         ; Restore ECX
    pop edi                         ; Restore EDI
    pop esi                         ; Restore ESI
    ret                             ; Return to caller
filterAlpha ENDP

; **********************************************************************;
; Procedure: isOnlySpaces                                               ;
; - Checks whether the input string contains only space characters.    ;
; - Inputs: ESI = address of userInput, ECX = length of input          ;
; - Outputs: EAX = 1 (only spaces), EAX = 0 (has other characters)     ;
; - Registers Used: AL, EAX, ESI, ECX                                  ;
; - Logic: Loops through the input, and if any non-space is found,     ;
;   sets EAX = 0 and exits early.                                      ;
; **********************************************************************;

isOnlySpaces PROC
    push ecx                        ; Save ECX (loop counter)
    push esi                        ; Save ESI (input pointer)
    mov eax, 1                      ; Assume all spaces (true by default)

checkNext:
    cmp ecx, 0                      ; Have we checked all characters?
    je done                         ; If yes, we're done

    lodsb                           ; Load next byte from userInput into AL
    cmp al, ' '                     ; Is this a space?
    jne notOnlySpaces               ; If not a space, input has non-space

    loop checkNext                  ; Decrement ECX and repeat loop

notOnlySpaces:
    mov eax, 0                      ; Found a non-space character

done:
    pop esi                         ; Restore ESI
    pop ecx                         ; Restore ECX
    ret                             ; Return result in EAX
isOnlySpaces ENDP

; **********************************************************************;
; Procedure: countLetterFrequencies                                     ;
; - Counts the frequency of each letter (A–Z or a–z) in filteredString. ;
; - Converts uppercase letters to lowercase for case-insensitive count. ;
; - Inputs: filteredString (null-terminated string of only letters)     ;
; - Outputs: letterFreqs array (WORD[26]) updated with counts           ;
; - Registers Used: AL, EAX, ECX, ESI, EDX                              ;
; - Logic: Clears the letterFreqs array, then loops through the string,;
;   converts each letter to lowercase, calculates index 0–25, and      ;
;   increments the corresponding array entry.                          ;
; **********************************************************************;

countLetterFrequencies PROC
    push esi                        ; Save ESI (input pointer)
    push ecx                        ; Save ECX (loop counter)
    push edx                        ; Save EDX (array pointer)

    ; ---------------- Clear the frequency array ----------------
    mov ecx, 26                     ; Loop 26 times (for A–Z)
    mov edx, OFFSET letterFreqs     ; Point EDX to start of array

clearLoop:
    mov WORD PTR [edx], 0           ; Clear each WORD entry
    add edx, 2                      ; Move to next WORD
    loop clearLoop                  ; Repeat 26 times

    ; ---------------- Count letters from filteredString --------
    mov esi, OFFSET filteredString  ; Load input string pointer

countLoop:
    lodsb                           ; Load next character into AL
    cmp al, 0                       ; Check for null terminator
    je doneCount                    ; If null, we're done

    ; ---------- Convert uppercase A–Z to lowercase -------------
    cmp al, 'A'                     ; Is char < 'A'?
    jb skipChar                     ; If yes, skip
    cmp al, 'Z'                     ; Is char <= 'Z'?
    ja checkLower                   ; If no, check for lowercase
    add al, 32                      ; Convert uppercase to lowercase

checkLower:
    cmp al, 'a'                     ; Is char >= 'a'?
    jb skipChar                     ; If not, skip
    cmp al, 'z'                     ; Is char <= 'z'?
    ja skipChar                     ; If not, skip

    ; ---------- Map 'a'–'z' to index 0–25 ----------------------
    sub al, 'a'                     ; Get index (0 for 'a', 25 for 'z')
    movzx edx, al                   ; Zero-extend AL to EDX
    shl edx, 1                      ; Multiply by 2 (WORD = 2 bytes)

    inc WORD PTR [letterFreqs + edx] ; Increment count at index

skipChar:
    jmp countLoop                   ; Continue scanning string

doneCount:
    pop edx                         ; Restore EDX
    pop ecx                         ; Restore ECX
    pop esi                         ; Restore ESI
    ret                             ; Return
countLetterFrequencies ENDP

; **********************************************************************;
; Procedure: displayLetterFrequencies                                   ;
; - Displays the frequency of each letter (A–Z) in a formatted row.     ;
; - Inputs: letterFreqs array (26 WORD values)                         ;
; - Outputs: Prints heading and counts aligned underneath              ;
; - Registers Used: EAX, ECX, EDX, EBX                                 ;
; - Logic: Prints header line, then iterates through letterFreqs       ;
;   printing each number with spacing for alignment.                   ;
; **********************************************************************;

displayLetterFrequencies PROC
    push ecx                        ; Save ECX (loop counter)
    push edx                        ; Save EDX (used for output)
    push ebx                        ; Save EBX (used for array pointer)

    mov edx, OFFSET newLine         ; Print newline before the table
    call WriteString

    mov edx, OFFSET headerLine      ; Load address of header ("A B C...")
    call WriteString                ; Display the header line

    mov edx, OFFSET newLine         ; Print another newline
    call WriteString

    mov ecx, 26                     ; Loop 26 times (for each letter)
    mov ebx, OFFSET letterFreqs     ; Point to start of letterFreqs array

printLoop:
    movzx eax, WORD PTR [ebx]       ; Load current letter's frequency into EAX
    call WriteDec                   ; Print the number

    mov edx, OFFSET space           ; Load two spaces for formatting
    call WriteString                ; Print spacing

    add ebx, 2                      ; Move to next WORD in the array
    loop printLoop                  ; Repeat for all letters

    mov edx, OFFSET newLine         ; Print final newline after table
    call WriteString

    pop ebx                         ; Restore EBX
    pop edx                         ; Restore EDX
    pop ecx                         ; Restore ECX
    ret                             ; Return
displayLetterFrequencies ENDP


END main
