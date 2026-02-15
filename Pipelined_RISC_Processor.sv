module Pipelined_RISC_Processor (
    input logic clk,
    input logic reset
);
    // =====================================================
    // FETCH → DECODE (IF/ID)
    // =====================================================
    logic [31:0] PCD, InstD, PCPlus4D;

    // =====================================================
    // DECODE → EXECUTE (ID/EX)
    // =====================================================
    logic        RegWriteE, ALUSrcE, MemWriteE, BranchE;
    logic [1:0]  ResultSrcE;
    logic [2:0]  ALUControlE;
    logic [31:0] RD1E, RD2E, ImmExtE;
    logic [31:0] PCE, PCPlus4E;
    logic [4:0]  RDE;

    // =====================================================
    // EXECUTE → MEMORY (EX/MEM)
    // =====================================================
    logic        RegWriteMem, MemWriteMem;
    logic [1:0]  ResultSrcMem;

    logic [31:0] ALUResultMem, WriteDataMem;
    logic [4:0]  RDMem;
    logic [31:0] PCPlus4Mem;

    // Branch feedback to Fetch
    logic        PCSrcE;
    logic [31:0] PCBranchM;

    // =====================================================
    // MEMORY → WRITEBACK (MEM/WB)
    // =====================================================
    logic        RegWriteW;
    logic [1:0]  ResultSrcW;

    logic [31:0] ALUResultW, ReadDataW, PCPlus4W;
    logic [4:0]  RDW;

    // =====================================================
    // WRITEBACK RESULT
    // =====================================================
    logic [31:0] ResultW;

    // =====================================================
    // FETCH STAGE
    // =====================================================
    Instruction_Fetch IF (

        .clk       (clk),
        .reset     (reset),

        // Control from Execute stage
        .PCSrcE    (PCSrcE),
        .PCTargetE (PCBranchM),

        // Decode stage outputs
        .PCD       (PCD),
        .InstD     (InstD),
        .PCPlus4D  (PCPlus4D)
    );

    // =====================================================
    // DECODE STAGE
    // =====================================================
    
    InstructionDecode ID (
        .clk        (clk),
        .reset      (reset),

        // Writeback stage inputs
        .RegWriteW  (RegWriteW),
        .RDW        (RDW),
        .ResultW    (ResultW),
        
        // From Fetch stage
        .InstD      (InstD),
        .PCD        (PCD),
        .PCPlus4D   (PCPlus4D),

        // To Execute stage
        //CONTROL SIGNALS
        .RegWriteE  (RegWriteE),
        .ALUSrcE    (ALUSrcE),
        .MemWriteE  (MemWriteE),
        .BranchE    (BranchE),
        .ResultSrcE (ResultSrcE),
        .ALUControlE(ALUControlE),

        //DATA PATH SIGNALS
        .RD1E       (RD1E),
        .RD2E       (RD2E),
        .ImmExtE    (ImmExtE),
        .RDE        (RDE),
        .PCE        (PCE),
        .PCPlus4E   (PCPlus4E)
    );

    // =====================================================
    // EXECUTE STAGE
    // =====================================================
    Execute_Unit EX (
        .clk(clk),
        .reset(reset),
        
        // Inputs from Decode stage (ID/EX)
        //control signal
        .RegWriteE(RegWriteE),
        .ALUSrcE(ALUSrcE),
        .MemWriteE(MemWriteE),
        .BranchE(BranchE),
        .ALUControlE(ALUControlE),
        .ResultSrcE(ResultSrcE),

        //data path signals
        .RD1E(RD1E),
        .RD2E(RD2E),
        .ImmExtE(ImmExtE),
        
        // Outputs to Memory stage (EX/MEM)
        //control signal
        .RDE(RDE),
        .PCE(PCE),
        .PCPlus4E(PCPlus4E),
    
        //fetch stage signals
        .PCSrcE(PCSrcE),
        .PCBranchE(PCBranchM),
    
        // Outputs to Memory stage (EX/MEM)
        //control signal
        .RegWriteMem(RegWriteMem),
        .ResultSrcMem(ResultSrcMem),
        .MemWriteMem(MemWriteMem),
        
        //Data signals
        .ALUResultMem(ALUResultMem),
        .WriteDataMem(WriteDataMem),
        .RDMem(RDMem),
        .PCPlus4Mem(PCPlus4Mem)
);


    // =====================================================
    // MEMORY STAGE
    // =====================================================
    Memory_Unit MEM (
        .clk         (clk),
        .reset       (reset),        

        //inputs from Execute stage (EX/MEM)
        //control signal
        .RegWriteMem   (RegWriteMem),
        .ResultSrcMem  (ResultSrcMem),
        .MemWriteMem   (MemWriteMem),
        
        //Data signals
        .ALUResultMem  (ALUResultMem),
        .WriteDataMem  (WriteDataMem),
        .RDMem         (RDMem),
        .PCPlus4Mem    (PCPlus4Mem),

        // Outputs to Writeback stage (MEM/WB)
        //Control signal
        .RegWriteW   (RegWriteW),
        .ResultSrcW  (ResultSrcW),
        
        //Data signals
        .ALUResultW  (ALUResultW),
        .ReadDataW   (ReadDataW),
        .RDW         (RDW),
        .PCPlus4W    (PCPlus4W)
    );

    // =====================================================
    // WRITEBACK STAGE
    // =====================================================
    Write_Back WB (
        .ResultSrcW  (ResultSrcW),
        .ALUResultW  (ALUResultW),
        .ReadDataW   (ReadDataW),
        .PCPlus4W    (PCPlus4W),

        .ResultW     (ResultW)
    );

endmodule
