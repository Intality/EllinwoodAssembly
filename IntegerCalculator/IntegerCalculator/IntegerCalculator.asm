; **********************************************************************
; Program Name:   Integer Calculator (IntegerCalculator.asm)
; Program Description: 32-bit MASM x86 Integer Calculator with Menu
; Author: Shawn Ellinwood
; Course: CSC2025-X00
; Program Title: HW #8 Integer Calculator
; Creation Date: March 30, 2025
; Revision date: April 2nd, 2025
; Revision Notes: Added error handling for invalid input and menu options
; **********************************************************************

INCLUDE C:\Irvine\Irvine32.inc
INCLUDELIB C:\Irvine\Irvine32.lib

.data
; User prompt strings and messages
prompt1     BYTE "Please enter an integer value up to 16 bits in size: ", 0
prompt2     BYTE "Please enter another integer value up to 16 bits in size: ", 0
menu BYTE 0Dh,0Ah,
     "(1) Addition",0Dh,0Ah,
     "(2) Subtraction",0Dh,0Ah,
     "(3) Multiplication",0Dh,0Ah,
     "(4) Division",0Dh,0Ah,
     "(5) Enter new numbers",0Dh,0Ah,
     "(6) Exit",0Dh,0Ah,0
menuPrompt  BYTE "Please choose one of the menu options: ", 0


resultSum   BYTE 0Dh,0Ah, "The sum of ",0
resultDiff  BYTE 0Dh,0Ah, "The difference between ",0
resultProd  BYTE 0Dh,0Ah, "The product of ",0
resultDiv   BYTE 0Dh,0Ah, "The result of ",0
andIs       BYTE " and ",0
dividedBy   BYTE " divided by ",0
isResult    BYTE " is ",0
withRem     BYTE " with a remainder of ",0
newline     BYTE 0Dh,0Ah,0

errDivideByZero BYTE 0Dh,0Ah,"Error: Cannot divide by zero.",0Dh,0Ah,0
overflowMsg BYTE 0Dh,0Ah, "Overflow Error: Result exceeds 16-bit integer range (-32768 to +32767).", 0Dh,0Ah,0
errInvalid16Bit BYTE 0Dh,0Ah,"Oops! That number is too big or too small.",0Dh,0Ah,"Try something between -32768 and +32767.",0Dh,0Ah,0


errInvalidMenu BYTE 0Dh,0Ah,"Error: Invalid menu option. Please select a number between 1 and 6.",0Dh,0Ah,0


; Variables for storing inputs and computation results
val1        SWORD ?           ; First integer input
val2        SWORD ?           ; Second integer input
quotient    SWORD ?           ; Quotient from division
remainder   SWORD ?           ; Remainder from division
choice      DWORD ?           ; User-selected menu option

.code
main PROC
; ----------------------------------------------------------------------
; Functional Description:
;   Program prompts the user for two 16-bit integer values, presents a menu
;   of arithmetic operations, performs the selected operation, and displays
;   the result. Exits immediately after the selected calculation.
; Inputs:
;   Two integer inputs and one menu selection (all from user input)
; Outputs:
;   Arithmetic result clearly displayed to console
; Registers Used:
;   EAX, EBX, EDX
; Memory:
;   val1, val2, quotient, remainder, choice
; ----------------------------------------------------------------------

; Prompt and validate first integer input
; ----------------------------------------------------------------------
; Prompt user for the first 16-bit signed integer and validate it.
; This section includes validation for invalid input (non-integer),
; and checks for values outside the 16-bit signed range.
; ----------------------------------------------------------------------
get_val1:
    mov edx, OFFSET prompt1      ; Load the prompt message for the first input
    call WriteString             ; Display the prompt to the user

    call ReadInt                 ; Read integer input into EAX
    jc val1_invalid_retry            ; If input is invalid (e.g., letters), jump to error

    cmp eax, 32767               ; Check if input exceeds max 16-bit signed value
    jg val1_invalid_retry              ; Jump to error if input is too large

    cmp eax, -32768              ; Check if input is below min 16-bit signed value
    jl val1_invalid_retry             ; Jump to error if input is too small
  
    mov val1, ax                 ; Input is valid, store lower 16 bits of EAX into val1
    jmp get_val2                  ; Proceed to next input if all is good

    val1_invalid_retry:
    mov edx, OFFSET errInvalid16Bit
    call WriteString
    jmp get_val1                  ;  Loop back and ask again


