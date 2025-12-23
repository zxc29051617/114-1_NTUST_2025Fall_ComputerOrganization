//*****************************************************************************
// Module Declaration
module ALU
(
    srcA_i,
    srcB_i,
    ALUctrl_i,
    ALUresult_o,
    NZCV_o
);
//*****************************************************************************
    // I/O Port Declaration
    input  [32-1:0] srcA_i;      // 32 bits source A
    input  [32-1:0] srcB_i;      // 32 bits source B
    input  [ 4-1:0] ALUctrl_i;   // 4 bits ALU control signals
    output [32-1:0] ALUresult_o; // 32 bits ALU operation result
    output [ 4-1:0] NZCV_o;      // N: Negative, Z: Zero, C: Carry, V: Overflow

    // Global variables Declaration
    // System
    reg    [33-1:0] result; // ALU operation result (include carry out bit)

    // Wires
    wire [33-1:0] result_add = {1'b0, srcA_i} + {1'b0, srcB_i};
    wire [33-1:0] result_sub = {1'b0, srcA_i} - {1'b0, srcB_i};
    
    // Overflow
    wire V_add = (srcA_i[31] == srcB_i[31]) && (srcA_i[31] != result_add[31]);
    wire V_sub = (srcA_i[31] != srcB_i[31]) && (srcA_i[31] != result_sub[31]);
    
    wire V_flag = (ALUctrl_i == 4'b0010) ? V_add :
                  (ALUctrl_i == 4'b0110) ? V_sub : 1'b0;
    // Carry flag
    wire C_flag = (ALUctrl_i == 4'b0010) ? result_add[32] :
                  (ALUctrl_i == 4'b0110) ? ~result_sub[32] :
                  1'b0; 
    // Negative flag (The result sign bit)
    wire N_flag = result[31];
    // Z: Zero flag (Are all bits result set to zero)
    wire Z_flag = (result[31:0] == 32'b0);
    
    // System conection
    // Output
    assign ALUresult_o = result[31:0];
    assign NZCV_o[3]   = N_flag;
    assign NZCV_o[2]   = Z_flag;
    assign NZCV_o[1]   = C_flag;
    assign NZCV_o[0]   = V_flag;
//*****************************************************************************
// Block : ALU operation with behavioral description
    always @(*)
    begin
        case(ALUctrl_i) 
            4'b0000: result = {1'b0, srcA_i & srcB_i};
            4'b0001: result = {1'b0, srcA_i | srcB_i};
            4'b0010: result = {1'b0, srcA_i} + {1'b0, srcB_i};
            4'b0110: result = {1'b0, srcA_i} - {1'b0, srcB_i};
            4'b0111: result = {32'b0, ($signed(srcA_i) < $signed(srcB_i)) ? 1'b1 : 1'b0};
            4'b1100: result = {1'b0, ~(srcA_i | srcB_i)};
            4'b1101: result = {1'b0, ~(srcA_i & srcB_i)};
            default: result = 33'bx;
        endcase
    end
//*****************************************************************************
endmodule