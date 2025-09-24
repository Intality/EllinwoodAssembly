; **********************************************************************
; Program Name:   Midterm Exam - Part 2 (MidTerm.asm)
; Program Description: 
;   - Prompts the user for a 25-element array.
;   - If fewer than 25 numbers are entered, auto-fills the remaining elements from 1.
;   - Finds min & max values and calculates the average.
;   - Identifies and displays all odd/even values in ascending order.
;   - Allows user to repeat the program or exit.
; Author:          Shawn Ellinwood
; Course:          CSC2025-X00
; Date:            March 9th, 2025
;Revision Date:    March 14th, 2025
;Revision Notes: Changed GetUserInput to ReadInt, added comments, fixed formatting.
; **********************************************************************

INCLUDE C:\Irvine\Irvine32.inc
INCLUDELIB C:\Irvine\Irvine32.lib

.data

ARRAY_SIZE EQU 25            ; Define a constant for array size
INVALID_INPUT EQU 80000000h  ; Define invalid input constant (ReadInt failure)


    array DWORD ARRAY_SIZE DUP(?) ; 25-element array for user input
    minVal DWORD ?              ; Stores minimum value
    maxVal DWORD ?              ; Stores maximum value
    
    avgVal DWORD ?               ; Stores the calculated average
    msgAvg BYTE "Average Value: ", 0  ; Message for displaying average


    odds DWORD ARRAY_SIZE DUP(?)  ; Stores extracted odd numbers
    oddCount DWORD 0             ; Tracks number of odd values
    evens DWORD ARRAY_SIZE DUP(?) ; Stores extracted even numbers
    evenCount DWORD 0            ; Tracks number of even values

    msgPrompt BYTE "Enter a whole number (no decimals, non-negative). Use -1 to stop: ", 0
    msgInvalidNum BYTE "Invalid input. Please enter a whole number.", 0
    msgFinalArray BYTE "Your final array: ", 0
    msgMin BYTE "Minimum Value: ", 0
    msgMax BYTE "Maximum Value: ", 0
    msgOdds BYTE "Odd values in ascending order: ", 0
    msgEvens BYTE "Even values in ascending order: ", 0
    repeatPrompt BYTE "Run again? (Y/N): ", 0
    invalidMsg BYTE "Invalid input. Please enter Y or N.", 0
    userInput BYTE 2 DUP(?)  ; Stores 1 character + NULL terminator

.code
main PROC
    repeatProgram:
        call Clrscr             ; Clear the console
        call getUserInput       ; Step 1: Get user input
        call displayArray       ; Step 1: Display input array
        call findMinMax         ; Step 2: Find min & max values
        call displayMinMax      ; Step 2: Display min & max values
        call findAverage        ; Step 3: Compute the average value
        call displayAverage     ; Step 3: Display the computed average
        call findOdds           ; Step 4: Extract odd numbers
        call sortOdds           ; Step 4: Sort odd numbers
        call displayOdds        ; Step 4: Display sorted odd numbers
        call findEvens          ; Step 5: Extract even numbers
        call sortEvens          ; Step 5: Sort even numbers
        call displayEvens       ; Step 5: Display sorted even numbers


       askRepeat:
        ; Clear userInput buffer before reading
        mov edi, OFFSET userInput  ; Load address of userInput
        mov ecx, 2                 ; Max size: 1 char + NULL
        xor eax, eax
        rep stosb                   ; Fill buffer with NULL (0)

        mov edx, OFFSET repeatPrompt ; Load message "Run again? (Y/N):"
        call WriteString             ; Display prompt

        mov edx, OFFSET userInput     ; Load buffer for user input
        mov ecx, 2                    ; Max length: 1 char + NULL
        call ReadString                ; Read user input

        cmp userInput[0], 0            ; Check for empty input
        je invalidInput                ; If empty, jump to invalid input handling

        mov al, userInput[0]          ; Load first character of input
        cmp al, 'y'                   ; Compare with 'y'
        je processYes                  ; If 'y', restart program
        cmp al, 'Y'                   ; Compare with 'Y'
        je processYes
        cmp al, 'n'                   ; Compare with 'n'
        je processNo                   ; If 'n', exit program
        cmp al, 'N'                   ; Compare with 'N'
        je processNo

    invalidInput:
        mov edx, OFFSET invalidMsg     ; Load invalid input message
        call WriteString               ; Display error message
        call Crlf                      ; Move to a new line
        jmp askRepeat                  ; Re-prompt user

    processYes:
        jmp repeatProgram              ; Restart if "Y" or "y"

    processNo:
        jmp exitProgram                ; Exit if "N" or "n"


