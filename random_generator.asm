; macOS 64-bit Assembly Program
; Number Guessing Game
; Uses NASM syntax and macOS system calls

section .data
    ; Game messages
    msg_welcome: db "Welcome to the Number Guessing Game!", 10, 0
    msg_welcome_len: equ $ - msg_welcome
    
    msg_mode_select: db "Choose game mode:", 10, "1. Fixed Number (42)", 10, "2. Seed-Based Random Number", 10, "Enter choice (1 or 2): ", 0
    msg_mode_select_len: equ $ - msg_mode_select
    
    msg_seed_prompt: db "Enter a seed value (0-100): ", 0
    msg_seed_prompt_len: equ $ - msg_seed_prompt
    
    msg_guess_prompt: db "Enter your guess: ", 0
    msg_guess_prompt_len: equ $ - msg_guess_prompt
    
    msg_too_high: db "Too High! Try again.", 10, 0
    msg_too_high_len: equ $ - msg_too_high
    
    msg_too_low: db "Too Low! Try again.", 10, 0
    msg_too_low_len: equ $ - msg_too_low
    
    msg_correct: db "Correct! You found the number!", 10, 0
    msg_correct_len: equ $ - msg_correct
    
    msg_attempts: db "Number of attempts: ", 0
    msg_attempts_len: equ $ - msg_attempts
    
    msg_newline: db 10, 0
    msg_newline_len: equ $ - msg_newline
    
    msg_invalid_input: db "Invalid input! Please enter a valid number.", 10, 0
    msg_invalid_input_len: equ $ - msg_invalid_input
    
    msg_invalid_seed: db "Invalid seed value! Please enter a number between 0 and 100.", 10, 0
    msg_invalid_seed_len: equ $ - msg_invalid_seed
    
    msg_invalid_mode: db "Invalid choice! Please enter 1 or 2.", 10, 0
    msg_invalid_mode_len: equ $ - msg_invalid_mode
    
    ; Constants
    STDIN: equ 0
    STDOUT: equ 1
    MAX_INPUT: equ 32
    FIXED_TARGET: equ 42
    
    ; System call numbers for macOS
    SYS_READ: equ 0x2000003
    SYS_WRITE: equ 0x2000004
    SYS_EXIT: equ 0x2000001

section .bss
    ; Input buffer
    input_buffer: resb MAX_INPUT
    bytes_read: resq 1
    
    ; Game variables
    game_mode: resq 1
    seed: resq 1
    target_number: resq 1
    user_guess: resq 1
    attempts: resq 1
    
    ; Temporary variables
    temp: resq 1
    number_str: resb 20

section .text
global _main

_main:
    ; Set up stack frame
    push rbp
    mov rbp, rsp
    
    ; Display welcome message
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    lea rsi, [rel msg_welcome]
    mov rdx, msg_welcome_len
    syscall
    
    ; Display mode selection
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    lea rsi, [rel msg_mode_select]
    mov rdx, msg_mode_select_len
    syscall
    
    ; Read mode choice
    mov rax, SYS_READ
    mov rdi, STDIN
    lea rsi, [rel input_buffer]
    mov rdx, MAX_INPUT
    syscall
    mov [rel bytes_read], rax
    
    ; Convert mode choice to number
    call string_to_number
    mov [rel game_mode], rax
    
    ; Validate mode choice
    cmp rax, 1
    je fixed_mode
    cmp rax, 2
    je random_mode
    jmp invalid_mode
    
fixed_mode:
    ; Use fixed target number (42)
    mov rax, FIXED_TARGET
    mov [rel target_number], rax
    jmp start_game
    
random_mode:
    ; Prompt for seed
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    lea rsi, [rel msg_seed_prompt]
    mov rdx, msg_seed_prompt_len
    syscall
    
    ; Read seed input
    mov rax, SYS_READ
    mov rdi, STDIN
    lea rsi, [rel input_buffer]
    mov rdx, MAX_INPUT
    syscall
    mov [rel bytes_read], rax
    
    ; Convert seed to number
    call string_to_number
    mov [rel seed], rax
    
    ; Validate seed range (0-100)
    cmp rax, 0
    jl invalid_seed
    cmp rax, 100
    jg invalid_seed
    
    ; Generate random target number using seed
    call generate_random_target
    jmp start_game
    
invalid_mode:
    ; Display invalid mode error
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    lea rsi, [rel msg_invalid_mode]
    mov rdx, msg_invalid_mode_len
    syscall
    jmp exit_program
    
invalid_seed:
    ; Display invalid seed error
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    lea rsi, [rel msg_invalid_seed]
    mov rdx, msg_invalid_seed_len
    syscall
    jmp exit_program
    
start_game:
    ; Initialize attempts counter
    mov qword [rel attempts], 0
    
    ; Start the guessing loop
    jmp game_loop
    
