module PC(
    input clock_i, reset_i, 
    input PC_src_i,                // Flag provided by CU to decide the src of PC. (0 for PC+4, 1 for pc_target)
    input [31:0] PC_i,             // Current PC
    input [31:0] pc_target_i,      // Either jump or branch address for PC. 
    output [31:0] PC_next_o
);

output reg [31:0] PC_next_o;

always @(posedge clock_i or posedge reset_i) begin
    if (reset_i) PC_next_o <= 32'b0;
    else PC_next_o <= PC_src_i ? pc_target_i : (PC_i + 32'h4);
end

endmodule