exitProgram:
    INVOKE ExitProcess, 0              ; Exit the program
main ENDP

; **********************************************************************
; Procedure: getUserInput
; Description: Reads up to 25 numbers from the user. If fewer than 25
;              are entered, the remaining slots are auto-filled with 1,2,3,...
; Inputs: User-entered numbers via ReadInt (stored in EAX)
; Outputs: Stores numbers in `array` (DWORD[25])
; Registers Used: EAX (input number), ECX (index)
; **********************************************************************
getUserInput PROC
    mov ecx, 0  ; Initialize index for array

inputLoop:
    cmp ecx, ARRAY_SIZE  ; Check if all 25 numbers have been entered
    jge doneInput        ; If so, jump to doneInput

    mov edx, OFFSET msgPrompt ; Load the prompt message
    call WriteString         ; Display prompt
    xor eax, eax             ; Clear EAX to avoid leftover values
    call ReadInt             ; Read user input into EAX

    cmp eax, INVALID_INPUT  ; Check if input is invalid
    je invalidInput         ; If invalid, go to invalid input handling

    cmp eax, -1             ; Check if input is -1
    je fillRemaining        ; If -1, start auto-filling remaining elements

    cmp eax, 0              ; Check if input is negative
    jl invalidInput         ; If less than 0, re-prompt user

    mov array[ecx*4], eax   ; Store user input in the array
    inc ecx                 ; Increment index
    jmp inputLoop           ; Continue getting input

invalidInput:
    mov edx, OFFSET msgInvalidNum  ; Load correct invalid number message
    call WriteString               ; Display error message
    call Crlf                      ; Move to a new line
    jmp inputLoop                  ; Re-prompt user for valid input


fillRemaining:
    mov ebx, 1                  ; Start auto-fill from 1
fillLoop:
    cmp ecx, ARRAY_SIZE          ; Check if the array is full
    jge doneInput                ; If full, jump to doneInput
    mov array[ecx*4], ebx        ; Store auto-filled number
    inc ebx                      ; Increment auto-filled number
    inc ecx                      ; Move to the next array index
    jmp fillLoop                 ; Continue auto-filling

doneInput:
    ret
getUserInput ENDP


; **********************************************************************
; Procedure: displayArray
; Description: Prints all numbers stored in the array.
; Inputs: Reads from `array`
; Outputs: Prints the numbers to the console.
; Registers Used: EAX, ECX, EDX
; **********************************************************************
displayArray PROC
    mov edx, OFFSET msgFinalArray ; Load message "Your final array:"
    call WriteString              ; Display message

    mov ecx, 0  ; Initialize loop counter

printLoop:
    cmp ecx, ARRAY_SIZE   ; Check if we've printed all 25 elements
    jge printDone         ; If so, exit the loop

    mov eax, array[ecx*4] ; Load the current array element into EAX
    call WriteInt         ; Print the number

    mov al, ' '           ; Load a space character
    call WriteChar        ; Print the space to separate numbers

    inc ecx               ; Move to the next array index
    jmp printLoop         ; Repeat until all elements are printed

printDone:
    call Crlf             ; Move to a new line
    ret
displayArray ENDP

