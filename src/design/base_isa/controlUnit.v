module controlUnit (
    input [6:0] opcode,
    input [11:0] instr,
    input [4:0]  funct5,
    input zero,
    
    output reg reg_write_o,         // Control signal to enable writing to the register file
    output reg ALU_src_o,           // Control signal to select the second ALU operand (0 for register, 1 for immediate)
    output reg mem_read_o,          // Control signal to enable reading from memory
    output reg mem_write_o,         // Control signal to enable writing to memory
    output reg [1:0] result_src_o,  // Control signal to select the source of the CPU's result (at write back)
    output reg branch_o,            // Control signal to enable branch_oing (this is used with the zero flag from the ALU)
    output reg jump_o,              // Control signal to enable jumping (Either to an immediate address or to a register address)
    output reg [1:0] ALU_control_o	// Control signal to select the ALU operation
    // output reg ALU_src_o,           // Control signal to select the first ALU operand (0 for rs1, 1 for PC -- used by AUIPC)
);

    // LOCAL PARAMETERS //
    localparam R_TYPE = 7'b0110011;
    localparam I_TYPE = 7'b0010011;
    localparam S_TYPE = 7'b0100011;
    localparam B_TYPE = 7'b1100011;
    localparam J_TYPE = 7'b1101111;
    localparam LOAD   = 7'b0000011;
    localparam LUI    = 7'b0110111;
    localparam AUIPC  = 7'b0010111;
    localparam JALR   = 7'b1100111;


    always @(*) begin
        case (opcode)
            R_TYPE: begin       // R-type instructions
                reg_write_o = 1'b1; 
                ALU_src_o = 1'b0;
                mem_read_o = 1'b0;   
                mem_write_o = 1'b0; 
                reg_write_o = 2'b0; 
                branch_o = 1'b0;   
                jump_o = 1'b0;     
                ALU_control_o = 2'b10;
                end
            I_TYPE: begin       // I-type instructions (e.g., immediate arithmetic)
                reg_write_o = 1'b1;  
                ALU_src_o = 1'b1;    
                mem_read_o = 1'b0;   
                mem_write_o = 1'b0;  
                reg_write_o = 2'b0;  
                branch_o = 1'b0;    
                jump_o = 1'b0;      
                ALU_control_o = 2'b10;
            end
            LOAD: begin       // Load instructions (e.g., lw)
                reg_write_o = 1'b1;  
                ALU_src_o = 1'b1;    
                mem_read_o = 1'b1;   
                mem_write_o = 1'b0;  
                reg_write_o = 2'b01; 
                branch_o = 1'b0;    
                jump_o = 1'b0;      
                ALU_control_o = 2'b00;
            end
            S_TYPE: begin        // Store instructions (e.g., sw)
                reg_write_o = 1'b0;  
                ALU_src_o = 1'b1;    
                mem_read_o = 1'b0;   
                mem_write_o = 1'b1;  
                reg_write_o = 2'b0;  
                branch_o = 1'b0;    
                jump_o = 1'b0;      
                ALU_control_o = 2'b00;
            end
            B_TYPE: begin          // branch_o instructions (e.g., beq)
                reg_write_o = 1'b0;  
                ALU_src_o = 1'b0;    
                mem_read_o = 1'b0;   
                mem_write_o = 1'b0;  
                reg_write_o = 2'b0;  
                branch_o = 1'b1;    
                jump_o = 1'b0;      
                ALU_control_o = 2'b01;
            end
            J_TYPE: begin           // jump_o instructions (e.g., jal)
                reg_write_o = 1'b1;  
                ALU_src_o = 1'b0;    
                mem_read_o = 1'b0;   
                mem_write_o = 1'b0;  
                reg_write_o = 2'b10; 
                branch_o = 1'b0;    
                jump_o = 1'b1;      
                ALU_control_o = 2'b00;
            end
            JALR: begin           // jalr instructions
                reg_write_o = 1'b1;  
                ALU_src_o = 1'b1;    
                mem_read_o = 1'b0;   
                mem_write_o = 1'b0;  
                reg_write_o = 2'b10; 
                branch_o = 1'b0;    
                jump_o = 1'b1;      
                ALU_control_o = 2'b00;
            end
            LUI: begin           // LUI instructions
                reg_write_o = 1'b1;  
                ALU_src_o = 1'b1;    
                mem_read_o = 1'b0;   
                mem_write_o = 1'b0;  
                reg_write_o = 2'b00; 
                branch_o = 1'b0;    
                jump_o = 1'b0;      
                ALU_control_o = 2'b11;
            end
            AUIPC: begin           // AUIPC instruction
                reg_write_o = 1'b1;  
                ALU_src_o = 1'b1;    
                mem_read_o = 1'b0;   
                mem_write_o = 1'b0;  
                reg_write_o = 2'b00; 
                branch_o = 1'b0;    
                jump_o = 1'b0;      
                ALU_control_o = 2'b00;
            end
            default: begin              // This should NOT happen
                reg_write_o = 1'b0;  
                ALU_src_o = 1'b0;    
                mem_read_o = 1'b0;   
                mem_write_o = 1'b0;  
                reg_write_o = 2'b00; 
                branch_o = 1'b0;    
                jump_o = 1'b0;      
                ALU_control_o = 2'b00;
            end
        endcase 
        
    end

endmodule