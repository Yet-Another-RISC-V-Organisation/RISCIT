`include "definitions.vh"

// The Immediate Generator extracts and sign-extends the immediate from an instruction
module immediateGenerator (instr_i, imm_o);
input  [31:0] instr_i;
output reg [31:0] imm_o;

wire [6:0] opcode = instr_i[6:0];

always @(*) begin
    case (opcode)
        `I_FORMAT_ALU, `I_FORMAT_LOADS, `I_FORMAT_JALR, `I_FORMAT_ENV	: imm_o = {{20{instr_i[31]}}, instr_i[31:20]};
        `S_FORMAT														: imm_o = {{20{instr_i[31]}}, instr_i[31:25], instr_i[11:7]};
        `SB_FORMAT														: imm_o = {{19{instr_i[31]}}, instr_i[31], instr_i[7], instr_i[30:25], instr_i[11:8], 1'b0};
        `U_FORMAT_LUI, `U_FORMAT_AUIPC									: imm_o = {instr_i[31:12], 12'b0};
        `UJ_FORMAT														: imm_o = {{11{instr_i[31]}}, instr_i[31], instr_i[19:12], instr_i[20], instr_i[30:21], 1'b0};
        default           												: imm_o = 32'b0;
    endcase
end

endmodule