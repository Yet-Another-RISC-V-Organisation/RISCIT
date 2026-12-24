# rv32i_simple.S — RV32I test, checked by the testbench (final register/memory state)
# Load at address 0. Ends in an infinite loop at label `done`.

        .equ DMEM_BASE, 0x00000000     # data memory is a separate module, starts at 0

# branch that should be taken: shift a 1 into x28 only if it really is taken
.macro BR_T br, a, b
        slli x28, x28, 1
        \br  \a, \b, 1f
        j    2f
1:      ori  x28, x28, 1
2:
.endm
# branch that should NOT be taken
.macro BR_N br, a, b
        slli x28, x28, 1
        \br  \a, \b, 2f
        ori  x28, x28, 1
2:
.endm

        .text
        .globl _start
_start:
# --- U-type / immediate ALU
        lui   x1, 0x12345              # x1  = 0x12345000
        auipc x2, 0                    # x2  = PC of this instr (0x4)
        addi  x3, x0, -5               # x3  = 0xFFFFFFFB
        slti  x4, x3, 0                # x4  = 1      (signed: -5 < 0)
        sltiu x5, x3, 5                # x5  = 0      (unsigned: huge < 5 is false)
        xori  x6, x3, -1               # x6  = 4      (NOT -5)
        ori   x7, x0, 0x5A5            # x7  = 0x5A5
        andi  x8, x7, 0x0F0            # x8  = 0xA0
        slli  x9, x7, 20               # x9  = 0x5A500000
        srli  x10, x3, 28              # x10 = 0xF
        srai  x11, x3, 1               # x11 = 0xFFFFFFFD
# --- register ALU
        add   x12, x1, x7
        sub   x13, x7, x1
        sll   x14, x7, x6              # shift by 4
        slt   x15, x3, x7              # 1
        sltu  x16, x3, x7              # 0
        xor   x17, x1, x7
        srl   x18, x3, x6
        sra   x19, x3, x6
        or    x20, x1, x7
        and   x21, x1, x3
# --- loads / stores
        li    x22, DMEM_BASE
        sw    x1, 0(x22)               # mem[0]  = 0x12345000
        sh    x7, 4(x22)               # mem[4]  low half = 0x05A5
        sb    x3, 6(x22)               # mem[4]  byte 2   = 0xFB
        sh    x3, 8(x22)               # mem[8]  = 0x0000FFFB
        lb    x23, 6(x22)              # sign-extended byte
        lbu   x24, 6(x22)              # zero-extended byte
        lh    x25, 8(x22)              # sign-extended half
        lhu   x26, 8(x22)              # zero-extended half
        lw    x27, 4(x22)
# --- branches: x28 ends up 0xFFF if all 12 behave
        li    x28, 0
        BR_T  beq,  x1, x1
        BR_N  beq,  x1, x7
        BR_T  bne,  x1, x7
        BR_N  bne,  x1, x1
        BR_T  blt,  x3, x7             # -5 < 0x5A5 signed
        BR_N  blt,  x7, x3
        BR_T  bge,  x7, x3
        BR_N  bge,  x3, x7
        BR_T  bltu, x7, x3             # 0x5A5 < 0xFFFFFFFB unsigned
        BR_N  bltu, x3, x7
        BR_T  bgeu, x3, x7
        BR_N  bgeu, x7, x3
# --- jumps (a wrong path clears x28)
        jal   x29, 1f                  # x29 = link
        addi  x28, x0, 0               # must be skipped
1:      auipc x30, 0
        jalr  x30, 12(x30)             # x30 = link, jumps over next instr
        addi  x28, x0, 0               # must be skipped
# --- hazards: forwarding + load-use, x31 = 11
        addi  x31, x0, 1
        add   x31, x31, x31
        add   x31, x31, x31
        add   x31, x31, x31            # 8
        sw    x31, 12(x22)             # mem[12] = 8
        lw    x31, 12(x22)
        addi  x31, x31, 3              # load-use -> 11
# --- x0 must stay zero
        addi  x0, x0, 5
done:   j     done