; Prompt and validate second integer input
get_val2:
    mov edx, OFFSET prompt2      ; Load the prompt message for the second input
    call WriteString             ; Display the prompt to the user

    call ReadInt                 ; Read integer input into EAX
    jc val2_invalid_retry              ; If input is invalid (non-numeric), jump to error

    cmp eax, 32767               ; Check if input exceeds max 16-bit signed value
    jg val2_invalid_retry              ; Jump to error if input is too large

    cmp eax, -32768              ; Check if input is below min 16-bit signed value
    jl val2_invalid_retry            ; Jump to error if input is too small
   

    mov val2, ax                 ; Input is valid, store lower 16 bits of EAX into val2
    jmp menu_loop             ; Proceed to operation menu if all is good

    val2_invalid_retry:
    mov edx, OFFSET errInvalid16Bit
    call WriteString
    jmp get_val2                  ;  Try again!

; Display operation menu and handle user selection
menu_loop:
    mov edx, OFFSET menu            ; Load and display the operation menu
    call WriteString                ; Display menu options clearly
    mov edx, OFFSET menuPrompt      ; Prompt user to select operation
    call WriteString                ; Display menu selection prompt clearly
    call ReadInt                    ; Read user's menu choice
    mov choice, eax                 ; Store user's choice clearly

    cmp eax, 1                      ; Check if addition chosen
    je add_numbers
    cmp eax, 2                      ; Check if subtraction chosen
    je subtract_numbers
    cmp eax, 3                      ; Check if multiplication chosen
    je multiply_numbers
    cmp eax, 4                      ; Check if division chosen
    je divide_numbers
    cmp eax, 5
    je get_val1        ; Go back to get new numbers
    cmp eax, 6
je end_program     ; Exit the program


; Clearly handle invalid menu selection
invalid_menu_choice:
    mov edx, OFFSET errInvalidMenu  ; Load error message for invalid selection
    call WriteString                ; Display error message clearly
    jmp menu_loop                   ; Redisplay menu clearly after error


; Handle invalid input for first integer
val1_invalid:
    mov edx, OFFSET errInvalid16Bit  ; Load error message for invalid first integer
    call WriteString                 ; Display error message clearly to user
    jmp get_val1                     ; Prompt user again for first integer input

; Handle invalid input for second integer
val2_invalid:
    mov edx, OFFSET errInvalid16Bit  ; Load error message for invalid second integer
    call WriteString                 ; Display error message clearly to user
    jmp get_val2                     ; Prompt user again for second integer input

; Display operation menu and handle user selection
operation_selection:

    mov edx, OFFSET menu             ; Load and display the operation menu
    call WriteString                 ; Display menu options to user
    mov edx, OFFSET menuPrompt       ; Prompt user to choose an option
    call WriteString                 ; Display menu choice prompt
    call ReadInt                     ; Read user's menu selection
    mov choice, eax                  ; Store user's menu selection clearly

    cmp eax, 1                       ; Check if addition was chosen
    je add_numbers
    cmp eax, 2                       ; Check if subtraction was chosen
    je subtract_numbers
    cmp eax, 3                       ; Check if multiplication was chosen
    je multiply_numbers
    cmp eax, 4                       ; Check if division was chosen
    je divide_numbers
    cmp eax, 5                       ; Check if exit was chosen
    je end_program
    jmp operation_selection          ; Loop again for invalid choice                      

