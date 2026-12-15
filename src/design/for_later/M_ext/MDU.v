module MDU (
    input  wire [31:0] value1_i,
    input  wire [31:0] value2_i,
    input  wire [2:0]  control_i,   // funct3: 000 MUL, 001 MULH, 010 MULHSU, 011 MULHU,
                                    //         100 DIV, 101 DIVU, 110 REM, 111 REMU
    output reg  [31:0] result_o
);

    wire v1_signed = (control_i == 3'b001) | (control_i == 3'b010);  // MULH, MULHSU
    wire v2_signed = (control_i == 3'b001);                          // MULH

    wire v1_neg = v1_signed & value1_i[31];
    wire v2_neg = v2_signed & value2_i[31];

    wire [31:0] v1_abs = v1_neg ? (~value1_i + 32'd1) : value1_i;
    wire [31:0] v2_abs = v2_neg ? (~value2_i + 32'd1) : value2_i;

    wire [63:0] mul_result;
    wire        mul_state;

    multiplier #(.BitLen(32)) multiplier_inst (
        .value1_i (v1_abs),
        .value2_i (v2_abs),
        .state_o  (mul_state),
        .out_o    (mul_result)
    );

    wire        prod_neg = v1_neg ^ v2_neg;
    wire [63:0] mul_s    = prod_neg ? (~mul_result + 64'd1) : mul_result;

    wire is_signed = ~control_i[0];   // DIV 100 and REM (110) signed DIVU 101 and REMU 111 unsigned

    wire [31:0] quotient;
    wire [31:0] remainder;
    wire        div_by_zero;

    divider divider_inst (
        .is_signed     (is_signed),
        .value1_i      (value1_i),
        .value2_i      (value2_i),
        .quotient_o    (quotient),
        .remainder_o   (remainder),
        .div_by_zero_o (div_by_zero)
    );

    always @(*) begin
        case (control_i)
            3'b000:  result_o = mul_s[31:0];    // MUL
            3'b001:  result_o = mul_s[63:32];   // MULH
            3'b010:  result_o = mul_s[63:32];   // MULHSU
            3'b011:  result_o = mul_s[63:32];   // MULHU
            3'b100:  result_o = quotient;       // DIV
            3'b101:  result_o = quotient;       // DIVU
            3'b110:  result_o = remainder;      // REM
            3'b111:  result_o = remainder;      // REMU
            default: result_o = 32'd0;
        endcase
    end

endmodule