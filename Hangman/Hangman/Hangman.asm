; **********************************************************************
; Program Name:   Hangman Game (Hangman.asm)
; Program Description: 32-bit MASM x86 Assembly Hangman Game
; Author:          Shawn Ellinwood
; Course:          CSC2025-X00
; Program Title:   HW #12 - Hangman Game
; Creation Date:            April 27th, 2025
;Revision Date:     April 30th, 2025
;Revision History: Added Hangman stages (ASCII drawings) [4/28]
;                  Added guessed letters and guesses left display [4/29]
;                  Edited ASCII art to be more centered [4/30]
;                  Removes Magic Numbers [5/1]

; **********************************************************************

INCLUDE C:\Irvine\Irvine32.inc         ; Include Irvine32 library header
INCLUDELIB C:\Irvine\Irvine32.lib       ; Include Irvine32 library linker

.data
; Constants
NUM_WORDS = 10                          ; Number of words in the list
WORD_LENGTH = 6                         ; Each word is 6 letters long
MAX_WRONG = 6                           ; Max number of wrong guesses allowed
GUESSED_BUFFER_SIZE = 27                ; Set loop counter to 27 (size of guessedLetters buffer)
ASCII_CASE_OFFSET = 32                  ; ASCII offset for case conversion



; Word list (60 bytes total)
wordList BYTE "PLANETGUITARPYTHONANCHORBUTTONKITTENJACKETBOTTLEDINNERFLAVOR" ; All 6-letter words stored consecutively

; Variables
selectedWordIndex DWORD ?               ; Randomly selected word index
selectedWord BYTE 7 DUP(0)               ; Selected word (6 letters + null terminator)
maskedWord BYTE 7 DUP(0)                 ; Masked word to display underscores
wrongGuessCount DWORD 0                  ; Tracks number of wrong guesses
playAgainFlag BYTE 'y',0                 ; Flag to determine if user wants to play again
tempChar BYTE ?                          ; Temporary character storage
userGuess BYTE ?                         ; User's current guess input

; Messages
promptGuess BYTE "Guess a letter: ",0     ; Prompt user to guess a letter
guessMessage BYTE "You guessed: ",0       ; Message to show user's guessed letter
correctGuessMessage BYTE "Correct!",0    ; Message for correct guess
wrongGuessMessage BYTE "Wrong guess!",0  ; Message for wrong guess
winMessage BYTE "Congratulations! You guessed the word!",0 ; Winning message
loseMessage BYTE "Game over! The word was: ",0 ; Losing message
playAgainPrompt BYTE "Play again? (Y/N): ",0 ; Prompt to play again
invalidInputMessage BYTE "Invalid input. Please enter Y or N.",0Dh,0Ah,0
newline BYTE 0Dh,0Ah,0                   ; New line characters
guessedLetters BYTE 27 DUP(0)      ; Buffer to store up to 26 guessed letters + null
guessCount DWORD 0                 ; Keeps track of number of guesses stored
guessesSoFarMessage BYTE "Incorrect guesses so far: ",0  ;Displays guesses
guessesLeftMessage BYTE "Guesses left: ",0   ; Displays guesses left


