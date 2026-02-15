`timescale 1ns / 1ps

module Main_Decoder (
    input  logic [6:0] opcode,

    output logic       RegWrite,
    output logic       MemWrite,
    output logic       ALUSrc,
    output logic       Branch,
    output logic [1:0] ResultSrc,
    output logic [1:0] ImmSrc,
    output logic [1:0] ALUOp
);

    always_comb begin
        // Defaults = NOP
        RegWrite  = 1'b0;
        MemWrite  = 1'b0;
        ALUSrc    = 1'b0;
        Branch    = 1'b0;
        ResultSrc = 2'b0;
        ImmSrc    = 2'b00;
        ALUOp     = 2'b00;

        case (opcode)

            // R-type
            7'b0110011: begin
                RegWrite = 1'b1;
                ALUSrc   = 1'b0;
                ALUOp    = 2'b10;
            end

            // I-type ALU
            7'b0010011: begin
                RegWrite = 1'b1;
                ALUSrc   = 1'b1;
                ImmSrc   = 2'b00;
                ALUOp    = 2'b10;
            end

            // Load
            7'b0000011: begin
                RegWrite  = 1'b1;
                ALUSrc    = 1'b1;
                ResultSrc = 2'b01;
                ImmSrc    = 2'b00;
                ALUOp     = 2'b00;
            end

            // Store
            7'b0100011: begin
                MemWrite = 1'b1;
                ALUSrc   = 1'b1;
                ImmSrc   = 2'b01;
                ALUOp    = 2'b00;
            end

            // Branch (beq)
            7'b1100011: begin
                Branch = 1'b1;
                ImmSrc = 2'b10;
                ALUOp  = 2'b01;
            end

            default: ; // keep defaults
        endcase
    end

endmodule
