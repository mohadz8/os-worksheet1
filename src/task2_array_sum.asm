; task2_array_sum.asm - Worksheet 1, Task 2 (array sum)
; Defines a 100-element array, fills it with 1..100, sums it and prints the sum.

%include "asm_io.inc"

ARRAY_SIZE  equ 100                     ; number of elements

segment .data
sum_msg     db  "Sum of the array 1..100 = ", 0

segment .bss
array       resd ARRAY_SIZE             ; 100 double words = 400 bytes

segment .text
        global  asm_main
asm_main:
        enter   0, 0
        pusha

; ---- fill: for (i = 0; i < 100; i++) array[i] = i + 1; ----
        mov     ecx, 0                  ; i = 0
init_loop:
        cmp     ecx, ARRAY_SIZE         ; i < 100 ?
        jge     init_done
        mov     eax, ecx
        inc     eax                     ; eax = i + 1
        mov     [array + ecx*4], eax    ; array[i] = i + 1  (each element is 4 bytes, so offset = i*4)
        inc     ecx
        jmp     init_loop
init_done:

; ---- sum: for (i = 0; i < 100; i++) sum += array[i]; ----
        mov     eax, 0                  ; eax = sum = 0
        mov     ecx, 0                  ; i = 0
sum_loop:
        cmp     ecx, ARRAY_SIZE
        jge     sum_done
        add     eax, [array + ecx*4]    ; sum += array[i]
        inc     ecx
        jmp     sum_loop
sum_done:
        mov     ebx, eax                ; keep the sum safe in ebx while we print the message
        mov     eax, sum_msg
        call    print_string
        mov     eax, ebx
        call    print_int               ; prints 5050
        call    print_nl

        popa
        mov     eax, 0
        leave
        ret
