# RISCIT

A from-scratch rewrite of the team's RISC-V CPU in Verilog, and the planned successor to [YARC](https://github.com/Yet-Another-RISC-V-Organisation/YARC).

> 🚧 **Early development.** The building blocks of a single-cycle RV32I datapath and a self-checking testbench are in place. The top-level CPU (`cpu.v`) has not been written yet. For a working core, see YARC for now.

---

## Goals

- A clean, modular **RV32I** implementation, with consistent naming (`_i` / `_o` port suffixes) and shared definitions in a single header
- Extensions added on top of the base ISA as separate modules, starting with **M** (multiply/divide)
- A better debugging workflow: instructions decoded into readable mnemonics directly in the GTKWave waveform

## Repository layout

```
src/
├── Makefile
├── design/
│   ├── base_isa/
│   │   ├── definitions.vh         # opcodes, funct3/funct7, ALU op and branch-type macros
│   │   ├── PC.v                   # program counter
│   │   ├── controlUnit.v          # main control unit (incl. branch type and PC source select)
│   │   ├── immediateGenerator.v   # immediate generation for all formats
│   │   ├── registerFile.v         # 32 × 32-bit register file
│   │   ├── ALU.v                  # parameterised integer ALU
│   │   ├── MUX.v                  # 2:1 mux (in progress)
│   │   └── memory.v               # byte-addressed memory, sync write / async read
│   └── for_later/
│       └── M_ext/multipier.v      # start of the M-extension multiplier
├── tb/
│   ├── rv32itb.v                  # self-checking RV32I testbench
│   ├── rv32i_simple.S             # test program (source)
│   └── rv32i_simple_bytes.hex     # test program, assembled (one byte per line)
└── waves/
    ├── waveform.gtkw              # saved GTKWave layout
    └── instruction_decode.c       # GTKWave translate-filter process: raw instruction → mnemonic
```

## Module status

| Module | Status |
|---|---|
| `definitions.vh` | ✅ Opcodes, funct fields, ALU ops, branch types |
| `ALU.v` | ✅ ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU |
| `controlUnit.v` | ✅ Control signals, branch type and PC-source select |
| `immediateGenerator.v` | ✅ |
| `registerFile.v` | ✅ |
| `memory.v` | ✅ |
| `PC.v` | ✅ |
| `MUX.v` | 🚧 Being implemented |
| `cpu.v` | ⬜ Not started |
| Testbench (`tb/rv32itb.v`) | ✅ Written, waiting on `cpu.v` |
| M extension | 🧪 Early multiplier draft in `for_later/` |

## Building

### Requirements

- [Icarus Verilog](https://steveicarus.github.io/iverilog/)
- [GTKWave](https://gtkwave.sourceforge.net/)
- `gcc`, to build the waveform decoder

### Running

Run these from `src/`:

```sh
mkdir -p bin   # the bin/ directory is git-ignored, so create it on a fresh clone
make           # builds the decoder, compiles design/base_isa/*.v, simulates, opens GTKWave
make clean
```

Until `cpu.v` exists, `make` only compiles the individual modules. It does not run a meaningful simulation yet. Once `cpu.v` is in, `tb/rv32itb.v` also needs adding to `SRCS` in the Makefile.

## Testing

`tb/rv32itb.v` is a self-checking testbench. It loads `tb/rv32i_simple_bytes.hex` into instruction memory, takes the CPU out of reset, and runs until the PC reaches the program's final `done: j done` loop at `0x15C`. It then compares the final register and data-memory state with the expected values and prints `ALL TESTS PASSED`, or one `FAIL` line per mismatch followed by the number of failed checks. If the PC never reaches `0x15C`, the simulation stops with a timeout message.

The test program, `tb/rv32i_simple.S`, covers the whole RV32I base ISA except `ecall`, `ebreak` and `fence`:

| Section | What it checks |
|---|---|
| U-type and immediate ALU | `lui`, `auipc`, `addi` (negative immediate), `slti`, `sltiu`, `xori`, `ori`, `andi`, `slli`, `srli`, `srai` |
| Register ALU | `add`, `sub`, `sll`, `slt`, `sltu`, `xor`, `srl`, `sra`, `or`, `and` |
| Loads and stores | `sw`, `sh`, `sb` (including `sh` and `sb` into the same word), then `lb`, `lbu`, `lh`, `lhu`, `lw` for sign and zero extension |
| Branches | Each of the 6 branches is run once where it should be taken and once where it should not. Each correct outcome shifts a 1 into `x28`, so `x28 = 0xFFF` means all 12 passed, and any 0 bit shows which one failed. |
| Jumps | `jal` and `jalr`, including their link registers. If either jump lands on the wrong path, `x28` is cleared. |
| Hazards | A chain of dependent `add`s, then a store, a load and an immediate use (`x31 = 11`). On the current single-cycle design these instructions can't conflict, so the section only checks normal execution. Once there is a pipeline, it will test forwarding and load-use stalls. |
| `x0` | Writes to `x0`, which must stay zero |

The program assumes instruction memory starts at `0x0` and data memory at `0x2000` (`DMEM_BASE` in the `.S` file). The testbench reads data memory as a byte offset from that base.

The testbench refers to signals inside the CPU by name. `cpu.v` must therefore have the ports `clk` and `reset` (active high), the instances `imem`, `dmem` and `rf`, and a `pc` signal.

To write a new test, assemble it at address `0x0`, export it as one byte per line in little-endian order, and update the expected values and the final PC in `rv32itb.v`.

## Waveform instruction decoding

`waves/instruction_decode.c` is a GTKWave **translate filter process**. GTKWave pipes raw instruction values into it, and it prints the decoded assembly back (for example, `add x5, x6, x7`), so instruction signals show up as readable mnemonics in the waveform. R-format decoding is in place (still a bit buggy). Other formats are being added, though `ecall`/`ebreak` are not decoded yet.

To use it on a signal in GTKWave: right-click the signal → **Data Format → Translate Filter Process → Enable and Select**, then choose `bin/instruction_decode`. The saved layout in `waves/waveform.gtkw` can store this setting.

## Roadmap

- [ ] Finish `MUX.v`
- [ ] Write `cpu.v`
- [x] Write a self-checking RV32I testbench
- [ ] Wire the testbench into the Makefile and the GTKWave layout
- [ ] Extend the decoder to every format, and add translate filters for other signals
- [ ] M extension
- [ ] Reach feature parity with YARC (pipelining, forwarding and hazards, branch prediction, FPU), then replace it

## Team

Developed by the Yet Another RISC-V Organisation.
