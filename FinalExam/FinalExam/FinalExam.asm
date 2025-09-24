; **********************************************************************
; Program Name:   Blackjack Game (FinalExam.asm)
; Program Description: Full Blackjack game between player and house.
; Author:          Shawn Ellinwood
; Course:          CSC2025-X00 Assembly Language
; Program Title:   Final Exam - Part 2
; Creation Date:      May 4th, 2025
; Last Modified:     May 10th, 2025
; Revision Notes:     Removed magic numbers [5/5/2025]
;                     Added Game Rules and removed basic strategy [5/6/2025]
;                    Added Single Deck method [5/7/2025]
;                     Revised single deck with Fisher–Yates shuffle [5/9/2025]
;                    Edited reshuffle logic to ensure true single deck emulation [5/10/2025]
; **********************************************************************

INCLUDE C:\Irvine\Irvine32.inc            ; Required include for Irvine32 library
INCLUDELIB C:\Irvine\Irvine32.lib         ; Link to the Irvine32 library

.data 

; -------------------------------
; Named Constants for Game Logic
; -------------------------------
CARD_FACE_COUNT        = 13     ; Total card types (2-10, J, Q, K, A)
HIGHEST_NUM_CARD_INDEX = 8      ; Index range 0-8 corresponds to 2-10
FACE_CARD_VALUE        = 10     ; Value for J, Q, K
ACE_HIGH               = 11     ; Default value of Ace
ACE_ADJUST             = 10     ; Amount to subtract if Ace must count as 1
MAX_HAND_VALUE         = 21     ; Maximum allowed hand total before bust
SUIT_COUNT             = 4      ; Total number of card suits
HOUSE_MIN_TOTAL         = 17    ; House must stand at 17 or higher
DECK_SIZE               = 52    ; Number ofcards in a deck
DECK_LAST_INDEX     = DECK_SIZE - 1   ; resolves to 51 at assembly time


; -------------------------------
; User Interface and Game Text
; -------------------------------
menuTitle       BYTE 0Dh,0Ah,"===============================",0Dh,0Ah,"  Welcome to Blackjack!",0Dh,0Ah,"===============================",0Dh,0Ah,0
menuOptions     BYTE "1. View Rules",0Dh,0Ah,"2. Play Game",0Dh,0Ah,"3. Exit",0Dh,0Ah,"Choose an option: ",0
invalidOption   BYTE 0Dh,0Ah,"Invalid option. Please choose 1, 2, or 3.",0Dh,0Ah,0
rulesMsg        BYTE 0Dh,0Ah,"Blackjack Rules:",0Dh,0Ah,"- Try to get as close to 21 as possible without going over.",0Dh,0Ah,"- Ten, Jack, Queen, and King are worth 10 points.",0Dh,0Ah,"- Aces count as 11 unless it would bust your hand, then 1.",0Dh,0Ah,"- You can 'Hit' to draw a card or 'Stand' to hold.",0Dh,0Ah,"- The house draws until it reaches 17 or more.",0Dh,0Ah,0
promptContinue  BYTE 0Dh,0Ah,"Press any key to return to menu...",0
welcomeMsg      BYTE 0Dh, 0Ah, "Welcome to Blackjack!", 0Dh, 0Ah, 0
instructions    BYTE "Try to get as close to 21 as possible without going over.", 0Dh, 0Ah, 0
promptMsg       BYTE "Type 'H' to Hit or 'S' to Stand.", 0Dh, 0Ah, 0
invalidInputMsg BYTE 0Dh,0Ah,"Invalid input. Press H or S.",0Dh,0Ah,0
playAgainPrompt BYTE 0Dh, 0Ah, "Would you like to play again? (Y/N): ", 0
invalidYNMsg    BYTE 0Dh,0Ah,"Invalid input. Press Y or N.",0Dh,0Ah,0
exitMsg         BYTE 0Dh, 0Ah, "Thanks for playing! Goodbye.", 0Dh, 0Ah, 0
noteAce11Msg    BYTE "(Note: Ace counts as 11 because it helps your hand)", 0Dh, 0Ah, 0
noteAce1Msg     BYTE "(Note: Ace counts as 1 because 11 would bust your hand)", 0Dh, 0Ah, 0
noteAceAdjustedMsg BYTE "(Note: Ace now counts as 1 to avoid busting)", 0Dh, 0Ah, 0
drawMsg         BYTE 0Dh, 0Ah, "You drew: ", 0
houseDrawMsg    BYTE 0Dh, 0Ah, "House drew: ", 0
userWinMsg      BYTE 0Dh, 0Ah, "You win!", 0Dh, 0Ah, 0
houseWinMsg     BYTE 0Dh, 0Ah, "House wins!", 0Dh, 0Ah, 0
tieMsg          BYTE 0Dh, 0Ah, "It's a tie!", 0Dh, 0Ah, 0
bustMsg         BYTE 0Dh, 0Ah, "Bust!", 0Dh, 0Ah, 0
userTotalMsg    BYTE 0Dh, 0Ah, "Your total: ", 0
houseTotalMsg   BYTE "House total: ", 0
ofMsg           BYTE " of ", 0
reshuffleMsg BYTE 0Dh,0Ah,"--- Deck reshuffled! ---",0Dh,0Ah,0