; **********************************************************************
; Procedure: findMinMax
; Description: Finds the smallest and largest number in the array.
; Inputs: Reads from `array`
; Outputs: Stores the smallest value in `minVal` and the largest in `maxVal`
; Memory Usage: Uses global variables `minVal` and `maxVal`
; Registers Used: 
;   - EAX: Stores the smallest value found (min)
;   - EBX: Stores the largest value found (max)
;   - ECX: Loop counter (tracks index in array)
;   - EDX: Temporarily holds the current array element being checked
;
; How It Works:
;   1. Assume the first element in `array` is the smallest (`minVal`) and largest (`maxVal`).
;   2. Loop through all elements in the array:
;      - If an element is smaller than `minVal`, update `minVal`.
;      - If an element is larger than `maxVal`, update `maxVal`.
;   3. Store the final min/max values and return.
;   4. This approach ensures we only scan the array **once** (O(n) time complexity).
; **********************************************************************

findMinMax PROC
    mov eax, array[0] ; Assume first element is the smallest
    mov ebx, eax      ; Assume first element is also the largest
    mov ecx, 1        ; Start checking from the second element

minMaxLoop:
    cmp ecx, ARRAY_SIZE  ; Have we checked all elements?
    jge endMinMax        ; If so, exit loop

    mov edx, array[ecx*4]  ; Load next array element into EDX

    cmp edx, eax           ; Compare with current minVal
    jl updateMin           ; If smaller, update minVal

    cmp edx, ebx           ; Compare with current maxVal
    jg updateMax           ; If larger, update maxVal

    jmp nextElement        ; Continue loop

updateMin:
    mov eax, edx           ; Update minVal
    jmp nextElement        ; Continue loop

updateMax:
    mov ebx, edx           ; Update maxVal

nextElement:
    inc ecx                ; Move to next array index
    jmp minMaxLoop         ; Repeat until all elements are checked

endMinMax:
    mov minVal, eax  ; Store final min value
    mov maxVal, ebx  ; Store final max value
    ret
findMinMax ENDP

; **********************************************************************
; Procedure: displayMinMax
; Description: Displays the minimum and maximum values found in the array.
; Inputs: Reads from `minVal` and `maxVal`
; Outputs: Prints min and max values to the console.
; Registers Used: EAX, EDX
; **********************************************************************
displayMinMax PROC
    mov edx, OFFSET msgMin ; Load message "Minimum Value:"
    call WriteString       ; Display message
    mov eax, minVal        ; Load min value
    call WriteInt          ; Print min value
    call Crlf              ; Move to a new line

    mov edx, OFFSET msgMax ; Load message "Maximum Value:"
    call WriteString       ; Display message
    mov eax, maxVal        ; Load max value
    call WriteInt          ; Print max value
    call Crlf              ; Move to a new line

    ret
displayMinMax ENDP

; **********************************************************************
; Procedure: findAverage
; Description: Computes the average of all numbers in the `array`.
; Inputs: Reads from `array`
; Outputs: Stores the calculated average in `avgVal`
; Memory Usage: Uses `avgVal` to store the final result
; Registers Used: 
;   - EAX: Holds the sum of all elements
;   - EBX: Used to divide the sum by `ARRAY_SIZE`
;   - ECX: Loop counter (tracks index in `array`)
;
; How It Works:
;   1. Initialize `EAX` to 0 (this will store the sum).
;   2. Loop through all elements in `array`, adding each one to `EAX`.
;   3. After summing all values, divide by `ARRAY_SIZE` to get the average.
;   4. Store the final result in `avgVal` for display.
; **********************************************************************

findAverage PROC
    xor eax, eax        ; Clear EAX (sum = 0)
    mov ecx, 0          ; Initialize loop counter

sumLoop:
    cmp ecx, ARRAY_SIZE  ; Check if all elements have been processed
    jge computeAverage   ; If yes, proceed to division

    add eax, array[ecx*4] ; Add the current element to sum
    inc ecx               ; Move to next element
    jmp sumLoop           ; Repeat until all elements are summed

