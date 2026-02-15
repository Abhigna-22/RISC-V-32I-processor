`timescale 1ns / 1ps

module Extend_Unit (
    input  logic [31:0] Instr,
    input  logic [1:0]  ImmSrc,
    output logic [31:0] ImmExt
);

    always_comb begin
        case (ImmSrc)

            // I-type immediate (addi, lw, jalr)
            2'b00: ImmExt = {{20{Instr[31]}}, Instr[31:20]};

            // S-type immediate (sw)
            2'b01: ImmExt = {{20{Instr[31]}}, Instr[31:25], Instr[11:7]};

            // Default (NOP / unused)
            default: ImmExt = 32'b0;

        endcase
    end

endmodule
