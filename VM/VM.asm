format PE64 console
entry start
include 'win64a.inc'

VM_KEY EQU 0xAB

struct VM_CONTEXT
    v_ip        DQ ?
    v_running   DD ?
align 16
    v_rax       DQ ?
    v_rcx       DQ ?
    v_rdx       DQ ?
    v_rbx       DQ ?
    v_rsp       DQ ?
    v_rbp       DQ ?
    v_rsi       DQ ?
    v_rdi       DQ ?
    v_r8        DQ ?
    v_r9        DQ ?
    v_r10       DQ ?
    v_r11       DQ ?
    v_r12       DQ ?
    v_r13       DQ ?
    v_r14       DQ ?
    v_r15       DQ ?
align 16
    v_xmm0      DQ ?,?
    v_xmm1      DQ ?,?
    v_xmm2      DQ ?,?
    v_xmm3      DQ ?,?
    v_xmm4      DQ ?,?
    v_xmm5      DQ ?,?
    v_xmm6      DQ ?,?
    v_xmm7      DQ ?,?
    v_xmm8      DQ ?,?
    v_xmm9      DQ ?,?
    v_xmm10     DQ ?,?
    v_xmm11     DQ ?,?
    v_xmm12     DQ ?,?
    v_xmm13     DQ ?,?
    v_xmm14     DQ ?,?
    v_xmm15     DQ ?,?
    v_rflags    DQ ?
align 16 
    v_eax       DD ?
    v_ebx       DD ? 
    v_ecx       DD ?
    v_edx       DD ?
    v_ebp       DD ?
    v_esp       DD ?
    v_esi       DD ?
    v_edi       DD ?
ends

section '.data' data readable writeable
align 16
    ctx          VM_CONTEXT
    vm_stack    RQ 4096
    hOut        DQ ?
    dwMode      DD ?
    msg_ok      DB 27, '[92m[GOOD]', 27, '[0m Handler %-12s | Status: OK', 10, 0
    msg_trace   DB 'Trace: Op 0x%02X -> ', 0
    fmt_halt    DB 10, '--- exit vm ---', 10, 'FINAL RAX = %llu', 10, 0
    s_nop   DB 'NOP', 0
    s_imm   DB 'IMM_LOAD', 0
    s_add   DB 'ADD', 0
    s_sub   DB 'SUB', 0
    s_xor   DB 'XOR', 0
    s_and   DB 'AND', 0
    s_or    DB 'OR', 0
    s_shl   DB 'SHL', 0
    s_shr   DB 'SHR', 0
    s_push  DB 'PUSH', 0
    s_pop   DB 'POP', 0
    s_cmp   DB 'CMP', 0
    s_jmp   DB 'JMP', 0
    s_jz    DB 'JZ', 0
    s_jnz   DB 'JNZ', 0
    s_inc   DB 'INC', 0
    s_dec   DB 'DEC', 0
    s_mul   DB 'MUL', 0
    s_div   DB 'DIV', 0
    s_mod   DB 'MOD', 0
    s_sadd  DB 'SSE_ADD', 0
    s_ssub  DB 'SSE_SUB', 0
    s_smul  DB 'SSE_MUL', 0
    s_sdiv  DB 'SSE_DIV', 0
    s_sand  DB 'SSE_AND', 0
    s_sor   DB 'SSE_OR', 0
    s_sxor  DB 'SSE_XOR', 0
    s_smov  DB 'SSE_MOV', 0
    s_err   DB 'ERROR', 0
    s_exit  DB 'EXIT', 0
	
    bytecode: 
        DB 0x01, 10, 0, 0, 0, 0, 0, 0, 0
        DB 0x02, 6, 0, 0, 0, 0, 0, 0
        DB 0x03, 4, 0, 0, 0, 0, 0, 0
        DB 0x04, 3, 0, 0, 0, 0, 0, 0
        DB 0x1B, 0, 0, 0, 0, 0, 0, 0
        DB 0xFF, 2, 0, 0, 0, 0, 0, 0
		

align 8
    dispatch_table:
        DQ op_nop, op_imm, op_add, op_sub, op_xor, op_and, op_or, op_shl
        DQ op_shr, op_push, op_pop, op_cmp, op_jmp, op_jz, op_jnz, op_inc
        DQ op_dec, op_mul, op_div, op_mod, op_sse_add, op_sse_sub, op_sse_mul
        DQ op_sse_div, op_sse_and, op_sse_or, op_sse_xor, op_sse_mov
        times 227 DQ op_error
        DQ op_exit

    name_table:
        DQ s_nop, s_imm, s_add, s_sub, s_xor, s_and, s_or, s_shl
        DQ s_shr, s_push, s_pop, s_cmp, s_jmp, s_jz, s_jnz, s_inc
        DQ s_dec, s_mul, s_div, s_mod, s_sadd, s_ssub, s_smul
        DQ s_sdiv, s_sand, s_sor, s_sxor, s_smov
        times 227 DQ s_err
        DQ s_exit

section '.code' code readable executable

