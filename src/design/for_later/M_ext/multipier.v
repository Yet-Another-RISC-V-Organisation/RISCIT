module multiplier #(parameter BitLen = 32) (
    input  [BitLen-1:0] value1_i,
    input  [BitLen-1:0] value2_i,
    output reg state_o,
    output reg [2*BitLen-1:0] out_o
);

    // int for loop
    integer i;

    always @(*) begin
        out_o = {(2*BitLen){1'b0}};
        state_o = 1'b1;
        for (i = 0; i < BitLen; i = i + 1) begin
            if (value2_i[i]) begin
                out_o = out_o + ({{BitLen{1'b0}}, value1_i} << i);
            end
        end 
    end

endmodule