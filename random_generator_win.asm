; Windows 64-bit Assembly Program
; Number Guessing Game
; Uses NASM syntax and Windows API calls

extern GetStdHandle
extern WriteConsoleA
extern ReadConsoleA
extern ExitProcess

section .data
    ; Game messages
    msg_welcome: db "Welcome to the Number Guessing Game!", 13, 10, 0
    msg_welcome_len: equ $ - msg_welcome
    
    msg_mode_select: db "Choose game mode:", 13, 10, "1. Fixed Number (42)", 13, 10, "2. Seed-Based Random Number", 13, 10, "Enter choice (1 or 2): ", 0
    msg_mode_select_len: equ $ - msg_mode_select
    
    msg_seed_prompt: db "Enter a seed value (0-100): ", 0
    msg_seed_prompt_len: equ $ - msg_seed_prompt
    
    msg_guess_prompt: db "Enter your guess: ", 0
    msg_guess_prompt_len: equ $ - msg_guess_prompt
    
    msg_too_high: db "Too High! Try again.", 13, 10, 0
    msg_too_high_len: equ $ - msg_too_high
    
    msg_too_low: db "Too Low! Try again.", 13, 10, 0
    msg_too_low_len: equ $ - msg_too_low
    
    msg_correct: db "Correct! You found the number!", 13, 10, 0
    msg_correct_len: equ $ - msg_correct
    
    msg_attempts: db "Number of attempts: ", 0
    msg_attempts_len: equ $ - msg_attempts
    
    msg_invalid_input: db "Invalid input! Please enter a valid number.", 13, 10, 0
    msg_invalid_input_len: equ $ - msg_invalid_input
    
    msg_invalid_seed: db "Invalid seed value! Please enter a number between 0 and 100.", 13, 10, 0
    msg_invalid_seed_len: equ $ - msg_invalid_seed
    
    msg_invalid_mode: db "Invalid choice! Please enter 1 or 2.", 13, 10, 0
    msg_invalid_mode_len: equ $ - msg_invalid_mode
    
    ; Constants
    STD_INPUT_HANDLE: equ -10
    STD_OUTPUT_HANDLE: equ -11
    MAX_INPUT: equ 32
    FIXED_TARGET: equ 42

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
    
    ; Windows handles
    stdin_handle: resq 1
    stdout_handle: resq 1
    
    ; Temporary variables
    temp: resq 1
    number_str: resb 20

section .text
global main

main:
    ; Set up stack frame
    push rbp
    mov rbp, rsp
    
    ; Get standard handles
    mov rcx, STD_OUTPUT_HANDLE
    call GetStdHandle
    mov [rel stdout_handle], rax
    
    mov rcx, STD_INPUT_HANDLE
    call GetStdHandle
    mov [rel stdin_handle], rax
    
    ; Display welcome message
    mov rcx, [rel stdout_handle]
    lea rdx, [rel msg_welcome]
    mov r8, msg_welcome_len
    lea r9, [rel temp]
    push 0
    call WriteConsoleA
    add rsp, 8
    
    ; Display mode selection
    mov rcx, [rel stdout_handle]
    lea rdx, [rel msg_mode_select]
    mov r8, msg_mode_select_len
    lea r9, [rel temp]
    push 0
    call WriteConsoleA
    add rsp, 8
    
    ; Read mode choice
    mov rcx, [rel stdin_handle]
    lea rdx, [rel input_buffer]
    mov r8, MAX_INPUT
    lea r9, [rel bytes_read]
    push 0
    call ReadConsoleA
    add rsp, 8
    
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
    mov rcx, [rel stdout_handle]
    lea rdx, [rel msg_seed_prompt]
    mov r8, msg_seed_prompt_len
    lea r9, [rel temp]
    push 0
    call WriteConsoleA
    add rsp, 8
    
    ; Read seed input
    mov rcx, [rel stdin_handle]
    lea rdx, [rel input_buffer]
    mov r8, MAX_INPUT
    lea r9, [rel bytes_read]
    push 0
    call ReadConsoleA
    add rsp, 8
    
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
    mov rcx, [rel stdout_handle]
    lea rdx, [rel msg_invalid_mode]
    mov r8, msg_invalid_mode_len
    lea r9, [rel temp]
    push 0
    call WriteConsoleA
    add rsp, 8
    jmp exit_program
    
invalid_seed:
    ; Display invalid seed error
    mov rcx, [rel stdout_handle]
    lea rdx, [rel msg_invalid_seed]
    mov r8, msg_invalid_seed_len
    lea r9, [rel temp]
    push 0
    call WriteConsoleA
    add rsp, 8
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
    mov rcx, [rel stdout_handle]
    lea rdx, [rel msg_guess_prompt]
    mov r8, msg_guess_prompt_len
    lea r9, [rel temp]
    push 0
    call WriteConsoleA
    add rsp, 8
    
    ; Read user guess
    mov rcx, [rel stdin_handle]
    lea rdx, [rel input_buffer]
    mov r8, MAX_INPUT
    lea r9, [rel bytes_read]
    push 0
    call ReadConsoleA
    add rsp, 8
    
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
    mov rcx, [rel stdout_handle]
    lea rdx, [rel msg_too_high]
    mov r8, msg_too_high_len
    lea r9, [rel temp]
    push 0
    call WriteConsoleA
    add rsp, 8
    jmp game_loop
    
too_low:
    ; Display "Too Low" message
    mov rcx, [rel stdout_handle]
    lea rdx, [rel msg_too_low]
    mov r8, msg_too_low_len
    lea r9, [rel temp]
    push 0
    call WriteConsoleA
    add rsp, 8
    jmp game_loop
    
correct_guess:
    ; Display "Correct" message
    mov rcx, [rel stdout_handle]
    lea rdx, [rel msg_correct]
    mov r8, msg_correct_len
    lea r9, [rel temp]
    push 0
    call WriteConsoleA
    add rsp, 8
    
    ; Display number of attempts
    mov rcx, [rel stdout_handle]
    lea rdx, [rel msg_attempts]
    mov r8, msg_attempts_len
    lea r9, [rel temp]
    push 0
    call WriteConsoleA
    add rsp, 8
    
    ; Convert attempts to string and display
    mov rax, [rel attempts]
    call display_number
    
    jmp exit_program

invalid_guess:
    ; Display invalid input message
    mov rcx, [rel stdout_handle]
    lea rdx, [rel msg_invalid_input]
    mov r8, msg_invalid_input_len
    lea r9, [rel temp]
    push 0
    call WriteConsoleA
    add rsp, 8
    jmp game_loop

exit_program:
    ; Exit program
    mov rcx, 0
    call ExitProcess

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
    cmp rdx, 13         ; check for carriage return (Windows)
    je convert_done
    cmp rdx, 10         ; check for newline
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
    mov rcx, [rel stdout_handle]
    lea rdx, [rel number_str]
    mov r8, rdx         ; length
    lea r9, [rel temp]
    push 0
    call WriteConsoleA
    add rsp, 8
    
    ; Restore the number
    mov rax, [rel temp]
    ret