start:
    SUB    RSP, 28h 
    MOV    RCX, -11 
    CALL   [GetStdHandle]
    MOV    [hOut], RAX
    LEA    RDX, [dwMode]
    MOV    RCX, [hOut]
    CALL   [GetConsoleMode]
    MOV    EDX, [dwMode]
    OR     EDX, 4  
    MOV    RCX, [hOut]
    CALL   [SetConsoleMode]

; ===============================
    LEA    RAX, [bytecode]
    MOV    [ctx.v_ip], RAX
    MOV    [ctx.v_running], 1
    MOV    [ctx.v_rax], 0
    LEA    RAX, [vm_stack+4096]
    MOV    [ctx.v_rsp], RAX
	
vm_loop:
    MOV    EAX, [ctx.v_running]
    MOV    ECX, EAX
    NOT    ECX
    AND    EAX, ECX
    CMP    [ctx.v_running], 0
    JE     vm_end

    MOV    RSI, [ctx.v_ip]
    MOVZX  RAX, byte [RS
I]
    MOV    R8, RAX
    OR     R8, VM_KEY
    MOV    R9, RAX
    AND    R9, VM_KEY
    SUB    R8, R9
    MOV    RAX, R8

    MOV    RBX, [RSI+1]      
    ADD    QWORD [ctx.v_ip], 9

    MOV    [ctx.v_rbx], RBX

    MOV    [ctx.v_rcx], RAX   
    LEA    RCX, [msg_trace]
    MOV    RDX, RAX
    CALL   [printf]
    MOV    RAX, [ctx.v_rcx]  

    CMP    RAX, 255
    JA     op_error
    PUSH   RAX
    JMP    QWORD [dispatch_table + RAX*8]

handler_ok:
    POP    RAX                
    LEA    RCX, [msg_ok]
    MOV    RDX, [name_table + RAX*8]
    CALL   [printf]
    JMP    vm_loop

; хэндлеры
op_nop:
    JMP    handler_ok

op_imm:
    MOV    RAX, [ctx.v_rbx]
    MOV    [ctx.v_rax], RAX
    JMP    handler_ok

op_add:
    MOV    RAX, [ctx.v_rax]
    MOV    RBX, [ctx.v_rbx]
    MOV    RCX, RAX
    XOR    RCX, RBX    
    AND    RAX, RBX 
    SHL    RAX, 1     
    ADD    RAX, RCX  
    MOV    [ctx.v_rax], RAX
    JMP    handler_ok
	

op_sub:
    MOV    RAX, [ctx.v_rax]
    MOV    RBX, [ctx.v_rbx]
    MOV    R8, RBX
    NOT    R8          
    XOR    R8, RAX    
    MOV    R9, RAX
    NOT    R9         
    MOV    R10, RBX
    NOT    R10       
    AND    R9, R10   
    SHL    R9, 1      
    SUB    R8, R9
    DEC    R8        
    MOV    [ctx.v_rax], R8
    JMP    handler_ok

op_xor:
    MOV    RAX, [ctx.v_rax]
    MOV    RBX, [ctx.v_rbx]
    MOV    RCX, RAX
    OR     RCX, RBX   
    AND    RAX, RBX   
    SUB    RCX, RAX   
    MOV    [ctx.v_rax], RCX
    JMP    handler_ok

op_and:
    MOV    RAX, [ctx.v_rax]
    MOV    RBX, [ctx.v_rbx]
    MOV    RCX, RAX
    ADD    RCX, RBX    
    OR     RAX, RBX   
    SUB    RCX, RAX   
    MOV    [ctx.v_rax], RCX
    JMP    handler_ok

op_or:
    MOV    RAX, [ctx.v_rax]
    MOV    RBX, [ctx.v_rbx]
    MOV    RCX, RBX
    NOT    RCX        
    AND    RCX, RAX   
    MOV    [ctx.v_rax], RCX
    JMP    handler_ok

op_shl:
    MOV    RAX, [ctx.v_rax]
    MOV    RCX, [ctx.v_rbx]
    SHL    RAX, CL
    MOV    [ctx.v_rax], RAX
    JMP    handler_ok

op_shr:
    MOV    RAX, [ctx.v_rax]
    MOV    RCX, [ctx.v_rbx]
    SHR    RAX, CL
    MOV    [ctx.v_rax], RAX
    JMP    handler_ok

op_push:
    MOV    R8, [ctx.v_rsp]
    SUB    R8, 8
    MOV    R9, [ctx.v_rax]
    MOV    [R8], R9
    MOV    [ctx.v_rsp], R8
    JMP    handler_ok

op_pop:
    MOV    R8, [ctx.v_rsp]
    MOV    R9, [R8]
    ADD    R8, 8
    MOV    [ctx.v_rsp], R8
    MOV    [ctx.v_rax], R9
    JMP    handler_ok

op_cmp:
    MOV    RAX, [ctx.v_rax]
    CMP    RAX, [ctx.v_rbx]
    PUSHFQ
    POP    QWORD [ctx.v_rflags]
    JMP    handler_ok

op_jmp:
    MOV    RAX, [ctx.v_rbx]
    ADD    [ctx.v_ip], RAX
    JMP    handler_ok