; ----------------------------------------------------------------------
; Addition operation
; Description:
;   Adds val1 and val2. If the result is outside the signed 16-bit
;   range (-32768 to +32767), it triggers an overflow error message.
; Inputs:
;   val1, val2
; Outputs:
;   Console output displaying the result or an overflow error.
; Registers used:
;   EAX, EBX, EDX
; ----------------------------------------------------------------------
add_numbers:
    movsx eax, val1            ; Sign-extend val1 into EAX
    movsx ebx, val2            ; Sign-extend val2 into EBX
    add eax, ebx               ; Perform addition

    cmp eax, 32767             ; Check if result exceeds upper 16-bit bound
    jg overflow_error          ; If so, go to overflow handler
    cmp eax, -32768            ; Check if result is below lower bound
    jl overflow_error          ; If so, go to overflow handler

    mov edx, OFFSET resultSum  ; Load result message
    call WriteString

    movsx eax, val1            ; Load and print val1
    call WriteInt
    mov edx, OFFSET andIs      ; Print " and "
    call WriteString
    movsx eax, val2            ; Load and print val2
    call WriteInt
    mov edx, OFFSET isResult   ; Print " is "
    call WriteString
    movsx eax, val1            ; Recalculate sum for display
    movsx ebx, val2
    add eax, ebx
    call WriteInt
    jmp menu_loop              ; Return to main menu

; ----------------------------------------------------------------------
; Subtraction operation
; Description:
;   Subtracts val2 from val1 (val1 - val2) using 32-bit registers.
;   Checks if the result exceeds the signed 16-bit integer range
;   (-32768 to +32767) and displays an overflow error if needed.
; Inputs:
;   val1 - first signed integer input (SWORD)
;   val2 - second signed integer input (SWORD)
; Outputs:
;   Displays the result or overflow message to the console.
; Registers Used:
;   EAX, EBX, EDX
; ----------------------------------------------------------------------
subtract_numbers:
    movsx eax, val1            ; Load and sign-extend val1 into EAX
    movsx ebx, val2            ; Load and sign-extend val2 into EBX
    sub eax, ebx               ; Subtract val2 from val1 (EAX = val1 - val2)

    cmp eax, 32767             ; Check if result is greater than max 16-bit value
    jg overflow_error          ; If so, jump to overflow handler
    cmp eax, -32768            ; Check if result is less than min 16-bit value
    jl overflow_error          ; If so, jump to overflow handler

    mov edx, OFFSET resultDiff ; Load string "The difference between "
    call WriteString           ; Display the result message header

    movsx eax, val1            ; Load and print val1 again for output
    call WriteInt              ; Display val1
    mov edx, OFFSET andIs      ; Load string " and "
    call WriteString           ; Display conjunction
    movsx eax, val2            ; Load and print val2
    call WriteInt
    mov edx, OFFSET isResult   ; Load string " is "
    call WriteString           ; Display result label

    movsx eax, val1            ; Recalculate val1 - val2 to display result
    movsx ebx, val2
    sub eax, ebx
    call WriteInt              ; Display the final difference
    jmp menu_loop              ; Return to main menu

    ; ----------------------------------------------------------------------
; Multiplication operation
; Description:
;   Multiplies val1 by val2 and checks if the result exceeds the
;   signed 16-bit integer range (-32768 to +32767). If so, an overflow
;   error message is displayed. Otherwise, the result is shown normally.
; Inputs:
;   val1, val2 (SWORD) - signed 16-bit integers
; Outputs:
;   Product printed to console, or overflow error message
; Registers Used:
;   EAX, EBX, EDX
; ----------------------------------------------------------------------
multiply_numbers:
    movsx eax, val1            ; Sign-extend val1 into EAX
    movsx ebx, val2            ; Sign-extend val2 into EBX
    imul eax, ebx              ; Multiply EAX * EBX and put result in EAX

    ; Check for overflow beyond 16-bit signed range
    cmp eax, 32767             ; Is result greater than max 16-bit value?
    jg overflow_error          ; If yes, jump to overflow handler
    cmp eax, -32768            ; Is result less than min 16-bit value?
    jl overflow_error          ; If yes, jump to overflow handler

    ; Display the result if no overflow occurred
    mov edx, OFFSET resultProd ; Load "The product of " message
    call WriteString

    movsx eax, val1            ; Print first operand
    call WriteInt
    mov edx, OFFSET andIs      ; Print " and "
    call WriteString
    movsx eax, val2            ; Print second operand
    call WriteInt
    mov edx, OFFSET isResult   ; Print " is "
    call WriteString
    movsx eax, val1            ; Recompute product
    movsx ebx, val2
    imul eax, ebx              ; Multiply again for output
    call WriteInt              ; Print final product

    jmp menu_loop              ; Return to main menu

