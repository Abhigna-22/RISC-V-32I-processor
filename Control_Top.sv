`timescale 1ns / 1ps

module Control_Top (
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,

    output logic       RegWrite,
    output logic       ALUSrc,
    output logic       MemWrite,
    output logic       Branch,
    output logic       ResultSrc,
    output logic [1:0] ImmSrc,
    output logic [2:0] ALUControl
);

    logic [1:0] ALUOp;

    Main_Decoder main_dec (
        .opcode    (opcode),
        .RegWrite  (RegWrite),
        .MemWrite  (MemWrite),
        .ALUSrc    (ALUSrc),
        .Branch    (Branch),
        .ResultSrc (ResultSrc),
        .ImmSrc    (ImmSrc),
        .ALUOp     (ALUOp)
    );

    ALU_Decoder alu_dec (
        .ALUOp     (ALUOp),
        .funct3    (funct3),
        .funct7_5  (funct7[5]),
        .ALUControl(ALUControl)
    );

endmodule