; -------------------------------
; Card Face Labels (String Pointers)
; -------------------------------

cardNames DWORD OFFSET str2, OFFSET str3, OFFSET str4, OFFSET str5, \
          OFFSET str6, OFFSET str7, OFFSET str8, OFFSET str9, \
          OFFSET strTen, OFFSET strJack, OFFSET strQueen, OFFSET strKing, OFFSET strAce
; Array of pointers to card name strings indexed 0-12 (used in DrawCard to print name)

; -------------------------------
; Card Face Name Strings
; -------------------------------

str2     BYTE "2",0       ; String label for card 2
str3     BYTE "3",0       ; String label for card 3
str4     BYTE "4",0       ; String label for card 4
str5     BYTE "5",0       ; String label for card 5
str6     BYTE "6",0       ; String label for card 6
str7     BYTE "7",0       ; String label for card 7
str8     BYTE "8",0       ; String label for card 8
str9     BYTE "9",0       ; String label for card 9
strTen   BYTE "Ten",0     ; String label for card 10
strJack  BYTE "Jack",0    ; String label for Jack
strQueen BYTE "Queen",0   ; String label for Queen
strKing  BYTE "King",0    ; String label for King
strAce   BYTE "Ace",0     ; String label for Ace

; -------------------------------
; Suit Labels
; -------------------------------

suitClubs     BYTE "Clubs",0     ; Suit label: Clubs
suitSpades    BYTE "Spades",0    ; Suit label: Spades
suitHearts    BYTE "Hearts",0    ; Suit label: Hearts
suitDiamonds  BYTE "Diamonds",0  ; Suit label: Diamonds

; -------------------------------
; Deck and Shuffle Management
; -------------------------------
deck            DWORD 52 DUP(?)      ; The full deck of 52 cards (0 to 51 encoded as face*4 + suit)
nextCardIndex   DWORD 0              ; Index pointing to the next card to deal from the shuffled deck


; -------------------------------
; Game State and Input Variables
; -------------------------------

userTotal   DWORD 0      ; Total value of the player's hand
userAces    DWORD 0      ; Number of Aces in player's hand (initially counted as 11)
houseTotal  DWORD 0      ; Total value of the house's hand
houseAces   DWORD 0      ; Number of Aces in house's hand (initially counted as 11)

userChoice  BYTE ?       ; Stores player's input during gameplay ('H' or 'S')
menuChoice  BYTE ?       ; Stores player's selection from the main menu

faceIndex   DWORD ?      ; Randomly generated index for the drawn card's face (0-12)
suitIndex   DWORD ?      ; Randomly generated index for the drawn card's suit (0-3)
cardValue   DWORD ?      ; Value of the drawn card (2-11, depending on face)
isAce       DWORD 0      ; Flag set to 1 if the drawn card is an Ace, otherwise 0


.code

