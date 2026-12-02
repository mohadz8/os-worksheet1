; task2_range_sum.asm - Worksheet 1, Task 2 (sum of a range)
; Same array as task2_array_sum (values 1..100), but the user chooses
; positions start..end (1 to 100). The range is validated, then only
; that part of the array is summed.

%include "asm_io.inc"

ARRAY_SIZE  equ 100

segment .data
prompt_start    db  "Enter the start position (1-100): ", 0
prompt_end      db  "Enter the end position (start-100): ", 0
error_msg       db  "Error: invalid range. Need 1 <= start <= end <= 100.", 0
result_msg1     db  "Sum of positions ", 0
result_msg2     db  " to ", 0
result_msg3     db  " = ", 0

segment .bss
array       resd ARRAY_SIZE
range_start resd 1
range_end   resd 1

segment .text
        global  asm_main
asm_main:
        enter   0, 0
        pusha

; ---- fill array with 1..100 (same as task2_array_sum) ----
        mov     ecx, 0
init_loop:
        cmp     ecx, ARRAY_SIZE
        jge     init_done
        mov     eax, ecx
        inc     eax
        mov     [array + ecx*4], eax
        inc     ecx
        jmp     init_loop
init_done:

; ---- ask for the range ----
        mov     eax, prompt_start
        call    print_string
        call    read_int
        mov     [range_start], eax

        mov     eax, prompt_end
        call    print_string
        call    read_int
        mov     [range_end], eax

; ---- validate: 1 <= start, start <= end, end <= 100 ----
        mov     eax, [range_start]
        cmp     eax, 1
        jl      invalid                 ; start < 1
        cmp     eax, [range_end]
        jg      invalid                 ; start > end
        mov     eax, [range_end]
        cmp     eax, ARRAY_SIZE
        jg      invalid                 ; end > 100

; ---- sum array[start-1] .. array[end-1] (positions are 1-based, indexes 0-based) ----
        mov     eax, 0                  ; sum = 0
        mov     ecx, [range_start]
        dec     ecx                     ; i = start - 1
        mov     edx, [range_end]        ; loop stops when i == end (i.e. after index end-1)
sum_loop:
        cmp     ecx, edx
        jge     sum_done
        add     eax, [array + ecx*4]
        inc     ecx
        jmp     sum_loop
sum_done:
        mov     ebx, eax                ; save the sum

        mov     eax, result_msg1
        call    print_string
        mov     eax, [range_start]
        call    print_int
        mov     eax, result_msg2
        call    print_string
        mov     eax, [range_end]
        call    print_int
        mov     eax, result_msg3
        call    print_string
        mov     eax, ebx
        call    print_int
        call    print_nl
        jmp     done

invalid:
        mov     eax, error_msg
        call    print_string
        call    print_nl

done:
        popa
        mov     eax, 0
        leave
        ret
