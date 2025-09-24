; **********************************************************************
; Program Name:   ReverseArray.asm
; Program Description: Reverses an integer array in place
; Author: Shawn Ellinwood
; Course: CSC2025-X00 Assembly Language Programming
; Creation Date: February 17, 2025
; Revision: Added chapter 6 topics to help with the assignment
; Date Last Modified: February 19, 2025
; **********************************************************************

.386
.model flat,stdcall
.stack 4096
ExitProcess PROTO, dwExitCode:DWORD

.data
array SDWORD 10, 20, 30, 40, 50, 60, 70, 80, 90, 100  ; Integer array (signed DWORD)
arraySize DWORD LENGTHOF array                         ; Total elements

; ------------------------------------------------------------
; Procedure: main PROC
; Description: Reverses an integer array in-place using indirect addressing.
; Inputs: array (via ESI, EDI)
; Outputs: array (reversed in memory)
; Registers Used: 
;    - ESI (points to start of the array)
;    - EDI (points to end of the array)
;    - EAX, EBX (temporary storage for swapping values)
; Memory: array (modified in place)
; ------------------------------------------------------------

.code
main PROC
    mov  esi, OFFSET array        ; Point ESI to the first element
    mov  edi, OFFSET array         ; Start of array
    add  edi, (SIZEOF array) - TYPE array  ; EDI -> last element in array

reverse_loop:
    cmp  esi, edi                 ; Check if pointers crossed
    jae  done                      ; If crossed, exit loop

    ; Swap values using indirect addressing
    mov  eax, [esi]                ; Load first element into EAX
    mov  ebx, [edi]                ; Load last element into EBX
    mov  [esi], ebx                ; Store last element in first position
    mov  [edi], eax                ; Store first element in last position

    ; Move pointers
    add  esi, TYPE array           ; Move ESI forward (next element)
    sub  edi, TYPE array           ; Move EDI backward (previous element)

    jmp  reverse_loop              ; Repeat loop

done:
    INVOKE ExitProcess, 0           ; Exit program
main ENDP

END main