; **********************************************************************
; Procedure Name: main
; Description:
;   This is the main entry point for the Blackjack game. It handles
;   displaying the game menu, processing user input for viewing rules,
;   playing a round of Blackjack, or quitting the game. After each game
;   round, it prompts the player to replay or return to the main menu.
; Inputs:
;   None (reads user input using Irvine32 ReadChar)
; Outputs:
;   Console output via WriteString and WriteDec procedures
; Registers Used:
;   EDX - for string output (message addresses)
;   EAX/AL - for user input and score values
; Memory Used:
;   menuChoice - stores the user's menu selection
;   userTotal, houseTotal - reset between games
;   userAces, houseAces - track whether Ace downgrade is needed
; Functional Summary:
;   - Loops the main menu until the user chooses to exit
;   - Lets user view rules, play game, or quit
;   - Resets all game state before each round
;   - Handles replay after each game
; **********************************************************************

main PROC
    call Randomize                    ; Seed random number generator with system time

; -------------------------------
; Main Menu Loop
; -------------------------------

menuLoop:
    mov edx, OFFSET menuTitle         ; Load the welcome banner message into EDX for printing
    call WriteString                  ; Print the welcome banner to the console

    mov edx, OFFSET menuOptions       ; Load the main menu option text into EDX
    call WriteString                  ; Print the list of options (rules, play, exit)

    call ReadChar                     ; Read a single character from user keyboard input
    mov menuChoice, al                ; Store the typed character into the menuChoice variable
    call Crlf                         ; Output a carriage return and line feed for spacing

    cmp al, '1'                       ; Check if the user chose option 1 (View Rules)
    je showRules                      ; If so, jump to the showRules section

    cmp al, '2'                       ; Check if the user chose option 2 (Start Game)
    je playGame                       ; If so, jump to the playGame logic

    cmp al, '3'                       ; Check if the user chose option 3 (Exit Game)
    je quitGame                       ; If so, exit the program

    mov edx, OFFSET invalidOption     ; Load the invalid input message into EDX
    call WriteString                  ; Display the invalid input message on screen
    call Crlf                         ; Print a newline for better spacing
    jmp menuLoop                      ; Go back to the menu and re-prompt the user


; -------------------------------
; Show Game Rules
; -------------------------------
showRules:
    mov edx, OFFSET rulesMsg          ; Load the full rules text into EDX for display
    call WriteString                  ; Print the rules to the screen for the user

    mov edx, OFFSET promptContinue    ; Load the "Press any key to continue" prompt into EDX
    call WriteString                  ; Display the prompt to the user

    call ReadChar                     ; Wait for the user to press any key before continuing
    call Crlf                         ; Add a new line for visual spacing after key press

    jmp menuLoop                      ; Return control back to the main menu loop


; -------------------------------
; Game Start - Initial Setup
; -------------------------------
playGame:
    call ShowWelcome                  ; Show intro message
    call BuildAndShuffleDeck          ; Build and shuffle the deck of cards

playGameLoop:
    mov userTotal, 0                  ; Reset player score
    mov userAces, 0                   ; Reset player Ace count
    mov houseTotal, 0                 ; Reset house score
    mov houseAces, 0                  ; Reset house Ace count

    call DealUserCard                 ; Initial card 1 for player
    call DealUserCard                 ; Initial card 2 for player

; -------------------------------
; Player Turn - Hit or Stand
; -------------------------------
userTurn:
    mov edx, OFFSET userTotalMsg      ; Load label text for displaying player's current total
    call WriteString                  ; Display "Your total: " on screen

    mov eax, userTotal                ; Move the player's score into EAX for output
    call WriteDec                     ; Print the numerical value of the player's hand
    call Crlf                         ; Add a new line for clean formatting

getChoice:
    mov edx, OFFSET promptMsg         ; Load prompt message asking if user wants to Hit or Stand
    call WriteString                  ; Show the prompt on screen

    call ReadChar                     ; Read the user's single-character input (H/h/S/s)

    cmp al, 'H'                       ; Check if user chose uppercase H for Hit
    je hitUser                        ; If so, jump to hitUser to draw a card

    cmp al, 'h'                       ; Check if user chose lowercase h for Hit
    je hitUser                        ; If so, treat it the same and draw a card

    cmp al, 'S'                       ; Check if user chose uppercase S for Stand
    je houseTurn                      ; If so, end player's turn and begin house's

    cmp al, 's'                       ; Check if user chose lowercase s for Stand
    je houseTurn                      ; If so, proceed to house's turn

    mov edx, OFFSET invalidInputMsg   ; If input was not valid, load the invalid input message
    call WriteString                  ; Show error message for invalid choice
    jmp getChoice                     ; Loop back to re-prompt the player for input


