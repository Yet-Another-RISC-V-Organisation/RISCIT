`include "definitions.vh"    

// The ALU takes as inputs 2 BitLen vectors and does the neccesary operation 
module ALU (
	input [31:0]		inA_i,
	input [31:0]		inB_i,
	input [3:0]			alu_op_i,

	output reg [31:0]	out_o, 
	output 				zero_o
);
	always @(*) begin
		case (alu_op_i)
			`ALU_ADD:	out_o = inA_i +  inB_i; 
			`ALU_SUB:	out_o = inA_i -  inB_i;
			`ALU_AND:	out_o = inA_i &  inB_i;
			`ALU_OR:	out_o = inA_i |  inB_i;
			`ALU_XOR:	out_o = inA_i ^  inB_i;
			`ALU_SLL:	out_o = inA_i << inB_i[4:0];
			`ALU_SRL:	out_o = inA_i >> inB_i[4:0];
			`ALU_SRA:	out_o = (inA_i[31]) 				? ~(~inA_i >> inB_i[4:0]) 	:  (inA_i >>  inB_i[4:0]);
			`ALU_SLT:	out_o = (inA_i[31] != inB_i[31]) 	? {{(31){1'b0}}, inA_i[31]}	: {{(31){1'b0}}, (inA_i < inB_i)};
			`ALU_SLTU:	out_o = (inA_i < inB_i) 			? 1 						: 0;
			default:	out_o = {32{1'b1}};
		endcase
	end

	assign zero_o = (out_o == 32'b0);
endmodule
