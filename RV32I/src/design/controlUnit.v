`include "definitions.vh"

module controlUnit (
	input [6:0] opcode_i,
    input [2:0]	funct3_i,
	input [6:0]	funct7_i,
    
	// Control signals
    output reg 			reg_write_o,		// Enable writing to the register file
    output reg 			mem_write_o,		// Enable writing to memory
    output reg 			mem_read_o,			// Enable reading from memory
    output reg 			ALU_src1_o,			// Select the second ALU operand (0 for rs2, 1 for immediate)
    output reg 			ALU_src2_o,			// Select the first ALU operand (0 for rs1, 1 for PC -- used by AUIPC)
	output reg [3:0] 	ALU_control_o,		// Select the ALU operation
    output reg		 	result_src_o,  		// Select the source of the CPU's result (at write back)
    output reg 			branch_o,			// Enable branching (this is used with the zero flag from the ALU)
    output reg [1:0]	branch_type_o,		// Select between beq / bne / (blt,bge,bltu,bgeu) with 0 / 1 / 2 
	output reg 			jump_o,				// Enable jumping (Either to an immediate address or to a register address)
	output reg			PC_src_o			// Select next address for PC (either PC+4 or branch_or_jump_target)
);
    always @(*) begin
		reg_write_o 	= 1'b0;
		mem_write_o 	= 1'b0;
		mem_read_o		= 1'b0;
		ALU_src1_o		= 1'b0;
		ALU_src2_o		= 1'b0;
		ALU_control_o	= `ALU_ADD;
		result_src_o	= 1'b0;
		branch_o		= 1'b0;
		branch_type_o	= 1'b0;
		jump_o			= 1'b0;
		PC_src_o		= 1'b0;

        case (opcode_i)
            `R_FORMAT: begin       // R-type instructions
				reg_write_o = 1'b1; 

				case ({funct3_i, funct7_i})
					{`ADD_FUNCT3, `ADD_FUNCT7}:		ALU_control_o = `ALU_ADD;
					{`SUB_FUNCT3, `SUB_FUNCT7}:		ALU_control_o = `ALU_SUB;
					{`XOR_FUNCT3, `XOR_FUNCT7}:		ALU_control_o = `ALU_XOR;
					{`OR_FUNCT3, `OR_FUNCT7}:		ALU_control_o = `ALU_OR;
					{`AND_FUNCT3, `AND_FUNCT7}:		ALU_control_o = `ALU_AND;
					{`SLL_FUNCT3, `SLL_FUNCT7}:		ALU_control_o = `ALU_SLL;
					{`SRL_FUNCT3, `SRL_FUNCT7}:		ALU_control_o = `ALU_SRL;
					{`SRA_FUNCT3, `SRA_FUNCT7}:		ALU_control_o = `ALU_SRA;
					{`SLT_FUNCT3, `SLT_FUNCT7}:		ALU_control_o = `ALU_SLT;
					{`SLTU_FUNCT3, `SLTU_FUNCT7}:	ALU_control_o = `ALU_SLTU;
					default:						ALU_control_o = `ALU_ADD;
				endcase
			end

            `I_FORMAT_ALU: begin       // I-type instructions (e.g., immediate arithmetic)
				reg_write_o = 1'b1;
				ALU_src2_o	= 1'b1;

				case (funct3_i)
					`ADDI_FUNCT3:				ALU_control_o = `ALU_ADD;
					`XORI_FUNCT3:				ALU_control_o = `ALU_XOR;
					`ORI_FUNCT3:				ALU_control_o = `ALU_OR;
					`ANDI_FUNCT3:				ALU_control_o = `ALU_AND;
					`SLLI_FUNCT3:				ALU_control_o = `ALU_SLL;

					`SRLI_FUNCT3, `SRAI_FUNCT3: begin
						case (funct7_i)
							`SRLI_FUNCT7:		ALU_control_o = `ALU_SRL;
							`SRAI_FUNCT7:		ALU_control_o = `ALU_SRA;
							default:			ALU_control_o = `ALU_ADD;
						endcase
					end

					`SLTI_FUNCT3:				ALU_control_o = `ALU_SLT;
					`SLTIU_FUNCT3:				ALU_control_o = `ALU_SLTU;
					default:					ALU_control_o = `ALU_ADD;
				endcase
            end
            
			`I_FORMAT_LOADS: begin			// Load instructions (e.g., lw)
				reg_write_o 	= 1'b1;
				mem_read_o		= 1'b1;
				ALU_src2_o		= 1'b1;
				ALU_control_o	= `ALU_ADD;
				result_src_o	= 1'b1;
			end

			`I_FORMAT_JALR: begin			// jalr instructions
				reg_write_o		= 1'b1;  
				ALU_src2_o		= 1'b1;
				jump_o			= 1'b1; 
				ALU_control_o	= `ALU_ADD;
				PC_src_o		= 1'b1;
			end

			`I_FORMAT_ENV: begin
				// IDFK YET (defaults to NOP ig)
			end

            `S_FORMAT: begin				// store instructions (e.g., sw)
				mem_write_o		= 1'b1;
				ALU_src2_o		= 1'b1;  
				ALU_control_o	= `ALU_ADD;
			end

            `SB_FORMAT: begin				// branch instructions (e.g., beq)
				ALU_control_o	= `ALU_SUB;
				branch_o		= 1'b1;
				PC_src_o		= 1'b1;

				case (funct3_i)
					`BEQ_FUNCT3:	branch_type_o = `BRANCH_EQ;
					`BNE_FUNCT3:	branch_type_o = `BRANCH_NEQ;
					// HANDLE THESE BELOW COMPARISONS
					`BLT_FUNCT3:	branch_type_o = `BRANCH_SIGN;
					`BGE_FUNCT3:	branch_type_o = `BRANCH_SIGN;
					`BLTU_FUNCT3:	branch_type_o = `BRANCH_SIGN;
					`BGEU_FUNCT3:	branch_type_o = `BRANCH_SIGN;
					default:		branch_type_o = `BRANCH_EQ;
				endcase  
			end

			`U_FORMAT_LUI: begin			// LUI instructions
				reg_write_o		= 1'b1;
				ALU_src2_o		= 1'b1;
				ALU_control_o	= `ALU_ADD;
			end

            `U_FORMAT_AUIPC: begin			// AUIPC instruction
				reg_write_o		= 1'b1;
				ALU_src1_o		= 1'b1;
				ALU_src2_o		= 1'b1;    
				ALU_control_o	= `ALU_ADD;
			end

            `UJ_FORMAT: begin				// jump instructions (e.g., jal)
				reg_write_o		= 1'b1;
				jump_o			= 1'b1;
				ALU_src2_o		= 1'b1;
				ALU_control_o	= `ALU_ADD;
				PC_src_o		= 1'b1;
				branch_o        = 1'b1;
			end

            default: begin              // This should NOT happen
				reg_write_o 	= 1'b0;
				mem_write_o 	= 1'b0;
				mem_read_o		= 1'b0;
				ALU_src1_o		= 1'b0;
				ALU_src2_o		= 1'b0;
				ALU_control_o	= `ALU_ADD;
				result_src_o	= 1'b0;
				branch_o		= 1'b0;
				branch_type_o	= 1'b0;
				jump_o			= 1'b0;
				PC_src_o		= 1'b0;
			end
        endcase
    end
endmodule
