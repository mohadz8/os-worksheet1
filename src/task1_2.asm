; task1_2.asm - Worksheet 1, Task 1 (lecture week 8, slide 22)
; Reads two integers, adds them and prints "The sum of X and Y is: Z".

%include "asm_io.inc"

segment .data                           ; strings end in 0, like C strings
        msg1    db      "Enter a number: ", 0
        msg2    db      "The sum of ", 0
        msg3    db      " and ", 0
        msg4    db      " is: ", 0
segment .bss
        integer1        resd    1       ; first integer
        integer2        resd    1       ; second integer
        result          resd    1       ; result
segment .text
        global asm_main
asm_main:

        pusha
        mov     eax, msg1               ; note that this is a pointer!
        call    print_string
        call    read_int                ; read the first integer (returned in eax)
        mov     [integer1], eax         ; store it in memory
        mov     eax, msg1               ; note that this is a pointer!
        call    print_string
        call    read_int                ; read the second integer
        mov     [integer2], eax         ; store it in memory

        mov     eax, [integer1]         ; eax = first integer
        add     eax, [integer2]         ; eax += second integer
        mov     [result], eax           ; store the result
        mov     eax, msg2               ; note that this is a pointer
        call    print_string
        mov     eax, [integer1]         ; note that this is a value
        call    print_int
        mov     eax, msg3               ; note that this is a pointer
        call    print_string
        mov     eax, [integer2]         ; note that this is a value
        call    print_int
        mov     eax, msg4               ; note that this is a pointer
        call    print_string
        mov     eax, [result]           ; note that this is a value
        call    print_int
        call    print_nl
        popa
        mov     eax, 0                  ; return 0 to C

        ret