; -------------------------------
; Player Chooses to Hit
; -------------------------------
hitUser:
    call DealUserCard                 ; Deal one card to the player and update hand total

; -------------------------------
; Check for Bust or Continue
; -------------------------------
checkUser:
    mov eax, userTotal                ; Load the current user total into EAX
    cmp eax, MAX_HAND_VALUE               ; Check if the total is 21 or less
    jle userTurn                      ; If so, let the player decide again

; -------------------------------
; Adjust Aces to Prevent Bust
; -------------------------------
adjustUserAces:
    cmp userAces, 0                   ; Check if any Aces are currently worth 11
    je userBust                       ; If no Aces to downgrade, player busts
    sub userTotal, ACE_ADJUST             ; Convert one Ace from 11 to 1 (subtract 10)
    dec userAces                      ; Decrease the count of Aces counted as 11
    mov edx, OFFSET noteAceAdjustedMsg ; Load the Ace adjustment message
    call WriteString                  ; Show that the Ace was adjusted
    jmp checkUser                     ; Re-check the total after adjusting

; -------------------------------
; Player Busted
; -------------------------------
userBust:
    mov edx, OFFSET bustMsg           ; Load the "Bust!" message
    call WriteString
    mov edx, OFFSET houseWinMsg       ; Load the "House wins!" message
    call WriteString
    jmp askReplay                     ; Ask user if they want to play again

; -------------------------------
; House Turn
; -------------------------------
houseTurn:
    call DealHouseCard                ; Deal first card to the house
    call DealHouseCard                ; Deal second card to the house

houseLoop:
    mov eax, houseTotal               ; Load the house's current total
    cmp eax, HOUSE_MIN_TOTAL              ; Check if house has less than 17
    jl dealerHits                     ; If so, house must draw another card
    jmp compareResults                ; Otherwise, proceed to compare totals

; -------------------------------
; House Draws Additional Card
; -------------------------------
dealerHits:
    call DealHouseCard                ; Deal one more card to the house
    mov eax, houseTotal               ; Load new house total into EAX
    cmp eax, MAX_HAND_VALUE               ; Check if house busts
    jle houseLoop                     ; If not, check again for hitting

; -------------------------------
; Adjust House Aces to Prevent Bust
; -------------------------------
adjustHouseAces:
    cmp houseAces, 0                  ; Check if house has any Aces worth 11
    je houseBust                      ; If none, house busts
    sub houseTotal, ACE_ADJUST            ; Convert one Ace from 11 to 1
    dec houseAces                     ; Decrement Ace count
    mov edx, OFFSET noteAceAdjustedMsg ; Load Ace conversion message
    call WriteString                  ; Display message
    jmp houseLoop                     ; Check total again after adjustment

; -------------------------------
; House Busted
; -------------------------------
houseBust:
    mov edx, OFFSET bustMsg           ; Load "Bust!" message
    call WriteString
    mov edx, OFFSET userWinMsg        ; Load "You win!" message
    call WriteString
    jmp askReplay                     ; Ask if player wants to replay

; -------------------------------
; Compare Scores and Determine Winner
; -------------------------------
compareResults:
    mov edx, OFFSET userTotalMsg      ; Load label for user's total
    call WriteString
    mov eax, userTotal                ; Load user's score
    call WriteDec                     ; Print user's score
    call Crlf                         ; Newline for formatting

    mov edx, OFFSET houseTotalMsg     ; Load label for house's total
    call WriteString
    mov eax, houseTotal               ; Load house's score
    call WriteDec                     ; Print house's score
    call Crlf                         ; Newline for formatting

    mov eax, userTotal                ; Compare user's score to house's
    mov ebx, houseTotal
    cmp eax, ebx
    ja userWins                       ; If user > house, player wins
    jb houseWins                      ; If house > user, house wins

