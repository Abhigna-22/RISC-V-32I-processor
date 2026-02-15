`timescale 1ns / 1ps

module Memory_Unit (
    
    input  logic        clk,
    input  logic        reset,
    
    // inputs from Execute stage (EX/MEM)
    //control signal
    input  logic        RegWriteMem,
    input  logic [1:0]  ResultSrcMem,
    input  logic        MemWriteMem,
    
    //Data signals
    input  logic [31:0] ALUResultMem,
    input  logic [31:0] WriteDataMem,
    input  logic [4:0]  RDMem,
    input  logic [31:0] PCPlus4Mem,

    // Outputs to Writeback stage (MEM/WB)
    //Control signal
    output logic        RegWriteW,
    output logic [1:0]  ResultSrcW,

    //Data signals
    output logic [31:0] ALUResultW,
    output logic [31:0] ReadDataW,
    output logic [4:0]  RDW,
    output logic [31:0] PCPlus4W

);
    wire [31:0] ReadDataMem;

    //============================
    //Data Memory unit 
    //============================
    DataMemory (
    .clk            (clk),
    .Address        (ALUResultMem),
    .Data           (WriteDataMem),
    .MemWriteEnable (MemWriteMem),
    .ReadData       (ReadDataMem)
    );

    // ============================
    // MEM/WB pipeline registers
    // ============================
    always_ff @(posedge clk) begin
    
    if(reset)begin
        RegWriteW   <=    1'b0;
        ResultSrcW  <=    2'b0;

        ALUResultW  <=    32'b0;
        ReadDataW   <=    32'b0;
        RDW         <=    5'b0;
        PCPlus4W    <=    32'b0;
    end
    
    else
    begin
        RegWriteW   <=     RegWriteMem;
        ResultSrcW  <=     ResultSrcMem;

        ALUResultW  <=    ALUResultMem;
        ReadDataW   <=    ReadDataMem;
        RDW         <=    RDMem;
        PCPlus4W    <=    PCPlus4Mem;
    end
    end


endmodule
