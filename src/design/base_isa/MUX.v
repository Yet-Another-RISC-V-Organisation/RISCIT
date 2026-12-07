module MUX #(parameter BitLen = 32) (input1_i, input2_i, selector_i, out_o);
input [BitLen - 1 : 0] input1_i, input2_i;
input selector_i;

output out_o;

assign out_o = selector_i? input1_i : input2_i;

endmodule