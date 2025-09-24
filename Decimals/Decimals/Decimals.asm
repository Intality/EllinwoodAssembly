; **********************************************************************
; Program Name:   Decimals.asm
; Program Description: Prompts user for a decimal number and a precision
;                      value between 1 and 4, rounds the number manually 
;                      using truncation, and displays it in both scientific
;                      and decimal format (extra credit).
; Author: Shawn Ellinwood
; Course: CSC2025-X00
; Program Title: HW #10 Decimal Precision Rounding
; Date: April 15th, 2025
;Revision Date: April 18th, 2025
;Revision Notes: Changed out put from scientific to decimal (extra credit attempt)
; **********************************************************************

INCLUDE C:\Irvine\Irvine32.inc
INCLUDELIB C:\Irvine\Irvine32.lib

.data
; -----------------------------
; Prompt and Message Strings
; -----------------------------
signFlag DWORD 0          ; Flag to track negative sign
promptNumber    BYTE "Enter a decimal number (e.g., 34.26598): ",0
promptPrecision BYTE "Enter a precision (1-4): ",0
invalidMsg      BYTE "Invalid precision! Must be 1, 2, 3, or 4.",0Dh,0Ah,0
repeatPrompt    BYTE "Would you like to try again? (y/n): ",0

msgOriginal     BYTE "The original number entered was ",0
msgConfirmPrec  BYTE "You selected to set the precision to ",0
msgResultPrefix BYTE "Precision - ",0
newline         BYTE 0Dh,0Ah,0
colonSpace      BYTE ": ",0

; -----------------------------
; Working Variables
; -----------------------------
userInputFloat  REAL8 ?           ; Stores original user float input
roundedFloat    REAL8 ?           ; Final rounded result
tenPower        REAL8 ?           ; 10^precision value
intTemp         SDWORD ?          ; Integer form of scaled float (truncated)
bufferIntResult SDWORD ?          ; Final integer result for decimal output
againInput      BYTE ?            ; Stores 'y' or 'n'
precisionVal    DWORD ?           ; Precision selected by user
bufferStr       BYTE 32 DUP(?)    ; Buffer for building decimal string
BUFFER_SIZE = 32          ; Size of bufferStr
BASE10      = 10          ; Base for decimal conversion
ASCII_ZERO EQU 48        ; ASCII value of '0'


; **********************************************************************
; Constants (Powers of 10)
; Description: These values correspond to the user's selected precision.
;              Used to scale the floating-point number before truncation.
; **********************************************************************
power10_1   REAL8 10.0       ; 10^1 - for 1 decimal place
power10_2   REAL8 100.0      ; 10^2 - for 2 decimal places
power10_3   REAL8 1000.0     ; 10^3 - for 3 decimal places
power10_4   REAL8 10000.0    ; 10^4 - for 4 decimal places


.code
main PROC
; **********************************************************************
; Main Procedure
; Description: Full flow from user input, validation, rounding, to output.
; Inputs: Floating-point number, precision value (1-4)
; Outputs: Rounded result in decimal format (extra credit)
; Memory Used: userInputFloat, precisionVal, roundedFloat, bufferIntResult
; Registers Used: EAX, EBX, ECX, EDX, ST(0-2)
; **********************************************************************

repeatLoop:
    ; **************************************************************
    ; Loop Start - Repeats the full process unless user exits
    ; This section reads a decimal number from the user, displays it,
    ; and prepares for rounding and formatting.
    ; **************************************************************

    finit                               ; Re-initialize the FPU to clear any prior state or errors

    ; --- Prompt the user to enter a decimal number ---
    mov edx, OFFSET promptNumber        ; Load the address of the input prompt message
    call WriteString                    ; Display the prompt: "Enter a decimal number..."

    call ReadFloat                      ; Read the user's typed-in decimal number
    fstp userInputFloat                 ; Store the number into memory (REAL8 variable)

    ; --- Display the number the user just entered ---
    mov edx, OFFSET msgOriginal         ; Load the message prefix: "The original number entered was "
    call WriteString                    ; Print the prefix message

    fld userInputFloat                  ; Load the original number from memory into the FPU
    call WriteFloat                     ; Print the number in scientific notation using Irvine32
    call Crlf                           ; Move to the next line for clean output


