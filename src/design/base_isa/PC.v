module PC(clock_i, reset_i, PC_i, PC_src_i, branch_target_i, PC_next_o);
input clock_i, reset_i, PC_src_i;
input [31:0] PC_i, branch_target_i;

output reg [31:0] PC_next_o;

always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) PC_next_o <= 32'b0;
    else PC_next_o <= PC_src_i ? branch_target_i : (PC_i + 32'h4);
end

endmodule