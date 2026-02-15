`timescale 1ns / 1ps

module InstructionDecode (
    input  logic        clk,
    input  logic        reset,

    // Writeback stage inputs
    input  logic        RegWriteW,
    input  logic [4:0]  RDW,
    input  logic [31:0] ResultW,

    // From Fetch stage
    input  logic [31:0] InstD,
    input  logic [31:0] PCD,
    input  logic [31:0] PCPlus4D,

    // To Execute stage

    //CONTROL SIGNALS
    output logic        RegWriteE,
    output logic        ALUSrcE,
    output logic        MemWriteE,
    output logic        BranchE,
    output logic [1:0]  ResultSrcE,
    output logic [2:0]  ALUControlE,
    
    //DATA PATH SIGNALS
    output logic [31:0] RD1E,
    output logic [31:0] RD2E,
    output logic [31:0] ImmExtE,

    output logic [4:0]  RDE,
    output logic [31:0] PCE,
    output logic [31:0] PCPlus4E
);

    // ============================
    // Decode stage control signals
    // ============================
    logic        RegWriteD, ALUSrcD, MemWriteD, BranchD, ResultSrcD;
    logic [1:0]  ImmSrcD;
    logic [2:0]  ALUControlD;

    // ============================
    // Decode stage data signals
    // ============================
    logic [31:0] RD1D, RD2D;
    logic [31:0] ImmExtD;

    // ============================
    // Control Unit
    // ============================
    Control_Top control (
        .opcode     (InstD[6:0]),
        .funct7     (InstD[31:25]),
        .funct3     (InstD[14:12]),
        
        .RegWrite   (RegWriteD),
        .ALUSrc     (ALUSrcD),
        .MemWrite   (MemWriteD),
        .ResultSrc  (ResultSrcD),
        .Branch     (BranchD),
        .ImmSrc     (ImmSrcD),
        .ALUControl (ALUControlD)
    );

    // ============================
    // Register File
    // ============================
    Register_unit rf (
        .clk               (clk),
        .rs1               (InstD[19:15]),
        .rs2               (InstD[24:20]),
        .rd                (RDW),
        .reg_write_enable  (RegWriteW),
        .write_data        (ResultW),
        .read_data1        (RD1D),
        .read_data2        (RD2D)
    );

    // ============================
    // Immediate Generator
    // ============================
    Extend_Unit imm_ext (
        .Instr      (InstD),
        .ImmSrc  (ImmSrcD),
        .ImmExt (ImmExtD)
    );

    // ============================
    // ID/EX Pipeline Registers
    // ============================
    always_ff @(posedge clk) begin
        if (reset) begin
            RegWriteE   <= 1'b0;
            ALUSrcE     <= 1'b0;
            MemWriteE   <= 1'b0;
            BranchE     <= 1'b0;
            ResultSrcE  <= 2'b0;
            ALUControlE <= 3'b0;
            RD1E        <= 32'b0;
            RD2E        <= 32'b0;
            ImmExtE     <= 32'b0;
            RDE         <= 5'b0;
            PCE         <= 32'b0;
            PCPlus4E    <= 32'b0;
        end
        else begin
            RegWriteE   <= RegWriteD;
            ALUSrcE     <= ALUSrcD;
            MemWriteE   <= MemWriteD;
            BranchE     <= BranchD;
            ResultSrcE  <= ResultSrcD;
            ALUControlE <= ALUControlD;
            RD1E        <= RD1D;
            RD2E        <= RD2D;
            ImmExtE     <= ImmExtD;
            RDE         <= InstD[11:7];
            PCE         <= PCD;
            PCPlus4E    <= PCPlus4D;
        end
    end

endmodule
