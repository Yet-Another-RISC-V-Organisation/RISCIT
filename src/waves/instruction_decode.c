#include <stdio.h>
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

int main(int argc, char **argv)
{
	
	while(!feof(stdin)) {
		printf("\n");
		fflush(stdout);
		char buf[1025];
		buf[0] = 0;
		fscanf(stdin, "%s", buf);
		if(buf[0]) {			
			char *endptr;
			int instruction_bin = strtol(buf, &endptr, 2);
			// printf("%b\n", instruction_bin);
			// fflush(stdout);
			
			unsigned int opcode = instruction_bin & 0x7F;
			unsigned int rd 	= (instruction_bin & 0xF80) 		>> 7;
			unsigned int funct3 = (instruction_bin & 0x7000) 		>> 12;
			unsigned int rs1	= (instruction_bin & 0x7C000) 		>> 15;
			unsigned int rs2	= (instruction_bin & 0x1F00000) 	>> 20;
			unsigned int funct7 = (instruction_bin & 0xFE000000)	>> 25;

			// printf("opcode: %b\nfunct3: %b\nfunct7: %b\nrd: %b\nrs1: %b\nrs2: %b\n", opcode, funct3, funct7, rd, rs1, rs2);	// REMOVE
			
			// if (opcode == R_FORMAT) { printf("add\n"); fflush(stdout); }

			switch (opcode) {
				case R_FORMAT:	 		// printf("R_FORMAT\n");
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
					unsigned int immediate = (instruction_bin & 0xFFF00000) >> 20;

					if (funct3 == ADDI_FUNCT3) {
						printf("addi x%u, x%u, %d", rd, rs1, immediate);
					} else if (funct3 == XORI_FUNCT3) {

					} else if (funct3 == ORI_FUNCT3) {

					} else if (funct3 == ANDI_FUNCT3) {

					} else if (funct3 == SLLI_FUNCT3) {

					} else if (funct3 == SRLI_FUNCT3) {

					} else if (funct3 == SRAI_FUNCT3) {

					} else if (funct3 == SLTI_FUNCT3) {

					} else if (funct3 == SLTUI_FUNCT3) {

					}
					fflush(stdout);
					break;

				case I_FORMAT_LOADS:	printf("I_FORMAT_LOADS"); break;
				case I_FORMAT_JALR:		printf("I_FORMAT_JALR");	break;
				case I_FORMAT_ENV:		printf("I_FORMAT_ENV");	break;

				case S_FORMAT:			printf("S_FORMAT");		break;
				case SB_FORMAT:			printf("SB_FORMAT");		break;

				case U_FORMAT_LUI:		printf("U_FORMAT_LUI");	break;
				case U_FORMAT_AUIPC:	printf("U_FORMAT_AUIPC"); 	break;
				case UJ_FORMAT:			printf("UJ_FORMAT");		break;
			}

			fflush(stdout);
		}
			
			// printf("%s and %b\n", buf, instruction_bin);
			// fflush(stdout);
		
	}

	return(0);
}