game_loop:
    ; Increment attempts
    inc qword [rel attempts]
    
    ; Prompt for guess
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    lea rsi, [rel msg_guess_prompt]
    mov rdx, msg_guess_prompt_len
    syscall
    
    ; Read user guess
    mov rax, SYS_READ
    mov rdi, STDIN
    lea rsi, [rel input_buffer]
    mov rdx, MAX_INPUT
    syscall
    mov [rel bytes_read], rax
    
    ; Convert guess to number
    call string_to_number
    mov [rel user_guess], rax
    
    ; Validate the guess input
    cmp rax, -1
    je invalid_guess
    
    ; Compare guess with target
    mov rax, [rel user_guess]
    mov rbx, [rel target_number]
    cmp rax, rbx
    je correct_guess
    jg too_high
    jl too_low
    
too_high:
    ; Display "Too High" message
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    lea rsi, [rel msg_too_high]
    mov rdx, msg_too_high_len
    syscall
    jmp game_loop
    
too_low:
    ; Display "Too Low" message
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    lea rsi, [rel msg_too_low]
    mov rdx, msg_too_low_len
    syscall
    jmp game_loop
    
correct_guess:
    ; Display "Correct" message
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    lea rsi, [rel msg_correct]
    mov rdx, msg_correct_len
    syscall
    
    ; Display number of attempts
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    lea rsi, [rel msg_attempts]
    mov rdx, msg_attempts_len
    syscall
    
    ; Convert attempts to string and display
    mov rax, [rel attempts]
    call display_number
    
    ; Add newline
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    lea rsi, [rel msg_newline]
    mov rdx, msg_newline_len
    syscall
    
    jmp exit_program

invalid_guess:
    ; Display invalid input message
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    lea rsi, [rel msg_invalid_input]
    mov rdx, msg_invalid_input_len
    syscall
    jmp game_loop

exit_program:
    ; Exit program
    mov rax, SYS_EXIT
    mov rdi, 0
    syscall

string_to_number:
    ; Convert string to number
    mov rcx, 0          ; counter
    mov rax, 0          ; result
    mov rbx, 10         ; multiplier
    
    ; Check if we have any input
    mov rdx, [rel bytes_read]
    cmp rdx, 0
    jle convert_done
    
convert_loop:
    lea rdx, [rel input_buffer]
    movzx rdx, byte [rdx + rcx]
    cmp rdx, 10         ; check for newline
    je convert_done
    cmp rdx, 13         ; check for carriage return
    je convert_done
    cmp rdx, '0'        ; check if digit
    jl convert_done
    cmp rdx, '9'
    jg convert_done
    
    ; Convert digit and add to result
    sub rdx, '0'
    imul rax, rbx       ; rax = rax * 10
    add rax, rdx        ; rax = rax + digit
    inc rcx
    jmp convert_loop
    
convert_done:
    ; If no valid digits were found, return -1 to indicate error
    cmp rcx, 0
    jne convert_valid
    mov rax, -1
    
convert_valid:
    ret

generate_random_target:
    ; Generate random target number using seed
    ; Linear Congruential Generator: X(n+1) = (a * X(n) + c) mod m
    
    ; Initialize with seed
    mov rax, [rel seed]
    
    ; Apply LCG formula: (seed * 1664525 + 1013904223) % 100 + 1
    mov rbx, 1664525
    mul rbx              ; rax = seed * 1664525
    add rax, 1013904223  ; rax = seed * 1664525 + 1013904223
    
    ; Take modulo 100 and add 1 to get range 1-100
    xor rdx, rdx
    mov rbx, 100
    div rbx              ; rax = quotient, rdx = remainder
    inc rdx              ; rdx = remainder + 1 (gives 1-100)
    mov [rel target_number], rdx
    
    ret

display_number:
    ; Simple number display for small numbers (0-99)
    ; Store the number temporarily
    mov [rel temp], rax
    
    ; Handle 0 case
    cmp rax, 0
    jne not_zero_simple
    mov byte [rel number_str], '0'
    mov rdx, 1
    jmp display_simple
    
not_zero_simple:
    ; For numbers 1-99, use a simple approach
    cmp rax, 10
    jl single_digit
    
    ; Two digit number
    mov rbx, 10
    xor rdx, rdx
    div rbx              ; rax = quotient (tens), rdx = remainder (ones)
    
    ; Convert tens digit
    add al, '0'
    mov [rel number_str], al
    
    ; Convert ones digit
    add dl, '0'
    mov [rel number_str + 1], dl
    
    mov rdx, 2          ; length = 2
    jmp display_simple
    
single_digit:
    ; Single digit number (1-9)
    add al, '0'
    mov [rel number_str], al
    mov rdx, 1          ; length = 1
    
display_simple:
    ; Display the number
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    lea rsi, [rel number_str]
    ; rdx already contains the length
    syscall
    
    ; Restore the number
    mov rax, [rel temp]
    ret 