; -------------------------------
; Tie Case
; -------------------------------
itsATie:
    mov edx, OFFSET tieMsg            ; Load tie message
    call WriteString
    jmp askReplay                     ; Prompt user to play again

; -------------------------------
; Player Wins
; -------------------------------
userWins:
    mov edx, OFFSET userWinMsg        ; Load "You win!" message
    call WriteString
    jmp askReplay                     ; Prompt user to play again

; -------------------------------
; House Wins
; -------------------------------
houseWins:
    mov edx, OFFSET houseWinMsg       ; Load "House wins!" message
    call WriteString
    jmp askReplay                     ; Prompt user to play again

; -------------------------------
; Ask to Play Again (Y/N prompt)
; -------------------------------
askReplay:
    call Crlf                          ; Add a blank line before asking
    mov edx, OFFSET playAgainPrompt   ; Load the "Play again?" prompt into EDX
    call WriteString                  ; Display the prompt message

getReplayInput:
    call ReadChar                     ; Read a single character from user input

    cmp al, 'Y'                       ; If input is 'Y' (uppercase)
    je playGameLoop                   ; Jump to start a new game round
    cmp al, 'y'                       ; If input is 'y' (lowercase)
    je playGameLoop                   ; Jump to new game

    cmp al, 'N'                       ; If input is 'N' (uppercase)
    je menuLoop                       ; Return to main menu
    cmp al, 'n'                       ; If input is 'n' (lowercase)
    je menuLoop                       ; Return to menu

    mov edx, OFFSET invalidYNMsg      ; Load "Invalid input. Press Y or N." message
    call WriteString                  ; Display the invalid input message
    jmp getReplayInput                ; Re-prompt user until valid input is received



; -------------------------------
; Exit Program
; -------------------------------
quitGame:
    mov edx, OFFSET exitMsg           ; Load goodbye message
    call WriteString
    call Crlf                         ; Final line break
    INVOKE ExitProcess, 0             ; Terminate program
main ENDP


; **********************************************************************
; Procedure Name: ShowWelcome
; Description:
;   Displays the welcome message and game instructions to the player
;   at the start of each game round.
; Inputs: None
; Outputs: Prints welcome text and basic rules
; Registers Used:
;   EDX - used to point to each string before calling WriteString
; **********************************************************************
ShowWelcome PROC
    mov edx, OFFSET welcomeMsg        ; Load welcome message string into EDX
    call WriteString                  ; Display "Welcome to Blackjack!" banner

    mov edx, OFFSET instructions      ; Load basic game instructions into EDX
    call WriteString                  ; Display rules about aiming for 21

    call Crlf                         ; Add spacing after welcome/instructions
    ret                               ; Return to caller (playGame)
ShowWelcome ENDP


; **********************************************************************
; Procedure Name: DealUserCard
; Description:
;   Draws a card for the player, adds its value to the player's total,
;   and handles special Ace logic (Ace = 11 unless it causes a bust).
; Inputs:
;   None (uses global game state)
; Outputs:
;   Updates userTotal, userAces, and optionally displays Ace messages
; Registers Used:
;   EAX - holds card value
;   EDX - used to print strings
; Memory Used:
;   cardValue - stores the numeric value of the drawn card
;   isAce - flag for whether the card is an Ace
;   userTotal - accumulates player's hand value
;   userAces - counts Aces treated as 11
; **********************************************************************
DealUserCard PROC
    mov edx, OFFSET drawMsg           ; Load string "You drew: "
    call WriteString                  ; Display player's draw announcement

    mov isAce, 0                      ; Clear Ace flag before each new draw
    call DrawCard                     ; Call procedure to draw a random card

    mov eax, cardValue                ; Get numeric value of the drawn card
    add userTotal, eax                ; Add the value to the player's total hand

    cmp isAce, 1                      ; Check if the drawn card was an Ace
    jne skipAce                       ; If not an Ace, skip Ace logic

    cmp userTotal, MAX_HAND_VALUE         ; If adding Ace doesn't bust, treat as 11
    jle goodAce                       ; If total <= 21, count Ace as 11

    sub userTotal, ACE_ADJUST             ; Otherwise, downgrade Ace to 1 immediately
    mov edx, OFFSET noteAce1Msg       ; Load note explaining downgrade
    call WriteString                  ; Display reason for Ace being worth 1
    ret                               ; Exit procedure after handling downgrade

