; task2_welcome.asm - Worksheet 1, Task 2 (welcome program)
; Asks for the user's name and a count. If 50 < count < 100 it prints
; a welcome message count times, otherwise it prints an error.

%include "asm_io.inc"

NAME_MAX    equ 64                      ; size of the name buffer in bytes
NEWLINE     equ 10                      ; ASCII code of '\n'

segment .data
prompt_name     db  "Enter your name: ", 0      ; 0 at the end = C-style string terminator
prompt_count    db  "How many times should I welcome you (51-99)? ", 0
welcome_msg     db  ": Welcome, ", 0
exclaim         db  "!", 0
error_msg       db  "Error: the number must be greater than 50 and less than 100.", 0

segment .bss
user_name   resb NAME_MAX               ; reserve 64 bytes for the name
count       resd 1                      ; the number the user typed

segment .text
        global  asm_main
asm_main:
        enter   0, 0
        pusha

; ---- read the name, one character at a time ----
        mov     eax, prompt_name        ; print_string wants the string's address in eax
        call    print_string

        mov     ebx, 0                  ; ebx = index into user_name (like i = 0)
read_name_loop:
        call    read_char               ; eax = next character typed
        cmp     eax, NEWLINE            ; Enter pressed?
        je      end_read_name           ; yes -> stop reading
        cmp     eax, -1                 ; EOF (no more input)?
        je      end_read_name
        cmp     ebx, NAME_MAX - 1       ; buffer full? keep 1 byte for the 0 terminator
        jge     read_name_loop          ; yes -> ignore the char but keep reading to the newline
        mov     [user_name + ebx], al   ; store the low byte (the char) at user_name[ebx]
        inc     ebx                     ; i++
        jmp     read_name_loop
end_read_name:
        mov     byte [user_name + ebx], 0   ; terminate the string so print_string knows where it ends

; ---- read the count ----
        mov     eax, prompt_count
        call    print_string
        call    read_int                ; eax = integer typed by the user
        mov     [count], eax

; ---- check 50 < count < 100 ----
        cmp     eax, 50
        jle     out_of_range            ; count <= 50 -> error (signed compare)
        cmp     eax, 100
        jge     out_of_range            ; count >= 100 -> error

; ---- print the welcome message count times ----
        mov     ecx, 1                  ; ecx = loop counter i, starts at 1
welcome_loop:
        cmp     ecx, [count]            ; i > count?
        jg      done                    ; yes -> finished
        mov     eax, ecx
        call    print_int               ; print the line number i
        mov     eax, welcome_msg
        call    print_string            ; ": Welcome, "
        mov     eax, user_name
        call    print_string            ; the name
        mov     eax, exclaim
        call    print_string            ; "!"
        call    print_nl
        inc     ecx                     ; i++ (asm_io functions keep ecx unchanged)
        jmp     welcome_loop

out_of_range:
        mov     eax, error_msg
        call    print_string
        call    print_nl

done:
        popa
        mov     eax, 0
        leave
        ret
