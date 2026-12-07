// The Immediate Generator extracts and sign-extends the immediate from an instruction
module immediateGenerator (instr_i, imm_o);
input  [31:0] instr_i;
output reg [31:0] imm_o;

wire [6:0] opcode = instr_i[6:0];

localparam RTYPE = 7'b0110011;
localparam ITYPE = 7'b0010011;
localparam LOAD  = 7'b0000011;
localparam STYPE = 7'b0100011;
localparam BTYPE = 7'b1100011;
localparam LUI   = 7'b0110111;
localparam AUIPC = 7'b0010111;
localparam JTYPE = 7'b1101111;
localparam JALR  = 7'b1100111;

always @(*) begin
    case (opcode)
        ITYPE, LOAD, JALR : imm_o = {{20{instr_i[31]}}, instr_i[31:20]};
        STYPE             : imm_o = {{20{instr_i[31]}}, instr_i[31:25], instr_i[11:7]};
        BTYPE             : imm_o = {{19{instr_i[31]}}, instr_i[31], instr_i[7], instr_i[30:25], instr_i[11:8], 1'b0};
        LUI, AUIPC        : imm_o = {instr_i[31:12], 12'b0};
        JTYPE             : imm_o = {{11{instr_i[31]}}, instr_i[31], instr_i[19:12], instr_i[20], instr_i[30:21], 1'b0};
        default           : imm_o = 32'b0;
    endcase
end

endmodule