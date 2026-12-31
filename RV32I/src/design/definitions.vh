// Instruction opcodes
	`define R_FORMAT			7'b0110011
    `define I_FORMAT_ALU		7'b0010011
    `define I_FORMAT_LOADS		7'b0000011
    `define I_FORMAT_JALR		7'b1100111
	`define I_FORMAT_ENV		7'b1110011
    `define S_FORMAT			7'b0100011
    `define SB_FORMAT			7'b1100011
    `define U_FORMAT_LUI		7'b0110111
	`define U_FORMAT_AUIPC		7'b0010111
    `define UJ_FORMAT			7'b1101111

// Instruction funct3/funct7
	// "R" format
		`define ADD_FUNCT3			3'h0
		`define SUB_FUNCT3			3'h0
		`define XOR_FUNCT3			3'h4
		`define OR_FUNCT3			3'h6
		`define AND_FUNCT3			3'h7
		`define SLL_FUNCT3			3'h1
		`define SRL_FUNCT3			3'h5	
		`define SRA_FUNCT3			3'h5
		`define SLT_FUNCT3			3'h2
		`define SLTU_FUNCT3			3'h3

		`define ADD_FUNCT7			7'h0
		`define SUB_FUNCT7			7'h20
		`define XOR_FUNCT7			7'h0
		`define OR_FUNCT7			7'h0
		`define AND_FUNCT7			7'h0
		`define SLL_FUNCT7			7'h0
		`define SRL_FUNCT7			7'h0	
		`define SRA_FUNCT7			7'h20
		`define SLT_FUNCT7			7'h0
		`define SLTU_FUNCT7			7'h0

	// "I" format
		// "I" format (ALU)
		`define ADDI_FUNCT3			3'h0
		`define XORI_FUNCT3			3'h4
		`define ORI_FUNCT3			3'h6
		`define ANDI_FUNCT3			3'h7
		`define SLLI_FUNCT3			3'h1
		`define SRLI_FUNCT3			3'h5
		`define SRAI_FUNCT3			3'h5
		`define SLTI_FUNCT3			3'h2
		`define SLTIU_FUNCT3		3'h3

		`define SRLI_FUNCT7			7'h0
		`define SRAI_FUNCT7			7'h20
		
		// "I" format (loads)
		`define LB_FUNCT3			3'h0
		`define LH_FUNCT3			3'h1
		`define LW_FUNCT3			3'h2
		`define LBU_FUNCT3			3'h4
		`define LHU_FUNCT3			3'h5

		// "I" format (jalr)
		`define JALR_FUNCT3			3'h0

		// "I" format (envinronment)
		`define ECALL_FUNCT3		3'h0
		`define EBREAK_FUNCT3		3'h0

	// "S" format
		`define SB_FUNCT3			3'h0
		`define SH_FUNCT3			3'h1
		`define SW_FUNCT3			3'h2

	// "SB" format
		`define BEQ_FUNCT3			3'h0
		`define BNE_FUNCT3			3'h1
		`define BLT_FUNCT3			3'h4
		`define BGE_FUNCT3			3'h5
		`define BLTU_FUNCT3			3'h6
		`define BGEU_FUNCT3			3'h7

// ALU control
	`define ALU_ADD 	4'b0000
	`define ALU_SUB		4'b0001
	`define ALU_AND 	4'b0010
	`define ALU_OR		4'b0011
	`define ALU_XOR		4'b0100
	`define ALU_SLL		4'b0111
	`define ALU_SRL 	4'b1000
	`define ALU_SRA		4'b1001
	`define ALU_SLT		4'b0101
	`define ALU_SLTU	4'b0110

// Branch types
	`define BRANCH_EQ	2'b00	// beq
	`define BRANCH_NEQ	2'b01	// bne
	`define BRANCH_SIGN	2'b10	// blt, bge, bltu, bgeu