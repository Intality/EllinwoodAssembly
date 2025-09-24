; **********************************************************************
; Program Name:   ReverseString.asm
; Program Description: Reverses a string in place and stores it in target
; Author: Shawn Ellinwood
; Course: CSC 2025-X00
; Creation Date: February 20, 2025
; **********************************************************************

.386
.model flat,stdcall
.stack 4096
ExitProcess PROTO, dwExitCode:DWORD

.data
source BYTE "This is the source string", 0    ; Original string (null-terminated)
target BYTE SIZEOF source DUP('#')            ; Target buffer filled with '#'

.code
main PROC
    mov esi, OFFSET source                    ; ESI points to start of source
    add esi, (SIZEOF source) - 2              ; Move ESI to last char (before null)
    mov edi, OFFSET target                     ; EDI points to start of target

reverse_loop:
    cmp esi, OFFSET source - 1                 ; Stop when before start of source
    je done                                    ; Exit if done

    mov al, [esi]                              ; Load character from source
    mov [edi], al                              ; Store in target
    dec esi                                    ; Move backward in source
    inc edi                                    ; Move forward in target
    jmp reverse_loop                           ; Repeat

done:
    mov BYTE PTR [edi], 0                      ; Null-terminate target string
    INVOKE ExitProcess, 0                      ; Exit program

main ENDP
END main
