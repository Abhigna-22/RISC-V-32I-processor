`timescale 1ns / 1ps

module ALU_Decoder (
    input  logic [1:0] ALUOp,
    input  logic [2:0] funct3,
    input  logic       funct7_5,   // funct7[5]

    output logic [2:0] ALUControl
);

    always_comb begin
        // Default: ADD
        ALUControl = 3'b000;

        case (ALUOp)
            2'b00: ALUControl = 3'b000; // Load/Store → ADD
            2'b01: ALUControl = 3'b001; // Branch → SUB

            2'b10: begin // R-type / I-type ALU
                case (funct3)
                    3'b000: ALUControl = funct7_5 ? 3'b001 : 3'b000; // SUB / ADD
                    3'b111: ALUControl = 3'b010; // AND
                    3'b110: ALUControl = 3'b011; // OR
                    default: ALUControl = 3'b000;
                endcase
            end

            default: ALUControl = 3'b000;
        endcase
    end

endmodule