computeAverage:
    mov ebx, ARRAY_SIZE  ; Load the array size into EBX
    cmp ebx, 0           ; Ensure we are not dividing by zero
    je skipDivision      ; If zero, skip division to prevent crash

    ; Rounding Fix: Add (ARRAY_SIZE / 2) before division to round correctly
    mov edx, 0           ; Clear EDX before division
    shr ebx, 1           ; Divide ARRAY_SIZE by 2 (for rounding)
    add eax, ebx         ; Add rounding adjustment
    mov ebx, ARRAY_SIZE  ; Restore full ARRAY_SIZE
    div ebx              ; EAX = (sum + 0.5 * ARRAY_SIZE) / ARRAY_SIZE

skipDivision:
    mov avgVal, eax      ; Store the computed average in `avgVal`
    ret
findAverage ENDP


; **********************************************************************
; Procedure: displayAverage
; Description: Displays the computed average.
; Inputs: Reads from `avgVal`
; Outputs: Prints the average value to the console
; Memory Usage: Uses `avgVal`
; Registers Used: 
;   - EAX: Holds `avgVal` for printing
;   - EDX: Holds address of `msgAvg`
; **********************************************************************
displayAverage PROC
    mov edx, OFFSET msgAvg  ; Load message "Average Value:"
    call WriteString        ; Display the message
    mov eax, avgVal         ; Load the average value
    call WriteInt           ; Print the average
    call Crlf               ; Move to a new line
    ret
displayAverage ENDP


; **********************************************************************
; Procedure: findOdds
; Description: Extracts odd values from the array and stores them in `odds`.
; Inputs: Reads from `array`
; Outputs: Stores odd numbers in `odds`, updates `oddCount`
; Registers Used: EAX, ECX, EDX
; **********************************************************************
findOdds PROC
    mov ecx, 0   ; Initialize array index
    mov edx, 0   ; Initialize odd count

findOddLoop:
    cmp ecx, ARRAY_SIZE  ; Check if all elements have been processed
    jge endFindOdds      ; If so, exit loop

    mov eax, array[ecx*4]  ; Load array element into EAX
    test eax, 1            ; Check if the least significant bit is 1 (odd)
    jz notOdd              ; If even, skip storing

    mov odds[edx*4], eax   ; Store odd number in `odds` array
    inc edx                ; Increment odd count

notOdd:
    inc ecx                ; Move to next array index
    jmp findOddLoop        ; Repeat until all elements are processed

endFindOdds:
    mov oddCount, edx       ; Store final count of odd numbers
    ret
findOdds ENDP

; **********************************************************************
; Procedure: sortOdds
; Description: Sorts the odd numbers in ascending order using Bubble Sort.
; Inputs: Reads from `odds`
; Outputs: Sorted `odds` array (in-place sorting)
; Memory Usage: Uses the `odds` array in `.data`
; Registers Used: 
;   - EAX: Holds the current odd number for comparison
;   - EBX: Holds the next odd number for comparison
;   - ECX: Outer loop counter (controls passes through the array)
;   - ESI: Inner loop index (tracks elements being swapped)
;
; Why Use Bubble Sort?
;   - Bubble Sort is simple to implement in assembly.
;   - It only requires **swapping adjacent elements**, which is easy in memory.
;   - It is **stable** (keeps order of equal elements) and works well for small data sets.
;   - We use **two loops**: 
;     - Outer loop (`ECX`): Controls the number of passes.
;     - Inner loop (`ESI`): Swaps adjacent elements if they are out of order.
;   - **Time Complexity**: O(n²) (not the fastest, but acceptable for 25 elements).
; **********************************************************************

sortOdds PROC
    cmp oddCount, 1  
    jle endSortOdds  ; If there's 0 or 1 odd number, no need to sort

    mov ecx, oddCount
    dec ecx  

outerLoopOdds:
    cmp ecx, 0
    jle endSortOdds  

    mov esi, 0   ; Index for swapping