precisionEntry:
    ; **********************************************************************
    ; Prompt the user to enter a precision level (1-4)
    ; This section:
    ; - Displays the prompt and reads the precision
    ; - Validates the range (must be 1, 2, 3, or 4)
    ; - Echoes the precision back to the user
    ; - Selects the appropriate power of 10 for scaling
    ; **********************************************************************

    ; --- Ask the user for the precision value ---
    mov edx, OFFSET promptPrecision      ; Load address of the precision prompt
    call WriteString                     ; Display: "Enter a precision (1-4):"
    call ReadInt                         ; Read integer value into EAX
    mov precisionVal, eax                ; Store value in precisionVal variable

    ; --- Validate that the input is within the accepted range (1-4) ---
    cmp eax, 1                           ; Is it less than 1?
    jl invalidPrecision                  ; If so, it's invalid â€" jump to error
    cmp eax, 4                           ; Is it greater than 4?
    jg invalidPrecision                  ; If so, it's invalid â€” jump to error

    ; --- Echo the selected precision back to the user ---
    mov edx, OFFSET msgConfirmPrec       ; Load message: "You selected to set..."
    call WriteString                     ; Display the message
    mov eax, precisionVal                ; Move precision into EAX for output
    call WriteDec                        ; Display it without a leading plus sign
    call Crlf                            ; Print a newline for formatting

    ; **********************************************************************
    ; Precision Dispatch: Load the appropriate 10^n scaling factor
    ; Based on the selected precision value (1-4), the corresponding 
    ; constant (10.0, 100.0, 1000.0, or 10000.0) is loaded and stored 
    ; into the variable 'tenPower' for use during rounding.
    ; **********************************************************************

    cmp precisionVal, 1
    je setPower1                         ; Jump to load 10.0
    cmp precisionVal, 2
    je setPower2                         ; Jump to load 100.0
    cmp precisionVal, 3
    je setPower3                         ; Jump to load 1000.0
    cmp precisionVal, 4
    je setPower4                         ; Jump to load 10000.0

setPower1:
    fld power10_1                        ; Load 10.0 into FPU stack
    fstp tenPower                        ; Store in tenPower for later use
    jmp doRounding                       ; Jump to rounding logic

setPower2:
    fld power10_2                        ; Load 100.0 into FPU
    fstp tenPower                        ; Store into tenPower
    jmp doRounding

setPower3:
    fld power10_3                        ; Load 1000.0 into FPU
    fstp tenPower                        ; Store into tenPower
    jmp doRounding

setPower4:
    fld power10_4                        ; Load 10000.0 into FPU
    fstp tenPower                        ; Store into tenPower
    jmp doRounding                       
    

invalidPrecision:
    ; **********************************************************************
    ; Handles invalid precision input (not in range 1–4)
    ; **********************************************************************
    mov edx, OFFSET invalidMsg          ; Load error message
    call WriteString                    ; Display invalid precision error
    jmp precisionEntry                  ; Return to precision entry

    doRounding:
    ; **********************************************************************
    ; Manual Rounding Logic (No FRNDINT)
    ; Description: 
    ;   1. Multiplies the user input by 10^precision to shift the decimal
    ;   2. Truncates to an integer using FISTP (drops digits beyond target)
    ;   3. Converts truncated int back to float
    ;   4. Divides by 10^precision to restore decimal location
    ;   5. Prepares result for extra credit: formats into readable decimal
    ; **********************************************************************

    fld userInputFloat                  ; Load user float input onto FPU stack
    fld tenPower                        ; Load 10^precision into FPU
    fmul                                ; Multiply input × 10^precision

    fistp intTemp                       ; Truncate decimal by storing as integer

    fild intTemp                        ; Reload the integer back as float

    fld tenPower                        ; Load 10^precision again
    fdiv                                ; Divide float / 10^precision
    fstp roundedFloat                   ; Store the rounded float result

    ; **********************************************************************
    ; Extra Credit Output Setup
    ; Multiply final result again to shift decimal, truncate, and convert
    ; **********************************************************************

    fld roundedFloat                    ; Reload rounded float
    fld tenPower                        ; Load 10^precision again
    fmul                                ; Multiply to shift decimal back into integer form
    fistp bufferIntResult               ; Store as final integer result

    ; --- Print formatted result label ---
    mov edx, OFFSET msgResultPrefix     ; Load label: "Precision - "
    call WriteString                    ; Display prefix

    mov eax, precisionVal               ; Move precision into EAX
    call WriteDec                       ; Display the selected precision

    mov edx, OFFSET colonSpace          ; Load ": " for clean output
    call WriteString                    ; Print ": "

    call PrintDecimalRounded            ; Display formatted decimal result



    ; **********************************************************************
    ; Ask the user if they want to repeat the process
    ; **********************************************************************
    mov edx, OFFSET repeatPrompt        ; Load prompt: "Would you like to try again?"
    call WriteString                    ; Display prompt
    call ReadChar                       ; Read a single character input
    mov againInput, al                  ; Store user's choice (ASCII value)
    call Crlf                           ; Print newline for spacing

    ; **********************************************************************
    ; Check if the user entered 'y' or 'Y' to repeat the program
    ; **********************************************************************
    cmp al, 'y'                         ; Compare input with lowercase 'y'
    je repeatLoop                       ; If yes, jump to repeat
    cmp al, 'Y'                         ; Compare input with uppercase 'Y'
    je repeatLoop                       ; If yes, jump to repeat



    ; **********************************************************************
    ; Exit the program if the user does not want to repeat
    ; **********************************************************************
    INVOKE ExitProcess, 0              ; Exit the program cleanly

