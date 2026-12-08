#include <stdio.h>
#include <unistd.h>
#include <stdlib.h>

#define LINE_SIZE 64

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

#define I_FORMAT_JALR	39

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

int main(int argc, char **argv) {
	char line[LINE_SIZE];			// Will tamper with size later
	
	while (1) {
		read(STDIN_FILENO, line, LINE_SIZE);
		sleep(1);
		line[LINE_SIZE - 1] = '\0';
		
		char *endptr;
		unsigned int instruction_bin = strtol(line, &endptr, 2);
		// printf("%p vs %p and %c\nINSTR: %u\n", endptr, line, *endptr, instruction_bin);	// REMOVE
		if ((endptr == line) || (*endptr != '\n')) { continue; }


		unsigned int opcode = (instruction_bin << 25) >> 25;
		unsigned int funct3 = (instruction_bin << 17) >> 29;
		unsigned int funct7 = instruction_bin >> 25;
		unsigned int rd 	= (instruction_bin << 20) >> 27;
		unsigned int rs1	= (instruction_bin << 12) >> 27;
		unsigned int rs2	= (instruction_bin << 7) >> 27;

		// printf("opcode: %u\nfunct3: %u\nfunct7: %u\nrd: %u\nrs1: %u\nrs2: %u\n", opcode, funct3, funct7, rd, rs1, rs2);	// REMOVE

		switch (opcode) {
			case R_FORMAT:	 		// printf("R_FORMAT\n");
				if ((funct3 == ADD_FUNCT3) && (funct7 == ADD_FUNCT7)) {
					printf("add x%u, x%u, x%u\n", rd, rs1, rs2);
				} else if ((funct3 == SUB_FUNCT3) && (funct7 == SUB_FUNCT7)) {
					printf("sub x%u, x%u, x%u\n", rd, rs1, rs2);
				} else if ((funct3 == XOR_FUNCT3) && (funct7 == XOR_FUNCT7)) {
					printf("xor x%u, x%u, x%u\n", rd, rs1, rs2);
				} else if ((funct3 == OR_FUNCT3) && (funct7 == OR_FUNCT7)) {
					printf("or x%u, x%u, x%u\n", rd, rs1, rs2);
				} else if ((funct3 == AND_FUNCT3) && (funct7 == AND_FUNCT7)) {
					printf("and x%u, x%u, x%u\n", rd, rs1, rs2);
				} else if ((funct3 == SLL_FUNCT3) && (funct7 == SLL_FUNCT7)) {
					printf("sll x%u, x%u, x%u\n", rd, rs1, rs2);
				} else if ((funct3 == SRL_FUNCT3) && (funct7 == SRL_FUNCT7)) {
					printf("srl x%u, x%u, x%u\n", rd, rs1, rs2);
				} else if ((funct3 == SRA_FUNCT3) && (funct7 == SRA_FUNCT7)) {
					printf("sra x%u, x%u, x%u\n", rd, rs1, rs2);
				} else if ((funct3 == SLT_FUNCT3) && (funct7 == SLT_FUNCT7)) {
					printf("slt x%u, x%u, x%u\n", rd, rs1, rs2);
				} else if ((funct3 == SLTU_FUNCT3) && (funct7 == SLTU_FUNCT7)) {
					printf("sltu x%u, x%u, x%u\n", rd, rs1, rs2);
				}
				break;
			
			case I_FORMAT_ALU:		printf("I_FORMAT_ALU\n"); 	break;
			case I_FORMAT_LOADS:	printf("I_FORMAT_LOADS\n"); break;
			case I_FORMAT_JALR:		printf("I_FORMAT_JALR\n");	break;
			case I_FORMAT_ENV:		printf("I_FORMAT_ENV\n");	break;

			case S_FORMAT:			printf("S_FORMAT\n");		break;
			case SB_FORMAT:			printf("SB_FORMAT\n");		break;

			case U_FORMAT_LUI:		printf("U_FORMAT_LUI\n");	break;
			case U_FORMAT_AUIPC:	printf("U_FORMAT_AUIPC\n"); 	break;
			case UJ_FORMAT:			printf("UJ_FORMAT\n");		break;
		}
	}

	return 0;
}