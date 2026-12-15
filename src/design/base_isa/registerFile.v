// Register file, two asynchronous reads, one synchonous write, address zero is protected, always zero
module registerFile (
	input			clock_i,
	input			reset_i, 
	input [4:0]		ra1_i,			// Addresses inside the regsile to read from (Read Address 1/2)
	input [4:0]		ra2_i,
	input [4:0]		wa_i,			// Address inside the regsile to write data (Write Address)
	input [31:0]	write_data_i,	// Data to write only if write_en=1
	input 			write_en_i, 	// Enables writing. (Does not affect reading behaviour)
	
	output [31:0]	rd1_i,			// Data obtained at ra1/ra2 from inside the regsile
	output [31:0]	rd2_i
);
	reg [31:0] regs [0:31];			// "Physical" (not yet at least) memory mapped registers	

	// Read logic
	assign rd1_i = regs[ra1_i];
	assign rd2_i = regs[ra2_i];

	// Write logic
	always @(posedge clock_i or posedge reset_i) begin
		if(reset_i) begin
			for (integer i = 0; i < 32; i = i+1) begin
				regs[i] <= i;
			end
		end else begin
			if (write_en_i && wa_i != 0) begin
				regs[wa_i] <= write_data_i;
			end
		end
	end
endmodule