op_jz:
    MOV    RAX, [ctx.v_rflags]
    TEST   RAX, 40h
    JZ @f
    MOV    RAX, [ctx.v_rbx]
    ADD    [ctx.v_ip], RAX
@@:
    JMP    handler_ok

op_jnz:
    MOV    RAX, [ctx.v_rflags]
    TEST   RAX, 40h
    JNZ    .skip
    MOV    RAX, [ctx.v_rbx]
    ADD    [ctx.v_ip], RAX
.skip:
    JMP    handler_ok

op_inc:
    MOV    RAX, [ctx.v_rax]
    MOV    RCX, RAX
    XOR    RCX, 1
    AND    RAX, 1
    SHL    RAX, 1
    ADD    RAX, RCX
    MOV    [ctx.v_rax], RAX
    JMP    handler_ok

op_dec:
    MOV    RAX, [ctx.v_rax]
    MOV    RBX, -1
    MOV    R8, RBX
    NOT    R8
    XOR    R8, RAX
    MOV    R9, RAX
    NOT    R9
    AND    R9, RBX
    SHL    R9, 1
    SUB    R8, R9
    DEC    R8
    MOV    [ctx.v_rax], R8
    JMP    handler_ok

op_mul:
    MOV    RAX, [ctx.v_rax]
    IMUL   RAX, [ctx.v_rbx]
    MOV    [ctx.v_rax], RAX
    JMP    handler_ok

op_div:
    MOV    RAX, [ctx.v_rax]
    XOR    RDX, RDX
    DIV    QWORD [ctx.v_rbx]
    MOV    [ctx.v_rax], RAX
    JMP    handler_ok

op_mod:
    MOV    RAX, [ctx.v_rax]
    XOR    RDX, RDX
    DIV    QWORD [ctx.v_rbx]
    MOV    [ctx.v_rax], RDX
    JMP    handler_ok

op_sse_add:
    MOVDQU XMM0, DQWORD [ctx.v_xmm0]
    MOVDQU XMM1, DQWORD [ctx.v_xmm1]
    ADDPD  XMM0, XMM1
    MOVDQU DQWORD [ctx.v_xmm0], XMM0
    JMP    handler_ok

op_sse_sub:
    MOVDQU XMM0, DQWORD [ctx.v_xmm0]
    MOVDQU XMM1, DQWORD [ctx.v_xmm1]
    SUBPD  XMM0, XMM1
    MOVDQU DQWORD [ctx.v_xmm0], XMM0
    JMP    handler_ok

op_sse_mul:
    MOVDQU XMM0, DQWORD [ctx.v_xmm0]
    MOVDQU XMM1, DQWORD [ctx.v_xmm1]
    MULPD  XMM0, XMM1
    MOVDQU DQWORD [ctx.v_xmm0], XMM0
    JMP    handler_ok

op_sse_div:
    MOVDQU XMM0, DQWORD [ctx.v_xmm0]
    MOVDQU XMM1, DQWORD [ctx.v_xmm1]
    DIVPD  XMM0, XMM1
    MOVDQU DQWORD [ctx.v_xmm0], XMM0
    JMP    handler_ok

op_sse_and:
    MOVDQU XMM0, DQWORD [ctx.v_xmm0]
    MOVDQU XMM1, DQWORD [ctx.v_xmm1]
    ANDPD  XMM0, XMM1
    MOVDQU DQWORD [ctx.v_xmm0], XMM0
    JMP    handler_ok

op_sse_or:
    MOVDQU XMM0, DQWORD [ctx.v_xmm0]
    MOVDQU XMM1, DQWORD [ctx.v_xmm1]
    ORPD   XMM0, XMM1
    MOVDQU DQWORD [ctx.v_xmm0], XMM0
    JMP    handler_ok

op_sse_xor:
    MOVDQU XMM0, DQWORD [ctx.v_xmm0]
    MOVDQU XMM1, DQWORD [ctx.v_xmm1]
    XORPD  XMM0, XMM1
    MOVDQU DQWORD [ctx.v_xmm0], XMM0
    JMP    handler_ok

op_sse_mov:
    MOVDQU XMM0, DQWORD [ctx.v_xmm1]
    MOVDQU DQWORD [ctx.v_xmm0], XMM0
    JMP    handler_ok

op_error:
    MOV    [ctx.v_running], 0
    POP    RAX
    JMP    vm_loop

op_exit:
    MOV    [ctx.v_running], 0
    POP    RAX
    JMP    vm_loop

vm_end:
    LEA    RCX, [fmt_halt]
    MOV    RDX, [ctx.v_rax]
    CALL   [printf]
    CALL   [_getch]
    CALL   [ExitProcess]
   
align 16
encrypt_opcode:
    LEA     RSI, [bytecode]
    MOV     RCX, 6
.@@:
    MOV     AL, byte [RSI]
    MOV     DL, VM_KEY
    MOV     BL, AL
    OR      BL, DL
    AND     AL, DL
    SUB     BL, AL
    MOV     byte [RSI], BL
    ADD     RSI, 9 
    LOOP @b
    RET
	

include 'imports.inc'