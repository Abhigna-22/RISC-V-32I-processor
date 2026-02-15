`timescale 1ns / 1ps

module Execute_Unit (
    input  logic clk,
    input  logic reset,
    // Inputs from Decode stage (ID/EX)
    //control signal
    input  logic        RegWriteE,
    input  logic        ALUSrcE,
    input  logic        MemWriteE,
    input  logic        BranchE,
    input  logic [2:0]  ALUControlE,
    input  logic [1:0]  ResultSrcE,

    //data path signals
    input  logic [31:0] RD1E,
    input  logic [31:0] RD2E,
    input  logic [31:0] ImmExtE,

    input  logic [4:0]  RDE,
    input  logic [31:0] PCE,
    input  logic [31:0] PCPlus4E,

    //Fetch stage
    output logic        PCSrcE,     //Control Signal
    output logic [31:0] PCBranchE,  //Data signal

    // Outputs to Memory stage (EX/MEM)
    //control signal
    output logic RegWriteMem,
    output logic [1:0] ResultSrcMem,
    output logic MemWriteMem,

    //Data signals
    output logic [31:0] ALUResultMem,
    output logic [31:0] WriteDataMem,    
    output logic [4:0]  RDMem,
    output logic [31:0] PCPlus4Mem
);
    wire [31:0] ALUResultE;

    // ============================
    // ALU operand selection
    // ============================
    logic [31:0] SrcAE;
    logic [31:0] SrcBE;
    logic        ZeroE;

    assign SrcAE = RD1E;
    assign SrcBE = (ALUSrcE) ? ImmExtE : RD2E;

    // ============================
    // ALU
    // ============================
    ALU_unit alu (
        .A          (SrcAE),
        .B          (SrcBE),
        .ALUControl (ALUControlE),
        .Result     (ALUResultE),
        .Zero       (ZeroE)
    );

    // ============================
    // Branch target calculation
    // ============================
    assign PCBranchE = PCE + ImmExtE;

    // ============================
    // Branch decision
    // ============================
    assign PCSrcE = BranchE & ZeroE;


    // IE/MEM stage registers
    always_ff@(posedge clk) begin
        if(reset)begin
            //Control signals
            RegWriteMem     <=  1'b0;
            ResultSrcMem    <=  2'b0;
            MemWriteMem     <=  1'b0;
            
            //Data signals
            ALUResultMem    <=  32'b0;
            WriteDataMem    <=  32'b0; 
            RDMem           <=  5'b0;
            PCPlus4Mem      <=  32'b0;
        end

        else begin
            //Control signals
            RegWriteMem     <=  RegWriteE;
            ResultSrcMem    <=  ResultSrcE;
            MemWriteMem     <=  MemWriteE;
            
            //Data signals
            ALUResultMem    <=  ALUResultE;
            WriteDataMem    <=  RD2E; 
            RDMem           <=  RDE;
            PCPlus4Mem      <=  PCPlus4E;
        end
    end
endmodule