goodAce:
    inc userAces                      ; Count Ace as 11 and track it
    mov edx, OFFSET noteAce11Msg      ; Load note that Ace counts as 11
    call WriteString                  ; Display reason for treating Ace as 11

skipAce:
    ret                               ; Return from procedure
DealUserCard ENDP


; **********************************************************************
; Procedure Name: DealHouseCard
; Description:
;   Draws a card for the house, adds its value to the house's total,
;   and handles special logic for Aces (11 or 1).
; Inputs:
;   None (uses global game state)
; Outputs:
;   Updates houseTotal, houseAces, and may display Ace messages
; Registers Used:
;   EAX - stores the drawn card's value for calculation
;   EDX - used for string output
; Memory Used:
;   cardValue - stores numeric value of the drawn card
;   isAce - flag to indicate if the drawn card is an Ace
;   houseTotal - running total of the house's hand
;   houseAces - count of Aces treated as 11
; **********************************************************************
DealHouseCard PROC
    mov edx, OFFSET houseDrawMsg      ; Load message "House drew: "
    call WriteString                  ; Print house card draw message

    mov isAce, 0                      ; Clear the Ace flag before drawing
    call DrawCard                     ; Generate and display a random card

    mov eax, cardValue                ; Get the numeric value of the card drawn
    add houseTotal, eax               ; Add the value to the house's hand total

    cmp isAce, 1                      ; Check if the drawn card was an Ace
    jne skipHouseAce                  ; If not an Ace, skip to end

    cmp houseTotal, MAX_HAND_VALUE        ; If total less than or equal to 21, count Ace as 11

    jle goodHouseAce                  ; Accept Ace as 11 if it doesn't bust

    sub houseTotal, ACE_ADJUST            ; Otherwise, count Ace as 1 to avoid bust
    mov edx, OFFSET noteAce1Msg       ; Load explanation message for downgrade
    call WriteString                  ; Inform that Ace is counted as 1
    ret                               ; Exit after processing Ace logic

goodHouseAce:
    inc houseAces                     ; Count Ace as 11 in house's total
    mov edx, OFFSET noteAce11Msg      ; Load message about Ace as 11
    call WriteString                  ; Display message to console

skipHouseAce:
    ret                               ; Finish procedure
DealHouseCard ENDP


; **********************************************************************
; Procedure Name: DrawCard
; Description:
;   Draws the next card from the shuffled single-deck array `deck[]`.
;   Each card is encoded as (face * 4 + suit), where:
;     face ranges from 0 to 12 (2 through Ace), and
;     suit ranges from 0 to 3  (Clubs, Spades, Hearts, Diamonds).
;   This procedure extracts the face and suit values, updates global
;   variables, determines the point value, prints the card name, and
;   advances the draw index.
; Inputs:
;   - deck[] (global array of 52 shuffled card values)
;   - nextCardIndex (global index to track next card)
; Outputs:
;   - Updates global variables: faceIndex, suitIndex, cardValue, isAce
;   - Prints: "<CardName> of <Suit>"
; Registers Used:
;   EAX, EBX, ECX, EDX
; Memory Used:
;   deck[], faceIndex, suitIndex, cardValue, isAce, nextCardIndex
; **********************************************************************
DrawCard PROC

     cmp nextCardIndex, LENGTHOF deck     ; Check if we've drawn all cards
    jl continueDraw                      ; If not, proceed

   call BuildAndShuffleDeck              ; If deck is exhausted, reshuffle
    mov edx, OFFSET reshuffleMsg          ; Load reshuffle debug message
    call WriteString                      ; Display reshuffle notice

