; Jednoduchá kalkulačka pro sčítání a odčítání v assembly

section .data
    welcome_text: db "Welcome to my little calculator in Assembly language", 10
    welcome_text_len: equ $-welcome_text

    menu: db "[c] to close program", 10, "[+] to perform adding", 10, "[-] to perform decrementing"
    menu_len: equ $-menu

    ask_first_number: db "Insert first number"
    ask_first_number_len: equ $-ask_first_number

    ask_second_number: db "Insert second number"
    ask_second_number_len: equ $-ask_second_number
    
    terminal_input: db 10, ">> "
    terminal_input_len: equ $-terminal_input

section .bss
    first_number: resb 128
    second_number: resb 128
    operator: resb 10
    output_number: resb 128

section .text
    global _start

_start:
    ; r10-r15 proměnné
    ; r15 - negative flag
    ; r10, r11 numbers
    
    ; Welcome
    mov rax, 1
    mov rdi, 1
    mov rsi, welcome_text
    mov rdx, welcome_text_len  
    syscall

    ; Menu
    mov rax, 1
    mov rdi, 1
    mov rsi, menu
    mov rdx, menu_len
    syscall

    ; Get operator
    mov rax, 1
    mov rdi, 1
    mov rsi, terminal_input
    mov rdx, terminal_input_len
    syscall

    mov rax, 0
    mov rdi, 0
    mov rsi, operator
    mov rdx, 10
    syscall

    ; Exit if 'c' entered
    cmp byte [operator], 'c'
    je exit_program 

    ; Get first number
    mov rax, 1
    mov rdi, 1
    mov rsi, ask_first_number
    mov rdx, ask_first_number_len
    syscall

    mov rax, 1
    mov rdi, 1
    mov rsi, terminal_input
    mov rdx, terminal_input_len
    syscall

    mov rax, 0
    mov rdi, 0
    mov rsi, first_number
    mov rdx, 128
    syscall
    push rax                            ; V zásobníku je délka 1. čísla

    ; Get second number
    mov rax, 1
    mov rdi, 1
    mov rsi, ask_second_number
    mov rdx, ask_second_number_len
    syscall

    mov rax, 1
    mov rdi, 1
    mov rsi, terminal_input
    mov rdx, terminal_input_len
    syscall

    mov rax, 0
    mov rdi, 0
    mov rsi, second_number
    mov rdx, 128
    syscall
    push rax                            ; V zásobníku je délka 2. čísla (půjde první)

    ; parse str numbers to integers
    pop rdi                             ; Délka 2. čísla ze zásobníku
    mov rsi, second_number
    call parse_str_to_int
    mov r11, rax                        ; číslo jako int je v R11

    pop rdi                             ; Délka prvního čísla ze zásobníku
    mov rsi, first_number
    call parse_str_to_int
    mov r10, rax                        ; Číslo jako int v r10

    ;mov rax, r11
    ;mov rsi, first_number
    ;call parse_int_to_str

    ;mov rax, 1
    ;mov rdx, rdi
    ;mov rdi, 1
    ;mov rsi, first_number
    ;syscall

    ;call exit_program

    ; Rozhodovací logika pro způsob výpočtu
    cmp byte [operator], '+'
    je addition

    cmp byte [operator], '-'
    je decrement


decrement:
    xor rax, rax
    add rax, r10
    sub rax, r11
    jmp convert_and_print



addition:
    xor rax, rax
    add rax, r10
    add rax, r11
    jmp convert_and_print


parse_str_to_int:
    ; RDI obsahuje délku čísla
    ; RSI obsahuje adresu čísla
    ; Návrat v RAX

    xor rax, rax
    xor rdx, rdx                        ; počítadlo smyčky
    xor r15, r15                        ; Vynulování flagu pro záborné číslo

    .negative_numbers:
        cmp byte [rsi], '-'
        jne .parse_loop

        ; Handling záporného čísla
        mov r15, 1
        inc rdx

    .parse_loop:
        cmp rdx, rdi
        jge .done                       ; smyčka by proběhla vícekrát, než je délka čísla (smyčka s podmínkou na začátku a inc na koci)

        movzx rcx, byte [rsi + rdx]
        cmp rcx, 10
        je .done                        ; Narazily jsme na enter

        ; Samotný převod
        sub rcx, '0'                    ; Odečtu ASCII nulu (první string)
        imul rax, 10                    ; Násobím dosavadní číslo 10 (přidání nuly, abych dostal číslo správně): 1 => 10
        add rax, rcx                    ; K dosavadnímu číslu přičtu rcx: 10 + 4 => 14

        inc rdx
        jmp .parse_loop

    .done:
        test r15, r15
        jz .ret
        neg rax

    .ret:
        ret

parse_int_to_str:
    ; RAX obsahuje číslo
    ; RSI adresu, na kterou uložíme výsledný str
    ; RDX obsahuje délku konečného stringu

    test rax, rax
    jz .handle_zero

    xor rcx, rcx                        ; Počítadlo smyček
    mov r10, 10

    xor r15, r15                        ; Vynulování flagu pro záporné číslo
    test rax, rax
    jns .itostr_loop                    ; Přeskočím handling záporného čísla

    ; Číslo je záporné
    mov r15, 1                          ; Flag pro záborná čísla
    neg rax


    .itostr_loop:
        xor rdx, rdx
        div r10                         ; Číslo v RAX dělím 10, abych dostal pouze 1 byte -- po dělení zbytek v RDX a podíl v RAX

        add rdx, '0'                    ; Stringová hodnota čísla
        push rdx                        ; Využiju lifo zásobník

        inc rcx
        test rax, rax
        jnz .itostr_loop

    ; Tady všechny samostatné stringy složím
    xor r10, r10                        ; Počítadlo smyček

    cmp r15, 1
    jne .save_str

    push '-'
    inc rcx

    .save_str:
        pop rax
        mov byte [rsi + r10], al

        inc r10
        cmp r10, rcx
        mov rdx, rcx
        jne .save_str
        ret

    .handle_zero:
        mov byte [rsi], '0'
        mov rcx, 1
        mov rdx, rcx
        ret

convert_and_print:
    ; Převod na str
    ; v RAX je číslo, které chci převádět
    mov rsi, output_number
    call parse_int_to_str

    mov rax, 1
    mov rdi, 1
    mov rsi, output_number
    syscall

    call exit_program


exit_program:
    mov rax, 60
    mov rdi, 0
    syscall