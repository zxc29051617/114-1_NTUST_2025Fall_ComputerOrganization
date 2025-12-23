`include "Reg_File.v"
`include "rd_select.v"
`include "ProgramCounter.v"
`include "Pipe_Reg.v"
`include "MUX_4to1.v"
`include "MUX_2to1.v"
`include "Instr_Memory.v"
`include "Imm_Gen.v"
`include "Data_Memory.v"
`include "Controller.v"
`include "ALU_Controller.v"
`include "ALU.v"
`include "adder.v"

module Pipelined_CPU
(
    clk_i,
    rst_n
);
//*****************************************************************************
    ///////////////////////////////////////////////////////////////////////////
    // I/O Ports Declaration
    input         clk_i;         // System clock
    input         rst_n;         // All reset
    
    // Global variables Declaration
    
    // ProgramCounter IF
    wire [32-1:0] PC_next_IF;       // PC address in
    wire [32-1:0] PC_pres_IF;       // PC address out

    // ProgramCounter ID
    wire [32-1:0] PC_pres_ID;       // PC address out

    // ProgramCounter EX
    wire [32-1:0] PC_pres_EX;       // PC address out

    // Instr_Memory IF
    wire [32-1:0] instr_IF;         // Instruction data

    // Instr_Memory ID
    wire [32-1:0] instr_ID;         // Instruction data

    // ImmGen ID
    wire [32-1:0] imm_out_ID;       // Address with sign extend

    // ImmGen EX
    wire [32-1:0] imm_out_EX;       // Address with sign extend

    // Controller ID
    wire [   3:0] funct_ID;
    wire [   6:0] opcode_ID;        // Instruction opcode
    wire [ 2-1:0] ALUop_ID;         // ALU opcode
    wire          RegWrite_ID;      // Register Write
    wire          MemWrite_ID;      // Memory Write
    wire [ 2-1:0] MemtoReg_ID;      // Destination register write back data select
    wire          MemRead_ID;       // Memory Read
    wire          ALUSrc_ID;        // ALU source B select
    wire          Branch_ID;        // Branch instruction

    // Controller EX
    wire [   3:0] funct_EX;
    wire [ 2-1:0] ALUop_EX;         // ALU opcode
    wire          RegWrite_EX;      // Register Write
    wire          MemWrite_EX;      // Memory Write
    wire [ 2-1:0] MemtoReg_EX;      // Destination register write back data select
    wire          MemRead_EX;       // Memory Read
    wire          ALUSrc_EX;        // ALU source B select
    wire          Branch_EX;        // Branch instruction

    // Controller MEM
    wire          RegWrite_MEM;      // Register Write
    wire          MemWrite_MEM;      // Memory Write
    wire [ 2-1:0] MemtoReg_MEM;      // Destination register write back data select
    wire          MemRead_MEM;       // Memory Read
    wire          Branch_MEM;        // Branch instruction

    // Controller WB
    wire          RegWrite_WB;      // Register Write
    wire [ 2-1:0] MemtoReg_WB;      // Destination register write back data select

    // Reg_File ID
    wire [ 5-1:0] rs1_addr_ID;      // Source register 1 index
    wire [ 5-1:0] rs2_addr_ID;      // Source register 2 index
    wire [ 5-1:0] rd_addr_ID;       // Destination register index
    wire [32-1:0] rs1_data_ID;      // Source register 1 data
    wire [32-1:0] rs2_data_ID;      // Source register 2 data

    // Reg_File EX
    wire [ 5-1:0] rd_addr_EX;       // Destination register index
    wire [32-1:0] rs1_data_EX;      // Source register 1 data
    wire [32-1:0] rs2_data_EX;      // Source register 2 data
    wire [ 5-1:0] rs1_addr_EX;      // [新增] 為了 Forwarding 需要知道 EX 階段的 rs1 是誰
    wire [ 5-1:0] rs2_addr_EX;      // [新增] 為了 Forwarding 需要知道 EX 階段的 rs2 是誰

    // Reg_File MEM
    wire [ 5-1:0] rd_addr_MEM;       // Destination register index
    wire [32-1:0] rs1_data_MEM;      // Source register 1 data
    wire [32-1:0] rs2_data_MEM;      // Source register 2 data

    // Reg_File WB
    wire [32-1:0] rd_data_WB;       // Destination register data
    wire [ 5-1:0] rd_addr_WB;       // Destination register index

    
    // ALU EX
    wire [32-1:0] ALUsrcA_EX;       // ALU source A value
    wire [32-1:0] ALUsrcB_EX;       // ALU source B value
    wire [32-1:0] ALUresult_EX;     // ALU control signals
    wire [ 4-1:0] NZCV_EX;          // NZCV flag, N: Negative, Z: Zero, C: Carry, V: Overflow

    // ALU MEM
    wire [32-1:0] ALUresult_MEM;     // ALU control signals
    wire [ 4-1:0] NZCV_MEM;          // NZCV flag, N: Negative, Z: Zero, C: Carry, V: Overflow

    // ALU WB
    wire [32-1:0] ALUresult_WB;     // ALU control signals
    // Adder IF
    wire [32-1:0] PC_plusfour_IF;   // PC+4 value

    // Adder EX
    wire [32-1:0] PC_branch_EX;     // Branch target address
    
    // Adder MEM
    wire [32-1:0] PC_branch_MEM;     // Branch target address

    // ALU_Ctrl EX
    wire [ 4-1:0] ALUctrl_EX;       // 4 bits ALU control input

    // Data_Memory MEM
    wire [32-1:0] mem_data_wr_MEM;   // Memory write data
    wire [32-1:0] mem_data_rd_MEM;   // Memory read data

    // Data_Memory WB
    wire [32-1:0] mem_data_rd_WB;   // Memory read data

    // MUX_2to1 MEM
    wire          target_sel_MEM;    // Target address select

    // swai_adder EX
    wire [32-1:0] swai_result_EX;    // [新增] swai result in EX

    // swai_adder MEM
    wire [32-1:0] swai_result_MEM;   // [新增] swai result in MEM

    // swai_adder WB
    wire [32-1:0] swai_result_WB;    // [新增] swai result in WB
    
    ///////////////////////////////////////////////////////////////////////////
    // System conection

    ///////////////////////IF_ID////////////////////////////

    // Program Counter
    ProgramCounter PC
    (
        .clk_i(clk_i),
        .rst_n(rst_n),
        .load_i(PC_next_IF),        // Next PC value
        .count_o(PC_pres_IF)        // Present PC value
    );

    // Instruction Memory
    Instr_Memory IM
    (
        .PC_addr_i(PC_pres_IF),     // Present PC value
        .instr_o(instr_IF)          // Instruction data
    );

    // Adder for PC+4
    adder adder_PC_plusfour
    (
        .srcA_i(PC_pres_IF),        // Present PC value
        .srcB_i(32'd4),
        .sum_o(PC_plusfour_IF)      // PC+4 value
    );

    // Target address with branch select
    assign target_sel_MEM = (Branch_MEM & NZCV_MEM[2]); // Z flag is bit 2

    MUX_2to1 MUX_PC_Source
    (
        .data0_i(PC_plusfour_IF),   // Current PC value + 4
        .data1_i(PC_branch_MEM),    // Branch target address
        .select_i(target_sel_MEM),  // Branch condition
        .data_o(PC_next_IF)         // Target address with branch/jal
    );

    ///////////////////////ID_EX////////////////////////////

    // Immediate Generator
    Imm_Gen ImmGen
    (
        .instr_data_i(instr_ID),    // Instruction data
        .imm_data_o(imm_out_ID)     // Immediate value
    );

    // Controller
    assign opcode_ID = instr_ID[6:0];
    Controller Control
    (
        .instr_op_i(opcode_ID),     // Instruction opcode
        .ALUop_o(ALUop_ID),         // ALU opcode
        .RegWrite_o(RegWrite_ID),   // Register write
        .MemWrite_o(MemWrite_ID),   // Memory write
        .MemtoReg_o(MemtoReg_ID),   // Write back data select
        .MemRead_o(MemRead_ID),     // Memory read
        .ALUSrc_o(ALUSrc_ID),       // ALU source B select
        .Branch_o(Branch_ID)        // Branch instruction
    );

    // Register File
    assign rs1_addr_ID = instr_ID[19:15];
    assign rs2_addr_ID = instr_ID[24:20];
    
    // [修改] 使用 rd_select 取代原本的 assign rd_addr_ID
    rd_select RD_SEL (
        .instr_i(instr_ID),
        .rd_addr_o(rd_addr_ID)
    );

    Reg_File RF
    (
        .clk_i(clk_i),
        .rst_n(rst_n),
        .RegWrite_i(RegWrite_WB),   // Register write control signal (from WB stage)
        .rs1_addr_i(rs1_addr_ID),   // Source register 1 index
        .rs2_addr_i(rs2_addr_ID),   // Source register 2 index
        .rd_addr_i(rd_addr_WB),     // Destination register index (from WB stage)
        .rd_data_i(rd_data_WB),     // Destination register data (from WB stage)
        .rs1_data_o(rs1_data_ID),   // Source register 1 data
        .rs2_data_o(rs2_data_ID)    // Source register 2 data
    );

    // Funct field for ALU Control
    assign funct_ID = {instr_ID[30], instr_ID[14:12]};

    ///////////////////////EX_MEM////////////////////////////

    // [新增] EX 階段的 SWAI 計算 (rs1 + 1)
    assign swai_result_EX = rs1_data_EX + 32'd1;

    // ========================================================================
    // [新增] Forwarding Unit (前饋單元)
    // ========================================================================
    reg [1:0] ForwardA, ForwardB; // 00:Normal, 10:From MEM, 01:From WB
    
    always @(*) begin
        ForwardA = 2'b00;
        ForwardB = 2'b00;

        // --- EX Hazard (優先權高): 從 MEM 階段 Forward 回來 ---
        if (RegWrite_MEM && (rd_addr_MEM != 0) && (rd_addr_MEM == rs1_addr_EX))
            ForwardA = 2'b10;
        if (RegWrite_MEM && (rd_addr_MEM != 0) && (rd_addr_MEM == rs2_addr_EX))
            ForwardB = 2'b10;

        // --- MEM Hazard (優先權低): 從 WB 階段 Forward 回來 ---
        // 只有在 EX Hazard 沒發生時才處理 (Double Hazard 優先權)
        if (RegWrite_WB && (rd_addr_WB != 0) && (rd_addr_WB == rs1_addr_EX) && 
           !(RegWrite_MEM && (rd_addr_MEM != 0) && (rd_addr_MEM == rs1_addr_EX)))
            ForwardA = 2'b01;
        if (RegWrite_WB && (rd_addr_WB != 0) && (rd_addr_WB == rs2_addr_EX) && 
           !(RegWrite_MEM && (rd_addr_MEM != 0) && (rd_addr_MEM == rs2_addr_EX)))
            ForwardB = 2'b01;
    end

    // [新增] 準備從 MEM 階段 Forward 的資料
    // 如果是 SWAI (MemtoReg == 2)，Forward 的資料是 swai_result，否則是一般 ALUresult
    wire [31:0] forward_data_from_MEM;
    assign forward_data_from_MEM = (MemtoReg_MEM == 2'b10) ? swai_result_MEM : ALUresult_MEM;

    // [新增] ALU Source A MUX (處理 Forwarding)
    wire [31:0] alu_src1_final;
    MUX_4to1 MUX_FwdA (
        .data0_i(rs1_data_EX),       // 原本 ID/EX 過來的資料
        .data1_i(rd_data_WB),        // From WB
        .data2_i(forward_data_from_MEM), // From MEM
        .data3_i(32'd0),
        .select_i(ForwardA),
        .data_o(alu_src1_final)
    );

    // [新增] ALU Source B 的 Register Data MUX (處理 Forwarding)
    wire [31:0] rs2_data_fwd;
    MUX_4to1 MUX_FwdB (
        .data0_i(rs2_data_EX),
        .data1_i(rd_data_WB),
        .data2_i(forward_data_from_MEM),
        .data3_i(32'd0),
        .select_i(ForwardB),
        .data_o(rs2_data_fwd)
    );

    // [修改] ALU source B select (改接 Forwarding 後的 rs2_data_fwd)
    MUX_2to1 MUX_ALUSrc
    (
        .data0_i(rs2_data_fwd),      // [修改] 改接 Forwarding 後的訊號
        .data1_i(imm_out_EX),       
        .select_i(ALUSrc_EX),       
        .data_o(ALUsrcB_EX)         
    );

    // Arithmetic Logic Unit
    // [修改] srcA_i 改接 alu_src1_final
    assign ALUsrcA_EX = alu_src1_final;

    ALU ALU
    (
        .srcA_i(ALUsrcA_EX),        
        .srcB_i(ALUsrcB_EX),        
        .ALUctrl_i(ALUctrl_EX),     
        .ALUresult_o(ALUresult_EX), 
        .NZCV_o(NZCV_EX)            
    );

    // ALU controller
    ALU_Controller ALU_Controller
    (
        .funct_i(funct_EX),         
        .ALUop_i(ALUop_EX),         
        .ALUctrl_o(ALUctrl_EX)      
    );

    // Adder for branch target address
    adder adder_branch_addr
    (
        .srcA_i(PC_pres_EX),        
        .srcB_i(imm_out_EX),        
        .sum_o(PC_branch_EX)        
    );

    ///////////////////////MEM_WB////////////////////////////

    // Data Memory
    assign mem_data_wr_MEM = rs2_data_MEM;
    Data_Memory DM
    (
        .clk_i(clk_i),               
        .addr_i(ALUresult_MEM),      
        .data_wr_i(mem_data_wr_MEM), 
        .MemRead_i(MemRead_MEM),     
        .MemWrite_i(MemWrite_MEM),   
        .data_rd_o(mem_data_rd_MEM)  
    );

    ///////////////////////WB_stage////////////////////////////

    MUX_4to1 MUX_Mem_Reg
    (
        .data0_i(ALUresult_WB),     
        .data1_i(mem_data_rd_WB),   
        .data2_i(swai_result_WB),   // [修改] Port 2 接 swai_result (rs1+1)
        .data3_i(32'd0),            
        .select_i(MemtoReg_WB),     // Write back data select (SWAI=2)
        .data_o(rd_data_WB)         
    );
    
    //****************************Pipe_Reg Implementation*********************************
    
    // ================== IF / ID Pipeline Register ==================
    Pipe_Reg #(.size(32 + 32)) IF_ID_Reg
    (
        .clk_i(clk_i),
        .rst_n(rst_n & ~target_sel_MEM), // FLUSH if Branch taken
        .data_i({PC_pres_IF, instr_IF}),
        .data_o({PC_pres_ID, instr_ID})
    );
    
    // ================== ID / EX Pipeline Register ==================
    // [新增] 在這層需要把 rs1_addr 和 rs2_addr 傳到 EX 給 Forwarding Unit 用
    // size 增加 (5 + 5) bits
    Pipe_Reg #(.size(1 + 2 + 1 + 1 + 1 + 2 + 1 + 32 + 32 + 32 + 32 + 4 + 5 + 5 + 5)) ID_EX_Reg
    (
        .clk_i(clk_i),
        .rst_n(rst_n & ~target_sel_MEM), // FLUSH if Branch taken
        // input 增加 rs1_addr_ID, rs2_addr_ID
        .data_i({RegWrite_ID, MemtoReg_ID, MemWrite_ID, MemRead_ID, ALUSrc_ID, ALUop_ID, Branch_ID, 
                 PC_pres_ID, rs1_data_ID, rs2_data_ID, imm_out_ID, funct_ID, rd_addr_ID, rs1_addr_ID, rs2_addr_ID}),
        // output 增加 rs1_addr_EX, rs2_addr_EX
        .data_o({RegWrite_EX, MemtoReg_EX, MemWrite_EX, MemRead_EX, ALUSrc_EX, ALUop_EX, Branch_EX,
                 PC_pres_EX, rs1_data_EX, rs2_data_EX, imm_out_EX, funct_EX, rd_addr_EX, rs1_addr_EX, rs2_addr_EX})
    );

    // ================== EX / MEM Pipeline Register ==================
    // [新增] 傳遞 swai_result_EX 到 MEM 階段
    // size 增加 32 bits
    Pipe_Reg #(.size(1 + 2 + 1 + 1 + 1 + 32 + 32 + 4 + 32 + 5 + 32)) EX_MEM_Reg
    (
        .clk_i(clk_i),
        .rst_n(rst_n & ~target_sel_MEM), 
        // input 增加 swai_result_EX
        .data_i({RegWrite_EX, MemtoReg_EX, MemWrite_EX, MemRead_EX, Branch_EX,
                 PC_branch_EX, ALUresult_EX, NZCV_EX, rs2_data_EX, rd_addr_EX, swai_result_EX}),
        // output 增加 swai_result_MEM
        .data_o({RegWrite_MEM, MemtoReg_MEM, MemWrite_MEM, MemRead_MEM, Branch_MEM,
                 PC_branch_MEM, ALUresult_MEM, NZCV_MEM, rs2_data_MEM, rd_addr_MEM, swai_result_MEM})
    );

    // ================== MEM / WB Pipeline Register ==================
    // [新增] 傳遞 swai_result_MEM 到 WB 階段
    // size 增加 32 bits
    Pipe_Reg #(.size(1 + 2 + 32 + 32 + 5 + 32)) MEM_WB_Reg
    (
        .clk_i(clk_i),
        .rst_n(rst_n),
        // input 增加 swai_result_MEM
        .data_i({RegWrite_MEM, MemtoReg_MEM, mem_data_rd_MEM, ALUresult_MEM, rd_addr_MEM, swai_result_MEM}),
        // output 增加 swai_result_WB
        .data_o({RegWrite_WB, MemtoReg_WB, mem_data_rd_WB, ALUresult_WB, rd_addr_WB, swai_result_WB})
    ); 

endmodule