continueDraw:                           

    mov ecx, nextCardIndex           ; Load current draw index into ECX
    mov eax, deck[ecx*4]             ; Load the encoded card ID from deck into EAX

    mov ebx, 4                       ; Set divisor to 4 (number of suits per face)
    mov edx, 0                       ; Clear EDX before division to avoid overflow
    div ebx                          ; Divide EAX by 4 --> EAX = face index (0–12), EDX = suit (0–3)

    mov faceIndex, eax              ; Save decoded face index (0–12)
    mov suitIndex, edx              ; Save decoded suit index (0–3)

    cmp eax, CARD_FACE_COUNT - 1     ; Check if face index is 12 (Ace)
    je isAnAceDraw                   ; If it's an Ace, jump to Ace handling

    cmp eax, HIGHEST_NUM_CARD_INDEX  ; Check if face index is 0–8 (cards 2–10)
    jle isNumberDraw                 ; If yes, go to number card logic

    mov cardValue, FACE_CARD_VALUE   ; Else it's a face card (J, Q, K), assign value 10
    jmp showCard                     ; Skip to display logic

isNumberDraw:
    add eax, 2                       ; Convert face index (0-8) to card value (2-10)
    mov cardValue, eax              ; Store as current card value
    jmp showCard                     ; Jump to display logic

isAnAceDraw:
    mov cardValue, ACE_HIGH         ; Assign Ace value as 11 by default
    mov isAce, 1                    ; Set Ace flag to 1
    jmp showCard                     ; Jump to display logic

showCard:
    mov eax, faceIndex              ; Load face index for string lookup
    shl eax, 2                      ; Multiply by 4 (DWORD size) to get pointer offset
    mov edx, OFFSET cardNames       ; Get base address of card name pointer array
    add edx, eax                    ; Add offset to base to get address of pointer
    mov edx, [edx]                  ; Dereference to get string address of face
    call WriteString                ; Print card face string (e.g., "Queen")

    mov edx, OFFSET ofMsg           ; Load address of string " of "
    call WriteString                ; Print " of "

    cmp suitIndex, 0                ; If suitIndex = 0, it's Clubs
    je printClubs
    cmp suitIndex, 1                ; If suitIndex = 1, it's Spades
    je printSpades
    cmp suitIndex, 2                ; If suitIndex = 2, it's Hearts
    je printHearts
    jmp printDiamonds               ; If not 0–2, it's 3 --> Diamonds

printClubs:
    mov edx, OFFSET suitClubs       ; Load address of "Clubs"
    jmp printEnd

printSpades:
    mov edx, OFFSET suitSpades      ; Load address of "Spades"
    jmp printEnd

printHearts:
    mov edx, OFFSET suitHearts      ; Load address of "Hearts"
    jmp printEnd

printDiamonds:
    mov edx, OFFSET suitDiamonds    ; Load address of "Diamonds"

printEnd:
    call WriteString                ; Print the selected suit string
    call Crlf                       ; Print a newline after card description

    inc nextCardIndex               ; Increment draw index for next card
    ret                             ; Return to caller

DrawCard ENDP


; **********************************************************************
; Procedure Name: BuildAndShuffleDeck
; Description:
;   Builds a standard 52-card deck (as values 0–51) and shuffles it 
;   using the Fisher–Yates algorithm for a fair, unbiased shuffle.
;
; Fisher–Yates Shuffle Explanation:
;   - Fill deck[0..51] with sequential card IDs (0–51)
;   - Starting from the last index down to 1:
;       • Generate a random index j in the range [0, i]
;       • Swap deck[i] and deck[j]
;   - This algorithm ensures all possible permutations are equally likely.
;
; Inputs: None
; Outputs: 
;   - deck[0..51] contains a shuffled deck of cards
;   - nextCardIndex is reset to 0 (ready for next draw)
; Registers Used:
;   EAX, EBX, ECX, EDX, ESI, EDI
; Memory Used:
;   deck - 52-element DWORD array (defined in .data)
;   nextCardIndex - index of the next card to draw
; **********************************************************************

BuildAndShuffleDeck PROC
    ; --------------------------
    ; Step 1: Initialize deck[0..51] with card IDs 0–51
    ; --------------------------
    mov ecx, DECK_SIZE          ; Set ECX as loop counter (52 cards total)
    mov esi, OFFSET deck       ; Point ESI to start of deck array
    xor eax, eax               ; EAX = 0, used to assign sequential card values

