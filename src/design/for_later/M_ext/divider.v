module div_comb (
    input  wire        is_signed_i,    // 1 = signed, 0 = unsigned
    input  wire [31:0] value1_i,       // dividend
    input  wire [31:0] value2_i,       // divisor

    output wire [31:0] quotient_o,
    output wire [31:0] remainder_o,
    output wire        div_by_zero_o
);
    // wires for transforming the inputs to their abs val  
    wire        a_neg = is_signed_i & value1_i[31];
    wire        b_neg = is_signed_i & value2_i[31];
    wire [31:0] a_abs = a_neg ? (~value1_i + 32'd1) : value1_i;
    wire [31:0] b_abs = b_neg ? (~value2_i + 32'd1) : value2_i;

    // wires for assigning stored quotient/remainder to their proper sign
    wire        q_neg = a_neg ^ b_neg;
    wire [31:0] stored_q    = q_neg ? (~unsigned_q + 32'd1) : unsigned_q;
    wire [31:0] stored_r    = a_neg ? (~unsigned_rem + 32'd1) : unsigned_q;

    // regs 
    reg [31:0] unsigned_q;
    reg [32:0] rem;

    // int for loop
    integer i;

    always @(*) begin
        rem = 33'd0;
        unsigned_q  = 32'd0;
        for (i = 31; i >= 0; i = i - 1) begin
            rem = {rem[31:0], a_abs[i]};
            if (rem >= {1'b0, b_abs}) begin
                rem   = rem - {1'b0, b_abs};
                unsigned_q[i] = 1'b1;
            end
        end
    end

    wire [31:0] unsigned_rem = rem[31:0];

    // Divide-by-zero handling and ouputs
    assign div_by_zero_o = (value2_i == 32'd0);
    assign quotient_o    = div_by_zero_o ? 32'hFFFFFFFF : stored_q;
    assign remainder_o   = div_by_zero_o ? value1_i     : stored_r;

endmodule