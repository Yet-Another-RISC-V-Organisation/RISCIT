// Register file, two asynchronous reads, one synchonous write, address zero is protected, always zero
module registerFile (
	input clock_i, reset_i, 
	input [4:0] address_read1_i, address_read2_i, 	// Addresses inside the RegFile to read from
	input [4:0] address_write_i,					// Address inside the RegFile to write data
	input [31:0] write_data_i, 						// Data to write only if write_en=1
	input write_en_i, 								// Enables writing. (Does not affect reading behaviour)
	output [31:0] data1_o, data2_o					// Data obtained at address_read1,2 from inside the RegFile
);

	integer i;

	reg [31 : 0] regF [0:31];

	// Read logic
	assign data1_o = regF[address_read1_i];
	assign data2_o = regF[address_read2_i];

	// Write logic
	always @(posedge clock_i or posedge reset_i) begin
		if(reset_i) begin
			for (i = 0; i < 32; i = i+1) begin
				regF[i] <= i;
			end
		end else begin
			if (write_en_i && address_write_i != 0) begin
				regF[address_write_i] <= write_data_i;
			end
		end
	end
endmodule