initLoop:
    mov [esi], eax             ; Store current card ID into deck[ECX]
    add esi, 4                 ; Move to next DWORD slot in deck
    inc eax                    ; Increment card ID for next position
    loop initLoop              ; Repeat until all 52 cards are assigned

    ; --------------------------
    ; Step 2: Shuffle using Fisher–Yates (i from 51 downto 1)
    ; --------------------------
    mov ecx, DECK_LAST_INDEX     ; Start shuffling from the last index (deck[51])

shuffleLoop:
    mov eax, ecx               ; Load current i into EAX
    inc eax                    ; Calculate i + 1 for RandomRange(i + 1)
    call RandomRange           ; Generate a random index j in range [0, i]
    mov ebx, eax               ; Store j into EBX

    ; Compute byte offsets for deck[i] and deck[j]
    mov esi, ecx               ; ESI = i
    shl esi, 2                 ; Multiply i by 4 (DWORD size)
    mov edi, ebx               ; EDI = j
    shl edi, 2                 ; Multiply j by 4 to get byte offset

    ; Perform the swap: deck[i] <-> deck[j]
    mov eax, deck[esi]         ; Load deck[i] into EAX (temporary storage)
    mov edx, deck[edi]         ; Load deck[j] into EDX
    mov deck[esi], edx         ; Store deck[j] into deck[i]
    mov deck[edi], eax         ; Store saved deck[i] into deck[j]

    loop shuffleLoop           ; Repeat for i = 50 down to 1

    ; --------------------------
    ; Step 3: Reset nextCardIndex for new round
    ; --------------------------
    mov nextCardIndex, 0       ; Start fresh — point to top of shuffled deck

    ret                        ; Return from procedure
BuildAndShuffleDeck ENDP

END main            ; Required MASM directive to mark end of source and entry point





; **********************************************************************
; Developer Notes: Fisher-Yates Shuffle Comparison (Java --> Assembly)
; **********************************************************************
;
; This section illustrates how the Fisher-Yates shuffle algorithm works,and why I chose to impliment
; it in the project. The Fisher-Yates shuffle is a well-known algorithm for
; generating a random permutation of a finite set, ensuring that each possible
; permutation is equally likely. It is often used in card games to shuffle a deck
; of cards. The algorithm is efficient and unbiased, making it suitable for
; applications where fairness is important, such as in card games.
; -Perfect for shuffling a single deck of cards!
;
; Java                             | Assembly
; --------------------------------|--------------------------------------------
; int[] deck = new int[52];       | deck DWORD 52 DUP(?)
; for (int i = 0; i < 52; i++) {   | mov ecx, 52
;     deck[i] = i;                | xor eax, eax
; }                               | initLoop:
;                                 | mov [esi], eax
;                                 | add esi, 4
;                                 | inc eax
;                                 | loop initLoop
;
; for (int i = 51; i > 0; i--) {   | mov ecx, 51
;     int j = rand() % (i + 1);   | shuffleLoop:
;                                 | mov eax, ecx
;                                 | inc eax
;                                 | call RandomRange
;     swap(deck[i], deck[j]);     | mov ebx, eax
;                                 | mov esi, ecx
;                                 | shl esi, 2
;                                 | mov edi, ebx
;                                 | shl edi, 2
;                                 | mov eax, deck[esi]
;                                 | mov edx, deck[edi]
;                                 | mov deck[esi], edx
;                                 | mov deck[edi], eax
; }                               | loop shuffleLoop
;
; Summary:
; --------
; - The Fisher-Yates algorithm avoids bias because each card is only swapped
;   once with a randomly selected card at or before its index.
; - Unlike bubble sort or selection sort, Fisher-Yates is O(n) and doesn't
;   require repeated comparisons, making it optimal for performance and fairness.
;
; Why other shuffles aren't suitable:
; -----------------------------------
; - Bubble Sort: It's a sorting algorithm, not shuffling. It only reorders
;   based on comparisons — not randomness.
; - Selection Sort: Also sorts based on value, not random swaps.
; - Insertion Sort: Meant for ordering, not producing randomness.
; - Simply calling RandomRange repeatedly without tracking used cards can
;   cause duplicates and biased outcomes.
; - Only Fisher-Yates (and its variants like Knuth shuffle) ensure every
;   permutation of the deck is equally likely with O(n) time complexity.
;