; ----------------------------------------------------------------------
; Division operation
; Description:
;   Divides val1 by val2 and displays the quotient and remainder.
;   If val2 is 0, it prints an error message instead of attempting division.
;   Since division will not overflow with 16-bit inputs, no overflow check is needed.
; Inputs:
;   val1 - dividend (SWORD)
;   val2 - divisor (SWORD)
; Outputs:
;   Quotient and remainder printed to the console, or error message if division by zero.
; Registers Used:
;   EAX, EBX - for val1 and val2 (32-bit signed)
;   EDX - used for remainder and sign-extension with CDQ
; ----------------------------------------------------------------------
divide_numbers:
    movsx eax, val1            ; Load signed val1 into EAX
    movsx ebx, val2            ; Load signed val2 into EBX (used as divisor)
    cmp ebx, 0                 ; Compare divisor against 0
    je div_by_zero             ; Jump if val2 is zero to avoid division error
    cdq                        ; Sign-extend EAX into EDX to prepare for division
    idiv ebx                   ; Signed divide EDX:EAX by EBX  result in EAX, remainder in EDX
    mov quotient, ax           ; Store 16-bit result of division in 'quotient'
    mov remainder, dx          ; Store 16-bit result of division remainder in 'remainder'

    mov edx, OFFSET resultDiv  ; Load result message string for division
    call WriteString           ; Print "The result of "
    movsx eax, val1            ; Move original val1 into EAX for display
    call WriteInt              ; Print val1
    mov edx, OFFSET dividedBy  ; Load string " divided by "
    call WriteString           ; Print " divided by "
    movsx eax, val2            ; Move original val2 into EAX for display
    call WriteInt              ; Print val2
    mov edx, OFFSET isResult   ; Load string " is "
    call WriteString           ; Print " is "
    movsx eax, quotient        ; Load quotient into EAX for display
    call WriteInt              ; Print the quotient
    mov edx, OFFSET withRem    ; Load string " with a remainder of "
    call WriteString           ; Print " with a remainder of "
    movsx eax, remainder       ; Load remainder into EAX for display
    call WriteInt              ; Print the remainder
    jmp menu_loop              ; Return to the operation menu after result

    ; ----------------------------------------------------------------------
; Divide-by-zero error handler
; Description:
;   Handles the case where the user attempts to divide by zero.
;   Prints a helpful message and returns to the operation menu.
; Outputs:
;   An error message to the console.
; Registers Used:
;   EDX
; ----------------------------------------------------------------------
div_by_zero:
    mov edx, OFFSET errDivideByZero  ; Load error message for divide-by-zero
    call WriteString                 ; Print the error to the screen
    jmp menu_loop                    ; Return to the operation menu


; ----------------------------------------------------------------------
; Overflow error handler
; Description:
;   Triggered when the result of add, subtract, or multiply exceeds the
;   valid 16-bit signed integer range of -32768 to +32767.
; Outputs:
;   Displays a clear and friendly overflow message to the user.
; Registers Used:
;   EDX
; ----------------------------------------------------------------------
overflow_error:
    mov edx, OFFSET overflowMsg      ; Load overflow message string
    call WriteString                 ; Display the overflow message
    jmp menu_loop                    ; Return to the operation menu


; ----------------------------------------------------------------------
; Program termination
; Description:
;   Gracefully ends the program when the user chooses to exit from the menu.
; Outputs:
;   Newline for spacing, then exits cleanly with status code 0.
; Registers Used:
;   None
; ----------------------------------------------------------------------
end_program:
    call Crlf                        ; Print a newline for output spacing
    INVOKE ExitProcess, 0           ; Exit the program with return code 0



main ENDP
END main