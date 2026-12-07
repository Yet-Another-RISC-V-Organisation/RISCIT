module memory #(parameter Size = 512) (clock_i, address_i, write_data_i, funct3_i, mem_write_i, mem_read_i, read_data_o);
input clock_i, mem_write_i, mem_read_i;                   
input [31:0] address_i, write_data_i;            
input [2:0] funct3_i;        

output reg [31:0] read_data_o;

reg [7:0] memory [0:Size-1];

always @(posedge clock_i) begin
    if (mem_write_i) begin
        case (funct3_i)
            3'b000: memory[address_i] <= write_data_i[7:0]; // SB
            3'b001: begin
                memory[address_i]   <= write_data_i[7:0]; // SH
                memory[address_i+1] <= write_data_i[15:8];
            end
            3'b010: begin
                memory[address_i]   <= write_data_i[7:0]; // SW
                memory[address_i+1] <= write_data_i[15:8];
                memory[address_i+2] <= write_data_i[23:16];
                memory[address_i+3] <= write_data_i[31:24];
            end
            default:;
        endcase
    end
end
 
always @(*) begin
    if (mem_read_i) begin
        case (funct3_i)
            3'b000: read_data_o = {{24{memory[address_i][7]}}, memory[address_i]}; // LB  extended
            3'b001: read_data_o = {{16{memory[address_i+1][7]}}, memory[address_i+1], memory[address_i]}; // LH extented
            3'b010: read_data_o = {memory[address_i+3], memory[address_i+2], memory[address_i+1], memory[address_i]}; // LW
            3'b100: read_data_o = {24'b0, memory[address_i]}; // LB unextended
            3'b101: read_data_o = {16'b0, memory[address_i+1], memory[address_i]}; // LH unextended
            default: read_data_o = 32'b0;
        endcase
    end
    else read_data_o = 32'b0;
end

endmodule