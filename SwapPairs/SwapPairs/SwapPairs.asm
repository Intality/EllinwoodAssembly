; **********************************************************************
; Program Name:   SwapPairs.asm
; Program Description: Swaps every pair of values in an even-length array.
; Author: Shawn Ellinwood
; Course: CSC 2025-X00
; Creation Date: February 20, 2025
; **********************************************************************

.386
.model flat,stdcall
.stack 4096
ExitProcess PROTO, dwExitCode:DWORD

; --------------------------------------------
; Data Segment
; --------------------------------------------
.data
array DWORD 3, 5, 7, 9, 12, 14, 18, 21, 23, 25  ; 10-element array (even length)
arraySize DWORD LENGTHOF array                   ; Total number of elements

; --------------------------------------------
; Code Segment
; --------------------------------------------
.code
main PROC
    mov esi, 0                ; Index counter
    mov ecx, arraySize        ; Load array size
    shr ecx, 1                ; Divide by 2 (number of swaps needed)

    test ecx, ecx             ; Check if ECX is zero (empty array or odd size)
    jz done                   ; If ECX == 0, exit

swapLoop:
    mov eax, array[esi]        ; Load element i into EAX
    mov ebx, array[esi + 4]    ; Load element i+1 into EBX

    mov array[esi], ebx        ; Store element i+1 into position i
    mov array[esi + 4], eax    ; Store element i into position i+1

    add esi, 8                 ; Move to next pair (DWORD = 4 bytes, 2 elements = 8 bytes)
    dec ecx                    ; Decrement swap count
    jnz swapLoop               ; Repeat for all pairs

done:
    INVOKE ExitProcess, 0      ; Exit program
main ENDP
END main