; Hangman stages (ASCII drawings) (Decided do do one lines to make code cleaner)
emptyGallows     BYTE " +---+",0Dh,0Ah," |   |",0Dh,0Ah," |",0Dh,0Ah," |",0Dh,0Ah," |",0Dh,0Ah," |",0Dh,0Ah," ======",0Dh,0Ah,0
headGallows      BYTE " +---+",0Dh,0Ah," |   |",0Dh,0Ah," |   O",0Dh,0Ah," |",0Dh,0Ah," |",0Dh,0Ah," |",0Dh,0Ah," ======",0Dh,0Ah,0
bodyGallows      BYTE " +---+",0Dh,0Ah," |   |",0Dh,0Ah," |   O",0Dh,0Ah," |   |",0Dh,0Ah," |",0Dh,0Ah," |",0Dh,0Ah," ======",0Dh,0Ah,0
leftArmGallows   BYTE " +---+",0Dh,0Ah," |   |",0Dh,0Ah," |   O",0Dh,0Ah," |  /|",0Dh,0Ah," |",0Dh,0Ah," |",0Dh,0Ah," ======",0Dh,0Ah,0
rightArmGallows  BYTE " +---+",0Dh,0Ah," |   |",0Dh,0Ah," |   O",0Dh,0Ah," |  /|\",0Dh,0Ah," |",0Dh,0Ah," |",0Dh,0Ah," ======",0Dh,0Ah,0
leftLegGallows   BYTE " +---+",0Dh,0Ah," |   |",0Dh,0Ah," |   O",0Dh,0Ah," |  /|\",0Dh,0Ah," |  /",0Dh,0Ah," |",0Dh,0Ah," ======",0Dh,0Ah,0
fullGallows      BYTE " +---+",0Dh,0Ah," |   |",0Dh,0Ah," |   O",0Dh,0Ah," |  /|\",0Dh,0Ah," |  / \",0Dh,0Ah," |",0Dh,0Ah," ======",0Dh,0Ah,0


.code

; **********************************************************************
; Functional description of main procedure
; Inputs: None initially; user keyboard input during game
; Outputs: Displays Hangman, prompts, win/lose messages
; Registers used: EAX (random number, counters), ECX (loops), EDX (printing strings), ESI/EDI (pointer manipulation)
; Memory used: selectedWord, maskedWord, userGuess, wrongGuessCount
; Functional details: Randomizes a word, handles guesses, tracks wrong guesses, and offers replay.
; **********************************************************************

main PROC

GameStart:
    call Randomize                                ; Initialize the random number generator
       
       ; Reset guessed letters and guess count for new game

     mov ecx, GUESSED_BUFFER_SIZE     ; Set loop counter to 27 (size of guessedLetters buffer)
     mov edi, offset guessedLetters   ; Load address of guessedLetters into EDI

clearGuessedLoop:
    mov BYTE PTR [edi], 0            ; Clear current byte by setting it to 0
    inc edi                          ; Move to next byte in guessedLetters
    loop clearGuessedLoop            ; Decrement ECX and repeat until all bytes are cleared

    mov guessCount, 0                ; Reset the number of incorrect guesses stored to 0



    mov eax, NUM_WORDS                            ; Load total number of words into EAX
    call RandomRange                              ; Get a random number between 0 and NUM_WORDS-1
    mov selectedWordIndex, eax                    ; Store the selected word index

    mov eax, selectedWordIndex                    ; Move selected index to EAX for address calculation
    mov ecx, WORD_LENGTH                          ; Load word length (6 characters) into ECX
    mov esi, offset wordList                      ; Load base address of word list into ESI
    mul ecx                                       ; Multiply index by word length (EAX = offset)
    add esi, eax                                  ; Add offset to base pointer (ESI = address of selected word)
    mov edi, offset selectedWord                  ; Load destination buffer for selected word into EDI
    mov ecx, WORD_LENGTH                          ; Set loop counter to copy 6 characters

copyWordLoop:
    mov al, [esi]                                 ; Load character from selected word (AL <--- [ESI])
    mov [edi], al                                 ; Store character into selectedWord buffer (EDI)
    inc esi                                       ; Move to next character in word list
    inc edi                                       ; Move to next position in selectedWord
    loop copyWordLoop                             ; Repeat for all 6 letters

    mov ecx, WORD_LENGTH                          ; Set loop counter to initialize masked word
    mov edi, offset maskedWord                    ; Load destination buffer for masked word into EDI

maskLoop:
    mov BYTE PTR [edi], '_'                       ; Store underscore at current position (masked letter)
    inc edi                                       ; Move to next character in masked word
    loop maskLoop                                 ; Repeat for all 6 characters

    mov wrongGuessCount, 0                        ; Reset wrong guess count to 0 for the new game