innerLoopOdds:
    mov eax, odds[esi*4]  
    mov ebx, odds[esi*4 + 4]  
    cmp eax, ebx
    jle noSwapOdds  ; If already sorted, skip swapping

    mov odds[esi*4], ebx  
    mov odds[esi*4 + 4], eax

noSwapOdds:
    inc esi
    cmp esi, ecx
    jl innerLoopOdds

    dec ecx
    jmp outerLoopOdds

endSortOdds:
    ret
sortOdds ENDP

; **********************************************************************
; Procedure: displayOdds
; Description: Displays all odd numbers in ascending order.
; Inputs: Reads from `odds`
; Outputs: Prints the sorted odd numbers to the console.
; Registers Used: EAX, ECX, EDX
; **********************************************************************
displayOdds PROC
    mov edx, OFFSET msgOdds ; Load message "Odd values in ascending order:"
    call WriteString        ; Display message

    mov ecx, 0              ; Initialize loop counter

printOddsLoop:
    cmp ecx, oddCount       ; Check if all odd numbers are printed
    jge endDisplayOdds      ; If so, exit loop

    mov eax, odds[ecx*4]    ; Load current odd number
    call WriteInt           ; Print the number

    mov al, ' '             ; Load a space character
    call WriteChar          ; Print space

    inc ecx                 ; Move to the next odd number
    jmp printOddsLoop       ; Repeat until all odd numbers are printed

endDisplayOdds:
    call Crlf               ; Move to new line
    ret
displayOdds ENDP

; **********************************************************************
; Procedure: findEvens
; Description: Extracts even values from the array and stores them in `evens`.
; Inputs: Reads from `array`
; Outputs: Stores even numbers in `evens`, updates `evenCount`
; Registers Used: EAX, ECX, EDX
; **********************************************************************
findEvens PROC
    mov ecx, 0   ; Initialize array index to start from the first element
    mov edx, 0   ; Initialize even count (tracks number of even elements found)

findEvenLoop:
    cmp ecx, ARRAY_SIZE  ; Check if all elements have been processed
    jge endFindEvens     ; If so, exit loop

    mov eax, array[ecx*4]  ; Load current array element into EAX
    test eax, 1            ; Check if least significant bit is 0 (even)
    jnz notEven            ; If LSB is 1, the number is odd—skip storing

    mov evens[edx*4], eax  ; Store even number in `evens` array
    inc edx                ; Increment even count

notEven:
    inc ecx                ; Move to the next array element
    jmp findEvenLoop       ; Repeat until all elements are checked

endFindEvens:
    mov evenCount, edx      ; Store the total count of even numbers found
    ret
findEvens ENDP

; **********************************************************************
; Procedure: sortEvens
; Description: Sorts the even numbers in ascending order using Bubble Sort.
; Inputs: Reads from `evens`
; Outputs: Sorted `evens` array (in-place sorting)
; Memory Usage: Uses the `evens` array in `.data`
; Registers Used: 
;   - EAX: Holds the current even number for comparison
;   - EBX: Holds the next even number for comparison
;   - ECX: Outer loop counter (controls passes through the array)
;   - ESI: Inner loop index (tracks elements being swapped)
;
; Why Use Bubble Sort?
;   - The sorting method is identical to `sortOdds`, but works on the even numbers.
;   - It ensures that the even numbers are displayed in sorted order.
;   - Same **two-loop structure** as `sortOdds`, using adjacent swaps.
;   - **Time Complexity**: O(n²) (acceptable for a 25-element array).
; **********************************************************************

sortEvens PROC
    cmp evenCount, 1  
    jle endSortEvens  ; If there's 0 or 1 even number, no need to sort

    mov ecx, evenCount ; Set loop counter to number of even elements
    dec ecx            ; Reduce by one for correct Bubble Sort operation

outerLoopEvens:
    cmp ecx, 0         ; Check if sorting passes are complete
    jle endSortEvens   ; If so, exit sorting loop

    mov esi, 0         ; Initialize index for comparing array elements

