/*
This will be the main tb for RISCIT's RV32I version.
Awaiting tasks for this to be tested on our code:
    CPU.v
*/
`define period_ns 10
`define TIMEOUT_CYCLES 2000   // program needs ~90 cycles single-cycle
`define TRACE                 // comment out to silence the per-cycle PC trace
`timescale 1ns/1ps
module rv32itb();

    reg clk=0, reset=1; //assuming active high

    integer errors = 0;
    integer cycles;
    reg [31:0] prev_pc;

    // Byte offset of DMEM_BASE (0x2000 in the .S) inside data_memory_inst.memory.
    // 0      -> data memory ignores the upper address bits (memory[0] = address 0x2000)
    // 'h2000 -> data memory is indexed by the full address (array must be > 0x2010 bytes)
    localparam DMEM_OFF = 0;

    CPU dut(.clock(clk), .reset(reset)); //fix the naming later, if we change anything...

    initial begin //dumpfile
        $dumpfile("dump.vcd");
        $dumpvars;
    end
    // Icarus only dumps array words with constant indexes, so use a generate loop
    genvar g;
    generate
        for (g = 0; g < 32; g = g + 1) begin : dump_regs
            initial $dumpvars(0, rv32itb.dut.registerFile_inst.regs[g]);
        end
        for (g = 0; g < 16; g = g + 1) begin : dump_dmem
            initial $dumpvars(0, rv32itb.dut.data_memory_inst.memory[g]);
        end
    endgenerate

    initial begin //memory loading, no data_memory_inst
        $readmemh("tb/rv32i_simple_bytes.hex", dut.instraction_memory_inst.memory);
        //$readmemh("build/data_memory_inst.hex", dut.data_memory_inst.memory);
    end

//tasks so we don't write a million lines to check mem/reg values
task check_reg(input integer r, input [31:0] exp);
    begin
        if (dut.registerFile_inst.regs[r] !== exp) begin
            $display("FAIL x%0d = %h, expected %h", r, dut.registerFile_inst.regs[r], exp);
            errors = errors + 1;
        end
    end
endtask

task check_mem(input [31:0] addr, input [31:0] exp);   // addr = byte offset from DMEM_BASE
    reg [31:0] got;
    begin
        got = {dut.data_memory_inst.memory[DMEM_OFF+addr+3], dut.data_memory_inst.memory[DMEM_OFF+addr+2], //little endian word
               dut.data_memory_inst.memory[DMEM_OFF+addr+1], dut.data_memory_inst.memory[DMEM_OFF+addr]};
        if (got !== exp) begin
            $display("FAIL mem[+%0h] = %h, expected %h", addr, got, exp);
            errors = errors + 1;
        end
    end
endtask

//clock
initial forever #(`period_ns/2) clk=~clk;

`ifdef TRACE
//per-cycle trace: PC and the instruction fetched there
always @(posedge clk)
    if (!reset)
        $display("%0t PC=%h instr=%h", $time, dut.PC,
            dut.instruction);
`endif

initial begin
    #100 reset=0;
    // run until the PC reaches `done`, or give up after TIMEOUT_CYCLES
    // either way, the checks below still run so you see something
    // also stops early if the PC stops moving somewhere other than `done`
    cycles = 0;
    prev_pc = 32'hFFFFFFFF;
    while (dut.PC !== 32'h0000015C && dut.PC !== prev_pc && cycles < `TIMEOUT_CYCLES) begin
        prev_pc = dut.PC;
        @(posedge clk); #1;
        cycles = cycles + 1;
    end
    @(negedge clk); //wait for half a cycle
    if (dut.PC === 32'h0000015C)
        $display("Reached done (0x15C) after %0d cycles", cycles);
    else if (dut.PC === prev_pc)
        $display("STUCK: PC stays at %h (instr %h) after %0d cycles", dut.PC, dut.instruction, cycles);
    else
        $display("TIMEOUT: PC never reached 0x15C after %0d cycles, PC = %h", cycles, dut.PC);

    check_reg( 1, 32'h12345000);  // lui
    check_reg( 2, 32'h00000004);  // auipc
    check_reg( 3, 32'hFFFFFFFB);  // addi negative imm
    check_reg( 4, 32'h00000001);  // slti
    check_reg( 5, 32'h00000000);  // sltiu
    check_reg( 6, 32'h00000004);  // xori
    check_reg( 7, 32'h000005A5);  // ori
    check_reg( 8, 32'h000000A0);  // andi
    check_reg( 9, 32'h5A500000);  // slli
    check_reg(10, 32'h0000000F);  // srli
    check_reg(11, 32'hFFFFFFFD);  // srai
    check_reg(12, 32'h123455A5);  // add
    check_reg(13, 32'hEDCBB5A5);  // sub
    check_reg(14, 32'h00005A50);  // sll
    check_reg(15, 32'h00000001);  // slt
    check_reg(16, 32'h00000000);  // sltu
    check_reg(17, 32'h123455A5);  // xor
    check_reg(18, 32'h0FFFFFFF);  // srl
    check_reg(19, 32'hFFFFFFFF);  // sra
    check_reg(20, 32'h123455A5);  // or
    check_reg(21, 32'h12345000);  // and
    check_reg(22, 32'h00002000);  // li (lui+addi) - DMEM_BASE
    check_reg(23, 32'hFFFFFFFB);  // lb
    check_reg(24, 32'h000000FB);  // lbu
    check_reg(25, 32'hFFFFFFFB);  // lh
    check_reg(26, 32'h0000FFFB);  // lhu
    check_reg(27, 32'h00FB05A5);  // lw (after sh + sb)
    check_reg(28, 32'h00000FFF);  // branches: one bit per test
    check_reg(29, 32'h0000012C);  // jal link
    check_reg(30, 32'h00000138);  // jalr link
    check_reg(31, 32'h0000000B);  // forwarding + load-use
    if (dut.registerFile_inst.regs[0] !== 32'h0) begin
        $display("FAIL x0 was written"); errors = errors + 1;
    end

    check_mem(32'h0, 32'h12345000);  // sw
    check_mem(32'h4, 32'h00FB05A5);  // sh + sb into same word
    check_mem(32'h8, 32'h0000FFFB);  // sh
    check_mem(32'hC, 32'h00000008);  // sw

    if (errors == 0) $display("ALL TESTS PASSED");
    else             $display("%0d CHECKS FAILED", errors);
    $finish;
end

endmodule