GameLoop:
    call DrawHangman                              ; Display gallows based on number of wrong guesses
    call Crlf                                     ; Print a new line for formatting

    mov eax, MAX_WRONG                            ; Load maximum allowed wrong guesses
    sub eax, wrongGuessCount                      ; Subtract wrong guesses to get remaining attempts
    mov edx, offset guessesLeftMessage            ; Load "Guesses left:" message address
    call WriteString                              ; Display the message
    call WriteDec                                 ; Display number of guesses left
    call Crlf                                     ; Print a new line

    mov edx, offset maskedWord                    ; Load address of masked word
    call WriteString                              ; Display current state of guessed word
    call Crlf                                     ; Print a new line

    mov edx, offset guessesSoFarMessage           ; Load "Incorrect guesses so far:" message
    call WriteString                              ; Display message
    mov edx, offset guessedLetters                ; Load address of guessed letters buffer
    call WriteString                              ; Display incorrect guesses so far
    call Crlf                                     ; Print a new line

    mov edx, offset promptGuess                   ; Load "Guess a letter:" prompt
    call WriteString                              ; Display prompt
    call ReadChar                                 ; Read single character input from user
    mov userGuess, al                             ; Store the guessed letter in userGuess
    call Crlf                                     ; Print a new line for formatting

    mov edx, offset guessMessage                  ; Load "You guessed:" message
    call WriteString                              ; Display message
    mov al, userGuess                             ; Load guessed character into AL
    call WriteChar                                ; Display the guessed character
    call Crlf                                     ; Print a new line

    cmp userGuess, 'a'                            ; Check if character is lowercase (below 'a')
    jb skipUpper                                  ; If less, skip case conversion
    cmp userGuess, 'z'                            ; Check if character is above 'z'
    ja skipUpper                                  ; If greater, skip case conversion
    sub userGuess, ASCII_CASE_OFFSET              ; Convert to uppercase by subtracting 32


skipUpper:
    mov ecx, WORD_LENGTH                          ; Set loop counter to 6 (check all letters)
    mov esi, offset selectedWord                  ; Load pointer to actual word
    mov edi, offset maskedWord                    ; Load pointer to masked word
    mov bl, userGuess                             ; Load guessed character into BL
    mov bh, 0                                     ; Clear BH (part of BX)
    mov dl, 0                                     ; Clear correct guess flag (DL = 0)

checkGuessLoop:
    mov al, [esi]                                 ; Load letter from selected word
    cmp al, bl                                    ; Compare it with guessed letter
    jne notMatch                                  ; If not equal, jump to notMatch
    mov [edi], al                                 ; If match, store letter into maskedWord
    mov dl, 1                                     ; Set correct guess flag (DL = 1)

notMatch:
    inc esi                                       ; Move to next letter in selectedWord
    inc edi                                       ; Move to next position in maskedWord
    loop checkGuessLoop                           ; Repeat for all 6 characters

    cmp dl, 1                                     ; Was there at least one match?
    je correctGuess                               ; If yes, skip wrong guess section

    mov edx, offset wrongGuessMessage             ; Load "Wrong guess!" message
    call WriteString                              ; Display message
    call Crlf                                     ; Print a new line

    mov eax, guessCount                           ; Load index of guessedLetters buffer
    mov ebx, offset guessedLetters                ; Load base address of guessedLetters
    add ebx, eax                                  ; Move to next open slot
    mov al, userGuess                             ; Load guessed letter into AL
    mov [ebx], al                                 ; Store incorrect guess
    inc guessCount                                ; Increment count of incorrect guesses

    inc wrongGuessCount                           ; Increment wrongGuessCount
    cmp wrongGuessCount, MAX_WRONG                ; Have we hit the limit?
    je LostGame                                   ; If yes, go to LostGame
    jmp GameLoop                                  ; Otherwise, repeat game loop

