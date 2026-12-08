`include "definitions.vh"

// The memory module provides synchronous writes and asynchronous reads to/from a "Size" bit memory
module memory #(parameter Size = 512) (clock_i, address_i, write_data_i, funct3_i, mem_write_i, mem_read_i, read_data_o);
input clock_i, mem_write_i, mem_read_i;
input [31:0] address_i, write_data_i;          
input [2:0] funct3_i;

output reg [31:0] read_data_o;

reg [7:0] memory [0:Size-1];

// Write logic (synchronous)
always @(posedge clock_i) begin
    if (mem_write_i) begin
        case (funct3_i)
            `SB_FUNCT3: memory[address_i] <= write_data_i[7:0];	// SB
            `SH_FUNCT3: begin
                memory[address_i]   <= write_data_i[7:0]; 		// SH
                memory[address_i+1] <= write_data_i[15:8];
            end
            `SW_FUNCT3: begin
                memory[address_i]   <= write_data_i[7:0];		// SW
                memory[address_i+1] <= write_data_i[15:8];
                memory[address_i+2] <= write_data_i[23:16];
                memory[address_i+3] <= write_data_i[31:24];
            end
            default:;
        endcase
    end
end

// Read logic (asynchronous)
always @(*) begin
    if (mem_read_i) begin
        case (funct3_i)
            `LB_FUNCT3:		read_data_o = {{24{memory[address_i][7]}}, memory[address_i]}; 										// LB signed
            `LH_FUNCT3: 	read_data_o = {{16{memory[address_i+1][7]}}, memory[address_i+1], memory[address_i]}; 				// LH signed
            `LW_FUNCT3: 	read_data_o = {memory[address_i+3], memory[address_i+2], memory[address_i+1], memory[address_i]}; 	// LW
            `LBU_FUNCT3: 	read_data_o = {24'b0, memory[address_i]}; 															// LB unsigned
            `LHU_FUNCT3: 	read_data_o = {16'b0, memory[address_i+1], memory[address_i]};										// LH unsigned
            default: 		read_data_o = 32'b0;
        endcase
    end
    else read_data_o = 32'b0;
end

endmodule