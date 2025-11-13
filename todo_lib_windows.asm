; todo_lib_windows.asm
; Assembly library for TODO list operations (Windows x64)
; Uses Microsoft x64 calling convention (RCX, RDX, R8, R9)

global add_task
global get_task_count
global get_task
global get_task_status
global complete_task
global delete_task
global init_tasks

section .data
    MAX_TASKS equ 20
    TASK_LEN equ 64

section .bss
    task_count resd 1
    tasks resb (TASK_LEN * MAX_TASKS)
    status resb MAX_TASKS  ; 0 = not done, 1 = done

section .text

; void init_tasks()
init_tasks:
    push rbp
    mov rbp, rsp
    
    mov dword [rel task_count], 0
    
    pop rbp
    ret

; int add_task(char* task_name)
; RCX = task_name pointer (Windows x64 calling convention)
add_task:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push rsi
    push rdi
    
    mov r12, rcx
    
    ; Check if full
    mov eax, [rel task_count]
    cmp eax, MAX_TASKS
    jge .full
    
    ; Calculate position
    mov eax, [rel task_count]
    mov ebx, TASK_LEN
    imul rax, rbx
    lea rdi, [rel tasks]
    add rdi, rax
    
    ; Copy task name
    mov rsi, r12
    mov ecx, TASK_LEN - 1
.copy_loop:
    test ecx, ecx
    jz .copy_done
    lodsb
    test al, al
    jz .copy_done
    stosb
    dec ecx
    jmp .copy_loop
    
.copy_done:
    mov byte [rdi], 0
    
    ; Set status
    mov eax, [rel task_count]
    lea rbx, [rel status]
    mov byte [rbx + rax], 0
    
    ; Increment count
    inc dword [rel task_count]
    
    mov eax, 1
    jmp .end
    
.full:
    xor eax, eax
    
.end:
    pop rdi
    pop rsi
    pop r12
    pop rbx
    pop rbp
    ret

; int get_task_count()
get_task_count:
    push rbp
    mov rbp, rsp
    
    mov eax, [rel task_count]
    
    pop rbp
    ret

; char* get_task(int index)
; RCX = index
get_task:
    push rbp
    mov rbp, rsp
    push rbx
    
    mov eax, ecx
    
    ; Validate
    test eax, eax
    js .invalid
    
    mov ebx, [rel task_count]
    cmp eax, ebx
    jge .invalid
    
    ; Calculate position
    mov ebx, TASK_LEN
    imul rax, rbx
    lea rbx, [rel tasks]
    add rax, rbx
    
    jmp .end
    
.invalid:
    xor rax, rax
    
.end:
    pop rbx
    pop rbp
    ret

; int get_task_status(int index)
; RCX = index
get_task_status:
    push rbp
    mov rbp, rsp
    
    mov eax, ecx
    
    ; Validate
    test eax, eax
    js .invalid
    
    mov ebx, [rel task_count]
    cmp eax, ebx
    jge .invalid
    
    ; Get status
    lea rbx, [rel status]
    movzx eax, byte [rbx + rax]
    
    jmp .end
    
.invalid:
    mov eax, -1
    
.end:
    pop rbp
    ret

; int complete_task(int index)
; RCX = index
complete_task:
    push rbp
    mov rbp, rsp
    
    mov eax, ecx
    
    ; Validate
    test eax, eax
    js .invalid
    
    mov ebx, [rel task_count]
    cmp eax, ebx
    jge .invalid
    
    ; Mark complete
    lea rbx, [rel status]
    mov byte [rbx + rax], 1
    
    mov eax, 1
    jmp .end
    
.invalid:
    xor eax, eax
    
.end:
    pop rbp
    ret

; int delete_task(int index)
; RCX = index
delete_task:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push rsi
    push rdi
    
    mov r12d, ecx
    
    ; Validate
    test r12d, r12d
    js .invalid
    
    mov ebx, [rel task_count]
    cmp r12d, ebx
    jge .invalid
    
    ; Shift tasks down
.delete_loop:
    mov eax, r12d
    inc eax
    mov ebx, [rel task_count]
    cmp eax, ebx
    jge .delete_done
    
    ; Copy task[i+1] to task[i]
    mov eax, r12d
    inc eax
    mov ecx, TASK_LEN
    imul rax, rcx
    lea rsi, [rel tasks]
    add rsi, rax
    
    mov eax, r12d
    mov ecx, TASK_LEN
    imul rax, rcx
    lea rdi, [rel tasks]
    add rdi, rax
    
    mov ecx, TASK_LEN
    rep movsb
    
    ; Copy status
    mov eax, r12d
    inc eax
    lea rcx, [rel status]
    movzx edx, byte [rcx + rax]
    
    mov eax, r12d
    mov byte [rcx + rax], dl
    
    inc r12d
    jmp .delete_loop
    
.delete_done:
    dec dword [rel task_count]
    mov eax, 1
    jmp .end
    
.invalid:
    xor eax, eax
    
.end:
    pop rdi
    pop rsi
    pop r12
    pop rbx
    pop rbp
    ret
