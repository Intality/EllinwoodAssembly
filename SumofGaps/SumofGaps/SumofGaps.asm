; **********************************************************************
; Program Name:   Sum of Gaps (SumGaps.asm)
; Program Description: Calculates the sum of gaps between successive array elements
; Author: Shawn Ellinwood
; Course: CSC 2025-X00
; Creation Date: February 16, 2025
;***********************************************************************

.386
.model flat,stdcall
.stack 4096
ExitProcess PROTO, dwExitCode:DWORD

.data
; 10-element array of integers in nondecreasing order
testArray DWORD 3, 5, 7, 9, 12, 14, 18, 21, 23, 25
ARRAY_LENGTH DWORD LENGTHOF testArray  ; Constant in ALL CAPS per rubric
sum DWORD 0  ; Store the sum of gaps

; Manual Calculation of Expected Sum:
;   Gaps between elements:
;     (5 - 3)  = 2
;     (7 - 5)  = 2
;     (9 - 7)  = 2
;     (12 - 9)  = 3
;     (14 - 12) = 2
;     (18 - 14) = 4
;     (21 - 18) = 3
;     (23 - 21) = 2
;     (25 - 23) = 2
;   Expected total sum = 22

.code
; ------------------------------------------------------------
; Procedure: main PROC
; Description: Calculates sum of gaps between successive elements
; Inputs: testArray (via ESI), ARRAY_LENGTH (via ECX)
; Outputs: sum (stored in memory)
; Registers Used: ESI (array traversal), EBX (accumulator), 
;                 EAX (current element), EDX (next element)
; Memory: sum DWORD stores result
; ------------------------------------------------------------
main PROC
    mov esi, OFFSET testArray   ; Point to start of array
    mov ecx, [ARRAY_LENGTH]     ; Load array length
    dec ecx                     ; Number of gaps = ARRAY_LENGTH - 1
    xor ebx, ebx                ; Clear EBX (sum accumulator)

calculateGaps:
    mov eax, [esi]              ; Load current element into EAX
    add esi, TYPE DWORD         ; Advance to next element
    mov edx, [esi]              ; Load next element into EDX
    sub edx, eax                ; Calculate gap (next - current)
    add ebx, edx                ; Add gap to sum accumulator
    loop calculateGaps          ; Decrement ECX and repeat if not zero

    mov [sum], ebx              ; Store final sum in memory
    INVOKE ExitProcess, 0       ; Exit program and return control to OS
main ENDP

END main