correctGuess:
    mov edx, offset correctGuessMessage           ; Load "Correct!" message
    call WriteString                              ; Display message
    call Crlf                                     ; Print a new line

    mov ecx, WORD_LENGTH                          ; Set loop counter to check for underscores
    mov esi, offset maskedWord                    ; Load pointer to maskedWord

checkSolved:
    mov al, [esi]                                 ; Load letter from maskedWord
    cmp al, '_'                                   ; Check if it's still hidden
    je GameLoop                                   ; If any still hidden, keep playing
    inc esi                                       ; Move to next character
    loop checkSolved                              ; Repeat check for all characters

    mov edx, offset winMessage                    ; Load win message
    call WriteString                              ; Display win message
    call Crlf                                     ; Print a new line
    jmp PlayAgain                                 ; Prompt to play again

LostGame:
    call DrawHangman                              ; Draw final stage of hangman
    mov edx, offset loseMessage                   ; Load "Game over!" message
    call WriteString                              ; Display message
    mov edx, offset selectedWord                  ; Load correct word
    call WriteString                              ; Display correct word
    call Crlf                                     ; Print a new line

PlayAgain:
    mov edx, offset playAgainPrompt               ; Load "Play again? (Y/N):" message
    call WriteString                              ; Display message

GetValidResponse:
    call ReadChar                                 ; Read user input
    call Crlf                                     ; Print a new line
    cmp al, 'y'                                   ; If 'y' entered
    je GameStart                                  ; Start new game
    cmp al, 'Y'
    je GameStart
    cmp al, 'n'                                   ; If 'n' entered
    je ExitGame                                   ; Exit game
    cmp al, 'N'
    je ExitGame

    mov edx, offset invalidInputMessage           ; Load "Invalid input" message
    call WriteString                              ; Display error
    jmp GetValidResponse                          ; Loop until valid input

ExitGame:
    INVOKE ExitProcess, 0                         ; Exit the program

main ENDP


; **********************************************************************
; Functional description of DrawHangman procedure
; Inputs: wrongGuessCount value
; Outputs: ASCII art of hangman based on number of wrong guesses
; Registers used: EAX (count), EDX (drawing text address)
; Memory used: Static hangman art strings
; Functional details: Displays the correct hangman stage depending on the number of wrong guesses.
; **********************************************************************

DrawHangman PROC
    call Crlf                                ; New line before drawing
    mov eax, wrongGuessCount                 ; Move wrong guess count to EAX
    cmp eax, 0
    je draw0                                 ; If 0 wrong, draw empty gallows
    cmp eax, 1
    je draw1                                 ; If 1 wrong, draw head
    cmp eax, 2
    je draw2                                 ; If 2 wrong, draw body
    cmp eax, 3
    je draw3                                 ; If 3 wrong, draw left arm
    cmp eax, 4
    je draw4                                 ; If 4 wrong, draw right arm
    cmp eax, 5
    je draw5                                 ; If 5 wrong, draw left leg
    cmp eax, 6
    je draw6                                 ; If 6 wrong, draw full hangman
    ret                                      ; Return from procedure

draw0:
    mov edx, offset emptyGallows             ; Load empty gallows drawing
    call WriteString                         ; Output drawing
    ret

draw1:
    mov edx, offset headGallows              ; Load head drawing
    call WriteString                         ; Output drawing
    ret

draw2:
    mov edx, offset bodyGallows              ; Load body drawing
    call WriteString                         ; Output drawing
    ret

draw3:
    mov edx, offset leftArmGallows           ; Load left arm drawing
    call WriteString                         ; Output drawing
    ret

draw4:
    mov edx, offset rightArmGallows          ; Load right arm drawing
    call WriteString                         ; Output drawing
    ret

draw5:
    mov edx, offset leftLegGallows           ; Load left leg drawing
    call WriteString                         ; Output drawing
    ret

draw6:
    mov edx, offset fullGallows              ; Load full hangman drawing
    call WriteString                         ; Output drawing
    ret
DrawHangman ENDP


END main
