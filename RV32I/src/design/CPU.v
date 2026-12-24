module CPU(
	input clock,
	input reset
);

	// =============
	// == OUTPUTS ==
	// =============

	// PC Outputs
	wire [31:0] PC;

	// Instruction Memory Outputs
	wire [31:0] instruction;

	// Control Unit Outputs
	wire reg_write, mem_write, mem_read;
	wire ALU_src1, ALU_src2;
	wire [3:0] ALU_control;
	wire branch, branch_type, jump, pc_src;
	wire result_src;

	// Reg File Outputs
	wire [31:0] rd1, rd2; // RegFile Data Outputs

	// Immediate Output
	wire [31:0] immediate;

	// ALU Outputs
	wire [31:0] ALU_result;
	wire zero;

	// Data Memory Output
	wire [31:0] read_data;

	// ===============
	// == MUX/ADDER ==
	// ===============

	// ALU sources
	wire is_lui = (instruction[6:0] == `U_FORMAT_LUI); //Rose: LUI needs 0 on inA, not x0, it doesn't contain x0, check this logic out and tell me if u like it.
	wire [31:0] inA = is_lui ? 32'b0 : (ALU_src1 ? PC : rd1); //Rose: backwards, switched from wire [31:0] inA = ALU_inA ? rd1 : PC;, same for next line 
	wire [31:0] inB = ALU_src2 ? immediate : rd2; //changed ALU input names
	// PC target calculation
	wire [31:0] PC_branch = immediate + PC; //Rose: FIXED: `UJ_FORMAT instructions now just set branch to 1.
	wire [31:0] PC_target = branch ? PC_branch : ALU_result;

	// Write Back result
	wire [31:0] result = jump ? (PC + 32'd4) : (result_src ? read_data : ALU_result); //Rose: jal was broken

	// ===========================
	// == Module Instantiations ==
	// ===========================

	// PC Module instantiation
	PC PC_inst (
		.clock_i(clock), .reset_i(reset), .PC_src_i(pc_src),
		.PC_i(PC), .PC_target_i(PC_target), 
		.PC_next_o(PC)
	);

	// Instraction memory instantiation
	memory instraction_memory_inst (
		.clock_i(clock), .address_i(PC), .write_data_i(32'b0), 
		.funct3_i(3'h2), .mem_write_i(1'b0), .mem_read_i(1'b1),
		.read_data_o(instruction)
	);

	// Control Unit instantiation
	controlUnit controlUnit_inst (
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
		.PC_src_o(pc_src)
	);

	// Register File instantiation
	registerFile registerFile_inst (
		.clock_i(clock), .reset_i(reset), 
		.ra1_i(instruction[19:15]), 
		.ra2_i(instruction[24:20]), //Rose: Regfile inputs were inverted....
		.wa_i(instruction[11:7]), 
		.write_data_i(result), 
		.write_en_i(reg_write), 
		.rd1_i(rd1), .rd2_i(rd2)
	);

	// Immediate Generator instantiation
	immediateGenerator imm_inst (
		.instr_i(instruction), 
		.imm_o(immediate)
	);

	// ALU instantiation
	ALU ALU_inst (
		.inA_i(inA), 
		.inB_i(inB),
		.alu_op_i(ALU_control),
		.out_o(ALU_result),
		.zero_o(zero)
	);

	// Data memory instantiation
	memory data_memory_inst (
		.clock_i(clock), .address_i(ALU_result), .write_data_i(rd2), 
		.funct3_i(instruction[14:12]), .mem_write_i(mem_write), .mem_read_i(mem_read), 
		.read_data_o(read_data)
	);
endmodule
