`include "definitions.vh"    

// The ALU takes as inputs 2 BitLen vectors and does the neccesary operation 
module ALU #(parameter BitLen = 32) (value1_i, value2_i, alu_op_i, out_o, zero_o);
	input [BitLen - 1:0] value1_i, value2_i;
	input [3:0] alu_op_i;

	output reg [BitLen - 1:0] out_o;
	output zero_o;

	always @(*) begin
		case (alu_op_i)
			`ALU_ADD:	out_o = value1_i +  value2_i;		// ADD 
			`ALU_SUB:	out_o = value1_i -  value2_i; 		// SUB
			`ALU_AND:	out_o = value1_i &  value2_i; 		// AND
			`ALU_OR:	out_o = value1_i |  value2_i; 		// OR
			`ALU_XOR:	out_o = value1_i ^  value2_i; 		// XOR
			`ALU_SLL:	out_o = value1_i << value2_i[4:0];	// SLL
			`ALU_SRL:	out_o = value1_i >> value2_i[4:0];	// SRL
			`ALU_SRA:	out_o = value1_i[BitLen-1] ? ~(~value1_i >> value2_i[4:0]) :  (value1_i >>  value2_i[4:0]); 		// SRA
			`ALU_SLT:	out_o = (value1_i[BitLen-1] != value2_i[BitLen-1]) ? {{(BitLen-1){1'b0}}, value1_i[BitLen-1]} :
																			{{(BitLen-1){1'b0}}, (value1_i < value2_i)}; 	// SLT
			`ALU_SLTU:	out_o = (value1_i < value2_i) ? 1 : 0; // SLTU
			default:	out_o = {32{1'b1}};
		endcase
	end

	assign zero_o = (out_o == 32'b0);
endmodule