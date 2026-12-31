module PC (
    input 				clock_i,
	input				reset_i,
    input 				PC_src_i,		// Flag provided by CU to decide the src of PC. (0 for PC+4, 1 for pc_target)
    input [31:0]		PC_i,			// Current PC
    input [31:0]		PC_target_i,	// Either jump or branch address for PC.
	input				taken_i,

    output reg [31:0]	PC_next_o
);
	always @(posedge clock_i or posedge reset_i) begin
		if (reset_i) begin
			PC_next_o <= 32'b0;
		end else begin
			if (PC_src_i && taken_i) begin
				PC_next_o <= PC_target_i;
			end else begin
				PC_next_o <= PC_i + 32'h4;
			end
		end
	end
endmodule
