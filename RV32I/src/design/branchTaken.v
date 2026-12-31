module branchTaken (
	input 		branch_i,
	input 		branch_type_i,
	input 		zero_i,
	input 		jump_i,

	output reg	taken_o
);
	always @(*) begin
		if (branch_i) begin
			if ((branch_type_i == `BRANCH_EQ) && zero_i) begin
				taken_o = 1'b1;
			end else if ((branch_type_i == `BRANCH_NEQ) && !zero_i) begin
				taken_o = 1'b1;
			end else begin
				taken_o = 1'b0;
			end
		end else if (jump_i) begin
			taken_o = 1'b1;
		end else begin
			taken_o = 1'b0;
		end
	end
endmodule