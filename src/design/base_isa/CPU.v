module CPU(input clock, reset);

wire [31:0] PC;

// PC Module instantiation
PC PC_inst( 
    .clock(clock), .reset(reset), .PC_src_i(pc_src),
    .PC_i(PC), .PC_target_i(PC_target), 
    .PC_next_o(PC)
);

wire [31:0] instruction;

// Instraction memory instantiation
memory #(parameter Size = 512) instraction_memory_inst(
    .clock_i(clock), .address_i(PC), .write_data_i(32'b0), 
    .funct3_i(3'h2), .mem_write_i(0), .mem_read_i(1), 
    .read_data_o(instruction)
);

wire reg_write, mem_write, mem_read;
wire ALU_src1, ALU_src2, ALU_control;
wire branch, branch_type, jump, pc_src;
wire result_src;

// Control Unit instantiation
controlUnit controlUnit_inst(
    .opcode_i(instruction[6:0]),
    .funct3_i(instruction[14:12]),
	.funct7_i(instruction[31:25]),

    .reg_write_o(reg_write),
    .mem_write_o(mem_write),
    .mem_read_o(mem_read),
    .ALU_src1_o(ALU_src1),
    .ALU_src2_o(ALU_src2),
    .ALU_control_o(ALU_control),
    .result_src_o(result_src),
    .branch_o(branch),
    .branch_type_o(branch_type),
	.jump_o(jump),
	.pc_src_o(pc_src)
);

wire [31:0] result;
wire [31:0] rd1, rd2; // RegFile Data Outputs

// Register File instantiation
registerFile registerFile_inst(
	.clock_i(clock), .reset_i(reset), 
    .address_read1_i(instruction[24:20]), 
    .address_read2_i(instruction[19:15]), 
    .address_write_i(instruction[11:7]), 
    .write_data_i(result), 
    .write_en_i(reg_write), 
    .data1_o(rd1_o), .data2_o(rd2_o)
);

wire [31:0] immediate;

// Immediate Generator instantiation
immediateGenerator imm_inst(
    .instr_i(instruction), 
    .imm_o(immediate)
);

// ALU sources
wire src1 = ALU_src1 ? rd1 : PC;
wire src2 = ALU_src2 ? rd2 : immediate;

wire [31:0] ALU_result;
wire zero;

// ALU instantiation
ALU #(parameter BitLen = 32) ALU_inst(
    .value1_i(src1), 
    .value2_i(src2),
    .alu_op_i(ALU_control),
    .out_o(ALU_result),
    .zero_o(zero)
);

wire [31:0] PC_branch = immediate + PC;
wire [31:0] PC_target = branch ? PC_branch : ALU_result;

wire [31:0] read_data;

// Data memory instantiation
memory #(parameter Size = 512) instraction_memory_inst(
    .clock_i(clock), .address_i(ALU_result), .write_data_i(rd2), 
    .funct3_i(instruction[14:12]), .mem_write_i(mem_write), .mem_read_i(mem_read), 
    .read_data_o(read_data)
);

wire [31:0] result = result_src ? read_data : ALU_result;

endmodule