main ENDP

PrintDecimalRounded PROC
    ; **********************************************************************
    ; Procedure: PrintDecimalRounded
    ; Description: Converts bufferIntResult to a string with decimal point
    ;              and optional negative sign if needed.
    ; **********************************************************************

    mov eax, bufferIntResult        ; Load integer result
    mov signFlag, 0                 ; Assume positive

    cmp eax, 0
    jge skipNegate
    neg eax                         ; If negative, negate it
    mov signFlag, 1                 ; Set sign flag

skipNegate:
    mov ecx, BASE10                         ; Use defined constant instead of 10
    lea ebx, bufferStr + (BUFFER_SIZE - 1)  ; Last index in buffer
    mov byte ptr [ebx], 0                   ; Null-terminate the buffer


convertLoop:
    xor edx, edx                    ; Clear EDX before dividing (required)
    div ecx                         ; Divide EAX by BASE10, quotient in EAX, remainder in EDX
    add dl, ASCII_ZERO              ; Convert remainder to ASCII ('0' + digit)
    dec ebx                         ; Move buffer pointer back
    mov [ebx], dl                   ; Store ASCII digit at current buffer position
    test eax, eax                   ; Check if quotient is 0
    jnz convertLoop                 ; If not, continue looping

    mov esi, ebx                    ; ESI points to start of reversed digits
    lea edi, bufferStr              ; EDI points to start of buffer destination
    xor ecx, ecx                    ; Reset counter ECX to 0


copyLoop:
    mov al, [esi + ecx]           ; Load the current character from the source buffer (starting at EBX)
    test al, al                   ; Check if the character is the null terminator (0)
    jz copyDone                   ; If it is, we're done copying—jump to copyDone
    mov [edi + ecx], al           ; Copy the character to the destination buffer (starting at bufferStr)
    inc ecx                       ; Increment the counter to move to the next character
    jmp copyLoop                  ; Repeat the loop for the next character


copyDone:
    mov eax, ecx                    ; EAX = total number of characters copied (digit count)
    mov ebx, precisionVal           ; EBX = number of digits after the decimal (user precision)

    cmp ebx, eax
    jge maybePrintNegative          ; If precision >= total digits, skip inserting decimal point

    mov ecx, eax
    sub ecx, ebx                    ; ECX = position in the string to insert the decimal point

    lea edi, bufferStr              ; EDI points to the start of the string
    add edi, eax                    ; Move EDI to the end of the number string
    mov byte ptr [edi + 1], 0       ; Null-terminate after the shifted characters

shiftLoop:
    dec edi                         ; Move EDI one character back
    mov al, [edi]                   ; Load the character at current position
    mov [edi + 1], al               ; Shift character one position to the right
    cmp edi, OFFSET bufferStr       ; Check if we’ve reached the beginning of the buffer
    jnz shiftLoop                   ; If not, continue shifting characters

    mov byte ptr [bufferStr + ecx], '.' ; Insert the decimal point at the correct position

maybePrintNegative:
    cmp signFlag, 1                 ; Check if the original number was negative
    jne donePrinting                ; If not, skip minus sign logic and go to print

    ; --------------------------------------------------------
    ; Shift everything in bufferStr to the right by 1 byte 
    ; to make room for the minus sign at the beginning.
    ; --------------------------------------------------------

    lea edi, bufferStr              ; Load the starting address of bufferStr into EDI
    mov ecx, 0                      ; Initialize ECX to scan for the null terminator

findNull:
    cmp byte ptr [edi + ecx], 0     ; Check if current byte is null terminator
    je foundNull                    ; If yes, break out of the loop
    inc ecx                         ; Otherwise, move to the next byte
    jmp findNull

foundNull:
    mov byte ptr [edi + ecx + 1], 0 ; Extend string by one byte for shifting

shiftMinus:
    cmp ecx, 0                       ; Are we done shifting?
    jl minusInserted                ; If ECX < 0, shifting is done

    mov al, [edi + ecx]             ; Load character from current position
    mov [edi + ecx + 1], al         ; Shift it one byte to the right
    dec ecx                         ; Move to previous character
    jmp shiftMinus

minusInserted:
    mov byte ptr [bufferStr], '-'   ; Place the minus sign at the start of the string

donePrinting:
    mov edx, OFFSET bufferStr       ; Load final string address for output
    call WriteString                ; Print the formatted decimal string
    call Crlf                       ; Print newline for clean output
    ret                             ; Return from the procedure
PrintDecimalRounded ENDP



END main
