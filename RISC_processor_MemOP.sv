`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 29.10.2025 11:44:49
// Design Name: 
// Module Name: RISC_processor_MemOP
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module RISC_processor_MemOP(clk,reset,
                            Instr_Addr,Instr_In,
                            Data_Addr, Data_Write,
                            Data_Read, Data_WE);
input clk,reset;
// Instruction Memory Interface (Read Only)
output [31:0] Instr_Addr; // PC address sent by IF stage
input [31:0] Instr_In;    // Instruction received from Instruction Memory

// Data Memory Interface (Read/Write)
output [31:0] Data_Addr;  // Address sent by MEM stage
output [31:0] Data_Write; // Data to write sent by MEM stage
input [31:0] Data_Read;   // Data read received by MEM stage
output Data_WE;            // Write Enable signal (1 if store instruction)

wire [31:0]InstF_D,PCF_D,PCPlus4F_D;

wire [31:0]RD1D_E,RD2D_E,Imm_Ext_D_E;
wire [31:0]ALU_ResultE_M,WriteDataE_M;  
wire [31:0] ALUResultM_W,DataM_W;

wire RegWriteD_E,RegWriteE_M,RegWriteM_D;
wire [4:0]RDD_E,RDE_M,RDM_D;

wire [2:0]ALUControlD_E;
wire ALUSrcD_E,MemWriteD_E,MemWriteE_M;
wire [31:0] ResultW_D;
wire ResultSrcD_E,ResultSrcE_M,ResultSrcM_W;

wire PCSrcE_F;
wire [31:0]PCTargetE_F;

//******************************************

Instruction_fetch F2(
.clk(clk),.reset(reset),
.PCSrcE(PCSrcE_F),
.PCTargetE(PCTargetE_F),

.InstD(InstF_D),.PCD(PCF_D),.PCPlus4D(PCPlus4F_D),
.PCF(Instr_Addr),   //memory output address interface
.InstF(Instr_In)
);
//********************************************
wire [31:0]PCD_E;
Instruction_decode D2(
    .clk(clk), 
    .reset(reset), 
    .RegWrite(RegWriteM_D),  //here
    .RDW(RDM_D), 
    .InstD(InstF_D), .PCD(PCF_D), .PCPlus4D(PCPlus4F_D), .ResultW(ResultW_D),
    
    .RegWriteE(RegWriteD_E), .ALUSrcE(ALUSrcD_E), .MemWriteE(MemWriteD_E), .ResultSRCE(ResultSrcD_E), .BranchE(),
    .ALUControlE(ALUControlD_E),
    .RD1_E(RD1D_E), .RD2_E(RD2D_E), .Imm_Ext_E(Imm_Ext_D_E),
    .RD_E(RDD_E),
    .PCE(PCD_E), .PCPlus4E()
);

//********************************************
Execute_unit E2(
    .clk(clk),.reset(reset),
    .RegWriteE(RegWriteD_E), .ALUSrcE(ALUSrcD_E), .MemWriteE(MemWriteD_E), .ResultSrcE(ResultSrcD_E), .BranchE(), //RegWriteE-Done, ALUSrcE-done, MemWriteE-done, ResultSRCE-done, BranchE-done
    .ALUControlE(ALUControlD_E), //ALUControlE-verified
    .RD1_E(RD1D_E), .RD2_E(RD2D_E), .Imm_Ext_E(Imm_Ext_D_E), //RD1_E-verified, RD2_E-verified, Imm_Ext_E-verified
    .RD_E(RDD_E),   //verified
    .PCE(PCD_E), .PCPlus4E(),//PCE-verified, PCPlus4E-verified
    
    .RegWriteM(RegWriteE_M), //verified
    .ResultSrcM(ResultSrcE_M), //verified
    .MemWriteM(MemWriteE_M),  //verified
    .PCSrcE(PCSrcE_F),     //verified
    
    .ALU_ResultM(ALU_ResultE_M),//verified
    .WriteDataM(WriteDataE_M),//verified
    .PC_TargetE(PCTargetE_F),//verified
    .RD_M(RDE_M),      //verified
    .PCPlus4M()
);
//********************************************
//Data memory
assign Data_Addr=ALU_ResultE_M; 
assign Data_Write=WriteDataE_M;
assign Data_WE=MemWriteE_M;
//*******************************************

Memory_unit M2(
    .clk(clk),.reset(reset),
    .RegWriteM(RegWriteE_M),.ResultSrcM(ResultSrcE_M),.MemWriteM(MemWriteE_M),
    .ALU_ResultM(ALU_ResultE_M),/*.WriteDataM(WriteDataE_M),*/
    .RD_M(RDE_M),
    .Data(Data_Read),
    .PCPlus4M(),
    
    .RegWriteW(RegWriteM_D),
    .ResultSrcW(ResultSrcM_W),
    .Data_W(DataM_W),
    .RD_W(RDM_D),
    .PCPlus4W(),
    .ALUResultW(ALUResultM_W)
);

//********************************************
Write_back WB2(
    //.RegWriteW(RegWriteM_D),
    .ResultSrcW(ResultSrcM_W),
    .ALUResultW(ALUResultM_W),
    .Data_W(DataM_W),
    .PCPlus4W(),
    
    //.RegWrite_WB(RegWriteW_D),
    .Result_WB(ResultW_D)
    
 );
    
endmodule