innerLoopEvens:
    mov eax, evens[esi*4]     ; Load current even number into EAX
    mov ebx, evens[esi*4 + 4] ; Load next even number into EBX
    cmp eax, ebx              ; Compare both numbers
    jle noSwapEvens           ; If already sorted, no need to swap

    mov evens[esi*4], ebx     ; Swap elements if out of order
    mov evens[esi*4 + 4], eax ; Move smaller value to lower index

noSwapEvens:
    inc esi              ; Move to the next pair of elements
    cmp esi, ecx         ; Check if we've reached the end of the array
    jl innerLoopEvens    ; If not, continue swapping elements

    dec ecx              ; Decrease sorting loop counter (each pass moves largest number to the end)
    jmp outerLoopEvens   ; Repeat sorting pass

endSortEvens:
    ret
sortEvens ENDP

; **********************************************************************
; Procedure: displayEvens
; Description: Displays all even numbers in ascending order.
; Inputs: Reads from `evens`
; Outputs: Prints the sorted even numbers to the console.
; Registers Used: EAX, ECX, EDX
; **********************************************************************
displayEvens PROC
    mov edx, OFFSET msgEvens ; Load message "Even values in ascending order:"
    call WriteString         ; Display message to console

    mov ecx, 0               ; Initialize loop counter to 0

printEvensLoop:
    cmp ecx, evenCount       ; Check if all even numbers are printed
    jge endDisplayEvens      ; If so, exit loop

    mov eax, evens[ecx*4]    ; Load current even number into EAX
    call WriteInt            ; Print the number to console

    mov al, ' '              ; Load a space character into AL
    call WriteChar           ; Print the space to separate numbers

    inc ecx                  ; Move to the next even number in the array
    jmp printEvensLoop       ; Repeat until all even numbers are printed

endDisplayEvens:
    call Crlf                ; Move to a new line for clean formatting
    ret
displayEvens ENDP

END main


; **********************************************************************
; DEBUG NOTES:
; 
; 1. **Attempted Using ParseInteger32**
;    - `ParseInteger32` is listed in `Irvine32.inc` as a `PROTO`, which,  
;      according to my research (including Reddit discussions), means it  
;      declares the function’s existence but does not actually guarantee  
;      that an implementation exists.  
;    - When attempting to use `ParseInteger32`, the assembler threw an  
;      "undefined symbol" error, meaning it was not found in `Irvine32.lib`.  
;    - Because of this, `ParseInteger32` wasn’t feasible.  
; 
; 2. **Attempted ReadString + StringToInt Conversion**
;    - I modified `getUserInput` to use `ReadString` to take user input  
;      as a string, then used a custom `StringToInt` function to convert it.  
;    - While this successfully allowed user input like `33edc` to be  
;      parsed as `33`, it introduced several issues:  
;        - If invalid input was entered, the program would randomly add  
;          between three to nine zeroes to the array instead of  
;          properly rejecting the input.  
;        - `-1` (the stop condition) was not always correctly recognized,  
;          causing the loop to continue instead of stopping.  
;        - Most importantly,`ReadString` failed to properly store  
;          values in the array. Instead of keeping user-entered values,  
;          all array entries were set to `0`, followed by the auto-filled  
;          sequence counting up from `1`.  
;    - This issue was observed even when entering an invalid input like  
;      `qaz`, then immediately entering `-1`.  
;
; 3. **Final Decision: Keep ReadInt**
;    - `ReadInt` correctly reads integers and rejects invalid input without  
;      adding unwanted values to the array.  
;    - It also correctly handles `-1` to stop the input loop.  
;    - `33edc` is not valid input but gets formatted as `33`.  
;    - Successfully rejects negative numbers except for `-1`.  
;    - Given the issues with `ParseInteger32` and `ReadString/StringToInt`,  
;      I decided to keep `ReadInt` as the best working solution.  
; 
; **********************************************************************