#include <stdio.h>
#include <stdlib.h>

// "R" format instructions 
#define R_FORMAT	 	51

	#define ADD_FUNCT3	0
	#define SUB_FUNCT3	0
	#define XOR_FUNCT3	4
	#define OR_FUNCT3	6
	#define AND_FUNCT3	7
	#define SLL_FUNCT3	1
	#define SRL_FUNCT3	5
	#define SRA_FUNCT3	5
	#define SLT_FUNCT3	2
	#define SLTU_FUNCT3	3

	#define ADD_FUNCT7	0
	#define SUB_FUNCT7	32
	#define XOR_FUNCT7	0
	#define OR_FUNCT7	0
	#define AND_FUNCT7	0
	#define SLL_FUNCT7	0
	#define SRL_FUNCT7	0
	#define SRA_FUNCT7	32
	#define SLT_FUNCT7	0
	#define SLTU_FUNCT7	0

// "I" format instructions
#define I_FORMAT_ALU		19

	#define ADDI_FUNCT3		0
	#define XORI_FUNCT3		4
	#define ORI_FUNCT3		6
	#define ANDI_FUNCT3		7
	#define SLLI_FUNCT3		1
	#define SRLI_FUNCT3		5
	#define SRAI_FUNCT3		5
	#define SLTI_FUNCT3		2
	#define SLTUI_FUNCT3	3

#define I_FORMAT_LOADS	3

	#define LB_FUNCT3	0
	#define LH_FUNCT3	1
	#define LW_FUNCT3	2
	#define	LBU_FUNCT3	4
	#define LHU_FUNCT3	5

#define I_FORMAT_JALR	103

	#define JALR_FUNCT3	0

#define I_FORMAT_ENV		115		// ecall / ebreak

	#define ECALL_FUNCT3	0
	#define EBREAK_FUNCT3	0

// "S" format instructions
#define S_FORMAT		35			// stores

	#define SB_FUNCT3	0
	#define SH_FUNCT3	1
	#define SW_FUNCT3	2

// "SB" format instructions
#define SB_FORMAT		99			// branches

	#define BEQ_FUNCT3	0
	#define BNE_FUNCT3	1
	#define BLT_FUNCT3	4
	#define BGE_FUNCT3	5
	#define BLTU_FUNCT3	6
	#define BGEU_FUNCT3	7

// "U" format instructions
#define U_FORMAT_LUI	55			// lui
#define U_FORMAT_AUIPC	23			// auipc

// "UJ" format instructions
#define UJ_FORMAT		111			// jal

///////////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////////

