// Register file, two asynchronous reads, one synchonous write, address zero is protected, always zero
module registerFile #(parameter BitLen = 32) (clock_i, reset_i, address_read1_i, address_read2_i, 
                                     address_write_i, write_en_i, write_data_i, data1_o, data2_o);
input clock_i, reset_i, write_en_i;
input [4:0] address_read1_i, address_read2_i, address_write_i;
input [BitLen - 1 : 0] write_data_i;

output [BitLen - 1 : 0] data1_o, data2_o;

integer i;

reg [BitLen - 1 : 0] regF [0:31];

always@(posedge clock_i or posedge reset_i) begin
    if(reset_i) begin
        for(i=0;i<32;i = i+1) begin
            regF[i] <= i;
        end
    end
    else begin
        if(write_en_i && address_write_i != 0) begin
            regF[address_write_i] <= write_data_i;
        end
    end
end

assign data1_o = regF[address_read1_i];
assign data2_o = regF[address_read2_i];

endmodule