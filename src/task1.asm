; task1.asm - Worksheet 1, Task 1 (lecture week 8, slide 18)
; Adds two integers stored in global memory and prints the result with print_int.

%include "asm_io.inc"                   ; extern declarations for print_int, print_nl, ...

segment .data                           ; initialised global data
        integer1        dd      15      ; first int  (dd = 4-byte "double word")
        integer2        dd      6       ; second int
segment .bss                            ; uninitialised global data
        result          resd    1       ; result (reserve one 4-byte slot)
segment .text                           ; the code
        global asm_main                 ; visible to the linker so driver.c can call it
asm_main:
        pusha                           ; save all general registers (C expects them unchanged)

        mov     eax, [integer1]         ; eax = int1  ([] = the value stored at that address)
        add     eax, [integer2]         ; eax = int1 + int2
        mov     [result], eax           ; result = int1 + int2
        call    print_int               ; print result (print_int prints eax)
        call    print_nl                ; added: newline so the shell prompt starts on a new line
        popa                            ; restore the registers
        mov     eax, 0                  ; return value 0 goes in eax (cdecl)
        ret                             ; added: the slide stops before ret; without it the CPU
                                        ; would run past the end of asm_main and crash
