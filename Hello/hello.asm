section .data

section .bss
    txt_buff: resb 512          ; Bufer na text

section .text
    global _start               ; Vstupní bod pro linker

_start:
    mov rax, 0                  ; Čtení
    mov rdi, 0                  ; Vstup klávesnice
    mov rsi, txt_buff           ; Přiřazení bufferu 
    mov rdx, 512                ; Macimální délka čtení
    syscall 

    ; RAX má teď počet znaků a txt_buff obsahuje přijatý text

    mov rdx, rax                ; Počet bajtů z rax přesunu do rdx
    mov rax, 1                  ; Výpis
    mov rdi, 1                  ; Výpis  na obrazovku
    ; rsi už adresu má
    syscall

    mov rax, 60                 ; syscall exit
    mov rdi, 6                  ; Exit kód 0
    syscall