int main(int argc, char **argv)
{
	
	while(!feof(stdin)) {
		char buf[1025];
		buf[0] = 0;
		fscanf(stdin, "%s", buf);
		
		if(buf[0]) {			
			char *endptr;
			int instruction_bin = strtol(buf, &endptr, 2);
			
			unsigned int opcode = instruction_bin & 0x7F;
			unsigned int rd 	= (instruction_bin & 0xF80) 		>> 7;
			unsigned int funct3 = (instruction_bin & 0x7000) 		>> 12;
			unsigned int rs1	= (instruction_bin & 0x7C000) 		>> 15;
			unsigned int rs2	= (instruction_bin & 0x1F00000) 	>> 20;
			unsigned int funct7 = (instruction_bin & 0xFE000000)	>> 25;

			switch (opcode) {
				case R_FORMAT:
					if ((funct3 == ADD_FUNCT3) && (funct7 == ADD_FUNCT7)) {
						printf("add x%u, x%u, x%u", rd, rs1, rs2);
					} else if ((funct3 == SUB_FUNCT3) && (funct7 == SUB_FUNCT7)) {
						printf("sub x%u, x%u, x%u", rd, rs1, rs2);
					} else if ((funct3 == XOR_FUNCT3) && (funct7 == XOR_FUNCT7)) {
						printf("xor x%u, x%u, x%u", rd, rs1, rs2);
					} else if ((funct3 == OR_FUNCT3) && (funct7 == OR_FUNCT7)) {
						printf("or x%u, x%u, x%u", rd, rs1, rs2);
					} else if ((funct3 == AND_FUNCT3) && (funct7 == AND_FUNCT7)) {
						printf("and x%u, x%u, x%u", rd, rs1, rs2);
					} else if ((funct3 == SLL_FUNCT3) && (funct7 == SLL_FUNCT7)) {
						printf("sll x%u, x%u, x%u", rd, rs1, rs2);
					} else if ((funct3 == SRL_FUNCT3) && (funct7 == SRL_FUNCT7)) {
						printf("srl x%u, x%u, x%u", rd, rs1, rs2);
					} else if ((funct3 == SRA_FUNCT3) && (funct7 == SRA_FUNCT7)) {
						printf("sra x%u, x%u, x%u", rd, rs1, rs2);
					} else if ((funct3 == SLT_FUNCT3) && (funct7 == SLT_FUNCT7)) {
						printf("slt x%u, x%u, x%u", rd, rs1, rs2);
					} else if ((funct3 == SLTU_FUNCT3) && (funct7 == SLTU_FUNCT7)) {
						printf("sltu x%u, x%u, x%u", rd, rs1, rs2);
					}
					fflush(stdout);
				break;
				
				case I_FORMAT_ALU:
					int immediate = (instruction_bin & 0xFFF00000) >> 20;
					if (immediate >= 0x800) { immediate = immediate - 0x1000; }

					if (funct3 == ADDI_FUNCT3) {
						printf("addi x%u, x%u, %d", rd, rs1, immediate);
					} else if (funct3 == XORI_FUNCT3) {
						printf("xori x%u, x%u, %d", rd, rs1, immediate);
					} else if (funct3 == ORI_FUNCT3) {
						printf("ori x%u, x%u, %d", rd, rs1, immediate);
					} else if (funct3 == ANDI_FUNCT3) {
						printf("andi x%u, x%u, %d", rd, rs1, immediate);
					} else if (funct3 == SLLI_FUNCT3) {
						printf("slli x%u, x%u, %d", rd, rs1, immediate);
					} else if (funct3 == SRLI_FUNCT3) {
						printf("srli x%u, x%u, %d", rd, rs1, immediate);
					} else if (funct3 == SRAI_FUNCT3) {
						printf("srai x%u, x%u, %d", rd, rs1, immediate);
					} else if (funct3 == SLTI_FUNCT3) {
						printf("slti x%u, x%u, %d", rd, rs1, immediate);
					} else if (funct3 == SLTUI_FUNCT3) {
						printf("sltiu x%u, x%u, %d", rd, rs1, immediate);
					}
					fflush(stdout);
				break;

				case I_FORMAT_LOADS:
					immediate = (instruction_bin & 0xFFF00000) >> 20;
					if (immediate >= 0x800) { immediate = immediate - 0x1000; }

					if (funct3 == LB_FUNCT3) {
						printf("lb x%u, %d(x%u)", rd, immediate, rs1);
					} else if (funct3 == LH_FUNCT3) {
						printf("lh x%u, %d(x%u)", rd, immediate, rs1);
					} else if (funct3 == LW_FUNCT3) {
						printf("lw x%u, %d(x%u)", rd, immediate, rs1);
					} else if (funct3 == LBU_FUNCT3) {
						printf("lbu x%u, %d(x%u)", rd, immediate, rs1);
					} else if (funct3 == LHU_FUNCT3) {
						printf("lhu x%u, %d(x%u)", rd, immediate, rs1);
					}
					fflush(stdout);
				break;

				case I_FORMAT_JALR:
					immediate = (instruction_bin & 0xFFF00000) >> 20;
					if (immediate >= 0x800) { immediate = immediate - 0x1000; }

					if (funct3 == JALR_FUNCT3) {
						printf("jalr x%u, %d(x%u)", rd, immediate, rs1);
					}
					fflush(stdout);
				break;

				case I_FORMAT_ENV:
					printf("I_FORMAT_ENV");
					fflush(stdout);
				break;

				case S_FORMAT:
					int imm_11_5	= (instruction_bin & 0xFE000000) >> 20;
					int imm_4_0		= (instruction_bin & 0xF80) >> 7;
					immediate 		= imm_11_5 | imm_4_0;
					if (immediate >= 0x800) { immediate = immediate - 0x1000; }
					
					if (funct3 == SB_FUNCT3) {
						printf("sb x%u, %d(x%u)", rs2, immediate, rs1);
					} else if (funct3 == SH_FUNCT3) {
						printf("sh x%u, %d(x%u)", rs2, immediate, rs1);
					} else if (funct3 == SW_FUNCT3) {
						printf("sw x%u, %d(x%u)", rs2, immediate, rs1);
					}
					fflush(stdout);
				break;

				case SB_FORMAT:
					int imm_12 		= (instruction_bin & 0x80000000) >> 19;
					int imm_11 		= (instruction_bin & 0x80) << 4;
					int imm_10_5	= (instruction_bin & 0x7E000000) >> 20;
					int imm_4_1		= (instruction_bin & 0xF00) >> 7;
					immediate		= imm_12 | imm_11 | imm_10_5 | imm_4_1 | 0;
					if (immediate >= 0x1000) { immediate = immediate - 0x2000; }

					if (funct3 == BEQ_FUNCT3) {
						printf("beq x%u, x%u, %d", rs1, rs2, immediate);
					} else if (funct3 == BNE_FUNCT3) {
						printf("bne x%u, x%u, %d", rs1, rs2, immediate);
					} else if (funct3 == BLT_FUNCT3) {
						printf("blt x%u, x%u, %d", rs1, rs2, immediate);
					} else if (funct3 == BGE_FUNCT3) {
						printf("bge x%u, x%u, %d", rs1, rs2, immediate);
					} else if (funct3 == BLTU_FUNCT3) {
						printf("bltu x%u, x%u, %d", rs1, rs2, immediate);
					} else if (funct3 == BGEU_FUNCT3) {
						printf("bgeu x%u, x%u, %d", rs1, rs2, immediate);
					}
					fflush(stdout);
				break;

				case U_FORMAT_LUI:
					immediate = (instruction_bin & 0xFFFFF000) >> 12;
					if (immediate >= 0x100000) { immediate = immediate - 0x200000; }

					printf("lui x%u, %d", rd, immediate);
					fflush(stdout);
				break;

				case U_FORMAT_AUIPC:
					immediate = (instruction_bin & 0xFFFFF000) >> 12;
					if (immediate >= 0x100000) { immediate = immediate - 0x200000; }
					printf("auipc x%u, %d", rd, immediate);
					fflush(stdout);
				break;

				case UJ_FORMAT:
					int imm_20		= (instruction_bin & 0x80000000) >> 11;
					int imm_19_12	= (instruction_bin & 0xFF000);
					imm_11			= (instruction_bin & 0x100000) >> 9;
					int imm_10_1	= (instruction_bin & 0x7FE00000) >> 20;
					immediate		= imm_20 | imm_19_12 | imm_11 | imm_10_1 | 0;
					if (immediate >= 0x100000) { immediate = immediate - 0x200000; }

					printf("jal x%u, %d", rd, immediate);
					fflush(stdout);
				break;
			}
		}
	
		printf("\n");
		fflush(stdout);
	}

	return 0;
}