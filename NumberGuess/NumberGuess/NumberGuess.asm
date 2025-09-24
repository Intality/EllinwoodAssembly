; ********************************************************************** ;
; Program Name:   Number Guessing Game (NumberGuess.asm)                 ;
; Program Description: 32-bit MASM x86 Assembly Number Guessing Game      ;
; Author:          Shawn Ellinwood                                       ;
; Course:          CSC2025-X00                                           ;
; Program Title:   HW #11 – Number Guessing Game                         ;
; Date:            April 24, 2025                                        ; 
;Revision Date: April 26,2025                                            ;
;Revision Notes: Debugged Number of guesses countdown number to display correctly ;
; ********************************************************************** ;

INCLUDE C:\Irvine\Irvine32.inc
INCLUDELIB C:\Irvine\Irvine32.lib

.data
; Constants
MAX_TRIES      DWORD 10              ; Maximum number of tries allowed
RANGE_MIN      DWORD 1               ; Minimum random number value
RANGE_MAX      DWORD 50              ; Maximum random number value

; Variables
targetNumber   DWORD ?               ; Randomly generated target number
userGuess      DWORD ?               ; User's guess input
triesLeft      DWORD ?               ; Remaining number of tries
playAgainFlag  BYTE  'y',0            ; User's response to play again prompt

; Messages
promptGuess    BYTE 0Dh,0Ah,"Guess the number (1-50): ",0
tooHighMsg     BYTE 0Dh,0Ah,"Too high. Try again.",0
tooLowMsg      BYTE 0Dh,0Ah,"Too low. Try again.",0
correctMsg     BYTE 0Dh,0Ah,"Congratulations! You guessed the number!",0
outOfTriesMsg  BYTE 0Dh,0Ah,"You've used all your tries! The correct number was ",0
invalidInputMsg BYTE 0Dh,0Ah,"Invalid input! That guess is spent.",0
playAgainMsg   BYTE 0Dh,0Ah,"Do you want to play again? (y/n): ",0
triesLeftMsg BYTE 0Dh,0Ah,"Number of tries left: ",0


.code
; ********************************************************************** ;
; Functional description of the main program                            ;
; Inputs: User inputs guesses and play again decision                   ;
; Outputs: Program displays hints, win/loss messages, and prompts       ;
; Registers used: EAX (input/output values), ECX (loop counter)          ;
; Memory usage: targetNumber, userGuess, triesLeft, playAgainFlag        ;
; Functional details: Generate random number, validate guesses, loop    ;
; until correct or tries run out, then offer replay option.             ;
; ********************************************************************** ;

main PROC

start_game:

    call Randomize                         ; Initialize random number generator

new_round:
    ; Generate random number between RANGE_MIN and RANGE_MAX
    mov eax, RANGE_MAX                     ; Load maximum value
    sub eax, RANGE_MIN                     ; Subtract minimum to get range width
    add eax, 1                             ; Include maximum in range
    call RandomRange                       ; Get random number (0 to RANGE)
    add eax, RANGE_MIN                     ; Shift into desired range
    mov targetNumber, eax                  ; Store the random target number

   mov eax, MAX_TRIES           ; Load maximum tries into EAX
   mov triesLeft, eax           ; Store it into triesLeft


guess_loop:

    ; Check if triesLeft == 0
    mov eax, triesLeft                     ; Move remaining tries into EAX
    cmp eax, 0                             ; Compare with zero
    je out_of_tries                        ; If no tries left, jump to out_of_tries

    ; Prompt user to guess
    mov edx, OFFSET promptGuess             ; Load prompt message
    call WriteString                        ; Display the prompt
    call ReadInt                            ; Read integer input from user
    jc invalid_input                        ; If CF=1 (carry flag), input was invalid

    mov userGuess, eax                     ; Store the user's guess

    ; Compare guess to target
    mov eax, userGuess                     ; Load user's guess
    cmp eax, targetNumber                  ; Compare to target number
    je correct_guess                       ; Jump if guess is correct
    jg too_high                            ; Jump if greater (signed)
    jl too_low                             ; Jump if less (signed)

too_high:
    mov edx, OFFSET tooHighMsg              ; Load "too high" message
    call WriteString                        ; Display message
    dec triesLeft                           ; Decrement tries left
    
    ; Display tries left
    mov edx, OFFSET triesLeftMsg             ; Load "Number of tries left: " message
    call WriteString                         ; Write the string
    mov eax, triesLeft                       ; Move tries left into EAX
    call WriteDec                            ; Display the number
    call CrLf                                ; New line for clean output
    
    ; Check if no tries left
    cmp triesLeft, 0                         ; Compare tries left to 0
    je out_of_tries                          ; If 0, go to out_of_tries
    jmp guess_loop                           ; Otherwise, continue guessing

   
too_low:
    mov edx, OFFSET tooLowMsg               ; Load "too low" message
    call WriteString                        ; Display message
    dec triesLeft                           ; Decrement tries left

    ; Display tries left
    mov edx, OFFSET triesLeftMsg             ; Load "Number of tries left: " message
    call WriteString                         ; Write the string
    mov eax, triesLeft                       ; Move tries left into EAX
    call WriteDec                            ; Display the number
    call CrLf                                ; New line for clean output
    
    ; Check if no tries left
    cmp triesLeft, 0                         ; Compare tries left to 0
    je out_of_tries                          ; If 0, go to out_of_tries
    jmp guess_loop                           ; Otherwise, continue guessing


invalid_input:
    mov edx, OFFSET invalidInputMsg           ; Load invalid input message
    call WriteString                          ; Display message
    dec triesLeft                             ; Decrement tries left

    ; Display tries left
    mov edx, OFFSET triesLeftMsg               ; Load "Number of tries left: " message
    call WriteString                           ; Write the string
    mov eax, triesLeft                         ; Move tries left into EAX
    call WriteDec                              ; Display the number
    call CrLf                                  ; New line for clean output

    ; Check if no tries left
    cmp triesLeft, 0                           ; Compare tries left to 0
    je out_of_tries                            ; If 0, go to out_of_tries
    jmp guess_loop                             ; Otherwise, continue guessing


correct_guess:
    mov edx, OFFSET correctMsg               ; Load congratulations message
    call WriteString                         ; Display message
    jmp play_again_prompt                    ; Go ask if they want to play again

out_of_tries:
    ; User failed to guess within 10 tries
    mov edx, OFFSET outOfTriesMsg             ; Load out of tries message
    call WriteString                         ; Display message

    mov eax, targetNumber                    ; Load target number
    call WriteDec                            ; Display correct number

play_again_prompt:
    ; Ask user if they want to play again
    mov edx, OFFSET playAgainMsg              ; Load play again prompt
    call WriteString                          ; Display prompt
    call ReadChar                             ; Read single character input
    mov playAgainFlag, al                     ; Store user input

    ; Check if user entered 'y' or 'Y'
    cmp playAgainFlag, 'y'                    ; Compare to 'y'
    je new_round                              ; If yes, start a new round
    cmp playAgainFlag, 'Y'                    ; Compare to 'Y'
    je new_round                              ; If yes, start a new round

    ; Otherwise exit program
    invoke ExitProcess,0                      ; Exit the program

main ENDP
END main
